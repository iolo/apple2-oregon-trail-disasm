; Auxiliary package jump table. Only the mirrored gates call across banks.
.org $1000
        jmp east
        jmp west
        jmp expand
        jmp remember
        jmp shift
        jmp restage
        jmp descriptor

east:   ldx #0
        jmp load_resource
west:   ldx #1
        jsr load_resource
        ldx #2
load_resource:
        stx resource
        ldy length,x
        sty name_length
        lda offsets,x
        tax
        ldy #0
        sta $c004
copy_name:
        lda names,x
        sta staging,y
        inx
        iny
        cpy name_length         ; reads auxiliary state
        bne copy_name
        sta $c005
        lda #<staging
        sta $ee
        lda #>staging
        sta $ef
        ldx name_length
        jsr open_file
        ldx resource
        lda destination,x
        sta page
load_next:
        lda page
        jsr read_page
        bvs short_file
        inc page
        ldx resource
        lda page
        cmp limit,x
        bcc load_next
        rts
short_file:
        ldx #8
        jmp disk_error
names:       .byte "OREGON1.SEQ","KOTEXT2","OREGON2.SEQ"
length:      .byte 11,7,11
offsets:     .byte 0,11,18
destination: .byte $80,$50,$96
limit:       .byte $8f,$50+west_pages,$ba
resource:    .byte 0
name_length: .byte 0
page:        .byte 0

; A is the base-62 digit; Y is the control lead. Directory entries are
; absolute auxiliary addresses. Use self-modifying reads so native PRINT
; may use all its usual zero-page scratch while a message is in progress.
expand: sec
        sbc #'0'
        cmp #10
        bcc digit
        sbc #7
        cmp #36
        bcc digit
        sbc #6
digit:  ldx #0
        stx high
        dey
        cpy #13
        beq indexed
bank:   clc
        adc #62
        bcc carry_done
        inc high
carry_done:
        dey
        cpy #13
        bne bank
indexed:
        asl
        rol high
        ldx high
        cpx #>(east_count*2)
        bcc eastern
        bne western
        cmp #<(east_count*2)
        bcc eastern
western:
        clc
        adc #<(west_dir-east_count*2)
        tay
        txa
        adc #>(west_dir-east_count*2)
        jmp directory
eastern:
        clc
        adc #<east_dir
        tay
        txa
        adc #>east_dir
directory:
        sty ptr+1
        sta ptr+2
        ldx #0
ptr:    lda $ffff,x
        sta fetch+1,x
        inx
        cpx #2
        bne ptr
next:   jsr byte
        bne decoded
        rts
decoded:
        bmi korean
        jsr emit_ascii
        jmp next
korean: cmp #248
        bcs pair
        and #127
        ldx #0
        beq cell
pair:   sec
        sbc #248
        tax
        jsr byte
        clc
        adc #120
        bcc cell
        inx
cell:   stx high
        asl
        rol high
        asl
        rol high
        asl
        rol high
        ldx high
        cpx #>(8*east_cells)
        bcc east_font_addr
        bne west_font_addr
        cmp #<(8*east_cells)
        bcc east_font_addr
west_font_addr:
        clc
        adc #<(west_font-8*east_cells)
        tay
        txa
        adc #>(west_font-8*east_cells)
        jmp prepare
east_font_addr:
        clc
        adc #<east_font
        tay
        txa
        adc #>east_font
prepare:
        sty incoming
        sta incoming+1
        jsr stage
        jsr emit_cell
        jmp next
byte:
fetch:  lda $ffff
        inc fetch+1
        bne fetched
        inc fetch+2
fetched:
        ora #0
        rts

; The native wrap buffer holds one cell and its inverse flag. A parallel
; 80-word array holds the bitmap addresses through shifts and redraws.
remember:
        lda incoming
        sta shadow_lo,x
        lda incoming+1
        sta shadow_hi,x
        rts
shift:  lda shadow_lo,x
        sta shadow_lo,y
        lda shadow_hi,x
        sta shadow_hi,y
        rts
restage:
        ldy shadow_lo,x
        lda shadow_hi,x
stage:  sty rows+1
        sta rows+2
        ldy #7
        sta $c004
rows:   lda $ffff,y
        sta staging,y
        dey
        bpl rows
        sta $c005
        rts
incoming: .word 0
high:     .byte 0
shadow_lo = $900
shadow_hi = $950

descriptor:
        sta $c004
        ldx #4
attributes:
        lda cell_attr,x
        sta $01,x
        dex
        bpl attributes
        lda #<staging
        sta $8c
        lda #>staging
        sta $8d
        sta $c005
        rts
cell_attr: .byte 7,0,8,0,0
