import { describe, it, expect } from "vitest";
import { readFileSync, readdirSync, existsSync, statSync } from "node:fs";
import { join } from "node:path";

/**
 * Structural validation of the «UdL · EC2» example sets (course material of EC2, Universitat de Lleida):
 *  - every `udl-ec2-*` set is registered for RV32IMFD and points to an existing list file,
 *  - ids are unique across all EC2 sets (they are used in deep links: ?example_set=…&example=…),
 *  - every list entry resolves to an existing .s with the source header, `main:` and an `ecall`,
 *  - no orphan .s files under examples/udl-ec2/**.
 * Assembly in the real app is checked end-to-end in tests/e2e/examples-ec2.spec.ts.
 */

const ROOT = process.cwd();
const ex = (p: string) => join(ROOT, p);

interface SetEntry { name: string; id: string; group?: string; architecture: string; url: string; description: string }
interface Example { name: string; id: string; url: string; description: string }

const allSets: SetEntry[] = JSON.parse(readFileSync(ex("examples/example_set.json"), "utf8"));
const ec2Sets = allSets.filter(s => s.id.startsWith("udl-ec2-"));

describe("UdL · EC2 example sets — registration", () => {
    it("registers the 9 EC2 sets, all for RISC-V (RV32IMFD), with existing list files", () => {
        expect(ec2Sets.length).toBe(9);
        for (const s of ec2Sets) {
            expect(s.architecture).toBe("RISC-V (RV32IMFD)");
            expect(s.url.startsWith("examples/udl-ec2/")).toBe(true);
            expect(existsSync(ex(s.url))).toBe(true);
        }
    });

    it("keeps the sets under review in their own section, after the book sets", () => {
        const review = ec2Sets.filter(s => s.group);
        expect(review.map(s => s.id)).toEqual(["udl-ec2-s1", "udl-ec2-s2", "udl-ec2-s3", "udl-ec2-s4", "udl-ec2-penjat", "udl-ec2-teoria"]);
        expect(new Set(review.map(s => s.group)).size).toBe(1);
        expect(ec2Sets.slice(0, 3).every(s => !s.group && s.id.startsWith("udl-ec2-llibre"))).toBe(true);
    });

    it("uses unique example ids across all EC2 sets", () => {
        const ids = ec2Sets.flatMap(s => (JSON.parse(readFileSync(ex(s.url), "utf8")) as Example[]).map(e => e.id));
        expect(new Set(ids).size).toBe(ids.length);
    });
});

const referenced = new Set<string>();

for (const set of ec2Sets) {
    describe(`set: ${set.name}`, () => {
        const list: Example[] = JSON.parse(readFileSync(ex(set.url), "utf8"));
        list.forEach(e => referenced.add(e.url.replace(/\\/g, "/")));

        it("has a non-empty list", () => {
            expect(list.length).toBeGreaterThan(1);
        });

        for (const e of list) {
            it(`example "${e.name}" resolves to a valid program`, () => {
                expect(e.name && e.id && e.url && e.description).toBeTruthy();
                const p = ex(e.url);
                expect(existsSync(p)).toBe(true);
                const src = readFileSync(p, "utf8");
                expect(src).toContain("# Font:");
                expect(src).toContain("# Autors:");
                expect(src).toContain("main:");
                expect(src).toContain("ecall");
                expect(src).not.toContain(" "); // no non-breaking spaces from the .docx
            });
        }
    });
}

describe("UdL · EC2 example programs — no orphans", () => {
    it("every .s under examples/udl-ec2/** is referenced by a list", () => {
        const base = "examples/udl-ec2";
        const found: string[] = [];
        for (const d of readdirSync(ex(base))) {
            const dir = join(base, d);
            if (!statSync(ex(dir)).isDirectory()) continue;
            for (const f of readdirSync(ex(dir))) {
                if (f.endsWith(".s")) found.push(`${base}/${d}/${f}`);
            }
        }
        expect(found.length).toBeGreaterThan(0);
        expect(found.filter(f => !referenced.has(f))).toEqual([]);
    });
});
