; $5D:9053. The previous name gate tests FD, 8 and ID minus 33.
; A negative difference from $1588 fits newly translated IDs 8..32.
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
.ORG $8000
    cmp.w #$ff38
    bcc Native
    bit.w #7
    bne Native
    lda.b $77
    and.w #$00ff
    cmp.w #$00fd
    bne Native
    lda.b $06
    cmp.w #8
    bne Native
    lda.b $75
    sec
    sbc.w #$14c0
    cmp.w #$c8
    bcs Native
    bit.w #7
    bne Native
    .REPT 6
        asl a
    .ENDR
    clc
    adc.w #$8200
    tax
    lda.b $0a
    clc
    adc.w #$2b28
    tay
    phb
    lda.w #511
    .db $54,$7e,$4b
    plb
    ; Young boy (ID 9) and Minstrel (17) consume two or one
    ; two-byte glyphs respectively in the original menu reader.
    ldx.w #252
    lda.b $75
    cmp.w #$14c8
    beq Two
    cmp.w #$1508
    bne Balance
One:
    dex
    bra Balance
Two:
    dex
    dex
    dex
    bit.b $0a
Balance:
    dex
    bne Balance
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
