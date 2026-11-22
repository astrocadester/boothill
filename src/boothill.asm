;*******************************************************************************
; BOOT HILL (1977)
;*******************************************************************************
; Midway arcade game developed by Dave Nutting Associates (DNA).
; CPU       : Intel 8080
; Software  : Native game services and a 16-word indexed-bytecode interpreter
; ROM       : romh.cpu / romg.cpu / romf.cpu / rome.cpu
; Build     : zmac v1.3, four original 2 KB ROM devices
;
; Original ROM art, opcode streams, parameters, and native algorithms are kept.
; Address comments on major entry points identify their source ROM location.
;*******************************************************************************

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

; RESET_ENTRY ($0000)
RESET_ENTRY:
        NOP
        NOP
        XOR A
        OUT ($03),A
        JP BOOT_TEST_VIDEO_RAM

; IRQ_ENTRY_08 ($0008)
IRQ_ENTRY_08:
        PUSH AF
        PUSH BC
        PUSH DE
        PUSH HL
        JP IRQ_FRAME_PHASE_A
; IRQ 08 terminator/padding before vector $0010
IRQ_VECTOR_PADDING_000F:
        DB $00 ; $000F byte between two interrupt vectors

; IRQ_ENTRY_10 ($0010)
IRQ_ENTRY_10:
        PUSH AF
        PUSH BC
        PUSH DE
        PUSH HL
        JP IRQ_FRAME_PHASE_B

; boot test video ram ($0017).
; Startup hardware and video-memory test entry
BOOT_TEST_VIDEO_RAM:
        IN A,($02)
        AND $10
        JP Z, INITIALIZE_RUNTIME_AND_SCRIPT
        LD B,$01
        LD DE,$0000

; BOOT_RAM_FORWARD_BEGIN ($0023)
BOOT_RAM_FORWARD_BEGIN:
        LD HL,$2000

; BOOT_RAM_FORWARD_WRITE_TEST ($0026)
BOOT_RAM_FORWARD_WRITE_TEST:
        OUT ($04),A
        LD (HL),B
        LD A,(HL)
        XOR B
        JP Z, BOOT_RAM_ADVANCE_FORWARD
        LD C,A
        LD A,L
        AND $01
        LD A,C
        JP NZ, BOOT_RAM_ACCUMULATE_LOW_BYTE
        OR D
        LD D,A
        JP BOOT_RAM_ADVANCE_FORWARD

; BOOT_RAM_ACCUMULATE_LOW_BYTE ($003B)
BOOT_RAM_ACCUMULATE_LOW_BYTE:
        OR E
        LD E,A

; BOOT_RAM_ADVANCE_FORWARD ($003D)
BOOT_RAM_ADVANCE_FORWARD:
        INC HL
        LD A,H
        CP $40
        JP NZ, BOOT_RAM_FORWARD_WRITE_TEST

; BOOT_RAM_REVERSE_SWEEP ($0044)
BOOT_RAM_REVERSE_SWEEP:
        OUT ($04),A
        DEC HL
        LD A,H
        CP $1F
        JP Z, BOOT_RAM_CLEAR_SWEEP
        LD A,(HL)
        XOR B
        JP Z, BOOT_RAM_INVERT_TEST_PATTERN
        LD C,A
        LD A,L
        AND $01
        LD A,C
        JP NZ, BOOT_RAM_REVERSE_LOW_BYTE
        OR D
        LD D,A
        JP BOOT_RAM_INVERT_TEST_PATTERN

; BOOT_RAM_REVERSE_LOW_BYTE ($005F)
BOOT_RAM_REVERSE_LOW_BYTE:
        OR E
        LD E,A

; BOOT_RAM_INVERT_TEST_PATTERN ($0061)
BOOT_RAM_INVERT_TEST_PATTERN:
        LD A,B
        CPL
        LD (HL),A
        XOR (HL)
        JP Z, BOOT_RAM_REVERSE_SWEEP
        LD C,A
        LD A,L
        AND $01
        LD A,C
        JP NZ, BOOT_RAM_TRACK_LOW_BYTE
        OR D
        LD D,A
        JP BOOT_RAM_REVERSE_CONTINUE

; BOOT_RAM_TRACK_LOW_BYTE ($0075)
BOOT_RAM_TRACK_LOW_BYTE:
        OR E
        LD E,A

; BOOT_RAM_REVERSE_CONTINUE ($0077)
BOOT_RAM_REVERSE_CONTINUE:
        JP BOOT_RAM_REVERSE_SWEEP

; BOOT_RAM_CLEAR_SWEEP ($007A)
BOOT_RAM_CLEAR_SWEEP:
        OUT ($04),A
        INC HL
        LD A,H
        CP $40
        JP Z, BOOT_RAM_TEST_COMPLETE
        LD A,B
        CPL
        XOR (HL)
        JP Z, BOOT_RAM_CLEAR_CELL
        LD C,A
        LD A,L
        AND $01
        LD A,C
        JP NZ, BOOT_RAM_CLEAR_LOW_BYTE
        OR D
        LD D,A
        JP BOOT_RAM_CLEAR_CELL

; BOOT_RAM_CLEAR_LOW_BYTE ($0096)
BOOT_RAM_CLEAR_LOW_BYTE:
        OR E
        LD E,A

; BOOT_RAM_CLEAR_CELL ($0098)
BOOT_RAM_CLEAR_CELL:
        XOR A
        LD (HL),A
        JP BOOT_RAM_CLEAR_SWEEP

; BOOT_RAM_TEST_COMPLETE ($009D)
BOOT_RAM_TEST_COMPLETE:
        LD A,B
        RLCA
        LD B,A
        JP NC, BOOT_RAM_FORWARD_BEGIN
        LD A,D
        OR E
        JP Z, BOOT_ROM_CHECK_BEGIN
        EX DE,HL
        LD SP,HL
        LD DE,$2000
        LD B,$00

; BOOT_CHECKSUM_WORD_BEGIN ($00AF)
BOOT_CHECKSUM_WORD_BEGIN:
        LD HL,$0000
        ADD HL,SP
        LD C,$10

; BOOT_CHECKSUM_SHIFT ($00B5)
BOOT_CHECKSUM_SHIFT:
        XOR A
        ADD HL,HL
        JP C, BOOT_CHECKSUM_EMIT_BIT
        CPL

; BOOT_CHECKSUM_EMIT_BIT ($00BB)
BOOT_CHECKSUM_EMIT_BIT:
        LD (DE),A
        INC DE
        LD A,$08
        LD (DE),A
        INC DE
        DEC C
        JP NZ, BOOT_CHECKSUM_SHIFT
        DEC B
        JP NZ, BOOT_CHECKSUM_WORD_BEGIN
        JP ERROR_OUTPUT_HALT_LOOP

; BOOT_ROM_CHECK_BEGIN ($00CC)
BOOT_ROM_CHECK_BEGIN:
        LD SP,$2400
        LD HL,$0000
        LD DE,$0000
        LD C,$04

; FINISH_STARTUP_CHECKSUM_PATH ($00D7)
FINISH_STARTUP_CHECKSUM_PATH:
        XOR A

; accumulate rom checksum ($00D8).
; Sum a ROM span and compare against the checksum table
ACCUMULATE_ROM_CHECKSUM:
        ADD A,(HL)
        OUT ($04),A
        INC HL
        LD B,A
        LD A,C
        CP H
        LD A,B
        JP NZ, ACCUMULATE_ROM_CHECKSUM
        PUSH HL
        LD HL,$011F
        ADD HL,DE
        CP (HL)
        LD A,$40
        JP Z, BOOT_ROM_COMPARE_CONTINUE
        LD HL,$2000
        INC (HL)
        LD HL,$0128
        ADD HL,DE
        LD A,(HL)

; BOOT_ROM_COMPARE_CONTINUE ($00F7)
BOOT_ROM_COMPARE_CONTINUE:
        LD HL,$2029
        ADD HL,DE
        LD (HL),A
        POP HL
        INC DE
        INC C
        INC C
        INC C
        INC C
        LD A,$24
        CP C
        JP NZ, FINISH_STARTUP_CHECKSUM_PATH
        LD HL,$2029
        LD A,($2000)
        AND A
        JP Z,RESET_ENTRY
        LD DE,$3008
        LD A,$08
        CALL DISPLAY_ENCODED_TEXT

; error output halt loop ($011A).
; Endless output-port signal loop
ERROR_OUTPUT_HALT_LOOP:
        OUT ($04),A
        JP ERROR_OUTPUT_HALT_LOOP
; Compared by ACCUMULATE_ROM_CHECKSUM via HL=$011F and DE offset.
BOOT_ROM_CHECKSUM_REFERENCE:
        DB $00,$CA,$40,$19,$47,$E8,$B8,$00,$BC,$48,$48,$47 ; $011F boot-time checksum/reference signature bytes
        DB $47,$46,$46,$45,$44 ; $012B boot-time checksum/reference signature bytes

; Interpret encoded character stream into display bytes ($0130).
DISPLAY_ENCODED_TEXT:
        PUSH AF

; SCAN_ENCODED_MESSAGE_RECORD ($0131)
SCAN_ENCODED_MESSAGE_RECORD:
        LD A,(HL)
        INC HL
        AND A
        JP M, SCAN_ENCODED_MESSAGE_RECORD
        SUB $30
        JP P, SELECT_TEXT_GLYPH_ROW
        LD B,A

; ADVANCE_TEXT_SCREEN_COLUMN ($013D)
ADVANCE_TEXT_SCREEN_COLUMN:
        INC DE
        LD A,E
        AND $1F
        JP NZ, ADVANCE_MESSAGE_RENDER_COUNTER
        INC D
        INC D

; ADVANCE_MESSAGE_RENDER_COUNTER ($0146)
ADVANCE_MESSAGE_RENDER_COUNTER:
        INC B
        JP NZ, ADVANCE_TEXT_SCREEN_COLUMN
        JP SCAN_ENCODED_MESSAGE_RECORD

; SELECT_TEXT_GLYPH_ROW ($014D)
SELECT_TEXT_GLYPH_ROW:
        PUSH HL
        PUSH DE
        INC A
        CP $0B
        JP M, LOAD_TEXT_FONT_ADDRESS
        SUB $06

; LOAD_TEXT_FONT_ADDRESS ($0157)
LOAD_TEXT_FONT_ADDRESS:
        LD HL,$0171
        LD BC,$000A

; INDEX_TEXT_GLYPH_ROW ($015D)
INDEX_TEXT_GLYPH_ROW:
        ADD HL,BC
        DEC A
        JP NZ, INDEX_TEXT_GLYPH_ROW
        EX DE,HL
        LD BC,$0020
        LD A,$0A

; COPY_TEXT_GLYPH_BITMAP ($0168)
COPY_TEXT_GLYPH_BITMAP:
        PUSH AF
        LD A,(DE)
        INC DE
        LD (HL),A
        ADD HL,BC
        POP AF
        DEC A
        JP NZ, COPY_TEXT_GLYPH_BITMAP
        POP DE
        POP HL
        INC DE
        POP AF
        DEC A
        JP NZ,$0130
        RET

; ROM font is 37 glyphs x 10 scanlines = 370 bytes ($017B-$02EC).
; DISPLAY_ENCODED_TEXT selects a glyph with $0171 + 10 * decoded index.
; Encoded $30-$39 select 0-9, $40 selects blank, $41-$5A select A-Z.
; Glyph pixels are 8 bits wide, MSB at the left; rows descend top to bottom.
GFX_FONT_ROWS:

FONT_DIGIT_0:
        DB $3C    ; $00 ..####..
        DB $7E    ; $01 .######.
        DB $66    ; $02 .##..##.
        DB $66    ; $03 .##..##.
        DB $66    ; $04 .##..##.
        DB $66    ; $05 .##..##.
        DB $66    ; $06 .##..##.
        DB $66    ; $07 .##..##.
        DB $7E    ; $08 .######.
        DB $3C    ; $09 ..####..

FONT_DIGIT_1:
        DB $18    ; $00 ...##...
        DB $1C    ; $01 ...###..
        DB $18    ; $02 ...##...
        DB $18    ; $03 ...##...
        DB $18    ; $04 ...##...
        DB $18    ; $05 ...##...
        DB $18    ; $06 ...##...
        DB $18    ; $07 ...##...
        DB $3C    ; $08 ..####..
        DB $3C    ; $09 ..####..

FONT_DIGIT_2:
        DB $3C    ; $00 ..####..
        DB $7E    ; $01 .######.
        DB $66    ; $02 .##..##.
        DB $60    ; $03 .##.....
        DB $7C    ; $04 .#####..
        DB $3E    ; $05 ..#####.
        DB $06    ; $06 .....##.
        DB $06    ; $07 .....##.
        DB $7E    ; $08 .######.
        DB $7E    ; $09 .######.

FONT_DIGIT_3:
        DB $3C    ; $00 ..####..
        DB $7E    ; $01 .######.
        DB $66    ; $02 .##..##.
        DB $60    ; $03 .##.....
        DB $38    ; $04 ..###...
        DB $78    ; $05 .####...
        DB $60    ; $06 .##.....
        DB $66    ; $07 .##..##.
        DB $7E    ; $08 .######.
        DB $3C    ; $09 ..####..

FONT_DIGIT_4:
        DB $66    ; $00 .##..##.
        DB $66    ; $01 .##..##.
        DB $66    ; $02 .##..##.
        DB $66    ; $03 .##..##.
        DB $7E    ; $04 .######.
        DB $7E    ; $05 .######.
        DB $60    ; $06 .##.....
        DB $60    ; $07 .##.....
        DB $60    ; $08 .##.....
        DB $60    ; $09 .##.....

FONT_DIGIT_5:
        DB $3E    ; $00 ..#####.
        DB $3E    ; $01 ..#####.
        DB $06    ; $02 .....##.
        DB $06    ; $03 .....##.
        DB $3E    ; $04 ..#####.
        DB $7E    ; $05 .######.
        DB $60    ; $06 .##.....
        DB $66    ; $07 .##..##.
        DB $7E    ; $08 .######.
        DB $3C    ; $09 ..####..

FONT_DIGIT_6:
        DB $3C    ; $00 ..####..
        DB $3E    ; $01 ..#####.
        DB $06    ; $02 .....##.
        DB $06    ; $03 .....##.
        DB $3E    ; $04 ..#####.
        DB $7E    ; $05 .######.
        DB $66    ; $06 .##..##.
        DB $66    ; $07 .##..##.
        DB $7E    ; $08 .######.
        DB $3C    ; $09 ..####..

FONT_DIGIT_7:
        DB $7E    ; $00 .######.
        DB $7E    ; $01 .######.
        DB $60    ; $02 .##.....
        DB $70    ; $03 .###....
        DB $30    ; $04 ..##....
        DB $38    ; $05 ..###...
        DB $18    ; $06 ...##...
        DB $1C    ; $07 ...###..
        DB $0C    ; $08 ....##..
        DB $0C    ; $09 ....##..

