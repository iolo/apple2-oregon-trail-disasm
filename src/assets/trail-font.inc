; The graphics output hook selects this font via $030C/$030D.
; Each descriptor gives the advance, packed row format, height and bitmap offset.
trail_font:
        .byte 127, 32, 127, 6, 8, 1, 1, 0
        .byte 6, $08, 0     ; 20  
        .word glyph_20 - trail_font
        .byte 2, $00, 7     ; 21 !
        .word glyph_21 - trail_font
        .byte 5, $00, 3     ; 22 "
        .word glyph_22 - trail_font
        .byte 7, $00, 7     ; 23 #
        .word glyph_23 - trail_font
        .byte 8, $20, 7     ; 24 $
        .word glyph_24 - trail_font
        .byte 6, $00, 7     ; 25 %
        .word glyph_25 - trail_font
        .byte 7, $00, 7     ; 26 &
        .word glyph_26 - trail_font
        .byte 4, $00, 3     ; 27 '
        .word glyph_27 - trail_font
        .byte 4, $00, 7     ; 28 (
        .word glyph_28 - trail_font
        .byte 4, $00, 7     ; 29 )
        .word glyph_29 - trail_font
        .byte 8, $20, 7     ; 2A *
        .word glyph_2a - trail_font
        .byte 6, $01, 5     ; 2B +
        .word glyph_2b - trail_font
        .byte 3, $05, 3     ; 2C ,
        .word glyph_2c - trail_font
        .byte 5, $03, 1     ; 2D -
        .word glyph_2d - trail_font
        .byte 2, $06, 1     ; 2E .
        .word glyph_2e - trail_font
        .byte 6, $01, 5     ; 2F /
        .word glyph_2f - trail_font
        .byte 6, $00, 7     ; 30 0
        .word glyph_30 - trail_font
        .byte 6, $00, 7     ; 31 1
        .word glyph_31 - trail_font
        .byte 6, $00, 7     ; 32 2
        .word glyph_32 - trail_font
        .byte 6, $00, 7     ; 33 3
        .word glyph_33 - trail_font
        .byte 6, $00, 7     ; 34 4
        .word glyph_34 - trail_font
        .byte 6, $00, 7     ; 35 5
        .word glyph_35 - trail_font
        .byte 6, $00, 7     ; 36 6
        .word glyph_36 - trail_font
        .byte 6, $00, 7     ; 37 7
        .word glyph_37 - trail_font
        .byte 6, $00, 7     ; 38 8
        .word glyph_38 - trail_font
        .byte 6, $00, 7     ; 39 9
        .word glyph_39 - trail_font
        .byte 2, $03, 3     ; 3A :
        .word glyph_3a - trail_font
        .byte 3, $03, 5     ; 3B ;
        .word glyph_3b - trail_font
        .byte 5, $00, 7     ; 3C <
        .word glyph_3c - trail_font
        .byte 5, $02, 4     ; 3D =
        .word glyph_3d - trail_font
        .byte 5, $00, 7     ; 3E >
        .word glyph_3e - trail_font
        .byte 6, $00, 7     ; 3F ?
        .word glyph_3f - trail_font
        .byte 7, $00, 7     ; 40 @
        .word glyph_40 - trail_font
        .byte 6, $00, 7     ; 41 A
        .word glyph_41 - trail_font
        .byte 6, $00, 7     ; 42 B
        .word glyph_42 - trail_font
        .byte 6, $00, 7     ; 43 C
        .word glyph_43 - trail_font
        .byte 6, $00, 7     ; 44 D
        .word glyph_44 - trail_font
        .byte 6, $00, 7     ; 45 E
        .word glyph_45 - trail_font
        .byte 6, $00, 7     ; 46 F
        .word glyph_46 - trail_font
        .byte 6, $00, 7     ; 47 G
        .word glyph_47 - trail_font
        .byte 6, $00, 7     ; 48 H
        .word glyph_48 - trail_font
        .byte 4, $00, 7     ; 49 I
        .word glyph_49 - trail_font
        .byte 6, $00, 7     ; 4A J
        .word glyph_4a - trail_font
        .byte 6, $00, 7     ; 4B K
        .word glyph_4b - trail_font
        .byte 6, $00, 7     ; 4C L
        .word glyph_4c - trail_font
        .byte 7, $00, 7     ; 4D M
        .word glyph_4d - trail_font
        .byte 7, $00, 7     ; 4E N
        .word glyph_4e - trail_font
        .byte 6, $00, 7     ; 4F O
        .word glyph_4f - trail_font
        .byte 6, $00, 7     ; 50 P
        .word glyph_50 - trail_font
        .byte 6, $00, 7     ; 51 Q
        .word glyph_51 - trail_font
        .byte 6, $00, 7     ; 52 R
        .word glyph_52 - trail_font
        .byte 6, $00, 7     ; 53 S
        .word glyph_53 - trail_font
        .byte 6, $00, 7     ; 54 T
        .word glyph_54 - trail_font
        .byte 6, $00, 7     ; 55 U
        .word glyph_55 - trail_font
        .byte 6, $00, 7     ; 56 V
        .word glyph_56 - trail_font
        .byte 7, $00, 7     ; 57 W
        .word glyph_57 - trail_font
        .byte 6, $00, 7     ; 58 X
        .word glyph_58 - trail_font
        .byte 6, $00, 7     ; 59 Y
        .word glyph_59 - trail_font
        .byte 6, $00, 7     ; 5A Z
        .word glyph_5a - trail_font
        .byte 5, $00, 7     ; 5B [
        .word glyph_5b - trail_font
        .byte 6, $01, 5     ; 5C \
        .word glyph_5c - trail_font
        .byte 5, $00, 7     ; 5D ]
        .word glyph_5d - trail_font
        .byte 6, $02, 3     ; 5E ^
        .word glyph_5e - trail_font
        .byte 6, $07, 1     ; 5F _
        .word glyph_5f - trail_font
        .byte 4, $00, 3     ; 60 `
        .word glyph_60 - trail_font
        .byte 6, $02, 5     ; 61 a
        .word glyph_61 - trail_font
        .byte 6, $00, 7     ; 62 b
        .word glyph_62 - trail_font
        .byte 6, $02, 5     ; 63 c
        .word glyph_63 - trail_font
        .byte 6, $00, 7     ; 64 d
        .word glyph_64 - trail_font
        .byte 6, $02, 5     ; 65 e
        .word glyph_65 - trail_font
        .byte 6, $00, 7     ; 66 f
        .word glyph_66 - trail_font
        .byte 6, $02, 6     ; 67 g
        .word glyph_67 - trail_font
        .byte 6, $00, 7     ; 68 h
        .word glyph_68 - trail_font
        .byte 4, $00, 7     ; 69 i
        .word glyph_69 - trail_font
        .byte 5, $00, 8     ; 6A j
        .word glyph_6a - trail_font
        .byte 6, $00, 7     ; 6B k
        .word glyph_6b - trail_font
        .byte 4, $00, 7     ; 6C l
        .word glyph_6c - trail_font
        .byte 7, $02, 5     ; 6D m
        .word glyph_6d - trail_font
        .byte 6, $02, 5     ; 6E n
        .word glyph_6e - trail_font
        .byte 6, $02, 5     ; 6F o
        .word glyph_6f - trail_font
        .byte 6, $02, 6     ; 70 p
        .word glyph_70 - trail_font
        .byte 6, $02, 6     ; 71 q
        .word glyph_71 - trail_font
        .byte 6, $02, 5     ; 72 r
        .word glyph_72 - trail_font
        .byte 6, $02, 5     ; 73 s
        .word glyph_73 - trail_font
        .byte 6, $00, 7     ; 74 t
        .word glyph_74 - trail_font
        .byte 6, $02, 5     ; 75 u
        .word glyph_75 - trail_font
        .byte 6, $02, 5     ; 76 v
        .word glyph_76 - trail_font
        .byte 7, $02, 5     ; 77 w
        .word glyph_77 - trail_font
        .byte 6, $02, 5     ; 78 x
        .word glyph_78 - trail_font
        .byte 6, $02, 6     ; 79 y
        .word glyph_79 - trail_font
        .byte 6, $02, 5     ; 7A z
        .word glyph_7a - trail_font
        .byte 4, $00, 7     ; 7B {
        .word glyph_7b - trail_font
        .byte 2, $00, 8     ; 7C |
        .word glyph_7c - trail_font
        .byte 4, $00, 7     ; 7D }
        .word glyph_7d - trail_font
        .byte 7, $00, 2     ; 7E ~
        .word glyph_7e - trail_font
        .byte 6, $00, 7     ; 7F cursor
        .word glyph_7f - trail_font
glyph_20:   ; ' '
glyph_21:   ; '!'
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00000000
        .byte %00000011
glyph_22:   ; '"'
        .byte %00011011
        .byte %00011011
        .byte %00011011
glyph_23:   ; '#'
        .byte %00110110
        .byte %00110110
        .byte %01111111
        .byte %00110110
        .byte %01111111
        .byte %00110110
        .byte %00110110
glyph_24:   ; '$'
        .byte %00000000, %00011000
        .byte %00000000, %01111110
        .byte %00000000, %00011011
        .byte %00000000, %01111110
        .byte %00000001, %01011000
        .byte %00000000, %01111110
        .byte %00000000, %00011000
glyph_25:   ; '%'
        .byte %00000011
        .byte %00110011
        .byte %00011000
        .byte %00001100
        .byte %00000110
        .byte %00110011
        .byte %00110000
glyph_26:   ; '&'
        .byte %00001110
        .byte %00011011
        .byte %00011011
        .byte %01101110
        .byte %00111011
        .byte %00111011
        .byte %01101110
glyph_27:   ; "'"
        .byte %00001100
        .byte %00000110
        .byte %00000011
glyph_28:   ; '('
        .byte %00001100
        .byte %00000110
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00000110
        .byte %00001100
glyph_29:   ; ')'
        .byte %00000011
        .byte %00000110
        .byte %00001100
        .byte %00001100
        .byte %00001100
        .byte %00000110
        .byte %00000011
glyph_2a:   ; '*'
        .byte %00000000, %00011000
        .byte %00000001, %01011011
        .byte %00000000, %01111110
        .byte %00000000, %00111100
        .byte %00000000, %01111110
        .byte %00000001, %01011011
        .byte %00000000, %00011000
glyph_2b:   ; '+'
        .byte %00001100
        .byte %00001100
        .byte %00111111
        .byte %00001100
        .byte %00001100
glyph_2c:   ; ','
        .byte %00000110
        .byte %00000110
        .byte %00000011
glyph_2d:   ; '-'
        .byte %00011111
glyph_2e:   ; '.'
        .byte %00000011
glyph_2f:   ; '/'
        .byte %00110000
        .byte %00011000
        .byte %00001100
        .byte %00000110
        .byte %00000011
glyph_30:   ; '0'
        .byte %00011110
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00011110
glyph_31:   ; '1'
        .byte %00001100
        .byte %00001110
        .byte %00001100
        .byte %00001100
        .byte %00001100
        .byte %00001100
        .byte %00011110
glyph_32:   ; '2'
        .byte %00011110
        .byte %00110011
        .byte %00110000
        .byte %00011100
        .byte %00000110
        .byte %00000011
        .byte %00111111
glyph_33:   ; '3'
        .byte %00111111
        .byte %00110000
        .byte %00011000
        .byte %00011100
        .byte %00110000
        .byte %00110011
        .byte %00011110
glyph_34:   ; '4'
        .byte %00011000
        .byte %00011100
        .byte %00011110
        .byte %00011011
        .byte %00111111
        .byte %00011000
        .byte %00011000
glyph_35:   ; '5'
        .byte %00111111
        .byte %00000011
        .byte %00011111
        .byte %00110000
        .byte %00110000
        .byte %00110011
        .byte %00011110
glyph_36:   ; '6'
        .byte %00111100
        .byte %00000110
        .byte %00000011
        .byte %00011111
        .byte %00110011
        .byte %00110011
        .byte %00011110
glyph_37:   ; '7'
        .byte %00111111
        .byte %00110000
        .byte %00011000
        .byte %00001100
        .byte %00000110
        .byte %00000110
        .byte %00000110
glyph_38:   ; '8'
        .byte %00011110
        .byte %00110011
        .byte %00110011
        .byte %00011110
        .byte %00110011
        .byte %00110011
        .byte %00011110
glyph_39:   ; '9'
        .byte %00011110
        .byte %00110011
        .byte %00110011
        .byte %00111110
        .byte %00110000
        .byte %00011000
        .byte %00001111
glyph_3a:   ; ':'
        .byte %00000011
        .byte %00000000
        .byte %00000011
glyph_3b:   ; ';'
        .byte %00000110
        .byte %00000000
        .byte %00000110
        .byte %00000110
        .byte %00000011
glyph_3c:   ; '<'
        .byte %00011000
        .byte %00001100
        .byte %00000110
        .byte %00000011
        .byte %00000110
        .byte %00001100
        .byte %00011000
glyph_3d:   ; '='
        .byte %00011111
        .byte %00000000
        .byte %00000000
        .byte %00011111
glyph_3e:   ; '>'
        .byte %00000011
        .byte %00000110
        .byte %00001100
        .byte %00011000
        .byte %00001100
        .byte %00000110
        .byte %00000011
glyph_3f:   ; '?'
        .byte %00011110
        .byte %00110011
        .byte %00011000
        .byte %00001100
        .byte %00001100
        .byte %00000000
        .byte %00001100
glyph_40:   ; '@'
        .byte %00111110
        .byte %01100011
        .byte %01101011
        .byte %01111011
        .byte %00111011
        .byte %00000011
        .byte %00111110
glyph_41:   ; 'A'
        .byte %00001100
        .byte %00011110
        .byte %00110011
        .byte %00110011
        .byte %00111111
        .byte %00110011
        .byte %00110011
glyph_42:   ; 'B'
        .byte %00011111
        .byte %00110011
        .byte %00110011
        .byte %00011111
        .byte %00110011
        .byte %00110011
        .byte %00011111
glyph_43:   ; 'C'
        .byte %00011110
        .byte %00110011
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00110011
        .byte %00011110
glyph_44:   ; 'D'
        .byte %00011111
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00011111
glyph_45:   ; 'E'
        .byte %00111111
        .byte %00000011
        .byte %00000011
        .byte %00011111
        .byte %00000011
        .byte %00000011
        .byte %00111111
glyph_46:   ; 'F'
        .byte %00111111
        .byte %00000011
        .byte %00000011
        .byte %00011111
        .byte %00000011
        .byte %00000011
        .byte %00000011
glyph_47:   ; 'G'
        .byte %00111110
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00111011
        .byte %00110011
        .byte %00111110
glyph_48:   ; 'H'
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00111111
        .byte %00110011
        .byte %00110011
        .byte %00110011
glyph_49:   ; 'I'
        .byte %00001111
        .byte %00000110
        .byte %00000110
        .byte %00000110
        .byte %00000110
        .byte %00000110
        .byte %00001111
glyph_4a:   ; 'J'
        .byte %00110000
        .byte %00110000
        .byte %00110000
        .byte %00110000
        .byte %00110000
        .byte %00110011
        .byte %00011110
glyph_4b:   ; 'K'
        .byte %00110011
        .byte %00011011
        .byte %00001111
        .byte %00000111
        .byte %00001111
        .byte %00011011
        .byte %00110011
glyph_4c:   ; 'L'
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00111111
glyph_4d:   ; 'M'
        .byte %01100011
        .byte %01110111
        .byte %01111111
        .byte %01101011
        .byte %01100011
        .byte %01100011
        .byte %01100011
glyph_4e:   ; 'N'
        .byte %01100011
        .byte %01100111
        .byte %01101111
        .byte %01111111
        .byte %01111011
        .byte %01110011
        .byte %01100011
glyph_4f:   ; 'O'
        .byte %00011110
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00011110
glyph_50:   ; 'P'
        .byte %00011111
        .byte %00110011
        .byte %00110011
        .byte %00011111
        .byte %00000011
        .byte %00000011
        .byte %00000011
glyph_51:   ; 'Q'
        .byte %00011110
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00011011
        .byte %00110110
glyph_52:   ; 'R'
        .byte %00011111
        .byte %00110011
        .byte %00110011
        .byte %00011111
        .byte %00001111
        .byte %00011011
        .byte %00110011
glyph_53:   ; 'S'
        .byte %00011110
        .byte %00110011
        .byte %00000011
        .byte %00011110
        .byte %00110000
        .byte %00110011
        .byte %00011110
glyph_54:   ; 'T'
        .byte %00111111
        .byte %00001100
        .byte %00001100
        .byte %00001100
        .byte %00001100
        .byte %00001100
        .byte %00001100
glyph_55:   ; 'U'
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00011110
glyph_56:   ; 'V'
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00011110
        .byte %00001100
glyph_57:   ; 'W'
        .byte %01100011
        .byte %01100011
        .byte %01100011
        .byte %01101011
        .byte %01111111
        .byte %01110111
        .byte %01100011
glyph_58:   ; 'X'
        .byte %00110011
        .byte %00110011
        .byte %00011110
        .byte %00001100
        .byte %00011110
        .byte %00110011
        .byte %00110011
glyph_59:   ; 'Y'
        .byte %00110011
        .byte %00110011
        .byte %00011110
        .byte %00001100
        .byte %00001100
        .byte %00001100
        .byte %00001100
glyph_5a:   ; 'Z'
        .byte %00111111
        .byte %00110000
        .byte %00011000
        .byte %00001100
        .byte %00000110
        .byte %00000011
        .byte %00111111
glyph_5b:   ; '['
        .byte %00011111
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00011111
glyph_5c:   ; '\\'
        .byte %00000011
        .byte %00000110
        .byte %00001100
        .byte %00011000
        .byte %00110000
glyph_5d:   ; ']'
        .byte %00011111
        .byte %00011000
        .byte %00011000
        .byte %00011000
        .byte %00011000
        .byte %00011000
        .byte %00011111
glyph_5e:   ; '^'
        .byte %00001100
        .byte %00011110
        .byte %00110011
glyph_5f:   ; '_'
        .byte %00111111
glyph_60:   ; '`'
        .byte %00000011
        .byte %00000110
        .byte %00001100
