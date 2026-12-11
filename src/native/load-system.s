.macro high_text text
.repeat .strlen(text), I
        .byte .strat(text,I) | $80
.endrepeat
.endmacro

; Populate the language card and main-memory ampersand engine. Enter the engine at $6000 and run MENU.
.setcpu "6502"
.org $3000


load_system:
        jmp  L3008
alternate_entry:
        lda #$80
        sta $3093               ; select ENTER in place of MENU

L3008:
        bit  $c081
        lda  #$00
        sta  $3e
        lda  #$d0
        sta  $3f
        lda  #$08
        ldy  #$0d
        ldx  #$2f
        stx  a:$0040
        ldx  #$01
        jsr  read_sectors_backward
        bcs  L3087
        lda  #$00
        sta  $3e
        lda  #$60
        sta  $3f
        lda  #$05
        ldy  #$0e
        ldx  #$33
        stx  a:$0040
        ldx  #$01
        jsr  read_sectors_backward
        bcs  L3087
        jsr  $6000
        bit  $3093
        bmi  L3076
        lda  $03b0
        sta  $03b9
        sta  $03bc
        lda  $03b1
        sta  $03ba
        sta  $03bd
        lda  $03b2
        sta  $03be
        sta  $03bb
        cmp  #$fe
        beq  L3065
        inc  $03be

L3065:
        lda  #$ff
        sta  $03cf
        lda  #$8a
        sta  $ee
        lda  #$30
        sta  $ef
        ldx  #$04
        bne  L3080

L3076:
        lda  #$8e
        sta  $ee
        lda  #$30
        sta  $ef
        ldx  #$05

L3080:
        lda  #$00
        ldy  #$00
        jsr  load_named_file

L3087:
        jmp  L3094
        high_text "MENUENTER"                         ; $308a
        .byte $00                                     ; $3093

L3094:
        bit  $c010
        lda  #$00
        sta  $03f4
        jsr  L30CA
        lda  #$09
        sta  $25
        jsr  $fc22
        ldy  #$b8
        lda  #$30
        jsr  L3255

L30AD:
        lda  $c000
        bpl  L30AD
        bit  $c010
        jmp  ($fffc)
        high_text "Boot error."                       ; $30b8
        .byte 0
monitor_output:
        jsr $3236
        jmp $fdf0

L30CA:
        bit  $c051
        bit  $c054
        lda  #$c4
        sta  $36
        lda  #$30
        sta  $37
        jmp  $fc58
load_only:
        clc
        ror $3151

L30DF:
        jsr  L326E
        bcs  L3107
        stx  $ec
        cpx  #$02
        bne  L3103
        clc
        adc  $67
        sta  $af
        sta  $69
        tya
        adc  $68
        sta  $b0
        sta  $6a
        jsr  L3209
        bit  $3151
        bmi  L3103
        jsr  $d66c

L3103:
        bit  $c081
        rts

L3107:
        jmp  $d412

load_named_file:
        sec
        ror  $3151
        jsr  L30DF
        lda  $3c
        sta  $314f
        lda  $3d
        sta  $3150
        ldx  $ec
        cpx  #$02
        bne  L3134
        jsr  $d665
        bit  $c010
        jmp  $d7d2
        lda  $314f
        sta  $3c
        lda  $3150
        sta  $3d

L3134:
        lda  $3c
        sta  $3149
        lda  $3d
        cmp  #$d0
        sta  $314a
        bcc  L3148
        bit  $c083
        bit  $c083

L3148:
        jsr  $ffff
        bit  $c081
        rts
        .byte $00, $00, $00                           ; $314f
        stx  $40
        ldx  #$01
        bne  read_sectors_backward
        stx  $40
        ldx  #$02

read_sectors_backward:
        pha
        clc
        lda  $3f
        adc  $40
        sta  $3f
        dec  $3f
        pla

L3167:
        jsr  L317E
        bcs  L317D
        dec  $40
        beq  L317D
        dec  $3f
        dey
        bpl  L3167
        ldy  #$0f
        sec
        sbc  #$01
        bcs  L3167
        sec

