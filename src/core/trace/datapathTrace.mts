/**
 * Datapath trace (UdL extension — T3 "visual Von Neumann / RISC-V datapath").
 *
 * Produces a structured, per-instruction trace of micro-operations and control
 * signals that a UI (DatapathView.vue) can animate, mimicking the KIT Von Neumann
 * datapath but for the *implemented* RISC-V ISA.
 *
 * Design constraints (see creator_riscv_udl_plan/03_visual_von_neumann_design.md):
 *  - Pure, side-effect-free builders: this module does NOT touch the execution
 *    engine. The engine (executor.mjs) only needs to call `buildDatapathTrace()`
 *    with data it already has, and `emitDatapathTrace()` to publish it.
 *  - Functional view, NOT a temporal/pipeline model (that is the T4 module).
 *
 * What the trace must let a student see, step by step (EC2 review, 2026-11-13):
 *  - format, stages and control signals follow the MNEMONIC (P&H COD ch. 4), not
 *    CREATOR's coarse instruction categories: `addi` is I-type with ALUSrc = 1, `sw`
 *    is S-type, loads/stores go through MEM, stores and branches have no write-back;
 *  - source operand values are the ones read BEFORE the instruction executed
 *    (`addi t0, t0, 1` shows rs1 = old value, rd = new value);
 *  - the "how": effective address and datum of a memory access, next PC, branch
 *    target and condition, and RTL micro-operations carrying those values.
 *
 * Licence: LGPL-3.0 (same as CREATOR).
 */

import { coreEvents } from "../events.mts";
// Read-only access to register/PC state for runtime operand values (never mutated).
import { REGISTERS, getPC } from "../core.mjs";
import { crex_findReg } from "../register/registerLookup.mjs";

/** Conceptual datapath stages (functional view). */
export type Stage = "IF" | "ID" | "EX" | "MEM" | "WB";

/** RISC-V base instruction formats (drive the control-signal mapping). */
export type RvFormat = "R" | "I" | "S" | "B" | "U" | "J" | "SYS" | "UNKNOWN";

/** A read/written datapath element (register, memory, immediate, PC, CSR). */
export interface DataRef {
    kind: "reg" | "mem" | "imm" | "pc" | "csr";
    /** Symbolic id, e.g. "x1"/"ra", a hex address, "imm", "pc". */
    id: string;
    /** Hex string value, when known. */
    value?: string;
}

/** One micro-operation within an instruction (RTL-level, didactic). */
export interface MicroOp {
    stage: Stage;
    /** Human-readable RTL, e.g. "Reg[x5] ← ALU". */
    rtl: string;
    reads?: DataRef[];
    writes?: DataRef[];
    /** Active control signals for this micro-op (RegWrite, ALUSrc, MemRead…). */
    signals?: Record<string, 0 | 1 | number | string>;
    /** Animated bus segments (from → to) with the value travelling. */
    buses?: { from: string; to: string; value?: string }[];
}

/** Full per-instruction datapath trace consumed by the UI. */
export interface DatapathTrace {
    /** Program counter of the instruction (hex). */
    pc: string;
    /** Raw machine code (hex). */
    instructionHex: string;
    /** Disassembled assembly text. */
    asm: string;
    /** Instruction category (matches stats.mts types). */
    type: string;
    /** Decoded base format (R/I/S/B/U/J…), derived from the mnemonic. */
    format: RvFormat;
    /** Ordered micro-operations (IF → … → WB). */
    microops: MicroOp[];
    /** For branches/jumps: whether the branch was taken. */
    branchTaken?: boolean;
    /** Exception/trap raised by the instruction, if any. */
    exception?: string;
    /** Active control signals for the instruction (RegWrite, ALUSrc, …), P&H style. */
    signals?: Record<string, number | string>;
    /** Named operands by role for display, e.g. { rd: "x14", rs1: "x5", imm: "10" }. */
    operands?: Record<string, string>;
    /**
     * Register operand values by role as the datapath used them: source roles hold
     * the value read BEFORE executing, the destination role the value written back.
     */
    operandValues?: Record<string, string>;
    /** Register operand values read BEFORE / AFTER executing (by role), when known. */
    operandValuesBefore?: Record<string, string>;
    operandValuesAfter?: Record<string, string>;
    /** Role of the destination register operand (rd, or rt on MIPS), if one is written. */
    dest?: string;
    /** PC after the instruction (hex). */
    nextPc?: string;
    /** Effective address of a load/store (hex) and the datum read/written (decimal). */
    memAddress?: string;
    memValue?: string;
    /** Value at the ALU output: the result for ALU ops (decimal), the address for loads/stores (hex). */
    aluResult?: string;
    /** Branch/jump target (hex) and the evaluated branch condition (conditional branches). */
    branchTarget?: string;
    cond?: boolean;
    /** Execution unit the instruction uses (drives which EX block lights up). */
    unit?: "alu" | "mul" | "fpu";
    /** ISA extensions available in the loaded architecture (I, M, F, D, …). */
    extensions?: string[];
}

