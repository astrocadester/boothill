# Boot Hill reverse-engineering sprint

The original 8080 ROM bytes and recovered native instruction flow remain authoritative. Keep `src/boothill.asm` as directly assembled source; do not regenerate it as a build step.

| Task | Status | Verification and next action |
| --- | --- | --- |
| BH-RE-001 Native reproducible builds | Linux PASS; Windows static review PASS | Repeat Linux after final symbol changes; Windows execution unavailable |
| BH-RE-002 ROM source layout | Implemented | One 8 KB assembly source; generated listing only in `build/` |
| BH-RE-003 16-command interpreter ABI | Documented | Cross-reference all 16 handlers in native code |
| BH-RE-004 Both complete interpreted scripts | Structured | 70 command records covering 215 original bytes; byte-exact assembly check pending |
| BH-RE-005 Encoded text display | Resolved structurally | 39 glyphs and 19 high-bit-indexed, separately named message records; continue display trace verification |
| BH-RE-006 Native control-flow names | In progress | All address-only PATH/LOOP/SUB labels resolved; verify operation-based names during gameplay traces |
| BH-RE-007 Graphics and lookup data | 69 named raster records; composite sprite layout decoded | Confirm remaining silhouette identities and gameplay-specific flag meanings in MAME |
| BH-RE-008 Hardware and execution | Linux and MAME launch PASS | Physical board decoder/mirrors remain separate; Windows execution unavailable |

A source-only data audit confirms all 4,554 original address-annotated DB bytes against the rewritten declarations with zero mismatches. See [ROM data audit](rom-data-audit.md).

Original source authority, native compiler verification, MAME and hardware are separate gates. See `ENGINEERING-RULES.md`.

Source-level structural evidence: [graphics/sound RE](graphics-sound-re.md).


### Linux native qualification — 2026-12-05

User-reported `./build.sh` on baseline `21e4e4d16188dc6aa9e852346ae4c2c5000cd6b6`: PASS, 8,192 bytes, all four original device SHA-1 values matched; `roms/boothill.zip` packaged successfully. The subsequent source-label/comment changes require a repeat native build. Windows and MAME qualification remain pending.

### Qualification update — 2026-12-05

User's latest Linux build passed all four original ROM SHA-1 checks and packaged the MAME set. MAME 0.289 displayed both cowboys, covered wagon, score/countdown and DRAW! message. Windows batch script was reviewed against the Linux script: matching assembler arguments, bank order, sizes, hashes, error checks and ZIP packaging. Windows execution is unavailable; static review is accepted for this closeout, not recorded as an execution pass. Final symbol-only source edits require a repeat Linux build.
