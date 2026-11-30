/**
 * Pipeline timing model (UdL extension — T4 "cycle/pipeline timeline").
 *
 * CREATOR's engine is a *functional* step-by-step executor with no cycle-accurate
 * pipeline. This module is a PURE, engine-independent, WinMIPS64-style scheduler:
 * given the ordered stream of *actually executed* instructions (each derived from a
 * `DatapathTrace`) plus a pipeline configuration, it synthesises a cycle-by-cycle
 * schedule (instruction × cycle grid) with stalls and aggregate statistics.
 *
 * Núcleo (this version): in-order scalar 5-stage pipeline (IF/ID/EX/MEM/WB),
 * multi-cycle pipelined multiplier (M1..Mn, integer and FP multiply) and FP adder
 * (A1..An), non-pipelined divider (DIV), data forwarding (toggle), RAW and WAW
 * hazards, structural hazard on the divider + single write-back port, Branch Target
 * Buffer, delay slot, and a taken-branch penalty that depends on the stage where the
 * branch is resolved (ID / EX / MEM, predict-not-taken). A branch resolved in ID also
 * needs its operands in ID, one stage before an EX consumer (P&H COD §4.8).
 *
 * It never mutates engine state; it only reads a list of plain `PipeInstr`.
 *
 * Licence: LGPL-3.0 (same as CREATOR).
 */
import type { DatapathTrace } from "./datapathTrace.mts";

/** Functional unit that an instruction exercises. */
export type PipeUnit = "alu" | "mul" | "fpu" | "div";

/** Stall categories drawn on the grid (núcleo). */
export type StallKind = "RAW" | "WAW" | "WAR" | "Str" | "Sys";

/** One executed instruction, normalised for scheduling (ISA-agnostic). */
export interface PipeInstr {
    index: number;
    pc: string;
    asm: string;
    mnemonic: string;
    type: string;
    unit: PipeUnit;
    /** Source register names actually read (zero register excluded). */
    reads: string[];
    /** Destination register names written (empty if none; zero register excluded). */
    writes: string[];
    /**
     * The instruction asserts RegWrite, whatever its destination (a `nop` or a `j` write x0).
     * Only the Ripes-style ecall drain looks at it; `undefined` = it has some `writes`.
     */
    regWrite?: boolean;
    isLoad: boolean;
    isStore: boolean;
    isBranch: boolean;
    branchTaken: boolean;
}

/** Pipeline configuration (the "Set Architecture" knobs). */
export interface PipelineConfig {
    forwarding: boolean;
    fpAddLatency: number; // FP adder pipeline depth (A1..An)
    mulLatency: number; // multiplier pipeline depth (M1..Mn)
    divLatency: number; // divider latency (non-pipelined DIV)
    /** Branch Target Buffer: predict-taken for branches already seen taken. */
    btb?: boolean;
    /** Delay slot: the instruction after a branch always issues (hides 1 penalty cycle). */
    delaySlot?: boolean;
    /**
     * Pipeline stage in which a conditional branch is resolved (predict-not-taken).
     * This sets the taken-branch penalty, following Patterson & Hennessy COD:
     *   - "ID"  → 1 bubble  (the textbook optimized pipeline; resolve in decode), DEFAULT.
     *             WinMIPS64 also charges 1 branch-taken stall.
     *   - "EX"  → 2 bubbles (Ripes RV5S).
     *   - "MEM" → 3 bubbles (the un-optimized base pipeline).
     */
    branchStage?: "ID" | "EX" | "MEM";
    /**
     * Ripes-style system calls: an `ecall` is held in EX until every older
     * instruction still in flight has written its register (Ripes RV5S hazard unit:
     * the syscall handler reads the register file, so outstanding MEM/WB writes
     * must retire first). The unit looks at RegWrite, not at the destination, so writes
     * to x0 (nop, j) count too. Off = the textbook model (the ecall is a plain instruction).
     */
    ecallDrain?: boolean;
}

