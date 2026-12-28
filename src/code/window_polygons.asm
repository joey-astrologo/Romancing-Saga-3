; Use two points around the target at angle plus and minus 0110, and the actor center.
.BANK 1 SLOT 0
.ORG $9ED2
.SECTION "DrawTargetSector" FORCE
DrawTargetSector:
    ldy.w $0D64
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w wC1OrbitX
    lda.w $0D66
    sta.w wC1OrbitY
    lda.w wC1TrackSigns,y
    clc
    adc.w #$0110
    sta.w $0D64
    sep #$20
    lda.w wC1WindowARadius
    sta.w $0D66
    jsr.w CalculateOrbit
    rep #$20
    lda.w $0D68
    clc
    adc.w #$0100
    sta.w wC1VertexAX
    lda.w $0D6A
    clc
    adc.w #$0100
    sta.w wC1VertexAY
    lda.w wC1TrackSigns,y
    sec
    sbc.w #$0110
    sta.w $0D64
    sep #$20
    jsr.w CalculateOrbit
    rep #$20
    lda.w $0D68
    clc
    adc.w #$0100
    sta.w wC1VertexBX
    lda.w $0D6A
    clc
    adc.w #$0100
    sta.w wC1VertexBY
    sep #$20
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0100
    sta.w wC1VertexCX
    lda.w $0D66
    clc
    adc.w #$0100
    sta.w wC1VertexCY
    sep #$20
    jmp.w DrawClippedTriangle
DrawTargetSectorEnd:
.ENDS

; Form a triangle around the track with a radius-dependent tip and two short legs.
.BANK 1 SLOT 0
.ORG $9F65
.SECTION "DrawTrackArrow" FORCE
DrawTrackArrow:
    ldy.w $0D64
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    rep #$20
    lda.w wC1TrackX,y
    sta.w wC1OrbitX
    lda.w wC1TrackY,y
    sta.w wC1OrbitY
    lda.w wC1TrackSigns,y
    sta.w $0D64
    sep #$20
    lda.w wC1TrackAmplitude,y
    sta.w $0D66
    jsr.w CalculateOrbit
    rep #$20
    lda.w $0D68
    clc
    adc.w #$0100
    sta.w wC1VertexAX
    lda.w $0D6A
    clc
    adc.w #$0100
    sta.w wC1VertexAY
    lda.w wC1TrackSigns,y
    clc
    adc.w #$01D0
    sta.w $0D64
    sep #$20
    lda.b #$08
    sta.w $0D66
    jsr.w CalculateOrbit
    rep #$20
    lda.w $0D68
    clc
    adc.w #$0100
    sta.w wC1VertexBX
    lda.w $0D6A
    clc
    adc.w #$0100
    sta.w wC1VertexBY
    lda.w wC1TrackSigns,y
    sec
    sbc.w #$01D0
    sta.w $0D64
    sep #$20
    jsr.w CalculateOrbit
    rep #$20
    lda.w $0D68
    clc
    adc.w #$0100
    sta.w wC1VertexCX
    lda.w $0D6A
    clc
    adc.w #$0100
    sta.w wC1VertexCY
    sep #$20
    jmp.w DrawTriangle
DrawTrackArrowEnd:
.ENDS

; Bias endpoints and order by Y. Choose the near and far edge from the X comparison.
.BANK 1 SLOT 0
.ORG $9FFA
.SECTION "DrawWindowLine" FORCE
DrawWindowLine:
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    jsr.w BiasWindowEndpoints
    jsr.w MeasureWindowEdge
    stx.w $0D64
    rep #$20
    lda.w wC1SpanStartY
    sec
    sbc.w #$0100
    asl a
    asl a
    clc
    adc.w $0D64
    tax
    stz.w wC1EdgeFraction
    stz.w wC1EdgePage
    lda.w wC1SpanStartX
    sta.w wC1EdgeX
    cmp.w wC1SpanEndX
    sep #$20
    bcs DrawNegativeLine
    bra DrawPositiveLine
DrawWindowLineEnd:
.ENDS

; Write the left limit, add the slope and emit the next X as right limit.
.BANK 1 SLOT 0
.ORG $A031
.SECTION "DrawPositiveLine" FORCE
DrawPositiveLine:
    lda.w wC1EdgeX
    sta.w $0000,x
    lda.w wC1EdgePage
    bit.b #$01
    bne DrawPositiveLineAt1A
    stz.w $0000,x
    bit.b #$02
    beq DrawPositiveLineAt1A
    lda.b #$FF
    sta.w $0000,x
    rts
