.macro high_text text
.repeat .strlen(text), I
        .byte .strat(text,I) | $80
.endrepeat
.endmacro

; Relocated by the monitor MOVE call at $09B4. A:Y points to the DOS I/O block.
.setcpu "6502"
.org $b7d2


rwts_vector:
        php
        sei
        jsr  rwts_entry
        bcs  LB7DC
        plp
        clc
        rts

LB7DC:
        plp
        sec
        rts

clear_sector_buffer:
        lda  #$00
        tay

LB7E2:
        sta  ($42),y
        iny
        bne  LB7E2
        rts
disk_io_block:
        .byte $01, $60, $01, $00, $00, $01, $fb, $b7, $4f, $08, $00, $00 ; $b7e8
        .byte $02, $07, $fe, $60, $01, $00, $00, $00, $01, $ef, $d8, $00 ; $b7f4

pack_6_and_2:
        ldx  #$00
        ldy  #$02

LB804:
        dey
        lda  ($3e),y
        lsr  a
        rol  secondary_nibbles,x
        lsr  a
        rol  secondary_nibbles,x
        sta  primary_nibbles,y
        inx
        cpx  #$56
        bcc  LB804
        ldx  #$00
        tya
        bne  LB804
        ldx  #$55

LB81E:
        lda  secondary_nibbles,x
        and  #$3f
        sta  secondary_nibbles,x
        dex
        bpl  LB81E
        rts

LB82A:
        sec
        stx  $27
        stx  $0678
        lda  $c08d,x
        lda  $c08e,x
        bmi  LB8B4
        lda  $bc00
        sta  $26
        lda  #$ff
        sta  $c08f,x
        ora  $c08c,x
        pha
        pla
        nop
        ldy  #$04

LB84A:
        pha
        pla
        jsr  LB8B9
        dey
        bne  LB84A
        lda  #$d5
        jsr  LB8B8
        lda  #$96
        jsr  LB8B8
        lda  #$aa
        jsr  LB8B8
        tya
        ldy  #$56
        bne  LB869

LB866:
        lda  secondary_nibbles,y

LB869:
        eor  $bbff,y
        tax
        lda  gcr_write_codes,x
        ldx  $27
        sta  $c08d,x
        lda  $c08c,x
        dey
        bne  LB866
        lda  $26
        nop

LB87E:
        eor  primary_nibbles,y
        tax
        lda  gcr_write_codes,x
        ldx  $0678
        sta  $c08d,x
        lda  $c08c,x
        lda  primary_nibbles,y
        iny
        bne  LB87E
        tax
        lda  gcr_write_codes,x
        ldx  $27
        jsr  LB8BB
        lda  #$de
        jsr  LB8B8
        lda  #$aa
        jsr  LB8B8
        lda  #$eb
        jsr  LB8B8
        lda  #$ff
        jsr  LB8B8
        lda  $c08e,x

LB8B4:
        lda  $c08c,x
        rts

LB8B8:
        clc

LB8B9:
        pha
        pla

LB8BB:
        sta  $c08d,x
        ora  $c08c,x
        rts

LB8C2:
        ldy  #$00

LB8C4:
        ldx  #$56

LB8C6:
        dex
        bmi  LB8C4
        lda  primary_nibbles,y
        lsr  secondary_nibbles,x
        rol  a
        lsr  secondary_nibbles,x
        rol  a
        sta  ($3e),y
        iny
        cpy  $26
        bne  LB8C6
        rts

LB8DC:
        ldy  #$20

LB8DE:
        dey
        beq  LB942

LB8E1:
        lda  $c08c,x
        bpl  LB8E1

LB8E6:
        eor  #$d5
        bne  LB8DE
        nop

LB8EB:
        lda  $c08c,x
        bpl  LB8EB
        cmp  #$96
        bne  LB8E6
        ldy  #$56

LB8F6:
        lda  $c08c,x
        bpl  LB8F6
        cmp  #$aa
        bne  LB8E6
        lda  #$00

LB901:
        dey
        sty  $26

LB904:
        ldy  $c08c,x
        bpl  LB904
        eor  LBA00,y
        ldy  $26
        sta  secondary_nibbles,y
        bne  LB901

