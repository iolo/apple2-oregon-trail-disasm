; MENU loads this file while only the menu listing is live. Copy the linked
; decoder, directory, font and message bytes to auxiliary memory before HOOK.
.org $2400
        php
        sei
        ldx #0
        sta $c005
mirror: lda $912b,x
        sta $912b,x
        inx
        bne mirror
        ldy #pages
copy:   lda resources,x
        sta $1000,x
        inx
        bne copy
        sta $c004
        inc copy+2
        inc copy+5
        sta $c005
        dey
        bne copy
        sta $c004
        plp
        jmp load_east
resources:
