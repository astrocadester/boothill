# Boot Hill technical debt and verification

| ID | Issue | Required exit evidence |
| --- | --- | --- |
| BH-DEBT-001 | Address-only PATH, LOOP and SUB native control-flow labels have been replaced with operation-based labels | Continue verifying every label against gameplay behavior in MAME |
| BH-DEBT-002 | Encoded message control-byte and packed-graphics record boundaries need further semantic work | Native renderer usage and byte-backed table segmentation |
| BH-DEBT-003 | Game-state parameter and position lookup tables include raw byte arrays | Recover actual entry sizes, meaning and consumers before replacing with typed data |
| BH-DEBT-004 | Native SHA-1 build, Windows build and MAME execution not executed in this session | Run, record exact results and preserve original ROM identity |
| BH-DEBT-005 | Physical board decoder/mirrored RAM/I/O decoding not established | Board schematic or hardware trace |

## Changes in feature branch

- Removed the generator-led Python build. Neither platform uses `tools/recover_8080.py`, Python verification or `src/zout` for production builds.
- Moved generated artifacts to ignored root `build/` and ignored `roms/` output. `roms/original/boothill.zip` remains the controlled original reference set.
- Replaced 215 script data bytes with 70 explicitly labeled commands and typed operand directives in original order.
- Converted printable message bytes into literal strings while retaining original encoded `@` bytes and non-character control values.
- Updated README and memory-map SVG; added names to all structural native PATH/LOOP/SUB branches.
- Retained original Python RE research helpers as archival analysis tools only; the build does not call them.

## Verification gates

| Gate | Status |
| --- | --- |
| Existing source and research reviewed | Completed |
| Script-width linear decode of 86 + 129 bytes | Completed |
| Linux zmac assembly + original ROM SHA-1 | Not executed in current session |
| Windows zmac assembly + original ROM SHA-1 | Not executed in current session |
| MAME gameplay launch | Not executed in current session |
| Cabinet hardware | Not executed |

No claim of binary equivalence is made for the edited branch until the direct native build passes.
