; A16 is the candidate script byte in AA00..B35F, X16 is live.
; Use Salsify's bitmap with the upper reader's variable-row support.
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
.ORG $c300
    sec
    sbc.w #$9c00
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.b $7a
    cmp.b #$53
    bne Other
    lda.l $6ac000,x
    jml $67a220
Other:
    plx
    jml $fa5b10
