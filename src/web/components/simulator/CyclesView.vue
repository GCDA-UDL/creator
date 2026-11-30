<!--
Copyright 2018-2026 CREATOR Team. LGPL-3.0.
UdL extension (PID RISC-V) — Cycle/pipeline timeline (WinMIPS64-style).
Renders the instruction×cycle grid + statistics from a PURE timing model
(`pipelineModel`) over the executed-instruction stream (`executionHistory`).
The engine is unchanged; timing is post-hoc, so changing the configuration
recomputes the diagram INSTANTLY without re-running the program.
-->
<script lang="ts">
import { defineComponent } from "vue";
import { coreEvents } from "@/core/events.mts";
import { architecture, status } from "@/core/core.mjs";
import { DATAPATH_TRACE_EVENT } from "@/core/trace/datapathTrace.mts";
import {
    getExecutionHistory,
    getExecutionHistoryLimit,
    setExecutionHistoryLimit,
    MIN_HISTORY_LIMIT,
    MAX_HISTORY_LIMIT,
} from "@/core/trace/executionHistory.mts";
import { schedulePipeline, buildPipeInstr, type PipeCell, type PipelineSchedule } from "@/core/trace/pipelineModel.mts";
import { formatRegister, registersAt, stageOf, stagesAt, statsAt } from "@/core/trace/pipelineState.mts";
import { instructions as programRows } from "@/core/assembler/assembler.mjs";
import {
    PIPELINE_PRESETS,
    effectivePipelineConfig,
    hasDelaySlot,
    type FullPipelineConfig,
} from "@/core/trace/pipelinePresets.mts";
import { CYCLES_CONFIG_EVENT, loadCyclesConfig, saveCyclesConfig, saveHistoryLimit } from "./pipelineConfigStore.mts";
import { pipelineClock, stageGroup } from "./pipelineClock.mts";
import { LABELS, UI_LANGS, UI_LANG_EVENT, UI_LANG_NAMES, loadUiLang, saveUiLang, type UiLabels, type UiLang } from "./udlLabels.mts";

// The presets and the "effective configuration" rule live in the core (pipelinePresets.mts)
// so that this view and the Schematic's live state always schedule with the same knobs.
type CyclesConfig = FullPipelineConfig;
const PRESETS = PIPELINE_PRESETS;
const DEFAULTS: CyclesConfig = PIPELINE_PRESETS["P&H textbook"] as CyclesConfig;
const MAX_ROWS = 250;

/** A row of the grid: an executed instruction or one discarded by a branch. */
interface GridRow {
    key: string;
    asm: string;
    /** Index of the executed instruction; -1 for a discarded one. */
    index: number;
    pc: string;
    firstCycle: number;
    byCycle: Map<number, PipeCell>;
    discarded: boolean;
}
interface RegisterInfo {
    name: string;
    alias: string;
    bits: number;
    float: boolean;
}
const byCycle = (cells: PipeCell[]) => new Map(cells.map(c => [c.cycle, c]));

/** Last instruction this view placed the clock on: tells whether the engine ran while it was closed. */
let lastSeen: unknown = null;

