; &PT follows the selected offset, then plays pitch/duration pairs.
; Pitch 0 is a rest. Bit 7 terminates the melody.
.macro note pitch, duration
        .byte pitch, duration
.endmacro
        .word 1, melody - table_base
table_base = * - 4
melody:
        note 17,  60
        note 22,  90
        note 22,  30
        note 22,  60
        note 26,  60
        note 24,  90
        note 22,  30
        note 24,  60
        note 26,  60
        note 22,  90
        note 22,  30
        note 26,  60
        note 29,  60
        note 31, 180
        note 31,  60
        note 29,  90
        note 26,  30
        note 26,  60
        note 22,  60
        note 24,  90
        note 22,  30
        note 24,  60
        note 26,  60
        note 22,  90
        note 19,  30
        note 19,  60
        note 17,  60
        note 22, 180
        note 31,  60
        note 29,  90
        note 26,  30
        note 26,  60
        note 22,  60
        note 24,  90
        note 22,  30
        note 24,  60
        note 31,  60
        note 29,  90
        note 26,  30
        note 26,  60
        note 29,  60
        note 31, 180
        note 34,  60
        note 29,  90
        note 26,  30
        note 26,  60
        note 22,  60
        note 24,  90
        note 22,  30
        note 24,  60
        note 26,  60
        note 22,  90
        note 19,  30
        note 19,  60
        note 17,  60
        note 22, 180
        .byte $80, $01  ; end marker and stored tail
