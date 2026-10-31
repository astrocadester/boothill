# Boot Hill — DNA Interpreter Lineage and Source Audit

**Revision:** v20261031-0001  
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

## 5. Assembly audit: current state

The prior reconstruction was designed to **retain every original ROM byte**, not to claim the entire ROM had been identified semantically.

| Finding | Prior source | This cycle |
| --- | --- | --- |
| Identified native instructions | 1,820 / 2,994 bytes | Preserved without speculative code conversion |
| Unclassified / `DB` records | 438 | Preserved byte-for-byte; provenance comments improved where justified |
| Named native labels | Mostly `NATIVE_XXXX` | Added **stable semantic EQU aliases** for key interpreter/runtime addresses |
| Dispatcher commentary | Individual hexadecimal byte annotation | Added token-scaling, RAM script PC, zero-token scheduler explanations |
| Bitmap/text areas | Mostly called “unclassified” | Explicitly tagged supported glyph and instruction-text spans; remaining unknown bytes retain cautious labels |
| Bytecode packets | Decoded in separate script file | Preserved; indexed from native-installed roots |
| Generated source consistency | Python recovery script regenerates the `.asm` | Updated the generator so semantic aliases/classification survive rebuilds |

**Important limitation:** the old generator starts from reset/IRQ addresses `0`, `8` and `16`. Its reachability traversal does not follow indirect jumps through the 16-word table. Some valid native handler bytes consequently remain in `DB` form, especially near `$1B68–$1Dxx`. These are **not all graphics/data**, and converting them indiscriminately to `NOP`, invented mnemonics or filler would misrepresent the original ROM. Full cleanup needs to seed all 16 native dictionary handler targets, follow their actual operand consumption and control flow, and reverify output device-by-device.

The source's existing `DB` records also include **real packed bitmap/text and filler regions**, where `DB` is the proper assembler representation. “No raw DBs” should mean **no unexplained executable bytes left raw**, not forcing graphics/strings into fake CPU instructions.

### Byte preservation and verification

The edited `src/boothill.asm` changes **comments and zero-byte EQU aliases only**. Its 2,449 non-comment assembler statements were compared with `main` and are unchanged and in the same order. **No actual zmac rebuild was run in this cycle**; the exact-byte rebuilt output reported in the existing README belongs to the prior baseline.

The build pipeline currently regenerates `src/boothill.asm` from `tools/recover_8080.py` and uses Python helpers. The generator was updated, rather than relying on manual changes that would be overwritten. Existing build scripts were left unchanged in this cycle.

## 6. Next disassembly recovery pass

1. **Decode native handler table entries** at `$1951` and add all valid target entry points to the recovery traversal, keeping opcode `$00` as a scheduler event. Include explicitly reachable nested native routines.
2. **Split interleaved code, graphics, strings and tables** at verified references, adding semantic labels and inline comments for each instruction/block.
3. **Eliminate raw DB for *confirmed executable paths*** and retain data directives for actual constants, bitmaps and encoded message streams.
4. **Run the local zmac v1.3 rebuild and compare all four 2 KB ROM banks**, before declaring the expanded instruction coverage byte exact.
5. Compare function-level scheduler and rendering routines to Sea Wolf and the DNA baseball code, then to the 3159/3164 console BIOS. Report exact instruction sequences and addresses.

## Primary links

- [Original ROM and generated code](../README.md)
- [Handler byte signatures and vector evidence](framework-lineage.md)
- [Decoded game-script packets](bytecode-programs.md)
- [Machine-readable recovery edges](recovery.json)
- [8080 baseball interpreter lineage](https://github.com/lizard43/dnaTERSE/blob/main/docs/INTERPRETER-ANCESTRY.md)
