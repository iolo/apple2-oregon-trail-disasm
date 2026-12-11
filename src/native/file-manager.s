.macro high_text text
.repeat .strlen(text), I
        .byte .strat(text,I) | $80
.endrepeat
.endmacro

; Staged at $6000 before relocation to $AD00. Handles DOS files for the game loader.
.setcpu "6502"
.org $ad00

rwts_vector = $b7d2
clear_sector_buffer = $b7df

        .byte $d3, $ac, $4c, $b7                      ; $ad00

close_file_buffer:
        jsr  LADAB
        bne  LAD0E
        lda  #$00
        sta  $ae09

LAD0E:
        ldy  #$00
        tya
        sta  ($40),y
        jsr  LAD55
        lda  #$02
        sta  $b74c
        jmp  LAD39

LAD1E:
        jsr  first_file_buffer
        bne  LAD28

LAD23:
        jsr  next_file_buffer
        beq  LAD38

LAD28:
        jsr  LADAB
        beq  LAD23
        jsr  LADA6
        beq  LAD23
        jsr  close_file_buffer
        jmp  LAD1E

LAD38:
        rts

LAD39:
        jsr  LAE4D
        bcc  LAD54
        lda  $b756
        cmp  #$05
        beq  LAD48
        jmp  LB792

LAD48:
        jmp  LB7A3
        .byte $ea, $ea                                ; $ad4b

LAD4D:
        nop
        nop
        ldx  #$00
        stx  $b754

LAD54:
        rts

LAD55:
        ldy  #$1e

LAD57:
        lda  ($40),y
        sta  $b5e4,y
        iny
        cpy  #$26
        bne  LAD57
        rts

find_file_buffer:
        lda  #$00
        sta  $45
        jsr  first_file_buffer
        jmp  LAD71

LAD6C:
        jsr  next_file_buffer
        beq  LAD8E

LAD71:
        jsr  LADA6
        bne  LAD80
        lda  $40
        sta  $44
        lda  $41
        sta  $45
        bne  LAD6C

LAD80:
        ldy  #$1d

LAD82:
        lda  ($40),y
        cmp  $adcd,y
        bne  LAD6C
        dey
        bpl  LAD82
        clc
        rts

LAD8E:
        sec
        rts

first_file_buffer:
        lda  #$d3
        ldx  #$ac
        bne  LADA0

next_file_buffer:
        ldy  #$25
        lda  ($40),y
        beq  LADA5
        tax
        dey
        lda  ($40),y

LADA0:
        stx  $41
        sta  $40
        txa

LADA5:
        rts

LADA6:
        ldy  #$00
        lda  ($40),y
        rts

LADAB:
        lda  $ae09
        beq  LADBE
        lda  $ae0a
        cmp  $40
        bne  LADBF
        lda  $ae0b
        cmp  $41
        beq  LADBF

LADBE:
        dex

LADBF:
        rts
        eor  $b753
        beq  LADCA
        and  #$7f
        beq  LADCA
        .byte $00                                     ; $adc9

LADCA:
        rts
        .byte $00, $0b                                ; $adcb
        high_text "HELLO                                                       " ; $adcd
        .byte $00, $00, $00, $f6, $b3, $f6, $b4, $33, $b7, $68, $ae, $38 ; $ae09
        .byte $af, $6c, $af, $84, $af, $1f, $b0, $1f, $b0, $1f, $b0, $1f ; $ae15
        .byte $b0, $1f, $b0, $06, $b0, $46, $b0, $0c, $b0, $33, $b7, $33 ; $ae21
        .byte $b7, $9e, $af, $aa, $af, $9b, $af, $a7, $af, $33, $b7, $33 ; $ae2d
        high_text "7R/^/O/[/"                         ; $ae39
        .byte $33, $b7                                ; $ae42

file_manager_entry:
        cpx  #$00
        beq  LAE4A
        ldx  #$02

LAE4A:
        stx  $adcb

LAE4D:
        tsx
        stx  $b3ea
        jsr  LB023
        lda  $b74c
        cmp  #$0d
        bcs  LAE66
        asl  a
        tax
        lda  $ae11,x
        pha
        lda  $ae10,x
        pha
        rts

LAE66:
        jmp  LB718

dos_open:
        jsr  LAE6F
        jmp  dos_finish

LAE6F:
        jsr  LAF0F
        lda  #$01
        sta  $b774
        ldx  $b74f
        lda  $b74e
        bne  LAE84
        cpx  #$00
        bne  LAE84
        inx

