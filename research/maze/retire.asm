; Private C1:1697 replacement. The native caller has mapped the departing
; image, and will release any remaining block IDs after the RTS.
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
.ORG $1697
    jml Retire
; C1:169B. Use a single word for the two small dimensions. Each is a
; count of 32px blocks, so multiplying by four cannot carry across bytes.
; Save D across the tile loop and restore it before returning to C1.
    phx
    phy
    phd
    rep #$20
    stz.w $0D7E
    lda.w $1072,y
    asl a
    asl a
    sta.w $0D7C
    sep #$20
    sty.w $0D66
    pea.w $1000
    pld
    ldy.w #0
    stz.w $0D7A
Row:
    stz.w $0D79
Tile:
    jsr.w $1551
    inc.w $0D79
    lda.w $0D79
    cmp.w $0D7C
    bne Tile
    inc.w $0D7A
    lda.w $0D7A
    cmp.w $0D7D
    bne Row
    pld
    ply
    plx
    rts