LB913:
        sty  $26

LB915:
        ldy  $c08c,x
        bpl  LB915
        eor  LBA00,y
        ldy  $26
        sta  primary_nibbles,y
        iny
        bne  LB913

LB925:
        ldy  $c08c,x
        bpl  LB925
        cmp  LBA00,y
        bne  LB942

LB92F:
        lda  $c08c,x
        bpl  LB92F
        cmp  #$de
        bne  LB942
        nop

LB939:
        lda  $c08c,x
        bpl  LB939
        cmp  #$aa
        beq  LB99E

LB942:
        sec
        rts

read_address_field:
        ldy  #$fc
        sty  $26

LB948:
        iny
        bne  LB94F
        inc  $26
        beq  LB942

LB94F:
        lda  $c08c,x
        bpl  LB94F

LB954:
        cmp  #$aa
        bne  LB948
        nop

LB959:
        lda  $c08c,x
        bpl  LB959
        cmp  #$d5
        bne  LB954
        ldy  #$03

LB964:
        lda  $c08c,x
        bpl  LB964
        cmp  #$ad
        bne  LB954
        lda  #$00

LB96F:
        sta  $27

LB971:
        lda  $c08c,x
        bpl  LB971
        rol  a
        sta  $26

LB979:
        lda  $c08c,x
        bpl  LB979
        and  $26
        sta  a:$002c,y
        eor  $27
        dey
        bpl  LB96F
        tay
        bne  LB942

LB98B:
        lda  $c08c,x
        bpl  LB98B
        cmp  #$de
        bne  LB942
        nop

LB995:
        lda  $c08c,x
        bpl  LB995
        cmp  #$aa
        bne  LB942

LB99E:
        clc
        rts

seek_track:
        stx  $2b
        sta  $2a
        cmp  $0478
        beq  LB9FC
        lda  #$00
        sta  $26

LB9AD:
        lda  $0478
        sta  $27
        sec
        sbc  $2a
        beq  LB9EA
        bcs  LB9C0
        eor  #$ff
        inc  $0478
        bcc  LB9C5

LB9C0:
        adc  #$fe
        dec  $0478

LB9C5:
        cmp  $26
        bcc  LB9CB
        lda  $26

LB9CB:
        cmp  #$0c
        bcs  LB9D0
        tay

LB9D0:
        sec
        jsr  LB9EE
        lda  $ba11,y
        jsr  LBA00
        lda  $27
        clc
        jsr  LB9F1
        lda  $ba1d,y
        jsr  LBA00
        inc  $26
        bne  LB9AD

LB9EA:
        jsr  LBA00
        clc

LB9EE:
        lda  $0478

LB9F1:
        and  #$03
        rol  a
        ora  $2b
        tax
        lda  $c080,x
        ldx  $2b

LB9FC:
        rts
        .byte $aa, $a0, $a0                           ; $b9fd

LBA00:
        ldx  #$11

LBA02:
        dex
        bne  LBA02
        inc  $46
        bne  LBA0B
        inc  $47

LBA0B:
        sec
        sbc  #$01
        bne  LBA00
        rts
        .byte $01, $30, $28, $24, $20, $1e, $1d, $1c, $1c, $1c, $1c, $1c ; $ba11
        .byte $70, $2c, $26, $22, $1f, $1e, $1d, $1c, $1c, $1c, $1c, $1c ; $ba1d
gcr_write_codes:
        .byte $96, $97, $9a, $9b, $9d, $9e, $9f, $a6, $a7, $ab, $ac, $ad
        .byte $ae, $af, $b2, $b3, $b4, $b5, $b6, $b7, $b9, $ba, $bb, $bc
        .byte $bd, $be, $bf, $cb, $cd, $ce, $cf, $d3, $d6, $d7, $d9, $da
        .byte $db, $dc, $dd, $de, $df, $e5, $e6, $e7, $e9, $ea, $eb, $ec
        .byte $ed, $ee, $ef, $f2, $f3, $f4, $f5, $f6, $f7, $f9, $fa, $fb
        .byte $fc, $fd, $fe, $ff

