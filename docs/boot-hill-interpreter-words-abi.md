# Boot Hill 1977 — Interpreter Loop, Sixteen Words and ABI

**Current source revision:** v20261121-0001  
**Source:** four original 2 KB Midway 8080 ROMs. Companion: [annotated native source](../src/boothill.asm), [decoded scripts](bytecode-programs.md), [DNA lineage](framework-lineage.md).

## Interpreter execution model (ROM-backed)

Boot Hill has a **game-specific 8080 bytecode engine**, not later Z80 TERSE. The native execution path begins at **`$0F85`**. It reads a 16-bit interpreted program pointer from RAM `$2006`, loads the next token, then separates **token zero** from **tokens 1–16**.

```asm
; CPU $0F85–$0F9E — actual original instruction bytes
LD HL,(BH_SCRIPT_PC_RAM) ; $0F85: 2A 06 20   script PC from RAM $2006
LD A,(HL)               ; $0F88: 7E         fetch command byte
AND A                   ; $0F89: A7
JP Z,BH_FRAME_SCHEDULER ; $0F8A: CA 9F 0F   token $00 = frame handoff
INC HL                  ; $0F8D: 23         advance past token
LD (BH_SCRIPT_PC_RAM),HL ; $0F8E: 22 06 20  persist next operand position
EX DE,HL                ; $0F91: EB         DE = inline operand pointer
LD HL,BH_HANDLER_VECTORS ; $0F92: 21 51 19  vector base = $1951
RLCA                    ; $0F95: 07         token * 2
LD C,A                  ; $0F96: 4F
LD B,$00                ; $0F97: 06 00
ADD HL,BC               ; $0F99: 09
LD A,(HL)               ; $0F9A: 7E         handler address low byte
INC HL                  ; $0F9B: 23
LD H,(HL)               ; $0F9C: 66         handler address high byte
LD L,A                  ; $0F9D: 6F
JP (HL)                 ; $0F9E: E9         enter native 8080 handler
```

Important offset: `$1951` is the indexed **base**, two bytes before the first vector. Since the input opcodes begin at `$01`, the **first pointer is at `$1953`**, not `$1951`. The little-endian handler vectors occupy `$1953–$1972`, 32 bytes.

**ABI at word entry:** A was the command number and is overwritten during vector fetch; `DE` points at the byte **following** the command. Some handlers exchange `DE/HL`, consume inline operands, and rewrite the interpreter PC stored in RAM `$2006`. They use native CPU stack/return operations; there is no independent TERSE data stack, IX control stack, BC threaded instruction pointer, or IY continuation convention.

The original `$0F95–$0F9E` **10 bytes** are `07 4F 06 00 09 7E 23 66 6F E9`. That exact instruction sequence is also present in Sea Wolf `$0482`, Tornado Baseball `$05D0`, Double Play `$068C` and Extra Inning `$074F`. This is strong evidence for a shared **8080 dispatch idiom**, despite differing vocabulary, program pointer location and handlers.

## Dictionary: exact token, address and operand consumption

The widths below follow direct analysis of the original native handler operand consumption and have been checked against both complete scripts. An older Python script remains as an archived research helper; it is **not** used in the Linux or Windows native build. The names describe behavior; they are not claimed original DNA assembler macro names.