LAE84:
        sta  $b779
        stx  $b77a
        jsr  LB2EC
        bcc  LAED9
        lda  $adcb
        beq  LAE97
        jmp  LB728

LAE97:
        lda  #$00
        sta  $b523,x
        lda  #$01
        sta  $b522,x
        stx  $b3eb
        jsr  LB367
        ldx  $b3eb
        sta  $b502,x
        sta  $b763
        sta  $b765
        lda  $b782
        sta  $b501,x
        sta  $b762
        sta  $b764
        lda  $b753
        sta  $b503,x
        jsr  LB15C
        jsr  LB04C
        jsr  clear_sector_buffer
        jsr  LB07A
        ldx  $b3eb
        lda  #$06
        sta  $b756

LAED9:
        lda  $b501,x
        sta  $b762
        lda  $b502,x
        sta  $b763
        lda  $b503,x
        sta  $b753
        sta  $b787
        lda  $b522,x
        sta  $b77f
        lda  $b523,x
        sta  $b780
        stx  $b76a
        lda  #$ff
        sta  $b771
        sta  $b772
        lda  $b41d
        sta  $b76b
        clc
        jmp  LB08B

LAF0F:
        lda  #$00
        tax

LAF12:
        sta  $b762,x
        inx
        cpx  #$2d
        bne  LAF12
        lda  $b750
        eor  #$ff
        sta  $b78a
        lda  $b751
        sta  $b789
        lda  $b752
        asl  a
        asl  a
        asl  a
        asl  a
        tax
        stx  $b788
        lda  #$11
        sta  $b78b
        rts

dos_close:
        jsr  LB05D
        jsr  LB074
        jsr  LB678
        lda  #$02
        and  $b766
        beq  LAF6A
        jsr  LB11C
        lda  #$00
        clc

LAF4F:
        jsr  LB136
        sec
        dec  $b769
        bne  LAF4F
        ldx  $b76a
        lda  $b77f
        sta  $b522,x
        lda  $b780
        sta  $b523,x
        jsr  LB15C

LAF6A:
        jmp  dos_finish

dos_read:
        lda  $b74d
        cmp  #$05
        bcs  LAF7F
        asl  a
        tax
        lda  $ae2d,x
        pha
        lda  $ae2c,x
        pha
        rts

LAF7F:
        jmp  LB71C

LAF82:
        jmp  LB730

dos_write:
        lda  $b787
        bmi  LAF82
        lda  $b74d
        cmp  #$05
        bcs  LAF7F
        asl  a
        tax
        lda  $ae39,x
        pha
        lda  $ae38,x
        pha
        rts
        jsr  LB6B5
        jsr  LAFBD
        sta  $b754
        jmp  dos_finish
        jsr  LB6B5

LAFAB:
        jsr  LB2D8
        jsr  LAFBD
        pha
        jsr  LB2C5
        ldy  #$00
        pla
        sta  ($42),y
        jmp  LAFAB

LAFBD:
        jsr  LB1D9
        bcs  LAFCD
        lda  ($42),y
        pha
        jsr  LB27E
        jsr  LB2B7
        pla
        rts

LAFCD:
        jmp  LB724
        jsr  LB6B5
        lda  $b754
        jsr  LAFEF
        jmp  dos_finish
        jsr  LB6B5

LAFDF:
        jsr  LB2C5
        ldy  #$00
        lda  ($42),y
        jsr  LAFEF
        jsr  LB2D8
        jmp  LAFDF

LAFEF:
        pha
        jsr  LB1D9
        pla
        sta  ($42),y
        lda  #$40
        ora  $b766
        sta  $b766
        jsr  LB27E
        jmp  LB2B7

LB004:
        jmp  dos_finish

dos_position:
        jsr  LB6B5
        jmp  dos_finish

dos_verify:
        jsr  LAE6F

LB010:
        jsr  LB1D9
        bcs  LB004
        inc  $b775
        bne  LB010
        inc  $b776
        jmp  LB010

dos_delete:
        jmp  LB718

LB023:
        jsr  LB048
        ldy  #$00
        sty  $b756

LB02B:
        lda  ($42),y
        sta  $b762,y
        iny
        cpy  #$2d
        bne  LB02B
        clc
        rts

LB037:
        jsr  LB048
        ldy  #$00

LB03C:
        lda  $b762,y
        sta  ($42),y
        iny
        cpy  #$2d
        bne  LB03C
        rts

dos_initialize:
        rts

LB048:
        ldx  #$00
        beq  LB052

LB04C:
        ldx  #$02
        bne  LB052

LB050:
        ldx  #$04

LB052:
        lda  $b758,x
        sta  $42
        lda  $b759,x
        sta  $43
        rts

