; $F9:9E49 regular motion and edit. $F9:9E50 leaves the grid.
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
.ORG $9e49
Live:
    lda.b #1
    bra Update
.ORG $9e50
Hide:
    lda.b #0
Update:
    pha
    lda.w $f300
    cmp.b #$50
    beq English
    cmp.b #$e6
    bcs English
    pla
    clc
    rtl
English:
    phx
    phy
    rep #$20
    lda.b $75
    pha
    lda.b $77
    pha
    lda.b $0a
    pha
    stz.b $0a
    lda.w #$f300
    sta.b $75
    lda.w #$007e
    sta.b $77
    jsl $ef3280
    tax
    pla
    sta.b $0a
    pla
    sta.b $77
    pla
    sta.b $75
    ; Entry flag at 5,s after saved X and Y.
    lda 5,s
    and.w #255
    beq Clear
    lda.w $3d89
    and.w #255
    cmp.w #8
    bcs Clear
    lda.b $1e
    and.w #255
    tay
    lda.w $3d85
    and.w #255
    beq Capitals
    tya
    clc
    adc.w #81
    tay
Capitals:
    phx
    tyx
    lda.l $fdfaed,x
    and.w #255
    plx
    jsl $ef33a0
    lda.w #$7c00
    bra Palette
Clear:
    lda.w #0
Palette:
    sta.w $3de0
    lda.w #$0103
    sta.w $3dde
    lda.w #$00ff
    sta.w $3de2
    lda.w #$0200
    sta.w $2b26
    lda.w #$3ef0
    sta.w $2b24
    ldx.b $10
    lda.w #$4c67
    sta.w $3fde,x
    lda.w #8
    sta.w $3fe0,x
    inx
    inx
    inx
    lda.w #$23de
Write:
    sta.w $3fde,x
    inc a
    inc a
    sta.w $3fe0,x
    inc a
    inc a
    inx
    inx
    inx
    inx
    cmp.w #$23fe
    bne Write
    lda.w #255
    sta.w $3fde,x
    stx.b $10
    ply
    plx
    sep #$20
    pla
    sec
    rtl
