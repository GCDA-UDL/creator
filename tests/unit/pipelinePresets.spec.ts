/**
 * Pipeline presets and effective configuration (UdL extension): one definition shared by
 * the Cycles view and the Schematic's live hazard/forwarding state.
 * Run: `npm run test:unit`.
 */
import { describe, it, expect } from "vitest";
import { DEFAULT_PIPELINE_CONFIG, RIPES_PIPELINE_CONFIG } from "@/core/trace/pipelineModel.mts";
import { PIPELINE_PRESETS, effectivePipelineConfig } from "@/core/trace/pipelinePresets.mts";

describe("PIPELINE_PRESETS", () => {
    it("ships the five named presets, in display order", () => {
        expect(Object.keys(PIPELINE_PRESETS)).toEqual([
            "P&H textbook",
            "MIPS classic",
            "No forwarding",
            "Predicted (BTB)",
            "Ripes (RV5S)",
        ]);
    });

    it("'P&H textbook' is the default configuration and 'Ripes (RV5S)' the Ripes one", () => {
        expect(PIPELINE_PRESETS["P&H textbook"]).toEqual(DEFAULT_PIPELINE_CONFIG);
        expect(PIPELINE_PRESETS["Ripes (RV5S)"]).toEqual(RIPES_PIPELINE_CONFIG);
    });

    it("every preset defines every knob, so no view needs defaults of its own", () => {
        const keys = Object.keys(DEFAULT_PIPELINE_CONFIG).sort();
        for (const [name, preset] of Object.entries(PIPELINE_PRESETS)) {
            expect(Object.keys(preset).sort(), name).toEqual(keys);
        }
    });

    it("the remaining presets differ from the textbook one only in their own knob", () => {
        expect(PIPELINE_PRESETS["No forwarding"]).toEqual({ ...DEFAULT_PIPELINE_CONFIG, forwarding: false });
        expect(PIPELINE_PRESETS["Predicted (BTB)"]).toEqual({ ...DEFAULT_PIPELINE_CONFIG, btb: true });
        expect(PIPELINE_PRESETS["MIPS classic"]).toEqual({ ...DEFAULT_PIPELINE_CONFIG, delaySlot: true });
    });
});

describe("effectivePipelineConfig", () => {
    it("fills the knobs a stored configuration lacks with the defaults", () => {
        expect(effectivePipelineConfig({ branchStage: "EX" }, "riscv")).toEqual({ ...DEFAULT_PIPELINE_CONFIG, branchStage: "EX" });
        expect(effectivePipelineConfig({}, "riscv")).toEqual(DEFAULT_PIPELINE_CONFIG);
    });

    it("applies the delay slot only on MIPS (RISC-V and ARM have none)", () => {
        expect(effectivePipelineConfig({ delaySlot: true }, "mips").delaySlot).toBe(true);
        expect(effectivePipelineConfig({ delaySlot: true }, "MIPS").delaySlot).toBe(true);
        expect(effectivePipelineConfig({ delaySlot: true }, "riscv").delaySlot).toBe(false);
        expect(effectivePipelineConfig({ delaySlot: true }, undefined).delaySlot).toBe(false);
        expect(effectivePipelineConfig({ delaySlot: false }, "mips").delaySlot).toBe(false);
    });

    it("does not modify the configuration it is given", () => {
        const stored = { delaySlot: true, forwarding: false };
        effectivePipelineConfig(stored, "riscv");
        expect(stored).toEqual({ delaySlot: true, forwarding: false });
    });
});