glyph_61:   ; 'a'
        .byte %00011110
        .byte %00110000
        .byte %00111110
        .byte %00110011
        .byte %00111110
glyph_62:   ; 'b'
        .byte %00000011
        .byte %00000011
        .byte %00011111
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00011111
glyph_63:   ; 'c'
        .byte %00111110
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00111110
glyph_64:   ; 'd'
        .byte %00110000
        .byte %00110000
        .byte %00111110
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00111110
glyph_65:   ; 'e'
        .byte %00011110
        .byte %00110011
        .byte %00111111
        .byte %00000011
        .byte %00111110
glyph_66:   ; 'f'
        .byte %00011100
        .byte %00110110
        .byte %00000110
        .byte %00001111
        .byte %00000110
        .byte %00000110
        .byte %00000110
glyph_67:   ; 'g'
        .byte %00111110
        .byte %00110011
        .byte %00110011
        .byte %00111110
        .byte %00110000
        .byte %00011110
glyph_68:   ; 'h'
        .byte %00000011
        .byte %00000011
        .byte %00011111
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
glyph_69:   ; 'i'
        .byte %00000110
        .byte %00000000
        .byte %00000111
        .byte %00000110
        .byte %00000110
        .byte %00000110
        .byte %00001111
glyph_6a:   ; 'j'
        .byte %00011000
        .byte %00000000
        .byte %00011100
        .byte %00011000
        .byte %00011000
        .byte %00011000
        .byte %00011011
        .byte %00001110
