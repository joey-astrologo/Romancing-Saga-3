; C5:CAAD after the native clear. D = 0600, DB = 7E, X/Y16.
; The twelve slots share the same four 512-byte DMA lanes.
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
.ORG $9880
    rep #$20
    lda.b $06
    and.w #$000f
    asl a
    tax
    lda.l $5998c0,x
    tax
    ldy.b $40
    sep #$20
    lda.b #$80
    sta.b $38
Next:
    lda.l $590000,x
    sta.w $2b28,y
    inx
    iny
    iny
    lda.l $590000,x
    sta.w $2b28,y
    inx
    iny
    iny
    dec.b $38
    bne Next
    rtl
