; First-depth names outside the FC actor routes. A still holds the saved bank.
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
.ORG $5960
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
    cmp.w #Place
    beq Loanne
    cmp.w #Actor
    beq Monika
Fallback:
    sep #$20
    lda.w $d51f
Original:
    jml $e15e00
Loanne:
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
    bra Copy
Monika:
    lda.b $7b
    cmp.w #$d570
    bne Fallback
    lda.w $d56d
    cmp.w #$97a4
    bne Fallback
    lda.w $d56e
    cmp.w #$8797
    bne Fallback
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #3
    bcs Fallback
    ; The last default-name tile includes its period. Skip the native
    ; sentence end used by an edited name, landing directly on the pause.
    cmp.w #2
    bne Spelling
    inc.w $d51d
Spelling:
    clc
    adc.w #4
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
    lda.l $e15c00,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Next
    jml $fa5cac
