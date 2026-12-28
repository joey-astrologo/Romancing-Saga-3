; Fold the angle to a quarter-turn table. Return the high
; byte of the product with 90, negated from 90 to 269 degrees.
.BANK 0 SLOT 0
.ORG $F6B8
.SECTION "FieldCosine" FORCE
FieldCosine:
    rep #$20
    lda.b dpPolyAngle
    cmp.w #$005A
    bcc FieldCosineAt19
    cmp.w #$00B4
    bcc FieldCosineAt21
    cmp.w #$010E
    bcc FieldCosineAt27
    sec
    sbc.w #$010E
    bra FieldCosineAt2D
FieldCosineAt19:
    lda.w #$005A
    sec
    sbc.b dpPolyAngle
    bra FieldCosineAt2D
FieldCosineAt21:
    sec
    sbc.w #$005A
    bra FieldCosineAt2D
FieldCosineAt27:
    lda.w #$010E
    sec
    sbc.b dpPolyAngle
FieldCosineAt2D:
    tax
    sep #$20
    lda.l romQuarterCircle,x
    sta.l WRMPYA
    lda.b dpPolyRadius
    sta.l WRMPYB
    rep #$20
    lda.b dpPolyAngle
    cmp.w #$005A
    bcc FieldCosineAt56
    cmp.w #$010E
    bcs FieldCosineAt56
    sep #$20
    lda.l RDMPYH
    eor.b #$FF
    inc a
    rts
FieldCosineAt56:
    sep #$20
    lda.l RDMPYH
    rts
FieldCosineEnd:
.ENDS

; Use the same E1:5626 table with sine quadrants. Negate
; in the lower half of the circle.
.BANK 0 SLOT 0
.ORG $F715
.SECTION "FieldSine" FORCE
FieldSine:
    rep #$20
    lda.b dpPolyAngle
    cmp.w #$005A
    bcc FieldSineAt27
    cmp.w #$00B4
    bcc FieldSineAt1B
    cmp.w #$010E
    bcc FieldSineAt23
    lda.w #$0168
    sec
    sbc.b dpPolyAngle
    bra FieldSineAt27
FieldSineAt1B:
    lda.w #$00B4
    sec
    sbc.b dpPolyAngle
    bra FieldSineAt27
FieldSineAt23:
    sec
    sbc.w #$00B4
FieldSineAt27:
    tax
    sep #$20
    lda.l romQuarterCircle,x
    sta.l WRMPYA
    lda.b dpPolyRadius
    sta.l WRMPYB
    rep #$20
    lda.b dpPolyAngle
    cmp.w #$00B4
    bcc FieldSineAt4B
    sep #$20
    lda.l RDMPYH
    eor.b #$FF
    inc a
    rts
FieldSineAt4B:
    sep #$20
    lda.l RDMPYH
    rts
FieldSineEnd:
.ENDS

; Long entry for the FF polygon routine.
.BANK 0 SLOT 0
.ORG $F767
.SECTION "TraceFieldEdgeLong" FORCE
TraceFieldEdgeLong:
    jsr.w TraceFieldEdge
    rtl
TraceFieldEdgeLongEnd:
.ENDS

; Sort packed (X,Y) endpoints by Y and index the current
; word buffer. Compute the absolute X delta and signed step.
; Use the hardware divider when X spans more pixels than Y.
.BANK 0 SLOT 0
.ORG $F76B
.SECTION "TraceFieldEdge" FORCE
TraceFieldEdge:
    lda.b dpEdgeStartY
    cmp.b dpEdgeEndY
    bcc TraceFieldEdgeAt14
    rep #$20
    lda.b dpEdgeEnd
    pha
    lda.b dpEdgeStart
    sta.b dpEdgeEnd
    pla
    sta.b dpEdgeStart
    sep #$20
