; Select by low three bits. Request a swap, select buffer plus window offset
; and clear the selected rows before plotting each shape.
.BANK 1 SLOT 0
.ORG $915A
.SECTION "PlotWindowShape" FORCE
PlotWindowShape:
    and.b #$07
    beq PlotWindowShapeAt21
    dec a
    beq PlotWindowShapeAt30
    dec a
    beq PlotWindowShapeAt3F
    dec a
    beq PlotWindowShapeAt5D
    dec a
    beq PlotWindowShapeAt4E
    bra PlotWindowShapeAt12
PlotWindowShapeAt12:
    phy
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    jsr.w OpenWindowBand
    ply
    rts
PlotWindowShapeAt21:
    phy
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    jsr.w PlotAsymmetricCurve
    ply
    rts
PlotWindowShapeAt30:
    phy
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    jsr.w PlotCurvedLeftEdge
    ply
    rts
PlotWindowShapeAt3F:
    phy
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    jsr.w PlotForwardCurve
    ply
    rts
PlotWindowShapeAt4E:
    phy
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    jsr.w PlotReverseCurve
    ply
    rts
PlotWindowShapeAt5D:
    phy
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    phx
    jsr.w PlotRightCurve
    plx
    ply
    rts
PlotWindowShapeEnd:
.ENDS

; Scale width and cap height independently by powers of two and draw center and caps.
.BANK 1 SLOT 0
.ORG $91C8
.SECTION "PlotRoundedWindow" FORCE
PlotRoundedWindow:
    phy
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    lda.w wC1Param1
    lsr a
    lsr a
    and.b #$03
    jsr.w ShiftWindowRadius
    sta.w $0D79
    lda.w wC1Param1
    and.b #$03
    jsr.w ShiftWindowRadius
    sta.w $0D7A
    jsr.w FillWindowBody
    jsr.w PlotWindowCaps
    ply
    lda.w wC1Param1
    bit.b #$20
    bne DisplaceWindowRows
    rts
PlotRoundedWindowEnd:
.ENDS

; Rotate the displacement source by two or one, subtracting from each boundary
; with a lower clamp for 224 rows.
.BANK 1 SLOT 0
.ORG $91F9
.SECTION "DisplaceWindowRows" FORCE
DisplaceWindowRows:
    phy
    ldy.w #$0000
    lda.w wC1Distortion
    sta.w $AB08
    lda.w wC1Param1
    bit.b #$10
    beq DisplaceWindowRowsAt51
    lda.w $AA09
    sta.w $AB09
DisplaceWindowRowsLoop17:
    lda.w $0000,x
    sec
    sbc.w $AA0A,y
    bcs DisplaceWindowRowsAt22
    lda.b #$00
DisplaceWindowRowsAt22:
    sta.w $0000,x
    lda.w $0001,x
    sec
    sbc.w $AA0A,y
    bcs DisplaceWindowRowsAt30
    lda.b #$00
DisplaceWindowRowsAt30:
    sta.w $0001,x
    lda.w $AA0A,y
    sta.w wC1Distortion,y
    inx
    inx
    inx
    inx
    iny
    cpy.w #$00E0
    bne DisplaceWindowRowsLoop17
DisplaceWindowRowsLoop43:
    lda.w $AA0A,y
    sta.w wC1Distortion,y
    iny
    cpy.w #$0100
    bne DisplaceWindowRowsLoop43
    ply
    rts
DisplaceWindowRowsAt51:
    lda.w $0000,x
    sec
    sbc.w $AA09,y
    bcs DisplaceWindowRowsAt5C
    lda.b #$00
DisplaceWindowRowsAt5C:
    sta.w $0000,x
    lda.w $0001,x
    sec
    sbc.w $AA09,y
    bcs DisplaceWindowRowsAt6A
    lda.b #$00
DisplaceWindowRowsAt6A:
    sta.w $0001,x
    lda.w $AA09,y
    sta.w wC1Distortion,y
    inx
    inx
    inx
    inx
    iny
    cpy.w #$00E0
    bne DisplaceWindowRowsAt51
DisplaceWindowRowsLoop7D:
    lda.w $AA09,y
    sta.w wC1Distortion,y
    iny
    cpy.w #$0100
    bne DisplaceWindowRowsLoop7D
    ply
    rts
DisplaceWindowRowsEnd:
.ENDS

; Write full-width rows symmetrically above and below the center.
.BANK 1 SLOT 0
.ORG $9284
.SECTION "OpenWindowBand" FORCE
OpenWindowBand:
    phx
    rep #$20
    txa
    clc
    adc.w wC1CenterRow
    tay
    txa
    adc.w wC1CenterRow
    tax
    sep #$20
    lda.w wC1Radius
    inc a
    sta.w $0D6F
OpenWindowBandLoop17:
    lda.b #$00
    sta.w $0000,x
    sta.w $0000,y
    lda.b #$FF
    sta.w $0001,x
    sta.w $0001,y
    inx
    inx
    inx
    inx
    dey
    dey
    dey
    dey
    dec.w $0D6F
    bne OpenWindowBandLoop17
    plx
    rts
OpenWindowBandEnd:
.ENDS

; Hold right edge fixed. Use a fractional E6 sample to move the left edge symmetrically.
.BANK 1 SLOT 0
.ORG $92BA
.SECTION "PlotCurvedLeftEdge" FORCE
PlotCurvedLeftEdge:
    stz.w $0D35
    rep #$20
    stz.w $0D64
    stz.w $0D66
    lda.w #$FFFF
    sta.w $0D65
    txa
    clc
    adc.w wC1CenterRow
    tay
    txa
    adc.w wC1CenterRow
    tax
    lda.w #$FFFF
    sta.l WRDIVL
    sep #$20
    lda.w wC1Radius
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    inc a
    sta.w $0D6F
    rep #$20
    lda.l RDDIVL
    sta.w $0D68
    sep #$20
    lda.w wC1Radius
    lsr a
    clc
    adc.w wC1CenterX
    bcc PlotCurvedLeftEdgeAt4A
    lda.b #$FF
