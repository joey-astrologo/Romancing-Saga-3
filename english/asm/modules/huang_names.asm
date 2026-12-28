; A8, X/Y16. B2E supplies the same roster to the pub and the final gate.
; The caller can be one level deeper when A17 enters A1A.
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
.ORG $1194
    cmp.b #4
    bne Exit
    lda.b $7a
    cmp.b #$7e
    bne Exit
    lda.w $d52e
    cmp.b #$fc
    bne Exit
    lda.w $d529
    cmp.b #$67
    bne Exit
    ldx.w #5
    bra Gate
.ORG $11b1
    cmp.b #$53
    bne Other
    jmp $101c
Other:
    cmp.b #$67
    bne Exit
    ldx.w #0
Gate:
    rep #$20
    lda.w $d51b
    cmp.w #$0b2e
    bne Miss
    lda.w $d522,x
    cmp.w #$0884
    bne Miss
    lda.w $d525,x
    cmp.w #$08a4
    bne Miss
    lda.w $d52a,x
    cmp.w #$c666
    bne Miss
    lda.w $d527,x
    ldx.w #8
Find:
    cmp.l $691180,x
    beq Found
    dex
    dex
    bpl Find
Miss:
    sep #$20
Exit:
    jml $fa5b90
Found:
    jmp $1054
