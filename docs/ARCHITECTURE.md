# Boot Hill Native Architecture

The Intel 8080 program combines interrupt-driven frame processing, a bitmap renderer, controller callbacks and compact game scripts. See [the interpreter](INTERPRETER.md), [sound architecture](SOUND_MAP.md) and [memory map](MEMORY_MAP.md).

## Native Program Organization

| Region | Function |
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

## Native font and graphic rendering

The original glyph renderer at CPU `$014D–$017A` computes `$0171 + (glyph_index × 10)` and copies ten bytes, separated by a 32-byte framebuffer stride. The complete font is **39 glyphs, each 8 × 10 pixels**, at `$017B–$0300`. Encoded values `$30–$39` select digits, `$40` selects the blank glyph, `$41–$5A` select letters, and `$5B–$5C` select the final two special glyphs. 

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

The assembly declares each bitmap by family and dimensions, separates the two-byte headers from raster rows, and uses `DW` instead of `DB` for the 96 graphic pointers. The first-tier index selects fifteen graphic groups of five pointers each. There is also a six-pointer auxiliary group not selected by that first-tier index. Two of the groups intentionally repeat one image in all five slots. The source annotates all **1,084 bitmap scanlines** with exact MSB-first binary pixel patterns. Four records are not directly referenced by those pointer words: the three records at `$0AE4`, `$0B00` and `$0B17`, plus the `6×36` image at `$0DAF` referenced separately by native code. A `2×17` image begins at `$07FD` and crosses the ROM device boundary at `$0800`; the assembly retains the boundary inside that record.

## Event graphics and exact framebuffer destinations

At `$1A08–$1A1F` the game has six **four-byte image-to-screen mappings**, not generic configuration words. Each record is a little-endian ROM bitmap address followed by a little-endian video-RAM address. The native event renderer at `$1BE2` loads both words, reads the bitmap's width/height header, and transfers the raster rows to the saved screen position.

| Source image | Second player screen address | First player screen address |
| --- | --- | --- |
| `BITMAP_1X26_FRAME_01` (`$0AE4`) | `$380B` | `$3814` |
| `BITMAP_1X21_FRAME_01` (`$0B00`) | `$300C` | `$3013` |
| `BITMAP_1X15_FRAME_01` (`$0B17`) | `$2A0D` | `$2A12` |

The additional screen-clear destination words at `$198A` and `$1990` are 16-bit destination pointers.

## Display Messages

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

## Native Game Data

| Source range | Verified structure | Native consumer |
| --- | --- | --- |
| `$011F–$0126` | Eight ROM-test comparison bytes | Startup checksum check |
| `$0127` | Separator/reference byte | Between the two indexed groups |
| `$0128–$012F` | Eight ROM-error display values | Startup error output |
| `$1973–$1977` | Five coordinate selection thresholds | `ACCESS_GAME_PARAMETER_RECORD` |
| `$1981–$1989` | Action-class thresholds and adjustment bytes | `DECODE_ENTITY_ACTION_INDEX` |
| `$1998–$19A3` and `$19A4–$19AF` | Two six-entry secondary sprite offset tables | `LOOKUP_WORD_POINTER_BY_INDEX` |
| `$19D0–$19EB`, `$19EC–$1A07` | Two seven-entry, four-byte hit-reaction tables | Indexed four-byte loads at `$1618` |
| `$1A08–$1A23` | Four-byte event-render configuration records | `LIMIT_EVENT_CODE_TO_THREE` |
| `$1A2C–$1A45` | 13 two-byte state keys | `READ_GAME_STATE_PARAMETER` |
| `$1A46–$1A52`, `$1A53–$1A5F` | Two parallel 13-byte signed adjustment tables | First/second entity-state update |
| `$1A60–$1A69`, `$1A6A–$1A73` | Two five-entry lower/upper boundary tables | `APPLY_ENTITY_DELTA_WITH_LOOKUP` |
| `$1A7A–$1A90` | Seven three-byte threshold/response records and fallback | `CALCULATE_PLAYER_POSITION_DELTA` |
| `$1E4E–$1FA1` | 19 high-bit-indexed display messages, including control bytes and strings | `DRAW_INDEXED_CHARACTER` |
| `$1FA2–$1FFF` | 94 bytes of erased ROM fill `$FF` | Padding |

The 8-entry lookup at `$15B4` is the controller bit-field normalization lookup: port input bits 4–6 index the table and its value is combined with the remaining input bits using `AND $8F` and `OR (HL)`. At `$197C`, five state flag patterns are indexed by the native state counter.

## Raster Consumers and Player Parameters

The direct event renderer at $1BBE loads the 6-by-36 raster at $0DAF and destination $3A0D. The same direct-copy routine at $1BF7 consumes the three cactus-shaped records at $0AE4/$0B00/$0B17 through six image/destination pairs. It loads width into C and height into B, copies C bytes, then advances the destination by $20 for each row. Unlike the indexed entity renderer at $1194/$11EB it does not pass the source through the shift hardware. The three cactus-shaped images and the direct event panel are separate from the fifteen indexed graphic groups. The direct panel depicts the covered wagon; exact screen orientation is not established.

