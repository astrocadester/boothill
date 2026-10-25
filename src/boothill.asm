; Original boothill Intel 8080 ROM, source reconstructed from original bytes.
; Native instruction mnemonics are executable; uncertain regions retain DB.
; Original byte offsets are preserved; zmac v1.3 must rebuild exactly.

        ORG $0000
; Device romh.cpu, SHA1 e59a26c2f2fc67ab24301e22d2e3f33043acdf72
NATIVE_0000:
        NOP  ; ROM $0000: 00
        NOP  ; ROM $0001: 00
        XOR A  ; ROM $0002: AF
        OUT ($03),A  ; ROM $0003: D3 03
        JP $0017  ; ROM $0005: C3 17 00
NATIVE_0008:
        PUSH AF  ; ROM $0008: F5
        PUSH BC  ; ROM $0009: C5
        PUSH DE  ; ROM $000A: D5
        PUSH HL  ; ROM $000B: E5
        JP $0E9A  ; ROM $000C: C3 9A 0E
        DB $00 ; ROM $000F unclassified
NATIVE_0010:
        PUSH AF  ; ROM $0010: F5
        PUSH BC  ; ROM $0011: C5
        PUSH DE  ; ROM $0012: D5
        PUSH HL  ; ROM $0013: E5
        JP $0EB0  ; ROM $0014: C3 B0 0E
NATIVE_0017:
        IN A,($02)  ; ROM $0017: DB 02
        AND $10  ; ROM $0019: E6 10
        JP Z,$0F62  ; ROM $001B: CA 62 0F
        LD B,$01  ; ROM $001E: 06 01
        LD DE,$0000  ; ROM $0020: 11 00 00
NATIVE_0023:
        LD HL,$2000  ; ROM $0023: 21 00 20
NATIVE_0026:
        OUT ($04),A  ; ROM $0026: D3 04
        LD (HL),B  ; ROM $0028: 70
        LD A,(HL)  ; ROM $0029: 7E
        XOR B  ; ROM $002A: A8
        JP Z,$003D  ; ROM $002B: CA 3D 00
        LD C,A  ; ROM $002E: 4F
        LD A,L  ; ROM $002F: 7D
        AND $01  ; ROM $0030: E6 01
        LD A,C  ; ROM $0032: 79
        JP NZ,$003B  ; ROM $0033: C2 3B 00
        OR D  ; ROM $0036: B2
        LD D,A  ; ROM $0037: 57
        JP $003D  ; ROM $0038: C3 3D 00
NATIVE_003B:
        OR E  ; ROM $003B: B3
        LD E,A  ; ROM $003C: 5F
NATIVE_003D:
        INC HL  ; ROM $003D: 23
        LD A,H  ; ROM $003E: 7C
        CP $40  ; ROM $003F: FE 40
        JP NZ,$0026  ; ROM $0041: C2 26 00
NATIVE_0044:
        OUT ($04),A  ; ROM $0044: D3 04
        DEC HL  ; ROM $0046: 2B
        LD A,H  ; ROM $0047: 7C
        CP $1F  ; ROM $0048: FE 1F
        JP Z,$007A  ; ROM $004A: CA 7A 00
        LD A,(HL)  ; ROM $004D: 7E
        XOR B  ; ROM $004E: A8
        JP Z,$0061  ; ROM $004F: CA 61 00
        LD C,A  ; ROM $0052: 4F
        LD A,L  ; ROM $0053: 7D
        AND $01  ; ROM $0054: E6 01
        LD A,C  ; ROM $0056: 79
        JP NZ,$005F  ; ROM $0057: C2 5F 00
        OR D  ; ROM $005A: B2
        LD D,A  ; ROM $005B: 57
        JP $0061  ; ROM $005C: C3 61 00
NATIVE_005F:
        OR E  ; ROM $005F: B3
        LD E,A  ; ROM $0060: 5F
NATIVE_0061:
        LD A,B  ; ROM $0061: 78
        CPL  ; ROM $0062: 2F
        LD (HL),A  ; ROM $0063: 77
        XOR (HL)  ; ROM $0064: AE
        JP Z,$0044  ; ROM $0065: CA 44 00
        LD C,A  ; ROM $0068: 4F
        LD A,L  ; ROM $0069: 7D
        AND $01  ; ROM $006A: E6 01
        LD A,C  ; ROM $006C: 79
        JP NZ,$0075  ; ROM $006D: C2 75 00
        OR D  ; ROM $0070: B2
        LD D,A  ; ROM $0071: 57
        JP $0077  ; ROM $0072: C3 77 00
NATIVE_0075:
        OR E  ; ROM $0075: B3
        LD E,A  ; ROM $0076: 5F
NATIVE_0077:
        JP $0044  ; ROM $0077: C3 44 00
NATIVE_007A:
        OUT ($04),A  ; ROM $007A: D3 04
        INC HL  ; ROM $007C: 23
        LD A,H  ; ROM $007D: 7C
        CP $40  ; ROM $007E: FE 40
        JP Z,$009D  ; ROM $0080: CA 9D 00
        LD A,B  ; ROM $0083: 78
        CPL  ; ROM $0084: 2F
        XOR (HL)  ; ROM $0085: AE
        JP Z,$0098  ; ROM $0086: CA 98 00
        LD C,A  ; ROM $0089: 4F
        LD A,L  ; ROM $008A: 7D
        AND $01  ; ROM $008B: E6 01
        LD A,C  ; ROM $008D: 79
        JP NZ,$0096  ; ROM $008E: C2 96 00
        OR D  ; ROM $0091: B2
        LD D,A  ; ROM $0092: 57
        JP $0098  ; ROM $0093: C3 98 00
NATIVE_0096:
        OR E  ; ROM $0096: B3
        LD E,A  ; ROM $0097: 5F
NATIVE_0098:
        XOR A  ; ROM $0098: AF
        LD (HL),A  ; ROM $0099: 77
        JP $007A  ; ROM $009A: C3 7A 00
NATIVE_009D:
        LD A,B  ; ROM $009D: 78
        RLCA  ; ROM $009E: 07
        LD B,A  ; ROM $009F: 47
        JP NC,$0023  ; ROM $00A0: D2 23 00
        LD A,D  ; ROM $00A3: 7A
        OR E  ; ROM $00A4: B3
        JP Z,$00CC  ; ROM $00A5: CA CC 00
        EX DE,HL  ; ROM $00A8: EB
        LD SP,HL  ; ROM $00A9: F9
        LD DE,$2000  ; ROM $00AA: 11 00 20
        LD B,$00  ; ROM $00AD: 06 00
NATIVE_00AF:
        LD HL,$0000  ; ROM $00AF: 21 00 00
        ADD HL,SP  ; ROM $00B2: 39
        LD C,$10  ; ROM $00B3: 0E 10
NATIVE_00B5:
        XOR A  ; ROM $00B5: AF
        ADD HL,HL  ; ROM $00B6: 29
        JP C,$00BB  ; ROM $00B7: DA BB 00
        CPL  ; ROM $00BA: 2F
NATIVE_00BB:
        LD (DE),A  ; ROM $00BB: 12
        INC DE  ; ROM $00BC: 13
        LD A,$08  ; ROM $00BD: 3E 08
        LD (DE),A  ; ROM $00BF: 12
        INC DE  ; ROM $00C0: 13
        DEC C  ; ROM $00C1: 0D
        JP NZ,$00B5  ; ROM $00C2: C2 B5 00
        DEC B  ; ROM $00C5: 05
        JP NZ,$00AF  ; ROM $00C6: C2 AF 00
        JP $011A  ; ROM $00C9: C3 1A 01
NATIVE_00CC:
        LD SP,$2400  ; ROM $00CC: 31 00 24
        LD HL,$0000  ; ROM $00CF: 21 00 00
        LD DE,$0000  ; ROM $00D2: 11 00 00
        LD C,$04  ; ROM $00D5: 0E 04
NATIVE_00D7:
        XOR A  ; ROM $00D7: AF
NATIVE_00D8:
        ADD A,(HL)  ; ROM $00D8: 86
        OUT ($04),A  ; ROM $00D9: D3 04
        INC HL  ; ROM $00DB: 23
        LD B,A  ; ROM $00DC: 47
        LD A,C  ; ROM $00DD: 79
        CP H  ; ROM $00DE: BC
        LD A,B  ; ROM $00DF: 78
        JP NZ,$00D8  ; ROM $00E0: C2 D8 00
        PUSH HL  ; ROM $00E3: E5
        LD HL,$011F  ; ROM $00E4: 21 1F 01
        ADD HL,DE  ; ROM $00E7: 19
        CP (HL)  ; ROM $00E8: BE
        LD A,$40  ; ROM $00E9: 3E 40
        JP Z,$00F7  ; ROM $00EB: CA F7 00
        LD HL,$2000  ; ROM $00EE: 21 00 20
        INC (HL)  ; ROM $00F1: 34
        LD HL,$0128  ; ROM $00F2: 21 28 01
        ADD HL,DE  ; ROM $00F5: 19
        LD A,(HL)  ; ROM $00F6: 7E
NATIVE_00F7:
        LD HL,$2029  ; ROM $00F7: 21 29 20
        ADD HL,DE  ; ROM $00FA: 19
        LD (HL),A  ; ROM $00FB: 77
        POP HL  ; ROM $00FC: E1
        INC DE  ; ROM $00FD: 13
        INC C  ; ROM $00FE: 0C
        INC C  ; ROM $00FF: 0C
        INC C  ; ROM $0100: 0C
        INC C  ; ROM $0101: 0C
        LD A,$24  ; ROM $0102: 3E 24
        CP C  ; ROM $0104: B9
        JP NZ,$00D7  ; ROM $0105: C2 D7 00
        LD HL,$2029  ; ROM $0108: 21 29 20
        LD A,($2000)  ; ROM $010B: 3A 00 20
        AND A  ; ROM $010E: A7
        JP Z,$0000  ; ROM $010F: CA 00 00
        LD DE,$3008  ; ROM $0112: 11 08 30
        LD A,$08  ; ROM $0115: 3E 08
        CALL $0130  ; ROM $0117: CD 30 01
NATIVE_011A:
        OUT ($04),A  ; ROM $011A: D3 04
        JP $011A  ; ROM $011C: C3 1A 01
        DB $00,$CA,$40,$19,$47,$E8,$B8,$00,$BC,$48,$48,$47 ; ROM $011F unclassified
        DB $47,$46,$46,$45,$44 ; ROM $012B unclassified
NATIVE_0130:
        PUSH AF  ; ROM $0130: F5
NATIVE_0131:
        LD A,(HL)  ; ROM $0131: 7E
        INC HL  ; ROM $0132: 23
        AND A  ; ROM $0133: A7
        JP M,$0131  ; ROM $0134: FA 31 01
        SUB $30  ; ROM $0137: D6 30
        JP P,$014D  ; ROM $0139: F2 4D 01
        LD B,A  ; ROM $013C: 47
NATIVE_013D:
        INC DE  ; ROM $013D: 13
        LD A,E  ; ROM $013E: 7B
        AND $1F  ; ROM $013F: E6 1F
        JP NZ,$0146  ; ROM $0141: C2 46 01
        INC D  ; ROM $0144: 14
        INC D  ; ROM $0145: 14
NATIVE_0146:
        INC B  ; ROM $0146: 04
        JP NZ,$013D  ; ROM $0147: C2 3D 01
        JP $0131  ; ROM $014A: C3 31 01
NATIVE_014D:
        PUSH HL  ; ROM $014D: E5
        PUSH DE  ; ROM $014E: D5
        INC A  ; ROM $014F: 3C
        CP $0B  ; ROM $0150: FE 0B
        JP M,$0157  ; ROM $0152: FA 57 01
        SUB $06  ; ROM $0155: D6 06
NATIVE_0157:
        LD HL,$0171  ; ROM $0157: 21 71 01
        LD BC,$000A  ; ROM $015A: 01 0A 00
NATIVE_015D:
        ADD HL,BC  ; ROM $015D: 09
        DEC A  ; ROM $015E: 3D
        JP NZ,$015D  ; ROM $015F: C2 5D 01
        EX DE,HL  ; ROM $0162: EB
        LD BC,$0020  ; ROM $0163: 01 20 00
        LD A,$0A  ; ROM $0166: 3E 0A
