; C2:EF2C handles Y in the field formation list. Only that panel uses these hooks.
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
.ORG $4200
Size:
    phy
    phx
    lda.b #0
    xba
    lda.b $2a
    clc
    adc.b #1
    tay
    lda.b ($a2),y
    and.b #$7f
    cmp.b #32
    bcs Default
    tax
    lda.l $704300,x
    bne HaveSize
Default:
    lda.b #10
HaveSize:
    sta.b $80
    plx
    ply
    rtl

.ORG $4240
Draw:
    phx
    phy
    lda.b #0
    xba
    lda.b $38
    and.b #$7f
    cmp.b #32
    bcs Native
    tax
    lda.l $704300,x
    beq Native
    rep #$20
    txa
    asl a
    asl a
    tax
    phb
    lda.l $704400,x
    pha
    lda.l $704380,x
    pha
    lda.l $704382,x
    plx
    ldy.w #$8a40
    pha
    .db $54,$7e,$70
    ldy.w #$8c40
    pla
    pha
    .db $54,$7e,$70
    pla
    plx
    pha
    ldy.w #$8e40
    pla
    pha
    .db $54,$7e,$70
    ldy.w #$9040
    pla
    .db $54,$7e,$70
    plb
    lda.b $38
    and.w #$007f
    asl a
    tax
    lda.l $704320,x
Wait:
    dec a
    bne Wait
    sep #$20
    ply
    plx
    rtl
Native:
    ply
    plx
    jml $feb6a5
