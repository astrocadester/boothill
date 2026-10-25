; Boot Hill indexed 8080 bytecode; original bytes, decoded operands
; Dictionary $1951, opcodes $01-$10; $00 means native frame handoff.
        ORG $1A91
SCRIPT_1A91:
        DB $06,$01,$11,$20  ; STORE_BYTE {'value': 1, 'ram_address': 8209}
        DB $06,$00,$44,$20  ; STORE_BYTE {'value': 0, 'ram_address': 8260}
        DB $04,$0A,$AE,$1A  ; SET_EVENT_AND_CALLBACK {'event_byte': 10, 'callback_address': 6830}
        DB $02,$0E,$00,$24  ; DRAW_INDEXED_GLYPH {'glyph_index': 14, 'pointer': 9216}
        DB $03,$1E  ; SET_2023_BYTE {'state_byte': 30, 'destination': 8227}
        DB $00  ; FRAME_YIELD {}
        ORG $1AE7
SCRIPT_1AE7:
        DB $08  ; RESET_NATIVE_STATE {}
        DB $0F,$95,$1C  ; NATIVE_TRANSFER {'address': 7317}
        DB $08  ; RESET_NATIVE_STATE {}
        DB $10,$9C,$1D  ; ARM_NATIVE_CALLBACK {'address': 7580}
        DB $0B,$11,$20,$FB,$1A  ; IF_RAM_ZERO {'test_ram': 8209, 'branch_address': 6907}
        DB $02,$12,$00,$2C  ; DRAW_INDEXED_GLYPH {'glyph_index': 18, 'pointer': 11264}
        DB $05,$FF,$1A  ; JUMP_SCRIPT {'address': 6911}
SCRIPT_1AFB:
        DB $02,$13,$00,$30  ; DRAW_INDEXED_GLYPH {'glyph_index': 19, 'pointer': 12288}
        DB $03,$69  ; SET_2023_BYTE {'state_byte': 105, 'destination': 8227}
        DB $00  ; FRAME_YIELD {}