FONT_DIGIT_8:
        DB $3C    ; $00 ..####..
        DB $7E    ; $01 .######.
        DB $66    ; $02 .##..##.
        DB $66    ; $03 .##..##.
        DB $3C    ; $04 ..####..
        DB $7E    ; $05 .######.
        DB $66    ; $06 .##..##.
        DB $66    ; $07 .##..##.
        DB $7E    ; $08 .######.
        DB $3C    ; $09 ..####..

FONT_DIGIT_9:
        DB $3C    ; $00 ..####..
        DB $7E    ; $01 .######.
        DB $66    ; $02 .##..##.
        DB $66    ; $03 .##..##.
        DB $7E    ; $04 .######.
        DB $7C    ; $05 .#####..
        DB $60    ; $06 .##.....
        DB $60    ; $07 .##.....
        DB $7C    ; $08 .#####..
        DB $3C    ; $09 ..####..

FONT_SPACE:
        DB $00    ; $00 ........
        DB $00    ; $01 ........
        DB $00    ; $02 ........
        DB $00    ; $03 ........
        DB $00    ; $04 ........
        DB $00    ; $05 ........
        DB $00    ; $06 ........
        DB $00    ; $07 ........
        DB $00    ; $08 ........
        DB $00    ; $09 ........

FONT_A:
        DB $18    ; $00 ...##...
        DB $3C    ; $01 ..####..
        DB $7E    ; $02 .######.
        DB $66    ; $03 .##..##.
        DB $66    ; $04 .##..##.
        DB $66    ; $05 .##..##.
        DB $7E    ; $06 .######.
        DB $7E    ; $07 .######.
        DB $66    ; $08 .##..##.
        DB $66    ; $09 .##..##.

FONT_B:
        DB $3E    ; $00 ..#####.
        DB $7E    ; $01 .######.
        DB $66    ; $02 .##..##.
        DB $66    ; $03 .##..##.
        DB $3E    ; $04 ..#####.
        DB $7E    ; $05 .######.
        DB $66    ; $06 .##..##.
        DB $66    ; $07 .##..##.
        DB $7E    ; $08 .######.
        DB $3E    ; $09 ..#####.

FONT_C:
        DB $3C    ; $00 ..####..
        DB $7E    ; $01 .######.
        DB $66    ; $02 .##..##.
        DB $06    ; $03 .....##.
        DB $06    ; $04 .....##.
        DB $06    ; $05 .....##.
        DB $06    ; $06 .....##.
        DB $66    ; $07 .##..##.
        DB $7E    ; $08 .######.
        DB $3C    ; $09 ..####..

FONT_D:
        DB $3E    ; $00 ..#####.
        DB $7E    ; $01 .######.
        DB $66    ; $02 .##..##.
        DB $66    ; $03 .##..##.
        DB $66    ; $04 .##..##.
        DB $66    ; $05 .##..##.
        DB $66    ; $06 .##..##.
        DB $66    ; $07 .##..##.
        DB $7E    ; $08 .######.
        DB $3E    ; $09 ..#####.

FONT_E:
        DB $7E    ; $00 .######.
        DB $7E    ; $01 .######.
        DB $06    ; $02 .....##.
        DB $06    ; $03 .....##.
        DB $3E    ; $04 ..#####.
        DB $3E    ; $05 ..#####.
        DB $06    ; $06 .....##.
        DB $06    ; $07 .....##.
        DB $7E    ; $08 .######.
        DB $7E    ; $09 .######.

FONT_F:
        DB $7E    ; $00 .######.
        DB $7E    ; $01 .######.
        DB $06    ; $02 .....##.
        DB $06    ; $03 .....##.
        DB $3E    ; $04 ..#####.
        DB $3E    ; $05 ..#####.
        DB $06    ; $06 .....##.
        DB $06    ; $07 .....##.
        DB $06    ; $08 .....##.
        DB $06    ; $09 .....##.

FONT_G:
        DB $3C    ; $00 ..####..
        DB $7E    ; $01 .######.
        DB $66    ; $02 .##..##.
        DB $06    ; $03 .....##.
        DB $06    ; $04 .....##.
        DB $76    ; $05 .###.##.
        DB $76    ; $06 .###.##.
        DB $66    ; $07 .##..##.
        DB $7E    ; $08 .######.
        DB $3C    ; $09 ..####..

FONT_H:
        DB $66    ; $00 .##..##.
        DB $66    ; $01 .##..##.
        DB $66    ; $02 .##..##.
        DB $66    ; $03 .##..##.
        DB $7E    ; $04 .######.
        DB $7E    ; $05 .######.
        DB $66    ; $06 .##..##.
        DB $66    ; $07 .##..##.
        DB $66    ; $08 .##..##.
        DB $66    ; $09 .##..##.

FONT_I:
        DB $3C    ; $00 ..####..
        DB $3C    ; $01 ..####..
        DB $18    ; $02 ...##...
        DB $18    ; $03 ...##...
        DB $18    ; $04 ...##...
        DB $18    ; $05 ...##...
        DB $18    ; $06 ...##...
        DB $18    ; $07 ...##...
        DB $3C    ; $08 ..####..
        DB $3C    ; $09 ..####..

FONT_J:
        DB $60    ; $00 .##.....
        DB $60    ; $01 .##.....
        DB $60    ; $02 .##.....
        DB $60    ; $03 .##.....
        DB $60    ; $04 .##.....
        DB $60    ; $05 .##.....
        DB $60    ; $06 .##.....
        DB $66    ; $07 .##..##.
        DB $7E    ; $08 .######.
        DB $3C    ; $09 ..####..

FONT_K:
        DB $66    ; $00 .##..##.
        DB $66    ; $01 .##..##.
        DB $76    ; $02 .###.##.
        DB $3E    ; $03 ..#####.
        DB $1E    ; $04 ...####.
        DB $1E    ; $05 ...####.
        DB $3E    ; $06 ..#####.
        DB $76    ; $07 .###.##.
        DB $66    ; $08 .##..##.
        DB $66    ; $09 .##..##.

FONT_L:
        DB $06    ; $00 .....##.
        DB $06    ; $01 .....##.
        DB $06    ; $02 .....##.
        DB $06    ; $03 .....##.
        DB $06    ; $04 .....##.
        DB $06    ; $05 .....##.
        DB $06    ; $06 .....##.
        DB $06    ; $07 .....##.
        DB $7E    ; $08 .######.
        DB $7E    ; $09 .######.

FONT_M:
        DB $C3    ; $00 ##....##
        DB $C3    ; $01 ##....##
        DB $E7    ; $02 ###..###
        DB $E7    ; $03 ###..###
        DB $FF    ; $04 ########
        DB $FF    ; $05 ########
        DB $DB    ; $06 ##.##.##
        DB $C3    ; $07 ##....##
        DB $C3    ; $08 ##....##
        DB $C3    ; $09 ##....##

FONT_N:
        DB $66    ; $00 .##..##.
        DB $66    ; $01 .##..##.
        DB $6E    ; $02 .##.###.
        DB $6E    ; $03 .##.###.
        DB $7E    ; $04 .######.
        DB $7E    ; $05 .######.
        DB $76    ; $06 .###.##.
        DB $76    ; $07 .###.##.
        DB $66    ; $08 .##..##.
        DB $66    ; $09 .##..##.

FONT_O:
        DB $3C    ; $00 ..####..
        DB $7E    ; $01 .######.
        DB $66    ; $02 .##..##.
        DB $66    ; $03 .##..##.
        DB $66    ; $04 .##..##.
        DB $66    ; $05 .##..##.
        DB $66    ; $06 .##..##.
        DB $66    ; $07 .##..##.
        DB $7E    ; $08 .######.
        DB $3C    ; $09 ..####..

FONT_P:
        DB $3E    ; $00 ..#####.
        DB $7E    ; $01 .######.
        DB $66    ; $02 .##..##.
        DB $66    ; $03 .##..##.
        DB $7E    ; $04 .######.
        DB $3E    ; $05 ..#####.
        DB $06    ; $06 .....##.
        DB $06    ; $07 .....##.
        DB $06    ; $08 .....##.
        DB $06    ; $09 .....##.

FONT_Q:
        DB $3C    ; $00 ..####..
        DB $7E    ; $01 .######.
        DB $66    ; $02 .##..##.
        DB $66    ; $03 .##..##.
        DB $66    ; $04 .##..##.
        DB $66    ; $05 .##..##.
        DB $66    ; $06 .##..##.
        DB $66    ; $07 .##..##.
        DB $7E    ; $08 .######.
        DB $5C    ; $09 .#.###..

FONT_R:
        DB $3E    ; $00 ..#####.
        DB $7E    ; $01 .######.
        DB $66    ; $02 .##..##.
        DB $66    ; $03 .##..##.
        DB $7E    ; $04 .######.
        DB $3E    ; $05 ..#####.
        DB $76    ; $06 .###.##.
        DB $66    ; $07 .##..##.
        DB $66    ; $08 .##..##.
        DB $66    ; $09 .##..##.

FONT_S:
        DB $3C    ; $00 ..####..
        DB $7E    ; $01 .######.
        DB $66    ; $02 .##..##.
        DB $06    ; $03 .....##.
        DB $3E    ; $04 ..#####.
        DB $7C    ; $05 .#####..
        DB $60    ; $06 .##.....
        DB $66    ; $07 .##..##.
        DB $7E    ; $08 .######.
        DB $3C    ; $09 ..####..

FONT_T:
        DB $7E    ; $00 .######.
        DB $7E    ; $01 .######.
        DB $18    ; $02 ...##...
        DB $18    ; $03 ...##...
        DB $18    ; $04 ...##...
        DB $18    ; $05 ...##...
        DB $18    ; $06 ...##...
        DB $18    ; $07 ...##...
        DB $18    ; $08 ...##...
        DB $18    ; $09 ...##...

FONT_U:
        DB $66    ; $00 .##..##.
        DB $66    ; $01 .##..##.
        DB $66    ; $02 .##..##.
        DB $66    ; $03 .##..##.
        DB $66    ; $04 .##..##.
        DB $66    ; $05 .##..##.
        DB $66    ; $06 .##..##.
        DB $66    ; $07 .##..##.
        DB $7E    ; $08 .######.
        DB $3C    ; $09 ..####..

FONT_V:
        DB $66    ; $00 .##..##.
        DB $66    ; $01 .##..##.
        DB $66    ; $02 .##..##.
        DB $66    ; $03 .##..##.
        DB $66    ; $04 .##..##.
        DB $7E    ; $05 .######.
        DB $3C    ; $06 ..####..
        DB $3C    ; $07 ..####..
        DB $18    ; $08 ...##...
        DB $18    ; $09 ...##...

FONT_W:
        DB $C3    ; $00 ##....##
        DB $C3    ; $01 ##....##
        DB $C3    ; $02 ##....##
        DB $DB    ; $03 ##.##.##
        DB $FF    ; $04 ########
        DB $FF    ; $05 ########
        DB $E7    ; $06 ###..###
        DB $E7    ; $07 ###..###
        DB $C3    ; $08 ##....##
        DB $C3    ; $09 ##....##

FONT_X:
        DB $66    ; $00 .##..##.
        DB $66    ; $01 .##..##.
        DB $7E    ; $02 .######.
        DB $3C    ; $03 ..####..
        DB $18    ; $04 ...##...
        DB $18    ; $05 ...##...
        DB $3C    ; $06 ..####..
        DB $7E    ; $07 .######.
        DB $66    ; $08 .##..##.
        DB $66    ; $09 .##..##.

FONT_Y:
        DB $66    ; $00 .##..##.
        DB $66    ; $01 .##..##.
        DB $7E    ; $02 .######.
        DB $3C    ; $03 ..####..
        DB $18    ; $04 ...##...
        DB $18    ; $05 ...##...
        DB $18    ; $06 ...##...
        DB $18    ; $07 ...##...
        DB $18    ; $08 ...##...
        DB $18    ; $09 ...##...

FONT_Z:
        DB $7E    ; $00 .######.
        DB $7E    ; $01 .######.
        DB $60    ; $02 .##.....
        DB $70    ; $03 .###....
        DB $38    ; $04 ..###...
        DB $1C    ; $05 ...###..
        DB $0E    ; $06 ....###.
        DB $06    ; $07 .....##.
        DB $7E    ; $08 .######.
        DB $7E    ; $09 .######.