export const DEFAULT_PIPELINE_CONFIG: PipelineConfig = {
    forwarding: true,
    fpAddLatency: 4,
    mulLatency: 7,
    divLatency: 24,
    btb: false,
    delaySlot: false,
    branchStage: "ID", // P&H COD textbook default: branch resolved in ID → 1-cycle penalty
    ecallDrain: false,
};

/** Ripes "5-Stage RISC-V Processor" (RV32_5S): branch in EX with forwarded operands,
 *  single-cycle EX for every unit, no BTB / delay slot, and the ecall drain. */
export const RIPES_PIPELINE_CONFIG: PipelineConfig = {
    forwarding: true,
    fpAddLatency: 1,
    mulLatency: 1,
    divLatency: 1,
    btb: false,
    delaySlot: false,
    branchStage: "EX",
    ecallDrain: true,
};

export interface PipeCell {
    cycle: number;
    stage: string; // "IF" | "ID" | "EX" | "M1".. | "A1".. | "DIV" | "MEM" | "WB" | "" (stall)
    stalled: boolean;
    stallKind?: StallKind;
    /** For a stall: what the instruction is waiting for (register name or "divider"). */
    waitFor?: string;
    /** For a stall: the cycle in which that value/resource becomes available. */
    readyCycle?: number;
    /**
     * Stage the instruction is held in while stalled: "ID" by default; "EX" for a draining
     * ecall; "MEM" when the single register write port is busy.
     */
    holdStage?: "ID" | "EX" | "MEM";
    /** The instruction waits in IF because the previous one has not left ID. */
    held?: boolean;
}

export interface PipeRow {
    instr: PipeInstr;
    cells: PipeCell[];
    /** Cycle in which it is fetched (it can wait in IF afterwards). */
    firstCycle: number;
    lastCycle: number;
    /** Stage that computes its result and the last cycle it spends there (MEM for a load). */
    resultStage: string;
    resultCycle: number;
}

/**
 * An instruction fetched after a branch and discarded when the branch is resolved. Its own
 * hazards are not modelled. The caller knows the program: slot `k` of path "next" is the
 * instruction at k + 1 places after the branch; of path "target", at k places after its target.
 */
export interface FlushedRow {
    branchIndex: number;
    slot: number;
    path: "next" | "target";
    cells: PipeCell[];
    firstCycle: number;
    lastCycle: number;
}

/** One lost cycle: a stall of some kind or a bubble of a taken / mispredicted branch. */
export interface StallEvent {
    cycle: number;
    kind: StallKind | "taken" | "mispredicted";
}

export interface PipelineStats {
    cycles: number;
    instructions: number;
    cpi: number;
    rawStalls: number;
    wawStalls: number;
    warStalls: number;
    structStalls: number;
    branchTakenStalls: number;
    branchMispredStalls: number;
    /** Cycles spent draining the pipeline before a system call (ecallDrain) — Ripes-style. */
    syscallStalls: number;
    /** Distinct instruction addresses executed (dynamic footprint, not the static program size). */
    codeSize: number;
}

/** A data-forwarding (bypass) edge: a producer's result reused by a later consumer. */
export interface Forward {
    reg: string;
    fromIndex: number; // producing instruction (row index)
    fromCycle: number; // cycle the value leaves the producer (end of EX, or MEM for loads)
    fromStage: string; // "EX" | "M7" | … | "MEM"
    toIndex: number; // consuming instruction
    toCycle: number; // the consumer's EX cycle that receives the bypassed value
    loadUse: boolean; // load→use (the bypass still costs 1 bubble)
}

export interface PipelineSchedule {
    rows: PipeRow[];
    stats: PipelineStats;
    maxCycle: number;
    forwards: Forward[];
    /** Cycle in which the instruction that follows the last row would enter IF. */
    nextIf: number;
    flushed: FlushedRow[];
    stallEvents: StallEvent[];
}

