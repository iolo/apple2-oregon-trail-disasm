.macro high_text text
.repeat .strlen(text), I
        .byte .strat(text,I) | $80
.endrepeat
.endmacro

; Resident ampersand library. The dispatcher compares source characters to high-bit terminated names and patches its JSR operand.
.setcpu "6502"
.org $6000


install_commands:
        lda  #$4c
        cmp  $03f5
        sta  $03f5
        bne  L601E
        ldy  $03f6
        lda  $03f7
        cpy  #$2b
        bne  L6018
        cmp  #$60
        beq  L6028

L6018:
        sty  $6078
        sta  $6079

L601E:
        lda  #$2b
        sta  $03f6
        lda  #$60
        sta  $03f7

L6028:
        jmp  install_vectors

dispatch_ampersand:
        cmp  #$af
        bne  L6032
        jmp  L60BE

L6032:
        lda  #$e6
        sta  $9d
        lda  #$8e
        sta  $9e
        ldy  #$00
        sty  $0d
        dey
        sty  $0e
        sty  $0f

L6043:
        inc  $0e
        bne  L6049
        inc  $9e

L6049:
        inc  $0f

L604B:
        ldy  $0f
        lda  ($b8),y
        and  #$7f
        ldy  $0e
        sec
        sbc  ($9d),y
        beq  L6043
        cmp  #$80
        beq  L607A

L605C:
        ldy  $0e
        lda  #$00
        sta  $0f
        inc  $0d

L6064:
        lda  ($9d),y
        iny
        bne  L606B
        inc  $9e

L606B:
        asl  a
        bcc  L6064
        sty  $0e
        lda  ($9d),y
        bne  L604B
        jsr  a:$00b7
        jmp  $dec9

L607A:
        ldy  $0f
        iny
        lda  ($b8),y
        beq  L608B
        bmi  L608B
        cmp  #$3a
        beq  L608B
        cmp  #$2c
        bne  L605C

L608B:
        tya
        clc
        adc  $b8
        sta  $b8
        bcc  L6095
        inc  $b9

L6095:
        lda  $0d
        asl  a
        tay
        lda  command_vectors,y
        clc
        adc  #$01
        sta  $60b8
        lda  command_vectors+1,y
        adc  #$00
        sta  $60b9
        jsr  a:$00b7
        cmp  #$2c
        bne  L60B4
        jsr  a:$00b1

L60B4:
        jsr  a:$00b7
        jsr  $ffff
        bit  $c081
        rts

L60BE:
        lda  $6078
        sta  $03f6
        lda  $6079
        sta  $03f7
        jmp  a:$00b1

cmd_hook:
        lda  #$eb
        sta  $0310
        sta  $030c
        lda  #$6b
        sta  $0311
        sta  $030d
        lda  #$00
        sta  $030e
        sta  $03c0
        sta  $653e
        sta  $030a
        sta  $030b
        ldx  $e6
        cpx  #$40
        beq  L60F8
        ldx  #$20
        stx  $e6

L60F8:
        stx  $68ae
        jsr  L6939
        ldx  #$03

L6100:
        lda  $6111,x
        sta  $36,x
        dex
        bpl  L6100
        jsr  $03ea
        jsr  L6219
        jmp  L622F
        .byte $15, $61, $87, $61                      ; $6111

; COUT hook. A is the character, preserve the caller's X and Y.
display_character:
        pha
        sty  $6120
        stx  $6122
        jsr  interpret_character
        ldy  #$ff
        ldx  #$ff
        pla
        bit  $c081
        rts

interpret_character:
        and  #$7f
        cmp  #$20
        bcc  L6154
        bit  $32
        bmi  L6134
        ora  #$80

L6134:
        ldx  $03c0
        bpl  L6151
        ldy  $030b
        jsr  draw_glyph
        lda  $01
        clc
        adc  $66c2
        adc  $0300
        sta  $0300
        bcc  L6150
        inc  $0301

L6150:
        rts

L6151:
        jmp  L6251

L6154:
        cmp  #$03
        beq  L615D
        pha
        jsr  L6365
        pla

L615D:
        tay
        cpy  #$0e
        bcs  L616A
        lda  $6179,y
        pha
        lda  $616b,y
        pha

L616A:
        rts
        .byte $23, $64, $b1, $c2, $57, $51, $6e, $e1, $e9, $27, $50, $75 ; $616b
        .byte $8f, $ff, $61, $63, $64, $63, $ff       ; $6177
        .byte "hhccddddd"                             ; $617e

read_character:
        sta  ($28),y
        sty  $620e
        stx  $620f
        jsr  L6365

L6192:
        lda  $66c5
        ldy  $030b
        bit  $32
        bmi  L619E
        ora  #$80

L619E:
        jsr  draw_glyph
        ldx  #$00
        ldy  #$80
        jsr  poll_keyboard
        bcs  L61B6
        jsr  L64C6
        ldx  #$00
        ldy  #$40
        jsr  poll_keyboard
        bcc  L6192

L61B6:
        pha
        bit  $c010
        jsr  L64C6
        pla
        cmp  #$ff
        beq  L61C6
        cmp  #$88
        bne  L61EF

L61C6:
        lda  #$88
        ldx  $620f
        dex
        bmi  L61EF
        stx  $620f
        lda  $0200,x
        and  #$7f
        jsr  lookup_glyph
        lda  $66c0
        pha
        lda  $01
        sta  $66c0
        jsr  L63EA
        jsr  L64C6
        pla
        sta  $66c0
        jmp  L6192

L61EF:
        bit  $c081
        ldy  $620e
        ldx  $620f
        rts

; X:Y counts down, $4E/$4F count polls for the Applesoft random seed. Carry reports a key.
poll_keyboard:
        inc  $4e
        bne  L61FF
        inc  $4f

L61FF:
        dex
        bne  test_key_latch
        dey
        beq  L620C

test_key_latch:
        lda  $c000
        bpl  poll_keyboard
        sec
        rts

L620C:
        clc
        rts
        .byte $00, $00                                ; $620e
        bit  $c081
        bit  $c081
        jmp  ($fffc)

L6219:
        ldx  #$01
        lda  $e6
        cmp  #$40
        beq  L6222
        dex

L6222:
        lda  $c057
        lda  $c052
        lda  $c050
        lda  $c054,x
        rts

L622F:
        lda  $030c
        sta  $93
        lda  $030d
        jsr  select_memory_bank
        sta  $94
        ldx  #$04
        ldy  #$07

L6240:
        lda  ($93),y
        sta  $66c0,x
        dey
        dex
        bpl  L6240
        ldy  #$00
        lda  ($93),y
        sta  $66c5
        rts

L6251:
        pha
        and  #$7f
        jsr  lookup_glyph
        ldx  $653c
        bne  L6273
        ldy  $653e
        bne  L6273
        lda  $030a
        and  #$80
        cmp  $653d
        bne  L6273
        lda  $030a
        and  #$7f
        jsr  L652A

L6273:
        pla
        cmp  #$20
        beq  L627C
        cmp  #$a0
        bne  L6288

L627C:
        stx  $653f
        cpx  #$00
        bne  L6288
        ldy  $653d
        bmi  L62BB

L6288:
        sta  $0428,x
        inc  $653c
        clc
        lda  $01
        adc  $66c2
        adc  $653a
        sta  $653a
        bcc  L629F
        inc  $653b

L629F:
        clc
        lda  $0300
        adc  $653a
        tay
        lda  $0301
        adc  $653b
        cmp  $0306
        bne  L62B5
        cpy  $0305

L62B5:
        bcs  L62BC
        cpx  #$4f
        bcs  L62BC

L62BB:
        rts

L62BC:
        lda  $653f
        bne  L62D2
        dec  $653c
        lda  $0428,x
        pha
        jsr  L6365
        jsr  L6500
        pla
        jmp  L6251

L62D2:
        lda  $653c
        pha
        lda  $0300
        sta  $66c6
        lda  $0301
        sta  $66c7
        lda  $653f
        pha
        sta  $653c
        jsr  L6367
        pla
        tax
        sec
        lda  $0300
        sbc  $66c6
        sta  $66c6
        lda  $0301
        sbc  $66c7
        sta  $66c7
        sec
        lda  $653a
        sbc  $66c6
        sta  $653a
        lda  $653b
        sbc  $66c7
        sta  $653b
        jsr  L6500
        txa
        pha
        lda  #$20
        jsr  lookup_glyph
        clc
        lda  $01
        adc  $66c2
        sta  $01
        sec
        lda  $653a
        sbc  $01
        sta  $653a
        bcs  L6334
        dec  $653b

L6334:
        pla
        tax
        inx
        pla
        clc
        sbc  $653c
        sta  $653c
        bne  L6343
        beq  L6352

L6343:
        ldy  #$00

L6345:
        lda  $0428,x
        sta  $0428,y
        inx
        iny
        cpy  $653c
        bne  L6345

L6352:
        lda  #$80
        sta  $653d
        lda  $030a
        bmi  L635D
        rts

L635D:
        and  #$7f
        jsr  L652A
        jmp  L629F

L6365:
        clc
        .byte $24                                     ; $6366

L6367:
        sec
        ror  $63c2
        ldx  $653c
        beq  L63A8
        clc
        lda  $653e
        adc  $0300
        sta  $0300
        bcc  L637F
        inc  $0301

L637F:
        ldx  #$00

L6381:
        lda  $0428,x
        stx  $6390
        tax
        ldy  $030b
        txa
        jsr  draw_glyph
        ldx  #$ff
        clc
        lda  $01
        adc  $66c2
        adc  $0300
        sta  $0300
        bcc  L63A2
        inc  $0301

L63A2:
        inx
        cpx  $653c
        bne  L6381

L63A8:
        lda  #$00
        ldx  $63c2
        bmi  L63BB
        sta  $653a
        sta  $653b
        sta  $653c
        sta  $653d

L63BB:
        sta  $653e
        sta  $653f
        rts
        .byte $00                                     ; $63c2
        lda  $653e
        bne  L63E1
        lda  $653c
        beq  L63E1
        sec
        lda  $0305
        sbc  $653a
        pha
        lda  $0306
        sbc  $653b
        lsr  a
        pla
        ror  a
        jmp  L652A

L63E1:
        rts
        bit  $c081
        lda  #$87
        jmp  $fdf0

L63EA:
        sec
        lda  $0300
        sbc  $66c0
        sta  $0300
        bcs  L63FA
        dec  $0301
        sec

L63FA:
        sbc  $66c2
        sta  $0300
        bcs  L6405
        dec  $0301

L6405:
        lda  $0301
        bpl  L6427
        jsr  L6476
        ldx  $0306
        sec
        lda  $0305
        sbc  $66c0
        bcs  L641B
        dex
        sec

L641B:
        sbc  $66c2
        bcs  L6421
        dex

L6421:
        sta  $0300
        stx  $0301

L6427:
        rts

L6428:
        clc
        lda  $66c0
        adc  $66c2
        adc  $0300
        sta  $0300
        bcc  L643B
        inc  $0301
        clc

L643B:
        ldx  $0301
        adc  $66c0
        bcc  L6444
        inx

L6444:
        cpx  $0306
        bne  L644C
        cmp  $0305

L644C:
        bcc  L6427
        jmp  L6500

L6451:
        clc
        lda  $66c1
        adc  $66c4
        adc  $66c3
        adc  $0302
        bcs  L6470
        sta  $0302
        sec
        adc  $66c1
        bcs  L6470
        cmp  $0308
        bcc  L6475
        beq  L6475

L6470:
        lda  #$00
        sta  $0302

L6475:
        rts

L6476:
        sec
        lda  $0302
        sbc  $66c1
        bcc  L6470
        sbc  $66c3
        bcc  L6470
        sbc  $66c4
        cmp  $0307
        bcc  L6470
        sta  $0302
        rts
        jsr  L6500
        lda  $e6
        cmp  #$40
        beq  L649B
        lda  #$20

L649B:
        sta  $64a5
        ldx  #$1f
        lda  #$00
        tay

L64A3:
        sta  $2000,y
        dey
        bne  L64A3
        inc  $64a5
        dex
        bpl  L64A3
        jmp  L64B8
        jsr  L64B8
        jmp  L686F

L64B8:
        lda  #$00
        sta  $0302

L64BD:
        lda  #$00
        sta  $0300
        sta  $0301
        rts

L64C6:
        lda  $0300
        sta  $93
        clc
        lda  $01
        sbc  #$00
        clc
        adc  $66c2
        adc  $93
        sta  $97
        ldx  $0301
        stx  $94
        bcc  L64E0
        inx

L64E0:
        stx  $98
        clc
        lda  $0302
        adc  $66c4
        sta  $95
        adc  $66c1
        sbc  #$00
        sta  $96
        lda  $030b
        ldx  $32
        bmi  L64FB
        ora  #$03

L64FB:
        sta  $99
        jmp  L76A9

L6500:
        jsr  L64BD
        jmp  L6451

cmd_shigh:
        lda  #$80
        .byte $2c                                     ; $6508

cmd_chigh:
        lda  #$00
        sta  $030b
        rts
        tay
        jsr  L64BD
        tya
        beq  L651C

L6516:
        jsr  L6428
        dey
        bne  L6516

L651C:
        rts
        tay
        lda  #$ff
        sta  $0302

L6523:
        jsr  L6451
        dey
        bpl  L6523
        rts

L652A:
        sta  $653e
        clc
        adc  $653a
        sta  $653a
        bcc  L6539
        inc  $653b

L6539:
        rts
        .res 398, $00                                 ; $653a

L66C8:
        bit  $c081
        jsr  $d683
        lda  #$18
        sta  $50
        lda  #$79
        sta  $51
        jsr  $d941
        tsx
        stx  $f8
        jmp  $d7d8

lookup_glyph:
        tax
        lda  $030c
        sta  $8c
        lda  $030d
        jsr  select_memory_bank
        sta  $8d
        txa
        ldy  #$01
        sec
        sbc  ($8c),y
        dey
        sty  $8b
        sta  $8a
        asl  a
        rol  $8b
        asl  a
        rol  $8b
        adc  $8a
        bcc  L6705
        inc  $8b
        clc