L317D:
        rts

L317E:
        cpx  #$02
        beq  L318E

L3182:
        ldx  #$01
        bne  L318E
        ldx  #$04
        lda  #$00
        tay
        bit  a:$00a2

L318E:
        sta  $3206
        stx  $3207
        sty  $3208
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
        lda  $3206
        sta  ($3c),y
        iny
        lda  $3208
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
        lda  $3207
        beq  L31F7
        eor  #$04
        beq  L31F7
        lda  ($3c),y
        sta  $03b2

L31F7:
        lda  $3206
        bcc  L31FF
        dey
        lda  ($3c),y

L31FF:
        ldy  $3208
        ldx  $3207
        rts
        .byte $00, $00, $00                           ; $3206

L3209:
        lda  $67
        sta  $93
        lda  $68
        sta  $94

L3211:
        ldy  #$01
        lda  ($93),y
        bne  L3218
        rts

L3218:
        ldy  #$04

L321A:
        iny
        lda  ($93),y
        bne  L321A
        iny
        tya
        clc
        adc  $93
        tax
        ldy  #$00
        sta  ($93),y
        lda  $94
        adc  #$00
        iny
        sta  ($93),y
        stx  $93
        sta  $94
        bcc  L3211
        pha
        lda  $03ac
        cmp  #$02
        bcs  L3253
        pla
        cmp  #$fb
        bcs  L3254
        cmp  #$61
        bcc  L3254
        cmp  #$7b
        bcc  L324F
        cmp  #$e1
        bcc  L3254

L324F:
        sec
        sbc  #$20
        .byte $24                                     ; $3252

L3253:
        pla

L3254:
        rts

L3255:
        sty  $325e
        sta  $325f
        ldy  #$00

L325D:
        lda  $ffff,y
        beq  L326D
        jsr  $fded
        iny
        bne  L325D
        inc  $325f
        bne  L325D

L326D:
        rts

L326E:
        jsr  L336C
        tax
        bcs  L3299
        and  #$7f
        sta  $3358
        lda  $fa
        sta  $3e
        lda  $fb
        sta  $3f
        jsr  L33EF
        bcs  L3299
        bvc  L328B
        jmp  L3337

L328B:
        lda  $3358
        cmp  #$02
        beq  L329A
        cmp  #$04
        beq  L32D1
        ldx  #$0d
        sec

L3299:
        rts

L329A:
        lda  $3356
        ora  $3357
        bne  L32AC
        lda  $67
        sta  $3356
        lda  $68
        sta  $3357

L32AC:
        ldy  #$00
        lda  ($fa),y
        sta  $00
        sbc  #$fe
        sta  $ee
        iny
        lda  ($fa),y
        sta  $01
        sbc  #$00
        sta  $ef
        ldy  #$02
        bcs  L3301

L32C3:
        jsr  L3359

L32C6:
        lda  ($fa),y
        sta  ($ec),y
        iny
        cpy  $ee
        bcc  L32C6
        bcs  L3340

L32D1:
        lda  $3356
        ora  $3357
        bne  L32E9
        ldy  #$00
        lda  ($fa),y
        sta  $3356
        iny
        lda  ($fa),y
        jsr  L3493
        sta  $3357

L32E9:
        ldy  #$02
        sec
        lda  ($fa),y
        sta  $00
        sbc  #$fc
        sta  $ee
        iny
        lda  ($fa),y
        sta  $01
        sbc  #$00
        sta  $ef
        ldy  #$04
        bcc  L32C3

L3301:
        jsr  L3359

L3304:
        lda  ($fa),y
        sta  ($ec),y
        iny
        bne  L3304
        lda  $ef
        beq  L3324

L330F:
        inc  $ed
        lda  $ec
        sta  $3e
        lda  $ed
        sta  $3f
        jsr  L33EF
        bcs  L3352
        bvs  L3340
        dec  $ef
        bne  L330F

