.macro high_text text
.repeat .strlen(text), I
        .byte .strat(text,I) | $80
.endrepeat
.endmacro

; Entered by slot 6 firmware at $0801. Load physical sector numbers into descending pages.
.setcpu "6502"
.org $0800

        .byte $01                                     ; $0800

boot:
        jmp  load_track_zero
destination_page: .byte $17
remaining_sectors: .byte 15
rom_page_set: .byte 0
physical_sectors:
        .byte 0,13,11,9,7,5,3,1,14,12,10,8,6,4,2,15
        jmp set_slot_drive

load_track_zero:
        lda  rom_page_set
        bne  next_rom_sector
        lda  $2b
        lsr  a
        lsr  a
        lsr  a
        lsr  a
        ora  #$c0
        sta  $3f
        lda  #$5c
        sta  $3e
        sta  rom_page_set

next_rom_sector:
        ldx  remaining_sectors
        beq  L084A
        lda  physical_sectors,x
        sta  $3d
        dec  remaining_sectors
        lda  destination_page
        sta  $27
        dec  destination_page
        ldx  $2b
        jmp  ($003e)

L084A:
        ldx  $2b
        jmp  start_stage_two

set_slot_drive:
        stx  $b7e9
        stx  $b7f7
        lda  #$01
        sta  $b7f8
        sta  $b7ea
        sta  $03b1
        txa
        lsr  a
        lsr  a
        lsr  a
        lsr  a
        sta  $03b0
        tax
        lda  #$00
        sta  $04f8,x
        sta  $0478,x
        ldx  #$00
        stx  $03b2
        stx  $b7eb
        rts

start_stage_two:
        stx  $089e
        ldx  #$ff
        txs
        bit  $c081
        bit  $c081
        jsr  $fe93
        jsr  install_monitor_output
        jsr  check_ram
        jsr  relocate_rwts
        jsr  show_title
        jsr  load_game_stages
        jsr  enter_applesoft

L089B:
        jmp  $3000
        .byte $00                                     ; $089e

wait_and_reset:
        bit  $c010
        lda  #$00
        sta  $03f4
        ldx  $089e
        lda  $c088,x

L08AD:
        lda  $c000
        bpl  L08AD
        bit  $c010
        jmp  ($fffc)

enter_applesoft:
        bit  $c081
        lda  #$4c
        cmp  $e000
        bne  L08CF
        ldx  #$03

L08C4:
        lda  $093b,x
        sta  $36,x
        dex
        bpl  L08C4
        jmp  $e000

L08CF:
        lda  #$09
        sta  $25
        jsr  $fc22
        ldy  #$f5
        lda  #$08
        jsr  print_high_text
        bit  $c051
        bit  $c054
        jmp  wait_and_reset
        rts
        sta  ($28),y
        jsr  $fe93
        jsr  $fe89
        jsr  initialize_file_buffers
        jmp  L089B
        high_text "This package requires Applesoft BASIC" ; $08f5
        .byte $8d, $8d                                ; $091a
        high_text "in ROM and 64K RAM to operate."    ; $091c
        .byte $00, $e6, $08, $e7, $08                 ; $093a

check_ram:
        jsr  L0BB9
        lda  $03ad
        cmp  #$40
        bcs  L095A
        lda  #$0b
        sta  $25
        jsr  $fc22
        ldy  #$5b
        lda  #$09
        jsr  print_high_text
        jmp  wait_and_reset

L095A:
        rts
        high_text "  This diskette requires at least 64K" ; $095b
        .byte $8d                                     ; $0980
        high_text "  of ram to operate."              ; $0981
        .byte 0
monitor_output:
        jsr case_for_monitor
        jmp $fdf0

relocate_rwts:
        clc
        lda  #$00
        sta  $3c
        adc  #$2d
        sta  $3e
        lda  #$0f
        sta  $3d
        adc  #$08
        sta  $3f
        lda  #$d2
        sta  $42
        lda  #$b7
        sta  $43
        ldy  #$00
        jsr  $fe2c
        ldx  $089e
        jsr  set_slot_drive
        jmp  install_dos_vectors

boot_error:
        sta  $09ee
        jsr  install_monitor_output
        lda  #$05
        sta  $25
        jsr  $fc22
        ldy  #$29
        lda  #$0a
        jsr  print_high_text
        lda  $09ee
        jsr  $fdda
        lda  #$0a
        sta  $25
        jsr  $fc22
        ldy  #$ef
        lda  #$09
        jsr  print_high_text
        jmp  wait_and_reset
        .byte $00, $8d                                ; $09ee
        high_text "Boot error.  Please check your"    ; $09f0
        .byte $8d, $8d                                ; $0a0e
        high_text "diskette and disk drive."          ; $0a10
        .byte $00                                     ; $0a28
        high_text "Error Number: "                    ; $0a29
        .byte $00                                     ; $0a37

