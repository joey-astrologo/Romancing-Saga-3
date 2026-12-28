; B6B defaults in low bank 53. The direct caller enters only after
; comparing against the Caldawing event and missing. A is 16-bit.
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
.ORG $7a00
    ldx.w #0
    bra Check
.ORG $7a10
    ; Deeper names enter with A8 after the 55 reader missed.
    lda.b $77
    cmp.b #3
    bne Exit
    lda.w $d529
    cmp.b #$53
    beq Nested
Exit:
    jml $fa5b90
Nested:
    rep #$20
    lda.w $d51b
    ldx.w #5
Check:
    cmp.w #$0b6b
    beq Valid
    sep #$20
    bra Exit
Valid:
    lda.w $d525,x
    cmp.w #Limit
    bne Reject
    lda.w $d522,x
    cmp.w #ItemReturn
    beq Sword
    cmp.w #CityReturn
    bne Reject
    lda.b $7b
    cmp.w #$d571
    bne Reject
    lda.w $d56d
    cmp.w #$82ac
    bne Reject
    lda.w $d56f
    cmp.w #$98e5
    bne Reject
    ldy.w #$7d80
    bra Position
Sword:
    lda.b $7b
    cmp.w #$d573
    bne Reject
    lda.w $d56d
    cmp.w #$8ea0
    bne Reject
    lda.w $d56f
    cmp.w #$ab87
    bne Reject
    lda.w $d571
    cmp.w #$d983
    bne Reject
    ldy.w #$7c00
Position:
    lda.b $78
    cmp.b $7b
    beq Index
    bcs Reject
Index:
    sec
    sbc.w #$d56e
    bcc Reject
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sty.w $d33f
    clc
    adc.w $d33f
    tax
    ldy.w #0
Copy:
    lda.l $530000,x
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
