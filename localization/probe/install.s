; KOTEXT is loaded at $3000 before MENU appends COMMON.LIB.
; Duplicate the resident fetch instructions at the same auxiliary addresses.
; Only RAMWRT changes here. The stack and instruction reads stay in main.
.org $3000
        jmp install
.res $10-3
.res $10
.incbin "font.bin"
.incbin "messages.bin"
install:
        php
        sei
        ldx #0
        sta $c005
mirror:
        lda $912b,x
        sta $912b,x
        inx
        bne mirror
        ldx #0
pages:
        lda $3000,x
        sta $3000,x
        lda $3100,x
        sta $3100,x
        inx
        bne pages
        sta $c004
        ; Install the directory over the auxiliary copy of the entry jump.
        ldx #entries-1
offsets:
        lda low,x
        sta $c005
        sta $3000,x
        sta $c004
        lda high,x
        sta $c005
        sta $3010,x
        sta $c004
        dex
        bpl offsets
        plp
        rts
.include "offsets.inc"
.assert * <= $3200, error, "fixture exceeds two pages"