The parameter consumer at $1339 selects a coordinate band from descending thresholds $A0,$80,$60,$30,$0E. For coordinates >=$0E the respective ranges are $A0-$FF, $80-$9F, $60-$7F, $30-$5F and $0E-$2F. At $1350 the upper input/status nibble becomes a nonzero selector (zero maps to one). $135B stores the selector at player record offset 4, and the band at offset 5, performs the keyed adjustment, and stores the resulting C at offset 13. For selector >=11 the subsequent two-byte lookup uses index 5 rather than the coordinate band. The two tables at $1998/$19A4 are copied to $2065-$2066 and $2077-$2078 respectively (player offsets 10-11). Their low bytes are identical; high byte differs for bands 0, 1 and 4. These are secondary sprite row/column offsets, as described below.

## Bitmap Families and Secondary Sprites

The 48×36 image at `$0DAF` depicts a covered wagon. The three direct overlays depict cacti. Groups 05–11 contain seven cowboy upper-body aiming poses, each with five size variants; groups 12–14 contain three lower-body poses, each with five size variants. The other records comprise five skull-shaped variants, three falling-cowboy variants, five prone-cowboy variants and two fixed silhouettes. These visual descriptions do not establish every gameplay selection.

The renderer at $112D reads the primary packed position at entity offsets 2–3 and graphic ID/size at 4–5. The secondary offset pair at 10–11 is used directly to calculate a second framebuffer destination: primary address + 32 × row offset, then add the column offset to the low byte without carry. A zero row offset suppresses secondary rendering. The secondary graphic ID and size are at 12–13. The tables at $1998 and $19A4 therefore hold row/column offsets, not pointers. The different column values compensate for the two facing directions. Index 5 disables the secondary image. Previous raster addresses/dimensions occupy offsets 6–9 and 14–17; the interrupt clear routine consumes these descriptors, and the pending-update routine saves the new bounds. The saved width includes the extra shifted byte. This establishes the 18-byte record layout for the renderer; exact gameplay meaning of every flag and auxiliary state value is not established.

The threshold scan at $170F also reads the adjacent $1978–$197C bytes as coordinate-band position limits; the last byte ($7A) is shared with the game-state flag table. 

## Shared ROM Data: Entity Action Classification

The original Intel 8080 routine `DECODE_ENTITY_ACTION_INDEX` at `$146C` uses **two consecutive table scans** to turn an entity coordinate into a class number and a position-relative offset. These scans intentionally overlap a separate little-endian video destination table. 

### First scan: select a class band

At `$1476`, the routine starts with `HL=$1981`, `B=1` and the entity coordinate in `A`. Each loop adds three to `B`, compares `A` with the current threshold, and advances `HL`. It continues while `A` is greater than or equal to the threshold. The threshold bytes are:

| ROM address | Value | Shared use |
| --- | --- | --- |
| `$1981` | `$58` | First-stage threshold |
| `$1982` | `$71` | First-stage threshold |
| `$1983` | `$8F` | First-stage threshold |
| `$1984` | `$A8` | First-stage threshold |
| `$1985` | `$FF` | First-stage upper threshold **and** second-stage starting byte |

The normal entity coordinate domain must be validated with execution traces; the table behavior below is computed for input `$0E–$FE` only. The extremely low and `$FF` cases can scan into adjacent data and should not be assumed to represent valid positions.

### Second scan: correct the position

At `$1480`, the routine sets `HL=$1985`, `DE=$1988`, then repeats: decrement `B`, increment both pointers, compare `A` with `(HL)`, and repeat if `A` is less than that comparator byte. On termination, it reads `(DE)`, subtracts that value from `A` into `C`, then returns the class `B` in `A`.

The code therefore uses these **overlapping bytes**:

| Address | Value | Meaning |
| --- | --- | --- |
| `$1985` | `$FF` | Upper bound for scan 1; base for scan 2 |
| `$1986` | `$80` | Second-stage comparison |
| `$1987` | `$50` | Second-stage comparison |
| `$1988` | `$0E` | Low comparison threshold and DE adjustment-table base |
| `$1989` | `$9E` | High-coordinate correction |
| `$198A` | `$5E` | Mid-coordinate correction **and** low byte of screen address `$2E5E` |
| `$198B` | `$2E` | Low-coordinate correction **and** high byte of screen address `$2E5E` |

That last destination word is the first entry in `SECOND_ENTITY_SCREEN_CLEAR_DESTINATIONS`, read as a proper 16-bit address by the separate entity-clear routine. These are two independent original consumers of the **same two bytes**. Both interpretations must be retained in the source; the table cannot be split or duplicated.

### Exact computed output for coordinate inputs $0E–$FE

The following table applies the original branch conditions, byte increments and unsigned comparisons. `C` is `(input - adjustment) & $FF`, and `A` returns the class number.

| Input A | Returned class A | DE correction address | Subtract value |
| --- | ---: | --- | --- |
| `$0E–$4F` | 1 | `$198B` | `$2E` |
| `$50–$57` | 2 | `$198A` | `$5E` |
| `$58–$70` | 5 | `$198A` | `$5E` |
| `$71–$7F` | 8 | `$198A` | `$5E` |
| `$80–$8E` | 9 | `$1989` | `$9E` |
| `$8F–$A7` | 12 | `$1989` | `$9E` |
| `$A8–$FE` | 15 | `$1989` | `$9E` |

This output also explains why the native game routines compare the returned action class against `$07` and `$0A`: the table produces classes both below and above those thresholds.

The overlapping bytes are stored once as `DW $2E5E` in the source and read individually by the action classifier.
