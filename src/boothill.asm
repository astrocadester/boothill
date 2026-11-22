; Boot Hill (Midway 1977) Intel 8080 ROM | native RE source
; ROM-backed native paths, semantic call targets, local blocks and 16 bytecode words.
; DB below denotes packed art, text, interpreted script, lookup data or unresolved bytes.
; Bitmap comments show MSB-left rows of eight bits; row/group boundaries need not be sprite boundaries.
; This source assembles directly with the original zmac v1.3 toolchain.
; Named constants are byte-neutral (EQU).
BH_RESET                     EQU $0000 ; Machine reset
BH_SCRIPT_DISPATCH           EQU $0F85 ; Token interpreter entry
BH_FRAME_SCHEDULER           EQU $0F9F ; Opcode zero continuation
BH_HANDLER_VECTORS           EQU $1951 ; Base is 2 bytes before first word
BH_SCRIPT_PC_RAM             EQU $2006 ; Saved script pointer
BH_SCRIPT_ROOT_A             EQU $1A91 ; First interpreted program
BH_SCRIPT_ROOT_B             EQU $1AE7 ; Second interpreted program


; Original indexed-bytecode opcode constants; $00 is a scheduler yield.
BH_CMD_FRAME_YIELD            EQU $00
BH_CMD_RETURN_NATIVE          EQU $01
BH_CMD_DRAW_INDEXED_GLYPH     EQU $02
BH_CMD_SET_STATE_BYTE         EQU $03
BH_CMD_SET_EVENT_CALLBACK     EQU $04
BH_CMD_JUMP_SCRIPT            EQU $05
BH_CMD_STORE_RAM_BYTE         EQU $06
BH_CMD_CHECK_EVENT            EQU $07
BH_CMD_RESET_NATIVE_STATE     EQU $08
BH_CMD_COPY_FIVE_BYTES        EQU $09
BH_CMD_RENDER_SERVICE         EQU $0A
BH_CMD_IF_RAM_ZERO            EQU $0B
BH_CMD_RENDER_SERVICE_2       EQU $0C
BH_CMD_SCORE_SOUND_SERVICE    EQU $0D
BH_CMD_CHECK_GAME_STATUS      EQU $0E
BH_CMD_NATIVE_TRANSFER        EQU $0F
BH_CMD_ARM_NATIVE_CALLBACK    EQU $10

        ORG $0000
; ROM device romh.cpu | $0000–$07FF

; FUNCTION RESET_ENTRY @ $0000 | original ROM
RESET_ENTRY:
        NOP ; ROM $0000: 00
        NOP ; ROM $0001: 00
        XOR A ; ROM $0002: AF
        OUT ($03),A ; ROM $0003: D3 03
        JP BOOT_TEST_VIDEO_RAM ; ROM $0005: C3 17 00

; FUNCTION IRQ_ENTRY_08 @ $0008 | original ROM
IRQ_ENTRY_08:
        PUSH AF ; ROM $0008: F5
        PUSH BC ; ROM $0009: C5
        PUSH DE ; ROM $000A: D5
        PUSH HL ; ROM $000B: E5
        JP IRQ_FRAME_PHASE_A ; ROM $000C: C3 9A 0E
; IRQ 08 terminator/padding before vector $0010
IRQ_VECTOR_PADDING_000F:
        DB $00 ; $000F byte between two interrupt vectors

; FUNCTION IRQ_ENTRY_10 @ $0010 | original ROM
IRQ_ENTRY_10:
        PUSH AF ; ROM $0010: F5
        PUSH BC ; ROM $0011: C5
        PUSH DE ; ROM $0012: D5
        PUSH HL ; ROM $0013: E5
        JP IRQ_FRAME_PHASE_B ; ROM $0014: C3 B0 0E

; FUNCTION BOOT_TEST_VIDEO_RAM @ $0017
; Startup hardware and video-memory test entry
BOOT_TEST_VIDEO_RAM:
        IN A,($02) ; ROM $0017: DB 02
        AND $10 ; ROM $0019: E6 10
        JP Z, INITIALIZE_RUNTIME_AND_SCRIPT ; ROM $001B: CA 62 0F
        LD B,$01 ; ROM $001E: 06 01
        LD DE,$0000 ; ROM $0020: 11 00 00

; BACKEDGE LOOP BOOT_RAM_FORWARD_BEGIN @ $0023; branch/call target in native execution
BOOT_RAM_FORWARD_BEGIN:
        LD HL,$2000 ; ROM $0023: 21 00 20

; BACKEDGE LOOP BOOT_RAM_FORWARD_WRITE_TEST @ $0026; branch/call target in native execution
BOOT_RAM_FORWARD_WRITE_TEST:
        OUT ($04),A ; ROM $0026: D3 04
        LD (HL),B ; ROM $0028: 70
        LD A,(HL) ; ROM $0029: 7E
        XOR B ; ROM $002A: A8
        JP Z, BOOT_RAM_ADVANCE_FORWARD ; ROM $002B: CA 3D 00
        LD C,A ; ROM $002E: 4F
        LD A,L ; ROM $002F: 7D
        AND $01 ; ROM $0030: E6 01
        LD A,C ; ROM $0032: 79
        JP NZ, BOOT_RAM_ACCUMULATE_LOW_BYTE ; ROM $0033: C2 3B 00
        OR D ; ROM $0036: B2
        LD D,A ; ROM $0037: 57
        JP BOOT_RAM_ADVANCE_FORWARD ; ROM $0038: C3 3D 00

; CONTROL-FLOW BLOCK BOOT_RAM_ACCUMULATE_LOW_BYTE @ $003B; branch/call target in native execution
BOOT_RAM_ACCUMULATE_LOW_BYTE:
        OR E ; ROM $003B: B3
        LD E,A ; ROM $003C: 5F

; CONTROL-FLOW BLOCK BOOT_RAM_ADVANCE_FORWARD @ $003D; branch/call target in native execution
BOOT_RAM_ADVANCE_FORWARD:
        INC HL ; ROM $003D: 23
        LD A,H ; ROM $003E: 7C
        CP $40 ; ROM $003F: FE 40
        JP NZ, BOOT_RAM_FORWARD_WRITE_TEST ; ROM $0041: C2 26 00

; BACKEDGE LOOP BOOT_RAM_REVERSE_SWEEP @ $0044; branch/call target in native execution
BOOT_RAM_REVERSE_SWEEP:
        OUT ($04),A ; ROM $0044: D3 04
        DEC HL ; ROM $0046: 2B
        LD A,H ; ROM $0047: 7C
        CP $1F ; ROM $0048: FE 1F
        JP Z, BOOT_RAM_CLEAR_SWEEP ; ROM $004A: CA 7A 00
        LD A,(HL) ; ROM $004D: 7E
        XOR B ; ROM $004E: A8
        JP Z, BOOT_RAM_INVERT_TEST_PATTERN ; ROM $004F: CA 61 00
        LD C,A ; ROM $0052: 4F
        LD A,L ; ROM $0053: 7D
        AND $01 ; ROM $0054: E6 01
        LD A,C ; ROM $0056: 79
        JP NZ, BOOT_RAM_REVERSE_LOW_BYTE ; ROM $0057: C2 5F 00
        OR D ; ROM $005A: B2
        LD D,A ; ROM $005B: 57
        JP BOOT_RAM_INVERT_TEST_PATTERN ; ROM $005C: C3 61 00

; CONTROL-FLOW BLOCK BOOT_RAM_REVERSE_LOW_BYTE @ $005F; branch/call target in native execution
BOOT_RAM_REVERSE_LOW_BYTE:
        OR E ; ROM $005F: B3
        LD E,A ; ROM $0060: 5F

; CONTROL-FLOW BLOCK BOOT_RAM_INVERT_TEST_PATTERN @ $0061; branch/call target in native execution
BOOT_RAM_INVERT_TEST_PATTERN:
        LD A,B ; ROM $0061: 78
        CPL ; ROM $0062: 2F
        LD (HL),A ; ROM $0063: 77
        XOR (HL) ; ROM $0064: AE
        JP Z, BOOT_RAM_REVERSE_SWEEP ; ROM $0065: CA 44 00
        LD C,A ; ROM $0068: 4F
        LD A,L ; ROM $0069: 7D
        AND $01 ; ROM $006A: E6 01
        LD A,C ; ROM $006C: 79
        JP NZ, BOOT_RAM_TRACK_LOW_BYTE ; ROM $006D: C2 75 00
        OR D ; ROM $0070: B2
        LD D,A ; ROM $0071: 57
        JP BOOT_RAM_REVERSE_CONTINUE ; ROM $0072: C3 77 00

; CONTROL-FLOW BLOCK BOOT_RAM_TRACK_LOW_BYTE @ $0075; branch/call target in native execution
BOOT_RAM_TRACK_LOW_BYTE:
        OR E ; ROM $0075: B3
        LD E,A ; ROM $0076: 5F

; CONTROL-FLOW BLOCK BOOT_RAM_REVERSE_CONTINUE @ $0077; branch/call target in native execution
BOOT_RAM_REVERSE_CONTINUE:
        JP BOOT_RAM_REVERSE_SWEEP ; ROM $0077: C3 44 00

; CONTROL-FLOW BLOCK BOOT_RAM_CLEAR_SWEEP @ $007A; branch/call target in native execution
BOOT_RAM_CLEAR_SWEEP:
        OUT ($04),A ; ROM $007A: D3 04
        INC HL ; ROM $007C: 23
        LD A,H ; ROM $007D: 7C
        CP $40 ; ROM $007E: FE 40
        JP Z, BOOT_RAM_TEST_COMPLETE ; ROM $0080: CA 9D 00
        LD A,B ; ROM $0083: 78
        CPL ; ROM $0084: 2F
        XOR (HL) ; ROM $0085: AE
        JP Z, BOOT_RAM_CLEAR_CELL ; ROM $0086: CA 98 00
        LD C,A ; ROM $0089: 4F
        LD A,L ; ROM $008A: 7D
        AND $01 ; ROM $008B: E6 01
        LD A,C ; ROM $008D: 79
        JP NZ, BOOT_RAM_CLEAR_LOW_BYTE ; ROM $008E: C2 96 00
        OR D ; ROM $0091: B2
        LD D,A ; ROM $0092: 57
        JP BOOT_RAM_CLEAR_CELL ; ROM $0093: C3 98 00

; CONTROL-FLOW BLOCK BOOT_RAM_CLEAR_LOW_BYTE @ $0096; branch/call target in native execution
BOOT_RAM_CLEAR_LOW_BYTE:
        OR E ; ROM $0096: B3
        LD E,A ; ROM $0097: 5F

; CONTROL-FLOW BLOCK BOOT_RAM_CLEAR_CELL @ $0098; branch/call target in native execution
BOOT_RAM_CLEAR_CELL:
        XOR A ; ROM $0098: AF
        LD (HL),A ; ROM $0099: 77
        JP BOOT_RAM_CLEAR_SWEEP ; ROM $009A: C3 7A 00

; CONTROL-FLOW BLOCK BOOT_RAM_TEST_COMPLETE @ $009D; branch/call target in native execution
BOOT_RAM_TEST_COMPLETE:
        LD A,B ; ROM $009D: 78
        RLCA ; ROM $009E: 07
        LD B,A ; ROM $009F: 47
        JP NC, BOOT_RAM_FORWARD_BEGIN ; ROM $00A0: D2 23 00
        LD A,D ; ROM $00A3: 7A
        OR E ; ROM $00A4: B3
        JP Z, BOOT_ROM_CHECK_BEGIN ; ROM $00A5: CA CC 00
        EX DE,HL ; ROM $00A8: EB
        LD SP,HL ; ROM $00A9: F9
        LD DE,$2000 ; ROM $00AA: 11 00 20
        LD B,$00 ; ROM $00AD: 06 00

; BACKEDGE LOOP BOOT_CHECKSUM_WORD_BEGIN @ $00AF; branch/call target in native execution
BOOT_CHECKSUM_WORD_BEGIN:
        LD HL,$0000 ; ROM $00AF: 21 00 00
        ADD HL,SP ; ROM $00B2: 39
        LD C,$10 ; ROM $00B3: 0E 10

; BACKEDGE LOOP BOOT_CHECKSUM_SHIFT @ $00B5; branch/call target in native execution
BOOT_CHECKSUM_SHIFT:
        XOR A ; ROM $00B5: AF
        ADD HL,HL ; ROM $00B6: 29
        JP C, BOOT_CHECKSUM_EMIT_BIT ; ROM $00B7: DA BB 00
        CPL ; ROM $00BA: 2F

; CONTROL-FLOW BLOCK BOOT_CHECKSUM_EMIT_BIT @ $00BB; branch/call target in native execution
BOOT_CHECKSUM_EMIT_BIT:
        LD (DE),A ; ROM $00BB: 12
        INC DE ; ROM $00BC: 13
        LD A,$08 ; ROM $00BD: 3E 08
        LD (DE),A ; ROM $00BF: 12
        INC DE ; ROM $00C0: 13
        DEC C ; ROM $00C1: 0D
        JP NZ, BOOT_CHECKSUM_SHIFT ; ROM $00C2: C2 B5 00
        DEC B ; ROM $00C5: 05
        JP NZ, BOOT_CHECKSUM_WORD_BEGIN ; ROM $00C6: C2 AF 00
        JP ERROR_OUTPUT_HALT_LOOP ; ROM $00C9: C3 1A 01

; CONTROL-FLOW BLOCK BOOT_ROM_CHECK_BEGIN @ $00CC; branch/call target in native execution
BOOT_ROM_CHECK_BEGIN:
        LD SP,$2400 ; ROM $00CC: 31 00 24
        LD HL,$0000 ; ROM $00CF: 21 00 00
        LD DE,$0000 ; ROM $00D2: 11 00 00
        LD C,$04 ; ROM $00D5: 0E 04

; BACKEDGE LOOP LOOP_STARTUP_00D7 @ $00D7; branch/call target in native execution
LOOP_STARTUP_00D7:
        XOR A ; ROM $00D7: AF

; FUNCTION ACCUMULATE_ROM_CHECKSUM @ $00D8
; Sum a ROM span and compare against the checksum table
ACCUMULATE_ROM_CHECKSUM:
        ADD A,(HL) ; ROM $00D8: 86
        OUT ($04),A ; ROM $00D9: D3 04
        INC HL ; ROM $00DB: 23
        LD B,A ; ROM $00DC: 47
        LD A,C ; ROM $00DD: 79
        CP H ; ROM $00DE: BC
        LD A,B ; ROM $00DF: 78
        JP NZ, ACCUMULATE_ROM_CHECKSUM ; ROM $00E0: C2 D8 00
        PUSH HL ; ROM $00E3: E5
        LD HL,$011F ; ROM $00E4: 21 1F 01
        ADD HL,DE ; ROM $00E7: 19
        CP (HL) ; ROM $00E8: BE
        LD A,$40 ; ROM $00E9: 3E 40
        JP Z, BOOT_ROM_COMPARE_CONTINUE ; ROM $00EB: CA F7 00
        LD HL,$2000 ; ROM $00EE: 21 00 20
        INC (HL) ; ROM $00F1: 34
        LD HL,$0128 ; ROM $00F2: 21 28 01
        ADD HL,DE ; ROM $00F5: 19
        LD A,(HL) ; ROM $00F6: 7E

; CONTROL-FLOW BLOCK BOOT_ROM_COMPARE_CONTINUE @ $00F7; branch/call target in native execution
BOOT_ROM_COMPARE_CONTINUE:
        LD HL,$2029 ; ROM $00F7: 21 29 20
        ADD HL,DE ; ROM $00FA: 19
        LD (HL),A ; ROM $00FB: 77
        POP HL ; ROM $00FC: E1
        INC DE ; ROM $00FD: 13
        INC C ; ROM $00FE: 0C
        INC C ; ROM $00FF: 0C
        INC C ; ROM $0100: 0C
        INC C ; ROM $0101: 0C
        LD A,$24 ; ROM $0102: 3E 24
        CP C ; ROM $0104: B9
        JP NZ, LOOP_STARTUP_00D7 ; ROM $0105: C2 D7 00
        LD HL,$2029 ; ROM $0108: 21 29 20
        LD A,($2000) ; ROM $010B: 3A 00 20
        AND A ; ROM $010E: A7
        JP Z,RESET_ENTRY ; ROM $010F: CA 00 00
        LD DE,$3008 ; ROM $0112: 11 08 30
        LD A,$08 ; ROM $0115: 3E 08
        CALL DISPLAY_ENCODED_TEXT ; ROM $0117: CD 30 01

; FUNCTION ERROR_OUTPUT_HALT_LOOP @ $011A
; Endless output-port signal loop
ERROR_OUTPUT_HALT_LOOP:
        OUT ($04),A ; ROM $011A: D3 04
        JP ERROR_OUTPUT_HALT_LOOP ; ROM $011C: C3 1A 01
; Compared by ACCUMULATE_ROM_CHECKSUM via HL=$011F and DE offset.
BOOT_ROM_CHECKSUM_REFERENCE:
        DB $00,$CA,$40,$19,$47,$E8,$B8,$00,$BC,$48,$48,$47 ; $011F boot-time checksum/reference signature bytes
        DB $47,$46,$46,$45,$44 ; $012B boot-time checksum/reference signature bytes

; FUNCTION DISPLAY_ENCODED_TEXT @ $0130 | Interpret encoded character stream into display bytes
DISPLAY_ENCODED_TEXT:
        PUSH AF ; ROM $0130: F5

; BACKEDGE LOOP LOOP_TEXT_0131 @ $0131; branch/call target in native execution
LOOP_TEXT_0131:
        LD A,(HL) ; ROM $0131: 7E
        INC HL ; ROM $0132: 23
        AND A ; ROM $0133: A7
        JP M, LOOP_TEXT_0131 ; ROM $0134: FA 31 01
        SUB $30 ; ROM $0137: D6 30
        JP P, PATH_TEXT_014D ; ROM $0139: F2 4D 01
        LD B,A ; ROM $013C: 47

; BACKEDGE LOOP LOOP_TEXT_013D @ $013D; branch/call target in native execution
LOOP_TEXT_013D:
        INC DE ; ROM $013D: 13
        LD A,E ; ROM $013E: 7B
        AND $1F ; ROM $013F: E6 1F
        JP NZ, PATH_TEXT_0146 ; ROM $0141: C2 46 01
        INC D ; ROM $0144: 14
        INC D ; ROM $0145: 14

; CONTROL-FLOW BLOCK PATH_TEXT_0146 @ $0146; branch/call target in native execution
PATH_TEXT_0146:
        INC B ; ROM $0146: 04
        JP NZ, LOOP_TEXT_013D ; ROM $0147: C2 3D 01
        JP LOOP_TEXT_0131 ; ROM $014A: C3 31 01

; CONTROL-FLOW BLOCK PATH_TEXT_014D @ $014D; branch/call target in native execution
PATH_TEXT_014D:
        PUSH HL ; ROM $014D: E5
        PUSH DE ; ROM $014E: D5
        INC A ; ROM $014F: 3C
        CP $0B ; ROM $0150: FE 0B
        JP M, PATH_TEXT_0157 ; ROM $0152: FA 57 01
        SUB $06 ; ROM $0155: D6 06

; CONTROL-FLOW BLOCK PATH_TEXT_0157 @ $0157; branch/call target in native execution
PATH_TEXT_0157:
        LD HL,$0171 ; ROM $0157: 21 71 01
        LD BC,$000A ; ROM $015A: 01 0A 00

; BACKEDGE LOOP LOOP_TEXT_015D @ $015D; branch/call target in native execution
LOOP_TEXT_015D:
        ADD HL,BC ; ROM $015D: 09
        DEC A ; ROM $015E: 3D
        JP NZ, LOOP_TEXT_015D ; ROM $015F: C2 5D 01
        EX DE,HL ; ROM $0162: EB
        LD BC,$0020 ; ROM $0163: 01 20 00
        LD A,$0A ; ROM $0166: 3E 0A

; BACKEDGE LOOP LOOP_TEXT_0168 @ $0168; branch/call target in native execution
LOOP_TEXT_0168:
        PUSH AF ; ROM $0168: F5
        LD A,(DE) ; ROM $0169: 1A
        INC DE ; ROM $016A: 13
        LD (HL),A ; ROM $016B: 77
        ADD HL,BC ; ROM $016C: 09
        POP AF ; ROM $016D: F1
        DEC A ; ROM $016E: 3D
        JP NZ, LOOP_TEXT_0168 ; ROM $016F: C2 68 01
        POP DE ; ROM $0172: D1
        POP HL ; ROM $0173: E1
        INC DE ; ROM $0174: 13
        POP AF ; ROM $0175: F1
        DEC A ; ROM $0176: 3D
        JP NZ,$0130 ; ROM $0177: C2 30 01
        RET ; ROM $017A: C9

; === GFX_FONT_ROWS | $017B ===
GFX_FONT_ROWS:
        DB $3C,$7E,$66,$66,$66,$66,$66,$66 ; $017B packed pixels | ..####.. | .######. | .##..##. | .##..##. | .##..##. | .##..##. | .##..##. | .##..##.
        DB $7E,$3C,$18,$1C,$18,$18,$18,$18 ; $0183 packed pixels | .######. | ..####.. | ...##... | ...###.. | ...##... | ...##... | ...##... | ...##...
        DB $18,$18,$3C,$3C,$3C,$7E,$66,$60 ; $018B packed pixels | ...##... | ...##... | ..####.. | ..####.. | ..####.. | .######. | .##..##. | .##.....
        DB $7C,$3E,$06,$06,$7E,$7E,$3C,$7E ; $0193 packed pixels | .#####.. | ..#####. | .....##. | .....##. | .######. | .######. | ..####.. | .######.
        DB $66,$60,$38,$78,$60,$66,$7E,$3C ; $019B packed pixels | .##..##. | .##..... | ..###... | .####... | .##..... | .##..##. | .######. | ..####..
        DB $66,$66,$66,$66,$7E,$7E,$60,$60 ; $01A3 packed pixels | .##..##. | .##..##. | .##..##. | .##..##. | .######. | .######. | .##..... | .##.....
        DB $60,$60,$3E,$3E,$06,$06,$3E,$7E ; $01AB packed pixels | .##..... | .##..... | ..#####. | ..#####. | .....##. | .....##. | ..#####. | .######.
        DB $60,$66,$7E,$3C,$3C,$3E,$06,$06 ; $01B3 packed pixels | .##..... | .##..##. | .######. | ..####.. | ..####.. | ..#####. | .....##. | .....##.
        DB $3E,$7E,$66,$66,$7E,$3C,$7E,$7E ; $01BB packed pixels | ..#####. | .######. | .##..##. | .##..##. | .######. | ..####.. | .######. | .######.
        DB $60,$70,$30,$38,$18,$1C,$0C,$0C ; $01C3 packed pixels | .##..... | .###.... | ..##.... | ..###... | ...##... | ...###.. | ....##.. | ....##..
        DB $3C,$7E,$66,$66,$3C,$7E,$66,$66 ; $01CB packed pixels | ..####.. | .######. | .##..##. | .##..##. | ..####.. | .######. | .##..##. | .##..##.
        DB $7E,$3C,$3C,$7E,$66,$66,$7E,$7C ; $01D3 packed pixels | .######. | ..####.. | ..####.. | .######. | .##..##. | .##..##. | .######. | .#####..
        DB $60,$60,$7C,$3C,$00,$00,$00,$00 ; $01DB packed pixels | .##..... | .##..... | .#####.. | ..####.. | ........ | ........ | ........ | ........
        DB $00,$00,$00,$00,$00,$00,$18,$3C ; $01E3 packed pixels | ........ | ........ | ........ | ........ | ........ | ........ | ...##... | ..####..
        DB $7E,$66,$66,$66,$7E,$7E,$66,$66 ; $01EB packed pixels | .######. | .##..##. | .##..##. | .##..##. | .######. | .######. | .##..##. | .##..##.
        DB $3E,$7E,$66,$66,$3E,$7E,$66,$66 ; $01F3 packed pixels | ..#####. | .######. | .##..##. | .##..##. | ..#####. | .######. | .##..##. | .##..##.
        DB $7E,$3E,$3C,$7E,$66 ; $01FB packed pixels | .######. | ..#####. | ..####.. | .######. | .##..##.

