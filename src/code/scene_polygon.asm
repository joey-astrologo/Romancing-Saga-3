; Point four long pointers into the eight-byte segments,
; sort endpoints by Y and retain up to four top edges.
.BANK 42 SLOT 0
.ORG $B856
.SECTION "RasterizeScenePolygon" FORCE
RasterizeScenePolygon:
    php
    phx
    phy
    sep #$20
    ldx.b polygonOutput
    stx.b polygonLeftBuffer
    inx
    stx.b polygonRightBuffer
    ldx.b polygonInput
    lda.w $0000,x
    sta.b polygonCount
    stz.b polygonCountHigh
    inx
    stx.b polygonInput
    stx.b polygonStartX
    inx
    inx
    stx.b polygonStartY
    inx
    inx
    stx.b polygonEndX
    inx
    inx
    stx.b polygonEndY
    lda.b #$7E
    sta.b $7A
    sta.b $7D
    sta.b $80
    sta.b $83
    sta.b $86
    sta.b $89
    rep #$20
    lda.b polygonCount
    sta.b $44
    stz.b polygonTopA
    stz.b polygonTopB
    stz.b polygonTopC
    lda.w #$00E1
    sta.b polygonY
    sep #$10
    ldx.b polygonCount
    ldy.b #$00
ReadSceneSegment:
    lda [polygonStartY],y
    cmp [polygonEndY],y
    bmi RasterizeScenePolygonAt6B
    lda [polygonStartX],y
    sta.b $38
    lda [polygonStartY],y
    sta.b $3A
    lda [polygonEndX],y
    sta [polygonStartX],y
    lda [polygonEndY],y
    sta [polygonStartY],y
    lda.b $38
    sta [polygonEndX],y
    lda.b $3A
    sta [polygonEndY],y
    lda [polygonStartY],y
RasterizeScenePolygonAt6B:
    iny
    cmp.b polygonY
    beq RasterizeScenePolygonAt7C
    bpl ClipSceneStartRight
    sta.b polygonY
    sty.b polygonTopA
    stz.b polygonTopB
    stz.b polygonTopC
    bra ClipSceneStartRight
RasterizeScenePolygonAt7C:
    lda.b polygonTopB
    bne RasterizeScenePolygonAt84
    sty.b polygonTopB
    bra ClipSceneStartRight
RasterizeScenePolygonAt84:
    lda.b polygonTopC
    bne RasterizeScenePolygonAt8C
    sty.b polygonTopC
    bra ClipSceneStartRight
RasterizeScenePolygonAt8C:
    sty.b polygonTopD
RasterizeScenePolygonEnd:
.ENDS

; X outside the right edge. Clip to 255 and append
; a vertical segment when the intersection is interior.
.BANK 42 SLOT 0
.ORG $B8E4
.SECTION "ClipSceneStartRight" FORCE
ClipSceneStartRight:
    dey
    lda [polygonStartX],y
    cmp.w #$2710
    bcc ClipSceneStartRightAt0B
    brl ClipSceneStartLeft
ClipSceneStartRightAt0B:
    cmp.w #$0100
    bpl ClipSceneStartRightAt13
    brl ClipSceneEndLeft
ClipSceneStartRightAt13:
    lda [polygonEndX],y
    cmp.w #$00FF
    bmi ClipSceneStartRightAt24
    lda.w #$00FF
    sta [polygonStartX],y
    sta [polygonEndX],y
    brl NextSceneSegment
ClipSceneStartRightAt24:
    lda [polygonEndY],y
    sec
    sbc [polygonStartY],y
    sta.l WRMPYA
    lda.w #$0100
    sbc [polygonEndX],y
    sta.l WRMPYB
    lda [polygonStartX],y
    sbc [polygonEndX],y
    sta.b $38
    nop
    lda.l RDMPYL
    sta.l WRDIVL
    sep #$20
    lda.b $38
    sta.l WRDIVB
    rep #$20
    nop
    nop
    lda [polygonEndY],y
    sec
    sbc.l $004214
    sta.b $38
    cmp [polygonStartY],y
    bne ClipSceneStartRightAt66
ClipSceneStartRightLoop5E:
    lda.w #$00FF
    sta [polygonStartX],y
    brl NextSceneSegment
