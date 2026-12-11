; &PT follows the selected offset, then plays pitch/duration pairs.
; Pitch 0 is a rest. Bit 7 terminates the melody.
.macro note pitch, duration
        .byte pitch, duration
.endmacro
        .word 1, melody - table_base
table_base = * - 4
melody:
        note 24,  80
        note 24,  40
        note 29, 240
        note 24,  80
        note 29,  40
        note 33, 240
        note 24,  80
        note 29,  40
        note 33, 120
        note 24,  80
        note 29,  40
        note 33, 120
        note 24,  80
        note 29,  40
        note 33, 240
        note 29,  80
        note 33,  40
        note 36, 240
        note 33, 120
        note 29, 120
        note 24, 240
        note 24,  80
        note 24,  40
        note 29, 240
        note  0, 240
        note  0, 240
        .byte $80, $00  ; end marker and stored tail
