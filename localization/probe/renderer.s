; Installed with the resident engine on the disposable feasibility disk.
; The public COUT hook still saves A/X/Y and returns through its original exit.
.org $912b
probe_character:
        and #$7f
        ldx pending
        bne message
        cmp #$0e
        bne ordinary
        inc pending
        rts
ordinary:
        jmp $6128               ; interpret_character
message:
        dec pending
        sec
        sbc #'A'
        tax
        lda $fe
        pha
        lda $ff
        pha
        ; Package directory and message bytes live in auxiliary memory.
        sta $c003
directory:
        lda $3000,x
        sta $fe
        lda $3010,x
        sta $ff
        sta $c002
next:
        jsr read_byte
        beq finished
        cmp #$80
        beq pair
        jsr $6128
        jmp next
pair:
        jsr read_byte
        ; Two test cells use otherwise unbuffered control codes. Bypass
        ; control dispatch so the native wrap buffer carries one cell.
        clc
        adc #$1e
        jsr $612e               ; normal/inverse and buffered/direct paths
        jmp next
finished:
        pla
        sta $ff
        pla
        sta $fe
        rts
read_byte:
        ldy #0
        sta $c003
        lda ($fe),y
        sta $c002
        inc $fe
        bne fetched
        inc $ff
fetched:
        ora #0
        rts

probe_lookup:
        cmp #$20
        bcc custom
        tax
        lda $030c               ; displaced lookup_glyph prologue
        jmp $66e3
custom:
        and #1
        asl
        asl
        asl
        tax
        ldy #0
        sta $c003
copy_rows:
        lda $3020,x
        sta staging,y           ; RAMWRT is main while RAMRD is auxiliary
        inx
        iny
        cpy #8
        bne copy_rows
        sta $c002
        lda #7
        sta $01                 ; width
        lda #0
        sta $02                 ; single-byte rows, baseline offset zero
        sta $04
        sta $05
        lda #8
        sta $03
        lda #<staging
        sta $8c
        lda #>staging
        sta $8d
        rts
pending: .byte 0
staging: .res 8
.assert * <= $9204, error, "probe overlaps OREGON.IMA"
