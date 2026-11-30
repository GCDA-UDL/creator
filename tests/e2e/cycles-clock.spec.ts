import { test, expect, type Page } from "@playwright/test";

/**
 * In the Cycles view one press of Step is one clock cycle (UdL), as F7 in WinMIPS64: the next
 * instruction runs when its IF cycle arrives and Step goes on until the last WB. Everywhere
 * else Step is one instruction, as always.
 *
 * Program: `la` = auipc + addi, a load-use bubble (`add` waits in ID in cycle 6, `sub` in IF), a
 * branch that waits one cycle for `sub` (cycle 9) and is taken. 9 instructions, 16 cycles = 9 + 4 + 2 RAW + 1 taken;
 * the same stalls as winmips64.exe for the equivalent MIPS64 program.
 */
const PROGRAM = `.data
a: .word 5
.text
main:
    la t0, a
    lw t1, 0(t0)
    add t2, t1, t1
    sub t3, t2, t1
    beq t3, t1, fi
    addi t4, x0, 99
fi:
    addi t5, x0, 7
    li a7, 10
    ecall
`;
const URI = "/?architecture=" + encodeURI("RISC-V (RV32IMFD)") + "&asm=" + encodeURI(PROGRAM);

const step = (page: Page) => page.getByRole("button", { name: "Step", exact: true }).first();
const finished = (page: Page) => page.getByRole("button", { name: /Finished/ }).first();
const cycle = async (page: Page) =>
    parseInt((await page.locator(".cyc-cnow").innerText()).split("/")[0]!.trim(), 10);
const boxes = async (page: Page) =>
    (await page.locator(".cyc-pipe .pbox .pocc").allInnerTexts()).map(t => t.trim());

async function load(page: Page) {
    await page.goto(URI);
    await page.waitForLoadState("domcontentloaded");
    const assemble = page.getByRole("button", { name: "Assemble", exact: true }).first();
    await expect(assemble).toBeVisible({ timeout: 20_000 });
    await assemble.click();
    await expect(page.locator(".assembled-success").first()).toBeVisible({ timeout: 20_000 });
    await page.locator('[title="Simulator"]').click();
    await expect(step(page)).toBeVisible({ timeout: 20_000 });
}

async function openCycles(page: Page) {
    await page.getByRole("button", { name: "Datapath" }).first().click();
    await page.getByRole("button", { name: "Cycles", exact: true }).click();
    await expect(page.locator(".cyc-view")).toBeVisible();
}

