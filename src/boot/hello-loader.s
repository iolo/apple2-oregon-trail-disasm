.macro high_text text
.repeat .strlen(text), I
        .byte .strat(text,I) | $80
.endrepeat
.endmacro

; Native tail after the Applesoft end marker. HELLO line 100 calls $08A0.
.setcpu "6502"
.org $088c

; Earlier loader fragment preceding the entry named by HELLO.
        .byte $00, $00, $00, $00, $20, $93, $fe, $20, $c4, $09, $20, $50 ; $088c
        .byte $0b, $20, $6f, $09, $20, $8d, $0a, $20  ; $0898

enter_from_basic:
        jsr  $fe93
        jsr  $fe89
        jsr  L09D1
        jsr  L0B71
        jsr  L097A
        jsr  L0A9A
        jsr  L0B5A
        bit  $c081
        bit  $c081
        jsr  L0AC9
        jsr  L0A83
        jsr  L08F9
        lda  $08dd
        lsr  a
        lsr  a
        lsr  a
        lsr  a
        sta  $03b0
        lda  $08de
        sta  $03b1
        lda  $08df
        sta  $03b2
        jmp  $3000
        .byte $07, $01, $01                           ; $08dd

L08E0:
        bit  $c010
        lda  #$00
        sta  $03f4
        ldx  $08dd
        lda  $c088,x

L08EE:
        lda  $c000
        bpl  L08EE
        bit  $c010
        jmp  ($fffc)

L08F9:
        bit  $c081
        lda  #$4c
        cmp  $e000
        bne  L0910
        ldx  #$03

L0905:
        lda  $0976,x
        sta  $36,x
        dex
        bpl  L0905
        jmp  $e000

L0910:
        lda  #$09
        sta  $25
        jsr  $fc22
        ldy  #$30
        lda  #$09
        jsr  L0C1B
        jmp  L08E0
input_hook:
        rts

output_hook:
        sta  ($28),y
        jsr  $fe93
        jsr  $fe89
        jsr  initialize_file_buffers
        jmp  $08c4

        high_text "This package requires Applesoft BASIC" ; $0930
        .byte $8d, $8d                                ; $0955
        high_text "in ROM and 64K RAM to operate."    ; $0957
        .byte $00, $21, $09, $22, $09                 ; $0975

L097A:
        jsr  L0CEB
        lda  $03ad
        cmp  #$40
        bcs  L0995
        lda  #$0b
        sta  $25
        jsr  $fc22
        ldy  #$96
        lda  #$09
        jsr  L0C1B
        jmp  L08E0

L0995:
        rts
        high_text "  This diskette requires at least 64K" ; $0996
        .byte $8d                                     ; $09bb
        high_text "  of ram to operate."              ; $09bc
        .byte $00                                     ; $09d0

L09D1:
        lda  $03e7
        sta  $00
        lda  $03e8
        sta  $01
        ldy  #$00
        lda  ($00),y
        sta  $02
        iny
        lda  ($00),y
        sta  $03
        ldy  #$01
        lda  ($02),y
        sta  $08dd
        lsr  a
        lsr  a
        lsr  a
        lsr  a
        sta  $03b0
        iny
        lda  ($02),y
        sta  $08de
        sta  $03b1
        ldy  #$0e
        lda  ($02),y
        sta  $08df
        sta  $03b2
        rts
monitor_output:
        jsr  case_for_monitor
        jmp  $fdf0

L0A0E:
        sta  $0a39
        jsr  L0B71
        lda  #$05
        sta  $25
        jsr  $fc22
        ldy  #$74
        lda  #$0a
        jsr  L0C1B
        lda  $0a39
        jsr  $fdda
        lda  #$0a
        sta  $25
        jsr  $fc22
        ldy  #$3a
        lda  #$0a
        jsr  L0C1B
        jmp  L08E0
        .byte $00, $8d                                ; $0a39
        high_text "Boot error.  Please check your"    ; $0a3b
        .byte $8d, $8d                                ; $0a59
        high_text "diskette and disk drive."          ; $0a5b
        .byte $00                                     ; $0a73
        high_text "Error Number: "                    ; $0a74
        .byte $00                                     ; $0a82

L0A83:
        ldx  #$5c

L0A85:
        lda  $7700,x
        sta  $b600,x
        dex
        bpl  L0A85
        ldx  #$03

L0A90:
        lda  $775d,x
        sta  $bd00,x
        dex
        bpl  L0A90
        rts

