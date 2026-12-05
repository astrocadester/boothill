;*******************************************************************************
; BOOT HILL (1977)
;*******************************************************************************
; Midway arcade game developed by Dave Nutting Associates (DNA).
; CPU       : Intel 8080
; Software  : Native game services and a 16-word indexed-bytecode interpreter
; ROM       : romh.cpu / romg.cpu / romf.cpu / rome.cpu
; Build     : zmac v1.3, four original 2 KB ROM devices
;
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
BH_CMD_SET_SOUND_SEQUENCE_POINTER    EQU $10

        ORG $0000
; ROM device romh.cpu | $0000–$07FF

; Initialize control output and enter the startup memory test.
RESET_ENTRY:
        NOP
        NOP
        XOR A
        OUT ($03),A
        JP BOOT_TEST_VIDEO_RAM

; Save the interrupted registers and enter the first frame phase.
IRQ_ENTRY_08:
        PUSH AF
        PUSH BC
        PUSH DE
        PUSH HL
        JP IRQ_FRAME_PHASE_A
; IRQ 08 terminator/padding before vector $0010
IRQ_VECTOR_PADDING_000F:
        DB $00 ; $000F byte between two interrupt vectors

; Save the interrupted registers and enter the alternate frame phase.
IRQ_ENTRY_10:
        PUSH AF
        PUSH BC
        PUSH DE
        PUSH HL
        JP IRQ_FRAME_PHASE_B

; Startup hardware and video-memory test entry
BOOT_TEST_VIDEO_RAM:
        IN A,($02)
        AND $10
        JP Z, INITIALIZE_RUNTIME_AND_SCRIPT
        LD B,$01
        LD DE,$0000

; Test RAM from $2000 through $3FFF with the current bit pattern.
; D and E accumulate failures at even and odd addresses.
BOOT_RAM_FORWARD_BEGIN:
        LD HL,$2000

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

BOOT_RAM_ACCUMULATE_LOW_BYTE:
        OR E
        LD E,A

BOOT_RAM_ADVANCE_FORWARD:
        INC HL
        LD A,H
        CP $40
        JP NZ, BOOT_RAM_FORWARD_WRITE_TEST

; Verify RAM in descending address order and test the complemented pattern.
; Preserve the accumulated failure masks in D and E.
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

BOOT_RAM_REVERSE_LOW_BYTE:
        OR E
        LD E,A

; Write and verify the complement of the current test pattern.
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

BOOT_RAM_TRACK_LOW_BYTE:
        OR E
        LD E,A

BOOT_RAM_REVERSE_CONTINUE:
        JP BOOT_RAM_REVERSE_SWEEP

; Verify the complemented pattern in ascending order, then clear each cell.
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

BOOT_RAM_CLEAR_LOW_BYTE:
        OR E
        LD E,A

BOOT_RAM_CLEAR_CELL:
        XOR A
        LD (HL),A
        JP BOOT_RAM_CLEAR_SWEEP

; Rotate the test pattern through all eight bits before checking failures.
; If RAM passes, continue with the ROM checksum test.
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

; Display the accumulated RAM failure masks as individual bits.
BOOT_CHECKSUM_WORD_BEGIN:
        LD HL,$0000
        ADD HL,SP
        LD C,$10

BOOT_CHECKSUM_SHIFT:
        XOR A
        ADD HL,HL
        JP C, BOOT_CHECKSUM_EMIT_BIT
        CPL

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

; Initialize the stack and checksum each ROM span.
BOOT_ROM_CHECK_BEGIN:
        LD SP,$2400
        LD HL,$0000
        LD DE,$0000
        LD C,$04

FINISH_STARTUP_CHECKSUM_PATH:
        XOR A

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
        LD HL,BOOT_ROM_CHECKSUM_REFERENCE
        ADD HL,DE
        CP (HL)
        LD A,$40
        JP Z, BOOT_ROM_COMPARE_CONTINUE
        LD HL,$2000
        INC (HL)
        LD HL,ROM_CHECK_FAILURE_DISPLAY_CODES
        ADD HL,DE
        LD A,(HL)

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

; Endless output-port signal loop
ERROR_OUTPUT_HALT_LOOP:
        OUT ($04),A
        JP ERROR_OUTPUT_HALT_LOOP
; Compared by ACCUMULATE_ROM_CHECKSUM via HL=$011F and DE offset.
BOOT_ROM_CHECKSUM_REFERENCE:
; Eight indexed comparison bytes at $011F-$0126; DE selects the ROM bank
; result tested by ACCUMULATE_ROM_CHECKSUM at $00E4.
        DB $00 ; checksum comparison slot 0
        DB $CA ; checksum comparison slot 1
        DB $40 ; checksum comparison slot 2
        DB $19 ; checksum comparison slot 3
        DB $47 ; checksum comparison slot 4
        DB $E8 ; checksum comparison slot 5
        DB $B8 ; checksum comparison slot 6
        DB $00 ; checksum comparison slot 7

ROM_CHECK_SEPARATOR_BYTE:
        DB $BC ; $0127 between the two indexed 8-byte groups

ROM_CHECK_FAILURE_DISPLAY_CODES:
; $0128-$012F: eight glyph codes indexed by the failed-ROM branch.
; Original display alphabet uses $40 as a blank and $41-$5A for A-Z.
        DB "HHGGFFED"

; Interpret encoded character stream into display bytes.
; A is the remaining glyph count, DE the video destination. Negative bytes
; are skipped. Bytes below $30 advance DE by $30-byte without consuming
; a glyph count; only a rendered glyph decrements A.
DISPLAY_ENCODED_TEXT:
        PUSH AF

; Skip high-bit markers and distinguish spacing controls from glyph codes.
SCAN_ENCODED_MESSAGE_RECORD:
        LD A,(HL)
        INC HL
        AND A
        JP M, SCAN_ENCODED_MESSAGE_RECORD
        SUB $30
        JP P, SELECT_TEXT_GLYPH_ROW
        LD B,A

; Advance one screen byte; at a 32-byte boundary advance the row group.
ADVANCE_TEXT_SCREEN_COLUMN:
        INC DE
        LD A,E
        AND $1F
        JP NZ, ADVANCE_MESSAGE_RENDER_COUNTER
        INC D
        INC D

ADVANCE_MESSAGE_RENDER_COUNTER:
        INC B
        JP NZ, ADVANCE_TEXT_SCREEN_COLUMN
        JP SCAN_ENCODED_MESSAGE_RECORD

; Convert the encoded character to its font index, skipping unused codes.
SELECT_TEXT_GLYPH_ROW:
        PUSH HL
        PUSH DE
        INC A
        CP $0B
        JP M, LOAD_TEXT_FONT_ADDRESS
        SUB $06

LOAD_TEXT_FONT_ADDRESS:
        LD HL,$0171
        LD BC,$000A

INDEX_TEXT_GLYPH_ROW:
        ADD HL,BC
        DEC A
        JP NZ, INDEX_TEXT_GLYPH_ROW
        EX DE,HL
        LD BC,$0020
        LD A,$0A

; Copy ten glyph rows from DE to HL with a 32-byte video stride.
; Restore the message cursor and decrement the remaining glyph count.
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

; ROM font is 39 glyphs x 10 scanlines = 390 bytes ($017B-$0300).
; DISPLAY_ENCODED_TEXT selects a glyph with $0171 + 10 * decoded index.
; Encoded $30-$39 select 0-9, $40 selects blank, $41-$5A select A-Z; $5B-$5C select symbols.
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

; The text renderer uses 10 scanlines per symbol. Encoded $5B selects
; an exclamation-shaped glyph; $5C selects a decorative wedge glyph.
; The ASCII bracket and backslash are encoding values, not drawn shapes.

FONT_EXCLAMATION:
        DB $C0 ; 00 ##......
        DB $C0 ; 01 ##......
        DB $C0 ; 02 ##......
        DB $C0 ; 03 ##......
        DB $C0 ; 04 ##......
        DB $C0 ; 05 ##......
        DB $00 ; 06 ........
        DB $00 ; 07 ........
        DB $C0 ; 08 ##......
        DB $C0 ; 09 ##......

FONT_DECORATIVE_WEDGE:
        DB $10 ; 00 ...#....
        DB $38 ; 01 ..###...
        DB $38 ; 02 ..###...
        DB $38 ; 03 ..###...
        DB $38 ; 04 ..###...
        DB $38 ; 05 ..###...
        DB $38 ; 06 ..###...
        DB $38 ; 07 ..###...
        DB $38 ; 08 ..###...
        DB $7C ; 09 .#####..

; Graphic ID selects a group of five size variants.
GRAPHIC_FRAME_GROUP_INDEX:
        DW GRAPHIC_FRAME_GROUP_04 ; group pointer at $0301
        DW GRAPHIC_FRAME_GROUP_05 ; group pointer at $0303
        DW GRAPHIC_FRAME_GROUP_09 ; group pointer at $0305
        DW GRAPHIC_FRAME_GROUP_08 ; group pointer at $0307
        DW GRAPHIC_FRAME_GROUP_11 ; group pointer at $0309
        DW GRAPHIC_FRAME_GROUP_06 ; group pointer at $030B
        DW GRAPHIC_FRAME_GROUP_10 ; group pointer at $030D
        DW GRAPHIC_FRAME_GROUP_07 ; group pointer at $030F
        DW GRAPHIC_FRAME_GROUP_12 ; group pointer at $0311
        DW GRAPHIC_FRAME_GROUP_13 ; group pointer at $0313
        DW GRAPHIC_FRAME_GROUP_14 ; group pointer at $0315
        DW GRAPHIC_FRAME_GROUP_01 ; group pointer at $0317
        DW GRAPHIC_FRAME_GROUP_02 ; group pointer at $0319
        DW GRAPHIC_FRAME_GROUP_03 ; group pointer at $031B
        DW GRAPHIC_FRAME_GROUP_00 ; group pointer at $031D

; Graphic size tables.

; Fixed-size graphic.
GRAPHIC_FRAME_GROUP_00:
        DW BITMAP_ROUNDED_PILLAR
        DW BITMAP_ROUNDED_PILLAR
        DW BITMAP_ROUNDED_PILLAR
        DW BITMAP_ROUNDED_PILLAR
        DW BITMAP_ROUNDED_PILLAR

; Fixed-size graphic.
GRAPHIC_FRAME_GROUP_01:
        DW BITMAP_IRREGULAR_SILHOUETTE
        DW BITMAP_IRREGULAR_SILHOUETTE
        DW BITMAP_IRREGULAR_SILHOUETTE
        DW BITMAP_IRREGULAR_SILHOUETTE
        DW BITMAP_IRREGULAR_SILHOUETTE

; Five size selections.
GRAPHIC_FRAME_GROUP_02:
        DW BITMAP_COWBOY_FALLING_LARGE
        DW BITMAP_COWBOY_FALLING_LARGE
        DW BITMAP_COWBOY_FALLING_MEDIUM
        DW BITMAP_COWBOY_FALLING_MEDIUM
        DW BITMAP_COWBOY_FALLING_SMALL

; Five size selections.
GRAPHIC_FRAME_GROUP_03:
        DW BITMAP_COWBOY_PRONE_SIZE_1
        DW BITMAP_COWBOY_PRONE_SIZE_2
        DW BITMAP_COWBOY_PRONE_SIZE_3
        DW BITMAP_COWBOY_PRONE_SIZE_4
        DW BITMAP_COWBOY_PRONE_SIZE_5

; Five size selections.
GRAPHIC_FRAME_GROUP_04:
        DW BITMAP_SKULL_SHAPED_SIZE_1
        DW BITMAP_SKULL_SHAPED_SIZE_2
        DW BITMAP_SKULL_SHAPED_SIZE_3
        DW BITMAP_SKULL_SHAPED_SIZE_4
        DW BITMAP_SKULL_SHAPED_SIZE_5

; Cowboy aiming pose 1: five sizes.
GRAPHIC_FRAME_GROUP_05:
        DW BITMAP_COWBOY_AIM_01_SIZE_1
        DW BITMAP_COWBOY_AIM_01_SIZE_2
        DW BITMAP_COWBOY_AIM_01_SIZE_3
        DW BITMAP_COWBOY_AIM_01_SIZE_4
        DW BITMAP_COWBOY_AIM_01_SIZE_5

; Cowboy aiming pose 2: five sizes.
GRAPHIC_FRAME_GROUP_06:
        DW BITMAP_COWBOY_AIM_02_SIZE_1
        DW BITMAP_COWBOY_AIM_02_SIZE_2
        DW BITMAP_COWBOY_AIM_02_SIZE_3
        DW BITMAP_COWBOY_AIM_02_SIZE_4
        DW BITMAP_COWBOY_AIM_02_SIZE_5

; Cowboy aiming pose 3: five sizes.
GRAPHIC_FRAME_GROUP_07:
        DW BITMAP_COWBOY_AIM_03_SIZE_1
        DW BITMAP_COWBOY_AIM_03_SIZE_2
        DW BITMAP_COWBOY_AIM_03_SIZE_3
        DW BITMAP_COWBOY_AIM_03_SIZE_4
        DW BITMAP_COWBOY_AIM_03_SIZE_5

; Cowboy aiming pose 4: five sizes.
GRAPHIC_FRAME_GROUP_08:
        DW BITMAP_COWBOY_AIM_04_SIZE_1
        DW BITMAP_COWBOY_AIM_04_SIZE_2
        DW BITMAP_COWBOY_AIM_04_SIZE_3
        DW BITMAP_COWBOY_AIM_04_SIZE_4
        DW BITMAP_COWBOY_AIM_04_SIZE_5

; Cowboy aiming pose 5: five sizes.
GRAPHIC_FRAME_GROUP_09:
        DW BITMAP_COWBOY_AIM_05_SIZE_1
        DW BITMAP_COWBOY_AIM_05_SIZE_2
        DW BITMAP_COWBOY_AIM_05_SIZE_3
        DW BITMAP_COWBOY_AIM_05_SIZE_4
        DW BITMAP_COWBOY_AIM_05_SIZE_5

; Cowboy aiming pose 6: five sizes.
GRAPHIC_FRAME_GROUP_10:
        DW BITMAP_COWBOY_AIM_06_SIZE_1
        DW BITMAP_COWBOY_AIM_06_SIZE_2
        DW BITMAP_COWBOY_AIM_06_SIZE_3
        DW BITMAP_COWBOY_AIM_06_SIZE_4
        DW BITMAP_COWBOY_AIM_06_SIZE_5

; Cowboy aiming pose 7: five sizes.
GRAPHIC_FRAME_GROUP_11:
        DW BITMAP_COWBOY_AIM_07_SIZE_1
        DW BITMAP_COWBOY_AIM_07_SIZE_2
        DW BITMAP_COWBOY_AIM_07_SIZE_3
        DW BITMAP_COWBOY_AIM_07_SIZE_4
        DW BITMAP_COWBOY_AIM_07_SIZE_5

; Cowboy leg pose 1: five sizes.
GRAPHIC_FRAME_GROUP_12:
        DW BITMAP_COWBOY_LEGS_01_SIZE_1
        DW BITMAP_COWBOY_LEGS_01_SIZE_2
        DW BITMAP_COWBOY_LEGS_01_SIZE_3
        DW BITMAP_COWBOY_LEGS_01_SIZE_4
        DW BITMAP_COWBOY_LEGS_01_SIZE_5

; Cowboy leg pose 2: five sizes.
GRAPHIC_FRAME_GROUP_13:
        DW BITMAP_COWBOY_LEGS_02_SIZE_1
        DW BITMAP_COWBOY_LEGS_02_SIZE_2
        DW BITMAP_COWBOY_LEGS_02_SIZE_3
        DW BITMAP_COWBOY_LEGS_02_SIZE_4
        DW BITMAP_COWBOY_LEGS_02_SIZE_5

; Cowboy leg pose 3: five sizes.
GRAPHIC_FRAME_GROUP_14:
        DW BITMAP_COWBOY_LEGS_03_SIZE_1
        DW BITMAP_COWBOY_LEGS_03_SIZE_2
        DW BITMAP_COWBOY_LEGS_03_SIZE_3
        DW BITMAP_COWBOY_LEGS_03_SIZE_4
        DW BITMAP_COWBOY_LEGS_03_SIZE_5

; Auxiliary leg frames at the two smallest sizes.
AUXILIARY_GRAPHIC_FRAME_POINTERS:
        DW BITMAP_COWBOY_LEGS_01_SIZE_4
        DW BITMAP_COWBOY_LEGS_02_SIZE_4
        DW BITMAP_COWBOY_LEGS_03_SIZE_4
        DW BITMAP_COWBOY_LEGS_01_SIZE_5
        DW BITMAP_COWBOY_LEGS_02_SIZE_5
        DW BITMAP_COWBOY_LEGS_03_SIZE_5

; Bitmap header: bytes per row, rows. Pixel art: # = set, . = clear.