glyph_6b:   ; 'k'
        .byte %00000011
        .byte %00000011
        .byte %00110011
        .byte %00011011
        .byte %00001111
        .byte %00011011
        .byte %00110011
glyph_6c:   ; 'l'
        .byte %00000111
        .byte %00000110
        .byte %00000110
        .byte %00000110
        .byte %00000110
        .byte %00000110
        .byte %00001111
glyph_6d:   ; 'm'
        .byte %00110110
        .byte %01111111
        .byte %01101011
        .byte %01100011
        .byte %01100011
glyph_6e:   ; 'n'
        .byte %00011111
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
glyph_6f:   ; 'o'
        .byte %00011110
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00011110
glyph_70:   ; 'p'
        .byte %00011111
        .byte %00110011
        .byte %00110011
        .byte %00011111
        .byte %00000011
        .byte %00000011
glyph_71:   ; 'q'
        .byte %00111110
        .byte %00110011
        .byte %00110011
        .byte %00111110
        .byte %00110000
        .byte %00110000
glyph_72:   ; 'r'
        .byte %00011111
        .byte %00110011
        .byte %00000011
        .byte %00000011
        .byte %00000011
glyph_73:   ; 's'
        .byte %00111110
        .byte %00000011
        .byte %00011110
        .byte %00110000
        .byte %00011111