DrawPositiveLineAt1A:
    rep #$20
    lda.w wC1EdgeFraction
    clc
    adc.w wC1EdgeStep
    sta.w wC1EdgeFraction
    lda.w wC1EdgePage
    adc.w #$0000
    sta.w wC1EdgePage
    sep #$20
    lda.w wC1EdgeX
    sta.w $0001,x
    lda.w wC1EdgePage
    bit.b #$01
    bne DrawPositiveLineAt51
    pha
    lda.b #$FF
    sta.w $0001,x
    pla
    bit.b #$02
    bne DrawPositiveLineAt51
    lda.b #$FF
    sta.w $0000,x
    stz.w $0001,x
DrawPositiveLineAt51:
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne DrawPositiveLine
    rts
DrawPositiveLineEnd:
.ENDS

; Emit the current right limit then subtract the slope for the left.
.BANK 1 SLOT 0
.ORG $A08C
.SECTION "DrawNegativeLine" FORCE
DrawNegativeLine:
    lda.w wC1EdgeX
    sta.w $0001,x
    lda.w wC1EdgePage
    bit.b #$01
    bne DrawNegativeLineAt1C
    pha
    lda.b #$FF
    sta.w $0001,x
    pla
    bit.b #$02
    bne DrawNegativeLineAt1C
    stz.w $0001,x
    rts
DrawNegativeLineAt1C:
    rep #$20
    lda.w wC1EdgeFraction
    sec
    sbc.w wC1EdgeStep
    sta.w wC1EdgeFraction
    lda.w wC1EdgePage
    sbc.w #$0000
    sta.w wC1EdgePage
    sep #$20
    lda.w wC1EdgeX
    sta.w $0000,x
    lda.w wC1EdgePage
    bit.b #$01
    bne DrawNegativeLineAt4F
    stz.w $0000,x
    bit.b #$02
    beq DrawNegativeLineAt4F
    lda.b #$FF
    sta.w $0000,x
    stz.w $0001,x
DrawNegativeLineAt4F:
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne DrawNegativeLine
    rts
DrawNegativeLineEnd:
.ENDS

; Sort endpoints by Y and divide absolute horizontal distance shifted by eight
; by the row difference. For a horizontal segment keep the initial one-row step.
.BANK 1 SLOT 0
.ORG $A0E5
.SECTION "MeasureWindowEdge" FORCE
MeasureWindowEdge:
    lda.b #$01
    sta.w $0D6F
    rep #$20
    lda.w wC1SpanStartX
    sec
    sbc.w wC1SpanEndX
    bcs MeasureWindowEdgeAt17
    lda.w wC1SpanEndX
    sec
    sbc.w wC1SpanStartX
MeasureWindowEdgeAt17:
    sep #$20
    sta.l WRDIVH
    sta.w $0D45
    lda.b #$00
    sta.l WRDIVL
    sta.w wC1EdgeStep
    rep #$20
    lda.w wC1SpanEndY
    sec
    sbc.w wC1SpanStartY
    bcs MeasureWindowEdgeAt54
    lda.w wC1SpanStartX
    pha
    lda.w wC1SpanEndX
    sta.w wC1SpanStartX
    pla
    sta.w wC1SpanEndX
    lda.w wC1SpanStartY
    pha
    lda.w wC1SpanEndY
    sta.w wC1SpanStartY
    pla
    sta.w wC1SpanEndY
    sec
    sbc.w wC1SpanStartY
MeasureWindowEdgeAt54:
    sep #$20
    sta.l WRDIVB
    cmp.b #$00
    bne MeasureWindowEdgeAt5F
    rts
MeasureWindowEdgeAt5F:
    sta.w $0D6F
    rep #$20
    lda.l $004214
    sta.w wC1EdgeStep
    sep #$20
    rts
MeasureWindowEdgeEnd:
.ENDS

; Add 256 to all four span coordinates.
.BANK 1 SLOT 0
.ORG $A153
.SECTION "BiasWindowEndpoints" FORCE
BiasWindowEndpoints:
    rep #$20
    lda.w wC1SpanStartX
    clc
    adc.w #$0100
    sta.w wC1SpanStartX
    lda.w wC1SpanStartY
    clc
    adc.w #$0100
    sta.w wC1SpanStartY
    lda.w wC1SpanEndX
    clc
    adc.w #$0100
    sta.w wC1SpanEndX
    lda.w wC1SpanEndY
    clc
    adc.w #$0100
    sta.w wC1SpanEndY
    sep #$20
    rts
BiasWindowEndpointsEnd:
.ENDS

; Use angle offsets of 32.
.BANK 1 SLOT 0
.ORG $A180
.SECTION "DrawWideSector" FORCE
DrawWideSector:
    lda.b #$20
    bra DrawPivotSector
