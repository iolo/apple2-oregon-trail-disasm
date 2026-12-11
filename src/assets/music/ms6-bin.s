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
        note 27,  45
        note 27, 225
        note 25,  45
        note 27,  45
        note 25,  45
        note 23,  90
        note 20, 135
        note 20,  45
        note 20,  45
        note 27,  45
        note 25, 225
        note 20,  45
        note 23,  45
        note 25,  45
        note 27, 225
        note 20,  45
        note 20,  45
        note 27,  45
        note 27, 225
        note 25,  45
        note 27,  45
        note 25,  45
        note 23,  90
        note 20, 135
        note 20,  45
        note 20,  45
        note 27,  45
        note 25, 225
        note 23,  45
        note 20,  45
        note 18,  45
        note 20, 225
        note 27,  45
        note 27,  45
        note 30,  45
        note 32, 225
        note 30,  45
        note 32,  45
        note 30,  45
        note 27,  90
        note 25, 135
        note 27,  45
        note 27,  45
        note 30,  45
        note 32, 225
        note 30,  45
        note 27,  45
        note 25,  45
        note 27, 225
        note 27,  45
        note 32,  45
        note 30,  45
        note 27, 225
        note 25,  45
        note 27,  45
        note 25,  45
        note 23,  90
        note 20, 135
        note 20,  45
        note 20,  45
        note 27,  45
        note 25, 225
        note 23,  45
        note 20,  45
        note 18,  45
        note 20, 225
        .byte $80, $3c  ; end marker and stored tail
