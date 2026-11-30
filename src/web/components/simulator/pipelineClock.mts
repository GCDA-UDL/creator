/**
 * Clock of the Cycles view, shared with the execution buttons (UdL extension).
 *
 * The engine runs one whole instruction per step and the pipeline timing is computed
 * afterwards, so an engine step is not a clock cycle: a stall, a bubble or the final drain
 * belongs to no instruction. While the Cycles view is on screen the Step button follows this
 * clock instead, as F7 in WinMIPS64: the next instruction is executed when its IF cycle
 * arrives and the other presses only move the clock.
 *
 * Pure browser glue — no engine access. Licence: LGPL-3.0 (same as CREATOR).
 */
import { reactive } from "vue";

export interface PipelineClock {
    /** The Cycles view is on screen and follows the clock (not "Live", not truncated). */
    active: boolean;
    /** Cycle shown (0 = nothing has been executed). */
    cursor: number;
    /** Cycle in which the next instruction to execute enters IF. */
    nextIf: number;
    /** Last cycle (WB) of the instructions executed so far. */
    lastCycle: number;
    /** The program has ended, normally or with an error. */
    ended: boolean;
    /** Stages that hold the instruction of each address in the current cycle (for the code table). */
    stages: Record<number, string[]>;
}

export const pipelineClock = reactive<PipelineClock>({
    active: false,
    cursor: 0,
    nextIf: 1,
    lastCycle: 0,
    ended: false,
    stages: {},
});

/** Stage whose colour a functional unit takes: M1..Mn, A1..An and DIV are in EX. */
export function stageGroup(stage: string): string {
    return stage === "DIV" || /^[MA]\d+$/.test(stage) ? "EX" : stage;
}

/** Row variant of the code table for an address held in some stages (the youngest one decides). */
export function stageVariant(stages: readonly string[] | undefined): string {
    const youngest = stages?.[stages.length - 1];
    return youngest === undefined ? "" : "pl-" + stageGroup(youngest).toLowerCase();
}

/** What one press of Step does: run the next instruction, move the clock, or nothing. */
export type ClockAction = "execute" | "advance" | "none";

/**
 * @param c clock state
 * @param finished the program has ended (the pipeline may still have to drain)
 */
export function clockAction(c: Readonly<PipelineClock>, finished: boolean): ClockAction {
    if (c.active) {
        const next = Math.min(c.cursor, c.lastCycle) + 1;
        const fetches = !finished && next >= c.nextIf;
        if (!fetches && next <= c.lastCycle) return "advance";
    }
    return finished ? "none" : "execute";
}

/** Moves the clock one cycle forward. */
export function tickClock(c: PipelineClock): void {
    c.cursor = Math.min(c.cursor, c.lastCycle) + 1;
}

/** Moves the clock to the last cycle (e.g. when a Run has finished). */
export function clockToEnd(c: PipelineClock): void {
    c.cursor = Number.MAX_SAFE_INTEGER; // the views clamp it to the last cycle
}
