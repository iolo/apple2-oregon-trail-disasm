; FLOAT loads this $3000 ampersand extension to composite the raft and rocks over the Columbia River.
; The second ampersand in FLOAT line 31000 restores the resident handler.
.setcpu "6502"
.org $3000


install_raft_commands:
        lda  #$4c
        cmp  $03f5
        sta  $03f5
        bne  L301E
        ldy  $03f6
        lda  $03f7
        cpy  #$2b
        bne  L3018
        cmp  #$30
        beq  L3028

L3018:
        sty  $3076
        sta  $3077

L301E:
        lda  #$2b
        sta  $03f6
        lda  #$30
        sta  $03f7

L3028:
        jmp  L3BF4

dispatch_command:
        cmp  #$af
        bne  L3032
        jmp  restore_ampersand_vector

L3032:
        lda  #$cf
        sta  $9d
        lda  #$3a
        sta  $9e
        ldy  #$00
        sty  $0d
        dey
        sty  $0e
        sty  $0f

L3043:
        inc  $0e
        bne  L3049
        inc  $9e

L3049:
        inc  $0f

L304B:
        ldy  $0f
        lda  ($b8),y
        ldy  $0e
        sec
        sbc  ($9d),y
        beq  L3043
        cmp  #$80
        beq  L3078

L305A:
        ldy  $0e
        lda  #$00
        sta  $0f
        inc  $0d

L3062:
        lda  ($9d),y
        iny
        bne  L3069
        inc  $9e

L3069:
        asl  a
        bcc  L3062
        sty  $0e
        lda  ($9d),y
        bne  L304B
        jsr  a:$00b7
        jmp  $dec9

L3078:
        ldy  $0f
        iny
        lda  ($b8),y
        beq  L3089
        bmi  L3089
        cmp  #$3a
        beq  L3089
        cmp  #$2c
        bne  L305A

L3089:
        tya
        clc
        adc  $b8
        sta  $b8
        bcc  L3093
        inc  $b9

L3093:
        lda  $0d
        asl  a
        tay
        lda  raft_command_vectors,y
        clc
        adc  #$01
        sta  $30b6
        lda  raft_command_vectors+1,y
        adc  #$00
        sta  $30b7
        jsr  a:$00b7
        cmp  #$2c
        bne  L30B2
        jsr  a:$00b1

L30B2:
        jsr  a:$00b7
        jsr  $ffff
        bit  $c081
        rts

restore_ampersand_vector:
        lda  $3076
        sta  $03f6
        lda  $3077
        sta  $03f7
        jmp  a:$00b1

L30CB:
        lda  $93
        sta  $3139
        lda  $94
        sta  $313a
        lda  $95
        sta  $314c
        lda  $96
        sta  $314d
        lda  $97
        sta  $316b
        lda  $98
        sta  $316c
        ldy  #$7f
        lda  ($d4),y
        sta  $31a8
        eor  #$7f
        sta  $31ac
        ldx  #$00
        stx  $31a9
        lda  $88
        sta  $8c

L30FE:
        ldy  $8c
        cpy  #$c0
        bcc  L3114
        inc  $316b
        bne  L310C
        inc  $316c

L310C:
        txa
        clc
        adc  $87
        tax
        jmp  L319E

L3114:
        lda  hgr_row_lo,y
        sta  $99
        lda  hgr_row_hi,y
        ora  $e6
        sta  $9a
        lda  $86
        sta  $8a
        lda  $87
        sta  $8b
        lda  $31a8
        sta  $31aa
        lda  $31a9
        sta  $31ab

L3134:
        lda  #$00
        sta  $3e
        lda  $fffa,x
        and  #$7f
        tay
        lda  ($d2),y
        ora  $31aa
        sta  $316e
        lda  ($d4),y
        sta  $31aa
        lda  $fffe,x
        asl  a
        ror  $3e
        lsr  a
        tay
        lda  ($d2),y
        ora  $3e
        ora  $31ab
        sta  $3170
        lda  ($d4),y
        sta  $31ab