test.describe("Cycles view: one Step is one clock cycle", () => {
    test("every Step advances exactly one cycle, bubbles and final drain included", async ({ page }) => {
        await load(page);
        await openCycles(page);
        for (let c = 1; c <= 16; c++) {
            await expect(finished(page)).toHaveCount(0);
            await step(page).click();
            await expect.poll(() => cycle(page)).toBe(c);
        }
        await expect(finished(page)).toBeVisible();
        expect(await boxes(page)).toEqual(["—", "—", "—", "—", "ecall"]);
    });

    test("every instruction in flight is in its own box", async ({ page }) => {
        await load(page);
        await openCycles(page);
        for (let c = 1; c <= 4; c++) await step(page).click();
        await expect.poll(() => cycle(page)).toBe(4);
        expect(await boxes(page)).toEqual(["add", "lw", "addi", "auipc", "—"]);
    });

    test("a bubble cycle does not execute any instruction", async ({ page }) => {
        await load(page);
        await openCycles(page);
        for (let c = 1; c <= 5; c++) await step(page).click(); // cycle 5: IF of sub
        const next = page.locator("#inst_table tbody tr", { has: page.locator(".execution-badge", { hasText: "next" }) });
        await expect(next).toContainText("beq t3");
        await step(page).click(); // cycle 6: `add` waits in ID and `sub` in IF, nothing is fetched
        await expect.poll(() => cycle(page)).toBe(6);
        await expect(next).toContainText("beq t3");
        expect(await boxes(page)).toEqual(["sub · stall", "add · stall", "—", "lw", "addi"]);
        await step(page).click(); // cycle 7: IF of beq
        await expect.poll(() => cycle(page)).toBe(7);
        await expect(next).toContainText("addi t5");
    });

    test("the discarded instruction is drawn after the taken branch", async ({ page }) => {
        await load(page);
        await openCycles(page);
        for (let c = 1; c <= 8; c++) await step(page).click();
        await expect.poll(() => cycle(page)).toBe(8);
        await expect(page.locator(".cyc-grid tr.wrong-path th")).toHaveText("addi x29, x0, 99");
        expect((await boxes(page))[0]).toBe("addi");
        await step(page).click();
        await step(page).click(); // cycle 10: the target takes IF
        await expect.poll(() => cycle(page)).toBe(10);
        expect(await boxes(page)).toEqual(["addi", "—", "beq", "—", "sub"]);
    });

    test("the code table is coloured by stage while the view is open", async ({ page }) => {
        await load(page);
        await openCycles(page);
        for (let c = 1; c <= 4; c++) await step(page).click();
        await expect.poll(() => cycle(page)).toBe(4);
        const row = (asm: string) => page.locator("#inst_table tbody tr", { hasText: asm }).first();
        await expect(row("add t2")).toHaveClass(/table-pl-if/);
        await expect(row("lw t1")).toHaveClass(/table-pl-id/);
        await expect(row("addi t0, t0, 0")).toHaveClass(/table-pl-ex/);
        await expect(row("auipc")).toHaveClass(/table-pl-mem/);
        await expect(row("sub t3")).not.toHaveClass(/table-pl-/);
        await expect(row("lw t1").locator(".stage-badge")).toHaveText("ID");
        // colours really painted, and withdrawn outside the view
        const bg = (asm: string) => row(asm).locator("td").first().evaluate(e => getComputedStyle(e).backgroundColor);
        expect(await bg("add t2")).toBe("rgb(253, 216, 53)");
        await page.getByRole("button", { name: "Memory" }).first().click();
        await expect(row("lw t1")).not.toHaveClass(/table-pl-/);
        await expect(page.locator("#inst_table tbody tr.table-success")).toContainText("sub t3");
    });

    test("registers and statistics are those of the current cycle", async ({ page }) => {
        await load(page);
        await openCycles(page);
        const reg = (name: string) => page.locator(".cyc-regs .creg", { has: page.locator(".rn", { hasText: new RegExp("^" + name + "\\b") }) });
        const stat = (label: string) => page.locator(".cyc-stats .stat", { hasText: label }).first().locator(".n");
        for (let c = 1; c <= 4; c++) await step(page).click(); // `add` has been executed by the engine, it is in IF
        await expect.poll(() => cycle(page)).toBe(4);
        await expect(stat("Cycles")).toHaveText("4");
        await expect(stat("Instructions")).toHaveText("0");
        await expect(reg("x7").locator(".rv")).toHaveText("0");
        await expect(reg("x7").locator(".rw")).toContainText("add");
        for (let c = 5; c <= 8; c++) await step(page).click(); // cycle 8: add in MEM
        await expect.poll(() => cycle(page)).toBe(8);
        await expect(reg("x7").locator(".rv")).toHaveText("0");
        await expect(reg("x7").locator(".rp")).toContainText("10");
        await step(page).click(); // cycle 9: add in WB
        await expect.poll(() => cycle(page)).toBe(9);
        await expect(reg("x7").locator(".rv")).toHaveText("10");
        await expect(stat("Instructions")).toHaveText("4");
    });

    test("outside the Cycles view Step is still one instruction", async ({ page }) => {
        await load(page);
        for (let i = 0; i < 9; i++) await step(page).click();
        await expect(finished(page)).toBeVisible();
    });

    test("Run in the Cycles view ends in Finished, at the last cycle", async ({ page }) => {
        await load(page);
        await openCycles(page);
        await page.getByRole("button", { name: "Run", exact: true }).first().click();
        await expect(finished(page)).toBeVisible({ timeout: 10_000 });
        await expect.poll(() => cycle(page)).toBe(16);
    });

    test("leaving the view and coming back keeps the cycle", async ({ page }) => {
        await load(page);
        await openCycles(page);
        for (let c = 1; c <= 5; c++) await step(page).click();
        await expect.poll(() => cycle(page)).toBe(5);
        await page.getByRole("button", { name: "Memory" }).first().click();
        await openCycles(page);
        await expect.poll(() => cycle(page)).toBe(5);
        await step(page).click();
        await expect.poll(() => cycle(page)).toBe(6);
    });
});
