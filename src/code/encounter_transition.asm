; Build a Mode 7 representation of actor A. Seed 4096
; words with tile 20 and transparent pixels, then upload
; them in forced blank and center on the selected object.
.BANK 63 SLOT 0
.ORG $9351
.SECTION "BeginEncounterZoom" FORCE
BeginEncounterZoom:
    sta.w wEncounterActor
    jsl.l WaitForVBlank
    lda.w wMainLayers
    and.b #$FB
    sta.l TM
    lda.b #$00
    sta.l TMW
    sta.l TSW
    rep #$20
    lda.w #$0020
    sta.w wZoomBuffer
    ldx.w #$5100
    ldy.w #$5102
    lda.w #$1FFD
    phb
    mvn $7E,$7E
    plb
    sep #$20
    jsl.l WaitForVBlank
    jsr.w ReadEncounterPose
    jsl.l WaitForVBlank
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$80
    sta.l INIDISP
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.w #$0000
    sta.l VMADDL
    ldx.w #$0000
BeginEncounterZoomLoop5B:
    lda.l $7E5100,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$2000
    bne BeginEncounterZoomLoop5B
    sep #$20
    lda.b #$00
    sta.l CGADD
    sta.l CGDATA
    sta.l CGDATA
    lda.b #$07
    sta.l BGMODE
    lda.b #$00
    sta.l M7A
    lda.b #$01
    sta.l M7A
    lda.b #$00
    sta.l M7B
    sta.l M7B
    sta.l M7C
    sta.l M7C
    sta.l M7D
    lda.b #$01
    sta.l M7D
    lda.b #$01
    sta.l TM
    sta.l TS
    lda.b #$00
    sta.l TMW
    sta.l TSW
    lda.b #$00
    sta.l CGWSEL
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    rep #$20
    ldx.b dpEncounterSlot
    lda.w wObjectX,x
    sec
    sbc.w wWindowAnchorX
    eor.w #$FFFF
    inc a
    clc
    adc.w wEncounterOriginX
    sep #$20
    sta.l BG1HOFS
    xba
    sta.l BG1HOFS
    rep #$20
    lda.w wObjectY,x
    sec
    sbc.w wWindowAnchorY
    eor.w #$FFFF
    inc a
    clc
    adc.w wEncounterOriginY
    sep #$20
    sta.l BG1VOFS
    xba
    sta.l BG1VOFS
    lda.w wEncounterOriginX
    sta.l M7X
    lda.b #$00
    sta.l M7X
    lda.w wEncounterOriginY
    sta.l M7Y
    lda.b #$00
    sta.l M7Y
BeginEncounterZoomEnd:
.ENDS

; Bit 6 clear selects the direct zoom.
; Otherwise set M7SEL bit one and rotate.
.BANK 63 SLOT 0
.ORG $948A
.SECTION "SelectEncounterZoom" FORCE
SelectEncounterZoom:
    lda.w wEncounterActor
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tax
    sep #$20
    lda.w wObjectSpeeds,x
    and.b #$40
    beq ShrinkEncounter
    lda.b #$82
    sta.l M7SEL
    jmp.w SpinEncounter
SelectEncounterZoomEnd:
.ENDS

; Lower both diagonals by thirteen and alternate the
; backdrop on bit four. Fall through to vector restoration.
.BANK 63 SLOT 0
.ORG $94A8
.SECTION "ShrinkEncounter" FORCE
ShrinkEncounter:
    lda.b #$80
    sta.l M7SEL
    jsl.l EnableVBlankLong
    lda.b #$0F
    sta.l INIDISP
    lda.b #$FF
    sta.b dpZoomScale
ShrinkEncounterLoop14:
    jsl.l WaitForVBlank
    lda.b dpZoomScale
    sta.l M7A
    lda.b #$00
    sta.l M7A
    lda.b dpZoomScale
    sta.l M7D
    lda.b #$00
    sta.l M7D
    lda.b dpZoomScale
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b dpDisplayControl
    bne ShrinkEncounterAt40
    jsl.l BlackBackdropLong
    lda.b #$01
