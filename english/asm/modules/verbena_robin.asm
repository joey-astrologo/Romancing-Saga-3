; Additional speech cases after Dill and Orchid. P and A are saved.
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
.ORG $b210
    cmp.w #$2b62
    beq Verify
    cmp.w #$2b94
    beq Verify
    cmp.w #$2ba8
    bne Original
Verify:
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Original
    lda 4,s
    cmp.w #$cc1d
    bne Original
    lda 5,s
    cmp.w #$c2cc
    bne Original
    lda.l $7ed51b
    cmp.w #$0b3c
    bne Original
    lda.b $9e
    cmp.w #$155b
    bne Original
    lda.b $aa
    cmp.w #$2b62
    beq Feint
    cmp.w #$2b94
    beq Pierce
    lda.b $7e
    cmp.w #$130d
    bne Original
    lda.b $80
    cmp.w #12
    beq Mark
Original:
    jml $5ef958
Feint:
    lda.b $7e
    cmp.w #$1312
    bne Original
    lda.b $80
    cmp.w #7
    beq Mark
    bra Original
Pierce:
    lda.b $7e
    cmp.w #$130e
    bne Original
    lda.b $80
    cmp.w #11
    bne Original
Mark:
    jml $5ede84
.ORG $b290
    lda.b $80
    cmp.w #7
    beq CopyFeint
    cmp.w #11
    beq CopyPierce
    jmp $b380
CopyFeint:
    jmp $b300
CopyPierce:
    jmp $b340