LB05D:
        bit  $b766
        bvs  LB063
        rts

LB063:
        jsr  LB109
        lda  #$02
        jsr  LB177
        lda  #$bf
        and  $b766
        sta  $b766
        rts

LB074:
        lda  $b766
        bmi  LB07A
        rts

LB07A:
        jsr  LB65D
        lda  #$02
        jsr  LB177
        lda  #$7f
        and  $b766
        sta  $b766
        rts

LB08B:
        php
        jsr  LB074
        jsr  LB65D
        jsr  LB04C
        plp
        bcs  LB0A1
        ldx  $b762
        ldy  $b763
        jmp  LB0E2

LB0A1:
        ldy  #$01
        lda  ($42),y
        beq  LB0AF
        tax
        iny
        lda  ($42),y
        tay
        jmp  LB0E2

LB0AF:
        lda  $b74c
        cmp  #$04
        beq  LB0B8
        sec
        rts

LB0B8:
        jsr  LB367
        ldy  #$02
        sta  ($42),y
        pha
        dey
        lda  $b782
        sta  ($42),y
        pha
        jsr  LB07A
        jsr  clear_sector_buffer
        ldy  #$05
        lda  $b76f
        sta  ($42),y
        iny
        lda  $b770
        sta  ($42),y
        pla
        tax
        pla
        tay
        lda  #$02
        bne  LB0E4

LB0E2:
        lda  #$01

LB0E4:
        stx  $b764
        sty  $b765
        jsr  LB177
        ldy  #$05
        lda  ($42),y
        sta  $b76d
        clc
        adc  $b76b
        sta  $b76f
        iny
        lda  ($42),y
        sta  $b76e
        adc  $b76c
        sta  $b770
        clc
        rts

LB109:
        ldy  $b75c
        lda  $b75d
        sty  $b7f0
        sta  $b7f1
        ldx  $b767
        ldy  $b768
        rts

LB11C:
        lda  #$01
        bne  LB122

LB120:
        lda  #$02

LB122:
        ldy  $ae0c
        sty  $b7f0
        ldy  $ae0d
        sty  $b7f1
        ldx  $b78b
        ldy  #$00
        jmp  LB177

LB136:
        php
        jsr  LB16A
        plp
        bcs  LB145
        ldy  $b3f8
        ldx  $b3f7
        bne  LB14F

LB145:
        ldx  $b4f7
        bne  LB14C
        sec
        rts

LB14C:
        ldy  $b4f8

LB14F:
        stx  $b3e6
        sty  $b3e7
        lda  #$01
        jsr  LB177
        clc
        rts

LB15C:
        jsr  LB16A
        ldx  $b3e6
        ldy  $b3e7
        lda  #$02
        jmp  LB177

LB16A:
        lda  $ae0e
        sta  $b7f0
        lda  $ae0f
        sta  $b7f1
        rts

LB177:
        stx  $b7ec
        sty  $b7ed
        sta  $b7f4
        cmp  #$02
        bne  LB18A
        ora  $b766
        sta  $b766

LB18A:
        lda  $b78a
        eor  #$ff
        sta  $b7eb
        lda  $b788
        sta  $b7e9
        lda  $b789
        sta  $b7ea
        lda  $b773
        sta  $b7f2
        lda  $b774
        sta  $b7f3
        lda  #$01
        sta  $b7e8
        ldy  #$e8
        lda  #$b7
        jsr  rwts_vector
        lda  $b7f6
        sta  $b750
        lda  #$ff
        sta  $b7eb
        bcs  LB1C4
        rts

LB1C4:
        lda  $b7f5
        ldy  #$07
        cmp  #$20
        beq  LB1D5
        ldy  #$04
        cmp  #$10
        beq  LB1D5
        ldy  #$08

LB1D5:
        tya
        jmp  LB73A

LB1D9:
        lda  $b775
        cmp  $b771
        bne  LB1E9
        lda  $b776
        cmp  $b772
        beq  LB24F

LB1E9:
        jsr  LB05D

LB1EC:
        lda  $b776
        cmp  $b76e
        bcc  LB210
        bne  LB1FE
        lda  $b775
        cmp  $b76d
        bcc  LB210

LB1FE:
        lda  $b776
        cmp  $b770
        bcc  LB216
        bne  LB210
        lda  $b775
        cmp  $b76f
        bcc  LB216

LB210:
        jsr  LB08B
        bcc  LB1EC
        rts

LB216:
        sec
        lda  $b775
        sbc  $b76d
        asl  a
        adc  #$0c
        tay
        jsr  LB04C
        lda  ($42),y
        bne  LB237
        lda  $b74c
        cmp  #$04
        beq  LB231
        sec
        rts

