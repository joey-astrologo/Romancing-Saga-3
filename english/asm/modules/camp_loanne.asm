; Caller only sends first-depth WRAM expansions here. Keep the previous
; FC comparison intact for Sarah and the tavern.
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
.ORG $5e00
    cmp.b #$ed
    beq Camp
    jml $fa5b90
Camp:
    rep #$20
    lda.w $d51b
    cmp.w #$0852
    bne Native
    lda.w $d51d
    cmp.w #$69f8
    bne Native
    lda.w $d520
    cmp.w #Limit
    bne Native
    lda.b $7b
    cmp.w #$d571
    bne Native
    lda.w $d56d
    cmp.w #$82ac
    bne Native
    lda.w $d56f
    cmp.w #$98e5
    bne Native
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #4
    bcs Native
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Copy:
    lda.l $e15f00,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
Native:
    sep #$20
    jml $fa5b90
