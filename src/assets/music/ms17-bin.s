; &PT follows the selected offset, then plays pitch/duration pairs.
; Pitch 0 is a rest. Bit 7 terminates the melody.
.macro note pitch, duration
        .byte pitch, duration
.endmacro
        .word 1, melody - table_base
table_base = * - 4
melody:
        note 22,  30
        note 27,  30
        note 27,  30
        note 27,  30
        note 27,  30
        note 26,  30
        note 24,  30
        note 22,  30
        note 24,  30
        note 20,  30
        note 19,  90
        note 27,  30
        note 27,  30
        note 27,  30
        note 29,  60
        note 26,  30
        note 27, 150
        note 22,  30
        note 27,  30
        note 27,  30
        note 27,  30
        note 27,  30
        note 26,  30
        note 24,  30
        note 22,  30
        note 24,  30
        note 20,  30
        note 19,  90
        note 27,  30
        note 27,  30
        note 27,  30
        note 29,  60
        note 26,  30
        note 27, 180
        note 31,  30
        note 31,  30
        note 31,  30
        note 31,  30
        note 31,  30
        note 31,  30
        note 32,  30
        note 32,  30
        note 32,  30
        note 32,  90
        note 29,  30
        note 29,  30
        note 29,  30
        note 29,  30
        note 29,  30
        note 29,  30
        note 31,  30
        note 31,  30
        note 31,  30
        note 31,  90
        note 27,  30
        note 27,  30
        note 27,  30
        note 27,  90
        note 29,  30
        note 29,  30
        note 29,  30
        note 29,  90
        note 26,  30
        note 26,  30
        note 26,  30
        note 24,  60
        note 26,  30
        note 27, 150
        .byte $80, $00  ; end marker and stored tail
