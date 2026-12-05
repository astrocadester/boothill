# Boot Hill technical debt and verification

| ID | Issue | Required exit evidence |
| --- | --- | --- |
| BH-DEBT-001 | Address-only PATH, LOOP and SUB native control-flow labels have been replaced with operation-based labels | Continue verifying every label against gameplay behavior in MAME |
| BH-DEBT-002 | All 69 raster records have descriptive family names; 7 skull-shaped/fixed silhouette records and exact gameplay poses require runtime confirmation | Trace graphic selection in MAME |
| BH-DEBT-003 | 18-byte renderer record, primary/secondary graphic fields, offset tables and previous raster bounds decoded | Validate remaining gameplay-specific flags and auxiliary state meanings |
| BH-DEBT-004 | Linux native build and MAME launch PASS; Windows static review PASS | Repeat Linux build after final symbol changes; Windows execution unavailable |
| BH-DEBT-005 | Physical board decoder/mirrored RAM/I/O decoding not established | Board schematic or hardware trace |

## Changes in feature branch

- Removed the generator-led Python build. Neither platform uses `tools/recover_8080.py`, Python verification or `src/zout` for production builds.
- Moved generated artifacts to ignored root `build/` and ignored `roms/` output. `roms/original/boothill.zip` remains the controlled original reference set.
- Replaced 215 script data bytes with 70 explicitly labeled commands and typed operand directives in original order.
- Reconstructed 39 glyphs (8×10), 96 two-stage graphic pointers, all 69 width/height raster records, and 19 indexed message records. Encoded characters use literal strings with control bytes retained.
- Updated README and memory-map SVG; added names to all structural native PATH/LOOP/SUB branches.
- Retained original Python RE research helpers as archival analysis tools only; the build does not call them.

## Verification gates

| Gate | Status |
| --- | --- |
| Existing source and research reviewed | Completed |
| Script-width linear decode of 86 + 129 bytes | Completed |
| Linux zmac assembly + original ROM SHA-1 | PASS on user-tested revision; repeat after latest symbol changes |
| Windows zmac assembly + original ROM SHA-1 | Static review PASS; execution unavailable |
| MAME gameplay launch | PASS, MAME 0.289, user screenshot |
| Cabinet hardware | Not executed |

The user-tested revision assembled to all four original SHA-1 values. The latest symbol-only changes require a repeat build.

All 4,554 original address-annotated data bytes were rechecked against their corresponding declarations and have zero mismatches; details in [ROM data audit](rom-data-audit.md). Structural semantics are documented in [graphics/sound RE](graphics-sound-re.md) and the [action classifier trace](action-classifier-re.md). All execution tests are local; there is no GitHub Actions workflow.


### Linux native qualification — 2026-12-05

User-reported `./build.sh` on baseline `21e4e4d16188dc6aa9e852346ae4c2c5000cd6b6`: PASS, 8,192 bytes, all four original device SHA-1 values matched; `roms/boothill.zip` packaged successfully. The subsequent source-label/comment changes require a repeat native build. Windows and MAME qualification remain pending.

### Qualification update — 2026-12-05

User's latest Linux build passed all four original ROM SHA-1 checks and packaged the MAME set. MAME 0.289 displayed both cowboys, covered wagon, score/countdown and DRAW! message. Windows batch script was reviewed against the Linux script: matching assembler arguments, bank order, sizes, hashes, error checks and ZIP packaging. Windows execution is unavailable; static review is accepted for this closeout, not recorded as an execution pass. Final symbol-only source edits require a repeat Linux build.
