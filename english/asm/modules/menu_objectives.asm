; Journal-only graphics overrides. Both native readers still fill the queue.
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
.ORG $0800
Heading:
    jsl $65e300
    phk
    pea.w HeadReady-1
    pea.w $2e7e
    jml $c5de03
HeadReady:
    php
    rep #$20
    pha
    phx
    phy
    phb
    ldx.w #$0cb0
    ldy.w #$2b28
    lda.w #767
    .db $54,$7e,$76
    plb
    ply
    plx
    pla
    plp
    rtl
.ORG $0840
Row:
    lda.b #$fd
    sta.b $77
    phk
    pea.w RowReady-1
    pea.w $2e7e
    jml $c5de2d
RowReady:
    php
    rep #$20
    pha
    lda.b $0e
    beq Native
    lda.b $75
    sec
    sbc.w #$4c40
    cmp.w #936
    bcs Native
    phx
    phy
    phb
    tax
    lda.l $760902,x
    beq Skip
    pha
    lda.l $760900,x
    tax
    ldy.w #$2b28
    pla
    .db $54,$7e,$76
Skip:
    plb
    ply
    plx
Native:
    pla
    plp
    rtl