PlotCurvedLeftEdgeAt4A:
    sta.w $0D6E
    lda.w wC1Radius
    sta.l WRMPYA
PlotCurvedLeftEdgeLoop54:
    phx
    ldx.w $0D66
    lda.l romWaveHeights,x
    sta.l WRMPYB
    plx
    rep #$20
    lda.w $0D65
    sec
    sbc.w $0D68
    sta.w $0D65
    lda.l RDMPYH
    and.w #$00FF
    sta.w $0D6A
    lda.w wC1Radius
    and.w #$00FF
    lsr a
    sta.w $0D6C
    lda.w wC1CenterX
    sec
    sbc.w $0D6A
    clc
    adc.w $0D6C
    bit.w #$0100
    beq PlotCurvedLeftEdgeAt94
    lda.w #$0000
PlotCurvedLeftEdgeAt94:
    sep #$20
    sta.w $0000,x
    sta.w $0000,y
    lda.w $0D6E
    sta.w $0001,x
    sta.w $0001,y
    inx
    inx
    inx
    inx
    dey
    dey
    dey
    dey
    dec.w $0D6F
    bne PlotCurvedLeftEdgeLoop54
    rts
PlotCurvedLeftEdgeEnd:
.ENDS

; Advance inward from each end, saturating the radius-scaled edges to 0..255.
.BANK 1 SLOT 0
.ORG $936D
.SECTION "PlotWindowCaps" FORCE
PlotWindowCaps:
    phx
    stz.w $0D35
    stz.w $0D37
    rep #$20
    stz.w $0D64
    stz.w $0D66
    lda.w $0D7A
    and.w #$00FF
    asl a
    asl a
    sta.w $0D68
    lda.w wC1BodyHeight
    and.w #$00FF
    asl a
    asl a
    sta.w $0D6A
    txa
    clc
    adc.w wC1CenterRow
    clc
    adc.w $0D68
    tay
    txa
    adc.w wC1CenterRow
    sec
    sbc.w $0D68
    sec
    sbc.w $0D6A
    tax
    lda.w #$FFFF
    sta.l WRDIVL
    sep #$20
    lda.w $0D7A
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    inc a
    sta.w $0D6F
    rep #$20
    lda.l RDDIVL
    sta.w $0D68
    sep #$20
    lda.w $0D79
    sta.l WRMPYA
PlotWindowCapsLoop65:
    phx
    ldx.w $0D66
    lda.l romWaveHeights,x
    sta.l WRMPYB
    plx
    rep #$20
    lda.w $0D65
    clc
    adc.w $0D68
    sta.w $0D65
    sep #$20
    lda.w wC1CenterX
    sec
    sbc.l RDMPYH
    bcs PlotWindowCapsAt8C
    lda.b #$00
PlotWindowCapsAt8C:
    sta.w $0000,x
    sta.w $0000,y
    lda.w wC1CenterX
    clc
    adc.l RDMPYH
    bcc PlotWindowCapsAt9E
    lda.b #$FF
PlotWindowCapsAt9E:
    sta.w $0001,x
    sta.w $0001,y
    inx
    inx
    inx
    inx
    dey
    dey
    dey
    dey
    dec.w $0D6F
    bne PlotWindowCapsLoop65
    plx
    rts
PlotWindowCapsEnd:
.ENDS

; Sample both bounds on every forward line. Mirror only alternate lines backward.
.BANK 1 SLOT 0
.ORG $9420
.SECTION "PlotAsymmetricCurve" FORCE
PlotAsymmetricCurve:
    phx
    rep #$20
    stz.w $0D64
    stz.w $0D66
    lda.w wC1Radius
    and.w #$00FF
    asl a
    sta.w $0D68
    txa
    clc
    adc.w wC1CenterRow
    clc
    adc.w $0D68
    tay
    txa
    adc.w wC1CenterRow
    sec
    sbc.w $0D68
    sec
    sbc.w $0D68
    tax
    lda.w #$FFFF
    sta.l WRDIVL
    sep #$20
    lda.w wC1Radius
    sta.l WRDIVB
    sta.l WRMPYA
    inc a
    sta.w $0D6F
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDDIVL
    sta.w $0D68
    sep #$20
PlotAsymmetricCurveLoop50:
    phx
    ldx.w $0D66
    lda.l romWaveHeights,x
    sta.l WRMPYB
    plx
    rep #$20
    lda.w $0D65
    clc
    adc.w $0D68
    sta.w $0D65
    sep #$20
    lda.w wC1CenterX
    sec
    sbc.l RDMPYH
    bcs PlotAsymmetricCurveAt77
    lda.b #$00
PlotAsymmetricCurveAt77:
    sta.w $0000,x
    lda.w wC1CenterX
    clc
    adc.l RDMPYH
    bcc PlotAsymmetricCurveAt86
    lda.b #$FF
PlotAsymmetricCurveAt86:
    sta.w $0001,x
    lda.w $0D6F
    bit.b #$01
    bne PlotAsymmetricCurveAt9E
    rep #$20
    lda.w $0000,x
    sta.w $0000,y
    sep #$20
    dey
    dey
    dey
    dey
PlotAsymmetricCurveAt9E:
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne PlotAsymmetricCurveLoop50
    plx
    rts
PlotAsymmetricCurveEnd:
.ENDS

; Repeat the clipped center span for the specified body height.
.BANK 1 SLOT 0
.ORG $94C9
.SECTION "FillWindowBody" FORCE
FillWindowBody:
    lda.w wC1BodyHeight
    cmp.b #$00
    bne FillWindowBodyAt08
    rts
FillWindowBodyAt08:
    phx
    rep #$20
    and.w #$00FF
    tay
    txa
    clc
    adc.w wC1CenterRow
    tax
    sep #$20
    lda.w wC1CenterX
    pha
    sec
    sbc.w $0D79
    bcs FillWindowBodyAt23
    lda.b #$00
