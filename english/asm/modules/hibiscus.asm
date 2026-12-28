; At the existing depth-two / depth-three bank 53 fallback, X=0 or 5.
; Draw only the number buffer returned to our government status event.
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
.ORG $d900
    ; Only the exact 0913 event may convert a number. Verify the
    ; active event again because unrelated B6C rejections can also
    ; arrive with arbitrary A.
    lda.w $d51b
    cmp.w #$0913
    bne Miss
    lda.w $d525,x
    cmp.w #Limit
    bne Miss
    lda.w $d522,x
    cmp.w #Exact
    beq Units
    cmp.w #Thousands
    beq Big
    cmp.w #Millions
    bne Miss
    lda.b $7b
    cmp.w #$d571
    bne Miss
    lda.w #$0000
    sta.b $96
    bra Amount
Big:
    lda.b $7b
    cmp.w #$d579
    bne Miss
    lda.b $78
    cmp.w #$d56f
    bne Leading
    inc.b $78
    inc.b $78
Leading:
    lda.w #$0006
    sta.b $96
    bra Amount
Units:
    lda.b $7b
    cmp.w #$d577
    bne Miss
    lda.w #$0002
    sta.b $96
    bra Amount
Miss:
    sep #$20
    jml $5d8090

Amount:
    lda.b $78
    cmp.w #$d56f
    bcc Miss
    cmp.b $7b
    beq Last
    bcs Miss
    bra Paint
Last:
    cmp.w #$d579
    beq Many
    cmp.w #$d577
    bne Paint
    lda.w $d56d
    ora.w $d56f
    ora.w $d571
    ora.w $d573
    cmp.w #$0020
    bne Ordinary
    lda.w $d575
    cmp.w #$0123
    bne Ordinary
    lda.w #Singular
    bra Return
Ordinary:
    lda.w #Thousands
    bra Return
Many:
    lda.w #Plural
Return:
    sta.w $d522,x
Paint:
    lda.b $7b
    sec
    sbc.b $78
    asl a
    asl a
    asl a
    clc
    adc.w #7
    sta.b $93
    ldx.w #62
Clear:
    stz.w $d33f,x
    dex
    dex
    bpl Clear
    lda.b $7b
    sec
    sbc.w #$d56f
    tay
    cpy.w #2
    bne TestBig
    ; Four Bold digits share two cells. Fit the leading comma when needed.
    jsr MillionZero
    jsr MillionZero
    bra Next
TestBig:
    cpy.w #10
    bne Next
    jsr ZeroDigit
    jsr ZeroDigit
    jsr ZeroDigit
    jsr Comma
    jsr ZeroDigit
Next:
    lda.w $d56d,y
    cmp.w #$0020
    beq Done
    cpy.b $96
    bne Digit
    cpy.w #0
    bne NormalComma
    lda.b $93
    clc
    adc.w #4
    sta.b $93
    lda.w #28
    jsr Plot
    lda.b $93
    sec
    sbc.w #7
    sta.b $93
    bra Digit
NormalComma:
    jsr Comma
Digit:
    lda.w $d56d,y
    xba
    and.w #$00ff
    cmp.w #10
    bcs Done
    tax
    lda.l $6b0000+Numbers,x
    and.w #$00ff
    jsr Plot
    lda.b $7b
    cmp.w #$d571
    bne Regular
    lda.b $93
    sec
    sbc.w #7
    bra Stepped
Regular:
    lda.b $93
    sec
    sbc.w #Pitch
Stepped:
    sta.b $93
    dey
    dey
    bpl Next
Done:
    jml $fa5cac
Numbers:
    .db 44,46,45,47,48,49,50,51,52,53
MillionZero:
    lda.w #44
    jsr Plot
    lda.b $93
    sec
    sbc.w #7
    sta.b $93
    rts
ZeroDigit:
    lda.w #44
    jsr Plot
    lda.b $93
    sec
    sbc.w #Pitch
    sta.b $93
    rts
Comma:
    lda.b $93
    clc
    adc.w #Pitch-4
    sta.b $93
    lda.w #28
    jsr Plot
    lda.b $93
    sec
    sbc.w #Pitch
    sta.b $93
    rts

; Same two planes and negative bearing handling as the dialogue masks.
Plot:
    ldx.b $93
    bmi Negative
    cpx.w #16
    bcs Skip
    bra Visible
Negative:
    cpx.w #$fff8
    bcc Skip
Visible:
    phy
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Row:
    lda.l $edd000,x
    sta.b $8d
    lda.l $edd002,x
    phx
    ldx.b $93
    bmi Left
    beq Placed
Right:
    lsr a
    lsr.b $8d
    dex
    bne Right
    bra Placed
Left:
    asl a
    asl.b $8d
    inx
    bne Left
Placed:
    plx
    sta.b $90
    sep #$20
    lda.b $8e
    ora.w $d33f,y
    sta.w $d33f,y
    lda.b $91
    ora.w $d340,y
    sta.w $d340,y
    lda.b $8d
    ora.w $d35f,y
    sta.w $d35f,y
    lda.b $90
    ora.w $d360,y
    sta.w $d360,y
    rep #$20
    inx
    inx
    inx
    inx
    iny
    iny
    cpy.w #32
    bne Row
    ply
Skip:
    rts