L3324:
        lda  $fa
        sta  $3e
        lda  $fb
        sta  $3f
        jsr  L33EF
        bcs  L3352
        bvs  L3340
        inc  $ed
        ldy  #$00

L3337:
        lda  ($fa),y
        sta  ($ec),y
        iny
        dec  $ee
        bne  L3337

L3340:
        ldx  $3358
        lda  $3356
        sta  $3c
        lda  $3357
        sta  $3d
        lda  $00
        ldy  $01
        clc

L3352:
        bit  $c010
        rts
        .byte $00, $00, $00                           ; $3356

L3359:
        sty  $3361
        lda  $3356
        sec
        sbc  #$ff
        sta  $ec
        lda  $3357
        sbc  #$00
        sta  $ed
        rts

L336C:
        sty  $3356
        jsr  L3493
        sta  $3357
        stx  $342d
        jsr  L3450
        txa
        bcs  L33EE
        jsr  L340E
        lda  $44
        sta  $3446
        lda  $45
        sta  $3447
        lda  $42
        sta  $344a
        sta  $fe
        lda  $43
        sta  $344b
        sta  $ff
        lda  $40
        sta  $344c
        sta  $fc
        lda  $41
        sta  $344d
        sta  $fd
        lda  $3e
        sta  $344e
        sta  $fa
        lda  $3f
        sta  $344f
        sta  $fb
        lda  $03b0
        sta  $3444
        lda  $03b1
        sta  $3443
        lda  $03b2
        sta  $3442
        lda  #$00
        sta  $40
        sta  $41
        jsr  $03dc
        sty  $9d
        sta  $9e
        ldy  #$11

L33D6:
        lda  $343e,y
        sta  ($9d),y
        dey
        bpl  L33D6
        ldx  #$02
        jsr  $03d6
        jsr  L342E
        ldy  #$07
        bcc  L33EC
        ldy  #$0a

L33EC:
        lda  ($9d),y

L33EE:
        rts

L33EF:
        lda  $40
        asl  a
        clc
        adc  #$0c
        tay
        inc  $40
        lda  ($fc),y
        beq  L3409
        tax
        iny
        lda  ($fc),y
        tay
        txa
        jsr  L3182
        ldx  #$08
        clv
        rts

L3409:
        bit  $340d
        clc
        rts

L340E:
        lda  #$a0
        ldy  #$1d

L3412:
        sta  ($44),y
        dey
        bpl  L3412
        ldy  $342d
        beq  L342C
        dey
        cpy  #$1d
        bcc  L3423
        ldy  #$1d

L3423:
        lda  ($ee),y
        ora  #$80
        sta  ($44),y
        dey
        bpl  L3423

L342C:
        rts
        .byte $00                                     ; $342d

L342E:
        lda  $3446
        sta  $44
        lda  $3447
        sta  $45
        lda  #$00
        tay
        sta  ($44),y
        rts
        .byte $01                                     ; $343e
        .res 17, $00                                  ; $343f

L3450:
        clc
        ldy  $03de
        lda  #$00
        sta  $3c
        sty  $3d
        ldy  #$00
        lda  ($3c),y
        sta  $44
        iny
        lda  ($3c),y
        sta  $45

L3465:
        ldy  #$00
        lda  ($44),y
        beq  L347E
        ldy  #$25
        lda  ($44),y
        pha
        dey
        lda  ($44),y
        sta  $44
        pla
        sta  $45
        bne  L3465
        sec
        ldx  #$0c
        rts

L347E:
        ldy  #$1f
        ldx  #$05

L3482:
        lda  ($44),y
        sta  $3e,x
        dey
        dex
        lda  ($44),y
        sta  $3e,x
        iny
        iny
        iny
        dex
        bpl  L3482
        rts

L3493:
        cmp  #$c0
        bcs  L3499
        bcc  L34AE

L3499:
        cmp  #$d0
        bcs  L34A8
        bit  $c08b
        bit  $c08b
        clc
        adc  #$10
        bcc  L34AE