; The reader indexes $BA00 directly with the on-disk nibble ($96..$FF).
gcr_read_lookup_tail:
        .byte $b3, $b3, $a0, $e0, $b3, $c3, $c5, $b3, $a0, $e0, $b3, $c3
        .byte $c5, $b3, $a0, $e0, $b3, $b3, $c5, $aa, $a0, $82, $b3, $b3
        .byte $c5, $aa, $a0, $82, $c5, $b3, $b3, $aa, $88, $82, $c5, $b3
        .byte $b3, $aa, $88, $82, $c5, $c4, $b3, $b0, $88, $00, $01, $98
        .byte $99, $02, $03, $9c, $04, $05, $06, $a0, $a1, $a2, $a3, $a4
        .byte $a5, $07, $08, $a8, $a9, $aa, $09, $0a, $0b, $0c, $0d, $b0
        .byte $b1, $0e, $0f, $10, $11, $12, $13, $b8, $14, $15, $16, $17
        .byte $18, $19, $1a, $c0, $c1, $c2, $c3, $c4, $c5, $c6, $c7, $c8
        .byte $c9, $ca, $1b, $cc, $1c, $1d, $1e, $d0, $d1, $d2, $1f, $d4
        .byte $d5, $20, $21, $d8, $22, $23, $24, $25, $26, $27, $28, $e0
        .byte $e1, $e2, $e3, $e4, $29, $2a, $2b, $e8, $2c, $2d, $2e, $2f
        .byte $30, $31, $32, $f0, $f1, $33, $34, $35, $36, $37, $38, $f8
        .byte $39, $3a, $3b, $3c, $3d, $3e, $3f
primary_nibbles:
        .res 256,0
secondary_nibbles:
        .res 86,0

LBC56:
        sec
        lda  $c08d,x
        lda  $c08e,x
        bmi  LBCBD
        lda  #$ff
        sta  $c08f,x
        cmp  $c08c,x
        pha
        pla

LBC69:
        jsr  LBCC3
        jsr  LBCC3
        sta  $c08d,x
        cmp  $c08c,x
        nop
        dey
        bne  LBC69
        lda  #$aa
        jsr  LBCD5
        lda  #$d5
        jsr  LBCD5
        lda  #$ad
        jsr  LBCD5
        lda  $41
        jsr  LBCC4
        lda  $44
        jsr  LBCC4
        lda  $3f
        jsr  LBCC4
        lda  $41
        eor  $44
        eor  $3f
        pha
        lsr  a
        ora  $3e
        sta  $c08d,x
        lda  $c08c,x
        pla
        ora  #$aa
        jsr  LBCD4
        lda  #$de
        jsr  LBCD5
        lda  #$aa
        jsr  LBCD5
        lda  #$eb
        jsr  LBCD5
        clc

LBCBD:
        lda  $c08e,x
        lda  $c08c,x

LBCC3:
        rts

LBCC4:
        pha
        lsr  a
        ora  $3e
        sta  $c08d,x
        cmp  $c08c,x
        pla
        nop
        nop
        nop
        ora  #$aa

LBCD4:
        nop

LBCD5:
        nop
        pha
        pla
        sta  $c08d,x
        cmp  $c08c,x
        rts
        .byte $88, $a5, $e8, $91, $a0, $94, $88, $96, $e8, $91, $a0, $94 ; $bcdf
        .byte $88, $96, $91, $91, $c8, $94, $d0, $96, $91, $91, $c8, $94 ; $bceb
        .byte $d0, $96, $91, $a3, $c8, $a0, $a5, $85, $a4 ; $bcf7

rwts_entry:
        sty  $48
        sta  $49
        ldy  #$02
        sty  $06f8
        ldy  #$04
        sty  $04f8
        ldy  #$01
        lda  ($48),y
        tax
        ldy  #$0f
        cmp  ($48),y
        beq  LBD34
        txa
        pha
        lda  ($48),y
        tax
        pla
        pha
        sta  ($48),y
        lda  $c08e,x

LBD25:
        ldy  #$08
        lda  $c08c,x

