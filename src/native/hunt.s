.macro high_text text
.repeat .strlen(text), I
        .byte .strat(text,I) | $80
.endrepeat
.endmacro

; Language-card action routines. The HUNT ampersand handler at $8A9A transfers to this bank.
.setcpu "6502"
.org $dfec

        .res 20, $00                                  ; $dfec

hunt_init_vector:
        jmp  return_to_caller

hunt_play_vector:
        jmp  run_hunt
direction_dx_low:
        .byte $02, $02, $00, $fe, $fe, $fe, $00, $02
direction_dx_high:
        .byte $00, $00, $00, $ff, $ff, $ff, $00, $00
direction_dy_low:
        .byte $00, $ff, $ff, $ff, $00, $01, $01, $01
direction_dy_high:
        .byte $00, $ff, $ff, $ff, $00, $00, $00, $00
actor_offset_x:
        .byte $15, $13, $0d, $00, $fe, $fe, $07, $15
actor_offset_y:
        .byte $00, $00, $00, $00, $ff, $ff, $00, $00
actor_shape_data:
        .byte $0a, $00, $00, $00, $0a, $0f, $13, $0f
        .byte $87, $84, $01, $04, $07, $0a, $0d, $8a
        .byte $00, $01, $00, $02, $00, $01, $02, $06
        .byte $07, $08, $06, $07, $08, $06, $07, $08
        .byte $03, $04, $05, $0c, $0d, $0e, $09, $0a
        .byte $0b, $0c, $0d, $0e, $03, $04, $05, $03
        .byte $04, $05
animal_records:
        .byte $03, $04, $64, $00, $28, $00, $00, $00
        .byte $03, $08, $c8, $00, $c8, $00, $00, $00
        .byte $0b, $04, $a4, $06, $2c, $01, $00, $00
        .byte $03, $04, $78, $00, $1e, $00, $00, $00
        .byte $03, $04, $02, $00, $08, $00, $00, $00
        .byte $03, $04, $03, $00, $04, $00, $00, $00

; A:Y is the low:high address of the resident HUNT argument block.
run_hunt:
        sta  $edef
        sty  $edf0
        jsr  initialize_field
        lda  $03ac
        cmp  #$84
        bne  next_hunt_tick
        lda  $c036
        sta  $e14f
        and  #$7f
        sta  $c036

next_hunt_tick:
        inc  $4e
        bne  LE0B9
        inc  $4f

LE0B9:
        dec  $ee0a
        bne  LE0C1
        jsr  LEB5C

LE0C1:
        dec  $ee0b
        bne  LE0C9
        jsr  LEB7C

LE0C9:
        bit  $edf7
        bpl  LE0D1
        jsr  LE9BA

LE0D1:
        lda  #$00
        sta  $e14e

LE0D6:
        ldx  $e14e
        dec  $ee2d,x
        bne  LE0EF
        lda  $ee0d,x
        bmi  LE0E9
        jsr  LE7A0
        jmp  LE0F9

LE0E9:
        jsr  spawn_animal
        jmp  LE0F9

LE0EF:
        ldx  #$03
        ldy  #$00

LE0F3:
        iny
        bne  LE0F3
        dex
        bne  LE0F3

LE0F9:
        inc  $e14e
        lda  $e14e
        cmp  #$02
        bne  LE0D6
        lda  $edf3
        bne  LE10B
        dec  $edf4

LE10B:
        dec  $edf3
        lda  $edf3
        ora  $edf4
        bne  next_hunt_tick
        jsr  LE295
        lda  $edef
        sta  $3c
        lda  $edf0
        sta  $3d
        ldy  #$00
        lda  $edf1
        sta  ($3c),y
        iny
        lda  $edf2
        sta  ($3c),y
        ldy  #$07
        lda  $edf5
        sta  ($3c),y
        iny
        lda  $edf6
        sta  ($3c),y
        jsr  finish_hunt
        lda  $03ac
        cmp  #$84
        bne  LE14D
        lda  $e14f
        sta  $c036

LE14D:
        rts
        .byte $00, $00                                ; $e14e

spawn_animal:
        stx  $e26c
        ldy  $edfa
        cpy  #$04
        bcs  LE16C
        lda  #$e8
        ldx  #$03
        jsr  LF50A
        pha
        txa
        cmp  $edfc
        pla
        sbc  $edfb
        bcc  LE17A

LE16C:
        lda  #$07
        jsr  LF508
        ora  #$01
        ldx  $e26c
        sta  $ee2d,x
        rts

LE17A:
        lda  #$68
        sta  $ec
        lda  #$e0
        sta  $ed
        lda  $ee31
        jsr  LF508
        tax
        lda  $ee32,x
        ldx  $e26c
        sta  $ee0d,x
        tay
        beq  LE1A3

LE195:
        clc
        lda  #$08
        adc  $ec
        sta  $ec
        bcc  LE1A0
        inc  $ed

LE1A0:
        dey
        bne  LE195

LE1A3:
        ldy  #$00
        lda  ($ec),y
        sta  $ee27,x
        iny
        lda  ($ec),y
        clc
        adc  #$01
        jsr  LF508
        ldx  $e26c
        clc
        adc  $ee27,x
        sta  $ee27,x

LE1BD:
        lda  #$64
        jsr  LF508
        ldx  $e26c
        ldy  #$06
        lsr  a
        bcc  LE1ED
        lda  ($ec),y
        eor  #$ff
        clc
        adc  #$01
        sta  $ee0f,x
        sta  $86
        lda  #$ff
        sta  $ee11,x
        sta  $87
        lda  #$04
        sta  $ee1f,x
        lda  #$00
        sta  $ee21,x
        sta  $ee2b,x
        jmp  LE20A

LE1ED:
        lda  #$18
        sta  $ee0f,x
        sta  $86
        lda  #$01
        sta  $ee11,x
        sta  $87
        lda  #$fc
        sta  $ee1f,x
        lda  #$ff
        sta  $ee21,x
        lda  #$80
        sta  $ee2b,x

LE20A:
        lda  ($ec),y
        sec
        sbc  #$01
        clc
        adc  $ee0f,x
        sta  $ee17,x
        sta  $8a
        lda  $ee11,x
        adc  #$00
        sta  $ee19,x
        sta  $8b
        lda  #$05
        jsr  LF508
        ldx  $e26c
        ldy  #$00
        sec
        sbc  #$02
        bpl  LE232
        dey

LE232:
        sta  $ee23,x
        tya
        sta  $ee25,x
        lda  #$c0
        iny
        sec
        sbc  ($ec),y
        jsr  LF508
        ldx  $e26c
        ldy  #$07
        sta  $ee13,x
        sta  $88
        sec
        sbc  #$01
        clc
        adc  ($ec),y
        sta  $ee1b,x
        sta  $8c
        lda  #$00
        sta  $ee15,x
        sta  $ee1d,x
        sta  $89
        sta  $8d
        jsr  LE382
        bcc  LE26B
        jmp  LE1BD

