; &PT follows the selected offset, then plays pitch/duration pairs.
; Pitch 0 is a rest. Bit 7 terminates the melody.
.macro note pitch, duration
        .byte pitch, duration
.endmacro
        .word 1, melody - table_base
table_base = * - 4
melody:
        note 29,  45
        note 30,  45
        note 29,  45
        note 27,  45
        note 25,  45
        note 22,  45
        note 22,  45
        note 30,  67
        note 20,  22
        note 25,  45
        note 25,  45
        note 25,  45
        note 25,  45
        note 24,  45
        note 25,  45
        note 27,  67
        note 29,  22
        note 30,  45
        note 29,  45
        note 27,  22
        note 27,  22
        note 25,  45
        note 22,  45
        note 22,  45
        note 30,  67
        note 22,  22
        note 20,  45
        note 24,  45
        note 27,  67
        note 30,  22
        note 29,  45
        note 25,  45
        note 25,  90
        note 20,  22
        note 20,  22
        note 25,  45
        note 25,  67
        note 25,  22
        note 24,  45
        note 27,  45
        note 27,  90
        note 20,  22
        note 20,  22
        note 27,  45
        note 27,  67
        note 27,  22
        note 25,  45
        note 29,  45
        note 29,  90
        note 25,  22
        note 25,  22
        note 29,  45
        note 29,  67
        note 29,  22
        note 30,  45
        note 34,  45
        note 34,  67
        note 34,  22
        note 32,  45
        note 32,  45
        note 30,  45
        note 24,  45
        note 25, 135
        .byte $80, $2d  ; end marker and stored tail