ClipSceneStartRightAt66:
    cmp [polygonEndY],y
    beq ClipSceneStartRightLoop5E
    phy
    lda [polygonEndX],y
    sta.b polygonTempX
    lda [polygonEndY],y
    sta.b polygonTempY
    lda.w #$00FF
    sta [polygonStartX],y
    sta [polygonEndX],y
    lda.b $38
    sta [polygonEndY],y
    lda.b polygonCount
    asl a
    asl a
    asl a
    tay
    lda.w #$00FF
    sta [polygonStartX],y
    lda.b $38
    sta [polygonStartY],y
    lda.b polygonTempX
    sta [polygonEndX],y
    lda.b polygonTempY
    sta [polygonEndY],y
    ply
    inc.b polygonCount
    brl NextSceneSegment
ClipSceneStartRightEnd:
.ENDS

; Treat unsigned X of 10000 or greater as negative.
; Intersect with zero using the hardware divider.
.BANK 42 SLOT 0
.ORG $B97F
.SECTION "ClipSceneStartLeft" FORCE
ClipSceneStartLeft:
    lda [polygonEndX],y
    cmp.w #$2710
    bcc ClipSceneStartLeftAt11
    lda.w #$0000
    sta [polygonStartX],y
    sta [polygonEndX],y
    brl NextSceneSegment
ClipSceneStartLeftAt11:
    lda [polygonEndY],y
    sec
    sbc [polygonStartY],y
    sta.l WRMPYA
    lda [polygonEndX],y
    sta.l WRMPYB
    lda [polygonEndX],y
    sbc [polygonStartX],y
    sta.b $38
    nop
    lda.l RDMPYL
    sta.l WRDIVL
    sep #$20
    lda.b $38
    sta.l WRDIVB
    rep #$20
    nop
    nop
    lda [polygonEndY],y
    sec
    sbc.l $004214
    sta.b $38
    cmp [polygonStartY],y
    bne ClipSceneStartLeftAt50
ClipSceneStartLeftLoop48:
    lda.w #$0000
    sta [polygonStartX],y
    brl NextSceneSegment
ClipSceneStartLeftAt50:
    cmp [polygonEndY],y
    beq ClipSceneStartLeftLoop48
    phy
    lda [polygonEndX],y
    sta.b polygonTempX
    lda [polygonEndY],y
    sta.b polygonTempY
    lda.w #$0000
    sta [polygonStartX],y
    sta [polygonEndX],y
    lda.b $38
    sta [polygonEndY],y
    lda.b polygonCount
    asl a
    asl a
    asl a
    tay
    lda.w #$0000
    sta [polygonStartX],y
    lda.b $38
    sta [polygonStartY],y
    lda.b polygonTempX
    sta [polygonEndX],y
    lda.b polygonTempY
    sta [polygonEndY],y
    ply
    inc.b polygonCount
    brl NextSceneSegment
ClipSceneStartLeftEnd:
.ENDS

; Check the far endpoint against the left boundary.
.BANK 42 SLOT 0
.ORG $BA04
.SECTION "ClipSceneEndLeft" FORCE
ClipSceneEndLeft:
    lda [polygonEndX],y
    cmp.w #$2710
    bcs ClipSceneEndLeftAt0A
    brl ClipSceneEndRight
ClipSceneEndLeftAt0A:
    lda [polygonEndY],y
    sec
    sbc [polygonStartY],y
    sta.l WRMPYA
    lda.w #$0000
    sbc [polygonEndX],y
    sta.l WRMPYB
    sec
    lda [polygonStartX],y
    sbc [polygonEndX],y
    sta.b $38
    nop
    lda.l RDMPYL
    sta.l WRDIVL
    sep #$20
    lda.b $38
    sta.l WRDIVB
    rep #$20
    nop
    nop
    lda [polygonEndY],y
    sec
    sbc.l $004214
    sta.b $38
    cmp [polygonStartY],y
    bne ClipSceneEndLeftAt4D
ClipSceneEndLeftLoop45:
    lda.w #$0000
    sta [polygonEndX],y
    brl NextSceneSegment