L3162:
        ldy  $8a
        cpy  #$28
        bcs  L3173
        lda  ($99),y
        sta  $ffff,x
        and  #$ff
        eor  #$ff
        sta  ($99),y

L3173:
        inx
        iny
        sty  $8a
        dec  $8b
        bmi  L319E
        bne  L3134
        inc  $316b
        bne  L3185
        inc  $316c

L3185:
        dex
        cpy  #$28
        bcs  L3162
        lda  $31aa
        ora  $31ac
        sta  $316e
        lda  $31ab
        ora  $3e
        sta  $3170
        jmp  L3162

L319E:
        inc  $8c
        dec  $89
        beq  L31A7
        jmp  L30FE

L31A7:
        rts
        .byte $00, $00, $00, $00, $00                 ; $31a8

L31AD:
        clc
        lda  $86
        adc  $87
        sta  $8b
        clc
        lda  $88
        adc  $89
        sta  $8d
        lda  $93
        sta  $31ec
        lda  $94
        sta  $31ed
        lda  $88
        sta  $8c
        ldx  #$00
        ldy  $8c

L31CD:
        cpy  #$c0
        bcc  L31D9
        txa
        clc
        adc  $87
        tax
        jmp  L31F6

L31D9:
        lda  hgr_row_lo,y
        sta  $97
        lda  hgr_row_hi,y
        ora  $e6
        sta  $98
        ldy  $86

L31E7:
        cpy  #$28
        bcs  L31F0
        lda  $ffff,x
        sta  ($97),y

L31F0:
        inx
        iny
        cpy  $8b
        bne  L31E7

L31F6:
        inc  $8c
        ldy  $8c
        cpy  $8d
        bne  L31CD
        rts

; Copy the HGR rectangle under a sprite to its save buffer before drawing.
save_background_rect:
        clc
        lda  $86
        adc  $87
        sta  $8b
        clc
        lda  $88
        adc  $89
        sta  $8d
        lda  $93
        sta  $3240
        lda  $94
        sta  $3241
        lda  $88
        sta  $8c
        ldx  #$00
        ldy  $8c

L321F:
        cpy  #$c0
        bcc  L322B
        txa
        clc
        adc  $87
        tax
        jmp  L3248

L322B:
        lda  hgr_row_lo,y
        sta  $97
        lda  hgr_row_hi,y
        ora  $e6
        sta  $98
        ldy  $86

L3239:
        cpy  #$28
        bcs  L3242
        lda  ($97),y
        sta  $ffff,x

L3242:
        inx
        iny
        cpy  $8b
        bne  L3239

L3248:
        inc  $8c
        ldy  $8c
        cpy  $8d
        bne  L321F
        rts

L3251:
        ldy  #$00
        sta  $3286
        stx  $3287
        lda  #$00
        sta  $3289
        ldx  #$08

L3260:
        asl  a
        rol  $3289
        asl  $3287
        bcc  L3272
        clc
        adc  $3286
        bcc  L3272
        inc  $3289

L3272:
        dex
        bne  L3260
        sta  $3288
        tya
        clc
        adc  $3288
        bcc  L3282
        inc  $3289

L3282:
        ldy  $3289
        rts
        .byte $00, $00, $00, $00                      ; $3286

L328A:
        sta  $8a
        sty  $8b
        stx  $32f3
        txa
        ldx  #$86
        jsr  L332A
        lda  #$00
        sta  $32f5
        sta  $32f4

L329F:
        ldx  #$88
        jsr  L332A
        lda  #$d7
        jsr  L32F6
        ldx  $32f4
        ror  $333d,x
        inc  $32f4
        lda  $32f4
        cmp  $32f3
        bcc  L329F
        lda  $32f3
        ldx  #$86
        jsr  L3328
        lda  #$00
        sta  $32f4