DrawWideSectorEnd:
.ENDS

; Use angle offsets of eight.
.BANK 1 SLOT 0
.ORG $A184
.SECTION "DrawNarrowSector" FORCE
DrawNarrowSector:
    lda.b #$08
DrawNarrowSectorEnd:
.ENDS

; Generate three vertices from the pivot and two orbit points. Use alternate
; clipping limits on the middle edge.
.BANK 1 SLOT 0
.ORG $A186
.SECTION "DrawPivotSector" FORCE
DrawPivotSector:
    sta.w $0D3C
    stz.w $0D3D
    ldy.w $0D64
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    rep #$20
    lda.w wC1TrackPivotX,y
    sta.w wC1OrbitX
    sta.w wC1VertexAX
    lda.w wC1TrackPivotY,y
    sta.w wC1OrbitY
    sta.w wC1VertexAY
    lda.w wC1TrackSigns,y
    sec
    sbc.w $0D3C
    sta.w $0D64
    sep #$20
    lda.w wC1TrackAmplitude,y
    sta.w $0D66
    jsr.w CalculateOrbit
    rep #$20
    lda.w $0D68
    sta.w wC1VertexBX
    lda.w $0D6A
    sta.w wC1VertexBY
    lda.w wC1TrackSigns,y
    clc
    adc.w $0D3C
    sta.w $0D64
    sep #$20
    jsr.w CalculateOrbit
    rep #$20
    lda.w $0D68
    sta.w wC1VertexCX
    lda.w $0D6A
    sta.w wC1VertexCY
    lda.w #$00FF
    sta.w $0D75
    sep #$20
    jsr.w DrawSectorEdge
    rep #$20
    lda.w #$01FE
    sta.w $0D75
    sep #$20
    jsr.w DrawSectorEdge
    rep #$20
    lda.w #$00FF
    sta.w $0D75
    sep #$20
    bra DrawSectorEdge
DrawPivotSectorEnd:
.ENDS

; Select the right boundary byte when start Y is smaller.
.BANK 1 SLOT 0
.ORG $A210
.SECTION "SelectSectorSide" FORCE
SelectSectorSide:
    rep #$20
    lda.w wC1SpanStartY
    cmp.w wC1SpanEndY
    bcs SelectSectorSideAt0B
    inx
SelectSectorSideAt0B:
    sep #$20
    rts
SelectSectorSideEnd:
.ENDS

; Rotate points, measure the current edge and choose the sign of the X increment.
.BANK 1 SLOT 0
.ORG $A21E
.SECTION "DrawSectorEdge" FORCE
DrawSectorEdge:
    phx
    jsr.w RotateVertices
    jsr.w BiasWindowEndpoints
    jsr.w SelectSectorSide
    jsr.w MeasureWindowEdge
    stx.w $0D64
    rep #$20
    lda.w wC1SpanStartY
    sec
    sbc.w #$0100
    asl a
    asl a
    clc
    adc.w $0D64
    tax
    stz.w wC1EdgeFraction
    stz.w wC1EdgePage
    lda.w wC1SpanStartX
    sta.w wC1EdgeX
    cmp.w wC1SpanEndX
    sep #$20
    bcc DrawSectorEdgeAt38
    jsr.w RetreatSectorX
    bra DrawSectorEdgeAt3B
DrawSectorEdgeAt38:
    jsr.w AdvanceSectorX
DrawSectorEdgeAt3B:
    plx
    rts
DrawSectorEdgeEnd:
.ENDS

; Add slope once per row, using the byte pair at 0D75 for offscreen limits.
.BANK 1 SLOT 0
.ORG $A25B
.SECTION "AdvanceSectorX" FORCE
AdvanceSectorX:
    lda.w wC1EdgePage
    bit.b #$01
    bne AdvanceSectorXAt1B
    pha
    lda.w $0D76
    sta.w $0000,x
    pla
    bit.b #$02
    beq AdvanceSectorXAt21
    lda.w $0D75
    sta.w $0000,x
    bra AdvanceSectorXAt21
AdvanceSectorXAt1B:
    lda.w wC1EdgeX
    sta.w $0000,x
AdvanceSectorXAt21:
    rep #$20
    lda.w wC1EdgeFraction
    clc
    adc.w wC1EdgeStep
    sta.w wC1EdgeFraction
    lda.w wC1EdgePage
    adc.w #$0000
    sta.w wC1EdgePage
    sep #$20
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne AdvanceSectorX
    rts
AdvanceSectorXEnd:
.ENDS

