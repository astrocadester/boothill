# Boot Hill native indexed-bytecode programs

Both original ROM scripts are now defined directly in [src/boothill.asm](../src/boothill.asm), with named opcode constants, individual instruction rows, 16-bit address operands and in-place labels for reached script targets. Their command lengths were independently checked against the recovered native handler ABI; they consume exactly 86 + 129 = 215 bytes.

Each row below identifies the original ROM address of the command, its decoded opcode and the behavior derived from the original native interpreter. The original ROM data—not a host-language translation—is assembled.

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

## Key native control flow

The first root at `$1A91` initializes RAM state, installs the event callback at `$1AAE`, and draws message fields. `$1AAB` jumps back to the drawing operation at `$1A9D`. A later setup path copies fixed five-byte payloads and branches to the message/ready script.

The second root at `$1AE7` resets native state, transfers into native code at `$1C95`, installs a timed sound-data sequence through RAM `$2000`, tests RAM `$2011`, selects a display message and continues into game-state, player selection and drawing operations. `IF_RAM_ZERO` commands preserve native 16-bit branch addresses.

`FRAME_YIELD` (`$00`) is *not* an entry in the sixteen-word handler table. It branches to the frame scheduler at `$0F9F`; only commands `$01–$10` dispatch through the vector table starting at `$1953`.

## Semantics and verification

The command names reflect observed native behavior; they are not asserted to be original DNA source macro spellings. Packed art and lookup data are now split into original field-level records, literal glyph strings, native 16-bit pointers and typed game-parameter entries. See [graphics and sound RE](graphics-sound-re.md). Direct zmac assembly and SHA-1 comparison remain pending for this edit.
