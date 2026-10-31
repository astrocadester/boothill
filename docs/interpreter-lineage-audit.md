# Boot Hill — DNA Interpreter Lineage and Source Audit

**Revision:** v20261031-0004  
**Target:** original Midway Boot Hill 1977 Intel 8080 program, MAME `boothill`, four 2 KB ROM devices, CPU `$0000–$1FFF`.

## Result

Boot Hill preserves a **byte-for-byte 10-byte dispatch idiom** also present in Sea Wolf, Tornado Baseball, Double Play and Extra Inning. The bytecode command sets and game-state organization differ, but the table-indexed native execution mechanism belongs to the same recognizable DNA 8080 implementation family.

**This is not a confirmed direct Boot Hill → TERSE transfer.** Extra Bases and later Z80 TERSE runtimes instead use BC as a threaded instruction pointer, SP for a general data stack and IX for a separate control stack. The console Astrocade BIOS supplies a different Z80 macro interpreter that invokes native services with register-context argument masks.

## 1. Identical 8080 handler-table dispatch

| Program | 8080 dispatcher tail | Input pointer | Vector table / vocabulary |
| --- | --- | --- | --- |
| Sea Wolf | `$0482` | RAM `$2000` | Game-specific bytecode |
| Tornado Baseball | `$05D0` | RAM `$2000` | `$0992`, 26 entries |
| Double Play | `$068C` | RAM `$2000` | `$10A5`, 28 entries |
| Extra Inning | `$074F` | RAM `$2000` | `$120C`, 28 entries |
| **Boot Hill** | **`$0F95`** | **RAM `$2006`** | **`$1951`, 16 entries** |

All five include:

```asm
; Exact ROM bytes: 07 4F 06 00 09 7E 23 66 6F E9
RLCA                 ; convert token number to two-byte vector index
LD C,A               ; low byte of offset
LD B,$00
ADD HL,BC            ; HL starts at table base
LD A,(HL)            ; little-endian handler pointer
INC HL
LD H,(HL)
LD L,A
JP (HL)              ; enter native routine
```

This is a **full 10-byte native assembly match**, not a generic claim that all five games use tables. It is an identical sequence for converting an 8-bit token into a 16-bit native handler destination, conditional on a preloaded HL table base and opcode register A.

The Boot Hill interpreter prefix differs from the baseball runtime because it loads the script PC from `($2006)`, checks zero and branches directly to the frame scheduler at `$0F9F`. It then saves the advanced program pointer to `($2006)` and loads the handler-table base `$1951`. Boot Hill's zero token is **not a vector-table entry**; it exits to frame processing.

