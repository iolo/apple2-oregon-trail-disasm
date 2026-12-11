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
        note 24,  45
        note 27,  45
        note 32, 135
        note 29, 225
        note 29,  45
        note 25,  45
        note 27,  45
        note 29,  45
        note 27, 135
        note 27, 225
        note 20,  45
        note 20,  45
        note 24,  45
        note 27,  45
        note 27, 135
        note 22, 225
        note 24,  45
        note 25,  45
        note 24,  45
        note 22,  45
        note 20, 135
        note 20, 225
        .byte $80, $5a  ; end marker and stored tail