; 24 × 21 pixels
BITMAP_COWBOY_AIM_01_SIZE_1:
        DB $03,$15 ; bitmap width, height
        DB $00,$05,$00 ; ........ | .....#.# | ........
        DB $80,$0D,$00 ; #....... | ....##.# | ........
        DB $80,$0D,$00 ; #....... | ....##.# | ........
        DB $80,$0F,$00 ; #....... | ....#### | ........
        DB $C8,$9F,$00 ; ##..#... | #..##### | ........
        DB $F8,$FF,$00 ; #####... | ######## | ........
        DB $C0,$17,$00 ; ##...... | ...#.### | ........
        DB $C0,$3F,$00 ; ##...... | ..###### | ........
        DB $C0,$7F,$00 ; ##...... | .####### | ........
        DB $C0,$1F,$00 ; ##...... | ...##### | ........
        DB $80,$1F,$00 ; #....... | ...##### | ........
        DB $00,$07,$00 ; ........ | .....### | ........
        DB $80,$0F,$00 ; #....... | ....#### | ........
        DB $F8,$3F,$00 ; #####... | ..###### | ........
        DB $FC,$7F,$00 ; ######.. | .####### | ........
        DB $CE,$FF,$01 ; ##..###. | ######## | .......#
        DB $C6,$FF,$03 ; ##...##. | ######## | ......##
        DB $C6,$1F,$17 ; ##...##. | ...##### | ...#.###
        DB $C6,$1F,$0E ; ##...##. | ...##### | ....###.
        DB $C6,$1F,$14 ; ##...##. | ...##### | ...#.#..
        DB $FA,$3F,$20 ; #####.#. | ..###### | ..#.....

; 24 × 21 pixels
BITMAP_COWBOY_AIM_02_SIZE_1:
        DB $03,$15 ; bitmap width, height
        DB $00,$05,$00 ; ........ | .....#.# | ........
        DB $80,$0D,$00 ; #....... | ....##.# | ........
        DB $80,$0D,$00 ; #....... | ....##.# | ........
        DB $80,$0F,$00 ; #....... | ....#### | ........
        DB $C8,$9F,$00 ; ##..#... | #..##### | ........
        DB $F8,$FF,$00 ; #####... | ######## | ........
        DB $C0,$17,$00 ; ##...... | ...#.### | ........
        DB $C0,$3F,$00 ; ##...... | ..###### | ........
        DB $C0,$7F,$00 ; ##...... | .####### | ........
        DB $C0,$1F,$00 ; ##...... | ...##### | ........
        DB $80,$1F,$00 ; #....... | ...##### | ........
        DB $00,$07,$00 ; ........ | .....### | ........
        DB $80,$0F,$00 ; #....... | ....#### | ........
        DB $F8,$3F,$00 ; #####... | ..###### | ........
        DB $FC,$7F,$00 ; ######.. | .####### | ........
        DB $CE,$FF,$01 ; ##..###. | ######## | .......#
        DB $C6,$FF,$07 ; ##...##. | ######## | .....###
        DB $C6,$1F,$1E ; ##...##. | ...##### | ...####.
        DB $C6,$1F,$70 ; ##...##. | ...##### | .###....
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $FA,$3F,$00 ; #####.#. | ..###### | ........

; 24 × 21 pixels
BITMAP_COWBOY_AIM_03_SIZE_1:
        DB $03,$15 ; bitmap width, height
        DB $00,$05,$00 ; ........ | .....#.# | ........
        DB $80,$0D,$00 ; #....... | ....##.# | ........
        DB $80,$0D,$00 ; #....... | ....##.# | ........
        DB $80,$0F,$00 ; #....... | ....#### | ........
        DB $C8,$9F,$00 ; ##..#... | #..##### | ........
        DB $F8,$FF,$00 ; #####... | ######## | ........
        DB $C0,$17,$00 ; ##...... | ...#.### | ........
        DB $C0,$3F,$00 ; ##...... | ..###### | ........
        DB $C0,$7F,$00 ; ##...... | .####### | ........
        DB $C0,$1F,$00 ; ##...... | ...##### | ........
        DB $80,$1F,$00 ; #....... | ...##### | ........
        DB $00,$07,$00 ; ........ | .....### | ........
        DB $80,$0F,$00 ; #....... | ....#### | ........
        DB $F8,$3F,$00 ; #####... | ..###### | ........
        DB $FC,$FF,$01 ; ######.. | ######## | .......#
        DB $CE,$FF,$0F ; ##..###. | ######## | ....####
        DB $C6,$1F,$7F ; ##...##. | ...##### | .#######
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $FA,$3F,$00 ; #####.#. | ..###### | ........

; 24 × 21 pixels
BITMAP_COWBOY_AIM_04_SIZE_1:
        DB $03,$15 ; bitmap width, height
        DB $00,$05,$00 ; ........ | .....#.# | ........
        DB $80,$0D,$00 ; #....... | ....##.# | ........
        DB $80,$0D,$00 ; #....... | ....##.# | ........
        DB $80,$0F,$00 ; #....... | ....#### | ........
        DB $C8,$9F,$00 ; ##..#... | #..##### | ........
        DB $F8,$FF,$00 ; #####... | ######## | ........
        DB $C0,$17,$00 ; ##...... | ...#.### | ........
        DB $C0,$3F,$00 ; ##...... | ..###### | ........
        DB $C0,$7F,$00 ; ##...... | .####### | ........
        DB $C0,$1F,$00 ; ##...... | ...##### | ........
        DB $80,$1F,$00 ; #....... | ...##### | ........
        DB $00,$07,$08 ; ........ | .....### | ....#...
        DB $80,$0F,$F0 ; #....... | ....#### | ####....
        DB $F8,$FF,$1F ; #####... | ######## | ...#####
        DB $FC,$FF,$0F ; ######.. | ######## | ....####
        DB $CE,$FF,$00 ; ##..###. | ######## | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $FA,$3F,$00 ; #####.#. | ..###### | ........

; 24 × 21 pixels
BITMAP_COWBOY_AIM_05_SIZE_1:
        DB $03,$15 ; bitmap width, height
        DB $00,$05,$00 ; ........ | .....#.# | ........
        DB $80,$0D,$00 ; #....... | ....##.# | ........
        DB $80,$0D,$00 ; #....... | ....##.# | ........
        DB $80,$0F,$00 ; #....... | ....#### | ........
        DB $C8,$9F,$00 ; ##..#... | #..##### | ........
        DB $F8,$FF,$00 ; #####... | ######## | ........
        DB $C0,$17,$00 ; ##...... | ...#.### | ........
        DB $C0,$3F,$00 ; ##...... | ..###### | ........
        DB $C0,$7F,$00 ; ##...... | .####### | ........
        DB $C0,$1F,$00 ; ##...... | ...##### | ........
        DB $80,$1F,$C0 ; #....... | ...##### | ##......
        DB $00,$07,$38 ; ........ | .....### | ..###...
        DB $80,$0F,$0C ; #....... | ....#### | ....##..
        DB $F8,$FF,$0F ; #####... | ######## | ....####
        DB $FC,$FF,$03 ; ######.. | ######## | ......##
        DB $CE,$FF,$00 ; ##..###. | ######## | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $FA,$3F,$00 ; #####.#. | ..###### | ........

; 24 × 21 pixels
BITMAP_COWBOY_AIM_06_SIZE_1:
        DB $03,$15 ; bitmap width, height
        DB $00,$05,$00 ; ........ | .....#.# | ........
        DB $80,$0D,$00 ; #....... | ....##.# | ........
        DB $80,$0D,$00 ; #....... | ....##.# | ........
        DB $80,$0F,$00 ; #....... | ....#### | ........
        DB $C8,$9F,$00 ; ##..#... | #..##### | ........
        DB $F8,$FF,$00 ; #####... | ######## | ........
        DB $C0,$17,$00 ; ##...... | ...#.### | ........
        DB $C0,$3F,$00 ; ##...... | ..###### | ........
        DB $C0,$7F,$00 ; ##...... | .####### | ........
        DB $C0,$1F,$C0 ; ##...... | ...##### | ##......
        DB $80,$1F,$70 ; #....... | ...##### | .###....
        DB $00,$07,$3C ; ........ | .....### | ..####..
        DB $80,$0F,$0F ; #....... | ....#### | ....####
        DB $F8,$FF,$03 ; #####... | ######## | ......##
        DB $FC,$FF,$01 ; ######.. | ######## | .......#
        DB $CE,$FF,$00 ; ##..###. | ######## | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $FA,$3F,$00 ; #####.#. | ..###### | ........

; 24 × 21 pixels
BITMAP_COWBOY_AIM_07_SIZE_1:
        DB $03,$15 ; bitmap width, height
        DB $00,$05,$00 ; ........ | .....#.# | ........
        DB $80,$0D,$00 ; #....... | ....##.# | ........
        DB $80,$0D,$00 ; #....... | ....##.# | ........
        DB $80,$0F,$00 ; #....... | ....#### | ........
        DB $C8,$9F,$00 ; ##..#... | #..##### | ........
        DB $F8,$FF,$00 ; #####... | ######## | ........
        DB $C0,$17,$80 ; ##...... | ...#.### | #.......
        DB $C0,$3F,$50 ; ##...... | ..###### | .#.#....
        DB $C0,$7F,$60 ; ##...... | .####### | .##.....
        DB $C0,$1F,$30 ; ##...... | ...##### | ..##....
        DB $80,$1F,$38 ; #....... | ...##### | ..###...
        DB $00,$07,$1C ; ........ | .....### | ...###..
        DB $80,$0F,$0E ; #....... | ....#### | ....###.
        DB $F8,$FF,$07 ; #####... | ######## | .....###
        DB $FC,$FF,$03 ; ######.. | ######## | ......##
        DB $CE,$FF,$01 ; ##..###. | ######## | .......#
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $C6,$1F,$00 ; ##...##. | ...##### | ........
        DB $FA,$3F,$00 ; #####.#. | ..###### | ........

; 16 × 12 pixels
BITMAP_COWBOY_LEGS_01_SIZE_1:
        DB $02,$0C ; bitmap width, height
        DB $F0,$3F ; ####.... | ..######
        DB $F0,$3F ; ####.... | ..######
        DB $E0,$3D ; ###..... | ..####.#
        DB $C0,$79 ; ##...... | .####..#
        DB $C0,$71 ; ##...... | .###...#
        DB $C0,$E1 ; ##...... | ###....#
        DB $C0,$E1 ; ##...... | ###....#
        DB $E0,$60 ; ###..... | .##.....
        DB $70,$70 ; .###.... | .###....
        DB $34,$34 ; ..##.#.. | ..##.#..
        DB $38,$38 ; ..###... | ..###...
        DB $F0,$F0 ; ####.... | ####....

; 16 × 12 pixels
BITMAP_COWBOY_LEGS_02_SIZE_1:
        DB $02,$0C ; bitmap width, height
        DB $F0,$3F ; ####.... | ..######
        DB $E0,$3F ; ###..... | ..######
        DB $C0,$1F ; ##...... | ...#####
        DB $C0,$1F ; ##...... | ...#####
        DB $C0,$1F ; ##...... | ...#####
        DB $00,$1F ; ........ | ...#####
        DB $00,$1E ; ........ | ...####.
        DB $00,$1C ; ........ | ...###..
        DB $00,$0C ; ........ | ....##..
        DB $00,$0D ; ........ | ....##.#
        DB $00,$0E ; ........ | ....###.
        DB $00,$3C ; ........ | ..####..

; 16 × 12 pixels
BITMAP_COWBOY_LEGS_03_SIZE_1:
        DB $02,$0C ; bitmap width, height
        DB $F0,$3F ; ####.... | ..######
        DB $F0,$3F ; ####.... | ..######
        DB $E0,$1F ; ###..... | ...#####
        DB $C0,$0F ; ##...... | ....####
        DB $80,$1F ; #....... | ...#####
        DB $00,$3E ; ........ | ..#####.
        DB $C0,$7D ; ##...... | .#####.#
        DB $E0,$78 ; ###..... | .####...
        DB $70,$30 ; .###.... | ..##....
        DB $34,$34 ; ..##.#.. | ..##.#..
        DB $38,$38 ; ..###... | ..###...
        DB $F0,$F0 ; ####.... | ####....

; 24 × 19 pixels
BITMAP_COWBOY_AIM_01_SIZE_2:
        DB $03,$13 ; bitmap width, height
        DB $40,$01,$00 ; .#...... | .......# | ........
        DB $60,$03,$00 ; .##..... | ......## | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $F4,$17,$00 ; ####.#.. | ...#.### | ........
        DB $FC,$1F,$00 ; ######.. | ...##### | ........
        DB $E0,$02,$00 ; ###..... | ......#. | ........
        DB $E0,$0F,$00 ; ###..... | ....#### | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $C0,$01,$00 ; ##...... | .......# | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $FC,$0F,$00 ; ######.. | ....#### | ........
        DB $FE,$3F,$00 ; #######. | ..###### | ........
        DB $F3,$7F,$00 ; ####..## | .####### | ........
        DB $F3,$E3,$02 ; ####..## | ###...## | ......#.
        DB $F3,$C3,$01 ; ####..## | ##....## | .......#
        DB $F1,$83,$02 ; ####...# | #.....## | ......#.
        DB $FE,$03,$04 ; #######. | ......## | .....#..
        DB $FC,$07,$00 ; ######.. | .....### | ........

; 24 × 19 pixels
BITMAP_COWBOY_AIM_02_SIZE_2:
        DB $03,$13 ; bitmap width, height
        DB $40,$01,$00 ; .#...... | .......# | ........
        DB $60,$03,$00 ; .##..... | ......## | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $F4,$17,$00 ; ####.#.. | ...#.### | ........
        DB $FC,$1F,$00 ; ######.. | ...##### | ........
        DB $E0,$02,$00 ; ###..... | ......#. | ........
        DB $E0,$0F,$00 ; ###..... | ....#### | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $C0,$01,$00 ; ##...... | .......# | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $FC,$0F,$00 ; ######.. | ....#### | ........
        DB $FE,$1F,$00 ; #######. | ...##### | ........
        DB $F3,$7F,$00 ; ####..## | .####### | ........
        DB $F3,$E3,$01 ; ####..## | ###...## | .......#
        DB $F3,$03,$07 ; ####..## | ......## | .....###
        DB $F1,$03,$00 ; ####...# | ......## | ........
        DB $FE,$03,$00 ; #######. | ......## | ........
        DB $FC,$07,$00 ; ######.. | .....### | ........

; 24 × 19 pixels
BITMAP_COWBOY_AIM_03_SIZE_2:
        DB $03,$13 ; bitmap width, height
        DB $40,$01,$00 ; .#...... | .......# | ........
        DB $60,$03,$00 ; .##..... | ......## | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $F4,$17,$00 ; ####.#.. | ...#.### | ........
        DB $FC,$1F,$00 ; ######.. | ...##### | ........
        DB $E0,$02,$00 ; ###..... | ......#. | ........
        DB $E0,$0F,$00 ; ###..... | ....#### | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $C0,$01,$00 ; ##...... | .......# | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $FC,$1F,$00 ; ######.. | ...##### | ........
        DB $FE,$FF,$00 ; #######. | ######## | ........
        DB $F3,$FF,$07 ; ####..## | ######## | .....###
        DB $F3,$03,$00 ; ####..## | ......## | ........
        DB $F3,$03,$00 ; ####..## | ......## | ........
        DB $F1,$03,$00 ; ####...# | ......## | ........
        DB $FE,$03,$00 ; #######. | ......## | ........
        DB $FC,$07,$00 ; ######.. | .....### | ........

; 24 × 19 pixels
BITMAP_COWBOY_AIM_04_SIZE_2:
        DB $03,$13 ; bitmap width, height
        DB $40,$01,$00 ; .#...... | .......# | ........
        DB $60,$03,$00 ; .##..... | ......## | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $F4,$17,$00 ; ####.#.. | ...#.### | ........
        DB $FC,$1F,$00 ; ######.. | ...##### | ........
        DB $E0,$02,$00 ; ###..... | ......#. | ........
        DB $E0,$0F,$00 ; ###..... | ....#### | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $C0,$01,$01 ; ##...... | .......# | .......#
        DB $E0,$03,$1E ; ###..... | ......## | ...####.
        DB $FC,$FF,$03 ; ######.. | ######## | ......##
        DB $FE,$FF,$03 ; #######. | ######## | ......##
        DB $F3,$0F,$00 ; ####..## | ....#### | ........
        DB $F3,$03,$00 ; ####..## | ......## | ........
        DB $F3,$03,$00 ; ####..## | ......## | ........
        DB $F1,$03,$00 ; ####...# | ......## | ........
        DB $FE,$03,$00 ; #######. | ......## | ........
        DB $FC,$07,$00 ; ######.. | .....### | ........

; 24 × 19 pixels
BITMAP_COWBOY_AIM_05_SIZE_2:
        DB $03,$13 ; bitmap width, height
        DB $40,$01,$00 ; .#...... | .......# | ........
        DB $60,$03,$00 ; .##..... | ......## | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $F4,$17,$00 ; ####.#.. | ...#.### | ........
        DB $FC,$1F,$00 ; ######.. | ...##### | ........
        DB $E0,$02,$00 ; ###..... | ......#. | ........
        DB $E0,$0F,$00 ; ###..... | ....#### | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $E0,$03,$0C ; ###..... | ......## | ....##..
        DB $C0,$81,$03 ; ##...... | #......# | ......##
        DB $E0,$C3,$00 ; ###..... | ##....## | ........
        DB $FC,$FF,$00 ; ######.. | ######## | ........
        DB $FE,$3F,$00 ; #######. | ..###### | ........
        DB $F3,$0F,$00 ; ####..## | ....#### | ........
        DB $F3,$03,$00 ; ####..## | ......## | ........
        DB $F3,$03,$00 ; ####..## | ......## | ........
        DB $F1,$03,$00 ; ####...# | ......## | ........
        DB $FE,$03,$00 ; #######. | ......## | ........
        DB $FC,$07,$00 ; ######.. | .....### | ........

