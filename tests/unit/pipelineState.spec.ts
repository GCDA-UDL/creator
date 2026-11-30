/**
 * Unit tests for what the pipeline holds in each cycle (UdL extension): instructions held in
 * IF, discarded instructions, statistics so far, stage of each address and register values.
 * Pure functions — no DOM, no engine. Run: `npm run test:unit`.
 */
import { describe, it, expect } from "vitest";
import {
    schedulePipeline,
    DEFAULT_PIPELINE_CONFIG,
    RIPES_PIPELINE_CONFIG,
    type PipeInstr,
    type PipelineConfig,
} from "@/core/trace/pipelineModel.mts";
import { formatRegister, registersAt, stagesAt, statsAt } from "@/core/trace/pipelineState.mts";
import type { DatapathTrace } from "@/core/trace/datapathTrace.mts";

const cfg = (over: Partial<PipelineConfig> = {}): PipelineConfig => ({ ...DEFAULT_PIPELINE_CONFIG, ...over });

/** Builds a stream with consecutive indexes and addresses. */
const stream = (...list: Partial<PipeInstr>[]): PipeInstr[] =>
    list.map((over, index) => ({
        index,
        pc: "0x" + (index * 4).toString(16),
        asm: "add x1, x2, x3",
        mnemonic: "add",
        type: "Arithmetic integer",
        unit: "alu",
        reads: [],
        writes: [],
        isLoad: false,
        isStore: false,
        isBranch: false,
        branchTaken: false,
        ...over,
    }));
const lw = (rd: string): Partial<PipeInstr> => ({ mnemonic: "lw", isLoad: true, writes: [rd] });
const use = (rd: string, ...rs: string[]): Partial<PipeInstr> => ({ writes: [rd], reads: rs });
const beq = (taken: boolean, ...rs: string[]): Partial<PipeInstr> => ({
    mnemonic: "beq",
    isBranch: true,
    branchTaken: taken,
    reads: rs,
});
/** [cycle, stage] of every cell; a held or stalled cell is shown as "-". */
const draw = (cells: { cycle: number; stage: string; stalled: boolean; held?: boolean }[]) =>
    cells.map(c => `${c.cycle}${c.stalled || c.held ? "-" : c.stage}`).join(" ");

describe("instruction held in IF", () => {
    it("is fetched when the previous one enters ID and waits while that one stalls", () => {
        const s = schedulePipeline(stream(lw("x6"), use("x7", "x6"), use("x28", "x7")), cfg());
        expect(draw(s.rows[2]!.cells)).toBe("3IF 4- 5ID 6EX 7MEM 8WB");
        expect(s.rows[2]!.firstCycle).toBe(3);
    });

    it("does not change the timing (ID and later stages)", () => {
        const s = schedulePipeline(stream(lw("x6"), use("x7", "x6"), use("x28", "x7")), cfg());
        expect(s.stats.cycles).toBe(8);
        expect(s.stats.rawStalls).toBe(1);
        expect(s.rows[2]!.cells.filter(c => c.stalled)).toHaveLength(0);
    });

    it("the next instruction enters IF when the last one enters ID, also if that one stalls there", () => {
        expect(schedulePipeline(stream(lw("x6"), use("x7", "x6")), cfg()).nextIf).toBe(3);
    });

    it("after a taken branch the target is fetched when the branch is resolved, not before", () => {
        const s = schedulePipeline(stream(use("x5"), beq(true, "x5"), use("x6")), cfg());
        expect(s.rows[2]!.firstCycle).toBe(5);
    });
});

describe("instructions discarded by a taken branch", () => {
    const flushed = (c: PipelineConfig, ...list: Partial<PipeInstr>[]) => schedulePipeline(stream(...list), c).flushed;

    it("one when the branch is resolved in ID (P&H, WinMIPS64)", () => {
        const f = flushed(cfg({ branchStage: "ID" }), beq(true), use("x6"));
        expect(f.map(r => draw(r.cells))).toEqual(["2IF"]);
        expect(f[0]).toMatchObject({ branchIndex: 0, slot: 0, path: "next" });
    });

    it("two when it is resolved in EX (Ripes RV5S)", () => {
        const f = flushed({ ...RIPES_PIPELINE_CONFIG }, beq(true), use("x6"));
        expect(f.map(r => draw(r.cells))).toEqual(["2IF 3ID", "3IF"]);
    });

    it("three when it is resolved in MEM", () => {
        const f = flushed(cfg({ branchStage: "MEM" }), beq(true), use("x6"));
        expect(f.map(r => draw(r.cells))).toEqual(["2IF 3ID 4EX", "3IF 4ID", "4IF"]);
    });

    it("waits in IF while the branch waits for its operand (winmips64.exe: IF, held, aborted)", () => {
        const f = flushed(cfg({ branchStage: "ID" }), use("x5"), beq(true, "x5"), use("x6"));
        expect(f.map(r => draw(r.cells))).toEqual(["3IF 4-"]);
    });

    it("none for a branch that is not taken", () => {
        expect(flushed(cfg(), beq(false), use("x6"))).toEqual([]);
    });

    it("none when the branch target buffer predicts it; the target path when it mispredicts", () => {
        const loop = [beq(true), beq(true), beq(false), use("x6")].map(b => ({ ...b, pc: "0x10" }));
        const f = flushed(cfg({ btb: true }), ...loop);
        expect(f.map(r => [r.branchIndex, r.path])).toEqual([
            [0, "next"],
            [2, "target"],
        ]);
    });

    it("none with a delay slot: the engine does not execute it, so the gap is not drawn", () => {
        expect(flushed(cfg({ delaySlot: true, branchStage: "EX" }), beq(true), use("x6"))).toEqual([]);
    });
});

