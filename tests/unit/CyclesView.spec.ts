/**
 * Component tests for the Cycles (pipeline timeline) view (UdL extension): what the view
 * says about the model's output — stall explanations, statistic labels, presets.
 * Run: `npm run test:unit`.
 */
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import { enableAutoUnmount, mount } from "@vue/test-utils";
import CyclesView from "@/web/components/simulator/CyclesView.vue";
import { coreEvents } from "@/core/events.mts";
import { startExecutionHistory, clearExecutionHistory } from "@/core/trace/executionHistory.mts";
import { DATAPATH_TRACE_EVENT, type DatapathTrace } from "@/core/trace/datapathTrace.mts";
import { PIPELINE_PRESETS } from "@/core/trace/pipelinePresets.mts";
import { saveCyclesConfig } from "@/web/components/simulator/pipelineConfigStore.mts";
import { pipelineClock } from "@/web/components/simulator/pipelineClock.mts";
import { status } from "@/core/core.mjs";
import { setInstructions } from "@/core/assembler/assembler.mjs";

type Emitter = { emit: (type: string, event: unknown) => void };

let pc = 0;
const trace = (asm: string, operands: Record<string, string>, extra: Record<string, unknown> = {}) =>
    ({
        pc: "0x" + (pc++ * 4).toString(16),
        instructionHex: "0",
        asm,
        type: "Arithmetic integer",
        format: "R",
        microops: [],
        operands,
        unit: "alu",
        branchTaken: false,
        ...extra,
    }) as unknown as DatapathTrace;

const run = (traces: DatapathTrace[]) => {
    for (const t of traces) (coreEvents as unknown as Emitter).emit(DATAPATH_TRACE_EVENT, t);
};

/** Mounts the view and switches it to "Live" so the whole timeline is drawn. */
const mountLive = async () => {
    const w = mount(CyclesView, { global: { stubs: { "font-awesome-icon": true } } });
    await w.vm.$nextTick();
    await w.find(".cyc-clive").trigger("click");
    return w;
};

const add = (rd: string) => trace(`add ${rd}, x0, x0`, { rd, rs1: "x0", rs2: "x0" });

enableAutoUnmount(afterEach);

beforeEach(() => {
    localStorage.clear();
    clearExecutionHistory();
    startExecutionHistory();
    status.execution_index = 0; // the program has not finished
    pipelineClock.ended = false;
    setInstructions([]);
    pc = 0;
});

describe("CyclesView — stall explanations", () => {
    it("a write-port hold is explained as such, not as a busy divider", async () => {
        run([
            trace("fadd.s f1, f2, f3", { rd: "f1", rs1: "f2", rs2: "f3" }, { type: "Arithmetic floating point", unit: "fpu" }),
            add("x1"),
            add("x2"),
            add("x3"),
            add("x4"),
        ]);
        const w = await mountLive();
        const held = w.findAll(".cyc-grid .c-stall").filter(c => c.text() === "Str");
        expect(held).toHaveLength(2);
        await held[0]!.trigger("mouseenter");
        const tip = w.find(".cyc-tip").text();
        expect(tip).toContain("write port");
        expect(tip).not.toContain("divider");
    });

    it("a divider stall still names the divider", async () => {
        run([
            trace("div x1, x2, x3", { rd: "x1", rs1: "x2", rs2: "x3" }, { unit: "mul" }),
            trace("div x4, x5, x6", { rd: "x4", rs1: "x5", rs2: "x6" }, { unit: "mul" }),
        ]);
        const w = await mountLive();
        const str = w.findAll(".cyc-grid .c-stall").filter(c => c.text() === "Str");
        expect(str.length).toBeGreaterThan(0);
        await str[0]!.trigger("mouseenter");
        expect(w.find(".cyc-tip").text()).toContain("divider");
    });
});

