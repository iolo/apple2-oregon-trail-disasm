; Lives in space reclaimed after the native SPACE prompt's message reference.
route_lookup:   cmp #31
                bne latin_lookup
                jmp ko_descriptor
latin_lookup:
                lda $030c
                jmp $66e3
.assert * = staging,error,"SPACE prompt staging address"
.res 12,0
