; &PT follows the selected offset, then plays pitch/duration pairs.
; Pitch 0 is a rest. Bit 7 terminates the melody.
.macro note pitch, duration
        .byte pitch, duration
.endmacro
        .word 1, melody - table_base
table_base = * - 4
melody:
        note 24,  45
        note 25,  45
        note 27,  90
        note 27,  45
        note 27,  45
        note 32,  90
        note 24,  45
        note 25,  45
        note 27,  90
        note 27,  45
        note 29,  45
        note 27,  90
        note 24,  45
        note 25,  45
        note 27,  90
        note 27,  45
        note 27,  45
        note 32,  90
        note 25,  45
        note 24,  45
        note 24,  45
        note 22, 225
        note 22,  45
        note 24,  45
        note 25,  45
        note 25,  45
        note 25,  45
        note 25,  45
        note 25,  90
        note 27,  45
        note 25,  45
        note 24,  45
        note 22,  45
        note 24,  45
        note 25,  45
        note 27,  90
        note 32,  67
        note 29,  22
        note 27,  90
        note 24,  45
        note 27,  45
        note 27,  45
        note 25,  45
        note 22,  45
        note 19,  45
        note 22,  45
        note 20, 180
        note  0,  45
        .byte $80, $00  ; end marker and stored tail
