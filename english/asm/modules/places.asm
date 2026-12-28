; File and party readers both leave 2 * place ID in $38 and supply
; the plane destination in $0a. Preserve their A8 / XY16 convention.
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
.ORG $29ed
Place:
    php
    jsl $e26000
    bcs Drawn
    plp
    jmp $fad0
Drawn:
    plp
    rts
.ORG $6000
    phx
    ldx.b $38
    cpx.w #188
    bcs Skip
    cpx.w #114
    bne English
Skip:
    plx
    clc
    rtl
English:
    phy
    rep #$20
    lda.l $e26100,x
    tax
    ldy.b $0a
    tya
    clc
    adc.w #640
    sta.b $06
    ; A zero offset repeats the blank tile to the end of the row.
Tile:
    lda.l $e20000,x
    beq Blank
    inx
    inx
Blank:
    phx
    tax
    sep #$20
    lda.l $ccea00,x
    sta.w $2b28,y
    lda.l $ccea01,x
    sta.w $2b2a,y
    lda.l $ccea02,x
    sta.w $2b2c,y
    lda.l $ccea03,x
    sta.w $2b2e,y
    lda.l $ccea04,x
    sta.w $2b30,y
    lda.l $ccea05,x
    sta.w $2b32,y
    lda.l $ccea06,x
    sta.w $2b34,y
    lda.l $ccea07,x
    sta.w $2b36,y
    plx
    rep #$20
    tya
    clc
    adc.w #16
    tay
    cpy.b $06
    bne Tile
    stz.b $12
    sep #$20
    ply
    plx
    sec
    rtl