LE26B:
        rts
        .byte $00                                     ; $e26c

LE26D:
        sec
        lda  $89
        bne  LE294
        lda  $8d
        bne  LE294
        lda  $88
        cmp  #$c0
        bcs  LE294
        lda  $8c
        cmp  #$c0
        bcs  LE294
        lda  $86
        cmp  #$18
        lda  $87
        sbc  #$01
        bcs  LE294
        lda  $8a
        cmp  #$18
        lda  $8b
        sbc  #$01

LE294:
        rts

LE295:
        bit  $edf7
        bpl  LE2A6
        lda  $ee38
        ldx  $ee39
        ldy  $ee3a
        jsr  LE45F

LE2A6:
        rts

LE2A7:
        lda  $edef
        sta  $86
        lda  $edf0
        sta  $87
        ldy  #$06
        lda  ($86),y
        asl  a
        adc  ($86),y
        asl  a
        sta  $e381
        lda  #$04
        jsr  LF508
        clc
        adc  #$04
        sta  $e37c
        lda  #$00
        sta  $edf9
        sta  $89
        sta  $8d
        sta  $eec9

LE2D3:
        lda  #$06
        jsr  LF508
        clc
        adc  $e381
        tax
        lda  $e04a,x
        clc
        adc  #$28
        pha
        jsr  LE51C
        sta  $e37f
        sty  $e380
        pla
        sta  $eec5
        lda  #$18
        sec
        sbc  $e37f
        lsr  a
        ldx  #$00
        jsr  LEF1A
        sta  $e37d
        inc  $e37d
        lda  #$c0
        sec
        sbc  $e380
        sta  $e37e

LE30C:
        lda  $e37d
        jsr  LF508
        ldx  #$0e
        jsr  LEEE1
        sta  $86
        stx  $87
        clc
        adc  $e37f
        sta  $8a
        txa
        adc  #$00
        sta  $8b
        lda  $8a
        bne  LE32C
        dec  $8b

LE32C:
        dec  $8a
        lda  $e37e
        jsr  LF508
        sta  $88
        clc
        adc  $e380
        sta  $8c
        dec  $8c
        jsr  LE39D
        bcs  LE30C
        ldx  $edf9
        lda  $86
        sta  $ee6e,x
        sta  $eec6
        lda  $87
        sta  $ee76,x
        sta  $eec7
        lda  $88
        sta  $ee7e,x
        sta  $eec8
        lda  $8a
        sta  $ee86,x
        lda  $8b
        sta  $ee8e,x
        lda  $8c
        sta  $ee96,x
        jsr  LEDA6
        inc  $edf9
        dec  $e37c
        beq  LE37B
        jmp  LE2D3

LE37B:
        rts
        .res 6, $00                                   ; $e37c

LE382:
        stx  $e39c
        lda  $ee0d,x
        ora  #$80
        sta  $ee0d,x
        jsr  LE39D
        ldx  $e39c
        lda  $ee0d,x
        and  #$7f
        sta  $ee0d,x
        rts
        .byte $00                                     ; $e39c

LE39D:
        ldx  #$07

LE39F:
        lda  $edfd,x
        sta  $93,x
        dex
        bpl  LE39F
        jsr  LE4BB
        bcc  LE3AF
        ldx  #$80
        rts

LE3AF:
        lda  #$00
        sta  $e45e
        sta  $96
        sta  $9a
        lda  $edf9
        beq  LE3F1

LE3BD:
        ldx  $e45e
        lda  $ee6e,x
        sta  $93
        lda  $ee76,x
        sta  $94
        lda  $ee7e,x
        sta  $95
        lda  $ee86,x
        sta  $97
        lda  $ee8e,x
        sta  $98
        lda  $ee96,x
        sta  $99
        jsr  LE4BB
        bcc  LE3E6
        ldx  #$81
        rts

LE3E6:
        inc  $e45e
        lda  $e45e
        cmp  $edf9
        bcc  LE3BD

LE3F1:
        lda  #$00
        sta  $e45e

LE3F6:
        ldx  $e45e
        lda  $ee0d,x
        bmi  LE40A
        jsr  LE740
        jsr  LE4BB
        bcc  LE40A
        ldx  $e45e
        rts

LE40A:
        inc  $e45e
        lda  $e45e
        cmp  #$02
        bcc  LE3F6
        lda  #$00
        sta  $e45e
        lda  $edfa
        beq  LE45C

LE41E:
        ldx  $e45e
        lda  $ee3d,x
        sta  $93
        lda  $ee43,x
        sta  $94
        lda  $ee49,x
        sta  $95
        lda  $ee4f,x
        sta  $96
        lda  $ee55,x
        sta  $97
        lda  $ee5b,x
        sta  $98
        lda  $ee61,x
        sta  $99
        lda  $ee67,x
        sta  $9a
        jsr  LE4BB
        bcc  LE451
        ldx  #$82
        rts

LE451:
        inc  $e45e
        lda  $e45e
        cmp  $edfa
        bcc  LE41E

LE45C:
        clc
        rts
        .byte $00                                     ; $e45e

LE45F:
        sty  $e4a9
        ldy  #$02
        sty  $e4aa
        jsr  LEF1A
        sta  $e4ab
        stx  $e4ac

LE470:
        ldx  $e4a9
        cpx  #$c0
        bcs  LE494
        lda  hgr_row_lo,x
        sta  $93
        lda  hgr_row_hi,x
        ora  $e6
        sta  $94
        ldy  $e4ab
        ldx  $e4ac
        cpy  #$28
        bcs  LE494
        lda  ($93),y
        eor  $e4ad,x
        sta  ($93),y

LE494:
        iny
        cpy  #$28
        bcs  LE4A0
        lda  ($93),y
        eor  $e4b4,x
        sta  ($93),y

LE4A0:
        inc  $e4a9
        dec  $e4aa
        bne  LE470
        rts
        .byte $00, $00, $00, $00, $03, $06, $0c, $18, $30, $60, $40 ; $e4a9
        .res 6, $00                                   ; $e4b4
        .byte $01                                     ; $e4ba

LE4BB:
        lda  $97
        cmp  $86
        lda  $98
        sbc  $87
        bmi  LE4C8
        bvs  LE4F9
        .byte $2c                                     ; $e4c7

LE4C8:
        bvc  LE4F9
        lda  $99
        cmp  $88
        lda  $9a
        sbc  $89
        bmi  LE4D7
        bvs  LE4F9
        .byte $2c                                     ; $e4d6