L0A9A:
        lda  #$00
        sta  $3e
        lda  #$74
        sta  $3f
        lda  #$02
        ldy  #$00
        ldx  #$0b
        stx  a:$0040
        ldx  #$01
        jsr  L0CC9
        bcs  L0AC6
        lda  #$40
        sta  $e6
        jsr  $7400
        bit  $c050
        bit  $c052
        bit  $c055
        bit  $c057
        rts

L0AC6:
        jmp  L0A0E

L0AC9:
        lda  #$00
        sta  $3e
        lda  #$60
        sta  $3f
        lda  #$00
        ldy  #$0f
        ldx  #$09
        stx  a:$0040
        ldx  #$01
        jsr  L0CC9
        bcs  L0B57
        lda  #$00
        sta  $3e
        lda  #$30
        sta  $3f
        lda  #$01
        ldy  #$05
        ldx  #$06
        stx  a:$0040
        ldx  #$01
        jsr  L0CC9
        bcs  L0B57
        lda  #$00
        sta  $3e
        lda  #$6a
        sta  $3f
        lda  #$02
        ldy  #$0b
        ldx  #$0b
        stx  a:$0040
        ldx  #$01
        jsr  L0CC9
        bcs  L0B57
        clc
        lda  #$00
        sta  $3c
        adc  #$c4
        sta  $3e
        lda  #$6a
        sta  $3d
        adc  #$0a
        sta  $3f
        lda  #$00
        sta  $42
        lda  #$ad
        sta  $43
        ldy  #$00
        jsr  $fe2c
        clc
        lda  #$00
        sta  $3c
        adc  #$2e
        sta  $3e
        lda  #$60
        sta  $3d
        adc  #$08
        sta  $3f
        lda  #$d2
        sta  $42
        lda  #$b7
        sta  $43
        ldy  #$00
        jsr  $fe2c
        ldx  $08dd
        jsr  L0BD1
        jsr  L0F0F
        rts

L0B57:
        jmp  L0A0E

L0B5A:
        ldx  #$5c

L0B5C:
        lda  $b600,x
        sta  $7700,x
        dex
        bpl  L0B5C
        ldx  #$03

L0B67:
        lda  $bd00,x
        sta  $775d,x
        dex
        bpl  L0B67
        rts

L0B71:
        lda  #$08
        sta  $36
        lda  #$0a
        sta  $37
        bit  $c051
        bit  $c054
        jmp  $fc58
; Copy of the slot boot prefix used by this alternate loader.
        .byte $01, $4c, $1a, $08, $17, $0f, $00, $00, $0d, $0b, $09, $07 ; $0b82
        .byte $05, $03, $01, $0e, $0c, $0a, $08, $06, $04, $02, $0f, $4c ; $0b8e
        .byte $d1, $0b, $ad, $06, $08, $d0, $11, $a5  ; $0b9a
        .byte "+JJJJ"                                 ; $0ba2
        .byte $09, $c0, $85, $3f, $a9, $5c, $85, $3e, $8d, $06, $08, $ae ; $0ba7
        .byte $05, $08, $f0, $15, $bd, $07, $08, $85, $3d, $ce, $05, $08 ; $0bb3
        .byte $ad, $04, $08, $85, $27, $ce, $04, $08, $a6, $2b, $6c, $3e ; $0bbf
        .byte $00, $a6, $2b, $4c, $a0, $08            ; $0bcb

L0BD1:
        stx  $b7e9
        stx  $b7f7
        lda  #$01
        sta  $b7f8
        sta  $b7ea
        sta  $03b1
        txa
        lsr  a
        lsr  a
        lsr  a
        lsr  a
        sta  $03b0
        tax
        lda  #$00
        sta  $04f8,x
        sta  $0478,x
        ldx  #$00
        stx  $03b2
        stx  $b7eb
        rts
case_for_monitor:
        pha
        lda  $03ac
        cmp  #$02
        bcs  L0C19
        pla
        cmp  #$fb
        bcs  L0C1A
        cmp  #$61
        bcc  L0C1A
        cmp  #$7b
        bcc  L0C15
        cmp  #$e1
        bcc  L0C1A

L0C15:
        sec
        sbc  #$20
        .byte $24                                     ; $0c18

L0C19:
        pla

L0C1A:
        rts

L0C1B:
        sty  $0c24
        sta  $0c25
        ldy  #$00

L0C23:
        lda  $ffff,y
        beq  L0C33
        jsr  $fded
        iny
        bne  L0C23
        inc  $0c25
        bne  L0C23

L0C33:
        rts

L0C34:
        cpx  #$02
        beq  L0C44
        ldx  #$01
        bne  L0C44
        ldx  #$04
        lda  #$00
        tay
        bit  a:$00a2