describe("CyclesView — statistics and presets", () => {
    it("labels the count of distinct executed PCs as what it is, not as the code size", async () => {
        run([add("x1"), add("x2")]);
        const w = await mountLive();
        const stats = w.find(".cyc-stats").text();
        expect(stats).toContain("Distinct instr.");
        expect(stats).not.toContain("Code size");
    });

    it("offers exactly the presets defined in the core", async () => {
        run([add("x1")]);
        const w = await mountLive();
        await w.find(".cyc-gear").trigger("click"); // open "Pipeline config"
        expect(w.findAll(".cyc-preset").map(b => b.text())).toEqual(Object.keys(PIPELINE_PRESETS));
    });

    it("a stored delay slot is ignored when the architecture is not MIPS", async () => {
        saveCyclesConfig({ ...PIPELINE_PRESETS["MIPS classic"] });
        run([trace("beq x0, x0, 8", { rs1: "x0", rs2: "x0", imm: "8" }, { type: "Conditional bifurcation", branchTaken: true }), add("x1")]);
        const w = await mountLive();
        const card = w.findAll(".cyc-stats .stat").find(s => s.text().includes("Branch-taken"));
        expect(card?.find(".n").text()).toBe("1"); // branch in ID, no delay slot on RISC-V
    });
});

/** lw + dependent add + sub: cycles 1-8, one load-use bubble (add waits in ID in cycle 4). */
const loadUse = () => [
    trace("lw x6, 0(x5)", { rd: "x6", rs1: "x5", imm: "0" }, { type: "Memory access", format: "I" }),
    trace("add x7, x6, x6", { rd: "x7", rs1: "x6", rs2: "x6" }),
    trace("sub x28, x7, x6", { rd: "x28", rs1: "x7", rs2: "x6" }),
];

const mountStep = async () => {
    const w = mount(CyclesView, { global: { stubs: { "font-awesome-icon": true } } });
    await w.vm.$nextTick();
    return w;
};
type Wrapper = Awaited<ReturnType<typeof mountStep>>;

const boxes = (w: Wrapper) =>
    Object.fromEntries(
        w.findAll(".cyc-pipe .pbox").map(b => [b.find(".pstage").text(), b.find(".pocc").text()]),
    );
const button = (w: Wrapper, label: string) => w.findAll(".cyc-cbtn").find(b => b.text() === label)!;
const press = async (w: Wrapper, label: string, times = 1) => {
    for (let i = 0; i < times; i++) await button(w, label).trigger("click");
};

describe("CyclesView — pipeline window", () => {
    it("an instruction in MEM is in the MEM box and leaves EX to the next one", async () => {
        run([add("x1"), add("x2"), add("x3"), add("x4")]);
        status.execution_index = -2;
        const w = await mountStep();
        await press(w, "▶", 3); // cycle 4
        expect(boxes(w)).toEqual({ IF: "add", ID: "add", EX: "add", MEM: "add", WB: "—" });
    });

    it("a multiplier stage is still shown in EX, with its unit", async () => {
        run([trace("mul x1, x2, x3", { rd: "x1", rs1: "x2", rs2: "x3" }, { unit: "mul" })]);
        status.execution_index = -2;
        const w = await mountStep();
        await press(w, "▶", 2); // cycle 3 = M1
        expect(boxes(w)["EX · M1"]).toBe("mul");
    });
});