NATIVE_0168:
        PUSH AF  ; ROM $0168: F5
        LD A,(DE)  ; ROM $0169: 1A
        INC DE  ; ROM $016A: 13
        LD (HL),A  ; ROM $016B: 77
        ADD HL,BC  ; ROM $016C: 09
        POP AF  ; ROM $016D: F1
        DEC A  ; ROM $016E: 3D
        JP NZ,$0168  ; ROM $016F: C2 68 01
        POP DE  ; ROM $0172: D1
        POP HL  ; ROM $0173: E1
        INC DE  ; ROM $0174: 13
        POP AF  ; ROM $0175: F1
        DEC A  ; ROM $0176: 3D
        JP NZ,$0130  ; ROM $0177: C2 30 01
        RET  ; ROM $017A: C9
        DB $3C,$7E,$66,$66,$66,$66,$66,$66,$7E,$3C,$18,$1C ; ROM $017B unclassified
        DB $18,$18,$18,$18,$18,$18,$3C,$3C,$3C,$7E,$66,$60 ; ROM $0187 unclassified
        DB $7C,$3E,$06,$06,$7E,$7E,$3C,$7E,$66,$60,$38,$78 ; ROM $0193 unclassified
        DB $60,$66,$7E,$3C,$66,$66,$66,$66,$7E,$7E,$60,$60 ; ROM $019F unclassified
        DB $60,$60,$3E,$3E,$06,$06,$3E,$7E,$60,$66,$7E,$3C ; ROM $01AB unclassified
        DB $3C,$3E,$06,$06,$3E,$7E,$66,$66,$7E,$3C,$7E,$7E ; ROM $01B7 unclassified
        DB $60,$70,$30,$38,$18,$1C,$0C,$0C,$3C,$7E,$66,$66 ; ROM $01C3 unclassified
        DB $3C,$7E,$66,$66,$7E,$3C,$3C,$7E,$66,$66,$7E,$7C ; ROM $01CF unclassified
        DB $60,$60,$7C,$3C,$00,$00,$00,$00,$00,$00,$00,$00 ; ROM $01DB unclassified
        DB $00,$00,$18,$3C,$7E,$66,$66,$66,$7E,$7E,$66,$66 ; ROM $01E7 unclassified
        DB $3E,$7E,$66,$66,$3E,$7E,$66,$66,$7E,$3E,$3C,$7E ; ROM $01F3 unclassified
        DB $66,$06,$06,$06,$06,$66,$7E,$3C,$3E,$7E,$66,$66 ; ROM $01FF unclassified
        DB $66,$66,$66,$66,$7E,$3E,$7E,$7E,$06,$06,$3E,$3E ; ROM $020B unclassified
        DB $06,$06,$7E,$7E,$7E,$7E,$06,$06,$3E,$3E,$06,$06 ; ROM $0217 unclassified
        DB $06,$06,$3C,$7E,$66,$06,$06,$76,$76,$66,$7E,$3C ; ROM $0223 unclassified
        DB $66,$66,$66,$66,$7E,$7E,$66,$66,$66,$66,$3C,$3C ; ROM $022F unclassified
        DB $18,$18,$18,$18,$18,$18,$3C,$3C,$60,$60,$60,$60 ; ROM $023B unclassified
        DB $60,$60,$60,$66,$7E,$3C,$66,$66,$76,$3E,$1E,$1E ; ROM $0247 unclassified
        DB $3E,$76,$66,$66,$06,$06,$06,$06,$06,$06,$06,$06 ; ROM $0253 unclassified
        DB $7E,$7E,$C3,$C3,$E7,$E7,$FF,$FF,$DB,$C3,$C3,$C3 ; ROM $025F unclassified
        DB $66,$66,$6E,$6E,$7E,$7E,$76,$76,$66,$66,$3C,$7E ; ROM $026B unclassified
        DB $66,$66,$66,$66,$66,$66,$7E,$3C,$3E,$7E,$66,$66 ; ROM $0277 unclassified
        DB $7E,$3E,$06,$06,$06,$06,$3C,$7E,$66,$66,$66,$66 ; ROM $0283 unclassified
        DB $66,$66,$7E,$5C,$3E,$7E,$66,$66,$7E,$3E,$76,$66 ; ROM $028F unclassified
        DB $66,$66,$3C,$7E,$66,$06,$3E,$7C,$60,$66,$7E,$3C ; ROM $029B unclassified
        DB $7E,$7E,$18,$18,$18,$18,$18,$18,$18,$18,$66,$66 ; ROM $02A7 unclassified
        DB $66,$66,$66,$66,$66,$66,$7E,$3C,$66,$66,$66,$66 ; ROM $02B3 unclassified
        DB $66,$7E,$3C,$3C,$18,$18,$C3,$C3,$C3,$DB,$FF,$FF ; ROM $02BF unclassified
        DB $E7,$E7,$C3,$C3,$66,$66,$7E,$3C,$18,$18,$3C,$7E ; ROM $02CB unclassified
        DB $66,$66,$66,$66,$7E,$3C,$18,$18,$18,$18,$18,$18 ; ROM $02D7 unclassified
        DB $7E,$7E,$60,$70,$38,$1C,$0E,$06,$7E,$7E,$C0,$C0 ; ROM $02E3 unclassified
        DB $C0,$C0,$C0,$C0,$00,$00,$C0,$C0,$10,$38,$38,$38 ; ROM $02EF unclassified
        DB $38,$38,$38,$38,$38,$7C,$47,$03,$51,$03,$79,$03 ; ROM $02FB unclassified
        DB $6F,$03,$8D,$03,$5B,$03,$83,$03,$65,$03,$97,$03 ; ROM $0307 unclassified
        DB $A1,$03,$AB,$03,$29,$03,$33,$03,$3D,$03,$1F,$03 ; ROM $0313 unclassified
        DB $89,$0E,$89,$0E,$89,$0E,$89,$0E,$89,$0E,$81,$0D ; ROM $031F unclassified
        DB $81,$0D,$81,$0D,$81,$0D,$81,$0D,$2B,$0C,$2B,$0C ; ROM $032B unclassified
        DB $8D,$0C,$8D,$0C,$C1,$0C,$E9,$0C,$17,$0D,$3D,$0D ; ROM $0337 unclassified
        DB $57,$0D,$71,$0D,$28,$0B,$7E,$0B,$CB,$0B,$F3,$0B ; ROM $0343 unclassified
        DB $13,$0C,$C1,$03,$D6,$05,$B5,$07,$ED,$08,$FD,$09 ; ROM $034F unclassified
        DB $02,$04,$11,$06,$D9,$07,$0D,$09,$1B,$0A,$43,$04 ; ROM $035B unclassified
        DB $4C,$06,$FD,$07,$2D,$09,$39,$0A,$84,$04,$87,$06 ; ROM $0367 unclassified
        DB $21,$08,$4D,$09,$57,$0A,$C5,$04,$C2,$06,$45,$08 ; ROM $0373 unclassified
        DB $6D,$09,$75,$0A,$06,$05,$FD,$06,$69,$08,$8D,$09 ; ROM $037F unclassified
        DB $93,$0A,$47,$05,$38,$07,$8D,$08,$AD,$09,$B1,$0A ; ROM $038B unclassified
        DB $88,$05,$73,$07,$B1,$08,$CD,$09,$CF,$0A,$A2,$05 ; ROM $0397 unclassified
        DB $89,$07,$C5,$08,$DD,$09,$D6,$0A,$BC,$05,$9F,$07 ; ROM $03A3 unclassified
        DB $D9,$08,$ED,$09,$DD,$0A,$CD,$09,$DD,$09,$ED,$09 ; ROM $03AF unclassified
        DB $CF,$0A,$D6,$0A,$DD,$0A,$03,$15,$00,$05,$00,$80 ; ROM $03BB unclassified
        DB $0D,$00,$80,$0D,$00,$80,$0F,$00,$C8,$9F,$00,$F8 ; ROM $03C7 unclassified
        DB $FF,$00,$C0,$17,$00,$C0,$3F,$00,$C0,$7F,$00,$C0 ; ROM $03D3 unclassified
        DB $1F,$00,$80,$1F,$00,$00,$07,$00,$80,$0F,$00,$F8 ; ROM $03DF unclassified
        DB $3F,$00,$FC,$7F,$00,$CE,$FF,$01,$C6,$FF,$03,$C6 ; ROM $03EB unclassified
        DB $1F,$17,$C6,$1F,$0E,$C6,$1F,$14,$FA,$3F,$20,$03 ; ROM $03F7 unclassified
        DB $15,$00,$05,$00,$80,$0D,$00,$80,$0D,$00,$80,$0F ; ROM $0403 unclassified
        DB $00,$C8,$9F,$00,$F8,$FF,$00,$C0,$17,$00,$C0,$3F ; ROM $040F unclassified
        DB $00,$C0,$7F,$00,$C0,$1F,$00,$80,$1F,$00,$00,$07 ; ROM $041B unclassified
        DB $00,$80,$0F,$00,$F8,$3F,$00,$FC,$7F,$00,$CE,$FF ; ROM $0427 unclassified
        DB $01,$C6,$FF,$07,$C6,$1F,$1E,$C6,$1F,$70,$C6,$1F ; ROM $0433 unclassified
        DB $00,$FA,$3F,$00,$03,$15,$00,$05,$00,$80,$0D,$00 ; ROM $043F unclassified
        DB $80,$0D,$00,$80,$0F,$00,$C8,$9F,$00,$F8,$FF,$00 ; ROM $044B unclassified
        DB $C0,$17,$00,$C0,$3F,$00,$C0,$7F,$00,$C0,$1F,$00 ; ROM $0457 unclassified
        DB $80,$1F,$00,$00,$07,$00,$80,$0F,$00,$F8,$3F,$00 ; ROM $0463 unclassified
        DB $FC,$FF,$01,$CE,$FF,$0F,$C6,$1F,$7F,$C6,$1F,$00 ; ROM $046F unclassified
        DB $C6,$1F,$00,$C6,$1F,$00,$FA,$3F,$00,$03,$15,$00 ; ROM $047B unclassified
        DB $05,$00,$80,$0D,$00,$80,$0D,$00,$80,$0F,$00,$C8 ; ROM $0487 unclassified
        DB $9F,$00,$F8,$FF,$00,$C0,$17,$00,$C0,$3F,$00,$C0 ; ROM $0493 unclassified
        DB $7F,$00,$C0,$1F,$00,$80,$1F,$00,$00,$07,$08,$80 ; ROM $049F unclassified
        DB $0F,$F0,$F8,$FF,$1F,$FC,$FF,$0F,$CE,$FF,$00,$C6 ; ROM $04AB unclassified
        DB $1F,$00,$C6,$1F,$00,$C6,$1F,$00,$C6,$1F,$00,$FA ; ROM $04B7 unclassified
        DB $3F,$00,$03,$15,$00,$05,$00,$80,$0D,$00,$80,$0D ; ROM $04C3 unclassified
        DB $00,$80,$0F,$00,$C8,$9F,$00,$F8,$FF,$00,$C0,$17 ; ROM $04CF unclassified
        DB $00,$C0,$3F,$00,$C0,$7F,$00,$C0,$1F,$00,$80,$1F ; ROM $04DB unclassified
        DB $C0,$00,$07,$38,$80,$0F,$0C,$F8,$FF,$0F,$FC,$FF ; ROM $04E7 unclassified
        DB $03,$CE,$FF,$00,$C6,$1F,$00,$C6,$1F,$00,$C6,$1F ; ROM $04F3 unclassified
        DB $00,$C6,$1F,$00,$FA,$3F,$00,$03,$15,$00,$05,$00 ; ROM $04FF unclassified
        DB $80,$0D,$00,$80,$0D,$00,$80,$0F,$00,$C8,$9F,$00 ; ROM $050B unclassified
        DB $F8,$FF,$00,$C0,$17,$00,$C0,$3F,$00,$C0,$7F,$00 ; ROM $0517 unclassified
        DB $C0,$1F,$C0,$80,$1F,$70,$00,$07,$3C,$80,$0F,$0F ; ROM $0523 unclassified
        DB $F8,$FF,$03,$FC,$FF,$01,$CE,$FF,$00,$C6,$1F,$00 ; ROM $052F unclassified
        DB $C6,$1F,$00,$C6,$1F,$00,$C6,$1F,$00,$FA,$3F,$00 ; ROM $053B unclassified
        DB $03,$15,$00,$05,$00,$80,$0D,$00,$80,$0D,$00,$80 ; ROM $0547 unclassified
        DB $0F,$00,$C8,$9F,$00,$F8,$FF,$00,$C0,$17,$80,$C0 ; ROM $0553 unclassified
        DB $3F,$50,$C0,$7F,$60,$C0,$1F,$30,$80,$1F,$38,$00 ; ROM $055F unclassified
        DB $07,$1C,$80,$0F,$0E,$F8,$FF,$07,$FC,$FF,$03,$CE ; ROM $056B unclassified
        DB $FF,$01,$C6,$1F,$00,$C6,$1F,$00,$C6,$1F,$00,$C6 ; ROM $0577 unclassified
        DB $1F,$00,$FA,$3F,$00,$02,$0C,$F0,$3F,$F0,$3F,$E0 ; ROM $0583 unclassified
        DB $3D,$C0,$79,$C0,$71,$C0,$E1,$C0,$E1,$E0,$60,$70 ; ROM $058F unclassified
        DB $70,$34,$34,$38,$38,$F0,$F0,$02,$0C,$F0,$3F,$E0 ; ROM $059B unclassified
        DB $3F,$C0,$1F,$C0,$1F,$C0,$1F,$00,$1F,$00,$1E,$00 ; ROM $05A7 unclassified
        DB $1C,$00,$0C,$00,$0D,$00,$0E,$00,$3C,$02,$0C,$F0 ; ROM $05B3 unclassified
        DB $3F,$F0,$3F,$E0,$1F,$C0,$0F,$80,$1F,$00,$3E,$C0 ; ROM $05BF unclassified
        DB $7D,$E0,$78,$70,$30,$34,$34,$38,$38,$F0,$F0,$03 ; ROM $05CB unclassified
        DB $13,$40,$01,$00,$60,$03,$00,$E0,$03,$00,$F4,$17 ; ROM $05D7 unclassified
        DB $00,$FC,$1F,$00,$E0,$02,$00,$E0,$0F,$00,$E0,$03 ; ROM $05E3 unclassified
        DB $00,$E0,$03,$00,$C0,$01,$00,$E0,$03,$00,$FC,$0F ; ROM $05EF unclassified
        DB $00,$FE,$3F,$00,$F3,$7F,$00,$F3,$E3,$02,$F3,$C3 ; ROM $05FB unclassified
        DB $01,$F1,$83,$02,$FE,$03,$04,$FC,$07,$00,$03,$13 ; ROM $0607 unclassified
        DB $40,$01,$00,$60,$03,$00,$E0,$03,$00,$F4,$17,$00 ; ROM $0613 unclassified
        DB $FC,$1F,$00,$E0,$02,$00,$E0,$0F,$00,$E0,$03,$00 ; ROM $061F unclassified
        DB $E0,$03,$00,$C0,$01,$00,$E0,$03,$00,$FC,$0F,$00 ; ROM $062B unclassified
        DB $FE,$1F,$00,$F3,$7F,$00,$F3,$E3,$01,$F3,$03,$07 ; ROM $0637 unclassified
        DB $F1,$03,$00,$FE,$03,$00,$FC,$07,$00,$03,$13,$40 ; ROM $0643 unclassified
        DB $01,$00,$60,$03,$00,$E0,$03,$00,$F4,$17,$00,$FC ; ROM $064F unclassified
        DB $1F,$00,$E0,$02,$00,$E0,$0F,$00,$E0,$03,$00,$E0 ; ROM $065B unclassified
        DB $03,$00,$C0,$01,$00,$E0,$03,$00,$FC,$1F,$00,$FE ; ROM $0667 unclassified
        DB $FF,$00,$F3,$FF,$07,$F3,$03,$00,$F3,$03,$00,$F1 ; ROM $0673 unclassified
        DB $03,$00,$FE,$03,$00,$FC,$07,$00,$03,$13,$40,$01 ; ROM $067F unclassified
        DB $00,$60,$03,$00,$E0,$03,$00,$F4,$17,$00,$FC,$1F ; ROM $068B unclassified
        DB $00,$E0,$02,$00,$E0,$0F,$00,$E0,$03,$00,$E0,$03 ; ROM $0697 unclassified
        DB $00,$C0,$01,$01,$E0,$03,$1E,$FC,$FF,$03,$FE,$FF ; ROM $06A3 unclassified
        DB $03,$F3,$0F,$00,$F3,$03,$00,$F3,$03,$00,$F1,$03 ; ROM $06AF unclassified
        DB $00,$FE,$03,$00,$FC,$07,$00,$03,$13,$40,$01,$00 ; ROM $06BB unclassified
        DB $60,$03,$00,$E0,$03,$00,$F4,$17,$00,$FC,$1F,$00 ; ROM $06C7 unclassified
        DB $E0,$02,$00,$E0,$0F,$00,$E0,$03,$00,$E0,$03,$0C ; ROM $06D3 unclassified
        DB $C0,$81,$03,$E0,$C3,$00,$FC,$FF,$00,$FE,$3F,$00 ; ROM $06DF unclassified
        DB $F3,$0F,$00,$F3,$03,$00,$F3,$03,$00,$F1,$03,$00 ; ROM $06EB unclassified
        DB $FE,$03,$00,$FC,$07,$00,$03,$13,$40,$01,$00,$60 ; ROM $06F7 unclassified
        DB $03,$00,$E0,$03,$00,$F4,$17,$00,$FC,$1F,$00,$E0 ; ROM $0703 unclassified
        DB $02,$00,$E0,$0F,$00,$E0,$03,$00,$E0,$03,$06,$C0 ; ROM $070F unclassified
        DB $C1,$03,$E0,$F3,$00,$FC,$3F,$00,$FE,$1F,$00,$F3 ; ROM $071B unclassified
        DB $0F,$00,$F3,$03,$00,$F3,$03,$00,$F1,$03,$00,$FE ; ROM $0727 unclassified
        DB $03,$00,$FC,$07,$00,$03,$13,$40,$01,$00,$60,$03 ; ROM $0733 unclassified
        DB $00,$E0,$03,$00,$F4,$17,$00,$FC,$1F,$00,$E0,$02 ; ROM $073F unclassified
        DB $04,$E0,$8F,$06,$E0,$03,$03,$E0,$83,$03,$C0,$C1 ; ROM $074B unclassified
        DB $01,$E0,$E3,$00,$FC,$7F,$00,$FE,$3F,$00,$F3,$1F ; ROM $0757 unclassified
        DB $00,$F3,$03,$00,$F3,$03,$00,$F1,$03,$00,$FE,$03 ; ROM $0763 unclassified
        DB $00,$FC,$07,$00,$02,$0A,$F8,$07,$70,$0F,$70,$0E ; ROM $076F unclassified
        DB $70,$1C,$30,$1C,$38,$0C,$1C,$0E,$0C,$06,$0E,$07 ; ROM $077B unclassified
        DB $3C,$1E,$02,$0A,$FC,$03,$F8,$03,$F0,$03,$F0,$03 ; ROM $0787 unclassified
        DB $C0,$03,$C0,$03,$80,$03,$80,$01,$C0,$01,$80,$07 ; ROM $0793 unclassified
        DB $02,$0A,$FC,$03,$F8,$01,$F0,$00,$E0,$01,$C8,$03 ; ROM $079F unclassified
        DB $9C,$07,$0E,$07,$06,$03,$87,$03,$1E,$0F,$02,$11 ; ROM $07AB unclassified
        DB $50,$00,$D8,$00,$F8,$00,$FE,$03,$B8,$00,$F8,$01 ; ROM $07B7 unclassified
        DB $F8,$00,$60,$00,$F0,$00,$FC,$03,$FE,$07,$FF,$06 ; ROM $07C3 unclassified
        DB $F9,$0C,$F9,$18,$F9,$20,$FE,$01,$FE,$01,$02,$11 ; ROM $07CF unclassified
        DB $50,$00,$D8,$00,$F8,$00,$FE,$03,$B8,$00,$F8,$01 ; ROM $07DB unclassified
        DB $F8,$00,$60,$00,$F0,$00,$FC,$03,$FE,$0F,$FF,$3C ; ROM $07E7 unclassified
        DB $F9,$60,$F9,$00,$F9,$00,$FE,$01,$FE,$01,$02,$11 ; ROM $07F3 unclassified
        DB $50 ; ROM $07FF unclassified

        ORG $0800