/** True for the architectural zero register across the ISAs CREATOR ships. */
export function isZeroReg(name: string): boolean {
    const n = String(name).trim().toLowerCase();
    return n === "x0" || n === "$zero" || n === "zero" || n === "$0" || n === "r0" || n === "0";
}

/** Register operand keys (RISC-V rd/rs1/rs2, MIPS rs/rt/rd, generic reg1/reg2…). */
const REG_KEY = /^(rd|rs1|rs2|rs3|rs|rt|reg\d+)$/;
const LOAD_RE = /^(l[bhwd]u?|ld|ll|lwl|lwr|lwc\d|ldc\d|fl[wd])$/;
const STORE_RE = /^(s[bhwd]|sc|swl|swr|swc\d|sdc\d|fs[wd])$/;
const BRANCH_RE = /^(b[a-z0-9]*|j|jr|jal|jalr)$/;
const SYSCALL_RE = /^(ecall|scall|syscall)$/;
/** MIPS accumulator instructions: the result lives in HI/LO, not in a general register. */
const MIPS_HILO_RE = /^(mult|multu|madd|maddu|msub|msubu|div|divu)$/;

/**
 * Builds a normalised `PipeInstr` from a per-instruction `DatapathTrace`.
 *
 * ISA-agnostic and signal-independent: CREATOR types many MIPS instructions as
 * "Other" (so the datapath signals are all zero) and names operands generically
 * (reg1/reg2/val), so hazards are derived from the operand roles + the mnemonic:
 *   - load/store/branch are recognised by the mnemonic;
 *   - for everything else the FIRST register operand is the destination and the
 *     rest are sources (the assembly/decode convention is destination-first);
 *   - stores/branches have no destination (all registers are sources);
 *   - MIPS accumulator instructions (`mult`/`div rs, rt`, `mfhi`/`mflo`, `mthi`/`mtlo`)
 *     write or read the pseudo-registers "HI"/"LO", so `mult` → `mflo` is a RAW dependency.
 */
export function buildPipeInstr(trace: DatapathTrace, index: number): PipeInstr {
    const operands: Record<string, string> = trace.operands ?? {};
    const mnemonic = (trace.asm ?? "").trim().split(/\s+/)[0]?.toLowerCase() ?? "";

    // Refine the execution unit: the datapath trace lumps divides under "mul" / "fpu" and
    // every floating-point instruction under "fpu". FP multiply uses the multiplier
    // (M1..Mn), not the FP adder (H&P CA:AQA App. C, WinMIPS64).
    let unit: PipeUnit = (trace.unit as PipeUnit) ?? "alu";
    if (/^f?(div|rem)/.test(mnemonic) || mnemonic.includes("sqrt")) unit = "div";
    else if (/^fmul/.test(mnemonic)) unit = "mul";

    const isLoad = LOAD_RE.test(mnemonic);
    const isStore = STORE_RE.test(mnemonic);
    const isBranch = BRANCH_RE.test(mnemonic);

    // Register operands in decode (assembly) order.
    const regs: string[] = [];
    for (const key of Object.keys(operands)) {
        if (!REG_KEY.test(key)) continue;
        const v = operands[key];
        if (v != null && v !== "") regs.push(String(v));
    }

    let writes: string[] = [];
    let reads: string[] = [];
    // jal rd, …  /  jalr rd, rs1 — the link register is written, the rest are read.
    // (A MIPS `jal label` / `jalr $rs` has no explicit rd operand and stays a plain read.)
    const isLink = /^jalr?$/.test(mnemonic) && regs.length >= (mnemonic === "jal" ? 1 : 2);
    if (isLink) {
        const dest = regs[0] as string;
        if (!isZeroReg(dest)) writes = [dest];
        reads = regs.slice(1).filter(r => !isZeroReg(r));
    } else if (isStore || isBranch) {
        reads = regs.filter(r => !isZeroReg(r));
    } else if (MIPS_HILO_RE.test(mnemonic) && operands.rd === undefined && regs.length > 0) {
        // MIPS `mult $rs, $rt` / `div $rs, $rt`: both operands are read, HI/LO are written.
        // (The three-operand MIPS form and RISC-V `div rd, rs1, rs2` carry an `rd`.)
        reads = regs.filter(r => !isZeroReg(r));
        writes = ["HI", "LO"];
    } else if (/^mf(hi|lo)$/.test(mnemonic) && regs.length === 1) {
        const dest = regs[0] as string;
        if (!isZeroReg(dest)) writes = [dest];
        reads = [mnemonic === "mfhi" ? "HI" : "LO"];
    } else if (/^mt(hi|lo)$/.test(mnemonic) && regs.length === 1) {
        reads = regs.filter(r => !isZeroReg(r));
        writes = [mnemonic === "mthi" ? "HI" : "LO"];
    } else if (regs.length > 0) {
        const dest = regs[0] as string;
        if (!isZeroReg(dest)) writes = [dest];
        reads = regs.slice(1).filter(r => !isZeroReg(r));
    }

    // Any destination register, x0 included (stores, plain branches and ecall have none).
    const regWrite = writes.length > 0 || isLink || (regs.length > 0 && !isStore && !isBranch);

    return {
        index,
        pc: trace.pc,
        asm: trace.asm,
        mnemonic,
        type: trace.type,
        unit,
        reads,
        writes,
        regWrite,
        isLoad,
        isStore,
        isBranch,
        branchTaken: trace.branchTaken === true,
    };
}