LBD2A:
        cmp  $c08c,x
        bne  LBD25
        dey
        bne  LBD2A
        pla
        tax

LBD34:
        lda  $c08e,x
        lda  $c08c,x
        ldy  #$08

LBD3C:
        lda  $c08c,x
        pha
        pla
        pha
        pla
        stx  $05f8
        cmp  $c08c,x
        bne  LBD4E
        dey
        bne  LBD3C

LBD4E:
        php
        lda  $c089,x
        ldy  #$06

LBD54:
        lda  ($48),y
        sta  a:$0036,y
        iny
        cpy  #$0a
        bne  LBD54
        ldy  #$03
        lda  ($3c),y
        sta  $47
        ldy  #$02
        lda  ($48),y
        ldy  #$10
        cmp  ($48),y
        beq  LBD74
        sta  ($48),y
        plp
        ldy  #$00
        php

LBD74:
        ror  a
        bcc  LBD7C
        lda  $c08a,x
        bcs  LBD7F

LBD7C:
        lda  $c08b,x

LBD7F:
        ror  $35
        plp
        php
        bne  LBD90
        ldy  #$07

LBD87:
        jsr  LBA00
        dey
        bne  LBD87
        ldx  $05f8

LBD90:
        ldy  #$04
        lda  ($48),y
        jsr  LBE5A
        plp
        bne  LBDAB
        ldy  $47
        bpl  LBDAB

LBD9E:
        ldy  #$12

LBDA0:
        dey
        bne  LBDA0
        inc  $46
        bne  LBD9E
        inc  $47
        bne  LBD9E

LBDAB:
        ldy  #$0c
        lda  ($48),y
        beq  LBE0B
        cmp  #$04
        beq  LBE0D
        ror  a
        php
        bcs  LBDBC
        jsr  pack_6_and_2

LBDBC:
        ldy  #$30
        sty  $0578

LBDC1:
        ldx  $05f8
        jsr  read_address_field
        bcc  LBDED

LBDC9:
        dec  $0578
        bpl  LBDC1

LBDCE:
        lda  $0478
        pha
        lda  #$60
        jsr  LBE95
        dec  $06f8
        beq  LBE04
        lda  #$04
        sta  $04f8
        lda  #$00
        jsr  LBE5A
        pla

LBDE7:
        jsr  LBE5A
        jmp  LBDBC

LBDED:
        ldy  $2e
        cpy  $0478
        beq  LBE10
        lda  $0478
        pha
        tya
        jsr  LBE95
        pla
        dec  $04f8
        bne  LBDE7
        beq  LBDCE

LBE04:
        pla
        lda  #$40

LBE07:
        plp
        jmp  LBE48

LBE0B:
        beq  LBE46

LBE0D:
        jmp  LBEAF

LBE10:
        ldy  #$03
        lda  ($48),y
        pha
        lda  $2f
        ldy  #$0e
        sta  ($48),y
        pla
        beq  LBE26
        cmp  $2f
        beq  LBE26
        lda  #$20
        bne  LBE07

LBE26:
        ldy  #$05
        lda  ($48),y
        tay
        lda  $bfb8,y
        cmp  $2d
        bne  LBDC9
        plp
        bcc  LBE51
        jsr  LB8DC
        php
        bcs  LBDC9
        plp
        ldx  #$00
        stx  $26
        jsr  LB8C2
        ldx  $05f8

LBE46:
        clc
        .byte $24                                     ; $be47

LBE48:
        sec
        ldy  #$0d
        sta  ($48),y
        lda  $c088,x
        rts

LBE51:
        jsr  LB82A
        bcc  LBE46
        lda  #$10
        bcs  LBE48

LBE5A:
        pha
        ldy  #$01
        lda  ($3c),y
        ror  a
        pla
        bcc  LBE6B
        asl  a
        jsr  LBE6B
        lsr  $0478
        rts

LBE6B:
        sta  $2a
        jsr  LBE8E
        lda  $0478,y
        bit  $35
        bmi  LBE7A
        lda  $04f8,y