L32C7:
        ldx  #$88
        jsr  L3328
        lda  #$3f
        jsr  L32F6
        ldx  $32f4
        and  $333d,x
        sta  $333d,x
        ora  $32f5
        sta  $32f5
        inc  $32f4
        lda  $32f4
        cmp  $32f3
        bcc  L32C7
        asl  $32f5
        lda  #$3d
        ldy  #$33
        rts
        .byte $00, $00, $00                           ; $32f3

L32F6:
        sta  $3301
        ldy  #$ff
        ldx  #$03

L32FD:
        lda  $86,x
        clc
        adc  #$ff
        sta  $93,x
        bcc  L3308
        sty  $93,x

L3308:
        dex
        bpl  L32FD
        lda  $93
        cmp  $96
        beq  L3321
        bcs  L3323
        cmp  $95
        bcs  L3321
        lda  $94
        cmp  $96
        bcs  L3321
        cmp  $95
        bcc  L3323

L3321:
        sec
        .byte $24                                     ; $3322

L3323:
        clc
        php
        ror  a
        plp
        rts

L3328:
        asl  a
        .byte $2c                                     ; $3329

L332A:
        asl  a
        .byte $2c                                     ; $332b
        sec
        .byte $24                                     ; $332d
        clc
        rol  a
        tay
        lda  ($8a),y
        sta  $00,x
        iny
        iny
        inx
        lda  ($8a),y
        sta  $00,x
        rts
        .res 9, $00                                   ; $333d

column_from_pixel:
        jsr  L3375
        ldy  $3343
        lda  $3342
        rts
        stx  $3341
        lda  #$00
        sta  $3343
        jsr  get_scanline_byte
        lda  $3344
        ldy  $3345
        rts

pixel_to_byte:
        stx  $3341
        jsr  L3375
        jsr  get_scanline_byte
        lda  $3344
        ldy  $3345
        ldx  $3342
        rts

L3375:
        ldx  #$00
        stx  $33af
        stx  $33b0
        cpy  #$00
        beq  L3389
        ldx  #$10
        stx  $33b0
        sec
        sbc  #$70

L3389:
        ldx  #$05

L338B:
        cmp  $33a9,x
        php
        rol  $33af
        plp
        bcc  L3398
        sbc  $33a9,x

L3398:
        dex
        bpl  L338B
        sta  $3342
        lda  $33b0
        clc
        adc  $33af
        sta  $3343
        rts
        .byte $07, $0e, $1c, $38, $70, $e0, $00, $00  ; $33a9

get_scanline_byte:
        ldx  $3341
        lda  hgr_row_hi,x
        ora  $e6
        sta  $3345
        clc
        lda  hgr_row_lo,x
        adc  $3343
        sta  $3344
        rts

L33C7:
        cpx  #$00
        beq  L33D0
        sec
        sbc  #$e0
        ldx  #$20

L33D0:
        stx  $33f1
        ldx  #$00
        stx  $33f2
        ldx  #$05

L33DA:
        cmp  $33f3,x
        bcc  L33E2
        sbc  $33f3,x

L33E2:
        rol  $33f2
        dex
        bpl  L33DA
        tax
        clc
        lda  $33f1
        adc  $33f2
        rts
        .byte $00, $00, $07, $0e, $1c, $38, $70, $e0  ; $33f1

L33F9:
        sta  $347c
        stx  $347d
        ldx  #$1f

L3401:
        lda  $50,x
        sta  $347e,x
        dex
        bpl  L3401
        ldx  #$00

L340B:
        lda  $347c
        sta  $50,x
        lda  $347d
        sta  $51,x
        clc
        lda  $347c
        adc  #$80
        sta  $60,x
        lda  $347d
        adc  #$00
        sta  $61,x
        inc  $347d
        inx
        inx
        cpx  #$0e
        bcc  L340B
        lda  #$00
        sta  $347b

L3432:
        lda  $347b
        sta  $347c
        lda  #$00
        sta  $347d
        ldx  #$00
        ldy  #$06
        jmp  L3450

L3444:
        asl  $347c
        asl  $347c
        rol  $347d
        lsr  $347c