; Device romg.cpu, SHA1 9f36c44b5ae5b912cdbbeb9ff11a42221b8362d2
        DB $00,$D8,$00,$F8,$00,$FE,$03,$B8,$00,$F8,$01,$F8 ; ROM $0800 unclassified
        DB $00,$60,$00,$F0,$00,$FC,$07,$FE,$7F,$FF,$00,$F9 ; ROM $080C unclassified
        DB $00,$F9,$00,$F9,$00,$FE,$01,$FE,$01,$02,$11,$50 ; ROM $0818 unclassified
        DB $00,$D8,$00,$F8,$00,$FE,$03,$B8,$00,$F8,$01,$F8 ; ROM $0824 unclassified
        DB $00,$60,$00,$F0,$E0,$FC,$3F,$FE,$03,$FF,$00,$F9 ; ROM $0830 unclassified
        DB $00,$F9,$00,$F9,$00,$FE,$01,$FE,$01,$02,$11,$50 ; ROM $083C unclassified
        DB $00,$D8,$00,$F8,$00,$FE,$03,$B8,$00,$F8,$01,$F8 ; ROM $0848 unclassified
        DB $00,$60,$00,$F0,$70,$FC,$1F,$FE,$07,$FF,$00,$F9 ; ROM $0854 unclassified
        DB $00,$F9,$00,$F9,$00,$FE,$01,$FE,$01,$02,$11,$50 ; ROM $0860 unclassified
        DB $00,$D8,$00,$F8,$00,$FE,$03,$B8,$00,$F8,$01,$F8 ; ROM $086C unclassified
        DB $00,$60,$E0,$F0,$1C,$FC,$07,$FE,$03,$FF,$00,$F9 ; ROM $0878 unclassified
        DB $00,$F9,$00,$F9,$00,$FE,$01,$FE,$01,$02,$11,$50 ; ROM $0884 unclassified
        DB $00,$D8,$00,$F8,$00,$FE,$03,$B8,$40,$F8,$61,$F8 ; ROM $0890 unclassified
        DB $30,$60,$18,$F0,$0C,$FC,$07,$FE,$03,$FF,$00,$F9 ; ROM $089C unclassified
        DB $00,$F9,$00,$F9,$00,$FE,$01,$FE,$01,$02,$09,$FC ; ROM $08A8 unclassified
        DB $01,$F8,$03,$98,$03,$18,$07,$1C,$07,$8E,$03,$86 ; ROM $08B4 unclassified
        DB $01,$C7,$01,$9E,$07,$02,$09,$FC,$01,$F8,$01,$F8 ; ROM $08C0 unclassified
        DB $01,$F0,$01,$E0,$01,$E0,$00,$C0,$00,$E0,$00,$C0 ; ROM $08CC unclassified
        DB $03,$02,$09,$FC,$00,$F8,$01,$F0,$03,$C8,$07,$9C ; ROM $08D8 unclassified
        DB $07,$0E,$03,$06,$03,$87,$03,$3E,$0F,$02,$0F,$28 ; ROM $08E4 unclassified
        DB $00,$68,$00,$78,$00,$FE,$01,$58,$00,$F8,$00,$78 ; ROM $08F0 unclassified
        DB $00,$30,$00,$FC,$00,$FE,$01,$7F,$03,$79,$04,$79 ; ROM $08FC unclassified
        DB $08,$79,$10,$7E,$00,$02,$0F,$28,$00,$68,$00,$78 ; ROM $0908 unclassified
        DB $00,$FE,$01,$58,$00,$F8,$00,$78,$00,$30,$00,$FC ; ROM $0914 unclassified
        DB $00,$FE,$03,$7F,$0F,$79,$38,$79,$00,$79,$00,$7E ; ROM $0920 unclassified
        DB $00,$02,$0F,$28,$00,$68,$00,$78,$00,$FE,$01,$58 ; ROM $092C unclassified
        DB $00,$F8,$00,$78,$00,$30,$00,$FC,$07,$FE,$3F,$7F ; ROM $0938 unclassified
        DB $00,$79,$00,$79,$00,$79,$00,$7E,$00,$02,$0F,$28 ; ROM $0944 unclassified
        DB $00,$68,$00,$78,$00,$FE,$01,$58,$00,$F8,$00,$78 ; ROM $0950 unclassified
        DB $00,$30,$78,$FC,$0F,$FE,$00,$7F,$00,$79,$00,$79 ; ROM $095C unclassified
        DB $00,$79,$00,$7E,$00,$02,$0F,$28,$00,$68,$00,$78 ; ROM $0968 unclassified
        DB $00,$FE,$01,$58,$00,$F8,$00,$78,$18,$30,$0E,$FC ; ROM $0974 unclassified
        DB $07,$FE,$01,$7F,$00,$79,$00,$79,$00,$79,$00,$7E ; ROM $0980 unclassified
        DB $00,$02,$0F,$28,$00,$68,$00,$78,$00,$FE,$01,$58 ; ROM $098C unclassified
        DB $00,$F8,$00,$78,$18,$30,$0E,$FC,$07,$FE,$01,$7F ; ROM $0998 unclassified
        DB $00,$79,$00,$79,$00,$79,$00,$7E,$00,$02,$0F,$28 ; ROM $09A4 unclassified
        DB $00,$68,$00,$78,$00,$FE,$11,$58,$08,$F8,$04,$78 ; ROM $09B0 unclassified
        DB $02,$30,$03,$FC,$01,$FE,$01,$7F,$00,$79,$00,$79 ; ROM $09BC unclassified
        DB $00,$79,$00,$7E,$00,$02,$07,$7E,$00,$EC,$00,$CC ; ROM $09C8 unclassified
        DB $01,$8C,$01,$C6,$00,$63,$00,$CE,$01,$02,$07,$7C ; ROM $09D4 unclassified
        DB $00,$78,$00,$78,$00,$70,$00,$30,$00,$20,$00,$E0 ; ROM $09E0 unclassified
        DB $00,$02,$07,$7E,$00,$F8,$00,$E0,$01,$CC,$01,$86 ; ROM $09EC unclassified
        DB $00,$C3,$00,$8E,$03,$02,$0E,$14,$00,$34,$00,$3C ; ROM $09F8 unclassified
        DB $00,$FF,$00,$2C,$00,$7C,$00,$3C,$00,$18,$00,$7C ; ROM $0A04 unclassified
        DB $00,$FE,$00,$3F,$01,$3D,$02,$3D,$04,$3D,$00,$02 ; ROM $0A10 unclassified
        DB $0E,$14,$00,$34,$00,$3C,$00,$FF,$00,$2C,$00,$7C ; ROM $0A1C unclassified
        DB $00,$3C,$00,$18,$00,$FC,$00,$FE,$03,$3F,$0E,$3D ; ROM $0A28 unclassified
        DB $00,$3D,$00,$3D,$00,$02,$0E,$14,$00,$34,$00,$3C ; ROM $0A34 unclassified
        DB $00,$FF,$00,$2C,$00,$7C,$00,$3C,$00,$18,$00,$FC ; ROM $0A40 unclassified
        DB $01,$FE,$0F,$3F,$00,$3D,$00,$3D,$00,$3D,$00,$02 ; ROM $0A4C unclassified
        DB $0E,$14,$00,$34,$00,$3C,$00,$FF,$00,$2C,$00,$7C ; ROM $0A58 unclassified
        DB $00,$3C,$00,$18,$0E,$FC,$03,$7E,$00,$3F,$00,$3D ; ROM $0A64 unclassified
        DB $00,$3D,$00,$3D,$00,$02,$0E,$14,$00,$34,$00,$3C ; ROM $0A70 unclassified
        DB $00,$FF,$00,$2C,$00,$7C,$00,$3C,$00,$18,$0E,$FC ; ROM $0A7C unclassified
        DB $03,$FE,$00,$3F,$00,$3D,$00,$3D,$00,$3D,$00,$02 ; ROM $0A88 unclassified
        DB $0E,$14,$00,$34,$00,$3C,$00,$FF,$00,$2C,$00,$7C ; ROM $0A94 unclassified
        DB $00,$3C,$08,$18,$06,$FC,$03,$FE,$00,$3F,$00,$3D ; ROM $0AA0 unclassified
        DB $00,$3D,$00,$3D,$00,$02,$0E,$14,$00,$34,$00,$3C ; ROM $0AAC unclassified
        DB $00,$FF,$04,$2C,$02,$7C,$02,$3C,$01,$98,$01,$FC ; ROM $0AB8 unclassified
        DB $00,$7E,$00,$3F,$00,$3D,$00,$3D,$00,$3D,$00,$01 ; ROM $0AC4 unclassified
        DB $05,$7E,$64,$32,$11,$77,$01,$05,$3E,$38,$18,$10 ; ROM $0AD0 unclassified
        DB $70,$01,$05,$7E,$70,$26,$21,$E7,$01,$1A,$18,$38 ; ROM $0ADC unclassified
        DB $38,$38,$38,$38,$3A,$3A,$BE,$B8,$B8,$F8,$FB,$3B ; ROM $0AE8 unclassified
        DB $3B,$3B,$3F,$3C,$38,$38,$38,$38,$38,$38,$38,$38 ; ROM $0AF4 unclassified
        DB $01,$15,$08,$18,$18,$18,$18,$1A,$1E,$D8,$58,$78 ; ROM $0B00 unclassified
        DB $78,$19,$19,$1F,$1E,$18,$18,$18,$18,$18,$18,$01 ; ROM $0B0C unclassified
        DB $0F,$10,$10,$10,$18,$50,$70,$14,$14,$14,$1C,$10 ; ROM $0B18 unclassified
        DB $10,$10,$10,$10,$03,$1C,$00,$7E,$00,$80,$FF,$01 ; ROM $0B24 unclassified
        DB $E0,$FF,$07,$F0,$FF,$0F,$F0,$FF,$0F,$F8,$FF,$1F ; ROM $0B30 unclassified
        DB $F8,$FF,$1F,$F8,$FF,$1F,$F8,$E7,$1F,$F0,$C3,$0F ; ROM $0B3C unclassified
        DB $F0,$81,$0F,$E0,$81,$07,$C0,$81,$03,$80,$C3,$01 ; ROM $0B48 unclassified
        DB $F0,$FF,$0F,$E0,$FF,$07,$E0,$FF,$07,$F4,$FF,$2F ; ROM $0B54 unclassified
        DB $84,$C3,$21,$04,$81,$20,$04,$81,$20,$06,$81,$60 ; ROM $0B60 unclassified
        DB $F7,$FF,$EF,$06,$81,$60,$04,$00,$20,$04,$00,$20 ; ROM $0B6C unclassified
        DB $04,$00,$20,$04,$00,$20,$03,$19,$00,$1E,$00,$80 ; ROM $0B78 unclassified
        DB $7F,$00,$C0,$FF,$00,$E0,$FF,$01,$F0,$FF,$03,$F0 ; ROM $0B84 unclassified
        DB $FF,$03,$F8,$F3,$07,$F8,$E1,$07,$F8,$C0,$07,$F0 ; ROM $0B90 unclassified
        DB $C0,$03,$E0,$C0,$01,$C0,$E1,$00,$80,$7F,$00,$F0 ; ROM $0B9C unclassified
        DB $FF,$03,$E0,$FF,$01,$E0,$FF,$01,$F4,$FF,$0B,$C4 ; ROM $0BA8 unclassified
        DB $E1,$08,$84,$40,$08,$86,$40,$18,$F7,$FF,$3B,$86 ; ROM $0BB4 unclassified
        DB $40,$18,$04,$00,$08,$04,$00,$08,$04,$00,$08,$02 ; ROM $0BC0 unclassified
        DB $13,$E0,$03,$F8,$0F,$FC,$1F,$7C,$1F,$3E,$3E,$1E ; ROM $0BCC unclassified
        DB $3C,$1E,$3C,$3C,$1E,$F8,$0F,$F0,$07,$FC,$1F,$F8 ; ROM $0BD8 unclassified
        DB $0F,$FD,$5F,$39,$4E,$11,$44,$FD,$5F,$11,$44,$01 ; ROM $0BE4 unclassified
        DB $40,$01,$40,$02,$0F,$C0,$01,$F0,$07,$F8,$0F,$78 ; ROM $0BF0 unclassified
        DB $0F,$3C,$1E,$38,$0E,$70,$07,$E0,$03,$F8,$0F,$F0 ; ROM $0BFC unclassified
        DB $07,$3A,$2E,$12,$24,$FB,$6F,$02,$20,$02,$20,$02 ; ROM $0C08 unclassified
        DB $0B,$20,$00,$F8,$00,$FC,$01,$DE,$03,$8E,$03,$DC ; ROM $0C14 unclassified
        DB $01,$F8,$00,$DC,$01,$89,$04,$FD,$05,$01,$04,$03 ; ROM $0C20 unclassified
        DB $20,$04,$00,$00,$19,$02,$00,$7A,$01,$00,$FC,$00 ; ROM $0C2C unclassified
        DB $00,$7E,$05,$00,$FE,$03,$80,$FC,$03,$40,$FE,$07 ; ROM $0C38 unclassified
        DB $68,$F9,$03,$3E,$F0,$FF,$0F,$A0,$FF,$03,$80,$FF ; ROM $0C44 unclassified
        DB $00,$80,$FF,$00,$C0,$FF,$00,$E0,$FF,$00,$E0,$FF ; ROM $0C50 unclassified
        DB $01,$70,$FF,$03,$30,$FE,$07,$30,$FC,$0F,$30,$FE ; ROM $0C5C unclassified
        DB $0F,$30,$FE,$0F,$30,$F8,$0F,$20,$F0,$07,$00,$F0 ; ROM $0C68 unclassified
        DB $07,$00,$F0,$07,$00,$C0,$07,$00,$80,$07,$00,$00 ; ROM $0C74 unclassified
        DB $07,$00,$00,$03,$00,$40,$03,$00,$80,$03,$00,$00 ; ROM $0C80 unclassified
        DB $0F,$02,$19,$14,$00,$34,$00,$3C,$00,$FF,$00,$3C ; ROM $0C8C unclassified
        DB $00,$2E,$00,$7E,$00,$3C,$40,$18,$30,$F8,$1F,$FC ; ROM $0C98 unclassified
        DB $07,$FE,$01,$FE,$01,$F7,$01,$E3,$03,$C3,$07,$E3 ; ROM $0CA4 unclassified
        DB $0F,$E2,$1F,$82,$1F,$00,$1F,$00,$1F,$00,$0E,$00 ; ROM $0CB0 unclassified
        DB $0C,$00,$0E,$00,$3C,$02,$13,$14,$00,$34,$00,$3C ; ROM $0CBC unclassified
        DB $00,$FF,$00,$2E,$00,$7E,$00,$38,$10,$18,$0C,$FC ; ROM $0CC8 unclassified
        DB $07,$7E,$00,$7A,$00,$F2,$01,$F2,$01,$E0,$03,$E0 ; ROM $0CD4 unclassified
        DB $03,$C0,$01,$80,$01,$C0,$01,$80,$07,$04,$0B,$A0 ; ROM $0CE0 unclassified
        DB $00,$00,$00,$B0,$01,$00,$00,$B0,$01,$3C,$00,$F0 ; ROM $0CEC unclassified
        DB $01,$7E,$00,$F9,$13,$FF,$00,$FF,$9F,$FF,$81,$F8 ; ROM $0CF8 unclassified
        DB $C7,$FF,$9F,$FC,$FF,$FF,$FF,$FE,$FF,$FF,$FF,$00 ; ROM $0D04 unclassified
        DB $00,$FC,$41,$00,$00,$00,$20,$04,$09,$80,$02,$00 ; ROM $0D10 unclassified
        DB $00,$C0,$06,$00,$00,$C0,$07,$1C,$00,$C8,$27,$3E ; ROM $0D1C unclassified
        DB $00,$F8,$3F,$7F,$10,$E0,$0F,$FF,$13,$F0,$FF,$FF ; ROM $0D28 unclassified
        DB $1F,$F0,$FF,$FF,$1F,$00,$00,$7E,$08,$03,$08,$14 ; ROM $0D34 unclassified
        DB $00,$00,$34,$00,$00,$3C,$F0,$00,$FF,$F8,$41,$3C ; ROM $0D40 unclassified
        DB $FC,$4F,$FE,$FF,$7F,$FE,$FF,$7F,$00,$E0,$23,$03 ; ROM $0D4C unclassified
        DB $08,$A0,$00,$00,$A0,$01,$00,$E0,$C1,$01,$F8,$E7 ; ROM $0D58 unclassified
        DB $43,$E0,$F1,$4F,$F0,$FF,$7F,$F0,$FF,$7F,$00,$C0 ; ROM $0D64 unclassified
        DB $23,$02,$07,$0A,$00,$1A,$00,$1E,$00,$7F,$8E,$1E ; ROM $0D70 unclassified
        DB $9F,$FF,$FF,$00,$40,$02,$16,$01,$04,$08,$1E,$3C ; ROM $0D7C unclassified
        DB $0F,$F8,$4F,$FC,$07,$FE,$07,$7F,$0F,$FE,$3F,$FC ; ROM $0D88 unclassified
        DB $7F,$F0,$3F,$F9,$39,$F8,$7F,$D0,$3F,$FC,$0F,$FC ; ROM $0D94 unclassified
        DB $47,$FE,$07,$FF,$0D,$E4,$1F,$C2,$3F,$C9,$77,$80 ; ROM $0DA0 unclassified
        DB $03,$80,$21,$06,$24,$30,$00,$00,$00,$00,$0C,$F0 ; ROM $0DAC unclassified
        DB $01,$00,$00,$80,$0F,$F0,$1F,$00,$00,$F8,$0F,$E0 ; ROM $0DB8 unclassified
        DB $FF,$FF,$FF,$FF,$07,$E0,$FF,$FF,$FF,$FF,$07,$E0 ; ROM $0DC4 unclassified
        DB $FF,$FF,$FF,$FF,$07,$C0,$FF,$FF,$FF,$FF,$03,$C0 ; ROM $0DD0 unclassified
        DB $FF,$FF,$FF,$FF,$03,$C0,$FF,$FF,$FF,$FF,$03,$80 ; ROM $0DDC unclassified
        DB $FF,$FF,$FF,$FF,$01,$80,$FF,$FF,$FF,$FF,$01,$80 ; ROM $0DE8 unclassified
        DB $FF,$FF,$FF,$FF,$01,$00,$FF,$FF,$FF,$FF,$00,$00 ; ROM $0DF4 unclassified
        DB $FF,$FF,$FF,$FF,$00,$00,$FF,$FF,$FF,$FF,$00,$00 ; ROM $0E00 unclassified
        DB $FF,$FF,$FF,$FF,$00,$00,$00,$00,$00,$00,$00,$C0 ; ROM $0E0C unclassified
        DB $FF,$FF,$FF,$FF,$03,$C0,$FF,$FF,$FF,$FF,$03,$C0 ; ROM $0E18 unclassified
        DB $FF,$FF,$FF,$FF,$03,$C0,$FF,$FF,$FF,$FF,$03,$00 ; ROM $0E24 unclassified
        DB $7C,$00,$00,$3E,$00,$00,$93,$01,$80,$C9,$00,$80 ; ROM $0E30 unclassified
        DB $10,$02,$40,$08,$01,$40,$11,$05,$A0,$88,$02,$40 ; ROM $0E3C unclassified
        DB $92,$04,$20,$49,$02,$20,$54,$08,$10,$2A,$04,$20 ; ROM $0E48 unclassified
        DB $38,$08,$10,$1C,$04,$F0,$EF,$1F,$F8,$F7,$0F,$20 ; ROM $0E54 unclassified
        DB $38,$08,$10,$1C,$04,$20,$54,$08,$10,$2A,$04,$40 ; ROM $0E60 unclassified
        DB $92,$04,$20,$49,$02,$40,$11,$05,$A0,$88,$02,$80 ; ROM $0E6C unclassified
        DB $10,$02,$40,$08,$01,$00,$93,$01,$80,$C9,$00,$00 ; ROM $0E78 unclassified
        DB $7C,$00,$00,$3E,$00,$01,$0F,$18,$3C,$7E,$FF,$E7 ; ROM $0E84 unclassified
        DB $E7,$81,$81,$E7,$E7,$E7,$E7,$E7,$FF,$FF ; ROM $0E90 unclassified
NATIVE_0E9A:
        CALL $0EF5  ; ROM $0E9A: CD F5 0E
        LD DE,$200B  ; ROM $0E9D: 11 0B 20
        LD A,(DE)  ; ROM $0EA0: 1A
        XOR $FF  ; ROM $0EA1: EE FF
        LD (DE),A  ; ROM $0EA3: 12
        JP NZ,$0EEC  ; ROM $0EA4: C2 EC 0E
        CALL $1040  ; ROM $0EA7: CD 40 10
        CALL $0FE6  ; ROM $0EAA: CD E6 0F
        JP $0EEC  ; ROM $0EAD: C3 EC 0E
NATIVE_0EB0:
        LD A,($200B)  ; ROM $0EB0: 3A 0B 20
        AND A  ; ROM $0EB3: A7
        JP Z,$0EDE  ; ROM $0EB4: CA DE 0E
        CALL $1040  ; ROM $0EB7: CD 40 10
        CALL $13A0  ; ROM $0EBA: CD A0 13
        CALL $0FB7  ; ROM $0EBD: CD B7 0F
        CALL $14B0  ; ROM $0EC0: CD B0 14
        CALL $1529  ; ROM $0EC3: CD 29 15
        CALL $1063  ; ROM $0EC6: CD 63 10
        LD ($2052),HL  ; ROM $0EC9: 22 52 20
        CALL $1260  ; ROM $0ECC: CD 60 12
        LD HL,$0000  ; ROM $0ECF: 21 00 00
        LD ($2033),HL  ; ROM $0ED2: 22 33 20
        LD HL,($2052)  ; ROM $0ED5: 2A 52 20
        CALL $112D  ; ROM $0ED8: CD 2D 11
        JP $0EEC  ; ROM $0EDB: C3 EC 0E
NATIVE_0EDE:
        LD HL,($2052)  ; ROM $0EDE: 2A 52 20
        PUSH HL  ; ROM $0EE1: E5
        CALL $10D0  ; ROM $0EE2: CD D0 10
        CALL $1109  ; ROM $0EE5: CD 09 11
        POP HL  ; ROM $0EE8: E1
        CALL $107B  ; ROM $0EE9: CD 7B 10
NATIVE_0EEC:
        CALL $1698  ; ROM $0EEC: CD 98 16
        POP HL  ; ROM $0EEF: E1
        POP DE  ; ROM $0EF0: D1
        POP BC  ; ROM $0EF1: C1
        POP AF  ; ROM $0EF2: F1
        EI  ; ROM $0EF3: FB
        RET  ; ROM $0EF4: C9
NATIVE_0EF5:
        LD HL,$2002  ; ROM $0EF5: 21 02 20
        LD A,(HL)  ; ROM $0EF8: 7E
        AND A  ; ROM $0EF9: A7
        JP Z,$0EFF  ; ROM $0EFA: CA FF 0E
        DEC (HL)  ; ROM $0EFD: 35
        RET  ; ROM $0EFE: C9
NATIVE_0EFF:
        INC HL  ; ROM $0EFF: 23
        LD A,(HL)  ; ROM $0F00: 7E
        AND A  ; ROM $0F01: A7
        JP Z,$0F0C  ; ROM $0F02: CA 0C 0F
        DEC (HL)  ; ROM $0F05: 35
        DEC HL  ; ROM $0F06: 2B
        LD A,($2005)  ; ROM $0F07: 3A 05 20
        LD (HL),A  ; ROM $0F0A: 77
        RET  ; ROM $0F0B: C9
NATIVE_0F0C:
        INC HL  ; ROM $0F0C: 23
        LD A,(HL)  ; ROM $0F0D: 7E
        AND A  ; ROM $0F0E: A7
        JP Z,$0F18  ; ROM $0F0F: CA 18 0F
        DEC (HL)  ; ROM $0F12: 35
        LD A,$00  ; ROM $0F13: 3E 00
        OUT ($05),A  ; ROM $0F15: D3 05
        RET  ; ROM $0F17: C9
NATIVE_0F18:
        LD HL,($2000)  ; ROM $0F18: 2A 00 20
NATIVE_0F1B:
        LD A,(HL)  ; ROM $0F1B: 7E
        AND A  ; ROM $0F1C: A7
        JP NZ,$0F2C  ; ROM $0F1D: C2 2C 0F
        LD A,$00  ; ROM $0F20: 3E 00
        OUT ($05),A  ; ROM $0F22: D3 05
        LD A,($200A)  ; ROM $0F24: 3A 0A 20
        AND A  ; ROM $0F27: A7
        RET NZ  ; ROM $0F28: C0
        OUT ($03),A  ; ROM $0F29: D3 03
        RET  ; ROM $0F2B: C9
NATIVE_0F2C:
        JP P,$0F3B  ; ROM $0F2C: F2 3B 0F
        AND $7F  ; ROM $0F2F: E6 7F
        LD ($2005),A  ; ROM $0F31: 32 05 20
        INC HL  ; ROM $0F34: 23
        LD ($2000),HL  ; ROM $0F35: 22 00 20
        JP $0F1B  ; ROM $0F38: C3 1B 0F
NATIVE_0F3B:
        LD ($2003),A  ; ROM $0F3B: 32 03 20
        INC HL  ; ROM $0F3E: 23
        LD A,($2005)  ; ROM $0F3F: 3A 05 20
        DEC A  ; ROM $0F42: 3D
        LD ($2002),A  ; ROM $0F43: 32 02 20
        LD A,$01  ; ROM $0F46: 3E 01
        LD ($2004),A  ; ROM $0F48: 32 04 20
        LD A,(HL)  ; ROM $0F4B: 7E
        INC HL  ; ROM $0F4C: 23
        LD ($2000),HL  ; ROM $0F4D: 22 00 20
        AND $7F  ; ROM $0F50: E6 7F
        RLCA  ; ROM $0F52: 07
        LD C,A  ; ROM $0F53: 4F
        LD B,$00  ; ROM $0F54: 06 00
        LD HL,$1D50  ; ROM $0F56: 21 50 1D
        ADD HL,BC  ; ROM $0F59: 09
        LD A,(HL)  ; ROM $0F5A: 7E
        OUT ($05),A  ; ROM $0F5B: D3 05
        INC HL  ; ROM $0F5D: 23
        LD A,(HL)  ; ROM $0F5E: 7E
        OUT ($06),A  ; ROM $0F5F: D3 06
        RET  ; ROM $0F61: C9
NATIVE_0F62:
        LD SP,$2400  ; ROM $0F62: 31 00 24
        CALL $1249  ; ROM $0F65: CD 49 12
        XOR A  ; ROM $0F68: AF
        LD B,$13  ; ROM $0F69: 06 13
        LD DE,$2000  ; ROM $0F6B: 11 00 20
NATIVE_0F6E:
        LD (DE),A  ; ROM $0F6E: 12
        INC DE  ; ROM $0F6F: 13
        DEC B  ; ROM $0F70: 05
        JP NZ,$0F6E  ; ROM $0F71: C2 6E 0F
        DEC A  ; ROM $0F74: 3D
        LD (DE),A  ; ROM $0F75: 12
        INC DE  ; ROM $0F76: 13
        LD (DE),A  ; ROM $0F77: 12
        LD HL,$1A91  ; ROM $0F78: 21 91 1A
        LD ($2006),HL  ; ROM $0F7B: 22 06 20
NATIVE_0F7E:
        LD HL,$0F7E  ; ROM $0F7E: 21 7E 0F
        PUSH HL  ; ROM $0F81: E5
        EI  ; ROM $0F82: FB
        OUT ($04),A  ; ROM $0F83: D3 04
        LD HL,($2006)  ; ROM $0F85: 2A 06 20
        LD A,(HL)  ; ROM $0F88: 7E
        AND A  ; ROM $0F89: A7
        JP Z,$0F9F  ; ROM $0F8A: CA 9F 0F
        INC HL  ; ROM $0F8D: 23
        LD ($2006),HL  ; ROM $0F8E: 22 06 20
        EX DE,HL  ; ROM $0F91: EB
        LD HL,$1951  ; ROM $0F92: 21 51 19
        RLCA  ; ROM $0F95: 07
        LD C,A  ; ROM $0F96: 4F
        LD B,$00  ; ROM $0F97: 06 00
        ADD HL,BC  ; ROM $0F99: 09
        LD A,(HL)  ; ROM $0F9A: 7E
        INC HL  ; ROM $0F9B: 23
        LD H,(HL)  ; ROM $0F9C: 66
        LD L,A  ; ROM $0F9D: 6F
        JP (HL)  ; ROM $0F9E: E9
