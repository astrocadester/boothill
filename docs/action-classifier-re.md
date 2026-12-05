# Boot Hill entity action classification — shared ROM data

The original Intel 8080 routine `DECODE_ENTITY_ACTION_INDEX` at `$146C` uses **two consecutive table scans** to turn an entity coordinate into a class number and a position-relative offset. These scans intentionally overlap a separate little-endian video destination table. This was obscured when the bytes at `$1981–$1997` were rendered as unrelated `DB` blocks.

## First scan: select a class band

At `$1476`, the routine starts with `HL=$1981`, `B=1` and the entity coordinate in `A`. Each loop adds three to `B`, compares `A` with the current threshold, and advances `HL`. It continues while `A` is greater than or equal to the threshold. The threshold bytes are:

| ROM address | Value | Shared use |
| --- | --- | --- |
| `$1981` | `$58` | First-stage threshold |
| `$1982` | `$71` | First-stage threshold |
| `$1983` | `$8F` | First-stage threshold |
| `$1984` | `$A8` | First-stage threshold |
| `$1985` | `$FF` | First-stage upper threshold **and** second-stage starting byte |

The normal entity coordinate domain must be validated with execution traces; the table behavior below is computed for input `$0E–$FE` only. The extremely low and `$FF` cases can scan into adjacent data and should not be assumed to represent valid positions.

## Second scan: correct the position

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

## Exact computed output for coordinate inputs $0E–$FE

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

## Source implementation

`src/boothill.asm` now uses distinct labels for the first scan, the second scan, the overlapping adjustment-table base, and the screen-clear pointer table. The overlapping `$5E,$2E` bytes are represented **once** as `DW $2E5E` at their native screen-address use. The action classifier legitimately reads those same bytes with byte loads.

No original ROM bytes are changed by this interpretation. Full zmac assembly and MAME gameplay validation are still separate local verification gates; GitHub Actions is not used.
