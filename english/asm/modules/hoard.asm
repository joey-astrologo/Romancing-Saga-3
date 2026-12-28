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
.ORG $9500
; FD outside Zweig. A16 X16 DB=7E. Match the bank, exclusive end and
; lower bound of the active script before expanding any treasure token.
    lda.b $7a
    and.w #$ff
    cmp.w #$56
    beq Item
    cmp.w #$48
    bne Reject
    ldx.w #32
    bra Search
Item:
    ldx.w #8
Search:
    lda.b $7b
    cmp.l $499400,x
    beq Found
    cpx.w #12
    beq Reject
    dex
    dex
    dex
    dex
    bpl Search
Reject:
    lda.w #$007d
    jml $67a2a2
Found:
    lda.b $78
    cmp.l $499402,x
    bcc Reject
    cmp.b $7b
    bcs Reject
    cpx.w #12
    bcc Title
    jml $75f625
Title:
    lda.w $ef01
    and.w #$ff
    asl a
    asl a
    tax
    lda.b [$78]
    and.w #$ff
    cmp.w #$80
    bcc Reject
    beq Bare
    cmp.w #$83
    bcs Reject
    inx
    inx
Bare:
    lda.l $499000,x
    pha
    tya
    clc
    adc.b $01,s
    tax
    pla
    lda.l $490000,x
    and.w #$ff
    cmp.w #$ff
    beq Done
    cpy.w #8
    bne Ink
    cmp.w #3
    bne Ink
    lda.b [$78]
    and.w #$ff
    cmp.w #$82
    beq Upper
    lda.w #3
    bra Ink
Upper:
    lda.w #54
Ink:
    iny
    dec.b $78
    jml $67a2a2
Done:
    inc.b $78
    jml $67a282