NATIVE_0F9F:
        CALL $12F3  ; ROM $0F9F: CD F3 12
        CALL $171A  ; ROM $0FA2: CD 1A 17
        CALL $16F6  ; ROM $0FA5: CD F6 16
        CALL $14EB  ; ROM $0FA8: CD EB 14
        LD A,($200A)  ; ROM $0FAB: 3A 0A 20
        AND A  ; ROM $0FAE: A7
        RET Z  ; ROM $0FAF: C8
        CALL $155A  ; ROM $0FB0: CD 5A 15
        CALL $16DD  ; ROM $0FB3: CD DD 16
        RET  ; ROM $0FB6: C9
NATIVE_0FB7:
        LD HL,$2086  ; ROM $0FB7: 21 86 20
NATIVE_0FBA:
        LD DE,$000B  ; ROM $0FBA: 11 0B 00
        ADD HL,DE  ; ROM $0FBD: 19
        PUSH HL  ; ROM $0FBE: E5
        CALL $0FD8  ; ROM $0FBF: CD D8 0F
        POP HL  ; ROM $0FC2: E1
        LD BC,$00EF  ; ROM $0FC3: 01 EF 00
        CP $70  ; ROM $0FC6: FE 70
        JP NC,$0FCD  ; ROM $0FC8: D2 CD 0F
        LD B,$10  ; ROM $0FCB: 06 10
NATIVE_0FCD:
        LD A,(HL)  ; ROM $0FCD: 7E
        AND C  ; ROM $0FCE: A1
        OR B  ; ROM $0FCF: B0
        LD (HL),A  ; ROM $0FD0: 77
        LD A,L  ; ROM $0FD1: 7D
        CP $B2  ; ROM $0FD2: FE B2
        JP NZ,$0FBA  ; ROM $0FD4: C2 BA 0F
        RET  ; ROM $0FD7: C9
NATIVE_0FD8:
        LD A,(HL)  ; ROM $0FD8: 7E
        AND A  ; ROM $0FD9: A7
        RET P  ; ROM $0FDA: F0
        INC HL  ; ROM $0FDB: 23
        LD A,(HL)  ; ROM $0FDC: 7E
        INC HL  ; ROM $0FDD: 23
        ADD A,(HL)  ; ROM $0FDE: 86
        LD (HL),A  ; ROM $0FDF: 77
        INC HL  ; ROM $0FE0: 23
        LD A,(HL)  ; ROM $0FE1: 7E
        INC HL  ; ROM $0FE2: 23
        ADD A,(HL)  ; ROM $0FE3: 86
        LD (HL),A  ; ROM $0FE4: 77
        RET  ; ROM $0FE5: C9
NATIVE_0FE6:
        LD HL,$204B  ; ROM $0FE6: 21 4B 20
        LD A,(HL)  ; ROM $0FE9: 7E
        AND A  ; ROM $0FEA: A7
        RET NZ  ; ROM $0FEB: C0
        LD B,A  ; ROM $0FEC: 47
        LD HL,$2009  ; ROM $0FED: 21 09 20
        DEC (HL)  ; ROM $0FF0: 35
        JP NZ,$1014  ; ROM $0FF1: C2 14 10
        LD (HL),$1E  ; ROM $0FF4: 36 1E
        LD A,($2045)  ; ROM $0FF6: 3A 45 20
        AND A  ; ROM $0FF9: A7
        JP NZ,$100E  ; ROM $0FFA: C2 0E 10
        LD HL,$2008  ; ROM $0FFD: 21 08 20

        ORG $1000
; Device romf.cpu, SHA1 b18e8ac9df40c4687ac1acd5174eb99f2ef60081
        LD A,(HL)  ; ROM $1000: 7E
        AND A  ; ROM $1001: A7
        JP Z,$100E  ; ROM $1002: CA 0E 10
        ADD A,$99  ; ROM $1005: C6 99
        DAA  ; ROM $1007: 27
        LD (HL),A  ; ROM $1008: 77
        JP NZ,$100E  ; ROM $1009: C2 0E 10
        LD B,$01  ; ROM $100C: 06 01
NATIVE_100E:
        LD HL,$2022  ; ROM $100E: 21 22 20
        CALL $1032  ; ROM $1011: CD 32 10
NATIVE_1014:
        LD HL,$2023  ; ROM $1014: 21 23 20
        CALL $1032  ; ROM $1017: CD 32 10
        INC HL  ; ROM $101A: 23
        CALL $1032  ; ROM $101B: CD 32 10
        INC HL  ; ROM $101E: 23
        CALL $1032  ; ROM $101F: CD 32 10
        INC HL  ; ROM $1022: 23
        CALL $1032  ; ROM $1023: CD 32 10
        INC HL  ; ROM $1026: 23
        CALL $1032  ; ROM $1027: CD 32 10
        INC HL  ; ROM $102A: 23
        CALL $1032  ; ROM $102B: CD 32 10
        LD ($204B),A  ; ROM $102E: 32 4B 20
        RET  ; ROM $1031: C9
NATIVE_1032:
        LD A,(HL)  ; ROM $1032: 7E
        AND A  ; ROM $1033: A7
        JP Z,$103C  ; ROM $1034: CA 3C 10
        DEC (HL)  ; ROM $1037: 35
        JP NZ,$103C  ; ROM $1038: C2 3C 10
        SCF  ; ROM $103B: 37
NATIVE_103C:
        LD A,B  ; ROM $103C: 78
        RLA  ; ROM $103D: 17
        LD B,A  ; ROM $103E: 47
        RET  ; ROM $103F: C9
NATIVE_1040:
        LD HL,$2086  ; ROM $1040: 21 86 20
NATIVE_1043:
        LD DE,$000B  ; ROM $1043: 11 0B 00
        ADD HL,DE  ; ROM $1046: 19
        PUSH HL  ; ROM $1047: E5
        PUSH HL  ; ROM $1048: E5
        CALL $10A6  ; ROM $1049: CD A6 10
        POP HL  ; ROM $104C: E1
        LD A,L  ; ROM $104D: 7D
        CP $B2  ; ROM $104E: FE B2
        JP NZ,$1043  ; ROM $1050: C2 43 10
        POP HL  ; ROM $1053: E1
        CALL $120D  ; ROM $1054: CD 0D 12
        POP HL  ; ROM $1057: E1
        CALL $120D  ; ROM $1058: CD 0D 12
        POP HL  ; ROM $105B: E1
        CALL $120D  ; ROM $105C: CD 0D 12
        POP HL  ; ROM $105F: E1
        JP $120D  ; ROM $1060: C3 0D 12
NATIVE_1063:
        LD DE,$2054  ; ROM $1063: 11 54 20
        LD A,(DE)  ; ROM $1066: 1A
        INC A  ; ROM $1067: 3C
        CP $03  ; ROM $1068: FE 03
        JP NZ,$106E  ; ROM $106A: C2 6E 10
        XOR A  ; ROM $106D: AF
NATIVE_106E:
        LD (DE),A  ; ROM $106E: 12
        LD HL,$2049  ; ROM $106F: 21 49 20
        LD DE,$0012  ; ROM $1072: 11 12 00
NATIVE_1075:
        ADD HL,DE  ; ROM $1075: 19
        DEC A  ; ROM $1076: 3D
        JP P,$1075  ; ROM $1077: F2 75 10
        RET  ; ROM $107A: C9
NATIVE_107B:
        LD A,(HL)  ; ROM $107B: 7E
        AND $20  ; ROM $107C: E6 20
        RET Z  ; ROM $107E: C8
        LD A,(HL)  ; ROM $107F: 7E
        AND $9F  ; ROM $1080: E6 9F
        LD (HL),A  ; ROM $1082: 77
        LD BC,$0006  ; ROM $1083: 01 06 00
        ADD HL,BC  ; ROM $1086: 09
        LD DE,$2033  ; ROM $1087: 11 33 20
        CALL $1091  ; ROM $108A: CD 91 10
        INC HL  ; ROM $108D: 23
        INC HL  ; ROM $108E: 23
        INC HL  ; ROM $108F: 23
        INC HL  ; ROM $1090: 23
NATIVE_1091:
        LD A,(DE)  ; ROM $1091: 1A
        INC DE  ; ROM $1092: 13
        LD (HL),A  ; ROM $1093: 77
        INC HL  ; ROM $1094: 23
        LD A,(DE)  ; ROM $1095: 1A
        INC DE  ; ROM $1096: 13
        LD (HL),A  ; ROM $1097: 77
        INC HL  ; ROM $1098: 23
        INC DE  ; ROM $1099: 13
        INC DE  ; ROM $109A: 13
        INC DE  ; ROM $109B: 13
        LD A,(DE)  ; ROM $109C: 1A
        INC DE  ; ROM $109D: 13
        INC A  ; ROM $109E: 3C
        LD (HL),A  ; ROM $109F: 77
        INC HL  ; ROM $10A0: 23
        LD A,(DE)  ; ROM $10A1: 1A
        INC DE  ; ROM $10A2: 13
        LD (HL),A  ; ROM $10A3: 77
        INC HL  ; ROM $10A4: 23
        RET  ; ROM $10A5: C9
NATIVE_10A6:
        LD A,($200B)  ; ROM $10A6: 3A 0B 20
        XOR (HL)  ; ROM $10A9: AE
        AND $10  ; ROM $10AA: E6 10
        RET NZ  ; ROM $10AC: C0
        LD A,(HL)  ; ROM $10AD: 7E
        AND $20  ; ROM $10AE: E6 20
        RET Z  ; ROM $10B0: C8
        LD A,(HL)  ; ROM $10B1: 7E
        AND $40  ; ROM $10B2: E6 40
        JP NZ,$10B9  ; ROM $10B4: C2 B9 10
        LD (HL),$00  ; ROM $10B7: 36 00
NATIVE_10B9:
        LD BC,$0005  ; ROM $10B9: 01 05 00
        ADD HL,BC  ; ROM $10BC: 09
        LD E,(HL)  ; ROM $10BD: 5E
        INC HL  ; ROM $10BE: 23
        LD D,(HL)  ; ROM $10BF: 56
        INC HL  ; ROM $10C0: 23
        EX DE,HL  ; ROM $10C1: EB
        CALL $10C8  ; ROM $10C2: CD C8 10
        LD C,$1F  ; ROM $10C5: 0E 1F
        ADD HL,BC  ; ROM $10C7: 09
NATIVE_10C8:
        LD A,(DE)  ; ROM $10C8: 1A
        INC DE  ; ROM $10C9: 13
        LD (HL),A  ; ROM $10CA: 77
        INC HL  ; ROM $10CB: 23
        LD A,(DE)  ; ROM $10CC: 1A
        INC DE  ; ROM $10CD: 13
        LD (HL),A  ; ROM $10CE: 77
        RET  ; ROM $10CF: C9
NATIVE_10D0:
        LD A,(HL)  ; ROM $10D0: 7E
        AND $20  ; ROM $10D1: E6 20
        RET Z  ; ROM $10D3: C8
        INC HL  ; ROM $10D4: 23
        LD BC,$0005  ; ROM $10D5: 01 05 00
        ADD HL,BC  ; ROM $10D8: 09
        LD E,(HL)  ; ROM $10D9: 5E
        INC HL  ; ROM $10DA: 23
        LD D,(HL)  ; ROM $10DB: 56
        INC HL  ; ROM $10DC: 23
        LD A,E  ; ROM $10DD: 7B
        OR D  ; ROM $10DE: B2
        RET Z  ; ROM $10DF: C8
        PUSH DE  ; ROM $10E0: D5
        LD E,(HL)  ; ROM $10E1: 5E
        INC HL  ; ROM $10E2: 23
        LD D,(HL)  ; ROM $10E3: 56
        ADD HL,BC  ; ROM $10E4: 09
        EX (SP),HL  ; ROM $10E5: E3
        CALL $10F6  ; ROM $10E6: CD F6 10
        POP HL  ; ROM $10E9: E1
        LD E,(HL)  ; ROM $10EA: 5E
        INC HL  ; ROM $10EB: 23
        LD D,(HL)  ; ROM $10EC: 56
        INC HL  ; ROM $10ED: 23
        LD A,E  ; ROM $10EE: 7B
        OR D  ; ROM $10EF: B2
        RET Z  ; ROM $10F0: C8
        PUSH DE  ; ROM $10F1: D5
        LD E,(HL)  ; ROM $10F2: 5E
        INC HL  ; ROM $10F3: 23
        LD D,(HL)  ; ROM $10F4: 56
        POP HL  ; ROM $10F5: E1
NATIVE_10F6:
        LD BC,$0020  ; ROM $10F6: 01 20 00
NATIVE_10F9:
        PUSH HL  ; ROM $10F9: E5
        LD A,E  ; ROM $10FA: 7B
NATIVE_10FB:
        LD (HL),$00  ; ROM $10FB: 36 00
        INC HL  ; ROM $10FD: 23
        DEC A  ; ROM $10FE: 3D
        JP NZ,$10FB  ; ROM $10FF: C2 FB 10
        POP HL  ; ROM $1102: E1
        ADD HL,BC  ; ROM $1103: 09
        DEC D  ; ROM $1104: 15
        JP NZ,$10F9  ; ROM $1105: C2 F9 10
        RET  ; ROM $1108: C9
NATIVE_1109:
        LD HL,$2033  ; ROM $1109: 21 33 20
NATIVE_110C:
        LD E,(HL)  ; ROM $110C: 5E
        INC HL  ; ROM $110D: 23
        LD D,(HL)  ; ROM $110E: 56
        INC HL  ; ROM $110F: 23
        LD A,D  ; ROM $1110: 7A
        OR E  ; ROM $1111: B3
        RET Z  ; ROM $1112: C8
        PUSH DE  ; ROM $1113: D5
        LD A,(HL)  ; ROM $1114: 7E
        INC HL  ; ROM $1115: 23
        OUT ($01),A  ; ROM $1116: D3 01
        LD E,(HL)  ; ROM $1118: 5E
        INC HL  ; ROM $1119: 23
        LD D,(HL)  ; ROM $111A: 56
        INC HL  ; ROM $111B: 23
        LD C,(HL)  ; ROM $111C: 4E
        INC HL  ; ROM $111D: 23
        LD B,(HL)  ; ROM $111E: 46
        INC HL  ; ROM $111F: 23
        EX (SP),HL  ; ROM $1120: E3
        AND $08  ; ROM $1121: E6 08
        CALL Z,$1194  ; ROM $1123: CC 94 11
        CALL NZ,$11EB  ; ROM $1126: C4 EB 11
        POP HL  ; ROM $1129: E1
        JP $110C  ; ROM $112A: C3 0C 11
NATIVE_112D:
        LD A,(HL)  ; ROM $112D: 7E
        AND $40  ; ROM $112E: E6 40
        RET Z  ; ROM $1130: C8
        LD A,(HL)  ; ROM $1131: 7E
        AND $BF  ; ROM $1132: E6 BF
        OR $20  ; ROM $1134: F6 20
        LD (HL),A  ; ROM $1136: 77
        AND $08  ; ROM $1137: E6 08
        LD B,A  ; ROM $1139: 47
        INC HL  ; ROM $113A: 23
        INC HL  ; ROM $113B: 23
        LD E,(HL)  ; ROM $113C: 5E
        INC HL  ; ROM $113D: 23
        LD A,E  ; ROM $113E: 7B
        AND $07  ; ROM $113F: E6 07
        DEC B  ; ROM $1141: 05
        JP M,$1146  ; ROM $1142: FA 46 11
        CPL  ; ROM $1145: 2F
NATIVE_1146:
        LD ($2035),A  ; ROM $1146: 32 35 20
        LD ($203C),A  ; ROM $1149: 32 3C 20
        LD D,(HL)  ; ROM $114C: 56
        INC HL  ; ROM $114D: 23
        CALL $11D9  ; ROM $114E: CD D9 11
        EX DE,HL  ; ROM $1151: EB
        LD ($2033),HL  ; ROM $1152: 22 33 20
        EX DE,HL  ; ROM $1155: EB
        PUSH DE  ; ROM $1156: D5
        CALL $11B3  ; ROM $1157: CD B3 11
        INC HL  ; ROM $115A: 23
        INC HL  ; ROM $115B: 23
        INC HL  ; ROM $115C: 23
        INC HL  ; ROM $115D: 23
        PUSH HL  ; ROM $115E: E5
        LD HL,$2036  ; ROM $115F: 21 36 20
        CALL $1187  ; ROM $1162: CD 87 11
        POP HL  ; ROM $1165: E1
        POP BC  ; ROM $1166: C1
        LD E,(HL)  ; ROM $1167: 5E
        INC HL  ; ROM $1168: 23
        LD A,E  ; ROM $1169: 7B
        AND A  ; ROM $116A: A7
        RET Z  ; ROM $116B: C8
        LD D,$00  ; ROM $116C: 16 00
        LD A,$05  ; ROM $116E: 3E 05
        EX DE,HL  ; ROM $1170: EB
NATIVE_1171:
        ADD HL,HL  ; ROM $1171: 29
        DEC A  ; ROM $1172: 3D
        JP NZ,$1171  ; ROM $1173: C2 71 11
        ADD HL,BC  ; ROM $1176: 09
        EX DE,HL  ; ROM $1177: EB
        LD A,(HL)  ; ROM $1178: 7E
        INC HL  ; ROM $1179: 23
        ADD A,E  ; ROM $117A: 83
        LD E,A  ; ROM $117B: 5F
        EX DE,HL  ; ROM $117C: EB
        LD ($203A),HL  ; ROM $117D: 22 3A 20
        EX DE,HL  ; ROM $1180: EB
        CALL $11B3  ; ROM $1181: CD B3 11
        LD HL,$203D  ; ROM $1184: 21 3D 20
NATIVE_1187:
        LD (HL),E  ; ROM $1187: 73
        INC HL  ; ROM $1188: 23
        LD (HL),D  ; ROM $1189: 72
        INC HL  ; ROM $118A: 23
        LD (HL),C  ; ROM $118B: 71
        INC HL  ; ROM $118C: 23
        LD (HL),B  ; ROM $118D: 70
        INC HL  ; ROM $118E: 23
        XOR A  ; ROM $118F: AF
        LD (HL),A  ; ROM $1190: 77
        INC HL  ; ROM $1191: 23
        LD (HL),A  ; ROM $1192: 77
        RET  ; ROM $1193: C9
NATIVE_1194:
        PUSH BC  ; ROM $1194: C5
        PUSH HL  ; ROM $1195: E5
NATIVE_1196:
        LD A,(DE)  ; ROM $1196: 1A
        INC DE  ; ROM $1197: 13
        OUT ($02),A  ; ROM $1198: D3 02
        IN A,($03)  ; ROM $119A: DB 03
        LD (HL),A  ; ROM $119C: 77
        INC HL  ; ROM $119D: 23
        DEC C  ; ROM $119E: 0D
        JP NZ,$1196  ; ROM $119F: C2 96 11
        XOR A  ; ROM $11A2: AF
        OUT ($02),A  ; ROM $11A3: D3 02
        IN A,($03)  ; ROM $11A5: DB 03
        LD (HL),A  ; ROM $11A7: 77
        POP HL  ; ROM $11A8: E1
        LD BC,$0020  ; ROM $11A9: 01 20 00
        ADD HL,BC  ; ROM $11AC: 09
        POP BC  ; ROM $11AD: C1
        DEC B  ; ROM $11AE: 05
        JP NZ,$1194  ; ROM $11AF: C2 94 11
        RET  ; ROM $11B2: C9
NATIVE_11B3:
        LD E,(HL)  ; ROM $11B3: 5E
        INC HL  ; ROM $11B4: 23
        PUSH HL  ; ROM $11B5: E5
        LD D,$00  ; ROM $11B6: 16 00
        LD HL,$0301  ; ROM $11B8: 21 01 03
        ADD HL,DE  ; ROM $11BB: 19
        ADD HL,DE  ; ROM $11BC: 19
        LD E,(HL)  ; ROM $11BD: 5E
        INC HL  ; ROM $11BE: 23
        LD D,(HL)  ; ROM $11BF: 56
        EX DE,HL  ; ROM $11C0: EB
        EX (SP),HL  ; ROM $11C1: E3
        LD E,(HL)  ; ROM $11C2: 5E
        INC HL  ; ROM $11C3: 23
        EX (SP),HL  ; ROM $11C4: E3
        LD D,$00  ; ROM $11C5: 16 00
        ADD HL,DE  ; ROM $11C7: 19
        ADD HL,DE  ; ROM $11C8: 19
        LD E,(HL)  ; ROM $11C9: 5E
        INC HL  ; ROM $11CA: 23
        LD D,(HL)  ; ROM $11CB: 56
        POP HL  ; ROM $11CC: E1
        EX DE,HL  ; ROM $11CD: EB
        LD C,(HL)  ; ROM $11CE: 4E
        INC HL  ; ROM $11CF: 23
        LD B,(HL)  ; ROM $11D0: 46
        INC HL  ; ROM $11D1: 23
        EX DE,HL  ; ROM $11D2: EB
        RET  ; ROM $11D3: C9