ClipSceneEndLeftAt4D:
    cmp [polygonEndY],y
    beq ClipSceneEndLeftLoop45
    phy
    lda [polygonEndY],y
    sta.b polygonTempY
    lda.w #$0000
    sta [polygonEndX],y
    lda.b $38
    sta [polygonEndY],y
    lda.b polygonCount
    asl a
    asl a
    asl a
    tay
    lda.w #$0000
    sta [polygonStartX],y
    sta [polygonEndX],y
    lda.b $38
    sta [polygonStartY],y
    lda.b polygonTempY
    sta [polygonEndY],y
    ply
    inc.b polygonCount
    brl NextSceneSegment
ClipSceneEndLeftEnd:
.ENDS

; Split a right crossing at column 255.
.BANK 42 SLOT 0
.ORG $BA7E
.SECTION "ClipSceneEndRight" FORCE
ClipSceneEndRight:
    lda [polygonEndX],y
    cmp.w #$0100
    bpl ClipSceneEndRightAt0A
    brl NextSceneSegment
ClipSceneEndRightAt0A:
    lda [polygonEndY],y
    sec
    sbc [polygonStartY],y
    sta.l WRMPYA
    lda [polygonEndX],y
    sta.l WRMPYB
    lda [polygonEndX],y
    sbc [polygonStartX],y
    sta.b $38
    nop
    lda.l RDMPYL
    sta.l WRDIVL
    sep #$20
    lda.b $38
    sta.l WRDIVB
    rep #$20
    nop
    nop
    lda [polygonEndY],y
    sec
    sbc.l $004214
    sta.b $38
    cmp [polygonStartY],y
    bne ClipSceneEndRightAt49
ClipSceneEndRightLoop41:
    lda.w #$00FF
    sta [polygonEndX],y
    brl NextSceneSegment
ClipSceneEndRightAt49:
    cmp [polygonEndY],y
    beq ClipSceneEndRightLoop41
    phy
    lda [polygonEndY],y
    sta.b polygonTempY
    lda.w #$00FF
    sta [polygonEndX],y
    lda.b $38
    sta [polygonEndY],y
    lda.b polygonCount
    asl a
    asl a
    asl a
    tay
    lda.w #$00FF
    sta [polygonStartX],y
    sta [polygonEndX],y
    lda.b $38
    sta [polygonStartY],y
    lda.b polygonTempY
    sta [polygonEndY],y
    ply
    inc.b polygonCount
ClipSceneEndRightEnd:
.ENDS

; Advance by one record. Only process the original edges.
.BANK 42 SLOT 0
.ORG $BAF1
.SECTION "NextSceneSegment" FORCE
NextSceneSegment:
    tya
    clc
    adc.w #$0008
    tay
    dex
    beq NextSceneSegmentAt0C
    brl ReadSceneSegment
NextSceneSegmentAt0C:
    lda.b polygonCount
    sta.b polygonRemaining
NextSceneSegmentEnd:
.ENDS

; Skip horizontal candidates. Divide absolute delta X
; by height with eight fractional bits, then restore sign.
.BANK 42 SLOT 0
.ORG $BB01
.SECTION "StartSceneLeftEdge" FORCE
StartSceneLeftEdge:
    dec.b polygonRemaining
    ldy.b polygonTopA
    dey
    lda [polygonStartY],y
    sta.b $3A
    lda [polygonEndY],y
    sec
    sbc.b $3A
    sta.b $3A
    bne StartSceneLeftEdgeAt22
    ldy.b polygonTopC
    beq StartSceneLeftEdgeAt1C
    sty.b polygonTopA
    stz.b polygonTopC
    bra StartSceneLeftEdge
StartSceneLeftEdgeAt1C:
    ldy.b polygonTopD
    sty.b polygonTopA
    bra StartSceneLeftEdge
StartSceneLeftEdgeAt22:
    stz.b polygonSwap
    lda [polygonStartX],y
    sta.b $38
    lda [polygonEndX],y
    sec
    sbc.b $38
    bpl StartSceneLeftEdgeAt36
    sep #$20
    inc.b polygonSwap
    eor.b #$FF
    inc a
StartSceneLeftEdgeAt36:
    sep #$20
    sta.b $38
    lda.b #$00
    sta.l WRDIVL
    lda.b $38
    sta.l WRDIVH
    lda.b $3A
    sta.l WRDIVB
    rep #$20
    lda [polygonEndY],y
    sec
    sbc.b polygonY
    sta.b polygonLeftLines
    nop
    lda.l $004214
    sta.b polygonLeftStep
    lda.b polygonSwap
    beq StartSceneLeftEdgeAt68
    lda.b polygonLeftStep
    eor.w #$FFFF
    inc a
    sta.b polygonLeftStep