FillWindowBodyAt23:
    sta.w $0D6A
    pla
    clc
    adc.w $0D79
    bcc FillWindowBodyAt2F
    lda.b #$FF
FillWindowBodyAt2F:
    sta.w $0D6B
    rep #$20
    lda.w $0D6A
FillWindowBodyLoop37:
    sta.w $0000,x
    dex
    dex
    dex
    dex
    dey
    bne FillWindowBodyLoop37
    sep #$20
    plx
    rts
FillWindowBodyEnd:
.ENDS

; A is the number of right shifts of radius.
.BANK 1 SLOT 0
.ORG $950E
.SECTION "ShiftWindowRadius" FORCE
ShiftWindowRadius:
    pha
    lda.w wC1Radius
    sta.w $0D75
    pla
    cmp.b #$00
    beq ShiftWindowRadiusAt12
ShiftWindowRadiusLoop0C:
    lsr.w $0D75
    dec a
    bne ShiftWindowRadiusLoop0C
ShiftWindowRadiusAt12:
    lda.w $0D75
    rts
ShiftWindowRadiusEnd:
.ENDS

; Initialize 28 overlapping groups of 32 words spaced four bytes apart with 00FF.
.BANK 1 SLOT 0
.ORG $9524
.SECTION "ClearWindowSlice" FORCE
ClearWindowSlice:
    rep #$20
    phx
    phy
    ldy.w #$0020
    lda.w #$00FF
ClearWindowSliceLoop0A:
    sta.w $0000,x
    sta.w $0020,x
    sta.w $0040,x
    sta.w $0060,x
    sta.w $0080,x
    sta.w $00A0,x
    sta.w $00C0,x
    sta.w $00E0,x
    sta.w $0100,x
    sta.w $0120,x
    sta.w $0140,x
    sta.w $0160,x
    sta.w $0180,x
    sta.w $01A0,x
    sta.w $01C0,x
    sta.w $01E0,x
    sta.w $0200,x
    sta.w $0220,x
    sta.w $0240,x
    sta.w $0260,x
    sta.w $0280,x
    sta.w $02A0,x
    sta.w $02C0,x
    sta.w $02E0,x
    sta.w $0300,x
    sta.w $0320,x
    sta.w $0340,x
    sta.w $0360,x
    inx
    inx
    inx
    inx
    dey
    bne ClearWindowSliceLoop0A
    ply
    plx
    sep #$20
    rts
ClearWindowSliceEnd:
.ENDS

; Select 8600 or 8E00 by swap bit 7, preserving X as the interleave offset.
.BANK 1 SLOT 0
.ORG $958E
.SECTION "LocateWindowSlice" FORCE
LocateWindowSlice:
    lda.w wC1SwapA
    bit.b #$80
    bne LocateWindowSliceAt12
    rep #$20
    txa
    clc
    adc.w #$8600
    tax
    sep #$20
    rts
LocateWindowSliceAt12:
    rep #$20
    txa
    clc
    adc.w #$8E00
    tax
    sep #$20
    rts
LocateWindowSliceEnd:
.ENDS

; Read the repeat count and width in E6, then tile the byte sequence at Y.
.BANK 1 SLOT 0
.ORG $95AB
.SECTION "ExpandRepeatedSamples" FORCE
ExpandRepeatedSamples:
    lda.l $E60000,x
    sta.w $0D66
ExpandRepeatedSamplesLoop07:
    phx
    lda.l $E60001,x
    sta.w $0D67
ExpandRepeatedSamplesLoop0F:
    lda.l $E60002,x
    sta.w $0000,y
    inx
    iny
    dec.w $0D67
    bne ExpandRepeatedSamplesLoop0F
    plx
    dec.w $0D66
    bne ExpandRepeatedSamplesLoop07
    rts
ExpandRepeatedSamplesEnd:
.ENDS

; Dispatch the low nibble to a line, band or polygon routine.
.BANK 1 SLOT 0
.ORG $95CF
.SECTION "SelectWindowGeometry" FORCE
SelectWindowGeometry:
    and.b #$0F
    beq DrawTrackFan
    dec a
    bne SelectWindowGeometryAt0A
    jmp.w DrawTrackArrow
SelectWindowGeometryAt0A:
    dec a
    bne SelectWindowGeometryAt10
    jmp.w ExpandBothWindows
SelectWindowGeometryAt10:
    dec a
    bne SelectWindowGeometryAt16
    jmp.w DrawOrbitRay
SelectWindowGeometryAt16:
    dec a
    bne SelectWindowGeometryAt1C
    jmp.w DrawTallSlant
SelectWindowGeometryAt1C:
    dec a
    bne SelectWindowGeometryAt22
    jmp.w DrawOrbitSpan
SelectWindowGeometryAt22:
    dec a
    bne SelectWindowGeometryAt28
    jmp.w DrawWindowLine
SelectWindowGeometryAt28:
    dec a
    bne SelectWindowGeometryAt2E
    jmp.w DrawNarrowSector
SelectWindowGeometryAt2E:
    dec a
    bne SelectWindowGeometryAt34
    jmp.w DrawGrowingWedge
SelectWindowGeometryAt34:
    dec a
    bne SelectWindowGeometryAt3A
    jmp.w DrawFourTriangles
SelectWindowGeometryAt3A:
    dec a
    bne SelectWindowGeometryAt40
    jmp.w DrawTwoTriangles
SelectWindowGeometryAt40:
    dec a
    bne SelectWindowGeometryAt46
    jmp.w DrawWideSector
SelectWindowGeometryAt46:
    dec a
    bne SelectWindowGeometryAt4C
    jmp.w DrawShortSlant
SelectWindowGeometryAt4C:
    dec a
    bne SelectWindowGeometryAt52
    jmp.w DrawTargetSector
SelectWindowGeometryAt52:
    jmp.w DrawTrackTriangle
SelectWindowGeometryEnd:
.ENDS

