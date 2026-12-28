; The field menu uses the first atlas. Continue after the heading.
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
.ORG $cd00
    ldx.w #$cf00
    ldy.w #$2e28
    lda.w #191
    .db $54,$7e,$5c
    ply
    plx
    plb
    sep #$20
    jml $5a6025
