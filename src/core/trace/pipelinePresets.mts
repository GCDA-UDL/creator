/**
 * Pipeline presets and effective configuration (UdL extension — T4 "cycle/pipeline timeline").
 *
 * Single definition of the named "Set Architecture" presets and of the rule that turns a
 * stored (possibly partial) configuration into the one the scheduler actually runs. Both
 * the Cycles view (preset buttons, timeline) and the Schematic view (live hazard /
 * forwarding state of the drawn circuit) use it, so they can never disagree.
 *
 * Pure: no DOM, no storage, no engine access.
 *
 * Licence: LGPL-3.0 (same as CREATOR).
 */
import { DEFAULT_PIPELINE_CONFIG, RIPES_PIPELINE_CONFIG, type PipelineConfig } from "./pipelineModel.mts";

/** A pipeline configuration with every knob set. */
export type FullPipelineConfig = Required<PipelineConfig>;

const TEXTBOOK = DEFAULT_PIPELINE_CONFIG as FullPipelineConfig;

/** Named presets, in display order. Each one sets every knob. */
export const PIPELINE_PRESETS: Record<string, FullPipelineConfig> = {
    // Patterson & Hennessy COD: forwarding, branch resolved in ID, H&P App. C unit latencies
    "P&H textbook": { ...TEXTBOOK },
    // the same pipeline with the MIPS branch delay slot (only takes effect on MIPS)
    "MIPS classic": { ...TEXTBOOK, delaySlot: true },
    "No forwarding": { ...TEXTBOOK, forwarding: false },
    "Predicted (BTB)": { ...TEXTBOOK, btb: true },
    // Ripes "5-Stage RISC-V Processor" (RV32_5S): cycle-exact against the Ripes CLI (see tests)
    "Ripes (RV5S)": { ...(RIPES_PIPELINE_CONFIG as FullPipelineConfig) },
};

/**
 * True for the ISAs with an architectural branch delay slot. It is a MIPS feature; RISC-V
 * and ARM dropped it (P&H COD RISC-V ed. §4.6 Elaboration).
 */
export function hasDelaySlot(plugin?: string | null): boolean {
    return String(plugin ?? "").toLowerCase() === "mips";
}

/**
 * The configuration the scheduler runs for a stored one on a given architecture `plugin`:
 * missing knobs take the textbook defaults and the delay slot applies only where the ISA
 * has one (so a "MIPS classic" preset left in storage does nothing on RISC-V).
 */
export function effectivePipelineConfig(cfg: Partial<PipelineConfig>, plugin?: string | null): FullPipelineConfig {
    const full = { ...TEXTBOOK, ...cfg } as FullPipelineConfig;
    full.delaySlot = hasDelaySlot(plugin) && full.delaySlot === true;
    return full;
}