; === GFX_PACKED_IMAGES | $0200 ===
GFX_PACKED_IMAGES:
        DB $06,$06,$06,$06,$66,$7E,$3C,$3E ; $0200 packed pixels | .....##. | .....##. | .....##. | .....##. | .##..##. | .######. | ..####.. | ..#####.
        DB $7E,$66,$66,$66,$66,$66,$66,$7E ; $0208 packed pixels | .######. | .##..##. | .##..##. | .##..##. | .##..##. | .##..##. | .##..##. | .######.
        DB $3E,$7E,$7E,$06,$06,$3E,$3E,$06 ; $0210 packed pixels | ..#####. | .######. | .######. | .....##. | .....##. | ..#####. | ..#####. | .....##.
        DB $06,$7E,$7E,$7E,$7E,$06,$06,$3E ; $0218 packed pixels | .....##. | .######. | .######. | .######. | .######. | .....##. | .....##. | ..#####.
        DB $3E,$06,$06,$06,$06,$3C,$7E,$66 ; $0220 packed pixels | ..#####. | .....##. | .....##. | .....##. | .....##. | ..####.. | .######. | .##..##.
        DB $06,$06,$76,$76,$66,$7E,$3C,$66 ; $0228 packed pixels | .....##. | .....##. | .###.##. | .###.##. | .##..##. | .######. | ..####.. | .##..##.
        DB $66,$66,$66,$7E,$7E,$66,$66,$66 ; $0230 packed pixels | .##..##. | .##..##. | .##..##. | .######. | .######. | .##..##. | .##..##. | .##..##.
        DB $66,$3C,$3C,$18,$18,$18,$18,$18 ; $0238 packed pixels | .##..##. | ..####.. | ..####.. | ...##... | ...##... | ...##... | ...##... | ...##...
        DB $18,$3C,$3C,$60,$60,$60,$60,$60 ; $0240 packed pixels | ...##... | ..####.. | ..####.. | .##..... | .##..... | .##..... | .##..... | .##.....
        DB $60,$60,$66,$7E,$3C,$66,$66,$76 ; $0248 packed pixels | .##..... | .##..... | .##..##. | .######. | ..####.. | .##..##. | .##..##. | .###.##.
        DB $3E,$1E,$1E,$3E,$76,$66,$66,$06 ; $0250 packed pixels | ..#####. | ...####. | ...####. | ..#####. | .###.##. | .##..##. | .##..##. | .....##.
        DB $06,$06,$06,$06,$06,$06,$06,$7E ; $0258 packed pixels | .....##. | .....##. | .....##. | .....##. | .....##. | .....##. | .....##. | .######.
        DB $7E,$C3,$C3,$E7,$E7,$FF,$FF,$DB ; $0260 packed pixels | .######. | ##....## | ##....## | ###..### | ###..### | ######## | ######## | ##.##.##
        DB $C3,$C3,$C3,$66,$66,$6E,$6E,$7E ; $0268 packed pixels | ##....## | ##....## | ##....## | .##..##. | .##..##. | .##.###. | .##.###. | .######.
        DB $7E,$76,$76,$66,$66,$3C,$7E,$66 ; $0270 packed pixels | .######. | .###.##. | .###.##. | .##..##. | .##..##. | ..####.. | .######. | .##..##.
        DB $66,$66,$66,$66,$66,$7E,$3C,$3E ; $0278 packed pixels | .##..##. | .##..##. | .##..##. | .##..##. | .##..##. | .######. | ..####.. | ..#####.
        DB $7E,$66,$66,$7E,$3E,$06,$06,$06 ; $0280 packed pixels | .######. | .##..##. | .##..##. | .######. | ..#####. | .....##. | .....##. | .....##.
        DB $06,$3C,$7E,$66,$66,$66,$66,$66 ; $0288 packed pixels | .....##. | ..####.. | .######. | .##..##. | .##..##. | .##..##. | .##..##. | .##..##.
        DB $66,$7E,$5C,$3E,$7E,$66,$66,$7E ; $0290 packed pixels | .##..##. | .######. | .#.###.. | ..#####. | .######. | .##..##. | .##..##. | .######.
        DB $3E,$76,$66,$66,$66,$3C,$7E,$66 ; $0298 packed pixels | ..#####. | .###.##. | .##..##. | .##..##. | .##..##. | ..####.. | .######. | .##..##.
        DB $06,$3E,$7C,$60,$66,$7E,$3C,$7E ; $02A0 packed pixels | .....##. | ..#####. | .#####.. | .##..... | .##..##. | .######. | ..####.. | .######.
        DB $7E,$18,$18,$18,$18,$18,$18,$18 ; $02A8 packed pixels | .######. | ...##... | ...##... | ...##... | ...##... | ...##... | ...##... | ...##...
        DB $18,$66,$66,$66,$66,$66,$66,$66 ; $02B0 packed pixels | ...##... | .##..##. | .##..##. | .##..##. | .##..##. | .##..##. | .##..##. | .##..##.
        DB $66,$7E,$3C,$66,$66,$66,$66,$66 ; $02B8 packed pixels | .##..##. | .######. | ..####.. | .##..##. | .##..##. | .##..##. | .##..##. | .##..##.
        DB $7E,$3C,$3C,$18,$18,$C3,$C3,$C3 ; $02C0 packed pixels | .######. | ..####.. | ..####.. | ...##... | ...##... | ##....## | ##....## | ##....##
        DB $DB,$FF,$FF,$E7,$E7,$C3,$C3,$66 ; $02C8 packed pixels | ##.##.## | ######## | ######## | ###..### | ###..### | ##....## | ##....## | .##..##.
        DB $66,$7E,$3C,$18,$18,$3C,$7E,$66 ; $02D0 packed pixels | .##..##. | .######. | ..####.. | ...##... | ...##... | ..####.. | .######. | .##..##.
        DB $66,$66,$66,$7E,$3C,$18,$18,$18 ; $02D8 packed pixels | .##..##. | .##..##. | .##..##. | .######. | ..####.. | ...##... | ...##... | ...##...
        DB $18,$18,$18,$7E,$7E,$60,$70,$38 ; $02E0 packed pixels | ...##... | ...##... | ...##... | .######. | .######. | .##..... | .###.... | ..###...
        DB $1C,$0E,$06,$7E,$7E,$C0,$C0,$C0 ; $02E8 packed pixels | ...###.. | ....###. | .....##. | .######. | .######. | ##...... | ##...... | ##......
        DB $C0,$C0,$C0,$00,$00,$C0,$C0,$10 ; $02F0 packed pixels | ##...... | ##...... | ##...... | ........ | ........ | ##...... | ##...... | ...#....
        DB $38,$38,$38,$38,$38,$38,$38,$38 ; $02F8 packed pixels | ..###... | ..###... | ..###... | ..###... | ..###... | ..###... | ..###... | ..###...
        DB $7C,$47,$03,$51,$03,$79,$03,$6F ; $0300 packed pixels | .#####.. | .#...### | ......## | .#.#...# | ......## | .####..# | ......## | .##.####
        DB $03,$8D,$03,$5B,$03,$83,$03,$65 ; $0308 packed pixels | ......## | #...##.# | ......## | .#.##.## | ......## | #.....## | ......## | .##..#.#
        DB $03,$97,$03,$A1,$03,$AB,$03,$29 ; $0310 packed pixels | ......## | #..#.### | ......## | #.#....# | ......## | #.#.#.## | ......## | ..#.#..#
        DB $03,$33,$03,$3D,$03,$1F,$03,$89 ; $0318 packed pixels | ......## | ..##..## | ......## | ..####.# | ......## | ...##### | ......## | #...#..#
        DB $0E,$89,$0E,$89,$0E,$89,$0E,$89 ; $0320 packed pixels | ....###. | #...#..# | ....###. | #...#..# | ....###. | #...#..# | ....###. | #...#..#
        DB $0E,$81,$0D,$81,$0D,$81,$0D,$81 ; $0328 packed pixels | ....###. | #......# | ....##.# | #......# | ....##.# | #......# | ....##.# | #......#
        DB $0D,$81,$0D,$2B,$0C,$2B,$0C,$8D ; $0330 packed pixels | ....##.# | #......# | ....##.# | ..#.#.## | ....##.. | ..#.#.## | ....##.. | #...##.#
        DB $0C,$8D,$0C,$C1,$0C,$E9,$0C,$17 ; $0338 packed pixels | ....##.. | #...##.# | ....##.. | ##.....# | ....##.. | ###.#..# | ....##.. | ...#.###
        DB $0D,$3D,$0D,$57,$0D,$71,$0D,$28 ; $0340 packed pixels | ....##.# | ..####.# | ....##.# | .#.#.### | ....##.# | .###...# | ....##.# | ..#.#...
        DB $0B,$7E,$0B,$CB,$0B,$F3,$0B,$13 ; $0348 packed pixels | ....#.## | .######. | ....#.## | ##..#.## | ....#.## | ####..## | ....#.## | ...#..##
        DB $0C,$C1,$03,$D6,$05,$B5,$07,$ED ; $0350 packed pixels | ....##.. | ##.....# | ......## | ##.#.##. | .....#.# | #.##.#.# | .....### | ###.##.#
        DB $08,$FD,$09,$02,$04,$11,$06,$D9 ; $0358 packed pixels | ....#... | ######.# | ....#..# | ......#. | .....#.. | ...#...# | .....##. | ##.##..#
        DB $07,$0D,$09,$1B,$0A,$43,$04,$4C ; $0360 packed pixels | .....### | ....##.# | ....#..# | ...##.## | ....#.#. | .#....## | .....#.. | .#..##..
        DB $06,$FD,$07,$2D,$09,$39,$0A,$84 ; $0368 packed pixels | .....##. | ######.# | .....### | ..#.##.# | ....#..# | ..###..# | ....#.#. | #....#..
        DB $04,$87,$06,$21,$08,$4D,$09,$57 ; $0370 packed pixels | .....#.. | #....### | .....##. | ..#....# | ....#... | .#..##.# | ....#..# | .#.#.###
        DB $0A,$C5,$04,$C2,$06,$45,$08,$6D ; $0378 packed pixels | ....#.#. | ##...#.# | .....#.. | ##....#. | .....##. | .#...#.# | ....#... | .##.##.#
        DB $09,$75,$0A,$06,$05,$FD,$06,$69 ; $0380 packed pixels | ....#..# | .###.#.# | ....#.#. | .....##. | .....#.# | ######.# | .....##. | .##.#..#
        DB $08,$8D,$09,$93,$0A,$47,$05,$38 ; $0388 packed pixels | ....#... | #...##.# | ....#..# | #..#..## | ....#.#. | .#...### | .....#.# | ..###...
        DB $07,$8D,$08,$AD,$09,$B1,$0A,$88 ; $0390 packed pixels | .....### | #...##.# | ....#... | #.#.##.# | ....#..# | #.##...# | ....#.#. | #...#...
        DB $05,$73,$07,$B1,$08,$CD,$09,$CF ; $0398 packed pixels | .....#.# | .###..## | .....### | #.##...# | ....#... | ##..##.# | ....#..# | ##..####
        DB $0A,$A2,$05,$89,$07,$C5,$08,$DD ; $03A0 packed pixels | ....#.#. | #.#...#. | .....#.# | #...#..# | .....### | ##...#.# | ....#... | ##.###.#
        DB $09,$D6,$0A,$BC,$05,$9F,$07,$D9 ; $03A8 packed pixels | ....#..# | ##.#.##. | ....#.#. | #.####.. | .....#.# | #..##### | .....### | ##.##..#
        DB $08,$ED,$09,$DD,$0A,$CD,$09,$DD ; $03B0 packed pixels | ....#... | ###.##.# | ....#..# | ##.###.# | ....#.#. | ##..##.# | ....#..# | ##.###.#
        DB $09,$ED,$09,$CF,$0A,$D6,$0A,$DD ; $03B8 packed pixels | ....#..# | ###.##.# | ....#..# | ##..#### | ....#.#. | ##.#.##. | ....#.#. | ##.###.#
        DB $0A,$03,$15,$00,$05,$00,$80,$0D ; $03C0 packed pixels | ....#.#. | ......## | ...#.#.# | ........ | .....#.# | ........ | #....... | ....##.#
        DB $00,$80,$0D,$00,$80,$0F,$00,$C8 ; $03C8 packed pixels | ........ | #....... | ....##.# | ........ | #....... | ....#### | ........ | ##..#...
        DB $9F,$00,$F8,$FF,$00,$C0,$17,$00 ; $03D0 packed pixels | #..##### | ........ | #####... | ######## | ........ | ##...... | ...#.### | ........
        DB $C0,$3F,$00,$C0,$7F,$00,$C0,$1F ; $03D8 packed pixels | ##...... | ..###### | ........ | ##...... | .####### | ........ | ##...... | ...#####
        DB $00,$80,$1F,$00,$00,$07,$00,$80 ; $03E0 packed pixels | ........ | #....... | ...##### | ........ | ........ | .....### | ........ | #.......
        DB $0F,$00,$F8,$3F,$00,$FC,$7F,$00 ; $03E8 packed pixels | ....#### | ........ | #####... | ..###### | ........ | ######.. | .####### | ........
        DB $CE,$FF,$01,$C6,$FF,$03,$C6,$1F ; $03F0 packed pixels | ##..###. | ######## | .......# | ##...##. | ######## | ......## | ##...##. | ...#####
        DB $17,$C6,$1F,$0E,$C6,$1F,$14,$FA ; $03F8 packed pixels | ...#.### | ##...##. | ...##### | ....###. | ##...##. | ...##### | ...#.#.. | #####.#.
        DB $3F,$20,$03,$15,$00,$05,$00,$80 ; $0400 packed pixels | ..###### | ..#..... | ......## | ...#.#.# | ........ | .....#.# | ........ | #.......
        DB $0D,$00,$80,$0D,$00,$80,$0F,$00 ; $0408 packed pixels | ....##.# | ........ | #....... | ....##.# | ........ | #....... | ....#### | ........
        DB $C8,$9F,$00,$F8,$FF,$00,$C0,$17 ; $0410 packed pixels | ##..#... | #..##### | ........ | #####... | ######## | ........ | ##...... | ...#.###
        DB $00,$C0,$3F,$00,$C0,$7F,$00,$C0 ; $0418 packed pixels | ........ | ##...... | ..###### | ........ | ##...... | .####### | ........ | ##......
        DB $1F,$00,$80,$1F,$00,$00,$07,$00 ; $0420 packed pixels | ...##### | ........ | #....... | ...##### | ........ | ........ | .....### | ........
        DB $80,$0F,$00,$F8,$3F,$00,$FC,$7F ; $0428 packed pixels | #....... | ....#### | ........ | #####... | ..###### | ........ | ######.. | .#######
        DB $00,$CE,$FF,$01,$C6,$FF,$07,$C6 ; $0430 packed pixels | ........ | ##..###. | ######## | .......# | ##...##. | ######## | .....### | ##...##.
        DB $1F,$1E,$C6,$1F,$70,$C6,$1F,$00 ; $0438 packed pixels | ...##### | ...####. | ##...##. | ...##### | .###.... | ##...##. | ...##### | ........
        DB $FA,$3F,$00,$03,$15,$00,$05,$00 ; $0440 packed pixels | #####.#. | ..###### | ........ | ......## | ...#.#.# | ........ | .....#.# | ........
        DB $80,$0D,$00,$80,$0D,$00,$80,$0F ; $0448 packed pixels | #....... | ....##.# | ........ | #....... | ....##.# | ........ | #....... | ....####
        DB $00,$C8,$9F,$00,$F8,$FF,$00,$C0 ; $0450 packed pixels | ........ | ##..#... | #..##### | ........ | #####... | ######## | ........ | ##......
        DB $17,$00,$C0,$3F,$00,$C0,$7F,$00 ; $0458 packed pixels | ...#.### | ........ | ##...... | ..###### | ........ | ##...... | .####### | ........
        DB $C0,$1F,$00,$80,$1F,$00,$00,$07 ; $0460 packed pixels | ##...... | ...##### | ........ | #....... | ...##### | ........ | ........ | .....###
        DB $00,$80,$0F,$00,$F8,$3F,$00,$FC ; $0468 packed pixels | ........ | #....... | ....#### | ........ | #####... | ..###### | ........ | ######..
        DB $FF,$01,$CE,$FF,$0F,$C6,$1F,$7F ; $0470 packed pixels | ######## | .......# | ##..###. | ######## | ....#### | ##...##. | ...##### | .#######
        DB $C6,$1F,$00,$C6,$1F,$00,$C6,$1F ; $0478 packed pixels | ##...##. | ...##### | ........ | ##...##. | ...##### | ........ | ##...##. | ...#####
        DB $00,$FA,$3F,$00,$03,$15,$00,$05 ; $0480 packed pixels | ........ | #####.#. | ..###### | ........ | ......## | ...#.#.# | ........ | .....#.#
        DB $00,$80,$0D,$00,$80,$0D,$00,$80 ; $0488 packed pixels | ........ | #....... | ....##.# | ........ | #....... | ....##.# | ........ | #.......
        DB $0F,$00,$C8,$9F,$00,$F8,$FF,$00 ; $0490 packed pixels | ....#### | ........ | ##..#... | #..##### | ........ | #####... | ######## | ........
        DB $C0,$17,$00,$C0,$3F,$00,$C0,$7F ; $0498 packed pixels | ##...... | ...#.### | ........ | ##...... | ..###### | ........ | ##...... | .#######
        DB $00,$C0,$1F,$00,$80,$1F,$00,$00 ; $04A0 packed pixels | ........ | ##...... | ...##### | ........ | #....... | ...##### | ........ | ........
        DB $07,$08,$80,$0F,$F0,$F8,$FF,$1F ; $04A8 packed pixels | .....### | ....#... | #....... | ....#### | ####.... | #####... | ######## | ...#####
        DB $FC,$FF,$0F,$CE,$FF,$00,$C6,$1F ; $04B0 packed pixels | ######.. | ######## | ....#### | ##..###. | ######## | ........ | ##...##. | ...#####
        DB $00,$C6,$1F,$00,$C6,$1F,$00,$C6 ; $04B8 packed pixels | ........ | ##...##. | ...##### | ........ | ##...##. | ...##### | ........ | ##...##.
        DB $1F,$00,$FA,$3F,$00,$03,$15,$00 ; $04C0 packed pixels | ...##### | ........ | #####.#. | ..###### | ........ | ......## | ...#.#.# | ........
        DB $05,$00,$80,$0D,$00,$80,$0D,$00 ; $04C8 packed pixels | .....#.# | ........ | #....... | ....##.# | ........ | #....... | ....##.# | ........
        DB $80,$0F,$00,$C8,$9F,$00,$F8,$FF ; $04D0 packed pixels | #....... | ....#### | ........ | ##..#... | #..##### | ........ | #####... | ########
        DB $00,$C0,$17,$00,$C0,$3F,$00,$C0 ; $04D8 packed pixels | ........ | ##...... | ...#.### | ........ | ##...... | ..###### | ........ | ##......
        DB $7F,$00,$C0,$1F,$00,$80,$1F,$C0 ; $04E0 packed pixels | .####### | ........ | ##...... | ...##### | ........ | #....... | ...##### | ##......
        DB $00,$07,$38,$80,$0F,$0C,$F8,$FF ; $04E8 packed pixels | ........ | .....### | ..###... | #....... | ....#### | ....##.. | #####... | ########
        DB $0F,$FC,$FF,$03,$CE,$FF,$00,$C6 ; $04F0 packed pixels | ....#### | ######.. | ######## | ......## | ##..###. | ######## | ........ | ##...##.
        DB $1F,$00,$C6,$1F,$00,$C6,$1F,$00 ; $04F8 packed pixels | ...##### | ........ | ##...##. | ...##### | ........ | ##...##. | ...##### | ........
        DB $C6,$1F,$00,$FA,$3F,$00,$03,$15 ; $0500 packed pixels | ##...##. | ...##### | ........ | #####.#. | ..###### | ........ | ......## | ...#.#.#
        DB $00,$05,$00,$80,$0D,$00,$80,$0D ; $0508 packed pixels | ........ | .....#.# | ........ | #....... | ....##.# | ........ | #....... | ....##.#
        DB $00,$80,$0F,$00,$C8,$9F,$00,$F8 ; $0510 packed pixels | ........ | #....... | ....#### | ........ | ##..#... | #..##### | ........ | #####...
        DB $FF,$00,$C0,$17,$00,$C0,$3F,$00 ; $0518 packed pixels | ######## | ........ | ##...... | ...#.### | ........ | ##...... | ..###### | ........
        DB $C0,$7F,$00,$C0,$1F,$C0,$80,$1F ; $0520 packed pixels | ##...... | .####### | ........ | ##...... | ...##### | ##...... | #....... | ...#####
        DB $70,$00,$07,$3C,$80,$0F,$0F,$F8 ; $0528 packed pixels | .###.... | ........ | .....### | ..####.. | #....... | ....#### | ....#### | #####...
        DB $FF,$03,$FC,$FF,$01,$CE,$FF,$00 ; $0530 packed pixels | ######## | ......## | ######.. | ######## | .......# | ##..###. | ######## | ........
        DB $C6,$1F,$00,$C6,$1F,$00,$C6,$1F ; $0538 packed pixels | ##...##. | ...##### | ........ | ##...##. | ...##### | ........ | ##...##. | ...#####
        DB $00,$C6,$1F,$00,$FA,$3F,$00,$03 ; $0540 packed pixels | ........ | ##...##. | ...##### | ........ | #####.#. | ..###### | ........ | ......##
        DB $15,$00,$05,$00,$80,$0D,$00,$80 ; $0548 packed pixels | ...#.#.# | ........ | .....#.# | ........ | #....... | ....##.# | ........ | #.......
        DB $0D,$00,$80,$0F,$00,$C8,$9F,$00 ; $0550 packed pixels | ....##.# | ........ | #....... | ....#### | ........ | ##..#... | #..##### | ........
        DB $F8,$FF,$00,$C0,$17,$80,$C0,$3F ; $0558 packed pixels | #####... | ######## | ........ | ##...... | ...#.### | #....... | ##...... | ..######
        DB $50,$C0,$7F,$60,$C0,$1F,$30,$80 ; $0560 packed pixels | .#.#.... | ##...... | .####### | .##..... | ##...... | ...##### | ..##.... | #.......
        DB $1F,$38,$00,$07,$1C,$80,$0F,$0E ; $0568 packed pixels | ...##### | ..###... | ........ | .....### | ...###.. | #....... | ....#### | ....###.
        DB $F8,$FF,$07,$FC,$FF,$03,$CE,$FF ; $0570 packed pixels | #####... | ######## | .....### | ######.. | ######## | ......## | ##..###. | ########
        DB $01,$C6,$1F,$00,$C6,$1F,$00,$C6 ; $0578 packed pixels | .......# | ##...##. | ...##### | ........ | ##...##. | ...##### | ........ | ##...##.
        DB $1F,$00,$C6,$1F,$00,$FA,$3F,$00 ; $0580 packed pixels | ...##### | ........ | ##...##. | ...##### | ........ | #####.#. | ..###### | ........
        DB $02,$0C,$F0,$3F,$F0,$3F,$E0,$3D ; $0588 packed pixels | ......#. | ....##.. | ####.... | ..###### | ####.... | ..###### | ###..... | ..####.#
        DB $C0,$79,$C0,$71,$C0,$E1,$C0,$E1 ; $0590 packed pixels | ##...... | .####..# | ##...... | .###...# | ##...... | ###....# | ##...... | ###....#
        DB $E0,$60,$70,$70,$34,$34,$38,$38 ; $0598 packed pixels | ###..... | .##..... | .###.... | .###.... | ..##.#.. | ..##.#.. | ..###... | ..###...
        DB $F0,$F0,$02,$0C,$F0,$3F,$E0,$3F ; $05A0 packed pixels | ####.... | ####.... | ......#. | ....##.. | ####.... | ..###### | ###..... | ..######
        DB $C0,$1F,$C0,$1F,$C0,$1F,$00,$1F ; $05A8 packed pixels | ##...... | ...##### | ##...... | ...##### | ##...... | ...##### | ........ | ...#####
        DB $00,$1E,$00,$1C,$00,$0C,$00,$0D ; $05B0 packed pixels | ........ | ...####. | ........ | ...###.. | ........ | ....##.. | ........ | ....##.#
        DB $00,$0E,$00,$3C,$02,$0C,$F0,$3F ; $05B8 packed pixels | ........ | ....###. | ........ | ..####.. | ......#. | ....##.. | ####.... | ..######
        DB $F0,$3F,$E0,$1F,$C0,$0F,$80,$1F ; $05C0 packed pixels | ####.... | ..###### | ###..... | ...##### | ##...... | ....#### | #....... | ...#####
        DB $00,$3E,$C0,$7D,$E0,$78,$70,$30 ; $05C8 packed pixels | ........ | ..#####. | ##...... | .#####.# | ###..... | .####... | .###.... | ..##....
        DB $34,$34,$38,$38,$F0,$F0,$03,$13 ; $05D0 packed pixels | ..##.#.. | ..##.#.. | ..###... | ..###... | ####.... | ####.... | ......## | ...#..##
        DB $40,$01,$00,$60,$03,$00,$E0,$03 ; $05D8 packed pixels | .#...... | .......# | ........ | .##..... | ......## | ........ | ###..... | ......##
        DB $00,$F4,$17,$00,$FC,$1F,$00,$E0 ; $05E0 packed pixels | ........ | ####.#.. | ...#.### | ........ | ######.. | ...##### | ........ | ###.....
        DB $02,$00,$E0,$0F,$00,$E0,$03,$00 ; $05E8 packed pixels | ......#. | ........ | ###..... | ....#### | ........ | ###..... | ......## | ........
        DB $E0,$03,$00,$C0,$01,$00,$E0,$03 ; $05F0 packed pixels | ###..... | ......## | ........ | ##...... | .......# | ........ | ###..... | ......##
        DB $00,$FC,$0F,$00,$FE,$3F,$00,$F3 ; $05F8 packed pixels | ........ | ######.. | ....#### | ........ | #######. | ..###### | ........ | ####..##
        DB $7F,$00,$F3,$E3,$02,$F3,$C3,$01 ; $0600 packed pixels | .####### | ........ | ####..## | ###...## | ......#. | ####..## | ##....## | .......#
        DB $F1,$83,$02,$FE,$03,$04,$FC,$07 ; $0608 packed pixels | ####...# | #.....## | ......#. | #######. | ......## | .....#.. | ######.. | .....###
        DB $00,$03,$13,$40,$01,$00,$60,$03 ; $0610 packed pixels | ........ | ......## | ...#..## | .#...... | .......# | ........ | .##..... | ......##
        DB $00,$E0,$03,$00,$F4,$17,$00,$FC ; $0618 packed pixels | ........ | ###..... | ......## | ........ | ####.#.. | ...#.### | ........ | ######..
        DB $1F,$00,$E0,$02,$00,$E0,$0F,$00 ; $0620 packed pixels | ...##### | ........ | ###..... | ......#. | ........ | ###..... | ....#### | ........
        DB $E0,$03,$00,$E0,$03,$00,$C0,$01 ; $0628 packed pixels | ###..... | ......## | ........ | ###..... | ......## | ........ | ##...... | .......#
        DB $00,$E0,$03,$00,$FC,$0F,$00,$FE ; $0630 packed pixels | ........ | ###..... | ......## | ........ | ######.. | ....#### | ........ | #######.
        DB $1F,$00,$F3,$7F,$00,$F3,$E3,$01 ; $0638 packed pixels | ...##### | ........ | ####..## | .####### | ........ | ####..## | ###...## | .......#
        DB $F3,$03,$07,$F1,$03,$00,$FE,$03 ; $0640 packed pixels | ####..## | ......## | .....### | ####...# | ......## | ........ | #######. | ......##
        DB $00,$FC,$07,$00,$03,$13,$40,$01 ; $0648 packed pixels | ........ | ######.. | .....### | ........ | ......## | ...#..## | .#...... | .......#
        DB $00,$60,$03,$00,$E0,$03,$00,$F4 ; $0650 packed pixels | ........ | .##..... | ......## | ........ | ###..... | ......## | ........ | ####.#..
        DB $17,$00,$FC,$1F,$00,$E0,$02,$00 ; $0658 packed pixels | ...#.### | ........ | ######.. | ...##### | ........ | ###..... | ......#. | ........
        DB $E0,$0F,$00,$E0,$03,$00,$E0,$03 ; $0660 packed pixels | ###..... | ....#### | ........ | ###..... | ......## | ........ | ###..... | ......##
        DB $00,$C0,$01,$00,$E0,$03,$00,$FC ; $0668 packed pixels | ........ | ##...... | .......# | ........ | ###..... | ......## | ........ | ######..
        DB $1F,$00,$FE,$FF,$00,$F3,$FF,$07 ; $0670 packed pixels | ...##### | ........ | #######. | ######## | ........ | ####..## | ######## | .....###
        DB $F3,$03,$00,$F3,$03,$00,$F1,$03 ; $0678 packed pixels | ####..## | ......## | ........ | ####..## | ......## | ........ | ####...# | ......##
        DB $00,$FE,$03,$00,$FC,$07,$00,$03 ; $0680 packed pixels | ........ | #######. | ......## | ........ | ######.. | .....### | ........ | ......##
        DB $13,$40,$01,$00,$60,$03,$00,$E0 ; $0688 packed pixels | ...#..## | .#...... | .......# | ........ | .##..... | ......## | ........ | ###.....
        DB $03,$00,$F4,$17,$00,$FC,$1F,$00 ; $0690 packed pixels | ......## | ........ | ####.#.. | ...#.### | ........ | ######.. | ...##### | ........
        DB $E0,$02,$00,$E0,$0F,$00,$E0,$03 ; $0698 packed pixels | ###..... | ......#. | ........ | ###..... | ....#### | ........ | ###..... | ......##
        DB $00,$E0,$03,$00,$C0,$01,$01,$E0 ; $06A0 packed pixels | ........ | ###..... | ......## | ........ | ##...... | .......# | .......# | ###.....
        DB $03,$1E,$FC,$FF,$03,$FE,$FF,$03 ; $06A8 packed pixels | ......## | ...####. | ######.. | ######## | ......## | #######. | ######## | ......##
        DB $F3,$0F,$00,$F3,$03,$00,$F3,$03 ; $06B0 packed pixels | ####..## | ....#### | ........ | ####..## | ......## | ........ | ####..## | ......##
        DB $00,$F1,$03,$00,$FE,$03,$00,$FC ; $06B8 packed pixels | ........ | ####...# | ......## | ........ | #######. | ......## | ........ | ######..
        DB $07,$00,$03,$13,$40,$01,$00,$60 ; $06C0 packed pixels | .....### | ........ | ......## | ...#..## | .#...... | .......# | ........ | .##.....
        DB $03,$00,$E0,$03,$00,$F4,$17,$00 ; $06C8 packed pixels | ......## | ........ | ###..... | ......## | ........ | ####.#.. | ...#.### | ........
        DB $FC,$1F,$00,$E0,$02,$00,$E0,$0F ; $06D0 packed pixels | ######.. | ...##### | ........ | ###..... | ......#. | ........ | ###..... | ....####
        DB $00,$E0,$03,$00,$E0,$03,$0C,$C0 ; $06D8 packed pixels | ........ | ###..... | ......## | ........ | ###..... | ......## | ....##.. | ##......
        DB $81,$03,$E0,$C3,$00,$FC,$FF,$00 ; $06E0 packed pixels | #......# | ......## | ###..... | ##....## | ........ | ######.. | ######## | ........
        DB $FE,$3F,$00,$F3,$0F,$00,$F3,$03 ; $06E8 packed pixels | #######. | ..###### | ........ | ####..## | ....#### | ........ | ####..## | ......##
        DB $00,$F3,$03,$00,$F1,$03,$00,$FE ; $06F0 packed pixels | ........ | ####..## | ......## | ........ | ####...# | ......## | ........ | #######.
        DB $03,$00,$FC,$07,$00,$03,$13,$40 ; $06F8 packed pixels | ......## | ........ | ######.. | .....### | ........ | ......## | ...#..## | .#......
        DB $01,$00,$60,$03,$00,$E0,$03,$00 ; $0700 packed pixels | .......# | ........ | .##..... | ......## | ........ | ###..... | ......## | ........
        DB $F4,$17,$00,$FC,$1F,$00,$E0,$02 ; $0708 packed pixels | ####.#.. | ...#.### | ........ | ######.. | ...##### | ........ | ###..... | ......#.
        DB $00,$E0,$0F,$00,$E0,$03,$00,$E0 ; $0710 packed pixels | ........ | ###..... | ....#### | ........ | ###..... | ......## | ........ | ###.....
        DB $03,$06,$C0,$C1,$03,$E0,$F3,$00 ; $0718 packed pixels | ......## | .....##. | ##...... | ##.....# | ......## | ###..... | ####..## | ........
        DB $FC,$3F,$00,$FE,$1F,$00,$F3,$0F ; $0720 packed pixels | ######.. | ..###### | ........ | #######. | ...##### | ........ | ####..## | ....####
        DB $00,$F3,$03,$00,$F3,$03,$00,$F1 ; $0728 packed pixels | ........ | ####..## | ......## | ........ | ####..## | ......## | ........ | ####...#
        DB $03,$00,$FE,$03,$00,$FC,$07,$00 ; $0730 packed pixels | ......## | ........ | #######. | ......## | ........ | ######.. | .....### | ........
        DB $03,$13,$40,$01,$00,$60,$03,$00 ; $0738 packed pixels | ......## | ...#..## | .#...... | .......# | ........ | .##..... | ......## | ........
        DB $E0,$03,$00,$F4,$17,$00,$FC,$1F ; $0740 packed pixels | ###..... | ......## | ........ | ####.#.. | ...#.### | ........ | ######.. | ...#####
        DB $00,$E0,$02,$04,$E0,$8F,$06,$E0 ; $0748 packed pixels | ........ | ###..... | ......#. | .....#.. | ###..... | #...#### | .....##. | ###.....
        DB $03,$03,$E0,$83,$03,$C0,$C1,$01 ; $0750 packed pixels | ......## | ......## | ###..... | #.....## | ......## | ##...... | ##.....# | .......#
        DB $E0,$E3,$00,$FC,$7F,$00,$FE,$3F ; $0758 packed pixels | ###..... | ###...## | ........ | ######.. | .####### | ........ | #######. | ..######
        DB $00,$F3,$1F,$00,$F3,$03,$00,$F3 ; $0760 packed pixels | ........ | ####..## | ...##### | ........ | ####..## | ......## | ........ | ####..##
        DB $03,$00,$F1,$03,$00,$FE,$03,$00 ; $0768 packed pixels | ......## | ........ | ####...# | ......## | ........ | #######. | ......## | ........
        DB $FC,$07,$00,$02,$0A,$F8,$07,$70 ; $0770 packed pixels | ######.. | .....### | ........ | ......#. | ....#.#. | #####... | .....### | .###....
        DB $0F,$70,$0E,$70,$1C,$30,$1C,$38 ; $0778 packed pixels | ....#### | .###.... | ....###. | .###.... | ...###.. | ..##.... | ...###.. | ..###...
        DB $0C,$1C,$0E,$0C,$06,$0E,$07,$3C ; $0780 packed pixels | ....##.. | ...###.. | ....###. | ....##.. | .....##. | ....###. | .....### | ..####..
        DB $1E,$02,$0A,$FC,$03,$F8,$03,$F0 ; $0788 packed pixels | ...####. | ......#. | ....#.#. | ######.. | ......## | #####... | ......## | ####....
        DB $03,$F0,$03,$C0,$03,$C0,$03,$80 ; $0790 packed pixels | ......## | ####.... | ......## | ##...... | ......## | ##...... | ......## | #.......
        DB $03,$80,$01,$C0,$01,$80,$07,$02 ; $0798 packed pixels | ......## | #....... | .......# | ##...... | .......# | #....... | .....### | ......#.
        DB $0A,$FC,$03,$F8,$01,$F0,$00,$E0 ; $07A0 packed pixels | ....#.#. | ######.. | ......## | #####... | .......# | ####.... | ........ | ###.....
        DB $01,$C8,$03,$9C,$07,$0E,$07,$06 ; $07A8 packed pixels | .......# | ##..#... | ......## | #..###.. | .....### | ....###. | .....### | .....##.
        DB $03,$87,$03,$1E,$0F,$02,$11,$50 ; $07B0 packed pixels | ......## | #....### | ......## | ...####. | ....#### | ......#. | ...#...# | .#.#....
        DB $00,$D8,$00,$F8,$00,$FE,$03,$B8 ; $07B8 packed pixels | ........ | ##.##... | ........ | #####... | ........ | #######. | ......## | #.###...
        DB $00,$F8,$01,$F8,$00,$60,$00,$F0 ; $07C0 packed pixels | ........ | #####... | .......# | #####... | ........ | .##..... | ........ | ####....
        DB $00,$FC,$03,$FE,$07,$FF,$06,$F9 ; $07C8 packed pixels | ........ | ######.. | ......## | #######. | .....### | ######## | .....##. | #####..#
        DB $0C,$F9,$18,$F9,$20,$FE,$01,$FE ; $07D0 packed pixels | ....##.. | #####..# | ...##... | #####..# | ..#..... | #######. | .......# | #######.
        DB $01,$02,$11,$50,$00,$D8,$00,$F8 ; $07D8 packed pixels | .......# | ......#. | ...#...# | .#.#.... | ........ | ##.##... | ........ | #####...
        DB $00,$FE,$03,$B8,$00,$F8,$01,$F8 ; $07E0 packed pixels | ........ | #######. | ......## | #.###... | ........ | #####... | .......# | #####...
        DB $00,$60,$00,$F0,$00,$FC,$03,$FE ; $07E8 packed pixels | ........ | .##..... | ........ | ####.... | ........ | ######.. | ......## | #######.
        DB $0F,$FF,$3C,$F9,$60,$F9,$00,$F9 ; $07F0 packed pixels | ....#### | ######## | ..####.. | #####..# | .##..... | #####..# | ........ | #####..#
        DB $00,$FE,$01,$FE,$01,$02,$11,$50 ; $07F8 packed pixels | ........ | #######. | .......# | #######. | .......# | ......#. | ...#...# | .#.#....

        ORG $0800
; ROM device romg.cpu | $0800–$0FFF