; Start both edges at track X and use a fractional step of 008F.
.BANK 1 SLOT 0
.ORG $9624
.SECTION "DrawTrackFan" FORCE
DrawTrackFan:
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    phy
    phx
    ldy.w $0D64
    rep #$20
    lda.w #$008F
    sta.w wC1EdgeStep
    stx.w $0D64
    lda.w wC1TrackY,y
    asl a
    asl a
    clc
    adc.w $0D64
    tax
    sep #$20
    stz.w wC1SpanStartX
    stz.w wC1SpanEndX
    lda.w wC1TrackX,y
    sta.w $0D39
    sta.w $0D3F
    jsr.w ExpandFanRows
    plx
    jsr.w RippleFanRows
    ply
    rts
DrawTrackFanEnd:
.ENDS

; Draw one hundred pairs of rows moving upward and widening.
.BANK 1 SLOT 0
.ORG $9661
.SECTION "ExpandFanRows" FORCE
ExpandFanRows:
    lda.b #$64
    sta.w $0D6F
ExpandFanRowsLoop05:
    lda.w $0D39
    sta.w $0000,x
    sta.w $0004,x
    lda.w $0D3F
    sta.w $0001,x
    sta.w $0005,x
    rep #$20
    lda.w wC1SpanStartX
    sbc.w wC1EdgeStep
    sta.w wC1SpanStartX
    lda.w wC1SpanEndX
    adc.w wC1EdgeStep
    sta.w wC1SpanEndX
    txa
    sec
    sbc.w #$0008
    tax
    sep #$20
    dec.w $0D6F
    bne ExpandFanRowsLoop05
    rts
ExpandFanRowsEnd:
.ENDS

; Rotate the displacement bytes and add offsets to both edges of the first 200 lines.
.BANK 1 SLOT 0
.ORG $969A
.SECTION "RippleFanRows" FORCE
RippleFanRows:
    ldy.w #$0000
    lda.w wC1Distortion
    sta.w $AB08
RippleFanRowsLoop09:
    lda.w $AA09,y
    sta.w wC1Distortion,y
    pha
    clc
    adc.w $0000,x
    sta.w $0000,x
    pla
    clc
    adc.w $0001,x
    sta.w $0001,x
    inx
    inx
    inx
    inx
    iny
    cpy.w #$00C8
    bne RippleFanRowsLoop09
RippleFanRowsLoop29:
    lda.w $AA09,y
    sta.w wC1Distortion,y
    iny
    cpy.w #$0100
    bne RippleFanRowsLoop29
    rts
RippleFanRowsEnd:
.ENDS

; Select one of four seven-byte points by half the cyclic index and find its orbit position.
.BANK 1 SLOT 0
.ORG $96D0
.SECTION "DrawOrbitRay" FORCE
DrawOrbitRay:
    lda.b #$08
    sta.w wC1EdgePeriod
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    phy
    lda.w wC1EdgeIndex
    lsr a
    sta.l WRMPYA
    lda.b #$07
    sta.l WRMPYB
    rep #$20
    tya
    clc
    adc.l RDMPYL
    tay
    rep #$20
    lda.w $000B,y
    sta.w wC1OrbitX
    lda.w $000D,y
    sta.w wC1OrbitY
    lda.w $0009,y
    sta.w $0D64
    sep #$20
    lda.w $0008,y
    sta.w $0D66
    phx
    jsr.w CalculateOrbit
    plx
    ply
    rep #$20
    lda.w $0000,y
    sta.w wC1SpanStartX
    lda.w $0002,y
    clc
    adc.w #$0100
    sta.w wC1SpanStartY
    lda.w $0D68
    sta.w wC1SpanEndX
    lda.w $0D6A
    clc
    adc.w #$0100
    sta.w wC1SpanEndY
    sep #$20
    jsr.w MeasureRaySlope
    rep #$20
    lda.w wC1SpanStartY
    sec
    sbc.w #$0100
    sta.w wC1SpanStartY
    lda.w wC1SpanEndY
    sec
    sbc.w #$0100
    sta.w wC1SpanEndY
    lda.w wC1SpanStartY
    asl a
    asl a
    sta.w $0D64
    txa
    clc
    adc.w $0D64
    tax
    lda.w wC1SpanStartX
    sta.w wC1EdgeX
    sep #$20
    stz.w wC1EdgeFraction
    lda.w wC1EdgeIndex
    inc a
    cmp.w wC1EdgePeriod
    bne ChooseRayDirection
    lda.b #$00
DrawOrbitRayEnd:
.ENDS

; Compare both endpoints and choose edge sign and row direction.
.BANK 1 SLOT 0
.ORG $9779
.SECTION "ChooseRayDirection" FORCE
ChooseRayDirection:
    sta.w wC1EdgeIndex
    rep #$20
    stz.w $0D64
    stz.w $0D66
    lda.w wC1SpanStartX
    cmp.w wC1SpanEndX
    bcs ChooseRayDirectionAt1F
    lda.w wC1SpanStartY
    cmp.w wC1SpanEndY
    sep #$20
    bcc ChooseRayDirectionAt2B
    bra ChooseRayDirectionAt40
ChooseRayDirectionAt1F:
    lda.w wC1SpanStartY
    cmp.w wC1SpanEndY
    sep #$20
    bcc ChooseRayDirectionAt6A
    bra ChooseRayDirectionAt55
ChooseRayDirectionAt2B:
    lda.w $0D6F
    cmp.b #$00
    bne ChooseRayDirectionAt33
    rts
ChooseRayDirectionAt33:
    jsr.w AdvanceRayEdge
    dex
    dex
    dex
    dex
    dec.w $0D6F
    bne ChooseRayDirectionAt33
    rts
ChooseRayDirectionAt40:
    lda.w $0D6F
    cmp.b #$00
    bne ChooseRayDirectionAt48
    rts
ChooseRayDirectionAt48:
    jsr.w AdvanceRayEdge
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne ChooseRayDirectionAt48
    rts