; 24 × 19 pixels
BITMAP_COWBOY_AIM_06_SIZE_2:
        DB $03,$13 ; bitmap width, height
        DB $40,$01,$00 ; .#...... | .......# | ........
        DB $60,$03,$00 ; .##..... | ......## | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $F4,$17,$00 ; ####.#.. | ...#.### | ........
        DB $FC,$1F,$00 ; ######.. | ...##### | ........
        DB $E0,$02,$00 ; ###..... | ......#. | ........
        DB $E0,$0F,$00 ; ###..... | ....#### | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $E0,$03,$06 ; ###..... | ......## | .....##.
        DB $C0,$C1,$03 ; ##...... | ##.....# | ......##
        DB $E0,$F3,$00 ; ###..... | ####..## | ........
        DB $FC,$3F,$00 ; ######.. | ..###### | ........
        DB $FE,$1F,$00 ; #######. | ...##### | ........
        DB $F3,$0F,$00 ; ####..## | ....#### | ........
        DB $F3,$03,$00 ; ####..## | ......## | ........
        DB $F3,$03,$00 ; ####..## | ......## | ........
        DB $F1,$03,$00 ; ####...# | ......## | ........
        DB $FE,$03,$00 ; #######. | ......## | ........
        DB $FC,$07,$00 ; ######.. | .....### | ........

; 24 × 19 pixels
BITMAP_COWBOY_AIM_07_SIZE_2:
        DB $03,$13 ; bitmap width, height
        DB $40,$01,$00 ; .#...... | .......# | ........
        DB $60,$03,$00 ; .##..... | ......## | ........
        DB $E0,$03,$00 ; ###..... | ......## | ........
        DB $F4,$17,$00 ; ####.#.. | ...#.### | ........
        DB $FC,$1F,$00 ; ######.. | ...##### | ........
        DB $E0,$02,$04 ; ###..... | ......#. | .....#..
        DB $E0,$8F,$06 ; ###..... | #...#### | .....##.
        DB $E0,$03,$03 ; ###..... | ......## | ......##
        DB $E0,$83,$03 ; ###..... | #.....## | ......##
        DB $C0,$C1,$01 ; ##...... | ##.....# | .......#
        DB $E0,$E3,$00 ; ###..... | ###...## | ........
        DB $FC,$7F,$00 ; ######.. | .####### | ........
        DB $FE,$3F,$00 ; #######. | ..###### | ........
        DB $F3,$1F,$00 ; ####..## | ...##### | ........
        DB $F3,$03,$00 ; ####..## | ......## | ........
        DB $F3,$03,$00 ; ####..## | ......## | ........
        DB $F1,$03,$00 ; ####...# | ......## | ........
        DB $FE,$03,$00 ; #######. | ......## | ........
        DB $FC,$07,$00 ; ######.. | .....### | ........

; 16 × 10 pixels
BITMAP_COWBOY_LEGS_01_SIZE_2:
        DB $02,$0A ; bitmap width, height
        DB $F8,$07 ; #####... | .....###
        DB $70,$0F ; .###.... | ....####
        DB $70,$0E ; .###.... | ....###.
        DB $70,$1C ; .###.... | ...###..
        DB $30,$1C ; ..##.... | ...###..
        DB $38,$0C ; ..###... | ....##..
        DB $1C,$0E ; ...###.. | ....###.
        DB $0C,$06 ; ....##.. | .....##.
        DB $0E,$07 ; ....###. | .....###
        DB $3C,$1E ; ..####.. | ...####.

; 16 × 10 pixels
BITMAP_COWBOY_LEGS_02_SIZE_2:
        DB $02,$0A ; bitmap width, height
        DB $FC,$03 ; ######.. | ......##
        DB $F8,$03 ; #####... | ......##
        DB $F0,$03 ; ####.... | ......##
        DB $F0,$03 ; ####.... | ......##
        DB $C0,$03 ; ##...... | ......##
        DB $C0,$03 ; ##...... | ......##
        DB $80,$03 ; #....... | ......##
        DB $80,$01 ; #....... | .......#
        DB $C0,$01 ; ##...... | .......#
        DB $80,$07 ; #....... | .....###

; 16 × 10 pixels
BITMAP_COWBOY_LEGS_03_SIZE_2:
        DB $02,$0A ; bitmap width, height
        DB $FC,$03 ; ######.. | ......##
        DB $F8,$01 ; #####... | .......#
        DB $F0,$00 ; ####.... | ........
        DB $E0,$01 ; ###..... | .......#
        DB $C8,$03 ; ##..#... | ......##
        DB $9C,$07 ; #..###.. | .....###
        DB $0E,$07 ; ....###. | .....###
        DB $06,$03 ; .....##. | ......##
        DB $87,$03 ; #....### | ......##
        DB $1E,$0F ; ...####. | ....####

; 16 × 17 pixels
BITMAP_COWBOY_AIM_01_SIZE_3:
        DB $02,$11 ; bitmap width, height
        DB $50,$00 ; .#.#.... | ........
        DB $D8,$00 ; ##.##... | ........
        DB $F8,$00 ; #####... | ........
        DB $FE,$03 ; #######. | ......##
        DB $B8,$00 ; #.###... | ........
        DB $F8,$01 ; #####... | .......#
        DB $F8,$00 ; #####... | ........
        DB $60,$00 ; .##..... | ........
        DB $F0,$00 ; ####.... | ........
        DB $FC,$03 ; ######.. | ......##
        DB $FE,$07 ; #######. | .....###
        DB $FF,$06 ; ######## | .....##.
        DB $F9,$0C ; #####..# | ....##..
        DB $F9,$18 ; #####..# | ...##...
        DB $F9,$20 ; #####..# | ..#.....
        DB $FE,$01 ; #######. | .......#
        DB $FE,$01 ; #######. | .......#

; 16 × 17 pixels
BITMAP_COWBOY_AIM_02_SIZE_3:
        DB $02,$11 ; bitmap width, height
        DB $50,$00 ; .#.#.... | ........
        DB $D8,$00 ; ##.##... | ........
        DB $F8,$00 ; #####... | ........
        DB $FE,$03 ; #######. | ......##
        DB $B8,$00 ; #.###... | ........
        DB $F8,$01 ; #####... | .......#
        DB $F8,$00 ; #####... | ........
        DB $60,$00 ; .##..... | ........
        DB $F0,$00 ; ####.... | ........
        DB $FC,$03 ; ######.. | ......##
        DB $FE,$0F ; #######. | ....####
        DB $FF,$3C ; ######## | ..####..
        DB $F9,$60 ; #####..# | .##.....
        DB $F9,$00 ; #####..# | ........
        DB $F9,$00 ; #####..# | ........
        DB $FE,$01 ; #######. | .......#
        DB $FE,$01 ; #######. | .......#

; 16 × 17 pixels
BITMAP_COWBOY_AIM_03_SIZE_3:
        DB $02,$11 ; bitmap width, height
        DB $50 ; .#.#....

        ORG $0800
; ROM device romg.cpu -- bitmap scanline continues across this boundary.
        DB $00 ; ........
        DB $D8,$00 ; ##.##... | ........
        DB $F8,$00 ; #####... | ........
        DB $FE,$03 ; #######. | ......##
        DB $B8,$00 ; #.###... | ........
        DB $F8,$01 ; #####... | .......#
        DB $F8,$00 ; #####... | ........
        DB $60,$00 ; .##..... | ........
        DB $F0,$00 ; ####.... | ........
        DB $FC,$07 ; ######.. | .....###
        DB $FE,$7F ; #######. | .#######
        DB $FF,$00 ; ######## | ........
        DB $F9,$00 ; #####..# | ........
        DB $F9,$00 ; #####..# | ........
        DB $F9,$00 ; #####..# | ........
        DB $FE,$01 ; #######. | .......#
        DB $FE,$01 ; #######. | .......#

; 16 × 17 pixels
BITMAP_COWBOY_AIM_04_SIZE_3:
        DB $02,$11 ; bitmap width, height
        DB $50,$00 ; .#.#.... | ........
        DB $D8,$00 ; ##.##... | ........
        DB $F8,$00 ; #####... | ........
        DB $FE,$03 ; #######. | ......##
        DB $B8,$00 ; #.###... | ........
        DB $F8,$01 ; #####... | .......#
        DB $F8,$00 ; #####... | ........
        DB $60,$00 ; .##..... | ........
        DB $F0,$E0 ; ####.... | ###.....
        DB $FC,$3F ; ######.. | ..######
        DB $FE,$03 ; #######. | ......##
        DB $FF,$00 ; ######## | ........
        DB $F9,$00 ; #####..# | ........
        DB $F9,$00 ; #####..# | ........
        DB $F9,$00 ; #####..# | ........
        DB $FE,$01 ; #######. | .......#
        DB $FE,$01 ; #######. | .......#

; 16 × 17 pixels
BITMAP_COWBOY_AIM_05_SIZE_3:
        DB $02,$11 ; bitmap width, height
        DB $50,$00 ; .#.#.... | ........
        DB $D8,$00 ; ##.##... | ........
        DB $F8,$00 ; #####... | ........
        DB $FE,$03 ; #######. | ......##
        DB $B8,$00 ; #.###... | ........
        DB $F8,$01 ; #####... | .......#
        DB $F8,$00 ; #####... | ........
        DB $60,$00 ; .##..... | ........
        DB $F0,$70 ; ####.... | .###....
        DB $FC,$1F ; ######.. | ...#####
        DB $FE,$07 ; #######. | .....###
        DB $FF,$00 ; ######## | ........
        DB $F9,$00 ; #####..# | ........
        DB $F9,$00 ; #####..# | ........
        DB $F9,$00 ; #####..# | ........
        DB $FE,$01 ; #######. | .......#
        DB $FE,$01 ; #######. | .......#

; 16 × 17 pixels
BITMAP_COWBOY_AIM_06_SIZE_3:
        DB $02,$11 ; bitmap width, height
        DB $50,$00 ; .#.#.... | ........
        DB $D8,$00 ; ##.##... | ........
        DB $F8,$00 ; #####... | ........
        DB $FE,$03 ; #######. | ......##
        DB $B8,$00 ; #.###... | ........
        DB $F8,$01 ; #####... | .......#
        DB $F8,$00 ; #####... | ........
        DB $60,$E0 ; .##..... | ###.....
        DB $F0,$1C ; ####.... | ...###..
        DB $FC,$07 ; ######.. | .....###
        DB $FE,$03 ; #######. | ......##
        DB $FF,$00 ; ######## | ........
        DB $F9,$00 ; #####..# | ........
        DB $F9,$00 ; #####..# | ........
        DB $F9,$00 ; #####..# | ........
        DB $FE,$01 ; #######. | .......#
        DB $FE,$01 ; #######. | .......#

; 16 × 17 pixels
BITMAP_COWBOY_AIM_07_SIZE_3:
        DB $02,$11 ; bitmap width, height
        DB $50,$00 ; .#.#.... | ........
        DB $D8,$00 ; ##.##... | ........
        DB $F8,$00 ; #####... | ........
        DB $FE,$03 ; #######. | ......##
        DB $B8,$40 ; #.###... | .#......
        DB $F8,$61 ; #####... | .##....#
        DB $F8,$30 ; #####... | ..##....
        DB $60,$18 ; .##..... | ...##...
        DB $F0,$0C ; ####.... | ....##..
        DB $FC,$07 ; ######.. | .....###
        DB $FE,$03 ; #######. | ......##
        DB $FF,$00 ; ######## | ........
        DB $F9,$00 ; #####..# | ........
        DB $F9,$00 ; #####..# | ........
        DB $F9,$00 ; #####..# | ........
        DB $FE,$01 ; #######. | .......#
        DB $FE,$01 ; #######. | .......#

; 16 × 9 pixels
BITMAP_COWBOY_LEGS_01_SIZE_3:
        DB $02,$09 ; bitmap width, height
        DB $FC,$01 ; ######.. | .......#
        DB $F8,$03 ; #####... | ......##
        DB $98,$03 ; #..##... | ......##
        DB $18,$07 ; ...##... | .....###
        DB $1C,$07 ; ...###.. | .....###
        DB $8E,$03 ; #...###. | ......##
        DB $86,$01 ; #....##. | .......#
        DB $C7,$01 ; ##...### | .......#
        DB $9E,$07 ; #..####. | .....###

; 16 × 9 pixels
BITMAP_COWBOY_LEGS_02_SIZE_3:
        DB $02,$09 ; bitmap width, height
        DB $FC,$01 ; ######.. | .......#
        DB $F8,$01 ; #####... | .......#
        DB $F8,$01 ; #####... | .......#
        DB $F0,$01 ; ####.... | .......#
        DB $E0,$01 ; ###..... | .......#
        DB $E0,$00 ; ###..... | ........
        DB $C0,$00 ; ##...... | ........
        DB $E0,$00 ; ###..... | ........
        DB $C0,$03 ; ##...... | ......##

; 16 × 9 pixels
BITMAP_COWBOY_LEGS_03_SIZE_3:
        DB $02,$09 ; bitmap width, height
        DB $FC,$00 ; ######.. | ........
        DB $F8,$01 ; #####... | .......#
        DB $F0,$03 ; ####.... | ......##
        DB $C8,$07 ; ##..#... | .....###
        DB $9C,$07 ; #..###.. | .....###
        DB $0E,$03 ; ....###. | ......##
        DB $06,$03 ; .....##. | ......##
        DB $87,$03 ; #....### | ......##
        DB $3E,$0F ; ..#####. | ....####

; 16 × 15 pixels
BITMAP_COWBOY_AIM_01_SIZE_4:
        DB $02,$0F ; bitmap width, height
        DB $28,$00 ; ..#.#... | ........
        DB $68,$00 ; .##.#... | ........
        DB $78,$00 ; .####... | ........
        DB $FE,$01 ; #######. | .......#
        DB $58,$00 ; .#.##... | ........
        DB $F8,$00 ; #####... | ........
        DB $78,$00 ; .####... | ........
        DB $30,$00 ; ..##.... | ........
        DB $FC,$00 ; ######.. | ........
        DB $FE,$01 ; #######. | .......#
        DB $7F,$03 ; .####### | ......##
        DB $79,$04 ; .####..# | .....#..
        DB $79,$08 ; .####..# | ....#...
        DB $79,$10 ; .####..# | ...#....
        DB $7E,$00 ; .######. | ........

; 16 × 15 pixels
BITMAP_COWBOY_AIM_02_SIZE_4:
        DB $02,$0F ; bitmap width, height
        DB $28,$00 ; ..#.#... | ........
        DB $68,$00 ; .##.#... | ........
        DB $78,$00 ; .####... | ........
        DB $FE,$01 ; #######. | .......#
        DB $58,$00 ; .#.##... | ........
        DB $F8,$00 ; #####... | ........
        DB $78,$00 ; .####... | ........
        DB $30,$00 ; ..##.... | ........
        DB $FC,$00 ; ######.. | ........
        DB $FE,$03 ; #######. | ......##
        DB $7F,$0F ; .####### | ....####
        DB $79,$38 ; .####..# | ..###...
        DB $79,$00 ; .####..# | ........
        DB $79,$00 ; .####..# | ........
        DB $7E,$00 ; .######. | ........

; 16 × 15 pixels
BITMAP_COWBOY_AIM_03_SIZE_4:
        DB $02,$0F ; bitmap width, height
        DB $28,$00 ; ..#.#... | ........
        DB $68,$00 ; .##.#... | ........
        DB $78,$00 ; .####... | ........
        DB $FE,$01 ; #######. | .......#
        DB $58,$00 ; .#.##... | ........
        DB $F8,$00 ; #####... | ........
        DB $78,$00 ; .####... | ........
        DB $30,$00 ; ..##.... | ........
        DB $FC,$07 ; ######.. | .....###
        DB $FE,$3F ; #######. | ..######
        DB $7F,$00 ; .####### | ........
        DB $79,$00 ; .####..# | ........
        DB $79,$00 ; .####..# | ........
        DB $79,$00 ; .####..# | ........
        DB $7E,$00 ; .######. | ........

; 16 × 15 pixels
BITMAP_COWBOY_AIM_04_SIZE_4:
        DB $02,$0F ; bitmap width, height
        DB $28,$00 ; ..#.#... | ........
        DB $68,$00 ; .##.#... | ........
        DB $78,$00 ; .####... | ........
        DB $FE,$01 ; #######. | .......#
        DB $58,$00 ; .#.##... | ........
        DB $F8,$00 ; #####... | ........
        DB $78,$00 ; .####... | ........
        DB $30,$78 ; ..##.... | .####...
        DB $FC,$0F ; ######.. | ....####
        DB $FE,$00 ; #######. | ........
        DB $7F,$00 ; .####### | ........
        DB $79,$00 ; .####..# | ........
        DB $79,$00 ; .####..# | ........
        DB $79,$00 ; .####..# | ........
        DB $7E,$00 ; .######. | ........

; 16 × 15 pixels
BITMAP_COWBOY_AIM_05_SIZE_4:
        DB $02,$0F ; bitmap width, height
        DB $28,$00 ; ..#.#... | ........
        DB $68,$00 ; .##.#... | ........
        DB $78,$00 ; .####... | ........
        DB $FE,$01 ; #######. | .......#
        DB $58,$00 ; .#.##... | ........
        DB $F8,$00 ; #####... | ........
        DB $78,$18 ; .####... | ...##...
        DB $30,$0E ; ..##.... | ....###.
        DB $FC,$07 ; ######.. | .....###
        DB $FE,$01 ; #######. | .......#
        DB $7F,$00 ; .####### | ........
        DB $79,$00 ; .####..# | ........
        DB $79,$00 ; .####..# | ........
        DB $79,$00 ; .####..# | ........
        DB $7E,$00 ; .######. | ........

