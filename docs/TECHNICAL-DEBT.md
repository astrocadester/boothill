# Boot Hill technical debt and verification

| ID | Issue | Required exit evidence |
| --- | --- | --- |
| BH-DEBT-001 | Address-only PATH, LOOP and SUB native control-flow labels have been replaced with operation-based labels | Continue verifying every label against gameplay behavior in MAME |
| BH-DEBT-002 | Bitmap boundaries, glyph dimensions and message record delimiters are resolved. Precise on-screen identity of every sprite and message spacing controls now decoded; precise on-screen identity requires traces | Map specific records to MAME objects and verify remaining text-control effects |
| BH-DEBT-003 | Resolved 13-case keyed deltas, five-boundary tables, seven-entry player reaction records and native sound streams. The shared action-correction/video-destination overlap and 5-byte state pattern lookup are now documented; some auxiliary entity parameter fields still require gameplay interpretation | Trace each remaining auxiliary parameter at runtime and document gameplay-specific meaning |
| BH-DEBT-004 | Linux baseline passed; repeat after final source edits, Windows build and MAME pending | Run, record exact results and preserve original ROM identity |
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
| Linux zmac assembly + original ROM SHA-1 | Baseline PASS, final repeat pending |
| Windows zmac assembly + original ROM SHA-1 | Not executed in current session |
| MAME gameplay launch | Not executed in current session |
| Cabinet hardware | Not executed |

No claim of binary equivalence is made for the edited branch until the direct native build passes.

All 4,554 original address-annotated data bytes were rechecked against their corresponding declarations and have zero mismatches; details in [ROM data audit](rom-data-audit.md). Structural semantics are documented in [graphics/sound RE](graphics-sound-re.md) and the [action classifier trace](action-classifier-re.md). All execution tests are local; there is no GitHub Actions workflow.


### Linux native qualification — 2026-12-05

User-reported `./build.sh` on baseline `21e4e4d16188dc6aa9e852346ae4c2c5000cd6b6`: PASS, 8,192 bytes, all four original device SHA-1 values matched; `roms/boothill.zip` packaged successfully. The subsequent source-label/comment changes require a repeat native build. Windows and MAME qualification remain pending.