| Token | Word / native destination | Payload bytes | Evidence in recovered native body |
| --- | --- | ---: | --- |
| `$00` | `FRAME_YIELD` → scheduler `$0F9F` | 0 | Special zero branch at `$0F8A`; **not a vector-table word** |
| `$01` | `RETURN_NATIVE` → `$1B8A` | 0 | Native `RET` instruction (`C9`); caller-level return, not a TERSE return stack |
| `$02` | `DRAW_INDEXED_GLYPH` → `$1B68` | 3 | Reads glyph index and a 16-bit destination/pointer; calls inline word fetch `$1C8B` |
| `$03` | `SET_STATE_BYTE` → `$1B81` | 1 | Writes argument to RAM `$2023`; stores advanced script pointer |
| `$04` | `SET_EVENT_CALLBACK` → `$1B8B` | 3 | Writes event byte to `$2022`, callback address to `$200F`; advances script |
| `$05` | `JUMP_SCRIPT` → `$1B9D` | 2 | Loads little-endian destination and installs it as RAM script PC `$2006` |
| `$06` | `STORE_RAM_BYTE` → `$1BA6` | 3 | Reads literal byte and 16-bit RAM address, stores value via `LD (DE),A` |
| `$07` | `CHECK_EVENT` → `$1BB2` | 0 | Combines `$200D/$200E`, compares with 4, stores state at `$2047` |
| `$08` | `RESET_NATIVE_STATE` → `$1249` | 0 | Disables interrupts, resets native register/stack state and jumps via saved HL |
| `$09` | `COPY_FIVE_BYTES` → `$1C11` | 7 | Reads destination and five inline payload bytes, copies with a five-count loop |
| `$0A` | `RENDER_SERVICE` → `$1C24` | 0 | Uses `$200D`, `$2029` and display buffer `$2400` to emit two score/display fields |
| `$0B` | `IF_RAM_ZERO` → `$1C5C` | 4 | Reads 16-bit RAM test address and 16-bit target; branches or advances script PC |
| `$0C` | `RENDER_SERVICE_2` → `$1C6F` | 0 | Sets up copy/render parameters `$3A0D`, `$20BD`, `$2406` |
| `$0D` | `SCORE_OR_SOUND_SERVICE` → `$1D2B` | 0 | Checks `$2049`, calls `$17C2`, updates state bytes `$2071/$206E` |
| `$0E` | `CHECK_GAME_STATUS` → `$1D48` | 0 | Reads `$2012` and conditionally jumps to `$16D1` |
| `$0F` | `NATIVE_TRANSFER` → `$1C7B` | 2 | Fetches inline native address via `$1C8B`, then `JP (HL)` |
| `$10` | `SET_SOUND_SEQUENCE_POINTER` → `$1C7F` | 2 | Fetches a ROM sound-sequence address, tests `$200A`, and conditionally installs the data pointer in RAM `$2000` |

### High-value reverse-engineering details

**Script PC versus native call/return.** The interpreter stores a running script address in RAM `$2006`, not in BC as TERSE does. `RETURN_NATIVE` at `$1B8A` is exactly one CPU `RET` byte. `JUMP_SCRIPT` at `$1B9D` explicitly overwrites `$2006`; `IF_RAM_ZERO` at `$1C5C` chooses between a branch target and its fall-through operand position. `NATIVE_TRANSFER` invokes native 8080 code through a loaded target; this is a deliberately exposed escape hatch into machine code.

**Event callbacks versus sound data.** `SET_EVENT_CALLBACK` sets `$2022` and saves callback `$200F`, recovered as a little-endian address. `SET_SOUND_SEQUENCE_POINTER` is separate: when `$200A` is nonzero it installs the ROM sound-data address into `$2000`. The interrupt sequencer at `$0F18–$0F61` reads timed sound commands through this pointer. RAM `$200F` remains the distinct event-callback address; `$2000` is **not** a native-code continuation pointer.

**Frame handoff.** `$00` branches to native scheduler `$0F9F`, whose entry calls `$12F3`, `$171A`, `$16F6`, `$14EB` and, when state `$200A` is nonzero, `$155A` and `$16DD`. Script execution and visual frame updates are not one continuous linear loop.

**Native dispatch beyond the VM.** Independently recovered joystick tables at `$19B0/$19C0` each contain eight native pointers, and the native game-state table at `$1A24` has four entries. These **are not TERSE dictionary words**: they are smaller application-specific native indirect calls selected by controller bits or state.

## Known reconstructed scripts

The two native-installed entry points are `$1A91` and `$1AE7`. For example:

