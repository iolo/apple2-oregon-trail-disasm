; Copied to $03D0..$03FF. Absolute operands refer to the installed system.
dos_vector_template:
        jmp $b7db
        jmp $b7db
        jmp $ae44               ; file manager
        jmp $b7d2               ; RWTS
        lda $ad03
        ldy $ad02
        rts
        lda $bfdd               ; return IOB pointer in A:Y
        ldy $bfdc
        rts
        rts
        .res 4,$ea
        jmp $fa59
        jmp $ff65
        jmp $ff58
        jmp $ff65
        jmp $ff65
        .word $ff65
