# Boot Hill Game Interpreter

The original 8080 program executes two compact game scripts through a sixteen-command indexed interpreter. The command names in this document describe the native operations; original DNA source spellings are unknown.

![Boot Hill interpreter](../images/interpreter-boothill.svg)

## Interpreter execution model

Boot Hill has a **game-specific 8080 bytecode engine**. The native execution path begins at **`$0F85`**. It reads a 16-bit interpreted program pointer from RAM `$2006`, loads the next token, then separates **token zero** from **tokens 1–16**.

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

**ABI at word entry:** A was the command number and is overwritten during vector fetch; `DE` points at the byte **following** the command. Some handlers exchange `DE/HL`, consume inline operands, and rewrite the interpreter PC stored in RAM `$2006`. They use native CPU stack/return operations.

The original `$0F95–$0F9E` **10 bytes** are `07 4F 06 00 09 7E 23 66 6F E9`. That exact instruction sequence is also present in Sea Wolf `$0482`, Tornado Baseball `$05D0`, Double Play `$068C` and Extra Inning `$074F`. This is strong evidence for a shared **8080 dispatch idiom**, despite differing vocabulary, program pointer location and handlers.

## Command Vocabulary

| Token | Word / native destination | Payload bytes | Native operation |
| --- | --- | ---: | --- |
| `$00` | `FRAME_YIELD` → scheduler `$0F9F` | 0 | Special zero branch at `$0F8A`; **not a vector-table word** |
| `$01` | `RETURN_NATIVE` → `$1B8A` | 0 | Native `RET` instruction (`C9`); caller-level return, native stack |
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
| `$0D` | `SCORE_SOUND_SERVICE` → `$1D2B` | 0 | Checks `$2049`, calls `$17C2`, updates state bytes `$2071/$206E` |
| `$0E` | `CHECK_GAME_STATUS` → `$1D48` | 0 | Reads `$2012` and conditionally jumps to `$16D1` |
| `$0F` | `NATIVE_TRANSFER` → `$1C7B` | 2 | Fetches inline native address via `$1C8B`, then `JP (HL)` |
| `$10` | `SET_SOUND_SEQUENCE_POINTER` → `$1C7F` | 2 | Fetches a ROM sound-sequence address, tests `$200A`, and conditionally installs the data pointer in RAM `$2000` |

## Control Flow and Runtime State

**Script PC versus native call/return.** The interpreter stores a running script address in RAM `$2006`, in a dedicated RAM cell. `RETURN_NATIVE` at `$1B8A` is exactly one CPU `RET` byte. `JUMP_SCRIPT` at `$1B9D` explicitly overwrites `$2006`; `IF_RAM_ZERO` at `$1C5C` chooses between a branch target and its fall-through operand position. `NATIVE_TRANSFER` invokes native 8080 code through a loaded target; this transfers control into machine code.

**Event callbacks versus sound data.** `SET_EVENT_CALLBACK` sets `$2022` and saves callback `$200F`, recovered as a little-endian address. `SET_SOUND_SEQUENCE_POINTER` is separate: when `$200A` is nonzero it installs the ROM sound-data address into `$2000`. The interrupt sequencer at `$0F18–$0F61` reads timed sound commands through this pointer. RAM `$200F` remains the distinct event-callback address; `$2000` is **not** a native-code continuation pointer.

**Frame handoff.** `$00` branches to native scheduler `$0F9F`, whose entry calls `$12F3`, `$171A`, `$16F6`, `$14EB` and, when state `$200A` is nonzero, `$155A` and `$16DD`. Script execution and visual frame updates are not one continuous linear loop.

**Native dispatch beyond the VM.** Independently recovered joystick tables at `$19B0/$19C0` each contain eight native pointers, and the native game-state table at `$1A24` has four entries. These are smaller application-specific native indirect calls selected by controller bits or state.

## Game Programs

The two ROM streams contain 31 and 39 commands (86 and 129 bytes respectively). The complete operands and labels are in [the assembly source](../src/boothill.asm).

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

