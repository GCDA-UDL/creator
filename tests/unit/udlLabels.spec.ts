/**
 * Interface language of the Datapath tab (UdL extension): the Schematic and Cycles labels are
 * available in English and Spanish, follow the browser language and can be changed by the user.
 * Run: `npm run test:unit`.
 */
import { describe, it, expect, beforeEach, vi, afterEach } from "vitest";
import { mount } from "@vue/test-utils";
import DatapathSchematic from "@/web/components/simulator/DatapathSchematic.vue";
import CyclesView from "@/web/components/simulator/CyclesView.vue";
import {
    LABELS,
    UI_LANGS,
    UI_LANG_EVENT,
    UI_LANG_KEY,
    detectUiLang,
    loadUiLang,
    saveUiLang,
} from "@/web/components/simulator/udlLabels.mts";

const stubs = { global: { stubs: { "font-awesome-icon": true } } };

const S = (...st: string[]) => st.map(stage => ({ stage, rtl: "" }));
/** lw x7, 4(x6) → x7 = 11, address 0x200004. */
const loadTrace = {
    pc: "0x10",
    instructionHex: "00432383",
    asm: "lw x7, 4(x6)",
    type: "Memory access",
    format: "I",
    microops: S("IF", "ID", "EX", "MEM", "WB"),
    operands: { rd: "x7", rs1: "x6", imm: "4" },
    operandValues: { rd: "11", rs1: "2097152" },
    dest: "rd",
    memAddress: "0x200004",
    memValue: "11",
    aluResult: "0x200004",
    nextPc: "0x14",
    unit: "alu",
    extensions: ["I", "M", "F", "D"],
    branchTaken: false,
};
const beqTrace = {
    ...loadTrace,
    asm: "beq x5, x7, 16",
    type: "Conditional bifurcation",
    format: "B",
    microops: S("IF", "ID", "EX"),
    operands: { rs1: "x5", rs2: "x7", imm: "16" },
    operandValues: { rs1: "6", rs2: "11" },
    dest: undefined,
    memAddress: undefined,
    memValue: undefined,
    aluResult: undefined,
    branchTaken: false,
    cond: false,
    branchTarget: "0x28",
    nextPc: "0x1c",
};

const schematic = (trace: unknown) =>
    mount(DatapathSchematic, {
        props: { trace: trace as never, plugin: "riscv" },
        ...stubs,
    });

beforeEach(() => localStorage.clear());
afterEach(() => vi.restoreAllMocks());

describe("language detection and storage", () => {
    it("Spanish for Spanish and for the co-official languages of the courses, English otherwise", () => {
        for (const l of ["es", "es-ES", "es-419", "ca", "ca-ES", "gl-ES", "eu"])
            expect(detectUiLang(l)).toBe("es");
        for (const l of ["en", "en-US", "fr-FR", "de", "pt-BR", "est", "", undefined])
            expect(detectUiLang(l)).toBe("en");
    });

    it("the stored choice wins over the browser language; an unknown value is ignored", () => {
        vi.spyOn(navigator, "language", "get").mockReturnValue("ca-ES");
        expect(loadUiLang()).toBe("es");
        localStorage.setItem(UI_LANG_KEY, "en");
        expect(loadUiLang()).toBe("en");
        localStorage.setItem(UI_LANG_KEY, "xx");
        expect(loadUiLang()).toBe("es");
    });

    it("saving the language persists it and notifies the other view", () => {
        const heard = vi.fn();
        window.addEventListener(UI_LANG_EVENT, heard);
        saveUiLang("es");
        expect(localStorage.getItem(UI_LANG_KEY)).toBe("es");
        expect(heard).toHaveBeenCalledTimes(1);
        window.removeEventListener(UI_LANG_EVENT, heard);
    });
});

describe("label tables", () => {
    it("every language defines exactly the same non-empty labels", () => {
        const keys = Object.keys(LABELS.en).sort();
        for (const lang of UI_LANGS) {
            expect(Object.keys(LABELS[lang]).sort()).toEqual(keys);
            for (const v of Object.values(LABELS[lang])) {
                const text =
                    typeof v === "function"
                        ? (v as (...a: unknown[]) => string)(1, 2, 3)
                        : v;
                expect(String(text).trim()).not.toBe("");
            }
        }
    });
});

describe("branch stage options", () => {
    // winmips64.exe, three programs (beq, loop with bnez, j): 1 branch-taken stall per taken branch
    it("WinMIPS64 is named with its one-cycle penalty (ID), not with EX", () => {
        for (const lang of UI_LANGS) {
            expect(LABELS[lang].cyclesBranchID).toContain("WinMIPS64");
            expect(LABELS[lang].cyclesBranchEX).not.toContain("WinMIPS64");
            expect(LABELS[lang].cyclesBranchEX).toContain("Ripes");
        }
    });
});

describe("Schematic", () => {
    it("English: branch badge, phase stepper, address and datum", async () => {
        saveUiLang("en");
        const w = schematic(loadTrace);
        await w.find("button.dp-clive").trigger("click");
        const txt = w.text();
        for (const s of ["Branch resolved in", "Phase", "Style", "addr = 0x200004", "data = 11"])
            expect(txt).toContain(s);
        for (const s of ["Salto resuelto", "Fase", "Estilo", "dir =", "dato ="])
            expect(txt).not.toContain(s);
    });

    it("English: a branch is 'taken' or 'not taken'", async () => {
        saveUiLang("en");
        const no = schematic(beqTrace);
        await no.find("button.dp-clive").trigger("click");
        expect(no.text()).toContain("PC ← 0x1c · not taken");
        const yes = schematic({ ...beqTrace, branchTaken: true, cond: true, nextPc: "0x28" });
        await yes.find("button.dp-clive").trigger("click");
        expect(yes.text()).toContain("PC ← 0x28 · taken");
    });

    it("Spanish keeps the labels used in the course material", async () => {
        saveUiLang("es");
        const w = schematic(loadTrace);
        await w.find("button.dp-clive").trigger("click");
        for (const s of ["Salto resuelto en", "Fase", "Estilo", "dir = 0x200004", "dato = 11"])
            expect(w.text()).toContain(s);
    });

    it("the Display panel changes the language of the mounted view", async () => {
        saveUiLang("es");
        const w = schematic(loadTrace);
        await w.find("button.dp-gear").trigger("click"); // Display
        await w.find("select.dp-lang").setValue("en");
        expect(w.text()).toContain("Branch resolved in");
        expect(localStorage.getItem(UI_LANG_KEY)).toBe("en");
    });
});

describe("Cycles", () => {
    it("follows the language, also when another view changes it", async () => {
        saveUiLang("en");
        const w = mount(CyclesView, stubs);
        await w.find(".cyc-gear").trigger("click"); // Pipeline config
        expect(w.text()).toContain("Branch resolved in");
        expect(w.text()).toContain("ecall drains the pipeline");
        expect(w.text()).toContain("(MIPS only)");
        saveUiLang("es");
        await w.vm.$nextTick();
        expect(w.text()).toContain("Branch resuelto en");
        expect(w.text()).toContain("ecall drena el pipeline");
        expect(w.text()).toContain("(solo MIPS)");
    });
});
