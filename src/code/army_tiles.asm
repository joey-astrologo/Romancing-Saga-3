; Four terminated streams. Bit seven selects literals
; over repeat runs. The stored length is count minus one.
; Jump sixteen bytes after each group of eight positions.
.BANK 3 SLOT 0
.ORG $235F
.SECTION "DecodeArmyFourPlanes" FORCE
DecodeArmyFourPlanes:
    stx.b $30
    stz.b $2C
    stz.b $2D
    ldy.w #$0000
StartArmyPlane:
    rep #$20
    lda.b $2C
    asl a
    tax
    lda.l ArmyPlaneOffsets,x
    clc
    adc.b $30
    tax
    sep #$20
    stz.b $2E
ReadArmyPlaneRun:
    lda [captionSource],y
    beq DecodeArmyFourPlanesAt88
    iny
    sta.b $32
    lda.b #$80
    trb.b $32
    bne DecodeArmyFourPlanesAt64
    inc.b $32
    lda [captionSource],y
    sta.b $34
    iny
RepeatArmyPlaneByte:
    lda.b $34
    sta.w $0000,x
    inx
    inx
    inc.b $2E
    dec.b $32
    beq DecodeArmyFourPlanesAt50
    lda.b $2E
    cmp.b #$08
    bne RepeatArmyPlaneByte
    stz.b $2E
    rep #$20
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    bra RepeatArmyPlaneByte
DecodeArmyFourPlanesAt50:
    lda.b $2E
    cmp.b #$08
    bne ReadArmyPlaneRun
    stz.b $2E
    rep #$20
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    bra ReadArmyPlaneRun
DecodeArmyFourPlanesAt64:
    inc.b $32
ReadArmyPlaneByte:
    lda [captionSource],y
    sta.w $0000,x
    iny
    inx
    inx
    inc.b $2E
    dec.b $32
    beq DecodeArmyFourPlanesAt50
    lda.b $2E
    cmp.b #$08
    bne ReadArmyPlaneByte
    stz.b $2E
    rep #$20
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    bra ReadArmyPlaneByte
DecodeArmyFourPlanesAt88:
    iny
    inc.b $2C
    lda.b $2C
    cmp.b #$04
    beq DecodeArmyFourPlanesAt94
    jmp.w StartArmyPlane
DecodeArmyFourPlanesAt94:
    rep #$20
    txa
    sec
    sbc.b $30
    sec
    sbc.w #$0011
    sta.b $2E
    sep #$20
    rts
DecodeArmyFourPlanesEnd:
.ENDS

; Save the VRAM address before decoding two streams.
.BANK 3 SLOT 0
.ORG $240A
.SECTION "LoadArmyTwoPlanes" FORCE
LoadArmyTwoPlanes:
    ldy.b $2C
    phy
    jsr.w DecodeArmyTwoPlanes
    bra SendArmyTileBuffer
LoadArmyTwoPlanesEnd:
.ENDS

; Decode all four, then use channel one to send
; the resulting byte count from bank 7F.
.BANK 3 SLOT 0
.ORG $2412
.SECTION "LoadArmyFourPlanes" FORCE
LoadArmyFourPlanes:
    ldy.b $2C
    phy
    jsr.w DecodeArmyFourPlanes
SendArmyTileBuffer:
    lda.b #$01
    sta.l $004310
    lda.b #$18
    sta.l $004311
    rep #$20
    lda.b $30
    sta.l $004312
    sep #$20
    lda.b #$7F
    sta.l $004314
    rep #$20
    lda.b $2E
    sta.l $004315
    pla
    sta.l VMADDL
    sep #$20
    lda.b #$02
    sta.l MDMAEN
    rts
LoadArmyFourPlanesEnd:
.ENDS

; Decode two interleaved streams using the same control
; bytes as the four-plane path. No gap after eight positions.
.BANK 3 SLOT 0
.ORG $244A
.SECTION "DecodeArmyTwoPlanes" FORCE
DecodeArmyTwoPlanes:
    stx.b $30
    stz.b $2C
    stz.b $2D
    ldy.w #$0000
DecodeArmyTwoPlanesLoop09:
    rep #$20
    lda.b $2C
    asl a
    tax
    lda.l ArmyPlaneOffsets,x
    clc
    adc.b $30
    tax
    sep #$20
    stz.b $2E
ReadArmyPairRun:
    lda [captionSource],y
    beq DecodeArmyTwoPlanesAt50
    iny
    sta.b $32
    lda.b #$80
    trb.b $32
    bne DecodeArmyTwoPlanesAt3E
    inc.b $32
    lda [captionSource],y
    sta.b $34
    iny
DecodeArmyTwoPlanesLoop2F:
    lda.b $34
    sta.w $0000,x
    inx
    inx
    inc.b $2E
    dec.b $32
    bne DecodeArmyTwoPlanesLoop2F
    bra ReadArmyPairRun
DecodeArmyTwoPlanesAt3E:
    inc.b $32
DecodeArmyTwoPlanesLoop40:
    lda [captionSource],y
    sta.w $0000,x
    iny
    inx
    inx
    inc.b $2E
    dec.b $32
    bne DecodeArmyTwoPlanesLoop40
    bra ReadArmyPairRun
DecodeArmyTwoPlanesAt50:
    iny
    inc.b $2C
    lda.b $2C
    cmp.b #$02
    beq DecodeArmyTwoPlanesAt5B
    bra DecodeArmyTwoPlanesLoop09
DecodeArmyTwoPlanesAt5B:
    rep #$20
    txa
    sec
    sbc.b $30
    dec a
    sta.b $2E
    sep #$20
    rts
DecodeArmyTwoPlanesEnd:
.ENDS

; Convert planar data to packed pixel indices at 9959.
; Read four planes, one row at a time. Add the palette base.
; Advance the input by 0200 for each row of tiles.
.BANK 3 SLOT 0
.ORG $24B1
.SECTION "ExpandArmyTiles" FORCE
ExpandArmyTiles:
    lda.b $2C
    sta.b armyFactor
    lda.b $2D
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    stx.b $30
    ldx.b $2C
    stx.b $36
    ldx.b captionSource
    stx.b $38
    ldx.w #$0000
ExpandArmyTile:
    lda.b #$08
    sta.b $34
ExpandArmyTileRow:
    ldy.w #$0000
    lda [captionSource],y
    sta.b $9C
    ldy.w #$0001
    lda [captionSource],y
    sta.b $9D
    ldy.w #$0010
    lda [captionSource],y
    sta.b $9E
    ldy.w #$0011
    lda [captionSource],y
    sta.b $9F
    lda.b #$08
    sta.b $35
PackArmyPixel:
    lda.b #$00
    asl.b $9F
    rol a
    asl.b $9E
    rol a
    asl.b $9D
    rol a
    asl.b $9C
    rol a
    adc.b $2E
    sta.w wArmyPixels,x
    inx
    dec.b $35
    bne PackArmyPixel
    ldy.b captionSource
    iny
    iny
    sty.b captionSource
    dec.b $34
    bne ExpandArmyTileRow
    rep #$20
    lda.b captionSource
    clc
    adc.w #$0010
    sta.b captionSource
    sep #$20
    dec.b $36
    bne ExpandArmyTile
    rep #$20
    lda.b $38
    clc
    adc.w #$0200
    sta.b $38
    sta.b captionSource
    sep #$20
    lda.b $2C
    sta.b $36
    dec.b $37
    bne ExpandArmyTile
    rts
ExpandArmyTilesEnd:
.ENDS