; 16 × 15 pixels
BITMAP_COWBOY_AIM_06_SIZE_4:
        DB $02,$0F ; bitmap width, height
        DB $28,$00 ; ..#.#... | ........
        DB $68,$00 ; .##.#... | ........
        DB $78,$00 ; .####... | ........
        DB $FE,$01 ; #######. | .......#
        DB $58,$00 ; .#.##... | ........
        DB $F8,$00 ; #####... | ........
        DB $78,$18 ; .####... | ...##...
        DB $30,$0E ; ..##.... | ....###.
        DB $FC,$07 ; ######.. | .....###
        DB $FE,$01 ; #######. | .......#
        DB $7F,$00 ; .####### | ........
        DB $79,$00 ; .####..# | ........
        DB $79,$00 ; .####..# | ........
        DB $79,$00 ; .####..# | ........
        DB $7E,$00 ; .######. | ........

; 16 × 15 pixels
BITMAP_COWBOY_AIM_07_SIZE_4:
        DB $02,$0F ; bitmap width, height
        DB $28,$00 ; ..#.#... | ........
        DB $68,$00 ; .##.#... | ........
        DB $78,$00 ; .####... | ........
        DB $FE,$11 ; #######. | ...#...#
        DB $58,$08 ; .#.##... | ....#...
        DB $F8,$04 ; #####... | .....#..
        DB $78,$02 ; .####... | ......#.
        DB $30,$03 ; ..##.... | ......##
        DB $FC,$01 ; ######.. | .......#
        DB $FE,$01 ; #######. | .......#
        DB $7F,$00 ; .####### | ........
        DB $79,$00 ; .####..# | ........
        DB $79,$00 ; .####..# | ........
        DB $79,$00 ; .####..# | ........
        DB $7E,$00 ; .######. | ........

; 16 × 7 pixels
BITMAP_COWBOY_LEGS_01_SIZE_4:
        DB $02,$07 ; bitmap width, height
        DB $7E,$00 ; .######. | ........
        DB $EC,$00 ; ###.##.. | ........
        DB $CC,$01 ; ##..##.. | .......#
        DB $8C,$01 ; #...##.. | .......#
        DB $C6,$00 ; ##...##. | ........
        DB $63,$00 ; .##...## | ........
        DB $CE,$01 ; ##..###. | .......#

; 16 × 7 pixels
BITMAP_COWBOY_LEGS_02_SIZE_4:
        DB $02,$07 ; bitmap width, height
        DB $7C,$00 ; .#####.. | ........
        DB $78,$00 ; .####... | ........
        DB $78,$00 ; .####... | ........
        DB $70,$00 ; .###.... | ........
        DB $30,$00 ; ..##.... | ........
        DB $20,$00 ; ..#..... | ........
        DB $E0,$00 ; ###..... | ........

; 16 × 7 pixels
BITMAP_COWBOY_LEGS_03_SIZE_4:
        DB $02,$07 ; bitmap width, height
        DB $7E,$00 ; .######. | ........
        DB $F8,$00 ; #####... | ........
        DB $E0,$01 ; ###..... | .......#
        DB $CC,$01 ; ##..##.. | .......#
        DB $86,$00 ; #....##. | ........
        DB $C3,$00 ; ##....## | ........
        DB $8E,$03 ; #...###. | ......##

; 16 × 14 pixels
BITMAP_COWBOY_AIM_01_SIZE_5:
        DB $02,$0E ; bitmap width, height
        DB $14,$00 ; ...#.#.. | ........
        DB $34,$00 ; ..##.#.. | ........
        DB $3C,$00 ; ..####.. | ........
        DB $FF,$00 ; ######## | ........
        DB $2C,$00 ; ..#.##.. | ........
        DB $7C,$00 ; .#####.. | ........
        DB $3C,$00 ; ..####.. | ........
        DB $18,$00 ; ...##... | ........
        DB $7C,$00 ; .#####.. | ........
        DB $FE,$00 ; #######. | ........
        DB $3F,$01 ; ..###### | .......#
        DB $3D,$02 ; ..####.# | ......#.
        DB $3D,$04 ; ..####.# | .....#..
        DB $3D,$00 ; ..####.# | ........

; 16 × 14 pixels
BITMAP_COWBOY_AIM_02_SIZE_5:
        DB $02,$0E ; bitmap width, height
        DB $14,$00 ; ...#.#.. | ........
        DB $34,$00 ; ..##.#.. | ........
        DB $3C,$00 ; ..####.. | ........
        DB $FF,$00 ; ######## | ........
        DB $2C,$00 ; ..#.##.. | ........
        DB $7C,$00 ; .#####.. | ........
        DB $3C,$00 ; ..####.. | ........
        DB $18,$00 ; ...##... | ........
        DB $FC,$00 ; ######.. | ........
        DB $FE,$03 ; #######. | ......##
        DB $3F,$0E ; ..###### | ....###.
        DB $3D,$00 ; ..####.# | ........
        DB $3D,$00 ; ..####.# | ........
        DB $3D,$00 ; ..####.# | ........

; 16 × 14 pixels
BITMAP_COWBOY_AIM_03_SIZE_5:
        DB $02,$0E ; bitmap width, height
        DB $14,$00 ; ...#.#.. | ........
        DB $34,$00 ; ..##.#.. | ........
        DB $3C,$00 ; ..####.. | ........
        DB $FF,$00 ; ######## | ........
        DB $2C,$00 ; ..#.##.. | ........
        DB $7C,$00 ; .#####.. | ........
        DB $3C,$00 ; ..####.. | ........
        DB $18,$00 ; ...##... | ........
        DB $FC,$01 ; ######.. | .......#
        DB $FE,$0F ; #######. | ....####
        DB $3F,$00 ; ..###### | ........
        DB $3D,$00 ; ..####.# | ........
        DB $3D,$00 ; ..####.# | ........
        DB $3D,$00 ; ..####.# | ........

; 16 × 14 pixels
BITMAP_COWBOY_AIM_04_SIZE_5:
        DB $02,$0E ; bitmap width, height
        DB $14,$00 ; ...#.#.. | ........
        DB $34,$00 ; ..##.#.. | ........
        DB $3C,$00 ; ..####.. | ........
        DB $FF,$00 ; ######## | ........
        DB $2C,$00 ; ..#.##.. | ........
        DB $7C,$00 ; .#####.. | ........
        DB $3C,$00 ; ..####.. | ........
        DB $18,$0E ; ...##... | ....###.
        DB $FC,$03 ; ######.. | ......##
        DB $7E,$00 ; .######. | ........
        DB $3F,$00 ; ..###### | ........
        DB $3D,$00 ; ..####.# | ........
        DB $3D,$00 ; ..####.# | ........
        DB $3D,$00 ; ..####.# | ........

; 16 × 14 pixels
BITMAP_COWBOY_AIM_05_SIZE_5:
        DB $02,$0E ; bitmap width, height
        DB $14,$00 ; ...#.#.. | ........
        DB $34,$00 ; ..##.#.. | ........
        DB $3C,$00 ; ..####.. | ........
        DB $FF,$00 ; ######## | ........
        DB $2C,$00 ; ..#.##.. | ........
        DB $7C,$00 ; .#####.. | ........
        DB $3C,$00 ; ..####.. | ........
        DB $18,$0E ; ...##... | ....###.
        DB $FC,$03 ; ######.. | ......##
        DB $FE,$00 ; #######. | ........
        DB $3F,$00 ; ..###### | ........
        DB $3D,$00 ; ..####.# | ........
        DB $3D,$00 ; ..####.# | ........
        DB $3D,$00 ; ..####.# | ........

; 16 × 14 pixels
BITMAP_COWBOY_AIM_06_SIZE_5:
        DB $02,$0E ; bitmap width, height
        DB $14,$00 ; ...#.#.. | ........
        DB $34,$00 ; ..##.#.. | ........
        DB $3C,$00 ; ..####.. | ........
        DB $FF,$00 ; ######## | ........
        DB $2C,$00 ; ..#.##.. | ........
        DB $7C,$00 ; .#####.. | ........
        DB $3C,$08 ; ..####.. | ....#...
        DB $18,$06 ; ...##... | .....##.
        DB $FC,$03 ; ######.. | ......##
        DB $FE,$00 ; #######. | ........
        DB $3F,$00 ; ..###### | ........
        DB $3D,$00 ; ..####.# | ........
        DB $3D,$00 ; ..####.# | ........
        DB $3D,$00 ; ..####.# | ........

; 16 × 14 pixels
BITMAP_COWBOY_AIM_07_SIZE_5:
        DB $02,$0E ; bitmap width, height
        DB $14,$00 ; ...#.#.. | ........
        DB $34,$00 ; ..##.#.. | ........
        DB $3C,$00 ; ..####.. | ........
        DB $FF,$04 ; ######## | .....#..
        DB $2C,$02 ; ..#.##.. | ......#.
        DB $7C,$02 ; .#####.. | ......#.
        DB $3C,$01 ; ..####.. | .......#
        DB $98,$01 ; #..##... | .......#
        DB $FC,$00 ; ######.. | ........
        DB $7E,$00 ; .######. | ........
        DB $3F,$00 ; ..###### | ........
        DB $3D,$00 ; ..####.# | ........
        DB $3D,$00 ; ..####.# | ........
        DB $3D,$00 ; ..####.# | ........

; 8 × 5 pixels
BITMAP_COWBOY_LEGS_01_SIZE_5:
        DB $01,$05 ; bitmap width, height
        DB $7E ; .######.
        DB $64 ; .##..#..
        DB $32 ; ..##..#.
        DB $11 ; ...#...#
        DB $77 ; .###.###

; 8 × 5 pixels
BITMAP_COWBOY_LEGS_02_SIZE_5:
        DB $01,$05 ; bitmap width, height
        DB $3E ; ..#####.
        DB $38 ; ..###...
        DB $18 ; ...##...
        DB $10 ; ...#....
        DB $70 ; .###....

; 8 × 5 pixels
BITMAP_COWBOY_LEGS_03_SIZE_5:
        DB $01,$05 ; bitmap width, height
        DB $7E ; .######.
        DB $70 ; .###....
        DB $26 ; ..#..##.
        DB $21 ; ..#....#
        DB $E7 ; ###..###

; 8 × 26 pixels
BITMAP_CACTUS_TALL:
        DB $01,$1A ; bitmap width, height
        DB $18 ; ...##...
        DB $38 ; ..###...
        DB $38 ; ..###...
        DB $38 ; ..###...
        DB $38 ; ..###...
        DB $38 ; ..###...
        DB $3A ; ..###.#.
        DB $3A ; ..###.#.
        DB $BE ; #.#####.
        DB $B8 ; #.###...
        DB $B8 ; #.###...
        DB $F8 ; #####...
        DB $FB ; #####.##
        DB $3B ; ..###.##
        DB $3B ; ..###.##
        DB $3B ; ..###.##
        DB $3F ; ..######
        DB $3C ; ..####..
        DB $38 ; ..###...
        DB $38 ; ..###...
        DB $38 ; ..###...
        DB $38 ; ..###...
        DB $38 ; ..###...
        DB $38 ; ..###...
        DB $38 ; ..###...
        DB $38 ; ..###...

; 8 × 21 pixels
BITMAP_CACTUS_MEDIUM:
        DB $01,$15 ; bitmap width, height
        DB $08 ; ....#...
        DB $18 ; ...##...
        DB $18 ; ...##...
        DB $18 ; ...##...
        DB $18 ; ...##...
        DB $1A ; ...##.#.
        DB $1E ; ...####.
        DB $D8 ; ##.##...
        DB $58 ; .#.##...
        DB $78 ; .####...
        DB $78 ; .####...
        DB $19 ; ...##..#
        DB $19 ; ...##..#
        DB $1F ; ...#####
        DB $1E ; ...####.
        DB $18 ; ...##...
        DB $18 ; ...##...
        DB $18 ; ...##...
        DB $18 ; ...##...
        DB $18 ; ...##...
        DB $18 ; ...##...

; 8 × 15 pixels
BITMAP_CACTUS_SHORT:
        DB $01,$0F ; bitmap width, height
        DB $10 ; ...#....
        DB $10 ; ...#....
        DB $10 ; ...#....
        DB $18 ; ...##...
        DB $50 ; .#.#....
        DB $70 ; .###....
        DB $14 ; ...#.#..
        DB $14 ; ...#.#..
        DB $14 ; ...#.#..
        DB $1C ; ...###..
        DB $10 ; ...#....
        DB $10 ; ...#....
        DB $10 ; ...#....
        DB $10 ; ...#....
        DB $10 ; ...#....

; 24 × 28 pixels
BITMAP_SKULL_SHAPED_SIZE_1:
        DB $03,$1C ; bitmap width, height
        DB $00,$7E,$00 ; ........ | .######. | ........
        DB $80,$FF,$01 ; #....... | ######## | .......#
        DB $E0,$FF,$07 ; ###..... | ######## | .....###
        DB $F0,$FF,$0F ; ####.... | ######## | ....####
        DB $F0,$FF,$0F ; ####.... | ######## | ....####
        DB $F8,$FF,$1F ; #####... | ######## | ...#####
        DB $F8,$FF,$1F ; #####... | ######## | ...#####
        DB $F8,$FF,$1F ; #####... | ######## | ...#####
        DB $F8,$E7,$1F ; #####... | ###..### | ...#####
        DB $F0,$C3,$0F ; ####.... | ##....## | ....####
        DB $F0,$81,$0F ; ####.... | #......# | ....####
        DB $E0,$81,$07 ; ###..... | #......# | .....###
        DB $C0,$81,$03 ; ##...... | #......# | ......##
        DB $80,$C3,$01 ; #....... | ##....## | .......#
        DB $F0,$FF,$0F ; ####.... | ######## | ....####
        DB $E0,$FF,$07 ; ###..... | ######## | .....###
        DB $E0,$FF,$07 ; ###..... | ######## | .....###
        DB $F4,$FF,$2F ; ####.#.. | ######## | ..#.####
        DB $84,$C3,$21 ; #....#.. | ##....## | ..#....#
        DB $04,$81,$20 ; .....#.. | #......# | ..#.....
        DB $04,$81,$20 ; .....#.. | #......# | ..#.....
        DB $06,$81,$60 ; .....##. | #......# | .##.....
        DB $F7,$FF,$EF ; ####.### | ######## | ###.####
        DB $06,$81,$60 ; .....##. | #......# | .##.....
        DB $04,$00,$20 ; .....#.. | ........ | ..#.....
        DB $04,$00,$20 ; .....#.. | ........ | ..#.....
        DB $04,$00,$20 ; .....#.. | ........ | ..#.....
        DB $04,$00,$20 ; .....#.. | ........ | ..#.....

; 24 × 25 pixels
BITMAP_SKULL_SHAPED_SIZE_2:
        DB $03,$19 ; bitmap width, height
        DB $00,$1E,$00 ; ........ | ...####. | ........
        DB $80,$7F,$00 ; #....... | .####### | ........
        DB $C0,$FF,$00 ; ##...... | ######## | ........
        DB $E0,$FF,$01 ; ###..... | ######## | .......#
        DB $F0,$FF,$03 ; ####.... | ######## | ......##
        DB $F0,$FF,$03 ; ####.... | ######## | ......##
        DB $F8,$F3,$07 ; #####... | ####..## | .....###
        DB $F8,$E1,$07 ; #####... | ###....# | .....###
        DB $F8,$C0,$07 ; #####... | ##...... | .....###
        DB $F0,$C0,$03 ; ####.... | ##...... | ......##
        DB $E0,$C0,$01 ; ###..... | ##...... | .......#
        DB $C0,$E1,$00 ; ##...... | ###....# | ........
        DB $80,$7F,$00 ; #....... | .####### | ........
        DB $F0,$FF,$03 ; ####.... | ######## | ......##
        DB $E0,$FF,$01 ; ###..... | ######## | .......#
        DB $E0,$FF,$01 ; ###..... | ######## | .......#
        DB $F4,$FF,$0B ; ####.#.. | ######## | ....#.##
        DB $C4,$E1,$08 ; ##...#.. | ###....# | ....#...
        DB $84,$40,$08 ; #....#.. | .#...... | ....#...
        DB $86,$40,$18 ; #....##. | .#...... | ...##...
        DB $F7,$FF,$3B ; ####.### | ######## | ..###.##
        DB $86,$40,$18 ; #....##. | .#...... | ...##...
        DB $04,$00,$08 ; .....#.. | ........ | ....#...
        DB $04,$00,$08 ; .....#.. | ........ | ....#...
        DB $04,$00,$08 ; .....#.. | ........ | ....#...

; 16 × 19 pixels
BITMAP_SKULL_SHAPED_SIZE_3:
        DB $02,$13 ; bitmap width, height
        DB $E0,$03 ; ###..... | ......##
        DB $F8,$0F ; #####... | ....####
        DB $FC,$1F ; ######.. | ...#####
        DB $7C,$1F ; .#####.. | ...#####
        DB $3E,$3E ; ..#####. | ..#####.
        DB $1E,$3C ; ...####. | ..####..
        DB $1E,$3C ; ...####. | ..####..
        DB $3C,$1E ; ..####.. | ...####.
        DB $F8,$0F ; #####... | ....####
        DB $F0,$07 ; ####.... | .....###
        DB $FC,$1F ; ######.. | ...#####
        DB $F8,$0F ; #####... | ....####
        DB $FD,$5F ; ######.# | .#.#####
        DB $39,$4E ; ..###..# | .#..###.
        DB $11,$44 ; ...#...# | .#...#..
        DB $FD,$5F ; ######.# | .#.#####
        DB $11,$44 ; ...#...# | .#...#..
        DB $01,$40 ; .......# | .#......
        DB $01,$40 ; .......# | .#......