TraceFieldEdgeAt14:
    rep #$20
    lda.b dpEdgeStart
    sta.b dpEdgeX
    xba
    and.w #$00FF
    asl a
    clc
    adc.w wPolyBuffer
    tax
    sep #$20
    lda.b dpEdgeEndY
    sec
    sbc.b dpEdgeStartY
    sta.b dpEdgeDY
    lsr a
    sta.b dpEdgeError
    stz.b dpEdgeStep
    lda.b dpEdgeEnd
    sec
    sbc.b dpEdgeStart
    beq TraceFieldEdgeAt44
    bcs TraceFieldEdgeAt42
    dec.b dpEdgeStep
    eor.b #$FF
    inc a
    bra TraceFieldEdgeAt44
TraceFieldEdgeAt42:
    inc.b dpEdgeStep
TraceFieldEdgeAt44:
    sta.b dpEdgeDX
    cmp.b dpEdgeDY
    bcc WalkFieldEdge
    beq WalkFieldEdge
    lda.b dpEdgeDX
    sta.l WRDIVL
    lda.b #$00
    sta.l WRDIVH
    lda.b dpEdgeDY
    sta.l WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda.l RDDIVL
    sta.l WRMPYA
    lda.b dpEdgeDY
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l RDMPYL
    sta.b dpEdgeDY
    lda.b dpEdgeStep
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l RDMPYL
    sta.b dpEdgeStep
TraceFieldEdgeEnd:
.ENDS

; Skip horizontal edges. Accumulate error, recording the
; extent before moving to the next scanline. Last Y is exclusive.
.BANK 0 SLOT 0
.ORG $F7F9
.SECTION "WalkFieldEdge" FORCE
WalkFieldEdge:
    lda.b dpEdgeY
    cmp.b dpEdgeEndY
    bne WalkFieldEdgeAt07
WalkFieldEdgeLoop06:
    rts
WalkFieldEdgeAt07:
    lda.b dpEdgeError
    clc
    adc.b dpEdgeDY
    sta.b dpEdgeError
    bcs WalkFieldEdgeAt28
WalkFieldEdgeLoop10:
    lda.b dpEdgeError
    sec
    sbc.b dpEdgeDX
    bcc WalkFieldEdgeAt3B
    sta.b dpEdgeError
    jsr.w MergeFieldEdge
    inc.b dpEdgeY
    inx
    inx
    lda.b dpEdgeY
    cmp.b dpEdgeEndY
    beq WalkFieldEdgeLoop06
    bra WalkFieldEdgeLoop10
WalkFieldEdgeAt28:
    sbc.b dpEdgeDX
    sta.b dpEdgeError
    jsr.w MergeFieldEdge
    inc.b dpEdgeY
    inx
    inx
    lda.b dpEdgeY
    cmp.b dpEdgeEndY
    beq WalkFieldEdgeLoop06
    bra WalkFieldEdgeLoop10
WalkFieldEdgeAt3B:
    lda.b dpEdgeX
    adc.b dpEdgeStep
    sta.b dpEdgeX
    bra WalkFieldEdgeAt07
WalkFieldEdgeEnd:
.ENDS

; Initialize an empty FF entry with both limits equal,
; otherwise extend the minimum or maximum when necessary.
.BANK 0 SLOT 0
.ORG $F83C
.SECTION "MergeFieldEdge" FORCE
MergeFieldEdge:
    lda.w wWordScanlines,x
    cmp.b #$FF
    beq MergeFieldEdgeAt1B
    lda.b dpEdgeX
    cmp.w wWordEdgeRight,x
    bcc MergeFieldEdgeAt12
    sta.w wWordEdgeRight,x
    rts
MergeFieldEdgeAt12:
    cmp.w wWordScanlines,x
    bcs MergeFieldEdgeAt1A
    sta.w wWordScanlines,x
MergeFieldEdgeAt1A:
    rts
MergeFieldEdgeAt1B:
    lda.b dpEdgeX
    sta.w wWordScanlines,x
    sta.w wWordEdgeRight,x
    rts
MergeFieldEdgeEnd:
.ENDS

