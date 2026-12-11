; Decode the title from $7623 into HGR page 2, one vertical byte column at a time.
.setcpu "6502"
.org $7400


draw_title:
        ldy  #$00
        sty  $42
        sty  $43
        lda  #$23
        sta  $3c
        lda  #$76
        sta  $3d
        lda  $e6
        cmp  #$40
        beq  L7418
        lda  #$20
        sta  $e6

L7418:
        lda  ($3c),y
        cmp  #$c0
        bne  L741F
        rts

L741F:
        iny
        bne  L7424
        inc  $3d

L7424:
        cmp  #$80
        bcs  L743E
        cmp  #$40
        bcs  L7464
        sta  $3e

L742E:
        lda  ($3c),y
        jsr  plot_column_byte
        iny
        bne  L7438
        inc  $3d

L7438:
        dec  $3e
        bpl  L742E
        bmi  L7418

L743E:
        and  #$3f
        sta  $3e
        lda  ($3c),y
        sta  $40
        iny
        bne  L744B
        inc  $3d

L744B:
        lda  ($3c),y
        sta  $41
        iny
        bne  L7454
        inc  $3d

L7454:
        lda  $40
        jsr  plot_column_byte
        lda  $41
        jsr  plot_column_byte
        dec  $3e
        bpl  L7454
        bmi  L7418

L7464:
        and  #$3f
        sta  $3e
        lda  ($3c),y
        sta  $40
        iny
        bne  L7471
        inc  $3d

L7471:
        lda  $40
        jsr  plot_column_byte
        dec  $3e
        bpl  L7471
        bmi  L7418

plot_column_byte:
        ldx  $42
        sty  $44
        pha
        lda  hgr_row_lo,x
        sta  $26
        lda  hgr_row_hi,x
        ora  $e6
        sta  $27
        ldy  $43
        pla
        sta  ($26),y
        inc  $42
        ldy  $44
        ldx  $42
        cpx  #$c0
        bcc  L74A2
        ldx  #$00
        stx  $42
        inc  $43

L74A2:
        rts
        .include "../assets/hgr-rows.inc"