; Packed bitmap and drawing data begins after the final ten-row letter glyph.
; The old $0200 boundary was inside FONT_C and was not a separate image table.
GFX_DRAWING_DATA:
        DB $C0,$C0,$C0,$C0,$C0,$C0,$00,$00 ; $02ED packed raster bytes
        DB $C0,$C0,$10,$38,$38,$38,$38,$38 ; $02F5 packed raster bytes
        DB $38,$38,$38,$7C,$47,$03,$51,$03 ; $02FD packed raster bytes
        DB $79,$03,$6F,$03,$8D,$03,$5B,$03 ; $0305 packed raster bytes
        DB $83,$03,$65,$03,$97,$03,$A1,$03 ; $030D packed raster bytes
        DB $AB,$03,$29,$03,$33,$03,$3D,$03 ; $0315 packed raster bytes
        DB $1F,$03,$89,$0E,$89,$0E,$89,$0E ; $031D packed raster bytes
        DB $89,$0E,$89,$0E,$81,$0D,$81,$0D ; $0325 packed raster bytes
        DB $81,$0D,$81,$0D,$81,$0D,$2B,$0C ; $032D packed raster bytes
        DB $2B,$0C,$8D,$0C,$8D,$0C,$C1,$0C ; $0335 packed raster bytes
        DB $E9,$0C,$17,$0D,$3D,$0D,$57,$0D ; $033D packed raster bytes
        DB $71,$0D,$28,$0B,$7E,$0B,$CB,$0B ; $0345 packed raster bytes
        DB $F3,$0B,$13,$0C,$C1,$03,$D6,$05 ; $034D packed raster bytes
        DB $B5,$07,$ED,$08,$FD,$09,$02,$04 ; $0355 packed raster bytes
        DB $11,$06,$D9,$07,$0D,$09,$1B,$0A ; $035D packed raster bytes
        DB $43,$04,$4C,$06,$FD,$07,$2D,$09 ; $0365 packed raster bytes
        DB $39,$0A,$84,$04,$87,$06,$21,$08 ; $036D packed raster bytes
        DB $4D,$09,$57,$0A,$C5,$04,$C2,$06 ; $0375 packed raster bytes
        DB $45,$08,$6D,$09,$75,$0A,$06,$05 ; $037D packed raster bytes
        DB $FD,$06,$69,$08,$8D,$09,$93,$0A ; $0385 packed raster bytes
        DB $47,$05,$38,$07,$8D,$08,$AD,$09 ; $038D packed raster bytes
        DB $B1,$0A,$88,$05,$73,$07,$B1,$08 ; $0395 packed raster bytes
        DB $CD,$09,$CF,$0A,$A2,$05,$89,$07 ; $039D packed raster bytes
        DB $C5,$08,$DD,$09,$D6,$0A,$BC,$05 ; $03A5 packed raster bytes
        DB $9F,$07,$D9,$08,$ED,$09,$DD,$0A ; $03AD packed raster bytes
        DB $CD,$09,$DD,$09,$ED,$09,$CF,$0A ; $03B5 packed raster bytes
        DB $D6,$0A,$DD,$0A,$03,$15,$00,$05 ; $03BD packed raster bytes
        DB $00,$80,$0D,$00,$80,$0D,$00,$80 ; $03C5 packed raster bytes
        DB $0F,$00,$C8,$9F,$00,$F8,$FF,$00 ; $03CD packed raster bytes
        DB $C0,$17,$00,$C0,$3F,$00,$C0,$7F ; $03D5 packed raster bytes
        DB $00,$C0,$1F,$00,$80,$1F,$00,$00 ; $03DD packed raster bytes
        DB $07,$00,$80,$0F,$00,$F8,$3F,$00 ; $03E5 packed raster bytes
        DB $FC,$7F,$00,$CE,$FF,$01,$C6,$FF ; $03ED packed raster bytes
        DB $03,$C6,$1F,$17,$C6,$1F,$0E,$C6 ; $03F5 packed raster bytes
        DB $1F,$14,$FA,$3F,$20,$03,$15,$00 ; $03FD packed raster bytes
        DB $05,$00,$80,$0D,$00,$80,$0D,$00 ; $0405 packed raster bytes
        DB $80,$0F,$00,$C8,$9F,$00,$F8,$FF ; $040D packed raster bytes
        DB $00,$C0,$17,$00,$C0,$3F,$00,$C0 ; $0415 packed raster bytes
        DB $7F,$00,$C0,$1F,$00,$80,$1F,$00 ; $041D packed raster bytes
        DB $00,$07,$00,$80,$0F,$00,$F8,$3F ; $0425 packed raster bytes
        DB $00,$FC,$7F,$00,$CE,$FF,$01,$C6 ; $042D packed raster bytes
        DB $FF,$07,$C6,$1F,$1E,$C6,$1F,$70 ; $0435 packed raster bytes
        DB $C6,$1F,$00,$FA,$3F,$00,$03,$15 ; $043D packed raster bytes
        DB $00,$05,$00,$80,$0D,$00,$80,$0D ; $0445 packed raster bytes
        DB $00,$80,$0F,$00,$C8,$9F,$00,$F8 ; $044D packed raster bytes
        DB $FF,$00,$C0,$17,$00,$C0,$3F,$00 ; $0455 packed raster bytes
        DB $C0,$7F,$00,$C0,$1F,$00,$80,$1F ; $045D packed raster bytes
        DB $00,$00,$07,$00,$80,$0F,$00,$F8 ; $0465 packed raster bytes
        DB $3F,$00,$FC,$FF,$01,$CE,$FF,$0F ; $046D packed raster bytes
        DB $C6,$1F,$7F,$C6,$1F,$00,$C6,$1F ; $0475 packed raster bytes
        DB $00,$C6,$1F,$00,$FA,$3F,$00,$03 ; $047D packed raster bytes
        DB $15,$00,$05,$00,$80,$0D,$00,$80 ; $0485 packed raster bytes
        DB $0D,$00,$80,$0F,$00,$C8,$9F,$00 ; $048D packed raster bytes
        DB $F8,$FF,$00,$C0,$17,$00,$C0,$3F ; $0495 packed raster bytes
        DB $00,$C0,$7F,$00,$C0,$1F,$00,$80 ; $049D packed raster bytes
        DB $1F,$00,$00,$07,$08,$80,$0F,$F0 ; $04A5 packed raster bytes
        DB $F8,$FF,$1F,$FC,$FF,$0F,$CE,$FF ; $04AD packed raster bytes
        DB $00,$C6,$1F,$00,$C6,$1F,$00,$C6 ; $04B5 packed raster bytes
        DB $1F,$00,$C6,$1F,$00,$FA,$3F,$00 ; $04BD packed raster bytes
        DB $03,$15,$00,$05,$00,$80,$0D,$00 ; $04C5 packed raster bytes
        DB $80,$0D,$00,$80,$0F,$00,$C8,$9F ; $04CD packed raster bytes
        DB $00,$F8,$FF,$00,$C0,$17,$00,$C0 ; $04D5 packed raster bytes
        DB $3F,$00,$C0,$7F,$00,$C0,$1F,$00 ; $04DD packed raster bytes
        DB $80,$1F,$C0,$00,$07,$38,$80,$0F ; $04E5 packed raster bytes
        DB $0C,$F8,$FF,$0F,$FC,$FF,$03,$CE ; $04ED packed raster bytes
        DB $FF,$00,$C6,$1F,$00,$C6,$1F,$00 ; $04F5 packed raster bytes
        DB $C6,$1F,$00,$C6,$1F,$00,$FA,$3F ; $04FD packed raster bytes
        DB $00,$03,$15,$00,$05,$00,$80,$0D ; $0505 packed raster bytes
        DB $00,$80,$0D,$00,$80,$0F,$00,$C8 ; $050D packed raster bytes
        DB $9F,$00,$F8,$FF,$00,$C0,$17,$00 ; $0515 packed raster bytes
        DB $C0,$3F,$00,$C0,$7F,$00,$C0,$1F ; $051D packed raster bytes
        DB $C0,$80,$1F,$70,$00,$07,$3C,$80 ; $0525 packed raster bytes
        DB $0F,$0F,$F8,$FF,$03,$FC,$FF,$01 ; $052D packed raster bytes
        DB $CE,$FF,$00,$C6,$1F,$00,$C6,$1F ; $0535 packed raster bytes
        DB $00,$C6,$1F,$00,$C6,$1F,$00,$FA ; $053D packed raster bytes
        DB $3F,$00,$03,$15,$00,$05,$00,$80 ; $0545 packed raster bytes
        DB $0D,$00,$80,$0D,$00,$80,$0F,$00 ; $054D packed raster bytes
        DB $C8,$9F,$00,$F8,$FF,$00,$C0,$17 ; $0555 packed raster bytes
        DB $80,$C0,$3F,$50,$C0,$7F,$60,$C0 ; $055D packed raster bytes
        DB $1F,$30,$80,$1F,$38,$00,$07,$1C ; $0565 packed raster bytes
        DB $80,$0F,$0E,$F8,$FF,$07,$FC,$FF ; $056D packed raster bytes
        DB $03,$CE,$FF,$01,$C6,$1F,$00,$C6 ; $0575 packed raster bytes
        DB $1F,$00,$C6,$1F,$00,$C6,$1F,$00 ; $057D packed raster bytes
        DB $FA,$3F,$00,$02,$0C,$F0,$3F,$F0 ; $0585 packed raster bytes
        DB $3F,$E0,$3D,$C0,$79,$C0,$71,$C0 ; $058D packed raster bytes
        DB $E1,$C0,$E1,$E0,$60,$70,$70,$34 ; $0595 packed raster bytes
        DB $34,$38,$38,$F0,$F0,$02,$0C,$F0 ; $059D packed raster bytes
        DB $3F,$E0,$3F,$C0,$1F,$C0,$1F,$C0 ; $05A5 packed raster bytes
        DB $1F,$00,$1F,$00,$1E,$00,$1C,$00 ; $05AD packed raster bytes
        DB $0C,$00,$0D,$00,$0E,$00,$3C,$02 ; $05B5 packed raster bytes
        DB $0C,$F0,$3F,$F0,$3F,$E0,$1F,$C0 ; $05BD packed raster bytes
        DB $0F,$80,$1F,$00,$3E,$C0,$7D,$E0 ; $05C5 packed raster bytes
        DB $78,$70,$30,$34,$34,$38,$38,$F0 ; $05CD packed raster bytes
        DB $F0,$03,$13,$40,$01,$00,$60,$03 ; $05D5 packed raster bytes
        DB $00,$E0,$03,$00,$F4,$17,$00,$FC ; $05DD packed raster bytes
        DB $1F,$00,$E0,$02,$00,$E0,$0F,$00 ; $05E5 packed raster bytes
        DB $E0,$03,$00,$E0,$03,$00,$C0,$01 ; $05ED packed raster bytes
        DB $00,$E0,$03,$00,$FC,$0F,$00,$FE ; $05F5 packed raster bytes
        DB $3F,$00,$F3,$7F,$00,$F3,$E3,$02 ; $05FD packed raster bytes
        DB $F3,$C3,$01,$F1,$83,$02,$FE,$03 ; $0605 packed raster bytes
        DB $04,$FC,$07,$00,$03,$13,$40,$01 ; $060D packed raster bytes
        DB $00,$60,$03,$00,$E0,$03,$00,$F4 ; $0615 packed raster bytes
        DB $17,$00,$FC,$1F,$00,$E0,$02,$00 ; $061D packed raster bytes
        DB $E0,$0F,$00,$E0,$03,$00,$E0,$03 ; $0625 packed raster bytes
        DB $00,$C0,$01,$00,$E0,$03,$00,$FC ; $062D packed raster bytes
        DB $0F,$00,$FE,$1F,$00,$F3,$7F,$00 ; $0635 packed raster bytes
        DB $F3,$E3,$01,$F3,$03,$07,$F1,$03 ; $063D packed raster bytes
        DB $00,$FE,$03,$00,$FC,$07,$00,$03 ; $0645 packed raster bytes
        DB $13,$40,$01,$00,$60,$03,$00,$E0 ; $064D packed raster bytes
        DB $03,$00,$F4,$17,$00,$FC,$1F,$00 ; $0655 packed raster bytes
        DB $E0,$02,$00,$E0,$0F,$00,$E0,$03 ; $065D packed raster bytes
        DB $00,$E0,$03,$00,$C0,$01,$00,$E0 ; $0665 packed raster bytes
        DB $03,$00,$FC,$1F,$00,$FE,$FF,$00 ; $066D packed raster bytes
        DB $F3,$FF,$07,$F3,$03,$00,$F3,$03 ; $0675 packed raster bytes
        DB $00,$F1,$03,$00,$FE,$03,$00,$FC ; $067D packed raster bytes
        DB $07,$00,$03,$13,$40,$01,$00,$60 ; $0685 packed raster bytes
        DB $03,$00,$E0,$03,$00,$F4,$17,$00 ; $068D packed raster bytes
        DB $FC,$1F,$00,$E0,$02,$00,$E0,$0F ; $0695 packed raster bytes
        DB $00,$E0,$03,$00,$E0,$03,$00,$C0 ; $069D packed raster bytes
        DB $01,$01,$E0,$03,$1E,$FC,$FF,$03 ; $06A5 packed raster bytes
        DB $FE,$FF,$03,$F3,$0F,$00,$F3,$03 ; $06AD packed raster bytes
        DB $00,$F3,$03,$00,$F1,$03,$00,$FE ; $06B5 packed raster bytes
        DB $03,$00,$FC,$07,$00,$03,$13,$40 ; $06BD packed raster bytes
        DB $01,$00,$60,$03,$00,$E0,$03,$00 ; $06C5 packed raster bytes
        DB $F4,$17,$00,$FC,$1F,$00,$E0,$02 ; $06CD packed raster bytes
        DB $00,$E0,$0F,$00,$E0,$03,$00,$E0 ; $06D5 packed raster bytes
        DB $03,$0C,$C0,$81,$03,$E0,$C3,$00 ; $06DD packed raster bytes
        DB $FC,$FF,$00,$FE,$3F,$00,$F3,$0F ; $06E5 packed raster bytes
        DB $00,$F3,$03,$00,$F3,$03,$00,$F1 ; $06ED packed raster bytes
        DB $03,$00,$FE,$03,$00,$FC,$07,$00 ; $06F5 packed raster bytes
        DB $03,$13,$40,$01,$00,$60,$03,$00 ; $06FD packed raster bytes
        DB $E0,$03,$00,$F4,$17,$00,$FC,$1F ; $0705 packed raster bytes
        DB $00,$E0,$02,$00,$E0,$0F,$00,$E0 ; $070D packed raster bytes
        DB $03,$00,$E0,$03,$06,$C0,$C1,$03 ; $0715 packed raster bytes
        DB $E0,$F3,$00,$FC,$3F,$00,$FE,$1F ; $071D packed raster bytes
        DB $00,$F3,$0F,$00,$F3,$03,$00,$F3 ; $0725 packed raster bytes
        DB $03,$00,$F1,$03,$00,$FE,$03,$00 ; $072D packed raster bytes
        DB $FC,$07,$00,$03,$13,$40,$01,$00 ; $0735 packed raster bytes
        DB $60,$03,$00,$E0,$03,$00,$F4,$17 ; $073D packed raster bytes
        DB $00,$FC,$1F,$00,$E0,$02,$04,$E0 ; $0745 packed raster bytes
        DB $8F,$06,$E0,$03,$03,$E0,$83,$03 ; $074D packed raster bytes
        DB $C0,$C1,$01,$E0,$E3,$00,$FC,$7F ; $0755 packed raster bytes
        DB $00,$FE,$3F,$00,$F3,$1F,$00,$F3 ; $075D packed raster bytes
        DB $03,$00,$F3,$03,$00,$F1,$03,$00 ; $0765 packed raster bytes
        DB $FE,$03,$00,$FC,$07,$00,$02,$0A ; $076D packed raster bytes
        DB $F8,$07,$70,$0F,$70,$0E,$70,$1C ; $0775 packed raster bytes
        DB $30,$1C,$38,$0C,$1C,$0E,$0C,$06 ; $077D packed raster bytes
        DB $0E,$07,$3C,$1E,$02,$0A,$FC,$03 ; $0785 packed raster bytes
        DB $F8,$03,$F0,$03,$F0,$03,$C0,$03 ; $078D packed raster bytes
        DB $C0,$03,$80,$03,$80,$01,$C0,$01 ; $0795 packed raster bytes
        DB $80,$07,$02,$0A,$FC,$03,$F8,$01 ; $079D packed raster bytes
        DB $F0,$00,$E0,$01,$C8,$03,$9C,$07 ; $07A5 packed raster bytes
        DB $0E,$07,$06,$03,$87,$03,$1E,$0F ; $07AD packed raster bytes
        DB $02,$11,$50,$00,$D8,$00,$F8,$00 ; $07B5 packed raster bytes
        DB $FE,$03,$B8,$00,$F8,$01,$F8,$00 ; $07BD packed raster bytes
        DB $60,$00,$F0,$00,$FC,$03,$FE,$07 ; $07C5 packed raster bytes
        DB $FF,$06,$F9,$0C,$F9,$18,$F9,$20 ; $07CD packed raster bytes
        DB $FE,$01,$FE,$01,$02,$11,$50,$00 ; $07D5 packed raster bytes
        DB $D8,$00,$F8,$00,$FE,$03,$B8,$00 ; $07DD packed raster bytes
        DB $F8,$01,$F8,$00,$60,$00,$F0,$00 ; $07E5 packed raster bytes
        DB $FC,$03,$FE,$0F,$FF,$3C,$F9,$60 ; $07ED packed raster bytes
        DB $F9,$00,$F9,$00,$FE,$01,$FE,$01 ; $07F5 packed raster bytes
        DB $02,$11,$50 ; $07FD packed raster bytes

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

; irq frame phase a ($0E9A).
; Frame interrupt phase toggling $200B, timed updates and exit
IRQ_FRAME_PHASE_A:
        CALL TICK_IRQ_DELAY_COUNTER
        LD DE,$200B
        LD A,(DE)
        XOR $FF
        LD (DE),A
        JP NZ, RESTORE_INTERRUPT_CONTEXT
        CALL START_ENTITY_RECORD_ITERATOR
        CALL ADVANCE_FRAME_TIMERS
        JP RESTORE_INTERRUPT_CONTEXT

