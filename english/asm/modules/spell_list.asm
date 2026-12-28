; Atlas skill hook. Entries are address, count, 24-bit mask source,
; number of 8-pixel strips and bottom scanline. DB is WRAM on a hit.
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
.ORG $F300
    php
    phx
    phy
    phb
    lda.b $77
    cmp.b #$fd
    bne Miss
    rep #$20
    ; Skip Atlas's technique readers without a full spell scan.
    lda.b $75
    cmp.w #$2e64
    bcc Miss
    cmp.w #$3008
    bcc Names
    cmp.w #$6c99
    bcc Miss
    cmp.w #$70a8
    bcs Miss
    ldx.w #328
    bra Scan
Names:
    ldx.w #0
Scan:
    lda.b $75
    cmp.l $ebf500,x
    beq Found
    txa
    clc
    adc.w #8
    tax
    cpx.w #872
    bcc Scan
Miss:
    plb
    ply
    plx
    plp
    clc
    rtl
Found:
    sep #$20
    lda.l $ebf502,x
    cmp.b $06
    bne Miss
    lda.b #$7e
    pha
    plb
    lda.l $ebf505,x
    sta.b $7a
    rep #$20
    lda.l $ebf503,x
    sta.b $78
    lda.l $ebf506,x
    sta.b $12
    lda.b $06
    and.w #$ff
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b $0a
    sta.b $06
    ldx.b $0a
    ldy.w #0
    sep #$20
Strip:
    stz.w $2b28,x
    lda [$78],y
    iny
    sta.w $2b2a,x
    lda [$78],y
    iny
    sta.w $2b2c,x
    lda [$78],y
    iny
    sta.w $2b2e,x
    lda [$78],y
    iny
    sta.w $2b30,x
    lda [$78],y
    iny
    sta.w $2b32,x
    lda [$78],y
    iny
    sta.w $2b34,x
    lda [$78],y
    iny
    sta.w $2b36,x
    lda [$78],y
    iny
    sta.w $2b48,x
    lda [$78],y
    iny
    sta.w $2b4a,x
    lda [$78],y
    iny
    sta.w $2b4c,x
    lda [$78],y
    iny
    sta.w $2b4e,x
    lda.b $13
    cmp.b #12
    bcc Blank12
    lda [$78],y
    iny
    sta.w $2b50,x
    lda.b $13
    cmp.b #13
    bcc Blank13
    lda [$78],y
    iny
    sta.w $2b52,x
    lda.b $13
    cmp.b #14
    bcc Blank14
    lda [$78],y
    iny
    sta.w $2b54,x
    bra Base
Blank12:
    stz.w $2b50,x
Blank13:
    stz.w $2b52,x
Blank14:
    stz.w $2b54,x
Base:
    stz.w $2b56,x
    bra Advance
Empty:
    lda.b #0
    sta.w $2b28,x
    sta.w $2b2a,x
    sta.w $2b2c,x
    sta.w $2b2e,x
    sta.w $2b30,x
    sta.w $2b32,x
    sta.w $2b34,x
    sta.w $2b36,x
    sta.w $2b48,x
    sta.w $2b4a,x
    sta.w $2b4c,x
    sta.w $2b4e,x
    sta.w $2b50,x
    sta.w $2b52,x
    sta.w $2b54,x
    sta.w $2b56,x
Advance:
    rep #$20
    txa
    clc
    adc.w #16
    bit.w #16
    bne Across
    adc.w #32
Across:
    tax
    sep #$20
    cpx.b $06
    bcs Finish
    lda.b $12
    beq Empty
    dec.b $12
    beq Empty
    jmp Strip
Finish:
    rep #$20
    stz.b $12
    plb
    ply
    plx
    plp
    sec
    rtl
