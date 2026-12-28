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
.ORG $fa8f
; FF:FA8F. Ink in each dialogue mask is a 16-bit scanline.
Row:
    lda.l $edd006,x
    pei ($07)
    rts
Shift:
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    eor.w $0010,y
    sta.w $0010,y
    eor.b #$ff
    sta.w $0011,y
    xba
    eor.w $0000,y
    sta.w $0000,y
    eor.b #$ff
    sta.w $0001,y
    rep #$20
    inx
    inx
    inx
    inx
    iny
    iny
    dec.b $05
    bne Row
    rtl
.ORG $face
    lda.l $c0ff85,x
    and.w #$ff
    ldx.w #$9ce0
    cmp.w #8
    beq ClearSetup
    ldx.w #$9cf0
    bcc ClearSetup
    ldx.w #$9cc0
ClearSetup:
    lda.w #$ff00
Clear:
    sta.w $0000,x
    sta.w $0200,x
    inx
    inx
    cpx.w #$9d50
    bne Clear
    jml $efff86
.ORG $fb00
; EF:FF86. Compressed text uses the existing Bold alphabet.
Glyph:
    ldx.b $01
    cpx.w #128
    bcs Other
    lda.l $fded91,x
    bra Get
Other:
    lda.l $fa5f13,x
Get:
    and.w #$ff
    cmp.w #$ff
    beq Exit
    inc.b $01
    tax
    lda.b $03
    and.w #$0007
    eor.w #$0007
    clc
    adc.w #Shift-1
    sta.b $07
    lda.b $03
    and.w #$fff8
    asl a
    ora.w #$9c02
    tay
    lda.l $fa5a80,x
    and.w #$ff
    clc
    adc.b $03
    sta.b $03
    txa
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w #7
    sta.b $05
    jsl $fffa8f
    tya
    clc
    adc.w #$01f0
    tay
    lda.w #7
    sta.b $05
    jsl $fffa8f
    bra Glyph
Exit:
    tsc
    clc
    adc.w #8
    tcs
    pld
    plb
    ply
    plx
    pla
    plp
    rtl
.ORG $fc00
; C0:FF0D. Match the ordinary skill gain ending and solo position.
    php
    rep #$20
    pha
    phx
    phy
    lda.b $aa
    cmp.w #$9a5e
    bne Native
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Native
    lda.b $7f
    cmp.b #13
    bne Native
    rep #$20
    lda.b $3d
    and.w #$ff
    cmp.w #11
    bcs Native
    asl a
    asl a
    tax
    sep #$20
    lda.l $c0ff84,x
    cmp.b $7e
    bne Native
    lda.l $c0ff85,x
    cmp.b $80
    beq Render
Native:
    rep #$20
    ply
    plx
    pla
    plp
    jml $feaada
Render:
    phb
    lda.b #$7e
    pha
    plb
    rep #$20
    phd
    tsc
    sec
    sbc.w #8
    tcs
    tcd
    lda.l $c0ff86,x
    and.w #$ff
    sta.b $03
    lda.l $c0ff87,x
    and.w #$ff
    sta.b $01
    jml $ffface
