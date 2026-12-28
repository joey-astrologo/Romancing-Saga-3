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
.ORG $7200
; Enter only after the existing cancel matches have left. P and the full
; accumulator are saved. The earlier caller has already restored $AA.
    phx
    lda.b $aa
    and.w #$ff
    asl a
    tax
    lda.l $687000,x
    bpl Native
    and.w #$ff
    tax
    lda.l $7ed51b
    cmp.w #$0b4a
    bne Native
    lda.b $ac
    and.w #$ff
    cmp.w #$fd
    beq Match
Native:
    plx
    pla
    plp
    jml $feaada
Match:
    lda.b $aa
    cmp.l $687500,x
    bne Native
    lda.b $9e
    cmp.l $687502,x
    beq Position
    txa
    clc
    adc.w #18
    tax
    bra Match
Position:
    lda.b $7e
    cmp.l $687504,x
    bne Native
    lda.b $80
    cmp.l $687506,x
    bne Native
    lda.b $4b
    and.w #$ff
    cmp.l $68750e,x
    bne Native
    phx
    lda.l $687510,x
    tax
Wait:
    dex
    bne Wait
    plx
    phx
    sep #$20
    cpx.w #37
    bcs One
    inc.b $aa
One:
    inc.b $aa
    inc.b $7e
    inc.b $7e
    jsl $feaada
    inc.b $64
    dec.b $aa
    dec.b $7e
    dec.b $7e
    rep #$30
    plx
    sta.b 3,s
    cpx.w #37
    bcs Single
    sep #$20
    dec.b $aa
    rep #$20
Single:
    phy
    phb
    lda.l $687508,x
    pha
    lda.l $68750a,x
    tay
    phy
    lda.l $68750c,x
    tax
    .db $a3,$03
    .db $54,$7e,$68
    pla
    clc
    adc.w #$0200
    tay
    pla
    .db $54,$7e,$68
    plb
    ply
    plx
    pla
    plp
    ldx.b $aa
    rtl
