/**
 * Dry-run assembly (UdL extension).
 *
 * The editor's semantic validation assembles the source on every change to draw error
 * markers. Before this option existed, that validation went through the normal assembler
 * path, which zeroes the memory, rewrites the data segment, clears the memory hints and
 * replaces the instruction table objects. Switching to the editor while debugging therefore
 * wiped the session (highlight of the current instruction, stored data, memory tags).
 *
 * With `{ dryRun: true }` the assembler only checks the source and reports errors.
 *
 * The test uses the web assembler wrapper (the Deno WASM build is not shipped in the fork
 * checkout; the web one is), exactly as the UdL feasibility harness does.
 */
import * as creator from "@/core/core.mjs";
import { step } from "@/core/executor/executor.mjs";
import { instructions } from "@/core/assembler/assembler.mjs";
import { assembleCreator } from "@/core/assembler/creatorAssembler/web/creatorAssembler.mjs";
import { crex_findReg } from "@/core/register/registerLookup.mjs";
import { readRegister } from "@/core/register/registerOperations.mjs";
import { logger } from "@/core/utils/creator_logger.mjs";
import nodeAssert from "node:assert/strict";

// node:assert keeps the test runnable offline (no remote std import).
const assert = (cond: unknown, msg?: string) => nodeAssert.ok(cond, msg);
const assertEquals = (a: unknown, b: unknown, msg?: string) => nodeAssert.deepEqual(a, b, msg);
const assertStrictEquals = (a: unknown, b: unknown, msg?: string) => nodeAssert.strictEqual(a, b, msg);

const ARCH = new URL(
    "../../../../architecture/RISCV/RV32IMFD.yml",
    import.meta.url,
);

const PROGRAM = `
.data
v: .word 1
.text
main:
    la t0, v
    li t1, 0x55
    sw t1, 0(t0)
    lw t2, 0(t0)
    li a7, 10
    ecall
`;

const V_ADDR = 0x00200000n; // start of .data in RV32IMFD.yml

const wordAt = (addr: bigint) =>
    Array.from(creator.main_memory.readWord(addr) as Iterable<number>);

const reg = (name: string) => {
    const r = crex_findReg(name);
    return BigInt(readRegister(r.indexComp, r.indexElem));
};

/** Load RV32IMFD, assemble PROGRAM and execute up to the `sw` (v == 0x55 afterwards). */
async function debugSessionAfterStore() {
    logger.disable();
    const archText = Deno.readTextFileSync(ARCH);
    const la = creator.loadArchitecture(archText, []);
    assertEquals(la.status, "ok");
    creator.initCAPI("riscv");
    const ac = (await creator.assembly_compile(PROGRAM, assembleCreator)) as {
        status: string;
        msg?: string;
    };
    assertEquals(ac.status, "ok", ac.msg);
    // `la` expands to two instructions: step until the `sw` has executed (next one is the `lw`)
    for (let i = 0; i < 8 && !wordAt(V_ADDR).includes(0x55); i++) step();
    assert(wordAt(V_ADDR).includes(0x55), "the store must have reached memory");
}

Deno.test(
    "dry-run assembly keeps memory, highlights and execution state untouched",
    async () => {
        await debugSessionAfterStore();

        const first = instructions[0];
        instructions[1]._rowVariant = "info";
        instructions[2]._rowVariant = "success";
        const initBefore = creator.status.execution_init;

        const ok = (await assembleCreator(PROGRAM, false, false, {
            dryRun: true,
        })) as { status: string };
        assertEquals(ok.status, "ok");

        assert(wordAt(V_ADDR).includes(0x55), "data segment must not be reloaded");
        assertStrictEquals(instructions[0], first, "instruction objects must be kept");
        assertEquals(instructions[1]._rowVariant, "info");
        assertEquals(instructions[2]._rowVariant, "success");
        assertEquals(creator.status.execution_init, initBefore);

        // errors are still reported, with linter information, and still without side effects
        const bad = (await assembleCreator("main:\n    addi x1, x2\n", false, false, {
            dryRun: true,
        })) as { status: string; linter?: unknown };
        assertEquals(bad.status, "error");
        assert(bad.linter !== undefined, "linter info expected");
        assert(wordAt(V_ADDR).includes(0x55));
        assertStrictEquals(instructions[0], first);

        // the debug session continues where it was: next instruction is the `lw`
        step();
        assertEquals(reg("t2"), 0x55n);
    },
);

Deno.test(
    "a normal assembly (no dry run) still reloads the data segment",
    async () => {
        await debugSessionAfterStore();
        const r = (await assembleCreator(PROGRAM, false)) as { status: string };
        assertEquals(r.status, "ok");
        assert(wordAt(V_ADDR).includes(1), "initial value of v restored");
        assert(!wordAt(V_ADDR).includes(0x55));
    },
);
