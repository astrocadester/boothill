# Boot Hill — ROM-backed graphics, sound and game-data structures

## Native font and graphic rendering

The original glyph renderer at CPU `$014D–$017A` computes `$0171 + (glyph_index × 10)` and copies ten bytes, separated by a 32-byte framebuffer stride. The complete font is **39 glyphs, each 8 × 10 pixels**, at `$017B–$0300`. Encoded values `$30–$39` select digits, `$40` selects the blank glyph, `$41–$5A` select letters, and `$5B–$5C` select the final two special glyphs. The old graphics-section boundary at `$0200` fell inside a ten-row glyph and was not a real data boundary.

The two-stage graphic lookup at `RESOLVE_INDEXED_GRAPHIC_POINTER` (`$11B3`) accesses these original tables:

| ROM range | Native layout | Evidence |
| --- | --- | --- |
| `$0301–$031E` | 15 little-endian graphic-frame-group pointers | First multiply by two and indirect pointer load |
| `$031F–$03C0` | 81 little-endian frame pointers, organized around five-frame groups | Second multiply by two and indirect pointer load |
| `$03C1–$0E99` | 69 consecutive variable-size bitmap records | Each header plus payload ends exactly at the next record |

After the second lookup, the native routine loads `C` from the first byte and `B` from the second, then passes the raster pointer to the drawing routines. These draw **C bytes per scanline and B scanlines**. Consequently, each image is precisely:

```asm
BITMAP_WXH_FRAME_NN:
        DB width,height  ; C=bytes per row, B=rows
        DB ...           ; row 0, exactly width bytes
        DB ...           ; row 1, exactly width bytes
        ; through row height-1
```

The source now declares every record with a dimensional frame name, separates the two-byte headers from raster rows, and uses `DW` instead of `DB` for the 96 graphic pointers. The first-tier index selects fifteen graphic groups of five pointers each. There is also a six-pointer auxiliary group not selected by that first-tier index. Two of the groups intentionally repeat one image in all five slots. The source annotates all **1,084 bitmap scanlines** with exact MSB-first binary pixel patterns. Four records are not directly referenced by those pointer words: the three records at `$0AE4`, `$0B00` and `$0B17`, plus the `6×36` image at `$0DAF` referenced separately by native code. A `2×17` image begins at `$07FD` and crosses the ROM device boundary at `$0800`; the assembly retains the boundary inside that record.

## Event graphics and exact framebuffer destinations

At `$1A08–$1A1F` the game has six **four-byte image-to-screen mappings**, not generic configuration words. Each record is a little-endian ROM bitmap address followed by a little-endian video-RAM address. The native event renderer at `$1BE2` loads both words, reads the bitmap's width/height header, and transfers the raster rows to the saved screen position.

| Source image | Second player screen address | First player screen address |
| --- | --- | --- |
| `BITMAP_1X26_FRAME_01` (`$0AE4`) | `$380B` | `$3814` |
| `BITMAP_1X21_FRAME_01` (`$0B00`) | `$300C` | `$3013` |
| `BITMAP_1X15_FRAME_01` (`$0B17`) | `$2A0D` | `$2A12` |

The additional screen-clear destination words at `$198A` and `$1990` have also been converted from two-byte hex sequences into genuine `DW` pointers.

## Sound engine and programs

The interrupt sequencer at `$0F18–$0F61` reads its *data-stream pointer* from RAM `$2000`. A stream byte with bit 7 set installs a hold/repeat count in `$2005`; subsequent two-byte entries provide a timing value and a sound index. A standalone `$00` terminates the sequence. The index is doubled to select two original output values from `$1D50`, which the native code writes to ports `$05` and `$06`.

| ROM region | Contents |
| --- | --- |
| `$1D50–$1D9B` | 38 pairs of port-$05/port-$06 sound settings |
| `$1D9C–$1DB9` | Sound sequence 1, 14 timing/index events |
| `$1DBA–$1DC7` | Sound sequence 2, 6 events |
| `$1DC8–$1DDF` | Sound sequence 3, 11 events |
| `$1DE0–$1DF5` | Sound sequence 4, 10 events |
| `$1DF6–$1E27` | Sound sequence 5, 24 events |
| `$1E28–$1E4D` | 38-byte encoded comic impact captions (UGH, POW, ZAP, WAM, BAM and others) |

**Important interpreter correction:** Command `$10` at native handler `$1C7F` installs a *sound data pointer* into `$2000` when its state condition holds. The script operand `$1D9C` is the address of the first sound sequence, **not a native machine-code callback**. The separate event callback word `$04` stores a callback address in `$200F`.

## Native game-data records

