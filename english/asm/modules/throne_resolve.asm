; Continue the existing bank-53 fallback without changing earlier successes.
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
.ORG $6f80
    lda.w $d51b
    cmp.w #$0b6c
    bne Reject
    lda.w $d522,x
    cmp.w #ItemReturn
    bne Reject
    lda.w $d525,x
    cmp.w #Limit
    bne Reject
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
    ldy.w #$6e00
    jmp $7a85
Reject:
    sep #$20
    jml $fa5b90
