; Earlier threshold has already selected 34CC through 3615 and handled
; Feint. CPX #358A passed equality to Sylvan, carry-only to this routine.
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
.ORG $6ea0
    cpx.w #$35b2
    bne Original
    cmp.b #$fd
    beq Check
Original:
    plp
    jml $feaada
Check:
    rep #$30
    pha
    lda.b $7e
    cmp.w #$0105
    bne Reject
    lda.b $80
    cmp.w #3
    bne Reject
    lda.b $9e
    cmp.w #$1597
    bne Reject
    pla
    plp
    ; Calibrated 38 master clocks before the original wait.
    nop
    ldx.w #1765
    ldx.w #1765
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
    ldx.w #$6f20
    ldy.w #$8430
    lda.w #111
    .db $54,$7e,$5e
    ldy.w #$8630
    lda.w #111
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