; === GFX_ANIMATION_FRAMES | $0800 ===
GFX_ANIMATION_FRAMES:
        DB $00,$D8,$00,$F8,$00,$FE,$03,$B8 ; $0800 packed pixels | ........ | ##.##... | ........ | #####... | ........ | #######. | ......## | #.###...
        DB $00,$F8,$01,$F8,$00,$60,$00,$F0 ; $0808 packed pixels | ........ | #####... | .......# | #####... | ........ | .##..... | ........ | ####....
        DB $00,$FC,$07,$FE,$7F,$FF,$00,$F9 ; $0810 packed pixels | ........ | ######.. | .....### | #######. | .####### | ######## | ........ | #####..#
        DB $00,$F9,$00,$F9,$00,$FE,$01,$FE ; $0818 packed pixels | ........ | #####..# | ........ | #####..# | ........ | #######. | .......# | #######.
        DB $01,$02,$11,$50,$00,$D8,$00,$F8 ; $0820 packed pixels | .......# | ......#. | ...#...# | .#.#.... | ........ | ##.##... | ........ | #####...
        DB $00,$FE,$03,$B8,$00,$F8,$01,$F8 ; $0828 packed pixels | ........ | #######. | ......## | #.###... | ........ | #####... | .......# | #####...
        DB $00,$60,$00,$F0,$E0,$FC,$3F,$FE ; $0830 packed pixels | ........ | .##..... | ........ | ####.... | ###..... | ######.. | ..###### | #######.
        DB $03,$FF,$00,$F9,$00,$F9,$00,$F9 ; $0838 packed pixels | ......## | ######## | ........ | #####..# | ........ | #####..# | ........ | #####..#
        DB $00,$FE,$01,$FE,$01,$02,$11,$50 ; $0840 packed pixels | ........ | #######. | .......# | #######. | .......# | ......#. | ...#...# | .#.#....
        DB $00,$D8,$00,$F8,$00,$FE,$03,$B8 ; $0848 packed pixels | ........ | ##.##... | ........ | #####... | ........ | #######. | ......## | #.###...
        DB $00,$F8,$01,$F8,$00,$60,$00,$F0 ; $0850 packed pixels | ........ | #####... | .......# | #####... | ........ | .##..... | ........ | ####....
        DB $70,$FC,$1F,$FE,$07,$FF,$00,$F9 ; $0858 packed pixels | .###.... | ######.. | ...##### | #######. | .....### | ######## | ........ | #####..#
        DB $00,$F9,$00,$F9,$00,$FE,$01,$FE ; $0860 packed pixels | ........ | #####..# | ........ | #####..# | ........ | #######. | .......# | #######.
        DB $01,$02,$11,$50,$00,$D8,$00,$F8 ; $0868 packed pixels | .......# | ......#. | ...#...# | .#.#.... | ........ | ##.##... | ........ | #####...
        DB $00,$FE,$03,$B8,$00,$F8,$01,$F8 ; $0870 packed pixels | ........ | #######. | ......## | #.###... | ........ | #####... | .......# | #####...
        DB $00,$60,$E0,$F0,$1C,$FC,$07,$FE ; $0878 packed pixels | ........ | .##..... | ###..... | ####.... | ...###.. | ######.. | .....### | #######.
        DB $03,$FF,$00,$F9,$00,$F9,$00,$F9 ; $0880 packed pixels | ......## | ######## | ........ | #####..# | ........ | #####..# | ........ | #####..#
        DB $00,$FE,$01,$FE,$01,$02,$11,$50 ; $0888 packed pixels | ........ | #######. | .......# | #######. | .......# | ......#. | ...#...# | .#.#....
        DB $00,$D8,$00,$F8,$00,$FE,$03,$B8 ; $0890 packed pixels | ........ | ##.##... | ........ | #####... | ........ | #######. | ......## | #.###...
        DB $40,$F8,$61,$F8,$30,$60,$18,$F0 ; $0898 packed pixels | .#...... | #####... | .##....# | #####... | ..##.... | .##..... | ...##... | ####....
        DB $0C,$FC,$07,$FE,$03,$FF,$00,$F9 ; $08A0 packed pixels | ....##.. | ######.. | .....### | #######. | ......## | ######## | ........ | #####..#
        DB $00,$F9,$00,$F9,$00,$FE,$01,$FE ; $08A8 packed pixels | ........ | #####..# | ........ | #####..# | ........ | #######. | .......# | #######.
        DB $01,$02,$09,$FC,$01,$F8,$03,$98 ; $08B0 packed pixels | .......# | ......#. | ....#..# | ######.. | .......# | #####... | ......## | #..##...
        DB $03,$18,$07,$1C,$07,$8E,$03,$86 ; $08B8 packed pixels | ......## | ...##... | .....### | ...###.. | .....### | #...###. | ......## | #....##.
        DB $01,$C7,$01,$9E,$07,$02,$09,$FC ; $08C0 packed pixels | .......# | ##...### | .......# | #..####. | .....### | ......#. | ....#..# | ######..
        DB $01,$F8,$01,$F8,$01,$F0,$01,$E0 ; $08C8 packed pixels | .......# | #####... | .......# | #####... | .......# | ####.... | .......# | ###.....
        DB $01,$E0,$00,$C0,$00,$E0,$00,$C0 ; $08D0 packed pixels | .......# | ###..... | ........ | ##...... | ........ | ###..... | ........ | ##......
        DB $03,$02,$09,$FC,$00,$F8,$01,$F0 ; $08D8 packed pixels | ......## | ......#. | ....#..# | ######.. | ........ | #####... | .......# | ####....
        DB $03,$C8,$07,$9C,$07,$0E,$03,$06 ; $08E0 packed pixels | ......## | ##..#... | .....### | #..###.. | .....### | ....###. | ......## | .....##.
        DB $03,$87,$03,$3E,$0F,$02,$0F,$28 ; $08E8 packed pixels | ......## | #....### | ......## | ..#####. | ....#### | ......#. | ....#### | ..#.#...
        DB $00,$68,$00,$78,$00,$FE,$01,$58 ; $08F0 packed pixels | ........ | .##.#... | ........ | .####... | ........ | #######. | .......# | .#.##...
        DB $00,$F8,$00,$78,$00,$30,$00,$FC ; $08F8 packed pixels | ........ | #####... | ........ | .####... | ........ | ..##.... | ........ | ######..
        DB $00,$FE,$01,$7F,$03,$79,$04,$79 ; $0900 packed pixels | ........ | #######. | .......# | .####### | ......## | .####..# | .....#.. | .####..#
        DB $08,$79,$10,$7E,$00,$02,$0F,$28 ; $0908 packed pixels | ....#... | .####..# | ...#.... | .######. | ........ | ......#. | ....#### | ..#.#...
        DB $00,$68,$00,$78,$00,$FE,$01,$58 ; $0910 packed pixels | ........ | .##.#... | ........ | .####... | ........ | #######. | .......# | .#.##...
        DB $00,$F8,$00,$78,$00,$30,$00,$FC ; $0918 packed pixels | ........ | #####... | ........ | .####... | ........ | ..##.... | ........ | ######..
        DB $00,$FE,$03,$7F,$0F,$79,$38,$79 ; $0920 packed pixels | ........ | #######. | ......## | .####### | ....#### | .####..# | ..###... | .####..#
        DB $00,$79,$00,$7E,$00,$02,$0F,$28 ; $0928 packed pixels | ........ | .####..# | ........ | .######. | ........ | ......#. | ....#### | ..#.#...
        DB $00,$68,$00,$78,$00,$FE,$01,$58 ; $0930 packed pixels | ........ | .##.#... | ........ | .####... | ........ | #######. | .......# | .#.##...
        DB $00,$F8,$00,$78,$00,$30,$00,$FC ; $0938 packed pixels | ........ | #####... | ........ | .####... | ........ | ..##.... | ........ | ######..
        DB $07,$FE,$3F,$7F,$00,$79,$00,$79 ; $0940 packed pixels | .....### | #######. | ..###### | .####### | ........ | .####..# | ........ | .####..#
        DB $00,$79,$00,$7E,$00,$02,$0F,$28 ; $0948 packed pixels | ........ | .####..# | ........ | .######. | ........ | ......#. | ....#### | ..#.#...
        DB $00,$68,$00,$78,$00,$FE,$01,$58 ; $0950 packed pixels | ........ | .##.#... | ........ | .####... | ........ | #######. | .......# | .#.##...
        DB $00,$F8,$00,$78,$00,$30,$78,$FC ; $0958 packed pixels | ........ | #####... | ........ | .####... | ........ | ..##.... | .####... | ######..
        DB $0F,$FE,$00,$7F,$00,$79,$00,$79 ; $0960 packed pixels | ....#### | #######. | ........ | .####### | ........ | .####..# | ........ | .####..#
        DB $00,$79,$00,$7E,$00,$02,$0F,$28 ; $0968 packed pixels | ........ | .####..# | ........ | .######. | ........ | ......#. | ....#### | ..#.#...
        DB $00,$68,$00,$78,$00,$FE,$01,$58 ; $0970 packed pixels | ........ | .##.#... | ........ | .####... | ........ | #######. | .......# | .#.##...
        DB $00,$F8,$00,$78,$18,$30,$0E,$FC ; $0978 packed pixels | ........ | #####... | ........ | .####... | ...##... | ..##.... | ....###. | ######..
        DB $07,$FE,$01,$7F,$00,$79,$00,$79 ; $0980 packed pixels | .....### | #######. | .......# | .####### | ........ | .####..# | ........ | .####..#
        DB $00,$79,$00,$7E,$00,$02,$0F,$28 ; $0988 packed pixels | ........ | .####..# | ........ | .######. | ........ | ......#. | ....#### | ..#.#...
        DB $00,$68,$00,$78,$00,$FE,$01,$58 ; $0990 packed pixels | ........ | .##.#... | ........ | .####... | ........ | #######. | .......# | .#.##...
        DB $00,$F8,$00,$78,$18,$30,$0E,$FC ; $0998 packed pixels | ........ | #####... | ........ | .####... | ...##... | ..##.... | ....###. | ######..
        DB $07,$FE,$01,$7F,$00,$79,$00,$79 ; $09A0 packed pixels | .....### | #######. | .......# | .####### | ........ | .####..# | ........ | .####..#
        DB $00,$79,$00,$7E,$00,$02,$0F,$28 ; $09A8 packed pixels | ........ | .####..# | ........ | .######. | ........ | ......#. | ....#### | ..#.#...
        DB $00,$68,$00,$78,$00,$FE,$11,$58 ; $09B0 packed pixels | ........ | .##.#... | ........ | .####... | ........ | #######. | ...#...# | .#.##...
        DB $08,$F8,$04,$78,$02,$30,$03,$FC ; $09B8 packed pixels | ....#... | #####... | .....#.. | .####... | ......#. | ..##.... | ......## | ######..
        DB $01,$FE,$01,$7F,$00,$79,$00,$79 ; $09C0 packed pixels | .......# | #######. | .......# | .####### | ........ | .####..# | ........ | .####..#
        DB $00,$79,$00,$7E,$00,$02,$07,$7E ; $09C8 packed pixels | ........ | .####..# | ........ | .######. | ........ | ......#. | .....### | .######.
        DB $00,$EC,$00,$CC,$01,$8C,$01,$C6 ; $09D0 packed pixels | ........ | ###.##.. | ........ | ##..##.. | .......# | #...##.. | .......# | ##...##.
        DB $00,$63,$00,$CE,$01,$02,$07,$7C ; $09D8 packed pixels | ........ | .##...## | ........ | ##..###. | .......# | ......#. | .....### | .#####..
        DB $00,$78,$00,$78,$00,$70,$00,$30 ; $09E0 packed pixels | ........ | .####... | ........ | .####... | ........ | .###.... | ........ | ..##....
        DB $00,$20,$00,$E0,$00,$02,$07,$7E ; $09E8 packed pixels | ........ | ..#..... | ........ | ###..... | ........ | ......#. | .....### | .######.
        DB $00,$F8,$00,$E0,$01,$CC,$01,$86 ; $09F0 packed pixels | ........ | #####... | ........ | ###..... | .......# | ##..##.. | .......# | #....##.
        DB $00,$C3,$00,$8E,$03,$02,$0E,$14 ; $09F8 packed pixels | ........ | ##....## | ........ | #...###. | ......## | ......#. | ....###. | ...#.#..
        DB $00,$34,$00,$3C,$00,$FF,$00,$2C ; $0A00 packed pixels | ........ | ..##.#.. | ........ | ..####.. | ........ | ######## | ........ | ..#.##..
        DB $00,$7C,$00,$3C,$00,$18,$00,$7C ; $0A08 packed pixels | ........ | .#####.. | ........ | ..####.. | ........ | ...##... | ........ | .#####..
        DB $00,$FE,$00,$3F,$01,$3D,$02,$3D ; $0A10 packed pixels | ........ | #######. | ........ | ..###### | .......# | ..####.# | ......#. | ..####.#
        DB $04,$3D,$00,$02,$0E,$14,$00,$34 ; $0A18 packed pixels | .....#.. | ..####.# | ........ | ......#. | ....###. | ...#.#.. | ........ | ..##.#..
        DB $00,$3C,$00,$FF,$00,$2C,$00,$7C ; $0A20 packed pixels | ........ | ..####.. | ........ | ######## | ........ | ..#.##.. | ........ | .#####..
        DB $00,$3C,$00,$18,$00,$FC,$00,$FE ; $0A28 packed pixels | ........ | ..####.. | ........ | ...##... | ........ | ######.. | ........ | #######.
        DB $03,$3F,$0E,$3D,$00,$3D,$00,$3D ; $0A30 packed pixels | ......## | ..###### | ....###. | ..####.# | ........ | ..####.# | ........ | ..####.#
        DB $00,$02,$0E,$14,$00,$34,$00,$3C ; $0A38 packed pixels | ........ | ......#. | ....###. | ...#.#.. | ........ | ..##.#.. | ........ | ..####..
        DB $00,$FF,$00,$2C,$00,$7C,$00,$3C ; $0A40 packed pixels | ........ | ######## | ........ | ..#.##.. | ........ | .#####.. | ........ | ..####..
        DB $00,$18,$00,$FC,$01,$FE,$0F,$3F ; $0A48 packed pixels | ........ | ...##... | ........ | ######.. | .......# | #######. | ....#### | ..######
        DB $00,$3D,$00,$3D,$00,$3D,$00,$02 ; $0A50 packed pixels | ........ | ..####.# | ........ | ..####.# | ........ | ..####.# | ........ | ......#.
        DB $0E,$14,$00,$34,$00,$3C,$00,$FF ; $0A58 packed pixels | ....###. | ...#.#.. | ........ | ..##.#.. | ........ | ..####.. | ........ | ########
        DB $00,$2C,$00,$7C,$00,$3C,$00,$18 ; $0A60 packed pixels | ........ | ..#.##.. | ........ | .#####.. | ........ | ..####.. | ........ | ...##...
        DB $0E,$FC,$03,$7E,$00,$3F,$00,$3D ; $0A68 packed pixels | ....###. | ######.. | ......## | .######. | ........ | ..###### | ........ | ..####.#
        DB $00,$3D,$00,$3D,$00,$02,$0E,$14 ; $0A70 packed pixels | ........ | ..####.# | ........ | ..####.# | ........ | ......#. | ....###. | ...#.#..
        DB $00,$34,$00,$3C,$00,$FF,$00,$2C ; $0A78 packed pixels | ........ | ..##.#.. | ........ | ..####.. | ........ | ######## | ........ | ..#.##..
        DB $00,$7C,$00,$3C,$00,$18,$0E,$FC ; $0A80 packed pixels | ........ | .#####.. | ........ | ..####.. | ........ | ...##... | ....###. | ######..
        DB $03,$FE,$00,$3F,$00,$3D,$00,$3D ; $0A88 packed pixels | ......## | #######. | ........ | ..###### | ........ | ..####.# | ........ | ..####.#
        DB $00,$3D,$00,$02,$0E,$14,$00,$34 ; $0A90 packed pixels | ........ | ..####.# | ........ | ......#. | ....###. | ...#.#.. | ........ | ..##.#..
        DB $00,$3C,$00,$FF,$00,$2C,$00,$7C ; $0A98 packed pixels | ........ | ..####.. | ........ | ######## | ........ | ..#.##.. | ........ | .#####..
        DB $00,$3C,$08,$18,$06,$FC,$03,$FE ; $0AA0 packed pixels | ........ | ..####.. | ....#... | ...##... | .....##. | ######.. | ......## | #######.
        DB $00,$3F,$00,$3D,$00,$3D,$00,$3D ; $0AA8 packed pixels | ........ | ..###### | ........ | ..####.# | ........ | ..####.# | ........ | ..####.#
        DB $00,$02,$0E,$14,$00,$34,$00,$3C ; $0AB0 packed pixels | ........ | ......#. | ....###. | ...#.#.. | ........ | ..##.#.. | ........ | ..####..
        DB $00,$FF,$04,$2C,$02,$7C,$02,$3C ; $0AB8 packed pixels | ........ | ######## | .....#.. | ..#.##.. | ......#. | .#####.. | ......#. | ..####..
        DB $01,$98,$01,$FC,$00,$7E,$00,$3F ; $0AC0 packed pixels | .......# | #..##... | .......# | ######.. | ........ | .######. | ........ | ..######
        DB $00,$3D,$00,$3D,$00,$3D,$00,$01 ; $0AC8 packed pixels | ........ | ..####.# | ........ | ..####.# | ........ | ..####.# | ........ | .......#
        DB $05,$7E,$64,$32,$11,$77,$01,$05 ; $0AD0 packed pixels | .....#.# | .######. | .##..#.. | ..##..#. | ...#...# | .###.### | .......# | .....#.#
        DB $3E,$38,$18,$10,$70,$01,$05,$7E ; $0AD8 packed pixels | ..#####. | ..###... | ...##... | ...#.... | .###.... | .......# | .....#.# | .######.
        DB $70,$26,$21,$E7,$01,$1A,$18,$38 ; $0AE0 packed pixels | .###.... | ..#..##. | ..#....# | ###..### | .......# | ...##.#. | ...##... | ..###...
        DB $38,$38,$38,$38,$3A,$3A,$BE,$B8 ; $0AE8 packed pixels | ..###... | ..###... | ..###... | ..###... | ..###.#. | ..###.#. | #.#####. | #.###...
        DB $B8,$F8,$FB,$3B,$3B,$3B,$3F,$3C ; $0AF0 packed pixels | #.###... | #####... | #####.## | ..###.## | ..###.## | ..###.## | ..###### | ..####..
        DB $38,$38,$38,$38,$38,$38,$38,$38 ; $0AF8 packed pixels | ..###... | ..###... | ..###... | ..###... | ..###... | ..###... | ..###... | ..###...
        DB $01,$15,$08,$18,$18,$18,$18,$1A ; $0B00 packed pixels | .......# | ...#.#.# | ....#... | ...##... | ...##... | ...##... | ...##... | ...##.#.
        DB $1E,$D8,$58,$78,$78,$19,$19,$1F ; $0B08 packed pixels | ...####. | ##.##... | .#.##... | .####... | .####... | ...##..# | ...##..# | ...#####
        DB $1E,$18,$18,$18,$18,$18,$18,$01 ; $0B10 packed pixels | ...####. | ...##... | ...##... | ...##... | ...##... | ...##... | ...##... | .......#
        DB $0F,$10,$10,$10,$18,$50,$70,$14 ; $0B18 packed pixels | ....#### | ...#.... | ...#.... | ...#.... | ...##... | .#.#.... | .###.... | ...#.#..
        DB $14,$14,$1C,$10,$10,$10,$10,$10 ; $0B20 packed pixels | ...#.#.. | ...#.#.. | ...###.. | ...#.... | ...#.... | ...#.... | ...#.... | ...#....
        DB $03,$1C,$00,$7E,$00,$80,$FF,$01 ; $0B28 packed pixels | ......## | ...###.. | ........ | .######. | ........ | #....... | ######## | .......#
        DB $E0,$FF,$07,$F0,$FF,$0F,$F0,$FF ; $0B30 packed pixels | ###..... | ######## | .....### | ####.... | ######## | ....#### | ####.... | ########
        DB $0F,$F8,$FF,$1F,$F8,$FF,$1F,$F8 ; $0B38 packed pixels | ....#### | #####... | ######## | ...##### | #####... | ######## | ...##### | #####...
        DB $FF,$1F,$F8,$E7,$1F,$F0,$C3,$0F ; $0B40 packed pixels | ######## | ...##### | #####... | ###..### | ...##### | ####.... | ##....## | ....####
        DB $F0,$81,$0F,$E0,$81,$07,$C0,$81 ; $0B48 packed pixels | ####.... | #......# | ....#### | ###..... | #......# | .....### | ##...... | #......#
        DB $03,$80,$C3,$01,$F0,$FF,$0F,$E0 ; $0B50 packed pixels | ......## | #....... | ##....## | .......# | ####.... | ######## | ....#### | ###.....
        DB $FF,$07,$E0,$FF,$07,$F4,$FF,$2F ; $0B58 packed pixels | ######## | .....### | ###..... | ######## | .....### | ####.#.. | ######## | ..#.####
        DB $84,$C3,$21,$04,$81,$20,$04,$81 ; $0B60 packed pixels | #....#.. | ##....## | ..#....# | .....#.. | #......# | ..#..... | .....#.. | #......#
        DB $20,$06,$81,$60,$F7,$FF,$EF,$06 ; $0B68 packed pixels | ..#..... | .....##. | #......# | .##..... | ####.### | ######## | ###.#### | .....##.
        DB $81,$60,$04,$00,$20,$04,$00,$20 ; $0B70 packed pixels | #......# | .##..... | .....#.. | ........ | ..#..... | .....#.. | ........ | ..#.....
        DB $04,$00,$20,$04,$00,$20,$03,$19 ; $0B78 packed pixels | .....#.. | ........ | ..#..... | .....#.. | ........ | ..#..... | ......## | ...##..#
        DB $00,$1E,$00,$80,$7F,$00,$C0,$FF ; $0B80 packed pixels | ........ | ...####. | ........ | #....... | .####### | ........ | ##...... | ########
        DB $00,$E0,$FF,$01,$F0,$FF,$03,$F0 ; $0B88 packed pixels | ........ | ###..... | ######## | .......# | ####.... | ######## | ......## | ####....
        DB $FF,$03,$F8,$F3,$07,$F8,$E1,$07 ; $0B90 packed pixels | ######## | ......## | #####... | ####..## | .....### | #####... | ###....# | .....###
        DB $F8,$C0,$07,$F0,$C0,$03,$E0,$C0 ; $0B98 packed pixels | #####... | ##...... | .....### | ####.... | ##...... | ......## | ###..... | ##......
        DB $01,$C0,$E1,$00,$80,$7F,$00,$F0 ; $0BA0 packed pixels | .......# | ##...... | ###....# | ........ | #....... | .####### | ........ | ####....
        DB $FF,$03,$E0,$FF,$01,$E0,$FF,$01 ; $0BA8 packed pixels | ######## | ......## | ###..... | ######## | .......# | ###..... | ######## | .......#
        DB $F4,$FF,$0B,$C4,$E1,$08,$84,$40 ; $0BB0 packed pixels | ####.#.. | ######## | ....#.## | ##...#.. | ###....# | ....#... | #....#.. | .#......
        DB $08,$86,$40,$18,$F7,$FF,$3B,$86 ; $0BB8 packed pixels | ....#... | #....##. | .#...... | ...##... | ####.### | ######## | ..###.## | #....##.
        DB $40,$18,$04,$00,$08,$04,$00,$08 ; $0BC0 packed pixels | .#...... | ...##... | .....#.. | ........ | ....#... | .....#.. | ........ | ....#...
        DB $04,$00,$08,$02,$13,$E0,$03,$F8 ; $0BC8 packed pixels | .....#.. | ........ | ....#... | ......#. | ...#..## | ###..... | ......## | #####...
        DB $0F,$FC,$1F,$7C,$1F,$3E,$3E,$1E ; $0BD0 packed pixels | ....#### | ######.. | ...##### | .#####.. | ...##### | ..#####. | ..#####. | ...####.
        DB $3C,$1E,$3C,$3C,$1E,$F8,$0F,$F0 ; $0BD8 packed pixels | ..####.. | ...####. | ..####.. | ..####.. | ...####. | #####... | ....#### | ####....
        DB $07,$FC,$1F,$F8,$0F,$FD,$5F,$39 ; $0BE0 packed pixels | .....### | ######.. | ...##### | #####... | ....#### | ######.# | .#.##### | ..###..#
        DB $4E,$11,$44,$FD,$5F,$11,$44,$01 ; $0BE8 packed pixels | .#..###. | ...#...# | .#...#.. | ######.# | .#.##### | ...#...# | .#...#.. | .......#
        DB $40,$01,$40,$02,$0F,$C0,$01,$F0 ; $0BF0 packed pixels | .#...... | .......# | .#...... | ......#. | ....#### | ##...... | .......# | ####....
        DB $07,$F8,$0F,$78,$0F,$3C,$1E,$38 ; $0BF8 packed pixels | .....### | #####... | ....#### | .####... | ....#### | ..####.. | ...####. | ..###...
        DB $0E,$70,$07,$E0,$03,$F8,$0F,$F0 ; $0C00 packed pixels | ....###. | .###.... | .....### | ###..... | ......## | #####... | ....#### | ####....
        DB $07,$3A,$2E,$12,$24,$FB,$6F,$02 ; $0C08 packed pixels | .....### | ..###.#. | ..#.###. | ...#..#. | ..#..#.. | #####.## | .##.#### | ......#.
        DB $20,$02,$20,$02,$0B,$20,$00,$F8 ; $0C10 packed pixels | ..#..... | ......#. | ..#..... | ......#. | ....#.## | ..#..... | ........ | #####...
        DB $00,$FC,$01,$DE,$03,$8E,$03,$DC ; $0C18 packed pixels | ........ | ######.. | .......# | ##.####. | ......## | #...###. | ......## | ##.###..
        DB $01,$F8,$00,$DC,$01,$89,$04,$FD ; $0C20 packed pixels | .......# | #####... | ........ | ##.###.. | .......# | #...#..# | .....#.. | ######.#
        DB $05,$01,$04,$03,$20,$04,$00,$00 ; $0C28 packed pixels | .....#.# | .......# | .....#.. | ......## | ..#..... | .....#.. | ........ | ........
        DB $19,$02,$00,$7A,$01,$00,$FC,$00 ; $0C30 packed pixels | ...##..# | ......#. | ........ | .####.#. | .......# | ........ | ######.. | ........
        DB $00,$7E,$05,$00,$FE,$03,$80,$FC ; $0C38 packed pixels | ........ | .######. | .....#.# | ........ | #######. | ......## | #....... | ######..
        DB $03,$40,$FE,$07,$68,$F9,$03,$3E ; $0C40 packed pixels | ......## | .#...... | #######. | .....### | .##.#... | #####..# | ......## | ..#####.
        DB $F0,$FF,$0F,$A0,$FF,$03,$80,$FF ; $0C48 packed pixels | ####.... | ######## | ....#### | #.#..... | ######## | ......## | #....... | ########
        DB $00,$80,$FF,$00,$C0,$FF,$00,$E0 ; $0C50 packed pixels | ........ | #....... | ######## | ........ | ##...... | ######## | ........ | ###.....
        DB $FF,$00,$E0,$FF,$01,$70,$FF,$03 ; $0C58 packed pixels | ######## | ........ | ###..... | ######## | .......# | .###.... | ######## | ......##
        DB $30,$FE,$07,$30,$FC,$0F,$30,$FE ; $0C60 packed pixels | ..##.... | #######. | .....### | ..##.... | ######.. | ....#### | ..##.... | #######.
        DB $0F,$30,$FE,$0F,$30,$F8,$0F,$20 ; $0C68 packed pixels | ....#### | ..##.... | #######. | ....#### | ..##.... | #####... | ....#### | ..#.....
        DB $F0,$07,$00,$F0,$07,$00,$F0,$07 ; $0C70 packed pixels | ####.... | .....### | ........ | ####.... | .....### | ........ | ####.... | .....###
        DB $00,$C0,$07,$00,$80,$07,$00,$00 ; $0C78 packed pixels | ........ | ##...... | .....### | ........ | #....... | .....### | ........ | ........
        DB $07,$00,$00,$03,$00,$40,$03,$00 ; $0C80 packed pixels | .....### | ........ | ........ | ......## | ........ | .#...... | ......## | ........
        DB $80,$03,$00,$00,$0F,$02,$19,$14 ; $0C88 packed pixels | #....... | ......## | ........ | ........ | ....#### | ......#. | ...##..# | ...#.#..
        DB $00,$34,$00,$3C,$00,$FF,$00,$3C ; $0C90 packed pixels | ........ | ..##.#.. | ........ | ..####.. | ........ | ######## | ........ | ..####..
        DB $00,$2E,$00,$7E,$00,$3C,$40,$18 ; $0C98 packed pixels | ........ | ..#.###. | ........ | .######. | ........ | ..####.. | .#...... | ...##...
        DB $30,$F8,$1F,$FC,$07,$FE,$01,$FE ; $0CA0 packed pixels | ..##.... | #####... | ...##### | ######.. | .....### | #######. | .......# | #######.
        DB $01,$F7,$01,$E3,$03,$C3,$07,$E3 ; $0CA8 packed pixels | .......# | ####.### | .......# | ###...## | ......## | ##....## | .....### | ###...##
        DB $0F,$E2,$1F,$82,$1F,$00,$1F,$00 ; $0CB0 packed pixels | ....#### | ###...#. | ...##### | #.....#. | ...##### | ........ | ...##### | ........
        DB $1F,$00,$0E,$00,$0C,$00,$0E,$00 ; $0CB8 packed pixels | ...##### | ........ | ....###. | ........ | ....##.. | ........ | ....###. | ........
        DB $3C,$02,$13,$14,$00,$34,$00,$3C ; $0CC0 packed pixels | ..####.. | ......#. | ...#..## | ...#.#.. | ........ | ..##.#.. | ........ | ..####..
        DB $00,$FF,$00,$2E,$00,$7E,$00,$38 ; $0CC8 packed pixels | ........ | ######## | ........ | ..#.###. | ........ | .######. | ........ | ..###...
        DB $10,$18,$0C,$FC,$07,$7E,$00,$7A ; $0CD0 packed pixels | ...#.... | ...##... | ....##.. | ######.. | .....### | .######. | ........ | .####.#.
        DB $00,$F2,$01,$F2,$01,$E0,$03,$E0 ; $0CD8 packed pixels | ........ | ####..#. | .......# | ####..#. | .......# | ###..... | ......## | ###.....
        DB $03,$C0,$01,$80,$01,$C0,$01,$80 ; $0CE0 packed pixels | ......## | ##...... | .......# | #....... | .......# | ##...... | .......# | #.......
        DB $07,$04,$0B,$A0,$00,$00,$00,$B0 ; $0CE8 packed pixels | .....### | .....#.. | ....#.## | #.#..... | ........ | ........ | ........ | #.##....
        DB $01,$00,$00,$B0,$01,$3C,$00,$F0 ; $0CF0 packed pixels | .......# | ........ | ........ | #.##.... | .......# | ..####.. | ........ | ####....
        DB $01,$7E,$00,$F9,$13,$FF,$00,$FF ; $0CF8 packed pixels | .......# | .######. | ........ | #####..# | ...#..## | ######## | ........ | ########
        DB $9F,$FF,$81,$F8,$C7,$FF,$9F,$FC ; $0D00 packed pixels | #..##### | ######## | #......# | #####... | ##...### | ######## | #..##### | ######..
        DB $FF,$FF,$FF,$FE,$FF,$FF,$FF,$00 ; $0D08 packed pixels | ######## | ######## | ######## | #######. | ######## | ######## | ######## | ........
        DB $00,$FC,$41,$00,$00,$00,$20,$04 ; $0D10 packed pixels | ........ | ######.. | .#.....# | ........ | ........ | ........ | ..#..... | .....#..
        DB $09,$80,$02,$00,$00,$C0,$06,$00 ; $0D18 packed pixels | ....#..# | #....... | ......#. | ........ | ........ | ##...... | .....##. | ........
        DB $00,$C0,$07,$1C,$00,$C8,$27,$3E ; $0D20 packed pixels | ........ | ##...... | .....### | ...###.. | ........ | ##..#... | ..#..### | ..#####.
        DB $00,$F8,$3F,$7F,$10,$E0,$0F,$FF ; $0D28 packed pixels | ........ | #####... | ..###### | .####### | ...#.... | ###..... | ....#### | ########
        DB $13,$F0,$FF,$FF,$1F,$F0,$FF,$FF ; $0D30 packed pixels | ...#..## | ####.... | ######## | ######## | ...##### | ####.... | ######## | ########
        DB $1F,$00,$00,$7E,$08,$03,$08,$14 ; $0D38 packed pixels | ...##### | ........ | ........ | .######. | ....#... | ......## | ....#... | ...#.#..
        DB $00,$00,$34,$00,$00,$3C,$F0,$00 ; $0D40 packed pixels | ........ | ........ | ..##.#.. | ........ | ........ | ..####.. | ####.... | ........
        DB $FF,$F8,$41,$3C,$FC,$4F,$FE,$FF ; $0D48 packed pixels | ######## | #####... | .#.....# | ..####.. | ######.. | .#..#### | #######. | ########
        DB $7F,$FE,$FF,$7F,$00,$E0,$23,$03 ; $0D50 packed pixels | .####### | #######. | ######## | .####### | ........ | ###..... | ..#...## | ......##
        DB $08,$A0,$00,$00,$A0,$01,$00,$E0 ; $0D58 packed pixels | ....#... | #.#..... | ........ | ........ | #.#..... | .......# | ........ | ###.....
        DB $C1,$01,$F8,$E7,$43,$E0,$F1,$4F ; $0D60 packed pixels | ##.....# | .......# | #####... | ###..### | .#....## | ###..... | ####...# | .#..####
        DB $F0,$FF,$7F,$F0,$FF,$7F,$00,$C0 ; $0D68 packed pixels | ####.... | ######## | .####### | ####.... | ######## | .####### | ........ | ##......
        DB $23,$02,$07,$0A,$00,$1A,$00,$1E ; $0D70 packed pixels | ..#...## | ......#. | .....### | ....#.#. | ........ | ...##.#. | ........ | ...####.
        DB $00,$7F,$8E,$1E,$9F,$FF,$FF,$00 ; $0D78 packed pixels | ........ | .####### | #...###. | ...####. | #..##### | ######## | ######## | ........
        DB $40,$02,$16,$01,$04,$08,$1E,$3C ; $0D80 packed pixels | .#...... | ......#. | ...#.##. | .......# | .....#.. | ....#... | ...####. | ..####..
        DB $0F,$F8,$4F,$FC,$07,$FE,$07,$7F ; $0D88 packed pixels | ....#### | #####... | .#..#### | ######.. | .....### | #######. | .....### | .#######
        DB $0F,$FE,$3F,$FC,$7F,$F0,$3F,$F9 ; $0D90 packed pixels | ....#### | #######. | ..###### | ######.. | .####### | ####.... | ..###### | #####..#
        DB $39,$F8,$7F,$D0,$3F,$FC,$0F,$FC ; $0D98 packed pixels | ..###..# | #####... | .####### | ##.#.... | ..###### | ######.. | ....#### | ######..
        DB $47,$FE,$07,$FF,$0D,$E4,$1F,$C2 ; $0DA0 packed pixels | .#...### | #######. | .....### | ######## | ....##.# | ###..#.. | ...##### | ##....#.
        DB $3F,$C9,$77,$80,$03,$80,$21,$06 ; $0DA8 packed pixels | ..###### | ##..#..# | .###.### | #....... | ......## | #....... | ..#....# | .....##.
        DB $24,$30,$00,$00,$00,$00,$0C,$F0 ; $0DB0 packed pixels | ..#..#.. | ..##.... | ........ | ........ | ........ | ........ | ....##.. | ####....
        DB $01,$00,$00,$80,$0F,$F0,$1F,$00 ; $0DB8 packed pixels | .......# | ........ | ........ | #....... | ....#### | ####.... | ...##### | ........
        DB $00,$F8,$0F,$E0,$FF,$FF,$FF,$FF ; $0DC0 packed pixels | ........ | #####... | ....#### | ###..... | ######## | ######## | ######## | ########
        DB $07,$E0,$FF,$FF,$FF,$FF,$07,$E0 ; $0DC8 packed pixels | .....### | ###..... | ######## | ######## | ######## | ######## | .....### | ###.....
        DB $FF,$FF,$FF,$FF,$07,$C0,$FF,$FF ; $0DD0 packed pixels | ######## | ######## | ######## | ######## | .....### | ##...... | ######## | ########
        DB $FF,$FF,$03,$C0,$FF,$FF,$FF,$FF ; $0DD8 packed pixels | ######## | ######## | ......## | ##...... | ######## | ######## | ######## | ########
        DB $03,$C0,$FF,$FF,$FF,$FF,$03,$80 ; $0DE0 packed pixels | ......## | ##...... | ######## | ######## | ######## | ######## | ......## | #.......
        DB $FF,$FF,$FF,$FF,$01,$80,$FF,$FF ; $0DE8 packed pixels | ######## | ######## | ######## | ######## | .......# | #....... | ######## | ########
        DB $FF,$FF,$01,$80,$FF,$FF,$FF,$FF ; $0DF0 packed pixels | ######## | ######## | .......# | #....... | ######## | ######## | ######## | ########
        DB $01,$00,$FF,$FF,$FF,$FF,$00,$00 ; $0DF8 packed pixels | .......# | ........ | ######## | ######## | ######## | ######## | ........ | ........
        DB $FF,$FF,$FF,$FF,$00,$00,$FF,$FF ; $0E00 packed pixels | ######## | ######## | ######## | ######## | ........ | ........ | ######## | ########
        DB $FF,$FF,$00,$00,$FF,$FF,$FF,$FF ; $0E08 packed pixels | ######## | ######## | ........ | ........ | ######## | ######## | ######## | ########
        DB $00,$00,$00,$00,$00,$00,$00,$C0 ; $0E10 packed pixels | ........ | ........ | ........ | ........ | ........ | ........ | ........ | ##......
        DB $FF,$FF,$FF,$FF,$03,$C0,$FF,$FF ; $0E18 packed pixels | ######## | ######## | ######## | ######## | ......## | ##...... | ######## | ########
        DB $FF,$FF,$03,$C0,$FF,$FF,$FF,$FF ; $0E20 packed pixels | ######## | ######## | ......## | ##...... | ######## | ######## | ######## | ########
        DB $03,$C0,$FF,$FF,$FF,$FF,$03,$00 ; $0E28 packed pixels | ......## | ##...... | ######## | ######## | ######## | ######## | ......## | ........
        DB $7C,$00,$00,$3E,$00,$00,$93,$01 ; $0E30 packed pixels | .#####.. | ........ | ........ | ..#####. | ........ | ........ | #..#..## | .......#
        DB $80,$C9,$00,$80,$10,$02,$40,$08 ; $0E38 packed pixels | #....... | ##..#..# | ........ | #....... | ...#.... | ......#. | .#...... | ....#...
        DB $01,$40,$11,$05,$A0,$88,$02,$40 ; $0E40 packed pixels | .......# | .#...... | ...#...# | .....#.# | #.#..... | #...#... | ......#. | .#......
        DB $92,$04,$20,$49,$02,$20,$54,$08 ; $0E48 packed pixels | #..#..#. | .....#.. | ..#..... | .#..#..# | ......#. | ..#..... | .#.#.#.. | ....#...
        DB $10,$2A,$04,$20,$38,$08,$10,$1C ; $0E50 packed pixels | ...#.... | ..#.#.#. | .....#.. | ..#..... | ..###... | ....#... | ...#.... | ...###..
        DB $04,$F0,$EF,$1F,$F8,$F7,$0F,$20 ; $0E58 packed pixels | .....#.. | ####.... | ###.#### | ...##### | #####... | ####.### | ....#### | ..#.....
        DB $38,$08,$10,$1C,$04,$20,$54,$08 ; $0E60 packed pixels | ..###... | ....#... | ...#.... | ...###.. | .....#.. | ..#..... | .#.#.#.. | ....#...
        DB $10,$2A,$04,$40,$92,$04,$20,$49 ; $0E68 packed pixels | ...#.... | ..#.#.#. | .....#.. | .#...... | #..#..#. | .....#.. | ..#..... | .#..#..#
        DB $02,$40,$11,$05,$A0,$88,$02,$80 ; $0E70 packed pixels | ......#. | .#...... | ...#...# | .....#.# | #.#..... | #...#... | ......#. | #.......
        DB $10,$02,$40,$08,$01,$00,$93,$01 ; $0E78 packed pixels | ...#.... | ......#. | .#...... | ....#... | .......# | ........ | #..#..## | .......#
        DB $80,$C9,$00,$00,$7C,$00,$00,$3E ; $0E80 packed pixels | #....... | ##..#..# | ........ | ........ | .#####.. | ........ | ........ | ..#####.
        DB $00,$01,$0F,$18,$3C,$7E,$FF,$E7 ; $0E88 packed pixels | ........ | .......# | ....#### | ...##... | ..####.. | .######. | ######## | ###..###
        DB $E7,$81,$81,$E7,$E7,$E7,$E7,$E7 ; $0E90 packed pixels | ###..### | #......# | #......# | ###..### | ###..### | ###..### | ###..### | ###..###
        DB $FF,$FF ; $0E98 packed pixels | ######## | ########