NATIVE_11D4:
        LD A,E  ; ROM $11D4: 7B
        AND $07  ; ROM $11D5: E6 07
        OUT ($01),A  ; ROM $11D7: D3 01
NATIVE_11D9:
        LD B,$03  ; ROM $11D9: 06 03
NATIVE_11DB:
        XOR A  ; ROM $11DB: AF
        LD A,D  ; ROM $11DC: 7A
        RRA  ; ROM $11DD: 1F
        LD D,A  ; ROM $11DE: 57
        LD A,E  ; ROM $11DF: 7B
        RRA  ; ROM $11E0: 1F
        LD E,A  ; ROM $11E1: 5F
        DEC B  ; ROM $11E2: 05
        JP NZ,$11DB  ; ROM $11E3: C2 DB 11
        LD A,D  ; ROM $11E6: 7A
        ADD A,$24  ; ROM $11E7: C6 24
        LD D,A  ; ROM $11E9: 57
        RET  ; ROM $11EA: C9
NATIVE_11EB:
        LD A,C  ; ROM $11EB: 79
        ADD A,L  ; ROM $11EC: 85
        LD L,A  ; ROM $11ED: 6F
NATIVE_11EE:
        PUSH BC  ; ROM $11EE: C5
        PUSH HL  ; ROM $11EF: E5
NATIVE_11F0:
        LD A,(DE)  ; ROM $11F0: 1A
        INC DE  ; ROM $11F1: 13
        OUT ($02),A  ; ROM $11F2: D3 02
        IN A,($03)  ; ROM $11F4: DB 03
        LD (HL),A  ; ROM $11F6: 77
        DEC HL  ; ROM $11F7: 2B
        DEC C  ; ROM $11F8: 0D
        JP NZ,$11F0  ; ROM $11F9: C2 F0 11
        XOR A  ; ROM $11FC: AF
        OUT ($02),A  ; ROM $11FD: D3 02
        IN A,($03)  ; ROM $11FF: DB 03
        LD (HL),A  ; ROM $1201: 77
        POP HL  ; ROM $1202: E1
        LD BC,$0020  ; ROM $1203: 01 20 00
        ADD HL,BC  ; ROM $1206: 09
        POP BC  ; ROM $1207: C1
        DEC B  ; ROM $1208: 05
        JP NZ,$11EE  ; ROM $1209: C2 EE 11
        RET  ; ROM $120C: C9
NATIVE_120D:
        LD A,($200B)  ; ROM $120D: 3A 0B 20
        XOR (HL)  ; ROM $1210: AE
        AND $10  ; ROM $1211: E6 10
        RET NZ  ; ROM $1213: C0
        LD A,(HL)  ; ROM $1214: 7E
        AND $40  ; ROM $1215: E6 40
        RET Z  ; ROM $1217: C8
        LD A,(HL)  ; ROM $1218: 7E
        OR $20  ; ROM $1219: F6 20
        LD (HL),A  ; ROM $121B: 77
        INC HL  ; ROM $121C: 23
        INC HL  ; ROM $121D: 23
        LD E,(HL)  ; ROM $121E: 5E
        INC HL  ; ROM $121F: 23
        INC HL  ; ROM $1220: 23
        LD D,(HL)  ; ROM $1221: 56
        INC HL  ; ROM $1222: 23
        CALL $11D4  ; ROM $1223: CD D4 11
        LD (HL),E  ; ROM $1226: 73
        INC HL  ; ROM $1227: 23
        LD (HL),D  ; ROM $1228: 72
        INC HL  ; ROM $1229: 23
        EX DE,HL  ; ROM $122A: EB
        CALL $1232  ; ROM $122B: CD 32 12
        LD BC,$001F  ; ROM $122E: 01 1F 00
        ADD HL,BC  ; ROM $1231: 09
NATIVE_1232:
        LD A,(HL)  ; ROM $1232: 7E
        LD (DE),A  ; ROM $1233: 12
        INC DE  ; ROM $1234: 13
        LD A,$03  ; ROM $1235: 3E 03
        OUT ($02),A  ; ROM $1237: D3 02
        IN A,($03)  ; ROM $1239: DB 03
        OR (HL)  ; ROM $123B: B6
        LD (HL),A  ; ROM $123C: 77
        INC HL  ; ROM $123D: 23
        LD A,(HL)  ; ROM $123E: 7E
        LD (DE),A  ; ROM $123F: 12
        INC DE  ; ROM $1240: 13
        XOR A  ; ROM $1241: AF
        OUT ($02),A  ; ROM $1242: D3 02
        IN A,($03)  ; ROM $1244: DB 03
        OR (HL)  ; ROM $1246: B6
        LD (HL),A  ; ROM $1247: 77
        RET  ; ROM $1248: C9
NATIVE_1249:
        DI  ; ROM $1249: F3
        POP HL  ; ROM $124A: E1
        LD BC,$0000  ; ROM $124B: 01 00 00
        LD DE,$0000  ; ROM $124E: 11 00 00
        LD SP,$4020  ; ROM $1251: 31 20 40
        LD A,$10  ; ROM $1254: 3E 10
NATIVE_1256:
        PUSH BC  ; ROM $1256: C5
        INC DE  ; ROM $1257: 13
        CP D  ; ROM $1258: BA
        JP NZ,$1256  ; ROM $1259: C2 56 12
        LD SP,$2400  ; ROM $125C: 31 00 24
        JP (HL)  ; ROM $125F: E9
NATIVE_1260:
        LD A,(HL)  ; ROM $1260: 7E
        AND A  ; ROM $1261: A7
        RET P  ; ROM $1262: F0
        AND $04  ; ROM $1263: E6 04
        LD BC,$0000  ; ROM $1265: 01 00 00
        LD DE,$FC04  ; ROM $1268: 11 04 FC
        JP Z,$1271  ; ROM $126B: CA 71 12
        LD DE,$FA06  ; ROM $126E: 11 06 FA
NATIVE_1271:
        INC HL  ; ROM $1271: 23
        LD A,(HL)  ; ROM $1272: 7E
        AND $0F  ; ROM $1273: E6 0F
        JP Z,$12A9  ; ROM $1275: CA A9 12
        RRA  ; ROM $1278: 1F
        JP NC,$127D  ; ROM $1279: D2 7D 12
        LD B,D  ; ROM $127C: 42
NATIVE_127D:
        RRA  ; ROM $127D: 1F
        JP NC,$1282  ; ROM $127E: D2 82 12
        LD B,E  ; ROM $1281: 43
NATIVE_1282:
        RRA  ; ROM $1282: 1F
        JP NC,$1287  ; ROM $1283: D2 87 12
        LD C,D  ; ROM $1286: 4A
NATIVE_1287:
        RRA  ; ROM $1287: 1F
        JP NC,$128C  ; ROM $1288: D2 8C 12
        LD C,E  ; ROM $128B: 4B
NATIVE_128C:
        LD A,C  ; ROM $128C: 79
        LD C,$00  ; ROM $128D: 0E 00
        INC HL  ; ROM $128F: 23
        AND A  ; ROM $1290: A7
        CALL NZ,$12D0  ; ROM $1291: C4 D0 12
        INC HL  ; ROM $1294: 23
        LD A,B  ; ROM $1295: 78
        AND A  ; ROM $1296: A7
        CALL NZ,$12C6  ; ROM $1297: C4 C6 12
        DEC HL  ; ROM $129A: 2B
        DEC HL  ; ROM $129B: 2B
        LD A,C  ; ROM $129C: 79
        AND A  ; ROM $129D: A7
        JP Z,$12A9  ; ROM $129E: CA A9 12
        DEC HL  ; ROM $12A1: 2B
NATIVE_12A2:
        LD A,(HL)  ; ROM $12A2: 7E
        AND $ED  ; ROM $12A3: E6 ED
        OR $60  ; ROM $12A5: F6 60
        LD (HL),A  ; ROM $12A7: 77
        RET  ; ROM $12A8: C9
NATIVE_12A9:
        DEC HL  ; ROM $12A9: 2B
        LD A,(HL)  ; ROM $12AA: 7E
        AND $02  ; ROM $12AB: E6 02
        JP NZ,$12A2  ; ROM $12AD: C2 A2 12
        LD D,H  ; ROM $12B0: 54
        LD E,L  ; ROM $12B1: 5D
        LD BC,$000C  ; ROM $12B2: 01 0C 00
        ADD HL,BC  ; ROM $12B5: 09
        LD A,(HL)  ; ROM $12B6: 7E
        CP $08  ; ROM $12B7: FE 08
        RET Z  ; ROM $12B9: C8
        LD (HL),$08  ; ROM $12BA: 36 08
        EX DE,HL  ; ROM $12BC: EB
        LD A,(HL)  ; ROM $12BD: 7E
        AND $10  ; ROM $12BE: E6 10
        RET NZ  ; ROM $12C0: C0
        LD A,(HL)  ; ROM $12C1: 7E
        OR $70  ; ROM $12C2: F6 70
        LD (HL),A  ; ROM $12C4: 77
        RET  ; ROM $12C5: C9
NATIVE_12C6:
        ADD A,(HL)  ; ROM $12C6: 86
        CP $11  ; ROM $12C7: FE 11
        RET C  ; ROM $12C9: D8
        CP $B4  ; ROM $12CA: FE B4
        RET NC  ; ROM $12CC: D0
        LD (HL),A  ; ROM $12CD: 77
        INC C  ; ROM $12CE: 0C
        RET  ; ROM $12CF: C9
NATIVE_12D0:
        ADD A,(HL)  ; ROM $12D0: 86
        PUSH HL  ; ROM $12D1: E5
        PUSH AF  ; ROM $12D2: F5
        INC HL  ; ROM $12D3: 23
        INC HL  ; ROM $12D4: 23
        INC HL  ; ROM $12D5: 23
        LD E,(HL)  ; ROM $12D6: 5E
        LD D,$00  ; ROM $12D7: 16 00
        LD A,L  ; ROM $12D9: 7D
        CP $60  ; ROM $12DA: FE 60
        LD HL,$1A60  ; ROM $12DC: 21 60 1A
        JP Z,$12E5  ; ROM $12DF: CA E5 12
        LD HL,$1A6A  ; ROM $12E2: 21 6A 1A
NATIVE_12E5:
        ADD HL,DE  ; ROM $12E5: 19
        ADD HL,DE  ; ROM $12E6: 19
        LD E,(HL)  ; ROM $12E7: 5E
        INC HL  ; ROM $12E8: 23
        LD D,(HL)  ; ROM $12E9: 56
        POP AF  ; ROM $12EA: F1
        POP HL  ; ROM $12EB: E1
        CP E  ; ROM $12EC: BB
        RET C  ; ROM $12ED: D8
        CP D  ; ROM $12EE: BA
        RET NC  ; ROM $12EF: D0
        LD (HL),A  ; ROM $12F0: 77
        INC C  ; ROM $12F1: 0C
        RET  ; ROM $12F2: C9
NATIVE_12F3:
        LD HL,$205B  ; ROM $12F3: 21 5B 20
        LD A,(HL)  ; ROM $12F6: 7E
        AND A  ; ROM $12F7: A7
        JP P,$1310  ; ROM $12F8: F2 10 13
        CALL $1339  ; ROM $12FB: CD 39 13
        LD DE,$1A46  ; ROM $12FE: 11 46 1A
        LD A,($205C)  ; ROM $1301: 3A 5C 20
        CALL $1350  ; ROM $1304: CD 50 13
        LD HL,$1998  ; ROM $1307: 21 98 19
        CALL $1399  ; ROM $130A: CD 99 13
        LD ($2065),HL  ; ROM $130D: 22 65 20
NATIVE_1310:
        LD HL,$206D  ; ROM $1310: 21 6D 20
        LD A,(HL)  ; ROM $1313: 7E
        AND A  ; ROM $1314: A7
        JP P,$132D  ; ROM $1315: F2 2D 13
        CALL $1339  ; ROM $1318: CD 39 13
        LD DE,$1A53  ; ROM $131B: 11 53 1A
        LD A,($206E)  ; ROM $131E: 3A 6E 20
        CALL $1350  ; ROM $1321: CD 50 13
        LD HL,$19A4  ; ROM $1324: 21 A4 19
        CALL $1399  ; ROM $1327: CD 99 13
        LD ($2077),HL  ; ROM $132A: 22 77 20
NATIVE_132D:
        LD HL,$207F  ; ROM $132D: 21 7F 20
        LD A,(HL)  ; ROM $1330: 7E
        AND A  ; ROM $1331: A7
        RET P  ; ROM $1332: F0
        CALL $1339  ; ROM $1333: CD 39 13
        INC HL  ; ROM $1336: 23
        LD (HL),C  ; ROM $1337: 71
        RET  ; ROM $1338: C9
NATIVE_1339:
        INC HL  ; ROM $1339: 23
        INC HL  ; ROM $133A: 23
        LD ($2050),HL  ; ROM $133B: 22 50 20
        INC HL  ; ROM $133E: 23
        LD A,(HL)  ; ROM $133F: 7E
        INC HL  ; ROM $1340: 23
        EX DE,HL  ; ROM $1341: EB
        LD HL,$1973  ; ROM $1342: 21 73 19
        LD BC,$00FF  ; ROM $1345: 01 FF 00
NATIVE_1348:
        INC C  ; ROM $1348: 0C
        CP (HL)  ; ROM $1349: BE
        INC HL  ; ROM $134A: 23
        JP C,$1348  ; ROM $134B: DA 48 13
        EX DE,HL  ; ROM $134E: EB
        RET  ; ROM $134F: C9
NATIVE_1350:
        RRA  ; ROM $1350: 1F
        RRA  ; ROM $1351: 1F
        RRA  ; ROM $1352: 1F
        RRA  ; ROM $1353: 1F
        AND $0F  ; ROM $1354: E6 0F
        JP NZ,$135B  ; ROM $1356: C2 5B 13
        LD A,$01  ; ROM $1359: 3E 01
NATIVE_135B:
        LD (HL),A  ; ROM $135B: 77
        INC HL  ; ROM $135C: 23
        PUSH AF  ; ROM $135D: F5
        PUSH HL  ; ROM $135E: E5
        LD B,(HL)  ; ROM $135F: 46
        LD (HL),C  ; ROM $1360: 71
        CALL $137A  ; ROM $1361: CD 7A 13
        POP HL  ; ROM $1364: E1
        POP AF  ; ROM $1365: F1
        LD DE,$0008  ; ROM $1366: 11 08 00
        LD B,D  ; ROM $1369: 42
        ADD HL,DE  ; ROM $136A: 19
        LD (HL),C  ; ROM $136B: 71
        CP $0B  ; ROM $136C: FE 0B
        JP M,$1373  ; ROM $136E: FA 73 13
        LD C,$05  ; ROM $1371: 0E 05
NATIVE_1373:
        DEC HL  ; ROM $1373: 2B
        LD A,(HL)  ; ROM $1374: 7E
        AND A  ; ROM $1375: A7
        RET NZ  ; ROM $1376: C0
        LD (HL),$08  ; ROM $1377: 36 08
        RET  ; ROM $1379: C9
NATIVE_137A:
        LD HL,$1A2C  ; ROM $137A: 21 2C 1A
NATIVE_137D:
        LD A,B  ; ROM $137D: 78
        CP (HL)  ; ROM $137E: BE
        JP NZ,$138F  ; ROM $137F: C2 8F 13
        INC HL  ; ROM $1382: 23
        LD A,C  ; ROM $1383: 79
        CP (HL)  ; ROM $1384: BE
        JP NZ,$1390  ; ROM $1385: C2 90 13
        LD A,(DE)  ; ROM $1388: 1A
        LD HL,($2050)  ; ROM $1389: 2A 50 20
        ADD A,(HL)  ; ROM $138C: 86
        LD (HL),A  ; ROM $138D: 77
        RET  ; ROM $138E: C9
NATIVE_138F:
        INC HL  ; ROM $138F: 23
NATIVE_1390:
        INC HL  ; ROM $1390: 23
        INC DE  ; ROM $1391: 13
        LD A,L  ; ROM $1392: 7D
        CP $06  ; ROM $1393: FE 06
        JP NZ,$137D  ; ROM $1395: C2 7D 13
        RET  ; ROM $1398: C9
NATIVE_1399:
        ADD HL,BC  ; ROM $1399: 09
        ADD HL,BC  ; ROM $139A: 09
        LD E,(HL)  ; ROM $139B: 5E
        INC HL  ; ROM $139C: 23
        LD D,(HL)  ; ROM $139D: 56
        EX DE,HL  ; ROM $139E: EB
        RET  ; ROM $139F: C9
NATIVE_13A0:
        LD A,($2043)  ; ROM $13A0: 3A 43 20
        AND A  ; ROM $13A3: A7
        RET NZ  ; ROM $13A4: C0
        LD HL,$2091  ; ROM $13A5: 21 91 20
        CALL $13BD  ; ROM $13A8: CD BD 13
        LD HL,$209C  ; ROM $13AB: 21 9C 20
        CALL $13BD  ; ROM $13AE: CD BD 13
        LD HL,$20A7  ; ROM $13B1: 21 A7 20
        CALL $13F0  ; ROM $13B4: CD F0 13
        LD HL,$20B2  ; ROM $13B7: 21 B2 20
        JP $13F0  ; ROM $13BA: C3 F0 13
NATIVE_13BD:
        LD A,(HL)  ; ROM $13BD: 7E
        AND A  ; ROM $13BE: A7
        RET P  ; ROM $13BF: F0
        CALL $1495  ; ROM $13C0: CD 95 14
        RET Z  ; ROM $13C3: C8
        CALL $146C  ; ROM $13C4: CD 6C 14
        CP $07  ; ROM $13C7: FE 07
        RET M  ; ROM $13C9: F8
        CALL $145A  ; ROM $13CA: CD 5A 14
        CP $0A  ; ROM $13CD: FE 0A
        RET M  ; ROM $13CF: F8
        SUB $09  ; ROM $13D0: D6 09
        LD HL,$1990  ; ROM $13D2: 21 90 19
        CP $04  ; ROM $13D5: FE 04
        JP M,$14A0  ; ROM $13D7: FA A0 14
        LD HL,$206E  ; ROM $13DA: 21 6E 20
        LD A,$30  ; ROM $13DD: 3E 30
        LD (HL),A  ; ROM $13DF: 77
        LD ($205C),A  ; ROM $13E0: 32 5C 20
        INC HL  ; ROM $13E3: 23
        LD A,(HL)  ; ROM $13E4: 7E
        CP $DE  ; ROM $13E5: FE DE
        JP C,$13EC  ; ROM $13E7: DA EC 13
        LD (HL),$DE  ; ROM $13EA: 36 DE
NATIVE_13EC:
        XOR A  ; ROM $13EC: AF
        JP $141F  ; ROM $13ED: C3 1F 14
NATIVE_13F0:
        LD A,(HL)  ; ROM $13F0: 7E
        AND A  ; ROM $13F1: A7
        RET P  ; ROM $13F2: F0
        CALL $1495  ; ROM $13F3: CD 95 14
        RET Z  ; ROM $13F6: C8
        CALL $146C  ; ROM $13F7: CD 6C 14
        CP $0A  ; ROM $13FA: FE 0A
        RET P  ; ROM $13FC: F0
        CALL $145A  ; ROM $13FD: CD 5A 14
        CP $07  ; ROM $1400: FE 07
        RET P  ; ROM $1402: F0
        SUB $03  ; ROM $1403: D6 03
        CP $01  ; ROM $1405: FE 01
        LD HL,$198A  ; ROM $1407: 21 8A 19
        JP P,$14A0  ; ROM $140A: F2 A0 14
        LD HL,$205C  ; ROM $140D: 21 5C 20
        LD A,$30  ; ROM $1410: 3E 30
        LD (HL),A  ; ROM $1412: 77
        LD ($206E),A  ; ROM $1413: 32 6E 20
        INC HL  ; ROM $1416: 23
        LD A,(HL)  ; ROM $1417: 7E
        CP $30  ; ROM $1418: FE 30
        JP C,$141F  ; ROM $141A: DA 1F 14
        LD (HL),$30  ; ROM $141D: 36 30