ShrinkEncounterAt40:
    sta.l INIDISP
    lda.b #$00
    sta.l CGADD
    lda.b dpZoomScale
    and.b #$10
    bne ShrinkEncounterAt54
    lda.b #$1F
    bra ShrinkEncounterAt56
ShrinkEncounterAt54:
    lda.b #$00
ShrinkEncounterAt56:
    sta.l CGDATA
    lda.b #$00
    sta.l CGDATA
    lda.b dpZoomScale
    sec
    sbc.b #$0D
    sta.b dpZoomScale
    cmp.b #$10
    bcs ShrinkEncounterLoop14
    jsl.l BlackBackdropLong
    stz.b dpDisplayControl
    lda.b #$79
    sta.l BGMODE
    jsl.l WaitForVBlank
ShrinkEncounterEnd:
.ENDS

; Reduce scale at the same rate but advance ten degrees
; per step. The two off-diagonal terms have opposite signs.
.BANK 63 SLOT 0
.ORG $953D
.SECTION "SpinEncounter" FORCE
SpinEncounter:
    jsl.l EnableVBlankLong
    lda.b #$0F
    sta.l INIDISP
    rep #$20
    lda.w #$00FF
    sta.b dpZoomScale
    stz.b dpZoomAngle
    sep #$20
SpinEncounterLoop15:
    jsl.l WaitForVBlank
    rep #$20
    lda.b dpZoomScale
    sta.b dpZoomRadius
    sep #$20
    jsr.w ProjectZoomAngle
    jsl.l WaitForVBlank
    rep #$20
    lda.b dpZoomCos
    sep #$20
    sta.l M7A
    xba
    sta.l M7A
    xba
    sta.l M7D
    xba
    sta.l M7D
    rep #$20
    lda.b dpZoomSin
    sep #$20
    sta.l M7B
    xba
    sta.l M7B
    rep #$20
    xba
    eor.w #$FFFF
    inc a
    sep #$20
    sta.l M7C
    xba
    sta.l M7C
    lda.b dpZoomScale
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b dpDisplayControl
    bne SpinEncounterAt72
    jsl.l BlackBackdropLong
    lda.b #$01
SpinEncounterAt72:
    sta.l INIDISP
    lda.b #$00
    sta.l CGADD
    lda.b dpZoomScale
    and.b #$10
    bne SpinEncounterAt86
    lda.b #$1F
    bra SpinEncounterAt88
SpinEncounterAt86:
    lda.b #$00
SpinEncounterAt88:
    sta.l CGDATA
    lda.b #$00
    sta.l CGDATA
    rep #$20
    lda.b dpZoomAngle
    clc
    adc.w #$000A
    sta.b dpZoomAngle
    lda.b dpZoomScale
    sec
    sbc.w #$000D
    sta.b dpZoomScale
    sep #$20
    cmp.b #$10
    bcc SpinEncounterAtAD
    jmp.w SpinEncounterLoop15
SpinEncounterAtAD:
    jsl.l BlackBackdropLong
    stz.b dpDisplayControl
    lda.b #$79
    sta.l BGMODE
    jsl.l WaitForVBlank
SpinEncounterEnd:
.ENDS

; Zero type or hidden flag. Return before pose selection.
.BANK 63 SLOT 0
.ORG $9656
.SECTION "SkipEncounterActor" FORCE
SkipEncounterActor:
    rts
SkipEncounterActorEnd:
.ENDS

