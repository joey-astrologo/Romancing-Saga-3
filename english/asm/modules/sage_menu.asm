; Warehouse only. C5:9E73, A/X/Y 16-bit. Stage the two adjacent
; groups as a single request. C5:9EA6 still waits for the upload.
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
.ORG $f000
    phb
    phx
    phy
    ldx.w #$f600
    ldy.w #$2b28
    lda.w #1023
    .db $54,$7e,$65
    ply
    plx
    plb
    lda.w #$0340
    sta.b $06
    sep #$20
    rtl