describe("one instruction per stage", () => {
    it("no cycle has two instructions in IF or in ID, discarded ones included", () => {
        const kinds = [lw("x6"), use("x7", "x6"), use("x6", "x7"), beq(true, "x6"), beq(false, "x7"), use("x5")];
        let seed = 7;
        const rnd = () => (seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648;
        for (const branchStage of ["ID", "EX", "MEM"] as const) {
            for (let k = 0; k < 60; k++) {
                const list = Array.from({ length: 12 }, () => kinds[Math.floor(rnd() * kinds.length)]!);
                const s = schedulePipeline(stream(...list), cfg({ branchStage }));
                const seen = new Set<string>();
                for (const r of [...s.rows, ...s.flushed]) {
                    for (const c of r.cells) {
                        const stage = c.stalled ? (c.holdStage ?? "ID") : c.stage;
                        if (stage !== "IF" && stage !== "ID") continue;
                        const key = `${stage}@${c.cycle}`;
                        expect(seen.has(key), `${branchStage} #${k} ${key}`).toBe(false);
                        seen.add(key);
                    }
                }
            }
        }
    });
});

describe("statistics up to a cycle", () => {
    const s = schedulePipeline(stream(lw("x6"), use("x7", "x6"), use("x28", "x7")), cfg());

    it("before the first write-back there are no completed instructions and no CPI", () => {
        expect(statsAt(s, 4)).toMatchObject({ cycles: 4, instructions: 0, cpi: 0, rawStalls: 1 });
    });

    it("cycle 5: one instruction (as winmips64.exe after five F7)", () => {
        expect(statsAt(s, 5)).toMatchObject({ cycles: 5, instructions: 1, cpi: 5 });
    });

    it("a stall counts from its own cycle", () => {
        expect(statsAt(s, 3).rawStalls).toBe(0);
    });

    it("at the last cycle they are the totals, whatever the hazards", () => {
        const programs: [Partial<PipeInstr>[], PipelineConfig][] = [
            [[lw("x6"), use("x7", "x6"), beq(true, "x7"), use("x5")], cfg()],
            [[use("x5"), beq(true, "x5"), beq(false), use("x6", "x5")], cfg({ branchStage: "MEM", forwarding: false })],
            [[{ ...use("f1"), unit: "fpu" }, use("x1"), use("x2"), use("x3"), use("x4")], cfg()],
            [[{ ...use("x1"), unit: "div" }, { ...use("x4"), unit: "div" }, { ...use("x1", "x4") }], cfg()],
            [[{ ...use("x9"), unit: "mul" }, use("x9"), use("x3", "x9")], cfg()],
            [[use("x17"), { mnemonic: "ecall", asm: "ecall" }, use("x5")], { ...RIPES_PIPELINE_CONFIG }],
            [[beq(true), beq(true), beq(false)].map(b => ({ ...b, pc: "0x10" })), cfg({ btb: true })],
        ];
        for (const [list, c] of programs) {
            const p = schedulePipeline(stream(...list), c);
            expect(statsAt(p, p.maxCycle)).toEqual(p.stats);
        }
    });
});

describe("stage of each address in a cycle", () => {
    it("gives the stage of every instruction in flight; a stalled one is in the stage that holds it", () => {
        const s = schedulePipeline(stream(lw("x6"), use("x7", "x6"), use("x28", "x7")), cfg());
        expect(stagesAt(s, 4)).toEqual([
            { pc: "0x0", stage: "MEM" },
            { pc: "0x4", stage: "ID" },
            { pc: "0x8", stage: "IF" },
        ]);
    });

    it("an address can be in two stages (short loop)", () => {
        const s = schedulePipeline(stream({ pc: "0x0" }, { pc: "0x4" }, { pc: "0x0" }), cfg());
        expect(stagesAt(s, 3).filter(x => x.pc === "0x0")).toEqual([
            { pc: "0x0", stage: "EX" },
            { pc: "0x0", stage: "IF" },
        ]);
    });
});

describe("formatRegister", () => {
    const int = { bits: 32, float: false };

    it("integers: decimal with sign, large values in hexadecimal", () => {
        expect(formatRegister("5", int)).toBe("5");
        expect(formatRegister("4294967295", int)).toBe("-1");
        expect(formatRegister("2097152", int)).toBe("0x200000");
        expect(formatRegister("4294967295", { bits: 64, float: false })).toBe("0xffffffff");
    });

    it("floating point: the number, also for a single in a 64-bit register", () => {
        const pattern = (hex: string) => BigInt(hex).toString();
        expect(formatRegister("0", { bits: 64, float: true })).toBe("0");
        expect(formatRegister(pattern("0xffffffff3fc00000"), { bits: 64, float: true })).toBe("1.5");
        expect(formatRegister(pattern("0x3ff8000000000000"), { bits: 64, float: true })).toBe("1.5");
        expect(formatRegister(pattern("0x3fc00000"), { bits: 32, float: true })).toBe("1.5");
        expect(formatRegister(pattern("0xffffffff3dcccccd"), { bits: 64, float: true })).toBe("0.1");
    });

    it("a value that is not a number is left as it is", () => {
        expect(formatRegister("?", int)).toBe("?");
    });
});

describe("register values in a cycle", () => {
    const t = (asm: string, dest: string | undefined, before: Record<string, string>, after: Record<string, string>, extra = {}) =>
        ({
            pc: "0x0",
            asm,
            format: "R",
            operands: {},
            dest,
            operandValuesBefore: before,
            operandValuesAfter: after,
            ...extra,
        }) as unknown as DatapathTrace;
    const ops = (tr: DatapathTrace, operands: Record<string, string>) => ({ ...tr, operands }) as DatapathTrace;

    // lw x6 <- 5 ; add x7 <- 10 (load-use) : lw WB=5, add EX=5 MEM=6 WB=7
    const traces = [
        ops(t("lw x6, 0(x5)", "rd", { rd: "0", rs1: "100" }, { rd: "5", rs1: "100" }), { rd: "x6", rs1: "x5" }),
        ops(t("add x7, x6, x6", "rd", { rd: "1", rs1: "5", rs2: "5" }, { rd: "10", rs1: "5", rs2: "5" }), { rd: "x7", rs1: "x6", rs2: "x6" }),
    ];
    const s = schedulePipeline(stream(lw("x6"), use("x7", "x6")), cfg());
    const at = (cycle: number, c = cfg()) => Object.fromEntries(registersAt(s, traces, cycle, c).map(r => [r.reg, r]));

    it("keeps the old value until write-back, naming the instruction that will write it", () => {
        expect(at(4).x6).toMatchObject({ value: "0", waiting: { mnemonic: "lw", stage: "MEM" } });
        expect(at(4).x6!.pending).toBeUndefined();
    });

    it("shows the written value in the write-back cycle", () => {
        expect(at(5).x6).toMatchObject({ value: "5" });
        expect(at(5).x6!.waiting).toBeUndefined();
    });

    it("an ALU result can be forwarded in the cycle after EX, before it is written", () => {
        expect(at(6).x7).toMatchObject({ value: "1", pending: { value: "10", stage: "EX" } });
        expect(at(7).x7).toMatchObject({ value: "10" });
        expect(at(7).x7!.pending).toBeUndefined();
    });

    it("without forwarding nothing is available before write-back", () => {
        expect(at(6, cfg({ forwarding: false })).x7!.pending).toBeUndefined();
    });

    it("does not list the registers of instructions that have not been fetched", () => {
        expect(Object.keys(at(1))).toEqual(["x6"]);
    });

    it("a trace without a destination role (MIPS lw, lui, ori) uses the register the model writes", () => {
        const list = [ops(t("lw $9, 0($8)", undefined, { reg1: "0", reg2: "100" }, { reg1: "5", reg2: "100" }), { reg1: "9", val: "0", reg2: "8" })];
        const p = schedulePipeline(stream(lw("9")), cfg());
        expect(registersAt(p, list, 4, cfg())[0]).toMatchObject({ reg: "9", value: "0" });
        expect(registersAt(p, list, 5, cfg())[0]).toMatchObject({ reg: "9", value: "5" });
    });

    it("x0 is never listed", () => {
        const z = [ops(t("addi x0, x0, 1", "rd", { rd: "0" }, { rd: "0" }), { rd: "x0" })];
        expect(registersAt(schedulePipeline(stream({}), cfg()), z, 5, cfg())).toEqual([]);
    });

    it("a value left by a system call (read int) appears at its write-back", () => {
        const list = [
            ops(t("ecall", undefined, {}, {}, { format: "SYS" }), {}),
            ops(t("add x5, x10, x10", "rd", { rd: "0", rs1: "21", rs2: "21" }, { rd: "42", rs1: "21", rs2: "21" }), { rd: "x5", rs1: "x10", rs2: "x10" }),
        ];
        const p = schedulePipeline(stream({ mnemonic: "ecall", asm: "ecall" }, use("x5", "x10")), cfg());
        const a0 = (cycle: number) => registersAt(p, list, cycle, cfg()).find(r => r.reg === "x10");
        expect(a0(4)).toMatchObject({ value: undefined, waiting: { mnemonic: "ecall" } });
        expect(a0(5)).toMatchObject({ value: "21" });
    });
});