LE4D7:
        bvc  LE4F9
        lda  $8a
        cmp  $93
        lda  $8b
        sbc  $94
        bmi  LE4E6
        bvs  LE4F9
        .byte $2c                                     ; $e4e5

LE4E6:
        bvc  LE4F9
        lda  $8c
        cmp  $95
        lda  $8d
        sbc  $96
        bmi  LE4F5
        bvs  LE4F9
        .byte $2c                                     ; $e4f4

LE4F5:
        bvc  LE4F9
        sec
        .byte $24                                     ; $e4f8

LE4F9:
        clc
        rts

LE4FB:
        sty  $eec5
        sty  $e51b
        lda  $ee9d,y
        eor  #$80
        sta  $ee9d,y
        jsr  LE537
        lda  #$01
        ldy  $eec5
        jsr  LF052
        lda  $e51b
        sta  $eec5
        rts
        .byte $00                                     ; $e51b

LE51C:
        sta  $eec5
        jsr  LE537
        lda  $eec5
        jsr  LF1FC
        tax
        lda  $e52d,x
        rts
        .byte $00, $07, $0e, $15, $1c                 ; $e52d
        .byte "#*18?"                                 ; $e532

LE537:
        lda  #$80
        sta  $031e
        lda  #$f7
        sta  $031f
        lda  $eec5
        cmp  #$10
        bcc  LE55B
        cmp  #$22
        bcc  LE55C
        sbc  #$21
        sta  $eec5
        lda  #$30
        sta  $031e
        lda  #$d4
        sta  $031f

LE55B:
        rts

LE55C:
        sbc  #$0e
        sta  $eec5
        lda  #$00
        sta  $031e
        lda  #$d0
        sta  $031f
        rts

; Copy inputs from the argument block, initialize actor state and draw the scene.
initialize_field:
        sta  $3c
        sty  $3d
        ldy  #$00
        lda  ($3c),y
        sta  $edf1
        iny
        lda  ($3c),y
        sta  $edf2
        lda  #$04
        sta  $edfb
        lda  #$00
        sta  $edfc
        ldy  #$05
        lda  ($3c),y
        beq  LE593
        lsr  $edfc
        ror  $edfb

LE593:
        ldx  #$00
        stx  $e6f2
        ldy  #$02

LE59A:
        lda  ($3c),y
        beq  LE5A5
        lda  $e6f2
        sta  $ee35,x
        inx

LE5A5:
        inc  $e6f2
        iny
        cpy  #$05
        bne  LE59A
        txa
        clc
        adc  #$03
        sta  $ee31
        ldy  #$06
        lda  ($3c),y
        sta  $ee6d
        lda  $4e
        eor  $4f
        ora  #$01
        sta  $9d
        ldx  #$04

LE5C5:
        lda  $c9,x
        eor  $4e
        sta  $9e,x
        dex
        bpl  LE5C5
        jsr  LF552
        ldx  #$05

LE5D3:
        lda  $031e,x
        sta  $ede9,x
        dex
        bpl  LE5D3
        lda  #$00
        sta  $edf9
        sta  $edfa
        sta  $edf7
        sta  $ee08
        sta  $ee0c
        sta  $edf5
        sta  $edf6
        sta  $ee00
        sta  $ee04
        sta  $edf8
        lda  #$00
        ldx  #$3a
        sta  $032a
        stx  $032b
        jsr  LF15A
        lda  #$00
        sta  $86
        sta  $88
        sta  $87
        sta  $89
        lda  #$17
        sta  $8a
        lda  #$01
        sta  $8b
        lda  #$bf
        sta  $8c
        lda  #$00
        sta  $8d
        jsr  LEF82
        lda  #$08
        jsr  LF508
        sta  $ee05
        lda  #$01
        jsr  LE51C
        sty  $ee03
        sta  $ee01
        lda  #$18
        sec
        sbc  $ee01
        tay
        lda  #$01
        sbc  #$00
        tax
        tya
        jsr  LF50A
        sta  $edfd
        stx  $edfe
        clc
        adc  $ee01
        sta  $ee01
        txa
        adc  #$00
        sta  $ee02
        lda  $ee01
        bne  LE664
        dec  $ee02

LE664:
        dec  $ee01
        lda  #$c0
        sec
        sbc  $ee03
        jsr  LF508
        sta  $edff
        clc
        adc  $ee03
        sta  $ee03
        dec  $ee03
        lda  #$6e
        sta  $93
        lda  #$e0
        sta  $94
        lda  #$00
        sta  $e6f2

LE68A:
        lda  $e6f2
        asl  a
        adc  $e6f2
        clc
        adc  #$10
        jsr  LE51C
        ldx  #$00
        sta  ($93,x)
        tya
        ldy  #$01
        sta  ($93),y
        clc
        lda  #$08
        adc  $93
        sta  $93
        bcc  LE6AB
        inc  $94

LE6AB:
        inc  $e6f2
        lda  $e6f2
        cmp  #$06
        bcc  LE68A
        jsr  LE2A7
        jsr  LEB31
        lda  #$00
        sta  $e6f2

LE6C0:
        lda  #$07
        jsr  LF508
        ora  #$01
        ldx  $e6f2
        sta  $ee2d,x
        lda  #$80
        sta  $ee0d,x
        inc  $e6f2
        inx
        cpx  #$02
        bcc  LE6C0
        lda  #$03
        sta  $ee0a
        lda  #$08
        sta  $ee0b
        lda  #$c4
        sta  $edf3
        lda  #$09
        sta  $edf4
        sta  $c010
        rts
        .byte $00                                     ; $e6f2

LE6F3:
        lda  $edf1
        bne  LE6FB
        dec  $edf2

LE6FB:
        dec  $edf1
        ldx  $ee05
        stx  $ee3c
        sec
        ror  $edf7
        lda  $edfd
        clc
        adc  actor_offset_x,x
        sta  $ee38
        lda  $edfe
        adc  actor_offset_y,x
        sta  $ee39
        lda  $edff
        clc
        adc  actor_shape_data,x
        sta  $ee3a
        lda  $ee00
        adc  #$00
        sta  $ee3b
        ldx  #$00

LE72F:
        lda  $ee0d,x
        bmi  LE738
        sec
        ror  $ee2f,x

LE738:
        inx
        cpx  #$02
        bcc  LE72F
        jmp  LE295

LE740:
        lda  $ee0f,x
        sta  $93
        lda  $ee11,x
        sta  $94
        lda  $ee13,x
        sta  $95
        lda  $ee15,x
        sta  $96
        lda  $ee17,x
        sta  $97
        lda  $ee19,x
        sta  $98
        lda  $ee1b,x
        sta  $99
        lda  $ee1d,x
        sta  $9a
        rts