/** Event name emitted on the shared `coreEvents` bus for each instruction. */
export const DATAPATH_TRACE_EVENT = "datapath-trace" as const;

/**
 * Default control-signal template per RISC-V format (illustrative). Kept for
 * compatibility; the trace now carries the P&H signals derived from the mnemonic
 * (`deriveControlSignals`), which is what the UI must use.
 */
export const signalMap: Record<RvFormat, Record<string, 0 | 1>> = {
    R: { RegWrite: 1, ALUSrc: 0, MemRead: 0, MemWrite: 0, Branch: 0, MemToReg: 0 },
    I: { RegWrite: 1, ALUSrc: 1, MemRead: 0, MemWrite: 0, Branch: 0, MemToReg: 0 },
    S: { RegWrite: 0, ALUSrc: 1, MemRead: 0, MemWrite: 1, Branch: 0, MemToReg: 0 },
    B: { RegWrite: 0, ALUSrc: 0, MemRead: 0, MemWrite: 0, Branch: 1, MemToReg: 0 },
    U: { RegWrite: 1, ALUSrc: 1, MemRead: 0, MemWrite: 0, Branch: 0, MemToReg: 0 },
    J: { RegWrite: 1, ALUSrc: 0, MemRead: 0, MemWrite: 0, Branch: 1, MemToReg: 0 },
    SYS: { RegWrite: 0, ALUSrc: 0, MemRead: 0, MemWrite: 0, Branch: 0, MemToReg: 0 },
    UNKNOWN: { RegWrite: 0, ALUSrc: 0, MemRead: 0, MemWrite: 0, Branch: 0, MemToReg: 0 },
};

/** Maps a CREATOR instruction category (stats type) to a base RISC-V format (coarse fallback). */
export function formatFromType(type: string): RvFormat {
    switch (type) {
        case "Arithmetic integer":
        case "Arithmetic floating point":
        case "Logic":
        case "Comparison":
        case "Transfer between registers":
            return "R";
        case "Memory access":
            return "I"; // refined to "S" for stores by the caller
        case "Conditional bifurcation":
            return "B";
        case "Unconditional bifurcation":
        case "Function call":
            return "J";
        case "Control":
        case "Syscall":
        case "I/O":
            return "SYS";
        default:
            return "UNKNOWN";
    }
}

/** The canonical Patterson & Hennessy single-cycle control signals. */
export interface ControlSignals {
    RegWrite: 0 | 1;
    ALUSrc: 0 | 1;
    MemRead: 0 | 1;
    MemWrite: 0 | 1;
    MemToReg: 0 | 1;
    Branch: 0 | 1;
}

const C_SYS = /^(ecall|ebreak|fence|csr|wfi|mret|sret|uret|nop)/;
const C_LOAD = /^(l[bhwd]u?|lwu|ld|lr\.?|fl[wd])$/;
const C_STORE = /^(s[bhwd]|sd|sc\.?|fs[wd])$/;
const C_JUMP = /^(jal|jalr|j|jr|ret|call|tail)$/;
const C_JAL = /^(jal|j|call|tail)$/;
const C_JALR = /^(jalr|jr|ret)$/;
const C_BRANCH = /^b(eq|ne|lt|ge|ltu|geu|eqz|nez|lez|gez|ltz|gtz|gt|le|gtu|leu)?$/;
const C_UPPER = /^(lui|auipc)$/;
const C_IIMM = /^(addi|addiw|andi|ori|xori|slti|sltiu|slli|srli|srai|slliw|srliw|sraiw|li|mv|not|seqz|snez|sltz|sgtz)$/;
const C_MIPS_IIMM = /^(addi|addiu|andi|ori|xori|slti|sltiu|lui)$/;

const mnemonicOf = (asm: string): string => (asm ?? "").trim().split(/\s+/)[0]?.toLowerCase() ?? "";

