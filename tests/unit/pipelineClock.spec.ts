/**
 * Unit tests for the clock of the Cycles view (UdL extension): what one press of Step does
 * while that view is on screen. Run: `npm run test:unit`.
 */
import { describe, it, expect } from "vitest";
import { clockAction, type PipelineClock } from "@/web/components/simulator/pipelineClock.mts";

const clock = (over: Partial<PipelineClock> = {}): PipelineClock => ({
    active: true,
    cursor: 0,
    nextIf: 1,
    lastCycle: 0,
    ended: false,
    ...over,
});

describe("clockAction", () => {
    it("executes the first instruction in cycle 1", () => {
        expect(clockAction(clock(), false)).toBe("execute");
    });

    it("executes an instruction when its IF is the next cycle", () => {
        expect(clockAction(clock({ cursor: 4, nextIf: 5, lastCycle: 9 }), false)).toBe("execute");
    });

    it("only advances the clock in a stall or bubble cycle", () => {
        expect(clockAction(clock({ cursor: 4, nextIf: 6, lastCycle: 9 }), false)).toBe("advance");
    });

    it("drains the pipeline after the program has ended, up to the last WB", () => {
        expect(clockAction(clock({ cursor: 15, nextIf: 13, lastCycle: 16 }), true)).toBe("advance");
        expect(clockAction(clock({ cursor: 16, nextIf: 13, lastCycle: 16 }), true)).toBe("none");
    });

    it("walks forward from an earlier cycle the user went back to", () => {
        expect(clockAction(clock({ cursor: 2, nextIf: 6, lastCycle: 9 }), false)).toBe("advance");
    });

    it("a cursor beyond the last cycle counts as the last cycle", () => {
        expect(clockAction(clock({ cursor: 1e9, nextIf: 13, lastCycle: 16 }), true)).toBe("none");
    });

    it("outside the Cycles view a Step is an instruction", () => {
        const c = clock({ active: false, cursor: 4, nextIf: 6, lastCycle: 9 });
        expect(clockAction(c, false)).toBe("execute");
        expect(clockAction(c, true)).toBe("none");
    });
});