export default defineComponent({
    props: {
        dark: { type: Boolean, default: false },
    },
    data() {
        return {
            config: { ...DEFAULTS } as CyclesConfig,
            version: 0, // bumped on each trace/reset to recompute the schedule
            showConfig: false,
            studentMode: false,
            presets: PRESETS,
            tip: { show: false, text: "", x: 0, y: 0 },
            live: false, // false = step mode (start at cycle 1); true = show the full timeline
            // executed-instruction history cap (memory bound; programs longer than this
            // keep only their last N instructions, so the grid/stats start mid-program)
            historyLimit: getExecutionHistoryLimit(),
            historyMin: MIN_HISTORY_LIMIT,
            historyMax: MAX_HISTORY_LIMIT,
            // Interface language (English / Spanish), shared with the Schematic view.
            lang: loadUiLang() as UiLang,
            langs: UI_LANGS,
            langNames: UI_LANG_NAMES,
        };
    },
    mounted() {
        this.config = { ...DEFAULTS, ...loadCyclesConfig() } as CyclesConfig;
        (coreEvents as any).on(DATAPATH_TRACE_EVENT, this.onChange);
        (coreEvents as any).on("registers-reset", this.onReset);
        window.addEventListener(CYCLES_CONFIG_EVENT, this.onExternalConfig);
        window.addEventListener(UI_LANG_EVENT, this.onLang);
        this.placeCursor();
        pipelineClock.active = this.followsClock;
        this.$nextTick(() => this.scrollToCursor());
    },
    beforeUnmount() {
        pipelineClock.active = false;
        pipelineClock.stages = {};
        (coreEvents as any).off(DATAPATH_TRACE_EVENT, this.onChange);
        (coreEvents as any).off("registers-reset", this.onReset);
        window.removeEventListener(CYCLES_CONFIG_EVENT, this.onExternalConfig);
        window.removeEventListener(UI_LANG_EVENT, this.onLang);
    },
    watch: {
        config: {
            deep: true,
            handler(v: CyclesConfig) {
                saveCyclesConfig(v);
            },
        },
        historyLimit(v: number) {
            if (!Number.isFinite(v)) return;
            setExecutionHistoryLimit(v);
            saveHistoryLimit(getExecutionHistoryLimit());
            this.version++;
        },
        schedule: {
            immediate: true,
            handler(s: PipelineSchedule) {
                pipelineClock.nextIf = s.nextIf;
                pipelineClock.lastCycle = s.maxCycle;
            },
        },
        followsClock(v: boolean) {
            pipelineClock.active = v;
        },
        stageByAddress: {
            immediate: true,
            handler(v: Record<number, string[]>) {
                pipelineClock.stages = v;
            },
        },
        // Step (in the execution buttons) also moves it
        cursor() {
            this.$nextTick(() => this.scrollToCursor());
        },
        displayMaxCycle() {
            // in live mode keep the most recent cycles in view as the timeline grows
            this.$nextTick(() => {
                if (this.live) this.scrollRight();
            });
        },
    },
    computed: {
        /** Labels in the interface language. */
        tr(): UiLabels {
            return LABELS[this.lang];
        },
        /** Delay slot is a MIPS feature; RISC-V and ARM dropped it (P&H COD-RISCV §4.6
         *  Elaboration: "the solution actually used by the MIPS architecture"). Only MIPS
         *  exposes/applies it here. */
        plugin(): string {
            void this.version;
            return String((architecture as any)?.config?.plugin ?? "");
        },
        isMips(): boolean {
            return hasDelaySlot(this.plugin);
        },
        /** Delay slot only takes effect on MIPS, regardless of a stored MIPS-preset value. */
        effectiveDelaySlot(): boolean {
            return this.isMips && this.config.delaySlot;
        },
        schedule(): PipelineSchedule {
            // touch `version` so the (impure) history read recomputes on new traces
            void this.version;
            // spreading the reactive config reads every knob, so the computed tracks them all
            const cfg = effectivePipelineConfig({ ...this.config }, this.plugin);
            const instrs = getExecutionHistory().map((t, i) => buildPipeInstr(t, i));
            return schedulePipeline(instrs, cfg);
        },
        hasData(): boolean {
            return this.schedule.rows.length > 0;
        },
        /** The program ran longer than the history keeps: the timeline starts mid-program. */
        historySaturated(): boolean {
            void this.version;
            return getExecutionHistory().length >= getExecutionHistoryLimit();
        },
        truncated(): boolean {
            return this.schedule.rows.length > MAX_ROWS;
        },
        gridRows(): GridRow[] {
            const out: GridRow[] = [];
            const { rows, flushed } = this.schedule;
            let f = 0;
            for (const r of rows.slice(0, MAX_ROWS)) {
                const { index, asm, pc } = r.instr;
                out.push({ key: "i" + index, asm, index, pc, firstCycle: r.firstCycle, byCycle: byCycle(r.cells), discarded: false });
                for (; f < flushed.length && flushed[f]!.branchIndex === index; f++) {
                    const w = flushed[f]!;
                    const found = this.wrongPathInstr(pc, w.path, w.slot, index);
                    if (!found) continue; // beyond the end of the program
                    out.push({
                        key: `f${index}.${w.slot}`,
                        asm: found.asm,
                        index: -1,
                        pc: found.pc,
                        firstCycle: w.firstCycle,
                        byCycle: byCycle(w.cells),
                        discarded: true,
                    });
                }
            }
            return out;
        },
        /** Rows already fetched in the current cycle. */
        visibleRows(): GridRow[] {
            return this.gridRows.filter(r => r.firstCycle <= this.cursorCycle);
        },
        /** Names of each register of the loaded architecture → its first name (x6 for t1). */
        registerNames(): Map<string, RegisterInfo> {
            const m = new Map<string, RegisterInfo>();
            for (const file of (architecture as any)?.register_files ?? []) {
                for (const r of file.registers ?? file.elements ?? []) {
                    const names: string[] = Array.isArray(r.name) ? r.name : [r.name];
                    const name = names[0] ?? "";
                    const entry = { name, alias: names[1] ?? "", bits: Number(r.nbits) || 32, float: file.type === "float" };
                    for (const n of names) m.set(n, entry);
                }
            }
            return m;
        },
        /** Stages of each address in the current cycle, for the code table. */
        stageByAddress(): Record<number, string[]> {
            const out: Record<number, string[]> = {};
            const put = (pc: string, stage: string) => {
                (out[Number(pc)] ??= []).push(stage);
            };
            if (!this.followsClock) return out;
            for (const x of stagesAt(this.schedule, this.cursorCycle)) put(x.pc, x.stage);
            for (const r of this.gridRows) {
                const cell = r.discarded ? r.byCycle.get(this.cursorCycle) : undefined;
                if (cell) put(r.pc, stageOf(cell));
            }
            return out;
        },
        /** Registers written by the instructions fetched so far, with their value in this cycle. */
        registers() {
            if (this.truncated) return [];
            const cfg = effectivePipelineConfig({ ...this.config }, this.plugin);
            return registersAt(this.schedule, getExecutionHistory(), this.cursorCycle, cfg).map(r => {
                const info = this.registerNames.get(r.reg) ?? { name: r.reg, alias: "", bits: 32, float: false };
                return {
                    ...r,
                    alias: info.name === r.reg ? info.alias : "",
                    shown: r.value === undefined ? this.tr.regUnknown : formatRegister(r.value, info),
                    shownPending: r.pending && formatRegister(r.pending.value, info),
                };
            });
        },
        displayMaxCycle(): number {
            let m = 0;
            for (const r of this.schedule.rows.slice(0, MAX_ROWS)) {
                if (r.lastCycle > m) m = r.lastCycle;
            }
            return m;
        },
        cycleCols(): number[] {
            return Array.from({ length: this.displayMaxCycle }, (_, i) => i + 1);
        },
        /** Current cycle, shared with the Step button. */
        cursor: {
            get(): number {
                return pipelineClock.cursor;
            },
            set(v: number) {
                pipelineClock.cursor = v;
            },
        },
        /** Step moves the clock: not in Live, nor when the program does not fit in the grid. */
        followsClock(): boolean {
            return !this.live && !this.truncated;
        },
        /** Last cycle that can be shown: while the program runs, the one before the next IF. */
        reviewMax(): number {
            const max = this.displayMaxCycle;
            if (this.live || this.truncated || pipelineClock.ended || status.execution_index < 0) return max;
            return Math.min(max, this.schedule.nextIf - 1);
        },
        shownInstructions(): number {
            return Math.min(this.schedule.rows.length, MAX_ROWS);
        },
        /** The cycle the cursor is on: follows the latest cycle in "live" mode. */
        cursorCycle(): number {
            const max = this.reviewMax;
            if (max <= 0) return 0;
            return this.live ? max : Math.min(Math.max(this.cursor, 1), max);
        },
        /** Pipeline-window occupancy at the cursor cycle (one instruction per stage box). */
        pipelineBoxes(): { id: string; occupant: string; unit: string; stalled: boolean }[] {
            const cyc = this.cursorCycle;
            const groups: Record<string, { occupant: string; unit: string; stalled: boolean }> = {};
            for (const gr of this.gridRows) {
                const cell = gr.byCycle.get(cyc);
                if (!cell) continue;
                const stage = stageOf(cell);
                const g = stageGroup(stage); // M1..Mn, A1..An and DIV are units of EX
                const unit = g === stage ? "" : stage;
                if (!groups[g]) {
                    groups[g] = { occupant: gr.asm.trim().split(/\s+/)[0] ?? "", unit, stalled: cell.stalled || cell.held === true };
                }
            }
            return ["IF", "ID", "EX", "MEM", "WB"].map(id => ({
                id,
                occupant: groups[id]?.occupant ?? "",
                unit: groups[id]?.unit ?? "",
                stalled: groups[id]?.stalled ?? false,
            }));
        },
        /** Statistics up to the current cycle (the whole run in Live or when the grid is cut). */
        stats() {
            if (this.live || this.truncated) return this.schedule.stats;
            return statsAt(this.schedule, this.cursorCycle);
        },
        cpiText(): string {
            return this.stats.instructions > 0 ? this.stats.cpi.toFixed(3) : "—";
        },
        forwards() {
            return this.schedule.forwards;
        },
        fwdSrc(): Set<string> {
            return new Set(this.forwards.map(f => f.fromIndex + ":" + f.fromCycle));
        },
        fwdDst(): Set<string> {
            return new Set(this.forwards.map(f => f.toIndex + ":" + f.toCycle));
        },
        /** Tooltip text per cell key (index:cycle) describing the forward(s). */
        fwdInfo(): Map<string, string> {
            const m = new Map<string, string[]>();
            const push = (k: string, s: string) => { (m.get(k) ?? m.set(k, []).get(k)!).push(s); };
            for (const f of this.forwards) {
                push(f.fromIndex + ":" + f.fromCycle, this.tr.fwdTo(f.reg, f.toIndex + 1));
                push(f.toIndex + ":" + f.toCycle, this.tr.fwdFrom(f.reg, f.fromIndex + 1, f.fromStage) + (f.loadUse ? this.tr.fwdLoadUse : ""));
            }
            return new Map([...m].map(([k, v]) => [k, v.join("\n")]));
        },
    },
    methods: {
        // A new instruction was executed by CREATOR: it enters the pipeline, so in step mode
        // the cursor goes to its IF cycle. The Step button only executes it when that cycle
        // is the next one (see pipelineClock); the cycles in between just move the clock.
        onChange() {
            this.version++;
            if (!this.live) this.$nextTick(() => this.cursorToLastFetch());
        },
        cursorToLastFetch() {
            const history = getExecutionHistory();
            const rows = this.schedule.rows;
            lastSeen = history[history.length - 1] ?? null;
            this.cursor = rows[rows.length - 1]?.firstCycle ?? 0;
        },
        // Where the view opens: the cycle it was left at; if the engine ran in between, the
        // last fetched instruction; for a program that has already ended, cycle 1.
        placeCursor() {
            const history = getExecutionHistory();
            const last = history[history.length - 1] ?? null;
            if (last !== null && last === lastSeen) return;
            this.cursorToLastFetch();
            if (last !== null && status.execution_index < 0) this.cursor = 1;
        },
        // Program reset → nothing executed yet (step mode).
        onReset() {
            this.version++;
            this.live = false;
            lastSeen = null;
            this.cursor = 0;
            this.$nextTick(() => this.scrollToCursor());
        },
        // Jump back to the first cycle (instruction 1 in IF) and step forward from there.
        cursorToStart() {
            this.live = false;
            this.cursor = 1;
            this.$nextTick(() => this.scrollToCursor());
        },
        isFwdSrc(gr: GridRow, c: number): boolean {
            return this.fwdSrc.has(gr.index + ":" + c);
        },
        isFwdDst(gr: GridRow, c: number): boolean {
            return this.fwdDst.has(gr.index + ":" + c);
        },
        cellTitle(gr: GridRow, c: number): string {
            if (gr.discarded) return this.tr.discarded;
            if (gr.byCycle.get(c)?.held) return this.tr.heldInIf;
            return this.fwdInfo.get(gr.index + ":" + c) ?? "";
        },
        /** Instruction of the wrong path of the branch at `pc`, if the program has one there. */
        wrongPathInstr(pc: string, path: "next" | "target", slot: number, index: number): { asm: string; pc: string } | undefined {
            const target = path === "target" ? getExecutionHistory()[index]?.branchTarget : undefined;
            const from = path === "target" ? target : pc;
            if (from === undefined) return undefined;
            const base = programRows.findIndex((r: any) => Number(r.Address) === Number(from));
            const row: any = base < 0 ? undefined : programRows[base + slot + (path === "next" ? 1 : 0)];
            if (!row) return undefined;
            // same register names as the executed instructions (x29, not t4)
            const asm = String(row.loaded ?? row.user ?? "").replace(/[$\w]+/g, w => this.registerNames.get(w)?.name ?? w);
            return { asm, pc: String(row.Address) };
        },
        scrollRight() {
            const el = this.$refs.scroller as HTMLElement | undefined;
            if (el) el.scrollLeft = el.scrollWidth;
        },
        scrollToCursor() {
            const el = this.$refs.scroller as HTMLElement | undefined;
            if (!el || this.displayMaxCycle <= 0) return;
            const frac = this.cursorCycle / this.displayMaxCycle;
            el.scrollLeft = frac * (el.scrollWidth - el.clientWidth);
        },
        stepCursor(delta: number) {
            const base = this.cursorCycle;
            this.live = false;
            this.cursor = Math.min(Math.max(base + delta, 1), this.reviewMax);
        },
        goLive() {
            this.live = true;
            this.$nextTick(() => this.scrollRight());
        },
        stallTitle(cell: { stallKind?: string; waitFor?: string; readyCycle?: number }): string {
            if (cell.stallKind === "Sys") {
                return cell.waitFor === "ecall"
                    ? `Syscall stall — EX is held by the ecall draining the pipeline (free in cycle ${cell.readyCycle ?? "?"})`
                    : `Syscall stall — the ecall waits until ${cell.waitFor ?? "the older writes"} is written back` +
                          (cell.readyCycle !== undefined ? ` (cycle ${cell.readyCycle})` : "");
            }
            if (cell.stallKind === "Str") {
                if (cell.waitFor === "write port") {
                    return (
                        "Structural stall — register write port busy (an older, longer instruction writes back): held in MEM" +
                        (cell.readyCycle !== undefined ? `, writes back in cycle ${cell.readyCycle}` : "")
                    );
                }
                return cell.readyCycle != null
                    ? `Structural stall — divider busy, free in cycle ${cell.readyCycle}`
                    : "Structural stall";
            }
            if (cell.stallKind === "WAW") {
                return (
                    `WAW stall — write to ${cell.waitFor} kept in order` +
                    (cell.readyCycle != null ? ` (earlier writer commits in cycle ${cell.readyCycle})` : "")
                );
            }
            if (cell.stallKind === "WAR") {
                return `WAR stall — ${cell.waitFor ?? "register"}`;
            }
            if (cell.waitFor) {
                return (
                    `RAW stall — waiting for ${cell.waitFor}` +
                    (cell.readyCycle != null ? ` (ready in cycle ${cell.readyCycle})` : "")
                );
            }
            return "Stall";
        },
        applyPreset(name: string) {
            const p = PRESETS[name];
            if (p) this.config = { ...p };
        },
        /** Another view (e.g. the Schematic's "Ripes" button) saved a configuration. */
        onExternalConfig() {
            const next = { ...DEFAULTS, ...loadCyclesConfig() } as CyclesConfig;
            if (JSON.stringify(next) !== JSON.stringify(this.config)) this.config = next;
        },
        resetConfig() {
            this.config = { ...DEFAULTS };
        },
        /** The language changed here or in the Schematic view. */
        onLang() {
            this.lang = loadUiLang();
        },
        setLang(lang: string) {
            saveUiLang(lang as UiLang);
            this.onLang();
        },
        cellAt(gr: GridRow, cycle: number): any {
            return gr.byCycle.get(cycle);
        },
        stageClass(stage: string): string {
            if (stage === "IF") return "c-if";
            if (stage === "ID") return "c-id";
            if (stage === "EX") return "c-ex";
            if (stage === "DIV") return "c-div";
            if (stage === "MEM") return "c-mem";
            if (stage === "WB") return "c-wb";
            if (stage[0] === "M") return "c-mul";
            if (stage[0] === "A") return "c-fpadd";
            return "";
        },
        showTip(ev: MouseEvent, cell: { stallKind?: string; waitFor?: string; readyCycle?: number }) {
            this.tip = { show: true, text: this.stallTitle(cell), x: ev.clientX, y: ev.clientY };
        },
        moveTip(ev: MouseEvent) {
            if (this.tip.show) {
                this.tip.x = ev.clientX;
                this.tip.y = ev.clientY;
            }
        },
        hideTip() {
            this.tip.show = false;
        },
    },
});
</script>