; Choose the facing and clamp the frame index. Find
; the maximum nonnegative negated offsets to anchor the
; sprite layout at the upper left of the scratch image.
.BANK 63 SLOT 0
.ORG $9657
.SECTION "ReadEncounterPose" FORCE
ReadEncounterPose:
    lda.w wEncounterActor
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    sta.b dpEncounterSlot
    tax
    sep #$20
    lda.w wFieldObjects,x
    beq SkipEncounterActor
    bit.b #$20
    bne SkipEncounterActor
    rep #$20
    lda.w wObjectGraphics,x
    sta.b $90
    lda.w wObjectPattern,x
    sta.b dpEncounterSource
    sep #$20
    lda.w wObjectPatternBank,x
    sta.b dpEncounterBank
    lda.b #$E1
    sta.b $92
    lda.w wObjectLayer,x
    and.b #$0E
    ora.b #$10
    asl a
    asl a
    asl a
    sta.w wEncounterPalette
    rep #$20
    lda [$90]
    sta.b $96
    sep #$20
    lda.b #$E1
    sta.b $9E
    sta.b $A1
    sta.b $98
    stz.b $8F
    lda.w wObjectAnim,x
    sta.b $8E
    ldy.w #$0002
    lda.w wObjectFacing,x
    sta.b $8D
    beq ReadEncounterPoseAt73
ReadEncounterPoseLoop5E:
    lda [$90],y
    rep #$20
    and.w #$00FF
    sta.b $93
    tya
    clc
    adc.b $93
    inc a
    tay
    sep #$20
    dec.b $8D
    bne ReadEncounterPoseLoop5E
ReadEncounterPoseAt73:
    lda [$90],y
    sta.b $99
    lda.b $8E
    cmp.b $99
    bcc ReadEncounterPoseAt7F
    lda.b #$00
ReadEncounterPoseAt7F:
    sta.b $8E
    rep #$20
    tya
    clc
    adc.b $8E
    inc a
    tay
    lda [$90],y
    and.w #$00FF
    asl a
    asl a
    tay
    lda [$96],y
    sta.b $9C
    iny
    iny
    lda [$96],y
    sta.b $9F
    sep #$20
    lda [$9C]
    and.b #$0F
    sta.w wEncounterStride
    rep #$20
    inc.b $9C
    sep #$20
    lda [$9F]
    sta.w wEncounterParts
    ldy.w #$0001
ReadEncounterPoseLoopB2:
    rep #$20
    lda [$9F],y
    eor.w #$FFFF
    inc a
    bmi ReadEncounterPoseAtC4
    cmp.w wEncounterOriginX
    bcc ReadEncounterPoseAtC4
    sta.w wEncounterOriginX
ReadEncounterPoseAtC4:
    iny
    iny
    lda [$9F],y
    eor.w #$FFFF
    inc a
    bmi ReadEncounterPoseAtD6
    cmp.w wEncounterOriginY
    bcc ReadEncounterPoseAtD6
    sta.w wEncounterOriginY
ReadEncounterPoseAtD6:
    iny
    iny
    sep #$20
    dec.w wEncounterParts
    bne ReadEncounterPoseLoopB2
    lda [$9F]
    sta.w wEncounterParts
    rep #$20
    inc.b $9F
    sep #$20
    stz.w wEncounterTile
ReadEncounterPoseEnd:
.ENDS

; Six bytes per part. Convert offsets to tile units.
; The size bit chooses a single cell or a four by four block.
.BANK 63 SLOT 0
.ORG $9744
.SECTION "PlaceEncounterPart" FORCE
PlaceEncounterPart:
    rep #$20
    lda [$9F]
    clc
    adc.w wEncounterOriginX
    lsr a
    lsr a
    lsr a
    sta.w wEncounterLeft
    inc.b $9F
    inc.b $9F
    lda [$9F]
    clc
    adc.w wEncounterOriginY
    lsr a
    lsr a
    lsr a
    sta.w wEncounterTop
    inc.b $9F
    inc.b $9F
    lda [$9F]
    sta.w wEncounterOam
    inc.b $9F
    inc.b $9F
    sep #$20
    lda.w wEncounterOam
    and.b #$0F
    sta.w wEncounterU
    lda.w wEncounterOam
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w wEncounterV
    lda.w wEncounterAttr
    and.b #$01
    bne PlaceEncounterPartAt50
    lda.b #$01
    sta.w wEncounterWidth
    sta.w wEncounterHeight
    bra PlaceEncounterPartAt58