StartSceneLeftEdgeAt68:
    lda [polygonEndX],y
    sta.b polygonLeftEnd
    lda [polygonStartX],y
    and.w #$00FF
    xba
    sta.w polygonLeftXWord
StartSceneLeftEdgeEnd:
.ENDS

; Compute the opposite slope. Fill above the polygon
; with closed intervals when the top is visible.
.BANK 42 SLOT 0
.ORG $BB76
.SECTION "StartSceneRightEdge" FORCE
StartSceneRightEdge:
    dec.b polygonRemaining
    ldy.b polygonTopB
    dey
    lda [polygonStartY],y
    sta.b $3A
    lda [polygonEndY],y
    sec
    sbc.b $3A
    sta.b $3A
    bne StartSceneRightEdgeAt22
    ldy.b polygonTopC
    beq StartSceneRightEdgeAt1C
    sty.b polygonTopB
    stz.b polygonTopC
    bra StartSceneRightEdge
StartSceneRightEdgeAt1C:
    ldy.b polygonTopD
    sty.b polygonTopB
    bra StartSceneRightEdge
StartSceneRightEdgeAt22:
    stz.b polygonSwap
    lda [polygonStartX],y
    sta.b $38
    lda [polygonEndX],y
    sec
    sbc.b $38
    bpl StartSceneRightEdgeAt36
    sep #$20
    inc.b polygonSwap
    eor.b #$FF
    inc a
StartSceneRightEdgeAt36:
    sep #$20
    sta.b $38
    lda.b #$00
    sta.l WRDIVL
    lda.b $38
    sta.l WRDIVH
    lda.b $3A
    sta.l WRDIVB
    rep #$20
    lda [polygonEndY],y
    sec
    sbc.b polygonY
    sta.b polygonRightLines
    nop
    lda.l $004214
    sta.b polygonRightStep
    lda.b polygonSwap
    beq StartSceneRightEdgeAt68
    lda.b polygonRightStep
    eor.w #$FFFF
    inc a
    sta.b polygonRightStep
StartSceneRightEdgeAt68:
    lda [polygonEndX],y
    sta.b polygonRightEnd
    lda [polygonStartX],y
    and.w #$00FF
    xba
    sta.w polygonRightXWord
    rep #$10
    lda.b polygonY
    cmp.w #$1388
    bcs DrawSceneSpans
    lsr a
    inc a
    tax
    lda.w #$0001
    ldy.w #$0000
StartSceneRightEdgeLoop87:
    sta [polygonLeftBuffer],y
    iny
    iny
    sta [polygonLeftBuffer],y
    iny
    iny
    dex
    bne StartSceneRightEdgeLoop87
StartSceneRightEdgeEnd:
.ENDS

; Sort the edges, advance fixed-point X and write left
; and right bytes by scanline. Replace exhausted edges.
.BANK 42 SLOT 0
.ORG $BC08
.SECTION "DrawSceneSpans" FORCE
DrawSceneSpans:
    jsr.w OrderSceneEdges
    lda.b polygonY
    asl a
    tay
StepSceneScanline:
    rep #$20
    inc.b polygonY
    lda.b polygonLeftStep
    adc.b polygonLeft
    sta.b polygonLeft
    clc
    lda.b polygonRightStep
    adc.b polygonRight
    sta.b polygonRight
    sep #$20
    lda.b polygonYHigh
    bne DrawSceneSpansAt26
    lda.b polygonLeftX
    sta [polygonLeftBuffer],y
    lda.b polygonRightX
    sta [polygonRightBuffer],y
DrawSceneSpansAt26:
    iny
    iny
    dec.b polygonLeftLines
    bne CheckSceneRight
    lda.b polygonRemaining
    beq EndSceneSpans
    stz.b $16
    bra ReplaceSceneLeftEdge
CheckSceneRight:
    dec.b polygonRightLines
    bne StepSceneScanline
    lda.b polygonRemaining
    beq EndSceneSpans
    brl ReplaceSceneRightEdge