; FUNCTION IRQ_FRAME_PHASE_A @ $0E9A
; Frame interrupt phase toggling $200B, timed updates and exit
IRQ_FRAME_PHASE_A:
        CALL TICK_IRQ_DELAY_COUNTER ; ROM $0E9A: CD F5 0E
        LD DE,$200B ; ROM $0E9D: 11 0B 20
        LD A,(DE) ; ROM $0EA0: 1A
        XOR $FF ; ROM $0EA1: EE FF
        LD (DE),A ; ROM $0EA3: 12
        JP NZ, RESTORE_INTERRUPT_CONTEXT ; ROM $0EA4: C2 EC 0E
        CALL START_ENTITY_RECORD_ITERATOR ; ROM $0EA7: CD 40 10
        CALL ADVANCE_FRAME_TIMERS ; ROM $0EAA: CD E6 0F
        JP RESTORE_INTERRUPT_CONTEXT ; ROM $0EAD: C3 EC 0E

; FUNCTION IRQ_FRAME_PHASE_B @ $0EB0
; Alternate frame phase: update state and rendering
IRQ_FRAME_PHASE_B:
        LD A,($200B) ; ROM $0EB0: 3A 0B 20
        AND A ; ROM $0EB3: A7
        JP Z, PATH_IRQ_0EDE ; ROM $0EB4: CA DE 0E
        CALL START_ENTITY_RECORD_ITERATOR ; ROM $0EB7: CD 40 10
        CALL PROCESS_ENTITY_RECORD_SET ; ROM $0EBA: CD A0 13
        CALL BEGIN_ENTITY_RECORD_SCAN ; ROM $0EBD: CD B7 0F
        CALL SCAN_PLAYFIELD_ENTITIES ; ROM $0EC0: CD B0 14
        CALL SUB_GAME_1529 ; ROM $0EC3: CD 29 15
        CALL ADVANCE_THREE_STATE_COUNTER ; ROM $0EC6: CD 63 10
        LD ($2052),HL ; ROM $0EC9: 22 52 20
        CALL PROCESS_SIGNED_ENTITY_STATE ; ROM $0ECC: CD 60 12
        LD HL,$0000 ; ROM $0ECF: 21 00 00
        LD ($2033),HL ; ROM $0ED2: 22 33 20
        LD HL,($2052) ; ROM $0ED5: 2A 52 20
        CALL UPDATE_ENTITY_RENDER_FLAGS ; ROM $0ED8: CD 2D 11
        JP RESTORE_INTERRUPT_CONTEXT ; ROM $0EDB: C3 EC 0E

; CONTROL-FLOW BLOCK PATH_IRQ_0EDE @ $0EDE; branch/call target in native execution
PATH_IRQ_0EDE:
        LD HL,($2052) ; ROM $0EDE: 2A 52 20
        PUSH HL ; ROM $0EE1: E5
        CALL PROCESS_PENDING_ENTITY_LINKS ; ROM $0EE2: CD D0 10
        CALL SETUP_ENTITY_FRAME_PARAMETERS ; ROM $0EE5: CD 09 11
        POP HL ; ROM $0EE8: E1
        CALL APPLY_PENDING_ENTITY_UPDATE ; ROM $0EE9: CD 7B 10

; FUNCTION RESTORE_INTERRUPT_CONTEXT @ $0EEC
; Restore stacked registers and enable interrupts
RESTORE_INTERRUPT_CONTEXT:
        CALL DEBOUNCE_INPUT_PORT_02 ; ROM $0EEC: CD 98 16
        POP HL ; ROM $0EEF: E1
        POP DE ; ROM $0EF0: D1
        POP BC ; ROM $0EF1: C1
        POP AF ; ROM $0EF2: F1
        EI ; ROM $0EF3: FB
        RET ; ROM $0EF4: C9

; FUNCTION TICK_IRQ_DELAY_COUNTER @ $0EF5
; Decrement RAM $2002 when nonzero
TICK_IRQ_DELAY_COUNTER:
        LD HL,$2002 ; ROM $0EF5: 21 02 20
        LD A,(HL) ; ROM $0EF8: 7E
        AND A ; ROM $0EF9: A7
        JP Z, PATH_IRQ_0EFF ; ROM $0EFA: CA FF 0E
        DEC (HL) ; ROM $0EFD: 35
        RET ; ROM $0EFE: C9

; CONTROL-FLOW BLOCK PATH_IRQ_0EFF @ $0EFF; branch/call target in native execution
PATH_IRQ_0EFF:
        INC HL ; ROM $0EFF: 23
        LD A,(HL) ; ROM $0F00: 7E
        AND A ; ROM $0F01: A7
        JP Z, PATH_IRQ_0F0C ; ROM $0F02: CA 0C 0F
        DEC (HL) ; ROM $0F05: 35
        DEC HL ; ROM $0F06: 2B
        LD A,($2005) ; ROM $0F07: 3A 05 20
        LD (HL),A ; ROM $0F0A: 77
        RET ; ROM $0F0B: C9

; CONTROL-FLOW BLOCK PATH_IRQ_0F0C @ $0F0C; branch/call target in native execution
PATH_IRQ_0F0C:
        INC HL ; ROM $0F0C: 23
        LD A,(HL) ; ROM $0F0D: 7E
        AND A ; ROM $0F0E: A7
        JP Z, PATH_IRQ_0F18 ; ROM $0F0F: CA 18 0F
        DEC (HL) ; ROM $0F12: 35
        LD A,$00 ; ROM $0F13: 3E 00
        OUT ($05),A ; ROM $0F15: D3 05
        RET ; ROM $0F17: C9

; CONTROL-FLOW BLOCK PATH_IRQ_0F18 @ $0F18; branch/call target in native execution
PATH_IRQ_0F18:
        LD HL,($2000) ; ROM $0F18: 2A 00 20

; CONTROL-FLOW BLOCK PATH_IRQ_0F1B @ $0F1B; branch/call target in native execution
PATH_IRQ_0F1B:
        LD A,(HL) ; ROM $0F1B: 7E
        AND A ; ROM $0F1C: A7
        JP NZ, PATH_IRQ_0F2C ; ROM $0F1D: C2 2C 0F
        LD A,$00 ; ROM $0F20: 3E 00
        OUT ($05),A ; ROM $0F22: D3 05
        LD A,($200A) ; ROM $0F24: 3A 0A 20
        AND A ; ROM $0F27: A7
        RET NZ ; ROM $0F28: C0
        OUT ($03),A ; ROM $0F29: D3 03
        RET ; ROM $0F2B: C9

; CONTROL-FLOW BLOCK PATH_IRQ_0F2C @ $0F2C; branch/call target in native execution
PATH_IRQ_0F2C:
        JP P, PATH_IRQ_0F3B ; ROM $0F2C: F2 3B 0F
        AND $7F ; ROM $0F2F: E6 7F
        LD ($2005),A ; ROM $0F31: 32 05 20
        INC HL ; ROM $0F34: 23
        LD ($2000),HL ; ROM $0F35: 22 00 20
        JP PATH_IRQ_0F1B ; ROM $0F38: C3 1B 0F

; CONTROL-FLOW BLOCK PATH_IRQ_0F3B @ $0F3B; branch/call target in native execution
PATH_IRQ_0F3B:
        LD ($2003),A ; ROM $0F3B: 32 03 20
        INC HL ; ROM $0F3E: 23
        LD A,($2005) ; ROM $0F3F: 3A 05 20
        DEC A ; ROM $0F42: 3D
        LD ($2002),A ; ROM $0F43: 32 02 20
        LD A,$01 ; ROM $0F46: 3E 01
        LD ($2004),A ; ROM $0F48: 32 04 20
        LD A,(HL) ; ROM $0F4B: 7E
        INC HL ; ROM $0F4C: 23
        LD ($2000),HL ; ROM $0F4D: 22 00 20
        AND $7F ; ROM $0F50: E6 7F
        RLCA ; ROM $0F52: 07
        LD C,A ; ROM $0F53: 4F
        LD B,$00 ; ROM $0F54: 06 00
        LD HL,$1D50 ; ROM $0F56: 21 50 1D
        ADD HL,BC ; ROM $0F59: 09
        LD A,(HL) ; ROM $0F5A: 7E
        OUT ($05),A ; ROM $0F5B: D3 05
        INC HL ; ROM $0F5D: 23
        LD A,(HL) ; ROM $0F5E: 7E
        OUT ($06),A ; ROM $0F5F: D3 06
        RET ; ROM $0F61: C9

; FUNCTION INITIALIZE_RUNTIME_AND_SCRIPT @ $0F62
; Initialize stack, clear work RAM and install first script
INITIALIZE_RUNTIME_AND_SCRIPT:
        LD SP,$2400 ; ROM $0F62: 31 00 24
        CALL WORD_RESET_NATIVE ; ROM $0F65: CD 49 12
        XOR A ; ROM $0F68: AF
        LD B,$13 ; ROM $0F69: 06 13
        LD DE,$2000 ; ROM $0F6B: 11 00 20

; FUNCTION CLEAR_INITIAL_WORK_RAM @ $0F6E
; Zero RAM block and install script defaults
CLEAR_INITIAL_WORK_RAM:
        LD (DE),A ; ROM $0F6E: 12
        INC DE ; ROM $0F6F: 13
        DEC B ; ROM $0F70: 05
        JP NZ, CLEAR_INITIAL_WORK_RAM ; ROM $0F71: C2 6E 0F
        DEC A ; ROM $0F74: 3D
        LD (DE),A ; ROM $0F75: 12
        INC DE ; ROM $0F76: 13
        LD (DE),A ; ROM $0F77: 12
        LD HL,BH_SCRIPT_ROOT_A ; ROM $0F78: 21 91 1A
        LD (BH_SCRIPT_PC_RAM),HL ; ROM $0F7B: 22 06 20

; FUNCTION ENTER_SCRIPT_DISPATCH_TICK @ $0F7E
; Enable interrupts, signal port 04 and fetch token
ENTER_SCRIPT_DISPATCH_TICK:
        LD HL,$0F7E ; ROM $0F7E: 21 7E 0F
        PUSH HL ; ROM $0F81: E5
        EI ; ROM $0F82: FB
        OUT ($04),A ; ROM $0F83: D3 04

; FUNCTION SCRIPT_NEXT @ $0F85 | original ROM
SCRIPT_NEXT:
; Script fetch: the running instruction pointer is held in RAM $2006.
        LD HL,(BH_SCRIPT_PC_RAM) ; ROM $0F85: 2A 06 20
        LD A,(HL) ; ROM $0F88: 7E
        AND A ; ROM $0F89: A7
        JP Z,BH_FRAME_SCHEDULER ; ROM $0F8A: CA 9F 0F
        INC HL ; ROM $0F8D: 23
        LD (BH_SCRIPT_PC_RAM),HL ; ROM $0F8E: 22 06 20
        EX DE,HL ; ROM $0F91: EB
        LD HL,BH_HANDLER_VECTORS ; ROM $0F92: 21 51 19
; A * 2 + $1951 -> little-endian native handler; shared DNA 8080 lookup.
        RLCA ; ROM $0F95: 07
        LD C,A ; ROM $0F96: 4F
        LD B,$00 ; ROM $0F97: 06 00
        ADD HL,BC ; ROM $0F99: 09
        LD A,(HL) ; ROM $0F9A: 7E
        INC HL ; ROM $0F9B: 23
        LD H,(HL) ; ROM $0F9C: 66
        LD L,A ; ROM $0F9D: 6F
        JP (HL) ; ROM $0F9E: E9

; FUNCTION FRAME_SCHEDULER @ $0F9F
; Run native per-frame work after zero token
FRAME_SCHEDULER:
; Script opcode $00 yields to native frame update.
        CALL UPDATE_PLAYER_ENTITY_STATE ; ROM $0F9F: CD F3 12
        CALL DISPATCH_PENDING_GAME_FLAGS ; ROM $0FA2: CD 1A 17
        CALL LIMIT_ENTITY_POSITION ; ROM $0FA5: CD F6 16
        CALL CHECK_DUAL_PLAYER_EVENTS ; ROM $0FA8: CD EB 14
        LD A,($200A) ; ROM $0FAB: 3A 0A 20
        AND A ; ROM $0FAE: A7
        RET Z ; ROM $0FAF: C8
        CALL POLL_PLAYER_INPUTS ; ROM $0FB0: CD 5A 15
        CALL DRAW_SCORE_DISPLAY_FIELD ; ROM $0FB3: CD DD 16
        RET ; ROM $0FB6: C9

; FUNCTION BEGIN_ENTITY_RECORD_SCAN @ $0FB7
; Start entity scan at $2086 with 11-byte records
BEGIN_ENTITY_RECORD_SCAN:
        LD HL,$2086 ; ROM $0FB7: 21 86 20

; BACKEDGE LOOP LOOP_FRAME_0FBA @ $0FBA; branch/call target in native execution
LOOP_FRAME_0FBA:
        LD DE,$000B ; ROM $0FBA: 11 0B 00
        ADD HL,DE ; ROM $0FBD: 19
        PUSH HL ; ROM $0FBE: E5
        CALL ACCUMULATE_ENTITY_COORDINATES ; ROM $0FBF: CD D8 0F
        POP HL ; ROM $0FC2: E1
        LD BC,$00EF ; ROM $0FC3: 01 EF 00
        CP $70 ; ROM $0FC6: FE 70
        JP NC, PATH_FRAME_0FCD ; ROM $0FC8: D2 CD 0F
        LD B,$10 ; ROM $0FCB: 06 10

; CONTROL-FLOW BLOCK PATH_FRAME_0FCD @ $0FCD; branch/call target in native execution
PATH_FRAME_0FCD:
        LD A,(HL) ; ROM $0FCD: 7E
        AND C ; ROM $0FCE: A1
        OR B ; ROM $0FCF: B0
        LD (HL),A ; ROM $0FD0: 77
        LD A,L ; ROM $0FD1: 7D
        CP $B2 ; ROM $0FD2: FE B2
        JP NZ, LOOP_FRAME_0FBA ; ROM $0FD4: C2 BA 0F
        RET ; ROM $0FD7: C9

; FUNCTION ACCUMULATE_ENTITY_COORDINATES @ $0FD8
; Update entity coordinate bytes using adjacent motion components
ACCUMULATE_ENTITY_COORDINATES:
        LD A,(HL) ; ROM $0FD8: 7E
        AND A ; ROM $0FD9: A7
        RET P ; ROM $0FDA: F0
        INC HL ; ROM $0FDB: 23
        LD A,(HL) ; ROM $0FDC: 7E
        INC HL ; ROM $0FDD: 23
        ADD A,(HL) ; ROM $0FDE: 86
        LD (HL),A ; ROM $0FDF: 77
        INC HL ; ROM $0FE0: 23
        LD A,(HL) ; ROM $0FE1: 7E
        INC HL ; ROM $0FE2: 23
        ADD A,(HL) ; ROM $0FE3: 86
        LD (HL),A ; ROM $0FE4: 77
        RET ; ROM $0FE5: C9

; FUNCTION ADVANCE_FRAME_TIMERS @ $0FE6
; Advance game timers and frame state at $2009/$204B
ADVANCE_FRAME_TIMERS:
        LD HL,$204B ; ROM $0FE6: 21 4B 20
        LD A,(HL) ; ROM $0FE9: 7E
        AND A ; ROM $0FEA: A7
        RET NZ ; ROM $0FEB: C0
        LD B,A ; ROM $0FEC: 47
        LD HL,$2009 ; ROM $0FED: 21 09 20
        DEC (HL) ; ROM $0FF0: 35
        JP NZ, PATH_FRAME_1014 ; ROM $0FF1: C2 14 10
        LD (HL),$1E ; ROM $0FF4: 36 1E
        LD A,($2045) ; ROM $0FF6: 3A 45 20
        AND A ; ROM $0FF9: A7
        JP NZ, PATH_FRAME_100E ; ROM $0FFA: C2 0E 10
        LD HL,$2008 ; ROM $0FFD: 21 08 20

        ORG $1000
; ROM device romf.cpu | $1000–$17FF
        LD A,(HL) ; ROM $1000: 7E
        AND A ; ROM $1001: A7
        JP Z, PATH_FRAME_100E ; ROM $1002: CA 0E 10
        ADD A,$99 ; ROM $1005: C6 99
        DAA ; ROM $1007: 27
        LD (HL),A ; ROM $1008: 77
        JP NZ, PATH_FRAME_100E ; ROM $1009: C2 0E 10
        LD B,$01 ; ROM $100C: 06 01

; CONTROL-FLOW BLOCK PATH_FRAME_100E @ $100E; branch/call target in native execution
PATH_FRAME_100E:
        LD HL,$2022 ; ROM $100E: 21 22 20
        CALL DECREMENT_COUNTER_WITH_FLAG ; ROM $1011: CD 32 10

; CONTROL-FLOW BLOCK PATH_FRAME_1014 @ $1014; branch/call target in native execution
PATH_FRAME_1014:
        LD HL,$2023 ; ROM $1014: 21 23 20
        CALL DECREMENT_COUNTER_WITH_FLAG ; ROM $1017: CD 32 10
        INC HL ; ROM $101A: 23
        CALL DECREMENT_COUNTER_WITH_FLAG ; ROM $101B: CD 32 10
        INC HL ; ROM $101E: 23
        CALL DECREMENT_COUNTER_WITH_FLAG ; ROM $101F: CD 32 10
        INC HL ; ROM $1022: 23
        CALL DECREMENT_COUNTER_WITH_FLAG ; ROM $1023: CD 32 10
        INC HL ; ROM $1026: 23
        CALL DECREMENT_COUNTER_WITH_FLAG ; ROM $1027: CD 32 10
        INC HL ; ROM $102A: 23
        CALL DECREMENT_COUNTER_WITH_FLAG ; ROM $102B: CD 32 10
        LD ($204B),A ; ROM $102E: 32 4B 20
        RET ; ROM $1031: C9

; FUNCTION DECREMENT_COUNTER_WITH_FLAG @ $1032
; Decrement nonzero (HL); report transition via carry into B
DECREMENT_COUNTER_WITH_FLAG:
        LD A,(HL) ; ROM $1032: 7E
        AND A ; ROM $1033: A7
        JP Z, COUNTER_FLAG_ROL_RESULT ; ROM $1034: CA 3C 10
        DEC (HL) ; ROM $1037: 35
        JP NZ, COUNTER_FLAG_ROL_RESULT ; ROM $1038: C2 3C 10
        SCF ; ROM $103B: 37

; CONTROL-FLOW BLOCK COUNTER_FLAG_ROL_RESULT @ $103C; branch/call target in native execution
COUNTER_FLAG_ROL_RESULT:
        LD A,B ; ROM $103C: 78
        RLA ; ROM $103D: 17
        LD B,A ; ROM $103E: 47
        RET ; ROM $103F: C9

; FUNCTION START_ENTITY_RECORD_ITERATOR @ $1040
; Start loop at entity table $2086
START_ENTITY_RECORD_ITERATOR:
        LD HL,$2086 ; ROM $1040: 21 86 20

; BACKEDGE LOOP LOOP_FRAME_1043 @ $1043; branch/call target in native execution
LOOP_FRAME_1043:
        LD DE,$000B ; ROM $1043: 11 0B 00
        ADD HL,DE ; ROM $1046: 19
        PUSH HL ; ROM $1047: E5
        PUSH HL ; ROM $1048: E5
        CALL CHECK_ENTITY_RENDER_PHASE ; ROM $1049: CD A6 10
        POP HL ; ROM $104C: E1
        LD A,L ; ROM $104D: 7D
        CP $B2 ; ROM $104E: FE B2
        JP NZ, LOOP_FRAME_1043 ; ROM $1050: C2 43 10
        POP HL ; ROM $1053: E1
        CALL UPDATE_PHASE_MATCHED_ENTITY ; ROM $1054: CD 0D 12
        POP HL ; ROM $1057: E1
        CALL UPDATE_PHASE_MATCHED_ENTITY ; ROM $1058: CD 0D 12
        POP HL ; ROM $105B: E1
        CALL UPDATE_PHASE_MATCHED_ENTITY ; ROM $105C: CD 0D 12
        POP HL ; ROM $105F: E1
        JP UPDATE_PHASE_MATCHED_ENTITY ; ROM $1060: C3 0D 12

; FUNCTION ADVANCE_THREE_STATE_COUNTER @ $1063
; Increment state $2054 and wrap on three
ADVANCE_THREE_STATE_COUNTER:
        LD DE,$2054 ; ROM $1063: 11 54 20
        LD A,(DE) ; ROM $1066: 1A
        INC A ; ROM $1067: 3C
        CP $03 ; ROM $1068: FE 03
        JP NZ, PATH_FRAME_106E ; ROM $106A: C2 6E 10
        XOR A ; ROM $106D: AF

; CONTROL-FLOW BLOCK PATH_FRAME_106E @ $106E; branch/call target in native execution
PATH_FRAME_106E:
        LD (DE),A ; ROM $106E: 12
        LD HL,$2049 ; ROM $106F: 21 49 20
        LD DE,$0012 ; ROM $1072: 11 12 00

; BACKEDGE LOOP LOOP_FRAME_1075 @ $1075; branch/call target in native execution
LOOP_FRAME_1075:
        ADD HL,DE ; ROM $1075: 19
        DEC A ; ROM $1076: 3D
        JP P, LOOP_FRAME_1075 ; ROM $1077: F2 75 10
        RET ; ROM $107A: C9

; FUNCTION APPLY_PENDING_ENTITY_UPDATE @ $107B
; Check bit $20 and transfer pending entity state
APPLY_PENDING_ENTITY_UPDATE:
        LD A,(HL) ; ROM $107B: 7E
        AND $20 ; ROM $107C: E6 20
        RET Z ; ROM $107E: C8
        LD A,(HL) ; ROM $107F: 7E
        AND $9F ; ROM $1080: E6 9F
        LD (HL),A ; ROM $1082: 77
        LD BC,$0006 ; ROM $1083: 01 06 00
        ADD HL,BC ; ROM $1086: 09
        LD DE,$2033 ; ROM $1087: 11 33 20
        CALL COPY_ENTITY_STATE_FIELDS ; ROM $108A: CD 91 10
        INC HL ; ROM $108D: 23
        INC HL ; ROM $108E: 23
        INC HL ; ROM $108F: 23
        INC HL ; ROM $1090: 23

; FUNCTION COPY_ENTITY_STATE_FIELDS @ $1091
; Copy selected position and status bytes from DE to HL
COPY_ENTITY_STATE_FIELDS:
        LD A,(DE) ; ROM $1091: 1A
        INC DE ; ROM $1092: 13
        LD (HL),A ; ROM $1093: 77
        INC HL ; ROM $1094: 23
        LD A,(DE) ; ROM $1095: 1A
        INC DE ; ROM $1096: 13
        LD (HL),A ; ROM $1097: 77
        INC HL ; ROM $1098: 23
        INC DE ; ROM $1099: 13
        INC DE ; ROM $109A: 13
        INC DE ; ROM $109B: 13
        LD A,(DE) ; ROM $109C: 1A
        INC DE ; ROM $109D: 13
        INC A ; ROM $109E: 3C
        LD (HL),A ; ROM $109F: 77
        INC HL ; ROM $10A0: 23
        LD A,(DE) ; ROM $10A1: 1A
        INC DE ; ROM $10A2: 13
        LD (HL),A ; ROM $10A3: 77
        INC HL ; ROM $10A4: 23
        RET ; ROM $10A5: C9

; FUNCTION CHECK_ENTITY_RENDER_PHASE @ $10A6
; Compare phase $200B and entity flag bits
CHECK_ENTITY_RENDER_PHASE:
        LD A,($200B) ; ROM $10A6: 3A 0B 20
        XOR (HL) ; ROM $10A9: AE
        AND $10 ; ROM $10AA: E6 10
        RET NZ ; ROM $10AC: C0
        LD A,(HL) ; ROM $10AD: 7E
        AND $20 ; ROM $10AE: E6 20
        RET Z ; ROM $10B0: C8
        LD A,(HL) ; ROM $10B1: 7E
        AND $40 ; ROM $10B2: E6 40
        JP NZ, PATH_FRAME_10B9 ; ROM $10B4: C2 B9 10
        LD (HL),$00 ; ROM $10B7: 36 00

; CONTROL-FLOW BLOCK PATH_FRAME_10B9 @ $10B9; branch/call target in native execution
PATH_FRAME_10B9:
        LD BC,$0005 ; ROM $10B9: 01 05 00
        ADD HL,BC ; ROM $10BC: 09
        LD E,(HL) ; ROM $10BD: 5E
        INC HL ; ROM $10BE: 23
        LD D,(HL) ; ROM $10BF: 56
        INC HL ; ROM $10C0: 23
        EX DE,HL ; ROM $10C1: EB
        CALL COPY_ENTITY_POSITION_PAIR ; ROM $10C2: CD C8 10
        LD C,$1F ; ROM $10C5: 0E 1F
        ADD HL,BC ; ROM $10C7: 09

; FUNCTION COPY_ENTITY_POSITION_PAIR @ $10C8
; Copy two bytes from DE to HL
COPY_ENTITY_POSITION_PAIR:
        LD A,(DE) ; ROM $10C8: 1A
        INC DE ; ROM $10C9: 13
        LD (HL),A ; ROM $10CA: 77
        INC HL ; ROM $10CB: 23
        LD A,(DE) ; ROM $10CC: 1A
        INC DE ; ROM $10CD: 13
        LD (HL),A ; ROM $10CE: 77
        RET ; ROM $10CF: C9

; FUNCTION PROCESS_PENDING_ENTITY_LINKS @ $10D0
; Test bit $20 and follow two saved pointers
PROCESS_PENDING_ENTITY_LINKS:
        LD A,(HL) ; ROM $10D0: 7E
        AND $20 ; ROM $10D1: E6 20
        RET Z ; ROM $10D3: C8
        INC HL ; ROM $10D4: 23
        LD BC,$0005 ; ROM $10D5: 01 05 00
        ADD HL,BC ; ROM $10D8: 09
        LD E,(HL) ; ROM $10D9: 5E
        INC HL ; ROM $10DA: 23
        LD D,(HL) ; ROM $10DB: 56
        INC HL ; ROM $10DC: 23
        LD A,E ; ROM $10DD: 7B
        OR D ; ROM $10DE: B2
        RET Z ; ROM $10DF: C8
        PUSH DE ; ROM $10E0: D5
        LD E,(HL) ; ROM $10E1: 5E
        INC HL ; ROM $10E2: 23
        LD D,(HL) ; ROM $10E3: 56
        ADD HL,BC ; ROM $10E4: 09
        EX (SP),HL ; ROM $10E5: E3
        CALL SET_SCREEN_ROW_STRIDE ; ROM $10E6: CD F6 10
        POP HL ; ROM $10E9: E1
        LD E,(HL) ; ROM $10EA: 5E
        INC HL ; ROM $10EB: 23
        LD D,(HL) ; ROM $10EC: 56
        INC HL ; ROM $10ED: 23
        LD A,E ; ROM $10EE: 7B
        OR D ; ROM $10EF: B2
        RET Z ; ROM $10F0: C8
        PUSH DE ; ROM $10F1: D5
        LD E,(HL) ; ROM $10F2: 5E
        INC HL ; ROM $10F3: 23
        LD D,(HL) ; ROM $10F4: 56
        POP HL ; ROM $10F5: E1

; FUNCTION SET_SCREEN_ROW_STRIDE @ $10F6
; Load 32-byte row step into BC
SET_SCREEN_ROW_STRIDE:
        LD BC,$0020 ; ROM $10F6: 01 20 00

; BACKEDGE LOOP LOOP_FRAME_10F9 @ $10F9; branch/call target in native execution
LOOP_FRAME_10F9:
        PUSH HL ; ROM $10F9: E5
        LD A,E ; ROM $10FA: 7B

; BACKEDGE LOOP LOOP_FRAME_10FB @ $10FB; branch/call target in native execution
LOOP_FRAME_10FB:
        LD (HL),$00 ; ROM $10FB: 36 00
        INC HL ; ROM $10FD: 23
        DEC A ; ROM $10FE: 3D
        JP NZ, LOOP_FRAME_10FB ; ROM $10FF: C2 FB 10
        POP HL ; ROM $1102: E1
        ADD HL,BC ; ROM $1103: 09
        DEC D ; ROM $1104: 15
        JP NZ, LOOP_FRAME_10F9 ; ROM $1105: C2 F9 10
        RET ; ROM $1108: C9

; FUNCTION SETUP_ENTITY_FRAME_PARAMETERS @ $1109
; Initialize frame parameters from $2033
SETUP_ENTITY_FRAME_PARAMETERS:
        LD HL,$2033 ; ROM $1109: 21 33 20

; CONTROL-FLOW BLOCK PATH_FRAME_110C @ $110C; branch/call target in native execution
PATH_FRAME_110C:
        LD E,(HL) ; ROM $110C: 5E
        INC HL ; ROM $110D: 23
        LD D,(HL) ; ROM $110E: 56
        INC HL ; ROM $110F: 23
        LD A,D ; ROM $1110: 7A
        OR E ; ROM $1111: B3
        RET Z ; ROM $1112: C8
        PUSH DE ; ROM $1113: D5
        LD A,(HL) ; ROM $1114: 7E
        INC HL ; ROM $1115: 23
        OUT ($01),A ; ROM $1116: D3 01
        LD E,(HL) ; ROM $1118: 5E
        INC HL ; ROM $1119: 23
        LD D,(HL) ; ROM $111A: 56
        INC HL ; ROM $111B: 23
        LD C,(HL) ; ROM $111C: 4E
        INC HL ; ROM $111D: 23
        LD B,(HL) ; ROM $111E: 46
        INC HL ; ROM $111F: 23
        EX (SP),HL ; ROM $1120: E3
        AND $08 ; ROM $1121: E6 08
        CALL Z, SUB_FRAME_1194 ; ROM $1123: CC 94 11
        CALL NZ, SUB_FRAME_11EB ; ROM $1126: C4 EB 11
        POP HL ; ROM $1129: E1
        JP PATH_FRAME_110C ; ROM $112A: C3 0C 11

; FUNCTION UPDATE_ENTITY_RENDER_FLAGS @ $112D
; Test bit $40, clear/mark render flag and update entity
UPDATE_ENTITY_RENDER_FLAGS:
        LD A,(HL) ; ROM $112D: 7E
        AND $40 ; ROM $112E: E6 40
        RET Z ; ROM $1130: C8
        LD A,(HL) ; ROM $1131: 7E
        AND $BF ; ROM $1132: E6 BF
        OR $20 ; ROM $1134: F6 20
        LD (HL),A ; ROM $1136: 77
        AND $08 ; ROM $1137: E6 08
        LD B,A ; ROM $1139: 47
        INC HL ; ROM $113A: 23
        INC HL ; ROM $113B: 23
        LD E,(HL) ; ROM $113C: 5E
        INC HL ; ROM $113D: 23
        LD A,E ; ROM $113E: 7B
        AND $07 ; ROM $113F: E6 07
        DEC B ; ROM $1141: 05
        JP M, PATH_FRAME_1146 ; ROM $1142: FA 46 11
        CPL ; ROM $1145: 2F

