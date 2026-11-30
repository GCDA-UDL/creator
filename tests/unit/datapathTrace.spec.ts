/**
 * Unit tests for the datapath trace builder (UdL extension) with the REAL instruction
 * categories CREATOR emits (`instruction.type`), the way `executor.mjs` calls it.
 *
 * They pin down what the step-by-step datapath view must be able to show:
 *  - the format/stages/control signals follow the MNEMONIC (addi is I-type, sw is S-type,
 *    loads/stores go through MEM, stores and branches have no WB);
 *  - source operand values are the ones read BEFORE the instruction executed (so
 *    `addi t0, t0, 1` shows rs1 = old value and rd = new value);
 *  - the "how": effective address and datum of a memory access, next PC and branch
 *    target/condition, with values inside the RTL micro-operations.
 * Run: `npm run test:unit -- tests/unit/datapathTrace.spec.ts`.
 */
import { describe, it, expect } from "vitest";
import { buildDatapathTrace, formatFromMnemonic } from "@/core/trace/datapathTrace.mts";

const F = (name: string, type: string, value: string) => ({ name, type, value });
const stages = (t: { microops: { stage: string }[] }) => t.microops.map(m => m.stage);

describe("formatFromMnemonic (RISC-V)", () => {
    it("classifies the base formats by mnemonic, not by CREATOR's coarse type", () => {
        expect(formatFromMnemonic("addi x5, x0, 5")).toBe("I");
        expect(formatFromMnemonic("add x7, x5, x6")).toBe("R");
        expect(formatFromMnemonic("lw x7, 4(x6)")).toBe("I");
        expect(formatFromMnemonic("sw x5, 8(x6)")).toBe("S");
        expect(formatFromMnemonic("beq x5, x7, 16")).toBe("B");
        expect(formatFromMnemonic("jal x1, 8")).toBe("J");
        expect(formatFromMnemonic("jalr x0, 0(x1)")).toBe("I");
        expect(formatFromMnemonic("lui x8, 74565")).toBe("U");
        expect(formatFromMnemonic("auipc x6, 512")).toBe("U");
        expect(formatFromMnemonic("ecall")).toBe("SYS");
        expect(formatFromMnemonic("mul x30, x5, x6")).toBe("R");
        expect(formatFromMnemonic("fadd.d f4, f0, f2")).toBe("R");
    });
    it("uses the MIPS formats for the mips plugin", () => {
        expect(formatFromMnemonic("lw $t0, 4($t1)", "mips")).toBe("I");
        expect(formatFromMnemonic("sw $t0, 4($t1)", "mips")).toBe("I");
        expect(formatFromMnemonic("beq $t0, $t1, 8", "mips")).toBe("I");
        expect(formatFromMnemonic("j 0x40", "mips")).toBe("J");
        expect(formatFromMnemonic("add $t0, $t1, $t2", "mips")).toBe("R");
    });
});