; Subtract slope and apply the same limits.
.BANK 1 SLOT 0
.ORG $A29D
.SECTION "RetreatSectorX" FORCE
RetreatSectorX:
    lda.w wC1EdgePage
    bit.b #$01
    bne RetreatSectorXAt1B
    pha
    lda.w $0D76
    sta.w $0000,x
    pla
    bit.b #$02
    beq RetreatSectorXAt21
    lda.w $0D75
    sta.w $0000,x
    bra RetreatSectorXAt21
RetreatSectorXAt1B:
    lda.w wC1EdgeX
    sta.w $0000,x
RetreatSectorXAt21:
    rep #$20
    lda.w wC1EdgeFraction
    sec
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
    dec.w $0D6F
    bne RetreatSectorX
    rts
RetreatSectorXEnd:
.ENDS

; Grow the span toward X=255. Divide distance and remainder separately
; and mirror each new row around track Y.
.BANK 1 SLOT 0
.ORG $A2DF
.SECTION "DrawGrowingWedge" FORCE
DrawGrowingWedge:
    phy
    ldy.w $0D64
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    inc.w wC1EffectScratch
    rep #$20
    lda.w wC1TrackX,y
    sta.w wC1SpanStartX
    lda.w #$00FF
    sta.w wC1SpanEndX
    lda.w wC1TrackY,y
    sta.w wC1SpanStartY
    clc
    adc.w wC1EffectScratch
    sta.w wC1SpanEndY
    sep #$20
    jsr.w BiasWindowEndpoints
    jsr.w MeasureWindowEdge
    lda.w wC1EffectScratch
    sta.w $0D6F
    stx.w $0D64
    rep #$20
    lda.w wC1SpanStartY
    sec
    sbc.w #$0100
    asl a
    asl a
    clc
    adc.w $0D64
    tax
    tay
    lda.w wC1SpanEndX
    sec
    sbc.w wC1SpanStartX
    sta.l WRDIVL
    sep #$20
    lda.w $0D6F
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    lda.l $004214
    sta.w $0D45
    stz.w wC1EdgeStep
    lda.l RDMPYL
    sta.l WRDIVH
    lda.b #$00
    sta.l WRDIVL
    lda.w $0D6F
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l $004214
    clc
    adc.w wC1EdgeStep
    sta.w wC1EdgeStep
    stz.w wC1EdgeFraction
    stz.w wC1EdgePage
    lda.w wC1SpanStartX
    sta.w wC1EdgeX
    sep #$20
DrawGrowingWedgeLoopA7:
    lda.w wC1EdgeX
    sta.w $0000,x
    sta.w $0000,y
    lda.w wC1EdgePage
    bit.b #$01
    bne DrawGrowingWedgeAtBF
    stz.w $0000,x
    lda.b #$00
    sta.w $0000,y
DrawGrowingWedgeAtBF:
    lda.b #$FF
    sta.w $0001,x
    sta.w $0001,y
    rep #$20
    lda.w wC1EdgeFraction
    clc
    adc.w wC1EdgeStep
    sta.w wC1EdgeFraction
    lda.w wC1EdgePage
    adc.w #$0000
    sta.w wC1EdgePage
    sep #$20
    dex
    dex
    dex
    dex
    iny
    iny
    iny
    iny
    dec.w $0D6F
    bne DrawGrowingWedgeLoopA7
    ply
    rts
DrawGrowingWedgeEnd:
.ENDS

; Build three track-relative vertices then draw with clipping.
.BANK 1 SLOT 0
.ORG $A3CC
.SECTION "DrawTrackTriangle" FORCE
DrawTrackTriangle:
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    ldy.w $0D64
    rep #$20
    lda.w wC1TrackX,y
    sta.w $0D6C
    lda.w wC1TrackY,y
    sta.w $0D6E
    sep #$20
    jsr.w LoadTrackTriangle
    jmp.w DrawClippedTriangle
DrawTrackTriangleEnd:
.ENDS

; Sign extend three EA:FBEA coordinate pairs, add track origin and bias by 256.
.BANK 1 SLOT 0
.ORG $A3EE
.SECTION "LoadTrackTriangle" FORCE
LoadTrackTriangle:
    phx
    ldy.w #$0000
LoadTrackTriangleLoop04:
    ldx.w wC1EffectScratch
    lda.l $EAFBEA,x
    sta.w $0D70
    stz.w $0D71
    bit.b #$80
    beq LoadTrackTriangleAt1A
    lda.b #$FF
    sta.w $0D71
LoadTrackTriangleAt1A:
    rep #$20
    lda.w $0D70
    clc
    adc.w $0D6C
    clc
    adc.w #$0100
    sta.w wC1VertexAX,y
    sep #$20
    lda.l $EAFBEB,x
    sta.w $0D70
    stz.w $0D71
    bit.b #$80
    beq LoadTrackTriangleAt3F
    lda.b #$FF
    sta.w $0D71
