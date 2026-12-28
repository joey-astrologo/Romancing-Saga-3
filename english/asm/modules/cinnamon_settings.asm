; The two 1 KiB CG packets retain their native destinations and upload queue.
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
.ORG $d000
    phx
    ldx.w #$d400
    bra Copy
.ORG $d010
    phx
    ldx.w #$d800
Copy:
    phy
    phb
    ldy.w #$2b28
    lda.w #1023
    .db $54,$7e,$5a
    plb
    ply
    plx
    stz.b $12
    lda.w #1024
    sta.b $06
    sep #$20
    rtl
