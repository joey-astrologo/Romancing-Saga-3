; FF:FB0E dispatches non-boss attackers here with source X and bank A.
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
.ORG 0
; FF:ECB6. Keep Willow's fast path for other attackers.
    cpx.w #$1200
    beq Candidate
    cpx.w #$0b80
    beq Candidate
Old:
    phx
    pha
    lda.b $1d
    and.b #$fb
    sta.b $1d
    ldx.b $7e
    stx.b $72
    jml $feaaee
Candidate:
    cmp.b #$fd
    bne Old
    ldy.b $7e
    cpx.w #$1200
    bne Wolf
    cpy.w #$190b
    bne Old
    ldy.b $80
    cpy.w #4
    bne Old
    ldy.b $9e
    cpy.w #$15a6
    bne Old
    jml $e3cfb4
Wolf:
    jml $fe9fb7
.ORG $100
; FF:ECB6. Keep the final two glyphs for native scratch and control state.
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
    ldx.w #$4cf0
    ldy.w #$b490
    lda.w #15
    .db $54,$7e,$ea
    ldx.w #$4cb0
    lda.w #63
    .db $54,$7e,$ea
    ldy.w #$b690
    lda.w #15
    .db $54,$7e,$ea
    ldx.w #$4d20
    lda.w #63
    .db $54,$7e,$ea
    ldx.w #1098
    jml $d6b1e6
.ORG $200
; FE:9FB7. Lobo begins with a two-byte kanji.
    cpy.w #$120c
    bne Miss
    ldy.b $80
    cpy.w #3
    bne Miss
    ldy.b $9e
    cpy.w #$1597
    beq Draw
Miss:
    jml $ffecc0
Draw:
    inx
    inx
    stx.b $aa
    inc.b $7e
    inc.b $7e
    jsl $feaada
    php
    dex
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
    jml $d6b1b8
.ORG $300
; D6:B1B8. Fill the leading tile from the blank end of the Faye strip.
    ldx.w #$4cf0
    ldy.w #$a6a0
    lda.w #15
    .db $54,$7e,$ea
    ldx.w #$4c10
    lda.w #63
    .db $54,$7e,$ea
    ldx.w #$4cf0
    ldy.w #$a8a0
    lda.w #15
    .db $54,$7e,$ea
    ldx.w #$4c60
    lda.w #63
    .db $54,$7e,$ea
    nop
    ldx.w #2275
Wait2:
    dex
    bne Wait2
    plb
    ply
    plx
    pla
    plp
    rtl