LoadTrackTriangleAt3F:
    rep #$20
    lda.w $0D70
    clc
    adc.w $0D6E
    clc
    adc.w #$0100
    sta.w wC1VertexAY,y
    inc.w wC1EffectScratch
    inc.w wC1EffectScratch
    sep #$20
    iny
    iny
    iny
    iny
    cpy.w #$000C
    bne LoadTrackTriangleLoop04
    plx
    rts
LoadTrackTriangleEnd:
.ENDS

; Step through four triples of indices into the EA:F3EA point set.
.BANK 1 SLOT 0
.ORG $A450
.SECTION "DrawFourTriangles" FORCE
DrawFourTriangles:
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    ldy.w $0D64
    rep #$20
    lda.w wC1TrackX,y
    sta.w $0D6C
    lda.w wC1TrackY,y
    sta.w $0D6E
    lda.w wC1EffectScratch
    sta.w $0D64
    lda.w $0D84
    clc
    adc.w #$F3EA
    sta.w $0D68
    sep #$20
    jsr.w ReadTriangleVertices
    rep #$20
    lda.w wC1EffectScratch
    clc
    adc.w #$0006
    sta.w wC1EffectScratch
    cmp.w #$0018
    bne DrawFourTrianglesAt43
    stz.w wC1EffectScratch
DrawFourTrianglesAt43:
    sep #$20
    jmp.w DrawTriangle
DrawFourTrianglesEnd:
.ENDS

; Use only two triples for the EA:F7EA point set.
.BANK 1 SLOT 0
.ORG $A498
.SECTION "DrawTwoTriangles" FORCE
DrawTwoTriangles:
    inc.w wC1SwapA
    jsr.w LocateWindowSlice
    jsr.w ClearWindowSlice
    ldy.w $0D64
    rep #$20
    lda.w wC1TrackX,y
    sta.w $0D6C
    lda.w wC1TrackY,y
    sta.w $0D6E
    lda.w $0D82
    sta.w $0D64
    lda.w $0D84
    clc
    adc.w #$F7EA
    sta.w $0D68
    sep #$20
    jsr.w ReadTriangleVertices
    rep #$20
    lda.w $0D82
    clc
    adc.w #$0006
    sta.w $0D82
    cmp.w #$000C
    bne DrawTwoTrianglesAt43
    stz.w $0D82
DrawTwoTrianglesAt43:
    sep #$20
    jmp.w DrawTriangle
DrawTwoTrianglesEnd:
.ENDS

; Index signed coordinate pairs using C1:A54F words, returning three biased points.
.BANK 1 SLOT 0
.ORG $A4E0
.SECTION "ReadTriangleVertices" FORCE
ReadTriangleVertices:
    phx
    ldy.w #$0000
    rep #$20
ReadTriangleVerticesLoop06:
    ldx.w $0D64
    lda.l TrianglePointOffsets,x
    clc
    adc.w $0D68
    tax
    sep #$20
    lda.l $EA0000,x
    sta.w $0D70
    stz.w $0D71
    bit.b #$80
    beq ReadTriangleVerticesAt27
    lda.b #$FF
    sta.w $0D71
ReadTriangleVerticesAt27:
    rep #$20
    lda.w $0D70
    clc
    adc.w $0D6C
    clc
    adc.w #$0100
    sta.w wC1VertexAX,y
    sep #$20
    lda.l $EA0001,x
    sta.w $0D70
    stz.w $0D71
    bit.b #$80
    beq ReadTriangleVerticesAt4C
    lda.b #$FF
    sta.w $0D71
ReadTriangleVerticesAt4C:
    rep #$20
    lda.w $0D70
    clc
    adc.w $0D6E
    clc
    adc.w #$0100
    sta.w wC1VertexAY,y
    iny
    iny
    iny
    iny
    inc.w $0D64
    inc.w $0D64
    cpy.w #$000C
    bne ReadTriangleVerticesLoop06
    sep #$20
    plx
    rts
ReadTriangleVerticesEnd:
.ENDS

; For each edge choose left or right, rotate the vertices and step in X by signed slope.
.BANK 1 SLOT 0
.ORG $A567
.SECTION "DrawTriangle" FORCE
DrawTriangle:
    lda.b #$03
DrawTriangleLoop02:
    pha
    phx
    jsr.w SelectTriangleSide
    jsr.w RotateVertices
    jsr.w MeasureWindowEdge
    stx.w $0D64
    rep #$20
    lda.w wC1SpanStartY
    sec
    sbc.w #$0100
    asl a
    asl a
    clc
    adc.w $0D64
    tax
    stz.w wC1EdgeFraction
    stz.w wC1EdgePage
    lda.w wC1SpanStartX
    sta.w wC1EdgeX
    cmp.w wC1SpanEndX
    sep #$20
    bcc DrawTriangleAt38
    jsr.w RetreatTriangleX
    bra DrawTriangleAt3B
