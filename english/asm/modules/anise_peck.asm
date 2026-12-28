; The existing FD:3350 gate handles actor 1597 first.
.MEMORYMAP
    DEFAULTSLOT 0
    SLOTSIZE $10000
    SLOT 0 $0000
.ENDME
.ROMBANKMAP
    BANKSTOTAL 1
    BANKSIZE $10000
    BANKS 1
.ENDRO
.BANK 0 SLOT 0
.ORG $d100
    lda.b $7e
    cmp.w #$0105
    bne Reject
    lda.b $80
    cmp.w #4
    beq Second
Reject:
    jmp $a074
Second:
    pla
    plp
    ldx.w #$eeee
    jmp $a033

.ORG $d180
; Only reached through the native FD:0B80 source tests. Y may contain
; the rejected actor or width, so re-read the actual origin.
    ldy.b $7e
    cpy.w #$1107
    bne Other
    ldy.b $80
    cpy.w #3
    bne Other
    ldy.b $9e
    cpy.w #$1597
    beq Draw
Other:
    jml $ffee28
Draw:
    inx
    inx
    stx.b $aa
    inc.b $7e
    inc.b $7e
    jsl $feaada
    php
    dex
    dex
    stx.b $aa
    dec.b $7e
    dec.b $7e
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$d200
    ldy.w #$a450
    lda.w #79
    .db $54,$7e,$5e
    ldy.w #$a650
    lda.w #79
    .db $54,$7e,$5e
    ldx.w #$eeee
Wait:
    dex
    bne Wait
    plb
    ply
    plx
    pla
    plp
    rtl