; CONTROL-FLOW BLOCK PATH_FRAME_1146 @ $1146; branch/call target in native execution
PATH_FRAME_1146:
        LD ($2035),A ; ROM $1146: 32 35 20
        LD ($203C),A ; ROM $1149: 32 3C 20
        LD D,(HL) ; ROM $114C: 56
        INC HL ; ROM $114D: 23
        CALL SUB_FRAME_11D9 ; ROM $114E: CD D9 11
        EX DE,HL ; ROM $1151: EB
        LD ($2033),HL ; ROM $1152: 22 33 20
        EX DE,HL ; ROM $1155: EB
        PUSH DE ; ROM $1156: D5
        CALL RESOLVE_INDEXED_GRAPHIC_POINTER ; ROM $1157: CD B3 11
        INC HL ; ROM $115A: 23
        INC HL ; ROM $115B: 23
        INC HL ; ROM $115C: 23
        INC HL ; ROM $115D: 23
        PUSH HL ; ROM $115E: E5
        LD HL,$2036 ; ROM $115F: 21 36 20
        CALL WRITE_ENTITY_STATE_RECORD ; ROM $1162: CD 87 11
        POP HL ; ROM $1165: E1
        POP BC ; ROM $1166: C1
        LD E,(HL) ; ROM $1167: 5E
        INC HL ; ROM $1168: 23
        LD A,E ; ROM $1169: 7B
        AND A ; ROM $116A: A7
        RET Z ; ROM $116B: C8
        LD D,$00 ; ROM $116C: 16 00
        LD A,$05 ; ROM $116E: 3E 05
        EX DE,HL ; ROM $1170: EB

; BACKEDGE LOOP LOOP_FRAME_1171 @ $1171; branch/call target in native execution
LOOP_FRAME_1171:
        ADD HL,HL ; ROM $1171: 29
        DEC A ; ROM $1172: 3D
        JP NZ, LOOP_FRAME_1171 ; ROM $1173: C2 71 11
        ADD HL,BC ; ROM $1176: 09
        EX DE,HL ; ROM $1177: EB
        LD A,(HL) ; ROM $1178: 7E
        INC HL ; ROM $1179: 23
        ADD A,E ; ROM $117A: 83
        LD E,A ; ROM $117B: 5F
        EX DE,HL ; ROM $117C: EB
        LD ($203A),HL ; ROM $117D: 22 3A 20
        EX DE,HL ; ROM $1180: EB
        CALL RESOLVE_INDEXED_GRAPHIC_POINTER ; ROM $1181: CD B3 11
        LD HL,$203D ; ROM $1184: 21 3D 20

; FUNCTION WRITE_ENTITY_STATE_RECORD @ $1187
; Store DE and BC words then clear two following bytes
WRITE_ENTITY_STATE_RECORD:
        LD (HL),E ; ROM $1187: 73
        INC HL ; ROM $1188: 23
        LD (HL),D ; ROM $1189: 72
        INC HL ; ROM $118A: 23
        LD (HL),C ; ROM $118B: 71
        INC HL ; ROM $118C: 23
        LD (HL),B ; ROM $118D: 70
        INC HL ; ROM $118E: 23
        XOR A ; ROM $118F: AF
        LD (HL),A ; ROM $1190: 77
        INC HL ; ROM $1191: 23
        LD (HL),A ; ROM $1192: 77
        RET ; ROM $1193: C9

; SUBROUTINE SUB_FRAME_1194 @ $1194; branch/call target in native execution
SUB_FRAME_1194:
        PUSH BC ; ROM $1194: C5
        PUSH HL ; ROM $1195: E5

; BACKEDGE LOOP LOOP_FRAME_1196 @ $1196; branch/call target in native execution
LOOP_FRAME_1196:
        LD A,(DE) ; ROM $1196: 1A
        INC DE ; ROM $1197: 13
        OUT ($02),A ; ROM $1198: D3 02
        IN A,($03) ; ROM $119A: DB 03
        LD (HL),A ; ROM $119C: 77
        INC HL ; ROM $119D: 23
        DEC C ; ROM $119E: 0D
        JP NZ, LOOP_FRAME_1196 ; ROM $119F: C2 96 11
        XOR A ; ROM $11A2: AF
        OUT ($02),A ; ROM $11A3: D3 02
        IN A,($03) ; ROM $11A5: DB 03
        LD (HL),A ; ROM $11A7: 77
        POP HL ; ROM $11A8: E1
        LD BC,$0020 ; ROM $11A9: 01 20 00
        ADD HL,BC ; ROM $11AC: 09
        POP BC ; ROM $11AD: C1
        DEC B ; ROM $11AE: 05
        JP NZ, SUB_FRAME_1194 ; ROM $11AF: C2 94 11
        RET ; ROM $11B2: C9

; FUNCTION RESOLVE_INDEXED_GRAPHIC_POINTER @ $11B3
; Read a pointer from double-indexed ROM table $0301
RESOLVE_INDEXED_GRAPHIC_POINTER:
        LD E,(HL) ; ROM $11B3: 5E
        INC HL ; ROM $11B4: 23
        PUSH HL ; ROM $11B5: E5
        LD D,$00 ; ROM $11B6: 16 00
        LD HL,$0301 ; ROM $11B8: 21 01 03
        ADD HL,DE ; ROM $11BB: 19
        ADD HL,DE ; ROM $11BC: 19
        LD E,(HL) ; ROM $11BD: 5E
        INC HL ; ROM $11BE: 23
        LD D,(HL) ; ROM $11BF: 56
        EX DE,HL ; ROM $11C0: EB
        EX (SP),HL ; ROM $11C1: E3
        LD E,(HL) ; ROM $11C2: 5E
        INC HL ; ROM $11C3: 23
        EX (SP),HL ; ROM $11C4: E3
        LD D,$00 ; ROM $11C5: 16 00
        ADD HL,DE ; ROM $11C7: 19
        ADD HL,DE ; ROM $11C8: 19
        LD E,(HL) ; ROM $11C9: 5E
        INC HL ; ROM $11CA: 23
        LD D,(HL) ; ROM $11CB: 56
        POP HL ; ROM $11CC: E1
        EX DE,HL ; ROM $11CD: EB
        LD C,(HL) ; ROM $11CE: 4E
        INC HL ; ROM $11CF: 23
        LD B,(HL) ; ROM $11D0: 46
        INC HL ; ROM $11D1: 23
        EX DE,HL ; ROM $11D2: EB
        RET ; ROM $11D3: C9

; FUNCTION OUTPUT_CONTROL_PORT_01 @ $11D4
; Write low three E bits to output port $01
OUTPUT_CONTROL_PORT_01:
        LD A,E ; ROM $11D4: 7B
        AND $07 ; ROM $11D5: E6 07
        OUT ($01),A ; ROM $11D7: D3 01

; SUBROUTINE SUB_FRAME_11D9 @ $11D9; branch/call target in native execution
SUB_FRAME_11D9:
        LD B,$03 ; ROM $11D9: 06 03

; BACKEDGE LOOP LOOP_FRAME_11DB @ $11DB; branch/call target in native execution
LOOP_FRAME_11DB:
        XOR A ; ROM $11DB: AF
        LD A,D ; ROM $11DC: 7A
        RRA ; ROM $11DD: 1F
        LD D,A ; ROM $11DE: 57
        LD A,E ; ROM $11DF: 7B
        RRA ; ROM $11E0: 1F
        LD E,A ; ROM $11E1: 5F
        DEC B ; ROM $11E2: 05
        JP NZ, LOOP_FRAME_11DB ; ROM $11E3: C2 DB 11
        LD A,D ; ROM $11E6: 7A
        ADD A,$24 ; ROM $11E7: C6 24
        LD D,A ; ROM $11E9: 57
        RET ; ROM $11EA: C9

; SUBROUTINE SUB_FRAME_11EB @ $11EB; branch/call target in native execution
SUB_FRAME_11EB:
        LD A,C ; ROM $11EB: 79
        ADD A,L ; ROM $11EC: 85
        LD L,A ; ROM $11ED: 6F

; BACKEDGE LOOP LOOP_FRAME_11EE @ $11EE; branch/call target in native execution
LOOP_FRAME_11EE:
        PUSH BC ; ROM $11EE: C5
        PUSH HL ; ROM $11EF: E5

; BACKEDGE LOOP LOOP_FRAME_11F0 @ $11F0; branch/call target in native execution
LOOP_FRAME_11F0:
        LD A,(DE) ; ROM $11F0: 1A
        INC DE ; ROM $11F1: 13
        OUT ($02),A ; ROM $11F2: D3 02
        IN A,($03) ; ROM $11F4: DB 03
        LD (HL),A ; ROM $11F6: 77
        DEC HL ; ROM $11F7: 2B
        DEC C ; ROM $11F8: 0D
        JP NZ, LOOP_FRAME_11F0 ; ROM $11F9: C2 F0 11
        XOR A ; ROM $11FC: AF
        OUT ($02),A ; ROM $11FD: D3 02
        IN A,($03) ; ROM $11FF: DB 03
        LD (HL),A ; ROM $1201: 77
        POP HL ; ROM $1202: E1
        LD BC,$0020 ; ROM $1203: 01 20 00
        ADD HL,BC ; ROM $1206: 09
        POP BC ; ROM $1207: C1
        DEC B ; ROM $1208: 05
        JP NZ, LOOP_FRAME_11EE ; ROM $1209: C2 EE 11
        RET ; ROM $120C: C9

; FUNCTION UPDATE_PHASE_MATCHED_ENTITY @ $120D
; Check phase bits and update a flagged entity
UPDATE_PHASE_MATCHED_ENTITY:
        LD A,($200B) ; ROM $120D: 3A 0B 20
        XOR (HL) ; ROM $1210: AE
        AND $10 ; ROM $1211: E6 10
        RET NZ ; ROM $1213: C0
        LD A,(HL) ; ROM $1214: 7E
        AND $40 ; ROM $1215: E6 40
        RET Z ; ROM $1217: C8
        LD A,(HL) ; ROM $1218: 7E
        OR $20 ; ROM $1219: F6 20
        LD (HL),A ; ROM $121B: 77
        INC HL ; ROM $121C: 23
        INC HL ; ROM $121D: 23
        LD E,(HL) ; ROM $121E: 5E
        INC HL ; ROM $121F: 23
        INC HL ; ROM $1220: 23
        LD D,(HL) ; ROM $1221: 56
        INC HL ; ROM $1222: 23
        CALL OUTPUT_CONTROL_PORT_01 ; ROM $1223: CD D4 11
        LD (HL),E ; ROM $1226: 73
        INC HL ; ROM $1227: 23
        LD (HL),D ; ROM $1228: 72
        INC HL ; ROM $1229: 23
        EX DE,HL ; ROM $122A: EB
        CALL SAMPLE_MUX_AND_MERGE_STATE ; ROM $122B: CD 32 12
        LD BC,$001F ; ROM $122E: 01 1F 00
        ADD HL,BC ; ROM $1231: 09

; FUNCTION SAMPLE_MUX_AND_MERGE_STATE @ $1232
; Select input multiplexers using OUT $02 and IN $03
SAMPLE_MUX_AND_MERGE_STATE:
        LD A,(HL) ; ROM $1232: 7E
        LD (DE),A ; ROM $1233: 12
        INC DE ; ROM $1234: 13
        LD A,$03 ; ROM $1235: 3E 03
        OUT ($02),A ; ROM $1237: D3 02
        IN A,($03) ; ROM $1239: DB 03
        OR (HL) ; ROM $123B: B6
        LD (HL),A ; ROM $123C: 77
        INC HL ; ROM $123D: 23
        LD A,(HL) ; ROM $123E: 7E
        LD (DE),A ; ROM $123F: 12
        INC DE ; ROM $1240: 13
        XOR A ; ROM $1241: AF
        OUT ($02),A ; ROM $1242: D3 02
        IN A,($03) ; ROM $1244: DB 03
        OR (HL) ; ROM $1246: B6
        LD (HL),A ; ROM $1247: 77
        RET ; ROM $1248: C9

; FUNCTION WORD_RESET_NATIVE @ $1249 | original ROM
WORD_RESET_NATIVE:
; OPCODE $08 | 0 inline payload bytes | Reset native register/stack state, not a TERSE stack operation
        DI ; ROM $1249: F3
        POP HL ; ROM $124A: E1
        LD BC,$0000 ; ROM $124B: 01 00 00
        LD DE,$0000 ; ROM $124E: 11 00 00
        LD SP,$4020 ; ROM $1251: 31 20 40
        LD A,$10 ; ROM $1254: 3E 10

; BACKEDGE LOOP RESET_STACK_FILL_LOOP @ $1256; branch/call target in native execution
RESET_STACK_FILL_LOOP:
        PUSH BC ; ROM $1256: C5
        INC DE ; ROM $1257: 13
        CP D ; ROM $1258: BA
        JP NZ, RESET_STACK_FILL_LOOP ; ROM $1259: C2 56 12
        LD SP,$2400 ; ROM $125C: 31 00 24
        JP (HL) ; ROM $125F: E9

; FUNCTION PROCESS_SIGNED_ENTITY_STATE @ $1260
; Test entity sign and configure movement vectors
PROCESS_SIGNED_ENTITY_STATE:
        LD A,(HL) ; ROM $1260: 7E
        AND A ; ROM $1261: A7
        RET P ; ROM $1262: F0
        AND $04 ; ROM $1263: E6 04
        LD BC,$0000 ; ROM $1265: 01 00 00
        LD DE,$FC04 ; ROM $1268: 11 04 FC
        JP Z, PATH_GAME_1271 ; ROM $126B: CA 71 12
        LD DE,$FA06 ; ROM $126E: 11 06 FA

; CONTROL-FLOW BLOCK PATH_GAME_1271 @ $1271; branch/call target in native execution
PATH_GAME_1271:
        INC HL ; ROM $1271: 23
        LD A,(HL) ; ROM $1272: 7E
        AND $0F ; ROM $1273: E6 0F
        JP Z, PATH_GAME_12A9 ; ROM $1275: CA A9 12
        RRA ; ROM $1278: 1F
        JP NC, PATH_GAME_127D ; ROM $1279: D2 7D 12
        LD B,D ; ROM $127C: 42

; CONTROL-FLOW BLOCK PATH_GAME_127D @ $127D; branch/call target in native execution
PATH_GAME_127D:
        RRA ; ROM $127D: 1F
        JP NC, PATH_GAME_1282 ; ROM $127E: D2 82 12
        LD B,E ; ROM $1281: 43

; CONTROL-FLOW BLOCK PATH_GAME_1282 @ $1282; branch/call target in native execution
PATH_GAME_1282:
        RRA ; ROM $1282: 1F
        JP NC, PATH_GAME_1287 ; ROM $1283: D2 87 12
        LD C,D ; ROM $1286: 4A

; CONTROL-FLOW BLOCK PATH_GAME_1287 @ $1287; branch/call target in native execution
PATH_GAME_1287:
        RRA ; ROM $1287: 1F
        JP NC, PATH_GAME_128C ; ROM $1288: D2 8C 12
        LD C,E ; ROM $128B: 4B

; CONTROL-FLOW BLOCK PATH_GAME_128C @ $128C; branch/call target in native execution
PATH_GAME_128C:
        LD A,C ; ROM $128C: 79
        LD C,$00 ; ROM $128D: 0E 00
        INC HL ; ROM $128F: 23
        AND A ; ROM $1290: A7
        CALL NZ, SUB_GAME_12D0 ; ROM $1291: C4 D0 12
        INC HL ; ROM $1294: 23
        LD A,B ; ROM $1295: 78
        AND A ; ROM $1296: A7
        CALL NZ, SUB_GAME_12C6 ; ROM $1297: C4 C6 12
        DEC HL ; ROM $129A: 2B
        DEC HL ; ROM $129B: 2B
        LD A,C ; ROM $129C: 79
        AND A ; ROM $129D: A7
        JP Z, PATH_GAME_12A9 ; ROM $129E: CA A9 12
        DEC HL ; ROM $12A1: 2B

; BACKEDGE LOOP LOOP_GAME_12A2 @ $12A2; branch/call target in native execution
LOOP_GAME_12A2:
        LD A,(HL) ; ROM $12A2: 7E
        AND $ED ; ROM $12A3: E6 ED
        OR $60 ; ROM $12A5: F6 60
        LD (HL),A ; ROM $12A7: 77
        RET ; ROM $12A8: C9

; CONTROL-FLOW BLOCK PATH_GAME_12A9 @ $12A9; branch/call target in native execution
PATH_GAME_12A9:
        DEC HL ; ROM $12A9: 2B
        LD A,(HL) ; ROM $12AA: 7E
        AND $02 ; ROM $12AB: E6 02
        JP NZ, LOOP_GAME_12A2 ; ROM $12AD: C2 A2 12
        LD D,H ; ROM $12B0: 54
        LD E,L ; ROM $12B1: 5D
        LD BC,$000C ; ROM $12B2: 01 0C 00
        ADD HL,BC ; ROM $12B5: 09
        LD A,(HL) ; ROM $12B6: 7E
        CP $08 ; ROM $12B7: FE 08
        RET Z ; ROM $12B9: C8
        LD (HL),$08 ; ROM $12BA: 36 08
        EX DE,HL ; ROM $12BC: EB
        LD A,(HL) ; ROM $12BD: 7E
        AND $10 ; ROM $12BE: E6 10
        RET NZ ; ROM $12C0: C0
        LD A,(HL) ; ROM $12C1: 7E
        OR $70 ; ROM $12C2: F6 70
        LD (HL),A ; ROM $12C4: 77
        RET ; ROM $12C5: C9

; SUBROUTINE SUB_GAME_12C6 @ $12C6; branch/call target in native execution
SUB_GAME_12C6:
        ADD A,(HL) ; ROM $12C6: 86
        CP $11 ; ROM $12C7: FE 11
        RET C ; ROM $12C9: D8
        CP $B4 ; ROM $12CA: FE B4
        RET NC ; ROM $12CC: D0
        LD (HL),A ; ROM $12CD: 77
        INC C ; ROM $12CE: 0C
        RET ; ROM $12CF: C9

; SUBROUTINE SUB_GAME_12D0 @ $12D0; branch/call target in native execution
SUB_GAME_12D0:
        ADD A,(HL) ; ROM $12D0: 86
        PUSH HL ; ROM $12D1: E5
        PUSH AF ; ROM $12D2: F5
        INC HL ; ROM $12D3: 23
        INC HL ; ROM $12D4: 23
        INC HL ; ROM $12D5: 23
        LD E,(HL) ; ROM $12D6: 5E
        LD D,$00 ; ROM $12D7: 16 00
        LD A,L ; ROM $12D9: 7D
        CP $60 ; ROM $12DA: FE 60
        LD HL,$1A60 ; ROM $12DC: 21 60 1A
        JP Z, PATH_GAME_12E5 ; ROM $12DF: CA E5 12
        LD HL,$1A6A ; ROM $12E2: 21 6A 1A

; CONTROL-FLOW BLOCK PATH_GAME_12E5 @ $12E5; branch/call target in native execution
PATH_GAME_12E5:
        ADD HL,DE ; ROM $12E5: 19
        ADD HL,DE ; ROM $12E6: 19
        LD E,(HL) ; ROM $12E7: 5E
        INC HL ; ROM $12E8: 23
        LD D,(HL) ; ROM $12E9: 56
        POP AF ; ROM $12EA: F1
        POP HL ; ROM $12EB: E1
        CP E ; ROM $12EC: BB
        RET C ; ROM $12ED: D8
        CP D ; ROM $12EE: BA
        RET NC ; ROM $12EF: D0
        LD (HL),A ; ROM $12F0: 77
        INC C ; ROM $12F1: 0C
        RET ; ROM $12F2: C9

; FUNCTION UPDATE_PLAYER_ENTITY_STATE @ $12F3
; Update player-related entity and lookup values
UPDATE_PLAYER_ENTITY_STATE:
        LD HL,$205B ; ROM $12F3: 21 5B 20
        LD A,(HL) ; ROM $12F6: 7E
        AND A ; ROM $12F7: A7
        JP P, PATH_GAME_1310 ; ROM $12F8: F2 10 13
        CALL ACCESS_GAME_PARAMETER_RECORD ; ROM $12FB: CD 39 13
        LD DE,$1A46 ; ROM $12FE: 11 46 1A
        LD A,($205C) ; ROM $1301: 3A 5C 20
        CALL DECODE_UPPER_STATUS_NIBBLE ; ROM $1304: CD 50 13
        LD HL,$1998 ; ROM $1307: 21 98 19
        CALL LOOKUP_WORD_POINTER_BY_INDEX ; ROM $130A: CD 99 13
        LD ($2065),HL ; ROM $130D: 22 65 20

; CONTROL-FLOW BLOCK PATH_GAME_1310 @ $1310; branch/call target in native execution
PATH_GAME_1310:
        LD HL,$206D ; ROM $1310: 21 6D 20
        LD A,(HL) ; ROM $1313: 7E
        AND A ; ROM $1314: A7
        JP P, PATH_GAME_132D ; ROM $1315: F2 2D 13
        CALL ACCESS_GAME_PARAMETER_RECORD ; ROM $1318: CD 39 13
        LD DE,$1A53 ; ROM $131B: 11 53 1A
        LD A,($206E) ; ROM $131E: 3A 6E 20
        CALL DECODE_UPPER_STATUS_NIBBLE ; ROM $1321: CD 50 13
        LD HL,$19A4 ; ROM $1324: 21 A4 19
        CALL LOOKUP_WORD_POINTER_BY_INDEX ; ROM $1327: CD 99 13
        LD ($2077),HL ; ROM $132A: 22 77 20

; CONTROL-FLOW BLOCK PATH_GAME_132D @ $132D; branch/call target in native execution
PATH_GAME_132D:
        LD HL,$207F ; ROM $132D: 21 7F 20
        LD A,(HL) ; ROM $1330: 7E
        AND A ; ROM $1331: A7
        RET P ; ROM $1332: F0
        CALL ACCESS_GAME_PARAMETER_RECORD ; ROM $1333: CD 39 13
        INC HL ; ROM $1336: 23
        LD (HL),C ; ROM $1337: 71
        RET ; ROM $1338: C9

; FUNCTION ACCESS_GAME_PARAMETER_RECORD @ $1339
; Advance pointer, save RAM $2050 and inspect ROM parameter table
ACCESS_GAME_PARAMETER_RECORD:
        INC HL ; ROM $1339: 23
        INC HL ; ROM $133A: 23
        LD ($2050),HL ; ROM $133B: 22 50 20
        INC HL ; ROM $133E: 23
        LD A,(HL) ; ROM $133F: 7E
        INC HL ; ROM $1340: 23
        EX DE,HL ; ROM $1341: EB
        LD HL,$1973 ; ROM $1342: 21 73 19
        LD BC,$00FF ; ROM $1345: 01 FF 00

; BACKEDGE LOOP LOOP_GAME_1348 @ $1348; branch/call target in native execution
LOOP_GAME_1348:
        INC C ; ROM $1348: 0C
        CP (HL) ; ROM $1349: BE
        INC HL ; ROM $134A: 23
        JP C, LOOP_GAME_1348 ; ROM $134B: DA 48 13
        EX DE,HL ; ROM $134E: EB
        RET ; ROM $134F: C9

; FUNCTION DECODE_UPPER_STATUS_NIBBLE @ $1350
; Rotate upper nibble into low nibble for parameter lookup
DECODE_UPPER_STATUS_NIBBLE:
        RRA ; ROM $1350: 1F
        RRA ; ROM $1351: 1F
        RRA ; ROM $1352: 1F
        RRA ; ROM $1353: 1F
        AND $0F ; ROM $1354: E6 0F
        JP NZ, PATH_GAME_135B ; ROM $1356: C2 5B 13
        LD A,$01 ; ROM $1359: 3E 01

; CONTROL-FLOW BLOCK PATH_GAME_135B @ $135B; branch/call target in native execution
PATH_GAME_135B:
        LD (HL),A ; ROM $135B: 77
        INC HL ; ROM $135C: 23
        PUSH AF ; ROM $135D: F5
        PUSH HL ; ROM $135E: E5
        LD B,(HL) ; ROM $135F: 46
        LD (HL),C ; ROM $1360: 71
        CALL READ_GAME_STATE_PARAMETER ; ROM $1361: CD 7A 13
        POP HL ; ROM $1364: E1
        POP AF ; ROM $1365: F1
        LD DE,$0008 ; ROM $1366: 11 08 00
        LD B,D ; ROM $1369: 42
        ADD HL,DE ; ROM $136A: 19
        LD (HL),C ; ROM $136B: 71
        CP $0B ; ROM $136C: FE 0B
        JP M, PATH_GAME_1373 ; ROM $136E: FA 73 13
        LD C,$05 ; ROM $1371: 0E 05

; CONTROL-FLOW BLOCK PATH_GAME_1373 @ $1373; branch/call target in native execution
PATH_GAME_1373:
        DEC HL ; ROM $1373: 2B
        LD A,(HL) ; ROM $1374: 7E
        AND A ; ROM $1375: A7
        RET NZ ; ROM $1376: C0
        LD (HL),$08 ; ROM $1377: 36 08
        RET ; ROM $1379: C9

; FUNCTION READ_GAME_STATE_PARAMETER @ $137A
; Start lookup in state table at $1A2C
READ_GAME_STATE_PARAMETER:
        LD HL,$1A2C ; ROM $137A: 21 2C 1A

; BACKEDGE LOOP LOOP_GAME_137D @ $137D; branch/call target in native execution
LOOP_GAME_137D:
        LD A,B ; ROM $137D: 78
        CP (HL) ; ROM $137E: BE
        JP NZ, PATH_GAME_138F ; ROM $137F: C2 8F 13
        INC HL ; ROM $1382: 23
        LD A,C ; ROM $1383: 79
        CP (HL) ; ROM $1384: BE
        JP NZ, PATH_GAME_1390 ; ROM $1385: C2 90 13
        LD A,(DE) ; ROM $1388: 1A
        LD HL,($2050) ; ROM $1389: 2A 50 20
        ADD A,(HL) ; ROM $138C: 86
        LD (HL),A ; ROM $138D: 77
        RET ; ROM $138E: C9

; CONTROL-FLOW BLOCK PATH_GAME_138F @ $138F; branch/call target in native execution
PATH_GAME_138F:
        INC HL ; ROM $138F: 23

; CONTROL-FLOW BLOCK PATH_GAME_1390 @ $1390; branch/call target in native execution
PATH_GAME_1390:
        INC HL ; ROM $1390: 23
        INC DE ; ROM $1391: 13
        LD A,L ; ROM $1392: 7D
        CP $06 ; ROM $1393: FE 06
        JP NZ, LOOP_GAME_137D ; ROM $1395: C2 7D 13
        RET ; ROM $1398: C9

; FUNCTION LOOKUP_WORD_POINTER_BY_INDEX @ $1399
; Read a little-endian pointer at HL + 2*BC
LOOKUP_WORD_POINTER_BY_INDEX:
        ADD HL,BC ; ROM $1399: 09
        ADD HL,BC ; ROM $139A: 09
        LD E,(HL) ; ROM $139B: 5E
        INC HL ; ROM $139C: 23
        LD D,(HL) ; ROM $139D: 56
        EX DE,HL ; ROM $139E: EB
        RET ; ROM $139F: C9

; FUNCTION PROCESS_ENTITY_RECORD_SET @ $13A0
; Visit entity records beginning at $2091 and $209C
PROCESS_ENTITY_RECORD_SET:
        LD A,($2043) ; ROM $13A0: 3A 43 20
        AND A ; ROM $13A3: A7
        RET NZ ; ROM $13A4: C0
        LD HL,$2091 ; ROM $13A5: 21 91 20
        CALL UPDATE_FIRST_ACTIVE_ENTITY ; ROM $13A8: CD BD 13
        LD HL,$209C ; ROM $13AB: 21 9C 20
        CALL UPDATE_FIRST_ACTIVE_ENTITY ; ROM $13AE: CD BD 13
        LD HL,$20A7 ; ROM $13B1: 21 A7 20
        CALL UPDATE_SECOND_ACTIVE_ENTITY ; ROM $13B4: CD F0 13
        LD HL,$20B2 ; ROM $13B7: 21 B2 20
        JP UPDATE_SECOND_ACTIVE_ENTITY ; ROM $13BA: C3 F0 13

; FUNCTION UPDATE_FIRST_ACTIVE_ENTITY @ $13BD
; Update entity at RAM record $2091 and related score state
UPDATE_FIRST_ACTIVE_ENTITY:
        LD A,(HL) ; ROM $13BD: 7E
        AND A ; ROM $13BE: A7
        RET P ; ROM $13BF: F0
        CALL TEST_ENTITY_MOTION_FIELDS ; ROM $13C0: CD 95 14
        RET Z ; ROM $13C3: C8
        CALL DECODE_ENTITY_ACTION_INDEX ; ROM $13C4: CD 6C 14
        CP $07 ; ROM $13C7: FE 07
        RET M ; ROM $13C9: F8
        CALL CLEAR_ENTITY_FLAGS_AND_MOTION ; ROM $13CA: CD 5A 14
        CP $0A ; ROM $13CD: FE 0A
        RET M ; ROM $13CF: F8
        SUB $09 ; ROM $13D0: D6 09
        LD HL,$1990 ; ROM $13D2: 21 90 19
        CP $04 ; ROM $13D5: FE 04
        JP M, LOOP_GAME_14A0 ; ROM $13D7: FA A0 14
        LD HL,$206E ; ROM $13DA: 21 6E 20
        LD A,$30 ; ROM $13DD: 3E 30
        LD (HL),A ; ROM $13DF: 77
        LD ($205C),A ; ROM $13E0: 32 5C 20
        INC HL ; ROM $13E3: 23
        LD A,(HL) ; ROM $13E4: 7E
        CP $DE ; ROM $13E5: FE DE
        JP C, PATH_GAME_13EC ; ROM $13E7: DA EC 13
        LD (HL),$DE ; ROM $13EA: 36 DE

; CONTROL-FLOW BLOCK PATH_GAME_13EC @ $13EC; branch/call target in native execution
PATH_GAME_13EC:
        XOR A ; ROM $13EC: AF
        JP PATH_GAME_141F ; ROM $13ED: C3 1F 14

; FUNCTION UPDATE_SECOND_ACTIVE_ENTITY @ $13F0
; Update entity at RAM record $209C and related score state
UPDATE_SECOND_ACTIVE_ENTITY:
        LD A,(HL) ; ROM $13F0: 7E
        AND A ; ROM $13F1: A7
        RET P ; ROM $13F2: F0
        CALL TEST_ENTITY_MOTION_FIELDS ; ROM $13F3: CD 95 14
        RET Z ; ROM $13F6: C8
        CALL DECODE_ENTITY_ACTION_INDEX ; ROM $13F7: CD 6C 14
        CP $0A ; ROM $13FA: FE 0A
        RET P ; ROM $13FC: F0
        CALL CLEAR_ENTITY_FLAGS_AND_MOTION ; ROM $13FD: CD 5A 14
        CP $07 ; ROM $1400: FE 07
        RET P ; ROM $1402: F0
        SUB $03 ; ROM $1403: D6 03
        CP $01 ; ROM $1405: FE 01
        LD HL,$198A ; ROM $1407: 21 8A 19
        JP P, LOOP_GAME_14A0 ; ROM $140A: F2 A0 14
        LD HL,$205C ; ROM $140D: 21 5C 20
        LD A,$30 ; ROM $1410: 3E 30
        LD (HL),A ; ROM $1412: 77
        LD ($206E),A ; ROM $1413: 32 6E 20
        INC HL ; ROM $1416: 23
        LD A,(HL) ; ROM $1417: 7E
        CP $30 ; ROM $1418: FE 30
        JP C, PATH_GAME_141F ; ROM $141A: DA 1F 14
        LD (HL),$30 ; ROM $141D: 36 30

; CONTROL-FLOW BLOCK PATH_GAME_141F @ $141F; branch/call target in native execution
PATH_GAME_141F:
        LD ($2055),A ; ROM $141F: 32 55 20
        XOR A ; ROM $1422: AF
        LD ($2025),A ; ROM $1423: 32 25 20
        LD ($2027),A ; ROM $1426: 32 27 20
        LD ($2028),A ; ROM $1429: 32 28 20
        LD ($2057),A ; ROM $142C: 32 57 20
        LD ($2058),A ; ROM $142F: 32 58 20
        LD ($2022),A ; ROM $1432: 32 22 20
        INC A ; ROM $1435: 3C
        LD ($2049),A ; ROM $1436: 32 49 20
        LD ($2045),A ; ROM $1439: 32 45 20
        LD ($2024),A ; ROM $143C: 32 24 20
        LD ($2043),A ; ROM $143F: 32 43 20
        LD A,($200A) ; ROM $1442: 3A 0A 20
        AND A ; ROM $1445: A7
        RET Z ; ROM $1446: C8
        LD A,$04 ; ROM $1447: 3E 04
        LD ($2026),A ; ROM $1449: 32 26 20
        LD A,($2055) ; ROM $144C: 3A 55 20
        AND A ; ROM $144F: A7
        LD A,$48 ; ROM $1450: 3E 48
        JP Z, PATH_GAME_1457 ; ROM $1452: CA 57 14
        LD A,$88 ; ROM $1455: 3E 88