/** EX-segment stage labels for an instruction's functional unit. */
function exStages(unit: PipeUnit, cfg: PipelineConfig): string[] {
    switch (unit) {
        case "mul":
            return Array.from({ length: Math.max(1, cfg.mulLatency) }, (_, i) => "M" + (i + 1));
        case "fpu":
            return Array.from({ length: Math.max(1, cfg.fpAddLatency) }, (_, i) => "A" + (i + 1));
        case "div":
            return Array.from({ length: Math.max(1, cfg.divLatency) }, () => "DIV");
        default:
            return ["EX"];
    }
}

/**
 * Instructions fetched behind a branch that stays in ID from `idCycle` to `exStart - 1` and is
 * resolved in `resolveCycle`. The first one waits in IF while the branch is in ID; each of the
 * others is fetched one cycle later and they advance together until they are discarded.
 */
function wrongPath(
    branchIndex: number,
    path: FlushedRow["path"],
    idCycle: number,
    exStart: number,
    resolveCycle: number,
): FlushedRow[] {
    const out: FlushedRow[] = [];
    for (let slot = 0; ; slot++) {
        const fetch = slot === 0 ? idCycle : exStart - 1 + slot;
        if (fetch > resolveCycle) return out;
        const leavesIf = exStart + slot; // cycle in which it would enter ID
        const cells: PipeCell[] = [];
        for (let c = fetch; c <= resolveCycle; c++) {
            if (c < leavesIf) cells.push({ cycle: c, stage: "IF", stalled: false, ...(c > fetch ? { held: true } : {}) });
            else cells.push({ cycle: c, stage: c === leavesIf ? "ID" : "EX", stalled: false });
        }
        out.push({ branchIndex, slot, path, cells, firstCycle: fetch, lastCycle: resolveCycle });
    }
}

/**
 * Schedules an ordered instruction stream through the pipeline and returns the
 * cycle grid + statistics. In-order scalar, WinMIPS64-style (see module header).
 */