L6705:
        sta  $8a
        lda  $8c
        adc  $8a
        sta  $8a
        lda  $8d
        adc  $8b
        sta  $8b
        ldx  #$00
        ldy  #$08

L6717:
        lda  ($8a),y
        sta  $01,x
        iny
        inx
        cpx  #$05
        bne  L6717
        rts
        clc
        .byte $24                                     ; $6723
        sec
        ror  $03c0
        rts
        ldy  $0300
        lda  $0301
        ldx  $0302
        rts
        sta  $93
        sty  $94
        ldy  #$00
        lda  ($93),y
        asl  a
        tax
        iny
        lda  ($93),y
        sta  $0310,x
        iny
        lda  ($93),y
        sta  $0311,x
        rts
        sta  $030e
        asl  a
        tay
        lda  $0310,y
        sta  $030c
        lda  $0311,y
        sta  $030d
        jmp  L622F
        ldx  #$06
        bpl  L6767
        ldx  #$05
        .byte $2c                                     ; $6764
        ldx  #$07

L6767:
        sta  $6795
        sty  $6796
        txa
        pha
        lda  $030e
        ldx  $6796
        bmi  L6778
        txa

L6778:
        asl  a
        tax
        lda  $0310,x
        sta  $93
        lda  $0311,x
        jsr  select_memory_bank
        sta  $94
        pla
        tay
        lda  $6795
        sta  ($93),y
        jsr  L622F
        bit  $c081
        rts
        .byte $00, $00                                ; $6795
        cmp  #$01
        .byte $24                                     ; $6799
        clc
        bit  $c010
        lda  $030f
        sta  $682f
        ldx  #$02

L67A6:
        lda  $0300,x
        sta  $6830,x
        dex
        bpl  L67A6
        lda  $030a
        sta  $6833
        lda  $e6
        sta  $68ae
        lda  #$00
        sta  $68ad
        sta  $030a
        bcs  L67C7
        jsr  L6939

L67C7:
        lda  $030c
        sta  $93
        lda  $030d
        jsr  select_memory_bank
        sta  $94
        ldy  #$04
        lda  $0308
        sec
        sbc  ($93),y
        sta  $0302
        jsr  L6852
        ldx  #$00

L67E4:
        lda  $6834,x
        beq  L67EF
        jsr  display_character
        inx
        bne  L67E4

L67EF:
        ldx  #$01

wait_for_space:
        lda  $c000
        bpl  wait_for_space
        bit  $c010
        cmp  #$8d
        beq  L6808
        cmp  #$a0
        beq  L6808
        cmp  #$9b
        bne  L67EF
        dex
        beq  wait_for_space

L6808:
        txa
        pha
        jsr  L64BD
        jsr  L6852
        lda  $682f
        jsr  L6939
        ldx  #$02

L6818:
        lda  $6830,x
        sta  $0300,x
        dex
        bpl  L6818
        lda  $6833
        sta  $030a
        pla
        asl  a
        bcc  L682E
        jmp  $0352

L682E:
        rts
        .byte $00, $00, $00, $00, $00                 ; $682f
        high_text "Press SPACE BAR to continue"       ; $6834
        .byte $83, $81, $00                           ; $684f

L6852:
        lda  $0300
        sta  $93
        lda  $0301
        sta  $94
        jsr  L688D
        lda  $0302
        sta  $95
        clc
        adc  $66c1
        sbc  #$00
        sta  $96
        jmp  L76A9

L686F:
        jsr  L6852
        lda  #$00
        sta  $93
        sta  $94
        jsr  L688D
        lda  $0302
        clc
        adc  $66c1
        sta  $95
        ldy  $0308
        dey
        sty  $96
        jmp  L76A9

L688D:
        ldy  $0306
        ldx  $0305
        bne  L6896
        dey

L6896:
        dex
        stx  $97
        sty  $98
        lda  $030b
        bit  $32
        bmi  L68A4
        ora  #$03

L68A4:
        sta  $99
        rts
        .byte $00, $00, $18, $01, $00, $c0, $00, $40, $00, $00, $18, $01 ; $68a7
        .byte $00, $c0, $00, $40, $00, $00, $18, $01, $00, $c0, $00, $40 ; $68b3
        .byte $00, $00, $18, $01, $00, $c0, $00, $40, $00, $00, $18, $01 ; $68bf
        .byte $00, $c0, $00, $40, $00, $00, $18, $01, $00, $c0, $00, $40 ; $68cb
        .byte $00, $00, $18, $01, $00, $c0, $00, $40, $00, $00, $18, $01 ; $68d7
        .byte $00, $c0, $00, $40                      ; $68e3
        sta  $93
        sty  $94
        ldy  #$00
        lda  ($93),y
        asl  a
        asl  a
        asl  a
        adc  #$05
        tax
        lda  #$00
        sta  $68a8,x
        lda  $e6
        sta  $68a9,x
        ldy  #$06

L6901:
        lda  ($93),y
        sta  $68a7,x
        dex
        dey
        bne  L6901
        rts
        sta  $3c
        sty  $3d
        ldy  #$00
        lda  ($3c),y
        asl  a
        asl  a
        asl  a
        tax
        tya
        sta  $68a7,x
        sta  $68a8,x
        sta  $68ab,x
        iny
        lda  ($3c),y
        sta  $68a9,x
        iny
        lda  ($3c),y
        sta  $68aa,x

L692D:
        iny
        lda  ($3c),y
        sta  $68ac,x
        inx
        cpy  #$05
        bne  L692D
        rts

L6939:
        sta  $030f
        asl  a
        asl  a
        asl  a
        adc  #$05
        tax
        lda  $68a8,x
        pha
        lda  $68a9,x
        pha
        ldy  #$05

L694C:
        lda  $68a7,x
        sta  $0303,y
        dex
        dey
        bpl  L694C
        pla
        tay
        pla
        jsr  L7024
        lda  $0303
        ldx  $0304
        jsr  L709C
        stx  $0309
        jmp  L64B8
        sta  $93
        sty  $94
        ldy  #$02

L6971:
        lda  ($93),y
        sta  $0300,y
        dey
        bpl  L6971
        rts

cmd_box:
        bne  L6981
        lda  #$82
        jmp  $fded

L6981:
        jsr  L688D
        stx  $6be3
        sty  $6be4
        sta  $6be5
        ldx  $0308
        dex
        stx  $6be2
        jsr  $f6b9
        stx  $6bdf
        sty  $6be0
        sta  $6be1
        jsr  a:$00b7
        beq  L69C8
        jsr  $debe
        jsr  $f6b9
        stx  $6be3
        sty  $6be4
        sta  $6be2
        jsr  a:$00b7
        beq  L69C8
        jsr  $e74c
        txa
        and  #$03
        cpx  #$04
        bcc  L69C5
        ora  #$80

L69C5:
        sta  $6be5

L69C8:
        ldx  #$0c
        jmp  L6BCC

cmd_dft:
        jsr  $e6f8
        stx  $6bdf
        jsr  a:$00b1
        jsr  $dd7b
        jsr  $e752
        sty  $6be0
        sta  $6be1
        ldx  #$0a
        jmp  L6BCC

cmd_dfw:
        jsr  $e6f8
        txa
        beq  L6A1F
        cpx  #$08
        bcs  L6A1F
        stx  $6bdf
        lda  #$c5
        jsr  $dec0
        jsr  $f6b9
        stx  $6be0
        sty  $6be1
        sta  $6be4
        jsr  $debe
        jsr  $dd7b
        jsr  $e752
        sty  $6be2
        sta  $6be3
        jsr  $e74c
        stx  $6be5
        ldx  #$11
        jmp  L6BCC

L6A1F:
        jmp  $e199

cmd_aft:
        jsr  L6BD3
        cmp  #$07
        bcs  L6A1F
        ldx  #$0b
        jmp  dispatch_graphics_service

cmd_parse:
        ldx  #$00
        jmp  dispatch_graphics_service

cmd_noparse:
        ldx  #$01
        jmp  dispatch_graphics_service

cmd_gcp:
        ldx  #$02
        jsr  dispatch_graphics_service
        sty  $6bdf
        sta  $6be0
        stx  $6be1
        bit  $c081
        jsr  a:$00b7
        cmp  #$2c
        beq  L6A61
        ldy  $6bdf
        lda  $6be0
        jsr  L84A1
        jsr  a:$00b7
        beq  L6A6A
        bit  $c081

L6A61:
        jsr  $debe
        lda  $6be1
        jsr  L849E

L6A6A:
        rts

cmd_vsp:
        lda  #$03
        ldx  #$01
        bpl  L6A7B

cmd_hsp:
        lda  #$04
        ldx  #$02
        bpl  L6A7B

cmd_tsp:
        lda  #$05
        ldx  #$00

L6A7B:
        sta  $6bdf
        jsr  a:$00b7
        beq  L6A95
        jsr  $e6f8
        jsr  a:$00b7
        beq  L6A95
        txa
        pha
        jsr  $e74c
        txa
        tay
        pla
        tax
        .byte $2c                                     ; $6a94

L6A95:
        ldy  #$ff
        txa
        ldx  $6bdf
        jmp  dispatch_graphics_service

cmd_space:
        ldx  #$06
        jsr  a:$00b7
        beq  L6AAB
        jsr  $e6f8
        txa
        ldx  #$14

L6AAB:
        jsr  dispatch_graphics_service
        bcs  L6AB1
        rts

L6AB1:
        jmp  L66C8

cmd_cel:
        ldx  #$07
        jmp  dispatch_graphics_service

cmd_cew:
        ldx  #$08
        jmp  dispatch_graphics_service

cmd_co:
        bne  L6AC8
        lda  #$81
        jsr  $fded
        jmp  L64B8

L6AC8:
        ldx  #$02
        jsr  dispatch_graphics_service
        sty  $6bdf
        sta  $6be0
        stx  $6be1
        jsr  a:$00b7
        cmp  #$2c
        beq  L6AEE
        jsr  $dd7b
        jsr  $e752
        sty  $6bdf
        sta  $6be0
        jsr  a:$00b7
        beq  L6AF4

L6AEE:
        jsr  $e74c
        stx  $6be1

L6AF4:
        ldx  #$0f
        jmp  L6BCC

cmd_ht:
        clc
        .byte $24                                     ; $6afa

cmd_vt:
        sec
        php
        jsr  $e6f8
        txa
        ldx  #$0d
        plp
        bcs  L6B07
        inx

L6B07:
        jmp  dispatch_graphics_service

cmd_in:
        lda  #$81
        jsr  $fded
        jsr  a:$00b7
        bne  L6B18
        ldy  #$00
        beq  L6B27

L6B18:
        jsr  $dd7b
        jsr  $e752
        tax
        beq  L6B27
        inx
        beq  L6B27
        jmp  $e199

L6B27:
        tya
        bpl  L6B2F
        eor  #$7f
        clc
        adc  #$01

L6B2F:
        sta  $030a
        rts

cmd_wind:
        jsr  L6BD3
        cmp  #$08
        bcs  L6B3F
        ldx  #$10
        jmp  dispatch_graphics_service

L6B3F:
        jmp  $e199

cmd_inp:
        jsr  $e306
        lda  #$10
        sta  $6be0
        ldx  #$01
        stx  $6bdf
        lda  #$03
        sta  $6be1
        lda  #$bd
        sta  $6be2
        lda  #$6b
        sta  $6be3
        jsr  a:$00b7
        cmp  #$2c
        beq  L6B6B
        jsr  $e6f8
        stx  $6be0

L6B6B:
        jsr  $debe
        jsr  a:$00b7
        cmp  #$2c
        beq  L6B84
        jsr  $dd7b
        jsr  $e5fd
        sta  $6be1
        stx  $6be2
        sty  $6be3

L6B84:
        jsr  $debe
        jsr  a:$00b7
        cmp  #$2c
        beq  L6B94
        jsr  $e6f8
        stx  $6bdf

L6B94:
        jsr  $debe
        ldx  #$12
        lda  #$df
        ldy  #$6b
        jsr  dispatch_graphics_service
        jsr  $dfe3
        sta  $85
        sty  $86
        jsr  $dd6c
        lda  #$00
        ldy  #$02
        ldx  #$00
        stx  $0e
        stx  $0d
        jsr  $e3ed
        jsr  $e604
        jmp  $da7b
        .byte $2d, $20, $7e                           ; $6bbd

cmd_unhook:
        jsr  $fd8e
        jsr  $fe93
        jsr  $fe89
        jmp  $03ea

L6BCC:
        lda  #$df
        ldy  #$6b
        jmp  dispatch_graphics_service

L6BD3:
        ldx  #$00
        jsr  a:$00b7
        beq  L6BDD
        jsr  $e6f8

L6BDD:
        txa
        rts
        .res 12, $00                                  ; $6bdf
        .include "../assets/trail-font.inc"

L7024:
        sta  $95
        sty  $96
        cpy  #$40
        beq  L7030
        cpy  #$20
        bne  L7072

L7030:
        lda  $0303
        ldx  $0304
        jsr  L709C
        sta  $95
        ldy  #$00
        ldx  $0307

L7040:
        txa
        and  #$c0
        sta  $93
        lsr  a
        lsr  a
        ora  $93
        sta  $93
        txa
        sta  $94
        asl  a
        asl  a
        asl  a
        rol  $94
        asl  a
        rol  $94
        asl  a
        ror  $93
        lda  $94
        and  #$1f
        ora  $96
        sta  $6600,y
        lda  $93
        clc
        adc  $95
        sta  $6540,y
        iny
        inx
        cpy  $0308
        bne  L7040
        rts

L7072:
        lda  $0305
        ldx  $0306
        jsr  L709C
        tax
        ldy  #$00
        beq  L708A

L7080:
        txa
        clc
        adc  $95
        sta  $95
        bcc  L708A
        inc  $96

L708A:
        lda  $95
        sta  $6540,y
        lda  $96
        sta  $6600,y
        iny
        cpy  $0308
        bne  L7080
        rts
        .byte $00                                     ; $709b

L709C:
        cpx  #$00
        beq  L70A5
        sec
        sbc  #$e0
        ldx  #$20

L70A5:
        stx  $70c6
        ldx  #$00
        stx  $70c7
        ldx  #$05

L70AF:
        cmp  $70c8,x
        bcc  L70B7
        sbc  $70c8,x