ChooseRayDirectionAt55:
    lda.w $0D6F
    cmp.b #$00
    bne ChooseRayDirectionAt5D
    rts
ChooseRayDirectionAt5D:
    jsr.w RetreatRayEdge
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne ChooseRayDirectionAt5D
    rts
ChooseRayDirectionAt6A:
    lda.w $0D6F
    cmp.b #$00
    bne ChooseRayDirectionAt72
    rts
ChooseRayDirectionAt72:
    jsr.w RetreatRayEdge
    dex
    dex
    dex
    dex
    dec.w $0D6F
    bne ChooseRayDirectionAt72
    rts
ChooseRayDirectionEnd:
.ENDS

; Update a right-moving edge and widen by 20 fractional units per row.
.BANK 1 SLOT 0
.ORG $97F8
.SECTION "AdvanceRayEdge" FORCE
AdvanceRayEdge:
    lda.w wC1EdgePage
    bit.b #$01
    bne AdvanceRayEdgeAt39
    lda.w wC1EdgeX
    sta.w $0001,x
    rep #$20
    lda.w wC1EdgeFraction
    clc
    adc.w wC1EdgeStep
    sta.w wC1EdgeFraction
    lda.w wC1EdgePage
    adc.w #$0000
    sta.w wC1EdgePage
    lda.w $0D64
    clc
    adc.w #$0014
    sta.w $0D64
    lda.w wC1EdgeFraction
    sec
    sbc.w $0D64
    xba
    sep #$20
    sta.w $0000,x
AdvanceRayEdgeAt39:
    rts
AdvanceRayEdgeEnd:
.ENDS

; Move left with the opposite edge widening.
.BANK 1 SLOT 0
.ORG $9832
.SECTION "RetreatRayEdge" FORCE
RetreatRayEdge:
    lda.w wC1EdgePage
    bit.b #$01
    bne RetreatRayEdgeAt39
    lda.w wC1EdgeX
    sta.w $0000,x
    rep #$20
    lda.w wC1EdgeFraction
    sec
    sbc.w wC1EdgeStep
    sta.w wC1EdgeFraction
    lda.w wC1EdgePage
    sbc.w #$0000
    sta.w wC1EdgePage
    lda.w $0D64
    clc
    adc.w #$0014
    sta.w $0D64
    lda.w wC1EdgeFraction
    clc
    adc.w $0D64
    xba
    sep #$20
    sta.w $0001,x
RetreatRayEdgeAt39:
    rts
RetreatRayEdgeEnd:
.ENDS

; Divide absolute X distance times 256 by one plus absolute Y distance.
.BANK 1 SLOT 0
.ORG $986C
.SECTION "MeasureRaySlope" FORCE
MeasureRaySlope:
    rep #$20
    lda.w wC1SpanStartX
    sec
    sbc.w wC1SpanEndX
    bcs MeasureRaySlopeAt12
    lda.w wC1SpanEndX
    sec
    sbc.w wC1SpanStartX
MeasureRaySlopeAt12:
    sep #$20
    sta.l WRDIVH
    lda.b #$00
    sta.l WRDIVL
    rep #$20
    lda.w wC1SpanStartY
    sec
    sbc.w wC1SpanEndY
    bcs MeasureRaySlopeAt30
    lda.w wC1SpanEndY
    sec
    sbc.w wC1SpanStartY
MeasureRaySlopeAt30:
    sep #$20
    inc a
    sta.l WRDIVB
    sta.w $0D6F
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDDIVL
    sta.w wC1EdgeStep
    sep #$20
    rts
MeasureRaySlopeEnd:
.ENDS

; Use 32-pixel width, forty straight rows and eight transition rows.
.BANK 1 SLOT 0
.ORG $98B8
.SECTION "DrawShortSlant" FORCE
DrawShortSlant:
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    rep #$20
    lda.w $0000,y
    clc
    adc.w #$0100
    pha
    sec
    sbc.w #$0010
    sta.w $0D64
    pla
    clc
    adc.w #$0010
    sta.w $0D66
    lda.w $0002,y
    pha
    sec
    sbc.w #$0010
    sta.w $0D68
    sec
    sbc.w #$0008
    sta.w $0D6A
    pla
    clc
    adc.w #$0010
    sta.w $0D6C
    lda.w #$0400
    sta.w wC1EdgeStep
    sep #$20
    lda.b #$28
    sta.w $0D6F
    jsr.w DrawOffsetSides
    lda.b #$08
    sta.w $0D6F
    jmp.w JoinOffsetSides
DrawShortSlantEnd:
.ENDS

; Use 48-pixel width, 224 straight rows and 144 transition rows.
.BANK 1 SLOT 0
.ORG $990C
.SECTION "DrawTallSlant" FORCE
DrawTallSlant:
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    rep #$20
    lda.w $0000,y
    clc
    adc.w #$0100
    pha
    sec
    sbc.w #$0018
    sta.w $0D64
    pla
    clc
    adc.w #$0018
    sta.w $0D66
    lda.w $0002,y
    pha
    sec
    sbc.w #$0028
    sta.w $0D68
    sec
    sbc.w #$0090
    sta.w $0D6A
    pla
    clc
    adc.w #$0028
    sta.w $0D6C
    lda.w #$0055
    sta.w wC1EdgeStep
    sep #$20
    lda.b #$E0
    sta.w $0D6F
    jsr.w DrawOffsetSides
    lda.b #$90
    sta.w $0D6F
    jmp.w JoinOffsetSides
DrawTallSlantEnd:
.ENDS

