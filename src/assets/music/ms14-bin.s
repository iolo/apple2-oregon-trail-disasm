; &PT follows the selected offset, then plays pitch/duration pairs.
; Pitch 0 is a rest. Bit 7 terminates the melody.
.macro note pitch, duration
        .byte pitch, duration
.endmacro
        .word 1, melody - table_base
table_base = * - 4
melody:
        note 23,  80
        note 23,  40
        note 25,  40
        note 27,  80
        note 27,  40
        note 28,  40
        note 30,  80
        note 32,  40
        note 30,  40
        note 27, 160
        note 30,  80
        note 28,  40
        note 27,  40
        note 25, 160
        note 28,  80
        note 27,  40
        note 25,  40
        note 23, 160
        note 23,  80
        note 23,  40
        note 25,  40
        note 27,  80
        note 27,  40
        note 28,  40
        note 30,  80
        note 32,  40
        note 30,  40
        note 27, 160
        note 30,  80
        note 28,  40
        note 27,  40
        note 25,  80
        note 27,  60
        note 25,  20
        note 23, 240
        note  0,  80
        note 30,  80
        note 28,  40
        note 27,  40
        note 25,  80
        note 18,  40
        note 18,  40
        note 28,  80
        note 27,  40
        note 25,  40
        note 23, 160
        note 30,  80
        note 28,  40
        note 27,  40
        note 25,  80
        note 18,  40
        note 18,  40
        note 28,  80
        note 27,  40
        note 25,  40
        note 23, 160
        note 23,  80
        note 23,  40
        note 25,  40
        note 27,  80
        note 27,  40
        note 28,  40
        note 30,  80
        note 32,  40
        note 30,  40
        note 27, 160
        note 30,  80
        note 28,  40
        note 27,  40
        note 25,  80
        note 27,  60
        note 25,  20
        note 23, 240
        note  0,  80
        .byte $80, $2e  ; end marker and stored tail
