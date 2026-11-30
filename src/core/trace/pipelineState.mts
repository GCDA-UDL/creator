/**
 * State of the pipeline in one clock cycle (UdL extension — T4 "cycle/pipeline timeline").
 *
 * The engine executes whole instructions, so its registers and counters are those of the last
 * instruction fetched. These pure functions say, from the schedule and the traces of the
 * executed instructions, what a pipelined processor holds in a given cycle: the statistics so
 * far, the instruction in each stage and the value of each register.
 *
 * Pure: no DOM, no storage, no engine access. Licence: LGPL-3.0 (same as CREATOR).
 */
import type { DatapathTrace } from "./datapathTrace.mts";
import {
    isZeroReg,
    type PipeCell,
    type PipelineConfig,
    type PipelineSchedule,
    type PipelineStats,
    type PipeRow,
} from "./pipelineModel.mts";

/** Statistics of the cycles up to and including `cycle` (instructions = those written back). */
export function statsAt(s: PipelineSchedule, cycle: number): PipelineStats {
    const done = s.rows.filter(r => r.lastCycle <= cycle);
    const count = (kind: string) => s.stallEvents.filter(e => e.kind === kind && e.cycle <= cycle).length;
    const cycles = Math.min(cycle, s.maxCycle);
    return {
        cycles,
        instructions: done.length,
        cpi: done.length > 0 ? cycles / done.length : 0,
        rawStalls: count("RAW"),
        wawStalls: count("WAW"),
        warStalls: count("WAR"),
        structStalls: count("Str"),
        branchTakenStalls: count("taken"),
        branchMispredStalls: count("mispredicted"),
        syscallStalls: count("Sys"),
        codeSize: new Set(done.map(r => r.instr.pc)).size,
    };
}

/** The stage that holds an instruction in a cell (a stalled one waits in ID unless told otherwise). */
export function stageOf(cell: PipeCell): string {
    return cell.stalled ? (cell.holdStage ?? "ID") : cell.stage;
}

/** Address and stage of every instruction in flight in `cycle`, oldest first. */
export function stagesAt(s: PipelineSchedule, cycle: number): { pc: string; stage: string }[] {
    const out: { pc: string; stage: string }[] = [];
    for (const r of s.rows) {
        if (cycle < r.firstCycle || cycle > r.lastCycle) continue;
        const cell = r.cells.find(c => c.cycle === cycle);
        if (cell) out.push({ pc: r.instr.pc, stage: stageOf(cell) });
    }
    return out;
}

export interface RegisterState {
    reg: string;
    /** Value in the register file in this cycle; `undefined` when it is not known. */
    value: string | undefined;
    /** Newer value already computed, that can be forwarded but is not written yet. */
    pending?: { value: string; stage: string; mnemonic: string };
    /** Instruction in flight that will write the register and has not computed the value yet. */
    waiting?: { mnemonic: string; stage: string };
}

interface RegisterWrite {
    row: PipeRow;
    value: string;
    /** Left by a system call: never forwarded. */
    fromSyscall: boolean;
}

const SYSCALL_RESULTS = /^(x10|x11|a0|a1|\$?v0|\$?v1|\$?2|\$?3|f10|fa0)$/;