PlaceEncounterPartAt50:
    lda.b #$04
    sta.w wEncounterWidth
    sta.w wEncounterHeight
PlaceEncounterPartAt58:
    stz.w $E2AF
    stz.w wEncounterRow
PlaceEncounterPartEnd:
.ENDS

; Reverse source column on bit six. Each nonblank cell
; gets an eight-bit tile ID at row stride 128, low lane.
.BANK 63 SLOT 0
.ORG $97A2
.SECTION "WriteEncounterRow" FORCE
WriteEncounterRow:
    stz.w wEncounterColumn
    lda.w wEncounterWidth
    dec a
    sta.w wEncounterReverse
WriteEncounterRowLoop0A:
    lda.w wEncounterAttr
    and.b #$40
    beq WriteEncounterRowAt1D
    lda.w wEncounterReverse
    clc
    adc.w wEncounterU
    sta.w wEncounterTileX
    bra WriteEncounterRowAt27
WriteEncounterRowAt1D:
    lda.w wEncounterColumn
    clc
    adc.w wEncounterU
    sta.w wEncounterTileX
WriteEncounterRowAt27:
    lda.w wEncounterRow
    clc
    adc.w wEncounterV
    sta.w wEncounterTileY
    jsr.w FetchEncounterTile
    lda.w wEncounterTop
    clc
    adc.w wEncounterRow
    sta.l WRMPYA
    lda.b #$80
    sta.l WRMPYB
    rep #$20
    lda.w wEncounterLeft
    clc
    adc.w wEncounterColumn
    clc
    adc.l RDMPYL
    asl a
    tax
    sep #$20
    lda.w wEncounterEmpty
    beq WriteEncounterRowAt63
    lda.b #$20
    sta.w wZoomBuffer,x
    bra WriteEncounterRowAt6C
WriteEncounterRowAt63:
    lda.w wEncounterTile
    sta.w wZoomBuffer,x
    inc.w wEncounterTile
WriteEncounterRowAt6C:
    dec.w wEncounterReverse
    inc.w wEncounterColumn
    lda.w wEncounterColumn
    cmp.w wEncounterWidth
    bne WriteEncounterRowLoop0A
    inc.w wEncounterRow
    lda.w wEncounterRow
    cmp.w wEncounterHeight
    beq WriteEncounterRowAt88
    jmp.w WriteEncounterRow
WriteEncounterRowAt88:
    dec.w wEncounterParts
    beq WriteEncounterRowAt90
    jmp.w PlaceEncounterPart
WriteEncounterRowAt90:
    rts
WriteEncounterRowEnd:
.ENDS

; Look up row times stride plus column. FE and FF
; produce the blank tile without allocating pixel data.
.BANK 63 SLOT 0
.ORG $9833
.SECTION "FetchEncounterTile" FORCE
FetchEncounterTile:
    stz.w wEncounterEmpty
    lda.w wEncounterTileY
    sta.l WRMPYA
    lda.w wEncounterStride
    sta.l WRMPYB
    nop
    nop
    lda.w wEncounterTileX
    clc
    adc.l RDMPYL
    rep #$20
    and.w #$00FF
    tay
    sep #$20
    lda [$9C],y
    cmp.b #$FE
    bcs FetchEncounterTileAt2D
    jsr.w RenderEncounterTile
    rts
FetchEncounterTileAt2D:
    inc.w wEncounterEmpty
    rts
FetchEncounterTileEnd:
.ENDS

; Read 32 bytes from the selected pattern. Write the
; 64 odd bytes at 5101 plus tile ID times 128.
.BANK 63 SLOT 0
.ORG $9864
.SECTION "RenderEncounterTile" FORCE
RenderEncounterTile:
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    tay
    sep #$20
    lda.w wEncounterTile
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tax
    inx
    sep #$20
    lda.w wEncounterAttr
    and.b #$40
    bne RenderEncounterTileAt26
    jsr.w ExpandZoomTile
    bra RenderEncounterTileAt29
