# Boot Hill reverse-engineering sprint

The original 8080 ROM bytes and recovered native instruction flow remain authoritative. Keep `src/boothill.asm` as directly assembled source; do not regenerate it as a build step.

| Task | Status | Verification and next action |
| --- | --- | --- |
| BH-RE-001 Native reproducible builds | Implemented, verification pending | Linux and Windows use zmac v1.3; run both and confirm four original SHA-1s |
| BH-RE-002 ROM source layout | Implemented | One 8 KB assembly source; generated listing only in `build/` |
| BH-RE-003 16-command interpreter ABI | Documented | Cross-reference all 16 handlers in native code |
| BH-RE-004 Both complete interpreted scripts | Structured | 70 command records covering 215 original bytes; byte-exact assembly check pending |
| BH-RE-005 Encoded text display | Partially resolved | Readable bytes expressed as assembler string runs; trace control-byte format |
| BH-RE-006 Native control-flow names | In progress | All address-only PATH/LOOP/SUB labels resolved; verify operation-based names during gameplay traces |
| BH-RE-007 Graphics and lookup data | In progress | Packed art correctly remains DB; recover glyph/sprite boundaries and parameter table semantics |
| BH-RE-008 Hardware and execution | Pending | Compare ROM checksums, run MAME, inspect board decoder/mirrors |

Original source authority, native compiler verification, MAME and hardware are separate gates. See `ENGINEERING-RULES.md`.