L70B7:
        rol  $70c7
        dex
        bpl  L70AF
        tax
        clc
        lda  $70c6
        adc  $70c7
        rts
        .byte $00, $00, $07, $0e, $1c, $38, $70, $e0  ; $70c6

L70CE:
        ldy  #$00
        ldx  #$07
        stx  $86
        sec
        lda  $30
        sbc  #$08
        sta  $7109

L70DC:
        ldx  $9b
        stx  $88
        ldx  $30

L70E2:
        ror  $88
        ror  a
        dec  $86
        bne  L70F7
        lsr  a
        ora  $d0
        sta  ($d2),y
        lda  #$07
        sta  $86
        iny
        cpy  #$28
        beq  L7108

L70F7:
        dex
        beq  L70DC
        cpx  $7109
        bne  L70E2
        pha
        lda  $9c
        sta  $88
        pla
        jmp  L70E2

L7108:
        rts
        .byte $00                                     ; $7109

dispatch_graphics_service:
        sta  $7129
        sty  $712b
        txa
        bpl  L7116
        jmp  cmd_hook

L7116:
        pha
        jsr  L6365
        pla
        tax
        cpx  #$15
        bcs  L712C
        lda  $7142,x
        pha
        lda  $712d,x
        pha
        lda  #$ff
        ldy  #$ff

L712C:
        rts
        .byte "!#(]ad"                                ; $712d
        .byte $99, $51, $6e, $8f, $32, $49, $49, $1c, $0e, $6a, $38, $e6 ; $7133
        .byte $56, $0a, $96                           ; $713f
        .res 7, $67                                   ; $7142
        .byte "hhdggweeiihqig"                        ; $7149
        sta  $3c
        sty  $3d
        ldy  #$00
        sty  $72c0
        sty  $72c1
        sty  $72c2
        lda  ($3c),y
        sta  $72be
        iny
        lda  ($3c),y
        sta  $72bf
        iny
        lda  ($3c),y
        sta  $72c3
        iny
        lda  ($3c),y
        tax
        iny
        lda  ($3c),y
        sta  $3d
        stx  $3c
        ldy  #$00

L7184:
        lda  ($3c),y
        cmp  #$2d
        bne  L718E
        iny
        iny
        bne  L71A3

L718E:
        cmp  #$01
        bne  L7195
        ror  $72c2

L7195:
        cmp  #$1b
        bne  L719C
        ror  $72c1

L719C:
        cmp  #$3f
        bne  L71A3
        ror  $72c0

L71A3:
        iny
        cpy  $72c3
        bcc  L7184
        lda  $c010
        lsr  $725e
        ldx  $72bf
        beq  L71DC
        jsr  L6365
        ldy  $72bf

L71BA:
        jsr  L6428
        dey
        bne  L71BA
        ldx  $66c0
        stx  a:$0001
        lda  $72bf
        sta  $725f

L71CC:
        jsr  L64C6
        jsr  L63EA
        dec  $725f
        bne  L71CC
        jsr  L64C6
        ldx  #$00

L71DC:
        jsr  L72B9
        and  #$7f
        cmp  #$1b
        bne  L71FC
        bit  $72c1
        bmi  L71F5
        ror  $725e
        bit  $725e
        bvc  L71DC
        jmp  $0352

L71F5:
        sta  $0200
        ldx  #$01
        bne  L7257

L71FC:
        sta  $725e
        sta  $0200,x
        ldy  $72bf
        bne  L720F
        jsr  L7260
        bcs  L71DC
        inx
        bne  L7257

L720F:
        cpx  #$00
        bne  L7233
        bit  $72c0
        bpl  L722A
        cmp  #$3f
        beq  L7225
        cmp  #$2f
        bne  L722A
        lda  #$3f
        sta  $0200,x

L7225:
        inx
        lda  #$0d
        bne  L7254

L722A:
        bit  $72c2
        bpl  L7233
        cmp  #$01
        beq  L7225

L7233:
        cmp  #$0d
        bne  L723E
        cpx  $72be
        bcs  L7254
        bcc  L71DC

L723E:
        cpx  $72bf
        bcs  L71DC
        jsr  L7260
        bcs  L71DC
        lda  $0200,x
        ora  #$80
        jsr  $fded
        inx
        jmp  L71DC

L7254:
        jsr  $fded

L7257:
        lda  #$00
        sta  $0200,x
        clc
        rts
        .byte $00, $00                                ; $725e

L7260:
        jsr  L727B
        bcc  L727A
        lda  $0200,x
        cmp  #$7b
        bcs  L727A
        cmp  #$61
        bcc  L7279
        sbc  #$20
        sta  $0200,x
        jsr  L727B
        .byte $24                                     ; $7278

L7279:
        sec

L727A:
        rts

L727B:
        ldy  #$00

L727D:
        jsr  L72B0
        bcs  L72AF
        cmp  #$2d
        bne  L72A9
        jsr  L72B0
        bcc  L728F
        lda  #$2d
        bne  L72A9

L728F:
        cmp  $0200,x
        beq  L729D
        bcc  L729D
        jsr  L72B0
        bcc  L727D
        bcs  L72AF

L729D:
        jsr  L72B0
        bcs  L72AE
        cmp  $0200,x
        bcs  L72AE
        bcc  L727D

L72A9:
        cmp  $0200,x
        bne  L727D

L72AE:
        clc

L72AF:
        rts

L72B0:
        cpy  $72c3
        bcs  L72B8
        lda  ($3c),y
        iny

L72B8:
        rts

L72B9:
        lda  ($28),y
        jmp  ($0038)
        .res 6, $00                                   ; $72be

L72C4:
        ldx  $89
        lda  $761c,x
        sta  $72f0
        sta  $8a
        lda  $7623,x
        sta  $72f1
        sta  $8b
        lda  $7602,x
        ldx  $98
        and  $7607,x
        sta  $00
        ldy  #$0d
        lda  $95
        sta  ($8a),y
        iny
        lda  $96
        sta  ($8a),y
        ldx  #$00
        ldy  $87
        jmp  $ffff

L72F2:
        ldx  $98
        lda  $7607,x
        ldx  $89
        beq  L734E
        sta  $73bc
        lda  $7608,x
        sta  $73af
        lda  $760f,x
        sta  $73b5
        sta  $8a
        lda  $7615,x
        sta  $73b6
        sta  $8b
        ldx  $99
        lda  $7608,x
        sta  $73cb
        ldy  $8a
        iny
        sty  $73d5
        sty  $73d8
        sty  $73dd
        php
        ldy  $8b
        plp
        bne  L732F
        iny

L732F:
        sty  $73d6
        sty  $73d9
        sty  $73de
        inc  $73dd
        bne  L7340
        inc  $73de

L7340:
        ldy  #$01
        lda  $95
        sta  ($8a),y
        iny
        lda  $96
        sta  ($8a),y
        jmp  L739C

L734E:
        sta  $737f
        ldx  $95
        ldy  $96
        stx  $736c
        sty  $736d
        ldx  $94
        ldy  $87

L735F:
        lda  $6540,y
        sta  $8a
        lda  $6600,y
        sta  $8b
        ldy  $88

L736B:
        lda  $ffff,x
        eor  $93
        ora  $97
        cpx  #$00
        beq  L737C
        sta  ($8a),y
        iny
        dex
        bpl  L736B

L737C:
        eor  ($8a),y
        and  #$ff
        eor  ($8a),y
        sta  ($8a),y
        lda  $94
        tax
        sec
        adc  $736c
        sta  $736c
        bcc  L7393
        inc  $736d

L7393:
        inc  $87
        ldy  $87
        cpy  $86
        bcc  L735F
        rts

L739C:
        ldx  $94
        ldy  $87

L73A0:
        lda  $6540,y
        sta  $8a
        lda  $6600,y
        sta  $8b
        ldy  $88
        lda  ($8a),y
        and  #$ff
        ora  $97
        sta  $9a
        jmp  $ffff

L73B7:
        lda  $00
        eor  ($8a),y
        and  #$ff
        eor  ($8a),y
        sta  ($8a),y
        lda  $99
        beq  L73D0
        iny
        lda  $9a
        eor  ($8a),y
        and  #$ff
        eor  ($8a),y
        sta  ($8a),y

L73D0:
        sec
        lda  $94
        tax
        adc  $ffff
        sta  $ffff
        bcc  L73DF
        inc  $ffff

L73DF:
        inc  $87
        ldy  $87
        cpy  $86
        bcc  L73A0
        rts

L73E8:
        lda  $ffff,x
        eor  $93
        sta  $73f8
        asl  a
        and  #$7f
        ora  $9a
        sta  $00
        lda  #$ff
        lsr  a
        lsr  a
        lsr  a
        lsr  a
        lsr  a
        lsr  a
        ora  $97
        sta  $9a
        txa
        beq  L740E
        lda  $00
        sta  ($8a),y
        iny
        dex
        bpl  L73E8

L740E:
        jmp  L73B7

L7411:
        lda  $ffff,x
        eor  $93
        sta  $7422
        asl  a
        asl  a
        and  #$7f
        ora  $9a
        sta  $00
        lda  #$ff
        lsr  a
        lsr  a
        lsr  a
        lsr  a
        lsr  a
        ora  $97
        sta  $9a
        txa
        beq  L7437
        lda  $00
        sta  ($8a),y
        iny
        dex
        bpl  L7411

L7437:
        jmp  L73B7

L743A:
        lda  $ffff,x
        eor  $93
        sta  $744c
        asl  a
        asl  a
        asl  a
        and  #$7f
        ora  $9a
        sta  $00
        lda  #$ff
        lsr  a
        lsr  a
        lsr  a
        lsr  a
        ora  $97
        sta  $9a
        txa
        beq  L7460
        lda  $00
        sta  ($8a),y
        iny
        dex
        bpl  L743A

L7460:
        jmp  L73B7

L7463:
        lda  $ffff,x
        eor  $93
        sta  $7476
        asl  a
        asl  a
        asl  a
        asl  a
        and  #$7f
        ora  $9a
        sta  $00
        lda  #$ff
        lsr  a
        lsr  a
        lsr  a
        ora  $97
        sta  $9a
        txa
        beq  L7489
        lda  $00
        sta  ($8a),y
        iny
        dex
        bpl  L7463

L7489:
        jmp  L73B7

L748C:
        lda  $ffff,x
        eor  $93
        sta  $74a0
        asl  a
        asl  a
        asl  a
        asl  a
        asl  a
        and  #$7f
        ora  $9a
        sta  $00
        lda  #$ff
        lsr  a
        lsr  a
        ora  $97
        sta  $9a
        txa
        beq  L74B2
        lda  $00
        sta  ($8a),y
        iny
        dex
        bpl  L748C

L74B2:
        jmp  L73B7

L74B5:
        lda  $ffff,x
        eor  $93
        sta  $74ca
        asl  a
        asl  a
        asl  a
        asl  a
        asl  a
        asl  a
        and  #$7f
        ora  $9a
        sta  $00
        lda  #$ff
        lsr  a
        ora  $97
        sta  $9a
        txa
        beq  L74DB
        lda  $00
        sta  ($8a),y
        iny
        dex
        bpl  L74B5

L74DB:
        jmp  L73B7

draw_glyph_shift_0:
        lda  $6540,y
        sta  $8a
        lda  $6600,y
        sta  $8b
        ldy  $88
        lda  $ffff,x
        eor  $93
        ora  $97
        eor  ($8a),y
        and  $00
        eor  ($8a),y
        sta  ($8a),y
        inx
        inc  $87
        ldy  $87
        cpy  $86
        bne  draw_glyph_shift_0
        rts

draw_glyph_shift_1:
        lda  $6540,y
        sta  $8a
        lda  $6600,y
        sta  $8b
        ldy  $88
        lda  $ffff,x
        eor  $93
        asl  a
        and  #$7f
        ora  $97
        eor  ($8a),y
        and  $00
        eor  ($8a),y
        sta  ($8a),y
        inx
        inc  $87
        ldy  $87
        cpy  $86
        bne  draw_glyph_shift_1
        rts

draw_glyph_shift_2:
        lda  $6540,y
        sta  $8a
        lda  $6600,y
        sta  $8b
        ldy  $88
        lda  $ffff,x
        eor  $93
        asl  a
        asl  a
        and  #$7f
        ora  $97
        eor  ($8a),y
        and  $00
        eor  ($8a),y
        sta  ($8a),y
        inx
        inc  $87
        ldy  $87
        cpy  $86
        bne  draw_glyph_shift_2
        rts

draw_glyph_shift_3:
        lda  $6540,y
        sta  $8a
        lda  $6600,y
        sta  $8b
        ldy  $88
        lda  $ffff,x
        eor  $93
        asl  a
        asl  a
        asl  a
        and  #$7f
        ora  $97
        eor  ($8a),y
        and  $00
        eor  ($8a),y
        sta  ($8a),y
        inx
        inc  $87
        ldy  $87
        cpy  $86
        bne  draw_glyph_shift_3
        rts

draw_glyph_shift_4:
        lda  $6540,y
        sta  $8a
        lda  $6600,y
        sta  $8b
        ldy  $88
        lda  $ffff,x
        eor  $93
        asl  a
        asl  a
        asl  a
        asl  a
        and  #$7f
        ora  $97
        eor  ($8a),y
        and  $00
        eor  ($8a),y
        sta  ($8a),y
        inx
        inc  $87
        ldy  $87
        cpy  $86
        bne  draw_glyph_shift_4
        rts

draw_glyph_shift_5:
        lda  $6540,y
        sta  $8a
        lda  $6600,y
        sta  $8b
        ldy  $88
        lda  $ffff,x
        eor  $93
        asl  a
        asl  a
        asl  a
        asl  a
        asl  a
        and  #$7f
        ora  $97
        eor  ($8a),y
        and  $00
        eor  ($8a),y
        sta  ($8a),y
        inx
        inc  $87
        ldy  $87
        cpy  $86
        bne  draw_glyph_shift_5
        rts