; irq frame phase b ($0EB0).
; Alternate frame phase: update state and rendering
IRQ_FRAME_PHASE_B:
        LD A,($200B)
        AND A
        JP Z, PROCESS_IRQ_ENTITY_LINKS
        CALL START_ENTITY_RECORD_ITERATOR
        CALL PROCESS_ENTITY_RECORD_SET
        CALL BEGIN_ENTITY_RECORD_SCAN
        CALL SCAN_PLAYFIELD_ENTITIES
        CALL UPDATE_SCORE_DISPLAY_FROM_STATE
        CALL ADVANCE_THREE_STATE_COUNTER
        LD ($2052),HL
        CALL PROCESS_SIGNED_ENTITY_STATE
        LD HL,$0000
        LD ($2033),HL
        LD HL,($2052)
        CALL UPDATE_ENTITY_RENDER_FLAGS
        JP RESTORE_INTERRUPT_CONTEXT

; PROCESS_IRQ_ENTITY_LINKS ($0EDE)
PROCESS_IRQ_ENTITY_LINKS:
        LD HL,($2052)
        PUSH HL
        CALL PROCESS_PENDING_ENTITY_LINKS
        CALL SETUP_ENTITY_FRAME_PARAMETERS
        POP HL
        CALL APPLY_PENDING_ENTITY_UPDATE

; restore interrupt context ($0EEC).
; Restore stacked registers and enable interrupts
RESTORE_INTERRUPT_CONTEXT:
        CALL DEBOUNCE_INPUT_PORT_02
        POP HL
        POP DE
        POP BC
        POP AF
        EI
        RET

; tick irq delay counter ($0EF5).
; Decrement RAM $2002 when nonzero
TICK_IRQ_DELAY_COUNTER:
        LD HL,$2002
        LD A,(HL)
        AND A
        JP Z, TICK_FIRST_FRAME_COUNTER
        DEC (HL)
        RET

; TICK_FIRST_FRAME_COUNTER ($0EFF)
TICK_FIRST_FRAME_COUNTER:
        INC HL
        LD A,(HL)
        AND A
        JP Z, TICK_SECOND_FRAME_COUNTER
        DEC (HL)
        DEC HL
        LD A,($2005)
        LD (HL),A
        RET

; TICK_SECOND_FRAME_COUNTER ($0F0C)
TICK_SECOND_FRAME_COUNTER:
        INC HL
        LD A,(HL)
        AND A
        JP Z, LOAD_FRAME_STREAM_CURSOR
        DEC (HL)
        LD A,$00
        OUT ($05),A
        RET

; LOAD_FRAME_STREAM_CURSOR ($0F18)
LOAD_FRAME_STREAM_CURSOR:
        LD HL,($2000)

; FETCH_NEXT_FRAME_STREAM_BYTE ($0F1B)
FETCH_NEXT_FRAME_STREAM_BYTE:
        LD A,(HL)
        AND A
        JP NZ, STORE_FRAME_STREAM_CONTROL_BYTE
        LD A,$00
        OUT ($05),A
        LD A,($200A)
        AND A
        RET NZ
        OUT ($03),A
        RET

; STORE_FRAME_STREAM_CONTROL_BYTE ($0F2C)
STORE_FRAME_STREAM_CONTROL_BYTE:
        JP P, INSTALL_FRAME_STREAM_TIMING
        AND $7F
        LD ($2005),A
        INC HL
        LD ($2000),HL
        JP FETCH_NEXT_FRAME_STREAM_BYTE

; INSTALL_FRAME_STREAM_TIMING ($0F3B)
INSTALL_FRAME_STREAM_TIMING:
        LD ($2003),A
        INC HL
        LD A,($2005)
        DEC A
        LD ($2002),A
        LD A,$01
        LD ($2004),A
        LD A,(HL)
        INC HL
        LD ($2000),HL
        AND $7F
        RLCA
        LD C,A
        LD B,$00
        LD HL,$1D50
        ADD HL,BC
        LD A,(HL)
        OUT ($05),A
        INC HL
        LD A,(HL)
        OUT ($06),A
        RET

; initialize runtime and script ($0F62).
; Initialize stack, clear work RAM and install first script
INITIALIZE_RUNTIME_AND_SCRIPT:
        LD SP,$2400
        CALL WORD_RESET_NATIVE
        XOR A
        LD B,$13
        LD DE,$2000

; clear initial work ram ($0F6E).
; Zero RAM block and install script defaults
CLEAR_INITIAL_WORK_RAM:
        LD (DE),A
        INC DE
        DEC B
        JP NZ, CLEAR_INITIAL_WORK_RAM
        DEC A
        LD (DE),A
        INC DE
        LD (DE),A
        LD HL,BH_SCRIPT_ROOT_A
        LD (BH_SCRIPT_PC_RAM),HL

; enter script dispatch tick ($0F7E).
; Enable interrupts, signal port 04 and fetch token
ENTER_SCRIPT_DISPATCH_TICK:
        LD HL,$0F7E
        PUSH HL
        EI
        OUT ($04),A

; SCRIPT_NEXT ($0F85)
SCRIPT_NEXT:
; Script fetch: the running instruction pointer is held in RAM $2006.
        LD HL,(BH_SCRIPT_PC_RAM)
        LD A,(HL)
        AND A
        JP Z,BH_FRAME_SCHEDULER
        INC HL
        LD (BH_SCRIPT_PC_RAM),HL
        EX DE,HL
        LD HL,BH_HANDLER_VECTORS
; A * 2 + $1951 -> little-endian native handler; shared DNA 8080 lookup.
        RLCA
        LD C,A
        LD B,$00
        ADD HL,BC
        LD A,(HL)
        INC HL
        LD H,(HL)
        LD L,A
        JP (HL)

; frame scheduler ($0F9F).
; Run native per-frame work after zero token
FRAME_SCHEDULER:
; Script opcode $00 yields to native frame update.
        CALL UPDATE_PLAYER_ENTITY_STATE
        CALL DISPATCH_PENDING_GAME_FLAGS
        CALL LIMIT_ENTITY_POSITION
        CALL CHECK_DUAL_PLAYER_EVENTS
        LD A,($200A)
        AND A
        RET Z
        CALL POLL_PLAYER_INPUTS
        CALL DRAW_SCORE_DISPLAY_FIELD
        RET

; begin entity record scan ($0FB7).
; Start entity scan at $2086 with 11-byte records
BEGIN_ENTITY_RECORD_SCAN:
        LD HL,$2086

; ADVANCE_ENTITY_RECORD_11_BYTES ($0FBA)
ADVANCE_ENTITY_RECORD_11_BYTES:
        LD DE,$000B
        ADD HL,DE
        PUSH HL
        CALL ACCUMULATE_ENTITY_COORDINATES
        POP HL
        LD BC,$00EF
        CP $70
        JP NC, COMBINE_ENTITY_RENDER_FLAG_BITS
        LD B,$10

; COMBINE_ENTITY_RENDER_FLAG_BITS ($0FCD)
COMBINE_ENTITY_RENDER_FLAG_BITS:
        LD A,(HL)
        AND C
        OR B
        LD (HL),A
        LD A,L
        CP $B2
        JP NZ, ADVANCE_ENTITY_RECORD_11_BYTES
        RET

; accumulate entity coordinates ($0FD8).
; Update entity coordinate bytes using adjacent motion components
ACCUMULATE_ENTITY_COORDINATES:
        LD A,(HL)
        AND A
        RET P
        INC HL
        LD A,(HL)
        INC HL
        ADD A,(HL)
        LD (HL),A
        INC HL
        LD A,(HL)
        INC HL
        ADD A,(HL)
        LD (HL),A
        RET

; advance frame timers ($0FE6).
; Advance game timers and frame state at $2009/$204B
ADVANCE_FRAME_TIMERS:
        LD HL,$204B
        LD A,(HL)
        AND A
        RET NZ
        LD B,A
        LD HL,$2009
        DEC (HL)
        JP NZ, TICK_SCRIPT_STATE_COUNTERS
        LD (HL),$1E
        LD A,($2045)
        AND A
        JP NZ, TICK_EVENT_COUNTER
        LD HL,$2008

        ORG $1000
; ROM device romf.cpu | $1000–$17FF
        LD A,(HL)
        AND A
        JP Z, TICK_EVENT_COUNTER
        ADD A,$99
        DAA
        LD (HL),A
        JP NZ, TICK_EVENT_COUNTER
        LD B,$01

; TICK_EVENT_COUNTER ($100E)
TICK_EVENT_COUNTER:
        LD HL,$2022
        CALL DECREMENT_COUNTER_WITH_FLAG

; TICK_SCRIPT_STATE_COUNTERS ($1014)
TICK_SCRIPT_STATE_COUNTERS:
        LD HL,$2023
        CALL DECREMENT_COUNTER_WITH_FLAG
        INC HL
        CALL DECREMENT_COUNTER_WITH_FLAG
        INC HL
        CALL DECREMENT_COUNTER_WITH_FLAG
        INC HL
        CALL DECREMENT_COUNTER_WITH_FLAG
        INC HL
        CALL DECREMENT_COUNTER_WITH_FLAG
        INC HL
        CALL DECREMENT_COUNTER_WITH_FLAG
        LD ($204B),A
        RET

; decrement counter with flag ($1032).
; Decrement nonzero (HL); report transition via carry into B
DECREMENT_COUNTER_WITH_FLAG:
        LD A,(HL)
        AND A
        JP Z, COUNTER_FLAG_ROL_RESULT
        DEC (HL)
        JP NZ, COUNTER_FLAG_ROL_RESULT
        SCF

; COUNTER_FLAG_ROL_RESULT ($103C)
COUNTER_FLAG_ROL_RESULT:
        LD A,B
        RLA
        LD B,A
        RET

; start entity record iterator ($1040).
; Start loop at entity table $2086
START_ENTITY_RECORD_ITERATOR:
        LD HL,$2086

; SCAN_ENTITY_RENDER_RECORDS ($1043)
SCAN_ENTITY_RENDER_RECORDS:
        LD DE,$000B
        ADD HL,DE
        PUSH HL
        PUSH HL
        CALL CHECK_ENTITY_RENDER_PHASE
        POP HL
        LD A,L
        CP $B2
        JP NZ, SCAN_ENTITY_RENDER_RECORDS
        POP HL
        CALL UPDATE_PHASE_MATCHED_ENTITY
        POP HL
        CALL UPDATE_PHASE_MATCHED_ENTITY
        POP HL
        CALL UPDATE_PHASE_MATCHED_ENTITY
        POP HL
        JP UPDATE_PHASE_MATCHED_ENTITY

; advance three state counter ($1063).
; Increment state $2054 and wrap on three
ADVANCE_THREE_STATE_COUNTER:
        LD DE,$2054
        LD A,(DE)
        INC A
        CP $03
        JP NZ, STORE_SELECTED_ENTITY_PARAMETER
        XOR A

; STORE_SELECTED_ENTITY_PARAMETER ($106E)
STORE_SELECTED_ENTITY_PARAMETER:
        LD (DE),A
        LD HL,$2049
        LD DE,$0012

; ADVANCE_GAME_STATE_RECORD_18_BYTES ($1075)
ADVANCE_GAME_STATE_RECORD_18_BYTES:
        ADD HL,DE
        DEC A
        JP P, ADVANCE_GAME_STATE_RECORD_18_BYTES
        RET

; apply pending entity update ($107B).
; Check bit $20 and transfer pending entity state
APPLY_PENDING_ENTITY_UPDATE:
        LD A,(HL)
        AND $20
        RET Z
        LD A,(HL)
        AND $9F
        LD (HL),A
        LD BC,$0006
        ADD HL,BC
        LD DE,$2033
        CALL COPY_ENTITY_STATE_FIELDS
        INC HL
        INC HL
        INC HL
        INC HL

; copy entity state fields ($1091).
; Copy selected position and status bytes from DE to HL
COPY_ENTITY_STATE_FIELDS:
        LD A,(DE)
        INC DE
        LD (HL),A
        INC HL
        LD A,(DE)
        INC DE
        LD (HL),A
        INC HL
        INC DE
        INC DE
        INC DE
        LD A,(DE)
        INC DE
        INC A
        LD (HL),A
        INC HL
        LD A,(DE)
        INC DE
        LD (HL),A
        INC HL
        RET

; check entity render phase ($10A6).
; Compare phase $200B and entity flag bits
CHECK_ENTITY_RENDER_PHASE:
        LD A,($200B)
        XOR (HL)
        AND $10
        RET NZ
        LD A,(HL)
        AND $20
        RET Z
        LD A,(HL)
        AND $40
        JP NZ, READ_ENTITY_RECORD_TARGET_POINTER
        LD (HL),$00

; READ_ENTITY_RECORD_TARGET_POINTER ($10B9)
READ_ENTITY_RECORD_TARGET_POINTER:
        LD BC,$0005
        ADD HL,BC
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        EX DE,HL
        CALL COPY_ENTITY_POSITION_PAIR
        LD C,$1F
        ADD HL,BC

; copy entity position pair ($10C8).
; Copy two bytes from DE to HL
COPY_ENTITY_POSITION_PAIR:
        LD A,(DE)
        INC DE
        LD (HL),A
        INC HL
        LD A,(DE)
        INC DE
        LD (HL),A
        RET

; process pending entity links ($10D0).
; Test bit $20 and follow two saved pointers
PROCESS_PENDING_ENTITY_LINKS:
        LD A,(HL)
        AND $20
        RET Z
        INC HL
        LD BC,$0005
        ADD HL,BC
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        LD A,E
        OR D
        RET Z
        PUSH DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        ADD HL,BC
        EX (SP),HL
        CALL SET_SCREEN_ROW_STRIDE
        POP HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        LD A,E
        OR D
        RET Z
        PUSH DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        POP HL

; set screen row stride ($10F6).
; Load 32-byte row step into BC
SET_SCREEN_ROW_STRIDE:
        LD BC,$0020

; PREPARE_FRAME_BYTE_CLEAR ($10F9)
PREPARE_FRAME_BYTE_CLEAR:
        PUSH HL
        LD A,E

; CLEAR_COUNTED_FRAME_BYTES ($10FB)
CLEAR_COUNTED_FRAME_BYTES:
        LD (HL),$00
        INC HL
        DEC A
        JP NZ, CLEAR_COUNTED_FRAME_BYTES
        POP HL
        ADD HL,BC
        DEC D
        JP NZ, PREPARE_FRAME_BYTE_CLEAR
        RET

; setup entity frame parameters ($1109).
; Initialize frame parameters from $2033
SETUP_ENTITY_FRAME_PARAMETERS:
        LD HL,$2033