; Clamp the biased X pair and write each edge at its own starting row.
.BANK 1 SLOT 0
.ORG $9960
.SECTION "DrawOffsetSides" FORCE
DrawOffsetSides:
    phx
    phy
    rep #$20
    txa
    clc
    adc.w $0D68
    clc
    adc.w $0D68
    clc
    adc.w $0D68
    clc
    adc.w $0D68
    tay
    txa
    clc
    adc.w $0D6A
    clc
    adc.w $0D6A
    clc
    adc.w $0D6A
    clc
    adc.w $0D6A
    tax
    sep #$20
    lda.w $0D64
    sta.w $0D6E
    lda.w $0D65
    bit.b #$01
    bne DrawOffsetSidesAt45
    bit.b #$02
    bne DrawOffsetSidesAt40
    stz.w $0D6E
    bra DrawOffsetSidesAt45
DrawOffsetSidesAt40:
    lda.b #$FF
    sta.w $0D6E
DrawOffsetSidesAt45:
    lda.w $0D66
    sta.w $0D70
    lda.w $0D67
    bit.b #$01
    bne DrawOffsetSidesAt60
    bit.b #$02
    bne DrawOffsetSidesAt5B
    stz.w $0D70
    bra DrawOffsetSidesAt60
DrawOffsetSidesAt5B:
    lda.b #$FF
    sta.w $0D70
DrawOffsetSidesAt60:
    lda.w $0D6E
    sta.w $0000,y
    lda.w $0D70
    sta.w $0001,x
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    dec.w $0D6F
    bne DrawOffsetSidesAt60
    ply
    plx
    rts
DrawOffsetSidesEnd:
.ENDS

; Subtract the fractional slope as the two row positions advance in parallel.
.BANK 1 SLOT 0
.ORG $99DC
.SECTION "JoinOffsetSides" FORCE
JoinOffsetSides:
    phy
    rep #$20
    txa
    clc
    adc.w $0D6A
    clc
    adc.w $0D6A
    clc
    adc.w $0D6A
    clc
    adc.w $0D6A
    tay
    txa
    clc
    adc.w $0D6C
    clc
    adc.w $0D6C
    clc
    adc.w $0D6C
    clc
    adc.w $0D6C
    tax
    lda.w $0D66
    sta.w wC1EdgeX
    sep #$20
JoinOffsetSidesLoop2F:
    lda.w wC1EdgePage
    bit.b #$01
    bne JoinOffsetSidesAt42
    bit.b #$02
    bne JoinOffsetSidesAt3E
    lda.b #$00
    bra JoinOffsetSidesAt45
JoinOffsetSidesAt3E:
    lda.b #$FF
    bra JoinOffsetSidesAt45
JoinOffsetSidesAt42:
    lda.w wC1EdgeX
JoinOffsetSidesAt45:
    sta.w $0000,y
    sta.w $0001,x
    rep #$20
    lda.w wC1EdgeFraction
    sbc.w wC1EdgeStep
    sta.w wC1EdgeFraction
    lda.w wC1EdgePage
    sbc.w #$0000
    sta.w wC1EdgePage
    sep #$20
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    dec.w $0D6F
    bne JoinOffsetSidesLoop2F
    ply
    rts
JoinOffsetSidesEnd:
.ENDS

; Expand toward the target side by eight in both buffers, preserving empty sentinels.
.BANK 1 SLOT 0
.ORG $9A4C
.SECTION "ExpandBothWindows" FORCE
ExpandBothWindows:
    txy
    rep #$20
    txa
    clc
    adc.w #$8600
    tax
    sep #$20
    rep #$20
    tya
    clc
    adc.w #$8E00
    tay
    sep #$20
    phy
    ldy.w $0D64
    lda.w wC1TrackTarget,y
    ply
    bit.b #$80
    bne ExpandBothWindowsAt48
    lda.b #$E0
    sta.w $0D6F
ExpandBothWindowsLoop26:
    lda.w $0001,x
    cmp.b #$00
    beq ExpandBothWindowsAt3A
    clc
    adc.b #$08
    bcc ExpandBothWindowsAt34
    lda.b #$FF
ExpandBothWindowsAt34:
    sta.w $0001,x
    sta.w $0001,y
ExpandBothWindowsAt3A:
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    dec.w $0D6F
    bne ExpandBothWindowsLoop26
    rts
ExpandBothWindowsAt48:
    lda.b #$E0
    sta.w $0D6F
ExpandBothWindowsLoop4D:
    lda.w $0000,x
    cmp.b #$FF
    beq ExpandBothWindowsAt61
    sec
    sbc.b #$08
    bcs ExpandBothWindowsAt5B
    lda.b #$00
ExpandBothWindowsAt5B:
    sta.w $0000,x
    sta.w $0000,y
ExpandBothWindowsAt61:
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    dec.w $0D6F
    bne ExpandBothWindowsLoop4D
    rts
ExpandBothWindowsEnd:
.ENDS

; Compute two scaled orbit positions, order by X and extend boundaries before joining.
.BANK 1 SLOT 0
.ORG $9ABB
.SECTION "DrawOrbitSpan" FORCE
DrawOrbitSpan:
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    rep #$20
    lda.w $0000,y
    sta.w wC1OrbitX
    lda.w $0002,y
    sta.w wC1OrbitY
    lda.w $0009,y
    sta.w $0D64
    sep #$20
    lda.w $0008,y
    sta.w $0D66
    lda.b #$F4
    sta.w $0D6C
    phx
    jsr.w CalculateEllipse
    plx
    rep #$20
    lda.w $0D68
    sta.w wC1SpanStartX
    lda.w $0D6A
    sta.w wC1SpanStartY
    lda.w $0010,y
    sta.w $0D64
    sep #$20
    lda.w $000F,y
    sta.w $0D66
    lda.b #$F4
    sta.w $0D6C
    phx
    jsr.w CalculateEllipse
    plx
    rep #$20
    lda.w $0D68
    sta.w wC1SpanEndX
    lda.w $0D6A
    sta.w wC1SpanEndY
    sep #$20
    lda.w wC1SpanStartX
    cmp.w wC1SpanEndX
    bcc DrawOrbitSpanAt86
    pha
    lda.w wC1SpanStartY
    pha
    lda.w wC1SpanEndX
    sta.w wC1SpanStartX
    lda.w wC1SpanEndY
    sta.w wC1SpanStartY
    pla
    sta.w wC1SpanEndY
    pla
    sta.w wC1SpanEndX