NATIVE_141F:
        LD ($2055),A  ; ROM $141F: 32 55 20
        XOR A  ; ROM $1422: AF
        LD ($2025),A  ; ROM $1423: 32 25 20
        LD ($2027),A  ; ROM $1426: 32 27 20
        LD ($2028),A  ; ROM $1429: 32 28 20
        LD ($2057),A  ; ROM $142C: 32 57 20
        LD ($2058),A  ; ROM $142F: 32 58 20
        LD ($2022),A  ; ROM $1432: 32 22 20
        INC A  ; ROM $1435: 3C
        LD ($2049),A  ; ROM $1436: 32 49 20
        LD ($2045),A  ; ROM $1439: 32 45 20
        LD ($2024),A  ; ROM $143C: 32 24 20
        LD ($2043),A  ; ROM $143F: 32 43 20
        LD A,($200A)  ; ROM $1442: 3A 0A 20
        AND A  ; ROM $1445: A7
        RET Z  ; ROM $1446: C8
        LD A,$04  ; ROM $1447: 3E 04
        LD ($2026),A  ; ROM $1449: 32 26 20
        LD A,($2055)  ; ROM $144C: 3A 55 20
        AND A  ; ROM $144F: A7
        LD A,$48  ; ROM $1450: 3E 48
        JP Z,$1457  ; ROM $1452: CA 57 14
        LD A,$88  ; ROM $1455: 3E 88
NATIVE_1457:
        OUT ($03),A  ; ROM $1457: D3 03
        RET  ; ROM $1459: C9
NATIVE_145A:
        LD A,(HL)  ; ROM $145A: 7E
        AND $BF  ; ROM $145B: E6 BF
        LD (HL),A  ; ROM $145D: 77
        LD DE,$0007  ; ROM $145E: 11 07 00
        ADD HL,DE  ; ROM $1461: 19
        XOR A  ; ROM $1462: AF
        LD (HL),A  ; ROM $1463: 77
        INC HL  ; ROM $1464: 23
        LD (HL),A  ; ROM $1465: 77
        INC HL  ; ROM $1466: 23
        LD (HL),A  ; ROM $1467: 77
        INC HL  ; ROM $1468: 23
        LD (HL),A  ; ROM $1469: 77
        LD A,B  ; ROM $146A: 78
        RET  ; ROM $146B: C9
NATIVE_146C:
        PUSH HL  ; ROM $146C: E5
        INC HL  ; ROM $146D: 23
        INC HL  ; ROM $146E: 23
        LD A,(HL)  ; ROM $146F: 7E
        PUSH HL  ; ROM $1470: E5
        LD HL,$1981  ; ROM $1471: 21 81 19
        LD B,$01  ; ROM $1474: 06 01
NATIVE_1476:
        INC B  ; ROM $1476: 04
        INC B  ; ROM $1477: 04
        INC B  ; ROM $1478: 04
        CP (HL)  ; ROM $1479: BE
        INC HL  ; ROM $147A: 23
        JP NC,$1476  ; ROM $147B: D2 76 14
        POP HL  ; ROM $147E: E1
        INC HL  ; ROM $147F: 23
        INC HL  ; ROM $1480: 23
        LD A,(HL)  ; ROM $1481: 7E
        LD HL,$1985  ; ROM $1482: 21 85 19
        LD DE,$1988  ; ROM $1485: 11 88 19
NATIVE_1488:
        DEC B  ; ROM $1488: 05
        INC DE  ; ROM $1489: 13
        INC HL  ; ROM $148A: 23
        CP (HL)  ; ROM $148B: BE
        JP C,$1488  ; ROM $148C: DA 88 14
        EX DE,HL  ; ROM $148F: EB
        SUB (HL)  ; ROM $1490: 96
        LD C,A  ; ROM $1491: 4F
        LD A,B  ; ROM $1492: 78
        POP HL  ; ROM $1493: E1
        RET  ; ROM $1494: C9
NATIVE_1495:
        PUSH HL  ; ROM $1495: E5
        LD DE,$0007  ; ROM $1496: 11 07 00
        ADD HL,DE  ; ROM $1499: 19
        LD A,(HL)  ; ROM $149A: 7E
        INC HL  ; ROM $149B: 23
        INC HL  ; ROM $149C: 23
        OR (HL)  ; ROM $149D: B6
        POP HL  ; ROM $149E: E1
        RET  ; ROM $149F: C9
NATIVE_14A0:
        INC HL  ; ROM $14A0: 23
        INC HL  ; ROM $14A1: 23
        DEC A  ; ROM $14A2: 3D
        JP NZ,$14A0  ; ROM $14A3: C2 A0 14
        LD E,(HL)  ; ROM $14A6: 5E
        INC HL  ; ROM $14A7: 23
        LD D,(HL)  ; ROM $14A8: 56
        LD L,$01  ; ROM $14A9: 2E 01
        LD H,C  ; ROM $14AB: 61
        EX DE,HL  ; ROM $14AC: EB
        JP $10F6  ; ROM $14AD: C3 F6 10
NATIVE_14B0:
        LD HL,$2086  ; ROM $14B0: 21 86 20
NATIVE_14B3:
        LD DE,$000B  ; ROM $14B3: 11 0B 00
        ADD HL,DE  ; ROM $14B6: 19
        PUSH HL  ; ROM $14B7: E5
        CALL $14C3  ; ROM $14B8: CD C3 14
        POP HL  ; ROM $14BB: E1
        LD A,L  ; ROM $14BC: 7D
        CP $B2  ; ROM $14BD: FE B2
        JP NZ,$14B3  ; ROM $14BF: C2 B3 14
        RET  ; ROM $14C2: C9
NATIVE_14C3:
        LD A,(HL)  ; ROM $14C3: 7E
        AND A  ; ROM $14C4: A7
        RET P  ; ROM $14C5: F0
        INC HL  ; ROM $14C6: 23
        INC HL  ; ROM $14C7: 23
        LD A,(HL)  ; ROM $14C8: 7E
        CP $08  ; ROM $14C9: FE 08
        JP C,$14E4  ; ROM $14CB: DA E4 14
        CP $F8  ; ROM $14CE: FE F8
        JP NC,$14E4  ; ROM $14D0: D2 E4 14
        INC HL  ; ROM $14D3: 23
        INC HL  ; ROM $14D4: 23
        LD A,(HL)  ; ROM $14D5: 7E
        CP $10  ; ROM $14D6: FE 10
        JP C,$14DE  ; ROM $14D8: DA DE 14
        CP $CC  ; ROM $14DB: FE CC
        RET C  ; ROM $14DD: D8
NATIVE_14DE:
        DEC HL  ; ROM $14DE: 2B
        LD A,(HL)  ; ROM $14DF: 7E
        CPL  ; ROM $14E0: 2F
        INC A  ; ROM $14E1: 3C
        LD (HL),A  ; ROM $14E2: 77
        RET  ; ROM $14E3: C9
NATIVE_14E4:
        DEC HL  ; ROM $14E4: 2B
        DEC HL  ; ROM $14E5: 2B
        LD A,(HL)  ; ROM $14E6: 7E
        AND $BF  ; ROM $14E7: E6 BF
        LD (HL),A  ; ROM $14E9: 77
        RET  ; ROM $14EA: C9
NATIVE_14EB:
        LD HL,$206D  ; ROM $14EB: 21 6D 20
        LD DE,$200D  ; ROM $14EE: 11 0D 20
        CALL $14FA  ; ROM $14F1: CD FA 14
        LD HL,$205B  ; ROM $14F4: 21 5B 20
        LD DE,$200E  ; ROM $14F7: 11 0E 20
NATIVE_14FA:
        LD A,(HL)  ; ROM $14FA: 7E
        AND A  ; ROM $14FB: A7
        RET P  ; ROM $14FC: F0
        AND $01  ; ROM $14FD: E6 01
        RET Z  ; ROM $14FF: C8
        INC HL  ; ROM $1500: 23
        INC HL  ; ROM $1501: 23
        INC HL  ; ROM $1502: 23
        LD A,(HL)  ; ROM $1503: 7E
        CP $17  ; ROM $1504: FE 17
        RET NC  ; ROM $1506: D0
        XOR A  ; ROM $1507: AF
        LD ($2045),A  ; ROM $1508: 32 45 20
        DEC HL  ; ROM $150B: 2B
        DEC HL  ; ROM $150C: 2B
        LD A,(HL)  ; ROM $150D: 7E
        AND $0F  ; ROM $150E: E6 0F
        OR $E0  ; ROM $1510: F6 E0
        LD (HL),A  ; ROM $1512: 77
        DEC HL  ; ROM $1513: 2B
        LD A,(HL)  ; ROM $1514: 7E
        AND $FE  ; ROM $1515: E6 FE
        LD (HL),A  ; ROM $1517: 77
        LD A,$02  ; ROM $1518: 3E 02
        LD ($2022),A  ; ROM $151A: 32 22 20
        LD A,($200A)  ; ROM $151D: 3A 0A 20
        AND A  ; ROM $1520: A7
        RET Z  ; ROM $1521: C8
        LD A,(DE)  ; ROM $1522: 1A
        INC A  ; ROM $1523: 3C
        DAA  ; ROM $1524: 27
        LD (DE),A  ; ROM $1525: 12
        JP $1C24  ; ROM $1526: C3 24 1C
NATIVE_1529:
        LD A,($2009)  ; ROM $1529: 3A 09 20
NATIVE_152C:
        SUB $05  ; ROM $152C: D6 05
        RET M  ; ROM $152E: F8
        JP NZ,$152C  ; ROM $152F: C2 2C 15
        LD HL,($204C)  ; ROM $1532: 2A 4C 20
        LD A,L  ; ROM $1535: 7D
        CP $20  ; ROM $1536: FE 20
        JP NC,$153E  ; ROM $1538: D2 3E 15
        LD HL,$1A23  ; ROM $153B: 21 23 1A
NATIVE_153E:
        LD B,(HL)  ; ROM $153E: 46
        DEC HL  ; ROM $153F: 2B
        LD ($204C),HL  ; ROM $1540: 22 4C 20
        LD A,($205C)  ; ROM $1543: 3A 5C 20
        AND $0F  ; ROM $1546: E6 0F
        JP Z,$154F  ; ROM $1548: CA 4F 15
        LD A,B  ; ROM $154B: 78
        LD ($2067),A  ; ROM $154C: 32 67 20
NATIVE_154F:
        LD A,($206E)  ; ROM $154F: 3A 6E 20
        AND $0F  ; ROM $1552: E6 0F
        RET Z  ; ROM $1554: C8
        LD A,B  ; ROM $1555: 78
        LD ($2079),A  ; ROM $1556: 32 79 20
        RET  ; ROM $1559: C9
NATIVE_155A:
        LD A,($2057)  ; ROM $155A: 3A 57 20
        AND A  ; ROM $155D: A7
        JP Z,$1570  ; ROM $155E: CA 70 15
        IN A,($00)  ; ROM $1561: DB 00
        LD B,A  ; ROM $1563: 47
        IN A,($00)  ; ROM $1564: DB 00
        LD HL,$2020  ; ROM $1566: 21 20 20
        LD DE,$19B0  ; ROM $1569: 11 B0 19
        CP B  ; ROM $156C: B8
        CALL Z,$1582  ; ROM $156D: CC 82 15
NATIVE_1570:
        LD A,($2058)  ; ROM $1570: 3A 58 20
        AND A  ; ROM $1573: A7
        RET Z  ; ROM $1574: C8
        IN A,($01)  ; ROM $1575: DB 01
        LD B,A  ; ROM $1577: 47
        IN A,($01)  ; ROM $1578: DB 01
        LD HL,$2021  ; ROM $157A: 21 21 20
        LD DE,$19C0  ; ROM $157D: 11 C0 19
        CP B  ; ROM $1580: B8
        RET NZ  ; ROM $1581: C0
NATIVE_1582:
        PUSH HL  ; ROM $1582: E5
        CPL  ; ROM $1583: 2F
        PUSH AF  ; ROM $1584: F5
        RRCA  ; ROM $1585: 0F
        RRCA  ; ROM $1586: 0F
        RRCA  ; ROM $1587: 0F
        RRCA  ; ROM $1588: 0F
        AND $07  ; ROM $1589: E6 07
        LD C,A  ; ROM $158B: 4F
        LD B,$00  ; ROM $158C: 06 00
        LD HL,$15B4  ; ROM $158E: 21 B4 15
        ADD HL,BC  ; ROM $1591: 09
        POP AF  ; ROM $1592: F1
        AND $8F  ; ROM $1593: E6 8F
        OR (HL)  ; ROM $1595: B6
        POP HL  ; ROM $1596: E1
        XOR (HL)  ; ROM $1597: AE
        RET Z  ; ROM $1598: C8
        LD C,A  ; ROM $1599: 4F
        LD B,$01  ; ROM $159A: 06 01
NATIVE_159C:
        LD A,C  ; ROM $159C: 79
        RRCA  ; ROM $159D: 0F
        JP C,$15AA  ; ROM $159E: DA AA 15
        LD C,A  ; ROM $15A1: 4F
        LD A,B  ; ROM $15A2: 78
        RLCA  ; ROM $15A3: 07
        LD B,A  ; ROM $15A4: 47
        INC DE  ; ROM $15A5: 13
        INC DE  ; ROM $15A6: 13
        JP $159C  ; ROM $15A7: C3 9C 15
NATIVE_15AA:
        LD A,B  ; ROM $15AA: 78
        XOR (HL)  ; ROM $15AB: AE
        LD (HL),A  ; ROM $15AC: 77
        AND B  ; ROM $15AD: A0
        EX DE,HL  ; ROM $15AE: EB
        LD C,(HL)  ; ROM $15AF: 4E
        INC HL  ; ROM $15B0: 23
        LD H,(HL)  ; ROM $15B1: 66
        LD L,C  ; ROM $15B2: 69
        JP (HL)  ; ROM $15B3: E9
        DB $30,$70,$40,$50,$20,$50,$60,$10,$21,$5B,$20,$11 ; ROM $15B4 unclassified
        DB $20,$20,$C3,$CB,$15,$21,$6D,$20,$11,$21,$20,$7E ; ROM $15C0 unclassified
        DB $F6,$02,$77,$1A,$E6,$7F,$23,$77,$C9 ; ROM $15CC unclassified
NATIVE_15D5:
        RET Z  ; ROM $15D5: C8
        LD HL,$2091  ; ROM $15D6: 21 91 20
        LD A,(HL)  ; ROM $15D9: 7E
        AND A  ; ROM $15DA: A7
        JP P,$15E4  ; ROM $15DB: F2 E4 15
        LD HL,$209C  ; ROM $15DE: 21 9C 20
        LD A,(HL)  ; ROM $15E1: 7E
        AND A  ; ROM $15E2: A7
        RET M  ; ROM $15E3: F8
NATIVE_15E4:
        LD DE,$2059  ; ROM $15E4: 11 59 20
        LD A,(DE)  ; ROM $15E7: 1A
        CP $07  ; ROM $15E8: FE 07
        RET P  ; ROM $15EA: F0
        PUSH DE  ; ROM $15EB: D5
        INC A  ; ROM $15EC: 3C
        LD (DE),A  ; ROM $15ED: 12
        LD DE,$0004  ; ROM $15EE: 11 04 00
        ADD HL,DE  ; ROM $15F1: 19
        PUSH HL  ; ROM $15F2: E5
        LD HL,$1E28  ; ROM $15F3: 21 28 1E
        LD DE,$3EA2  ; ROM $15F6: 11 A2 3E
        CALL $0130  ; ROM $15F9: CD 30 01
        LD HL,$205F  ; ROM $15FC: 21 5F 20
        LD E,(HL)  ; ROM $15FF: 5E
        LD D,$00  ; ROM $1600: 16 00
        DEC HL  ; ROM $1602: 2B
        PUSH HL  ; ROM $1603: E5
        LD HL,$19CC  ; ROM $1604: 21 CC 19
        LD B,$18  ; ROM $1607: 06 18
        LD A,($200A)  ; ROM $1609: 3A 0A 20
        AND A  ; ROM $160C: A7
        JP Z,$1618  ; ROM $160D: CA 18 16
        LD A,B  ; ROM $1610: 78
        OUT ($03),A  ; ROM $1611: D3 03
        LD A,$04  ; ROM $1613: 3E 04
        LD ($2026),A  ; ROM $1615: 32 26 20
NATIVE_1618:
        ADD HL,DE  ; ROM $1618: 19
        ADD HL,DE  ; ROM $1619: 19
        ADD HL,DE  ; ROM $161A: 19
        ADD HL,DE  ; ROM $161B: 19
        LD E,(HL)  ; ROM $161C: 5E
        INC HL  ; ROM $161D: 23
        LD D,(HL)  ; ROM $161E: 56
        INC HL  ; ROM $161F: 23
        LD C,(HL)  ; ROM $1620: 4E
        INC HL  ; ROM $1621: 23
        LD B,(HL)  ; ROM $1622: 46
        POP HL  ; ROM $1623: E1
        LD A,(HL)  ; ROM $1624: 7E
        ADD A,B  ; ROM $1625: 80
        LD B,A  ; ROM $1626: 47
        DEC HL  ; ROM $1627: 2B
        LD A,(HL)  ; ROM $1628: 7E
        ADD A,C  ; ROM $1629: 81
        LD C,A  ; ROM $162A: 4F
        POP HL  ; ROM $162B: E1
        LD (HL),B  ; ROM $162C: 70
        DEC HL  ; ROM $162D: 2B
        LD (HL),D  ; ROM $162E: 72
        DEC HL  ; ROM $162F: 2B
        LD (HL),C  ; ROM $1630: 71
        DEC HL  ; ROM $1631: 2B
        LD (HL),E  ; ROM $1632: 73
        DEC HL  ; ROM $1633: 2B
        LD (HL),$C0  ; ROM $1634: 36 C0
        POP DE  ; ROM $1636: D1
        LD A,(DE)  ; ROM $1637: 1A
        CP $06  ; ROM $1638: FE 06
        RET NZ  ; ROM $163A: C0
        INC A  ; ROM $163B: 3C
        LD (DE),A  ; ROM $163C: 12
        INC DE  ; ROM $163D: 13
        LD A,E  ; ROM $163E: 7B
        CP $5A  ; ROM $163F: FE 5A
        JP Z,$1646  ; ROM $1641: CA 46 16
        DEC DE  ; ROM $1644: 1B
        DEC DE  ; ROM $1645: 1B
NATIVE_1646:
        LD B,$0A  ; ROM $1646: 06 0A
        LD A,($2011)  ; ROM $1648: 3A 11 20
        AND A  ; ROM $164B: A7
        JP Z,$1651  ; ROM $164C: CA 51 16
        LD B,$05  ; ROM $164F: 06 05
NATIVE_1651:
        LD A,(DE)  ; ROM $1651: 1A
        CP $06  ; ROM $1652: FE 06
        JP M,$1659  ; ROM $1654: FA 59 16
        LD B,$02  ; ROM $1657: 06 02
NATIVE_1659:
        LD A,B  ; ROM $1659: 78
        LD ($2025),A  ; ROM $165A: 32 25 20
        LD ($204A),A  ; ROM $165D: 32 4A 20
        RET  ; ROM $1660: C9
        DB $C8,$21,$A7,$20,$7E,$A7,$F2,$70,$16,$21,$B2,$20 ; ROM $1661 unclassified
        DB $7E,$A7,$F8,$11,$5A,$20,$1A,$FE,$07,$F0,$D5,$3C ; ROM $166D unclassified
        DB $12,$11,$04,$00,$19,$E5,$21,$28,$1E,$11,$B8,$3E ; ROM $1679 unclassified
        DB $CD,$30,$01,$21,$71,$20,$5E,$16,$00,$2B,$E5,$21 ; ROM $1685 unclassified
        DB $E8,$19,$06,$28,$C3,$09,$16 ; ROM $1691 unclassified
NATIVE_1698:
        LD HL,$200C  ; ROM $1698: 21 0C 20
        IN A,($02)  ; ROM $169B: DB 02
        CPL  ; ROM $169D: 2F
        LD B,A  ; ROM $169E: 47
        IN A,($02)  ; ROM $169F: DB 02
        CPL  ; ROM $16A1: 2F
        CP B  ; ROM $16A2: B8
        RET NZ  ; ROM $16A3: C0
        AND $40  ; ROM $16A4: E6 40
        LD B,A  ; ROM $16A6: 47
        XOR (HL)  ; ROM $16A7: AE
        RET Z  ; ROM $16A8: C8
        LD (HL),B  ; ROM $16A9: 70
        LD A,B  ; ROM $16AA: 78
        AND A  ; ROM $16AB: A7
        RET Z  ; ROM $16AC: C8
        LD A,$0C  ; ROM $16AD: 3E 0C
        OUT ($03),A  ; ROM $16AF: D3 03
        LD BC,$0064  ; ROM $16B1: 01 64 00