draw_glyph_shift_6:
        lda  $6540,y
        sta  $8a
        lda  $6600,y
        sta  $8b
        ldy  $88
        lda  $ffff,x
        eor  $93
        asl  a
        asl  a
        asl  a
        asl  a
        asl  a
        asl  a
        and  #$7f
        ora  $97
        eor  ($8a),y
        and  $00
        eor  ($8a),y
        sta  ($8a),y
        inx
        inc  $87
        ldy  $87
        cpy  $86
        bne  draw_glyph_shift_6
        rts
        .byte $ff                                     ; $7602
        high_text "~|xp`@"                            ; $7603
        .byte $81, $83, $87, $8f, $9f, $bf, $ff, $e8, $11, $3a, $63, $8c ; $7609
        .byte $b5                                     ; $7615
        .byte "sttttt"                                ; $7616
        .byte $de, $03, $2b, $54, $7e, $a9, $d5       ; $761c
        .byte "tuuuuuu"                               ; $7623

draw_glyph:
        sty  $97
        tax
        and  #$80
        bne  L7634
        ldy  #$00
        .byte $2c                                     ; $7633

L7634:
        ldy  #$7f
        sty  $93
        txa
        and  #$7f
        jsr  lookup_glyph
        lda  $03
        bne  L7643
        rts

L7643:
        lda  $0300
        ldx  $0301
        clc
        adc  $0309
        bcc  L7650
        inx

L7650:
        jsr  L709C
        sta  $88
        stx  $89
        clc
        lda  $02
        and  #$e0
        rol  a
        rol  a
        rol  a
        rol  a
        sta  $94
        tax
        lda  $02
        and  #$1f
        adc  $66c4
        adc  $0302
        sta  $87
        adc  $03
        sta  $86
        clc
        lda  $04
        adc  $8c
        sta  $95
        lda  $05
        adc  $8d
        sta  $96
        lda  $89
        adc  $01
        sbc  $76a1,x
        bcc  L7692
        sta  $99
        ldx  #$08
        stx  $98

L768F:
        jmp  L72F2

L7692:
        ldx  #$00
        stx  $99
        and  #$07
        sta  $98
        lda  $94
        bne  L768F
        jmp  L72C4
        .byte $06, $0d, $14, $1b, $22, $29, $30, $37  ; $76a1

L76A9:
        lda  $99
        tax
        and  #$03
        sta  $9b
        txa
        and  #$80
        sta  $d0
        lda  $0303
        ldx  $0304
        jsr  L709C
        lsr  a
        bcs  L76C8
        ldx  $9b
        lda  $776b,x
        sta  $9b

L76C8:
        lda  #$02
        sta  $30
        lda  #$00
        sta  $d2
        lda  #$04
        sta  $d3
        jsr  L70CE
        lda  $93
        ldx  $94
        clc
        adc  $0309
        bcc  L76E2
        inx

L76E2:
        jsr  L709C
        sta  $7718
        lda  $775b,x
        sta  $771f
        lda  $97
        ldx  $98
        clc
        adc  $0309
        bcc  L76F9
        inx

L76F9:
        jsr  L709C
        sta  $7721
        sta  $772a
        sta  $7734
        lda  $7763,x
        sta  $773d
        ldx  $95

L770D:
        lda  $6540,x
        sta  $26
        lda  $6600,x
        sta  $27
        ldy  #$ff
        lda  ($26),y
        eor  $0400,y
        and  #$ff
        cpy  #$ff
        bcs  L773C
        eor  ($26),y
        sta  ($26),y
        iny
        cpy  #$ff
        beq  L7737

L772D:
        lda  $0400,y
        sta  ($26),y
        iny
        cpy  #$ff
        bne  L772D

L7737:
        lda  $0400,y
        eor  ($26),y

L773C:
        and  #$ff
        eor  ($26),y
        sta  ($26),y
        inx
        cpx  $96
        bcc  L770D
        beq  L770D
        rts
        sta  $30
        sty  $31
        ldy  #$06

L7750:
        lda  ($30),y
        sta  a:$0093,y
        dey
        bpl  L7750
        jmp  L76A9
        .byte $ff                                     ; $775b
        high_text "~|xp`@"                            ; $775c
        .byte $80, $81, $83, $87, $8f, $9f, $bf, $ff, $00, $00, $02, $01 ; $7762
        .byte $03                                     ; $776e

L776F:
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

L7784:
        ldy  #$00
        lda  ($44),y
        beq  L779D
        ldy  #$25
        lda  ($44),y
        pha
        dey
        lda  ($44),y
        sta  $44
        pla
        sta  $45
        bne  L7784
        sec
        ldx  #$0c
        rts

L779D:
        ldy  #$1f
        ldx  #$05

L77A1:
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
        bpl  L77A1
        rts

L77B2:
        clc
        bit  $38
        php
        sty  $7850
        sta  $7851
        stx  $7852
        ldx  #$02
        plp
        bcc  L77C6
        ldx  #$00

L77C6:
        stx  $7853
        jsr  L776F
        bcc  L77D2
        txa
        jmp  L784F

L77D2:
        lda  $3e
        sta  $7906
        lda  $3f
        sta  $7907
        lda  $40
        sta  $7904
        lda  $41
        sta  $7905
        lda  $42
        sta  $7902
        lda  $43
        sta  $7903
        lda  $44
        sta  $78fe
        sta  $7908
        lda  $45
        sta  $78ff
        sta  $7909
        lda  $7850
        sta  $97
        lda  $7851
        sta  $98
        ldy  #$00

L780C:
        lda  ($97),y
        cpy  $7852
        bcc  L7815
        lda  #$20

L7815:
        ora  #$80
        sta  ($44),y
        iny
        cpy  #$1e
        bcc  L780C
        lda  $03b2
        sta  $78fa
        lda  $03b1
        sta  $78fb
        lda  $03b0
        sta  $78fc
        lda  #$01
        sta  $78f6
        lda  #$00
        sta  $78f7
        ldx  $7853
        jsr  L78BA
        bcs  L784F
        ldy  #$1d
        lda  ($42),y
        tax
        ldy  #$07
        lda  ($97),y
        tay
        lda  $7900

L784F:
        rts
        .byte $00, $00, $00, $00                      ; $7850

L7854:
        ldx  #$04
        dey
        cpy  #$ff
        bcc  L7865
        sbc  #$01
        bcs  L7865
        lda  #$03
        sec
        rts

L7863:
        ldx  #$03

L7865:
        sty  $78fc
        sta  $78fd
        stx  $78f6
        ldx  #$04
        stx  $78f7
        lda  $93
        sta  $78fa
        lda  $94
        sta  $78fb
        lda  $95
        sta  $78fe
        lda  $96
        sta  $78ff
        ldx  $7853
        jsr  L78BA
        rts

L788E:
        lda  #$02
        sta  $78f6
        lda  #$00
        sta  $78f7
        ldx  #$02
        jsr  L78BA
        rts

L789E:
        jsr  L788E
        lda  $7908
        sta  $97
        lda  $7909
        sta  $98
        lda  #$00
        tay
        sta  ($97),y
        sta  $7908
        sta  $7909
        lda  $7900
        rts

L78BA:
        stx  $78f5
        lda  $7908
        sta  $97
        lda  $7909
        sta  $98
        ora  $97
        bne  L78D0

L78CB:
        lda  #$02
        jmp  L78F1

L78D0:
        ldy  #$00
        lda  ($97),y
        beq  L78CB
        jsr  $03dc
        sty  $97
        sta  $98
        ldy  #$11

L78DF:
        lda  $78f6,y
        sta  ($97),y
        dey
        bpl  L78DF
        ldx  $78f5
        jsr  $03d6
        ldy  #$0a
        lda  ($97),y

L78F1:
        sta  $7900
        rts
        .res 21, $00                                  ; $78f5
        ldy  #$00

L790C:
        sta  $793f
        stx  $7940
        lda  #$00
        sta  $7942
        ldx  #$08

L7919:
        asl  a
        rol  $7942
        asl  $7940
        bcc  L792B
        clc
        adc  $793f
        bcc  L792B
        inc  $7942

L792B:
        dex
        bne  L7919
        sta  $7941
        tya
        clc
        adc  $7941
        bcc  L793B
        inc  $7942

L793B:
        ldy  $7942
        rts
        .res 11, $00                                  ; $793f
        jsr  L7979
        ldy  $7947
        lda  $7946
        rts

L7954:
        stx  $7945
        lda  #$00
        sta  $7947
        jsr  L79B5
        lda  $7948
        ldy  $7949
        rts
        stx  $7945
        jsr  L7979
        jsr  L79B5
        lda  $7948
        ldy  $7949
        ldx  $7946
        rts

L7979:
        ldx  #$00
        stx  $79b3
        stx  $79b4
        cpy  #$00
        beq  L798D
        ldx  #$10
        stx  $79b4
        sec
        sbc  #$70

L798D:
        ldx  #$05

L798F:
        cmp  $79ad,x
        php
        rol  $79b3
        plp
        bcc  L799C
        sbc  $79ad,x

L799C:
        dex
        bpl  L798F
        sta  $7946
        lda  $79b4
        clc
        adc  $79b3
        sta  $7947
        rts
        .byte $07, $0e, $1c, $38, $70, $e0, $00, $00  ; $79ad

L79B5:
        ldx  $7945
        lda  hgr_row_hi,x
        ora  $e6
        sta  $7949
        clc
        lda  hgr_row_lo,x
        adc  $7947
        sta  $7948
        rts

L79CB:
        sta  $ec
        sty  $ed
        ldy  #$00
        lda  ($ec),y
        sta  $50
        iny
        lda  ($ec),y
        sta  $51
        jsr  $d61a
        lda  $9b
        sta  $3e
        lda  $9c
        sta  $3f
        ldy  #$02
        lda  ($ec),y
        sta  $50
        iny
        ora  ($ec),y
        bne  L79FE
        ldy  #$00
        lda  ($ec),y
        sta  $50
        iny
        lda  ($ec),y
        sta  $51
        jmp  L7A02

L79FE:
        lda  ($ec),y
        sta  $51

L7A02:
        inc  $50
        bne  L7A08
        inc  $51

L7A08:
        jsr  $d61a
        jsr  find_basic_end
        clc
        adc  #$03
        bcc  L7A14
        iny

L7A14:
        sec
        sbc  $9b
        sta  $40
        tya
        sbc  $9c
        sta  $41
        lda  $9b
        sta  $3c
        lda  $9c
        sta  $3d
        jsr  L802E
        jsr  relink_basic_lines
        jsr  find_basic_end
        sta  $af
        sty  $b0
        clc
        lda  #$03
        adc  $af
        sta  $af
        bcc  L7A3E
        inc  $b0

L7A3E:
        rts
        jsr  $03e3
        sty  $3c
        sta  $3d
        ldy  #$01
        lda  ($3c),y
        lsr  a
        lsr  a
        lsr  a
        lsr  a
        sta  $03b0
        iny
        lda  ($3c),y
        sta  $03b1
        lda  #$00
        sta  $03b2
        rts

find_basic_end:
        lda  $67
        sta  $3c
        lda  $68
        sta  $3d

L7A65:
        ldy  #$00
        lda  ($3c),y
        tax
        iny
        lda  ($3c),y
        beq  L7A75
        sta  $3d
        stx  $3c
        bne  L7A65

L7A75:
        lda  $3c
        ldy  $3d
        rts
        lda  #$40
        sta  $14
        jsr  $dfe3
        lda  #$00
        sta  $14
        ldy  #$04
        lda  ($9b),y
        asl  a
        clc
        adc  #$05
        clc
        adc  $9b
        ldy  $9c
        bcc  L7A95
        iny

L7A95:
        rts

L7A96:
        sta  $7b16
        stx  $7b17
        ldx  #$1f

L7A9E:
        lda  $50,x
        sta  $7b18,x
        dex
        bpl  L7A9E
        ldx  #$00

L7AA8:
        lda  $7b16
        sta  $50,x
        lda  $7b17
        sta  $51,x
        clc
        lda  $7b16
        adc  #$80
        sta  $60,x
        lda  $7b17
        adc  #$00
        sta  $61,x
        inc  $7b17
        inx
        inx
        cpx  #$0c
        bcc  L7AA8
        lda  #$00
        sta  $7b15

L7ACF:
        lda  $7b15
        sta  $7b16
        lda  #$00
        sta  $7b17
        ldx  #$00
        ldy  #$05

L7ADE:
        asl  $7b16
        asl  $7b16
        rol  $7b17
        lsr  $7b16
        lda  $7b16
        sta  ($50,x)
        lda  $7b17
        sta  ($60,x)
        inc  $50,x
        bne  L7AFA
        inc  $51,x

L7AFA:
        inc  $60,x
        bne  L7B00
        inc  $61,x

L7B00:
        inx
        inx
        dey
        bpl  L7ADE
        inc  $7b15
        bpl  L7ACF
        ldx  #$1f

L7B0C:
        lda  $7b18,x
        sta  $50,x
        dex
        bpl  L7B0C
        rts
        .res 35, $00                                  ; $7b15

; A is a one-based image slot. Resolve its offset through table 7, keeping the format flags.
lookup_shape:
        asl  a
        sta  $7b4f
        lda  $031e
        sta  $fe
        lda  $031f
        jsr  select_memory_bank
        sta  $ff
        ldy  #$01
        lda  ($fe),y
        sec
        adc  #$ff
        tay
        lda  ($fe),y
        sta  $7b7f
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
        clc
        lda  #$02
        adc  $fe
        sta  $fe
        bcc  L7B7A
        inc  $ff

L7B7A:
        txa
        bit  $7b7f
        rts
        .byte $00                                     ; $7b7f

read_inline_word:
        pla
        sta  $7bb6
        pla
        sta  $7bb7
        pla
        sta  $99
        pla
        sta  $9a
        ldy  #$01
        lda  ($99),y
        sta  $7bb8
        iny
        lda  ($99),y
        tay
        clc
        lda  #$02
        adc  $99
        sta  $99
        bcc  L7BA4
        inc  $9a

L7BA4:
        lda  $9a
        pha
        lda  $99
        pha
        lda  $7bb7
        pha
        lda  $7bb6
        pha
        lda  $7bb8
        rts
        .byte $00, $00, $00                           ; $7bb6

L7BB9:
        jsr  $dd67
        jsr  $e752
        jsr  a:$00b7
        php
        beq  L7BCB
        jsr  $debe
        jsr  $e6f8