/**
 * Derives the canonical P&H control signals for an instruction from its MNEMONIC,
 * independent of CREATOR's (coarse) instruction-type categories — which classify e.g.
 * `addi` as "Arithmetic integer" → R-format → ALUSrc=0, contradicting the textbook
 * (addi is I-type, the immediate feeds the ALU → ALUSrc=1). This keeps the datapath
 * faithful to Patterson & Hennessy COD ch.4.
 */
export function deriveControlSignals(asm: string): ControlSignals {
    const m = mnemonicOf(asm);
    const z: ControlSignals = { RegWrite: 0, ALUSrc: 0, MemRead: 0, MemWrite: 0, MemToReg: 0, Branch: 0 };
    if (m === "" || C_SYS.test(m)) return z;
    if (C_LOAD.test(m)) return { RegWrite: 1, ALUSrc: 1, MemRead: 1, MemWrite: 0, MemToReg: 1, Branch: 0 };
    if (C_STORE.test(m)) return { RegWrite: 0, ALUSrc: 1, MemRead: 0, MemWrite: 1, MemToReg: 0, Branch: 0 };
    if (C_JUMP.test(m)) return { RegWrite: 1, ALUSrc: 0, MemRead: 0, MemWrite: 0, MemToReg: 0, Branch: 1 };
    if (C_BRANCH.test(m)) return { RegWrite: 0, ALUSrc: 0, MemRead: 0, MemWrite: 0, MemToReg: 0, Branch: 1 };
    if (C_UPPER.test(m) || C_IIMM.test(m)) return { RegWrite: 1, ALUSrc: 1, MemRead: 0, MemWrite: 0, MemToReg: 0, Branch: 0 };
    // default: R-type / FP arithmetic (operands are registers → ALUSrc=0)
    return { RegWrite: 1, ALUSrc: 0, MemRead: 0, MemWrite: 0, MemToReg: 0, Branch: 0 };
}

/**
 * Instruction format derived from the MNEMONIC (the decoder emits base instructions,
 * pseudo-instructions are already expanded). RISC-V: R/I/S/B/U/J/SYS; MIPS (plugin
 * "mips"): R/I/J. Unknown mnemonics fall back to R (register-register).
 */
export function formatFromMnemonic(asm: string, plugin?: string): RvFormat {
    const m = mnemonicOf(asm);
    if (m === "") return "UNKNOWN";
    if (C_SYS.test(m)) return "SYS";
    if ((plugin ?? "").toLowerCase() === "mips") {
        if (/^(j|jal)$/.test(m)) return "J";
        if (C_LOAD.test(m) || C_STORE.test(m) || C_BRANCH.test(m) || C_MIPS_IIMM.test(m)) return "I";
        return "R";
    }
    if (C_LOAD.test(m)) return "I";
    if (C_STORE.test(m)) return "S";
    if (C_BRANCH.test(m)) return "B";
    if (C_JAL.test(m)) return "J";
    if (C_JALR.test(m)) return "I";
    if (C_UPPER.test(m)) return "U";
    if (C_IIMM.test(m)) return "I";
    return "R";
}

/** A decoded operand field as the engine passes it (name/type/value). */
export interface TraceField {
    name?: string;
    type?: string;
    value?: unknown;
}

/** Minimal data the engine passes in (all already available in executor.mjs). */
export interface TraceInput {
    pc: bigint | string;
    instructionHex: string;
    asm: string;
    type: string;
    /** Optional explicit format; otherwise derived from the mnemonic (then from `type`). */
    format?: RvFormat;
    reads?: DataRef[];
    writes?: DataRef[];
    branchTaken?: boolean;
    exception?: string;
    /** Decoded named fields from the engine (name/type/value). */
    fields?: TraceField[];
    /** ISA extensions available in the loaded architecture (I, M, F, D, …). */
    extensions?: string[];
    /** Architecture plugin (riscv, mips…): selects the format family and operand roles. */
    plugin?: string;
    /** Word size in bits (addresses/values are masked to it); default 32. */
    wordSize?: number;
    /** Register operand values (by role) read BEFORE executing the instruction. */
    valuesBefore?: Record<string, string>;
    /** Register operand values (by role) read AFTER executing the instruction. */
    valuesAfter?: Record<string, string>;
    /** PC after the instruction executed. */
    nextPc?: bigint | string;
}

