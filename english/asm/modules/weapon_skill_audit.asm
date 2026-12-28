; Entered via JML at 5A:00CC when the existing 9-ID lookup misses.
; Original X on the stack. X = low byte of the FD skill pointer. M16/X16.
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
.ORG $0000
    lda.l $5b0100,x
    cmp.b $75
    bne Native
    lda.l $5b0200,x
    beq Native
    tax
    phy
    phb
    lda.b $0a
    clc
    adc.w #$2b28
    tay
    lda.w #639
    .db $54,$7e,$5b
    plb
    ply
    plx
    lda.b $0a
    clc
    adc.w #640
    sta.b $06
    sep #$20
    sec
    rtl
Native:
    plx
    sep #$20
    lda.b #$fd
    clc
    rtl
