; Extended 4F 5C fallback after the Radom guard. Enter with A8 and X16.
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
.ORG $3800
    lda.b $7a
    cmp.b #$fc
    bne Stock
    lda.b $77
    bne Stock
    rep #$20
    lda.b $78
.IFDEF ShowReport
    cmp.w #$3287
    beq Report
.ENDIF
    cmp.w #$3239
    bne Other
    lda.b $7b
    cmp.w #$327d
    bne Other
    lda.w $d51b
    cmp.w #$0b4b
    bne Other
    lda.w #$3400
    sta.b $78
    lda.w #SpeechLimit
    sta.b $7b
    ldx.w #$0056
    sep #$20
    lda.b #$53
    sta.b $7a
    jml $c02095
.IFDEF ShowReport
Report:
    lda.b $7b
    cmp.w #$32c7
    bne Other
    lda.w $d51b
    cmp.w #$085d
    bne Other
    lda.w #$2fff
    sta.b $78
    lda.w #ReportLimit
    sta.b $7b
    sep #$20
    lda.b #$53
    sta.b $7a
    jml $c01c7a
.ENDIF
Other:
    sep #$20
Stock:
    jml $c01c8c

; Unrecognized bank 53 name. Pre-existing callers have already returned.
.ORG $3900
    lda.w $d520
    cmp.w #SpeechLimit
    bne Fallback
    lda.w $d51b
    cmp.w #$0b4b
    bne Fallback
    lda.w $d51d
    cmp.w #Baron
    beq Title
    cmp.w #Godwin
    bne Fallback
    lda.b $7b
    cmp.w #$d572
    bne Fallback
    lda.w $d56d
    cmp.w #$d9cf
    bne Fallback
    lda.w $d56f
    cmp.w #$b084
    bne Fallback
    lda.w $d570
    cmp.w #$aeb0
    bne Fallback
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #5
    bcs Fallback
    inc a
    inc a
    bra Copy
Title:
    lda.b $7b
    cmp.w #$d571
    bne Fallback
    lda.w $d56d
    cmp.w #$1621
    bne Fallback
    lda.w $d56f
    cmp.w #$6621
    bne Fallback
    lda.b $78
    cmp.w #$d56f
    beq First
    cmp.w #$d571
    bne Fallback
    lda.w #1
    bra Copy
First:
    lda.w #0
    bra Copy
Fallback:
    jml $54212a
Copy:
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Loop:
    lda.l $533a00,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Loop
    jml $fa5cac