; CONTROL-FLOW BLOCK PATH_GAME_1457 @ $1457; branch/call target in native execution
PATH_GAME_1457:
        OUT ($03),A ; ROM $1457: D3 03
        RET ; ROM $1459: C9

; FUNCTION CLEAR_ENTITY_FLAGS_AND_MOTION @ $145A
; Clear bit six and four motion/state bytes in entity record
CLEAR_ENTITY_FLAGS_AND_MOTION:
        LD A,(HL) ; ROM $145A: 7E
        AND $BF ; ROM $145B: E6 BF
        LD (HL),A ; ROM $145D: 77
        LD DE,$0007 ; ROM $145E: 11 07 00
        ADD HL,DE ; ROM $1461: 19
        XOR A ; ROM $1462: AF
        LD (HL),A ; ROM $1463: 77
        INC HL ; ROM $1464: 23
        LD (HL),A ; ROM $1465: 77
        INC HL ; ROM $1466: 23
        LD (HL),A ; ROM $1467: 77
        INC HL ; ROM $1468: 23
        LD (HL),A ; ROM $1469: 77
        LD A,B ; ROM $146A: 78
        RET ; ROM $146B: C9

; FUNCTION DECODE_ENTITY_ACTION_INDEX @ $146C
; Resolve action byte through table at $1981
DECODE_ENTITY_ACTION_INDEX:
        PUSH HL ; ROM $146C: E5
        INC HL ; ROM $146D: 23
        INC HL ; ROM $146E: 23
        LD A,(HL) ; ROM $146F: 7E
        PUSH HL ; ROM $1470: E5
        LD HL,$1981 ; ROM $1471: 21 81 19
        LD B,$01 ; ROM $1474: 06 01

; BACKEDGE LOOP LOOP_GAME_1476 @ $1476; branch/call target in native execution
LOOP_GAME_1476:
        INC B ; ROM $1476: 04
        INC B ; ROM $1477: 04
        INC B ; ROM $1478: 04
        CP (HL) ; ROM $1479: BE
        INC HL ; ROM $147A: 23
        JP NC, LOOP_GAME_1476 ; ROM $147B: D2 76 14
        POP HL ; ROM $147E: E1
        INC HL ; ROM $147F: 23
        INC HL ; ROM $1480: 23
        LD A,(HL) ; ROM $1481: 7E
        LD HL,$1985 ; ROM $1482: 21 85 19
        LD DE,$1988 ; ROM $1485: 11 88 19

; BACKEDGE LOOP LOOP_GAME_1488 @ $1488; branch/call target in native execution
LOOP_GAME_1488:
        DEC B ; ROM $1488: 05
        INC DE ; ROM $1489: 13
        INC HL ; ROM $148A: 23
        CP (HL) ; ROM $148B: BE
        JP C, LOOP_GAME_1488 ; ROM $148C: DA 88 14
        EX DE,HL ; ROM $148F: EB
        SUB (HL) ; ROM $1490: 96
        LD C,A ; ROM $1491: 4F
        LD A,B ; ROM $1492: 78
        POP HL ; ROM $1493: E1
        RET ; ROM $1494: C9

; FUNCTION TEST_ENTITY_MOTION_FIELDS @ $1495
; OR bytes at entity offsets +7 and +9
TEST_ENTITY_MOTION_FIELDS:
        PUSH HL ; ROM $1495: E5
        LD DE,$0007 ; ROM $1496: 11 07 00
        ADD HL,DE ; ROM $1499: 19
        LD A,(HL) ; ROM $149A: 7E
        INC HL ; ROM $149B: 23
        INC HL ; ROM $149C: 23
        OR (HL) ; ROM $149D: B6
        POP HL ; ROM $149E: E1
        RET ; ROM $149F: C9

; BACKEDGE LOOP LOOP_GAME_14A0 @ $14A0; branch/call target in native execution
LOOP_GAME_14A0:
        INC HL ; ROM $14A0: 23
        INC HL ; ROM $14A1: 23
        DEC A ; ROM $14A2: 3D
        JP NZ, LOOP_GAME_14A0 ; ROM $14A3: C2 A0 14
        LD E,(HL) ; ROM $14A6: 5E
        INC HL ; ROM $14A7: 23
        LD D,(HL) ; ROM $14A8: 56
        LD L,$01 ; ROM $14A9: 2E 01
        LD H,C ; ROM $14AB: 61
        EX DE,HL ; ROM $14AC: EB
        JP SET_SCREEN_ROW_STRIDE ; ROM $14AD: C3 F6 10

; FUNCTION SCAN_PLAYFIELD_ENTITIES @ $14B0
; Begin scan over entity records from $2086
SCAN_PLAYFIELD_ENTITIES:
        LD HL,$2086 ; ROM $14B0: 21 86 20

; BACKEDGE LOOP LOOP_GAME_14B3 @ $14B3; branch/call target in native execution
LOOP_GAME_14B3:
        LD DE,$000B ; ROM $14B3: 11 0B 00
        ADD HL,DE ; ROM $14B6: 19
        PUSH HL ; ROM $14B7: E5
        CALL TEST_ENTITY_SCREEN_LIMITS ; ROM $14B8: CD C3 14
        POP HL ; ROM $14BB: E1
        LD A,L ; ROM $14BC: 7D
        CP $B2 ; ROM $14BD: FE B2
        JP NZ, LOOP_GAME_14B3 ; ROM $14BF: C2 B3 14
        RET ; ROM $14C2: C9

; FUNCTION TEST_ENTITY_SCREEN_LIMITS @ $14C3
; Test entity coordinates against screen bounds
TEST_ENTITY_SCREEN_LIMITS:
        LD A,(HL) ; ROM $14C3: 7E
        AND A ; ROM $14C4: A7
        RET P ; ROM $14C5: F0
        INC HL ; ROM $14C6: 23
        INC HL ; ROM $14C7: 23
        LD A,(HL) ; ROM $14C8: 7E
        CP $08 ; ROM $14C9: FE 08
        JP C, PATH_GAME_14E4 ; ROM $14CB: DA E4 14
        CP $F8 ; ROM $14CE: FE F8
        JP NC, PATH_GAME_14E4 ; ROM $14D0: D2 E4 14
        INC HL ; ROM $14D3: 23
        INC HL ; ROM $14D4: 23
        LD A,(HL) ; ROM $14D5: 7E
        CP $10 ; ROM $14D6: FE 10
        JP C, PATH_GAME_14DE ; ROM $14D8: DA DE 14
        CP $CC ; ROM $14DB: FE CC
        RET C ; ROM $14DD: D8

; CONTROL-FLOW BLOCK PATH_GAME_14DE @ $14DE; branch/call target in native execution
PATH_GAME_14DE:
        DEC HL ; ROM $14DE: 2B
        LD A,(HL) ; ROM $14DF: 7E
        CPL ; ROM $14E0: 2F
        INC A ; ROM $14E1: 3C
        LD (HL),A ; ROM $14E2: 77
        RET ; ROM $14E3: C9

; CONTROL-FLOW BLOCK PATH_GAME_14E4 @ $14E4; branch/call target in native execution
PATH_GAME_14E4:
        DEC HL ; ROM $14E4: 2B
        DEC HL ; ROM $14E5: 2B
        LD A,(HL) ; ROM $14E6: 7E
        AND $BF ; ROM $14E7: E6 BF
        LD (HL),A ; ROM $14E9: 77
        RET ; ROM $14EA: C9

; FUNCTION CHECK_DUAL_PLAYER_EVENTS @ $14EB
; Handle event records at $206D and $205B
CHECK_DUAL_PLAYER_EVENTS:
        LD HL,$206D ; ROM $14EB: 21 6D 20
        LD DE,$200D ; ROM $14EE: 11 0D 20
        CALL HANDLE_ENTITY_EVENT_FLAG ; ROM $14F1: CD FA 14
        LD HL,$205B ; ROM $14F4: 21 5B 20
        LD DE,$200E ; ROM $14F7: 11 0E 20

; FUNCTION HANDLE_ENTITY_EVENT_FLAG @ $14FA
; Process active event flag in entity record and update $2022
HANDLE_ENTITY_EVENT_FLAG:
        LD A,(HL) ; ROM $14FA: 7E
        AND A ; ROM $14FB: A7
        RET P ; ROM $14FC: F0
        AND $01 ; ROM $14FD: E6 01
        RET Z ; ROM $14FF: C8
        INC HL ; ROM $1500: 23
        INC HL ; ROM $1501: 23
        INC HL ; ROM $1502: 23
        LD A,(HL) ; ROM $1503: 7E
        CP $17 ; ROM $1504: FE 17
        RET NC ; ROM $1506: D0
        XOR A ; ROM $1507: AF
        LD ($2045),A ; ROM $1508: 32 45 20
        DEC HL ; ROM $150B: 2B
        DEC HL ; ROM $150C: 2B
        LD A,(HL) ; ROM $150D: 7E
        AND $0F ; ROM $150E: E6 0F
        OR $E0 ; ROM $1510: F6 E0
        LD (HL),A ; ROM $1512: 77
        DEC HL ; ROM $1513: 2B
        LD A,(HL) ; ROM $1514: 7E
        AND $FE ; ROM $1515: E6 FE
        LD (HL),A ; ROM $1517: 77
        LD A,$02 ; ROM $1518: 3E 02
        LD ($2022),A ; ROM $151A: 32 22 20
        LD A,($200A) ; ROM $151D: 3A 0A 20
        AND A ; ROM $1520: A7
        RET Z ; ROM $1521: C8
        LD A,(DE) ; ROM $1522: 1A
        INC A ; ROM $1523: 3C
        DAA ; ROM $1524: 27
        LD (DE),A ; ROM $1525: 12
        JP WORD_RENDER ; ROM $1526: C3 24 1C

; SUBROUTINE SUB_GAME_1529 @ $1529; branch/call target in native execution
SUB_GAME_1529:
        LD A,($2009) ; ROM $1529: 3A 09 20

; BACKEDGE LOOP LOOP_GAME_152C @ $152C; branch/call target in native execution
LOOP_GAME_152C:
        SUB $05 ; ROM $152C: D6 05
        RET M ; ROM $152E: F8
        JP NZ, LOOP_GAME_152C ; ROM $152F: C2 2C 15
        LD HL,($204C) ; ROM $1532: 2A 4C 20
        LD A,L ; ROM $1535: 7D
        CP $20 ; ROM $1536: FE 20
        JP NC, PATH_GAME_153E ; ROM $1538: D2 3E 15
        LD HL,$1A23 ; ROM $153B: 21 23 1A

; CONTROL-FLOW BLOCK PATH_GAME_153E @ $153E; branch/call target in native execution
PATH_GAME_153E:
        LD B,(HL) ; ROM $153E: 46
        DEC HL ; ROM $153F: 2B
        LD ($204C),HL ; ROM $1540: 22 4C 20
        LD A,($205C) ; ROM $1543: 3A 5C 20
        AND $0F ; ROM $1546: E6 0F
        JP Z, PATH_GAME_154F ; ROM $1548: CA 4F 15
        LD A,B ; ROM $154B: 78
        LD ($2067),A ; ROM $154C: 32 67 20

; CONTROL-FLOW BLOCK PATH_GAME_154F @ $154F; branch/call target in native execution
PATH_GAME_154F:
        LD A,($206E) ; ROM $154F: 3A 6E 20
        AND $0F ; ROM $1552: E6 0F
        RET Z ; ROM $1554: C8
        LD A,B ; ROM $1555: 78
        LD ($2079),A ; ROM $1556: 32 79 20
        RET ; ROM $1559: C9

; FUNCTION POLL_PLAYER_INPUTS @ $155A | Poll two controller ports, testing input state
POLL_PLAYER_INPUTS:
        LD A,($2057) ; ROM $155A: 3A 57 20
        AND A ; ROM $155D: A7
        JP Z, PATH_INPUT_1570 ; ROM $155E: CA 70 15
        IN A,($00) ; ROM $1561: DB 00
        LD B,A ; ROM $1563: 47
        IN A,($00) ; ROM $1564: DB 00
        LD HL,$2020 ; ROM $1566: 21 20 20
        LD DE,$19B0 ; ROM $1569: 11 B0 19
        CP B ; ROM $156C: B8
        CALL Z,$1582 ; ROM $156D: CC 82 15

; CONTROL-FLOW BLOCK PATH_INPUT_1570 @ $1570; branch/call target in native execution
PATH_INPUT_1570:
        LD A,($2058) ; ROM $1570: 3A 58 20
        AND A ; ROM $1573: A7
        RET Z ; ROM $1574: C8
        IN A,($01) ; ROM $1575: DB 01
        LD B,A ; ROM $1577: 47
        IN A,($01) ; ROM $1578: DB 01
        LD HL,$2021 ; ROM $157A: 21 21 20
        LD DE,$19C0 ; ROM $157D: 11 C0 19
        CP B ; ROM $1580: B8
        RET NZ ; ROM $1581: C0

; FUNCTION DECODE_INPUT_TRANSITIONS @ $1582 | Decode changed controller bits using input mask table
DECODE_INPUT_TRANSITIONS:
        PUSH HL ; ROM $1582: E5
        CPL ; ROM $1583: 2F
        PUSH AF ; ROM $1584: F5
        RRCA ; ROM $1585: 0F
        RRCA ; ROM $1586: 0F
        RRCA ; ROM $1587: 0F
        RRCA ; ROM $1588: 0F
        AND $07 ; ROM $1589: E6 07
        LD C,A ; ROM $158B: 4F
        LD B,$00 ; ROM $158C: 06 00
        LD HL,$15B4 ; ROM $158E: 21 B4 15
        ADD HL,BC ; ROM $1591: 09
        POP AF ; ROM $1592: F1
        AND $8F ; ROM $1593: E6 8F
        OR (HL) ; ROM $1595: B6
        POP HL ; ROM $1596: E1
        XOR (HL) ; ROM $1597: AE
        RET Z ; ROM $1598: C8
        LD C,A ; ROM $1599: 4F
        LD B,$01 ; ROM $159A: 06 01

; CONTROL-FLOW BLOCK PATH_INPUT_159C @ $159C; branch/call target in native execution
PATH_INPUT_159C:
        LD A,C ; ROM $159C: 79
        RRCA ; ROM $159D: 0F
        JP C,$15AA ; ROM $159E: DA AA 15
        LD C,A ; ROM $15A1: 4F
        LD A,B ; ROM $15A2: 78
        RLCA ; ROM $15A3: 07
        LD B,A ; ROM $15A4: 47
        INC DE ; ROM $15A5: 13
        INC DE ; ROM $15A6: 13
        JP PATH_INPUT_159C ; ROM $15A7: C3 9C 15

; FUNCTION DISPATCH_INPUT_CALLBACK @ $15AA | Resolve two-byte controller callback pointer and jump
DISPATCH_INPUT_CALLBACK:
        LD A,B ; ROM $15AA: 78
        XOR (HL) ; ROM $15AB: AE
        LD (HL),A ; ROM $15AC: 77
        AND B ; ROM $15AD: A0
        EX DE,HL ; ROM $15AE: EB
        LD C,(HL) ; ROM $15AF: 4E
        INC HL ; ROM $15B0: 23
        LD H,(HL) ; ROM $15B1: 66
        LD L,C ; ROM $15B2: 69
        JP (HL) ; ROM $15B3: E9
; Eight-button mask/shift lookup referenced by controller read at $158E.
INPUT_BIT_MASK_TABLE:
        DB $30,$70,$40,$50,$20,$50,$60,$10 ; $15B4 controller mask bytes

; FUNCTION PLAYER_1_INPUT_CALLBACK @ $15BC | invoked by JP (HL) via $19B0
PLAYER_1_INPUT_CALLBACK:
        LD HL,$205B ; ROM $15BC: 21 5B 20
        LD DE,$2020 ; ROM $15BF: 11 20 20
        JP SHARED_INPUT_UPDATE ; ROM $15C2: C3 CB 15

; FUNCTION PLAYER_2_INPUT_CALLBACK @ $15C5 | invoked by JP (HL) via $19C0
PLAYER_2_INPUT_CALLBACK:
        LD HL,$206D ; ROM $15C5: 21 6D 20
        LD DE,$2021 ; ROM $15C8: 11 21 20

; FUNCTION SHARED_INPUT_UPDATE @ $15CB | sets state flag and input byte
SHARED_INPUT_UPDATE:
        LD A,(HL) ; ROM $15CB: 7E
        OR $02 ; ROM $15CC: F6 02
        LD (HL),A ; ROM $15CE: 77
        LD A,(DE) ; ROM $15CF: 1A
        AND $7F ; ROM $15D0: E6 7F
        INC HL ; ROM $15D2: 23
        LD (HL),A ; ROM $15D3: 77
        RET ; ROM $15D4: C9

; CONTROL-FLOW BLOCK PATH_INPUT_15D5 @ $15D5; branch/call target in native execution
PATH_INPUT_15D5:
        RET Z ; ROM $15D5: C8
        LD HL,$2091 ; ROM $15D6: 21 91 20
        LD A,(HL) ; ROM $15D9: 7E
        AND A ; ROM $15DA: A7
        JP P, PATH_INPUT_15E4 ; ROM $15DB: F2 E4 15
        LD HL,$209C ; ROM $15DE: 21 9C 20
        LD A,(HL) ; ROM $15E1: 7E
        AND A ; ROM $15E2: A7
        RET M ; ROM $15E3: F8

; CONTROL-FLOW BLOCK PATH_INPUT_15E4 @ $15E4; branch/call target in native execution
PATH_INPUT_15E4:
        LD DE,$2059 ; ROM $15E4: 11 59 20
        LD A,(DE) ; ROM $15E7: 1A
        CP $07 ; ROM $15E8: FE 07
        RET P ; ROM $15EA: F0
        PUSH DE ; ROM $15EB: D5
        INC A ; ROM $15EC: 3C
        LD (DE),A ; ROM $15ED: 12
        LD DE,$0004 ; ROM $15EE: 11 04 00
        ADD HL,DE ; ROM $15F1: 19
        PUSH HL ; ROM $15F2: E5
        LD HL,$1E28 ; ROM $15F3: 21 28 1E
        LD DE,$3EA2 ; ROM $15F6: 11 A2 3E
        CALL DISPLAY_ENCODED_TEXT ; ROM $15F9: CD 30 01
        LD HL,$205F ; ROM $15FC: 21 5F 20
        LD E,(HL) ; ROM $15FF: 5E
        LD D,$00 ; ROM $1600: 16 00
        DEC HL ; ROM $1602: 2B
        PUSH HL ; ROM $1603: E5
        LD HL,$19CC ; ROM $1604: 21 CC 19
        LD B,$18 ; ROM $1607: 06 18

; CONTROL-FLOW BLOCK PATH_INPUT_1609 @ $1609; branch/call target in native execution
PATH_INPUT_1609:
        LD A,($200A) ; ROM $1609: 3A 0A 20
        AND A ; ROM $160C: A7
        JP Z, PATH_INPUT_1618 ; ROM $160D: CA 18 16
        LD A,B ; ROM $1610: 78
        OUT ($03),A ; ROM $1611: D3 03
        LD A,$04 ; ROM $1613: 3E 04
        LD ($2026),A ; ROM $1615: 32 26 20

; CONTROL-FLOW BLOCK PATH_INPUT_1618 @ $1618; branch/call target in native execution
PATH_INPUT_1618:
        ADD HL,DE ; ROM $1618: 19
        ADD HL,DE ; ROM $1619: 19
        ADD HL,DE ; ROM $161A: 19
        ADD HL,DE ; ROM $161B: 19
        LD E,(HL) ; ROM $161C: 5E
        INC HL ; ROM $161D: 23
        LD D,(HL) ; ROM $161E: 56
        INC HL ; ROM $161F: 23
        LD C,(HL) ; ROM $1620: 4E
        INC HL ; ROM $1621: 23
        LD B,(HL) ; ROM $1622: 46
        POP HL ; ROM $1623: E1
        LD A,(HL) ; ROM $1624: 7E
        ADD A,B ; ROM $1625: 80
        LD B,A ; ROM $1626: 47
        DEC HL ; ROM $1627: 2B
        LD A,(HL) ; ROM $1628: 7E
        ADD A,C ; ROM $1629: 81
        LD C,A ; ROM $162A: 4F
        POP HL ; ROM $162B: E1
        LD (HL),B ; ROM $162C: 70
        DEC HL ; ROM $162D: 2B
        LD (HL),D ; ROM $162E: 72
        DEC HL ; ROM $162F: 2B
        LD (HL),C ; ROM $1630: 71
        DEC HL ; ROM $1631: 2B
        LD (HL),E ; ROM $1632: 73
        DEC HL ; ROM $1633: 2B
        LD (HL),$C0 ; ROM $1634: 36 C0
        POP DE ; ROM $1636: D1
        LD A,(DE) ; ROM $1637: 1A
        CP $06 ; ROM $1638: FE 06
        RET NZ ; ROM $163A: C0
        INC A ; ROM $163B: 3C
        LD (DE),A ; ROM $163C: 12
        INC DE ; ROM $163D: 13
        LD A,E ; ROM $163E: 7B
        CP $5A ; ROM $163F: FE 5A
        JP Z, PATH_INPUT_1646 ; ROM $1641: CA 46 16
        DEC DE ; ROM $1644: 1B
        DEC DE ; ROM $1645: 1B

; CONTROL-FLOW BLOCK PATH_INPUT_1646 @ $1646; branch/call target in native execution
PATH_INPUT_1646:
        LD B,$0A ; ROM $1646: 06 0A
        LD A,($2011) ; ROM $1648: 3A 11 20
        AND A ; ROM $164B: A7
        JP Z, PATH_INPUT_1651 ; ROM $164C: CA 51 16
        LD B,$05 ; ROM $164F: 06 05

; CONTROL-FLOW BLOCK PATH_INPUT_1651 @ $1651; branch/call target in native execution
PATH_INPUT_1651:
        LD A,(DE) ; ROM $1651: 1A
        CP $06 ; ROM $1652: FE 06
        JP M, PATH_INPUT_1659 ; ROM $1654: FA 59 16
        LD B,$02 ; ROM $1657: 06 02

; CONTROL-FLOW BLOCK PATH_INPUT_1659 @ $1659; branch/call target in native execution
PATH_INPUT_1659:
        LD A,B ; ROM $1659: 78
        LD ($2025),A ; ROM $165A: 32 25 20
        LD ($204A),A ; ROM $165D: 32 4A 20
        RET ; ROM $1660: C9

; CONTROL-FLOW BLOCK PATH_INPUT_1661 @ $1661; branch/call target in native execution
PATH_INPUT_1661:
        RET Z ; ROM $1661: C8
        LD HL,$20A7 ; ROM $1662: 21 A7 20
        LD A,(HL) ; ROM $1665: 7E
        AND A ; ROM $1666: A7
        JP P, PATH_INPUT_1670 ; ROM $1667: F2 70 16
        LD HL,$20B2 ; ROM $166A: 21 B2 20
        LD A,(HL) ; ROM $166D: 7E
        AND A ; ROM $166E: A7
        RET M ; ROM $166F: F8

; CONTROL-FLOW BLOCK PATH_INPUT_1670 @ $1670; branch/call target in native execution
PATH_INPUT_1670:
        LD DE,$205A ; ROM $1670: 11 5A 20
        LD A,(DE) ; ROM $1673: 1A
        CP $07 ; ROM $1674: FE 07
        RET P ; ROM $1676: F0
        PUSH DE ; ROM $1677: D5
        INC A ; ROM $1678: 3C
        LD (DE),A ; ROM $1679: 12
        LD DE,$0004 ; ROM $167A: 11 04 00
        ADD HL,DE ; ROM $167D: 19
        PUSH HL ; ROM $167E: E5
        LD HL,$1E28 ; ROM $167F: 21 28 1E
        LD DE,$3EB8 ; ROM $1682: 11 B8 3E
        CALL DISPLAY_ENCODED_TEXT ; ROM $1685: CD 30 01
        LD HL,$2071 ; ROM $1688: 21 71 20
        LD E,(HL) ; ROM $168B: 5E
        LD D,$00 ; ROM $168C: 16 00
        DEC HL ; ROM $168E: 2B
        PUSH HL ; ROM $168F: E5
        LD HL,$19E8 ; ROM $1690: 21 E8 19
        LD B,$28 ; ROM $1693: 06 28
        JP PATH_INPUT_1609 ; ROM $1695: C3 09 16

; FUNCTION DEBOUNCE_INPUT_PORT_02 @ $1698
; Read port $02 twice and process switch bit $40
DEBOUNCE_INPUT_PORT_02:
        LD HL,$200C ; ROM $1698: 21 0C 20
        IN A,($02) ; ROM $169B: DB 02
        CPL ; ROM $169D: 2F
        LD B,A ; ROM $169E: 47
        IN A,($02) ; ROM $169F: DB 02
        CPL ; ROM $16A1: 2F
        CP B ; ROM $16A2: B8
        RET NZ ; ROM $16A3: C0
        AND $40 ; ROM $16A4: E6 40
        LD B,A ; ROM $16A6: 47
        XOR (HL) ; ROM $16A7: AE
        RET Z ; ROM $16A8: C8
        LD (HL),B ; ROM $16A9: 70
        LD A,B ; ROM $16AA: 78
        AND A ; ROM $16AB: A7
        RET Z ; ROM $16AC: C8
        LD A,$0C ; ROM $16AD: 3E 0C
        OUT ($03),A ; ROM $16AF: D3 03
        LD BC,$0064 ; ROM $16B1: 01 64 00

; BACKEDGE LOOP LOOP_INPUT_16B4 @ $16B4; branch/call target in native execution
LOOP_INPUT_16B4:
        OUT ($04),A ; ROM $16B4: D3 04
        DEC B ; ROM $16B6: 05
        JP NZ, LOOP_INPUT_16B4 ; ROM $16B7: C2 B4 16
        DEC C ; ROM $16BA: 0D
        JP NZ, LOOP_INPUT_16B4 ; ROM $16BB: C2 B4 16
        LD A,$08 ; ROM $16BE: 3E 08
        OUT ($03),A ; ROM $16C0: D3 03
        LD HL,$2012 ; ROM $16C2: 21 12 20
        INC (HL) ; ROM $16C5: 34
        LD HL,$1DBA ; ROM $16C6: 21 BA 1D
        CALL STORE_PENDING_NATIVE_ADDRESS ; ROM $16C9: CD 87 1C
        LD A,($200A) ; ROM $16CC: 3A 0A 20
        AND A ; ROM $16CF: A7
        RET NZ ; ROM $16D0: C0

; BACKEDGE LOOP LOOP_INPUT_16D1 @ $16D1; branch/call target in native execution
LOOP_INPUT_16D1:
        LD HL,BH_SCRIPT_ROOT_B ; ROM $16D1: 21 E7 1A
        LD (BH_SCRIPT_PC_RAM),HL ; ROM $16D4: 22 06 20
        LD SP,$2400 ; ROM $16D7: 31 00 24
        JP ENTER_SCRIPT_DISPATCH_TICK ; ROM $16DA: C3 7E 0F

; FUNCTION DRAW_SCORE_DISPLAY_FIELD @ $16DD
; Format score data and render at screen address $240F
DRAW_SCORE_DISPLAY_FIELD:
        LD A,($2044) ; ROM $16DD: 3A 44 20
        AND A ; ROM $16E0: A7
        RET Z ; ROM $16E1: C8
        LD DE,$2008 ; ROM $16E2: 11 08 20
        LD BC,$2029 ; ROM $16E5: 01 29 20
        CALL FORMAT_TWO_SCORE_NIBBLES ; ROM $16E8: CD 44 1C
        LD HL,$2029 ; ROM $16EB: 21 29 20
        LD DE,$240F ; ROM $16EE: 11 0F 24
        LD A,$02 ; ROM $16F1: 3E 02
        JP DISPLAY_ENCODED_TEXT ; ROM $16F3: C3 30 01

; FUNCTION LIMIT_ENTITY_POSITION @ $16F6
; Clamp entity coordinate when status is active
LIMIT_ENTITY_POSITION:
        LD HL,$207F ; ROM $16F6: 21 7F 20
        LD A,(HL) ; ROM $16F9: 7E
        AND A ; ROM $16FA: A7
        RET P ; ROM $16FB: F0
        INC HL ; ROM $16FC: 23
        INC HL ; ROM $16FD: 23
        INC HL ; ROM $16FE: 23
        LD A,(HL) ; ROM $16FF: 7E
        CP $17 ; ROM $1700: FE 17
        JP NC, PATH_INPUT_1708 ; ROM $1702: D2 08 17
        LD A,$B6 ; ROM $1705: 3E B6
        LD (HL),A ; ROM $1707: 77

; CONTROL-FLOW BLOCK PATH_INPUT_1708 @ $1708; branch/call target in native execution
PATH_INPUT_1708:
        EX DE,HL ; ROM $1708: EB
        LD HL,$1972 ; ROM $1709: 21 72 19
        LD BC,$1977 ; ROM $170C: 01 77 19

; BACKEDGE LOOP LOOP_INPUT_170F @ $170F; branch/call target in native execution
LOOP_INPUT_170F:
        INC HL ; ROM $170F: 23
        INC BC ; ROM $1710: 03
        CP (HL) ; ROM $1711: BE
        JP C, LOOP_INPUT_170F ; ROM $1712: DA 0F 17
        EX DE,HL ; ROM $1715: EB
        LD A,(BC) ; ROM $1716: 0A
        DEC HL ; ROM $1717: 2B
        LD (HL),A ; ROM $1718: 77
        RET ; ROM $1719: C9

; FUNCTION DISPATCH_PENDING_GAME_FLAGS @ $171A
; Test bits of RAM $204B and call action handlers
DISPATCH_PENDING_GAME_FLAGS:
        LD HL,$204B ; ROM $171A: 21 4B 20
        LD A,(HL) ; ROM $171D: 7E
        AND A ; ROM $171E: A7
        RET Z ; ROM $171F: C8
        LD (HL),$00 ; ROM $1720: 36 00
        RRA ; ROM $1722: 1F
        PUSH AF ; ROM $1723: F5
        CALL C, SUB_INPUT_1754 ; ROM $1724: DC 54 17
        POP AF ; ROM $1727: F1
        RRA ; ROM $1728: 1F
        PUSH AF ; ROM $1729: F5
        CALL C, ARM_GAMEPLAY_ACTION ; ROM $172A: DC A8 17
        POP AF ; ROM $172D: F1
        RRA ; ROM $172E: 1F
        PUSH AF ; ROM $172F: F5
        CALL C, PULSE_OUTPUT_PORT_03 ; ROM $1730: DC 4F 17
        POP AF ; ROM $1733: F1
        RRA ; ROM $1734: 1F
        PUSH AF ; ROM $1735: F5
        CALL C, UPDATE_COUNTDOWN_DISPLAY ; ROM $1736: DC 49 18
        POP AF ; ROM $1739: F1
        RRA ; ROM $173A: 1F
        PUSH AF ; ROM $173B: F5
        CALL C, SELECT_STATUS_MESSAGE_PARAMETERS ; ROM $173C: DC 8A 18
        POP AF ; ROM $173F: F1
        RRA ; ROM $1740: 1F
        CALL C,$191B ; ROM $1741: DC 1B 19
        RRA ; ROM $1744: 1F
        PUSH AF ; ROM $1745: F5
        CALL C,$1910 ; ROM $1746: DC 10 19
        POP AF ; ROM $1749: F1
        RRA ; ROM $174A: 1F
        CALL C,$1923 ; ROM $174B: DC 23 19
        RET ; ROM $174E: C9

; FUNCTION PULSE_OUTPUT_PORT_03 @ $174F
; Write control value $08 to port $03
PULSE_OUTPUT_PORT_03:
        LD A,$08 ; ROM $174F: 3E 08
        OUT ($03),A ; ROM $1751: D3 03
        RET ; ROM $1753: C9

; SUBROUTINE SUB_INPUT_1754 @ $1754; branch/call target in native execution
SUB_INPUT_1754:
        LD HL,$2013 ; ROM $1754: 21 13 20
        LD B,$08 ; ROM $1757: 06 08

; BACKEDGE LOOP LOOP_INPUT_1759 @ $1759; branch/call target in native execution
LOOP_INPUT_1759:
        LD A,(HL) ; ROM $1759: 7E
        RLCA ; ROM $175A: 07
        RLCA ; ROM $175B: 07
        RLCA ; ROM $175C: 07
        XOR (HL) ; ROM $175D: AE
        RLA ; ROM $175E: 17
        RLA ; ROM $175F: 17
        LD HL,$2013 ; ROM $1760: 21 13 20
        LD A,(HL) ; ROM $1763: 7E
        RLA ; ROM $1764: 17
        LD (HL),A ; ROM $1765: 77
        INC HL ; ROM $1766: 23
        LD A,(HL) ; ROM $1767: 7E
        RLA ; ROM $1768: 17
        LD (HL),A ; ROM $1769: 77
        DEC B ; ROM $176A: 05
        JP NZ, LOOP_INPUT_1759 ; ROM $176B: C2 59 17
        OR $02 ; ROM $176E: F6 02
        AND $1F ; ROM $1770: E6 1F
        LD ($2028),A ; ROM $1772: 32 28 20
        AND $07 ; ROM $1775: E6 07
        LD C,A ; ROM $1777: 4F
        LD B,$00 ; ROM $1778: 06 00
        LD HL,$1A74 ; ROM $177A: 21 74 1A
        ADD HL,BC ; ROM $177D: 09
        LD B,(HL) ; ROM $177E: 46
        LD HL,$205E ; ROM $177F: 21 5E 20
        LD A,(HL) ; ROM $1782: 7E
        CP $A0 ; ROM $1783: FE A0
        JP C, PATH_INPUT_178A ; ROM $1785: DA 8A 17
        LD B,$01 ; ROM $1788: 06 01