L3450:
        lda  $347c
        sta  ($50,x)
        lda  $347d
        sta  ($60,x)
        inc  $50,x
        bne  L3460
        inc  $51,x

L3460:
        inc  $60,x
        bne  L3466
        inc  $61,x

L3466:
        inx
        inx
        dey
        bpl  L3444
        inc  $347b
        bpl  L3432
        ldx  #$1f

L3472:
        lda  $347e,x
        sta  $50,x
        dex
        bpl  L3472
        rts
        .res 35, $00                                  ; $347b

L349E:
        asl  a
        tay
        iny
        lda  $031e
        sta  $fe
        lda  $031f
        jsr  L34DF
        sta  $ff
        lda  ($fe),y
        sta  $34de
        and  #$3f
        tax
        dey
        lda  ($fe),y
        clc
        adc  $fe
        sta  $fe
        txa
        adc  $ff
        sta  $ff
        ldy  #$00
        lda  ($fe),y
        tax
        iny
        lda  ($fe),y
        tay
        lda  $fe
        clc
        adc  #$02
        sta  $fe
        lda  $ff
        adc  #$00
        sta  $ff
        txa
        bit  $34de
        rts
        .byte $00                                     ; $34de

L34DF:
        cmp  #$c0
        bcs  L34E5
        bcc  L34FA

L34E5:
        cmp  #$d0
        bcs  L34F4
        bit  $c08b
        bit  $c08b
        clc
        adc  #$10
        bcc  L34FA

L34F4:
        bit  $c083
        bit  $c083

L34FA:
        rts
        .include "../assets/hgr-rows.inc"

L367B:
        lda  $fe
        sta  $36a9
        lda  $ff
        sta  $36aa
        ldx  #$00
        stx  $95

L3689:
        ldx  $ee
        cpx  #$c0
        bcs  L36B7
        lda  hgr_row_lo,x
        sta  $26
        lda  hgr_row_hi,x
        ora  a:$00e6
        sta  $27
        ldx  $93
        stx  $96
        ldx  #$00
        ldy  $ec

L36A4:
        cpy  #$28
        bcs  L36B1
        lda  $ffff,x
        eor  ($26),y
        eor  ($26),y
        sta  ($26),y

L36B1:
        iny
        inx
        dec  $96
        bne  L36A4

L36B7:
        inc  $ee
        clc
        lda  $93
        adc  $36a9
        sta  $36a9
        bcc  L36C7
        inc  $36aa

L36C7:
        dec  $94
        bne  L3689
        rts

L36CC:
        sta  $93
        sty  $94
        lda  $fe
        sta  $3728
        lda  $ff
        sta  $3729
        txa
        lsr  a
        ror  $377a
        lsr  a
        ror  $377b
        ldx  $ed
        beq  L367B
        lda  $377c,x
        sta  $3722
        sta  $375d
        jsr  L3AC4
        sta  $3738
        sty  $3739
        jsr  L3ACE
        sta  $3747
        sty  $3748

L3702:
        ldx  $ee
        cpx  #$c0
        bcs  L3762
        lda  hgr_row_lo,x
        sta  $26
        lda  hgr_row_hi,x
        ora  a:$00e6
        sta  $27
        ldx  #$00
        stx  $96
        ldx  $93
        stx  $95
        ldy  $ec
        lda  ($26),y
        and  #$ff
        sta  $5e

L3725:
        ldx  $96
        lda  $ffff,x
        clv
        bpl  L3730
        bit  L3779

L3730:
        and  #$7f
        tax
        cpy  #$28
        bcs  L3746
        lda  $ffff,x
        ora  $5e
        bvc  L3740
        ora  #$80

L3740:
        eor  ($26),y
        eor  ($26),y
        sta  ($26),y

L3746:
        lda  $ffff,x
        sta  $5e
        iny
        inc  $96
        dec  $95
        bne  L3725
        cpy  #$28
        bcs  L3762
        bvc  L375A
        ora  #$80

L375A:
        eor  ($26),y
        and  #$ff
        eor  ($26),y
        sta  ($26),y