; Project five polar points around (128,96).
.BANK 0 SLOT 0
.ORG $F860
.SECTION "ProjectFieldPolygon" FORCE
ProjectFieldPolygon:
    rep #$20
    lda.w wPolyAngle1
    sta.b dpPolyAngle
    sep #$20
    lda.w wPolyRadius
    sta.b dpPolyRadius
    jsr.w FieldSine
    clc
    adc.b #$60
    sta.w wPolyY1
    rep #$20
    lda.w wPolyAngle1
    sta.b dpPolyAngle
    sep #$20
    lda.w wPolyRadius
    sta.b dpPolyRadius
    jsr.w FieldCosine
    clc
    adc.b #$80
    sta.w wPolyX1
    rep #$20
    lda.w wPolyAngle2
    sta.b dpPolyAngle
    sep #$20
    lda.w wPolyRadius
    sta.b dpPolyRadius
    jsr.w FieldSine
    clc
    adc.b #$60
    sta.w wPolyY2
    rep #$20
    lda.w wPolyAngle2
    sta.b dpPolyAngle
    sep #$20
    lda.w wPolyRadius
    sta.b dpPolyRadius
    jsr.w FieldCosine
    clc
    adc.b #$80
    sta.w wPolyX2
    rep #$20
    lda.w wPolyAngle3
    sta.b dpPolyAngle
    sep #$20
    lda.w wPolyRadius
    sta.b dpPolyRadius
    jsr.w FieldSine
    clc
    adc.b #$60
    sta.w wPolyY3
    rep #$20
    lda.w wPolyAngle3
    sta.b dpPolyAngle
    sep #$20
    lda.w wPolyRadius
    sta.b dpPolyRadius
    jsr.w FieldCosine
    clc
    adc.b #$80
    sta.w wPolyX3
    rep #$20
    lda.w wPolyAngle4
    sta.b dpPolyAngle
    sep #$20
    lda.w wPolyRadius
    sta.b dpPolyRadius
    jsr.w FieldSine
    clc
    adc.b #$60
    sta.w wPolyY4
    rep #$20
    lda.w wPolyAngle4
    sta.b dpPolyAngle
    sep #$20
    lda.w wPolyRadius
    sta.b dpPolyRadius
    jsr.w FieldCosine
    clc
    adc.b #$80
    sta.w wPolyX4
    rep #$20
    lda.w wPolyAngle5
    sta.b dpPolyAngle
    sep #$20
    lda.w wPolyRadius
    sta.b dpPolyRadius
    jsr.w FieldSine
    clc
    adc.b #$60
    sta.w wPolyY5
    rep #$20
    lda.w wPolyAngle5
    sta.b dpPolyAngle
    sep #$20
    lda.w wPolyRadius
    sta.b dpPolyRadius
    jsr.w FieldCosine
    clc
    adc.b #$80
    sta.w wPolyX5
ProjectFieldPolygonEnd:
.ENDS

; Trace each consecutive edge and close the fifth to first.
.BANK 0 SLOT 0
.ORG $F946
.SECTION "JoinFieldPolygon" FORCE
JoinFieldPolygon:
    rep #$20
    lda.w wPolyX1
    sta.b dpEdgeStart
    lda.w wPolyX2
    sta.b dpEdgeEnd
    sep #$20
    jsr.w TraceFieldEdge
    rep #$20
    lda.w wPolyX2
    sta.b dpEdgeStart
    lda.w wPolyX3
    sta.b dpEdgeEnd
    sep #$20
    jsr.w TraceFieldEdge
    rep #$20
    lda.w wPolyX3
    sta.b dpEdgeStart
    lda.w wPolyX4
    sta.b dpEdgeEnd
    sep #$20
    jsr.w TraceFieldEdge
    rep #$20
    lda.w wPolyX4
    sta.b dpEdgeStart
    lda.w wPolyX5
    sta.b dpEdgeEnd
    sep #$20
    jsr.w TraceFieldEdge
    rep #$20
    lda.w wPolyX5
    sta.b dpEdgeStart
    lda.w wPolyX1
    sta.b dpEdgeEnd
    sep #$20
    jsr.w TraceFieldEdge
JoinFieldPolygonEnd:
.ENDS