describe("CyclesView — clock shared with the Step button", () => {
    it("publishes the fetch cycle of the next instruction and the last cycle", async () => {
        run(loadUse());
        await mountStep();
        expect(pipelineClock.active).toBe(true);
        expect(pipelineClock.lastCycle).toBe(8);
        expect(pipelineClock.nextIf).toBe(5);
    });

    it("opened in the middle of a program it shows the last fetched instruction", async () => {
        run(loadUse());
        await mountStep();
        expect(pipelineClock.cursor).toBe(3); // IF of sub: fetched when add enters ID
    });

    it("opened after the program has ended it starts at cycle 1", async () => {
        run(loadUse());
        status.execution_index = -2;
        await mountStep();
        expect(pipelineClock.cursor).toBe(1);
    });

    it("keeps the cycle when the user leaves the view and comes back", async () => {
        run(loadUse());
        status.execution_index = -2;
        const w = await mountStep();
        await press(w, "▶", 4);
        w.unmount();
        expect(pipelineClock.active).toBe(false);
        await mountStep();
        expect(pipelineClock.cursor).toBe(5);
    });

    it("while the program runs, ▶ does not go past the cycles already determined", async () => {
        run(loadUse());
        const w = await mountStep();
        expect(w.find(".cyc-cnow").text()).toBe("3 / 4"); // cycle 4: sub waits in IF, nothing is fetched
        await press(w, "▶");
        expect(w.find(".cyc-cnow").text()).toBe("4 / 4");
        expect(button(w, "▶").attributes("disabled")).toBeDefined();
    });

    it("when the program stops without another instruction, ▶ can show the rest", async () => {
        run(loadUse());
        const w = await mountStep();
        status.execution_index = -1; // e.g. the program ran past its last instruction
        pipelineClock.ended = true;
        await w.vm.$nextTick();
        expect(w.find(".cyc-cnow").text()).toBe("3 / 8");
        expect(button(w, "▶").attributes("disabled")).toBeUndefined();
    });

    it("in Live the Step button runs instructions, not cycles", async () => {
        run(loadUse());
        const w = await mountStep();
        await press(w, "Live");
        expect(pipelineClock.active).toBe(false);
    });

    it("a program too long for the grid goes back to one instruction per Step", async () => {
        run(Array.from({ length: 251 }, () => add("x1")));
        await mountStep();
        expect(pipelineClock.active).toBe(false);
    });

    it("says that registers and memory are ahead of the diagram", async () => {
        run(loadUse());
        const w = await mountStep();
        expect(w.find(".cyc-regs-note").text()).toContain("IF");
    });

    it("a reset goes back to the start", async () => {
        run(loadUse());
        const w = await mountStep();
        (coreEvents as unknown as Emitter).emit("registers-reset", undefined);
        await w.vm.$nextTick();
        expect(pipelineClock.cursor).toBe(0);
        expect(pipelineClock.nextIf).toBe(1);
    });
});

/** Program rows as the assembler leaves them (only what the view reads). */
const program = (...loaded: string[]) =>
    setInstructions(loaded.map((l, i) => ({ Address: "0x" + (i * 4).toString(16), loaded: l, user: l })));
const finishedView = async (traces: DatapathTrace[]) => {
    run(traces);
    status.execution_index = -2;
    return mountStep();
};
const rowNames = (w: Wrapper) => w.findAll(".cyc-grid tbody tr").map(r => r.find("th").text());

describe("CyclesView — one column per clock, like a real pipeline", () => {
    it("draws the instruction that waits in IF", async () => {
        const w = await finishedView(loadUse());
        await press(w, "▶", 3); // cycle 4
        const held = w.findAll(".cyc-grid .stg.held");
        expect(held).toHaveLength(1);
        expect(boxes(w)).toMatchObject({ IF: "sub · stall", ID: "add · stall", MEM: "lw" });
    });

    it("shows an instruction only from the cycle in which it is fetched", async () => {
        const w = await finishedView(loadUse());
        expect(rowNames(w)).toEqual(["lw x6, 0(x5)"]);
        await press(w, "▶");
        expect(rowNames(w)).toHaveLength(2);
        await press(w, "Live");
        expect(rowNames(w)).toHaveLength(3);
    });

    it("draws the instruction discarded by a taken branch, after the branch", async () => {
        program("beq x0, x0, 8", "addi x7, x0, 99", "add x1, x0, x0");
        const w = await finishedView([
            trace("beq x0, x0, 8", { rs1: "x0", rs2: "x0", imm: "8" }, { type: "Conditional bifurcation", branchTaken: true, pc: "0x0" }),
            trace("add x1, x0, x0", { rd: "x1", rs1: "x0", rs2: "x0" }, { pc: "0x8" }),
        ]);
        expect(rowNames(w)).toEqual(["beq x0, x0, 8"]);
        await press(w, "▶");
        expect(rowNames(w)).toEqual(["beq x0, x0, 8", "addi x7, x0, 99"]);
        expect(w.findAll(".cyc-grid tr.wrong-path")).toHaveLength(1);
        expect(boxes(w)).toMatchObject({ IF: "addi", ID: "beq" });
        await press(w, "▶");
        expect(rowNames(w)).toEqual(["beq x0, x0, 8", "addi x7, x0, 99", "add x1, x0, x0"]);
        expect(boxes(w)).toMatchObject({ IF: "add", EX: "beq" });
    });

    it("does not invent an instruction beyond the end of the program", async () => {
        program("beq x0, x0, 0");
        const w = await finishedView([
            trace("beq x0, x0, 0", { rs1: "x0", rs2: "x0", imm: "0" }, { type: "Conditional bifurcation", branchTaken: true, pc: "0x0" }),
        ]);
        await press(w, "Live");
        expect(w.findAll(".cyc-grid tr.wrong-path")).toHaveLength(0);
    });

    it("a branch at the end of the program does not hide the discarded instructions of the next ones", async () => {
        program("beq x0, x0, 4", "beq x0, x0, -4");
        const taken = (pc_: string, imm: string) =>
            trace(`beq x0, x0, ${imm}`, { rs1: "x0", rs2: "x0", imm }, { type: "Conditional bifurcation", branchTaken: true, pc: pc_ });
        const w = await finishedView([taken("0x4", "-4"), taken("0x0", "4"), taken("0x4", "-4")]);
        await press(w, "Live");
        expect(w.findAll(".cyc-grid tr.wrong-path").map(r => r.find("th").text())).toEqual(["beq x0, x0, -4"]);
    });

    it("the statistics are those of the cycles already run", async () => {
        const w = await finishedView(loadUse());
        const card = (label: string) => w.findAll(".cyc-stats .stat").find(s => s.find(".l").text() === label)!.find(".n").text();
        expect([card("Cycles"), card("Instructions"), card("CPI"), card("RAW stalls")]).toEqual(["1", "0", "—", "0"]);
        await press(w, "▶", 4); // cycle 5
        expect([card("Cycles"), card("Instructions"), card("CPI"), card("RAW stalls")]).toEqual(["5", "1", "5.000", "1"]);
        await press(w, "Live");
        expect([card("Cycles"), card("Instructions")]).toEqual(["8", "3"]);
    });

    it("publishes the stage of each address for the code table, and withdraws it when closed", async () => {
        const w = await finishedView(loadUse());
        await press(w, "▶", 2); // cycle 3
        expect(pipelineClock.stages).toEqual({ 0: ["EX"], 4: ["ID"], 8: ["IF"] });
        w.unmount();
        expect(pipelineClock.stages).toEqual({});
    });
});