LE769:
        lda  $ee0d,x
        asl  a
        adc  $ee0d,x
        adc  #$10
        adc  $ee29,x
        sta  $eec5
        tay
        lda  $ee0f,x
        sta  $eec6
        lda  $ee11,x
        sta  $eec7
        lda  $ee13,x
        sta  $eec8
        lda  $ee15,x
        sta  $eec9
        lda  $ee9d,y
        eor  $ee2b,x
        bpl  LE79C
        jsr  LE4FB

LE79C:
        jsr  LEDA6
        rts

LE7A0:
        stx  $e9b6
        lda  $ee27,x
        sta  $ee2d,x
        lda  #$03
        sta  $e9b7
        ldx  $e9b6
        lda  $ee1f,x
        sta  $e9b8
        lda  $ee21,x
        sta  $e9b9
        inc  $ee29,x
        lda  $ee29,x
        cmp  #$03
        bne  LE7CC
        lda  #$00
        sta  $ee29,x

LE7CC:
        lda  $ee0f,x
        clc
        adc  $ee1f,x
        sta  $86
        lda  $ee11,x
        adc  $ee21,x
        sta  $87
        lda  $ee13,x
        clc
        adc  $ee23,x
        sta  $88
        lda  $ee15,x
        adc  $ee25,x
        sta  $89
        lda  $ee17,x
        clc
        adc  $ee1f,x
        sta  $8a
        lda  $ee19,x
        adc  $ee21,x
        sta  $8b
        lda  $ee1b,x
        clc
        adc  $ee23,x
        sta  $8c
        lda  $ee1d,x
        adc  $ee25,x
        sta  $8d
        jsr  LE382
        bcs  LE818
        jmp  LE93A

LE818:
        dec  $e9b7
        bne  LE873
        ldx  $e9b6
        lda  $ee2b,x
        eor  #$80
        sta  $ee2b,x
        lda  $e9b8
        eor  #$ff
        sta  $ee1f,x
        inc  $ee1f,x
        lda  $e9b9
        eor  #$ff
        sta  $ee21,x
        sta  $ee2b,x
        ora  $ee1f,x
        bne  LE859
        lda  $ee2b,x
        bmi  LE84F
        lda  #$04
        sta  $ee1f,x
        bne  LE859

LE84F:
        lda  #$fc
        sta  $ee1f,x
        lda  #$ff
        sta  $ee21,x

LE859:
        lda  #$05
        jsr  LF508
        ldx  $e9b6
        ldy  #$00
        sec
        sbc  #$02
        bpl  LE869
        dey

LE869:
        sta  $ee23,x
        tya
        sta  $ee25,x
        jmp  LE769

LE873:
        lda  $93
        sec
        sbc  $8a
        sta  $93
        bpl  LE881
        eor  #$ff
        clc
        adc  #$01

LE881:
        sta  $94
        lda  $95
        sec
        sbc  $8c
        sta  $95
        bpl  LE891
        eor  #$ff
        clc
        adc  #$01

LE891:
        sta  $96
        lda  $97
        sec
        sbc  $86
        sta  $97
        bpl  LE8A1
        eor  #$ff
        clc
        adc  #$01

LE8A1:
        sta  $98
        lda  $99
        sec
        sbc  $88
        sta  $99
        bpl  LE8B1
        eor  #$ff
        clc
        adc  #$01

LE8B1:
        sta  $9a
        lda  $94
        cmp  $98
        bcc  LE8BD
        lda  $97
        sta  $93

LE8BD:
        lda  $96
        cmp  $9a
        bcc  LE8C7
        lda  $99
        sta  $95

LE8C7:
        ldx  $e9b6
        ldy  #$00
        lda  $93
        bpl  LE8D1
        dey

LE8D1:
        clc
        adc  $ee1f,x
        pha
        eor  $ee1f,x
        bpl  LE8E3
        lda  $ee2b,x
        eor  #$80
        sta  $ee2b,x

LE8E3:
        pla
        sta  $ee1f,x
        tya
        adc  $ee21,x
        sta  $ee21,x
        lda  $ee1f,x
        bmi  LE8FE
        cmp  #$05
        bcc  LE908
        lda  #$04
        sta  $ee1f,x
        bne  LE908

LE8FE:
        lda  #$fc
        cmp  $ee1f,x
        bcc  LE908
        sta  $ee1f,x

LE908:
        ldy  #$00
        lda  $95
        bpl  LE90F
        dey

LE90F:
        clc
        adc  $ee23,x
        sta  $ee23,x
        tya
        adc  $ee25,x
        sta  $ee25,x
        bmi  LE92D
        lda  $ee23,x
        cmp  #$08
        bcc  LE937
        lda  #$07
        sta  $ee23,x
        bne  LE937

LE92D:
        lda  #$f9
        cmp  $ee23,x
        bcs  LE937
        sta  $ee23,x

LE937:
        jmp  LE7CC

LE93A:
        ldx  #$07

LE93C:
        lda  $86,x
        sta  $93,x
        dex
        bpl  LE93C
        ldx  $e9b6
        lda  $ee0f,x
        sta  $ec
        lda  $ee11,x
        sta  $ed
        lda  $ee13,x
        sta  $ee
        lda  $ee15,x
        sta  $ef
        lda  $ee17,x
        sta  $fa
        lda  $ee19,x
        sta  $fb
        lda  $ee1b,x
        sta  $fc
        lda  $ee1d,x
        sta  $fd
        lda  $ee1f,x
        sta  $3c
        lda  $ee23,x
        sta  $3e
        jsr  LED26
        jsr  LEDC8
        bcc  LE988
        ldx  $e9b6
        sec
        ror  $ee0d,x
        rts

LE988:
        ldx  $e9b6
        lda  $93
        sta  $ee0f,x
        lda  $94
        sta  $ee11,x
        lda  $95
        sta  $ee13,x
        lda  $96
        sta  $ee15,x
        lda  $97
        sta  $ee17,x
        lda  $98
        sta  $ee19,x
        lda  $99
        sta  $ee1b,x
        lda  $9a
        sta  $ee1d,x
        jmp  LE769
        .byte $00, $00, $00, $00                      ; $e9b6

LE9BA:
        jsr  LE295
        lda  $ee38
        ldy  $ee39
        ldx  $ee3a
        jsr  LF605
        sta  $ea72
        lda  $ee38
        ldy  $ee39
        ldx  $ee3a
        inx
        jsr  LF605
        ora  $ea72
        sta  $ea72
        bne  LEA44
        ldx  $ee3c
        lda  direction_dx_low,x
        asl  a
        clc
        adc  $ee38
        sta  $ee38
        sta  $86
        lda  $ee39
        adc  direction_dx_high,x
        sta  $ee39
        sta  $87
        lda  direction_dy_low,x
        asl  a
        clc
        adc  $ee3a
        sta  $ee3a
        sta  $88
        lda  $ee3b
        adc  direction_dy_high,x
        sta  $ee3b
        sta  $89
        ldx  $86
        ldy  $87
        inx
        bne  LEA1C
        iny

