; &PT follows the selected offset, then plays pitch/duration pairs.
; Pitch 0 is a rest. Bit 7 terminates the melody.
.macro note pitch, duration
        .byte pitch, duration
.endmacro
        .word 1, melody - table_base
table_base = * - 4
melody:
        note 27,  45
        note 27,  45
        note 29,  45
        note 31,  45
        note 27,  45
        note 31,  45
        note 29,  45
        note 26,  45
        note 27,  45
        note 27,  45
        note 29,  45
        note 31,  45
        note 27,  90
        note 26,  45
        note 22,  45
        note 27,  45
        note 27,  45
        note 29,  45
        note 31,  45
        note 32,  45
        note 31,  45
        note 29,  45
        note 27,  45
        note 26,  45
        note 22,  45
        note 24,  45
        note 26,  45
        note 27,  90
        note 27,  90
        note 24,  60
        note 26,  22
        note 24,  45
        note 22,  45
        note 24,  45
        note 26,  45
        note 27,  90
        note 22,  60
        note 24,  22
        note 22,  45
        note 20,  45
        note 19,  90
        note 22,  90
        note 24,  60
        note 26,  22
        note 24,  45
        note 22,  45
        note 24,  45
        note 26,  45
        note 27,  45
        note 24,  45
        note 22,  45
        note 27,  45
        note 26,  45
        note 29,  45
        note 27,  90
        note 27,  90
        .byte $80  ; end marker and stored tail