DrawOrbitSpanAt86:
    jsr.w ExtendLeftBoundary
    jsr.w ExtendRightBoundary
    lda.w wC1SpanStartY
    cmp.w wC1SpanEndY
    bcc DrawDescendingSpan
    inx
    bra DrawAscendingSpan
DrawOrbitSpanEnd:
.ENDS

; Interpolate from start Y toward increasing row numbers.
.BANK 1 SLOT 0
.ORG $9B52
.SECTION "DrawDescendingSpan" FORCE
DrawDescendingSpan:
    phx
    rep #$20
    txa
    clc
    adc.w wC1SpanStartY
    clc
    adc.w wC1SpanStartY
    clc
    adc.w wC1SpanStartY
    clc
    adc.w wC1SpanStartY
    tax
    sep #$20
    lda.w wC1SpanEndY
    sec
    sbc.w wC1SpanStartY
    inc a
    sta.w $0D6F
    lda.w wC1SpanStartX
    inc a
    sta.w wC1EdgeX
    stz.w wC1EdgeFraction
    rep #$20
    lda.w wC1SpanEndX
    sec
    sbc.w wC1SpanStartX
    xba
    sta.l WRDIVL
    sep #$20
    lda.w $0D6F
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDDIVL
    sta.w wC1EdgeStep
    sep #$20
DrawDescendingSpanLoop54:
    lda.w wC1EdgeX
    sta.w $0000,x
    rep #$20
    lda.w wC1EdgeFraction
    clc
    adc.w wC1EdgeStep
    sta.w wC1EdgeFraction
    sep #$20
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne DrawDescendingSpanLoop54
    plx
    rts
DrawDescendingSpanEnd:
.ENDS

; Interpolate toward decreasing row numbers.
.BANK 1 SLOT 0
.ORG $9BC5
.SECTION "DrawAscendingSpan" FORCE
DrawAscendingSpan:
    phx
    rep #$20
    txa
    clc
    adc.w wC1SpanStartY
    clc
    adc.w wC1SpanStartY
    clc
    adc.w wC1SpanStartY
    clc
    adc.w wC1SpanStartY
    tax
    sep #$20
    lda.w wC1SpanStartY
    sec
    sbc.w wC1SpanEndY
    inc a
    sta.w $0D6F
    lda.w wC1SpanStartX
    dec a
    sta.w wC1EdgeX
    stz.w wC1EdgeFraction
    rep #$20
    lda.w wC1SpanEndX
    sec
    sbc.w wC1SpanStartX
    xba
    sta.l WRDIVL
    sep #$20
    lda.w $0D6F
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDDIVL
    sta.w wC1EdgeStep
    sep #$20
DrawAscendingSpanLoop54:
    lda.w wC1EdgeX
    sta.w $0000,x
    rep #$20
    lda.w wC1EdgeFraction
    clc
    adc.w wC1EdgeStep
    sta.w wC1EdgeFraction
    sep #$20
    dex
    dex
    dex
    dex
    dec.w $0D6F
    bne DrawAscendingSpanLoop54
    plx
    rts
DrawAscendingSpanEnd:
.ENDS

; Fill the preceding 224 right entries with end X minus one.
.BANK 1 SLOT 0
.ORG $9C38
.SECTION "ExtendRightBoundary" FORCE
ExtendRightBoundary:
    phx
    rep #$20
    txa
    clc
    adc.w wC1SpanEndY
    clc
    adc.w wC1SpanEndY
    clc
    adc.w wC1SpanEndY
    clc
    adc.w wC1SpanEndY
    tax
    sep #$20
    lda.b #$E0
    sta.w $0D6F
    lda.w wC1SpanEndX
    dec a
ExtendRightBoundaryLoop20:
    sta.w $0001,x
    dex
    dex
    dex
    dex
    dec.w $0D6F
    bne ExtendRightBoundaryLoop20
    plx
    rts
ExtendRightBoundaryEnd:
.ENDS

; Fill the preceding 224 left entries with start X plus one.
.BANK 1 SLOT 0
.ORG $9C66
.SECTION "ExtendLeftBoundary" FORCE
ExtendLeftBoundary:
    phx
    rep #$20
    txa
    clc
    adc.w wC1SpanStartY
    clc
    adc.w wC1SpanStartY
    clc
    adc.w wC1SpanStartY
    clc
    adc.w wC1SpanStartY
    tax
    sep #$20
    lda.b #$E0
    sta.w $0D6F
    lda.w wC1SpanStartX
    inc a
ExtendLeftBoundaryLoop20:
    sta.w $0000,x
    dex
    dex
    dex
    dex
    dec.w $0D6F
    bne ExtendLeftBoundaryLoop20
    plx
    rts
ExtendLeftBoundaryEnd:
.ENDS

; Offset the paired center positions by minus and plus the remaining row count.
.BANK 1 SLOT 0
.ORG $9C94
.SECTION "PlotForwardCurve" FORCE
PlotForwardCurve:
    phx
    jsr.w PrepareSlopedCurve
PlotForwardCurveLoop04:
    phx
    ldx.w $0D66
    lda.l romWaveHeights,x
    sta.l WRMPYB
    plx
    rep #$20
    lda.w $0D65
    clc
    adc.w $0D68
    sta.w $0D65
    sep #$20
    lda.l RDMPYH
    sta.w $0D6A
    rep #$20
    lda.w $0D6C
    sec
    sbc.w $0D6F
    pha
    sec
    sbc.w $0D6A
    jsr.w ClampWindowX
    sep #$20
    sta.w $0000,x
    rep #$20
    pla
    clc
    adc.w $0D6A
    jsr.w ClampWindowX
    sep #$20
    sta.w $0001,x
    rep #$20
    lda.w $0D6C
    clc
    adc.w $0D6F
    pha
    sec
    sbc.w $0D6A
    jsr.w ClampWindowX
    sep #$20
    sta.w $0000,y
    rep #$20
    pla
    clc
    adc.w $0D6A
    jsr.w ClampWindowX
    sep #$20
    sta.w $0001,y
    dey
    dey
    dey
    dey
    inx
    inx
    inx
    inx
    dec.w $0D6F
    beq PlotForwardCurveAt80
    jmp.w PlotForwardCurveLoop04