LBE7A:
        sta  $0478
        lda  $2a
        bit  $35
        bmi  LBE88
        sta  $04f8,y
        bpl  LBE8B

LBE88:
        sta  $0478,y

LBE8B:
        jmp  seek_track

LBE8E:
        txa
        lsr  a
        lsr  a
        lsr  a
        lsr  a
        tay
        rts

LBE95:
        pha
        ldy  #$02
        lda  ($48),y
        ror  a
        ror  $35
        jsr  LBE8E
        pla
        asl  a
        bit  $35
        bmi  LBEAB
        sta  $04f8,y
        bpl  LBEAE

LBEAB:
        sta  $0478,y

LBEAE:
        rts

LBEAF:
        ldy  #$03
        lda  ($48),y
        sta  $41
        lda  #$aa
        sta  $3e
        ldy  #$56
        lda  #$00
        sta  $44

LBEBF:
        sta  $bbff,y
        dey
        bne  LBEBF

LBEC5:
        sta  primary_nibbles,y
        dey
        bne  LBEC5
        lda  #$50
        jsr  LBE95
        lda  #$28
        sta  $45

LBED4:
        lda  $44
        jsr  LBE5A
        jsr  LBF0D
        lda  #$08
        bcs  LBF04
        lda  #$30
        sta  $0578

LBEE5:
        sec
        dec  $0578
        beq  LBF04
        jsr  read_address_field
        bcs  LBEE5
        lda  $2d
        bne  LBEE5
        jsr  LB8DC
        bcs  LBEE5
        inc  $44
        lda  $44
        cmp  #$23
        bcc  LBED4
        clc
        bcc  LBF09

LBF04:
        ldy  #$0d
        sta  ($48),y
        sec

LBF09:
        lda  $c088,x
        rts

LBF0D:
        lda  #$00
        sta  $3f
        ldy  #$80
        bne  LBF17

LBF15:
        ldy  $45

LBF17:
        jsr  LBC56
        bcs  LBF87
        jsr  LB82A
        bcs  LBF87
        inc  $3f
        lda  $3f
        cmp  #$10
        bcc  LBF15
        ldy  #$0f
        sty  $3f
        lda  #$30
        sta  $0578

LBF32:
        sta  $bfa8,y
        dey
        bpl  LBF32
        ldy  $45

LBF3A:
        jsr  LBF87
        jsr  LBF87
        jsr  LBF87
        pha
        pla
        nop
        dey
        bne  LBF3A
        jsr  read_address_field
        bcs  LBF71
        lda  $2d
        beq  LBF67
        lda  #$10
        cmp  $45
        lda  $45
        sbc  #$01
        sta  $45
        cmp  #$05
        bcs  LBF71
        sec
        rts

LBF62:
        jsr  read_address_field
        bcs  LBF6C

LBF67:
        jsr  LB8DC
        bcc  LBF88

LBF6C:
        dec  $0578
        bne  LBF62

LBF71:
        jsr  read_address_field
        bcs  LBF81
        lda  $2d
        cmp  #$0f
        bne  LBF81
        jsr  LB8DC
        bcc  LBF0D

LBF81:
        dec  $0578
        bne  LBF71
        sec

LBF87:
        rts

LBF88:
        ldy  $2d
        lda  $bfa8,y
        bmi  LBF6C
        lda  #$ff
        sta  $bfa8,y
        dec  $3f
        bpl  LBF62
        lda  $44
        bne  LBFA6
        lda  $45
        cmp  #$10
        bcc  LBF87
        dec  $45
        dec  $45

LBFA6:
        clc
        rts
        .res 16, $ff                                  ; $bfa8
        .byte $00, $0d, $0b, $09, $07, $05, $03, $01, $0e, $0c, $0a, $08 ; $bfb8
        .byte $06, $04, $02, $0f                      ; $bfc4
        .res 20, $00                                  ; $bfc8
        .byte $e8, $b7                                ; $bfdc
        .res 15, $00                                  ; $bfde
file_manager_error_exit:
        jsr  $b037
        ldx  $b3ea
        txs
        jsr  $ad1e
        tsx
        stx  $b3ea
        lda  #$09
        jmp  $b73a

