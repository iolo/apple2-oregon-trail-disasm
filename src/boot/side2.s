; Slot firmware loads the first sector at $0800 and enters at $0801.
.org $0800
KBD     = $c000
STROBE  = $c010
PAGE1   = $c054
TEXT    = $c051
COUT    = $fded
COUT1   = $fdf0
VTAB    = $fc22
HOME    = $fc58
        .byte 1
        jmp show_prompt
show_prompt:
        jsr $fe93               ; SETVID
        jsr $fe89               ; SETKBD
        jsr HOME
        bit PAGE1
        bit TEXT
        lda #0
        sta $03f4               ; invalidate the warm-start signature
        ldx $2b                 ; slot times 16, preserved by the boot ROM
        lda $c088,x             ; stop the drive motor
        txa
        lsr
        lsr
        lsr
        lsr
        ora #$c0
        sta reboot+2
        lda #<display_char
        sta $36
        lda #>display_char
        sta $37
        lda #9
        sta $25
        jsr VTAB
        ldy #<insert_side_one
        lda #>insert_side_one
        jsr print_string
        lda #21
        sta $25
        jsr VTAB
        ldy #<press_space
        lda #>press_space
        jsr print_string
        bit STROBE
wait_for_key:
        lda KBD
        bpl wait_for_key        ; any latched key satisfies the prompt
        jsr HOME
        bit STROBE
reboot: jmp $ff00               ; high byte patched to slot ROM page above

.repeat 96, I
        .charmap 32+I, 160+I
.endrepeat
insert_side_one:
        .byte $8d,"      Please insert side 1 of your",$8d
        .byte "         Oregon Trail diskette.",$8d,0
press_space:
        .byte $8d,"      Press Space Bar to continue",0

display_char:
        pha
        lda $fbb3
        cmp #6
        beq original_case
        pla
        cmp #$fb
        bcs output
        cmp #$61
        bcc output
        cmp #$7b
        bcc uppercase
        cmp #$e1
        bcc output
uppercase:
        sec
        sbc #$20
        .byte $24               ; BIT zp consumes the alternate PLA opcode
original_case:
        pla
output: jmp COUT1
print_string:                   ; A:Y points to NUL-terminated high-bit text
        sty fetch+1
        sta fetch+2
        ldy #0
fetch:  lda $ffff,y
        beq done
        jsr COUT
        iny
        bne fetch
        inc fetch+2
        bne fetch
done:   rts
        .res 2,0
.assert * = $0900, error, "boot sector size"