PlotForwardCurveAt80:
    plx
    rts
PlotForwardCurveEnd:
.ENDS

; Reverse the signs of the two center displacements.
.BANK 1 SLOT 0
.ORG $9D16
.SECTION "PlotReverseCurve" FORCE
PlotReverseCurve:
    phx
    jsr.w PrepareSlopedCurve
PlotReverseCurveLoop04:
    phx
    ldx.w $0D66
    lda.l romWaveHeights,x
    sta.l WRMPYB
    plx
    rep #$20
    lda.w $0D65
    clc
    adc.w $0D68
    sta.w $0D65
    sep #$20
    lda.l RDMPYH
    sta.w $0D6A
    rep #$20
    lda.w $0D6C
    clc
    adc.w $0D6F
    pha
    sec
    sbc.w $0D6A
    jsr.w ClampWindowX
    sep #$20
    sta.w $0000,x
    rep #$20
    pla
    clc
    adc.w $0D6A
    jsr.w ClampWindowX
    sep #$20
    sta.w $0001,x
    rep #$20
    lda.w $0D6C
    sec
    sbc.w $0D6F
    pha
    sec
    sbc.w $0D6A
    jsr.w ClampWindowX
    sep #$20
    sta.w $0000,y
    rep #$20
    pla
    clc
    adc.w $0D6A
    jsr.w ClampWindowX
    sep #$20
    sta.w $0001,y
    dey
    dey
    dey
    dey
    inx
    inx
    inx
    inx
    dec.w $0D6F
    beq PlotReverseCurveAt80
    jmp.w PlotReverseCurveLoop04
PlotReverseCurveAt80:
    plx
    rts
PlotReverseCurveEnd:
.ENDS

; Bias X by 256, set up half-radius scaling and calculate the sample increment.
.BANK 1 SLOT 0
.ORG $9D98
.SECTION "PrepareSlopedCurve" FORCE
PrepareSlopedCurve:
    rep #$20
    stz.w $0D64
    stz.w $0D66
    lda.w wC1Radius
    and.w #$00FF
    inc a
    asl a
    asl a
    sta.w $0D68
    txa
    clc
    adc.w wC1CenterRow
    clc
    adc.w $0D68
    dec a
    dec a
    dec a
    dec a
    tay
    txa
    adc.w wC1CenterRow
    sec
    sbc.w $0D68
    tax
    lda.w #$FFFF
    sta.l WRDIVL
    sep #$20
    lda.w wC1Radius
    sta.l WRDIVB
    pha
    lsr a
    sta.l WRMPYA
    pla
    inc a
    sta.w $0D6F
    stz.w $0D70
    stz.w $0D6B
    rep #$20
    lda.w wC1CenterX
    clc
    adc.w #$0100
    sta.w $0D6C
    lda.l RDDIVL
    sta.w $0D68
    sep #$20
    rts
PrepareSlopedCurveEnd:
.ENDS

; A16. Clip the biased coordinate to zero or FF outside page one.
.BANK 1 SLOT 0
.ORG $9DFA
.SECTION "ClampWindowX" FORCE
ClampWindowX:
    bit.w #$0200
    bne ClampWindowXAt0F
    bit.w #$0100
    beq ClampWindowXAt0B
    rts
ClampWindowXAt0B:
    lda.w #$0000
    rts
ClampWindowXAt0F:
    lda.w #$00FF
    rts
ClampWindowXEnd:
.ENDS

; Keep the left boundary at zero and scale the half width around center plus 32.
.BANK 1 SLOT 0
.ORG $9E0D
.SECTION "PlotRightCurve" FORCE
PlotRightCurve:
    stz.w $0D35
    stz.w $0D70
    rep #$20
    stz.w $0D64
    stz.w $0D66
    lda.w wC1Radius
    and.w #$00FF
    inc a
    asl a
    asl a
    dec a
    dec a
    dec a
    dec a
    sta.w $0D68
    txa
    clc
    adc.w wC1CenterRow
    clc
    adc.w $0D68
    dec a
    dec a
    dec a
    dec a
    tay
    txa
    clc
    adc.w wC1CenterRow
    sec
    sbc.w $0D68
    tax
    lda.w #$FFFF
    sta.l WRDIVL
    sep #$20
    lda.w wC1Radius
    sta.l WRDIVB
    sta.w $0D6F
    rep #$20
    lda.w wC1CenterX
    clc
    adc.w #$0120
    sta.w $0D6A
    lda.l RDDIVL
    sta.w $0D68
    sep #$20
    lda.w wC1Radius
    sta.l WRMPYA
PlotRightCurveLoop65:
    phx
    ldx.w $0D66
    lda.l romWaveHeights,x
    sta.l WRMPYB
    plx
    rep #$20
    lda.w $0D65
    clc
    adc.w $0D68
    sta.w $0D65
    sep #$20
    lda.l RDMPYH
    rep #$20
    and.w #$00FF
    sta.w $0D6C
    lda.w $0D6A
    sec
    sbc.w $0D6C
    pha
    sec
    sbc.w $0D6F
    jsr.w ClampWindowX
    sep #$20
    sta.w $0001,x
    rep #$20
    pla
    clc
    adc.w $0D6F
    jsr.w ClampWindowX
    sep #$20
    sta.w $0001,y
    lda.b #$00
    sta.w $0000,x
    sta.w $0000,y
    inx
    inx
    inx
    inx
    dey
    dey
    dey
    dey
    dec.w $0D6F
    bne PlotRightCurveLoop65
    rts
PlotRightCurveEnd:
.ENDS
