/**
 * Component tests for the data-driven datapath renderer (UdL extension).
 * Mounts DatapathSchematic with mock traces and asserts the rendered SVG.
 * Run: `npm run test:unit`.
 */
import { describe, it, expect, beforeEach } from "vitest";
import { mount } from "@vue/test-utils";
import DatapathSchematic from "@/web/components/simulator/DatapathSchematic.vue";

/** A representative RV32IMFD R-type trace: add x7, x5, x6  →  x7 = 11. */
const riscvTrace = {
    pc: "0x0",
    instructionHex: "006283b3",
    asm: "add x7, x5, x6",
    type: "Arithmetic integer",
    format: "R",
    microops: [
        { stage: "IF", rtl: "" },
        { stage: "ID", rtl: "" },
        { stage: "EX", rtl: "" },
        { stage: "WB", rtl: "" },
    ],
    signals: { RegWrite: 1, ALUSrc: 0, MemRead: 0, MemWrite: 0, Branch: 0, MemToReg: 0 },
    operands: { rd: "x7", rs1: "x5", rs2: "x6" },
    operandValues: { rd: "11", rs1: "5", rs2: "6" },
    unit: "alu",
    extensions: ["I", "M", "F", "D"],
    branchTaken: false,
} as any;

// These tests assert the Spanish labels (course material); English ones: udlLabels.spec.ts.
beforeEach(() => localStorage.setItem("creator-udl-lang", "es"));

const mountWith = (props: Record<string, unknown>) =>
    mount(DatapathSchematic, {
        props,
        global: { stubs: { "font-awesome-icon": true } },
    });