L7BCB:
        ldy  $51
        lda  $50
        cpy  #$01
        bcc  L7BD9
        bne  L7BE1
        cmp  #$18
        bcs  L7BE1

L7BD9:
        plp
        beq  L7BE0
        cpx  #$c0
        bcs  L7BE1

L7BE0:
        rts

L7BE1:
        jmp  $e199

L7BE4:
        jsr  L7BB9
        beq  L7BEA
        rts

L7BEA:
        jmp  $dec9

; A = logical high byte. Return the CPU-visible high byte after selecting the language card.
select_memory_bank:
        cmp  #$c0
        bcs  L7BF3
        bcc  L7C08

L7BF3:
        cmp  #$d0
        bcs  L7C02
        bit  $c08b
        bit  $c08b
        clc
        adc  #$10
        bcc  L7C08

L7C02:
        bit  $c083
        bit  $c083

L7C08:
        rts

relink_basic_lines:
        lda  $67
        sta  $93
        lda  $68
        sta  $94

L7C11:
        ldy  #$01
        lda  ($93),y
        bne  L7C18
        rts

L7C18:
        ldy  #$04

L7C1A:
        iny
        lda  ($93),y
        bne  L7C1A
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
        bcc  L7C11

; $EE/$EF points to the filename, X is its length, A:Y is an optional destination.
load_file:
        jsr  open_named_file
        tax
        bcs  L7C61
        and  #$7f
        sta  $7d20
        lda  $fa
        sta  $3e
        lda  $fb
        sta  $3f
        jsr  read_file_sector
        bcs  L7C61
        bvc  L7C53
        jmp  L7CFF

L7C53:
        lda  $7d20
        cmp  #$02
        beq  L7C62
        cmp  #$04
        beq  L7C99
        ldx  #$0d
        sec

L7C61:
        rts

L7C62:
        lda  $7d1e
        ora  $7d1f
        bne  L7C74
        lda  $67
        sta  $7d1e
        lda  $68
        sta  $7d1f

L7C74:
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
        bcs  L7CC9

L7C8B:
        jsr  L7D21

L7C8E:
        lda  ($fa),y
        sta  ($ec),y
        iny
        cpy  $ee
        bcc  L7C8E
        bcs  L7D08

L7C99:
        lda  $7d1e
        ora  $7d1f
        bne  L7CB1
        ldy  #$00
        lda  ($fa),y
        sta  $7d1e
        iny
        lda  ($fa),y
        jsr  select_memory_bank
        sta  $7d1f

L7CB1:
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
        bcc  L7C8B

L7CC9:
        jsr  L7D21

L7CCC:
        lda  ($fa),y
        sta  ($ec),y
        iny
        bne  L7CCC
        lda  $ef
        beq  L7CEC

L7CD7:
        inc  $ed
        lda  $ec
        sta  $3e
        lda  $ed
        sta  $3f
        jsr  read_file_sector
        bcs  L7D1A
        bvs  L7D08
        dec  $ef
        bne  L7CD7

L7CEC:
        lda  $fa
        sta  $3e
        lda  $fb
        sta  $3f
        jsr  read_file_sector
        bcs  L7D1A
        bvs  L7D08
        inc  $ed
        ldy  #$00

L7CFF:
        lda  ($fa),y
        sta  ($ec),y
        iny
        dec  $ee
        bne  L7CFF

L7D08:
        ldx  $7d20
        lda  $7d1e
        sta  $3c
        lda  $7d1f
        sta  $3d
        lda  $00
        ldy  $01
        clc

L7D1A:
        bit  $c010
        rts
        .byte $00, $00, $00                           ; $7d1e

L7D21:
        sty  $7d29
        lda  $7d1e
        sec
        sbc  #$ff
        sta  $ec
        lda  $7d1f
        sbc  #$00
        sta  $ed
        rts

open_named_file:
        sty  $7d1e
        jsr  select_memory_bank
        sta  $7d1f
        stx  $7df5
        jsr  L776F
        txa
        bcs  L7DB6
        jsr  L7DD6
        lda  $44
        sta  $7e0e
        lda  $45
        sta  $7e0f
        lda  $42
        sta  $7e12
        sta  $fe
        lda  $43
        sta  $7e13
        sta  $ff
        lda  $40
        sta  $7e14
        sta  $fc
        lda  $41
        sta  $7e15
        sta  $fd
        lda  $3e
        sta  $7e16
        sta  $fa
        lda  $3f
        sta  $7e17
        sta  $fb
        lda  $03b0
        sta  $7e0c
        lda  $03b1
        sta  $7e0b
        lda  $03b2
        sta  $7e0a
        lda  #$00
        sta  $40
        sta  $41
        jsr  $03dc
        sty  $9d
        sta  $9e
        ldy  #$11

L7D9E:
        lda  $7e06,y
        sta  ($9d),y
        dey
        bpl  L7D9E
        ldx  #$02
        jsr  $03d6
        jsr  L7DF6
        ldy  #$07
        bcc  L7DB4
        ldy  #$0a

L7DB4:
        lda  ($9d),y

L7DB6:
        rts

read_file_sector:
        lda  $40
        asl  a
        clc
        adc  #$0c
        tay
        inc  $40
        lda  ($fc),y
        beq  L7DD1
        tax
        iny
        lda  ($fc),y
        tay
        txa
        jsr  read_logical_sector
        ldx  #$08
        clv
        rts

L7DD1:
        bit  $7dd5
        clc
        rts

L7DD6:
        lda  #$a0
        ldy  #$1d

L7DDA:
        sta  ($44),y
        dey
        bpl  L7DDA
        ldy  $7df5
        beq  L7DF4
        dey
        cpy  #$1d
        bcc  L7DEB
        ldy  #$1d

L7DEB:
        lda  ($ee),y
        ora  #$80
        sta  ($44),y
        dey
        bpl  L7DEB

L7DF4:
        rts
        .byte $00                                     ; $7df5

L7DF6:
        lda  $7e0e
        sta  $44
        lda  $7e0f
        sta  $45
        lda  #$00
        tay
        sta  ($44),y
        rts
        .byte $01                                     ; $7e06
        .res 17, $00                                  ; $7e07

L7E18:
        txa
        bne  L7E26
        lda  #$8b
        sta  $7e5c
        lda  #$7e
        sta  $7e5d
        rts

L7E26:
        jsr  L84C6
        sta  $7e6c
        sty  $7e6d
        lda  $7e4e,x
        sta  $7e73
        jsr  L84D3
        sta  $7e7e
        sty  $7e7f
        lda  $7e54,x
        sta  $7e85
        lda  #$5e
        sta  $7e5c
        lda  #$7e
        sta  $7e5d
        rts
        high_text "~|xp`@"                            ; $7e4f
        .byte $81, $83, $87, $8f, $9f, $bf            ; $7e55

L7E5B:
        jmp  $ffff

blit_shifted:
        tax
        and  #$80
        sta  $d2
        txa
        and  #$7f
        tax
        cpy  #$28
        bcs  L7E78
        lda  $ffff,x
        ora  $d2
        eor  ($26),y
        and  #$00
        eor  ($26),y
        sta  ($26),y

L7E78:
        iny
        cpy  #$28
        bcs  L7E8A
        lda  $ffff,x
        ora  $d2
        eor  ($26),y
        and  #$ff
        eor  ($26),y
        sta  ($26),y

L7E8A:
        rts

blit_aligned:
        cpy  #$28
        bcs  L7E91
        sta  ($26),y

L7E91:
        iny
        rts

L7E93:
        pha
        lda  $27
        jsr  select_memory_bank
        sta  $3d
        lda  $26
        sta  $3c
        ldy  #$05

L7EA1:
        lda  $7f21,y
        sta  ($3c),y
        dey
        bpl  L7EA1
        clc
        lda  #$06
        adc  $3c
        sta  $3c
        bcc  L7EB4
        inc  $3d

L7EB4:
        pla
        jsr  lookup_shape
        sta  $7f27
        sty  $7f28
        lda  $27
        jsr  select_memory_bank
        ldy  #$00
        lda  $7f27
        sta  ($3c),y
        tax
        lda  $7f28
        iny
        sta  ($3c),y
        iny
        jsr  L790C
        sta  $7f29
        sty  $7f2a
        clc
        lda  #$02
        adc  $3c
        sta  $3c
        bcc  L7EE6
        inc  $3d

L7EE6:
        clc
        lda  #$08
        adc  $26
        sta  $26
        bcc  L7EF1
        inc  $27

L7EF1:
        lda  #$00
        sta  $ec
        sta  $ed
        sta  $ee
        sta  $ef
        lda  $031f
        jsr  select_memory_bank
        lda  $7f27
        ldy  $7f28
        ldx  #$00
        jsr  draw_packed_shape
        clc
        lda  #$06
        adc  $7f29
        sta  $7f29
        bcc  L7F1A
        inc  $7f2a

L7F1A:
        ldy  $7f29
        lda  $7f2a
        rts
        .byte $01, $00, $06, $80                      ; $7f21
        .res 6, $00                                   ; $7f25

; A indexes the period pairs at $7FC8. Y controls the duration counter.
; Two reads of the speaker switch produce a full waveform cycle.
play_pitch_duration:
        ldx  #$20
        php
        sei
        sty  note_duration
        asl  a
        tay
        lda  $03ac
        cmp  #$84
        bne  L7F44
        lda  $c036
        pha
        and  #$7f
        sta  $c036

L7F44:
        lda  pitch_delays,y
        sta  $3c
        txa

L7F4A:
        lsr  a
        beq  L7F51
        lsr  $3c
        bne  L7F4A

L7F51:
        lda  pitch_delays,y
        sec
        sbc  $3c
        sta  $3d
        clc
        lda  pitch_delays+1,y
        adc  $3c
        sta  $3c
        lda  #$00
        sta  $3e
        sec
        sbc  note_duration
        sta  $3f
        lda  $3d
        beq  L7FA7

L7F6F:
        ldy  $3d
        lda  $c030

L7F74:
        inc  $3e
        bne  L7F7F
        inc  $3f
        bne  L7F83
        jmp  L7FB4

L7F7F:
        nop
        jmp  L7F83

L7F83:
        dey
        beq  L7F8B
        jmp  L7F89

L7F89:
        bne  L7F74

L7F8B:
        ldy  $3c
        lda  $c030

L7F90:
        inc  $3e
        bne  L7F9B
        inc  $3f
        bne  L7F9F
        jmp  L7FB4

L7F9B:
        nop
        jmp  L7F9F

L7F9F:
        dey
        beq  L7F6F
        jmp  L7FA5

L7FA5:
        bne  L7F90

L7FA7:
        nop
        nop
        jmp  L7FAC

L7FAC:
        inc  $3e
        bne  L7FC1
        inc  $3f
        bne  L7FC5

L7FB4:
        lda  $03ac
        cmp  #$84
        bne  L7FBF
        pla
        sta  $c036

L7FBF:
        plp
        rts

L7FC1:
        nop
        jmp  L7FC5

L7FC5:
        bne  L7FA7
note_duration: .byte 0
; Delay counters for the two halves of each speaker period. Index = 2 * pitch.
pitch_delays:
        .byte   0,   0          ; pitch 0
        .byte 246, 246          ; pitch 1
        .byte 232, 232          ; pitch 2
        .byte 219, 219          ; pitch 3
        .byte 207, 207          ; pitch 4
        .byte 195, 195          ; pitch 5
        .byte 184, 184          ; pitch 6
        .byte 174, 174          ; pitch 7
        .byte 164, 164          ; pitch 8
        .byte 155, 155          ; pitch 9
        .byte 146, 146          ; pitch 10
        .byte 138, 138          ; pitch 11
        .byte 130, 130          ; pitch 12
        .byte 123, 123          ; pitch 13
        .byte 116, 116          ; pitch 14
        .byte 108, 110          ; pitch 15
        .byte 103, 104          ; pitch 16
        .byte  97,  98          ; pitch 17
        .byte  92,  92          ; pitch 18
        .byte  87,  87          ; pitch 19
        .byte  82,  82          ; pitch 20
        .byte  77,  78          ; pitch 21
        .byte  73,  73          ; pitch 22
        .byte  69,  69          ; pitch 23
        .byte  65,  65          ; pitch 24
        .byte  61,  62          ; pitch 25
        .byte  58,  58          ; pitch 26
        .byte  54,  55          ; pitch 27
        .byte  51,  52          ; pitch 28
        .byte  48,  49          ; pitch 29
        .byte  46,  46          ; pitch 30
        .byte  43,  44          ; pitch 31
        .byte  41,  41          ; pitch 32
        .byte  38,  39          ; pitch 33
        .byte  36,  37          ; pitch 34
        .byte  34,  35          ; pitch 35
        .byte  32,  33          ; pitch 36
        .byte  30,  31          ; pitch 37
        .byte  29,  29          ; pitch 38
        .byte  27,  28          ; pitch 39
        .byte  26,  26          ; pitch 40
        .byte  24,  25          ; pitch 41
        .byte  23,  23          ; pitch 42
        .byte  21,  22          ; pitch 43
        .byte  20,  21          ; pitch 44
        .byte  19,  20          ; pitch 45
        .byte  18,  18          ; pitch 46
        .byte  17,  17          ; pitch 47
        .byte  16,  16          ; pitch 48
        .byte  15,  16          ; pitch 49
        .byte  14,  15          ; pitch 50

L802E:
        ldy  #$00
        lda  $3e
        cmp  $3c
        lda  $3f
        sbc  $3d
        bcs  L8059
        ldx  $41
        beq  L804C

L803E:
        lda  ($3c),y
        sta  ($3e),y
        iny
        bne  L803E
        inc  $3d
        inc  $3f
        dex
        bne  L803E

L804C:
        ldx  $40
        beq  L8083

L8050:
        lda  ($3c),y
        sta  ($3e),y
        iny
        dex
        bne  L8050
        rts

L8059:
        clc
        lda  $3d
        adc  $41
        sta  $3d
        clc
        lda  $3f
        adc  $41
        sta  $3f
        ldx  $41
        inx
        ldy  $40
        beq  L807B
        bne  L8074

L8070:
        lda  ($3c),y
        sta  ($3e),y