DrawTriangleAt38:
    jsr.w AdvanceTriangleX
DrawTriangleAt3B:
    plx
    pla
    dec a
    beq DrawTriangleAt43
    jmp.w DrawTriangleLoop02
DrawTriangleAt43:
    rts
DrawTriangleEnd:
.ENDS

; Export the first two points as a span and rotate A,B,C into B,C,A.
.BANK 1 SLOT 0
.ORG $A5AB
.SECTION "RotateVertices" FORCE
RotateVertices:
    rep #$20
    lda.w wC1VertexAX
    sta.w wC1SpanStartX
    lda.w wC1VertexAY
    sta.w wC1SpanStartY
    lda.w wC1VertexBX
    sta.w wC1SpanEndX
    lda.w wC1VertexBY
    sta.w wC1SpanEndY
    lda.w wC1VertexAX
    pha
    lda.w wC1VertexAY
    pha
    lda.w wC1VertexBX
    sta.w wC1VertexAX
    lda.w wC1VertexBY
    sta.w wC1VertexAY
    lda.w wC1VertexCX
    sta.w wC1VertexBX
    lda.w wC1VertexCY
    sta.w wC1VertexBY
    pla
    sta.w wC1VertexCY
    pla
    sta.w wC1VertexCX
    sep #$20
    rts
RotateVerticesEnd:
.ENDS

; Step through X in A16, switching to byte stores for the integral component.
.BANK 1 SLOT 0
.ORG $A5F0
.SECTION "AdvanceTriangleX" FORCE
AdvanceTriangleX:
    stz.w $0D70
    rep #$20
    lda.w wC1EdgeFraction
AdvanceTriangleXLoop08:
    adc.w wC1EdgeStep
    xba
    sep #$20
    sta.w $0000,x
    rep #$20
    xba
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne AdvanceTriangleXLoop08
    sep #$20
    rts
AdvanceTriangleXEnd:
.ENDS

; Step in the opposite direction for decreasing X.
.BANK 1 SLOT 0
.ORG $A610
.SECTION "RetreatTriangleX" FORCE
RetreatTriangleX:
    stz.w $0D70
    rep #$20
    lda.w wC1EdgeFraction
RetreatTriangleXLoop08:
    sbc.w wC1EdgeStep
    xba
    sep #$20
    sta.w $0000,x
    rep #$20
    xba
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne RetreatTriangleXLoop08
    sep #$20
    rts
RetreatTriangleXEnd:
.ENDS

; Compare the two rays from vertex A to choose which boundary byte to write.
.BANK 1 SLOT 0
.ORG $A630
.SECTION "SelectTriangleSide" FORCE
SelectTriangleSide:
    rep #$20
    jsr.w MeasureEdgeAB
    jsr.w CalculateEdgeRatio
    sta.w $0D6A
    jsr.w MeasureEdgeAC
    jsr.w CalculateEdgeRatio
    sta.w $0D6E
    jsr.w CompareEdgeDirections
    sep #$20
    rts
SelectTriangleSideEnd:
.ENDS

; A16. Compare quadrant codes, breaking ties using ratios. Increment X for right.
.BANK 1 SLOT 0
.ORG $A64A
.SECTION "CompareEdgeDirections" FORCE
CompareEdgeDirections:
    lda.w $0D68
    dec a
    beq CompareEdgeDirectionsAt31
    dec a
    beq CompareEdgeDirectionsAt56
    dec a
    beq CompareEdgeDirectionsAt7B
    lda.w $0D6C
    dec a
    beq CompareEdgeDirectionsAt23
    dec a
    beq CompareEdgeDirectionsAt24
    dec a
    beq CompareEdgeDirectionsAt26
    lda.w $0D6A
    cmp.w $0D6E
    bcs CompareEdgeDirectionsAt21
    rts
CompareEdgeDirectionsAt21:
    inx
    rts
CompareEdgeDirectionsAt23:
    rts
CompareEdgeDirectionsAt24:
    inx
    rts
CompareEdgeDirectionsAt26:
    lda.w $0D6A
    cmp.w $0D6E
    bcc CompareEdgeDirectionsAt2F
    rts
CompareEdgeDirectionsAt2F:
    inx
    rts