/** Derives which execution unit an instruction exercises (ALU / multiplier / FPU). */
function unitFor(type: string, asm: string): "alu" | "mul" | "fpu" {
    if (type.includes("floating point")) return "fpu";
    const mnemonic = mnemonicOf(asm);
    if (/^(mul|mulh|mulhsu|mulhu|div|divu|rem|remu)/.test(mnemonic)) return "mul";
    return "alu";
}

const toHex = (v: bigint | string): string => (typeof v === "bigint" ? "0x" + v.toString(16) : v);

const REG_FIELD_TYPES = ["INT-Reg", "Ctrl-Reg", "SFP-Reg", "DFP-Reg"];

/**
 * Builds a { role: rendered } operand map (rd/rs1/rs2/imm) from decoded fields.
 * The engine already decodes register operands to their ISA name (e.g. "x0",
 * "t0", "$5"), so the decoded value is shown verbatim.
 */
function buildOperands(fields?: TraceField[]): Record<string, string> {
    const out: Record<string, string> = {};
    for (const f of fields ?? []) {
        if (!f.name) continue;
        out[f.name] = String(f.value);
    }
    return out;
}

/** Reads the current value held in a register by its ISA name (read-only, never throws). */
function regValue(lookupName: string): string | undefined {
    try {
        const r = crex_findReg(lookupName);
        if (!r.match) return undefined;
        const raw = (REGISTERS as unknown as { registers: { value: unknown }[] }[])[r.indexComp].registers[r.indexElem].value;
        return raw === undefined || raw === null ? undefined : String(raw);
    } catch {
        return undefined;
    }
}

/**
 * Reads the CURRENT value of every register operand (by role: rd/rs1/rs2/rs/rt…).
 * The engine calls it right before executing (values that enter the datapath) and
 * right after (values written back). Read-only; never throws.
 */
export function snapshotOperandValues(fields?: TraceField[]): Record<string, string> {
    const out: Record<string, string> = {};
    for (const f of fields ?? []) {
        if (!f.name) continue;
        if (!REG_FIELD_TYPES.includes(f.type ?? "")) continue;
        // The decoded value is already the register name (e.g. "x0", "t0").
        const v = regValue(String(f.value));
        if (v !== undefined) out[f.name] = v;
    }
    return out;
}

/** Parses a decimal/hex string (or bigint) into a bigint; undefined when not numeric. */
function toBig(v: unknown): bigint | undefined {
    if (typeof v === "bigint") return v;
    if (typeof v === "number" && Number.isFinite(v)) return BigInt(Math.trunc(v));
    if (typeof v !== "string") return undefined;
    const s = v.trim();
    if (!/^[-+]?(0x[0-9a-f]+|\d+)$/i.test(s)) return undefined;
    try {
        return BigInt(s);
    } catch {
        return undefined;
    }
}

/** Two's-complement value of a `wordSize`-bit pattern. */
function toSigned(v: bigint, wordSize: number): bigint {
    return BigInt.asIntN(wordSize, v);
}

/** Outcome of a two-operand conditional branch from its operand values; undefined if not one of them. */
function branchCondition(m: string, a: bigint, b: bigint, wordSize: number): boolean | undefined {
    const ua = BigInt.asUintN(wordSize, a);
    const ub = BigInt.asUintN(wordSize, b);
    const sa = toSigned(a, wordSize);
    const sb = toSigned(b, wordSize);
    switch (m) {
        case "beq":
            return ua === ub;
        case "bne":
            return ua !== ub;
        case "blt":
            return sa < sb;
        case "bge":
            return sa >= sb;
        case "bltu":
            return ua < ub;
        case "bgeu":
            return ua >= ub;
        default:
            return undefined;
    }
}

/** Masks to the word size and formats as "0x…" (lower case, no padding). */
function hexWord(v: bigint, wordSize: number): string {
    const mask = (1n << BigInt(wordSize)) - 1n;
    return "0x" + (v & mask).toString(16);
}

/** For the RTL texts: small values in decimal, large ones (addresses, two's-complement negatives) in hex. */
function fmtNum(v: string | undefined): string {
    if (v === undefined) return "?";
    if (!/^\d+$/.test(v)) return v;
    const n = BigInt(v);
    return n < 4096n ? v : "0x" + n.toString(16);
}

/** Immediate operand of the instruction (decimal string from the decoder), if any. */
function immOf(operands: Record<string, string>): bigint | undefined {
    for (const k of ["imm", "offset", "inm"]) {
        const v = toBig(operands[k]);
        if (v !== undefined) return v;
    }
    return undefined;
}