```text
$1A91  06 01 11 20      STORE_RAM_BYTE      literal $01 -> RAM $2011
$1A95  06 00 44 20      STORE_RAM_BYTE      literal $00 -> RAM $2044
$1A99  04 0A AE 1A      SET_EVENT_CALLBACK  event $0A, callback $1AAE
$1A9D  02 0E 00 24      DRAW_INDEXED_GLYPH  glyph $0E, pointer $2400
$1AA1  03 1E            SET_STATE_BYTE      literal $1E -> $2023
$1AA3  00               FRAME_YIELD

$1AE7  08               RESET_NATIVE_STATE
$1AE8  0F 95 1C         NATIVE_TRANSFER     native $1C95
$1AEB  08               RESET_NATIVE_STATE
$1AEC  10 9C 1D         SET_SOUND_SEQUENCE_POINTER sound data $1D9C
$1AEF  0B 11 20 FB 1A   IF_RAM_ZERO         RAM $2011, branch $1AFB
```

The ROM graphics format is now also recovered: 39 ten-row glyphs, 96 two-stage graphic pointers, 69 width/height-tagged bitmap records, and five timed sound streams. See [hard RE of graphics and sound](graphics-sound-re.md). The complete recovered bytecode packets and branch targets remain in [`docs/bytecode-programs.md`](bytecode-programs.md), now explicitly expressed as labeled assembly in the original source. Do not misclassify the script payload bytes as native 8080 opcodes.

## Disassembly nomenclature and data rules

The earlier main listing used `NATIVE_XXXX` at almost every reachable branch. That made **interior loops and conditional branches look like separate functions**. The current source distinguishes:

- Proven native entry/subroutine destinations with descriptive names such as `INITIALIZE_RUNTIME_AND_SCRIPT`, `ACCUMULATE_ROM_CHECKSUM`, `FORMAT_TWO_SCORE_NIBBLES`, `RESOLVE_INDEXED_GRAPHIC_POINTER`, `DECREMENT_COUNTER_WITH_FLAG`.
- Backedge loop targets with native-operation names based on actual 8080 branches and arithmetic.
- Other branch-entry blocks with consumer- or register-effect names. No address-only `PATH_*`, `LOOP_*`, or `SUB_*` labels remain; the names are descriptive RE terms, not asserted original DNA names.
- Explicitly structured byte data: 39 individual glyphs, 69 bitmap headers with scanline payloads, 19 indexed messages, original sound timing/index pairs and signed game-state tables. Real 16-bit graphic pointers, ROM-address operands and word tables use `DW`.

The previously unclassified 17 bytes `$011F–$012F` are identified as the **eight-byte startup checksum comparisons, a separator byte and eight failed-ROM display codes**: the original code at `$00E4–$00E8` loads `$011F`, adds the offset in DE and compares the accumulating checksum against its indexed entry. The single `$000F` byte is padding between the `$0008` and `$0010` vector code. Both remain data, now with purpose.

This is a source **semantic cleanup and interpreter analysis**, not a claim that every game-internal state branch is fully understood.

## Comparisons and lineage

| Attribute | Boot Hill 1977 | Other DNA 8080 arcade bytecode | 1977 Astrocade ROM BIOS | 1978–82 Z80 TERSE |
| --- | --- | --- | --- | --- |
| Dispatch | 8-bit token → 16-bit native handler | Same 10-byte handler selection idiom in Sea Wolf and baseball series | `RST $38`, BIOS macro interpreter with mask/dispatch tables | `RST $08` entry; BC/IP threads and word primitives |
| Script state | RAM `$2006` | RAM `$2000` in 8080 baseball examples | Separate BIOS macro state/argument masks | BC instruction pointer, SP parameter stack, IX return/control stack, IY continuation |
| Control handoff | Zero token `$00` → frame scheduler | Game-specific frames and scripts | BIOS services callable from games | General compiled words and native service bindings |
| ROM reuse evidence | 10-byte lookup tail | **Exact matching 10 bytes** in multiple games | Algorithm/service comparison requires separate function matching | Evolutionary comparison; not a copied 8080 runtime |

The *direct, byte-level result* is a reusable 8080 indexed-dispatch implementation. The broader relation to console BIOS and TERSE is an architectural evolution of compact code streams and reusable machine-level operations, with distinct implementation conventions.

**Verification:** Every one of the original 4,554 address-annotated byte-data positions now matches the rewritten source. The complete 8 KB machine-code byte comparison and native zmac assembly remain **unexecuted for this branch**. See [data identity report](rom-data-audit.md); all builds are local with no GitHub Actions.