L0C44:
        sta  $0cbc
        stx  $0cbd
        sty  $0cbe
        jsr  $03e3
        sty  $3c
        sta  $3d
        ldy  #$01
        lda  $03b0
        asl  a
        asl  a
        asl  a
        asl  a
        sta  ($3c),y
        iny
        lda  $03b1
        sta  ($3c),y
        iny
        lda  $03b2
        sta  ($3c),y
        iny
        lda  $0cbc
        sta  ($3c),y
        iny
        lda  $0cbe
        sta  ($3c),y
        ldy  #$08
        lda  $3e
        sta  ($3c),y
        iny
        lda  $3f
        sta  ($3c),y
        ldy  #$0c
        txa
        sta  ($3c),y
        lda  #$00
        sta  $48
        ldy  $3c
        lda  $3d
        jsr  $03d9
        lda  #$00
        sta  $48
        jsr  $03e3
        sty  $3c
        sta  $3d
        ldy  #$0e
        lda  $0cbd
        beq  L0CAD
        eor  #$04
        beq  L0CAD
        lda  ($3c),y
        sta  $03b2

L0CAD:
        lda  $0cbc
        bcc  L0CB5
        dey
        lda  ($3c),y

L0CB5:
        ldy  $0cbe
        ldx  $0cbd
        rts
        .byte $00, $00, $00                           ; $0cbc

read_sector_group:
        stx  $40
        ldx  #$01
        bne  $0cc9

write_sector_group:
        stx  $40
        ldx  #$02

L0CC9:
        pha
        clc
        lda  $3f
        adc  $40
        sta  $3f
        dec  $3f
        pla

L0CD4:
        jsr  L0C34
        bcs  L0CEA
        dec  $40
        beq  L0CEA
        dec  $3f
        dey
        bpl  L0CD4
        ldy  #$0f
        sec
        sbc  #$01
        bcs  L0CD4
        sec

L0CEA:
        rts

L0CEB:
        cli
        jsr  L0D9B
        lda  #$40
        sta  $03ad
        ldx  #$00
        stx  $03ac
        lda  $fbb3
        cmp  #$38
        beq  L0D65
        inx
        cmp  #$ea
        bne  L0D16
        lda  $fb1e
        cmp  #$ad
        beq  L0D10
        cmp  #$8a
        bne  L0D65

L0D10:
        stx  $03ac
        jmp  L0D65

L0D16:
        inx
        cmp  #$06
        bne  L0D65
        stx  $03ac
        lda  $fbc0
        bne  L0D32
        lda  #$82
        sta  $03ac
        asl  $03ad
        lda  #$41
        sta  $037f
        bne  L0D62

L0D32:
        bit  $c017
        bmi  L0D9A
        lda  #$82
        sta  $03ac
        sta  $c00c
        lda  #$40
        sta  $037f
        lda  #$28
        sta  $21
        sta  $c001
        sta  $c055
        jsr  $fc58
        sta  $c054
        sta  $c000
        sec
        jsr  $fe1f
        bcs  L0D62
        lda  #$84
        sta  $03ac

L0D62:
        jmp  L0D9A

L0D65:
        lda  $c083
        lda  $c083
        lda  $ffff
        tay
        eor  #$ff
        sta  $ffff
        cmp  $ffff
        sty  $ffff
        sta  $c081
        bne  L0D81
        beq  L0D9A

L0D81:
        lda  $bfff
        tay
        eor  #$ff
        sta  $bfff
        cmp  $bfff
        sty  $bfff
        bne  L0D95
        lda  #$30
        .byte $2c                                     ; $0d94

L0D95:
        lda  #$20
        sta  $03ad

L0D9A:
        rts

L0D9B:
        jsr  L0E3F
        lda  #$c7
        sta  $0dcf
        lda  #$06
        sta  $3d

L0DA7:
        ldx  $3d
        lda  #$00
        sta  $037d,x
        asl  $3c
        bcc  L0DE2
        lda  #$0d
        sta  $40

L0DB6:
        ldx  $40
        lda  signature_low,x
        sta  $3e
        lda  signature_high,x
        sta  $3f
        ldy  #$00

L0DC4:
        lda  ($3e),y
        beq  L0DDA
        tax
        iny
        lda  ($3e),y
        iny
        cmp  $cf00,x
        beq  L0DC4
        dec  $40
        bpl  L0DB6
        lda  #$01
        bne  L0DDD

L0DDA:
        iny
        lda  ($3e),y

L0DDD:
        ldx  $3d
        sta  $037d,x

L0DE2:
        dec  $0dcf
        dec  $3d
        bpl  L0DA7
        rts
match_slot_signature:
        sta  $40
        stx  $41
        lda  #$00
        sta  $0e3c
        sta  $0e3e
        sta  $0e11
        lda  #$c0
        sta  $0e12
        jsr  $0e3f
        lsr  $3c
        bcc  L0E22