LB231:
        jsr  LB257
        jmp  LB243

LB237:
        sta  $b767
        iny
        lda  ($42),y
        sta  $b768
        jsr  LB670

LB243:
        lda  $b775
        sta  $b771
        lda  $b776
        sta  $b772

LB24F:
        jsr  LB050
        ldy  $b777
        clc
        rts

LB257:
        sty  $b3ec
        jsr  LB367
        ldy  $b3ec
        iny
        sta  ($42),y
        sta  $b768
        dey
        lda  $b782
        sta  ($42),y
        sta  $b767
        jsr  LB050
        jsr  clear_sector_buffer
        lda  #$c0
        ora  $b766
        sta  $b766
        rts

LB27E:
        ldx  $b77b
        stx  $b74e
        ldx  $b77c
        stx  $b74f
        ldx  $b77d
        ldy  $b77e
        stx  $b750
        sty  $b751
        inx
        bne  LB29A
        iny

LB29A:
        cpy  $b77a
        bne  LB2B0
        cpx  $b779
        bne  LB2B0
        ldx  #$00
        ldy  #$00
        inc  $b77b
        bne  LB2B0
        inc  $b77c

LB2B0:
        stx  $b77d
        sty  $b77e
        rts

LB2B7:
        inc  $b777
        bne  LB2C4
        inc  $b775
        bne  LB2C4
        inc  $b776

LB2C4:
        rts

LB2C5:
        ldy  $b754
        ldx  $b755
        sty  $42
        stx  $43
        inc  $b754
        bne  LB2D7
        inc  $b755

LB2D7:
        rts

LB2D8:
        ldy  $b752
        bne  LB2E5
        ldx  $b753
        beq  LB2E9
        dec  $b753

LB2E5:
        dec  $b752
        rts

LB2E9:
        jmp  dos_finish

LB2EC:
        jsr  LB11C
        lda  $b754
        sta  $42
        lda  $b755
        sta  $43
        lda  #$01

LB2FB:
        sta  $b3ec
        lda  #$00
        sta  $b769
        clc

LB304:
        inc  $b769
        jsr  LB136
        bcs  LB35D
        ldx  #$00

LB30E:
        stx  $b3eb
        lda  $b501,x
        beq  LB335
        bmi  LB33A
        ldy  #$00
        inx
        inx

LB31C:
        inx
        lda  ($42),y
        cmp  $b501,x
        bne  LB32E
        iny
        cpy  #$1e
        bne  LB31C
        ldx  $b3eb
        clc
        rts

LB32E:
        jsr  LB353
        bcc  LB30E
        bcs  LB304

LB335:
        ldy  $b3ec
        bne  LB2FB

LB33A:
        ldy  $b3ec
        bne  LB32E
        ldy  #$00
        inx
        inx

LB343:
        inx
        lda  ($42),y
        sta  $b501,x
        iny
        cpy  #$1e
        bne  LB343
        ldx  $b3eb
        sec
        rts

LB353:
        clc
        lda  $b3eb
        adc  #$23
        tax
        cpx  #$f5
        rts

LB35D:
        lda  #$00
        ldy  $b3ec
        bne  LB2FB
        jmp  LB72C

LB367:
        lda  $b782
        beq  LB38D

LB36C:
        dec  $b781
        bmi  LB388
        clc
        ldx  #$04

LB374:
        rol  $b782,x
        dex
        bne  LB374
        bcc  LB36C
        inc  $b77f
        bne  LB384
        inc  $b780

LB384:
        lda  $b781
        rts

LB388:
        lda  #$00
        sta  $b782

LB38D:
        lda  #$00
        sta  $b3ed
        jsr  LB11C

LB395:
        clc
        lda  $b426
        adc  $b427
        beq  LB3A7
        cmp  $b42a
        bcc  LB3B7
        lda  #$ff
        bne  LB3B1

LB3A7:
        lda  $b3ed
        bne  LB3E3
        lda  #$01
        sta  $b3ed

LB3B1:
        sta  $b427
        clc
        adc  #$11

LB3B7:
        sta  $b426
        sta  $b782
        tay
        asl  a
        asl  a
        tay
        ldx  #$04
        clc

LB3C4:
        lda  $b431,y
        sta  $b782,x
        beq  LB3D2
        sec
        lda  #$00
        sta  $b431,y

LB3D2:
        dey
        dex
        bne  LB3C4
        bcc  LB395
        jsr  LB120
        lda  $b42b
        sta  $b781
        bne  LB36C