NATIVE_16B4:
        OUT ($04),A  ; ROM $16B4: D3 04
        DEC B  ; ROM $16B6: 05
        JP NZ,$16B4  ; ROM $16B7: C2 B4 16
        DEC C  ; ROM $16BA: 0D
        JP NZ,$16B4  ; ROM $16BB: C2 B4 16
        LD A,$08  ; ROM $16BE: 3E 08
        OUT ($03),A  ; ROM $16C0: D3 03
        LD HL,$2012  ; ROM $16C2: 21 12 20
        INC (HL)  ; ROM $16C5: 34
        LD HL,$1DBA  ; ROM $16C6: 21 BA 1D
        CALL $1C87  ; ROM $16C9: CD 87 1C
        LD A,($200A)  ; ROM $16CC: 3A 0A 20
        AND A  ; ROM $16CF: A7
        RET NZ  ; ROM $16D0: C0
        LD HL,$1AE7  ; ROM $16D1: 21 E7 1A
        LD ($2006),HL  ; ROM $16D4: 22 06 20
        LD SP,$2400  ; ROM $16D7: 31 00 24
        JP $0F7E  ; ROM $16DA: C3 7E 0F
NATIVE_16DD:
        LD A,($2044)  ; ROM $16DD: 3A 44 20
        AND A  ; ROM $16E0: A7
        RET Z  ; ROM $16E1: C8
        LD DE,$2008  ; ROM $16E2: 11 08 20
        LD BC,$2029  ; ROM $16E5: 01 29 20
        CALL $1C44  ; ROM $16E8: CD 44 1C
        LD HL,$2029  ; ROM $16EB: 21 29 20
        LD DE,$240F  ; ROM $16EE: 11 0F 24
        LD A,$02  ; ROM $16F1: 3E 02
        JP $0130  ; ROM $16F3: C3 30 01
NATIVE_16F6:
        LD HL,$207F  ; ROM $16F6: 21 7F 20
        LD A,(HL)  ; ROM $16F9: 7E
        AND A  ; ROM $16FA: A7
        RET P  ; ROM $16FB: F0
        INC HL  ; ROM $16FC: 23
        INC HL  ; ROM $16FD: 23
        INC HL  ; ROM $16FE: 23
        LD A,(HL)  ; ROM $16FF: 7E
        CP $17  ; ROM $1700: FE 17
        JP NC,$1708  ; ROM $1702: D2 08 17
        LD A,$B6  ; ROM $1705: 3E B6
        LD (HL),A  ; ROM $1707: 77
NATIVE_1708:
        EX DE,HL  ; ROM $1708: EB
        LD HL,$1972  ; ROM $1709: 21 72 19
        LD BC,$1977  ; ROM $170C: 01 77 19
NATIVE_170F:
        INC HL  ; ROM $170F: 23
        INC BC  ; ROM $1710: 03
        CP (HL)  ; ROM $1711: BE
        JP C,$170F  ; ROM $1712: DA 0F 17
        EX DE,HL  ; ROM $1715: EB
        LD A,(BC)  ; ROM $1716: 0A
        DEC HL  ; ROM $1717: 2B
        LD (HL),A  ; ROM $1718: 77
        RET  ; ROM $1719: C9
NATIVE_171A:
        LD HL,$204B  ; ROM $171A: 21 4B 20
        LD A,(HL)  ; ROM $171D: 7E
        AND A  ; ROM $171E: A7
        RET Z  ; ROM $171F: C8
        LD (HL),$00  ; ROM $1720: 36 00
        RRA  ; ROM $1722: 1F
        PUSH AF  ; ROM $1723: F5
        CALL C,$1754  ; ROM $1724: DC 54 17
        POP AF  ; ROM $1727: F1
        RRA  ; ROM $1728: 1F
        PUSH AF  ; ROM $1729: F5
        CALL C,$17A8  ; ROM $172A: DC A8 17
        POP AF  ; ROM $172D: F1
        RRA  ; ROM $172E: 1F
        PUSH AF  ; ROM $172F: F5
        CALL C,$174F  ; ROM $1730: DC 4F 17
        POP AF  ; ROM $1733: F1
        RRA  ; ROM $1734: 1F
        PUSH AF  ; ROM $1735: F5
        CALL C,$1849  ; ROM $1736: DC 49 18
        POP AF  ; ROM $1739: F1
        RRA  ; ROM $173A: 1F
        PUSH AF  ; ROM $173B: F5
        CALL C,$188A  ; ROM $173C: DC 8A 18
        POP AF  ; ROM $173F: F1
        RRA  ; ROM $1740: 1F
        CALL C,$191B  ; ROM $1741: DC 1B 19
        RRA  ; ROM $1744: 1F
        PUSH AF  ; ROM $1745: F5
        CALL C,$1910  ; ROM $1746: DC 10 19
        POP AF  ; ROM $1749: F1
        RRA  ; ROM $174A: 1F
        CALL C,$1923  ; ROM $174B: DC 23 19
        RET  ; ROM $174E: C9
NATIVE_174F:
        LD A,$08  ; ROM $174F: 3E 08
        OUT ($03),A  ; ROM $1751: D3 03
        RET  ; ROM $1753: C9
NATIVE_1754:
        LD HL,$2013  ; ROM $1754: 21 13 20
        LD B,$08  ; ROM $1757: 06 08
NATIVE_1759:
        LD A,(HL)  ; ROM $1759: 7E
        RLCA  ; ROM $175A: 07
        RLCA  ; ROM $175B: 07
        RLCA  ; ROM $175C: 07
        XOR (HL)  ; ROM $175D: AE
        RLA  ; ROM $175E: 17
        RLA  ; ROM $175F: 17
        LD HL,$2013  ; ROM $1760: 21 13 20
        LD A,(HL)  ; ROM $1763: 7E
        RLA  ; ROM $1764: 17
        LD (HL),A  ; ROM $1765: 77
        INC HL  ; ROM $1766: 23
        LD A,(HL)  ; ROM $1767: 7E
        RLA  ; ROM $1768: 17
        LD (HL),A  ; ROM $1769: 77
        DEC B  ; ROM $176A: 05
        JP NZ,$1759  ; ROM $176B: C2 59 17
        OR $02  ; ROM $176E: F6 02
        AND $1F  ; ROM $1770: E6 1F
        LD ($2028),A  ; ROM $1772: 32 28 20
        AND $07  ; ROM $1775: E6 07
        LD C,A  ; ROM $1777: 4F
        LD B,$00  ; ROM $1778: 06 00
        LD HL,$1A74  ; ROM $177A: 21 74 1A
        ADD HL,BC  ; ROM $177D: 09
        LD B,(HL)  ; ROM $177E: 46
        LD HL,$205E  ; ROM $177F: 21 5E 20
        LD A,(HL)  ; ROM $1782: 7E
        CP $A0  ; ROM $1783: FE A0
        JP C,$178A  ; ROM $1785: DA 8A 17
        LD B,$01  ; ROM $1788: 06 01
NATIVE_178A:
        CP $18  ; ROM $178A: FE 18
        JP NC,$1791  ; ROM $178C: D2 91 17
        LD B,$02  ; ROM $178F: 06 02
NATIVE_1791:
        DEC HL  ; ROM $1791: 2B
        LD A,(HL)  ; ROM $1792: 7E
        CP $38  ; ROM $1793: FE 38
        JP C,$179A  ; ROM $1795: DA 9A 17
        LD B,$04  ; ROM $1798: 06 04
NATIVE_179A:
        CP $10  ; ROM $179A: FE 10
        JP NC,$17A1  ; ROM $179C: D2 A1 17
        LD B,$08  ; ROM $179F: 06 08
NATIVE_17A1:
        DEC HL  ; ROM $17A1: 2B
        LD A,(HL)  ; ROM $17A2: 7E
        AND $F0  ; ROM $17A3: E6 F0
        OR B  ; ROM $17A5: B0
        LD (HL),A  ; ROM $17A6: 77
        RET  ; ROM $17A7: C9
NATIVE_17A8:
        LD A,($2009)  ; ROM $17A8: 3A 09 20
        OR $20  ; ROM $17AB: F6 20
        LD ($2027),A  ; ROM $17AD: 32 27 20
        XOR A  ; ROM $17B0: AF
        CALL $17C2  ; ROM $17B1: CD C2 17
        LD ($205F),A  ; ROM $17B4: 32 5F 20
        LD HL,$205C  ; ROM $17B7: 21 5C 20
        LD A,(HL)  ; ROM $17BA: 7E
        AND $0F  ; ROM $17BB: E6 0F
        OR B  ; ROM $17BD: B0
        LD (HL),A  ; ROM $17BE: 77
        JP $15D5  ; ROM $17BF: C3 D5 15
NATIVE_17C2:
        PUSH AF  ; ROM $17C2: F5
        LD HL,$205D  ; ROM $17C3: 21 5D 20
        LD C,(HL)  ; ROM $17C6: 4E
        INC HL  ; ROM $17C7: 23
        LD E,(HL)  ; ROM $17C8: 5E
        LD HL,$206F  ; ROM $17C9: 21 6F 20
        LD B,(HL)  ; ROM $17CC: 46
        INC HL  ; ROM $17CD: 23
        LD D,(HL)  ; ROM $17CE: 56
        CALL $17EF  ; ROM $17CF: CD EF 17
        ADD A,$14  ; ROM $17D2: C6 14
        LD HL,$1A7A  ; ROM $17D4: 21 7A 1A
NATIVE_17D7:
        INC HL  ; ROM $17D7: 23
        INC HL  ; ROM $17D8: 23
        CP (HL)  ; ROM $17D9: BE
        INC HL  ; ROM $17DA: 23
        JP C,$17D7  ; ROM $17DB: DA D7 17
        POP AF  ; ROM $17DE: F1
        AND A  ; ROM $17DF: A7
        JP Z,$17E4  ; ROM $17E0: CA E4 17
        INC HL  ; ROM $17E3: 23
NATIVE_17E4:
        LD A,(HL)  ; ROM $17E4: 7E
        LD C,A  ; ROM $17E5: 4F
        RLA  ; ROM $17E6: 17
        RLA  ; ROM $17E7: 17
        RLA  ; ROM $17E8: 17
        RLA  ; ROM $17E9: 17
        AND $F0  ; ROM $17EA: E6 F0
        LD B,A  ; ROM $17EC: 47
        LD A,C  ; ROM $17ED: 79
        RET  ; ROM $17EE: C9
NATIVE_17EF:
        LD A,D  ; ROM $17EF: 7A
        SUB E  ; ROM $17F0: 93
        RET Z  ; ROM $17F1: C8
        LD E,A  ; ROM $17F2: 5F
        SBC A,A  ; ROM $17F3: 9F
        LD D,A  ; ROM $17F4: 57
        LD HL,$0000  ; ROM $17F5: 21 00 00
        LD A,$06  ; ROM $17F8: 3E 06
NATIVE_17FA:
        ADD HL,DE  ; ROM $17FA: 19
        DEC A  ; ROM $17FB: 3D
        JP NZ,$17FA  ; ROM $17FC: C2 FA 17
        LD A,H  ; ROM $17FF: 7C

        ORG $1800
; Device rome.cpu, SHA1 18c57b79df0c66052eef40a694779a5ade15d0e0
        AND A  ; ROM $1800: A7
        LD ($2048),A  ; ROM $1801: 32 48 20
        CALL M,$1841  ; ROM $1804: FC 41 18
        LD A,B  ; ROM $1807: 78
        SUB C  ; ROM $1808: 91
        RET Z  ; ROM $1809: C8
        LD B,H  ; ROM $180A: 44
        LD C,L  ; ROM $180B: 4D
        LD L,A  ; ROM $180C: 6F
        SBC A,A  ; ROM $180D: 9F
        LD H,A  ; ROM $180E: 67
        CALL $1841  ; ROM $180F: CD 41 18
        EX DE,HL  ; ROM $1812: EB
        LD A,$11  ; ROM $1813: 3E 11
        LD HL,$0000  ; ROM $1815: 21 00 00
NATIVE_1818:
        PUSH HL  ; ROM $1818: E5
        ADD HL,DE  ; ROM $1819: 19
        JP NC,$181E  ; ROM $181A: D2 1E 18
        EX (SP),HL  ; ROM $181D: E3
NATIVE_181E:
        POP HL  ; ROM $181E: E1
        PUSH AF  ; ROM $181F: F5
        LD A,C  ; ROM $1820: 79
        RLA  ; ROM $1821: 17
        LD C,A  ; ROM $1822: 4F
        LD A,B  ; ROM $1823: 78
        RLA  ; ROM $1824: 17
        LD B,A  ; ROM $1825: 47
        LD A,L  ; ROM $1826: 7D
        RLA  ; ROM $1827: 17
        LD L,A  ; ROM $1828: 6F
        LD A,H  ; ROM $1829: 7C
        RLA  ; ROM $182A: 17
        LD H,A  ; ROM $182B: 67
        POP AF  ; ROM $182C: F1
        DEC A  ; ROM $182D: 3D
        JP NZ,$1818  ; ROM $182E: C2 18 18
        XOR A  ; ROM $1831: AF
        LD A,H  ; ROM $1832: 7C
        RRA  ; ROM $1833: 1F
        LD D,A  ; ROM $1834: 57
        LD A,L  ; ROM $1835: 7D
        RRA  ; ROM $1836: 1F
        LD E,A  ; ROM $1837: 5F
        LD A,($2048)  ; ROM $1838: 3A 48 20
        AND A  ; ROM $183B: A7
        LD A,C  ; ROM $183C: 79
        RET P  ; ROM $183D: F0
        CPL  ; ROM $183E: 2F
        INC A  ; ROM $183F: 3C
        RET  ; ROM $1840: C9
NATIVE_1841:
        LD A,H  ; ROM $1841: 7C
        CPL  ; ROM $1842: 2F
        LD H,A  ; ROM $1843: 67
        LD A,L  ; ROM $1844: 7D
        CPL  ; ROM $1845: 2F
        LD L,A  ; ROM $1846: 6F
        INC HL  ; ROM $1847: 23
        RET  ; ROM $1848: C9
NATIVE_1849:
        LD DE,$204A  ; ROM $1849: 11 4A 20
        LD A,(DE)  ; ROM $184C: 1A
        DEC A  ; ROM $184D: 3D
        JP Z,$1866  ; ROM $184E: CA 66 18
        LD (DE),A  ; ROM $1851: 12
        OR $30  ; ROM $1852: F6 30
        LD HL,$2029  ; ROM $1854: 21 29 20
        LD (HL),A  ; ROM $1857: 77
        LD DE,$3EB0  ; ROM $1858: 11 B0 3E
        LD A,$01  ; ROM $185B: 3E 01
        CALL $0130  ; ROM $185D: CD 30 01
NATIVE_1860:
        LD A,$1E  ; ROM $1860: 3E 1E
        LD ($2025),A  ; ROM $1862: 32 25 20
        RET  ; ROM $1865: C9
NATIVE_1866:
        XOR A  ; ROM $1866: AF
        LD ($2057),A  ; ROM $1867: 32 57 20
        LD ($2058),A  ; ROM $186A: 32 58 20
        LD ($2027),A  ; ROM $186D: 32 27 20
        CALL $1879  ; ROM $1870: CD 79 18
        JP M,$1860  ; ROM $1873: FA 60 18
        JP $1910  ; ROM $1876: C3 10 19
NATIVE_1879:
        LD HL,$2086  ; ROM $1879: 21 86 20
        LD DE,$000B  ; ROM $187C: 11 0B 00
NATIVE_187F:
        ADD HL,DE  ; ROM $187F: 19
        LD A,(HL)  ; ROM $1880: 7E
        AND A  ; ROM $1881: A7
        RET M  ; ROM $1882: F8
        LD A,L  ; ROM $1883: 7D
        CP $B2  ; ROM $1884: FE B2
        JP NZ,$187F  ; ROM $1886: C2 7F 18
        RET  ; ROM $1889: C9
NATIVE_188A:
        LD HL,$2055  ; ROM $188A: 21 55 20
        LD A,(HL)  ; ROM $188D: 7E
        AND A  ; ROM $188E: A7
        LD DE,$205E  ; ROM $188F: 11 5E 20
        JP NZ,$1898  ; ROM $1892: C2 98 18
        LD DE,$2070  ; ROM $1895: 11 70 20
NATIVE_1898:
        INC HL  ; ROM $1898: 23
        INC (HL)  ; ROM $1899: 34
        LD C,(HL)  ; ROM $189A: 4E
        LD B,$00  ; ROM $189B: 06 00
        LD HL,$197C  ; ROM $189D: 21 7C 19
        ADD HL,BC  ; ROM $18A0: 09
        LD A,(HL)  ; ROM $18A1: 7E
        EX DE,HL  ; ROM $18A2: EB
        LD D,(HL)  ; ROM $18A3: 56
        DEC HL  ; ROM $18A4: 2B
        LD E,(HL)  ; ROM $18A5: 5E
        DEC HL  ; ROM $18A6: 2B
        LD (HL),A  ; ROM $18A7: 77
        DEC HL  ; ROM $18A8: 2B
        RRA  ; ROM $18A9: 1F
        LD A,$47  ; ROM $18AA: 3E 47
        JP C,$18B0  ; ROM $18AC: DA B0 18
        DEC A  ; ROM $18AF: 3D
NATIVE_18B0:
        OR (HL)  ; ROM $18B0: B6
        LD (HL),A  ; ROM $18B1: 77
        LD HL,$1A22  ; ROM $18B2: 21 22 1A
        ADD HL,BC  ; ROM $18B5: 09
        ADD HL,BC  ; ROM $18B6: 09
        LD A,(HL)  ; ROM $18B7: 7E
        INC HL  ; ROM $18B8: 23
        LD H,(HL)  ; ROM $18B9: 66
        LD L,A  ; ROM $18BA: 6F
        JP (HL)  ; ROM $18BB: E9
        DB $3E,$0F,$32,$24,$20,$CD,$D9,$11,$D6,$04,$FE,$25 ; ROM $18BC unclassified
        DB $D2,$CD,$18,$C6,$07,$57,$EB,$22,$4E,$20,$EB,$3A ; ROM $18C8 unclassified
        DB $09,$20,$E6,$1C,$4F,$06,$00,$21,$2E,$1E,$09,$3E ; ROM $18D4 unclassified
        DB $04,$C3,$30,$01,$21,$C8,$1D,$3A,$55,$20,$A7,$CA ; ROM $18E0 unclassified
        DB $F1,$18,$21,$E0,$1D,$CD,$82,$1C,$3E,$0A,$32,$24 ; ROM $18EC unclassified
        DB $20,$2A,$4E,$20,$EB,$3E,$0F,$C3,$6E,$1B,$3E,$0F ; ROM $18F8 unclassified
        DB $32,$24,$20,$2A,$4E,$20,$EB,$3E,$10,$C3,$6E,$1B ; ROM $1904 unclassified
NATIVE_1910:
        XOR A  ; ROM $1910: AF
        LD ($2023),A  ; ROM $1911: 32 23 20
        LD HL,($200F)  ; ROM $1914: 2A 0F 20
        LD ($2006),HL  ; ROM $1917: 22 06 20
        RET  ; ROM $191A: C9
NATIVE_191B:
        LD HL,($2006)  ; ROM $191B: 2A 06 20
        INC HL  ; ROM $191E: 23
        LD ($2006),HL  ; ROM $191F: 22 06 20
        RET  ; ROM $1922: C9
NATIVE_1923:
        XOR A  ; ROM $1923: AF
        LD ($2057),A  ; ROM $1924: 32 57 20
        LD ($2058),A  ; ROM $1927: 32 58 20
        LD ($2027),A  ; ROM $192A: 32 27 20
        LD ($2025),A  ; ROM $192D: 32 25 20
        CALL $1879  ; ROM $1930: CD 79 18
        JP M,$194D  ; ROM $1933: FA 4D 19
        LD A,($2006)  ; ROM $1936: 3A 06 20
        SUB $67  ; ROM $1939: D6 67
        JP NZ,$194D  ; ROM $193B: C2 4D 19
        LD ($200A),A  ; ROM $193E: 32 0A 20
        LD HL,$1A91  ; ROM $1941: 21 91 1A
        LD ($2006),HL  ; ROM $1944: 22 06 20
        LD HL,$1DF6  ; ROM $1947: 21 F6 1D
        JP $1C87  ; ROM $194A: C3 87 1C