L8074:
        dey
        bne  L8070
        lda  ($3c),y
        sta  ($3e),y

L807B:
        dey
        dec  $3d
        dec  $3f
        dex
        bne  L8070

L8083:
        rts

L8084:
        sta  $80d1
        lda  $fe
        sta  $80b4
        lda  $ff
        sta  $80b5
        lda  $93
        sta  $80bb
        sta  $80c5
        ldx  $ee

L809B:
        cpx  #$c0
        bcs  L80BE
        lda  hgr_row_lo,x
        sta  $26
        lda  hgr_row_hi,x
        ora  $e6
        sta  $27
        ldx  #$00
        ldy  $ec

L80AF:
        cpy  #$28
        bcs  L80B8
        lda  $ffff,x
        sta  ($26),y

L80B8:
        iny
        inx
        cpx  #$ff
        bne  L80AF

L80BE:
        inc  $ee
        clc
        lda  $80b4
        adc  #$ff
        sta  $80b4
        bcc  L80CE
        inc  $80b5

L80CE:
        ldx  $ee
        cpx  #$ff
        bne  L809B
        rts

draw_raw_shape:
        sta  $93
        sta  $815c
        sta  $8171
        sta  $819b
        tya
        clc
        adc  $ee
        ldx  $ed
        beq  L8084
        sta  $8180
        lda  $fe
        sta  $813d
        lda  $ff
        sta  $813e
        lda  $81a5,x
        sta  $8135
        ora  #$80
        sta  $8168
        jsr  L84C6
        sta  $8149
        sta  $818a
        sty  $814a
        sty  $818b
        jsr  L84D3
        sta  $8152
        sta  $8191
        sty  $8153
        sty  $8192
        ldx  $ee

L8120:
        cpx  #$c0
        bcs  L816D
        lda  hgr_row_lo,x
        sta  $26
        lda  hgr_row_hi,x
        ora  $e6
        sta  $27
        ldy  $ec
        lda  ($26),y
        and  #$ff
        sta  $5e
        ldx  #$00
        stx  $96

L813C:
        lda  $ffff,x
        bpl  L8184
        and  #$7f
        tax
        cpy  #$28
        bcs  L8151
        lda  $ffff,x
        ora  $5e
        ora  #$80
        sta  ($26),y

L8151:
        lda  $ffff,x
        sta  $5e
        iny
        inc  $96
        ldx  $96
        cpx  #$ff
        bne  L813C
        cpy  #$28
        bcs  L816D
        ora  #$80

L8165:
        eor  ($26),y
        and  #$ff
        eor  ($26),y
        sta  ($26),y

L816D:
        inc  $ee
        clc
        lda  #$ff
        adc  $813d
        sta  $813d
        bcc  L817D
        inc  $813e

L817D:
        ldx  $ee
        cpx  #$ff
        bne  L8120
        rts

L8184:
        tax
        cpy  #$28
        bcs  L8190
        lda  $ffff,x
        ora  $5e
        sta  ($26),y

L8190:
        lda  $ffff,x
        sta  $5e
        iny
        inc  $96
        ldx  $96
        cpx  #$ff
        bne  L813C
        cpy  #$28
        bcs  L816D
        jmp  L8165
        .byte $00, $01, $03, $07, $0f, $1f, $3f       ; $81a5
        sta  $9e
        stx  $9f
        ldy  #$00

L81B2:
        lda  ($9e),y
        beq  L81B9
        iny
        bne  L81B2

L81B9:
        sty  $9d
        jmp  L81C4

L81BE:
        sty  $9d
        sta  $9e
        stx  $9f

L81C4:
        lda  $9e
        sta  $81fe
        lda  $9f
        sta  $81ff
        lda  $9d
        jsr  $e3d5
        ldx  $81fe
        ldy  $81ff
        jsr  $e5e2
        jsr  $e42a
        lda  $a0
        sta  $81fe
        lda  $a1
        sta  $81ff
        jsr  $dfe3
        sta  $85
        sty  $86
        lda  $81fe
        ldy  $81ff
        sta  $a0
        sty  $a1
        jsr  $da7b
        rts
        .byte $00, $00                                ; $81fe

L8200:
        ldy  #$00
        lda  ($fe),y
        sta  $8268
        iny
        lda  ($fe),y
        sta  $8269
        clc
        lda  $fe
        adc  #$02
        sta  $823b
        lda  $ff
        adc  #$00
        sta  $823c

L821C:
        ldx  $ef
        bmi  L824A
        cpx  #$01
        beq  L824A
        ldx  $ee
        cpx  #$c0
        bcs  L824A
        lda  hgr_row_lo,x
        sta  $26
        lda  hgr_row_hi,x
        ora  $e6
        sta  $27
        ldy  $ec
        ldx  #$00

L823A:
        lda  $ffff,x
        cpy  #$28
        bcs  L8243
        sta  ($26),y

L8243:
        iny
        inx
        cpx  $8268
        bcc  L823A

L824A:
        clc
        lda  $8268
        adc  $823b
        sta  $823b
        bcc  L8259
        inc  $823c

L8259:
        inc  $ee
        bne  L825F
        inc  $ef

L825F:
        dec  $8269
        lda  $8269
        bne  L821C
        rts
        .res 2,0                ; column and row counters
        .include "../assets/hgr-rows.inc"
transfer_logical_sector:
        cpx  #$02
        beq  L83FA

read_logical_sector:
        ldx  #$01
        bne  L83FA
        ldx  #$04
        lda  #$00
        tay
        bit  a:$00a2

L83FA:
        sta  $8472
        stx  $8473
        sty  $8474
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
        lda  $8472
        sta  ($3c),y
        iny
        lda  $8474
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
        lda  $8473
        beq  L8463
        eor  #$04
        beq  L8463
        lda  ($3c),y
        sta  $03b2

L8463:
        lda  $8472
        bcc  L846B
        dey
        lda  ($3c),y

L846B:
        ldy  $8474
        ldx  $8473
        rts
        .byte $00, $00, $00                           ; $8472

L8475:
        cpx  #$00
        clc
        bpl  L8487
        eor  #$ff
        tay
        txa
        eor  #$ff
        tax
        iny
        bne  L8485
        inx

L8485:
        tya
        sec

L8487:
        php
        jsr  L709C
        plp
        bcc  L849D
        eor  #$ff
        tay
        txa
        eor  #$07
        cmp  #$07
        bcc  L849B
        lda  #$00
        iny

L849B:
        tax
        tya

L849D:
        rts

L849E:
        tay

L849F:
        lda  #$00

L84A1:
        sty  $84c4
        sta  $84c5
        jsr  $dfe3
        sta  $85
        sty  $86
        bit  $11
        bmi  L84C1
        ldy  $84c4
        lda  $84c5
        jsr  $e2f2
        lda  $12
        jsr  $da63
        rts

L84C1:
        jmp  $dd76
        .byte $00, $00                                ; $84c4

L84C6:
        txa
        sec
        sbc  #$01
        clc
        adc  $032b
        tay
        lda  $032a
        rts

L84D3:
        jsr  L84C6
        clc
        adc  #$80
        bcc  L84DC
        iny

L84DC:
        rts

L84DD:
        sta  $95
        sty  $96
        jsr  L7954
        sta  $93
        sty  $94
        lda  $95
        ldx  $96
        jsr  L709C
        tay
        lda  ($93),y
        cpx  #$00
        beq  L8506
        cpx  #$06
        beq  L8500

L84FA:
        lsr  a
        dex
        bne  L84FA
        beq  L8506

L8500:
        asl  a
        asl  a
        iny
        lda  ($93),y
        rol  a

L8506:
        and  #$03
        tay
        lda  $850d,y
        rts
        .byte $00, $02, $01, $03                      ; $850d

draw_packed_shape:
        sta  $8673
        sty  $8674
        ldx  $ed
        bne  L8527
        lda  #$2c
        sta  $862d
        lda  #$91
        sta  $8630
        bne  L8534

L8527:
        lda  #$24
        sta  $8630
        lda  #$20
        sta  $862d
        jsr  L7E18

L8534:
        lda  $26
        ora  $27
        clc
        beq  L854A
        lda  $26
        sta  $3c
        sta  $8676
        lda  $27
        sta  $3d
        sta  $8677
        sec

L854A:
        ror  $8675
        lda  $ed
        bne  L8557
        lda  $ec
        cmp  #$28
        bcs  L855A

L8557:
        ldx  #$2c
        .byte $2c                                     ; $8559

L855A:
        ldx  #$4c
        stx  L8614
        lda  $ee
        sta  $8671
        clc
        adc  $8674
        sta  $8672
        ldy  #$00

L856D:
        lda  ($fe),y
        cmp  #$40
        bcc  L857C
        cmp  #$80
        bcc  L8593
        cmp  #$c0
        bne  L85B1
        rts

L857C:
        sta  $30
        iny
        bne  L8583
        inc  $ff

L8583:
        lda  ($fe),y
        jsr  L85D9
        iny
        bne  L858D
        inc  $ff

L858D:
        dec  $30
        bpl  L8583
        bmi  L856D

L8593:
        and  #$3f
        sta  $30
        iny
        bne  L859C
        inc  $ff

L859C:
        lda  ($fe),y
        sta  $85a2

L85A1:
        lda  #$ff
        jsr  L85D9
        dec  $30
        bpl  L85A1

L85AA:
        iny
        bne  L856D
        inc  $ff
        bne  L856D

L85B1:
        and  #$3f
        sta  $30
        iny
        bne  L85BA
        inc  $ff

L85BA:
        lda  ($fe),y
        sta  $85ca
        iny
        bne  L85C4
        inc  $ff

L85C4:
        lda  ($fe),y
        sta  $85cf

L85C9:
        lda  #$ff
        jsr  L85D9
        lda  #$ff
        jsr  L85D9
        dec  $30
        bpl  L85C9
        bmi  L85AA

L85D9:
        sty  $9b
        sta  $31
        bit  $8675
        bpl  L8614
        pha
        lda  $8677
        jsr  select_memory_bank
        sta  $3d
        pla
        ldy  #$00
        sta  ($3c),y
        clc
        lda  $8673
        adc  $3c
        sta  $3c
        bcc  L85FC
        inc  $3d

L85FC:
        clc
        lda  $8673
        adc  $8676
        sta  $8676
        bcc  L860B
        inc  $8677

L860B:
        lda  $031f
        jsr  select_memory_bank
        jmp  L8632

L8614:
        bit  L8632
        ldx  $ee
        cpx  #$c0
        bcs  L8632
        lda  hgr_row_lo,x
        sta  $26
        lda  hgr_row_hi,x
        ora  $e6
        sta  $27
        ldy  $ec
        lda  $31
        jsr  L7E5B
        sta  ($26),y

L8632:
        ldy  $ee
        iny
        sty  $ee
        cpy  $8672
        bne  L866E
        bit  $8675
        bpl  L8655
        inc  $26
        bne  L8647
        inc  $27

L8647:
        lda  $26
        sta  $3c
        sta  $8676
        lda  $27
        sta  $3d
        sta  $8677

L8655:
        ldy  $8671
        sty  $ee
        inc  $ec
        ldy  $ed
        bne  L866E
        ldy  $ec
        cpy  #$28
        bcs  L8669
        ldy  #$2c
        .byte $2c                                     ; $8668

L8669:
        ldy  #$4c
        sty  L8614

L866E:
        ldy  $9b
        rts
        .res 7, $00                                   ; $8671

L8678:
        lda  $fa
        sec
        sbc  $ec
        ldy  #$00
        clc
        adc  #$01
        sta  ($fe),y
        iny
        lda  $fc
        sec
        sbc  $ee
        clc
        adc  #$01
        sta  ($fe),y
        sta  $86d0
        lda  #$02
        clc
        adc  $fe
        sta  $86b1
        lda  $ff
        adc  #$00
        sta  $86b2

L86A1:
        ldx  $ee
        jsr  L7954
        sta  $26
        sty  $27
        ldy  $ec
        ldx  #$00

L86AE:
        lda  ($26),y
        sta  $ffff,x
        inx
        iny
        cpy  $fa
        bcc  L86AE
        beq  L86AE
        txa
        clc
        adc  $86b1
        sta  $86b1
        bcc  L86C8
        inc  $86b2

L86C8:
        inc  $ee
        dec  $86d0
        bne  L86A1
        rts
        .byte $00                                     ; $86d0

usr_keyboard:
        jsr  $e752
        lda  $50
        bne  L86DE
        sta  $873e
        tax
        beq  L8736

L86DE:
        cmp  #$01
        bne  L86EA
        sta  $c010
        lda  #$00
        tax
        beq  L8736

L86EA:
        pha

L86EB:
        inc  $4e
        bne  L86F1
        inc  $4f

L86F1:
        ldx  $c000
        and  #$04
        beq  L86FC
        cpx  #$80
        bcc  L86EB

L86FC:
        cpx  #$9b
        bne  L8725
        stx  $c010
        ror  $873e
        bit  $873e
        bvs  L8714
        cmp  #$00
        bne  L86EB
        pla
        ldx  #$00
        bcs  L8736

L8714:
        jsr  $d683
        lda  #$18
        sta  $50
        lda  #$79
        sta  $51
        jsr  $d941
        jmp  $d7d2

L8725:
        cpx  #$80
        bcc  L872E
        lda  #$00
        sta  $873e

L872E:
        pla
        and  #$01
        beq  L8736
        lda  $c010

L8736:
        txa
        tay
        lda  #$00
        jsr  $e2f2
        rts
        .byte $00                                     ; $873e

; Return the 30-byte name in the first directory entry as an Applesoft string.
cmd_cdn:
        jsr  L776F
        bcs  L8778
        lda  #$11
        ldy  #$0f
        jsr  read_logical_sector
        bcs  L876C
        clc
        lda  #$0e
        adc  $3e
        sta  $3e
        bcc  L8758
        inc  $3f

L8758:
        ldy  #$1d

L875A:
        lda  ($3e),y
        and  #$7f
        sta  ($3e),y
        dey
        bpl  L875A
        ldy  #$1e
        lda  $3e
        ldx  $3f
        jmp  L81BE

L876C:
        ldx  #$07
        cmp  #$20
        beq  L8778
        ldx  #$08
        bcs  L8778
        ldx  #$04