LEA1C:
        stx  $8a
        sty  $8b
        ldx  $88
        ldy  $89
        inx
        stx  $8c
        sty  $8d
        jsr  LE26D
        bcc  LEA32
        lsr  $edf7
        rts

LEA32:
        lda  $86
        ldx  $87
        sta  $ee38
        stx  $ee39
        ldy  $88
        sty  $ee3a
        jmp  LE45F

LEA44:
        lsr  $edf7
        ldx  $ee38
        ldy  $ee39
        stx  $86
        sty  $87
        inx
        bne  LEA55
        iny

LEA55:
        stx  $8a
        sty  $8b
        ldx  $ee3a
        ldy  $ee3b
        stx  $88
        sty  $89
        inx
        stx  $8c
        sty  $8d
        jsr  LE39D
        txa
        bmi  LEA71
        jsr  LEA73

LEA71:
        rts
        .byte $00                                     ; $ea72

LEA73:
        stx  $eb30
        ldy  $edfa
        lda  $ee0f,x
        sta  $ee3d,y
        sta  $eec6
        lda  $ee11,x
        sta  $ee43,y
        sta  $eec7
        lda  $ee13,x
        sta  $ee49,y
        sta  $eec8
        lda  $ee15,x
        sta  $ee4f,y
        sta  $eec9
        lda  $ee17,x
        sta  $ee55,y
        lda  $ee19,x
        sta  $ee5b,y
        lda  $ee1b,x
        sta  $ee61,y
        lda  $ee1d,x
        sta  $ee67,y
        lda  $ee0d,x
        tay
        lda  #$68
        sta  $93
        lda  #$e0
        sta  $94
        cpy  #$00
        beq  LEAD3

LEAC5:
        clc
        lda  #$08
        adc  $93
        sta  $93
        bcc  LEAD0
        inc  $94

LEAD0:
        dey
        bne  LEAC5

LEAD3:
        ldy  #$04
        lda  ($93),y
        pha
        iny
        lda  ($93),y
        tax
        pla
        clc
        adc  #$01
        bcc  LEAE3
        inx

LEAE3:
        jsr  LF50A
        ldy  #$02
        clc
        adc  ($93),y
        pha
        iny
        txa
        adc  ($93),y
        tax
        pla
        clc
        adc  $edf5
        sta  $edf5
        txa
        adc  $edf6
        sta  $edf6
        ldx  $eb30
        lda  $ee0d,x
        clc
        adc  #$22
        tay
        sty  $eec5
        lda  $ee9d,y
        eor  $ee2b,x
        bpl  LEB18
        jsr  LE4FB

LEB18:
        jsr  LEDA6
        lda  #$04
        jsr  LF508
        ora  #$01
        ldx  $eb30
        sta  $ee2d,x
        sec
        ror  $ee0d,x
        inc  $edfa
        rts
        .byte $00                                     ; $eb30

LEB31:
        ldx  $ee05
        lda  $e03e,x
        tax
        and  #$7f
        ldy  $ee0c
        clc
        adc  $e046,y
        tay
        sty  $eec5
        txa
        eor  $ee9d,y
        bpl  LEB4E
        jsr  LE4FB

LEB4E:
        ldx  #$03

LEB50:
        lda  $edfd,x
        sta  $eec6,x
        dex
        bpl  LEB50
        jmp  LEDA6

LEB5C:
        jsr  LEC21
        lda  $ee06
        beq  LEB76
        lda  $ee05
        clc
        adc  $ee07
        and  #$07
        sta  $ee05
        jsr  LEB31
        dec  $ee06

LEB76:
        lda  #$03
        sta  $ee0a
        rts

LEB7C:
        lda  $ee09
        sta  $ee0b
        lda  $ee08
        bmi  LEB8A
        jmp  LEC0E

LEB8A:
        inc  $ee0c
        lda  $ee0c
        cmp  #$04
        bne  LEB99
        lda  #$00
        sta  $ee0c

LEB99:
        ldx  #$04
        ldy  $ee05

LEB9E:
        lda  $edfd,x
        clc
        adc  direction_dx_low,y
        sta  $86,x
        lda  $edfe,x
        adc  direction_dx_high,y
        sta  $87,x
        dex
        dex
        dex
        dex
        beq  LEB9E
        ldx  #$04

LEBB7:
        lda  $edff,x
        clc
        adc  direction_dy_low,y
        sta  $88,x
        lda  $ee00,x
        adc  direction_dy_high,y
        sta  $89,x
        dex
        dex
        dex
        dex
        beq  LEBB7
        jsr  LE26D
        bcs  LEC0E
        jsr  LE3AF
        bcs  LEC0E
        ldx  #$03

LEBDA:
        lda  $edfd,x
        sta  $ec,x
        lda  $86,x
        sta  $93,x
        sta  $edfd,x
        dex
        bpl  LEBDA
        ldx  #$03

LEBEB:
        lda  $ee01,x
        sta  $fa,x
        lda  $8a,x
        sta  $97,x
        sta  $ee01,x
        dex
        bpl  LEBEB
        ldx  $ee05
        lda  direction_dx_low,x
        sta  $3c
        lda  direction_dy_low,x
        sta  $3e
        jsr  LED26
        jsr  LEB31
        rts

LEC0E:
        lda  #$00
        sta  $ee0c
        sta  $ee08
        lda  #$08
        sta  $ee09
        sta  $ee0b
        jmp  LEB31

LEC21:
        lda  $c000
        bpl  LEC97
        sta  $c010
        and  #$7f
        cmp  #$7b
        bcs  LEC35
        cmp  #$61
        bcc  LEC35
        sbc  #$20

LEC35:
        cmp  #$1b
        bne  LEC68
        ror  $edf8
        bit  $edf8
        bvc  LEC97
        jsr  finish_hunt
        lda  #$8d
        sta  $0200
        lda  #$81
        sta  $0201
        lda  #$c0
        sta  $0202
        lda  #$03
        sta  $3c
        lda  #$02
        sta  $3d
        ldy  #$14

LEC5D:
        lda  leave_to_basic,y
        sta  ($3c),y
        dey
        bpl  LEC5D
        jmp  $0200

LEC68:
        lsr  $edf8
        cmp  #$20
        bne  LEC7F
        bit  $edf7
        bmi  LEC97
        lda  $edf1
        ora  $edf2
        beq  LEC97
        jmp  LE6F3