glyph_74:   ; 't'
        .byte %00000110
        .byte %00000110
        .byte %00011111
        .byte %00000110
        .byte %00000110
        .byte %00110110
        .byte %00011100
glyph_75:   ; 'u'
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00111110
glyph_76:   ; 'v'
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00011110
        .byte %00001100
glyph_77:   ; 'w'
        .byte %01100011
        .byte %01100011
        .byte %01101011
        .byte %01111111
        .byte %01110111
glyph_78:   ; 'x'
        .byte %00110011
        .byte %00011110
        .byte %00001100
        .byte %00011110
        .byte %00110011
glyph_79:   ; 'y'
        .byte %00110011
        .byte %00110011
        .byte %00110011
        .byte %00111110
        .byte %00110000
        .byte %00011110
glyph_7a:   ; 'z'
        .byte %00111111
        .byte %00011000
        .byte %00001100
        .byte %00000110
        .byte %00111111
glyph_7b:   ; '{'
        .byte %00001100
        .byte %00000110
        .byte %00000110
        .byte %00000011
        .byte %00000110
        .byte %00000110
        .byte %00001100
glyph_7c:   ; '|'
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00000011
        .byte %00000011
glyph_7d:   ; '}'
        .byte %00000011
        .byte %00000110
        .byte %00000110
        .byte %00001100
        .byte %00000110
        .byte %00000110
        .byte %00000011
glyph_7e:   ; '~'
        .byte %01101110
        .byte %00111011
glyph_7f:   ; cursor
        .byte %00110011
        .byte %00001100
        .byte %00110011
        .byte %00001100
        .byte %00110011
        .byte %00001100
        .byte %00110011