CompareEdgeDirectionsAt31:
    lda.w $0D6C
    dec a
    beq CompareEdgeDirectionsAt3F
    dec a
    beq CompareEdgeDirectionsAt4A
    dec a
    beq CompareEdgeDirectionsAt55
    inx
    rts
CompareEdgeDirectionsAt3F:
    lda.w $0D6A
    cmp.w $0D6E
    bcc CompareEdgeDirectionsAt48
    rts
CompareEdgeDirectionsAt48:
    inx
    rts
CompareEdgeDirectionsAt4A:
    lda.w $0D6A
    cmp.w $0D6E
    bcs CompareEdgeDirectionsAt53
    rts
CompareEdgeDirectionsAt53:
    inx
    rts
CompareEdgeDirectionsAt55:
    rts
CompareEdgeDirectionsAt56:
    lda.w $0D6C
    dec a
    beq CompareEdgeDirectionsAt64
    dec a
    beq CompareEdgeDirectionsAt6F
    dec a
    beq CompareEdgeDirectionsAt7A
    inx
    rts
CompareEdgeDirectionsAt64:
    lda.w $0D6A
    cmp.w $0D6E
    bcc CompareEdgeDirectionsAt6D
    rts
CompareEdgeDirectionsAt6D:
    inx
    rts
CompareEdgeDirectionsAt6F:
    lda.w $0D6A
    cmp.w $0D6E
    bcs CompareEdgeDirectionsAt78
    rts
CompareEdgeDirectionsAt78:
    inx
    rts
CompareEdgeDirectionsAt7A:
    rts
CompareEdgeDirectionsAt7B:
    lda.w $0D6C
    dec a
    beq CompareEdgeDirectionsAt92
    dec a
    beq CompareEdgeDirectionsAt93
    dec a
    beq CompareEdgeDirectionsAt95
    lda.w $0D6A
    cmp.w $0D6E
    bcs CompareEdgeDirectionsAt90
    rts
CompareEdgeDirectionsAt90:
    inx
    rts
CompareEdgeDirectionsAt92:
    rts
CompareEdgeDirectionsAt93:
    inx
    rts
CompareEdgeDirectionsAt95:
    lda.w $0D6A
    cmp.w $0D6E
    bcc CompareEdgeDirectionsAt9E
    rts
CompareEdgeDirectionsAt9E:
    inx
    rts
CompareEdgeDirectionsEnd:
.ENDS

; A16. Absolute component differences and quadrant of the ray from A to B.
.BANK 1 SLOT 0
.ORG $A6EA
.SECTION "MeasureEdgeAB" FORCE
MeasureEdgeAB:
    lda.w wC1VertexAX
    cmp.w wC1VertexBX
    bcs MeasureEdgeABAt46
    lda.w wC1VertexAY
    cmp.w wC1VertexBY
    bcs MeasureEdgeABAt2B
    lda.w wC1VertexBX
    sec
    sbc.w wC1VertexAX
    sta.w $0D64
    lda.w wC1VertexBY
    sec
    sbc.w wC1VertexAY
    sta.w $0D66
    lda.w #$0003
    sta.w $0D68
    rts
MeasureEdgeABAt2B:
    lda.w wC1VertexBX
    sec
    sbc.w wC1VertexAX
    sta.w $0D64
    lda.w wC1VertexAY
    sec
    sbc.w wC1VertexBY
    sta.w $0D66
    lda.w #$0001
    sta.w $0D68
    rts
MeasureEdgeABAt46:
    lda.w wC1VertexAY
    cmp.w wC1VertexBY
    bcs MeasureEdgeABAt69
    lda.w wC1VertexAX
    sec
    sbc.w wC1VertexBX
    sta.w $0D64
    lda.w wC1VertexBY
    sec
    sbc.w wC1VertexAY
    sta.w $0D66
    lda.w #$0002
    sta.w $0D68
    rts
MeasureEdgeABAt69:
    lda.w wC1VertexAX
    sec
    sbc.w wC1VertexBX
    sta.w $0D64
    lda.w wC1VertexAY
    sec
    sbc.w wC1VertexBY
    sta.w $0D66
    lda.w #$0000
    sta.w $0D68
    rts
MeasureEdgeABEnd:
.ENDS

; A16. Same quantities for A to C in a second quadrant slot.
.BANK 1 SLOT 0
.ORG $A76E
.SECTION "MeasureEdgeAC" FORCE
MeasureEdgeAC:
    lda.w wC1VertexAX
    cmp.w wC1VertexCX
    bcs MeasureEdgeACAt46
    lda.w wC1VertexAY
    cmp.w wC1VertexCY
    bcs MeasureEdgeACAt2B
    lda.w wC1VertexCX
    sec
    sbc.w wC1VertexAX
    sta.w $0D64
    lda.w wC1VertexCY
    sec
    sbc.w wC1VertexAY
    sta.w $0D66
    lda.w #$0003
    sta.w $0D6C
    rts