L3762:
        inc  $ee
        clc
        lda  $93
        adc  $3728
        sta  $3728
        bcc  L3772
        inc  $3729

L3772:
        dec  $94
        beq  L3779
        jmp  L3702

L3779:
        rts
        .byte $00, $00, $00, $01, $03, $07, $0f, $1f, $3f ; $377a

L3783:
        cpx  #$00
        clc
        bpl  L3795
        eor  #$ff
        tay
        txa
        eor  #$ff
        tax
        iny
        bne  L3793
        inx

L3793:
        tya
        sec

L3795:
        php
        jsr  L33C7
        plp
        bcc  L37AB
        eor  #$ff
        tay
        txa
        eor  #$07
        cmp  #$07
        bcc  L37A9
        lda  #$00
        iny

L37A9:
        tax
        tya

L37AB:
        rts

set_sprite_buffer:
        sty  $fe
        sta  $ff
        jsr  L39EA
        sta  $ec
        sty  $ed
        jsr  L39FF
        ldy  #$0e
        lda  $fe
        sta  ($ec),y
        iny
        lda  $ff
        sta  ($ec),y
        rts

disable_sprite:
        stx  $37f9
        jsr  L39EA
        sta  $ec
        sty  $ed
        ldx  #$02
        jsr  L39EA
        sta  $ee
        sty  $ef
        ldy  #$10
        dey

L37DC:
        lda  ($ec),y
        sta  ($ee),y
        dey
        bpl  L37DC
        ldx  #$02
        jsr  L38BA
        ldx  #$01
        jsr  L394B
        ldx  $37f9
        jsr  L39FF
        ldx  #$02
        jsr  L3932
        rts
        .byte $00                                     ; $37f9

place_sprite:
        sta  $ee
        sty  $ef
        ldy  #$00
        lda  ($ee),y
        tax
        stx  $3893
        jsr  L39EA
        sta  $ec
        sty  $ed
        ldy  #$01
        lda  ($ee),y
        pha
        jsr  L349E
        sty  $3c
        ldy  #$03
        sta  ($ec),y
        lda  $3c
        ldy  #$05
        sta  ($ec),y
        ldy  #$06
        lda  $fe
        sta  ($ec),y
        lda  $ff
        iny
        sta  ($ec),y
        pla
        clc
        adc  #$01
        jsr  L349E
        ldy  #$08
        lda  $fe
        sta  ($ec),y
        iny
        lda  $ff
        sta  ($ec),y
        ldy  #$03
        lda  ($ee),y
        tax
        dey
        lda  ($ee),y
        jsr  L3783
        ldy  #$02
        sta  ($ec),y
        txa
        dey
        sta  ($ec),y
        ldy  #$04
        lda  ($ee),y
        ldy  #$04
        sta  ($ec),y
        ldx  $3893
        jsr  L38BA
        ldx  $3893
        jsr  L394B
        ldy  #$00
        lda  #$80
        sta  ($ec),y
        ldx  $3893
        jsr  L3932
        ldx  #$03
        ldy  #$05

L3875:
        lda  ($ec),y
        sta  $86,x
        dey
        dex
        bpl  L3875
        ldx  #$03
        ldy  #$0d

L3881:
        lda  $86,x
        sta  ($ec),y
        dey
        dex
        bpl  L3881
        ldy  #$0b
        lda  ($ec),y
        clc
        adc  #$01
        sta  ($ec),y
        rts
        .byte $00                                     ; $3893

remove_sprite:
        stx  $38b9
        jsr  L39EA
        sta  $ec
        sty  $ed
        jsr  L38BA
        ldx  $38b9
        jsr  L394B
        ldx  $38b9
        lda  #$00
        sta  $3ac1,x
        jsr  L3932
        ldx  $38b9
        jsr  L39FF
        rts
        .byte $00                                     ; $38b9

L38BA:
        stx  $3931
        lda  #$00

