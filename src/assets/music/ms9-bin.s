; &PT follows the selected offset, then plays pitch/duration pairs.
; Pitch 0 is a rest. Bit 7 terminates the melody.
.macro note pitch, duration
        .byte pitch, duration
.endmacro
        .word 1, melody - table_base
table_base = * - 4
melody:
        note 25, 120
        note 24,  40
        note 22,  80
        note 25,  80
        note 27, 120
        note 25,  40
        note 24,  80
        note 20,  80
        note 22, 160
        note 24, 120
        note 24,  40
        note 25, 240
        note  0,  40
        note  0,  20
        note  0,  20
        note 25, 120
        note 24,  40
        note 22,  80
        note 25,  80
        note 27, 120
        note 25,  40
        note 24,  80
        note 20,  80
        note 22, 160
        note 24, 120
        note 24,  40
        note 25, 240
        note  0,  40
        note  0,  20
        note  0,  20
        note 30, 120
        note 29,  40
        note 30,  80
        note 32,  80
        note 34,  80
        note 32,  80
        note 30,  80
        note 29,  80
        note 30,  80
        note 29,  80
        note 27,  80
        note 25,  80
        note 29, 120
        note 27,  40
        note 25,  80
        note 24,  80
        note 25, 120
        note 24,  40
        note 22,  80
        note 25,  80
        note 27, 120
        note 25,  40
        note 24,  80
        note 20,  80
        note 22, 160
        note 24, 120
        note 24,  40
        note 25, 240
        note  0,  80
        .byte $80, $2d  ; end marker and stored tail
