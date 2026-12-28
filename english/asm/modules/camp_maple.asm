; First-depth, ED:852 only. The Japanese lookup fills the normal WRAM buffer.
; The cursor points past the decoded glyph, including any lead byte.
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
.ORG $9b80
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
    cmp.w #BrotherAddr
    beq Brother
Fallback:
    sep #$20
    lda.w $d51f
    jml $efc5d0
Brother:
    lda.b $7b
    cmp.w #$d571
    bne Fallback
    lda.w $d56d
    cmp.w #$2155
    bne Fallback
    lda.w $d56f
    cmp.w #$ed29
    bne Fallback
    lda.b $78
    cmp.w #$d56e
    beq First
    sec
    sbc.w #$d56f
    beq Fallback
    cmp.w #3
    bcs Fallback
    bra Copy
First:
    lda.w #0
    ; The first 48 pixels match the three existing Brother blocks.
Copy:
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Next:
    lda.l $ed9e00,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Next
    jml $fa5cac
