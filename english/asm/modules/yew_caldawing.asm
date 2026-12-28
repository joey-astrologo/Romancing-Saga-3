; Second-depth WRAM expansion. Entry A8 is the caller bank, X16.
; Bank FC has already taken the original path.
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
.ORG $6000
    cmp.b #$53
    bne Original
    rep #$20
    lda.w $d51b
    cmp.w #$0851
    bne Reject
    lda.w $d522
    cmp.w #Resume
    bne Reject
    lda.w $d525
    cmp.w #Limit
    bne Reject
    lda.b $7b
    cmp.w #$d574
    bne Reject
    lda.w $d56d
    cmp.w #$aacb
    bne Reject
    lda.w $d56f
    cmp.w #$84d5
    bne Reject
    lda.w $d571
    cmp.w #$ae83
    bne Reject
    lda.w $d572
    cmp.w #$cdae
    bne Reject
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #7
    bcs Reject
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Copy:
    lda.l $536200,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
Reject:
    sep #$20
Original:
    jml $fa5b90