L8778:
        jmp  $d412

cmd_close:
        jsr  L789E
        cmp  #$04
        bcs  L8783
        rts

L8783:
        tax
        jmp  $d412

cmd_cst:
        jsr  $dd67
        jsr  $e752
        lda  $51
        jsr  select_memory_bank
        tax
        lda  $50
        sta  $032a
        stx  $032b
        jmp  L7A96

; Delete a range of BASIC lines and repair the program pointers.
cmd_dbl:
        lda  #$00
        sta  $87d2
        lda  #$00
        sta  $87d3
        jsr  $dd67
        jsr  $e752
        sty  $87d0
        sta  $87d1
        jsr  a:$00b7
        beq  L87C8
        jsr  $debe
        jsr  $dd67
        jsr  $e752
        sty  $87d2
        sta  $87d3

L87C8:
        lda  #$d0
        ldy  #$87
        jsr  L79CB
        rts
        .byte $00, $00, $00, $00                      ; $87d0

; Read a packed screen from the file in sector-sized chunks. Header bytes 0..3 are skipped.
cmd_dun:
        jsr  $dd7b
        jsr  $e5fd
        stx  $ee
        sty  $ef
        tax
        ldy  #$00
        lda  #$00
        jsr  open_named_file
        bcc  L87EC
        tax
        jmp  $d412

L87EC:
        lda  #$01
        sta  $ee
        lda  $fa
        sta  $ec
        lda  $fb
        sta  $ed
        jsr  a:$00b7
        beq  L8815
        jsr  a:$00b1
        jsr  $dd7b
        jsr  $e752
        sty  $ec
        sta  $ed
        jsr  $e74c
        stx  $ee
        txa
        bne  L8815
        jmp  $e199

L8815:
        lda  #$00
        sta  $fe
        sta  $ff
        lda  #$04
        sta  $94
        lda  $ed
        jsr  select_memory_bank
        sta  $ed
        jsr  L88F3

L8829:
        ldy  $94
        lda  ($3e),y
        and  #$c0
        beq  L8834
        bne  L8862

L8833:
        rts

L8834:
        ldy  $94
        lda  ($3e),y
        sta  $93
        inc  $94
        bne  L8847
        inc  $3f
        dec  $ef
        bne  L8847
        jsr  L88F3

L8847:
        ldy  $94
        lda  ($3e),y
        jsr  emit_page_byte
        inc  $94
        bne  L885B
        inc  $3f
        dec  $ef
        bne  L885B
        jsr  L88F3

L885B:
        dec  $93
        bpl  L8847
        jmp  L8829

L8862:
        pha
        ldy  $94
        lda  ($3e),y
        and  #$3f
        sta  $93
        inc  $94
        bne  L8878
        inc  $3f
        dec  $ef
        bne  L8878
        jsr  L88F3

L8878:
        pla
        cmp  #$c0
        beq  L8833
        cmp  #$80
        bcs  L8894
        ldy  $94
        lda  ($3e),y
        sta  $8889

L8888:
        lda  #$ff
        jsr  emit_page_byte
        dec  $93
        bpl  L8888
        jmp  L88BD

L8894:
        ldy  $94
        lda  ($3e),y
        sta  $88b0
        inc  $94
        bne  L88A8
        inc  $3f
        dec  $ef
        bne  L88A8
        jsr  L88F3

L88A8:
        ldy  $94
        lda  ($3e),y
        sta  $88b5

L88AF:
        lda  #$ff
        jsr  emit_page_byte
        lda  #$ff
        jsr  emit_page_byte
        dec  $93
        bpl  L88AF

L88BD:
        inc  $94
        bne  L88CA
        inc  $3f
        dec  $ef
        bne  L88CA
        jsr  L88F3

L88CA:
        jmp  L8829

; Advance the scanline for each byte. On line 192 restart at the top of the next column.
emit_page_byte:
        sta  $88e2
        ldx  $fe
        lda  hgr_row_lo,x
        sta  $26
        lda  hgr_row_hi,x
        ora  a:$00e6
        sta  $27
        ldy  $ff
        lda  #$ff
        sta  ($26),y
        inx
        stx  $fe
        cpx  #$c0
        bne  L88F2
        ldx  #$00
        stx  $fe
        inc  $ff

L88F2:
        rts

L88F3:
        lda  $ec
        sta  $3e
        lda  $ed
        sta  $3f
        lda  $ee
        sta  $ef
        sta  $891d

L8902:
        jsr  read_file_sector
        bcs  L8915
        bvs  L8910
        inc  $3f
        dec  $891d
        bne  L8902

L8910:
        lda  $ed
        sta  $3f
        rts

L8915:
        ldx  #$08
        bit  $c081
        jmp  $d412
        .byte $00                                     ; $891d

; IMAGE takes a slot and pixel X/Y. Dispatch on the high bit of the stored image offset.
cmd_image:
        jsr  $e6f8
        stx  $897d
        jsr  $debe
        jsr  $dd67
        jsr  $e752
        sty  $8980
        sta  $8981
        jsr  $debe
        jsr  $dd67
        jsr  $e752
        sty  $8983
        lda  #$00
        sta  $26
        sta  $27
        lda  $897d
        bit  $c080
        jsr  lookup_shape
        sta  $8986
        sty  $8987
        php
        pla
        sta  $8985
        lda  $8980
        ldx  $8981
        jsr  L8475
        sta  $ec
        stx  $ed
        lda  $8983
        sta  $ee
        lda  $8986
        ldy  $8987
        bit  $8985
        bpl  L8979
        jmp  draw_raw_shape

L8979:
        jmp  draw_packed_shape
        .byte $00, $00, $00, $80, $00, $00, $80, $00, $00, $00, $00, $00 ; $897c

cmd_dpc:
        jsr  L7BE4
        and  #$fe
        jsr  L84DD
        pha
        jsr  $debe
        pla
        jmp  L849E

cmd_rfl:
        clc
        ror  $8a3b

L899C:
        jsr  $dd7b
        jsr  $e5fd
        sta  $ec
        lda  $5e
        sta  $ee
        lda  $5f
        sta  $ef
        jsr  a:$00b7
        php
        lda  #$00
        ldy  #$00
        plp
        beq  L89C2
        lda  #$c5
        jsr  $dec0
        jsr  $dd7b
        jsr  $e752

L89C2:
        ldx  $ec
        jsr  load_file
        bcs  L89EC
        stx  $ec
        cpx  #$02
        bne  L89E8
        clc
        adc  $67
        sta  $af
        sta  $69
        tya
        adc  $68
        sta  $b0
        sta  $6a
        jsr  relink_basic_lines
        bit  $8a3b
        bmi  L89E8
        jsr  $d66c

L89E8:
        bit  $c081
        rts

L89EC:
        bit  $c081
        jmp  $d412

cmd_rnh:
        jsr  a:$00b7
        beq  L8A14
        sec
        ror  $8a3b
        jsr  L899C
        lda  $3c
        sta  $8a39
        lda  $3d
        sta  $8a3a
        ldx  $ec
        cpx  #$02
        bne  L8A1E
        jsr  $d665
        jmp  $d7d2

L8A14:
        lda  $8a39
        sta  $3c
        lda  $8a3a
        sta  $3d

L8A1E:
        lda  $3c
        sta  $8a33
        lda  $3d
        cmp  #$d0
        sta  $8a34
        bcc  call_loaded_binary
        bit  $c083
        bit  $c083

call_loaded_binary:
        jsr  $ffff
        bit  $c081
        rts
        .byte $00, $00, $00                           ; $8a39

; Find the BASIC end link, read the named library there, and rebuild the links in memory.
cmd_app:
        jsr  $dd7b
        jsr  $e5fd
        sta  $8a70
        lda  $5e
        sta  $ee
        lda  $5f
        sta  $ef
        jsr  find_basic_end
        ldy  $3c
        lda  $3d
        ldx  $8a70
        jsr  load_file
        bcs  L8A6D
        jsr  relink_basic_lines
        jsr  find_basic_end
        clc
        adc  #$03
        sta  $af
        tya
        adc  #$00
        sta  $b0
        rts

L8A6D:
        jmp  $d412
        .byte $00                                     ; $8a70

cmd_open:
        jsr  $dd7b
        jsr  $e5fd
        tax
        lda  #$00
        sta  $78f8
        ldy  $5e
        lda  $5f
        jsr  L77B2
        bcs  L8A96
        stx  $ec
        jsr  a:$00b7
        beq  L8A95
        jsr  $debe
        lda  $ec
        jsr  L849E

L8A95:
        rts

L8A96:
        tax
        jmp  $d412

; Marshal BASIC arguments at $8AE9, then pass that address in A (low), Y (high).
; The banked field updates the result words before they are assigned to BASIC variables.
cmd_hunt:
        jsr  $dd7b
        jsr  $e752
        sty  $8ae9
        sta  $8aea
        lda  #$02
        sta  $8ae8

L8AAB:
        jsr  $debe
        jsr  $e6f8
        ldy  $8ae8
        txa
        sta  $8ae9,y
        iny
        sty  $8ae8
        cpy  #$07
        bcc  L8AAB
        bit  $c083
        bit  $c083
        lda  #$e9
        ldy  #$8a
        jsr  $e003
        sta  $c081
        jsr  $debe
        ldy  $8af0
        lda  $8af1
        jsr  L84A1
        jsr  $debe
        ldy  $8ae9
        lda  $8aea
        jmp  L84A1
        .res 10, $00                                  ; $8ae8

cmd_pt:
        php
        lsr  $8b39
        plp
        beq  L8B26
        cmp  #$2c
        beq  L8B17
        jsr  $e6f8
        lda  $032e
        ldy  $032f
        jsr  L8B58
        stx  $8bc9
        sta  $8bca
        sty  $8bcb
        jsr  a:$00b7
        beq  L8B26

L8B17:
        jsr  $debe
        jsr  $e6f8
        ldy  #$00
        txa
        beq  L8B23
        dey

L8B23:
        sty  $8b39

L8B26:
        jsr  play_next_note
        bcs  L8B35
        bit  $8b39
        bpl  L8B26
        bit  $c000
        bpl  L8B26

L8B35:
        sta  $c081
        rts
        .byte $00                                     ; $8b39

cmd_pn:
        beq  L8B51
        jsr  $e6f8
        lda  $032e
        ldy  $032f
        jsr  L8B58
        stx  $8bc9
        sta  $8bca
        sty  $8bcb

L8B51:
        jsr  play_next_note
        sta  $c081
        rts

L8B58:
        sta  $99
        sty  $8b88
        tya
        jsr  select_memory_bank
        sta  $9a
        txa
        beq  L8B82
        ldy  #$00
        cmp  ($99),y
        beq  L8B6E
        bcs  L8B82

L8B6E:
        asl  a
        tay
        lda  ($99),y
        clc
        adc  $99
        pha
        iny
        lda  ($99),y
        adc  $8b88
        tay
        pla
        sta  $c081
        rts

L8B82:
        sta  $c081
        jmp  $e199
        .byte $00                                     ; $8b88

play_next_note:
        lda  $8bca
        sta  $3c
        lda  $8bcb
        jsr  select_memory_bank
        sta  $3d
        ldy  #$00
        lda  ($3c),y
        bmi  L8BB5
        pha
        iny
        lda  ($3c),y
        tay
        pla
        jsr  play_pitch_duration
        clc
        lda  #$02
        adc  $8bca
        sta  $8bca
        bcc  L8BB3
        inc  $8bcb

L8BB3:
        clc
        rts

L8BB5:
        ldx  $8bc9
        lda  $032e
        ldy  $032f
        jsr  L8B58
        sta  $8bca
        sty  $8bcb
        sec
        rts
        .byte $00, $00, $00                           ; $8bc9

cmd_put:
        jsr  $dd67
        jsr  $e752
        sty  $ec
        sta  $ed
        jsr  $debe
        jsr  $dd67
        jsr  $e752
        sty  $ee
        sta  $ef
        jsr  $debe
        jsr  $dd67
        jsr  $e752
        sty  $fe
        sta  $ff
        lda  $ff
        jsr  select_memory_bank
        sta  $ff
        lda  $ec
        ldx  $ed
        jsr  L8475
        sta  $ec
        jmp  L8200

cmd_qfh:
        lsr  a
        sta  $17
        jsr  L8C0A
        rts

L8C0A:
        sta  $a1
        jsr  L8CD4

L8C0F:
        jsr  L8CE6
        bcs  L8C4F
        cpx  $af
        sbc  $b0
        bcc  L8C0F
        ldx  $06
        beq  L8C0F
        cpx  #$03
        bcc  L8C36
        lda  ($9d),y
        ora  #$80

L8C26:
        sta  ($9d),y
        dey
        bmi  L8C0F
        lda  ($9d),y
        iny
        sta  ($fc),y
        dey
        lda  a:$00fc,y
        bcs  L8C26

L8C36:
        ldy  #$00
        sty  $a1
        lda  ($9d),y
        sta  ($fc),y
        lda  #$ff
        iny
        dex
        beq  L8C46
        lda  ($9d),y

L8C46:
        sta  ($fc),y
        iny
        lda  #$ff
        sta  ($fc),y
        bmi  L8C0F

L8C4F:
        jsr  L8D87
        jmp  L8C58

L8C55:
        jsr  L8D94

L8C58:
        bcc  L8C98
        ldy  #$02
        and  #$7f
        sta  ($9d),y
        dey
        lda  ($9d),y
        sta  $09
        dey
        lda  ($9d),y
        sta  $08
        lda  ($08),y
        sta  $06
        iny
        lda  ($08),y
        dey
        sta  ($9d),y
        ldy  #$02
        lda  ($08),y
        dey
        sta  ($9d),y
        lda  $fe
        sbc  $06
        sta  $fe
        bcs  L8C85
        dec  $ff

L8C85:
        sta  ($08),y
        lda  $ff
        iny
        sta  ($08),y
        ldy  $06

L8C8E:
        dey
        lda  ($9d),y
        sta  ($fe),y
        tya
        bne  L8C8E
        beq  L8C55

L8C98:
        lda  $a1
        bne  L8CA4
        jsr  L8CD4

L8C9F:
        jsr  L8CE6
        bcc  L8CAD