L34A8:
        bit  $c083
        bit  $c083

L34AE:
        rts
; Unused 337-byte suffix identical to side 1 logical byte offset $0BAF in RWTS.
        .byte $d5, $bc, $a9, $ad, $20, $d5, $bc, $a5, $41, $20, $c4, $bc ; $34af
        .byte $a5, $44, $20, $c4, $bc, $a5, $3f, $20, $c4, $bc, $a5 ; $34bb
        .byte "AEDE?HJ"                               ; $34c6
        .byte $05, $3e, $9d, $8d, $c0, $bd, $8c, $c0, $68, $09, $aa, $20 ; $34cd
        .byte $d4, $bc, $a9, $de, $20, $d5, $bc, $a9, $aa, $20, $d5, $bc ; $34d9
        .byte $a9, $eb, $20, $d5, $bc, $18, $bd, $8e, $c0, $bd, $8c, $c0 ; $34e5
        .byte $60, $48, $4a, $05, $3e, $9d, $8d, $c0, $dd, $8c, $c0, $68 ; $34f1
        .byte $ea, $ea, $ea, $09, $aa, $ea, $ea, $48, $68, $9d, $8d, $c0 ; $34fd
        .byte $dd, $8c, $c0, $60, $88, $a5, $e8, $91, $a0, $94, $88, $96 ; $3509
        .byte $e8, $91, $a0, $94, $88, $96, $91, $91, $c8, $94, $d0, $96 ; $3515
        .byte $91, $91, $c8, $94, $d0, $96, $91, $a3, $c8, $a0, $a5, $85 ; $3521
        .byte $a4, $84, $48, $85, $49, $a0, $02, $8c, $f8, $06, $a0, $04 ; $352d
        .byte $8c, $f8, $04, $a0, $01, $b1, $48, $aa, $a0, $0f, $d1, $48 ; $3539
        .byte $f0, $1b, $8a, $48, $b1, $48, $aa, $68, $48, $91, $48, $bd ; $3545
        .byte $8e, $c0, $a0, $08, $bd, $8c, $c0, $dd, $8c, $c0, $d0, $f6 ; $3551
        .byte $88, $d0, $f8, $68, $aa, $bd, $8e, $c0, $bd, $8c, $c0, $a0 ; $355d
        .byte $08, $bd, $8c, $c0, $48, $68, $48, $68, $8e, $f8, $05, $dd ; $3569
        .byte $8c, $c0, $d0, $03, $88, $d0, $ee, $08, $bd, $89, $c0, $a0 ; $3575
        .byte $06, $b1, $48, $99, $36, $00, $c8, $c0, $0a, $d0, $f6, $a0 ; $3581
        .byte $03, $b1, $3c, $85, $47, $a0, $02, $b1, $48, $a0, $10, $d1 ; $358d
        .byte $48, $f0, $06, $91, $48, $28, $a0, $00, $08, $6a, $90, $05 ; $3599
        .byte $bd, $8a, $c0, $b0, $03, $bd, $8b, $c0, $66, $35, $28, $08 ; $35a5
        .byte $d0, $0b, $a0, $07, $20, $00, $ba, $88, $d0, $fa, $ae, $f8 ; $35b1
        .byte $05, $a0, $04, $b1, $48, $20, $5a, $be, $28, $d0, $11, $a4 ; $35bd
        .byte $47, $10, $0d, $a0, $12, $88, $d0, $fd, $e6, $46, $d0, $f7 ; $35c9
        .byte $e6, $47, $d0, $f3, $a0, $0c, $b1, $48, $f0, $5a, $c9, $04 ; $35d5
        .byte $f0, $58, $6a, $08, $b0, $03, $20, $00, $b8, $a0, $30, $8c ; $35e1
        .byte $78, $05, $ae, $f8, $05, $20, $44, $b9, $90, $24, $ce, $78 ; $35ed
        .byte $05, $10, $f3, $ad, $78, $04, $48       ; $35f9
