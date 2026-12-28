; Preserve the seven supported ages in the last two blank title cells.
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
.ORG $2b00
Age:
    lda.w $f000
    and.w #255
    xba
    lsr a
    tax
    clc
    adc.w #$2d10
    phx
    phb
    tax
    ldy.w #$2cb8
    .REPT 7 INDEX col
        stz.w $2caa+col*2
    .ENDR
    .REPT 3 INDEX col
        stz.w $2d22+col*2
    .ENDR
    lda.b $06
    lda.w #105
    .db $54,$7e,$5c
    plb
    plx
    ldy.w #$0200
    rtl

.ORG $2b60
Left:
    lda.b #0
    php
    rep #$20
    lda.w #$23c6
    sta.w $3fe1
    inc a
    inc a
    sta.w $3fe3
    inc a
    inc a
    sta.w $3fe5
    inc a
    inc a
    sta.w $3fe7
    plp
    bra Title
.ORG $2b90
Right:
    lda.b #0
    ldy.w #7
More:
    dey
    bne More
    nop
    nop
    nop
    nop
    nop
    bra Title
Title:
    ; Six visible title cells followed by two blank references.
    php
    phx
    rep #$20
    ldy.w #$03ae
    ldx.b $10
    lda.b $06
    and.w #255
    sta.b $06
    lda.b $08
    and.w #255
    .REPT 5
        asl a
    .ENDR
    clc
    adc.b $06
    adc.b $0a
    sta.w $3fde,x
    lda.b $0c
    sta.w $3fe0,x
    .REPT 12 INDEX col
        lda.w #$23ae+col*2
        sta.w $3fe1+col*2,x
    .ENDR
    lda.w #$2000
    .REPT 4 INDEX col
        sta.w $3ff9+col*2,x
    .ENDR
    sta.b $3c
    stz.b $3a
    lda.w #$23ce
    ; Original pointer is 03ce without the priority bit.
    and.w #$03ff
    sta.b $38
    sta.b $0e
    lda.w #$00ff
    sta.w $4001,x
    txa
    clc
    adc.w #35
    sta.b $10
    ldx.w #89
Wait:
    dex
    bne Wait
    plx
    plp
    rtl
