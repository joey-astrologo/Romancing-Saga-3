; Spell rows with measured actor, source pointer, command width and coordinates.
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
.ORG $f000
; A = actor pointer, reached only after the first Water of Life, Squall
; and Thomas checks in the FD command dispatcher.
    cmp.w #$154c
    bne Other
    lda.b $aa
    cmp.w #$2f7c
    bne Other
    lda.b $7e
    cmp.w #$0404
    bne Other
    lda.b $80
    cmp.w #6
    bne Other
    lda.w $1672
    cmp.w #$1b15
    bne Other
    lda.b $b8
    cmp.w #$2300
    bne Other
    jmp $7a35
Other:
    jmp $5000

.ORG $f040
; Thomas's second command has two extra tile rows in front of its buffer.
    cmp.w #$0604
    bne Old
    lda.b $9e
    cmp.w #$1579
    bne Old
    lda.b $80
    cmp.w #7
    bne Old
    lda.w $1672
    cmp.w #$1b15
    bne Old
    lda.b $b8
    cmp.w #$2480
    bne Old
    phx
    ldx.w #126
Squall:
    lda.l $5b5100,x
    sta.l $7e8e40,x
    lda.l $5b5180,x
    sta.l $7e9040,x
    dex
    dex
    bpl Squall
    plx
Old:
    jmp $5030

.ORG $f090
; A = actor pointer for a non-Thomas speech fallback.
    cmp.w #$154c
    bne Fallback
    lda.b $aa
    cmp.w #$2f7c
    bne Fallback
    lda.b $7e
    cmp.w #$0b14
    bne Fallback
    lda.b $80
    cmp.w #8
    bne Fallback
    lda.w $1672
    cmp.w #$1b15
    bne Fallback
    lda.b $b8
    cmp.w #$2300
    bne Fallback
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Fallback
    rep #$20
    pla
    plp
    jsl $feaada
    php
    rep #$20
    pha
    phx
    ldx.w #174
Sunshine:
    lda.l $5bf200,x
    sta.l $7e9910,x
    lda.l $5bf2b0,x
    sta.l $7e9b10,x
    dex
    dex
    bpl Sunshine
    dec.b $7e
    dec.b $7e
    jmp $59c2
Fallback:
    jmp $50d4