; LOAD_FRAME_TABLE_POINTER_PAIR ($110C)
LOAD_FRAME_TABLE_POINTER_PAIR:
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        LD A,D
        OR E
        RET Z
        PUSH DE
        LD A,(HL)
        INC HL
        OUT ($01),A
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        LD C,(HL)
        INC HL
        LD B,(HL)
        INC HL
        EX (SP),HL
        AND $08
        CALL Z, COPY_INPUT_PORT_BYTES_TO_VIDEO
        CALL NZ, COPY_REVERSE_VIDEO_PORT_SAMPLES
        POP HL
        JP LOAD_FRAME_TABLE_POINTER_PAIR

; update entity render flags ($112D).
; Test bit $40, clear/mark render flag and update entity
UPDATE_ENTITY_RENDER_FLAGS:
        LD A,(HL)
        AND $40
        RET Z
        LD A,(HL)
        AND $BF
        OR $20
        LD (HL),A
        AND $08
        LD B,A
        INC HL
        INC HL
        LD E,(HL)
        INC HL
        LD A,E
        AND $07
        DEC B
        JP M, STORE_FRAME_COUNTERS_AND_UPDATE
        CPL

; STORE_FRAME_COUNTERS_AND_UPDATE ($1146)
STORE_FRAME_COUNTERS_AND_UPDATE:
        LD ($2035),A
        LD ($203C),A
        LD D,(HL)
        INC HL
        CALL SCALE_FRAME_WORD_TO_VIDEO_PAGE
        EX DE,HL
        LD ($2033),HL
        EX DE,HL
        PUSH DE
        CALL RESOLVE_INDEXED_GRAPHIC_POINTER
        INC HL
        INC HL
        INC HL
        INC HL
        PUSH HL
        LD HL,$2036
        CALL WRITE_ENTITY_STATE_RECORD
        POP HL
        POP BC
        LD E,(HL)
        INC HL
        LD A,E
        AND A
        RET Z
        LD D,$00
        LD A,$05
        EX DE,HL

; SHIFT_INDEXED_GLYPH_OFFSET ($1171)
SHIFT_INDEXED_GLYPH_OFFSET:
        ADD HL,HL
        DEC A
        JP NZ, SHIFT_INDEXED_GLYPH_OFFSET
        ADD HL,BC
        EX DE,HL
        LD A,(HL)
        INC HL
        ADD A,E
        LD E,A
        EX DE,HL
        LD ($203A),HL
        EX DE,HL
        CALL RESOLVE_INDEXED_GRAPHIC_POINTER
        LD HL,$203D

; write entity state record ($1187).
; Store DE and BC words then clear two following bytes
WRITE_ENTITY_STATE_RECORD:
        LD (HL),E
        INC HL
        LD (HL),D
        INC HL
        LD (HL),C
        INC HL
        LD (HL),B
        INC HL
        XOR A
        LD (HL),A
        INC HL
        LD (HL),A
        RET

; Native subroutine COPY_INPUT_PORT_BYTES_TO_VIDEO ($1194).
COPY_INPUT_PORT_BYTES_TO_VIDEO:
        PUSH BC
        PUSH HL

; COPY_VIDEO_PORT_SAMPLE_BYTES ($1196)
COPY_VIDEO_PORT_SAMPLE_BYTES:
        LD A,(DE)
        INC DE
        OUT ($02),A
        IN A,($03)
        LD (HL),A
        INC HL
        DEC C
        JP NZ, COPY_VIDEO_PORT_SAMPLE_BYTES
        XOR A
        OUT ($02),A
        IN A,($03)
        LD (HL),A
        POP HL
        LD BC,$0020
        ADD HL,BC
        POP BC
        DEC B
        JP NZ, COPY_INPUT_PORT_BYTES_TO_VIDEO
        RET

; resolve indexed graphic pointer ($11B3).
; Read a pointer from double-indexed ROM table $0301
RESOLVE_INDEXED_GRAPHIC_POINTER:
        LD E,(HL)
        INC HL
        PUSH HL
        LD D,$00
        LD HL,$0301
        ADD HL,DE
        ADD HL,DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        EX DE,HL
        EX (SP),HL
        LD E,(HL)
        INC HL
        EX (SP),HL
        LD D,$00
        ADD HL,DE
        ADD HL,DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        POP HL
        EX DE,HL
        LD C,(HL)
        INC HL
        LD B,(HL)
        INC HL
        EX DE,HL
        RET

; output control port 01 ($11D4).
; Write low three E bits to output port $01
OUTPUT_CONTROL_PORT_01:
        LD A,E
        AND $07
        OUT ($01),A

; Native subroutine SCALE_FRAME_WORD_TO_VIDEO_PAGE ($11D9).
SCALE_FRAME_WORD_TO_VIDEO_PAGE:
        LD B,$03

; ROTATE_FRAME_DATA_WORD ($11DB)
ROTATE_FRAME_DATA_WORD:
        XOR A
        LD A,D
        RRA
        LD D,A
        LD A,E
        RRA
        LD E,A
        DEC B
        JP NZ, ROTATE_FRAME_DATA_WORD
        LD A,D
        ADD A,$24
        LD D,A
        RET

; Native subroutine COPY_REVERSE_VIDEO_PORT_SAMPLES ($11EB).
COPY_REVERSE_VIDEO_PORT_SAMPLES:
        LD A,C
        ADD A,L
        LD L,A

; SAVE_VIDEO_COPY_REGISTERS ($11EE)
SAVE_VIDEO_COPY_REGISTERS:
        PUSH BC
        PUSH HL

; COPY_SECOND_VIDEO_PORT_SAMPLE ($11F0)
COPY_SECOND_VIDEO_PORT_SAMPLE:
        LD A,(DE)
        INC DE
        OUT ($02),A
        IN A,($03)
        LD (HL),A
        DEC HL
        DEC C
        JP NZ, COPY_SECOND_VIDEO_PORT_SAMPLE
        XOR A
        OUT ($02),A
        IN A,($03)
        LD (HL),A
        POP HL
        LD BC,$0020
        ADD HL,BC
        POP BC
        DEC B
        JP NZ, SAVE_VIDEO_COPY_REGISTERS
        RET

; update phase matched entity ($120D).
; Check phase bits and update a flagged entity
UPDATE_PHASE_MATCHED_ENTITY:
        LD A,($200B)
        XOR (HL)
        AND $10
        RET NZ
        LD A,(HL)
        AND $40
        RET Z
        LD A,(HL)
        OR $20
        LD (HL),A
        INC HL
        INC HL
        LD E,(HL)
        INC HL
        INC HL
        LD D,(HL)
        INC HL
        CALL OUTPUT_CONTROL_PORT_01
        LD (HL),E
        INC HL
        LD (HL),D
        INC HL
        EX DE,HL
        CALL SAMPLE_MUX_AND_MERGE_STATE
        LD BC,$001F
        ADD HL,BC

; sample mux and merge state ($1232).
; Select input multiplexers using OUT $02 and IN $03
SAMPLE_MUX_AND_MERGE_STATE:
        LD A,(HL)
        LD (DE),A
        INC DE
        LD A,$03
        OUT ($02),A
        IN A,($03)
        OR (HL)
        LD (HL),A
        INC HL
        LD A,(HL)
        LD (DE),A
        INC DE
        XOR A
        OUT ($02),A
        IN A,($03)
        OR (HL)
        LD (HL),A
        RET

; WORD_RESET_NATIVE ($1249)
WORD_RESET_NATIVE:
; OPCODE $08 | 0 inline payload bytes | Reset native register/stack state, not a TERSE stack operation
        DI
        POP HL
        LD BC,$0000
        LD DE,$0000
        LD SP,$4020
        LD A,$10

; RESET_STACK_FILL_LOOP ($1256)
RESET_STACK_FILL_LOOP:
        PUSH BC
        INC DE
        CP D
        JP NZ, RESET_STACK_FILL_LOOP
        LD SP,$2400
        JP (HL)

; process signed entity state ($1260).
; Test entity sign and configure movement vectors
PROCESS_SIGNED_ENTITY_STATE:
        LD A,(HL)
        AND A
        RET P
        AND $04
        LD BC,$0000
        LD DE,$FC04
        JP Z, TEST_ENTITY_AXIS_FLAGS
        LD DE,$FA06

; TEST_ENTITY_AXIS_FLAGS ($1271)
TEST_ENTITY_AXIS_FLAGS:
        INC HL
        LD A,(HL)
        AND $0F
        JP Z, CHECK_ENTITY_ACTIVE_FLAG
        RRA
        JP NC, MERGE_ENTITY_AXIS_B_FROM_E
        LD B,D

; MERGE_ENTITY_AXIS_B_FROM_E ($127D)
MERGE_ENTITY_AXIS_B_FROM_E:
        RRA
        JP NC, MERGE_ENTITY_AXIS_C_FROM_D
        LD B,E

; MERGE_ENTITY_AXIS_C_FROM_D ($1282)
MERGE_ENTITY_AXIS_C_FROM_D:
        RRA
        JP NC, MERGE_ENTITY_AXIS_C_FROM_E
        LD C,D

; MERGE_ENTITY_AXIS_C_FROM_E ($1287)
MERGE_ENTITY_AXIS_C_FROM_E:
        RRA
        JP NC, DISPATCH_ENTITY_AXIS_ADJUSTMENT
        LD C,E

; DISPATCH_ENTITY_AXIS_ADJUSTMENT ($128C)
DISPATCH_ENTITY_AXIS_ADJUSTMENT:
        LD A,C
        LD C,$00
        INC HL
        AND A
        CALL NZ, APPLY_ENTITY_DELTA_WITH_LOOKUP
        INC HL
        LD A,B
        AND A
        CALL NZ, APPLY_BOUNDED_ENTITY_DELTA
        DEC HL
        DEC HL
        LD A,C
        AND A
        JP Z, CHECK_ENTITY_ACTIVE_FLAG
        DEC HL

; SET_ENTITY_ACTIVE_FLAG_BITS ($12A2)
SET_ENTITY_ACTIVE_FLAG_BITS:
        LD A,(HL)
        AND $ED
        OR $60
        LD (HL),A
        RET

; CHECK_ENTITY_ACTIVE_FLAG ($12A9)
CHECK_ENTITY_ACTIVE_FLAG:
        DEC HL
        LD A,(HL)
        AND $02
        JP NZ, SET_ENTITY_ACTIVE_FLAG_BITS
        LD D,H
        LD E,L
        LD BC,$000C
        ADD HL,BC
        LD A,(HL)
        CP $08
        RET Z
        LD (HL),$08
        EX DE,HL
        LD A,(HL)
        AND $10
        RET NZ
        LD A,(HL)
        OR $70
        LD (HL),A
        RET

; Native subroutine APPLY_BOUNDED_ENTITY_DELTA ($12C6).
APPLY_BOUNDED_ENTITY_DELTA:
        ADD A,(HL)
        CP $11
        RET C
        CP $B4
        RET NC
        LD (HL),A
        INC C
        RET

; Native subroutine APPLY_ENTITY_DELTA_WITH_LOOKUP ($12D0).
APPLY_ENTITY_DELTA_WITH_LOOKUP:
        ADD A,(HL)
        PUSH HL
        PUSH AF
        INC HL
        INC HL
        INC HL
        LD E,(HL)
        LD D,$00
        LD A,L
        CP $60
        LD HL,$1A60
        JP Z, READ_INDEXED_GAME_STATE_POINTER
        LD HL,$1A6A

; READ_INDEXED_GAME_STATE_POINTER ($12E5)
READ_INDEXED_GAME_STATE_POINTER:
        ADD HL,DE
        ADD HL,DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        POP AF
        POP HL
        CP E
        RET C
        CP D
        RET NC
        LD (HL),A
        INC C
        RET

; update player entity state ($12F3).
; Update player-related entity and lookup values
UPDATE_PLAYER_ENTITY_STATE:
        LD HL,$205B
        LD A,(HL)
        AND A
        JP P, CHECK_FIRST_ENTITY_STATUS
        CALL ACCESS_GAME_PARAMETER_RECORD
        LD DE,$1A46
        LD A,($205C)
        CALL DECODE_UPPER_STATUS_NIBBLE
        LD HL,$1998
        CALL LOOKUP_WORD_POINTER_BY_INDEX
        LD ($2065),HL

; CHECK_FIRST_ENTITY_STATUS ($1310)
CHECK_FIRST_ENTITY_STATUS:
        LD HL,$206D
        LD A,(HL)
        AND A
        JP P, CHECK_SECOND_ENTITY_STATUS
        CALL ACCESS_GAME_PARAMETER_RECORD
        LD DE,$1A53
        LD A,($206E)
        CALL DECODE_UPPER_STATUS_NIBBLE
        LD HL,$19A4
        CALL LOOKUP_WORD_POINTER_BY_INDEX
        LD ($2077),HL

; CHECK_SECOND_ENTITY_STATUS ($132D)
CHECK_SECOND_ENTITY_STATUS:
        LD HL,$207F
        LD A,(HL)
        AND A
        RET P
        CALL ACCESS_GAME_PARAMETER_RECORD
        INC HL
        LD (HL),C
        RET

; access game parameter record ($1339).
; Advance pointer, save RAM $2050 and inspect ROM parameter table
ACCESS_GAME_PARAMETER_RECORD:
        INC HL
        INC HL
        LD ($2050),HL
        INC HL
        LD A,(HL)
        INC HL
        EX DE,HL
        LD HL,$1973
        LD BC,$00FF

; SCAN_ENTITY_COORDINATE_LIMITS ($1348)
SCAN_ENTITY_COORDINATE_LIMITS:
        INC C
        CP (HL)
        INC HL
        JP C, SCAN_ENTITY_COORDINATE_LIMITS
        EX DE,HL
        RET

; decode upper status nibble ($1350).
; Rotate upper nibble into low nibble for parameter lookup
DECODE_UPPER_STATUS_NIBBLE:
        RRA
        RRA
        RRA
        RRA
        AND $0F
        JP NZ, STORE_ENTITY_POSITION_AND_TEST
        LD A,$01

; STORE_ENTITY_POSITION_AND_TEST ($135B)
STORE_ENTITY_POSITION_AND_TEST:
        LD (HL),A
        INC HL
        PUSH AF
        PUSH HL
        LD B,(HL)
        LD (HL),C
        CALL READ_GAME_STATE_PARAMETER
        POP HL
        POP AF
        LD DE,$0008
        LD B,D
        ADD HL,DE
        LD (HL),C
        CP $0B
        JP M, RESET_EXPIRED_ENTITY_TIMER
        LD C,$05

; RESET_EXPIRED_ENTITY_TIMER ($1373)
RESET_EXPIRED_ENTITY_TIMER:
        DEC HL
        LD A,(HL)
        AND A
        RET NZ
        LD (HL),$08
        RET

; read game state parameter ($137A).
; Start lookup in state table at $1A2C
READ_GAME_STATE_PARAMETER:
        LD HL,$1A2C

; COMPARE_GAME_STATE_ENTRY ($137D)
COMPARE_GAME_STATE_ENTRY:
        LD A,B
        CP (HL)
        JP NZ, SKIP_GAME_STATE_FIELD
        INC HL
        LD A,C
        CP (HL)
        JP NZ, ADVANCE_GAME_STATE_ENTRY
        LD A,(DE)
        LD HL,($2050)
        ADD A,(HL)
        LD (HL),A
        RET

; SKIP_GAME_STATE_FIELD ($138F)
SKIP_GAME_STATE_FIELD:
        INC HL

