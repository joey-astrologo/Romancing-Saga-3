; First-depth place expansion. Keep the fast path for other banks.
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
.ORG $c3c0
    cmp.b #$ed
    beq Camp
    jml $fa5b90
Camp:
    rep #$20
    lda.w $d51b
    cmp.w #$0852
    bne Fallback
    lda.w $d520
    cmp.w #$6a92
    bne Fallback
    lda.w $d51d
    cmp.w #Podorui
    beq Place
Fallback:
    sep #$20
    lda.w $d51f
    jml $e15850
Place:
    lda.b $7b
    cmp.w #$d572
    bne Fallback
    lda.w $d56d
    cmp.w #$d9e3
    bne Fallback
    lda.w $d56f
    cmp.w #$aae5
    bne Fallback
    lda.w $d570
    cmp.w #$83aa
    bne Fallback
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #5
    bcs Fallback
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Next:
    lda.l $edc440,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Next
    jml $fa5cac