LEC7F:
        cmp  #$0d
        bne  LEC98
        lda  $ee08
        eor  #$80
        sta  $ee08
        bmi  LEC97
        lda  #$00
        sta  $ee0c
        lda  #$08
        sta  $ee09

LEC97:
        rts

LEC98:
        cmp  #$08
        beq  LECA0
        cmp  #$0b
        bne  LECA9

LECA0:
        lda  #$01
        sta  $ee06
        sta  $ee07
        rts

LECA9:
        cmp  #$15
        beq  LECB1
        cmp  #$0a
        bne  LECBC

LECB1:
        lda  #$01
        sta  $ee06
        lda  #$ff
        sta  $ee07
        rts

LECBC:
        cmp  #$10
        bne  LECC8

LECC0:
        lda  $c000
        bpl  LECC0
        jmp  LEC21

LECC8:
        ldx  #$07

LECCA:
        cmp  $ed1e,x
        beq  LECD3
        dex
        bpl  LECCA
        rts

LECD3:
        txa
        ldx  #$01
        sec
        sbc  $ee05
        beq  LED02
        bpl  LECE5
        eor  #$ff
        clc
        adc  #$01
        ldx  #$ff

LECE5:
        sta  $ee06
        stx  $ee07
        cmp  #$05
        bcc  LED01
        lda  #$08
        sec
        sbc  $ee06
        sta  $ee06
        txa
        eor  #$ff
        clc
        adc  #$01
        sta  $ee07

LED01:
        rts

LED02:
        sta  $ee06
        sta  $ee07
        bit  $ee08
        bpl  LED1D
        dec  $ee09
        dec  $ee09
        lda  #$04
        cmp  $ee09
        bcc  LED1D
        sta  $ee09

LED1D:
        rts
        .byte ";POIK,./"                              ; $ed1e

LED26:
        lda  $93
        sta  $fe
        lda  $94
        sta  $ff
        jsr  LE295
        lda  $fe
        sta  $93
        lda  $ff
        sta  $94
        lda  #$02
        sta  $eda5

LED3E:
        ldx  #$03

LED40:
        lda  $ec,x
        sta  $86,x
        dex
        bpl  LED40
        ldx  #$03

LED49:
        lda  $fa,x
        sta  $8a,x
        dex
        bpl  LED49
        ldx  $eda5
        lda  $3c,x
        beq  LED91
        bmi  LED64
        lda  $93,x
        sta  $8a,x
        lda  $94,x
        sta  $8b,x
        jmp  LED6C

LED64:
        lda  $97,x
        sta  $86,x
        lda  $98,x
        sta  $87,x

LED6C:
        lda  #$bf
        cmp  $88
        lda  #$00
        sbc  $89
        bmi  LED79
        bvs  LED91
        .byte $2c                                     ; $ed78

LED79:
        bvc  LED91
        lda  $8c
        cmp  #$bf
        lda  $8d
        sbc  #$00
        bmi  LED88
        bvs  LED8E
        .byte $2c                                     ; $ed87

LED88:
        bvc  LED8E
        lda  #$bf
        sta  $8c

LED8E:
        jsr  LEF82

LED91:
        dec  $eda5
        dec  $eda5
        beq  LED3E
        jsr  LE295
        lda  $fe
        sta  $93
        lda  $ff
        sta  $94
        rts
        .byte $00                                     ; $eda5

LEDA6:
        inc  $4e
        bne  LEDAC
        inc  $4f

LEDAC:
        jsr  LE537
        jsr  LE295
        lda  #$c5
        ldy  #$ee
        jsr  LEF4C
        jmp  LE295

finish_hunt:
        ldx  #$05

LEDBE:
        lda  $ede9,x
        sta  $031e,x
        dex
        bpl  LEDBE
        rts

LEDC8:
        sec
        lda  $98
        bmi  LEDE8
        lda  $9a
        bmi  LEDE8
        lda  $96
        bmi  LEDDB
        lda  $95
        cmp  #$c0
        bcs  LEDE8

LEDDB:
        clc
        lda  $94
        bmi  LEDE8
        lda  $93
        cmp  #$18
        lda  $94
        sbc  #$01

LEDE8:
        rts
        .res 32, $00                                  ; $ede9
        .byte $01                                     ; $ee09
        .res 40, $00                                  ; $ee0a
        .byte $03, $04, $05                           ; $ee32
        .res 149, $00                                 ; $ee35

leave_to_basic:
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

LEEE1:
        ldy  #$00
        sta  $ef16
        stx  $ef17
        lda  #$00
        sta  $ef19
        ldx  #$08

LEEF0:
        asl  a
        rol  $ef19
        asl  $ef17
        bcc  LEF02
        clc
        adc  $ef16
        bcc  LEF02
        inc  $ef19

LEF02:
        dex
        bne  LEEF0
        sta  $ef18
        tya
        clc
        adc  $ef18
        bcc  LEF12
        inc  $ef19

LEF12:
        ldy  $ef19
        rts
        .byte $00, $00, $00, $00                      ; $ef16

LEF1A:
        cpx  #$00
        beq  LEF23
        sec
        sbc  #$e0
        ldx  #$20

LEF23:
        stx  $ef44
        ldx  #$00
        stx  $ef45
        ldx  #$05

LEF2D:
        cmp  $ef46,x
        bcc  LEF35
        sbc  $ef46,x

LEF35:
        rol  $ef45
        dex
        bpl  LEF2D
        tax
        clc
        lda  $ef44
        adc  $ef45
        rts
        .byte $00, $00, $07, $0e, $1c, $38, $70, $e0  ; $ef44

LEF4C:
        sta  $8e
        sty  $8f
        ldy  #$04

LEF52:
        lda  ($8e),y
        sta  a:$00eb,y
        dey
        bne  LEF52
        lda  #$00
        sta  $26
        sta  $27
        ldy  #$00
        lda  ($8e),y
        jsr  LF1FC
        sta  $3c
        sty  $3d
        php
        pla
        sta  $40
        lda  $ec
        ldx  $ed
        jsr  LF5DC
        sta  $ec
        stx  $ed
        lda  $3c
        ldy  $3d
        jsr  LF2B1
        rts

LEF82:
        jsr  LEFF8
        bcs  LEFE9
        lda  $86
        ldx  $87
        jsr  LEF1A
        sta  $86
        lda  $efea,x
        sta  $87
        lda  $8a
        ldx  $8b
        jsr  LEF1A
        sta  $8a
        lda  $eff1,x
        sta  $8b
        lda  $8c
        sec
        sbc  $88
        sta  $89
        inc  $89

