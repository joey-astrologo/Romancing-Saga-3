; Eight-byte name -> 512-byte menu upload. $75..77 source pointer,
; $0A destination byte offset. Return final offset $06 and pen in A.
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
.ORG $3280
Render:
    php
    rep #$20
    phx
    phy
    lda.b $12
    pha
    lda.b $14
    pha
    lda.b $16
    pha
    lda.b $18
    pha
    lda.b $1a
    pha
    lda.b $0a
    sta.b $06
    tax
    clc
    adc.w #128
    sta.b $14
Clear:
    stz.w $2b28,x
    stz.w $2ba8,x
    stz.w $2c28,x
    stz.w $2ca8,x
    inx
    inx
    cpx.b $14
    bcc Clear
    stz.b $12
    ldy.w #0
Letters:
    lda.b [$75],y
    and.w #255
    cmp.w #$50
    beq Finish
    phy
    jsr Glyph
    ply
    iny
    cpy.w #8
    bcc Letters
Finish:
    lda.b $06
    clc
    adc.w #512
    sta.b $06
    ldx.b $12
    pla
    sta.b $1a
    pla
    sta.b $18
    pla
    sta.b $16
    pla
    sta.b $14
    pla
    sta.b $12
    txa
    ply
    plx
    plp
    rtl

; A16 character, pen $12, destination $06.
Glyph:
    tax
    lda.l $c52d00,x
    and.w #255
    cmp.w #$ff
    bne Plot
    rts
Plot:
    tax
    lda.b $12
    and.w #7
    sta.b $14
    lda.b $12
    and.w #$f0
    asl a
    asl a
    clc
    adc.b $06
    tay
    lda.b $12
    bit.w #8
    beq Left
    tya
    clc
    adc.w #16
    tay
    adc.w #48
    bra Both
Left:
    tya
    clc
    adc.w #16
Both:
    sta.b $16
    lda.l $fa5a80,x
    and.w #255
    clc
    adc.b $12
    sta.b $12
    txa
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
Rows:
    lda.l $edd002,x
    beq Advance
    asl a
    phx
    ldx.b $14
    beq Aligned
Shift:
    lsr a
    dex
    bne Shift
Aligned:
    ldx.b $16
    sep #$20
    ora.w $2b28,x
    sta.w $2b28,x
    xba
    ora.w $2b28,y
    sta.w $2b28,y
    rep #$20
    plx
Advance:
    iny
    iny
    inc.b $16
    inc.b $16
    inx
    inx
    inx
    inx
    txa
    and.w #31
    bne Rows
    txa
    bit.w #32
    beq Complete
    tya
    clc
    adc.w #16
    tay
    lda.b $16
    adc.w #16
    sta.b $16
    bra Rows
Complete:
    rts

.ORG $33a0
; Add a cursor at X to the live keyboard row using color index 3.
; Called in A16 with the selected character.
Preview:
    pha
    lda.b $12
    pha
    lda.b $14
    pha
    lda.b $16
    pha
    lda.w #1
    sta.b $06
    stx.b $12
    lda 7,s
    jsr Glyph
    pla
    sta.b $16
    pla
    sta.b $14
    pla
    sta.b $12
    pla
    ldx.w #318
    sep #$20
Merge:
    lda.w $2b29,x
    ora.w $2b28,x
    sta.w $2b28,x
    dex
    dex
    bpl Merge
    rep #$20
    rtl

.ORG $33f0
Confirm:
    jsl $ef3280
    phx
    ldx.w #1
Timing:
    dex
    bne Timing
    plx
    rtl