; CONTROL-FLOW BLOCK PATH_INPUT_178A @ $178A; branch/call target in native execution
PATH_INPUT_178A:
        CP $18 ; ROM $178A: FE 18
        JP NC, PATH_INPUT_1791 ; ROM $178C: D2 91 17
        LD B,$02 ; ROM $178F: 06 02

; CONTROL-FLOW BLOCK PATH_INPUT_1791 @ $1791; branch/call target in native execution
PATH_INPUT_1791:
        DEC HL ; ROM $1791: 2B
        LD A,(HL) ; ROM $1792: 7E
        CP $38 ; ROM $1793: FE 38
        JP C, PATH_INPUT_179A ; ROM $1795: DA 9A 17
        LD B,$04 ; ROM $1798: 06 04

; CONTROL-FLOW BLOCK PATH_INPUT_179A @ $179A; branch/call target in native execution
PATH_INPUT_179A:
        CP $10 ; ROM $179A: FE 10
        JP NC, PATH_INPUT_17A1 ; ROM $179C: D2 A1 17
        LD B,$08 ; ROM $179F: 06 08

; CONTROL-FLOW BLOCK PATH_INPUT_17A1 @ $17A1; branch/call target in native execution
PATH_INPUT_17A1:
        DEC HL ; ROM $17A1: 2B
        LD A,(HL) ; ROM $17A2: 7E
        AND $F0 ; ROM $17A3: E6 F0
        OR B ; ROM $17A5: B0
        LD (HL),A ; ROM $17A6: 77
        RET ; ROM $17A7: C9

; FUNCTION ARM_GAMEPLAY_ACTION @ $17A8
; Set action bit in RAM $2027 and update player state
ARM_GAMEPLAY_ACTION:
        LD A,($2009) ; ROM $17A8: 3A 09 20
        OR $20 ; ROM $17AB: F6 20
        LD ($2027),A ; ROM $17AD: 32 27 20
        XOR A ; ROM $17B0: AF
        CALL CALCULATE_PLAYER_POSITION_DELTA ; ROM $17B1: CD C2 17
        LD ($205F),A ; ROM $17B4: 32 5F 20
        LD HL,$205C ; ROM $17B7: 21 5C 20
        LD A,(HL) ; ROM $17BA: 7E
        AND $0F ; ROM $17BB: E6 0F
        OR B ; ROM $17BD: B0
        LD (HL),A ; ROM $17BE: 77
        JP PATH_INPUT_15D5 ; ROM $17BF: C3 D5 15

; FUNCTION CALCULATE_PLAYER_POSITION_DELTA @ $17C2
; Read two player positions and call signed-delta routine
CALCULATE_PLAYER_POSITION_DELTA:
        PUSH AF ; ROM $17C2: F5
        LD HL,$205D ; ROM $17C3: 21 5D 20
        LD C,(HL) ; ROM $17C6: 4E
        INC HL ; ROM $17C7: 23
        LD E,(HL) ; ROM $17C8: 5E
        LD HL,$206F ; ROM $17C9: 21 6F 20
        LD B,(HL) ; ROM $17CC: 46
        INC HL ; ROM $17CD: 23
        LD D,(HL) ; ROM $17CE: 56
        CALL CALCULATE_SIGNED_COORDINATE_DIFF ; ROM $17CF: CD EF 17
        ADD A,$14 ; ROM $17D2: C6 14
        LD HL,$1A7A ; ROM $17D4: 21 7A 1A

; BACKEDGE LOOP LOOP_INPUT_17D7 @ $17D7; branch/call target in native execution
LOOP_INPUT_17D7:
        INC HL ; ROM $17D7: 23
        INC HL ; ROM $17D8: 23
        CP (HL) ; ROM $17D9: BE
        INC HL ; ROM $17DA: 23
        JP C, LOOP_INPUT_17D7 ; ROM $17DB: DA D7 17
        POP AF ; ROM $17DE: F1
        AND A ; ROM $17DF: A7
        JP Z, PATH_INPUT_17E4 ; ROM $17E0: CA E4 17
        INC HL ; ROM $17E3: 23

; CONTROL-FLOW BLOCK PATH_INPUT_17E4 @ $17E4; branch/call target in native execution
PATH_INPUT_17E4:
        LD A,(HL) ; ROM $17E4: 7E
        LD C,A ; ROM $17E5: 4F
        RLA ; ROM $17E6: 17
        RLA ; ROM $17E7: 17
        RLA ; ROM $17E8: 17
        RLA ; ROM $17E9: 17
        AND $F0 ; ROM $17EA: E6 F0
        LD B,A ; ROM $17EC: 47
        LD A,C ; ROM $17ED: 79
        RET ; ROM $17EE: C9

; FUNCTION CALCULATE_SIGNED_COORDINATE_DIFF @ $17EF
; Subtract coordinates and produce signed delta
CALCULATE_SIGNED_COORDINATE_DIFF:
        LD A,D ; ROM $17EF: 7A
        SUB E ; ROM $17F0: 93
        RET Z ; ROM $17F1: C8
        LD E,A ; ROM $17F2: 5F
        SBC A,A ; ROM $17F3: 9F
        LD D,A ; ROM $17F4: 57
        LD HL,$0000 ; ROM $17F5: 21 00 00
        LD A,$06 ; ROM $17F8: 3E 06

; BACKEDGE LOOP LOOP_INPUT_17FA @ $17FA; branch/call target in native execution
LOOP_INPUT_17FA:
        ADD HL,DE ; ROM $17FA: 19
        DEC A ; ROM $17FB: 3D
        JP NZ, LOOP_INPUT_17FA ; ROM $17FC: C2 FA 17
        LD A,H ; ROM $17FF: 7C

        ORG $1800
; ROM device rome.cpu | $1800–$1FFF
        AND A ; ROM $1800: A7
        LD ($2048),A ; ROM $1801: 32 48 20
        CALL M, NEGATE_HL_TWOS_COMPLEMENT ; ROM $1804: FC 41 18
        LD A,B ; ROM $1807: 78
        SUB C ; ROM $1808: 91
        RET Z ; ROM $1809: C8
        LD B,H ; ROM $180A: 44
        LD C,L ; ROM $180B: 4D
        LD L,A ; ROM $180C: 6F
        SBC A,A ; ROM $180D: 9F
        LD H,A ; ROM $180E: 67
        CALL NEGATE_HL_TWOS_COMPLEMENT ; ROM $180F: CD 41 18
        EX DE,HL ; ROM $1812: EB
        LD A,$11 ; ROM $1813: 3E 11
        LD HL,$0000 ; ROM $1815: 21 00 00

; BACKEDGE LOOP LOOP_STATE_1818 @ $1818; branch/call target in native execution
LOOP_STATE_1818:
        PUSH HL ; ROM $1818: E5
        ADD HL,DE ; ROM $1819: 19
        JP NC, PATH_STATE_181E ; ROM $181A: D2 1E 18
        EX (SP),HL ; ROM $181D: E3

; CONTROL-FLOW BLOCK PATH_STATE_181E @ $181E; branch/call target in native execution
PATH_STATE_181E:
        POP HL ; ROM $181E: E1
        PUSH AF ; ROM $181F: F5
        LD A,C ; ROM $1820: 79
        RLA ; ROM $1821: 17
        LD C,A ; ROM $1822: 4F
        LD A,B ; ROM $1823: 78
        RLA ; ROM $1824: 17
        LD B,A ; ROM $1825: 47
        LD A,L ; ROM $1826: 7D
        RLA ; ROM $1827: 17
        LD L,A ; ROM $1828: 6F
        LD A,H ; ROM $1829: 7C
        RLA ; ROM $182A: 17
        LD H,A ; ROM $182B: 67
        POP AF ; ROM $182C: F1
        DEC A ; ROM $182D: 3D
        JP NZ, LOOP_STATE_1818 ; ROM $182E: C2 18 18
        XOR A ; ROM $1831: AF
        LD A,H ; ROM $1832: 7C
        RRA ; ROM $1833: 1F
        LD D,A ; ROM $1834: 57
        LD A,L ; ROM $1835: 7D
        RRA ; ROM $1836: 1F
        LD E,A ; ROM $1837: 5F
        LD A,($2048) ; ROM $1838: 3A 48 20
        AND A ; ROM $183B: A7
        LD A,C ; ROM $183C: 79
        RET P ; ROM $183D: F0
        CPL ; ROM $183E: 2F
        INC A ; ROM $183F: 3C
        RET ; ROM $1840: C9

; FUNCTION NEGATE_HL_TWOS_COMPLEMENT @ $1841
; Invert HL bytes and increment to form two's complement
NEGATE_HL_TWOS_COMPLEMENT:
        LD A,H ; ROM $1841: 7C
        CPL ; ROM $1842: 2F
        LD H,A ; ROM $1843: 67
        LD A,L ; ROM $1844: 7D
        CPL ; ROM $1845: 2F
        LD L,A ; ROM $1846: 6F
        INC HL ; ROM $1847: 23
        RET ; ROM $1848: C9

; FUNCTION UPDATE_COUNTDOWN_DISPLAY @ $1849
; Decrement RAM $204A and write formatted display
UPDATE_COUNTDOWN_DISPLAY:
        LD DE,$204A ; ROM $1849: 11 4A 20
        LD A,(DE) ; ROM $184C: 1A
        DEC A ; ROM $184D: 3D
        JP Z, PATH_STATE_1866 ; ROM $184E: CA 66 18
        LD (DE),A ; ROM $1851: 12
        OR $30 ; ROM $1852: F6 30
        LD HL,$2029 ; ROM $1854: 21 29 20
        LD (HL),A ; ROM $1857: 77
        LD DE,$3EB0 ; ROM $1858: 11 B0 3E
        LD A,$01 ; ROM $185B: 3E 01
        CALL DISPLAY_ENCODED_TEXT ; ROM $185D: CD 30 01

; BACKEDGE LOOP LOOP_STATE_1860 @ $1860; branch/call target in native execution
LOOP_STATE_1860:
        LD A,$1E ; ROM $1860: 3E 1E
        LD ($2025),A ; ROM $1862: 32 25 20
        RET ; ROM $1865: C9

; CONTROL-FLOW BLOCK PATH_STATE_1866 @ $1866; branch/call target in native execution
PATH_STATE_1866:
        XOR A ; ROM $1866: AF
        LD ($2057),A ; ROM $1867: 32 57 20
        LD ($2058),A ; ROM $186A: 32 58 20
        LD ($2027),A ; ROM $186D: 32 27 20
        CALL SCAN_ENTITY_RECORD_STATUS ; ROM $1870: CD 79 18
        JP M, LOOP_STATE_1860 ; ROM $1873: FA 60 18
        JP RESTORE_SCRIPT_CONTINUATION ; ROM $1876: C3 10 19

; FUNCTION SCAN_ENTITY_RECORD_STATUS @ $1879
; Walk 11-byte entity records and test sign/status
SCAN_ENTITY_RECORD_STATUS:
        LD HL,$2086 ; ROM $1879: 21 86 20
        LD DE,$000B ; ROM $187C: 11 0B 00

; BACKEDGE LOOP LOOP_STATE_187F @ $187F; branch/call target in native execution
LOOP_STATE_187F:
        ADD HL,DE ; ROM $187F: 19
        LD A,(HL) ; ROM $1880: 7E
        AND A ; ROM $1881: A7
        RET M ; ROM $1882: F8
        LD A,L ; ROM $1883: 7D
        CP $B2 ; ROM $1884: FE B2
        JP NZ, LOOP_STATE_187F ; ROM $1886: C2 7F 18
        RET ; ROM $1889: C9

; FUNCTION SELECT_STATUS_MESSAGE_PARAMETERS @ $188A
; Select state-dependent data table from RAM $2055
SELECT_STATUS_MESSAGE_PARAMETERS:
        LD HL,$2055 ; ROM $188A: 21 55 20
        LD A,(HL) ; ROM $188D: 7E
        AND A ; ROM $188E: A7
        LD DE,$205E ; ROM $188F: 11 5E 20
        JP NZ, PATH_STATE_1898 ; ROM $1892: C2 98 18
        LD DE,$2070 ; ROM $1895: 11 70 20

; CONTROL-FLOW BLOCK PATH_STATE_1898 @ $1898; branch/call target in native execution
PATH_STATE_1898:
        INC HL ; ROM $1898: 23
        INC (HL) ; ROM $1899: 34
        LD C,(HL) ; ROM $189A: 4E
        LD B,$00 ; ROM $189B: 06 00
        LD HL,$197C ; ROM $189D: 21 7C 19
        ADD HL,BC ; ROM $18A0: 09
        LD A,(HL) ; ROM $18A1: 7E
        EX DE,HL ; ROM $18A2: EB
        LD D,(HL) ; ROM $18A3: 56
        DEC HL ; ROM $18A4: 2B
        LD E,(HL) ; ROM $18A5: 5E
        DEC HL ; ROM $18A6: 2B
        LD (HL),A ; ROM $18A7: 77
        DEC HL ; ROM $18A8: 2B
        RRA ; ROM $18A9: 1F
        LD A,$47 ; ROM $18AA: 3E 47
        JP C, PATH_STATE_18B0 ; ROM $18AC: DA B0 18
        DEC A ; ROM $18AF: 3D

; CONTROL-FLOW BLOCK PATH_STATE_18B0 @ $18B0; branch/call target in native execution
PATH_STATE_18B0:
        OR (HL) ; ROM $18B0: B6
        LD (HL),A ; ROM $18B1: 77
        LD HL,$1A22 ; ROM $18B2: 21 22 1A
        ADD HL,BC ; ROM $18B5: 09
        ADD HL,BC ; ROM $18B6: 09
        LD A,(HL) ; ROM $18B7: 7E
        INC HL ; ROM $18B8: 23
        LD H,(HL) ; ROM $18B9: 66
        LD L,A ; ROM $18BA: 6F
        JP (HL) ; ROM $18BB: E9

; FUNCTION GAME_STATE_DISPATCH_TARGET @ $18BC | original ROM
GAME_STATE_DISPATCH_TARGET:
        LD A,$0F ; ROM $18BC: 3E 0F
        LD ($2024),A ; ROM $18BE: 32 24 20
        CALL SUB_FRAME_11D9 ; ROM $18C1: CD D9 11
        SUB $04 ; ROM $18C4: D6 04
        CP $25 ; ROM $18C6: FE 25
        JP NC, PATH_STATE_18CD ; ROM $18C8: D2 CD 18
        ADD A,$07 ; ROM $18CB: C6 07

; CONTROL-FLOW BLOCK PATH_STATE_18CD @ $18CD; branch/call target in native execution
PATH_STATE_18CD:
        LD D,A ; ROM $18CD: 57
        EX DE,HL ; ROM $18CE: EB
        LD ($204E),HL ; ROM $18CF: 22 4E 20
        EX DE,HL ; ROM $18D2: EB
        LD A,($2009) ; ROM $18D3: 3A 09 20
        AND $1C ; ROM $18D6: E6 1C
        LD C,A ; ROM $18D8: 4F
        LD B,$00 ; ROM $18D9: 06 00
        LD HL,$1E2E ; ROM $18DB: 21 2E 1E
        ADD HL,BC ; ROM $18DE: 09
        LD A,$04 ; ROM $18DF: 3E 04
        JP DISPLAY_ENCODED_TEXT ; ROM $18E1: C3 30 01

; FUNCTION GAME_STATE_ALTERNATE @ $18E4 | state-specific event handler
GAME_STATE_ALTERNATE:
        LD HL,$1DC8 ; ROM $18E4: 21 C8 1D
        LD A,($2055) ; ROM $18E7: 3A 55 20
        AND A ; ROM $18EA: A7
        JP Z, PATH_STATE_18F1 ; ROM $18EB: CA F1 18
        LD HL,$1DE0 ; ROM $18EE: 21 E0 1D

; Branch target: choose state-dependent display/data block.
PATH_STATE_18F1:
        CALL $1C82 ; ROM $18F1: CD 82 1C
        LD A,$0A ; ROM $18F4: 3E 0A
        LD ($2024),A ; ROM $18F6: 32 24 20
        LD HL,($204E) ; ROM $18F9: 2A 4E 20
        EX DE,HL ; ROM $18FC: EB
        LD A,$0F ; ROM $18FD: 3E 0F
        JP DRAW_INDEXED_CHARACTER ; ROM $18FF: C3 6E 1B

; FUNCTION GAME_STATE_ALT_2 @ $1902 | third native state destination
GAME_STATE_ALT_2:
        LD A,$0F ; ROM $1902: 3E 0F
        LD ($2024),A ; ROM $1904: 32 24 20
        LD HL,($204E) ; ROM $1907: 2A 4E 20
        EX DE,HL ; ROM $190A: EB
        LD A,$10 ; ROM $190B: 3E 10
        JP DRAW_INDEXED_CHARACTER ; ROM $190D: C3 6E 1B

; FUNCTION RESTORE_SCRIPT_CONTINUATION @ $1910 | Restore script pointer from RAM $200F
RESTORE_SCRIPT_CONTINUATION:
        XOR A ; ROM $1910: AF
        LD ($2023),A ; ROM $1911: 32 23 20
        LD HL,($200F) ; ROM $1914: 2A 0F 20
        LD (BH_SCRIPT_PC_RAM),HL ; ROM $1917: 22 06 20
        RET ; ROM $191A: C9

; FUNCTION ADVANCE_SCRIPT_POINTER @ $191B | Advance the saved bytecode pointer one byte
ADVANCE_SCRIPT_POINTER:
        LD HL,(BH_SCRIPT_PC_RAM) ; ROM $191B: 2A 06 20
        INC HL ; ROM $191E: 23
        LD (BH_SCRIPT_PC_RAM),HL ; ROM $191F: 22 06 20
        RET ; ROM $1922: C9

; FUNCTION RESET_GAME_SCRIPT_STATE @ $1923 | Reset game flags and install game script root
RESET_GAME_SCRIPT_STATE:
        XOR A ; ROM $1923: AF
        LD ($2057),A ; ROM $1924: 32 57 20
        LD ($2058),A ; ROM $1927: 32 58 20
        LD ($2027),A ; ROM $192A: 32 27 20
        LD ($2025),A ; ROM $192D: 32 25 20
        CALL SCAN_ENTITY_RECORD_STATUS ; ROM $1930: CD 79 18
        JP M,$194D ; ROM $1933: FA 4D 19
        LD A,($2006) ; ROM $1936: 3A 06 20
        SUB $67 ; ROM $1939: D6 67
        JP NZ,$194D ; ROM $193B: C2 4D 19
        LD ($200A),A ; ROM $193E: 32 0A 20
        LD HL,BH_SCRIPT_ROOT_A ; ROM $1941: 21 91 1A
        LD (BH_SCRIPT_PC_RAM),HL ; ROM $1944: 22 06 20
        LD HL,$1DF6 ; ROM $1947: 21 F6 1D
        JP STORE_PENDING_NATIVE_ADDRESS ; ROM $194A: C3 87 1C

; FUNCTION SET_GAME_PENDING_FLAG @ $194D | Set game state RAM $2008
SET_GAME_PENDING_FLAG:
        LD A,$01 ; ROM $194D: 3E 01
        LD ($2008),A ; ROM $194F: 32 08 20
        RET ; ROM $1952: C9

; === BYTECODE_NATIVE_VECTORS | $1953 ===
BYTECODE_NATIVE_VECTORS:
        DW WORD_RETURN_NATIVE ; opcode $01 -> $1B8A
        DW WORD_DRAW_INDEXED_GLYPH ; opcode $02 -> $1B68
        DW WORD_SET_STATE_BYTE ; opcode $03 -> $1B81
        DW WORD_SET_EVENT_CALLBACK ; opcode $04 -> $1B8B
        DW WORD_JUMP_SCRIPT ; opcode $05 -> $1B9D
        DW WORD_STORE_RAM_BYTE ; opcode $06 -> $1BA6
        DW WORD_CHECK_EVENT ; opcode $07 -> $1BB2
        DW WORD_RESET_NATIVE ; opcode $08 -> $1249
        DW WORD_COPY_FIVE_BYTES ; opcode $09 -> $1C11
        DW WORD_RENDER ; opcode $0A -> $1C24
        DW WORD_IF_RAM_ZERO ; opcode $0B -> $1C5C
        DW WORD_RENDER_2 ; opcode $0C -> $1C6F
        DW WORD_SCORE_SOUND ; opcode $0D -> $1D2B
        DW WORD_CHECK_STATUS ; opcode $0E -> $1D48
        DW WORD_NATIVE_TRANSFER ; opcode $0F -> $1C7B
        DW WORD_ARM_CALLBACK ; opcode $10 -> $1C7F
; Game state, movement and presentation parameters referenced from native code.
GAME_PARAMETER_TABLES:
        DB $A0,$80,$60,$30,$0E,$74,$74,$78,$78,$7A,$B0,$C0 ; $1973 game state / animation parameter tables
        DB $D0,$D1,$58,$71,$8F,$A8,$FF,$80,$50,$0E,$9E,$5E ; $197F game state / animation parameter tables
        DB $2E,$0D,$2A,$0C,$30,$0B,$38,$12,$2A,$13,$30,$14 ; $198B game state / animation parameter tables
        DB $38,$15,$00,$12,$00,$11,$00,$0F,$00,$0E,$00,$00 ; $1997 game state / animation parameter tables
        DB $00,$15,$01,$12,$01,$11,$00,$0F,$00,$0E,$01,$00 ; $19A3 game state / animation parameter tables
        DB $00 ; $19AF gameplay lookup terminator

; Eight native destinations for controller/player 1, indexed by set input bit.
PLAYER_1_CALLBACK_TABLE:
        DW PLAYER_1_INPUT_CALLBACK ; bit 0, ROM $19B0
        DW PLAYER_1_INPUT_CALLBACK ; bit 1, ROM $19B2
        DW PLAYER_1_INPUT_CALLBACK ; bit 2, ROM $19B4
        DW PLAYER_1_INPUT_CALLBACK ; bit 3, ROM $19B6
        DW PLAYER_1_INPUT_CALLBACK ; bit 4, ROM $19B8
        DW PLAYER_1_INPUT_CALLBACK ; bit 5, ROM $19BA
        DW PLAYER_1_INPUT_CALLBACK ; bit 6, ROM $19BC
        DW PATH_INPUT_15D5 ; bit 7, ROM $19BE

; Eight native destinations for controller/player 2.
PLAYER_2_CALLBACK_TABLE:
        DW PLAYER_2_INPUT_CALLBACK ; bit 0, ROM $19C0
        DW PLAYER_2_INPUT_CALLBACK ; bit 1, ROM $19C2
        DW PLAYER_2_INPUT_CALLBACK ; bit 2, ROM $19C4
        DW PLAYER_2_INPUT_CALLBACK ; bit 3, ROM $19C6
        DW PLAYER_2_INPUT_CALLBACK ; bit 4, ROM $19C8
        DW PLAYER_2_INPUT_CALLBACK ; bit 5, ROM $19CA
        DW PLAYER_2_INPUT_CALLBACK ; bit 6, ROM $19CC
        DW PATH_INPUT_1661 ; bit 7, ROM $19CE
        DB $06,$06,$1A ; $19D0 start of following data block
        DB $15,$06,$FE,$1A,$04,$06,$00,$1A,$09,$06,$FA,$1A ; $19D3 game state / animation parameter tables
        DB $FE,$06,$04,$1A,$11,$06,$FC,$1A,$02,$06,$02,$1A ; $19DF game state / animation parameter tables
        DB $0E,$FA,$06,$FC,$15,$FA,$FE,$FC,$04,$FA,$00,$FC ; $19EB game state / animation parameter tables
        DB $09,$FA,$FA,$FC,$FE,$FA,$04,$FC,$11,$FA,$FC,$FC ; $19F7 game state / animation parameter tables
        DB $02,$FA,$02,$FC,$0E,$E4,$0A,$0B,$38,$00,$0B,$0C ; $1A03 game state / animation parameter tables
        DB $30,$17,$0B,$0D,$2A,$E4,$0A,$14,$38,$00,$0B,$13 ; $1A0F game state / animation parameter tables
        DB $30,$17,$0B,$12,$2A,$08,$09,$0A,$09 ; $1A1B state data preceding native vectors
; $18B2 uses base $1A22 + 2*index to load one of these destinations.
GAME_STATE_JUMP_TABLE:
        DW GAME_STATE_DISPATCH_TARGET ; state 1, ROM $1A24
        DW GAME_STATE_ALTERNATE ; state 2, ROM $1A26
        DW GAME_STATE_ALT_2 ; state 3, ROM $1A28
        DW WORD_RETURN_NATIVE ; state 4, ROM $1A2A
        DB $00,$00,$00,$01,$01,$00,$01 ; $1A2C following state data
        DB $01,$01,$02,$02,$01,$02,$02,$02,$03,$03,$02,$03 ; $1A33 game state / animation parameter tables
        DB $03,$03,$04,$04,$03,$04,$04,$00,$02,$FE,$00,$02 ; $1A3F game state / animation parameter tables
        DB $FE,$00,$01,$FF,$00,$01,$FF,$00,$00,$FE,$02,$00 ; $1A4B game state / animation parameter tables
        DB $06,$FA,$00,$FF,$01,$00,$FF,$01,$00,$01,$40,$03 ; $1A57 game state / animation parameter tables
        DB $42,$05,$44,$06,$45,$07,$46,$A8,$E8,$AA,$E8,$AC ; $1A63 game state / animation parameter tables
        DB $E8,$AD,$E8,$AE,$E8,$05,$02,$05,$06,$09,$06,$01 ; $1A6F game state / animation parameter tables
        DB $0A,$19,$01,$04,$17,$05,$06,$15,$07,$02,$13,$03 ; $1A7B game state / animation parameter tables
        DB $03,$11,$02,$07,$0F,$06,$05,$01,$04,$01 ; $1A87 game state / animation parameter tables

; === SCRIPT_1A91 | $1A91 ===
SCRIPT_1A91:

        DB BH_CMD_STORE_RAM_BYTE         ; $1A91 write RAM byte
        DB $01                   ; stored value
        DW $2011            ; destination RAM

        DB BH_CMD_STORE_RAM_BYTE         ; $1A95 write RAM byte
        DB $00                   ; stored value
        DW $2044            ; destination RAM

        DB BH_CMD_SET_EVENT_CALLBACK     ; $1A99 install event callback
        DB $0A                   ; event -> RAM $2022
        DW $1AAE            ; callback -> RAM $200F

SCRIPT_DRAW_OPENING:
        DB BH_CMD_DRAW_INDEXED_GLYPH     ; $1A9D message draw
        DB $0E                   ; message index
        DW $2400            ; destination in video RAM

        DB BH_CMD_SET_STATE_BYTE         ; $1AA1 update script state
        DB $1E                   ; state -> RAM $2023

        DB BH_CMD_FRAME_YIELD            ; $1AA3 frame scheduler handoff

        DB BH_CMD_DRAW_INDEXED_GLYPH     ; $1AA4 message draw
        DB $07                   ; message index
        DW $2400            ; destination in video RAM

        DB BH_CMD_SET_STATE_BYTE         ; $1AA8 update script state
        DB $1E                   ; state -> RAM $2023

        DB BH_CMD_FRAME_YIELD            ; $1AAA frame scheduler handoff

        DB BH_CMD_JUMP_SCRIPT            ; $1AAB unconditional script branch
        DW SCRIPT_DRAW_OPENING        ; script PC destination $1A9D

        DB BH_CMD_CHECK_GAME_STATUS      ; $1AAE game status test

        DB BH_CMD_RESET_NATIVE_STATE     ; $1AAF reset native state

        DB BH_CMD_RENDER_SERVICE         ; $1AB0 render service

        DB BH_CMD_DRAW_INDEXED_GLYPH     ; $1AB1 message draw
        DB $09                   ; message index
        DW $2800            ; destination in video RAM

        DB BH_CMD_SET_STATE_BYTE         ; $1AB5 update script state
        DB $3C                   ; state -> RAM $2023

        DB BH_CMD_FRAME_YIELD            ; $1AB7 frame scheduler handoff

        DB BH_CMD_DRAW_INDEXED_GLYPH     ; $1AB8 message draw
        DB $11                   ; message index
        DW $3000            ; destination in video RAM

        DB BH_CMD_SET_STATE_BYTE         ; $1ABC update script state
        DB $3C                   ; state -> RAM $2023

        DB BH_CMD_FRAME_YIELD            ; $1ABE frame scheduler handoff

        DB BH_CMD_DRAW_INDEXED_GLYPH     ; $1ABF message draw
        DB $0A                   ; message index
        DW $3C00            ; destination in video RAM

        DB BH_CMD_SET_STATE_BYTE         ; $1AC3 update script state
        DB $3C                   ; state -> RAM $2023

        DB BH_CMD_FRAME_YIELD            ; $1AC5 frame scheduler handoff

        DB BH_CMD_RESET_NATIVE_STATE     ; $1AC6 reset native state

        DB BH_CMD_RENDER_SERVICE         ; $1AC7 render service

        DB BH_CMD_COPY_FIVE_BYTES        ; $1AC8 copy five literal bytes
        DW $205F            ; destination
        DB $00,$10,$08,$32,$80 ; five literal bytes

        DB BH_CMD_COPY_FIVE_BYTES        ; $1AD0 copy five literal bytes
        DW $2071            ; destination
        DB $00,$10,$DE,$36,$88 ; five literal bytes

        DB BH_CMD_SET_EVENT_CALLBACK     ; $1AD8 install event callback
        DB $00                   ; event -> RAM $2022
        DW $1AAE            ; callback -> RAM $200F

        DB BH_CMD_STORE_RAM_BYTE         ; $1ADC write RAM byte
        DB $01                   ; stored value
        DW $2028            ; destination RAM

SCRIPT_SHOW_READY:
        DB BH_CMD_SET_STATE_BYTE         ; $1AE0 update script state
        DB $5A                   ; state -> RAM $2023

        DB BH_CMD_FRAME_YIELD            ; $1AE2 frame scheduler handoff

        DB BH_CMD_SCORE_SOUND_SERVICE    ; $1AE3 score and sound state update

        DB BH_CMD_JUMP_SCRIPT            ; $1AE4 unconditional script branch
        DW SCRIPT_SHOW_READY          ; script PC destination $1AE0

; === SCRIPT_1AE7 | $1AE7 ===
SCRIPT_1AE7:

        DB BH_CMD_RESET_NATIVE_STATE     ; $1AE7 reset native state

        DB BH_CMD_NATIVE_TRANSFER        ; $1AE8 transfer to native routine
        DW $1C95            ; native destination

        DB BH_CMD_RESET_NATIVE_STATE     ; $1AEB reset native state

        DB BH_CMD_ARM_NATIVE_CALLBACK    ; $1AEC conditionally install native callback
        DW $1D9C            ; native destination

        DB BH_CMD_IF_RAM_ZERO            ; $1AEF conditional branch
        DW $2011            ; RAM condition address
        DW SCRIPT_SELECT_SINGLE       ; zero-branch target $1AFB

        DB BH_CMD_DRAW_INDEXED_GLYPH     ; $1AF4 message draw
        DB $12                   ; message index
        DW $2C00            ; destination in video RAM

        DB BH_CMD_JUMP_SCRIPT            ; $1AF8 unconditional script branch
        DW SCRIPT_DRAW_ALTERNATE      ; script PC destination $1AFF

SCRIPT_SELECT_SINGLE:
        DB BH_CMD_DRAW_INDEXED_GLYPH     ; $1AFB message draw
        DB $13                   ; message index
        DW $3000            ; destination in video RAM

SCRIPT_DRAW_ALTERNATE:
        DB BH_CMD_SET_STATE_BYTE         ; $1AFF update script state
        DB $69                   ; state -> RAM $2023

        DB BH_CMD_FRAME_YIELD            ; $1B01 frame scheduler handoff

        DB BH_CMD_RESET_NATIVE_STATE     ; $1B02 reset native state

        DB BH_CMD_STORE_RAM_BYTE         ; $1B03 write RAM byte
        DB $01                   ; stored value
        DW $2044            ; destination RAM

        DB BH_CMD_RENDER_SERVICE         ; $1B07 render service

        DB BH_CMD_CHECK_EVENT            ; $1B08 recompute event state

        DB BH_CMD_COPY_FIVE_BYTES        ; $1B09 copy five literal bytes
        DW $205F            ; destination
        DB $01,$B0,$01,$38,$80 ; five literal bytes

        DB BH_CMD_IF_RAM_ZERO            ; $1B11 conditional branch
        DW $2011            ; RAM condition address
        DW SCRIPT_SETUP_SECOND_PLAYER ; zero-branch target $1B26

        DB BH_CMD_STORE_RAM_BYTE         ; $1B16 write RAM byte
        DB $84                   ; stored value
        DW $205B            ; destination RAM

        DB BH_CMD_STORE_RAM_BYTE         ; $1B1A write RAM byte
        DB $35                   ; stored value
        DW $205C            ; destination RAM

        DB BH_CMD_STORE_RAM_BYTE         ; $1B1E write RAM byte
        DB $1E                   ; stored value
        DW $2028            ; destination RAM

        DB BH_CMD_STORE_RAM_BYTE         ; $1B22 write RAM byte
        DB $50                   ; stored value
        DW $2027            ; destination RAM