RenderEncounterTileAt26:
    jsr.w MirrorZoomTile
RenderEncounterTileAt29:
    rts
RenderEncounterTileEnd:
.ENDS

; Carry clear if all 32 plane bytes are zero. Restore X,Y.
.BANK 63 SLOT 0
.ORG $988E
.SECTION "TestZoomTile" FORCE
TestZoomTile:
    phy
    phx
    ldx.w #$0020
TestZoomTileLoop05:
    lda [dpEncounterSource],y
    bne TestZoomTileAt11
    iny
    dex
    bne TestZoomTileLoop05
    plx
    ply
    clc
    rts
TestZoomTileAt11:
    plx
    ply
    sec
    rts
TestZoomTileEnd:
.ENDS

; Shift the high bits of planes 3 through 0 into A.
; Preserve zero, bias nonzero indices by the palette base.
.BANK 63 SLOT 0
.ORG $98A3
.SECTION "ExpandZoomTile" FORCE
ExpandZoomTile:
    lda.b #$08
    sta.b dpPixelRows
ExpandZoomTileLoop04:
    lda [dpEncounterSource],y
    sta.b dpPixelPlane0
    iny
    lda [dpEncounterSource],y
    sta.b dpPixelPlane1
    phy
    rep #$20
    tya
    clc
    adc.w #$000F
    tay
    sep #$20
    lda [dpEncounterSource],y
    sta.b dpPixelPlane2
    iny
    lda [dpEncounterSource],y
    sta.b dpPixelPlane3
    ply
    lda.b #$08
    sta.b dpPixelsLeft
ExpandZoomTileLoop26:
    lda.b #$00
    asl.b dpPixelPlane3
    rol a
    asl.b dpPixelPlane2
    rol a
    asl.b dpPixelPlane1
    rol a
    asl.b dpPixelPlane0
    rol a
    beq ExpandZoomTileAt3A
    clc
    adc.w wEncounterPalette
ExpandZoomTileAt3A:
    sta.w wZoomBuffer,x
    inx
    inx
    dec.b dpPixelsLeft
    bne ExpandZoomTileLoop26
    iny
    dec.b dpPixelRows
    bne ExpandZoomTileLoop04
    rts
ExpandZoomTileEnd:
.ENDS

; Consume low bits first to reflect each row horizontally.
.BANK 63 SLOT 0
.ORG $98EC
.SECTION "MirrorZoomTile" FORCE
MirrorZoomTile:
    lda.b #$08
    sta.b dpPixelRows
MirrorZoomTileLoop04:
    lda [dpEncounterSource],y
    sta.b dpPixelPlane0
    iny
    lda [dpEncounterSource],y
    sta.b dpPixelPlane1
    phy
    rep #$20
    tya
    clc
    adc.w #$000F
    tay
    sep #$20
    lda [dpEncounterSource],y
    sta.b dpPixelPlane2
    iny
    lda [dpEncounterSource],y
    sta.b dpPixelPlane3
    ply
    lda.b #$08
    sta.b dpPixelsLeft
MirrorZoomTileLoop26:
    lda.b #$00
    lsr.b dpPixelPlane3
    rol a
    lsr.b dpPixelPlane2
    rol a
    lsr.b dpPixelPlane1
    rol a
    lsr.b dpPixelPlane0
    rol a
    beq MirrorZoomTileAt3A
    clc
    adc.w wEncounterPalette
MirrorZoomTileAt3A:
    sta.w wZoomBuffer,x
    inx
    inx
    dec.b dpPixelsLeft
    bne MirrorZoomTileLoop26
    iny
    dec.b dpPixelRows
    bne MirrorZoomTileLoop04
    rts
MirrorZoomTileEnd:
.ENDS