L8CA4:
        lda  $fe
        sta  $6f
        lda  $ff
        sta  $70
        rts

L8CAD:
        ldx  #$01
        lda  ($fc),y
        cmp  #$ff
        bne  L8C9F
        dey
        lda  ($fc),y
        bmi  L8CBF
        inx
        jsr  L8D7A
        .byte $24                                     ; $8cbe

L8CBF:
        dey
        lda  ($fc),y
        jsr  L8D7A
        txa
        sta  ($fc),y
        iny
        lda  $fe
        sta  ($fc),y
        iny
        lda  $ff
        sta  ($fc),y
        bne  L8C9F

L8CD4:
        lda  #$07
        sta  $07
        sec
        lda  $69
        sbc  #$07
        sta  $08
        lda  $6a
        sbc  #$00
        sta  $09
        rts

L8CE6:
        clc
        lda  $07
        tax
        adc  $08
        sta  $08
        bcc  L8CF2
        inc  $09

L8CF2:
        cpx  #$07
        beq  L8D2C

L8CF6:
        ldx  $09
        ldy  #$00
        cpx  $a0
        bne  L8D17
        cmp  $9f
        bne  L8D17
        beq  L8D42

L8D04:
        ldy  #$00
        lda  ($08),y
        bmi  L8CE6
        iny
        lda  ($08),y
        bpl  L8CE6
        dey
        lda  $08
        adc  #$02
        bcc  L8D17
        inx

L8D17:
        sta  $fc
        stx  $fd
        lda  ($fc),y
        sta  $06
        iny
        lda  ($fc),y
        sta  $9d
        tax
        iny
        lda  ($fc),y
        sta  $9e
        clc

L8D2B:
        rts

L8D2C:
        ldx  $09
        cpx  $6c
        bne  L8D04
        cmp  $6b
        bne  L8D04
        lsr  $07
        sta  $9f
        stx  $a0

L8D3C:
        lda  $9f
        ldx  $a0
        ldy  #$00

L8D42:
        cpx  $6e
        bne  L8D4A
        cmp  $6d
        beq  L8D2B

L8D4A:
        sta  $08
        stx  $09
        lda  ($08),y
        tax
        iny
        lda  ($08),y
        pha
        iny
        lda  ($08),y
        adc  $9f
        sta  $9f
        iny
        lda  ($08),y
        adc  $a0
        sta  $a0
        pla
        bpl  L8D3C
        txa
        bmi  L8D3C
        iny
        lda  ($08),y
        asl  a
        adc  #$05
        adc  $08
        sta  $08
        bcc  L8CF6
        inc  $09
        jmp  L8CF6

L8D7A:
        ldy  $fe
        bne  L8D80
        dec  $ff

L8D80:
        dec  $fe
        ldy  #$00
        sta  ($fe),y
        rts

L8D87:
        ldx  #$01

L8D89:
        lda  $73,x
        sta  $fe,x
        sta  $9d,x
        dex
        beq  L8D89
        ldy  #$00

L8D94:
        lda  $9e
        cmp  $70
        bcc  L8DC5
        dec  $9e

L8D9C:
        dey
        lda  ($9d),y
        bmi  L8DA6
        tya
        bne  L8D9C
        beq  L8D94

L8DA6:
        pha
        ldx  $9e
        tya
        clc
        adc  $9d
        bcc  L8DB0
        inx

L8DB0:
        cpx  $70
        bcc  L8DC4
        bne  L8DBA
        cmp  $6f
        bcc  L8DC4

L8DBA:
        sbc  #$02
        sta  $9d
        bcs  L8DC1
        dex

L8DC1:
        stx  $9e
        sec

L8DC4:
        pla

L8DC5:
        rts

cmd_set:
        jsr  $e6f8
        jsr  a:$00b7
        bne  L8DF2
        cpx  #$03
        bcs  L8DEF
        cpx  #$01
        bcs  L8DD7
        rts

L8DD7:
        dex
        beq  L8DDC
        ldx  #$03

L8DDC:
        lda  $03b9,x
        sta  $03b0
        lda  $03ba,x
        sta  $03b1
        lda  $03bb,x
        sta  $03b2
        rts

L8DEF:
        jmp  $e199

L8DF2:
        cpx  #$00
        beq  L8DEF
        cpx  #$08
        bcs  L8DEF
        stx  $03b0
        jsr  $debe
        jsr  $e6f8
        cpx  #$00
        beq  L8DEF
        cpx  #$03
        bcs  L8DEF
        stx  $03b1
        ldx  #$00
        stx  $03b2
        jsr  a:$00b7
        beq  L8E21
        jsr  $debe
        jsr  $e6f8
        stx  $03b2

L8E21:
        rts

cmd_take:
        jsr  $dd67
        jsr  $e752
        lda  $50
        sta  $ec
        lda  $51
        sta  $ed
        jsr  $debe
        jsr  $e6f8
        stx  $ee
        ldx  #$00
        sta  $ef
        jsr  $debe
        jsr  $dd67
        jsr  $e752
        lda  $50
        sta  $fa
        lda  $51
        sta  $fb
        jsr  $debe
        jsr  $e6f8
        stx  $fc
        ldx  #$00
        sta  $fd
        jsr  $debe
        jsr  $dd67
        jsr  $e752
        lda  $50
        sta  $fe
        lda  $51
        sta  $ff
        lda  $ec
        ldx  $ed
        jsr  L709C
        sta  $ec
        lda  $fa
        ldx  $fb
        jsr  L709C
        sta  $fa
        lda  $ff
        jsr  select_memory_bank
        sta  $ff
        jsr  L8678
        bit  $c081
        rts
        .byte $08, $ec, $00, $88, $ee, $00, $88, $fa, $00, $88, $fc, $00 ; $8e8a
        .byte $88, $fe, $00                           ; $8e96

cmd_gtp:
        ldy  $8fb3
        lda  $8fb4
        jsr  L84A1
        rts

cmd_treed:
        jsr  L8F91
        lda  #$00
        sta  $95
        lda  #$02
        sta  $96
        lda  #$00
        sta  $8f44
        sta  $78f8
        sta  $78f9

L8EB9:
        lda  $8fb3
        sta  $93
        lda  $8fb4
        sta  $94
        ldy  #$01
        lda  #$00
        jsr  L7863
        bcs  L8F40
        inc  $8fb3
        bne  L8ED4
        inc  $8fb4

L8ED4:
        inc  $95
        bne  L8EDA
        inc  $96

L8EDA:
        ldy  $8f44
        lda  $8fb0
        sta  $3c
        lda  $8fb1
        sta  $3d
        lda  $0200,y
        beq  L8F36
        and  #$7f
        sta  $0200,y
        ldy  $8fb2
        dey

L8EF5:
        cmp  ($3c),y
        beq  L8F0A
        dey
        bpl  L8EF5
        inc  $8f44
        ldy  #$ff
        lda  #$f0
        cmp  $8f44
        beq  L8F0A
        bne  L8EB9

L8F0A:
        iny
        sty  $8f45
        ldy  $8f44
        lda  #$00
        sta  $0200,y
        sta  $0e
        sta  $0d
        lda  #$00
        ldy  #$02
        jsr  $e3ed
        jsr  $e604
        jsr  $da7b
        jsr  a:$00b7
        beq  L8F35
        jsr  $debe
        ldy  $8f45
        jsr  L849F

L8F35:
        rts

L8F36:
        lda  #$05
        cpy  #$00
        beq  L8F40
        ldy  #$fe
        bne  L8F0A

L8F40:
        tax
        jmp  $d412
        .byte $00, $00                                ; $8f44

cmd_tptr:
        jsr  $dd67
        jsr  $e752
        lda  $50
        sta  $8fb3
        lda  $51
        sta  $8fb4
        rts

cmd_twrite:
        lda  #$00
        sta  $78f8
        sta  $78f9
        jsr  $dd7b
        jsr  $e5fd
        tay
        lda  $8fb3
        sta  $93
        lda  $8fb4
        sta  $94
        tya
        clc
        adc  $8fb3
        sta  $8fb3
        bcc  L8F7D
        inc  $8fb4

L8F7D:
        lda  $5e
        sta  $95
        lda  $5f
        sta  $96
        lda  #$00
        jsr  L7854
        bcs  L8F8D
        rts

L8F8D:
        tax
        jmp  $d412

L8F91:
        jsr  $dd7b
        jsr  $e5fd
        sta  $8fb2
        lda  $5e
        sta  $8fb0
        lda  $5f
        sta  $8fb1
        jsr  $debe
        jsr  $dfe3
        sta  $85
        sty  $86
        rts
        .byte $10, $00, $00, $00, $00, $00            ; $8faf

cmd_uim:
        jsr  $e6f8
        txa
        pha
        jsr  $debe
        jsr  $dd7b
        jsr  $e752
        lda  $50
        sta  $26
        lda  $51
        sta  $27
        pla
        jsr  L7E93
        sta  $ec
        sty  $ed
        bit  $c081
        jsr  a:$00b7
        beq  L8FE5
        jsr  $debe
        lda  $ec
        ldy  $ed
        jsr  L84A1

L8FE5:
        rts
; Source spellings end with bit 7 set on the last character.
command_names:
        .byte "BO", 'X' | $80
        .byte "DF", 'T' | $80
        .byte "AF", 'T' | $80
        .byte "PARS", 'E' | $80
        .byte "NOPARS", 'E' | $80
        .byte "GC", 'P' | $80
        .byte "VS", 'P' | $80
        .byte "HS", 'P' | $80
        .byte "TS", 'P' | $80
        .byte "CE", 'L' | $80
        .byte "CE", 'W' | $80
        .byte "SPAC", 'E' | $80
        .byte "C", 'O' | $80
        .byte "H", 'T' | $80
        .byte "V", 'T' | $80
        .byte "DF", 'W' | $80
        .byte "WIN", 'D' | $80
        .byte "IN", 'P' | $80
        .byte "I", 'N' | $80
        .byte "CHIG", 'H' | $80
        .byte "SHIG", 'H' | $80
        .byte "HOO", 'K' | $80
        .byte "UNHOO", 'K' | $80
        .byte "CD", 'N' | $80
        .byte "CLOS", 'E' | $80
        .byte "CS", 'T' | $80
        .byte "DB", 'L' | $80
        .byte "DU", 'N' | $80
        .byte "IMAG", 'E' | $80
        .byte "DP", 'C' | $80
        .byte "RF", 'L' | $80
        .byte "RN", 'H' | $80
        .byte "AP", 'P' | $80
        .byte "OPE", 'N' | $80
        .byte "HUN", 'T' | $80
        .byte "P", 'T' | $80
        .byte "P", 'N' | $80
        .byte "PU", 'T' | $80
        .byte "QF", 'H' | $80
        .byte "SE", 'T' | $80
        .byte "TAK", 'E' | $80
        .byte "GT", 'P' | $80
        .byte "TREE", 'D' | $80
        .byte "TWRIT", 'E' | $80
        .byte "TPT", 'R' | $80
        .byte "UI", 'M' | $80
        .res 2,0
command_vectors:
        .word cmd_box - 1
        .word cmd_dft - 1
        .word cmd_aft - 1
        .word cmd_parse - 1
        .word cmd_noparse - 1
        .word cmd_gcp - 1
        .word cmd_vsp - 1
        .word cmd_hsp - 1
        .word cmd_tsp - 1
        .word cmd_cel - 1
        .word cmd_cew - 1
        .word cmd_space - 1
        .word cmd_co - 1
        .word cmd_ht - 1
        .word cmd_vt - 1
        .word cmd_dfw - 1
        .word cmd_wind - 1
        .word cmd_inp - 1
        .word cmd_in - 1
        .word cmd_chigh - 1
        .word cmd_shigh - 1
        .word cmd_hook - 1
        .word cmd_unhook - 1
        .word cmd_cdn - 1
        .word cmd_close - 1
        .word cmd_cst - 1
        .word cmd_dbl - 1
        .word cmd_dun - 1
        .word cmd_image - 1
        .word cmd_dpc - 1
        .word cmd_rfl - 1
        .word cmd_rnh - 1
        .word cmd_app - 1
        .word cmd_open - 1
        .word cmd_hunt - 1
        .word cmd_pt - 1
        .word cmd_pn - 1
        .word cmd_put - 1
        .word cmd_qfh - 1
        .word cmd_set - 1
        .word cmd_take - 1
        .word cmd_gtp - 1
        .word cmd_treed - 1
        .word cmd_twrite - 1
        .word cmd_tptr - 1
        .word cmd_uim - 1

install_vectors:
        lda  #$0a
        sta  $0350
        lda  #$71
        sta  $0351
        lda  #$4c
        sta  $034f
        sta  $0352
        bit  $c081
        lda  #$10
        sta  $fffc
        lda  #$62
        sta  $fffd
        lda  #$c8
        sta  $0353
        lda  #$66
        sta  $0354
        lda  #$4c
        sta  $0346
        lda  #$80
        sta  $0347
        lda  #$7b
        sta  $0348
        lda  #$4c
        sta  $0a
        lda  #$d1
        sta  $0b
        lda  #$86
        sta  $0c
        rts
; End of the resident code. Stored tail in the sector-rounded $6000 load.
        .res 37, $00                                  ; $912b
        .res 9, $80                                   ; $9150
        .byte $f8, $80, $80                           ; $9159
        .res 116, $00                                 ; $915c
        .byte $80, $80, $80, $80, $80, $f0, $87, $83, $86, $80, $80, $80 ; $91d0
        .res 116, $00                                 ; $91dc
        .byte $80, $d0, $88, $81, $80, $80, $8e, $80, $2a, $81, $80, $80 ; $9250
        .res 38, $00                                  ; $925c
        .byte $40, $01, $03, $66, $2c, $03, $40, $41, $19, $3f, $00, $78 ; $9282
        .byte $19, $63, $58, $46, $0f, $43, $07, $00, $33, $66, $4c, $01 ; $928e
        .byte $60, $63, $4c, $19, $06                 ; $929a
        .res 49, $00                                  ; $929f
        .byte $80, $80, $28, $05, $e0, $8c, $80, $80, $bf, $88, $80, $80 ; $92d0
        .res 36, $00                                  ; $92dc