show_title:
        lda  #$00
        sta  $3e
        lda  #$74
        sta  $3f
        lda  #$02
        ldy  #$00
        ldx  #$0b
        stx  a:$0040
        ldx  #$01
        jsr  read_sectors_backward
        bcs  L0A64
        lda  #$40
        sta  $e6
        jsr  $7400
        bit  $c050
        bit  $c052
        bit  $c055
        bit  $c057
        rts

L0A64:
        jmp  boot_error

load_game_stages:
        lda  #$00
        sta  $3e
        lda  #$30
        sta  $3f
        lda  #$01
        ldy  #$05
        ldx  #$06
        stx  a:$0040
        ldx  #$01
        jsr  read_sectors_backward
        bcs  L0AB6
        lda  #$00
        sta  $3e
        lda  #$60
        sta  $3f
        lda  #$02
        ldy  #$0b
        ldx  #$0b
        stx  a:$0040
        ldx  #$01
        jsr  read_sectors_backward
        bcs  L0AB6
        clc
        lda  #$00
        sta  $3c
        adc  #$c3
        sta  $3e
        lda  #$60
        sta  $3d
        adc  #$0a
        sta  $3f
        lda  #$00
        sta  $42
        lda  #$ad
        sta  $43
        ldy  #$00
        jsr  $fe2c
        rts

L0AB6:
        jmp  boot_error

install_monitor_output:
        lda  #$96
        sta  $36
        lda  #$09
        sta  $37
        bit  $c051
        bit  $c054
        jmp  $fc58
case_for_monitor:
        pha
        lda  $03ac
        cmp  #$02
        bcs  L0AE7
        pla
        cmp  #$fb
        bcs  L0AE8
        cmp  #$61
        bcc  L0AE8
        cmp  #$7b
        bcc  L0AE3
        cmp  #$e1
        bcc  L0AE8

L0AE3:
        sec
        sbc  #$20
        .byte $24                                     ; $0ae6

L0AE7:
        pla

L0AE8:
        rts

print_high_text:
        sty  $0af2
        sta  $0af3
        ldy  #$00

L0AF1:
        lda  $ffff,y
        beq  L0B01
        jsr  $fded
        iny
        bne  L0AF1
        inc  $0af3
        bne  L0AF1

L0B01:
        rts

transfer_sector:
        cpx  #$02
        beq  L0B12
        ldx  #$01
        bne  L0B12
        ldx  #$04
        lda  #$00
        tay
        bit  a:$00a2

L0B12:
        sta  $0b8a
        stx  $0b8b
        sty  $0b8c
        jsr  $03e3
        sty  $3c
        sta  $3d
        ldy  #$01
        lda  $03b0
        asl  a
        asl  a
        asl  a
        asl  a
        sta  ($3c),y
        iny
        lda  $03b1
        sta  ($3c),y
        iny
        lda  $03b2
        sta  ($3c),y
        iny
        lda  $0b8a
        sta  ($3c),y
        iny
        lda  $0b8c
        sta  ($3c),y
        ldy  #$08
        lda  $3e
        sta  ($3c),y
        iny
        lda  $3f
        sta  ($3c),y
        ldy  #$0c
        txa
        sta  ($3c),y
        lda  #$00
        sta  $48
        ldy  $3c
        lda  $3d
        jsr  $03d9
        lda  #$00
        sta  $48
        jsr  $03e3
        sty  $3c
        sta  $3d
        ldy  #$0e
        lda  $0b8b
        beq  L0B7B
        eor  #$04
        beq  L0B7B
        lda  ($3c),y
        sta  $03b2

L0B7B:
        lda  $0b8a
        bcc  L0B83
        dey
        lda  ($3c),y

L0B83:
        ldy  $0b8c
        ldx  $0b8b
        rts
        .byte $00, $00, $00                           ; $0b8a

read_sector_group:
        stx  $40
        ldx  #$01
        bne  $0b97

write_sector_group:
        stx  $40
        ldx  #$02

read_sectors_backward:
        pha
        clc
        lda  $3f
        adc  $40
        sta  $3f
        dec  $3f
        pla