| ROM address | Interpreter word | Native effect |
| --- | --- | --- |
| `$1A91` | `STORE_RAM_BYTE` | write RAM byte |
| `$1A95` | `STORE_RAM_BYTE` | write RAM byte |
| `$1A99` | `SET_EVENT_CALLBACK` | install event callback |
| `$1A9D` | `DRAW_INDEXED_GLYPH` | message draw |
| `$1AA1` | `SET_STATE_BYTE` | update script state |
| `$1AA3` | `FRAME_YIELD` | frame scheduler handoff |
| `$1AA4` | `DRAW_INDEXED_GLYPH` | message draw |
| `$1AA8` | `SET_STATE_BYTE` | update script state |
| `$1AAA` | `FRAME_YIELD` | frame scheduler handoff |
| `$1AAB` | `JUMP_SCRIPT` | unconditional script branch |
| `$1AAE` | `CHECK_GAME_STATUS` | game status test |
| `$1AAF` | `RESET_NATIVE_STATE` | reset native state |
| `$1AB0` | `RENDER_SERVICE` | render service |
| `$1AB1` | `DRAW_INDEXED_GLYPH` | message draw |
| `$1AB5` | `SET_STATE_BYTE` | update script state |
| `$1AB7` | `FRAME_YIELD` | frame scheduler handoff |
| `$1AB8` | `DRAW_INDEXED_GLYPH` | message draw |
| `$1ABC` | `SET_STATE_BYTE` | update script state |
| `$1ABE` | `FRAME_YIELD` | frame scheduler handoff |
| `$1ABF` | `DRAW_INDEXED_GLYPH` | message draw |
| `$1AC3` | `SET_STATE_BYTE` | update script state |
| `$1AC5` | `FRAME_YIELD` | frame scheduler handoff |
| `$1AC6` | `RESET_NATIVE_STATE` | reset native state |
| `$1AC7` | `RENDER_SERVICE` | render service |
| `$1AC8` | `COPY_FIVE_BYTES` | copy five literal bytes |
| `$1AD0` | `COPY_FIVE_BYTES` | copy five literal bytes |
| `$1AD8` | `SET_EVENT_CALLBACK` | install event callback |
| `$1ADC` | `STORE_RAM_BYTE` | write RAM byte |
| `$1AE0` | `SET_STATE_BYTE` | update script state |
| `$1AE2` | `FRAME_YIELD` | frame scheduler handoff |
| `$1AE3` | `SCORE_SOUND_SERVICE` | score and sound state update |
| `$1AE4` | `JUMP_SCRIPT` | unconditional script branch |
| `$1AE7` | `RESET_NATIVE_STATE` | reset native state |
| `$1AE8` | `NATIVE_TRANSFER` | transfer to native routine |
| `$1AEB` | `RESET_NATIVE_STATE` | reset native state |
| `$1AEC` | `SET_SOUND_SEQUENCE_POINTER` | conditionally install sound-sequence data pointer |
| `$1AEF` | `IF_RAM_ZERO` | conditional branch |
| `$1AF4` | `DRAW_INDEXED_GLYPH` | message draw |
| `$1AF8` | `JUMP_SCRIPT` | unconditional script branch |
| `$1AFB` | `DRAW_INDEXED_GLYPH` | message draw |
| `$1AFF` | `SET_STATE_BYTE` | update script state |
| `$1B01` | `FRAME_YIELD` | frame scheduler handoff |
| `$1B02` | `RESET_NATIVE_STATE` | reset native state |
| `$1B03` | `STORE_RAM_BYTE` | write RAM byte |
| `$1B07` | `RENDER_SERVICE` | render service |
| `$1B08` | `CHECK_EVENT` | recompute event state |
| `$1B09` | `COPY_FIVE_BYTES` | copy five literal bytes |
| `$1B11` | `IF_RAM_ZERO` | conditional branch |
| `$1B16` | `STORE_RAM_BYTE` | write RAM byte |
| `$1B1A` | `STORE_RAM_BYTE` | write RAM byte |
| `$1B1E` | `STORE_RAM_BYTE` | write RAM byte |
| `$1B22` | `STORE_RAM_BYTE` | write RAM byte |
| `$1B26` | `COPY_FIVE_BYTES` | copy five literal bytes |
| `$1B2E` | `DRAW_INDEXED_GLYPH` | message draw |
| `$1B32` | `SET_STATE_BYTE` | update script state |
| `$1B34` | `FRAME_YIELD` | frame scheduler handoff |
| `$1B35` | `DRAW_INDEXED_GLYPH` | message draw |
| `$1B39` | `SET_STATE_BYTE` | update script state |
| `$1B3B` | `FRAME_YIELD` | frame scheduler handoff |
| `$1B3C` | `DRAW_INDEXED_GLYPH` | message draw |
| `$1B40` | `DRAW_INDEXED_GLYPH` | message draw |
| `$1B44` | `IF_RAM_ZERO` | conditional branch |
| `$1B49` | `RENDER_SERVICE_2` | render service |
| `$1B4A` | `COPY_FIVE_BYTES` | copy five literal bytes |
| `$1B52` | `STORE_RAM_BYTE` | write RAM byte |
| `$1B56` | `STORE_RAM_BYTE` | write RAM byte |
| `$1B5A` | `IF_RAM_ZERO` | conditional branch |
| `$1B5F` | `STORE_RAM_BYTE` | write RAM byte |
| `$1B63` | `SET_EVENT_CALLBACK` | install event callback |
| `$1B67` | `FRAME_YIELD` | frame scheduler handoff |