; 16 × 15 pixels
BITMAP_SKULL_SHAPED_SIZE_4:
        DB $02,$0F ; bitmap width, height
        DB $C0,$01 ; ##...... | .......#
        DB $F0,$07 ; ####.... | .....###
        DB $F8,$0F ; #####... | ....####
        DB $78,$0F ; .####... | ....####
        DB $3C,$1E ; ..####.. | ...####.
        DB $38,$0E ; ..###... | ....###.
        DB $70,$07 ; .###.... | .....###
        DB $E0,$03 ; ###..... | ......##
        DB $F8,$0F ; #####... | ....####
        DB $F0,$07 ; ####.... | .....###
        DB $3A,$2E ; ..###.#. | ..#.###.
        DB $12,$24 ; ...#..#. | ..#..#..
        DB $FB,$6F ; #####.## | .##.####
        DB $02,$20 ; ......#. | ..#.....
        DB $02,$20 ; ......#. | ..#.....

; 16 × 11 pixels
BITMAP_SKULL_SHAPED_SIZE_5:
        DB $02,$0B ; bitmap width, height
        DB $20,$00 ; ..#..... | ........
        DB $F8,$00 ; #####... | ........
        DB $FC,$01 ; ######.. | .......#
        DB $DE,$03 ; ##.####. | ......##
        DB $8E,$03 ; #...###. | ......##
        DB $DC,$01 ; ##.###.. | .......#
        DB $F8,$00 ; #####... | ........
        DB $DC,$01 ; ##.###.. | .......#
        DB $89,$04 ; #...#..# | .....#..
        DB $FD,$05 ; ######.# | .....#.#
        DB $01,$04 ; .......# | .....#..

; 24 × 32 pixels
BITMAP_COWBOY_FALLING_LARGE:
        DB $03,$20 ; bitmap width, height
        DB $04,$00,$00 ; .....#.. | ........ | ........
        DB $19,$02,$00 ; ...##..# | ......#. | ........
        DB $7A,$01,$00 ; .####.#. | .......# | ........
        DB $FC,$00,$00 ; ######.. | ........ | ........
        DB $7E,$05,$00 ; .######. | .....#.# | ........
        DB $FE,$03,$80 ; #######. | ......## | #.......
        DB $FC,$03,$40 ; ######.. | ......## | .#......
        DB $FE,$07,$68 ; #######. | .....### | .##.#...
        DB $F9,$03,$3E ; #####..# | ......## | ..#####.
        DB $F0,$FF,$0F ; ####.... | ######## | ....####
        DB $A0,$FF,$03 ; #.#..... | ######## | ......##
        DB $80,$FF,$00 ; #....... | ######## | ........
        DB $80,$FF,$00 ; #....... | ######## | ........
        DB $C0,$FF,$00 ; ##...... | ######## | ........
        DB $E0,$FF,$00 ; ###..... | ######## | ........
        DB $E0,$FF,$01 ; ###..... | ######## | .......#
        DB $70,$FF,$03 ; .###.... | ######## | ......##
        DB $30,$FE,$07 ; ..##.... | #######. | .....###
        DB $30,$FC,$0F ; ..##.... | ######.. | ....####
        DB $30,$FE,$0F ; ..##.... | #######. | ....####
        DB $30,$FE,$0F ; ..##.... | #######. | ....####
        DB $30,$F8,$0F ; ..##.... | #####... | ....####
        DB $20,$F0,$07 ; ..#..... | ####.... | .....###
        DB $00,$F0,$07 ; ........ | ####.... | .....###
        DB $00,$F0,$07 ; ........ | ####.... | .....###
        DB $00,$C0,$07 ; ........ | ##...... | .....###
        DB $00,$80,$07 ; ........ | #....... | .....###
        DB $00,$00,$07 ; ........ | ........ | .....###
        DB $00,$00,$03 ; ........ | ........ | ......##
        DB $00,$40,$03 ; ........ | .#...... | ......##
        DB $00,$80,$03 ; ........ | #....... | ......##
        DB $00,$00,$0F ; ........ | ........ | ....####

; 16 × 25 pixels
BITMAP_COWBOY_FALLING_MEDIUM:
        DB $02,$19 ; bitmap width, height
        DB $14,$00 ; ...#.#.. | ........
        DB $34,$00 ; ..##.#.. | ........
        DB $3C,$00 ; ..####.. | ........
        DB $FF,$00 ; ######## | ........
        DB $3C,$00 ; ..####.. | ........
        DB $2E,$00 ; ..#.###. | ........
        DB $7E,$00 ; .######. | ........
        DB $3C,$40 ; ..####.. | .#......
        DB $18,$30 ; ...##... | ..##....
        DB $F8,$1F ; #####... | ...#####
        DB $FC,$07 ; ######.. | .....###
        DB $FE,$01 ; #######. | .......#
        DB $FE,$01 ; #######. | .......#
        DB $F7,$01 ; ####.### | .......#
        DB $E3,$03 ; ###...## | ......##
        DB $C3,$07 ; ##....## | .....###
        DB $E3,$0F ; ###...## | ....####
        DB $E2,$1F ; ###...#. | ...#####
        DB $82,$1F ; #.....#. | ...#####
        DB $00,$1F ; ........ | ...#####
        DB $00,$1F ; ........ | ...#####
        DB $00,$0E ; ........ | ....###.
        DB $00,$0C ; ........ | ....##..
        DB $00,$0E ; ........ | ....###.
        DB $00,$3C ; ........ | ..####..

; 16 × 19 pixels
BITMAP_COWBOY_FALLING_SMALL:
        DB $02,$13 ; bitmap width, height
        DB $14,$00 ; ...#.#.. | ........
        DB $34,$00 ; ..##.#.. | ........
        DB $3C,$00 ; ..####.. | ........
        DB $FF,$00 ; ######## | ........
        DB $2E,$00 ; ..#.###. | ........
        DB $7E,$00 ; .######. | ........
        DB $38,$10 ; ..###... | ...#....
        DB $18,$0C ; ...##... | ....##..
        DB $FC,$07 ; ######.. | .....###
        DB $7E,$00 ; .######. | ........
        DB $7A,$00 ; .####.#. | ........
        DB $F2,$01 ; ####..#. | .......#
        DB $F2,$01 ; ####..#. | .......#
        DB $E0,$03 ; ###..... | ......##
        DB $E0,$03 ; ###..... | ......##
        DB $C0,$01 ; ##...... | .......#
        DB $80,$01 ; #....... | .......#
        DB $C0,$01 ; ##...... | .......#
        DB $80,$07 ; #....... | .....###

; 32 × 11 pixels
BITMAP_COWBOY_PRONE_SIZE_1:
        DB $04,$0B ; bitmap width, height
        DB $A0,$00,$00,$00 ; #.#..... | ........ | ........ | ........
        DB $B0,$01,$00,$00 ; #.##.... | .......# | ........ | ........
        DB $B0,$01,$3C,$00 ; #.##.... | .......# | ..####.. | ........
        DB $F0,$01,$7E,$00 ; ####.... | .......# | .######. | ........
        DB $F9,$13,$FF,$00 ; #####..# | ...#..## | ######## | ........
        DB $FF,$9F,$FF,$81 ; ######## | #..##### | ######## | #......#
        DB $F8,$C7,$FF,$9F ; #####... | ##...### | ######## | #..#####
        DB $FC,$FF,$FF,$FF ; ######.. | ######## | ######## | ########
        DB $FE,$FF,$FF,$FF ; #######. | ######## | ######## | ########
        DB $00,$00,$FC,$41 ; ........ | ........ | ######.. | .#.....#
        DB $00,$00,$00,$20 ; ........ | ........ | ........ | ..#.....

; 32 × 9 pixels
BITMAP_COWBOY_PRONE_SIZE_2:
        DB $04,$09 ; bitmap width, height
        DB $80,$02,$00,$00 ; #....... | ......#. | ........ | ........
        DB $C0,$06,$00,$00 ; ##...... | .....##. | ........ | ........
        DB $C0,$07,$1C,$00 ; ##...... | .....### | ...###.. | ........
        DB $C8,$27,$3E,$00 ; ##..#... | ..#..### | ..#####. | ........
        DB $F8,$3F,$7F,$10 ; #####... | ..###### | .####### | ...#....
        DB $E0,$0F,$FF,$13 ; ###..... | ....#### | ######## | ...#..##
        DB $F0,$FF,$FF,$1F ; ####.... | ######## | ######## | ...#####
        DB $F0,$FF,$FF,$1F ; ####.... | ######## | ######## | ...#####
        DB $00,$00,$7E,$08 ; ........ | ........ | .######. | ....#...

; 24 × 8 pixels
BITMAP_COWBOY_PRONE_SIZE_3:
        DB $03,$08 ; bitmap width, height
        DB $14,$00,$00 ; ...#.#.. | ........ | ........
        DB $34,$00,$00 ; ..##.#.. | ........ | ........
        DB $3C,$F0,$00 ; ..####.. | ####.... | ........
        DB $FF,$F8,$41 ; ######## | #####... | .#.....#
        DB $3C,$FC,$4F ; ..####.. | ######.. | .#..####
        DB $FE,$FF,$7F ; #######. | ######## | .#######
        DB $FE,$FF,$7F ; #######. | ######## | .#######
        DB $00,$E0,$23 ; ........ | ###..... | ..#...##

; 24 × 8 pixels
BITMAP_COWBOY_PRONE_SIZE_4:
        DB $03,$08 ; bitmap width, height
        DB $A0,$00,$00 ; #.#..... | ........ | ........
        DB $A0,$01,$00 ; #.#..... | .......# | ........
        DB $E0,$C1,$01 ; ###..... | ##.....# | .......#
        DB $F8,$E7,$43 ; #####... | ###..### | .#....##
        DB $E0,$F1,$4F ; ###..... | ####...# | .#..####
        DB $F0,$FF,$7F ; ####.... | ######## | .#######
        DB $F0,$FF,$7F ; ####.... | ######## | .#######
        DB $00,$C0,$23 ; ........ | ##...... | ..#...##

; 16 × 7 pixels
BITMAP_COWBOY_PRONE_SIZE_5:
        DB $02,$07 ; bitmap width, height
        DB $0A,$00 ; ....#.#. | ........
        DB $1A,$00 ; ...##.#. | ........
        DB $1E,$00 ; ...####. | ........
        DB $7F,$8E ; .####### | #...###.
        DB $1E,$9F ; ...####. | #..#####
        DB $FF,$FF ; ######## | ########
        DB $00,$40 ; ........ | .#......

; 16 × 22 pixels
BITMAP_IRREGULAR_SILHOUETTE:
        DB $02,$16 ; bitmap width, height
        DB $01,$04 ; .......# | .....#..
        DB $08,$1E ; ....#... | ...####.
        DB $3C,$0F ; ..####.. | ....####
        DB $F8,$4F ; #####... | .#..####
        DB $FC,$07 ; ######.. | .....###
        DB $FE,$07 ; #######. | .....###
        DB $7F,$0F ; .####### | ....####
        DB $FE,$3F ; #######. | ..######
        DB $FC,$7F ; ######.. | .#######
        DB $F0,$3F ; ####.... | ..######
        DB $F9,$39 ; #####..# | ..###..#
        DB $F8,$7F ; #####... | .#######
        DB $D0,$3F ; ##.#.... | ..######
        DB $FC,$0F ; ######.. | ....####
        DB $FC,$47 ; ######.. | .#...###
        DB $FE,$07 ; #######. | .....###
        DB $FF,$0D ; ######## | ....##.#
        DB $E4,$1F ; ###..#.. | ...#####
        DB $C2,$3F ; ##....#. | ..######
        DB $C9,$77 ; ##..#..# | .###.###
        DB $80,$03 ; #....... | ......##
        DB $80,$21 ; #....... | ..#....#

; 48 × 36 pixels
BITMAP_COVERED_WAGON:
        DB $06,$24 ; bitmap width, height
        DB $30,$00,$00,$00,$00,$0C ; ..##.... | ........ | ........ | ........ | ........ | ....##..
        DB $F0,$01,$00,$00,$80,$0F ; ####.... | .......# | ........ | ........ | #....... | ....####
        DB $F0,$1F,$00,$00,$F8,$0F ; ####.... | ...##### | ........ | ........ | #####... | ....####
        DB $E0,$FF,$FF,$FF,$FF,$07 ; ###..... | ######## | ######## | ######## | ######## | .....###
        DB $E0,$FF,$FF,$FF,$FF,$07 ; ###..... | ######## | ######## | ######## | ######## | .....###
        DB $E0,$FF,$FF,$FF,$FF,$07 ; ###..... | ######## | ######## | ######## | ######## | .....###
        DB $C0,$FF,$FF,$FF,$FF,$03 ; ##...... | ######## | ######## | ######## | ######## | ......##
        DB $C0,$FF,$FF,$FF,$FF,$03 ; ##...... | ######## | ######## | ######## | ######## | ......##
        DB $C0,$FF,$FF,$FF,$FF,$03 ; ##...... | ######## | ######## | ######## | ######## | ......##
        DB $80,$FF,$FF,$FF,$FF,$01 ; #....... | ######## | ######## | ######## | ######## | .......#
        DB $80,$FF,$FF,$FF,$FF,$01 ; #....... | ######## | ######## | ######## | ######## | .......#
        DB $80,$FF,$FF,$FF,$FF,$01 ; #....... | ######## | ######## | ######## | ######## | .......#
        DB $00,$FF,$FF,$FF,$FF,$00 ; ........ | ######## | ######## | ######## | ######## | ........
        DB $00,$FF,$FF,$FF,$FF,$00 ; ........ | ######## | ######## | ######## | ######## | ........
        DB $00,$FF,$FF,$FF,$FF,$00 ; ........ | ######## | ######## | ######## | ######## | ........
        DB $00,$FF,$FF,$FF,$FF,$00 ; ........ | ######## | ######## | ######## | ######## | ........
        DB $00,$00,$00,$00,$00,$00 ; ........ | ........ | ........ | ........ | ........ | ........
        DB $C0,$FF,$FF,$FF,$FF,$03 ; ##...... | ######## | ######## | ######## | ######## | ......##
        DB $C0,$FF,$FF,$FF,$FF,$03 ; ##...... | ######## | ######## | ######## | ######## | ......##
        DB $C0,$FF,$FF,$FF,$FF,$03 ; ##...... | ######## | ######## | ######## | ######## | ......##
        DB $C0,$FF,$FF,$FF,$FF,$03 ; ##...... | ######## | ######## | ######## | ######## | ......##
        DB $00,$7C,$00,$00,$3E,$00 ; ........ | .#####.. | ........ | ........ | ..#####. | ........
        DB $00,$93,$01,$80,$C9,$00 ; ........ | #..#..## | .......# | #....... | ##..#..# | ........
        DB $80,$10,$02,$40,$08,$01 ; #....... | ...#.... | ......#. | .#...... | ....#... | .......#
        DB $40,$11,$05,$A0,$88,$02 ; .#...... | ...#...# | .....#.# | #.#..... | #...#... | ......#.
        DB $40,$92,$04,$20,$49,$02 ; .#...... | #..#..#. | .....#.. | ..#..... | .#..#..# | ......#.
        DB $20,$54,$08,$10,$2A,$04 ; ..#..... | .#.#.#.. | ....#... | ...#.... | ..#.#.#. | .....#..
        DB $20,$38,$08,$10,$1C,$04 ; ..#..... | ..###... | ....#... | ...#.... | ...###.. | .....#..
        DB $F0,$EF,$1F,$F8,$F7,$0F ; ####.... | ###.#### | ...##### | #####... | ####.### | ....####
        DB $20,$38,$08,$10,$1C,$04 ; ..#..... | ..###... | ....#... | ...#.... | ...###.. | .....#..
        DB $20,$54,$08,$10,$2A,$04 ; ..#..... | .#.#.#.. | ....#... | ...#.... | ..#.#.#. | .....#..
        DB $40,$92,$04,$20,$49,$02 ; .#...... | #..#..#. | .....#.. | ..#..... | .#..#..# | ......#.
        DB $40,$11,$05,$A0,$88,$02 ; .#...... | ...#...# | .....#.# | #.#..... | #...#... | ......#.
        DB $80,$10,$02,$40,$08,$01 ; #....... | ...#.... | ......#. | .#...... | ....#... | .......#
        DB $00,$93,$01,$80,$C9,$00 ; ........ | #..#..## | .......# | #....... | ##..#..# | ........
        DB $00,$7C,$00,$00,$3E,$00 ; ........ | .#####.. | ........ | ........ | ..#####. | ........

; 8 × 15 pixels
BITMAP_ROUNDED_PILLAR:
        DB $01,$0F ; bitmap width, height
        DB $18 ; ...##...
        DB $3C ; ..####..
        DB $7E ; .######.
        DB $FF ; ########
        DB $E7 ; ###..###
        DB $E7 ; ###..###
        DB $81 ; #......#
        DB $81 ; #......#
        DB $E7 ; ###..###
        DB $E7 ; ###..###
        DB $E7 ; ###..###
        DB $E7 ; ###..###
        DB $E7 ; ###..###
        DB $FF ; ########
        DB $FF ; ########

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

; Process pending entity links, prepare frame data and apply queued updates.
PROCESS_IRQ_ENTITY_LINKS:
        LD HL,($2052)
        PUSH HL
        CALL PROCESS_PENDING_ENTITY_LINKS
        CALL SETUP_ENTITY_FRAME_PARAMETERS
        POP HL
        CALL APPLY_PENDING_ENTITY_UPDATE