/** Writes of each register in program order, and its value before the first one. */
function collectWrites(s: PipelineSchedule, traces: readonly DatapathTrace[]) {
    const initial = new Map<string, string | undefined>();
    const writes = new Map<string, RegisterWrite[]>();
    const known = new Map<string, string>();
    let lastSyscall: PipeRow | undefined;
    const add = (reg: string, row: PipeRow, value: string, fromSyscall: boolean) => {
        const list = writes.get(reg) ?? [];
        list.push({ row, value, fromSyscall });
        writes.set(reg, list);
        known.set(reg, value);
    };

    traces.forEach((t, i) => {
        const row = s.rows[i];
        if (!row) return;
        const operands = t.operands ?? {};
        for (const [role, before] of Object.entries(t.operandValuesBefore ?? {})) {
            const reg = operands[role];
            if (reg === undefined || isZeroReg(reg)) continue;
            const prev = known.get(reg);
            if (prev === before) continue;
            // the trace of a system call does not tell its results: they show up in the next reader
            const fromSyscall = lastSyscall !== undefined && (prev !== undefined || SYSCALL_RESULTS.test(reg));
            if (fromSyscall) {
                if (!initial.has(reg)) initial.set(reg, prev);
                add(reg, lastSyscall as PipeRow, before, true);
            } else {
                if (!initial.has(reg)) initial.set(reg, before);
                known.set(reg, before);
            }
        }
        // without a destination role (MIPS lw, lui…) it is the first operand the model writes
        const role = t.dest ?? Object.keys(operands).find(k => operands[k] === row.instr.writes[0]);
        const dest = role === undefined ? undefined : operands[role];
        const after = role === undefined ? undefined : t.operandValuesAfter?.[role];
        if (dest !== undefined && after !== undefined && !isZeroReg(dest)) {
            if (!initial.has(dest)) initial.set(dest, undefined);
            add(dest, row, after, false);
        }
        if (row.instr.mnemonic === "ecall" || row.instr.mnemonic === "syscall") lastSyscall = row;
    });
    return { initial, writes };
}

/**
 * Registers written by the instructions fetched up to `cycle`, with their value in that cycle.
 * A value is written in WB; with forwarding it is available from the cycle after the stage that
 * computes it (EX or the last stage of the unit; MEM for a load).
 */
export function registersAt(
    s: PipelineSchedule,
    traces: readonly DatapathTrace[],
    cycle: number,
    cfg: Pick<PipelineConfig, "forwarding">,
): RegisterState[] {
    const { initial, writes } = collectWrites(s, traces);
    const out: RegisterState[] = [];
    for (const [reg, list] of writes) {
        const fetched = list.filter(w => w.row.firstCycle <= cycle);
        if (fetched.length === 0) continue;
        const state: RegisterState = { reg, value: initial.get(reg) };
        for (const w of fetched) {
            const { row, value } = w;
            const { mnemonic } = row.instr;
            if (row.lastCycle <= cycle) {
                state.value = value;
            } else if (cfg.forwarding && !w.fromSyscall && row.resultCycle < cycle) {
                state.pending = { value, stage: row.resultStage, mnemonic };
            } else {
                const cell = row.cells.find(c => c.cycle === cycle);
                state.waiting = { mnemonic, stage: cell ? stageOf(cell) : "" };
            }
        }
        out.push(state);
    }
    return out;
}

/** Bit pattern of a floating-point register → number (a single is NaN-boxed in a 64-bit register). */
function floatOf(pattern: bigint, bits: number): number {
    const view = new DataView(new ArrayBuffer(8));
    const boxed = bits === 64 && pattern >> 32n === 0xffffffffn;
    if (bits === 64 && !boxed) {
        view.setBigUint64(0, pattern);
        return view.getFloat64(0);
    }
    view.setUint32(0, Number(pattern & 0xffffffffn));
    return Number(view.getFloat32(0).toPrecision(7)); // the digits a single holds
}

/**
 * Value of a register (unsigned decimal, as the traces carry it) for display: a floating-point
 * number, a signed decimal, or hexadecimal for addresses and other large values.
 */
export function formatRegister(value: string, { bits, float }: { bits: number; float: boolean }): string {
    if (!/^\d+$/.test(value)) return value;
    const raw = BigInt(value);
    if (float) return String(floatOf(raw, bits));
    const size = BigInt(bits);
    const n = raw >= 1n << (size - 1n) && raw < 1n << size ? raw - (1n << size) : raw;
    return n > -4096n && n < 4096n ? n.toString() : "0x" + raw.toString(16);
}