; ADVANCE_GAME_STATE_ENTRY ($1390)
ADVANCE_GAME_STATE_ENTRY:
        INC HL
        INC DE
        LD A,L
        CP $06
        JP NZ, COMPARE_GAME_STATE_ENTRY
        RET

; lookup word pointer by index ($1399).
; Read a little-endian pointer at HL + 2*BC
LOOKUP_WORD_POINTER_BY_INDEX:
        ADD HL,BC
        ADD HL,BC
        LD E,(HL)
        INC HL
        LD D,(HL)
        EX DE,HL
        RET

; process entity record set ($13A0).
; Visit entity records beginning at $2091 and $209C
PROCESS_ENTITY_RECORD_SET:
        LD A,($2043)
        AND A
        RET NZ
        LD HL,$2091
        CALL UPDATE_FIRST_ACTIVE_ENTITY
        LD HL,$209C
        CALL UPDATE_FIRST_ACTIVE_ENTITY
        LD HL,$20A7
        CALL UPDATE_SECOND_ACTIVE_ENTITY
        LD HL,$20B2
        JP UPDATE_SECOND_ACTIVE_ENTITY

; update first active entity ($13BD).
; Update entity at RAM record $2091 and related score state
UPDATE_FIRST_ACTIVE_ENTITY:
        LD A,(HL)
        AND A
        RET P
        CALL TEST_ENTITY_MOTION_FIELDS
        RET Z
        CALL DECODE_ENTITY_ACTION_INDEX
        CP $07
        RET M
        CALL CLEAR_ENTITY_FLAGS_AND_MOTION
        CP $0A
        RET M
        SUB $09
        LD HL,$1990
        CP $04
        JP M, SKIP_TWO_BYTE_GAME_TABLE_ENTRIES
        LD HL,$206E
        LD A,$30
        LD (HL),A
        LD ($205C),A
        INC HL
        LD A,(HL)
        CP $DE
        JP C, CLEAR_FLAGS_BEFORE_GAME_RESET
        LD (HL),$DE

; CLEAR_FLAGS_BEFORE_GAME_RESET ($13EC)
CLEAR_FLAGS_BEFORE_GAME_RESET:
        XOR A
        JP CLEAR_CURRENT_GAME_FLAGS

; update second active entity ($13F0).
; Update entity at RAM record $209C and related score state
UPDATE_SECOND_ACTIVE_ENTITY:
        LD A,(HL)
        AND A
        RET P
        CALL TEST_ENTITY_MOTION_FIELDS
        RET Z
        CALL DECODE_ENTITY_ACTION_INDEX
        CP $0A
        RET P
        CALL CLEAR_ENTITY_FLAGS_AND_MOTION
        CP $07
        RET P
        SUB $03
        CP $01
        LD HL,$198A
        JP P, SKIP_TWO_BYTE_GAME_TABLE_ENTRIES
        LD HL,$205C
        LD A,$30
        LD (HL),A
        LD ($206E),A
        INC HL
        LD A,(HL)
        CP $30
        JP C, CLEAR_CURRENT_GAME_FLAGS
        LD (HL),$30

; CLEAR_CURRENT_GAME_FLAGS ($141F)
CLEAR_CURRENT_GAME_FLAGS:
        LD ($2055),A
        XOR A
        LD ($2025),A
        LD ($2027),A
        LD ($2028),A
        LD ($2057),A
        LD ($2058),A
        LD ($2022),A
        INC A
        LD ($2049),A
        LD ($2045),A
        LD ($2024),A
        LD ($2043),A
        LD A,($200A)
        AND A
        RET Z
        LD A,$04
        LD ($2026),A
        LD A,($2055)
        AND A
        LD A,$48
        JP Z, OUTPUT_ENTITY_CONTROL_AND_RETURN
        LD A,$88

; OUTPUT_ENTITY_CONTROL_AND_RETURN ($1457)
OUTPUT_ENTITY_CONTROL_AND_RETURN:
        OUT ($03),A
        RET

; clear entity flags and motion ($145A).
; Clear bit six and four motion/state bytes in entity record
CLEAR_ENTITY_FLAGS_AND_MOTION:
        LD A,(HL)
        AND $BF
        LD (HL),A
        LD DE,$0007
        ADD HL,DE
        XOR A
        LD (HL),A
        INC HL
        LD (HL),A
        INC HL
        LD (HL),A
        INC HL
        LD (HL),A
        LD A,B
        RET

; decode entity action index ($146C).
; Resolve action byte through table at $1981
DECODE_ENTITY_ACTION_INDEX:
        PUSH HL
        INC HL
        INC HL
        LD A,(HL)
        PUSH HL
        LD HL,$1981
        LD B,$01

; SCAN_ENTITY_BOUNDARY_ENTRY ($1476)
SCAN_ENTITY_BOUNDARY_ENTRY:
        INC B
        INC B
        INC B
        CP (HL)
        INC HL
        JP NC, SCAN_ENTITY_BOUNDARY_ENTRY
        POP HL
        INC HL
        INC HL
        LD A,(HL)
        LD HL,$1985
        LD DE,$1988

; SCAN_ENTITY_BOUNDARY_RECORDS ($1488)
SCAN_ENTITY_BOUNDARY_RECORDS:
        DEC B
        INC DE
        INC HL
        CP (HL)
        JP C, SCAN_ENTITY_BOUNDARY_RECORDS
        EX DE,HL
        SUB (HL)
        LD C,A
        LD A,B
        POP HL
        RET

; test entity motion fields ($1495).
; OR bytes at entity offsets +7 and +9
TEST_ENTITY_MOTION_FIELDS:
        PUSH HL
        LD DE,$0007
        ADD HL,DE
        LD A,(HL)
        INC HL
        INC HL
        OR (HL)
        POP HL
        RET

; SKIP_TWO_BYTE_GAME_TABLE_ENTRIES ($14A0)
SKIP_TWO_BYTE_GAME_TABLE_ENTRIES:
        INC HL
        INC HL
        DEC A
        JP NZ, SKIP_TWO_BYTE_GAME_TABLE_ENTRIES
        LD E,(HL)
        INC HL
        LD D,(HL)
        LD L,$01
        LD H,C
        EX DE,HL
        JP SET_SCREEN_ROW_STRIDE

; scan playfield entities ($14B0).
; Begin scan over entity records from $2086
SCAN_PLAYFIELD_ENTITIES:
        LD HL,$2086

; SCAN_ENTITY_SCREEN_LIMITS ($14B3)
SCAN_ENTITY_SCREEN_LIMITS:
        LD DE,$000B
        ADD HL,DE
        PUSH HL
        CALL TEST_ENTITY_SCREEN_LIMITS
        POP HL
        LD A,L
        CP $B2
        JP NZ, SCAN_ENTITY_SCREEN_LIMITS
        RET

; test entity screen limits ($14C3).
; Test entity coordinates against screen bounds
TEST_ENTITY_SCREEN_LIMITS:
        LD A,(HL)
        AND A
        RET P
        INC HL
        INC HL
        LD A,(HL)
        CP $08
        JP C, CLEAR_ENTITY_DIRECTION_FLAG
        CP $F8
        JP NC, CLEAR_ENTITY_DIRECTION_FLAG
        INC HL
        INC HL
        LD A,(HL)
        CP $10
        JP C, NEGATE_ENTITY_MOTION_BYTE
        CP $CC
        RET C

; NEGATE_ENTITY_MOTION_BYTE ($14DE)
NEGATE_ENTITY_MOTION_BYTE:
        DEC HL
        LD A,(HL)
        CPL
        INC A
        LD (HL),A
        RET

; CLEAR_ENTITY_DIRECTION_FLAG ($14E4)
CLEAR_ENTITY_DIRECTION_FLAG:
        DEC HL
        DEC HL
        LD A,(HL)
        AND $BF
        LD (HL),A
        RET

; check dual player events ($14EB).
; Handle event records at $206D and $205B
CHECK_DUAL_PLAYER_EVENTS:
        LD HL,$206D
        LD DE,$200D
        CALL HANDLE_ENTITY_EVENT_FLAG
        LD HL,$205B
        LD DE,$200E

; handle entity event flag ($14FA).
; Process active event flag in entity record and update $2022
HANDLE_ENTITY_EVENT_FLAG:
        LD A,(HL)
        AND A
        RET P
        AND $01
        RET Z
        INC HL
        INC HL
        INC HL
        LD A,(HL)
        CP $17
        RET NC
        XOR A
        LD ($2045),A
        DEC HL
        DEC HL
        LD A,(HL)
        AND $0F
        OR $E0
        LD (HL),A
        DEC HL
        LD A,(HL)
        AND $FE
        LD (HL),A
        LD A,$02
        LD ($2022),A
        LD A,($200A)
        AND A
        RET Z
        LD A,(DE)
        INC A
        DAA
        LD (DE),A
        JP WORD_RENDER

; Native subroutine UPDATE_SCORE_DISPLAY_FROM_STATE ($1529).
UPDATE_SCORE_DISPLAY_FROM_STATE:
        LD A,($2009)

; REDUCE_SCORE_TO_FIVE_STEP_REMAINDER ($152C)
REDUCE_SCORE_TO_FIVE_STEP_REMAINDER:
        SUB $05
        RET M
        JP NZ, REDUCE_SCORE_TO_FIVE_STEP_REMAINDER
        LD HL,($204C)
        LD A,L
        CP $20
        JP NC, LOAD_NEXT_SCORE_TABLE_BYTE
        LD HL,$1A23

; LOAD_NEXT_SCORE_TABLE_BYTE ($153E)
LOAD_NEXT_SCORE_TABLE_BYTE:
        LD B,(HL)
        DEC HL
        LD ($204C),HL
        LD A,($205C)
        AND $0F
        JP Z, WRITE_PENDING_ENTITY_SCORE
        LD A,B
        LD ($2067),A

; WRITE_PENDING_ENTITY_SCORE ($154F)
WRITE_PENDING_ENTITY_SCORE:
        LD A,($206E)
        AND $0F
        RET Z
        LD A,B
        LD ($2079),A
        RET

; Poll two controller ports, testing input state ($155A).
POLL_PLAYER_INPUTS:
        LD A,($2057)
        AND A
        JP Z, SAMPLE_FIRST_PLAYER_CONTROL_PORT
        IN A,($00)
        LD B,A
        IN A,($00)
        LD HL,$2020
        LD DE,$19B0
        CP B
        CALL Z,$1582

; SAMPLE_FIRST_PLAYER_CONTROL_PORT ($1570)
SAMPLE_FIRST_PLAYER_CONTROL_PORT:
        LD A,($2058)
        AND A
        RET Z
        IN A,($01)
        LD B,A
        IN A,($01)
        LD HL,$2021
        LD DE,$19C0
        CP B
        RET NZ

; Decode changed controller bits using input mask table ($1582).
DECODE_INPUT_TRANSITIONS:
        PUSH HL
        CPL
        PUSH AF
        RRCA
        RRCA
        RRCA
        RRCA
        AND $07
        LD C,A
        LD B,$00
        LD HL,$15B4
        ADD HL,BC
        POP AF
        AND $8F
        OR (HL)
        POP HL
        XOR (HL)
        RET Z
        LD C,A
        LD B,$01

; TEST_ROTATED_INPUT_BIT ($159C)
TEST_ROTATED_INPUT_BIT:
        LD A,C
        RRCA
        JP C,$15AA
        LD C,A
        LD A,B
        RLCA
        LD B,A
        INC DE
        INC DE
        JP TEST_ROTATED_INPUT_BIT

; Resolve two-byte controller callback pointer and jump ($15AA).
DISPATCH_INPUT_CALLBACK:
        LD A,B
        XOR (HL)
        LD (HL),A
        AND B
        EX DE,HL
        LD C,(HL)
        INC HL
        LD H,(HL)
        LD L,C
        JP (HL)
; Eight-button mask/shift lookup referenced by controller read at $158E.
INPUT_BIT_MASK_TABLE:
        DB $30,$70,$40,$50,$20,$50,$60,$10 ; $15B4 controller mask bytes

; Invoked by JP (HL) via $19B0 ($15BC).
PLAYER_1_INPUT_CALLBACK:
        LD HL,$205B
        LD DE,$2020
        JP SHARED_INPUT_UPDATE

; Invoked by JP (HL) via $19C0 ($15C5).
PLAYER_2_INPUT_CALLBACK:
        LD HL,$206D
        LD DE,$2021

; Sets state flag and input byte ($15CB).
SHARED_INPUT_UPDATE:
        LD A,(HL)
        OR $02
        LD (HL),A
        LD A,(DE)
        AND $7F
        INC HL
        LD (HL),A
        RET

; TEST_FIRST_PLAYER_ENTITY_STATUS ($15D5)
TEST_FIRST_PLAYER_ENTITY_STATUS:
        RET Z
        LD HL,$2091
        LD A,(HL)
        AND A
        JP P, CHECK_FIRST_PLAYER_ACTION_LIMIT
        LD HL,$209C
        LD A,(HL)
        AND A
        RET M

; CHECK_FIRST_PLAYER_ACTION_LIMIT ($15E4)
CHECK_FIRST_PLAYER_ACTION_LIMIT:
        LD DE,$2059
        LD A,(DE)
        CP $07
        RET P
        PUSH DE
        INC A
        LD (DE),A
        LD DE,$0004
        ADD HL,DE
        PUSH HL
        LD HL,$1E28
        LD DE,$3EA2
        CALL DISPLAY_ENCODED_TEXT
        LD HL,$205F
        LD E,(HL)
        LD D,$00
        DEC HL
        PUSH HL
        LD HL,$19CC
        LD B,$18

; CHECK_GAMEPLAY_INPUT_ENABLE ($1609)
CHECK_GAMEPLAY_INPUT_ENABLE:
        LD A,($200A)
        AND A
        JP Z, INDEX_INPUT_ACTION_TABLE
        LD A,B
        OUT ($03),A
        LD A,$04
        LD ($2026),A

; INDEX_INPUT_ACTION_TABLE ($1618)
INDEX_INPUT_ACTION_TABLE:
        ADD HL,DE
        ADD HL,DE
        ADD HL,DE
        ADD HL,DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        LD C,(HL)
        INC HL
        LD B,(HL)
        POP HL
        LD A,(HL)
        ADD A,B
        LD B,A
        DEC HL
        LD A,(HL)
        ADD A,C
        LD C,A
        POP HL
        LD (HL),B
        DEC HL
        LD (HL),D
        DEC HL
        LD (HL),C
        DEC HL
        LD (HL),E
        DEC HL
        LD (HL),$C0
        POP DE
        LD A,(DE)
        CP $06
        RET NZ
        INC A
        LD (DE),A
        INC DE
        LD A,E
        CP $5A
        JP Z, SELECT_INPUT_REPEAT_DELAY
        DEC DE
        DEC DE

; SELECT_INPUT_REPEAT_DELAY ($1646)
SELECT_INPUT_REPEAT_DELAY:
        LD B,$0A
        LD A,($2011)
        AND A
        JP Z, LIMIT_ACTION_REPEAT_DELAY
        LD B,$05