CheckSceneLeft:
    dec.b polygonLeftLines
    bne StepSceneScanline
    lda.b polygonRemaining
    beq EndSceneSpans
    lda.b #$01
    sta.b $16
    bra ReplaceSceneLeftEdge
    bra StepSceneScanline
DrawSceneSpansEnd:
.ENDS

; Pad with closed intervals up to line 224 and return.
.BANK 42 SLOT 0
.ORG $BC57
.SECTION "EndSceneSpans" FORCE
EndSceneSpans:
    rep #$20
    rep #$10
    lda.b polygonY
    cmp.w #$00E0
    bcs EndSceneSpansAt28
    asl a
    tay
    lda.w #$00E0
    sec
    sbc.b polygonY
    lsr a
    cmp.w #$0000
    beq EndSceneSpansAt28
    tax
    lda.w #$0001
EndSceneSpansLoop1D:
    sta [polygonLeftBuffer],y
    iny
    iny
    sta [polygonLeftBuffer],y
    iny
    iny
    dex
    bne EndSceneSpansLoop1D
EndSceneSpansAt28:
    ply
    plx
    plp
    rts
EndSceneSpansEnd:
.ENDS

; Search for matching start Y and left endpoint X,
; then recompute the slope and check edge order.
.BANK 42 SLOT 0
.ORG $BC83
.SECTION "ReplaceSceneLeftEdge" FORCE
ReplaceSceneLeftEdge:
    phy
    sep #$10
    rep #$20
    ldx.b polygonCount
    ldy.b #$00
ReplaceSceneLeftEdgeLoop09:
    lda [polygonStartY],y
    cmp.b polygonY
    beq ReplaceSceneLeftEdgeAt1F
ReplaceSceneLeftEdgeLoop0F:
    tya
    clc
    adc.w #$0008
    tay
    dex
    bne ReplaceSceneLeftEdgeLoop09
    rep #$10
    ply
    bra EndSceneSpans
    sep #$10
ReplaceSceneLeftEdgeAt1F:
    cmp [polygonEndY],y
    bne ReplaceSceneLeftEdgeAt2B
    rep #$10
    ply
    brl EndSceneSpans
    sep #$10
ReplaceSceneLeftEdgeAt2B:
    lda [polygonStartX],y
    cmp.b polygonLeftEnd
    bne ReplaceSceneLeftEdgeLoop0F
    dec.b polygonRemaining
    lda [polygonStartY],y
    sta.b $3A
    lda [polygonEndY],y
    sec
    sbc.b $3A
    sta.b $3A
    stz.b polygonSwap
    lda [polygonStartX],y
    sta.b $38
    lda [polygonEndX],y
    sec
    sbc.b $38
    bpl ReplaceSceneLeftEdgeAt52
    sep #$20
    inc.b polygonSwap
    eor.b #$FF
    inc a
ReplaceSceneLeftEdgeAt52:
    sep #$20
    sta.b $38
    lda.b #$00
    sta.l WRDIVL
    lda.b $38
    sta.l WRDIVH
    lda.b $3A
    sta.l WRDIVB
    rep #$20
    lda [polygonEndY],y
    sec
    sbc.b polygonY
    sta.b polygonLeftLines
    nop
    lda.l $004214
    sta.b polygonLeftStep
    lda.b polygonSwap
    beq ReplaceSceneLeftEdgeAt84
    lda.b polygonLeftStep
    eor.w #$FFFF
    inc a
    sta.b polygonLeftStep
ReplaceSceneLeftEdgeAt84:
    lda [polygonEndX],y
    sta.b polygonLeftEnd
    lda [polygonStartX],y
    and.w #$00FF
    xba
    sta.w polygonLeftXWord
    rep #$10
    sep #$20
    ply
    rep #$20
    jsr.w OrderSceneEdges
    sep #$20
    lda.b $16
    beq ReplaceSceneLeftEdgeAtA4
    brl StepSceneScanline
ReplaceSceneLeftEdgeAtA4:
    lda.b polygonSwap
    beq ReplaceSceneLeftEdgeAtAB
    brl CheckSceneLeft
ReplaceSceneLeftEdgeAtAB:
    brl CheckSceneRight
ReplaceSceneLeftEdgeEnd:
.ENDS

