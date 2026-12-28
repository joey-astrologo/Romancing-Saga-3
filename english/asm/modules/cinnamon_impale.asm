; X was not Bite, Shadow Weave or Rapid Volley. P saved, A = source bank.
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
.ORG $ac60
    cpx.w #$3274
    bne Native
    cmp.b #$fd
    bne Native
    rep #$30
    pha
    lda.b $9e
    cmp.w #$1597
    bne Miss
    lda.b $7e
    cmp.w #$0105
    bne Miss
    lda.b $80
    cmp.w #1
    beq Draw
Miss:
    pla
Native:
    plp
    jml $feaada
Draw:
    phx
    phy
    phb
    ldx.w #$ad00
    ldy.w #$8440
    lda.w #111
    .db $54,$7e,$5e
    ldy.w #$8640
    lda.w #111
    .db $54,$7e,$5e
    ldx.w #$2f70
    ldy.w #$8260
    lda.w #79
    .db $54,$7e,$ef
    ldx.w #$4830
    ldy.w #$8860
    lda.w #79
    .db $54,$7e,$ef
    ; This one-character source at 0105 has the same native
    ; glyph and cursor scratch on the palace and forest probes.
    lda.w #$0366
    sta.b $62
    lda.w #$6ce8
    sta.b $6a
    lda.w #15
    sta 2,s
    sep #$20
    lda.b #$40
    sta.b $66
    lda.b #$2a
    sta.b $6c
    sta.b $ad
    lda.b #1
    sta.b $73
    lda.b #$50
    sta.b $74
    sta.b $a8
    rep #$20
    ; The optional Scratch comparison and its jump use 70 clocks.
.IFDEF SCRATCH
    nop
    nop
    nop
    bra Continue
Continue:
    ldx.w #1912
.ELSE
.IFDEF CLOVE
    ; Match the original return with the direct upper-range branch.
    ldx.w #1920
    ldx.w #1920
    ldx.w #1920
.ELSE
    nop
    ldx.w #1916
.ENDIF
.ENDIF
    jml $fa5820