**Evidence:** [Boot Hill recovered source, around `$0F85–$0F9E`](../src/boothill.asm); [Boot Hill 16-word vector table](framework-lineage.md); [comparative DNA 8080 ROM audit](https://github.com/lizard43/dnaTERSE/blob/main/docs/INTERPRETER-ANCESTRY.md).

## 2. Boot Hill executable organization

- **Reset and interrupt vectors:** `$0000`, `$0008`, `$0010`.
- **Bytecode fetch/dispatch:** `$0F85–$0F9E`.
- **Zero-token native scheduler:** `$0F9F`; runs several native update/render operations.
- **Bytecode program pointer:** RAM `$2006`.
- **Sixteen native handler vectors:** `$1951`; commands `$01–$10`, with the special `$00` scheduler path.
- **Native-installed script roots:** `$1A91` and `$1AE7`.
- **Recovered decoded script packets:** [bytecode program description](bytecode-programs.md), [bytecode assembly](../src/boothill-bytecode.asm).

The handler table encodes **native execution addresses**, not TERSE's later host word dictionary. That distinction is crucial: common dispatcher mechanics and a shared assembler idiom do not imply the same command vocabulary or a general-purpose parameter stack.

## 3. Comparison with the 1977 console BIOS

| Behavior | Boot Hill / early 8080 arcade | Astrocade Z80 BIOS |
| --- | --- | --- |
| Commands | One-byte game-specific opcodes | One-byte system macro commands |
| Native selection | Two-byte native-handler vector cells | `SYSDPT` at `$00CB` and system/user service families |
| Command operands | Inline bytes/cells interpreted by each handler | Per-command operand masks at `$014B`; register-context loading |
| Entry | Native dispatcher at `$0F85` | `RST $38`, `MINTPC` around `$007B` |
| Script state | RAM `$2006`, native CPU stack and scheduler | BIOS context and macro reentry |
| Game services | Screen, inputs, timing, native game callbacks | Reusable graphics, input, audio, display and utility routines |

The **shared design approach** is a compact interpreted command stream that dispatches into native machine code. The **architectural difference** is what gets passed and preserved: the early arcade interpreter is tailored to a game's native state, while the BIOS standardizes callable system operations and inline-register argument conventions.

This is a promising route for tracing DNA's software architecture from early games to its console operating system, but **no function-level Boot Hill ↔ BIOS algorithm match is asserted by this pass**. The BIOS is Z80, and machine-code equality across CPUs should be tested at the function level with opcode compatibility and relocated operands considered.

The existing BIOS evidence includes the 3159 system table `$00CB`, mask table `$014B`, macro entry `$007B`, and an IX-stack music sub-interpreter. See [DNA Astrocade ROM BIOS pedigree](https://github.com/lizard43/dnaTERSE/blob/main/docs/DNA-ASTROCADE-ROM-BIOS-PEDIGREE.md) and [console interpreter follow-up](https://github.com/lizard43/dnaTERSE/blob/main/docs/INTERPRETER-ANCESTRY-FOLLOWUP.md).

## 4. Relationship to Z80 TERSE

The critical advances in the known TERSE targets are the **general SP data stack**, **IX threaded return/control stack**, **BC instruction-pointer threading** and native primitives entered through `RST $08`. None of those follows automatically from the Boot Hill dispatch bytes.

Extra Bases still uses compact one-byte word indexes through a 172-entry native translation table, making it a good **conceptual comparison** with the 8080 bytecode engines. But Extra Bases' stack model and compile-time dictionary organization are TERSE rather than the earlier game-specific command system.

Gorf, Sea Wolf II and the later console cartridge prototypes use 16-bit direct-threaded words; the Cosmic Raiders and Coloring Book prototypes use TERSE **and call the existing console BIOS** through native service bridges. Thus the Boot Hill line informs the history of interpreted dispatch but does not constitute a verified direct ancestor of every TERSE primitive.

## 5. Assembly audit: updated recovered native code

The prior reconstruction was designed to **retain every original ROM byte**, not to claim the entire ROM had been identified semantically.

| Finding | Prior source | This cycle |
| --- | --- | --- |
| Identified native instructions | 1,820 / 2,994 bytes | **2,024 native instructions / 3,327 executable bytes** recovered in the preceding cycle; see §7 for the new **2,150 / 3,566** totals |
| Unclassified / `DB` records | 438 | **411 `DB` records** after prior cycle; new cycle splits bitmap rows for visualization and classifies all but 18 bytes (see §7) |
| Named native labels | Mostly `NATIVE_XXXX` | Added **stable semantic EQU aliases**, **16 recognized handler-entry comments**, and two explicit interpreted-program root labels |
| Dispatcher commentary | Individual hexadecimal byte annotation | Added token-scaling, RAM script PC, zero-token scheduler explanations |
| Bitmap/text areas | Mostly called “unclassified” | Explicitly tagged supported glyph and instruction-text spans; remaining unknown bytes retain cautious labels |
| Bytecode packets | Decoded in separate script file | Preserved; indexed from native-installed roots |
| Generated source consistency | Python recovery script regenerates the `.asm` | Updated the generator so semantic aliases/classification survive rebuilds |

**Important limitation:** the old generator starts from reset/IRQ addresses `0`, `8` and `16`. Its reachability traversal does not follow indirect jumps through the 16-word table. **This cycle corrected that central weakness:** all 16 handler addresses were read from the original vector table at `$1951`, then supplied as additional roots to the native recovery traversal. All 16 now have recovered entry instructions. The extra 204 native instructions were recovered without pretending unrelated bytes are executable. The remaining `DB` regions include original interpreted bytecode and game data, plus gaps whose control flow has not yet been demonstrated.

The source's existing `DB` records also include **real packed bitmap/text and filler regions**, where `DB` is the proper assembler representation. “No raw DBs” should mean **no unexplained executable bytes left raw**, not forcing graphics/strings into fake CPU instructions.

### Byte preservation and verification

The regenerated `src/boothill.asm` now converts 333 previously raw bytes to native instructions by following the real 16-entry vector table and traces. A separate independent, memory-based reconstruction covered **all 8,192 address bytes** of the original assembly, generated the updated source, and verified its reconstructed byte output **against the original 8,192 bytes with zero differences**. This is a byte-preservation check of source statements and original ROM contents, **not a zmac assembler execution**. The existing baseline's successful zmac build remains the previously recorded assembly verification. Run `build.sh` locally to complete an external assembler-roundtrip test.

The build pipeline currently regenerates `src/boothill.asm` from `tools/recover_8080.py` and uses Python helpers. The generator was updated, rather than relying on manual changes that would be overwritten. Existing build scripts were left unchanged in this cycle.

## 6. Next disassembly recovery pass

1. **Trace additional computed call sites and indirect native transfers** now that all sixteen interpreter handler roots are decoded; continue classifying previously unknown ranges.
2. **Split interleaved graphics, text, scripts and native tables** with stronger field-level types, functional labels, and exact boundaries.
3. **Replace raw DB only where executable paths are proven**; retain proper data directives for sprites, instruction strings, tables, padding and interpreter scripts.
4. **Run local zmac v1.3 rebuild and four-bank compare**. This pass verified source-to-ROM bytes independently but did not execute zmac.
5. Compare game-loop scheduler and drawing algorithms to Sea Wolf, the 8080 baseball lineage, and the 3159/3164 console BIOS; test full routines rather than generic opcode fragments.

## Primary links

- [Original ROM and generated code](../README.md)
- [Handler byte signatures and vector evidence](framework-lineage.md)
- [Decoded game-script packets](bytecode-programs.md)
- [Machine-readable recovery edges](recovery.json)
- [8080 baseball interpreter lineage](https://github.com/lizard43/dnaTERSE/blob/main/docs/INTERPRETER-ANCESTRY.md)

## 7. Hard ROM-backed recovery cycle — v20261031-0003

### Verified binary accounting

| ROM classification | Count | Bytes |
| --- | ---: | ---: |
| Recovered native 8080 instruction statements | **2,150** | **3,566** |
| Explicit symbolic `DW` vector entries | **36** | **72** |
| Preserved data (`DB`) | **528 records** | **4,554** |
| **Total** | | **8,192** |

The 528 `DB` records should **not** be compared directly with the prior 411: display bitmap rows were broken into shorter groups to show graphical bit patterns inline. Most are now classified as graphics, encoded messages, scripts, lookup tables or padding. Of the data, **3,359 bytes** carry inline MSB-first eight-pixel representations. Only **18 bytes across three residual gaps** remain labeled unclassified: `$000F` (1 byte) and `$011F–$012F` (17 bytes).

An independent source-reader reconstructed every byte from the updated source's instruction-byte comments, `DB` data and resolved `DW` symbols. Comparison with the merged original reconstruction returned **0 differences across 8,192 addresses**, with no duplicated or missing addresses and no unresolved function symbols. This is **not a zmac assembler-run result**. A zmac v1.3 assembler roundtrip and comparison of all four devices is still required as a separate test.

### Additional native code recovered

- **`$18BC`**: Game-state destination selected via the indirect `JP (HL)` at `$18BB`.
- **`$18E4` and `$1902`**: Other native destinations from the game-state vector words in the ROM; recovered into instructions with branch labels, not raw `DB`.
- **`$1C95`**: Native transfer destination recorded directly in the decoded interpreter script at `$1AE8`; now traced as a complete native routine.
- **`$15BC`, `$15C5`, `$15CB`**: Native joystick callback bodies. These use dedicated RAM state at `$205B/$2020` and `$206D/$2021` and share the updater beginning `$15CB`. The caller `$15AA–$15B3` selects a 16-bit destination and uses `JP (HL)`.

### Previously raw vector tables now typed as words

| CPU ROM range | Structure | Original references |
| --- | --- | --- |
| `$1953–$1972` | 16-word bytecode native-handler table (`DW`) | Dispatcher `$0F92` loads base `$1951` and adds 2×opcode |
| `$19B0–$19BF` | Eight controller/player 1 callbacks (`DW`) | `$1569` loads `$19B0`, called via `$15AA–$15B3` |
| `$19C0–$19CF` | Eight controller/player 2 callbacks (`DW`) | `$157D` loads `$19C0`, called via `$15AA–$15B3` |
| `$1A24–$1A2B` | Four native game-state jump destinations (`DW`) | `$18B2` loads table base `$1A22`, adds doubled index and jumps indirectly |

**Indexing detail:** the handler table begins at `$1953`, not `$1951`: token `$01` uses base + 2. Likewise the game-state code loads `$1A22` and the first confirmed native destination is at `$1A24`; the active state numbering is offset from the base.

The `$19B0` and `$19C0` tables each repeat a primary callback for seven of eight positions, using a different eighth destination. This is a direct, data-backed explanation of the previously unresolved `$15BC` and `$15C5` code.

### ROM artwork and data

- `$017B–$0E99`: Glyphs, packed shapes and graphics frames. Each `DB` line renders actual bits using `#` for 1 and `.` for 0; MSB on the left. A rendered eight-bit row is a *view of the bytes*, not an assertion that every group is a complete 8×8 sprite.
- `$1973–$1A90`: Data parameters and table-driven game-state/animation content, including the controller vectors and game-state vectors above.
- `$1A91–$1B67`: Native-installed interpreted program area; retained as **bytecode**, not misleading 8080 mnemonics.
- `$1D17–$1D2A`: Controller-direction data referenced by the `$1C95` routine.
- `$1D50+`: Other native parameter and coordinate tables.
- `$1E4E–$1F9D`: Encoded display text and instructions with inline readable-character hints.
- `$1F9E–$1FFF`: Trailing ROM filler.

For comparability to DNA's other projects, **the 10-byte handler lookup at `$0F95` remains byte-identical to the other early 8080 implementations**. This expanded recovery also exposes *application-level* native dispatch using word tables for controller events and game states. Neither is TERSE's later BC/SP/IX/IY threaded architecture, nor does the mere presence of a dispatcher make the 1977 console BIOS a derivative of Boot Hill.

### Source-generation persistence

The existing `tools/recover_8080.py` now seeds the recovered indirect native roots, emits named functional entry points and bytecode vector words, preserves game-state and input callback tables as `DW`, and emits bit-level graphics annotations. This was an update to the pre-existing reconstruction generator, not a new build-system dependency.

**Remaining targeted work:** confirm the 18 unresolved bytes with call-site/board context, improve semantic labels on non-dictionary support routines currently named `NATIVE_XXXX`, and run the original local zmac v1.3 build and bank-by-bank binary comparison. Never rewrite authentic image, text or script data into fake instructions simply to eliminate `DB`.

## 8. v20261031-0004 — native label and interpreter semantic recovery

This pass audits the distinction between a native **CALL subroutine**, an instruction **backedge loop**, and a local **conditional branch**. The earlier disassembly called each of these `NATIVE_XXXX`, even when no independent native function existed at that address.

The source now uses proof-backed names for startup RAM testing and checksum comparison, IRQ frame phases, script initialization, entity field operations, word-pointer lookup, score-nibble formatting, native-copy helpers, and each of the 16 interpreter handlers. Other recovered blocks use structural `SUB_<region>_<address>`, `LOOP_<region>_<address>`, and `PATH_<region>_<address>` names. They are intentionally *not* assigned unsupported gameplay identities. Correcting the call-graph classification identified **39 additional callable subroutines** that had initially been marked as ordinary path labels.

The startup comparator at `$00E4` loads the **ROM-check signature data** at `$011F`, indexes it with DE, and compares against the accumulator; these 17 bytes are now classified, not raw unknown. The single byte `$000F` separates the interrupt vectors. Retaining them as `DB` is the correct representation.

Each word entry includes an assembly header with its exact opcode `$01–$10`, zero-to-seven-byte inline operand count and observed native side effects. Full details, including the zero-token scheduler, script state at RAM `$2006`, word vector table `$1953–$1972`, the `$0F95` shared 8080 native lookup and non-TERSE ABI comparisons, are in [Boot Hill interpreter words and ABI](boot-hill-interpreter-words-abi.md).

**Independent verification:** The semantic source was parsed back into the original 8,192-address ROM map. All 8,192 bytes matched the merged baseline exactly, with no gaps, duplicates, unresolved symbols or differences. Additionally, **130 symbolic 16-bit instruction operands** were resolved and compared to their original encoded address bytes with zero mismatches. This does not replace executing the original zmac assembler; a fresh local zmac build has not been run in this pass.

The existing `tools/recover_8080.py` was updated so the semantic labeling, word ABI headers and ROM-check classifications can be reproduced. The original ROM devices and game behavior were not modified.

### v20261031-0004 additional call-graph analysis

After the initial structural rename, a direct review of the native `CALL` targets distinguished **39 previously misclassified subroutines** from ordinary branches. A second routine-level pass examined actual instruction bodies and their immediate callers, assigning **42 more behavior-based names** in the generated and checked-in assembly. Examples:

| CPU | New name | Verified basis |
| --- | --- | --- |
| `$0EF5` | `TICK_IRQ_DELAY_COUNTER` | Decrements RAM `$2002` when nonzero |
| `$0FD8` | `ACCUMULATE_ENTITY_COORDINATES` | Adds motion components to adjacent entity bytes |
| `$1063` | `ADVANCE_THREE_STATE_COUNTER` | Increments `$2054` and wraps at three |
| `$1091` | `COPY_ENTITY_STATE_FIELDS` | Copies selected state bytes from DE to HL |
| `$10C8` | `COPY_ENTITY_POSITION_PAIR` | Copies a two-byte position from DE to HL |
| `$11D4` | `OUTPUT_CONTROL_PORT_01` | Writes low three bits of E to output `$01` |
| `$1232` | `SAMPLE_MUX_AND_MERGE_STATE` | Uses OUT `$02`, IN `$03`, merges into record fields |
| `$1339` | `ACCESS_GAME_PARAMETER_RECORD` | Saves `$2050` and uses parameter table `$1973` |
| `$1698` | `DEBOUNCE_INPUT_PORT_02` | Compares consecutive port `$02` reads and switch bit `$40` |
| `$16DD` | `DRAW_SCORE_DISPLAY_FIELD` | Formats score bytes and renders at `$240F` |
| `$171A` | `DISPATCH_PENDING_GAME_FLAGS` | Tests successive bits of RAM `$204B` and calls handlers |
| `$17EF` | `CALCULATE_SIGNED_COORDINATE_DIFF` | Subtracts position values and produces a signed difference |
| `$1841` | `NEGATE_HL_TWOS_COMPLEMENT` | Complements both halves of HL and increments |

The source now has **zero `NATIVE_XXXX` occurrences** and all sixteen interpreter word headers are annotated inline. Remaining `SUB_...`, `LOOP_...`, and `PATH_...` labels convey independently observable call/branch structure rather than an invented gameplay meaning; this is deliberate. Fully identifying every internal game-state branch requires additional runtime or functional tracing.

All original `DB` regions are accounted for as ROM program data, artwork, constants, text, interpreter streams, vector padding, or ROM-check reference bytes. A `DB` directive for *real data* is not a disassembly defect. The only native addresses not given a specific functional name are structurally classified blocks whose higher-level purpose is not yet established.
