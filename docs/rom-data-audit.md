# Boot Hill source-data identity audit

This is an **independent source-level byte audit** of every original `DB` record against the current typed Intel 8080 assembly in PR #6. It is separate from running zmac and checking the complete MAME ROM binaries.

## Audit method

1. Read original `main:src/boothill.asm` and parse each original `DB` directive carrying a ROM-address comment. The recovered addresses and byte sequences define the comparison baseline.
2. Read the PR branch source and walk the corresponding byte-data regions in ascending ROM-address order. Count `DB` bytes, literal assembler strings, and little-endian `DW` words. Resolve local symbols to their exact region-relative ROM offsets and include the `ORG $0800` device boundary.
3. Compare **every emitted reconstructed data byte** to the corresponding original source byte at its precise ROM address. Reject missing, extra, different, or overlapping data.
4. Keep native instruction byte verification separate: original CPU opcode bytes and the final ROM devices still require assembly with the bundled zmac v1.3 and direct SHA-1 comparison.

## Results

| Original region | Data identity | Bytes |
| --- | --- | ---: |
| `$000F` | Interrupt-vector padding | 1 |
| `$011F–$012F` | ROM-test comparison bytes, separator and error display | 17 |
| `$017B–$0E99` | 39 font glyphs, 96 graphic pointers, and 69 width/height raster records | 3,359 |
| `$15B4–$15BB` | Controller input normalization lookup | 8 |
| `$1973–$19AF` | Entity thresholds, state flag patterns, screen destination pointers and word parameters | 61 |
| `$19D0–$1A23` | Two player reaction tables and event-image source/destination pointers | 84 |
| `$1A2C–$1A90` | Keyed state adjustments, movement bounds and position classifier | 101 |
| `$1A91–$1B67` | Two fully decoded interpreter bytecode programs | 215 |
| `$1D17–$1D2A` | Controller direction selection tables | 20 |
| `$1D50–$1FA1` | 38 sound settings, five timed sound sequences, impact captions, 19 message records | 594 |
| `$1FA2–$1FFF` | Original erased ROM bytes | 94 |
| **Total** | **Every original address-annotated `DB` data byte matched** | **4,554** |

**Result: 4,554 / 4,554 bytes matched. Zero mismatches. All 11 regions have matching start and end addresses.**

This confirms that the source-level data reorganization did not alter original byte values or contiguous region lengths. It does **not** establish complete machine-code byte identity: the native `LD`, `JP`, `CALL`, `OUT`, `IN` and other instructions still need to be assembled with the original toolchain. Previously existing native `DW` vector tables are also outside the original `DB` record count and must be verified by the ROM SHA-1 gate.

## Hard RE discoveries behind the cleanup

- `$0200` is not a graphics table boundary: it lies inside the original 39-glyph, 10-byte-per-character font.
- `$0301–$03C0` contains 96 *two-stage* word pointers, not bitmap pixels. Fifteen groups have five frame choices; an additional six-pointer group has no direct first-tier reference.
- `$03C1–$0E99` comprises 69 exact bitmap records. Every record begins with [bytes-per-row, row count], and the source displays the bits of each of its 1,084 raster rows.
- `$198A–$198B` is both a two-byte framebuffer address `$2E5E` and two independently read entity-action correction bytes. See [action classifier](action-classifier-re.md).
- `$1A08–$1A1F` consists of bitmap source pointers and framebuffer destinations; this is not opaque game parameter data.
- `$1D9C–$1E27` is timed sound data, **not native 8080 executable code**; bytecode word `$10` installs the sound stream in RAM `$2000`.
- `$1E4E–$1FA1` has 19 indexed original message records with distinct high-bit markers and character/control payloads.

## Local build and runtime gates

- Linux: `./build.sh`
- Windows: `build.bat`
- MAME: `mame boothill -rompath roms -window -skip_gameinfo`

Both scripts are Python-free and check the original four device SHA-1 values. These local build and MAME gates remain **not executed** for the current PR branch. GitHub Actions are not used.


### Linux native qualification — 2026-12-05

User-reported `./build.sh` on baseline `21e4e4d16188dc6aa9e852346ae4c2c5000cd6b6`: PASS, 8,192 bytes, all four original device SHA-1 values matched; `roms/boothill.zip` packaged successfully. The subsequent source-label/comment changes require a repeat native build. Windows and MAME qualification remain pending.
