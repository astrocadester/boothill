# Boot Hill 16-word executable game scripts

Recovered by decoding the real 8080 handler operand consumption.
Original program roots are $1A91 and $1AE7. Zero enters the
native scheduler. Unlike the later DNA baseball VM, Boot Hill
uses script PC $2006 and nonzero token slots $01–$10.

| Address | Original bytes | Reconstructed operation | Operands |
|---|---|---|---|
| $1A91 | 06 01 11 20 | STORE_BYTE | {'value': 1, 'ram_address': 8209} |
| $1A95 | 06 00 44 20 | STORE_BYTE | {'value': 0, 'ram_address': 8260} |
| $1A99 | 04 0A AE 1A | SET_EVENT_AND_CALLBACK | {'event_byte': 10, 'callback_address': 6830} |
| $1A9D | 02 0E 00 24 | DRAW_INDEXED_GLYPH | {'glyph_index': 14, 'pointer': 9216} |
| $1AA1 | 03 1E | SET_2023_BYTE | {'state_byte': 30, 'destination': 8227} |
| $1AA3 | 00 | FRAME_YIELD | {} |
| $1AE7 | 08 | RESET_NATIVE_STATE | {} |
| $1AE8 | 0F 95 1C | NATIVE_TRANSFER | {'address': 7317} |
| $1AEB | 08 | RESET_NATIVE_STATE | {} |
| $1AEC | 10 9C 1D | ARM_NATIVE_CALLBACK | {'address': 7580} |
| $1AEF | 0B 11 20 FB 1A | IF_RAM_ZERO | {'test_ram': 8209, 'branch_address': 6907} |
| $1AF4 | 02 12 00 2C | DRAW_INDEXED_GLYPH | {'glyph_index': 18, 'pointer': 11264} |
| $1AF8 | 05 FF 1A | JUMP_SCRIPT | {'address': 6911} |
| $1AFB | 02 13 00 30 | DRAW_INDEXED_GLYPH | {'glyph_index': 19, 'pointer': 12288} |
| $1AFF | 03 69 | SET_2023_BYTE | {'state_byte': 105, 'destination': 8227} |
| $1B01 | 00 | FRAME_YIELD | {} |

Modern operation labels are descriptive RE names; original DNA
assembler macro spellings remain unknown.
