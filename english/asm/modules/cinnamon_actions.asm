; Headbutt is the only new title. The caller saved P, retained the
; bank in A and tested earlier action and skill sources.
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
.ORG $aa00
    cpx.w #$360c
    bne Original
    cmp.b #$fd
    beq Check
Original:
    plp
    jml $feaada
Check:
    rep #$30
    pha
    lda.b $9e
    cmp.w #$1597
    bne Reject
    lda.b $7e
    cmp.w #$0105
    bne Reject
    lda.b $80
    cmp.w #5
    bne Reject
    pla
    plp
    nop
    nop
    nop
    nop
    nop
    ldx.w #1580
Wait:
    dex
    bne Wait
    inc.b $aa
    inc.b $7e
    inc.b $7e
    jsl $feaada
    php
    inc.b $64
    dec.b $aa
    dec.b $7e
    dec.b $7e
    ldx.b $aa
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$ab00
    ldy.w #$8430
    lda.w #175
    .db $54,$7e,$5e
    ldy.w #$8630
    lda.w #175
    .db $54,$7e,$5e
    plb
    ply
    plx
    pla
    plp
    rtl
Reject:
    pla
    plp
    jml $feaada
