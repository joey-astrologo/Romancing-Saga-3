; Preserve Grove's measuring and drawing path. Only patch the two observed
; boss records in the target panel after the original drawing completes.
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
.ORG $4D80
    jsl $ea4b50
    php
    rep #$30
    pha
    lda.b $ac
    and.w #$00ff
    cmp.w #$00fd
    bne Done
    lda.b $7e
    cmp.w #$0105
    bne Done
    lda.b $aa
    cmp.w #$0ef8
    bne Naga
    lda.b $80
    cmp.w #5
    bne Done
    phx
    phy
    phb
    ldx.w #$4fbf
    ldy.w #$86df
    lda.w #$00af
    .db $44,$7e,$ea
    ldy.w #$84df
    lda.w #$00af
    .db $44,$7e,$ea
    bra Exit
Naga:
    cmp.w #$12b0
    bne Done
    lda.b $80
    cmp.w #6
    bne Done
    phx
    phy
    phb
    ldx.w #$ff9f
    ldy.w #$86ef
    lda.w #$00bf
    .db $44,$7e,$e1
    ldy.w #$84ef
    lda.w #$00bf
    .db $44,$7e,$e1
Exit:
    plb
    ply
    plx
Done:
    pla
    plp
    rtl