L0BA2:
        jsr  transfer_sector
        bcs  L0BB8
        dec  $40
        beq  L0BB8
        dec  $3f
        dey
        bpl  L0BA2
        ldy  #$0f
        sec
        sbc  #$01
        bcs  L0BA2
        sec

L0BB8:
        rts

L0BB9:
        cli
        jsr  L0C69
        lda  #$40
        sta  $03ad
        ldx  #$00
        stx  $03ac
        lda  $fbb3
        cmp  #$38
        beq  L0C33
        inx
        cmp  #$ea
        bne  L0BE4
        lda  $fb1e
        cmp  #$ad
        beq  L0BDE
        cmp  #$8a
        bne  L0C33

L0BDE:
        stx  $03ac
        jmp  L0C33

L0BE4:
        inx
        cmp  #$06
        bne  L0C33
        stx  $03ac
        lda  $fbc0
        bne  L0C00
        lda  #$82
        sta  $03ac
        asl  $03ad
        lda  #$41
        sta  $037f
        bne  L0C30

L0C00:
        bit  $c017
        bmi  L0C68
        lda  #$82
        sta  $03ac
        sta  $c00c
        lda  #$40
        sta  $037f
        lda  #$28
        sta  $21
        sta  $c001
        sta  $c055
        jsr  $fc58
        sta  $c054
        sta  $c000
        sec
        jsr  $fe1f
        bcs  L0C30
        lda  #$84
        sta  $03ac

L0C30:
        jmp  L0C68

L0C33:
        lda  $c083
        lda  $c083
        lda  $ffff
        tay
        eor  #$ff
        sta  $ffff
        cmp  $ffff
        sty  $ffff
        sta  $c081
        bne  L0C4F
        beq  L0C68

L0C4F:
        lda  $bfff
        tay
        eor  #$ff
        sta  $bfff
        cmp  $bfff
        sty  $bfff
        bne  L0C63
        lda  #$30
        .byte $2c                                     ; $0c62

L0C63:
        lda  #$20
        sta  $03ad

L0C68:
        rts

L0C69:
        jsr  L0D0D
        lda  #$c7
        sta  $0c9d
        lda  #$06
        sta  $3d

L0C75:
        ldx  $3d
        lda  #$00
        sta  $037d,x
        asl  $3c
        bcc  L0CB0
        lda  #$0d
        sta  $40

L0C84:
        ldx  $40
        lda  signature_low,x
        sta  $3e
        lda  signature_high,x
        sta  $3f
        ldy  #$00

L0C92:
        lda  ($3e),y
        beq  L0CA8
        tax
        iny
        lda  ($3e),y
        iny
        cmp  $cf00,x
        beq  L0C92
        dec  $40
        bpl  L0C84
        lda  #$01
        bne  L0CAB

L0CA8:
        iny
        lda  ($3e),y

L0CAB:
        ldx  $3d
        sta  $037d,x

L0CB0:
        dec  $0c9d
        dec  $3d
        bpl  L0C75
        rts
match_slot_signature:
        sta  $40
        stx  $41
        lda  #$00
        sta  $0d0a
        sta  $0d0c
        sta  $0cdf
        lda  #$c0
        sta  $0ce0
        jsr  $0d0d
        lsr  $3c
        bcc  L0CF0

L0CD3:
        ldy  #$ff

L0CD5:
        iny
        lda  ($40),y
        beq  L0CE6
        tax
        iny
        lda  ($40),y
        cmp  $ffff,x
        clc
        bne  L0CF0
        beq  L0CD5

L0CE6:
        sec
        inc  $0d0a
        lda  $0ce0
        sta  $0d0c

L0CF0:
        ror  $0d0b
        inc  $0ce0
        lda  $0ce0
        cmp  #$c8
        bne  L0CD3
        lda  $0d0c
        and  #$0f
        tay
        ldx  $0d0a
        lda  $0d0b
        rts
        .byte $00, $00, $00                           ; $0d0a

L0D0D:
        lda  #$c0
        sta  $3f
        ldx  #$07
        stx  $3c

L0D15:
        ldy  #$00
        sty  $3e
        inc  $3f

L0D1B:
        lda  ($3e),y
        bit  $c000
        cmp  ($3e),y
        bne  L0D28
        iny
        bne  L0D1B
        .byte $24                                     ; $0d27

L0D28:
        clc
        ror  $3c
        dex
        bne  L0D15
        lda  $3c
        rts
; Split pointers to slot-ROM signature records. Each record ends in a zero offset and a device ID.
signature_low:
        .lobytes signature_0, signature_1, signature_2, signature_3, signature_4, signature_5, signature_6, signature_7, signature_8, signature_9, signature_10, signature_11, signature_12, signature_13