; Restore stacked registers and enable interrupts
RESTORE_INTERRUPT_CONTEXT:
        CALL DEBOUNCE_INPUT_PORT_02
        POP HL
        POP DE
        POP BC
        POP AF
        EI
        RET

; Decrement RAM $2002 when nonzero
TICK_IRQ_DELAY_COUNTER:
        LD HL,$2002
        LD A,(HL)
        AND A
        JP Z, TICK_FIRST_FRAME_COUNTER
        DEC (HL)
        RET

; Advance the first sound timing counter before processing the second.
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

TICK_SECOND_FRAME_COUNTER:
        INC HL
        LD A,(HL)
        AND A
        JP Z, LOAD_SOUND_STREAM_CURSOR
        DEC (HL)
        LD A,$00
        OUT ($05),A
        RET

; Read the current sound sequence pointer from $2000.
LOAD_SOUND_STREAM_CURSOR:
        LD HL,($2000)

; A zero byte ends the sound sequence and clears the sound output.
FETCH_NEXT_SOUND_STREAM_BYTE:
        LD A,(HL)
        AND A
        JP NZ, STORE_SOUND_STREAM_CONTROL_BYTE
        LD A,$00
        OUT ($05),A
        LD A,($200A)
        AND A
        RET NZ
        OUT ($03),A
        RET

; A high-bit control byte replaces the repeat count; otherwise it is a duration.
STORE_SOUND_STREAM_CONTROL_BYTE:
        JP P, INSTALL_SOUND_STREAM_TIMING
        AND $7F
        LD ($2005),A
        INC HL
        LD ($2000),HL
        JP FETCH_NEXT_SOUND_STREAM_BYTE

; Install the duration and repeat counters, then select the sound setting.
INSTALL_SOUND_STREAM_TIMING:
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
        LD HL,SOUND_PORT_PAIR_TABLE
        ADD HL,BC
        LD A,(HL)
        OUT ($05),A
        INC HL
        LD A,(HL)
        OUT ($06),A
        RET

; Initialize stack, clear work RAM and install first script
INITIALIZE_RUNTIME_AND_SCRIPT:
        LD SP,$2400
        CALL WORD_RESET_NATIVE
        XOR A
        LD B,$13
        LD DE,$2000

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

; Enable interrupts, signal port 04 and fetch token
ENTER_SCRIPT_DISPATCH_TICK:
        LD HL,$0F7E
        PUSH HL
        EI
        OUT ($04),A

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

; Start entity scan at $2086 with 11-byte records
BEGIN_ENTITY_RECORD_SCAN:
        LD HL,$2086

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

COMBINE_ENTITY_RENDER_FLAG_BITS:
        LD A,(HL)
        AND C
        OR B
        LD (HL),A
        LD A,L
        CP $B2
        JP NZ, ADVANCE_ENTITY_RECORD_11_BYTES
        RET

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

; Update the event countdown and collect timer expiration flags.
TICK_EVENT_COUNTER:
        LD HL,$2022
        CALL DECREMENT_COUNTER_WITH_FLAG

; Update the consecutive script and game-state countdowns.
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

; Decrement nonzero (HL); report transition via carry into B
DECREMENT_COUNTER_WITH_FLAG:
        LD A,(HL)
        AND A
        JP Z, COUNTER_FLAG_ROL_RESULT
        DEC (HL)
        JP NZ, COUNTER_FLAG_ROL_RESULT
        SCF

COUNTER_FLAG_ROL_RESULT:
        LD A,B
        RLA
        LD B,A
        RET

; Start loop at entity table $2086
START_ENTITY_RECORD_ITERATOR:
        LD HL,$2086

; Visit the four 11-byte records and process matching render phases.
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

; Increment state $2054 and wrap on three
ADVANCE_THREE_STATE_COUNTER:
        LD DE,$2054
        LD A,(DE)
        INC A
        CP $03
        JP NZ, STORE_SELECTED_ENTITY_PARAMETER
        XOR A

STORE_SELECTED_ENTITY_PARAMETER:
        LD (DE),A
        LD HL,$2049
        LD DE,$0012

; Select an 18-byte record using the zero-based state index in A.
ADVANCE_GAME_STATE_RECORD_18_BYTES:
        ADD HL,DE
        DEC A
        JP P, ADVANCE_GAME_STATE_RECORD_18_BYTES
        RET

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

; Follow the target pointer at record offset 5 and copy the position pair.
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

; Load 32-byte row step into BC
SET_SCREEN_ROW_STRIDE:
        LD BC,$0020

PREPARE_FRAME_BYTE_CLEAR:
        PUSH HL
        LD A,E

; Clear E bytes per row for D rows; BC supplies the destination stride.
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

; Initialize frame parameters from $2033
SETUP_ENTITY_FRAME_PARAMETERS:
        LD HL,$2033

; Process the frame descriptors until a null destination is encountered.
; Each descriptor supplies destination, shift control, raster pointer and dimensions.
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

; Prepare new raster descriptors for an entity marked for redraw.
; Flags: bit 6 requests redraw, bit 5 marks a pending render,
; bit 3 selects the reversed horizontal drawing path.
; Record layout: flags, input, packed position (2), graphic ID, size,
; previous raster bounds (4), secondary row/column offsets (2),
; secondary graphic ID and size, previous secondary raster bounds (4).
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

; Build the primary descriptor and optionally the secondary descriptor.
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
        CALL WRITE_RASTER_DESCRIPTOR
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

; Secondary destination = primary video address + 32 * row offset.
; Add the byte-column offset to the low address byte.
SCALE_SECONDARY_SPRITE_ROW_OFFSET:
        ADD HL,HL
        DEC A
        JP NZ, SCALE_SECONDARY_SPRITE_ROW_OFFSET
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

; Write raster source DE and dimensions C (width), B (height).
; Clear the next descriptor's destination pointer.
WRITE_RASTER_DESCRIPTOR:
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

; Render C bytes per row for B rows from DE to HL through the shift hardware.
; Flush the trailing shifted byte and advance the destination by $20 per row.
COPY_INPUT_PORT_BYTES_TO_VIDEO:
        PUSH BC
        PUSH HL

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

; Read a pointer from double-indexed ROM table $0301
RESOLVE_INDEXED_GRAPHIC_POINTER:
        LD E,(HL)
        INC HL
        PUSH HL
        LD D,$00
        LD HL,GRAPHIC_FRAME_GROUP_INDEX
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

; Write low three E bits to output port $01
OUTPUT_CONTROL_PORT_01:
        LD A,E
        AND $07
        OUT ($01),A

; Convert the packed pixel position in DE to a video byte address.
; Divide by eight and add the framebuffer base $2400.
SCALE_FRAME_WORD_TO_VIDEO_PAGE:
        LD B,$03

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

; Render a raster through the shift hardware in descending column order.
; DE supplies source bytes; HL is the destination, C width and B height.
COPY_REVERSE_VIDEO_PORT_SAMPLES:
        LD A,C
        ADD A,L
        LD L,A

SAVE_VIDEO_COPY_REGISTERS:
        PUSH BC
        PUSH HL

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

WORD_RESET_NATIVE:
; Opcode $08: reset native register and stack state.
        DI
        POP HL
        LD BC,$0000
        LD DE,$0000
        LD SP,$4020
        LD A,$10

RESET_STACK_FILL_LOOP:
        PUSH BC
        INC DE
        CP D
        JP NZ, RESET_STACK_FILL_LOOP
        LD SP,$2400
        JP (HL)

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

; Select the coordinate adjustments from the four low status bits.
TEST_ENTITY_AXIS_FLAGS:
        INC HL
        LD A,(HL)
        AND $0F
        JP Z, CHECK_ENTITY_ACTIVE_FLAG
        RRA
        JP NC, MERGE_ENTITY_AXIS_B_FROM_E
        LD B,D

MERGE_ENTITY_AXIS_B_FROM_E:
        RRA
        JP NC, MERGE_ENTITY_AXIS_C_FROM_D
        LD B,E

MERGE_ENTITY_AXIS_C_FROM_D:
        RRA
        JP NC, MERGE_ENTITY_AXIS_C_FROM_E
        LD C,D

MERGE_ENTITY_AXIS_C_FROM_E:
        RRA
        JP NC, DISPATCH_ENTITY_AXIS_ADJUSTMENT
        LD C,E

; Apply the selected adjustments and count accepted coordinate changes in C.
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

SET_ENTITY_ACTIVE_FLAG_BITS:
        LD A,(HL)
        AND $ED
        OR $60
        LD (HL),A
        RET

; Refresh the entity flags and timer when the pending update requires it.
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

; Add A to the coordinate at HL; accept values in $11–$B3 only.
; Increment C when the coordinate changes.
APPLY_BOUNDED_ENTITY_DELTA:
        ADD A,(HL)
        CP $11
        RET C
        CP $B4
        RET NC
        LD (HL),A
        INC C
        RET

; Add A to the coordinate at HL and check the result against indexed bounds.
; Store only values at or above the lower limit and below the upper limit.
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
        LD HL,FIRST_ENTITY_POSITION_BOUNDS
        JP Z, READ_INDEXED_GAME_STATE_POINTER
        LD HL,SECOND_ENTITY_POSITION_BOUNDS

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

; Update player-related entity and lookup values
UPDATE_PLAYER_ENTITY_STATE:
        LD HL,$205B
        LD A,(HL)
        AND A
        JP P, CHECK_FIRST_ENTITY_STATUS
        CALL ACCESS_GAME_PARAMETER_RECORD
        LD DE,FIRST_ENTITY_ACTION_ADJUSTMENTS
        LD A,($205C)
        CALL DECODE_UPPER_STATUS_NIBBLE
        LD HL,FIRST_PLAYER_SECONDARY_SPRITE_OFFSETS
        CALL LOOKUP_WORD_BY_INDEX
        LD ($2065),HL

; Update the second player's active record and its indexed parameters.
CHECK_FIRST_ENTITY_STATUS:
        LD HL,$206D
        LD A,(HL)
        AND A
        JP P, CHECK_SECOND_ENTITY_STATUS
        CALL ACCESS_GAME_PARAMETER_RECORD
        LD DE,SECOND_ENTITY_ACTION_ADJUSTMENTS
        LD A,($206E)
        CALL DECODE_UPPER_STATUS_NIBBLE
        LD HL,SECOND_PLAYER_SECONDARY_SPRITE_OFFSETS
        CALL LOOKUP_WORD_BY_INDEX
        LD ($2077),HL

; Update the auxiliary entity's coordinate band when active.
CHECK_SECOND_ENTITY_STATUS:
        LD HL,$207F
        LD A,(HL)
        AND A
        RET P
        CALL ACCESS_GAME_PARAMETER_RECORD
        INC HL
        LD (HL),C
        RET

; Advance pointer, save RAM $2050 and inspect ROM parameter table
ACCESS_GAME_PARAMETER_RECORD:
        INC HL
        INC HL
        LD ($2050),HL
        INC HL
        LD A,(HL)
        INC HL
        EX DE,HL
        LD HL,ENTITY_COORDINATE_THRESHOLDS
        LD BC,$00FF

; Find the first descending threshold not greater than A; return its index in C.
SCAN_ENTITY_COORDINATE_LIMITS:
        INC C
        CP (HL)
        INC HL
        JP C, SCAN_ENTITY_COORDINATE_LIMITS
        EX DE,HL
        RET

; Rotate upper nibble into low nibble for parameter lookup
DECODE_UPPER_STATUS_NIBBLE:
        RRA
        RRA
        RRA
        RRA
        AND $0F
        JP NZ, STORE_ENTITY_POSITION_AND_TEST
        LD A,$01

; Store the action selector and coordinate band, then apply the keyed adjustment.
; Select parameter index 5 for selectors of $0B or greater.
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

; Reload the entity timer to eight if it has expired.
RESET_EXPIRED_ENTITY_TIMER:
        DEC HL
        LD A,(HL)
        AND A
        RET NZ
        LD (HL),$08
        RET

; Start lookup in state table at $1A2C
READ_GAME_STATE_PARAMETER:
        LD HL,GAME_ACTION_KEY_PAIRS

; Match both bytes of the state key before applying its signed adjustment.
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

SKIP_GAME_STATE_FIELD:
        INC HL

ADVANCE_GAME_STATE_ENTRY:
        INC HL
        INC DE
        LD A,L
        CP $06
        JP NZ, COMPARE_GAME_STATE_ENTRY
        RET

; Read a 16-bit table value at HL + 2*BC.
LOOKUP_WORD_BY_INDEX:
        ADD HL,BC
        ADD HL,BC
        LD E,(HL)
        INC HL
        LD D,(HL)
        EX DE,HL
        RET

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
        LD HL,FIRST_ENTITY_SCREEN_CLEAR_DESTINATIONS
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

CLEAR_FLAGS_BEFORE_GAME_RESET:
        XOR A
        JP CLEAR_CURRENT_GAME_FLAGS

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
        LD HL,SECOND_ENTITY_SCREEN_CLEAR_DESTINATIONS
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

; Clear pending event and round flags, initialize the next game state.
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

OUTPUT_ENTITY_CONTROL_AND_RETURN:
        OUT ($03),A
        RET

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

; Resolve action byte through table at $1981
DECODE_ENTITY_ACTION_INDEX:
        PUSH HL
        INC HL
        INC HL
        LD A,(HL)
        PUSH HL
        LD HL,ENTITY_ACTION_CLASS_LIMITS
        LD B,$01

; Select the action class from ascending coordinate thresholds.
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
        LD HL,ENTITY_ACTION_SECONDARY_LIMITS
        LD DE,ENTITY_ACTION_ADJUSTMENT_LOOKUP_BASE

; Refine the class against descending thresholds and subtract the position correction.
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

; Advance to the selected two-byte screen destination.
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

; Begin scan over entity records from $2086
SCAN_PLAYFIELD_ENTITIES:
        LD HL,$2086

; Check the position and motion limits of each 11-byte entity record.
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

NEGATE_ENTITY_MOTION_BYTE:
        DEC HL
        LD A,(HL)
        CPL
        INC A
        LD (HL),A
        RET

CLEAR_ENTITY_DIRECTION_FLAG:
        DEC HL
        DEC HL
        LD A,(HL)
        AND $BF
        LD (HL),A
        RET

; Handle event records at $206D and $205B
CHECK_DUAL_PLAYER_EVENTS:
        LD HL,$206D
        LD DE,$200D
        CALL HANDLE_ENTITY_EVENT_FLAG
        LD HL,$205B
        LD DE,$200E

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

; Every fifth timer tick, consume the next score-table byte.
; Write the value to each player whose low status nibble is nonzero.
UPDATE_SCORE_DISPLAY_FROM_STATE:
        LD A,($2009)

REDUCE_SCORE_TO_FIVE_STEP_REMAINDER:
        SUB $05
        RET M
        JP NZ, REDUCE_SCORE_TO_FIVE_STEP_REMAINDER
        LD HL,($204C)
        LD A,L
        CP $20
        JP NC, LOAD_NEXT_SCORE_TABLE_BYTE
        LD HL,SCORE_FALLBACK_VALUE

LOAD_NEXT_SCORE_TABLE_BYTE:
        LD B,(HL)
        DEC HL
        LD ($204C),HL
        LD A,($205C)
        AND $0F
        JP Z, WRITE_PENDING_ENTITY_SCORE
        LD A,B
        LD ($2067),A

WRITE_PENDING_ENTITY_SCORE:
        LD A,($206E)
        AND $0F
        RET Z
        LD A,B
        LD ($2079),A
        RET

; Poll two controller ports, testing input state.
POLL_PLAYER_INPUTS:
        LD A,($2057)
        AND A
        JP Z, SAMPLE_SECOND_PLAYER_CONTROL_PORT
        IN A,($00)
        LD B,A
        IN A,($00)
        LD HL,$2020
        LD DE,$19B0
        CP B
        CALL Z,$1582

; Second-player input scan ($1570): read port $01, compare twice and use $19C0 callbacks.
SAMPLE_SECOND_PLAYER_CONTROL_PORT:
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

; Decode changed controller bits using input mask table.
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
        LD HL,CONTROLLER_INPUT_NORMALIZATION_LUT
        ADD HL,BC
        POP AF
        AND $8F
        OR (HL)
        POP HL
        XOR (HL)
        RET Z
        LD C,A
        LD B,$01

; Find the next changed input bit and advance to its callback entry.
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

; Resolve two-byte controller callback pointer and jump.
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
; Controller normalization lookup, indexed by input-port bits 4-6.
; DECODE_INPUT_TRANSITIONS rotates input right four bits, masks to three,
; then computes (inverted port AND $8F) OR this table's encoded flag.
; The low three input bits and bit seven survive the AND $8F mask.
CONTROLLER_INPUT_NORMALIZATION_LUT:
        DB $30 ; input group 000 -> normalized flag bits 0011
        DB $70 ; input group 001 -> normalized flag bits 0111
        DB $40 ; input group 010 -> normalized flag bits 0100
        DB $50 ; input group 011 -> normalized flag bits 0101
        DB $20 ; input group 100 -> normalized flag bits 0010
        DB $50 ; input group 101 -> normalized flag bits 0101
        DB $60 ; input group 110 -> normalized flag bits 0110
        DB $10 ; input group 111 -> normalized flag bits 0001

; Invoked by JP (HL) via $19B0.
PLAYER_1_INPUT_CALLBACK:
        LD HL,$205B
        LD DE,$2020
        JP SHARED_INPUT_UPDATE

; Invoked by JP (HL) via $19C0.
PLAYER_2_INPUT_CALLBACK:
        LD HL,$206D
        LD DE,$2021

