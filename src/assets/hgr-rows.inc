; HGR page-relative offsets for 192 scanlines, indexed by Y.
hgr_row_lo:
.repeat 192, row
        .byte <((row .mod 8) * $400 + ((row / 8) .mod 8) * $80 + (row / 64) * 40)
.endrepeat
hgr_row_hi:
.repeat 192, row
        .byte >((row .mod 8) * $400 + ((row / 8) .mod 8) * $80 + (row / 64) * 40)
.endrepeat
