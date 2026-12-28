; Enter from the Japanese fallback at C5:2A89. A16, X/Y16. Party
; and Equipment pass a pointer to an eight-byte FD record. Registration
; and custom lead names already took their normal paths before this point.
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
.ORG $9000
    lda.b $77
    and.w #$00ff
    cmp.w #$00fd
    bne Native
    lda.b $06
    cmp.w #8
    bne Native
    lda.b $75
    sec
    sbc.w #$1588
    cmp.w #$0040
    bcs Native
    bit.w #7
    bne Native
    .REPT 6
        asl a
    .ENDR
    clc
    adc.w #$9200
    tax
    lda.b $0a
    clc
    adc.w #$2b28
    tay
    phb
    lda.w #511
    .db $54,$7e,$5d
    plb
    ; Every one of the original eight-byte names has eight single-byte
    ; glyphs. Match the same fixed reader cost through the first fade.
    ldx.w #252
Balance:
    dex
    bne Balance
    bit.b $0a
    lda.w #8
    sta.b $14
    stz.b $12
    lda.b $0a
    clc
    adc.w #512
    sta.b $06
    rtl
Native:
    pea.w $2e7e
    jml $c5de2d