describe("CyclesView — registers in the current cycle", () => {
    const values = (before: Record<string, string>, after: Record<string, string>) => ({
        dest: "rd",
        operandValuesBefore: before,
        operandValuesAfter: after,
    });
    const program2 = () => [
        trace("addi x5, x0, 7", { rd: "x5", rs1: "x0", imm: "7" }, values({ rd: "0", rs1: "0" }, { rd: "7", rs1: "0" })),
        trace("add x6, x5, x5", { rd: "x6", rs1: "x5", rs2: "x5" }, values({ rd: "0", rs1: "7", rs2: "7" }, { rd: "14", rs1: "7", rs2: "7" })),
    ];
    const reg = (w: Wrapper, name: string) => w.findAll(".cyc-regs .creg").find(r => r.find(".rn").text().startsWith(name));

    it("a result is not shown when the instruction is in IF", async () => {
        const w = await finishedView(program2());
        expect(reg(w, "x5")!.find(".rv").text()).toBe("0");
        expect(reg(w, "x5")!.find(".rw").text()).toContain("addi");
    });

    it("it is marked as available after EX and becomes the value in WB", async () => {
        const w = await finishedView(program2());
        await press(w, "▶", 3); // cycle 4: addi in MEM
        expect(reg(w, "x5")!.find(".rv").text()).toBe("0");
        expect(reg(w, "x5")!.find(".rp").text()).toContain("7");
        expect(reg(w, "x5")!.find(".rp").classes()).toContain("c-ex");
        await press(w, "▶"); // cycle 5: WB
        expect(reg(w, "x5")!.find(".rv").text()).toBe("7");
        expect(reg(w, "x5")!.find(".rp").exists()).toBe(false);
    });

    it("negative values are shown with sign and addresses in hexadecimal", async () => {
        const w = await finishedView([
            trace("addi x5, x0, -1", { rd: "x5", rs1: "x0", imm: "-1" }, values({ rd: "2097152", rs1: "0" }, { rd: "4294967295", rs1: "0" })),
        ]);
        expect(reg(w, "x5")!.find(".rv").text()).toBe("0x200000");
        await press(w, "▶", 4);
        expect(reg(w, "x5")!.find(".rv").text()).toBe("-1");
    });
});
