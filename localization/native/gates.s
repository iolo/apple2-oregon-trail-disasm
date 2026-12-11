; Both banks contain the same code at these addresses. The stack and zero
; page stay in main RAM. Mode switches preserve registers and flags.
.org $912b
load_east:      jsr aux_mode
                jsr $1000
                jmp main_mode
load_west:      jsr aux_mode
                jsr $1003
                jmp main_mode
aux_mode:       sta $c003
                sta $c005
                rts
main_mode:      sta $c002
                sta $c004
                rts

ko_character:   and #$7f
                ldy pending
                bne reference
                cmp #14
                bcc ordinary
                cmp #28
                bcs ordinary
                sta pending
                rts
ordinary:       jmp $6128
reference:      ldx #0
                stx pending
                jsr aux_mode
                jsr $1006
                jmp main_mode
pending:        .byte 0

store_buffer:   sta $0428,x
                and #$7f
                cmp #31
                bne stored
                jsr aux_mode
                jsr $1009
                jmp main_mode
stored:         rts
shift_buffer:   jsr aux_mode
                jsr $100c
                jsr main_mode
                lda $0428,x
                rts
read_buffer:    lda $0428,x
                pha
                and #$7f
                cmp #31
                bne buffered
                jsr aux_mode
                jsr $100f
                jsr main_mode
buffered:       pla
                rts

emit_ascii:     jsr main_mode
                jsr $6128
                jmp aux_mode
emit_cell:      jsr main_mode
                lda #31
                jsr $612e
                jmp aux_mode

; The auxiliary caller writes the name to main staging, sets $EE/$EF
; and passes its length in X. The DOS file manager supplies $FA/$FB.
open_file:      jsr main_mode
                lda #0
                tay
                jsr $7d34
                bcc opened
                tax                 ; OPEN returns its Applesoft error in A
                bcs disk_error
opened:         jmp aux_mode
read_page:      jsr main_mode
                sta copy_byte+2
                lda $fa
                sta $3e
                lda $fb
                sta $3f
                jsr $7db7
                bcs disk_error
                bvs eof
                ldy #0
                sta $c005
copy_page:      lda ($fa),y
copy_byte:      sta $ff00,y
                iny
                bne copy_page
                sta $c004
eof:            jmp aux_mode
disk_error:     jsr main_mode
                bit $c081
                jmp $d412
staging = $6846
ko_descriptor:  jsr aux_mode
                jsr $1012
                jmp main_mode
.assert * <= $9204,error,"resident gates overlap OREGON.IMA"
.export load_east,load_west,ko_character,staging,store_buffer,read_buffer,shift_buffer
.export ko_descriptor,emit_ascii,emit_cell,open_file,read_page,disk_error