L0E05:
        ldy  #$ff

L0E07:
        iny
        lda  ($40),y
        beq  L0E18
        tax
        iny
        lda  ($40),y
        cmp  $ffff,x
        clc
        bne  L0E22
        beq  L0E07

L0E18:
        sec
        inc  $0e3c
        lda  $0e12
        sta  $0e3e

L0E22:
        ror  $0e3d
        inc  $0e12
        lda  $0e12
        cmp  #$c8
        bne  L0E05
        lda  $0e3e
        and  #$0f
        tay
        ldx  $0e3c
        lda  $0e3d
        rts
        .byte $00, $00, $00                           ; $0e3c

L0E3F:
        lda  #$c0
        sta  $3f
        ldx  #$07
        stx  $3c

L0E47:
        ldy  #$00
        sty  $3e
        inc  $3f

L0E4D:
        lda  ($3e),y
        bit  $c000
        cmp  ($3e),y
        bne  L0E5A
        iny
        bne  L0E4D
        .byte $24                                     ; $0e59

L0E5A:
        clc
        ror  $3c
        dex
        bne  L0E47
        lda  $3c
        rts
; Split pointers to slot-ROM signature records. Each record ends in a zero offset and a device ID.
signature_low:
        .lobytes signature_0, signature_1, signature_2, signature_3, signature_4, signature_5, signature_6, signature_7, signature_8, signature_9, signature_10, signature_11, signature_12, signature_13
signature_high:
        .hibytes signature_0, signature_1, signature_2, signature_3, signature_4, signature_5, signature_6, signature_7, signature_8, signature_9, signature_10, signature_11, signature_12, signature_13
signature_0:
        .byte $01, $20, $03, $00, $05, $03, $07, $00, $00, $1f
signature_1:
        .byte $05, $38, $07, $18, $0b, $01, $0c, $31, $00, $20
signature_2:
        .byte $05, $18, $07, $38, $0b, $48, $0c, $98, $00, $21
signature_3:
        .byte $05, $48, $07, $48, $0b, $58, $0c, $ff, $00, $30
signature_4:
        .byte $05, $38, $07, $18, $0b, $01, $0c, $1b, $00, $50
signature_5:
        .byte $05, $38, $07, $18, $0b, $01, $0c, $1d, $00, $51
signature_6:
        .byte $01, $20, $03, $00, $05, $03, $07, $3c, $fe, $00, $00, $70
signature_7:
        .byte $01, $20, $03, $00, $05, $03, $07, $3c, $fe, $c9, $00, $71
signature_8:
        .byte $01, $20, $03, $00, $05, $03, $07, $3c, $fe, $17, $00, $72
signature_9:
        .byte $01, $20, $03, $00, $05, $03, $07, $55, $00, $73
signature_10:
        .byte $01, $20, $03, $00, $05, $03, $07, $3c, $5c, $48, $00, $70
signature_11:
        .byte $0c, $20, $fb, $d6, $00, $80
signature_12:
        .byte $01, $78, $03, $ff, $05, $20, $07, $c8, $00, $90
signature_13:
        .byte $01, $5f, $03, $5f, $05, $5f, $07, $5f, $00, $a0

L0F0F:
        ldx  #$2f

L0F11:
        lda  dos_vector_template,x
        sta  $03d0,x
        dex
        bpl  L0F11
        rts
        .include "dos-vectors.inc"

initialize_file_buffers:
        sec
        lda  #$d3
        sta  $40
        lda  #$ac
        sta  $41
        lda  #$01
        sta  $adcc

L0F59:
        ldy  #$00
        tya
        sta  ($40),y
        ldy  #$1e
        sec
        lda  $40
        sbc  #$2d
        sta  ($40),y
        pha
        lda  $41
        sbc  #$00
        iny
        sta  ($40),y
        tax
        dex
        pla
        pha
        iny
        sta  ($40),y
        txa
        iny
        sta  ($40),y
        tax
        dex
        pla
        pha
        iny
        sta  ($40),y
        iny
        txa
        sta  ($40),y
        dec  $adcc
        beq  L0FA1
        tax
        pla
        sec
        sbc  #$26
        iny
        sta  ($40),y
        pha
        txa
        sbc  #$00
        iny
        sta  ($40),y
        sta  $41
        pla
        sta  $40
        jmp  L0F59

L0FA1:
        pha
        lda  #$00
        iny
        sta  ($40),y
        iny
        sta  ($40),y
        pla
        sta  $74
        sta  $70
        pla
        sta  $73
        sta  $6f
        rts
