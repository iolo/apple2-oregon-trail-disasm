; &PT follows the selected offset, then plays pitch/duration pairs.
; Pitch 0 is a rest. Bit 7 terminates the melody.
.macro note pitch, duration
        .byte pitch, duration
.endmacro
        .word 1, melody - table_base
table_base = * - 4
melody:
        note 19,  45
        note 21,  22
        note 22,  45
        note 24,  22
        note 26,  67
        note 31,  45
        note 26,  22
        note 27,  67
        note 31,  45
        note 27,  22
        note 26,  67
        note 31,  67
        note 19,  45
        note 21,  22
        note 22,  45
        note 24,  22
        note 26,  67
        note 31,  45
        note 33,  22
        note 34,  67
        note 33,  45
        note 31,  22
        note 31, 112
        note 31,  22
        note 30,  45
        note 26,  22
        note 28,  45
        note 30,  22
        note 31,  45
        note 33,  22
        note 34,  45
        note 31,  22
        note 30,  45
        note 26,  22
        note 28,  45
        note 30,  22
        note 31, 112
        note 33,  22
        note 34,  45
        note 33,  22
        note 34,  45
        note 31,  22
        note 29,  45
        note 26,  22
        note 22,  45
        note 26,  22
        note 27,  45
        note 24,  22
        note 26,  45
        note 22,  22
        note 21, 135
        .byte $80, $28  ; end marker and stored tail