; Match the right endpoint and resume the scan.
.BANK 42 SLOT 0
.ORG $BD31
.SECTION "ReplaceSceneRightEdge" FORCE
ReplaceSceneRightEdge:
    phy
    sep #$10
    rep #$20
    ldx.b polygonCount
    ldy.b #$00
ReplaceSceneRightEdgeLoop09:
    lda [polygonStartY],y
    cmp.b polygonY
    beq ReplaceSceneRightEdgeAt20
ReplaceSceneRightEdgeLoop0F:
    tya
    clc
    adc.w #$0008
    tay
    dex
    bne ReplaceSceneRightEdgeLoop09
    rep #$10
    ply
    brl EndSceneSpans
    sep #$10
ReplaceSceneRightEdgeAt20:
    cmp [polygonEndY],y
    bne ReplaceSceneRightEdgeAt2C
    rep #$10
    ply
    brl EndSceneSpans
    sep #$10
ReplaceSceneRightEdgeAt2C:
    lda [polygonStartX],y
    cmp.b polygonRightEnd
    bne ReplaceSceneRightEdgeLoop0F
    dec.b polygonRemaining
    lda [polygonStartY],y
    sta.b $3A
    lda [polygonEndY],y
    sec
    sbc.b $3A
    sta.b $3A
    stz.b polygonSwap
    lda [polygonStartX],y
    sta.b $38
    lda [polygonEndX],y
    sec
    sbc.b $38
    bpl ReplaceSceneRightEdgeAt53
    sep #$20
    inc.b polygonSwap
    eor.b #$FF
    inc a
ReplaceSceneRightEdgeAt53:
    sep #$20
    sta.b $38
    lda.b #$00
    sta.l WRDIVL
    lda.b $38
    sta.l WRDIVH
    lda.b $3A
    sta.l WRDIVB
    rep #$20
    lda [polygonEndY],y
    sec
    sbc.b polygonY
    sta.b polygonRightLines
    nop
    lda.l $004214
    sta.b polygonRightStep
    lda.b polygonSwap
    beq ReplaceSceneRightEdgeAt85
    lda.b polygonRightStep
    eor.w #$FFFF
    inc a
    sta.b polygonRightStep
ReplaceSceneRightEdgeAt85:
    lda [polygonEndX],y
    sta.b polygonRightEnd
    lda [polygonStartX],y
    and.w #$00FF
    xba
    sta.w polygonRightXWord
    rep #$10
    ply
    rep #$20
    jsr.w OrderSceneEdges
    sep #$20
    brl StepSceneScanline
ReplaceSceneRightEdgeEnd:
.ENDS

; Alternate entry forcing a wide accumulator.
.BANK 42 SLOT 0
.ORG $BDD0
.SECTION "OrderSceneEdgesWide" FORCE
OrderSceneEdgesWide:
    rep #$20
OrderSceneEdgesWideEnd:
.ENDS

; Left X must be smaller. Break ties by comparing slopes.
; Swap both records together, including remaining lines.
.BANK 42 SLOT 0
.ORG $BDD2
.SECTION "OrderSceneEdges" FORCE
OrderSceneEdges:
    stz.b polygonSwap
    lda.b polygonRight
    cmp.b polygonLeft
    beq OrderSceneEdgesAt0C
    bcs OrderSceneEdgesAt44
    bra SwapSceneEdges
OrderSceneEdgesAt0C:
    lda.b polygonRightStep
    cmp.b polygonLeftStep
    bpl OrderSceneEdgesAt44
SwapSceneEdges:
    inc.b polygonSwap
    lda.b polygonLeft
    sta.b $38
    lda.b polygonRight
    sta.b polygonLeft
    lda.b $38
    sta.b polygonRight
    lda.b polygonLeftStep
    sta.b $38
    lda.b polygonRightStep
    sta.b polygonLeftStep
    lda.b $38
    sta.b polygonRightStep
    lda.b polygonLeftLines
    sta.b $38
    lda.b polygonRightLines
    sta.b polygonLeftLines
    lda.b $38
    sta.b polygonRightLines
    lda.b $4A
    sta.b $38
    lda.b $52
    sta.b $4A
    lda.b $38
    sta.b $52
OrderSceneEdgesAt44:
    rts
OrderSceneEdgesEnd:
.ENDS