LEFAC:
        ldx  $88
        lda  hgr_row_lo,x
        sta  $8c
        lda  hgr_row_hi,x
        ora  $e6
        sta  $8d
        ldy  $86
        lda  ($8c),y
        and  $87
        cpy  $8a
        bne  LEFD0
        sta  $efcc
        lda  ($8c),y
        and  $8b
        ora  #$00
        jmp  LEFE0

LEFD0:
        sta  ($8c),y
        lda  #$00
        .byte $2c                                     ; $efd4

LEFD5:
        sta  ($8c),y
        iny
        cpy  $8a
        bcc  LEFD5
        lda  ($8c),y
        and  $8b

LEFE0:
        sta  ($8c),y
        inc  $88
        dec  $89
        bne  LEFAC
        clc

LEFE9:
        rts
        .byte $00, $81, $83, $87, $8f, $9f            ; $efea
        high_text "?~|xp`@"                           ; $eff0
        .byte $00                                     ; $eff7

LEFF8:
        lda  $8b
        bmi  LF050
        lda  $8d
        bmi  LF050
        lda  #$bf
        cmp  $88
        lda  #$00
        sbc  $89
        bmi  LF00D
        bvs  LF050
        .byte $2c                                     ; $f00c

LF00D:
        bvc  LF050
        lda  #$17
        cmp  $86
        lda  #$01
        sbc  $87
        bmi  LF01C
        bvs  LF050
        .byte $2c                                     ; $f01b

LF01C:
        bvc  LF050
        lda  #$00
        bit  $87
        bpl  LF028
        sta  $86
        sta  $87

LF028:
        bit  $89
        bpl  LF02E
        sta  $88

LF02E:
        lda  $8a
        cmp  #$18
        lda  $8b
        sbc  #$01
        bcc  LF040
        lda  #$17
        sta  $8a
        lda  #$01
        sta  $8b

LF040:
        lda  $8c
        cmp  #$c0
        lda  $8d
        sbc  #$00
        bcc  LF04E
        lda  #$bf
        sta  $8c

LF04E:
        clc
        rts

LF050:
        sec
        rts

LF052:
        lsr  a
        ror  $f156
        lsr  a
        ror  $f157
        tya
        jsr  LF1FC
        sta  $f158
        sty  $f159
        lda  $fe
        sta  $30
        lda  $ff
        sta  $31
        bit  $f156
        bpl  LF074
        jsr  LF07D

LF074:
        bit  $f157
        bpl  LF07C
        jsr  LF0F1

LF07C:
        rts

LF07D:
        lda  $30
        sta  $f0ae
        sta  $f0b2
        sta  $f0b8
        sta  $f0bf
        lda  $31
        sta  $f0af
        sta  $f0b3
        sta  $f0b9
        sta  $f0c0
        lda  $f159
        sta  $86
        ldy  $f158
        dey
        tya
        lsr  a
        sta  $f0f0

LF0A7:
        ldy  $f158
        ldx  #$00
        dey

LF0AD:
        lda  $ffff,x
        pha
        lda  $ffff,y
        jsr  LF139
        sta  $ffff,x
        pla
        jsr  LF139
        sta  $ffff,y
        dey
        inx
        cpx  $f0f0
        bcc  LF0AD
        beq  LF0AD
        lda  $f0ae
        clc
        adc  $f158
        sta  $f0ae
        sta  $f0b2
        sta  $f0b8
        sta  $f0bf
        bcc  LF0EB
        inc  $f0af
        inc  $f0b3
        inc  $f0b9
        inc  $f0c0

LF0EB:
        dec  $86
        bne  LF0A7
        rts
        .byte $00                                     ; $f0f0

LF0F1:
        lda  $f159
        lsr  a
        sta  $86
        lda  $f158
        ldx  $f159
        dex
        jsr  LEEE1
        clc
        adc  $30
        sta  $9b
        tya
        adc  $31
        sta  $9c

LF10B:
        ldy  $f158
        dey

LF10F:
        lda  ($30),y
        tax
        lda  ($9b),y
        sta  ($30),y
        txa
        sta  ($9b),y
        dey
        bpl  LF10F
        sec
        lda  $9b
        sbc  $f158
        sta  $9b
        bcs  LF128
        dec  $9c

LF128:
        clc
        lda  $f158
        adc  $30
        sta  $30
        bcc  LF134
        inc  $31

LF134:
        dec  $86
        bne  LF10B
        rts

LF139:
        stx  $f154
        pha
        ldx  #$08

LF13F:
        rol  a
        ror  $f155
        dex
        bne  LF13F
        clc
        ror  $f155
        pla
        and  #$80
        ora  $f155
        ldx  $f154
        rts
        .res 6, $00                                   ; $f154

LF15A:
        sta  $f1da
        stx  $f1db
        ldx  #$1f

LF162:
        lda  $50,x
        sta  $f1dc,x
        dex
        bpl  LF162
        ldx  #$00

LF16C:
        lda  $f1da
        sta  $50,x
        lda  $f1db
        sta  $51,x
        clc
        lda  $f1da
        adc  #$80
        sta  $60,x
        lda  $f1db
        adc  #$00
        sta  $61,x
        inc  $f1db
        inx
        inx
        cpx  #$0c
        bcc  LF16C
        lda  #$00
        sta  $f1d9

LF193:
        lda  $f1d9
        sta  $f1da
        lda  #$00
        sta  $f1db
        ldx  #$00
        ldy  #$05

LF1A2:
        asl  $f1da
        asl  $f1da
        rol  $f1db
        lsr  $f1da
        lda  $f1da
        sta  ($50,x)
        lda  $f1db
        sta  ($60,x)
        inc  $50,x
        bne  LF1BE
        inc  $51,x

LF1BE:
        inc  $60,x
        bne  LF1C4
        inc  $61,x

LF1C4:
        inx
        inx
        dey
        bpl  LF1A2
        inc  $f1d9
        bpl  LF193
        ldx  #$1f

LF1D0:
        lda  $f1dc,x
        sta  $50,x
        dex
        bpl  LF1D0
        rts
        .res 35, $00                                  ; $f1d9

LF1FC:
        asl  a
        sta  $f213
        lda  $031e
        sta  $fe
        lda  $031f
        jsr  LF244
        sta  $ff
        ldy  #$01
        lda  ($fe),y
        sec
        adc  #$ff
        tay
        lda  ($fe),y
        sta  $f243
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
        bcc  LF23E
        inc  $ff

LF23E:
        txa
        bit  $f243
        rts
        .byte $00                                     ; $f243

LF244:
        cmp  #$c0
        bcs  LF24A
        bcc  LF25F

LF24A:
        cmp  #$d0
        bcs  LF259
        bit  $c08b
        bit  $c08b
        clc
        adc  #$10
        bcc  LF25F