; Add ten degrees to every vertex modulo 360.
.BANK 0 SLOT 0
.ORG $F99B
.SECTION "RotateFieldPolygon" FORCE
RotateFieldPolygon:
    rep #$20
    lda.w wPolyAngle1
    clc
    adc.w #$000A
    cmp.w #$0168
    bcc RotateFieldPolygonAt12
    sec
    sbc.w #$0168
RotateFieldPolygonAt12:
    sta.w wPolyAngle1
    lda.w wPolyAngle2
    clc
    adc.w #$000A
    cmp.w #$0168
    bcc RotateFieldPolygonAt25
    sec
    sbc.w #$0168
RotateFieldPolygonAt25:
    sta.w wPolyAngle2
    lda.w wPolyAngle3
    clc
    adc.w #$000A
    cmp.w #$0168
    bcc RotateFieldPolygonAt38
    sec
    sbc.w #$0168
RotateFieldPolygonAt38:
    sta.w wPolyAngle3
    lda.w wPolyAngle4
    clc
    adc.w #$000A
    cmp.w #$0168
    bcc RotateFieldPolygonAt4B
    sec
    sbc.w #$0168
RotateFieldPolygonAt4B:
    sta.w wPolyAngle4
    lda.w wPolyAngle5
    clc
    adc.w #$000A
    cmp.w #$0168
    bcc RotateFieldPolygonAt5E
    sec
    sbc.w #$0168
RotateFieldPolygonAt5E:
    sta.w wPolyAngle5
    sep #$20
    rts
RotateFieldPolygonEnd:
.ENDS

; Set up the five-sided window. Contract the radius from 98,
; ramp fixed color and change BG screens. Reopen at two
; frames per radius while advancing the angles each frame.
.BANK 0 SLOT 0
.ORG $F9FF
.SECTION "RotateFieldWindow" FORCE
RotateFieldWindow:
    jsr.w InitializeFieldPentagon
    lda.b #$62
    sta.w wPolyRadius
    jsr.w SwapFieldPolygon
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    lda.b #$13
    sta.w wMainLayers
    sta.l TM
    lda.b #$02
    sta.w wSubLayers
    sta.l TS
    lda.b #$02
    sta.w wColorWindow
    sta.l CGWSEL
    lda.b #$01
    sta.w wColorMath
    sta.l CGADSUB
    lda.b #$17
    sta.l TMW
    lda.b #$02
    sta.l TSW
    lda.b #$30
    sta.l W12SEL
    lda.b #$62
    sta.w wPolyRadius
RotateFieldWindowLoop4D:
    jsr.w SwapFieldPolygon
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    dec.w wPolyRadius
    lda.w wPolyRadius
    cmp.b #$02
    bne RotateFieldWindowLoop4D
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    lda.b #$81
    sta.l CGADSUB
    lda.b #$00
RotateFieldWindowLoop70:
    pha
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    pla
    pha
    ora.b #$E0
    sta.l COLDATA
    pla
    inc a
    cmp.b #$20
    bne RotateFieldWindowLoop70
    jsr.w LoadWarpColors
    lda.b #$01
    sta.w wFieldLineMode
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    lda.b #$59
    sta.l BG1SC
    lda.b #$51
    sta.l BG2SC
    lda.b #$11
    sta.l TM
    lda.b #$01
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    lda.b #$33
    sta.l W12SEL
    rep #$20
    lda.w #$FFFC
    sta.w wScrollPositions
    stz.w wScrollLowerX
    sep #$20
    lda.b #$02
    sta.w wPolyRadius
RotateFieldWindowLoopCB:
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    jsr.w SwapFieldPolygon
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    jsr.w SwapFieldPolygon
    inc.w wPolyRadius
    lda.w wPolyRadius
    cmp.b #$62
    bne RotateFieldWindowLoopCB
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    lda.b #$00
    sta.l W12SEL
    rts
RotateFieldWindowEnd:
.ENDS

