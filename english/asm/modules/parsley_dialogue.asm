; Unclaimed 4F 5C after the FC:3239 check, entering A8/X16.
; Preserve X and width on a miss, use the native speaker on a hit.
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
.ORG $6d80
    lda.b $7a
    cmp.b #$fb
    bne Stock
    rep #$20
    lda.b $78
    cmp.w #$3408
    beq Companion
    cmp.w #$1c58
    bne Other
    lda.w $d51b
    cmp.w #$043d
    bne Other
    lda.b $7b
    cmp.w #$1c72
    bne Other
    sep #$20
    lda.b $77
    bne Stock
    rep #$20
    lda.w #$6d20
    ldx.w #$6d7c
    bra Speaker
Companion:
    lda.w $d51b
    cmp.w #$0494
    bne Other
    lda.b $7b
    cmp.w #$3460
    bne Other
    sep #$20
    lda.b $77
    cmp.b #2
    bne Stock
    rep #$20
    lda.w #$6464
    ldx.w #$6547
Speaker:
    sta.b $78
    stx.b $7b
    ldx.w #$0056
    sep #$20
    lda.b #$53
    sta.b $7a
    jml $c02095
Other:
    sep #$20
Stock:
    jml $c01c8c
