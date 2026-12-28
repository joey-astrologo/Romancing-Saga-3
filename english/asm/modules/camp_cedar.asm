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
.ORG $c5d0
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
    cmp.w #Loanne
    beq Place
Fallback:
    sep #$20
    lda.w $d51f
    jml $ed9b40
Place:
    lda.b $7b
    cmp.w #$d571
    bne Fallback
    lda.w $d56d
    cmp.w #$82ac
    bne Fallback
    lda.w $d56f
    cmp.w #$98e5
    bne Fallback
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #4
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
    lda.l $efc650,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Next
    jml $fa5cac