; Toggle the work offset by 0200, fill 224 words by MVN
; and draw the next shape. Alternate two 100+124-line lists
; and their HDMA channels.
.BANK 0 SLOT 0
.ORG $FAF6
.SECTION "SwapFieldPolygon" FORCE
SwapFieldPolygon:
    rep #$20
    lda.w wPolyBuffer
    eor.w #$0200
    sta.w wPolyBuffer
    clc
    adc.w #$C425
    tax
    tay
    iny
    iny
    lda.w #$00FF
    sta.w $0000,x
    lda.w #$01BD
    phb
    mvn $7E,$7E
    plb
    sep #$20
    jsr.w ProjectFieldPolygon
    lda.w wPolyAlternate
    bne ShowOtherPolygon
    rep #$20
    lda.w wPolyBuffer
    clc
    adc.w #$C425
    sta.w $C826
    clc
    adc.w #$00C8
    sta.w $C829
    sep #$20
    lda.b #$02
    trb.b dpPendingHdma
    lda.b #$41
    sta.l DMAP1
    lda.b #$26
    sta.l BBAD1
    rep #$20
    lda.w #$C825
    sta.l A1TL1
    sep #$20
    lda.b #$7E
    sta.l A1B1
    sta.l DASB1
    lda.b #$02
    tsb.b dpPendingHdma
    rts
SwapFieldPolygonEnd:
.ENDS

; Use channel 0 with the second descriptor list.
.BANK 0 SLOT 0
.ORG $FB60
.SECTION "ShowOtherPolygon" FORCE
ShowOtherPolygon:
    rep #$20
    lda.w wPolyBuffer
    clc
    adc.w #$C425
    sta.w $C82E
    clc
    adc.w #$00C8
    sta.w $C831
    sep #$20
    lda.b #$01
    trb.b dpPendingHdma
    lda.b #$41
    sta.l DMAP0
    lda.b #$26
    sta.l BBAD0
    rep #$20
    lda.w #$C82D
    sta.l A1TL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    sta.l DASB0
    lda.b #$01
    tsb.b dpPendingHdma
    rts
ShowOtherPolygonEnd:
.ENDS

; Alternate 144-degree order forms a star. No direct caller.
.BANK 0 SLOT 0
.ORG $FB9F
.SECTION "InitializeFieldStar" FORCE
InitializeFieldStar:
    rep #$20
    lda.w #$0000
    sta.w wPolyAngle1
    lda.w #$0090
    sta.w wPolyAngle2
    lda.w #$0120
    sta.w wPolyAngle3
    lda.w #$0048
    sta.w wPolyAngle4
    lda.w #$00D8
    sta.w wPolyAngle5
    bra InitializeFieldPentagonAt20
InitializeFieldStarEnd:
.ENDS

; Five points at 72-degree intervals use the shared window
; descriptors and start with a clear first buffer.
.BANK 0 SLOT 0
.ORG $FBC1
.SECTION "InitializeFieldPentagon" FORCE
InitializeFieldPentagon:
    rep #$20
    lda.w #$0000
    sta.w wPolyAngle1
    lda.w #$0048
    sta.w wPolyAngle2
    lda.w #$0090
    sta.w wPolyAngle3
    lda.w #$00D8
    sta.w wPolyAngle4
    lda.w #$0120
    sta.w wPolyAngle5
InitializeFieldPentagonAt20:
    stz.w wPolyBuffer
    sep #$20
    lda.b #$32
    sta.w wPolyRadius
    lda.b #$E4
    sta.w wWordLineTable
    lda.b #$25
    sta.w $C826
    lda.b #$C4
    sta.w $C827
    lda.b #$FC
    sta.w $C828
    lda.b #$ED
    sta.w $C829
    lda.b #$C4
    sta.w $C82A
    stz.w $C82B
    lda.b #$E4
    sta.w wWordLineOther
    lda.b #$25
    sta.w $C82E
    lda.b #$C4
    sta.w $C82F
    lda.b #$FC
    sta.w $C830
    lda.b #$ED
    sta.w $C831
    lda.b #$C4
    sta.w $C832
    stz.w $C833
    rep #$20
    ldx.w #$C425
    phy
    ldy.w #$C427
    lda.w #$00FF
    sta.w wWordScanlines
    lda.w #$01BD
    phb
    mvn $7E,$7E
    plb
    ply
    sep #$20
    rts
InitializeFieldPentagonEnd:
.ENDS