; Sets state flag and input byte.
SHARED_INPUT_UPDATE:
        LD A,(HL)
        OR $02
        LD (HL),A
        LD A,(DE)
        AND $7F
        INC HL
        LD (HL),A
        RET

; Find an available first-player action record before accepting input.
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
        LD HL,IMPACT_CAPTION_GLYPHS
        LD DE,$3EA2
        CALL DISPLAY_ENCODED_TEXT
        LD HL,$205F
        LD E,(HL)
        LD D,$00
        DEC HL
        PUSH HL
        LD HL,$19CC
        LD B,$18

CHECK_GAMEPLAY_INPUT_ENABLE:
        LD A,($200A)
        AND A
        JP Z, INDEX_INPUT_ACTION_TABLE
        LD A,B
        OUT ($03),A
        LD A,$04
        LD ($2026),A

; Read the four-byte reaction record, add its coordinate deltas,
; and initialize the selected action entity.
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

; Choose the input delay according to game mode and action count.
SELECT_INPUT_REPEAT_DELAY:
        LD B,$0A
        LD A,($2011)
        AND A
        JP Z, LIMIT_ACTION_REPEAT_DELAY
        LD B,$05

LIMIT_ACTION_REPEAT_DELAY:
        LD A,(DE)
        CP $06
        JP M, STORE_INPUT_ACTION_DELAY
        LD B,$02

STORE_INPUT_ACTION_DELAY:
        LD A,B
        LD ($2025),A
        LD ($204A),A
        RET

; Find an available second-player action record before accepting input.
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
        LD HL,IMPACT_CAPTION_GLYPHS
        LD DE,$3EB8
        CALL DISPLAY_ENCODED_TEXT
        LD HL,$2071
        LD E,(HL)
        LD D,$00
        DEC HL
        PUSH HL
        LD HL,PLAYER_1_HIT_REACTION_RECORDS+24
        LD B,$28
        JP CHECK_GAMEPLAY_INPUT_ENABLE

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

; Service the watchdog during the button debounce delay.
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
        LD HL,SOUND_SEQUENCE_02
        CALL INSTALL_SOUND_SEQUENCE_POINTER
        LD A,($200A)
        AND A
        RET NZ

; Install the second game script and reset the native stack.
RESTART_GAME_SCRIPT_ROOT:
        LD HL,BH_SCRIPT_ROOT_B
        LD (BH_SCRIPT_PC_RAM),HL
        LD SP,$2400
        JP ENTER_SCRIPT_DISPATCH_TICK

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

SELECT_ENTITY_POSITION_LIMIT:
        EX DE,HL
        LD HL,$1972
        LD BC,$1977

; Select the position band and copy its associated parameter byte.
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

; Write control value $08 to port $03
PULSE_OUTPUT_PORT_03:
        LD A,$08
        OUT ($03),A
        RET

; Advance the two-byte feedback state eight times and derive a movement selector.
ROTATE_PLAYER_STATUS_FIELD:
        LD HL,$2013
        LD B,$08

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

CLAMP_ENTITY_DIRECTION_FIRST_LIMIT:
        CP $18
        JP NC, CLAMP_ENTITY_DIRECTION_SECOND_LIMIT
        LD B,$02

CLAMP_ENTITY_DIRECTION_SECOND_LIMIT:
        DEC HL
        LD A,(HL)
        CP $38
        JP C, CLAMP_ENTITY_DIRECTION_THIRD_LIMIT
        LD B,$04

CLAMP_ENTITY_DIRECTION_THIRD_LIMIT:
        CP $10
        JP NC, WRITE_CLAMPED_DIRECTION_BITS
        LD B,$08

; Replace the low direction nibble while retaining the high status bits.
WRITE_CLAMPED_DIRECTION_BITS:
        DEC HL
        LD A,(HL)
        AND $F0
        OR B
        LD (HL),A
        RET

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
        LD HL,ENTITY_RELATIVE_POSITION_CLASSIFIER

; Scan three-byte response records until the coordinate meets a threshold.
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

ACCUMULATE_STATE_POSITION_WITH_CARRY:
        PUSH HL
        ADD HL,DE
        JP NC, COMPLETE_STATE_POSITION_SUM
        EX (SP),HL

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

; Set the round restart countdown to thirty ticks.
SET_ROUND_RESET_DELAY:
        LD A,$1E
        LD ($2025),A
        RET

; Clear round flags and defer script continuation while an entity remains active.
CLEAR_ACTIVE_ROUND_FLAGS:
        XOR A
        LD ($2057),A
        LD ($2058),A
        LD ($2027),A
        CALL SCAN_ENTITY_RECORD_STATUS
        JP M, SET_ROUND_RESET_DELAY
        JP RESTORE_SCRIPT_CONTINUATION

; Walk 11-byte entity records and test sign/status
SCAN_ENTITY_RECORD_STATUS:
        LD HL,$2086
        LD DE,$000B

ADVANCE_ENTITY_STATUS_RECORD:
        ADD HL,DE
        LD A,(HL)
        AND A
        RET M
        LD A,L
        CP $B2
        JP NZ, ADVANCE_ENTITY_STATUS_RECORD
        RET

; Select state-dependent data table from RAM $2055
SELECT_STATUS_MESSAGE_PARAMETERS:
        LD HL,$2055
        LD A,(HL)
        AND A
        LD DE,$205E
        JP NZ, INCREMENT_GAME_STATE_COUNTER
        LD DE,$2070

INCREMENT_GAME_STATE_COUNTER:
        INC HL
        INC (HL)
        LD C,(HL)
        LD B,$00
        LD HL,GAME_STATE_FLAG_PATTERNS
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

; Merge the selected state flags and jump through the native state vector.
DISPATCH_GAME_STATE_VIA_TABLE:
        OR (HL)
        LD (HL),A
        LD HL,GAME_STATE_VECTOR_BIAS
        ADD HL,BC
        ADD HL,BC
        LD A,(HL)
        INC HL
        LD H,(HL)
        LD L,A
        JP (HL)

; Calculate the message destination and select a four-glyph impact caption.
GAME_STATE_DISPATCH_TARGET:
        LD A,$0F
        LD ($2024),A
        CALL SCALE_FRAME_WORD_TO_VIDEO_PAGE
        SUB $04
        CP $25
        JP NC, STORE_SELECTED_STATE_POINTER
        ADD A,$07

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

; State-specific event handler.
GAME_STATE_ALTERNATE:
        LD HL,SOUND_SEQUENCE_03
        LD A,($2055)
        AND A
        JP Z, UPDATE_SELECTED_GAME_STATE
        LD HL,SOUND_SEQUENCE_04

; Branch target: choose state-dependent display/data block.
UPDATE_SELECTED_GAME_STATE:
        CALL $1C82
        LD A,$0A
        LD ($2024),A
        LD HL,($204E)
        EX DE,HL
        LD A,$0F
        JP DRAW_INDEXED_CHARACTER

; Third native state destination.
GAME_STATE_ALT_2:
        LD A,$0F
        LD ($2024),A
        LD HL,($204E)
        EX DE,HL
        LD A,$10
        JP DRAW_INDEXED_CHARACTER

; Restore script pointer from RAM $200F.
RESTORE_SCRIPT_CONTINUATION:
        XOR A
        LD ($2023),A
        LD HL,($200F)
        LD (BH_SCRIPT_PC_RAM),HL
        RET

; Advance the saved bytecode pointer one byte.
ADVANCE_SCRIPT_POINTER:
        LD HL,(BH_SCRIPT_PC_RAM)
        INC HL
        LD (BH_SCRIPT_PC_RAM),HL
        RET

; Reset game flags and install game script root.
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
        LD HL,SOUND_SEQUENCE_05
        JP INSTALL_SOUND_SEQUENCE_POINTER

; Set game state RAM $2008.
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
        DW WORD_SET_SOUND_SEQUENCE_POINTER ; opcode $10 -> $1C7F
; Coordinate thresholds are consumed sequentially by
; ACCESS_GAME_PARAMETER_RECORD at $1339; comparisons select a table slot.
ENTITY_COORDINATE_THRESHOLDS:
        DB $A0 ; threshold 0
        DB $80 ; threshold 1
        DB $60 ; threshold 2
        DB $30 ; threshold 3
        DB $0E ; threshold 4

; Auxiliary entity position limits indexed by coordinate band.
AUXILIARY_ENTITY_POSITION_LIMITS:
        DB $74,$74,$78,$78  ; $1978-$197B

; Flags indexed by game state.
GAME_STATE_FLAG_PATTERNS:
        DB $7A  ; state index 0
        DB $B0  ; state index 1
        DB $C0  ; state index 2
        DB $D0  ; state index 3
        DB $D1  ; state index 4

; Ascending action thresholds; final threshold shared below.
ENTITY_ACTION_CLASS_LIMITS:
        DB $58,$71,$8F,$A8

; Descending action thresholds.
ENTITY_ACTION_SECONDARY_LIMITS:
        DB $FF,$80,$50

; Position correction table (indexed from base + 1).
ENTITY_ACTION_ADJUSTMENT_LOOKUP_BASE:
ENTITY_ACTION_LOW_COORDINATE_THRESHOLD:
        DB $0E
ENTITY_ACTION_HIGH_RANGE_OFFSET:
        DB $9E

; Screen clear destinations; first word also supplies two action corrections.
SECOND_ENTITY_SCREEN_CLEAR_DESTINATIONS:
        DW $2E5E   ; selection 1, video RAM
        DW $2A0D   ; selection 2, video RAM
        DW $300C   ; selection 3, video RAM

; Matching four-target screen-clear table for UPDATE_FIRST_ACTIVE_ENTITY.
FIRST_ENTITY_SCREEN_CLEAR_DESTINATIONS:
        DW $380B   ; selection 1, video RAM
        DW $2A12   ; selection 2, video RAM
        DW $3013   ; selection 3, video RAM
        DW $3814   ; selection 4, video RAM

; Secondary sprite offset pairs: row offset, byte-column offset.
; Index 5 disables the secondary sprite.
FIRST_PLAYER_SECONDARY_SPRITE_OFFSETS:
        DW $0015 ; indexed state 0
        DW $0012 ; indexed state 1
        DW $0011 ; indexed state 2
        DW $000F ; indexed state 3
        DW $000E ; indexed state 4
        DW $0000 ; indexed state 5

; Secondary sprite offsets for the opposite-facing player.
SECOND_PLAYER_SECONDARY_SPRITE_OFFSETS:
        DW $0115 ; indexed state 0
        DW $0112 ; indexed state 1
        DW $0011 ; indexed state 2
        DW $000F ; indexed state 3
        DW $010E ; indexed state 4
        DW $0000 ; indexed state 5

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
; Hit reaction: four bytes per action (E, D, C, B).
PLAYER_1_HIT_REACTION_RECORDS:
        DB $06,$06,$1A,$15 ; action 1: E,D,C,B fields
        DB $06,$FE,$1A,$04 ; action 2: E,D,C,B fields
        DB $06,$00,$1A,$09 ; action 3: E,D,C,B fields
        DB $06,$FA,$1A,$FE ; action 4: E,D,C,B fields
        DB $06,$04,$1A,$11 ; action 5: E,D,C,B fields
        DB $06,$FC,$1A,$02 ; action 6: E,D,C,B fields
        DB $06,$02,$1A,$0E ; action 7: E,D,C,B fields

PLAYER_2_HIT_REACTION_RECORDS:
        DB $FA,$06,$FC,$15 ; action 1: E,D,C,B fields
        DB $FA,$FE,$FC,$04 ; action 2: E,D,C,B fields
        DB $FA,$00,$FC,$09 ; action 3: E,D,C,B fields
        DB $FA,$FA,$FC,$FE ; action 4: E,D,C,B fields
        DB $FA,$04,$FC,$11 ; action 5: E,D,C,B fields
        DB $FA,$FC,$FC,$02 ; action 6: E,D,C,B fields
        DB $FA,$02,$FC,$0E ; action 7: E,D,C,B fields

; Cactus overlays: bitmap pointer and video destination.

EVENT_RENDER_CONFIG_SECOND:
        DW BITMAP_CACTUS_TALL,$380B ; image source + video destination, event 1
        DW BITMAP_CACTUS_MEDIUM,$300C ; image source + video destination, event 2
        DW BITMAP_CACTUS_SHORT,$2A0D ; image source + video destination, event 3

EVENT_RENDER_CONFIG_FIRST:
        DW BITMAP_CACTUS_TALL,$3814 ; image source + video destination, event 1
        DW BITMAP_CACTUS_MEDIUM,$3013 ; image source + video destination, event 2
        DW BITMAP_CACTUS_SHORT,$2A12 ; image source + video destination, event 3

; Two initial bytes before the state-vector dispatch base at $1A22.
EVENT_RENDER_CONFIG_TAIL:
        DB $08,$09 ; ROM $1A20-$1A21

; This two-byte bias precedes the state-one vector. State index 1 is
; dispatched at $1A24, after the table-base adjustment.
GAME_STATE_VECTOR_BIAS:
        DB $0A ; $1A22, first byte used by biased vector base

; UPDATE_SCORE_DISPLAY_FROM_STATE reads this original score fallback value
; through HL=$1A23 when the score-table cursor is exhausted.
SCORE_FALLBACK_VALUE:
        DB $09 ; $1A23, second byte of biased vector base

; $18B2 uses GAME_STATE_VECTOR_BIAS + 2*state to select the vectors.
GAME_STATE_JUMP_TABLE:
        DW GAME_STATE_DISPATCH_TARGET ; state 1, ROM $1A24
        DW GAME_STATE_ALTERNATE ; state 2, ROM $1A26
        DW GAME_STATE_ALT_2 ; state 3, ROM $1A28
        DW WORD_RETURN_NATIVE ; state 4, ROM $1A2A
; READ_GAME_STATE_PARAMETER compares B and C with each two-byte key
; and uses the matching offset in one of two parallel adjustment tables.
GAME_ACTION_KEY_PAIRS:
        DB $00,$00 ; case 0 = (B,C)
        DB $00,$01 ; case 1 = (B,C)
        DB $01,$00 ; case 2 = (B,C)
        DB $01,$01 ; case 3 = (B,C)
        DB $01,$02 ; case 4 = (B,C)
        DB $02,$01 ; case 5 = (B,C)
        DB $02,$02 ; case 6 = (B,C)
        DB $02,$03 ; case 7 = (B,C)
        DB $03,$02 ; case 8 = (B,C)
        DB $03,$03 ; case 9 = (B,C)
        DB $03,$04 ; case 10 = (B,C)
        DB $04,$03 ; case 11 = (B,C)
        DB $04,$04 ; case 12 = (B,C)

; One signed delta byte per GAME_ACTION_KEY_PAIRS entry.
FIRST_ENTITY_ACTION_ADJUSTMENTS:
        DB $00 ; case 0, delta 0
        DB $02 ; case 1, delta 2
        DB $FE ; case 2, delta -2
        DB $00 ; case 3, delta 0
        DB $02 ; case 4, delta 2
        DB $FE ; case 5, delta -2
        DB $00 ; case 6, delta 0
        DB $01 ; case 7, delta 1
        DB $FF ; case 8, delta -1
        DB $00 ; case 9, delta 0
        DB $01 ; case 10, delta 1
        DB $FF ; case 11, delta -1
        DB $00 ; case 12, delta 0

; One signed delta byte per GAME_ACTION_KEY_PAIRS entry.
SECOND_ENTITY_ACTION_ADJUSTMENTS:
        DB $00 ; case 0, delta 0
        DB $FE ; case 1, delta -2
        DB $02 ; case 2, delta 2
        DB $00 ; case 3, delta 0
        DB $06 ; case 4, delta 6
        DB $FA ; case 5, delta -6
        DB $00 ; case 6, delta 0
        DB $FF ; case 7, delta -1
        DB $01 ; case 8, delta 1
        DB $00 ; case 9, delta 0
        DB $FF ; case 10, delta -1
        DB $01 ; case 11, delta 1
        DB $00 ; case 12, delta 0

; Five (lower, upper) pairs consumed by APPLY_ENTITY_DELTA_WITH_LOOKUP.
FIRST_ENTITY_POSITION_BOUNDS:
        DB $01,$40 ; boundary 0
        DB $03,$42 ; boundary 1
        DB $05,$44 ; boundary 2
        DB $06,$45 ; boundary 3
        DB $07,$46 ; boundary 4

; Five (lower, upper) pairs consumed by APPLY_ENTITY_DELTA_WITH_LOOKUP.
SECOND_ENTITY_POSITION_BOUNDS:
        DB $A8,$E8 ; boundary 0
        DB $AA,$E8 ; boundary 1
        DB $AC,$E8 ; boundary 2
        DB $AD,$E8 ; boundary 3
        DB $AE,$E8 ; boundary 4

; Three paired movement/presentation selectors preceding the classifier.
ENTITY_MOVEMENT_SELECTOR_PAIRS:
        DB $05,$02 ; pair 0
        DB $05,$06 ; pair 1
        DB $09,$06 ; pair 2

; CALCULATE_PLAYER_POSITION_DELTA scans triples: two response bytes then
; an unsigned threshold. It compares the threshold at +2 and advances
; three bytes per unsuccessful comparison, with a two-byte fallback tail.
ENTITY_RELATIVE_POSITION_CLASSIFIER:
        DB $01,$0A,$19 ; threshold $19
        DB $01,$04,$17 ; threshold $17
        DB $05,$06,$15 ; threshold $15
        DB $07,$02,$13 ; threshold $13
        DB $03,$03,$11 ; threshold $11
        DB $02,$07,$0F ; threshold $0F
        DB $06,$05,$01 ; threshold $01

