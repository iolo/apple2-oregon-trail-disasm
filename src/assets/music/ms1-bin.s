; &PT follows the selected offset, then plays pitch/duration pairs.
; Pitch 0 is a rest. Bit 7 terminates the melody.
.macro note pitch, duration
        .byte pitch, duration
.endmacro
        .word 1, melody - table_base
table_base = * - 4
melody:
        note 20,  45
        note 20,  45
        note 20,  45
        note 20,  45
        note 20,  45
        note 22,  45
        note 25,  90
        note 27,  45
        note 25,  90
        note 22,  90
        note 20, 120
        note 25,  45
        note 27,  45
        note 27,  45
        note 27,  45
        note 27,  45
        note 29,  45
        note 32,  90
        note 32,  45
        note 32,  90
        note 32,  45
        note 29,  45
        note 27, 120
        note 27,  45
        note 27,  45
        note 27,  45
        note 27,  45
        note 27,  45
        note 29,  45
        note 32,  90
        note 32,  45
        note 32,  90
        note 29,  90
        note 27, 120
        note 29,  45
        note 27,  45
        note 25,  45
        note 22,  45
        note 20,  45
        note 22,  45
        note 25,  90
        note 27,  45
        note 25,  90
        note 22,  90
        note 20, 135
        .byte $80, $3c  ; end marker and stored tail