SCRIPT_SETUP_SECOND_PLAYER:
        DB BH_CMD_COPY_FIVE_BYTES        ; $1B26 copy five literal bytes
        DW $2071            ; destination
        DB $01,$B0,$DE,$34,$88 ; five literal bytes

        DB BH_CMD_DRAW_INDEXED_GLYPH     ; $1B2E message draw
        DB $0B                   ; message index
        DW $34A0            ; destination in video RAM

        DB BH_CMD_SET_STATE_BYTE         ; $1B32 update script state
        DB $1E                   ; state -> RAM $2023

        DB BH_CMD_FRAME_YIELD            ; $1B34 frame scheduler handoff

        DB BH_CMD_DRAW_INDEXED_GLYPH     ; $1B35 message draw
        DB $0C                   ; message index
        DW $34A0            ; destination in video RAM

        DB BH_CMD_SET_STATE_BYTE         ; $1B39 update script state
        DB $0F                   ; state -> RAM $2023

        DB BH_CMD_FRAME_YIELD            ; $1B3B frame scheduler handoff

        DB BH_CMD_DRAW_INDEXED_GLYPH     ; $1B3C message draw
        DB $08                   ; message index
        DW $34A0            ; destination in video RAM

        DB BH_CMD_DRAW_INDEXED_GLYPH     ; $1B40 message draw
        DB $0D                   ; message index
        DW $3EA2            ; destination in video RAM

        DB BH_CMD_IF_RAM_ZERO            ; $1B44 conditional branch
        DW $2047            ; RAM condition address
        DW SCRIPT_SET_ACTIVE_PLAYER   ; zero-branch target $1B52

        DB BH_CMD_RENDER_SERVICE_2       ; $1B49 render service

        DB BH_CMD_COPY_FIVE_BYTES        ; $1B4A copy five literal bytes
        DW $2083            ; destination
        DB $00,$B0,$74,$01,$80 ; five literal bytes

SCRIPT_SET_ACTIVE_PLAYER:
        DB BH_CMD_STORE_RAM_BYTE         ; $1B52 write RAM byte
        DB $01                   ; stored value
        DW $2058            ; destination RAM

        DB BH_CMD_STORE_RAM_BYTE         ; $1B56 write RAM byte
        DB $01                   ; stored value
        DW $2057            ; destination RAM

        DB BH_CMD_IF_RAM_ZERO            ; $1B5A conditional branch
        DW $2011            ; RAM condition address
        DW SCRIPT_ARM_NEXT_CALLBACK   ; zero-branch target $1B63

        DB BH_CMD_STORE_RAM_BYTE         ; $1B5F write RAM byte
        DB $00                   ; stored value
        DW $2057            ; destination RAM

SCRIPT_ARM_NEXT_CALLBACK:
        DB BH_CMD_SET_EVENT_CALLBACK     ; $1B63 install event callback
        DB $00                   ; event -> RAM $2022
        DW $1B02            ; callback -> RAM $200F

        DB BH_CMD_FRAME_YIELD            ; $1B67 frame scheduler handoff

; FUNCTION WORD_DRAW_INDEXED_GLYPH @ $1B68 | original ROM
WORD_DRAW_INDEXED_GLYPH:
; OPCODE $02 | 3 inline payload bytes | Inline glyph index and 16-bit destination; draw via encoded character renderer
        LD A,(DE) ; ROM $1B68: 1A
        INC DE ; ROM $1B69: 13
        CALL FETCH_SCRIPT_WORD ; ROM $1B6A: CD 8B 1C
        EX DE,HL ; ROM $1B6D: EB

; FUNCTION DRAW_INDEXED_CHARACTER @ $1B6E | Select encoded glyph and call drawing path
DRAW_INDEXED_CHARACTER:
        LD C,A ; ROM $1B6E: 4F
        LD HL,$1E4E ; ROM $1B6F: 21 4E 1E

; BACKEDGE LOOP GLYPH_STREAM_SCAN_LOOP @ $1B72; branch/call target in native execution
GLYPH_STREAM_SCAN_LOOP:
        LD A,(HL) ; ROM $1B72: 7E
        INC HL ; ROM $1B73: 23
        AND A ; ROM $1B74: A7
        JP P, GLYPH_STREAM_SCAN_LOOP ; ROM $1B75: F2 72 1B
        DEC C ; ROM $1B78: 0D
        JP NZ, GLYPH_STREAM_SCAN_LOOP ; ROM $1B79: C2 72 1B
        AND $7F ; ROM $1B7C: E6 7F
        JP DISPLAY_ENCODED_TEXT ; ROM $1B7E: C3 30 01

; FUNCTION WORD_SET_STATE_BYTE @ $1B81 | original ROM
WORD_SET_STATE_BYTE:
; OPCODE $03 | 1 inline payload byte | Store inline byte in RAM $2023; advance RAM script PC $2006
        EX DE,HL ; ROM $1B81: EB
        LD A,(HL) ; ROM $1B82: 7E
        LD ($2023),A ; ROM $1B83: 32 23 20
        INC HL ; ROM $1B86: 23
        LD (BH_SCRIPT_PC_RAM),HL ; ROM $1B87: 22 06 20

; FUNCTION WORD_RETURN_NATIVE @ $1B8A | original ROM
WORD_RETURN_NATIVE:
; OPCODE $01 | 0 inline payload bytes | RET through native 8080 stack; no independent TERSE return stack
        RET ; ROM $1B8A: C9

; FUNCTION WORD_SET_EVENT_CALLBACK @ $1B8B | original ROM
WORD_SET_EVENT_CALLBACK:
; OPCODE $04 | 3 inline payload bytes | Store event byte $2022, native callback pointer $200F; advance script
        EX DE,HL ; ROM $1B8B: EB
        LD A,(HL) ; ROM $1B8C: 7E
        LD ($2022),A ; ROM $1B8D: 32 22 20
        INC HL ; ROM $1B90: 23
        LD E,(HL) ; ROM $1B91: 5E
        INC HL ; ROM $1B92: 23
        LD D,(HL) ; ROM $1B93: 56
        INC HL ; ROM $1B94: 23
        LD (BH_SCRIPT_PC_RAM),HL ; ROM $1B95: 22 06 20
        EX DE,HL ; ROM $1B98: EB
        LD ($200F),HL ; ROM $1B99: 22 0F 20
        RET ; ROM $1B9C: C9

; FUNCTION WORD_JUMP_SCRIPT @ $1B9D | original ROM
WORD_JUMP_SCRIPT:
; OPCODE $05 | 2 inline payload bytes | Replace RAM script PC $2006 with inline 16-bit destination
        EX DE,HL ; ROM $1B9D: EB
        LD E,(HL) ; ROM $1B9E: 5E
        INC HL ; ROM $1B9F: 23
        LD D,(HL) ; ROM $1BA0: 56
        EX DE,HL ; ROM $1BA1: EB
        LD (BH_SCRIPT_PC_RAM),HL ; ROM $1BA2: 22 06 20
        RET ; ROM $1BA5: C9

; FUNCTION WORD_STORE_RAM_BYTE @ $1BA6 | original ROM
WORD_STORE_RAM_BYTE:
; OPCODE $06 | 3 inline payload bytes | Write literal byte to inline 16-bit RAM destination; advance script PC
        EX DE,HL ; ROM $1BA6: EB
        LD A,(HL) ; ROM $1BA7: 7E
        INC HL ; ROM $1BA8: 23
        LD E,(HL) ; ROM $1BA9: 5E
        INC HL ; ROM $1BAA: 23
        LD D,(HL) ; ROM $1BAB: 56
        INC HL ; ROM $1BAC: 23
        LD (BH_SCRIPT_PC_RAM),HL ; ROM $1BAD: 22 06 20
        LD (DE),A ; ROM $1BB0: 12
        RET ; ROM $1BB1: C9

; FUNCTION WORD_CHECK_EVENT @ $1BB2 | original ROM
WORD_CHECK_EVENT:
; OPCODE $07 | 0 inline payload bytes | Combine event bytes $200D/$200E and store state in RAM $2047
        LD HL,$200D ; ROM $1BB2: 21 0D 20
        LD A,(HL) ; ROM $1BB5: 7E
        INC HL ; ROM $1BB6: 23
        OR (HL) ; ROM $1BB7: B6
        CP $04 ; ROM $1BB8: FE 04
        JP P, PATH_SCRIPT_1BBE ; ROM $1BBA: F2 BE 1B
        XOR A ; ROM $1BBD: AF

; CONTROL-FLOW BLOCK PATH_SCRIPT_1BBE @ $1BBE; branch/call target in native execution
PATH_SCRIPT_1BBE:
        LD ($2047),A ; ROM $1BBE: 32 47 20
        LD HL,$0DAF ; ROM $1BC1: 21 AF 0D
        LD DE,$3A0D ; ROM $1BC4: 11 0D 3A
        CALL LOAD_COPY_COUNT_FROM_STREAM ; ROM $1BC7: CD F7 1B
        LD HL,$1A14 ; ROM $1BCA: 21 14 1A
        LD A,($200D) ; ROM $1BCD: 3A 0D 20
        CALL LIMIT_EVENT_CODE_TO_THREE ; ROM $1BD0: CD D9 1B
        LD HL,$1A08 ; ROM $1BD3: 21 08 1A
        LD A,($200E) ; ROM $1BD6: 3A 0E 20

; FUNCTION LIMIT_EVENT_CODE_TO_THREE @ $1BD9
; Reduce nonzero event value to at most $03
LIMIT_EVENT_CODE_TO_THREE:
        AND A ; ROM $1BD9: A7
        RET Z ; ROM $1BDA: C8
        CP $03 ; ROM $1BDB: FE 03
        JP M, LOOP_SCRIPT_1BE2 ; ROM $1BDD: FA E2 1B
        LD A,$03 ; ROM $1BE0: 3E 03

; BACKEDGE LOOP LOOP_SCRIPT_1BE2 @ $1BE2; branch/call target in native execution
LOOP_SCRIPT_1BE2:
        PUSH AF ; ROM $1BE2: F5
        LD E,(HL) ; ROM $1BE3: 5E
        INC HL ; ROM $1BE4: 23
        LD D,(HL) ; ROM $1BE5: 56
        INC HL ; ROM $1BE6: 23
        PUSH DE ; ROM $1BE7: D5
        LD E,(HL) ; ROM $1BE8: 5E
        INC HL ; ROM $1BE9: 23
        LD D,(HL) ; ROM $1BEA: 56
        INC HL ; ROM $1BEB: 23
        EX (SP),HL ; ROM $1BEC: E3
        CALL LOAD_COPY_COUNT_FROM_STREAM ; ROM $1BED: CD F7 1B
        POP HL ; ROM $1BF0: E1
        POP AF ; ROM $1BF1: F1
        DEC A ; ROM $1BF2: 3D
        JP NZ, LOOP_SCRIPT_1BE2 ; ROM $1BF3: C2 E2 1B
        RET ; ROM $1BF6: C9

; FUNCTION LOAD_COPY_COUNT_FROM_STREAM @ $1BF7
; Read a 16-bit byte count and advance source
LOAD_COPY_COUNT_FROM_STREAM:
        LD C,(HL) ; ROM $1BF7: 4E
        INC HL ; ROM $1BF8: 23
        LD B,(HL) ; ROM $1BF9: 46
        INC HL ; ROM $1BFA: 23
        EX DE,HL ; ROM $1BFB: EB

; FUNCTION COPY_COUNTED_BYTES @ $1BFC
; Copy successive bytes from DE to HL using BC count
COPY_COUNTED_BYTES:
        PUSH BC ; ROM $1BFC: C5
        PUSH HL ; ROM $1BFD: E5

; BACKEDGE LOOP COPY_BYTES_LOOP @ $1BFE; branch/call target in native execution
COPY_BYTES_LOOP:
        LD A,(DE) ; ROM $1BFE: 1A
        INC DE ; ROM $1BFF: 13
        LD (HL),A ; ROM $1C00: 77
        INC HL ; ROM $1C01: 23
        DEC C ; ROM $1C02: 0D
        JP NZ, COPY_BYTES_LOOP ; ROM $1C03: C2 FE 1B
        POP HL ; ROM $1C06: E1
        LD BC,$0020 ; ROM $1C07: 01 20 00
        ADD HL,BC ; ROM $1C0A: 09
        POP BC ; ROM $1C0B: C1
        DEC B ; ROM $1C0C: 05
        JP NZ, COPY_COUNTED_BYTES ; ROM $1C0D: C2 FC 1B
        RET ; ROM $1C10: C9

; FUNCTION WORD_COPY_FIVE_BYTES @ $1C11 | original ROM
WORD_COPY_FIVE_BYTES:
; OPCODE $09 | 7 inline payload bytes | Read destination word and copy five inline bytes to RAM
        EX DE,HL ; ROM $1C11: EB
        LD E,(HL) ; ROM $1C12: 5E
        INC HL ; ROM $1C13: 23
        LD D,(HL) ; ROM $1C14: 56
        INC HL ; ROM $1C15: 23
        LD C,$05 ; ROM $1C16: 0E 05

; FUNCTION COPY_FIVE_BYTES_LOOP @ $1C18
; Transfer a 5-byte script payload to decreasing RAM addresses
COPY_FIVE_BYTES_LOOP:
        LD A,(HL) ; ROM $1C18: 7E
        INC HL ; ROM $1C19: 23
        LD (DE),A ; ROM $1C1A: 12
        DEC DE ; ROM $1C1B: 1B
        DEC C ; ROM $1C1C: 0D
        JP NZ, COPY_FIVE_BYTES_LOOP ; ROM $1C1D: C2 18 1C
        LD (BH_SCRIPT_PC_RAM),HL ; ROM $1C20: 22 06 20
        RET ; ROM $1C23: C9

; FUNCTION WORD_RENDER @ $1C24 | original ROM
WORD_RENDER:
; OPCODE $0A | 0 inline payload bytes | Format two native display fields using $200D/$2029 and $2400
        LD DE,$200D ; ROM $1C24: 11 0D 20
        LD BC,$2029 ; ROM $1C27: 01 29 20
        CALL FORMAT_TWO_SCORE_NIBBLES ; ROM $1C2A: CD 44 1C
        INC DE ; ROM $1C2D: 13
        CALL FORMAT_TWO_SCORE_NIBBLES ; ROM $1C2E: CD 44 1C
        LD DE,$2400 ; ROM $1C31: 11 00 24
        LD HL,$2029 ; ROM $1C34: 21 29 20
        LD A,$02 ; ROM $1C37: 3E 02
        CALL DISPLAY_ENCODED_TEXT ; ROM $1C39: CD 30 01
        LD DE,$241E ; ROM $1C3C: 11 1E 24
        LD A,$02 ; ROM $1C3F: 3E 02
        JP DISPLAY_ENCODED_TEXT ; ROM $1C41: C3 30 01

; FUNCTION FORMAT_TWO_SCORE_NIBBLES @ $1C44
; Convert two nibbles from (DE) into display character bytes at (BC)
FORMAT_TWO_SCORE_NIBBLES:
        LD A,(DE) ; ROM $1C44: 1A
        RRA ; ROM $1C45: 1F
        RRA ; ROM $1C46: 1F
        RRA ; ROM $1C47: 1F
        RRA ; ROM $1C48: 1F
        AND $0F ; ROM $1C49: E6 0F
        JP NZ, FORMAT_SCORE_NIBBLE_TAIL ; ROM $1C4B: C2 50 1C
        LD A,$10 ; ROM $1C4E: 3E 10

; FUNCTION FORMAT_SCORE_NIBBLE_TAIL @ $1C50
; Write high/low score digits to two-byte display buffer
FORMAT_SCORE_NIBBLE_TAIL:
        ADD A,$30 ; ROM $1C50: C6 30
        LD (BC),A ; ROM $1C52: 02
        INC BC ; ROM $1C53: 03
        LD A,(DE) ; ROM $1C54: 1A
        AND $0F ; ROM $1C55: E6 0F
        ADD A,$30 ; ROM $1C57: C6 30
        LD (BC),A ; ROM $1C59: 02
        INC BC ; ROM $1C5A: 03
        RET ; ROM $1C5B: C9

; FUNCTION WORD_IF_RAM_ZERO @ $1C5C | original ROM
WORD_IF_RAM_ZERO:
; OPCODE $0B | 4 inline payload bytes | Conditional script branch: RAM test address and target address
        EX DE,HL ; ROM $1C5C: EB
        LD C,(HL) ; ROM $1C5D: 4E
        INC HL ; ROM $1C5E: 23
        LD B,(HL) ; ROM $1C5F: 46
        INC HL ; ROM $1C60: 23
        LD E,(HL) ; ROM $1C61: 5E
        INC HL ; ROM $1C62: 23
        LD D,(HL) ; ROM $1C63: 56
        INC HL ; ROM $1C64: 23
        LD A,(BC) ; ROM $1C65: 0A
        AND A ; ROM $1C66: A7
        JP NZ, PATH_SCRIPT_1C6B ; ROM $1C67: C2 6B 1C
        EX DE,HL ; ROM $1C6A: EB

; CONTROL-FLOW BLOCK PATH_SCRIPT_1C6B @ $1C6B; branch/call target in native execution
PATH_SCRIPT_1C6B:
        LD (BH_SCRIPT_PC_RAM),HL ; ROM $1C6B: 22 06 20
        RET ; ROM $1C6E: C9

; FUNCTION WORD_RENDER_2 @ $1C6F | original ROM
WORD_RENDER_2:
; OPCODE $0C | 0 inline payload bytes | Configure native copy/render operation for screen state
        LD HL,$3A0D ; ROM $1C6F: 21 0D 3A
        LD DE,$20BD ; ROM $1C72: 11 BD 20
        LD BC,$2406 ; ROM $1C75: 01 06 24
        JP COPY_COUNTED_BYTES ; ROM $1C78: C3 FC 1B

; FUNCTION WORD_NATIVE_TRANSFER @ $1C7B | original ROM
WORD_NATIVE_TRANSFER:
; OPCODE $0F | 2 inline payload bytes | Fetch inline native entry address and JP (HL)
        CALL FETCH_SCRIPT_WORD ; ROM $1C7B: CD 8B 1C
        JP (HL) ; ROM $1C7E: E9

; FUNCTION WORD_ARM_CALLBACK @ $1C7F | original ROM
WORD_ARM_CALLBACK:
; OPCODE $10 | 2 inline payload bytes | Conditional store of inline native callback to RAM $2000
        CALL FETCH_SCRIPT_WORD ; ROM $1C7F: CD 8B 1C
        LD A,($200A) ; ROM $1C82: 3A 0A 20
        AND A ; ROM $1C85: A7
        RET Z ; ROM $1C86: C8

; FUNCTION STORE_PENDING_NATIVE_ADDRESS @ $1C87
; Save HL into RAM $2000 as native continuation
STORE_PENDING_NATIVE_ADDRESS:
        LD ($2000),HL ; ROM $1C87: 22 00 20
        RET ; ROM $1C8A: C9

; FUNCTION FETCH_SCRIPT_WORD @ $1C8B | Read little-endian inline script address and update $2006
FETCH_SCRIPT_WORD:
        EX DE,HL ; ROM $1C8B: EB
        LD E,(HL) ; ROM $1C8C: 5E
        INC HL ; ROM $1C8D: 23
        LD D,(HL) ; ROM $1C8E: 56
        INC HL ; ROM $1C8F: 23
        LD (BH_SCRIPT_PC_RAM),HL ; ROM $1C90: 22 06 20
        EX DE,HL ; ROM $1C93: EB
        RET ; ROM $1C94: C9

; FUNCTION SCRIPT_NATIVE_TRANSFER_1C95 @ $1C95 | original ROM
SCRIPT_NATIVE_TRANSFER_1C95:
; Native destination of script $1AE8 opcode $0F, address bytes 95 1C.
        LD A,($2012) ; ROM $1C95: 3A 12 20
        LD C,$05 ; ROM $1C98: 0E 05
        CP $04 ; ROM $1C9A: FE 04
        JP NC, PATH_SCRIPT_1CB0 ; ROM $1C9C: D2 B0 1C
        DEC A ; ROM $1C9F: 3D
        RLCA ; ROM $1CA0: 07
        RLCA ; ROM $1CA1: 07
        LD B,A ; ROM $1CA2: 47
        IN A,($02) ; ROM $1CA3: DB 02
        AND $03 ; ROM $1CA5: E6 03
        OR B ; ROM $1CA7: B0
        LD C,A ; ROM $1CA8: 4F
        LD B,$00 ; ROM $1CA9: 06 00
        LD HL,$1D17 ; ROM $1CAB: 21 17 1D
        ADD HL,BC ; ROM $1CAE: 09
        LD C,(HL) ; ROM $1CAF: 4E

; CONTROL-FLOW BLOCK PATH_SCRIPT_1CB0 @ $1CB0; branch/call target in native execution
PATH_SCRIPT_1CB0:
        LD DE,$2800 ; ROM $1CB0: 11 00 28
        LD DE,$2800 ; ROM $1CB3: 11 00 28

; BACKEDGE LOOP LOOP_SCRIPT_1CB6 @ $1CB6; branch/call target in native execution
LOOP_SCRIPT_1CB6:
        INC B ; ROM $1CB6: 04
        LD A,C ; ROM $1CB7: 79
        AND A ; ROM $1CB8: A7
        RRA ; ROM $1CB9: 1F
        LD C,A ; ROM $1CBA: 4F
        JP NC, PATH_SCRIPT_1CCE ; ROM $1CBB: D2 CE 1C
        PUSH BC ; ROM $1CBE: C5
        PUSH DE ; ROM $1CBF: D5
        LD A,B ; ROM $1CC0: 78
        CALL DRAW_INDEXED_CHARACTER ; ROM $1CC1: CD 6E 1B
        POP HL ; ROM $1CC4: E1
        LD DE,$0200 ; ROM $1CC5: 11 00 02
        ADD HL,DE ; ROM $1CC8: 19
        EX DE,HL ; ROM $1CC9: EB
        POP BC ; ROM $1CCA: C1
        JP LOOP_SCRIPT_1CB6 ; ROM $1CCB: C3 B6 1C

; CONTROL-FLOW BLOCK PATH_SCRIPT_1CCE @ $1CCE; branch/call target in native execution
PATH_SCRIPT_1CCE:
        JP NZ, LOOP_SCRIPT_1CB6 ; ROM $1CCE: C2 B6 1C

; BACKEDGE LOOP LOOP_SCRIPT_1CD1 @ $1CD1; branch/call target in native execution
LOOP_SCRIPT_1CD1:
        OUT ($04),A ; ROM $1CD1: D3 04
        IN A,($02) ; ROM $1CD3: DB 02
        CPL ; ROM $1CD5: 2F
        AND $A0 ; ROM $1CD6: E6 A0
        JP Z, LOOP_SCRIPT_1CD1 ; ROM $1CD8: CA D1 1C
        RLCA ; ROM $1CDB: 07
        AND $01 ; ROM $1CDC: E6 01
        LD C,A ; ROM $1CDE: 4F
        IN A,($02) ; ROM $1CDF: DB 02
        RLCA ; ROM $1CE1: 07
        AND $06 ; ROM $1CE2: E6 06
        OR C ; ROM $1CE4: B1
        LD C,A ; ROM $1CE5: 4F
        LD B,$00 ; ROM $1CE6: 06 00
        LD HL,$1D23 ; ROM $1CE8: 21 23 1D
        ADD HL,BC ; ROM $1CEB: 09
        LD B,(HL) ; ROM $1CEC: 46
        LD HL,$2012 ; ROM $1CED: 21 12 20
        LD A,(HL) ; ROM $1CF0: 7E
        SUB B ; ROM $1CF1: 90
        JP M, LOOP_SCRIPT_1CD1 ; ROM $1CF2: FA D1 1C
        DI ; ROM $1CF5: F3
        LD A,(HL) ; ROM $1CF6: 7E
        SUB B ; ROM $1CF7: 90
        LD (HL),A ; ROM $1CF8: 77
        LD A,C ; ROM $1CF9: 79
        AND $01 ; ROM $1CFA: E6 01
        DEC A ; ROM $1CFC: 3D
        LD ($2011),A ; ROM $1CFD: 32 11 20
        DEC A ; ROM $1D00: 3D
        LD ($200A),A ; ROM $1D01: 32 0A 20
        IN A,($02) ; ROM $1D04: DB 02
        AND $0C ; ROM $1D06: E6 0C
        RLCA ; ROM $1D08: 07
        RLCA ; ROM $1D09: 07
        ADD A,$64 ; ROM $1D0A: C6 64
        LD ($2008),A ; ROM $1D0C: 32 08 20
        XOR A ; ROM $1D0F: AF
        LD ($200D),A ; ROM $1D10: 32 0D 20
        LD ($200E),A ; ROM $1D13: 32 0E 20
        RET ; ROM $1D16: C9
; Controller-direction values indexed by input handler $1C95.
CONTROLLER_DIRECTION_TABLE_A:
        DB $2B,$05,$08,$08,$05,$05,$33,$05,$05,$05,$2B,$05 ; $1D17 controller direction lookup bytes
; Alternate controller-direction values from $1C95.
CONTROLLER_DIRECTION_TABLE_B:
        DB $01,$02,$01,$01,$02,$04,$02,$02 ; $1D23 controller direction lookup bytes

; FUNCTION WORD_SCORE_SOUND @ $1D2B | original ROM
WORD_SCORE_SOUND:
; OPCODE $0D | 0 inline payload bytes | Update score/sound state after testing $2049
        LD A,($2049) ; ROM $1D2B: 3A 49 20
        AND A ; ROM $1D2E: A7
        RET NZ ; ROM $1D2F: C0
        LD A,$01 ; ROM $1D30: 3E 01
        CALL CALCULATE_PLAYER_POSITION_DELTA ; ROM $1D32: CD C2 17
        LD ($2071),A ; ROM $1D35: 32 71 20
        LD HL,$206E ; ROM $1D38: 21 6E 20
        LD A,(HL) ; ROM $1D3B: 7E
        AND $0F ; ROM $1D3C: E6 0F
        OR B ; ROM $1D3E: B0
        LD (HL),A ; ROM $1D3F: 77
        DEC HL ; ROM $1D40: 2B
        LD A,(HL) ; ROM $1D41: 7E
        OR $42 ; ROM $1D42: F6 42
        LD (HL),A ; ROM $1D44: 77
        JP PATH_INPUT_1661 ; ROM $1D45: C3 61 16

; FUNCTION WORD_CHECK_STATUS @ $1D48 | original ROM
WORD_CHECK_STATUS:
; OPCODE $0E | 0 inline payload bytes | Test game status RAM $2012; native branch to $16D1
        LD A,($2012) ; ROM $1D48: 3A 12 20
        AND A ; ROM $1D4B: A7
        JP NZ, LOOP_INPUT_16D1 ; ROM $1D4C: C2 D1 16
        RET ; ROM $1D4F: C9

; === GAME_LOOKUP_PAIRS | $1D50 ===
GAME_LOOKUP_PAIRS:
        DB $00,$00,$3F,$13,$1D,$16,$33,$18,$3F,$1A,$05,$1D ; $1D50 game lookup / coordinates
        DB $01,$1F,$39,$20,$27,$22,$11,$24,$35,$25,$13,$27 ; $1D5C game lookup / coordinates
        DB $2B,$28,$3F,$29,$0F,$2B,$19,$2C,$1F,$2D,$21,$2E ; $1D68 game lookup / coordinates
        DB $21,$2F,$1D,$30,$15,$31,$09,$32,$3B,$32,$29,$33 ; $1D74 game lookup / coordinates
        DB $17,$34,$3F,$34,$27,$35,$0D,$36,$31,$36,$11,$37 ; $1D80 game lookup / coordinates
        DB $31,$37,$0F,$38,$2B,$38,$05,$39,$1D,$39,$35,$39 ; $1D8C game lookup / coordinates
        DB $0B,$3A,$21,$3A,$84,$06,$14,$02,$12,$03,$11,$01 ; $1D98 game lookup / coordinates
        DB $0F,$0A,$11,$01,$08,$01,$08,$04,$0D,$01,$0D,$01 ; $1DA4 game lookup / coordinates
        DB $0D,$03,$0D,$01,$0C,$02,$0D,$0A,$0F,$00,$84,$01 ; $1DB0 game lookup / coordinates
        DB $15,$02,$00,$02,$0E,$01,$11,$03,$10,$03,$0C,$00 ; $1DBC game lookup / coordinates
        DB $84,$04,$0F,$03,$0F,$01,$0F,$04,$0F,$03,$12,$01 ; $1DC8 game lookup / coordinates
        DB $11,$03,$11,$01,$0F,$03,$0F,$01,$0E,$08,$0F,$00 ; $1DD4 game lookup / coordinates
        DB $84,$02,$08,$01,$0D,$01,$0D,$02,$11,$0A,$14,$01 ; $1DE0 game lookup / coordinates
        DB $14,$01,$14,$02,$11,$02,$0D,$0A,$11,$00,$86,$03 ; $1DEC game lookup / coordinates
        DB $0A,$01,$0A,$06,$0F,$03,$0A,$01,$0F,$06,$13,$03 ; $1DF8 game lookup / coordinates
        DB $0A,$01,$0F,$02,$13,$03,$0A,$01,$0F,$02,$13,$03 ; $1E04 game lookup / coordinates
        DB $0A,$01,$0F,$06,$13,$03,$0F,$01,$13,$04,$16,$02 ; $1E10 game lookup / coordinates
        DB $13,$02,$0F,$06,$0A,$03,$0A,$01,$0A,$06,$0F,$00 ; $1E1C game lookup / coordinates
        DB $40,$40,$40,$40,$40,$40,$55,$47,$48,$5B,$50,$4F ; $1E28 game lookup / coordinates
        DB $57,$5B,$5A,$41,$50,$5B,$57,$41,$4D,$5B,$42,$41 ; $1E34 game lookup / coordinates
        DB $4D,$5B,$54,$48,$55,$44,$55,$4D,$46,$5B,$41,$52 ; $1E40 game lookup / coordinates
        DB $47,$5B ; $1E4C game lookup / coordinates

; === GAME_MESSAGE_STREAM | $1E4E ===
GAME_MESSAGE_STREAM:
        DB $8D,$27,"TO@START@G" ; $1E4E encoded instruction text | text ..TO@START@G
        DB $41,$4D,$45,$95,$2B,"PRESS@",$31 ; $1E5A encoded instruction text | text AME..PRESS@.
        DB "@PLAYER@BUTT" ; $1E66 encoded instruction text | text @PLAYER@BUTT
        DB $4F,$4E,$9A,$2D,"PRESS@",$31,$40 ; $1E72 encoded instruction text | text ON..PRESS@.@
        DB $4F,$52,$40,$32,"@PLAYER@" ; $1E7E encoded instruction text | text OR@.@PLAYER@
        DB "BUTTON",$92,$29,"INSE" ; $1E8A encoded instruction text | text BUTTON..INSE
        DB $52,$54,$40,$31,"@MORE@CO" ; $1E96 encoded instruction text | text RT@.@MORE@CO
        DB $49,$4E,$93,$2A,"INSERT@",$32 ; $1EA2 encoded instruction text | text IN..INSERT@.
        DB "@MORE@COINS",$93 ; $1EAE encoded instruction text | text @MORE@COINS.
        DB $2A,"FOR@TWO@PLA" ; $1EBA encoded instruction text | text .FOR@TWO@PLA
        DB "YER@GAME",$89,$89,$24,$40 ; $1EC6 encoded instruction text | text YER@GAME...@
        DB "@@@@@@@@",$89,$25,$42,$4F ; $1ED2 encoded instruction text | text @@@@@@@@..BO
        DB "OT@HILL",$8B,$26,$49,$4E,$53 ; $1EDE encoded instruction text | text OT@HILL..INS
        DB "ERT@COIN@",$89,$24,$47 ; $1EEA encoded instruction text | text ERT@COIN@..G
        DB "ET@READY",$89,$24,$40,$40 ; $1EF6 encoded instruction text | text ET@READY..@@
        DB "DRAW[@@",$8C,$5C,$5C,$5C,$5C ; $1F02 encoded instruction text | text DRAW.@@.....
        DB $5C,$5C,$20,$5C,$5C,$5C,$5C,$5C,$5C,$89,$24,$47 ; $1F0E encoded instruction text | text ...........G
        DB "AME@OVER",$87,$53,$48,$4F ; $1F1A encoded instruction text | text AME@OVER.SHO
        DB $54,$13,$4D,$45,$5B,$87,"@@@@",$13,$40 ; $1F26 encoded instruction text | text T.ME..@@@@.@
        DB $40,$40,$9A,$27,"TWO@PLAY" ; $1F32 encoded instruction text | text @@..TWO@PLAY
        DB "ER@OR",$1D,"SINGLE" ; $1F3E encoded instruction text | text ER@OR.SINGLE
        DB "@PLAYER",$B2,$2A,$55,$53,$45 ; $1F4A encoded instruction text | text @PLAYER..USE
        DB "@PLAYER@",$31,$40,$48,$41 ; $1F56 encoded instruction text | text @PLAYER@.@HA
        DB "NDLES",$28,"COMPUT" ; $1F62 encoded instruction text | text NDLES.COMPUT
        DB "ER@CONTROLS@" ; $1F6E encoded instruction text | text ER@CONTROLS@
        DB "OTHER@COWBOY" ; $1F7A encoded instruction text | text OTHER@COWBOY
        DB $99,$2D,"MAY@THE@BE" ; $1F86 encoded instruction text | text ..MAY@THE@BE
        DB "TTER@COWBOY@" ; $1F92 encoded instruction text | text TTER@COWBOY@
        DB $57,$49,$4E,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1F9E ROM padding
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FAA ROM padding
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FB6 ROM padding
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FC2 ROM padding
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FCE ROM padding
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FDA ROM padding
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FE6 ROM padding
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FF2 ROM padding
        DB $FF,$FF ; $1FFE ROM padding