signature_high:
        .hibytes signature_0, signature_1, signature_2, signature_3, signature_4, signature_5, signature_6, signature_7, signature_8, signature_9, signature_10, signature_11, signature_12, signature_13
signature_0:
        .byte $01, $20, $03, $00, $05, $03, $07, $00, $00, $1f
signature_1:
        .byte $05, $38, $07, $18, $0b, $01, $0c, $31, $00, $20
signature_2:
        .byte $05, $18, $07, $38, $0b, $48, $0c, $98, $00, $21
signature_3:
        .byte $05, $48, $07, $48, $0b, $58, $0c, $ff, $00, $30
signature_4:
        .byte $05, $38, $07, $18, $0b, $01, $0c, $1b, $00, $50
signature_5:
        .byte $05, $38, $07, $18, $0b, $01, $0c, $1d, $00, $51
signature_6:
        .byte $01, $20, $03, $00, $05, $03, $07, $3c, $fe, $00, $00, $70
signature_7:
        .byte $01, $20, $03, $00, $05, $03, $07, $3c, $fe, $c9, $00, $71
signature_8:
        .byte $01, $20, $03, $00, $05, $03, $07, $3c, $fe, $17, $00, $72
signature_9:
        .byte $01, $20, $03, $00, $05, $03, $07, $55, $00, $73
signature_10:
        .byte $01, $20, $03, $00, $05, $03, $07, $3c, $5c, $48, $00, $70
signature_11:
        .byte $0c, $20, $fb, $d6, $00, $80
signature_12:
        .byte $01, $78, $03, $ff, $05, $20, $07, $c8, $00, $90
signature_13:
        .byte $01, $5f, $03, $5f, $05, $5f, $07, $5f, $00, $a0

install_dos_vectors:
        ldx  #$2f

L0DDF:
        lda  dos_vector_template,x
        sta  $03d0,x
        dex
        bpl  L0DDF
        rts
        .include "dos-vectors.inc"

initialize_file_buffers:
        sec
        lda  #$d3
        sta  $40
        lda  #$ac
        sta  $41
        lda  #$01
        sta  $adcc

L0E27:
        ldy  #$00
        tya
        sta  ($40),y
        ldy  #$1e
        sec
        lda  $40
        sbc  #$2d
        sta  ($40),y
        pha
        lda  $41
        sbc  #$00
        iny
        sta  ($40),y
        tax
        dex
        pla
        pha
        iny
        sta  ($40),y
        txa
        iny
        sta  ($40),y
        tax
        dex
        pla
        pha
        iny
        sta  ($40),y
        iny
        txa
        sta  ($40),y
        dec  $adcc
        beq  L0E6F
        tax
        pla
        sec
        sbc  #$26
        iny
        sta  ($40),y
        pha
        txa
        sbc  #$00
        iny
        sta  ($40),y
        sta  $41
        pla
        sta  $40
        jmp  L0E27

L0E6F:
        pha
        lda  #$00
        iny
        sta  ($40),y
        iny
        sta  ($40),y
        pla
        sta  $74
        sta  $70
        pla
        sta  $73
        sta  $6f
        rts
; Unused tail after the buffer initializer. Contains a fragment of an earlier DOS.
        .byte $9d, $a6, $20, $4e, $a7, $a9, $03, $d0, $a1, $a9, $03, $8d
        .byte $bb, $b5, $a9, $01, $8d, $bc, $b5, $20, $a8, $a6, $ad, $c3
        .byte $b5, $60, $ad, $b5, $aa, $85, $41, $ad, $b4, $aa, $85, $40
        .byte $60, $20, $06, $ab, $90, $16, $ad, $c5, $b5, $c9, $05, $f0
        .byte $03, $4c, $5e, $b6, $4c, $92, $b6, $ea, $ea, $ea, $ea, $a2
        .byte $00, $8e, $c3, $b5, $60, $a9, $0b, $d0, $0a, $a9, $0c, $d0
        .byte $06, $a9, $0e, $d0, $02, $a9, $0d, $8d, $5c, $aa, $20, $e6
        .byte $bf, $ad, $b6, $aa, $f0, $04, $a5, $d8, $30, $0e, $a2, $00
        .byte $20, $02, $a7, $ae, $5c, $aa, $20, $02, $a7, $20, $c8, $9f
        .byte $20, $51, $a8, $20, $5e, $a6, $ae, $5c, $aa, $a9, $03, $b0
        .byte $03, $6c, $5a, $9d, $6c
