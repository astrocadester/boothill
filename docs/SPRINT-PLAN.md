# Boot Hill reverse-engineering sprint

The original 8080 ROM bytes and recovered native instruction flow remain authoritative. Keep `src/boothill.asm` as directly assembled source; do not regenerate it as a build step.

| Task | Status | Verification and next action |
| --- | --- | --- |
| BH-RE-001 Native reproducible builds | Implemented, verification pending | Linux and Windows use zmac v1.3; run both and confirm four original SHA-1s |
| BH-RE-002 ROM source layout | Implemented | One 8 KB assembly source; generated listing only in `build/` |
| BH-RE-003 16-command interpreter ABI | Documented | Cross-reference all 16 handlers in native code |
| BH-RE-004 Both complete interpreted scripts | Structured | 70 command records covering 215 original bytes; byte-exact assembly check pending |
| BH-RE-005 Encoded text display | Resolved structurally | 39 glyphs and 19 high-bit-indexed, separately named message records; continue display trace verification |
| BH-RE-006 Native control-flow names | In progress | All address-only PATH/LOOP/SUB labels resolved; verify operation-based names during gameplay traces |
| BH-RE-007 Graphics and lookup data | Structurally resolved; original data verified | 96 pointer words, 69 width/height bitmap records, two seven-entry player reaction tables, 13 action key/delta cases and classifier recovered; exact overlap at $198A–$198B and six event bitmap-to-screen pointers traced; gameplay naming validation pending |
| BH-RE-008 Hardware and execution | Pending | Run native Linux and Windows builds locally, compare original ROM checksums, run MAME, inspect board decoder/mirrors; no GitHub Actions |

A source-only data audit confirms all 4,554 original address-annotated DB bytes against the rewritten declarations with zero mismatches. See [ROM data audit](rom-data-audit.md).

Original source authority, native compiler verification, MAME and hardware are separate gates. See `ENGINEERING-RULES.md`.

Source-level structural evidence: [graphics/sound RE](graphics-sound-re.md).