L38BF:
        sta  $3ac1,x
        dex
        bpl  L38BF
        ldx  $3931
        lda  #$80
        sta  $3ac1,x
        cpx  #$00
        beq  L392D
        jsr  L39EA
        sta  $30
        sty  $31
        jsr  L3969
        lda  #$b5
        ldy  #$3a
        jsr  L328A
        jsr  L39C9
        ldy  #$02
        lda  $3931
        asl  a
        asl  a
        tax
        lda  ($30),y
        sta  $3ab5,x
        iny
        inx
        inx
        clc
        adc  ($30),y
        sta  $3ab5,x
        iny
        dex
        lda  ($30),y
        sta  $3ab5,x
        iny
        inx
        inx
        clc
        adc  ($30),y
        sec
        sbc  #$01
        sta  $3ab5,x

L390E:
        ldx  $3931
        lda  #$b5
        ldy  #$3a
        jsr  L328A
        jsr  L39C9
        bcc  L392D
        dec  $3931
        beq  L392D
        ldx  $3931

L3925:
        lda  $3ac1,x
        bmi  L390E
        dex
        bpl  L3925

L392D:
        ldx  $3931
        rts
        .byte $00                                     ; $3931

L3932:
        lda  $3ac1,x
        bpl  L3947
        jsr  L39EA
        sta  $30
        sty  $31
        ldy  #$00
        lda  ($30),y
        bpl  L3947
        jsr  L3A09

L3947:
        dex
        bpl  L3932
        rts

L394B:
        stx  $3967
        ldx  #$00
        stx  $3968

L3953:
        lda  $3ac1,x
        bpl  L395B
        jsr  L3A56

L395B:
        inx
        stx  $3968
        cpx  $3967
        bcc  L3953
        beq  L3953
        rts
        .byte $00, $00                                ; $3967

L3969:
        stx  $97
        stx  $03c0
        sta  $93
        sty  $94
        txa
        asl  a
        asl  a
        clc
        adc  #$b5
        sta  $95
        lda  #$3a
        adc  #$00
        sta  $96
        ldx  #$00

L3982:
        ldy  #$0a

L3984:
        lda  ($93),y
        sta  ($95,x)
        clc
        lda  #$02
        adc  $95
        sta  $95
        bcc  L3993
        inc  $96

L3993:
        lda  ($93),y
        iny
        clc
        adc  ($93),y
        sec
        sbc  #$01
        sta  ($95,x)
        iny
        lda  $95
        bne  L39A5
        dec  $96

L39A5:
        dec  $95
        cpy  #$0e
        bcc  L3984
        sec
        lda  $93
        sbc  #$10
        sta  $93
        bcs  L39B6
        dec  $94

L39B6:
        sec
        lda  $95
        sbc  #$06
        sta  $95
        bcs  L39C1
        dec  $96

L39C1:
        dec  $97
        bpl  L3982
        ldx  $03c0
        rts

L39C9:
        sta  $93
        sty  $94
        lsr  $39e9
        ldy  $3931
        dey

L39D4:
        lda  ($93),y
        ora  $3ac1,y
        sta  $3ac1,y
        ora  $39e9
        sta  $39e9
        dey
        bpl  L39D4
        asl  $39e9
        rts
        .byte $00                                     ; $39e9

L39EA:
        stx  $03c0
        lda  #$10
        jsr  L3251
        clc
        adc  #$85
        pha
        tya
        adc  #$3a
        tay
        pla
        ldx  $03c0
        rts

L39FF:
        lda  #$00
        ldy  #$0f

L3A03:
        sta  ($ec),y
        dey
        bpl  L3A03
        rts

L3A09:
        stx  $3a55
        jsr  L39EA
        sta  $30
        sty  $31
        ldy  #$01
        lda  ($30),y
        tax
        dey
        lda  #$80
        sta  ($30),y
        jsr  L3AC4
        sta  $d2
        sty  $d3
        jsr  L3ACE
        sta  $d4
        sty  $d5
        ldx  #$03
        ldy  #$05

L3A2F:
        lda  ($30),y
        sta  $86,x
        dey
        dex
        bpl  L3A2F
        ldx  #$03
        ldy  #$09

