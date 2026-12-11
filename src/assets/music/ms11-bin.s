; &PT follows the selected offset, then plays pitch/duration pairs.
; Pitch 0 is a rest. Bit 7 terminates the melody.
.macro note pitch, duration
        .byte pitch, duration
.endmacro
        .word 1, melody - table_base
table_base = * - 4
melody:
        note 29,  45
        note 29,  45
        note 25,  45
        note 25,  45
        note 29,  22
        note 29,  22
        note 29,  45
        note 32,  90
        note 27,  45
        note 27,  45
        note 24,  45
        note 24,  45
        note 27,  22
        note 27,  22
        note 27,  45
        note 30,  90
        note 29,  45
        note 29,  45
        note 25,  45
        note 25,  45
        note 29,  22
        note 29,  22
        note 29,  45
        note 32,  90
        note 27,  45
        note 29,  22
        note 30,  22
        note 29,  45
        note 27,  45
        note 25,  90
        note 25,  90
        .byte $80, $16  ; end marker and stored tail
