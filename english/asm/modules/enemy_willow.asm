; Bottom left attacker panel. Reuse the two Cedar target strips.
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
.ORG $FB04
    ; C2:C9E0 has just stored the 16-bit source from X. Return directly
    ; to the native path for other actors, including the forest battle.
    cpx.w #$0ef8
    beq Boss
    cpx.w #$12b0
    beq Boss
    ; A and X still contain the bank and source. Duplicate FE:AADA
    ; through FE:AAED without reloading them, and copy both coordinates
    ; with X. FE:C22F immediately overwrites X and A.
    phx
    pha
    lda.b $1d
    and.b #$fb
    sta.b $1d
    ldx.b $7e
    stx.b $72
    jml $feaaee
Boss:
    php
    ; Skip one native staging glyph under the Naga's English copy.
    rep #$30
    pha
    lda.b $ac
    and.w #$00ff
    cmp.w #$00fd
    bne Native
    lda.b $7e
    cmp.w #$1504
    bne Native
    lda.b $aa
    cmp.w #$12b0
    bne Native
    lda.b $80
    cmp.w #7
    bne Native
    inc.b $aa
    pla
    plp
    jsl $feaada
    php
    dex
    stx.b $aa
    inc.b $72
    inc.b $72
    plp
    bra Draw
Native:
    pla
    plp
    jsl $feaada
Draw:
    php
    rep #$30
    pha
    lda.b $ac
    and.w #$00ff
    cmp.w #$00fd
    bne Done
    lda.b $7e
    cmp.w #$1504
    bne Done
    lda.b $aa
    cmp.w #$0ef8
    bne Naga
    lda.b $80
    cmp.w #6
    bne Done
    phx
    phy
    phb
    ldx.w #$4fbf
    ldy.w #$aecf
    lda.w #$00af
    .db $44,$7e,$ea
    ldy.w #$accf
    lda.w #$00af
    .db $44,$7e,$ea
    bra Exit
Naga:
    cmp.w #$12b0
    bne Done
    lda.b $80
    cmp.w #7
    bne Done
    phx
    phy
    phb
    ldx.w #$ff9f
    ldy.w #$aedf
    lda.w #$00bf
    .db $44,$7e,$e1
    ldy.w #$acdf
    lda.w #$00bf
    .db $44,$7e,$e1
    ; Final half cell is blank on the wider enemy panel.
    ldx.w #14
ClearTail:
    lda.w $acd0,x
    sta.w $ace0,x
    sta.w $aee0,x
    dex
    dex
    bpl ClearTail
    ; Preserve the observed return scanline after drawing five native
    ; glyphs and copying both strips in place of the sixth glyph.
    ldx.w #1897
Wait:
    dex
    bne Wait
Exit:
    plb
    ply
    plx
Done:
    pla
    plp
    rtl