<template>
    <div class="cyc-view">
        <!-- Toolbar -->
        <div class="cyc-toolbar">
            <button class="cyc-gear" :class="{ active: showConfig }" title="Pipeline configuration" @click="showConfig = !showConfig">
                <font-awesome-icon :icon="['fas', 'gear']" /> Pipeline config
            </button>
            <button class="cyc-gear" :class="{ active: studentMode }" title="Student mode: stalls show which register is awaited and when" @click="studentMode = !studentMode">
                <font-awesome-icon :icon="['fas', 'graduation-cap']" /> Student
            </button>
            <span class="cyc-hint">Recomputes instantly — no re-run needed.</span>
        </div>

        <!-- Configuration panel (the "Set Architecture" knobs) -->
        <div v-if="showConfig" class="cyc-settings">
            <div class="cyc-row">
                <label class="cyc-chk"><input type="checkbox" v-model="config.forwarding" /> Enable forwarding</label>
                <button v-for="(p, name) in presets" :key="name" class="cyc-preset" @click="applyPreset(name)">{{ name }}</button>
                <label class="cyc-sel">
                    {{ tr.language }}
                    <select class="cyc-lang" :value="lang" @change="setLang(($event.target as HTMLSelectElement).value)">
                        <option v-for="l in langs" :key="l" :value="l">{{ langNames[l] }}</option>
                    </select>
                </label>
                <button class="cyc-reset" @click="resetConfig">Reset</button>
            </div>
            <div class="cyc-row">
                <label>FP Add latency</label>
                <input type="number" min="1" max="12" v-model.number="config.fpAddLatency" />
                <label>Multiplier latency</label>
                <input type="number" min="1" max="12" v-model.number="config.mulLatency" />
                <label>Division latency</label>
                <input type="number" min="1" max="40" v-model.number="config.divLatency" />
                <label class="cyc-sel" :title="tr.historyTitle">
                    {{ tr.history }}
                    <input type="number" class="cyc-hist" :min="historyMin" :max="historyMax" step="1000" v-model.number="historyLimit" />
                </label>
            </div>
            <div class="cyc-row">
                <label class="cyc-chk"><input type="checkbox" v-model="config.btb" /> Branch Target Buffer</label>
                <label class="cyc-chk" :class="{ disabled: !isMips }" :title="isMips ? '' : tr.delaySlotTitle">
                    <input type="checkbox" :checked="effectiveDelaySlot" :disabled="!isMips"
                           @change="config.delaySlot = ($event.target as HTMLInputElement).checked" />
                    Delay slot <span v-if="!isMips" class="cyc-muted">{{ tr.mipsOnly }}</span>
                </label>
                <label class="cyc-chk" :title="tr.ecallDrainTitle">
                    <input type="checkbox" v-model="config.ecallDrain" /> {{ tr.ecallDrain }} <span class="cyc-muted">(Ripes)</span>
                </label>
                <label class="cyc-sel" :title="tr.cyclesBranchTitle">
                    {{ tr.cyclesBranch }}
                    <select class="cyc-branch" v-model="config.branchStage">
                        <option value="ID">{{ tr.cyclesBranchID }}</option>
                        <option value="EX">{{ tr.cyclesBranchEX }}</option>
                        <option value="MEM">{{ tr.cyclesBranchMEM }}</option>
                    </select>
                </label>
            </div>
        </div>

        <!-- Empty state -->
        <p v-if="!hasData" class="cyc-empty">
            Run a program (<b>Step</b> or <b>Run</b>) to see the pipeline cycle timeline.
        </p>

        <template v-else>
            <!-- Statistics -->
            <p v-if="!live && !truncated" class="cyc-cap">{{ tr.statsUpTo(cursorCycle) }}</p>
            <div class="cyc-stats">
                <div class="stat"><div class="n">{{ stats.cycles }}</div><div class="l">Cycles</div></div>
                <div class="stat"><div class="n">{{ stats.instructions }}</div><div class="l">Instructions</div></div>
                <div class="stat hi"><div class="n">{{ cpiText }}</div><div class="l">CPI</div></div>
                <div class="stat" title="Distinct instruction addresses executed at least once (dynamic footprint, not the size of the program)"><div class="n">{{ stats.codeSize }}</div><div class="l">Distinct instr. executed</div></div>
                <div class="stat"><div class="n">{{ stats.rawStalls }}</div><div class="l">RAW stalls</div></div>
                <div class="stat"><div class="n">{{ stats.structStalls }}</div><div class="l">Structural stalls</div></div>
                <div class="stat"><div class="n">{{ stats.wawStalls }}</div><div class="l">WAW stalls</div></div>
                <div class="stat"><div class="n">{{ stats.warStalls }}</div><div class="l">WAR stalls</div></div>
                <div class="stat"><div class="n">{{ stats.branchTakenStalls }}</div><div class="l">Branch-taken stalls</div></div>
                <div class="stat"><div class="n">{{ stats.branchMispredStalls }}</div><div class="l">Branch-mispred stalls</div></div>
                <div v-if="config.ecallDrain || stats.syscallStalls" class="stat"><div class="n">{{ stats.syscallStalls }}</div><div class="l">Syscall stalls</div></div>
            </div>

            <!-- Legend -->
            <div class="cyc-legend">
                <span class="lg c-if">IF</span><span class="lg c-id">ID</span><span class="lg c-ex">EX</span>
                <span class="lg c-mul">M*</span><span class="lg c-fpadd">A*</span><span class="lg c-div">DIV</span>
                <span class="lg c-mem">MEM</span><span class="lg c-wb">WB</span><span class="lg c-stall">stall</span>
                <span class="lg lg-fwd">forward</span>
                <span v-if="forwards.length" class="lg-fwdn">{{ tr.forwards(forwards.length) }}</span>
            </div>

            <p class="cyc-cap">{{ tr.cyclesCaption }}</p>
            <p class="cyc-cap cyc-regs-note">{{ tr.cyclesRegsNote }}</p>

            <p v-if="studentMode" class="cyc-student-hint">
                Student mode: each <b>stall</b> shows the register the instruction is waiting for — hover it to see in which cycle that value becomes available.
            </p>
            <p v-if="truncated" class="cyc-trunc">{{ tr.cyclesTruncated(shownInstructions, schedule.rows.length) }}</p>
            <p v-if="historySaturated" class="cyc-trunc">
                {{ tr.historyFull(historyLimit) }}
            </p>

            <!-- Cycle-by-cycle cursor (WinMIPS64-style: advance one clock at a time) -->
            <div class="cyc-cursor">
                <span class="cyc-cursor-lbl">{{ tr.cycleStep }}</span>
                <button class="cyc-cbtn" :disabled="cursorCycle <= 1" title="Back to cycle 1 (IF of instr. 1)" @click="cursorToStart">⏮</button>
                <button class="cyc-cbtn" :disabled="cursorCycle <= 1" title="Previous cycle" @click="stepCursor(-1)">◀</button>
                <span class="cyc-cnow">{{ cursorCycle }} / {{ reviewMax }}</span>
                <button class="cyc-cbtn" :disabled="cursorCycle >= reviewMax" title="Next clock cycle" @click="stepCursor(1)">▶</button>
                <button class="cyc-cbtn cyc-clive" :class="{ active: live }" title="Show the whole timeline" @click="goLive">Live</button>
                <span class="cyc-cursor-hint">{{ tr.cursorHint }}</span>
            </div>

            <!-- Pipeline window: which instruction is in each stage at the cursor cycle -->
            <div class="cyc-pipe">
                <div
                    v-for="b in pipelineBoxes"
                    :key="b.id"
                    class="pbox"
                    :class="['p-' + b.id.toLowerCase(), { occ: !!b.occupant, stl: b.stalled }]"
                >
                    <div class="pstage">{{ b.id }}<span v-if="b.unit" class="punit"> · {{ b.unit }}</span></div>
                    <div class="pocc">{{ b.occupant || '—' }}<span v-if="b.stalled"> · stall</span></div>
                </div>
            </div>

            <!-- Registers in the current cycle -->
            <div v-if="registers.length" class="cyc-regs">
                <span class="cyc-regs-title">{{ tr.regsTitle(cursorCycle) }}</span>
                <div v-for="r in registers" :key="r.reg" class="creg">
                    <span class="rn">{{ r.reg }}<span v-if="r.alias" class="ra"> | {{ r.alias }}</span></span>
                    <span class="rv">{{ r.shown }}</span>
                    <span v-if="r.pending" class="rp" :class="stageClass(r.pending.stage)" :title="tr.regPending(r.pending.stage, r.pending.mnemonic)">{{ r.shownPending }} · {{ r.pending.stage }}</span>
                    <span v-if="r.waiting" class="rw">{{ tr.regWaiting(r.waiting.mnemonic, r.waiting.stage) }}</span>
                </div>
            </div>

            <!-- Instruction × cycle grid -->
            <div class="cyc-scroll" ref="scroller">
                <table class="cyc-grid">
                    <thead>
                        <tr>
                            <th class="cyc-corner">Instruction</th>
                            <th v-for="c in cycleCols" :key="'h' + c" class="cyc-cnum" :class="{ now: c === cursorCycle }">{{ c }}</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr v-for="gr in visibleRows" :key="gr.key" :class="{ 'wrong-path': gr.discarded }">
                            <th class="cyc-asm" :title="gr.discarded ? tr.discarded : ''">{{ gr.asm }}</th>
                            <td v-for="c in cycleCols" :key="gr.key + '-' + c" class="cyc-cell">
                                <template v-if="cellAt(gr, c) && c <= cursorCycle">
                                    <div
                                        v-if="cellAt(gr, c).stalled"
                                        class="stg c-stall"
                                        :class="{ now: c === cursorCycle }"
                                        @mouseenter="showTip($event, cellAt(gr, c))"
                                        @mousemove="moveTip($event)"
                                        @mouseleave="hideTip"
                                    >{{ studentMode && cellAt(gr, c).waitFor ? cellAt(gr, c).waitFor : cellAt(gr, c).stallKind }}</div>
                                    <div v-else class="stg"
                                        :class="[stageClass(cellAt(gr, c).stage), { now: c === cursorCycle, held: cellAt(gr, c).held, 'fwd-src': isFwdSrc(gr, c), 'fwd-dst': isFwdDst(gr, c) }]"
                                        :title="cellTitle(gr, c)"
                                    >{{ cellAt(gr, c).held ? "–" : cellAt(gr, c).stage }}</div>
                                </template>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </template>

        <!-- Floating stall explanation (on hover) -->
        <div v-if="tip.show" class="cyc-tip" :style="{ left: tip.x + 14 + 'px', top: tip.y + 14 + 'px' }">{{ tip.text }}</div>
    </div>
