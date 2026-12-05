# Boot Hill — DNA Interpreter Lineage and Source Audit

**Current source audit:** v20261121-0001  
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
- **Recovered decoded script packets:** [bytecode program description](bytecode-programs.md), [annotated bytecode in the primary source](../src/boothill.asm).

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

## 5. Current native assembly architecture

The source is directly assembled from `src/boothill.asm` by local zmac v1.3 builds; **Python recovery scripts are not part of the build**. Original CPU instructions and the indexed-bytecode engine remain intact. The source no longer has `NATIVE_XXXX`, `PATH_XXXX`, `LOOP_XXXX` or `SUB_XXXX` structural identifiers; native control-flow blocks are named for the operations they actually perform.

| Region | RE result |
| --- | --- |
| `$0000–$011E` | Reset, interrupts, startup video/RAM/ROM checks and native display services |
| `$011F–$012F` | Eight checksum reference bytes, separator and eight failed-ROM glyph values |
| `$0130–$017A` | Native encoded-text renderer: ten byte-wide scanlines per character |
| `$017B–$0300` | 39 individually labeled 8×10 ROM glyphs |
| `$0301–$03C0` | 15 top-level graphic-group pointers and 81 second-tier image pointers |
| `$03C1–$0E99` | 69 exact bitmap records: width, height, and width × height raster bytes |
| `$0F85–$0F9E` | One-byte interpreter and indirect handler dispatch |
| `$0F9F` | Special zero-command native frame handoff |
| `$1953–$1972` | Sixteen executable bytecode words, native handler addresses |
| `$19B0–$19CF` | Separate eight-pointer controller dispatch tables |
| `$19D0–$1A07` | Two seven-record, four-byte player reaction parameter tables |
| `$1A08–$1A1F` | Six source-image and framebuffer-destination address pairs |
| `$1A24–$1A2B` | Four native state destinations selected by a biased index starting at `$1A22` |
| `$1A2C–$1A90` | 13 keyed state cases, two parallel adjustment tables, bounds and relative-position classifier |
| `$1A91–$1B67` | 70 explicitly decoded bytecode instructions, 215 bytes |
| `$1D17–$1D2A` | Controller direction selector bytes, indexed by native code |
| `$1D50–$1D9B` | 38 pairs of hardware sound-output parameters |
| `$1D9C–$1E27` | Five original timed sound data programs, not native executable code |
| `$1E28–$1FA1` | Encoded impact captions and 19 indexed message records |
| `$1FA2–$1FFF` | Original erased ROM fill |

Native routines such as `TICK_IRQ_DELAY_COUNTER` (`$0EF5`), `ACCUMULATE_ENTITY_COORDINATES` (`$0FD8`), `RESOLVE_INDEXED_GRAPHIC_POINTER` (`$11B3`), `ACCESS_GAME_PARAMETER_RECORD` (`$1339`), `DEBOUNCE_INPUT_PORT_02` (`$1698`) and `CALCULATE_SIGNED_COORDINATE_DIFF` (`$17EF`) retain their evidence-based labels.

### Native graphics and sound findings

The graphics table at `$0301` is a **two-stage word-pointer index**, not raw pixel art. Fifteen indexed groups have five frame selections each, plus a separate six-pointer auxiliary block. The native routine at `$11B3` loads two pointers, then reads the image's width and height from its first two bytes. The 69 image records are exact: every height × width payload ends at the next record. The image crossing ROM boundary `$0800` is continuous.

The text renderer at `$014D` uses `$0171 + 10 × glyph_number`. Ten digits, blank, 26 letters and two special glyphs occupy `$017B–$0300`. The previous description of `$0200` as a separate graphics boundary was incorrect: it is inside a glyph.

The sound engine is native, but its programs are data. Interrupt processing at `$0F18–$0F61` reads a timed stream through RAM `$2000`, uses indexed pairs from `$1D50` to write ports `$05/$06`, and advances to the next event or stops. Bytecode word `$10` installs that sound-data pointer. Event callback word `$04` installs a **different** address in RAM `$200F`. These must not both be called native continuations.

Details: [native graphics and sound](graphics-sound-re.md).

### Shared-ROM game-state tables

The two-stage action classifier `$146C–$1494` deliberately shares bytes with the entity screen-clear pointer table. In particular, the original `$5E,$2E` at `$198A–$198B` are both correction operands for different coordinate ranges **and** the little-endian video destination `$2E5E`. The native reads have been traced in each context. This is original intentional ROM data reuse, not duplicated constants.

The consumer-driven [action-classifier analysis](action-classifier-re.md) gives the exact native branch sequence and a computed input-to-class table covering `$0E–$FE`.

## 6. Original byte inventory and evidence gates

The original recovered address-space accounting (from the October ROM study) was 3,566 native instruction bytes, 72 native dispatch-vector bytes, and 4,554 address-annotated source-data bytes. These total the complete **8,192-byte** four-device ROM image. The current pass does **not** claim a new zmac assembly result.

The new, independent **source-data** comparison checked all 11 reconstructed data regions, including literal strings, symbolic `DW` graphics pointers and native bytecode operands, against the original ROM-address-annotated `DB` bytes.

| Gate | Status |
| --- | --- |
| Original source data, 4,554 byte positions | **4,554 matched, 0 mismatches** |
| Native operation/operand interpretation | Source-reviewed; names describe observed operations |
| 16 word-handler vector pointers | Source typed as `DW`, original handler addresses retained |
| Linux original zmac v1.3 assembly and original ROM SHA-1 | **Not executed on the updated branch** |
| Windows zmac v1.3 and original ROM SHA-1 | **Not executed** |
| MAME runtime and physical board | **Not executed** |

This prevents a structural interpretation from being mistaken for verified machine-code identity. [Detailed data audit](rom-data-audit.md).

## 7. Outstanding research and technical debt

The outstanding work is *functional validation*, not identifying the original data boundary shapes. Specific sprite identities, game-display control effects, rare invalid input values, hardware I/O decode and screen mirroring need MAME/hardware traces. The exhaustive native 8080 build and original SHA-1 comparison remain required.

All builds and verification are local: **no GitHub Actions**. See [the sprint plan](SPRINT-PLAN.md) and [technical-debt inventory](TECHNICAL-DEBT.md).

## Primary links

- [Primary native assembly](../src/boothill.asm)
- [Bytecode handler ABI](boot-hill-interpreter-words-abi.md)
- [All 70 decoded script commands](bytecode-programs.md)
- [Graphics and sound RE](graphics-sound-re.md)
- [Action classifier and shared ROM bytes](action-classifier-re.md)
- [4,554-byte original data audit](rom-data-audit.md)
- [Baseline source-recovery metadata](recovery.json)
- [DNA interpreter lineage comparison](framework-lineage.md)
