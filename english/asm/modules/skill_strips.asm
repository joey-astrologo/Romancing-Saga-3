; Ridge experiment, enter with A = number of strips and height.
; Each strip has its own long address. Save the original FD source and
; keep the pointer list in $78. Y is the byte offset in the list.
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
.ORG $F363
    sta.b $12
    pei ($75)
    pei ($76)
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
    rep #$20
    lda [$78],y
    sta.b $75
    iny
    iny
    sep #$20
    lda [$78],y
    sta.b $77
    iny
    phy
    ldy.w #0
    stz.w $2b28,x
    lda [$75],y
    iny
    sta.w $2b2a,x
    lda [$75],y
    iny
    sta.w $2b2c,x
    lda [$75],y
    iny
    sta.w $2b2e,x
    lda [$75],y
    iny
    sta.w $2b30,x
    lda [$75],y
    iny
    sta.w $2b32,x
    lda [$75],y
    iny
    sta.w $2b34,x
    lda [$75],y
    iny
    sta.w $2b36,x
    lda [$75],y
    iny
    sta.w $2b48,x
    lda [$75],y
    iny
    sta.w $2b4a,x
    lda [$75],y
    iny
    sta.w $2b4c,x
    lda [$75],y
    iny
    sta.w $2b4e,x
    lda [$75],y
    iny
    sta.w $2b50,x
    lda [$75],y
    iny
    sta.w $2b52,x
    lda [$75],y
    sta.w $2b54,x
    ply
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
    pla
    sta.b $76
    pla
    sta.b $75
    stz.b $12
    plb
    ply
    plx
    plp
    sec
    rtl
