import { test, expect, type Page } from "@playwright/test";

/**
 * A debug session must survive view and tab switches (UdL):
 * the highlighted current instruction, the data stored in memory and the datapath trace stay
 * when the user goes to the editor and back, or switches the data tabs.
 *
 * Root cause fixed: the editor's semantic validation (run when the editor opens and on every
 * change) assembled the program through the normal path, which zeroed the memory, rewrote the
 * data segment and replaced the instruction table objects.
 */

const PROGRAM = `.data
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

// `App.vue › loadFromURI` decodes the parameters with decodeURI, so encode with encodeURI
// (the program has no `#`, `&` or `+`).
const URI = "/?architecture=" + encodeURI("RISC-V (RV32IMFD)") + "&asm=" + encodeURI(PROGRAM);

async function loadAndAssemble(page: Page) {
    await page.goto(URI);
    await page.waitForLoadState("domcontentloaded");
    // the URI loader opens the editor with the code; "Assemble" (not "Assemble & Run": the
    // session must stay at the first instruction) assembles and stays in the editor
    const assembleButton = page.getByRole("button", { name: "Assemble", exact: true }).first();
    await expect(assembleButton).toBeVisible({ timeout: 20_000 });
    await assembleButton.click();
    await expect(page.locator(".assembled-success").first()).toBeVisible({ timeout: 20_000 });
    await page.locator('[title="Simulator"]').click();
    await expect(page.getByRole("button", { name: "Step" }).first()).toBeVisible({ timeout: 20_000 });
}

const currentRow = (page: Page) => page.locator("#inst_table tbody tr.table-success");
const stepButton = (page: Page) => page.getByRole("button", { name: "Step" }).first();

async function editorRoundTrip(page: Page) {
    await page.locator('[title="Editor"]').click();
    await expect(page.locator(".monaco-editor").first()).toBeVisible();
    // the semantic validation runs when the editor opens; give it time to finish
    await page.waitForTimeout(1500);
    await page.locator('[title="Simulator"]').click();
    await expect(stepButton(page)).toBeVisible();
}

test.describe("Debug session survives view and tab switches", () => {
    test("the current-instruction highlight is kept after visiting the editor and the data tabs", async ({ page }) => {
        await loadAndAssemble(page);
        await stepButton(page).click();
        await stepButton(page).click();
        await expect(currentRow(page)).toHaveCount(1);
        const before = (await currentRow(page).innerText()).trim();
        expect(before).toContain("li t1");

        await editorRoundTrip(page);
        await expect(currentRow(page)).toHaveCount(1);
        expect((await currentRow(page).innerText()).trim()).toBe(before);

        for (const tab of ["Memory", "Datapath", /Registers|INT/]) {
            await page.getByRole("button", { name: tab }).first().click();
            await expect(currentRow(page)).toHaveCount(1);
        }
        expect((await currentRow(page).innerText()).trim()).toBe(before);
    });

    test("data stored in memory before visiting the editor is still there afterwards", async ({ page }) => {
        await loadAndAssemble(page);
        // auipc + addi (la), li, sw
        for (let i = 0; i < 4; i++) await stepButton(page).click();
        await expect(currentRow(page)).toContainText("lw t2");

        await editorRoundTrip(page);

        await stepButton(page).click(); // lw t2, 0(t0) → 0x55 only if the store survived
        await page.getByRole("button", { name: /Registers|INT/ }).first().click();
        await expect(page.locator(".register-row", { hasText: /x7 \| t2/ })).toContainText("00000055");
    });

    test("the Datapath tab opened after stepping shows the last executed instruction", async ({ page }) => {
        await loadAndAssemble(page);
        await stepButton(page).click();
        await stepButton(page).click();
        await page.getByRole("button", { name: "Datapath" }).click();
        await expect(page.locator(".dp-summary")).toBeVisible();
        await expect(page.locator(".dp-summary")).toContainText(/addi|auipc/);
    });
});