</template>

<style scoped>
.cyc-view { width: 100%; display: flex; flex-direction: column; gap: 8px; }

.cyc-toolbar { display: flex; align-items: center; gap: 10px; }
.cyc-gear {
    display: inline-flex; align-items: center; gap: 6px;
    border: 1px solid rgba(var(--bs-secondary-rgb), 0.45);
    background: rgba(var(--bs-secondary-rgb), 0.12);
    color: rgba(var(--bs-body-color-rgb), 0.9);
    border-radius: 6px; padding: 3px 10px; cursor: pointer; font-size: 0.75rem; font-weight: 600;
}
.cyc-gear:hover, .cyc-gear.active { background: rgba(var(--bs-primary-rgb), 0.15); color: rgba(var(--bs-primary-rgb), 1); }
.cyc-hint { font-size: 0.72rem; color: rgba(var(--bs-body-color-rgb), 0.6); font-style: italic; }

.cyc-settings {
    display: flex; flex-direction: column; gap: 8px; padding: 10px;
    border: 1px solid rgba(var(--bs-secondary-rgb), 0.3); border-radius: 8px;
    background: rgba(var(--bs-secondary-rgb), 0.06);
}
.cyc-row { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; font-size: 0.75rem; }
.cyc-row label { color: rgba(var(--bs-body-color-rgb), 0.85); font-weight: 600; display: inline-flex; align-items: center; gap: 5px; }
.cyc-row input[type="number"] { width: 56px; font-size: 0.75rem; padding: 2px 6px; border-radius: 4px; border: 1px solid rgba(var(--bs-secondary-rgb), 0.4); }
.cyc-row input.cyc-hist { width: 84px; }
.cyc-muted { color: rgba(var(--bs-body-color-rgb), 0.5); }
.cyc-muted i { font-weight: 400; }
.cyc-chk.disabled { opacity: 0.5; cursor: not-allowed; }
.cyc-sel { display: inline-flex; align-items: center; gap: 6px; font-size: 0.75rem; }
.cyc-sel select { font-size: 0.72rem; padding: 1px 4px; border-radius: 4px; }
.cyc-preset, .cyc-reset {
    border: 1px solid rgba(var(--bs-secondary-rgb), 0.4); background: rgba(var(--bs-secondary-rgb), 0.1);
    color: rgba(var(--bs-body-color-rgb), 0.9); border-radius: 4px; padding: 2px 9px; cursor: pointer;
    font-size: 0.72rem; font-weight: 600;
}
.cyc-preset:hover, .cyc-reset:hover { background: rgba(var(--bs-primary-rgb), 0.15); color: rgba(var(--bs-primary-rgb), 1); }
.cyc-reset { margin-left: auto; }