### Script Sequencing

The first root at `$1A91` initializes RAM state, installs the event callback at `$1AAE`, and draws message fields. `$1AAB` jumps back to the drawing operation at `$1A9D`. A later setup path copies fixed five-byte payloads and branches to the message/ready script.

The second root at `$1AE7` resets native state, transfers into native code at `$1C95`, installs a timed sound-data sequence through RAM `$2000`, tests RAM `$2011`, selects a display message and continues into game-state, player selection and drawing operations. `IF_RAM_ZERO` commands preserve native 16-bit branch addresses.

`FRAME_YIELD` (`$00`) is *not* an entry in the sixteen-word handler table. It branches to the frame scheduler at `$0F9F`; only commands `$01–$10` dispatch through the vector table starting at `$1953`.

## DNA Interpreter Lineage

| Program | 8080 dispatcher tail | Input pointer | Vector table / vocabulary |
| --- | --- | --- | --- |
| Sea Wolf | `$0482` | RAM `$2000` | Game-specific bytecode |
| Tornado Baseball | `$05D0` | RAM `$2000` | `$0992`, 26 entries |
| Double Play | `$068C` | RAM `$2000` | `$10A5`, 28 entries |
| Extra Inning | `$074F` | RAM `$2000` | `$120C`, 28 entries |
| **Boot Hill** | **`$0F95`** | **RAM `$2006`** | **`$1953–$1972`, 16 entries** |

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

This is a **full 10-byte native assembly match**, an identical sequence for converting an 8-bit token into a 16-bit native handler destination, conditional on a preloaded HL table base and opcode register A.

The Boot Hill interpreter prefix differs from the baseball runtime because it loads the script PC from `($2006)`, checks zero and branches directly to the frame scheduler at `$0F9F`. It then saves the advanced program pointer to `($2006)` and loads the handler-table base `$1951`. Boot Hill's zero token is **not a vector-table entry**; it exits to frame processing.

### Astrocade System Macro Interpreter

| Behavior | Boot Hill / early 8080 arcade | Astrocade Z80 BIOS |
| --- | --- | --- |
| Commands | One-byte game-specific opcodes | One-byte system macro commands |
| Native selection | Two-byte native-handler vector cells | `SYSDPT` at `$00CB` and system/user service families |
| Command operands | Inline bytes/cells interpreted by each handler | Per-command operand masks at `$014B`; register-context loading |
| Entry | Native dispatcher at `$0F85` | `RST $38`, `MINTPC` around `$007B` |
| Script state | RAM `$2006`, native CPU stack and scheduler | BIOS context and macro reentry |
| Game services | Screen, inputs, timing, native game callbacks | Reusable graphics, input, audio, display and utility routines |

The **shared design approach** is a compact interpreted command stream that dispatches into native machine code. The **architectural difference** is what gets passed and preserved: the early arcade interpreter is tailored to a game's native state, while the BIOS standardizes callable system operations and inline-register argument conventions.

### Z80 TERSE

The critical advances in the known TERSE targets are the **general SP data stack**, **IX threaded return/control stack**, **BC instruction-pointer threading** and native primitives entered through `RST $08`. None of those follows automatically from the Boot Hill dispatch bytes.

Extra Bases still uses compact one-byte word indexes through a 172-entry native translation table, making it a good **conceptual comparison** with the 8080 bytecode engines. But Extra Bases' stack model and compile-time dictionary organization are TERSE rather than the earlier game-specific command system.

Gorf, Sea Wolf II and the later console cartridge prototypes use 16-bit direct-threaded words; the Cosmic Raiders and Coloring Book prototypes use TERSE **and call the existing console BIOS** through native service bridges. Thus the Boot Hill line informs the history of interpreted dispatch; the shared dispatcher establishes a common 8080 implementation, rather than a direct code lineage to TERSE.
