; FF:ECB6 checked X >= 1178. Preserve A and X for the native reader.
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
.ORG $a540
    beq Bird
    cpx.w #$1200
    bne Native
    ; Restore exactly five D6:B1E6 loop iterations before Faye.
    nop
    cpx.w #$1200
    jml $ffecd0
Native:
    jml $ffecc0
Bird:
    cmp.b #$fd
    bne Native
    ldy.b $7e
    cpy.w #$1504
    bne Native
    ldy.b $80
    cpy.w #8
    bne Native
    ldy.b $9e
    cpy.w #$1597
    bne Native
    ldx.b $aa
    inx
    stx.b $aa
    inc.b $7e
    inc.b $7e
    jsl $feaada
    php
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
    ldx.w #$a600
    ldy.w #$ac30
    lda.w #223
    .db $54,$7e,$5e
    ldy.w #$ae30
    lda.w #223
    .db $54,$7e,$5e
    ; Wait after both transfers. Putting the same delay before the
    ; renderer shifted the post-fight countdown on Ellen's route.
    nop
    nop
    bra Lead
Lead:
    ldx.w #1443
Wait:
    dex
    bne Wait
    plb
    ply
    plx
    pla
    plp
    rtl