| Source range | Verified structure | Native consumer |
| --- | --- | --- |
| `$011F–$0126` | Eight ROM-test comparison bytes | Startup checksum check |
| `$0127` | Separator/reference byte | Between the two indexed groups |
| `$0128–$012F` | Eight ROM-error display values | Startup error output |
| `$1973–$1977` | Five coordinate selection thresholds | `ACCESS_GAME_PARAMETER_RECORD` |
| `$1981–$1989` | Action-class thresholds and adjustment bytes | `DECODE_ENTITY_ACTION_INDEX` |
| `$1998–$19A3` and `$19A4–$19AF` | Two indexed six-word parameter tables | `LOOKUP_WORD_POINTER_BY_INDEX` |
| `$19D0–$19EB`, `$19EC–$1A07` | Two seven-entry, four-byte hit-reaction tables | Indexed four-byte loads at `$1618` |
| `$1A08–$1A23` | Four-byte event-render configuration records | `LIMIT_EVENT_CODE_TO_THREE` |
| `$1A2C–$1A45` | 13 two-byte state keys | `READ_GAME_STATE_PARAMETER` |
| `$1A46–$1A52`, `$1A53–$1A5F` | Two parallel 13-byte signed adjustment tables | First/second entity-state update |
| `$1A60–$1A69`, `$1A6A–$1A73` | Two five-entry lower/upper boundary tables | `APPLY_ENTITY_DELTA_WITH_LOOKUP` |
| `$1A7A–$1A90` | Seven three-byte threshold/response records and fallback | `CALCULATE_PLAYER_POSITION_DELTA` |
| `$1E4E–$1FA1` | 19 high-bit-indexed display messages, including control bytes and strings | `DRAW_INDEXED_CHARACTER` |
| `$1FA2–$1FFF` | 94 bytes of erased ROM fill `$FF` | Padding |

The reconstructed source keeps numeric byte fields only when the original consumer reads individual bytes. Genuine 16-bit word fields and addresses use `DW`. Original character runs use assembler string literals. Structure labels, lengths and offsets are derived from the native instruction flow and bytes, not from an invented host parser or art assets.

## Shared-operand reverse engineering

The entity action classifier at `$146C` intentionally reuses the same ROM bytes as the first screen-clear destination word `$2E5E` at `$198A–$198B`. These bytes are read individually as signed/unsigned correction operands by the classifier and together as an address by the screen-clear service. See [the 8080 action-classifier trace](action-classifier-re.md) for the exact thresholds, overlapping fields and computed output for coordinate inputs `$0E–$FE`.

The 8-entry lookup at `$15B4` is also now identified as the controller bit-field normalization lookup: port input bits 4–6 index the table and its value is combined with the remaining input bits using `AND $8F` and `OR (HL)`. It is not an unexplained graphics block. At `$197C`, five state flag patterns are indexed by the native state counter.

## Validation gates

**Completed:** independent byte-count checks for all 69 bitmap headers/bodies, all 96 graphic pointers, every sound sequence and tone table, and the reconstructed font/message ranges. Every indexed bitmap header plus width × height raster bytes reaches its next validated boundary. **Not yet executed:** the complete zmac v1.3 assembly, per-device original SHA-1 comparison, MAME run, and physical hardware test. These remain separate required gates. No GitHub Actions are used.

## Final native-consumer pass — 2026-12-05

### Message controls

The indexed message entry at $1B6B scans high-bit markers, decrements the requested one-based index for each marker, and passes the selected marker's low seven bits to $0130. This is a glyph count, not a byte length. The renderer ignores further negative bytes. For a nonnegative byte below $30 it advances the video destination by $30 minus that byte, without decrementing the glyph count. Each destination increment crossing a 32-byte boundary adds two to D. A glyph writes ten bytes with stride $20 and consumes one count. Encoded $40 is a blank, $5B has an exclamation-shaped raster, and $5C has a wedge-shaped raster; neither is the literal ASCII punctuation represented by its encoding.

| Control | Destination increments | Example |
|---|---:|---|
| $2D | 3 | Press one or two player buttons / final instruction |
| $2B | 5 | Press one player button |
| $2A | 6 | Player handles instruction |
| $29 | 7 | Insert one more coin |
| $28 | 8 | Computer controls instruction |
| $27 | 9 | To start game |
| $26 | 10 | Insert coin |
| $25 | 11 | Boot Hill title |
| $24 | 12 | Get ready / blank row |
| $20 | 16 | Separator |
| $1D | 19 | Single player |
| $13 | 29 | SHOT ME |