L3A3B:
        lda  ($30),y
        sta  $93,x
        dey
        dex
        bpl  L3A3B
        ldy  #$0e
        lda  ($30),y
        sta  $97
        iny
        lda  ($30),y
        sta  $98
        jsr  L30CB
        ldx  $3a55
        rts
        .byte $00                                     ; $3a55

L3A56:
        stx  $3a84
        jsr  L39EA
        sta  $30
        sty  $31
        ldy  #$00
        lda  ($30),y
        bpl  L3A80
        ldy  #$0d
        ldx  #$03

L3A6A:
        lda  ($30),y
        sta  $86,x
        dey
        dex
        bpl  L3A6A
        ldy  #$0e
        lda  ($30),y
        sta  $93
        iny
        lda  ($30),y
        sta  $94
        jsr  L31AD

L3A80:
        ldx  $3a84
        rts
        .res 64, $00                                  ; $3a84

L3AC4:
        txa
        clc
        adc  $032b
        tay
        lda  $032a
        rts

L3ACE:
        jsr  L3AC4
        clc
        adc  #$80
        bcc  L3AD7
        iny

L3AD7:
        rts

cmd_cst:
        jsr  $dd67
        jsr  $e752
        lda  $51
        jsr  L34DF
        tax
        lda  $50
        sta  $032a
        stx  $032b
        jmp  L33F9

cmd_image:
        jsr  $e6f8
        stx  $3b4a
        jsr  $debe
        jsr  $dd67
        jsr  $e752
        sty  $3b4d
        sta  $3b4e
        jsr  $debe
        jsr  $dd67
        jsr  $e752
        sty  $3b50
        lda  #$00
        sta  $26
        sta  $27
        lda  $3b4a
        bit  $c080
        jsr  L349E
        sta  $3b53
        sty  $3b54
        php
        pla
        sta  $3b52
        lda  $3b4d
        ldx  $3b4e
        jsr  L3783
        sta  $ec
        stx  $ed
        lda  $3b50
        sta  $ee
        lda  $3b53
        ldy  $3b54
        jsr  L36CC
        jmp  L3B48

L3B48:
        rts
        .byte $00, $00, $00, $80, $00, $00, $80, $00, $00, $00, $00, $00 ; $3b49

cmd_dpb:
        jsr  $e6f8
        stx  $ec
        jsr  $debe
        jsr  $dd7b
        jsr  $e752
        jsr  L34DF
        bit  $c08b
        bit  $c08b
        ldx  $ec
        jsr  set_sprite_buffer
        rts

cmd_kilp:
        jsr  $e6f8
        bit  $c08b
        bit  $c08b
        jsr  disable_sprite
        rts

cmd_putp:
        jsr  $e6f8
        stx  $3bc9
        jsr  $debe
        jsr  $e6f8
        stx  $3bca
        lda  #$c5
        jsr  $dec0
        jsr  $dd7b
        jsr  $e752
        sty  $3bcb
        sta  $3bcc
        jsr  $debe
        jsr  $dd7b
        jsr  $e752
        sty  $3bcd
        sta  $3bce
        bit  $c08b
        bit  $c08b
        lda  #$c9
        ldy  #$3b
        jsr  place_sprite
        rts

cmd_rmovp:
        jsr  $e6f8
        bit  $c08b
        bit  $c08b
        jsr  remove_sprite
        rts
        .res 6, $00                                   ; $3bc9
raft_command_names:
        .byte "CS", 'T' | $80
        .byte "IMAG", 'E' | $80
        .byte "DP", 'B' | $80
        .byte "KIL", 'P' | $80
        .byte "PUT", 'P' | $80
        .byte "RMOV", 'P' | $80
        .byte 0
raft_command_vectors:
        .word cmd_cst - 1
        .word cmd_image - 1
        .word cmd_dpb - 1
        .word cmd_kilp - 1
        .word cmd_putp - 1
        .word cmd_rmovp - 1

L3BF4:
        rts