MeasureEdgeACAt2B:
    lda.w wC1VertexCX
    sec
    sbc.w wC1VertexAX
    sta.w $0D64
    lda.w wC1VertexAY
    sec
    sbc.w wC1VertexCY
    sta.w $0D66
    lda.w #$0001
    sta.w $0D6C
    rts
MeasureEdgeACAt46:
    lda.w wC1VertexAY
    cmp.w wC1VertexCY
    bcs MeasureEdgeACAt69
    lda.w wC1VertexAX
    sec
    sbc.w wC1VertexCX
    sta.w $0D64
    lda.w wC1VertexCY
    sec
    sbc.w wC1VertexAY
    sta.w $0D66
    lda.w #$0002
    sta.w $0D6C
    rts
MeasureEdgeACAt69:
    lda.w wC1VertexAX
    sec
    sbc.w wC1VertexCX
    sta.w $0D64
    lda.w wC1VertexAY
    sec
    sbc.w wC1VertexCY
    sta.w $0D66
    lda.w #$0000
    sta.w $0D6C
    rts
MeasureEdgeACEnd:
.ENDS

; A16. Divide Y distance shifted left eight by the low X distance byte.
.BANK 1 SLOT 0
.ORG $A7F2
.SECTION "CalculateEdgeRatio" FORCE
CalculateEdgeRatio:
    lda.w $0D66
    xba
    sta.l WRDIVL
    sep #$20
    lda.w $0D64
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l $004214
    rts
CalculateEdgeRatioEnd:
.ENDS

; Draw all three edges with explicit checks on the biased coordinate page.
.BANK 1 SLOT 0
.ORG $A810
.SECTION "DrawClippedTriangle" FORCE
DrawClippedTriangle:
    lda.b #$03
DrawClippedTriangleLoop02:
    pha
    phx
    jsr.w SelectTriangleSide
    jsr.w RotateVertices
    jsr.w MeasureWindowEdge
    stx.w $0D64
    rep #$20
    lda.w wC1SpanStartY
    sec
    sbc.w #$0100
    asl a
    asl a
    clc
    adc.w $0D64
    tax
    stz.w wC1EdgeFraction
    stz.w wC1EdgePage
    lda.w wC1SpanStartX
    sta.w wC1EdgeX
    cmp.w wC1SpanEndX
    sep #$20
    bcc DrawClippedTriangleAt38
    jsr.w RetreatClippedX
    bra DrawClippedTriangleAt3B
DrawClippedTriangleAt38:
    jsr.w AdvanceClippedX
DrawClippedTriangleAt3B:
    plx
    pla
    dec a
    beq DrawClippedTriangleAt43
    jmp.w DrawClippedTriangleLoop02
DrawClippedTriangleAt43:
    rts
DrawClippedTriangleEnd:
.ENDS

; Emit the clamped coordinate before adding slope for the next row.
.BANK 1 SLOT 0
.ORG $A854
.SECTION "AdvanceClippedX" FORCE
AdvanceClippedX:
    stz.w $0D70
AdvanceClippedXLoop03:
    lda.w wC1EdgeX
    sta.w $0000,x
    lda.w wC1EdgePage
    bit.b #$01
    bne AdvanceClippedXAt1C
    stz.w $0000,x
    bit.b #$02
    beq AdvanceClippedXAt1C
    lda.b #$FF
    sta.w $0000,x
AdvanceClippedXAt1C:
    rep #$20
    lda.w wC1EdgeFraction
    adc.w wC1EdgeStep
    sta.w wC1EdgeFraction
    lda.w #$0000
    adc.w wC1EdgePage
    sta.w wC1EdgePage
    sep #$20
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne AdvanceClippedXLoop03
    sep #$20
    rts
AdvanceClippedXEnd:
.ENDS

; Emit the clamped coordinate before subtracting slope.
.BANK 1 SLOT 0
.ORG $A892
.SECTION "RetreatClippedX" FORCE
RetreatClippedX:
    stz.w $0D70
RetreatClippedXLoop03:
    lda.w wC1EdgeX
    sta.w $0000,x
    lda.w wC1EdgePage
    bit.b #$01
    bne RetreatClippedXAt1C
    stz.w $0000,x
    bit.b #$02
    beq RetreatClippedXAt1C
    lda.b #$FF
    sta.w $0000,x
RetreatClippedXAt1C:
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
    dec.w $0D6F
    bne RetreatClippedXLoop03
    sep #$20
    rts
RetreatClippedXEnd:
.ENDS