; LIMIT_ACTION_REPEAT_DELAY ($1651)
LIMIT_ACTION_REPEAT_DELAY:
        LD A,(DE)
        CP $06
        JP M, STORE_INPUT_ACTION_DELAY
        LD B,$02

; STORE_INPUT_ACTION_DELAY ($1659)
STORE_INPUT_ACTION_DELAY:
        LD A,B
        LD ($2025),A
        LD ($204A),A
        RET

; TEST_SECOND_PLAYER_ENTITY_STATUS ($1661)
TEST_SECOND_PLAYER_ENTITY_STATUS:
        RET Z
        LD HL,$20A7
        LD A,(HL)
        AND A
        JP P, CHECK_SECOND_PLAYER_ACTION_LIMIT
        LD HL,$20B2
        LD A,(HL)
        AND A
        RET M

; CHECK_SECOND_PLAYER_ACTION_LIMIT ($1670)
CHECK_SECOND_PLAYER_ACTION_LIMIT:
        LD DE,$205A
        LD A,(DE)
        CP $07
        RET P
        PUSH DE
        INC A
        LD (DE),A
        LD DE,$0004
        ADD HL,DE
        PUSH HL
        LD HL,$1E28
        LD DE,$3EB8
        CALL DISPLAY_ENCODED_TEXT
        LD HL,$2071
        LD E,(HL)
        LD D,$00
        DEC HL
        PUSH HL
        LD HL,$19E8
        LD B,$28
        JP CHECK_GAMEPLAY_INPUT_ENABLE

; debounce input port 02 ($1698).
; Read port $02 twice and process switch bit $40
DEBOUNCE_INPUT_PORT_02:
        LD HL,$200C
        IN A,($02)
        CPL
        LD B,A
        IN A,($02)
        CPL
        CP B
        RET NZ
        AND $40
        LD B,A
        XOR (HL)
        RET Z
        LD (HL),B
        LD A,B
        AND A
        RET Z
        LD A,$0C
        OUT ($03),A
        LD BC,$0064

; DEBOUNCE_PLAYER_BUTTON_DELAY ($16B4)
DEBOUNCE_PLAYER_BUTTON_DELAY:
        OUT ($04),A
        DEC B
        JP NZ, DEBOUNCE_PLAYER_BUTTON_DELAY
        DEC C
        JP NZ, DEBOUNCE_PLAYER_BUTTON_DELAY
        LD A,$08
        OUT ($03),A
        LD HL,$2012
        INC (HL)
        LD HL,$1DBA
        CALL STORE_PENDING_NATIVE_ADDRESS
        LD A,($200A)
        AND A
        RET NZ

; RESTART_GAME_SCRIPT_ROOT ($16D1)
RESTART_GAME_SCRIPT_ROOT:
        LD HL,BH_SCRIPT_ROOT_B
        LD (BH_SCRIPT_PC_RAM),HL
        LD SP,$2400
        JP ENTER_SCRIPT_DISPATCH_TICK

; draw score display field ($16DD).
; Format score data and render at screen address $240F
DRAW_SCORE_DISPLAY_FIELD:
        LD A,($2044)
        AND A
        RET Z
        LD DE,$2008
        LD BC,$2029
        CALL FORMAT_TWO_SCORE_NIBBLES
        LD HL,$2029
        LD DE,$240F
        LD A,$02
        JP DISPLAY_ENCODED_TEXT

; limit entity position ($16F6).
; Clamp entity coordinate when status is active
LIMIT_ENTITY_POSITION:
        LD HL,$207F
        LD A,(HL)
        AND A
        RET P
        INC HL
        INC HL
        INC HL
        LD A,(HL)
        CP $17
        JP NC, SELECT_ENTITY_POSITION_LIMIT
        LD A,$B6
        LD (HL),A

; SELECT_ENTITY_POSITION_LIMIT ($1708)
SELECT_ENTITY_POSITION_LIMIT:
        EX DE,HL
        LD HL,$1972
        LD BC,$1977

; SCAN_POSITION_LIMIT_TABLE ($170F)
SCAN_POSITION_LIMIT_TABLE:
        INC HL
        INC BC
        CP (HL)
        JP C, SCAN_POSITION_LIMIT_TABLE
        EX DE,HL
        LD A,(BC)
        DEC HL
        LD (HL),A
        RET

; dispatch pending game flags ($171A).
; Test bits of RAM $204B and call action handlers
DISPATCH_PENDING_GAME_FLAGS:
        LD HL,$204B
        LD A,(HL)
        AND A
        RET Z
        LD (HL),$00
        RRA
        PUSH AF
        CALL C, ROTATE_PLAYER_STATUS_FIELD
        POP AF
        RRA
        PUSH AF
        CALL C, ARM_GAMEPLAY_ACTION
        POP AF
        RRA
        PUSH AF
        CALL C, PULSE_OUTPUT_PORT_03
        POP AF
        RRA
        PUSH AF
        CALL C, UPDATE_COUNTDOWN_DISPLAY
        POP AF
        RRA
        PUSH AF
        CALL C, SELECT_STATUS_MESSAGE_PARAMETERS
        POP AF
        RRA
        CALL C,$191B
        RRA
        PUSH AF
        CALL C,$1910
        POP AF
        RRA
        CALL C,$1923
        RET

; pulse output port 03 ($174F).
; Write control value $08 to port $03
PULSE_OUTPUT_PORT_03:
        LD A,$08
        OUT ($03),A
        RET

; Native subroutine ROTATE_PLAYER_STATUS_FIELD ($1754).
ROTATE_PLAYER_STATUS_FIELD:
        LD HL,$2013
        LD B,$08

; ROTATE_ENTITY_STATUS_BITS ($1759)
ROTATE_ENTITY_STATUS_BITS:
        LD A,(HL)
        RLCA
        RLCA
        RLCA
        XOR (HL)
        RLA
        RLA
        LD HL,$2013
        LD A,(HL)
        RLA
        LD (HL),A
        INC HL
        LD A,(HL)
        RLA
        LD (HL),A
        DEC B
        JP NZ, ROTATE_ENTITY_STATUS_BITS
        OR $02
        AND $1F
        LD ($2028),A
        AND $07
        LD C,A
        LD B,$00
        LD HL,$1A74
        ADD HL,BC
        LD B,(HL)
        LD HL,$205E
        LD A,(HL)
        CP $A0
        JP C, CLAMP_ENTITY_DIRECTION_FIRST_LIMIT
        LD B,$01

; CLAMP_ENTITY_DIRECTION_FIRST_LIMIT ($178A)
CLAMP_ENTITY_DIRECTION_FIRST_LIMIT:
        CP $18
        JP NC, CLAMP_ENTITY_DIRECTION_SECOND_LIMIT
        LD B,$02

; CLAMP_ENTITY_DIRECTION_SECOND_LIMIT ($1791)
CLAMP_ENTITY_DIRECTION_SECOND_LIMIT:
        DEC HL
        LD A,(HL)
        CP $38
        JP C, CLAMP_ENTITY_DIRECTION_THIRD_LIMIT
        LD B,$04

; CLAMP_ENTITY_DIRECTION_THIRD_LIMIT ($179A)
CLAMP_ENTITY_DIRECTION_THIRD_LIMIT:
        CP $10
        JP NC, WRITE_CLAMPED_DIRECTION_BITS
        LD B,$08

; WRITE_CLAMPED_DIRECTION_BITS ($17A1)
WRITE_CLAMPED_DIRECTION_BITS:
        DEC HL
        LD A,(HL)
        AND $F0
        OR B
        LD (HL),A
        RET

; arm gameplay action ($17A8).
; Set action bit in RAM $2027 and update player state
ARM_GAMEPLAY_ACTION:
        LD A,($2009)
        OR $20
        LD ($2027),A
        XOR A
        CALL CALCULATE_PLAYER_POSITION_DELTA
        LD ($205F),A
        LD HL,$205C
        LD A,(HL)
        AND $0F
        OR B
        LD (HL),A
        JP TEST_FIRST_PLAYER_ENTITY_STATUS

; calculate player position delta ($17C2).
; Read two player positions and call signed-delta routine
CALCULATE_PLAYER_POSITION_DELTA:
        PUSH AF
        LD HL,$205D
        LD C,(HL)
        INC HL
        LD E,(HL)
        LD HL,$206F
        LD B,(HL)
        INC HL
        LD D,(HL)
        CALL CALCULATE_SIGNED_COORDINATE_DIFF
        ADD A,$14
        LD HL,$1A7A

; SCAN_ENTITY_COLLISION_THRESHOLD ($17D7)
SCAN_ENTITY_COLLISION_THRESHOLD:
        INC HL
        INC HL
        CP (HL)
        INC HL
        JP C, SCAN_ENTITY_COLLISION_THRESHOLD
        POP AF
        AND A
        JP Z, ROTATE_ENTITY_DIRECTION_BITS
        INC HL

; ROTATE_ENTITY_DIRECTION_BITS ($17E4)
ROTATE_ENTITY_DIRECTION_BITS:
        LD A,(HL)
        LD C,A
        RLA
        RLA
        RLA
        RLA
        AND $F0
        LD B,A
        LD A,C
        RET

; calculate signed coordinate diff ($17EF).
; Subtract coordinates and produce signed delta
CALCULATE_SIGNED_COORDINATE_DIFF:
        LD A,D
        SUB E
        RET Z
        LD E,A
        SBC A,A
        LD D,A
        LD HL,$0000
        LD A,$06

; INDEX_ENTITY_RECORD_STRIDE ($17FA)
INDEX_ENTITY_RECORD_STRIDE:
        ADD HL,DE
        DEC A
        JP NZ, INDEX_ENTITY_RECORD_STRIDE
        LD A,H

        ORG $1800
; ROM device rome.cpu | $1800–$1FFF
        AND A
        LD ($2048),A
        CALL M, NEGATE_HL_TWOS_COMPLEMENT
        LD A,B
        SUB C
        RET Z
        LD B,H
        LD C,L
        LD L,A
        SBC A,A
        LD H,A
        CALL NEGATE_HL_TWOS_COMPLEMENT
        EX DE,HL
        LD A,$11
        LD HL,$0000

; ACCUMULATE_STATE_POSITION_WITH_CARRY ($1818)
ACCUMULATE_STATE_POSITION_WITH_CARRY:
        PUSH HL
        ADD HL,DE
        JP NC, COMPLETE_STATE_POSITION_SUM
        EX (SP),HL

; COMPLETE_STATE_POSITION_SUM ($181E)
COMPLETE_STATE_POSITION_SUM:
        POP HL
        PUSH AF
        LD A,C
        RLA
        LD C,A
        LD A,B
        RLA
        LD B,A
        LD A,L
        RLA
        LD L,A
        LD A,H
        RLA
        LD H,A
        POP AF
        DEC A
        JP NZ, ACCUMULATE_STATE_POSITION_WITH_CARRY
        XOR A
        LD A,H
        RRA
        LD D,A
        LD A,L
        RRA
        LD E,A
        LD A,($2048)
        AND A
        LD A,C
        RET P
        CPL
        INC A
        RET

; negate hl twos complement ($1841).
; Invert HL bytes and increment to form two's complement
NEGATE_HL_TWOS_COMPLEMENT:
        LD A,H
        CPL
        LD H,A
        LD A,L
        CPL
        LD L,A
        INC HL
        RET

; update countdown display ($1849).
; Decrement RAM $204A and write formatted display
UPDATE_COUNTDOWN_DISPLAY:
        LD DE,$204A
        LD A,(DE)
        DEC A
        JP Z, CLEAR_ACTIVE_ROUND_FLAGS
        LD (DE),A
        OR $30
        LD HL,$2029
        LD (HL),A
        LD DE,$3EB0
        LD A,$01
        CALL DISPLAY_ENCODED_TEXT

; SET_ROUND_RESET_DELAY ($1860)
SET_ROUND_RESET_DELAY:
        LD A,$1E
        LD ($2025),A
        RET

; CLEAR_ACTIVE_ROUND_FLAGS ($1866)
CLEAR_ACTIVE_ROUND_FLAGS:
        XOR A
        LD ($2057),A
        LD ($2058),A
        LD ($2027),A
        CALL SCAN_ENTITY_RECORD_STATUS
        JP M, SET_ROUND_RESET_DELAY
        JP RESTORE_SCRIPT_CONTINUATION

; scan entity record status ($1879).
; Walk 11-byte entity records and test sign/status
SCAN_ENTITY_RECORD_STATUS:
        LD HL,$2086
        LD DE,$000B

; ADVANCE_ENTITY_STATUS_RECORD ($187F)
ADVANCE_ENTITY_STATUS_RECORD:
        ADD HL,DE
        LD A,(HL)
        AND A
        RET M
        LD A,L
        CP $B2
        JP NZ, ADVANCE_ENTITY_STATUS_RECORD
        RET

; select status message parameters ($188A).
; Select state-dependent data table from RAM $2055
SELECT_STATUS_MESSAGE_PARAMETERS:
        LD HL,$2055
        LD A,(HL)
        AND A
        LD DE,$205E
        JP NZ, INCREMENT_GAME_STATE_COUNTER
        LD DE,$2070

; INCREMENT_GAME_STATE_COUNTER ($1898)
INCREMENT_GAME_STATE_COUNTER:
        INC HL
        INC (HL)
        LD C,(HL)
        LD B,$00
        LD HL,$197C
        ADD HL,BC
        LD A,(HL)
        EX DE,HL
        LD D,(HL)
        DEC HL
        LD E,(HL)
        DEC HL
        LD (HL),A
        DEC HL
        RRA
        LD A,$47
        JP C, DISPATCH_GAME_STATE_VIA_TABLE
        DEC A

; DISPATCH_GAME_STATE_VIA_TABLE ($18B0)
DISPATCH_GAME_STATE_VIA_TABLE:
        OR (HL)
        LD (HL),A
        LD HL,$1A22
        ADD HL,BC
        ADD HL,BC
        LD A,(HL)
        INC HL
        LD H,(HL)
        LD L,A
        JP (HL)

; GAME_STATE_DISPATCH_TARGET ($18BC)
GAME_STATE_DISPATCH_TARGET:
        LD A,$0F
        LD ($2024),A
        CALL SCALE_FRAME_WORD_TO_VIDEO_PAGE
        SUB $04
        CP $25
        JP NC, STORE_SELECTED_STATE_POINTER
        ADD A,$07

; STORE_SELECTED_STATE_POINTER ($18CD)
STORE_SELECTED_STATE_POINTER:
        LD D,A
        EX DE,HL
        LD ($204E),HL
        EX DE,HL
        LD A,($2009)
        AND $1C
        LD C,A
        LD B,$00
        LD HL,$1E2E
        ADD HL,BC
        LD A,$04
        JP DISPLAY_ENCODED_TEXT

; State-specific event handler ($18E4).
GAME_STATE_ALTERNATE:
        LD HL,$1DC8
        LD A,($2055)
        AND A
        JP Z, UPDATE_SELECTED_GAME_STATE
        LD HL,$1DE0

; Branch target: choose state-dependent display/data block.
UPDATE_SELECTED_GAME_STATE:
        CALL $1C82
        LD A,$0A
        LD ($2024),A
        LD HL,($204E)
        EX DE,HL
        LD A,$0F
        JP DRAW_INDEXED_CHARACTER