describe("buildDatapathTrace with CREATOR's real instruction types", () => {
    it("addi: I-type, ALUSrc = 1, no MEM stage, rs1 read before and rd after", () => {
        const t = buildDatapathTrace({
            pc: 0x4n, instructionHex: "00128293", asm: "addi x5, x5, 1", type: "Arithmetic integer",
            fields: [F("rd", "INT-Reg", "x5"), F("rs1", "INT-Reg", "x5"), F("imm", "imm-signed", "1")],
            valuesBefore: { rd: "5", rs1: "5" }, valuesAfter: { rd: "6", rs1: "6" }, nextPc: 0x8n,
        });
        expect(t.format).toBe("I");
        expect(t.signals?.ALUSrc).toBe(1);
        expect(t.signals?.RegWrite).toBe(1);
        expect(stages(t)).toEqual(["IF", "ID", "EX", "WB"]);
        expect(t.operandValues?.rs1).toBe("5");   // the value that entered the ALU
        expect(t.operandValues?.rd).toBe("6");    // the value written back
        expect(t.aluResult).toBe("6");
        expect(t.nextPc).toBe("0x8");
        expect(t.microops[0].rtl).toContain("0x4");   // IR ← Mem[0x4]
        expect(t.microops[0].rtl).toContain("0x8");   // PC ← 0x8
    });

    it("lw: load through MEM, effective address = rs1 + imm, datum = value written to rd", () => {
        const t = buildDatapathTrace({
            pc: 0x10n, instructionHex: "0043a383", asm: "lw x7, 4(x6)", type: "Memory access",
            fields: [F("rd", "INT-Reg", "x7"), F("imm", "offset_bytes", "4"), F("rs1", "INT-Reg", "x6")],
            valuesBefore: { rd: "0", rs1: "2097152" }, valuesAfter: { rd: "11", rs1: "2097152" }, nextPc: 0x14n,
        });
        expect(t.format).toBe("I");
        expect(t.signals).toMatchObject({ MemRead: 1, MemToReg: 1, RegWrite: 1, ALUSrc: 1, MemWrite: 0 });
        expect(stages(t)).toEqual(["IF", "ID", "EX", "MEM", "WB"]);
        expect(t.memAddress).toBe("0x200004");
        expect(t.aluResult).toBe("0x200004");    // the ALU computes the address, not the datum
        expect(t.memValue).toBe("11");
        expect(t.operandValues?.rd).toBe("11");
        const mem = t.microops.find(m => m.stage === "MEM")!;
        expect(mem.rtl).toContain("0x200004");
        expect(mem.rtl).toContain("11");
    });

    it("sw: S-type, MemWrite = 1, MEM stage and NO write-back, datum = rs2 before", () => {
        const t = buildDatapathTrace({
            pc: 0x14n, instructionHex: "00532423", asm: "sw x5, 8(x6)", type: "Memory access",
            fields: [F("rs2", "INT-Reg", "x5"), F("imm", "offset_bytes", "8"), F("rs1", "INT-Reg", "x6")],
            valuesBefore: { rs2: "6", rs1: "2097152" }, valuesAfter: { rs2: "6", rs1: "2097152" }, nextPc: 0x18n,
        });
        expect(t.format).toBe("S");
        expect(t.signals).toMatchObject({ MemWrite: 1, RegWrite: 0, ALUSrc: 1 });
        expect(stages(t)).toEqual(["IF", "ID", "EX", "MEM"]);
        expect(t.memAddress).toBe("0x200008");
        expect(t.memValue).toBe("6");
        expect(t.dest).toBeUndefined();
    });

    it("beq not taken: B-type, no WB, condition false, target computed from PC + imm", () => {
        const t = buildDatapathTrace({
            pc: 0x18n, instructionHex: "00728863", asm: "beq x5, x7, 16", type: "Conditional bifurcation",
            fields: [F("rs1", "INT-Reg", "x5"), F("rs2", "INT-Reg", "x7"), F("imm", "imm-signed", "16")],
            valuesBefore: { rs1: "6", rs2: "11" }, valuesAfter: { rs1: "6", rs2: "11" }, nextPc: 0x1cn,
        });
        expect(t.format).toBe("B");
        expect(t.signals).toMatchObject({ Branch: 1, RegWrite: 0 });
        expect(stages(t)).toEqual(["IF", "ID", "EX"]);
        expect(t.branchTaken).toBe(false);
        expect(t.cond).toBe(false);
        expect(t.branchTarget).toBe("0x28");
        expect(t.nextPc).toBe("0x1c");
    });

    it("beq taken: condition true and next PC = target", () => {
        const t = buildDatapathTrace({
            pc: 0x18n, instructionHex: "00728863", asm: "beq x5, x7, 16", type: "Conditional bifurcation",
            fields: [F("rs1", "INT-Reg", "x5"), F("rs2", "INT-Reg", "x7"), F("imm", "imm-signed", "16")],
            valuesBefore: { rs1: "6", rs2: "6" }, valuesAfter: { rs1: "6", rs2: "6" }, nextPc: 0x28n,
        });
        expect(t.branchTaken).toBe(true);
        expect(t.cond).toBe(true);
        expect(t.nextPc).toBe("0x28");
    });

    it("jal: J-type, writes the link register, always taken", () => {
        const t = buildDatapathTrace({
            pc: 0x24n, instructionHex: "008000ef", asm: "jal x1, 8", type: "Function call",
            fields: [F("rd", "INT-Reg", "x1"), F("imm", "imm-signed", "8")],
            valuesBefore: { rd: "0" }, valuesAfter: { rd: "40" }, nextPc: 0x2cn,
        });
        expect(t.format).toBe("J");
        expect(stages(t)).toEqual(["IF", "ID", "EX", "WB"]);
        expect(t.branchTaken).toBe(true);
        expect(t.branchTarget).toBe("0x2c");
        expect(t.operandValues?.rd).toBe("40");
        const ex = t.microops.find(m => m.stage === "EX")!;
        expect(ex.rtl).not.toContain("rs1 op rs2");
    });

    it("a jump to the following instruction is taken all the same", () => {
        const jal = buildDatapathTrace({
            pc: 0x24n, instructionHex: "0040006f", asm: "jal x0, 4", type: "Unconditional bifurcation",
            fields: [F("rd", "INT-Reg", "x0"), F("imm", "imm-signed", "4")],
            valuesBefore: { rd: "0" }, valuesAfter: { rd: "0" }, nextPc: 0x28n,
        });
        expect(jal.branchTaken).toBe(true);
        const jalr = buildDatapathTrace({
            pc: 0x28n, instructionHex: "00008067", asm: "jalr x0, 0(x1)", type: "Function call",
            fields: [F("rd", "INT-Reg", "x0"), F("rs1", "INT-Reg", "x1"), F("imm", "imm-signed", "0")],
            valuesBefore: { rd: "0", rs1: "44" }, valuesAfter: { rd: "0", rs1: "44" }, nextPc: 0x2cn,
        });
        expect(jalr.branchTaken).toBe(true);
    });

    it("a conditional branch to the following instruction: the outcome is its condition", () => {
        const branch = (m: string, a: string, b: string) =>
            buildDatapathTrace({
                pc: 0x18n, instructionHex: "0", asm: `${m} x5, x7, 4`, type: "Conditional bifurcation",
                fields: [F("rs1", "INT-Reg", "x5"), F("rs2", "INT-Reg", "x7"), F("imm", "imm-signed", "4")],
                valuesBefore: { rs1: a, rs2: b }, valuesAfter: { rs1: a, rs2: b }, nextPc: 0x1cn, wordSize: 32,
            });
        const MINUS1 = "4294967295";
        const cases: [string, string, string, boolean][] = [
            ["beq", "6", "6", true], ["beq", "6", "7", false], ["bne", "6", "7", true], ["bne", "6", "6", false],
            ["blt", MINUS1, "1", true], ["blt", "1", MINUS1, false], ["bge", "1", MINUS1, true], ["bge", MINUS1, "1", false],
            ["bltu", "1", MINUS1, true], ["bltu", MINUS1, "1", false], ["bgeu", MINUS1, "1", true], ["bgeu", "1", MINUS1, false],
        ];
        for (const [m, a, b, taken] of cases) {
            const t = branch(m, a, b);
            expect([m, a, b, t.branchTaken, t.cond]).toEqual([m, a, b, taken, taken]);
        }
    });

    it("ecall: SYS format, trap to the environment, no ALU operation", () => {
        const t = buildDatapathTrace({
            pc: 0x30n, instructionHex: "00000073", asm: "ecall", type: "Syscall", fields: [],
            valuesBefore: {}, valuesAfter: {}, nextPc: 0x34n,
        });
        expect(t.format).toBe("SYS");
        expect(stages(t)).toEqual(["IF", "ID", "EX"]);
        const ex = t.microops.find(m => m.stage === "EX")!;
        expect(ex.rtl.toLowerCase()).toContain("trap");
        expect(ex.rtl).not.toContain("rs1 op rs2");
    });

    it("auipc / lui: U-type without rs1", () => {
        const t = buildDatapathTrace({
            pc: 0x8n, instructionHex: "00200317", asm: "auipc x6, 512", type: "Arithmetic integer",
            fields: [F("rd", "INT-Reg", "x6"), F("imm", "imm-unsigned", "512")],
            valuesBefore: { rd: "0" }, valuesAfter: { rd: "2097160" }, nextPc: 0xcn,
        });
        expect(t.format).toBe("U");
        expect(t.operands?.rs1).toBeUndefined();
        expect(t.operandValues?.rd).toBe("2097160");
    });

    it("MIPS lw: rt is the destination (value after), rs the base (value before)", () => {
        const t = buildDatapathTrace({
            pc: 0x0n, instructionHex: "8d280004", asm: "lw $t0, 4($t1)", type: "Memory access", plugin: "mips",
            fields: [F("rt", "INT-Reg", "$t0"), F("imm", "offset_bytes", "4"), F("rs", "INT-Reg", "$t1")],
            valuesBefore: { rt: "0", rs: "268500992" }, valuesAfter: { rt: "7", rs: "268500992" }, nextPc: 0x4n,
        });
        expect(t.format).toBe("I");
        expect(t.dest).toBe("rt");
        expect(t.operandValues?.rt).toBe("7");
        expect(t.operandValues?.rs).toBe("268500992");
        expect(t.memAddress).toBe("0x10010004");
        expect(t.memValue).toBe("7");
    });

    it("keeps working without the pre/post snapshots (legacy callers)", () => {
        const t = buildDatapathTrace({
            pc: "0x0", instructionHex: "00500293", asm: "addi x5, x0, 5", type: "Arithmetic integer",
            fields: [F("rd", "INT-Reg", "x5"), F("rs1", "INT-Reg", "x0"), F("imm", "imm-signed", "5")],
        });
        expect(t.format).toBe("I");
        expect(stages(t)).toEqual(["IF", "ID", "EX", "WB"]);
        expect(t.operands?.rd).toBe("x5");
    });
});