Message 7 is an intentional marker-only entry: its count is nine, the following high-bit marker is ignored by the renderer, and the next spacing control and nine blank glyphs are consumed. Message 8 starts at that second marker and produces the same output. The $00 at the end of the stored stream is not a general renderer terminator: if consumed by $0130 it would advance 48 destination columns. Normal indexed rendering stops at its glyph count.

### Raster consumers and player parameters

The direct event renderer at $1BBE loads the 6-by-36 raster at $0DAF and destination $3A0D. The same direct-copy routine at $1BF7 consumes the three cactus-shaped records at $0AE4/$0B00/$0B17 through six image/destination pairs. It loads width into C and height into B, copies C bytes, then advances the destination by $20 for each row. Unlike the indexed entity renderer at $1194/$11EB it does not pass the source through the shift hardware. The three cactus-shaped images and the direct event panel are separate from the fifteen indexed graphic groups. Exact on-screen orientation and panel identity require runtime confirmation.

The parameter consumer at $1339 selects a coordinate band from descending thresholds $A0,$80,$60,$30,$0E. For coordinates >=$0E the respective ranges are $A0-$FF, $80-$9F, $60-$7F, $30-$5F and $0E-$2F. At $1350 the upper input/status nibble becomes a nonzero selector (zero maps to one). $135B stores the selector at player record offset 4, and the band at offset 5, performs the keyed adjustment, and stores the resulting C at offset 13. For selector >=11 the subsequent two-byte lookup uses index 5 rather than the coordinate band. The two tables at $1998/$19A4 are copied to $2065-$2066 and $2077-$2078 respectively (player offsets 10-11). Their low bytes are identical; high byte differs for bands 0, 1 and 4. These are paired values, not ROM pointers. Final gameplay names for the two fields remain open pending runtime evidence.


### Linux native qualification — 2026-12-05

User-reported `./build.sh` on baseline `21e4e4d16188dc6aa9e852346ae4c2c5000cd6b6`: PASS, 8,192 bytes, all four original device SHA-1 values matched; `roms/boothill.zip` packaged successfully. The subsequent source-label/comment changes require a repeat native build. Windows and MAME qualification remain pending.

### Bitmap identity pass — 2026-12-05

Inspecting the raster rows in LSB-first order within each byte makes the connected silhouettes visible. The original byte values and MSB-first inline source art remain unchanged. The 48×36 direct-copy image at $0DAF depicts a covered wagon (canopy and two spoked wheels); the three direct overlay sizes depict cacti. Groups 05–11 are seven cowboy upper-body aiming poses, each with five size variants. Groups 12–14 are three lower-body/leg poses, each with five size variants. Source names now distinguish these 54 bitmap records. The remaining 15 records retain dimensional names until their identities are established. Exact pose orientation and gameplay selection remain subject to MAME validation. The source comment cleanup retains operational details; longer trace explanations are maintained here and in the action-classifier document.

### Secondary sprite positioning and remaining raster families — 2026-12-05

The renderer at $112D reads the primary packed position at entity offsets 2–3 and graphic ID/size at 4–5. The secondary offset pair at 10–11 is used directly to calculate a second framebuffer destination: primary address + 32 × row offset, then add the column offset to the low byte without carry. A zero row offset suppresses secondary rendering. The secondary graphic ID and size are at 12–13. The tables at $1998 and $19A4 therefore hold row/column offsets, not pointers. The different column values compensate for the two facing directions. Index 5 disables the secondary image. Previous raster addresses/dimensions occupy offsets 6–9 and 14–17; the interrupt clear routine consumes these descriptors, and the pending-update routine saves the new bounds. The saved width includes the extra shifted byte. This establishes the 18-byte record layout for the renderer; exact gameplay meaning of every flag and auxiliary state value is not established.

The threshold scan at $170F also reads the adjacent $1978–$197C bytes as coordinate-band position limits; the last byte ($7A) is shared with the game-state flag table. The four preceding bytes are now named accordingly.

All 69 bitmap records now have descriptive family names. The remaining 15 are five skull-shaped variants (group 04), three falling-cowboy variants (group 02), five prone-cowboy variants (group 03), and two fixed silhouettes (groups 00 and 01). The skull-shaped and fixed silhouettes are visual descriptions rather than confirmed gameplay identities. The falling and prone names are based on raster silhouettes; exact state usage needs a gameplay trace. No pixels or encoded operands changed in this naming pass.

User's Linux zmac build and MAME 0.289 screenshot on 2026-12-05 show both cowboys, wagon, score/countdown and DRAW! display; all four original ROM SHA-1s matched before the final symbol renames. This is a successful launch and gameplay sample, not exhaustive trace coverage.
