; &PT follows the selected offset, then plays pitch/duration pairs.
; Pitch 0 is a rest. Bit 7 terminates the melody.
.macro note pitch, duration
        .byte pitch, duration
.endmacro
        .word 1, melody - table_base
table_base = * - 4
melody:
        note 17,  90
        note 22,  67
        note 22,  22
        note 22, 135
        note 24,  45
        note 26,  45
        note 27,  45
        note 31,  90
        note 29, 180
        note 34,  45
        note 33,  45
        note 31, 225
        note 29,  45
        note 31,  45
        note 29,  45
        note 26,  45
        note 29, 225
        note 29,  90
        note 31,  67
        note 31,  22
        note 31, 135
        note 26,  45
        note 29,  45
        note 26,  45
        note 24,  90
        note 22, 180
        note 24,  90
        note 26, 225
        note 22,  45
        note 26,  45
        note 31,  45
        note 29, 225
        note 29,  45
        note 22,  45
        note 24,  45
        note 26, 225
        note 22,  45
        note 24,  90
        note 22, 225
        note  0,  45
        .byte $80, $00  ; end marker and stored tail