/**
 * Builds a DatapathTrace from the data available at fetch-decode-execute time.
 * Format, stages and control signals come from the mnemonic; operand values from
 * the pre/post snapshots when the engine provides them (otherwise read now).
 */
export function buildDatapathTrace(input: TraceInput): DatapathTrace {
    const asm = input.asm ?? "";
    const m = mnemonicOf(asm);
    const plugin = (input.plugin ?? "").toLowerCase();
    const isMips = plugin === "mips";
    const wordSize = input.wordSize ?? 32;
    const format: RvFormat = input.format ?? (m ? formatFromMnemonic(asm, plugin) : formatFromType(input.type));
    const sig = deriveControlSignals(asm);
    const signals: Record<string, number | string> = { ...sig };
    const pcBig = toBig(input.pc);
    const pc = toHex(input.pc);
    const operands = buildOperands(input.fields);
    const isLoad = C_LOAD.test(m);
    const isStore = C_STORE.test(m);
    const isBranch = C_BRANCH.test(m);
    const isJal = C_JAL.test(m);
    const isJalr = C_JALR.test(m);
    const isSys = m === "" || C_SYS.test(m);
    const isUpper = C_UPPER.test(m);

    // ---- operand values: sources BEFORE, destination AFTER --------------------------
    const before = input.valuesBefore;
    const after = input.valuesAfter ?? (before === undefined ? snapshotOperandValues(input.fields) : undefined);
    let destRole: string | undefined;
    if (sig.RegWrite) {
        if (operands.rd !== undefined) destRole = "rd";
        else if (operands.rt !== undefined) destRole = "rt"; // MIPS I-type / loads write rt
    }
    const operandValues: Record<string, string> = { ...(before ?? after ?? {}) };
    if (destRole !== undefined && after?.[destRole] !== undefined) operandValues[destRole] = after[destRole];

    // ---- next PC, branch target and condition ---------------------------------------
    const nextBig = input.nextPc !== undefined ? toBig(input.nextPc) : (() => {
        try {
            return BigInt(getPC());
        } catch {
            return undefined;
        }
    })();
    const nextPc = nextBig !== undefined ? hexWord(nextBig, wordSize) : undefined;
    const stride = 4n; // RV32/MIPS fixed-size instructions
    const imm = immOf(operands);
    const baseRole = isMips ? "rs" : "rs1";
    const src2Role = isMips ? "rt" : "rs2";
    let branchTaken = input.branchTaken;
    if (branchTaken === undefined && (isJal || isJalr)) {
        branchTaken = true; // a jump always redirects the fetch, even to the following instruction
    } else if (branchTaken === undefined && isBranch && pcBig !== undefined && nextBig !== undefined) {
        branchTaken = nextBig !== pcBig + stride;
        if (!branchTaken && imm === stride && !isMips) {
            // target = next instruction: the PC does not tell; the condition does
            const a = toBig(before?.[baseRole]);
            const b = toBig(before?.[src2Role]);
            if (a !== undefined && b !== undefined) branchTaken = branchCondition(m, a, b, wordSize) ?? false;
        }
    }
    const base = toBig(before?.[baseRole] ?? after?.[baseRole]);
    let branchTarget: string | undefined;
    if ((isBranch || isJal) && pcBig !== undefined && imm !== undefined && !isMips) {
        branchTarget = hexWord(pcBig + imm, wordSize);
    } else if (isJalr && base !== undefined && imm !== undefined) {
        branchTarget = hexWord((base + imm) & ~1n, wordSize);
    } else if ((isBranch || isJal || isJalr) && branchTaken && nextPc !== undefined) {
        branchTarget = nextPc;
    }
    const cond = isBranch ? branchTaken : undefined;

    // ---- memory access: effective address and datum --------------------------------
    let memAddress: string | undefined;
    let memValue: string | undefined;
    if ((isLoad || isStore) && base !== undefined) {
        memAddress = hexWord(base + (imm ?? 0n), wordSize);
    }
    const dataRole = src2Role;
    if (isLoad && destRole !== undefined) memValue = after?.[destRole];
    if (isStore) memValue = before?.[dataRole] ?? after?.[dataRole];

    // ---- ALU output ---------------------------------------------------------------
    let aluResult: string | undefined;
    if (isLoad || isStore) aluResult = memAddress;
    else if (!isBranch && !isJal && !isJalr && !isSys && destRole !== undefined) aluResult = after?.[destRole];

    // ---- micro-operations (RTL with values) -------------------------------------------
    const src1 = operands[baseRole] ?? baseRole;
    const v = (role: string): string => fmtNum(before?.[role] ?? after?.[role]);
    const named = (role: string): string => `${operands[role] ?? role}(${v(role)})`;
    const seqPc = pcBig !== undefined ? hexWord(pcBig + stride, wordSize) : "PC + 4";
    const microops: MicroOp[] = [
        { stage: "IF", rtl: `IR ← Mem[${pc}]; PC ← ${seqPc}`, reads: [{ kind: "pc", id: "pc", value: pc }] },
        { stage: "ID", rtl: `decode ${asm}`, reads: input.reads, signals },
    ];
    const src2 = sig.ALUSrc ? `${imm ?? operands.imm ?? "imm"}` : named(src2Role);
    if (isSys) {
        microops.push({ stage: "EX", rtl: m === "ecall" ? "trap → runtime environment (service in a7)" : `${m}: trap / system operation`, signals });
    } else if (isLoad || isStore) {
        microops.push({ stage: "EX", rtl: `ALU ← ${named(baseRole)} + ${imm ?? 0n} = ${memAddress ?? "?"}`, signals });
    } else if (isBranch) {
        let condTxt = "?";
        if (cond !== undefined) condTxt = cond ? "1" : "0";
        microops.push({ stage: "EX", rtl: `${m} ${named(baseRole)}, ${named(src2Role)} → cond = ${condTxt}; target ${branchTarget ?? "?"}`, signals });
    } else if (isJal) {
        microops.push({ stage: "EX", rtl: `${operands.rd ?? "ra"} ← ${seqPc}; PC ← ${branchTarget ?? "?"}`, signals });
    } else if (isJalr) {
        microops.push({ stage: "EX", rtl: `${operands.rd ?? "rd"} ← ${seqPc}; PC ← ${named(baseRole)} + ${imm ?? 0n} = ${branchTarget ?? "?"}`, signals });
    } else if (isUpper) {
        const rtl = m === "lui"
            ? `${operands.rd ?? "rd"} ← ${imm ?? "imm"} << 12 = ${fmtNum(aluResult)}`
            : `ALU ← PC + (${imm ?? "imm"} << 12) = ${fmtNum(aluResult)}`;
        microops.push({ stage: "EX", rtl, signals });
    } else {
        microops.push({ stage: "EX", rtl: `ALU ← ${operands[baseRole] !== undefined ? named(baseRole) : src1} ${m} ${src2} = ${fmtNum(aluResult)}`, signals });
    }
    if (sig.MemRead || sig.MemWrite) {
        microops.push({
            stage: "MEM",
            rtl: sig.MemWrite
                ? `Mem[${memAddress ?? "ALU"}] ← ${named(dataRole)}`
                : `MDR ← Mem[${memAddress ?? "ALU"}] = ${fmtNum(memValue)}`,
        });
    }
    if (sig.RegWrite) {
        const dName = destRole !== undefined ? operands[destRole] : "rd";
        const dVal = destRole !== undefined ? fmtNum(after?.[destRole]) : undefined;
        let wbSrc = "ALU";
        if (sig.MemToReg) wbSrc = "MDR";
        else if (isJal || isJalr) wbSrc = seqPc; // the link register receives PC + 4
        microops.push({ stage: "WB", rtl: `Reg[${dName}] ← ${wbSrc}${dVal !== undefined && dVal !== "?" ? " = " + dVal : ""}`, writes: input.writes });
    }

    return {
        pc,
        instructionHex: input.instructionHex,
        asm,
        type: input.type,
        format,
        microops,
        signals,
        operands,
        operandValues,
        operandValuesBefore: before,
        operandValuesAfter: after,
        dest: destRole,
        nextPc,
        memAddress,
        memValue,
        aluResult,
        branchTarget,
        cond,
        unit: unitFor(input.type, asm),
        extensions: input.extensions,
        branchTaken,
        exception: input.exception,
    };
}

/** Publishes a datapath trace on the shared event bus for the UI to consume. */
export function emitDatapathTrace(trace: DatapathTrace): void {
    // mitt accepts arbitrary event keys; cast keeps it decoupled from the core's
    // typed CoreEvents map until the event is promoted there (next slice).
    (coreEvents as unknown as { emit: (t: string, e: unknown) => void }).emit(
        DATAPATH_TRACE_EVENT,
        trace,
    );
}