ENTITY_RELATIVE_POSITION_DEFAULT:
        DB $04,$01 ; final response bytes

; Opening and attract-mode script.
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

; Player selection and game-start script.
SCRIPT_1AE7:

        DB BH_CMD_RESET_NATIVE_STATE     ; $1AE7 reset native state

        DB BH_CMD_NATIVE_TRANSFER        ; $1AE8 transfer to native routine
        DW $1C95            ; native destination

        DB BH_CMD_RESET_NATIVE_STATE     ; $1AEB reset native state

        DB BH_CMD_SET_SOUND_SEQUENCE_POINTER    ; $1AEC conditionally install sound sequence pointer
        DW SOUND_SEQUENCE_01            ; sound sequence start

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

WORD_DRAW_INDEXED_GLYPH:
; OPCODE $02 | 3 inline payload bytes | Inline glyph index and 16-bit destination; draw via encoded character renderer
        LD A,(DE)
        INC DE
        CALL FETCH_SCRIPT_WORD
        EX DE,HL

; Select encoded glyph and call drawing path.
DRAW_INDEXED_CHARACTER:
        LD C,A
        LD HL,GAME_MESSAGE_STREAM

; Count high-bit message markers until the requested one-based index is reached.
GLYPH_STREAM_SCAN_LOOP:
        LD A,(HL)
        INC HL
        AND A
        JP P, GLYPH_STREAM_SCAN_LOOP
        DEC C
        JP NZ, GLYPH_STREAM_SCAN_LOOP
        AND $7F
        JP DISPLAY_ENCODED_TEXT

WORD_SET_STATE_BYTE:
; OPCODE $03 | 1 inline payload byte | Store inline byte in RAM $2023; advance RAM script PC $2006
        EX DE,HL
        LD A,(HL)
        LD ($2023),A
        INC HL
        LD (BH_SCRIPT_PC_RAM),HL

WORD_RETURN_NATIVE:
; Opcode $01: return through native stack.
        RET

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

WORD_JUMP_SCRIPT:
; OPCODE $05 | 2 inline payload bytes | Replace RAM script PC $2006 with inline 16-bit destination
        EX DE,HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        EX DE,HL
        LD (BH_SCRIPT_PC_RAM),HL
        RET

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

WORD_CHECK_EVENT:
; OPCODE $07 | 0 inline payload bytes | Combine event bytes $200D/$200E and store state in RAM $2047
        LD HL,$200D
        LD A,(HL)
        INC HL
        OR (HL)
        CP $04
        JP P, STORE_EVENT_STATUS_AND_PREPARE_DISPLAY
        XOR A

; Draw the covered wagon and the cactus overlays selected by both event counters.
STORE_EVENT_STATUS_AND_PREPARE_DISPLAY:
        LD ($2047),A
        LD HL,BITMAP_COVERED_WAGON
        LD DE,$3A0D
        CALL LOAD_COPY_COUNT_FROM_STREAM
        LD HL,EVENT_RENDER_CONFIG_FIRST
        LD A,($200D)
        CALL LIMIT_EVENT_CODE_TO_THREE
        LD HL,EVENT_RENDER_CONFIG_SECOND
        LD A,($200E)

; Reduce nonzero event value to at most $03
LIMIT_EVENT_CODE_TO_THREE:
        AND A
        RET Z
        CP $03
        JP M, LOOKUP_EVENT_DISPLAY_PARAMETER
        LD A,$03

; Copy each selected bitmap to its stored video destination.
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

; Read raster width into C and height into B; advance source past header
LOAD_COPY_COUNT_FROM_STREAM:
        LD C,(HL)
        INC HL
        LD B,(HL)
        INC HL
        EX DE,HL

; Copy C bytes per row for B rows; destination stride is $20
COPY_COUNTED_BYTES:
        PUSH BC
        PUSH HL

; Copy one raster row, then advance to the next video row.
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

WORD_COPY_FIVE_BYTES:
; OPCODE $09 | 7 inline payload bytes | Read destination word and copy five inline bytes to RAM
        EX DE,HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        LD C,$05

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

COMPLETE_SCRIPT_CONDITION_FALLTHROUGH:
        LD (BH_SCRIPT_PC_RAM),HL
        RET

WORD_RENDER_2:
; OPCODE $0C | 0 inline payload bytes | Configure native copy/render operation for screen state
        LD HL,$3A0D
        LD DE,$20BD
        LD BC,$2406
        JP COPY_COUNTED_BYTES

WORD_NATIVE_TRANSFER:
; OPCODE $0F | 2 inline payload bytes | Fetch inline native entry address and JP (HL)
        CALL FETCH_SCRIPT_WORD
        JP (HL)

WORD_SET_SOUND_SEQUENCE_POINTER:
; OPCODE $10 | 2 inline payload bytes | Conditionally install an interrupt-driven sound sequence pointer in RAM $2000
        CALL FETCH_SCRIPT_WORD
        LD A,($200A)
        AND A
        RET Z

; Install HL as the next timed sound-sequence pointer in RAM $2000
INSTALL_SOUND_SEQUENCE_POINTER:
        LD ($2000),HL
        RET

; Read little-endian inline script address and update $2006.
FETCH_SCRIPT_WORD:
        EX DE,HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        LD (BH_SCRIPT_PC_RAM),HL
        EX DE,HL
        RET

; Select the player-selection messages from game status and controller inputs.
SCRIPT_NATIVE_TRANSFER_1C95:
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
        LD HL,CONTROLLER_DIRECTION_TABLE_A
        ADD HL,BC
        LD C,(HL)

SET_SELECTION_DISPLAY_DESTINATION:
        LD DE,$2800
        LD DE,$2800

; Draw each selected message and advance the destination by $0200.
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

CHECK_REMAINING_MESSAGE_BITS:
        JP NZ, DRAW_SELECTED_MESSAGE_BITS

; Service the watchdog and wait for a player-selection button.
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
        LD HL,CONTROLLER_DIRECTION_TABLE_B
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
; Twelve indexed direction/action selectors for gameplay setup $1C95.
        DB $2B ; selector 0
        DB $05 ; selector 1
        DB $08 ; selector 2
        DB $08 ; selector 3
        DB $05 ; selector 4
        DB $05 ; selector 5
        DB $33 ; selector 6
        DB $05 ; selector 7
        DB $05 ; selector 8
        DB $05 ; selector 9
        DB $2B ; selector 10
        DB $05 ; selector 11

; Alternate eight-choice direction table indexed from the same native code.
CONTROLLER_DIRECTION_TABLE_B:
        DB $01 ; selector 0
        DB $02 ; selector 1
        DB $01 ; selector 2
        DB $01 ; selector 3
        DB $02 ; selector 4
        DB $04 ; selector 5
        DB $02 ; selector 6
        DB $02 ; selector 7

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

WORD_CHECK_STATUS:
; OPCODE $0E | 0 inline payload bytes | Test game status RAM $2012; native branch to $16D1
        LD A,($2012)
        AND A
        JP NZ, RESTART_GAME_SCRIPT_ROOT
        RET

; Sound settings: port $05 value, port $06 value.
SOUND_PORT_PAIR_TABLE:
        DB $00,$00 ; sound index $00, ports $05/$06
        DB $3F,$13 ; sound index $01, ports $05/$06
        DB $1D,$16 ; sound index $02, ports $05/$06
        DB $33,$18 ; sound index $03, ports $05/$06
        DB $3F,$1A ; sound index $04, ports $05/$06
        DB $05,$1D ; sound index $05, ports $05/$06
        DB $01,$1F ; sound index $06, ports $05/$06
        DB $39,$20 ; sound index $07, ports $05/$06
        DB $27,$22 ; sound index $08, ports $05/$06
        DB $11,$24 ; sound index $09, ports $05/$06
        DB $35,$25 ; sound index $0A, ports $05/$06
        DB $13,$27 ; sound index $0B, ports $05/$06
        DB $2B,$28 ; sound index $0C, ports $05/$06
        DB $3F,$29 ; sound index $0D, ports $05/$06
        DB $0F,$2B ; sound index $0E, ports $05/$06
        DB $19,$2C ; sound index $0F, ports $05/$06
        DB $1F,$2D ; sound index $10, ports $05/$06
        DB $21,$2E ; sound index $11, ports $05/$06
        DB $21,$2F ; sound index $12, ports $05/$06
        DB $1D,$30 ; sound index $13, ports $05/$06
        DB $15,$31 ; sound index $14, ports $05/$06
        DB $09,$32 ; sound index $15, ports $05/$06
        DB $3B,$32 ; sound index $16, ports $05/$06
        DB $29,$33 ; sound index $17, ports $05/$06
        DB $17,$34 ; sound index $18, ports $05/$06
        DB $3F,$34 ; sound index $19, ports $05/$06
        DB $27,$35 ; sound index $1A, ports $05/$06
        DB $0D,$36 ; sound index $1B, ports $05/$06
        DB $31,$36 ; sound index $1C, ports $05/$06
        DB $11,$37 ; sound index $1D, ports $05/$06
        DB $31,$37 ; sound index $1E, ports $05/$06
        DB $0F,$38 ; sound index $1F, ports $05/$06
        DB $2B,$38 ; sound index $20, ports $05/$06
        DB $05,$39 ; sound index $21, ports $05/$06
        DB $1D,$39 ; sound index $22, ports $05/$06
        DB $35,$39 ; sound index $23, ports $05/$06
        DB $0B,$3A ; sound index $24, ports $05/$06
        DB $21,$3A ; sound index $25, ports $05/$06

; Sound streams: repeat/hold flag, duration/index pairs, zero terminator.

SOUND_SEQUENCE_01:
        DB $84 ; $1D9C set hold/repeat count 4
        DB $06,$14 ; $1D9D duration, sound index
        DB $02,$12 ; $1D9F duration, sound index
        DB $03,$11 ; $1DA1 duration, sound index
        DB $01,$0F ; $1DA3 duration, sound index
        DB $0A,$11 ; $1DA5 duration, sound index
        DB $01,$08 ; $1DA7 duration, sound index
        DB $01,$08 ; $1DA9 duration, sound index
        DB $04,$0D ; $1DAB duration, sound index
        DB $01,$0D ; $1DAD duration, sound index
        DB $01,$0D ; $1DAF duration, sound index
        DB $03,$0D ; $1DB1 duration, sound index
        DB $01,$0C ; $1DB3 duration, sound index
        DB $02,$0D ; $1DB5 duration, sound index
        DB $0A,$0F ; $1DB7 duration, sound index
        DB $00 ; $1DB9 stop sequence

SOUND_SEQUENCE_02:
        DB $84 ; $1DBA set hold/repeat count 4
        DB $01,$15 ; $1DBB duration, sound index
        DB $02,$00 ; $1DBD duration, sound index
        DB $02,$0E ; $1DBF duration, sound index
        DB $01,$11 ; $1DC1 duration, sound index
        DB $03,$10 ; $1DC3 duration, sound index
        DB $03,$0C ; $1DC5 duration, sound index
        DB $00 ; $1DC7 stop sequence

SOUND_SEQUENCE_03:
        DB $84 ; $1DC8 set hold/repeat count 4
        DB $04,$0F ; $1DC9 duration, sound index
        DB $03,$0F ; $1DCB duration, sound index
        DB $01,$0F ; $1DCD duration, sound index
        DB $04,$0F ; $1DCF duration, sound index
        DB $03,$12 ; $1DD1 duration, sound index
        DB $01,$11 ; $1DD3 duration, sound index
        DB $03,$11 ; $1DD5 duration, sound index
        DB $01,$0F ; $1DD7 duration, sound index
        DB $03,$0F ; $1DD9 duration, sound index
        DB $01,$0E ; $1DDB duration, sound index
        DB $08,$0F ; $1DDD duration, sound index
        DB $00 ; $1DDF stop sequence

SOUND_SEQUENCE_04:
        DB $84 ; $1DE0 set hold/repeat count 4
        DB $02,$08 ; $1DE1 duration, sound index
        DB $01,$0D ; $1DE3 duration, sound index
        DB $01,$0D ; $1DE5 duration, sound index
        DB $02,$11 ; $1DE7 duration, sound index
        DB $0A,$14 ; $1DE9 duration, sound index
        DB $01,$14 ; $1DEB duration, sound index
        DB $01,$14 ; $1DED duration, sound index
        DB $02,$11 ; $1DEF duration, sound index
        DB $02,$0D ; $1DF1 duration, sound index
        DB $0A,$11 ; $1DF3 duration, sound index
        DB $00 ; $1DF5 stop sequence

SOUND_SEQUENCE_05:
        DB $86 ; $1DF6 set hold/repeat count 6
        DB $03,$0A ; $1DF7 duration, sound index
        DB $01,$0A ; $1DF9 duration, sound index
        DB $06,$0F ; $1DFB duration, sound index
        DB $03,$0A ; $1DFD duration, sound index
        DB $01,$0F ; $1DFF duration, sound index
        DB $06,$13 ; $1E01 duration, sound index
        DB $03,$0A ; $1E03 duration, sound index
        DB $01,$0F ; $1E05 duration, sound index
        DB $02,$13 ; $1E07 duration, sound index
        DB $03,$0A ; $1E09 duration, sound index
        DB $01,$0F ; $1E0B duration, sound index
        DB $02,$13 ; $1E0D duration, sound index
        DB $03,$0A ; $1E0F duration, sound index
        DB $01,$0F ; $1E11 duration, sound index
        DB $06,$13 ; $1E13 duration, sound index
        DB $03,$0F ; $1E15 duration, sound index
        DB $01,$13 ; $1E17 duration, sound index
        DB $04,$16 ; $1E19 duration, sound index
        DB $02,$13 ; $1E1B duration, sound index
        DB $02,$0F ; $1E1D duration, sound index
        DB $06,$0A ; $1E1F duration, sound index
        DB $03,$0A ; $1E21 duration, sound index
        DB $01,$0A ; $1E23 duration, sound index
        DB $06,$0F ; $1E25 duration, sound index
        DB $00 ; $1E27 stop sequence

; Encoded 38-byte comic hit words rendered by the text-glyph routine.
; '@' is the blank glyph; '[' is an encoded punctuation/impact glyph.
IMPACT_CAPTION_GLYPHS:
        DB "@@@@@@UGH[POW[ZAP[WAM[BAM[THUDUMF[ARG["

; Messages: high-bit glyph count, spacing controls, encoded glyphs.
; @ = space, [ = exclamation, $5C = wedge. Controls skip $30 minus value columns.
GAME_MESSAGE_STREAM:

; Message 01
MESSAGE_TO_START_GAME:
        DB $8D,$27,"TO@START@GAME"

; Message 02
MESSAGE_PRESS_ONE_PLAYER_BUTTON:
        DB $95,$2B,"PRESS@1@PLAYER@BUTTON"

; Message 03
MESSAGE_PRESS_ONE_OR_TWO_BUTTON:
        DB $9A,$2D,"PRESS@1@OR@2@PLAYER@BUTTON"

; Message 04
MESSAGE_INSERT_ONE_MORE_COIN:
        DB $92,$29,"INSERT@1@MORE@COIN"

; Message 05
MESSAGE_INSERT_TWO_MORE_COINS:
        DB $93,$2A,"INSERT@2@MORE@COINS"

; Message 06
MESSAGE_TWO_PLAYER_GAME:
        DB $93,$2A,"FOR@TWO@PLAYER@GAME"

; Message 07: Count 9; the renderer skips the next
; high-bit marker and uses the following record's spacing and blank glyphs.
MESSAGE_BLANK_ROW_MARKER:
        DB $89

; Message 08
MESSAGE_BLANK_ROW:
        DB $89,$24,"@@@@@@@@@"

; Message 09
MESSAGE_BOOT_HILL_TITLE:
        DB $89,$25,"BOOT@HILL"

; Message 10
MESSAGE_INSERT_COIN:
        DB $8B,$26,"INSERT@COIN@"

; Message 11
MESSAGE_GET_READY:
        DB $89,$24,"GET@READY"

; Message 12
MESSAGE_DRAW:
        DB $89,$24,"@@DRAW[@@"

; Message 13: Twelve $5C glyphs; $20 skips 16 columns.
MESSAGE_DRAW_SEPARATOR:
        DB $8C,$5C,$5C,$5C,$5C,$5C,$5C,$20,$5C,$5C,$5C,$5C,$5C,$5C

; Message 14
MESSAGE_GAME_OVER:
        DB $89,$24,"GAME@OVER"

; Message 15: Seven glyphs; $13 skips 29 columns.
MESSAGE_SHOT_ME:
        DB $87,"SHOT",$13,"ME["

; Message 16
MESSAGE_SHOT_SPACER:
        DB $87,"@@@@",$13,"@@@"

; Message 17: $27 skips 9 and $1D skips 19 columns.
MESSAGE_TWO_PLAYER_OR_SINGLE:
        DB $9A,$27,"TWO@PLAYER@OR",$1D,"SINGLE@PLAYER"

; Message 18: $2A skips 6 and $28 skips 8 columns.
MESSAGE_PLAYER_HANDLES_INSTRUCTIONS:
        DB $B2,$2A,"USE@PLAYER@1@HANDLES",$28,"COMPUTER@CONTROLS@OTHER@COWBOY"

; Message 19
MESSAGE_BETTER_COWBOY_WINS:
        DB $99,$2D,"MAY@THE@BETTER@COWBOY@WIN",$00

; Erased ROM fill.
ROM_ERASED_FILL:
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FA2 erased fill
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FAE erased fill
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FBA erased fill
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FC6 erased fill
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FD2 erased fill
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FDE erased fill
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FEA erased fill
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $1FF6 erased fill