describe("DatapathSchematic — data-driven renderer", () => {
    it("renders the RISC-V datapath with its core blocks and caption", () => {
        const w = mountWith({ trace: riscvTrace, plugin: "riscv" });
        expect(w.find("svg").exists()).toBe(true);
        const txt = w.text();
        for (const label of ["PC", "IMem", "Reg File", "ALU", "DataMem"]) {
            expect(txt).toContain(label);
        }
        expect(txt).toContain("RV32I"); // caption
    });

    it("shows runtime operand values (rs1/rd)", () => {
        const txt = mountWith({ trace: riscvTrace, plugin: "riscv" }).text();
        expect(txt).toContain("rs1: x5 = 5");
        expect(txt).toContain("rd: x7 = 11");
    });

    it("shows the M (multiplier) unit only when the ISA has the M extension", () => {
        expect(mountWith({ trace: riscvTrace, plugin: "riscv" }).text()).toContain("MUL");
        const baseI = { ...riscvTrace, extensions: ["I"] };
        expect(mountWith({ trace: baseI, plugin: "riscv" }).text()).not.toContain("MUL");
    });

    it("marks the active stages coming from the trace", () => {
        const w = mountWith({ trace: riscvTrace, plugin: "riscv" });
        expect(w.findAll(".stage.active").length).toBeGreaterThan(0);
    });

    it("renders the MIPS-32 datapath with rs/rt naming", () => {
        const mipsTrace = {
            ...riscvTrace,
            operands: { rs: "x5", rt: "x6", rd: "x7" },
            operandValues: { rs: "5", rt: "6", rd: "11" },
        };
        const txt = mountWith({ trace: mipsTrace, plugin: "mips" }).text();
        expect(txt).toContain("MIPS-32");
        expect(txt).toContain("rs: x5 = 5");
    });

    it("falls back to a notice for an unsupported ISA (no spec)", () => {
        const w = mountWith({ trace: riscvTrace, plugin: "z80" });
        expect(w.find("svg").exists()).toBe(false);
        expect(w.text()).toContain("No drawn datapath");
    });

    it("renders the structure before any instruction (null trace)", () => {
        const w = mountWith({ trace: null, plugin: "riscv" });
        expect(w.find("svg").exists()).toBe(true);
        expect(w.text()).toContain("Reg File");
    });

    it("uses a custom YAML-style spec when provided", () => {
        const custom = {
            id: "custom",
            plugins: [],
            caption: "My custom CPU datapath",
            viewBox: "0 0 940 430",
            headers: [{ label: "Fetch", x: 95 }],
            separators: [182],
            pipeRegs: [{ x: 176, label: "IF/ID" }],
            wires: [],
            blocks: [
                { id: "pc", stage: "IF", geom: { kind: "rect", x: 26, y: 190, w: 34, h: 44 }, label: "MYPC", labelPos: { x: 43, y: 216 }, color: "green" },
            ],
            help: {},
            values: [],
            destRoles: ["rd"],
            srcRegRole: "rs2",
            wb: { x: 852, y: 360 },
        };
        const txt = mountWith({ trace: null, plugin: "riscv", customSpec: custom }).text();
        expect(txt).toContain("My custom CPU datapath");
        expect(txt).toContain("MYPC");
    });

    // ---- step-by-step values (EC2 tutorial, 2026-11-13): address/datum, condition, next PC ----
    const S = (...st: string[]) => st.map(stage => ({ stage, rtl: "" }));
    const loadTrace = {
        ...riscvTrace,
        asm: "lw x7, 4(x6)", type: "Memory access", format: "I",
        microops: S("IF", "ID", "EX", "MEM", "WB"),
        signals: { RegWrite: 1, ALUSrc: 1, MemRead: 1, MemWrite: 0, Branch: 0, MemToReg: 1 },
        operands: { rd: "x7", rs1: "x6", imm: "4" },
        operandValues: { rd: "11", rs1: "2097152" },
        dest: "rd", memAddress: "0x200004", memValue: "11", aluResult: "0x200004", nextPc: "0x14",
    };

    it("load (all phases): DataMem is active, the ALU shows the address and MEM the datum", async () => {
        const w = mountWith({ trace: loadTrace, plugin: "riscv" });
        await w.find("button.dp-clive").trigger("click"); // "Todo" = single-cycle view
        const txt = w.text();
        expect(txt).toContain("dir = 0x200004");
        expect(txt).toContain("dato = 11");
        expect(txt).toContain("= 0x200004"); // the ALU output is the address, not the loaded datum
        expect(txt).toContain("rd: x7 = 11");
        const active = w.findAll(".stage.active").map(n => n.text());
        expect(active.some(t => t.includes("DataMem"))).toBe(true);
    });

    it("formats values: small decimals as is, addresses and two's-complement negatives in hex", async () => {
        const lb = { ...loadTrace, asm: "lb x28, 1(x5)", operands: { rd: "x28", rs1: "x5", imm: "1" },
            operandValues: { rd: "4294967240", rs1: "2097152" }, memAddress: "0x200001", memValue: "4294967240", aluResult: "0x200001" };
        const w = mountWith({ trace: lb, plugin: "riscv" });
        await w.find("button.dp-clive").trigger("click");
        const txt = w.text();
        expect(txt).toContain("rs1: x5 = 0x200000");
        expect(txt).toContain("rd: x28 = 0xffffffc8"); // -56 sign-extended
        expect(txt).toContain("dato = 0xffffffc8");
    });

    it("load (phase stepper at IF): no memory values yet", () => {
        const txt = mountWith({ trace: loadTrace, plugin: "riscv" }).text();
        expect(txt).not.toContain("dir = 0x200004");
        expect(txt).toContain("IF");
    });

    it("store: no write-back label, datum shown in MEM", async () => {
        const storeTrace = {
            ...loadTrace,
            asm: "sw x5, 8(x6)", format: "S",
            microops: S("IF", "ID", "EX", "MEM"),
            signals: { RegWrite: 0, ALUSrc: 1, MemRead: 0, MemWrite: 1, Branch: 0, MemToReg: 0 },
            operands: { rs2: "x5", rs1: "x6", imm: "8" },
            operandValues: { rs2: "6", rs1: "2097152" },
            dest: undefined, memAddress: "0x200008", memValue: "6", aluResult: "0x200008",
        };
        const w = mountWith({ trace: storeTrace, plugin: "riscv" });
        await w.find("button.dp-clive").trigger("click");
        const txt = w.text();
        expect(txt).not.toContain("WB Data");
        expect(txt).toContain("dato = 6");
        expect(txt).toContain("dir = 0x200008");
    });

    const beqTrace = {
        ...riscvTrace,
        asm: "beq x5, x7, 16", type: "Conditional bifurcation", format: "B",
        microops: S("IF", "ID", "EX"),
        signals: { RegWrite: 0, ALUSrc: 0, MemRead: 0, MemWrite: 0, Branch: 1, MemToReg: 0 },
        operands: { rs1: "x5", rs2: "x7", imm: "16" },
        operandValues: { rs1: "6", rs2: "11" },
        branchTaken: false, cond: false, branchTarget: "0x28", nextPc: "0x1c",
    };

    it("branch not taken: condition 0, next PC = PC + 4, no branch path", async () => {
        const w = mountWith({ trace: beqTrace, plugin: "riscv" });
        await w.find("button.dp-clive").trigger("click");
        const txt = w.text();
        expect(txt).toContain("cond = 0");
        expect(txt).toContain("PC ← 0x1c · no tomado");
        expect(txt).not.toContain("branch taken");
        expect(txt).not.toContain("WB Data");
    });

    it("branch taken: condition 1, branch path and target shown once the branch is resolved", async () => {
        const taken = { ...beqTrace, operandValues: { rs1: "6", rs2: "6" }, branchTaken: true, cond: true, nextPc: "0x28" };
        const w = mountWith({ trace: taken, plugin: "riscv" });
        await w.find("button.dp-clive").trigger("click");
        const txt = w.text();
        expect(txt).toContain("cond = 1");
        expect(txt).toContain("PC ← 0x28 · tomado");
        expect(txt).toContain("branch taken"); // the drawing resolves in MEM, which a branch does not have → its last phase
    });
});
