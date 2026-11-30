/**
 * Component tests for the Cycles (pipeline timeline) view (UdL extension): what the view
 * says about the model's output — stall explanations, statistic labels, presets.
 * Run: `npm run test:unit`.
 */
import { describe, it, expect, beforeEach } from "vitest";
import { mount } from "@vue/test-utils";
import CyclesView from "@/web/components/simulator/CyclesView.vue";
import { coreEvents } from "@/core/events.mts";
import { startExecutionHistory, clearExecutionHistory } from "@/core/trace/executionHistory.mts";
import { DATAPATH_TRACE_EVENT, type DatapathTrace } from "@/core/trace/datapathTrace.mts";
import { PIPELINE_PRESETS } from "@/core/trace/pipelinePresets.mts";
import { saveCyclesConfig } from "@/web/components/simulator/pipelineConfigStore.mts";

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

beforeEach(() => {
    localStorage.clear();
    clearExecutionHistory();
    startExecutionHistory();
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