.cyc-empty { font-size: 0.85rem; color: rgba(var(--bs-body-color-rgb), 0.6); padding: 16px 4px; }

.cyc-stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(96px, 1fr)); gap: 6px; }
.stat { padding: 8px 10px; border-radius: 6px; background: rgba(var(--bs-secondary-rgb), 0.08); border: 1px solid rgba(0, 0, 0, 0.1); text-align: center; }
.stat .n { font-size: 1.15rem; font-weight: 800; font-variant-numeric: tabular-nums; color: rgba(var(--bs-body-color-rgb), 1); }
.stat .l { font-size: 0.62rem; text-transform: uppercase; letter-spacing: 0.04em; color: rgba(var(--bs-body-color-rgb), 0.65); margin-top: 2px; }
.stat.hi .n { color: rgba(var(--bs-primary-rgb), 1); }

.cyc-legend { display: flex; flex-wrap: wrap; gap: 5px; align-items: center; }
.lg { font-size: 0.62rem; font-weight: 800; padding: 1px 7px; border-radius: 4px; color: #fff; }
.lg-fwd { font-size: 0.62rem; font-weight: 800; padding: 1px 7px; border-radius: 4px; color: #2e7d32; border-bottom: 3px solid #2e7d32; }
.lg-fwdn { font-size: 0.66rem; color: rgba(var(--bs-body-color-rgb), 0.6); font-style: italic; }

.cyc-trunc { font-size: 0.72rem; color: rgba(var(--bs-body-color-rgb), 0.6); margin: 0; }
.cyc-cap { font-size: 0.72rem; color: rgba(var(--bs-body-color-rgb), 0.6); margin: 0; line-height: 1.4; }

/* Cycle cursor controls */
.cyc-cursor { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
.cyc-cursor-lbl { font-size: 0.72rem; font-weight: 700; color: rgba(var(--bs-body-color-rgb), 0.8); }
.cyc-cbtn {
    border: 1px solid rgba(var(--bs-secondary-rgb), 0.4); background: rgba(var(--bs-secondary-rgb), 0.1);
    color: rgba(var(--bs-body-color-rgb), 0.9); border-radius: 4px; padding: 2px 10px; cursor: pointer;
    font-weight: 700; font-size: 0.8rem; line-height: 1.2;
}
.cyc-cbtn:hover:not(:disabled) { background: rgba(var(--bs-primary-rgb), 0.15); color: rgba(var(--bs-primary-rgb), 1); }
.cyc-cbtn:disabled { opacity: 0.4; cursor: default; }
.cyc-clive.active { background: rgba(var(--bs-primary-rgb), 0.85); color: #fff; border-color: transparent; }
.cyc-cnow { font-variant-numeric: tabular-nums; font-weight: 700; min-width: 56px; text-align: center; font-size: 0.78rem; }
.cyc-cursor-hint { font-size: 0.7rem; color: rgba(var(--bs-body-color-rgb), 0.55); font-style: italic; }
.stg.now { outline: 2px solid rgba(var(--bs-body-color-rgb), 0.85); outline-offset: -2px; filter: brightness(1.1); }
/* Forwarding (bypass) endpoints: green bar at the bottom of the producer (source),
   at the top of the consumer's EX (destination). Hover the cell for details. */
.stg.fwd-src { box-shadow: inset 0 -4px 0 #2e7d32; cursor: help; }
.stg.fwd-dst { box-shadow: inset 0 4px 0 #2e7d32; cursor: help; }
.stg.fwd-src.fwd-dst { box-shadow: inset 0 -4px 0 #2e7d32, inset 0 4px 0 #2e7d32; }
.cyc-cnum.now { color: rgba(var(--bs-primary-rgb), 1); font-weight: 800; }

/* Pipeline window (box row at the cursor cycle) */
.cyc-pipe { display: flex; gap: 6px; }
.pbox { flex: 1; border: 1px solid var(--line, rgba(0,0,0,.12)); border-radius: 8px; overflow: hidden; background: rgba(var(--bs-secondary-rgb), 0.05); opacity: 0.5; transition: opacity 150ms ease; }
.pbox.occ { opacity: 1; }
.pstage { font-size: 0.62rem; font-weight: 800; color: #fff; padding: 3px 7px; letter-spacing: 0.03em; }
.p-if .pstage { background: #FDD835; color: #222; }
.p-id .pstage { background: #26C6DA; color: #08323a; }
.p-ex .pstage { background: #E53935; }
.p-mem .pstage { background: #43A047; }
.p-wb .pstage { background: #D81B60; }
.pocc { font-family: ui-monospace, "Cascadia Code", monospace; font-size: 0.72rem; padding: 5px 7px; color: rgba(var(--bs-body-color-rgb), 0.9); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.pbox.stl .pocc { color: #1E88E5; font-weight: 700; }
.punit { opacity: 0.85; }
.cyc-student-hint {
    font-size: 0.72rem; margin: 0; color: rgba(var(--bs-primary-rgb), 1);
    background: rgba(var(--bs-primary-rgb), 0.08);
    border: 1px solid rgba(var(--bs-primary-rgb), 0.25);
    border-radius: 6px; padding: 6px 9px;
}
.cyc-grid .stg { white-space: nowrap; }
.c-stall { cursor: help; }
.cyc-tip {
    position: fixed; z-index: 1080; pointer-events: none;
    max-width: 260px; padding: 6px 9px; border-radius: 6px;
    background: #0b1020; color: #fff; font-size: 0.72rem; line-height: 1.35;
    box-shadow: 0 4px 14px rgba(0, 0, 0, 0.35);
}

.cyc-scroll { overflow: auto; max-height: 60vh; border: 1px solid rgba(0, 0, 0, 0.1); border-radius: 8px; }
.cyc-grid { border-collapse: collapse; font-family: ui-monospace, "Cascadia Code", monospace; }
.cyc-grid th, .cyc-grid td { border: 1px solid rgba(var(--bs-body-color-rgb), 0.08); }
.cyc-cnum { min-width: 26px; font-size: 0.6rem; font-weight: 700; color: rgba(var(--bs-body-color-rgb), 0.6); text-align: center; position: sticky; top: 0; background: rgba(var(--bs-body-bg-rgb), 1); z-index: 2; }
.cyc-corner { position: sticky; left: 0; top: 0; z-index: 3; background: rgba(var(--bs-body-bg-rgb), 1); font-size: 0.66rem; text-align: left; padding: 3px 8px; color: rgba(var(--bs-body-color-rgb), 0.7); }
.cyc-asm { position: sticky; left: 0; z-index: 1; background: rgba(var(--bs-body-bg-rgb), 1); font-size: 0.68rem; text-align: left; padding: 2px 8px; white-space: nowrap; color: rgba(var(--bs-body-color-rgb), 0.92); }
.cyc-cell { padding: 0; height: 20px; }
.stg { font-size: 0.58rem; font-weight: 800; text-align: center; padding: 2px 1px; color: #fff; }

/* WinMIPS64-style stage colours */
.held { opacity: 0.6; }
.wrong-path .cyc-asm { text-decoration: line-through; font-style: italic; opacity: 0.65; }
.wrong-path .stg { opacity: 0.55; border-style: dashed; }
.cyc-regs { display: flex; flex-wrap: wrap; align-items: center; gap: 6px; font-size: 0.72rem; }
.cyc-regs-title { font-weight: 700; }
.creg { display: inline-flex; align-items: center; gap: 6px; padding: 2px 7px; border: 1px solid rgba(var(--bs-body-color-rgb), 0.18); border-radius: 6px; font-variant-numeric: tabular-nums; }
.creg .rn { font-weight: 700; }
.creg .ra { font-weight: 400; opacity: 0.7; }
.creg .rp { padding: 0 5px; border-radius: 4px; color: #fff; font-weight: 700; }
.creg .rw { font-style: italic; opacity: 0.65; }
.c-if { background: #FDD835; color: #222; }
.c-id { background: #26C6DA; color: #08323a; }
.c-ex { background: #E53935; }
.c-mul { background: #FB8C00; }
.c-fpadd { background: #8E24AA; }
.c-div { background: #6D4C41; }
.c-mem { background: #43A047; }
.c-wb { background: #D81B60; }
.c-stall { background: #1E88E5; }

[data-bs-theme="dark"] {
    .cyc-cnum, .cyc-corner, .cyc-asm { background: #1b1f24; }
}
</style>