export function schedulePipeline(
    instrs: PipeInstr[],
    cfg: PipelineConfig,
): PipelineSchedule {
    const rows: PipeRow[] = [];
    const flushed: FlushedRow[] = [];
    const stallEvents: StallEvent[] = [];
    const lose = (kind: StallEvent["kind"], from: number, to: number) => {
        for (let cycle = from; cycle < to; cycle++) stallEvents.push({ cycle, kind });
    };
    const regReady = new Map<string, number>(); // earliest cycle a consumer's EX can use the value
    const pendingWrite = new Map<string, number>(); // last writer's WB cycle per register (for WAW)
    let zeroWriteWb = 0; // WB cycle of the youngest instruction that writes x0 (ecall drain only)
    const forwards: Forward[] = [];
    // latest writer per register, for detecting bypass (forwarding) edges
    const lastWriter = new Map<string, { index: number; fromCycle: number; fromStage: string; wbCycle: number }>();
    const wbBusy = new Set<number>();
    const btbSet = new Set<string>(); // branch PCs seen taken (Branch Target Buffer)
    const pcs = new Set<string>();
    let divFreeAt = 0;
    let exBusyUntil = 0; // last cycle EX is held by a draining syscall (in-order: nobody enters EX before)
    let syscallStalls = 0;
    let nextIf = 1; // last cycle of the next instruction in IF (it enters ID in the following one)
    let nextFetch = 1; // cycle in which it is fetched: earlier when it has to wait in IF
    let maxCycle = 0;
    let rawStalls = 0;
    let wawStalls = 0;
    let warStalls = 0; // not produced by an in-order single-issue pipeline; kept for parity
    let structStalls = 0;
    let branchTakenStalls = 0;
    let branchMispredStalls = 0;

    for (const instr of instrs) {
        pcs.add(instr.pc);
        const fetchCycle = nextFetch;
        const ifCycle = nextIf;
        const idCycle = ifCycle + 1;
        let exStart = idCycle + 1;
        let stallKind: StallKind | undefined;
        let waitFor: string | undefined;
        let readyCycle: number | undefined;

        // RAW hazard: wait until the latest-ready source operand is available.
        // `regReady` is the first cycle in which a consumer's EX can use the value. A branch
        // or jump resolved in ID compares (or computes its target from) its operands one stage
        // earlier: with forwarding, the value EX could use in cycle r reaches the ID comparator
        // in that same cycle r, so this instruction's EX cannot start before r + 1 (P&H COD
        // §4.8: one stall after a dependent ALU op, two after a dependent load). Without
        // forwarding the register file is read in ID during the producer's WB cycle for both
        // uses, so nothing changes.
        const idUse = instr.isBranch && cfg.forwarding && (cfg.branchStage ?? "ID") === "ID";
        let rawReady = exStart;
        let rawReg: string | undefined;
        for (const r of instr.reads) {
            const base = regReady.get(r);
            if (base === undefined) continue;
            const ready = idUse ? base + 1 : base;
            if (ready > rawReady) {
                rawReady = ready;
                rawReg = r;
            }
        }
        if (rawReady > exStart) {
            rawStalls += rawReady - exStart;
            lose("RAW", exStart, rawReady);
            exStart = rawReady;
            stallKind = "RAW";
            waitFor = rawReg;
            readyCycle = idUse ? rawReady - 1 : rawReady; // the cycle the value itself is available
        }
        // EX still held by an older draining syscall (ecallDrain): wait in ID.
        if (exBusyUntil >= exStart) {
            syscallStalls += exBusyUntil + 1 - exStart;
            lose("Sys", exStart, exBusyUntil + 1);
            exStart = exBusyUntil + 1;
            stallKind = "Sys";
            waitFor = "ecall";
            readyCycle = exStart;
        }
        // Structural hazard: non-pipelined divider busy.
        if (instr.unit === "div" && divFreeAt > exStart) {
            structStalls += divFreeAt - exStart;
            lose("Str", exStart, divFreeAt);
            exStart = divFreeAt;
            stallKind = "Str";
            waitFor = "divider";
            readyCycle = divFreeAt;
        }

        const stages = exStages(instr.unit, cfg);
        const lat = stages.length;

        // WAW hazard: keep write-back in program order when a later (shorter) op
        // would otherwise commit before an earlier in-flight writer of the same reg.
        for (const w of instr.writes) {
            const prev = pendingWrite.get(w);
            if (prev == null) continue;
            const minExStart = prev - lat; // so this WB (exStart+lat+1) > prev
            if (minExStart > exStart) {
                wawStalls += minExStart - exStart;
                lose("WAW", exStart, minExStart);
                exStart = minExStart;
                stallKind = "WAW";
                waitFor = w;
                readyCycle = prev;
            }
        }

        let exEnd = exStart + lat - 1;
        if (instr.unit === "div") divFreeAt = exEnd + 1;

        // Ripes-style ecall: hold it in EX until every in-flight register write has
        // retired (an older writer whose WB is at/after our EX is still in MEM/WB).
        let sysWait: { reg: string; wb: number } | undefined;
        if (cfg.ecallDrain && SYSCALL_RE.test(instr.mnemonic)) {
            for (const [reg, wb] of pendingWrite) {
                if (wb >= exStart && (!sysWait || wb > sysWait.wb)) sysWait = { reg, wb };
            }
            if (zeroWriteWb >= exStart && (!sysWait || zeroWriteWb > sysWait.wb)) {
                sysWait = { reg: "x0", wb: zeroWriteWb };
            }
            if (sysWait) {
                const held = sysWait.wb + 1 - exStart; // cycles EX is held beyond its own
                syscallStalls += held;
                lose("Sys", exEnd + 1, exEnd + held + 1);
                exEnd += held;
                exBusyUntil = exEnd;
            }
        }

        const memCycle = exEnd + 1;
        let wbCycle = memCycle + 1;
        while (wbBusy.has(wbCycle)) {
            structStalls += 1;
            lose("Str", wbCycle, wbCycle + 1);
            wbCycle += 1;
        }
        wbBusy.add(wbCycle);

        // Make written values available to later instructions.
        for (const w of instr.writes) {
            const ready = cfg.forwarding
                ? instr.isLoad
                    ? memCycle + 1 // load result forwards from MEM
                    : exEnd + 1 // ALU/FU result forwards from end of EX
                : wbCycle + 1; // no forwarding: read after WB
            // keep the latest writer's readiness
            const prev = regReady.get(w);
            regReady.set(w, prev != null ? Math.max(prev, ready) : ready);
            pendingWrite.set(w, wbCycle);
        }
        if (instr.regWrite && instr.writes.length === 0) zeroWriteWb = wbCycle;

        // Forwarding (bypass) edges: a still-in-flight producer feeds this EX, so the
        // value is taken from the pipeline (not the register file). Detected against the
        // PREVIOUS writers (before recording this instruction's own writes below).
        if (cfg.forwarding) {
            for (const r of instr.reads) {
                const w = lastWriter.get(r);
                if (w && w.index !== instr.index && w.wbCycle >= exStart) {
                    forwards.push({
                        reg: r,
                        fromIndex: w.index, fromCycle: w.fromCycle, fromStage: w.fromStage,
                        toIndex: instr.index, toCycle: exStart,
                        loadUse: w.fromStage === "MEM",
                    });
                }
            }
        }
        for (const w of instr.writes) {
            lastWriter.set(w, {
                index: instr.index,
                fromCycle: instr.isLoad ? memCycle : exEnd,
                fromStage: instr.isLoad ? "MEM" : stages[stages.length - 1],
                wbCycle,
            });
        }

        // Build the row cells.
        const cells: PipeCell[] = [{ cycle: fetchCycle, stage: "IF", stalled: false }];
        for (let c = fetchCycle + 1; c <= ifCycle; c++) {
            cells.push({ cycle: c, stage: "IF", stalled: false, held: true });
        }
        cells.push({ cycle: idCycle, stage: "ID", stalled: false });
        for (let c = idCycle + 1; c < exStart; c++) {
            cells.push({ cycle: c, stage: "", stalled: true, stallKind: stallKind ?? "RAW", waitFor, readyCycle });
        }
        for (let i = 0; i < lat; i++) {
            cells.push({ cycle: exStart + i, stage: stages[i], stalled: false });
        }
        if (sysWait) {
            // the ecall sits in EX while the older writers drain (Ripes draws these as "-")
            for (let c = exStart + lat; c <= exEnd; c++) {
                cells.push({ cycle: c, stage: "", stalled: true, stallKind: "Sys", waitFor: sysWait.reg, readyCycle: sysWait.wb + 1, holdStage: "EX" });
            }
        }
        cells.push({ cycle: memCycle, stage: "MEM", stalled: false });
        // the single write port is taken by an older long-latency instruction: held in MEM
        for (let c = memCycle + 1; c < wbCycle; c++) {
            cells.push({ cycle: c, stage: "", stalled: true, stallKind: "Str", waitFor: "write port", readyCycle: wbCycle, holdStage: "MEM" });
        }
        cells.push({ cycle: wbCycle, stage: "WB", stalled: false });

        rows.push({
            instr,
            cells,
            firstCycle: fetchCycle,
            lastCycle: wbCycle,
            resultStage: instr.isLoad ? "MEM" : (stages[stages.length - 1] ?? "EX"),
            resultCycle: instr.isLoad ? memCycle : exEnd,
        });
        maxCycle = Math.max(maxCycle, wbCycle);

        // Next fetch: propagate stalls upstream (younger instr waits in IF while
        // this one stalls in ID), then apply the branch penalty (resolved in EX).
        let nf = Math.max(ifCycle + 1, exStart - 1);
        nextFetch = idCycle; // IF is free as soon as this instruction enters ID
        if (instr.isBranch) {
            // taken-branch penalty = stage where the branch is resolved (predict-not-taken):
            // ID→1, EX→2, MEM→3 (P&H COD). Default "ID" = 1, the textbook optimized pipeline.
            const basePenalty = cfg.branchStage === "MEM" ? 3 : cfg.branchStage === "EX" ? 2 : 1;
            const predicted = !!cfg.btb && btbSet.has(instr.pc);
            let penalty = 0;
            let mispred = false;
            if (instr.branchTaken) {
                penalty = predicted ? 0 : basePenalty; // BTB correct-taken = 0; else flush
                btbSet.add(instr.pc);
            } else if (predicted) {
                penalty = basePenalty; // predicted taken but fell through → misprediction
                mispred = true;
            }
            if (cfg.delaySlot && penalty > 0) penalty -= 1; // delay slot hides one bubble
            if (penalty > 0) {
                if (mispred) branchMispredStalls += penalty;
                else branchTakenStalls += penalty;
                lose(mispred ? "mispredicted" : "taken", nf, nf + penalty);
                nf += penalty;
                nextFetch = nf; // the right path is fetched once the branch is resolved
                // The instructions of the wrong path follow the branch until then. (Nothing is drawn with
                // a delay slot: the engine does not execute it, so its place in the stream is empty.)
                if (!cfg.delaySlot) {
                    flushed.push(...wrongPath(instr.index, mispred ? "target" : "next", idCycle, exStart, nf - 1));
                }
            }
        }
        nextIf = nf;
    }

    const instructions = instrs.length;
    const cycles = maxCycle;
    const stats: PipelineStats = {
        cycles,
        instructions,
        cpi: instructions > 0 ? cycles / instructions : 0,
        rawStalls,
        wawStalls,
        warStalls,
        structStalls,
        branchTakenStalls,
        branchMispredStalls,
        syscallStalls,
        codeSize: pcs.size,
    };
    return { rows, stats, maxCycle, forwards, nextIf: nextFetch, flushed, stallEvents };
}