NATIVE_194D:
        LD A,$01  ; ROM $194D: 3E 01
        LD ($2008),A  ; ROM $194F: 32 08 20
        RET  ; ROM $1952: C9
        DB $8A,$1B,$68,$1B,$81,$1B,$8B,$1B,$9D,$1B,$A6,$1B ; ROM $1953 unclassified
        DB $B2,$1B,$49,$12,$11,$1C,$24,$1C,$5C,$1C,$6F,$1C ; ROM $195F unclassified
        DB $2B,$1D,$48,$1D,$7B,$1C,$7F,$1C,$A0,$80,$60,$30 ; ROM $196B unclassified
        DB $0E,$74,$74,$78,$78,$7A,$B0,$C0,$D0,$D1,$58,$71 ; ROM $1977 unclassified
        DB $8F,$A8,$FF,$80,$50,$0E,$9E,$5E,$2E,$0D,$2A,$0C ; ROM $1983 unclassified
        DB $30,$0B,$38,$12,$2A,$13,$30,$14,$38,$15,$00,$12 ; ROM $198F unclassified
        DB $00,$11,$00,$0F,$00,$0E,$00,$00,$00,$15,$01,$12 ; ROM $199B unclassified
        DB $01,$11,$00,$0F,$00,$0E,$01,$00,$00,$BC,$15,$BC ; ROM $19A7 unclassified
        DB $15,$BC,$15,$BC,$15,$BC,$15,$BC,$15,$BC,$15,$D5 ; ROM $19B3 unclassified
        DB $15,$C5,$15,$C5,$15,$C5,$15,$C5,$15,$C5,$15,$C5 ; ROM $19BF unclassified
        DB $15,$C5,$15,$61,$16,$06,$06,$1A,$15,$06,$FE,$1A ; ROM $19CB unclassified
        DB $04,$06,$00,$1A,$09,$06,$FA,$1A,$FE,$06,$04,$1A ; ROM $19D7 unclassified
        DB $11,$06,$FC,$1A,$02,$06,$02,$1A,$0E,$FA,$06,$FC ; ROM $19E3 unclassified
        DB $15,$FA,$FE,$FC,$04,$FA,$00,$FC,$09,$FA,$FA,$FC ; ROM $19EF unclassified
        DB $FE,$FA,$04,$FC,$11,$FA,$FC,$FC,$02,$FA,$02,$FC ; ROM $19FB unclassified
        DB $0E,$E4,$0A,$0B,$38,$00,$0B,$0C,$30,$17,$0B,$0D ; ROM $1A07 unclassified
        DB $2A,$E4,$0A,$14,$38,$00,$0B,$13,$30,$17,$0B,$12 ; ROM $1A13 unclassified
        DB $2A,$08,$09,$0A,$09,$BC,$18,$E4,$18,$02,$19,$8A ; ROM $1A1F unclassified
        DB $1B,$00,$00,$00,$01,$01,$00,$01,$01,$01,$02,$02 ; ROM $1A2B unclassified
        DB $01,$02,$02,$02,$03,$03,$02,$03,$03,$03,$04,$04 ; ROM $1A37 unclassified
        DB $03,$04,$04,$00,$02,$FE,$00,$02,$FE,$00,$01,$FF ; ROM $1A43 unclassified
        DB $00,$01,$FF,$00,$00,$FE,$02,$00,$06,$FA,$00,$FF ; ROM $1A4F unclassified
        DB $01,$00,$FF,$01,$00,$01,$40,$03,$42,$05,$44,$06 ; ROM $1A5B unclassified
        DB $45,$07,$46,$A8,$E8,$AA,$E8,$AC,$E8,$AD,$E8,$AE ; ROM $1A67 unclassified
        DB $E8,$05,$02,$05,$06,$09,$06,$01,$0A,$19,$01,$04 ; ROM $1A73 unclassified
        DB $17,$05,$06,$15,$07,$02,$13,$03,$03,$11,$02,$07 ; ROM $1A7F unclassified
        DB $0F,$06,$05,$01,$04,$01,$06,$01,$11,$20,$06,$00 ; ROM $1A8B unclassified
        DB $44,$20,$04,$0A,$AE,$1A,$02,$0E,$00,$24,$03,$1E ; ROM $1A97 unclassified
        DB $00,$02,$07,$00,$24,$03,$1E,$00,$05,$9D,$1A,$0E ; ROM $1AA3 unclassified
        DB $08,$0A,$02,$09,$00,$28,$03,$3C,$00,$02,$11,$00 ; ROM $1AAF unclassified
        DB $30,$03,$3C,$00,$02,$0A,$00,$3C,$03,$3C,$00,$08 ; ROM $1ABB unclassified
        DB $0A,$09,$5F,$20,$00,$10,$08,$32,$80,$09,$71,$20 ; ROM $1AC7 unclassified
        DB $00,$10,$DE,$36,$88,$04,$00,$AE,$1A,$06,$01,$28 ; ROM $1AD3 unclassified
        DB $20,$03,$5A,$00,$0D,$05,$E0,$1A,$08,$0F,$95,$1C ; ROM $1ADF unclassified
        DB $08,$10,$9C,$1D,$0B,$11,$20,$FB,$1A,$02,$12,$00 ; ROM $1AEB unclassified
        DB $2C,$05,$FF,$1A,$02,$13,$00,$30,$03,$69,$00,$08 ; ROM $1AF7 unclassified
        DB $06,$01,$44,$20,$0A,$07,$09,$5F,$20,$01,$B0,$01 ; ROM $1B03 unclassified
        DB $38,$80,$0B,$11,$20,$26,$1B,$06,$84,$5B,$20,$06 ; ROM $1B0F unclassified
        DB $35,$5C,$20,$06,$1E,$28,$20,$06,$50,$27,$20,$09 ; ROM $1B1B unclassified
        DB $71,$20,$01,$B0,$DE,$34,$88,$02,$0B,$A0,$34,$03 ; ROM $1B27 unclassified
        DB $1E,$00,$02,$0C,$A0,$34,$03,$0F,$00,$02,$08,$A0 ; ROM $1B33 unclassified
        DB $34,$02,$0D,$A2,$3E,$0B,$47,$20,$52,$1B,$0C,$09 ; ROM $1B3F unclassified
        DB $83,$20,$00,$B0,$74,$01,$80,$06,$01,$58,$20,$06 ; ROM $1B4B unclassified
        DB $01,$57,$20,$0B,$11,$20,$63,$1B,$06,$00,$57,$20 ; ROM $1B57 unclassified
        DB $04,$00,$02,$1B,$00,$1A,$13,$CD,$8B,$1C,$EB,$4F ; ROM $1B63 unclassified
        DB $21,$4E,$1E,$7E,$23,$A7,$F2,$72,$1B,$0D,$C2,$72 ; ROM $1B6F unclassified
        DB $1B,$E6,$7F,$C3,$30,$01,$EB,$7E,$32,$23,$20,$23 ; ROM $1B7B unclassified
        DB $22,$06,$20,$C9,$EB,$7E,$32,$22,$20,$23,$5E,$23 ; ROM $1B87 unclassified
        DB $56,$23,$22,$06,$20,$EB,$22,$0F,$20,$C9,$EB,$5E ; ROM $1B93 unclassified
        DB $23,$56,$EB,$22,$06,$20,$C9,$EB,$7E,$23,$5E,$23 ; ROM $1B9F unclassified
        DB $56,$23,$22,$06,$20,$12,$C9,$21,$0D,$20,$7E,$23 ; ROM $1BAB unclassified
        DB $B6,$FE,$04,$F2,$BE,$1B,$AF,$32,$47,$20,$21,$AF ; ROM $1BB7 unclassified
        DB $0D,$11,$0D,$3A,$CD,$F7,$1B,$21,$14,$1A,$3A,$0D ; ROM $1BC3 unclassified
        DB $20,$CD,$D9,$1B,$21,$08,$1A,$3A,$0E,$20,$A7,$C8 ; ROM $1BCF unclassified
        DB $FE,$03,$FA,$E2,$1B,$3E,$03,$F5,$5E,$23,$56,$23 ; ROM $1BDB unclassified
        DB $D5,$5E,$23,$56,$23,$E3,$CD,$F7,$1B,$E1,$F1,$3D ; ROM $1BE7 unclassified
        DB $C2,$E2,$1B,$C9,$4E,$23,$46,$23,$EB,$C5,$E5,$1A ; ROM $1BF3 unclassified
        DB $13,$77,$23,$0D,$C2,$FE,$1B,$E1,$01,$20,$00,$09 ; ROM $1BFF unclassified
        DB $C1,$05,$C2,$FC,$1B,$C9,$EB,$5E,$23,$56,$23,$0E ; ROM $1C0B unclassified
        DB $05,$7E,$23,$12,$1B,$0D,$C2,$18,$1C,$22,$06,$20 ; ROM $1C17 unclassified
        DB $C9 ; ROM $1C23 unclassified
NATIVE_1C24:
        LD DE,$200D  ; ROM $1C24: 11 0D 20
        LD BC,$2029  ; ROM $1C27: 01 29 20
        CALL $1C44  ; ROM $1C2A: CD 44 1C
        INC DE  ; ROM $1C2D: 13
        CALL $1C44  ; ROM $1C2E: CD 44 1C
        LD DE,$2400  ; ROM $1C31: 11 00 24
        LD HL,$2029  ; ROM $1C34: 21 29 20
        LD A,$02  ; ROM $1C37: 3E 02
        CALL $0130  ; ROM $1C39: CD 30 01
        LD DE,$241E  ; ROM $1C3C: 11 1E 24
        LD A,$02  ; ROM $1C3F: 3E 02
        JP $0130  ; ROM $1C41: C3 30 01
NATIVE_1C44:
        LD A,(DE)  ; ROM $1C44: 1A
        RRA  ; ROM $1C45: 1F
        RRA  ; ROM $1C46: 1F
        RRA  ; ROM $1C47: 1F
        RRA  ; ROM $1C48: 1F
        AND $0F  ; ROM $1C49: E6 0F
        JP NZ,$1C50  ; ROM $1C4B: C2 50 1C
        LD A,$10  ; ROM $1C4E: 3E 10
NATIVE_1C50:
        ADD A,$30  ; ROM $1C50: C6 30
        LD (BC),A  ; ROM $1C52: 02
        INC BC  ; ROM $1C53: 03
        LD A,(DE)  ; ROM $1C54: 1A
        AND $0F  ; ROM $1C55: E6 0F
        ADD A,$30  ; ROM $1C57: C6 30
        LD (BC),A  ; ROM $1C59: 02
        INC BC  ; ROM $1C5A: 03
        RET  ; ROM $1C5B: C9
        DB $EB,$4E,$23,$46,$23,$5E,$23,$56,$23,$0A,$A7,$C2 ; ROM $1C5C unclassified
        DB $6B,$1C,$EB,$22,$06,$20,$C9,$21,$0D,$3A,$11,$BD ; ROM $1C68 unclassified
        DB $20,$01,$06,$24,$C3,$FC,$1B,$CD,$8B,$1C,$E9,$CD ; ROM $1C74 unclassified
        DB $8B,$1C,$3A,$0A,$20,$A7,$C8 ; ROM $1C80 unclassified
NATIVE_1C87:
        LD ($2000),HL  ; ROM $1C87: 22 00 20
        RET  ; ROM $1C8A: C9
        DB $EB,$5E,$23,$56,$23,$22,$06,$20,$EB,$C9,$3A,$12 ; ROM $1C8B unclassified
        DB $20,$0E,$05,$FE,$04,$D2,$B0,$1C,$3D,$07,$07,$47 ; ROM $1C97 unclassified
        DB $DB,$02,$E6,$03,$B0,$4F,$06,$00,$21,$17,$1D,$09 ; ROM $1CA3 unclassified
        DB $4E,$11,$00,$28,$11,$00,$28,$04,$79,$A7,$1F,$4F ; ROM $1CAF unclassified
        DB $D2,$CE,$1C,$C5,$D5,$78,$CD,$6E,$1B,$E1,$11,$00 ; ROM $1CBB unclassified
        DB $02,$19,$EB,$C1,$C3,$B6,$1C,$C2,$B6,$1C,$D3,$04 ; ROM $1CC7 unclassified
        DB $DB,$02,$2F,$E6,$A0,$CA,$D1,$1C,$07,$E6,$01,$4F ; ROM $1CD3 unclassified
        DB $DB,$02,$07,$E6,$06,$B1,$4F,$06,$00,$21,$23,$1D ; ROM $1CDF unclassified
        DB $09,$46,$21,$12,$20,$7E,$90,$FA,$D1,$1C,$F3,$7E ; ROM $1CEB unclassified
        DB $90,$77,$79,$E6,$01,$3D,$32,$11,$20,$3D,$32,$0A ; ROM $1CF7 unclassified
        DB $20,$DB,$02,$E6,$0C,$07,$07,$C6,$64,$32,$08,$20 ; ROM $1D03 unclassified
        DB $AF,$32,$0D,$20,$32,$0E,$20,$C9,$2B,$05,$08,$08 ; ROM $1D0F unclassified
        DB $05,$05,$33,$05,$05,$05,$2B,$05,$01,$02,$01,$01 ; ROM $1D1B unclassified
        DB $02,$04,$02,$02,$3A,$49,$20,$A7,$C0,$3E,$01,$CD ; ROM $1D27 unclassified
        DB $C2,$17,$32,$71,$20,$21,$6E,$20,$7E,$E6,$0F,$B0 ; ROM $1D33 unclassified
        DB $77,$2B,$7E,$F6,$42,$77,$C3,$61,$16,$3A,$12,$20 ; ROM $1D3F unclassified
        DB $A7,$C2,$D1,$16,$C9,$00,$00,$3F,$13,$1D,$16,$33 ; ROM $1D4B unclassified
        DB $18,$3F,$1A,$05,$1D,$01,$1F,$39,$20,$27,$22,$11 ; ROM $1D57 unclassified
        DB $24,$35,$25,$13,$27,$2B,$28,$3F,$29,$0F,$2B,$19 ; ROM $1D63 unclassified
        DB $2C,$1F,$2D,$21,$2E,$21,$2F,$1D,$30,$15,$31,$09 ; ROM $1D6F unclassified
        DB $32,$3B,$32,$29,$33,$17,$34,$3F,$34,$27,$35,$0D ; ROM $1D7B unclassified
        DB $36,$31,$36,$11,$37,$31,$37,$0F,$38,$2B,$38,$05 ; ROM $1D87 unclassified
        DB $39,$1D,$39,$35,$39,$0B,$3A,$21,$3A,$84,$06,$14 ; ROM $1D93 unclassified
        DB $02,$12,$03,$11,$01,$0F,$0A,$11,$01,$08,$01,$08 ; ROM $1D9F unclassified
        DB $04,$0D,$01,$0D,$01,$0D,$03,$0D,$01,$0C,$02,$0D ; ROM $1DAB unclassified
        DB $0A,$0F,$00,$84,$01,$15,$02,$00,$02,$0E,$01,$11 ; ROM $1DB7 unclassified
        DB $03,$10,$03,$0C,$00,$84,$04,$0F,$03,$0F,$01,$0F ; ROM $1DC3 unclassified
        DB $04,$0F,$03,$12,$01,$11,$03,$11,$01,$0F,$03,$0F ; ROM $1DCF unclassified
        DB $01,$0E,$08,$0F,$00,$84,$02,$08,$01,$0D,$01,$0D ; ROM $1DDB unclassified
        DB $02,$11,$0A,$14,$01,$14,$01,$14,$02,$11,$02,$0D ; ROM $1DE7 unclassified
        DB $0A,$11,$00,$86,$03,$0A,$01,$0A,$06,$0F,$03,$0A ; ROM $1DF3 unclassified
        DB $01,$0F,$06,$13,$03,$0A,$01,$0F,$02,$13,$03,$0A ; ROM $1DFF unclassified
        DB $01,$0F,$02,$13,$03,$0A,$01,$0F,$06,$13,$03,$0F ; ROM $1E0B unclassified
        DB $01,$13,$04,$16,$02,$13,$02,$0F,$06,$0A,$03,$0A ; ROM $1E17 unclassified
        DB $01,$0A,$06,$0F,$00,$40,$40,$40,$40,$40,$40,$55 ; ROM $1E23 unclassified
        DB $47,$48,$5B,$50,$4F,$57,$5B,$5A,$41,$50,$5B,$57 ; ROM $1E2F unclassified
        DB $41,$4D,$5B,$42,$41,$4D,$5B,$54,$48,$55,$44,$55 ; ROM $1E3B unclassified
        DB $4D,$46,$5B,$41,$52,$47,$5B,$8D,$27,$54,$4F,$40 ; ROM $1E47 unclassified
        DB $53,$54,$41,$52,$54,$40,$47,$41,$4D,$45,$95,$2B ; ROM $1E53 unclassified
        DB $50,$52,$45,$53,$53,$40,$31,$40,$50,$4C,$41,$59 ; ROM $1E5F unclassified
        DB $45,$52,$40,$42,$55,$54,$54,$4F,$4E,$9A,$2D,$50 ; ROM $1E6B unclassified
        DB $52,$45,$53,$53,$40,$31,$40,$4F,$52,$40,$32,$40 ; ROM $1E77 unclassified
        DB $50,$4C,$41,$59,$45,$52,$40,$42,$55,$54,$54,$4F ; ROM $1E83 unclassified
        DB $4E,$92,$29,$49,$4E,$53,$45,$52,$54,$40,$31,$40 ; ROM $1E8F unclassified
        DB $4D,$4F,$52,$45,$40,$43,$4F,$49,$4E,$93,$2A,$49 ; ROM $1E9B unclassified
        DB $4E,$53,$45,$52,$54,$40,$32,$40,$4D,$4F,$52,$45 ; ROM $1EA7 unclassified
        DB $40,$43,$4F,$49,$4E,$53,$93,$2A,$46,$4F,$52,$40 ; ROM $1EB3 unclassified
        DB $54,$57,$4F,$40,$50,$4C,$41,$59,$45,$52,$40,$47 ; ROM $1EBF unclassified
        DB $41,$4D,$45,$89,$89,$24,$40,$40,$40,$40,$40,$40 ; ROM $1ECB unclassified
        DB $40,$40,$40,$89,$25,$42,$4F,$4F,$54,$40,$48,$49 ; ROM $1ED7 unclassified
        DB $4C,$4C,$8B,$26,$49,$4E,$53,$45,$52,$54,$40,$43 ; ROM $1EE3 unclassified
        DB $4F,$49,$4E,$40,$89,$24,$47,$45,$54,$40,$52,$45 ; ROM $1EEF unclassified
        DB $41,$44,$59,$89,$24,$40,$40,$44,$52,$41,$57,$5B ; ROM $1EFB unclassified
        DB $40,$40,$8C,$5C,$5C,$5C,$5C,$5C,$5C,$20,$5C,$5C ; ROM $1F07 unclassified
        DB $5C,$5C,$5C,$5C,$89,$24,$47,$41,$4D,$45,$40,$4F ; ROM $1F13 unclassified
        DB $56,$45,$52,$87,$53,$48,$4F,$54,$13,$4D,$45,$5B ; ROM $1F1F unclassified
        DB $87,$40,$40,$40,$40,$13,$40,$40,$40,$9A,$27,$54 ; ROM $1F2B unclassified
        DB $57,$4F,$40,$50,$4C,$41,$59,$45,$52,$40,$4F,$52 ; ROM $1F37 unclassified
        DB $1D,$53,$49,$4E,$47,$4C,$45,$40,$50,$4C,$41,$59 ; ROM $1F43 unclassified
        DB $45,$52,$B2,$2A,$55,$53,$45,$40,$50,$4C,$41,$59 ; ROM $1F4F unclassified
        DB $45,$52,$40,$31,$40,$48,$41,$4E,$44,$4C,$45,$53 ; ROM $1F5B unclassified
        DB $28,$43,$4F,$4D,$50,$55,$54,$45,$52,$40,$43,$4F ; ROM $1F67 unclassified
        DB $4E,$54,$52,$4F,$4C,$53,$40,$4F,$54,$48,$45,$52 ; ROM $1F73 unclassified
        DB $40,$43,$4F,$57,$42,$4F,$59,$99,$2D,$4D,$41,$59 ; ROM $1F7F unclassified
        DB $40,$54,$48,$45,$40,$42,$45,$54,$54,$45,$52,$40 ; ROM $1F8B unclassified
        DB $43,$4F,$57,$42,$4F,$59,$40,$57,$49,$4E,$00,$FF ; ROM $1F97 unclassified
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; ROM $1FA3 unclassified
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; ROM $1FAF unclassified
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; ROM $1FBB unclassified
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; ROM $1FC7 unclassified
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; ROM $1FD3 unclassified
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; ROM $1FDF unclassified
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; ROM $1FEB unclassified
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; ROM $1FF7 unclassified
