# UdL visual-architecture modules

Teaching extension of [CREATOR](https://github.com/creatorsim/creator) developed at the
Universitat de Lleida (fork [`GCDA-UDL/creator`](https://github.com/GCDA-UDL/creator),
LGPL-3.0, like CREATOR). It adds two views of the running program to the **Datapath** tab of the
simulator:

| View | What it shows | Replaces in our courses |
|---|---|---|
| **Schematic** | The drawn datapath of the loaded architecture, animated phase by phase (IF, ID, EX, MEM, WB) with the operands, the ALU output, the memory address and datum, the branch condition and the next PC of the executed instruction | KIT Von Neumann |
| **Cycles** | The instruction × cycle diagram of a configurable five-stage pipeline, with stalls by cause, forwarding marks, CPI and presets | WinMIPS64 |

The tab also contains the Blocks, Cache, Coherence and Virtual memory views, and the simulator a
Lab (memory-mapped I/O) tab; they are described in [`tests/manual/`](../tests/manual/README.md).

## Scope

| Architecture | Schematic | Cycles |
|---|---|---|
| RISC-V RV32IMFD and RV64IMFD (native engine) | two drawings: *CREATOR (P&H)* and *Ripes (RV5S)* | yes |
| MIPS-32 (native engine) | one drawing | yes, with delay slot |
| Custom architecture (YAML) | drawing from its `datapath:` block | yes, when its mnemonics follow RISC-V or MIPS |
| Z80 | no drawing (the generic Blocks view is available) | not intended: the timing rules are those of a RISC pipeline |
| RISC-V Sail (SRV32, SRV64) | the drawing appears, without live data | empty: the Sail engine emits no trace |

The modules observe the **native** execution engine. Instruction classes (load, store, branch,
control signals) are recognised by RISC-V and MIPS mnemonics.

## Quick start

Requirements and full instructions: [`docs/dev.md`](./dev.md) (Bun, the Rust toolchain with
`wasm-pack`, Deno for the command line).

```sh
git clone --recurse-submodules https://github.com/GCDA-UDL/creator.git
cd creator
git checkout <tag>        # e.g. the latest udl-visual-arch-v* tag
bun install
bun run wasm:web          # native assembler (Rust to WebAssembly)
bun run dev:web           # http://localhost:5173 unless --port is given
```

1. Choose **RISC-V (RV32IMFD)**.
2. **Examples** → set *UdL · Test Pipeline (Cycles)* → *Pipeline 02 · Load-use*.
3. Open **Datapath → Schematic** and press **Step**; use ◀ ▶ to walk the phases. Choose the drawing
   in **Style**.
4. Press **Reset**, open **Datapath → Cycles** and press **Step** once per clock cycle (or **Run** for
   the whole program); in **Pipeline config** choose a preset
   (*P&H textbook*, *MIPS classic*, *No forwarding*, *Predicted (BTB)*, *Ripes (RV5S)*).

The labels of both views are in English or Spanish. They follow the language of the browser and can
be changed in **Display** (Schematic) or **Pipeline config** (Cycles).

## Where things are

| Path | Contents |
|---|---|
| `src/core/trace/datapathTrace.mts` | per-instruction trace (format, operands before/after, address, datum, condition, next PC) |
| `src/core/trace/executionHistory.mts` | ordered list of executed instructions (5000 by default, adjustable) |
| `src/core/trace/pipelineModel.mts`, `pipelinePresets.mts` | pure timing model and named configurations |
| `src/core/executor/executor.mjs` | the hook that publishes the trace (failures are swallowed) |
| `src/web/components/simulator/DatapathSchematic.vue`, `CyclesView.vue` | the two views |
| `src/web/components/simulator/datapath/` | the drawings as data, and [how to write one](../src/web/components/simulator/datapath/README.md) |
| `examples/udl-tests/` | example programs of the modules |
| `examples/udl-ec2/` | the EC2 course programs (book, sessions 1–4, Penjat, theory slides) as example sets; see its [README](../examples/udl-ec2/README.md) |
| `tests/unit`, `tests/e2e`, `tests/manual` | unit tests, browser tests, validation plan for instructors |

## Relation to the upstream code

The extension is additive. Four behaviours of the application change:

- `li` on RV32 expands like the RISC-V toolchains by default (`addi`, `lui`, or `lui` + `addi`);
  `config.li_expansion: lui_addi` in the architecture YAML restores the previous expansion.
- each executed instruction, and each access to main memory, publishes an event for the views.
- the editor's semantic validation assembles the source as a *dry run* (`{ dryRun: true }` on the
  CREATOR assembler): it reports errors without reloading the program. Before, opening the editor
  while stepping zeroed the memory, reloaded the data segment and dropped the highlight of the
  current instruction. The Datapath tab also shows the last executed instruction when it is
  opened in the middle of a session (`tests/e2e/debug-state.spec.ts`).
- while the Cycles view is open, *Step* is one clock cycle, as F7 in WinMIPS64: the next instruction
  is executed when its IF cycle arrives, stalls and bubbles only move the clock, and *Step* goes on
  until the last WB (`pipelineClock.mts`, `tests/e2e/cycles-clock.spec.ts`). In every other view, in
  *Live* and beyond 250 instructions, *Step* is one instruction.
- the engine still executes whole instructions when they are fetched, so the Registers and Memory tabs
  are ahead of the diagram. The Cycles view works out, for the current cycle (`pipelineState.mts`):
  the value of each register (written in WB; with forwarding, available from the cycle after EX or MEM),
  the statistics so far and the stage of each instruction, which also colours the code table.
- the diagram draws the instruction that waits in IF while the previous one stalls in ID, and the
  instructions fetched after a taken (or mispredicted) branch and discarded. Their own hazards are not
  modelled, nothing is drawn after the exit call, nor with a delay slot (the engine does not execute it).

## Validation

`tests/unit/ripesParity.spec.ts` checks the *Ripes (RV5S)* preset against diagrams captured from
[Ripes](https://github.com/mortbopet/Ripes) (RV32_5S) for eight hazard programs. The comparison with
Ripes on the example programs of the repository is described in the article in preparation about
these modules.

```sh
npm run test:unit
npm run test:e2e
```

## Funding

This work has been granted by the Ministerio de Ciencia, Innovación y Universidades (MICIU)
AEI/10.13039/501100011033 under contract PID2023-146193OB-I00.

This work has also been supported by the Universitat de Lleida through the teaching innovation
project EPS_9 (2026 call for teaching innovation projects, Vicerectorat de Docència).