; Third native state destination ($1902).
GAME_STATE_ALT_2:
        LD A,$0F
        LD ($2024),A
        LD HL,($204E)
        EX DE,HL
        LD A,$10
        JP DRAW_INDEXED_CHARACTER

; Restore script pointer from RAM $200F ($1910).
RESTORE_SCRIPT_CONTINUATION:
        XOR A
        LD ($2023),A
        LD HL,($200F)
        LD (BH_SCRIPT_PC_RAM),HL
        RET

; Advance the saved bytecode pointer one byte ($191B).
ADVANCE_SCRIPT_POINTER:
        LD HL,(BH_SCRIPT_PC_RAM)
        INC HL
        LD (BH_SCRIPT_PC_RAM),HL
        RET

; Reset game flags and install game script root ($1923).
RESET_GAME_SCRIPT_STATE:
        XOR A
        LD ($2057),A
        LD ($2058),A
        LD ($2027),A
        LD ($2025),A
        CALL SCAN_ENTITY_RECORD_STATUS
        JP M,SET_GAME_PENDING_FLAG
        LD A,($2006)
        SUB $67
        JP NZ,SET_GAME_PENDING_FLAG
        LD ($200A),A
        LD HL,BH_SCRIPT_ROOT_A
        LD (BH_SCRIPT_PC_RAM),HL
        LD HL,$1DF6
        JP STORE_PENDING_NATIVE_ADDRESS

; Set game state RAM $2008 ($194D).
SET_GAME_PENDING_FLAG:
        LD A,$01
        LD ($2008),A
        RET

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
        DW TEST_FIRST_PLAYER_ENTITY_STATUS ; bit 7, ROM $19BE

; Eight native destinations for controller/player 2.
PLAYER_2_CALLBACK_TABLE:
        DW PLAYER_2_INPUT_CALLBACK ; bit 0, ROM $19C0
        DW PLAYER_2_INPUT_CALLBACK ; bit 1, ROM $19C2
        DW PLAYER_2_INPUT_CALLBACK ; bit 2, ROM $19C4
        DW PLAYER_2_INPUT_CALLBACK ; bit 3, ROM $19C6
        DW PLAYER_2_INPUT_CALLBACK ; bit 4, ROM $19C8
        DW PLAYER_2_INPUT_CALLBACK ; bit 5, ROM $19CA
        DW PLAYER_2_INPUT_CALLBACK ; bit 6, ROM $19CC
        DW TEST_SECOND_PLAYER_ENTITY_STATUS ; bit 7, ROM $19CE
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

; WORD_DRAW_INDEXED_GLYPH ($1B68)
WORD_DRAW_INDEXED_GLYPH:
; OPCODE $02 | 3 inline payload bytes | Inline glyph index and 16-bit destination; draw via encoded character renderer
        LD A,(DE)
        INC DE
        CALL FETCH_SCRIPT_WORD
        EX DE,HL

; Select encoded glyph and call drawing path ($1B6E).
DRAW_INDEXED_CHARACTER:
        LD C,A
        LD HL,$1E4E

; GLYPH_STREAM_SCAN_LOOP ($1B72)
GLYPH_STREAM_SCAN_LOOP:
        LD A,(HL)
        INC HL
        AND A
        JP P, GLYPH_STREAM_SCAN_LOOP
        DEC C
        JP NZ, GLYPH_STREAM_SCAN_LOOP
        AND $7F
        JP DISPLAY_ENCODED_TEXT

; WORD_SET_STATE_BYTE ($1B81)
WORD_SET_STATE_BYTE:
; OPCODE $03 | 1 inline payload byte | Store inline byte in RAM $2023; advance RAM script PC $2006
        EX DE,HL
        LD A,(HL)
        LD ($2023),A
        INC HL
        LD (BH_SCRIPT_PC_RAM),HL

; WORD_RETURN_NATIVE ($1B8A)
WORD_RETURN_NATIVE:
; OPCODE $01 | 0 inline payload bytes | RET through native 8080 stack; no independent TERSE return stack
        RET

; WORD_SET_EVENT_CALLBACK ($1B8B)
WORD_SET_EVENT_CALLBACK:
; OPCODE $04 | 3 inline payload bytes | Store event byte $2022, native callback pointer $200F; advance script
        EX DE,HL
        LD A,(HL)
        LD ($2022),A
        INC HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        LD (BH_SCRIPT_PC_RAM),HL
        EX DE,HL
        LD ($200F),HL
        RET

; WORD_JUMP_SCRIPT ($1B9D)
WORD_JUMP_SCRIPT:
; OPCODE $05 | 2 inline payload bytes | Replace RAM script PC $2006 with inline 16-bit destination
        EX DE,HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        EX DE,HL
        LD (BH_SCRIPT_PC_RAM),HL
        RET

; WORD_STORE_RAM_BYTE ($1BA6)
WORD_STORE_RAM_BYTE:
; OPCODE $06 | 3 inline payload bytes | Write literal byte to inline 16-bit RAM destination; advance script PC
        EX DE,HL
        LD A,(HL)
        INC HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        LD (BH_SCRIPT_PC_RAM),HL
        LD (DE),A
        RET

; WORD_CHECK_EVENT ($1BB2)
WORD_CHECK_EVENT:
; OPCODE $07 | 0 inline payload bytes | Combine event bytes $200D/$200E and store state in RAM $2047
        LD HL,$200D
        LD A,(HL)
        INC HL
        OR (HL)
        CP $04
        JP P, STORE_EVENT_STATUS_AND_PREPARE_DISPLAY
        XOR A

; STORE_EVENT_STATUS_AND_PREPARE_DISPLAY ($1BBE)
STORE_EVENT_STATUS_AND_PREPARE_DISPLAY:
        LD ($2047),A
        LD HL,$0DAF
        LD DE,$3A0D
        CALL LOAD_COPY_COUNT_FROM_STREAM
        LD HL,$1A14
        LD A,($200D)
        CALL LIMIT_EVENT_CODE_TO_THREE
        LD HL,$1A08
        LD A,($200E)

; limit event code to three ($1BD9).
; Reduce nonzero event value to at most $03
LIMIT_EVENT_CODE_TO_THREE:
        AND A
        RET Z
        CP $03
        JP M, LOOKUP_EVENT_DISPLAY_PARAMETER
        LD A,$03

; LOOKUP_EVENT_DISPLAY_PARAMETER ($1BE2)
LOOKUP_EVENT_DISPLAY_PARAMETER:
        PUSH AF
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        PUSH DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        EX (SP),HL
        CALL LOAD_COPY_COUNT_FROM_STREAM
        POP HL
        POP AF
        DEC A
        JP NZ, LOOKUP_EVENT_DISPLAY_PARAMETER
        RET

; load copy count from stream ($1BF7).
; Read a 16-bit byte count and advance source
LOAD_COPY_COUNT_FROM_STREAM:
        LD C,(HL)
        INC HL
        LD B,(HL)
        INC HL
        EX DE,HL

; copy counted bytes ($1BFC).
; Copy successive bytes from DE to HL using BC count
COPY_COUNTED_BYTES:
        PUSH BC
        PUSH HL

; COPY_BYTES_LOOP ($1BFE)
COPY_BYTES_LOOP:
        LD A,(DE)
        INC DE
        LD (HL),A
        INC HL
        DEC C
        JP NZ, COPY_BYTES_LOOP
        POP HL
        LD BC,$0020
        ADD HL,BC
        POP BC
        DEC B
        JP NZ, COPY_COUNTED_BYTES
        RET

; WORD_COPY_FIVE_BYTES ($1C11)
WORD_COPY_FIVE_BYTES:
; OPCODE $09 | 7 inline payload bytes | Read destination word and copy five inline bytes to RAM
        EX DE,HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        LD C,$05

; copy five bytes loop ($1C18).
; Transfer a 5-byte script payload to decreasing RAM addresses
COPY_FIVE_BYTES_LOOP:
        LD A,(HL)
        INC HL
        LD (DE),A
        DEC DE
        DEC C
        JP NZ, COPY_FIVE_BYTES_LOOP
        LD (BH_SCRIPT_PC_RAM),HL
        RET

; WORD_RENDER ($1C24)
WORD_RENDER:
; OPCODE $0A | 0 inline payload bytes | Format two native display fields using $200D/$2029 and $2400
        LD DE,$200D
        LD BC,$2029
        CALL FORMAT_TWO_SCORE_NIBBLES
        INC DE
        CALL FORMAT_TWO_SCORE_NIBBLES
        LD DE,$2400
        LD HL,$2029
        LD A,$02
        CALL DISPLAY_ENCODED_TEXT
        LD DE,$241E
        LD A,$02
        JP DISPLAY_ENCODED_TEXT

; format two score nibbles ($1C44).
; Convert two nibbles from (DE) into display character bytes at (BC)
FORMAT_TWO_SCORE_NIBBLES:
        LD A,(DE)
        RRA
        RRA
        RRA
        RRA
        AND $0F
        JP NZ, FORMAT_SCORE_NIBBLE_TAIL
        LD A,$10

; format score nibble tail ($1C50).
; Write high/low score digits to two-byte display buffer
FORMAT_SCORE_NIBBLE_TAIL:
        ADD A,$30
        LD (BC),A
        INC BC
        LD A,(DE)
        AND $0F
        ADD A,$30
        LD (BC),A
        INC BC
        RET

; WORD_IF_RAM_ZERO ($1C5C)
WORD_IF_RAM_ZERO:
; OPCODE $0B | 4 inline payload bytes | Conditional script branch: RAM test address and target address
        EX DE,HL
        LD C,(HL)
        INC HL
        LD B,(HL)
        INC HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        LD A,(BC)
        AND A
        JP NZ, COMPLETE_SCRIPT_CONDITION_FALLTHROUGH
        EX DE,HL

; COMPLETE_SCRIPT_CONDITION_FALLTHROUGH ($1C6B)
COMPLETE_SCRIPT_CONDITION_FALLTHROUGH:
        LD (BH_SCRIPT_PC_RAM),HL
        RET

; WORD_RENDER_2 ($1C6F)
WORD_RENDER_2:
; OPCODE $0C | 0 inline payload bytes | Configure native copy/render operation for screen state
        LD HL,$3A0D
        LD DE,$20BD
        LD BC,$2406
        JP COPY_COUNTED_BYTES

; WORD_NATIVE_TRANSFER ($1C7B)
WORD_NATIVE_TRANSFER:
; OPCODE $0F | 2 inline payload bytes | Fetch inline native entry address and JP (HL)
        CALL FETCH_SCRIPT_WORD
        JP (HL)

; WORD_ARM_CALLBACK ($1C7F)
WORD_ARM_CALLBACK:
; OPCODE $10 | 2 inline payload bytes | Conditional store of inline native callback to RAM $2000
        CALL FETCH_SCRIPT_WORD
        LD A,($200A)
        AND A
        RET Z

; store pending native address ($1C87).
; Save HL into RAM $2000 as native continuation
STORE_PENDING_NATIVE_ADDRESS:
        LD ($2000),HL
        RET

; Read little-endian inline script address and update $2006 ($1C8B).
FETCH_SCRIPT_WORD:
        EX DE,HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        LD (BH_SCRIPT_PC_RAM),HL
        EX DE,HL
        RET

; SCRIPT_NATIVE_TRANSFER_1C95 ($1C95)
SCRIPT_NATIVE_TRANSFER_1C95:
; Native destination of script $1AE8 opcode $0F, address bytes 95 1C.
        LD A,($2012)
        LD C,$05
        CP $04
        JP NC, SET_SELECTION_DISPLAY_DESTINATION
        DEC A
        RLCA
        RLCA
        LD B,A
        IN A,($02)
        AND $03
        OR B
        LD C,A
        LD B,$00
        LD HL,$1D17
        ADD HL,BC
        LD C,(HL)

; SET_SELECTION_DISPLAY_DESTINATION ($1CB0)
SET_SELECTION_DISPLAY_DESTINATION:
        LD DE,$2800
        LD DE,$2800

; DRAW_SELECTED_MESSAGE_BITS ($1CB6)
DRAW_SELECTED_MESSAGE_BITS:
        INC B
        LD A,C
        AND A
        RRA
        LD C,A
        JP NC, CHECK_REMAINING_MESSAGE_BITS
        PUSH BC
        PUSH DE
        LD A,B
        CALL DRAW_INDEXED_CHARACTER
        POP HL
        LD DE,$0200
        ADD HL,DE
        EX DE,HL
        POP BC
        JP DRAW_SELECTED_MESSAGE_BITS

; CHECK_REMAINING_MESSAGE_BITS ($1CCE)
CHECK_REMAINING_MESSAGE_BITS:
        JP NZ, DRAW_SELECTED_MESSAGE_BITS

; WAIT_FOR_PLAYER_SELECTION ($1CD1)
WAIT_FOR_PLAYER_SELECTION:
        OUT ($04),A
        IN A,($02)
        CPL
        AND $A0
        JP Z, WAIT_FOR_PLAYER_SELECTION
        RLCA
        AND $01
        LD C,A
        IN A,($02)
        RLCA
        AND $06
        OR C
        LD C,A
        LD B,$00
        LD HL,$1D23
        ADD HL,BC
        LD B,(HL)
        LD HL,$2012
        LD A,(HL)
        SUB B
        JP M, WAIT_FOR_PLAYER_SELECTION
        DI
        LD A,(HL)
        SUB B
        LD (HL),A
        LD A,C
        AND $01
        DEC A
        LD ($2011),A
        DEC A
        LD ($200A),A
        IN A,($02)
        AND $0C
        RLCA
        RLCA
        ADD A,$64
        LD ($2008),A
        XOR A
        LD ($200D),A
        LD ($200E),A
        RET
; Controller-direction values indexed by input handler $1C95.
CONTROLLER_DIRECTION_TABLE_A:
        DB $2B,$05,$08,$08,$05,$05,$33,$05,$05,$05,$2B,$05 ; $1D17 controller direction lookup bytes
; Alternate controller-direction values from $1C95.
CONTROLLER_DIRECTION_TABLE_B:
        DB $01,$02,$01,$01,$02,$04,$02,$02 ; $1D23 controller direction lookup bytes

; WORD_SCORE_SOUND ($1D2B)
WORD_SCORE_SOUND:
; OPCODE $0D | 0 inline payload bytes | Update score/sound state after testing $2049
        LD A,($2049)
        AND A
        RET NZ
        LD A,$01
        CALL CALCULATE_PLAYER_POSITION_DELTA
        LD ($2071),A
        LD HL,$206E
        LD A,(HL)
        AND $0F
        OR B
        LD (HL),A
        DEC HL
        LD A,(HL)
        OR $42
        LD (HL),A
        JP TEST_SECOND_PLAYER_ENTITY_STATUS

; WORD_CHECK_STATUS ($1D48)
WORD_CHECK_STATUS:
; OPCODE $0E | 0 inline payload bytes | Test game status RAM $2012; native branch to $16D1
        LD A,($2012)
        AND A
        JP NZ, RESTART_GAME_SCRIPT_ROOT
        RET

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