LB3E3:
        jmp  LB72C
        .byte $11, $0d, $00, $00, $f5, $23, $01, $00, $00, $00, $00, $ff ; $b3e6
        .byte $ff, $01, $0a, $64                      ; $b3f2
        .res 615, $00                                 ; $b3f6

LB65D:
        lda  $b75a
        sta  $b7f0
        lda  $b75b
        sta  $b7f1
        ldx  $b764
        ldy  $b765
        rts

LB670:
        jsr  LB109
        lda  #$01
        jmp  LB177

LB678:
        lda  $b782
        bne  LB67E
        rts

LB67E:
        pha
        jsr  LB11C
        ldy  $b781
        pla
        clc
        jsr  LB692
        lda  #$00
        sta  $b782
        jmp  LB120

LB692:
        ldx  #$fc

LB694:
        ror  $b687,x
        inx
        bne  LB694
        iny
        cpy  $b42b
        bne  LB692
        asl  a
        asl  a
        tay
        beq  LB6B4
        ldx  #$04

LB6A7:
        lda  $b782,x
        ora  $b431,y
        sta  $b431,y
        dey
        dex
        bne  LB6A7

LB6B4:
        rts

LB6B5:
        lda  $b74e
        sta  $b777
        sta  $b77b
        lda  $b74f
        sta  $b775
        sta  $b77c
        lda  #$00
        sta  $b776
        ldy  #$10

LB6CE:
        tax
        lda  $b777
        lsr  a
        bcs  LB6D8
        txa
        bcc  LB6E6

LB6D8:
        clc
        lda  $b776
        adc  $b779
        sta  $b776
        txa
        adc  $b77a

LB6E6:
        ror  a
        ror  $b776
        ror  $b775
        ror  $b777
        dey
        bne  LB6CE
        lda  $b750
        sta  $b77d
        adc  $b777
        sta  $b777
        lda  $b751
        sta  $b77e
        adc  $b775
        sta  $b775
        lda  #$00
        adc  $b776
        sta  $b776
        rts
        .byte $a9, $01, $d0, $22                      ; $b714

LB718:
        lda  #$02
        bne  LB73A

LB71C:
        lda  #$03
        bne  LB73A
        lda  #$04
        bne  LB73A

LB724:
        lda  #$05
        bne  LB73A

LB728:
        lda  #$06
        bne  LB73A

LB72C:
        jmp  $bfed
        .byte $ea                                     ; $b72f

LB730:
        lda  #$0a
        bne  LB73A

dos_finish:
        lda  $b756
        clc
        bcc  LB73B

LB73A:
        sec

LB73B:
        php
        sta  $b756
        lda  #$00
        sta  $48
        jsr  LB037
        plp
        ldx  $b3ea
        txs
        rts
        .byte $0b, $1b, $01, $00, $fe, $01, $06, $00, $cd, $ad, $00, $00 ; $b74c
        .byte $00, $18, $00, $17, $00, $16            ; $b758
        .res 8, $00                                   ; $b75e
        .byte $02                                     ; $b766
        .res 33, $00                                  ; $b767
        .byte $60, $01, $01, $11                      ; $b788
        .res 6, $00                                   ; $b78c

LB792:
        jsr  find_file_buffer
        bcs  LB79F
        lda  #$00
        tay
        sta  $b791
        sta  ($40),y

LB79F:
        lda  $b756
        .byte $00                                     ; $b7a2

LB7A3:
        ldy  #$13

LB7A5:
        lda  ($42),y
        bne  LB7BD
        iny
        cpy  #$17
        bne  LB7A5
        ldy  #$19

LB7B0:
        lda  ($42),y
        sta  $b5df,y
        iny
        cpy  #$1d
        bne  LB7B0

LB7BA:
        jmp  LAD4D

LB7BD:
        ldx  #$ff
        stx  $b791
        bne  LB7BA
; End of the relocated file manager. These last 60 bytes stay in its staging buffer.
        .byte $b3, $bb, $b4, $00, $c0, $7e, $b3, $21, $ab, $05, $ac, $57
        .byte $ac, $6f, $ac, $2a, $ad, $97, $ad, $ee, $ac, $f5, $ac, $39
        .byte $ac, $11, $ad, $8d, $ae, $17, $ad, $7e, $b3, $7e, $b3, $89
        .byte $ac, $95, $ac, $86, $ac, $92, $ac, $7e, $b3, $7e, $b3, $bd
        .byte $ac, $c9, $ac, $ba, $ac, $c6, $ac, $7e, $b3, $e0, $00, $f0