LF259:
        bit  $c083
        bit  $c083

LF25F:
        rts

LF260:
        sta  $f2ad
        lda  $fe
        sta  $f290
        lda  $ff
        sta  $f291
        lda  $93
        sta  $f297
        sta  $f2a1
        ldx  $ee

LF277:
        cpx  #$c0
        bcs  LF29A
        lda  hgr_row_lo,x
        sta  $26
        lda  hgr_row_hi,x
        ora  $e6
        sta  $27
        ldx  #$00
        ldy  $ec

LF28B:
        cpy  #$28
        bcs  LF294
        lda  $ffff,x
        sta  ($26),y

LF294:
        iny
        inx
        cpx  #$ff
        bne  LF28B

LF29A:
        inc  $ee
        clc
        lda  $f290
        adc  #$ff
        sta  $f290
        bcc  LF2AA
        inc  $f291

LF2AA:
        ldx  $ee
        cpx  #$ff
        bne  LF277
        rts

LF2B1:
        sta  $93
        sta  $f338
        sta  $f34d
        sta  $f377
        tya
        clc
        adc  $ee
        ldx  $ed
        beq  LF260
        sta  $f35c
        lda  $fe
        sta  $f319
        lda  $ff
        sta  $f31a
        lda  $f381,x
        sta  $f311
        ora  #$80
        sta  $f344
        jsr  LF63F
        sta  $f325
        sta  $f366
        sty  $f326
        sty  $f367
        jsr  LF64C
        sta  $f32e
        sta  $f36d
        sty  $f32f
        sty  $f36e
        ldx  $ee

LF2FC:
        cpx  #$c0
        bcs  LF349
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

LF318:
        lda  $ffff,x
        bpl  LF360
        and  #$7f
        tax
        cpy  #$28
        bcs  LF32D
        lda  $ffff,x
        ora  $5e
        ora  #$80
        sta  ($26),y

LF32D:
        lda  $ffff,x
        sta  $5e
        iny
        inc  $96
        ldx  $96
        cpx  #$ff
        bne  LF318
        cpy  #$28
        bcs  LF349
        ora  #$80

LF341:
        eor  ($26),y
        and  #$ff
        eor  ($26),y
        sta  ($26),y

LF349:
        inc  $ee
        clc
        lda  #$ff
        adc  $f319
        sta  $f319
        bcc  LF359
        inc  $f31a

LF359:
        ldx  $ee
        cpx  #$ff
        bne  LF2FC
        rts

LF360:
        tax
        cpy  #$28
        bcs  LF36C
        lda  $ffff,x
        ora  $5e
        sta  ($26),y

LF36C:
        lda  $ffff,x
        sta  $5e
        iny
        inc  $96
        ldx  $96
        cpx  #$ff
        bne  LF318
        cpy  #$28
        bcs  LF349
        jmp  LF341
        .byte $00, $01, $03, $07, $0f, $1f, $3f       ; $f381
        .include "../assets/hgr-rows.inc"

LF508:
        ldx  #$00

LF50A:
        sta  $40
        stx  $41
        sec
        lda  $40
        ora  $41
        beq  LF551
        jsr  LF56E
        lda  $f5cf
        sta  $44
        lda  $f5d0
        sta  $45
        lda  #$00
        sta  $42
        sta  $43
        ldx  #$0f

LF52A:
        asl  $44
        rol  $45
        rol  $42
        rol  $43
        lda  $42
        cmp  $40
        lda  $43
        sbc  $41
        bcc  LF549
        sec
        lda  $42
        sbc  $40
        sta  $42
        lda  $43
        sbc  $41
        sta  $43

LF549:
        dex
        bpl  LF52A
        lda  $42
        ldx  $43
        clc

LF551:
        rts

LF552:
        lda  $9d
        beq  LF56D
        ldx  #$05

LF558:
        lda  $9d,x
        sta  $f5cf,x
        dex
        bpl  LF558
        lda  $f5cf
        ora  #$01
        sta  $f5cf
        lda  #$01
        sta  $f5db

LF56D:
        rts

LF56E:
        lda  $f5db
        bne  LF58A
        ldx  #$05

LF575:
        lda  $c9,x
        sta  $f5cf,x
        dex
        bpl  LF575
        lda  $f5cf
        ora  #$01
        sta  $f5cf
        lda  #$01
        sta  $f5db

LF58A:
        ldx  #$05

LF58C:
        lda  $f5cf,x
        sta  $f5d5,x
        dex
        bpl  LF58C
        ldy  #$19

LF597:
        jsr  LF5C5
        dey
        bpl  LF597
        jsr  LF5AA
        jsr  LF5C5
        jsr  LF5AA
        jsr  LF5BA
        rts

LF5AA:
        ldx  #$05
        clc

LF5AD:
        lda  $f5cf,x
        adc  $f5d5,x
        sta  $f5cf,x
        dex
        bpl  LF5AD
        rts

LF5BA:
        ldx  #$05

LF5BC:
        inc  $f5cf,x
        bne  LF5C4
        dex
        bpl  LF5BC

LF5C4:
        rts

LF5C5:
        ldx  #$05
        clc

LF5C8:
        rol  $f5cf,x
        dex
        bpl  LF5C8
        rts
        .res 13, $00                                  ; $f5cf

LF5DC:
        cpx  #$00
        clc
        bpl  LF5EE
        eor  #$ff
        tay
        txa
        eor  #$ff
        tax
        iny
        bne  LF5EC
        inx

LF5EC:
        tya
        sec

LF5EE:
        php
        jsr  LEF1A
        plp
        bcc  LF604
        eor  #$ff
        tay
        txa
        eor  #$07
        cmp  #$07
        bcc  LF602
        lda  #$00
        iny

LF602:
        tax
        tya

LF604:
        rts

LF605:
        sta  $95
        sty  $96
        lda  hgr_row_lo,x
        sta  $93
        lda  hgr_row_hi,x
        ora  a:$00e6
        sta  $94
        lda  $95
        ldx  $96
        jsr  LEF1A
        tay
        lda  ($93),y
        cpx  #$00
        beq  LF634
        cpx  #$06
        beq  LF62E

LF628:
        lsr  a
        dex
        bne  LF628
        beq  LF634

LF62E:
        asl  a
        asl  a
        iny
        lda  ($93),y
        rol  a

LF634:
        and  #$03
        tay
        lda  $f63b,y
        rts
        .byte $00, $02, $01, $03                      ; $f63b

LF63F:
        txa
        sec
        sbc  #$01
        clc
        adc  $032b
        tay
        lda  $032a
        rts

LF64C:
        jsr  LF63F
        clc
        adc  #$80
        bcc  LF655
        iny

LF655:
        rts

return_to_caller:
        rts
