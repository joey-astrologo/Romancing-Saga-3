; Input 06 points to count and edges. 0A points to interleaved
; left and right bytes. Use bank 7E throughout. Sort each segment
; top first and save one-based offsets of ties for minimum Y.
.BANK 5 SLOT 0
.ORG $229D
.SECTION "BuildAtlasWindows" FORCE
BuildAtlasWindows:
    php
    phx
    phy
    sep #$20
    ldx.b $0A
    stx.b edgeWindowLeft
    inx
    stx.b edgeWindowRight
    ldx.b $06
    lda.w $0000,x
    sta.b edgeCount
    stz.b $1F
    inx
    stx.b $06
    stx.b edgeFromX
    inx
    inx
    stx.b edgeFromY
    inx
    inx
    stx.b edgeToX
    inx
    inx
    stx.b edgeToY
    lda.b #$7E
    sta.b $7A
    sta.b $7D
    sta.b $80
    sta.b $83
    sta.b $86
    sta.b $89
    rep #$20
    lda.b edgeCount
    sta.b $44
    stz.b $3C
    stz.b $3E
    stz.b $40
    lda.w #$00E1
    sta.b edgeScanY
    sep #$10
    ldx.b edgeCount
    ldy.b #$00
BuildAtlasWindowsLoop4B:
    lda [edgeFromY],y
    cmp [edgeToY],y
    bmi BuildAtlasWindowsAt6B
    lda [edgeFromX],y
    sta.b $38
    lda [edgeFromY],y
    sta.b $3A
    lda [edgeToX],y
    sta [edgeFromX],y
    lda [edgeToY],y
    sta [edgeFromY],y
    lda.b $38
    sta [edgeToX],y
    lda.b $3A
    sta [edgeToY],y
    lda [edgeFromY],y
BuildAtlasWindowsAt6B:
    iny
    cmp.b edgeScanY
    beq BuildAtlasWindowsAt7C
    bpl ClipAtlasStartRight
    sta.b edgeScanY
    sty.b $3C
    stz.b $3E
    stz.b $40
    bra ClipAtlasStartRight
BuildAtlasWindowsAt7C:
    lda.b $3E
    bne BuildAtlasWindowsAt84
    sty.b $3E
    bra ClipAtlasStartRight
BuildAtlasWindowsAt84:
    lda.b $40
    bne BuildAtlasWindowsAt8C
    sty.b $40
    bra ClipAtlasStartRight
BuildAtlasWindowsAt8C:
    sty.b $42
BuildAtlasWindowsEnd:
.ENDS

; Negative X is recognized by the unsigned 2710 threshold.
; If both endpoints exceed 255 clamp both, otherwise interpolate
; the intersection and append a second segment as needed.
.BANK 5 SLOT 0
.ORG $232B
.SECTION "ClipAtlasStartRight" FORCE
ClipAtlasStartRight:
    dey
    lda [edgeFromX],y
    cmp.w #$2710
    bcc ClipAtlasStartRightAt0B
    brl ClipAtlasStartLeft
ClipAtlasStartRightAt0B:
    cmp.w #$0100
    bpl ClipAtlasStartRightAt13
    brl ClipAtlasEndLeft
ClipAtlasStartRightAt13:
    lda [edgeToX],y
    cmp.w #$00FF
    bmi ClipAtlasStartRightAt24
    lda.w #$00FF
    sta [edgeFromX],y
    sta [edgeToX],y
    brl NextAtlasEdge
ClipAtlasStartRightAt24:
    lda [edgeToY],y
    sec
    sbc [edgeFromY],y
    sta.l WRMPYA
    lda.w #$0100
    sbc [edgeToX],y
    sta.l WRMPYB
    lda [edgeFromX],y
    sbc [edgeToX],y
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
    lda [edgeToY],y
    sec
    sbc.l $004214
    sta.b $38
    cmp [edgeFromY],y
    bne ClipAtlasStartRightAt66
ClipAtlasStartRightLoop5E:
    lda.w #$00FF
    sta [edgeFromX],y
    brl NextAtlasEdge
ClipAtlasStartRightAt66:
    cmp [edgeToY],y
    beq ClipAtlasStartRightLoop5E
    phy
    lda [edgeToX],y
    sta.b $48
    lda [edgeToY],y
    sta.b $4A
    lda.w #$00FF
    sta [edgeFromX],y
    sta [edgeToX],y
    lda.b $38
    sta [edgeToY],y
    lda.b edgeCount
    asl a
    asl a
    asl a
    tay
    lda.w #$00FF
    sta [edgeFromX],y
    lda.b $38
    sta [edgeFromY],y
    lda.b $48
    sta [edgeToX],y
    lda.b $4A
    sta [edgeToY],y
    ply
    inc.b edgeCount
    brl NextAtlasEdge
ClipAtlasStartRightEnd:
.ENDS

; Clamp both negative endpoints or split the incoming left segment.
.BANK 5 SLOT 0
.ORG $23C6
.SECTION "ClipAtlasStartLeft" FORCE
ClipAtlasStartLeft:
    lda [edgeToX],y
    cmp.w #$2710
    bcc ClipAtlasStartLeftAt11
    lda.w #$0000
    sta [edgeFromX],y
    sta [edgeToX],y
    brl NextAtlasEdge
ClipAtlasStartLeftAt11:
    lda [edgeToY],y
    sec
    sbc [edgeFromY],y
    sta.l WRMPYA
    lda [edgeToX],y
    sta.l WRMPYB
    lda [edgeToX],y
    sbc [edgeFromX],y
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
    lda [edgeToY],y
    sec
    sbc.l $004214
    sta.b $38
    cmp [edgeFromY],y
    bne ClipAtlasStartLeftAt50
ClipAtlasStartLeftLoop48:
    lda.w #$0000
    sta [edgeFromX],y
    brl NextAtlasEdge
ClipAtlasStartLeftAt50:
    cmp [edgeToY],y
    beq ClipAtlasStartLeftLoop48
    phy
    lda [edgeToX],y
    sta.b $48
    lda [edgeToY],y
    sta.b $4A
    lda.w #$0000
    sta [edgeFromX],y
    sta [edgeToX],y
    lda.b $38
    sta [edgeToY],y
    lda.b edgeCount
    asl a
    asl a
    asl a
    tay
    lda.w #$0000
    sta [edgeFromX],y
    lda.b $38
    sta [edgeFromY],y
    lda.b $48
    sta [edgeToX],y
    lda.b $4A
    sta [edgeToY],y
    ply
    inc.b edgeCount
    brl NextAtlasEdge
ClipAtlasStartLeftEnd:
.ENDS

; Handle an endpoint below zero. Clip to the left edge and append
; the vertical remainder unless the cut matches an existing endpoint.
.BANK 5 SLOT 0
.ORG $244B
.SECTION "ClipAtlasEndLeft" FORCE
ClipAtlasEndLeft:
    lda [edgeToX],y
    cmp.w #$2710
    bcs ClipAtlasEndLeftAt0A
    brl ClipAtlasEndRight
ClipAtlasEndLeftAt0A:
    lda [edgeToY],y
    sec
    sbc [edgeFromY],y
    sta.l WRMPYA
    lda.w #$0000
    sbc [edgeToX],y
    sta.l WRMPYB
    sec
    lda [edgeFromX],y
    sbc [edgeToX],y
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
    lda [edgeToY],y
    sec
    sbc.l $004214
    sta.b $38
    cmp [edgeFromY],y
    bne ClipAtlasEndLeftAt4D
ClipAtlasEndLeftLoop45:
    lda.w #$0000
    sta [edgeToX],y
    brl NextAtlasEdge
ClipAtlasEndLeftAt4D:
    cmp [edgeToY],y
    beq ClipAtlasEndLeftLoop45
    phy
    lda [edgeToY],y
    sta.b $4A
    lda.w #$0000
    sta [edgeToX],y
    lda.b $38
    sta [edgeToY],y
    lda.b edgeCount
    asl a
    asl a
    asl a
    tay
    lda.w #$0000
    sta [edgeFromX],y
    sta [edgeToX],y
    lda.b $38
    sta [edgeFromY],y
    lda.b $4A
    sta [edgeToY],y
    ply
    inc.b edgeCount
    brl NextAtlasEdge
ClipAtlasEndLeftEnd:
.ENDS

; Symmetric right-edge case with eight-bit multiply and divide.
.BANK 5 SLOT 0
.ORG $24C5
.SECTION "ClipAtlasEndRight" FORCE
ClipAtlasEndRight:
    lda [edgeToX],y
    cmp.w #$0100
    bpl ClipAtlasEndRightAt0A
    brl NextAtlasEdge
ClipAtlasEndRightAt0A:
    lda [edgeToY],y
    sec
    sbc [edgeFromY],y
    sta.l WRMPYA
    lda [edgeToX],y
    sta.l WRMPYB
    lda [edgeToX],y
    sbc [edgeFromX],y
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
    lda [edgeToY],y
    sec
    sbc.l $004214
    sta.b $38
    cmp [edgeFromY],y
    bne ClipAtlasEndRightAt49
ClipAtlasEndRightLoop41:
    lda.w #$00FF
    sta [edgeToX],y
    brl NextAtlasEdge
ClipAtlasEndRightAt49:
    cmp [edgeToY],y
    beq ClipAtlasEndRightLoop41
    phy
    lda [edgeToY],y
    sta.b $4A
    lda.w #$00FF
    sta [edgeToX],y
    lda.b $38
    sta [edgeToY],y
    lda.b edgeCount
    asl a
    asl a
    asl a
    tay
    lda.w #$00FF
    sta [edgeFromX],y
    sta [edgeToX],y
    lda.b $38
    sta [edgeFromY],y
    lda.b $4A
    sta [edgeToY],y
    ply
    inc.b edgeCount
ClipAtlasEndRightEnd:
.ENDS

; Advance the byte offset by eight. Only visit original edges.
.BANK 5 SLOT 0
.ORG $2538
.SECTION "NextAtlasEdge" FORCE
NextAtlasEdge:
    tya
    clc
    adc.w #$0008
    tay
    dex
    beq SeedAtlasLeftEdge
    brl BuildAtlasWindowsLoop4B
NextAtlasEdgeEnd:
.ENDS

; Skip horizontal ties. Divide absolute delta X shifted left
; eight by delta Y and restore its sign for the first slope.
.BANK 5 SLOT 0
.ORG $2544
.SECTION "SeedAtlasLeftEdge" FORCE
SeedAtlasLeftEdge:
    lda.b edgeCount
    sta.b edgePending
SeedAtlasLeftEdgeLoop04:
    dec.b edgePending
    ldy.b $3C
    dey
    lda [edgeFromY],y
    sta.b $3A
    lda [edgeToY],y
    sec
    sbc.b $3A
    sta.b $3A
    bne SeedAtlasLeftEdgeAt26
    ldy.b $40
    beq SeedAtlasLeftEdgeAt20
    sty.b $3C
    stz.b $40
    bra SeedAtlasLeftEdgeLoop04
SeedAtlasLeftEdgeAt20:
    ldy.b $42
    sty.b $3C
    bra SeedAtlasLeftEdgeLoop04
SeedAtlasLeftEdgeAt26:
    stz.b edgeSwap
    lda [edgeFromX],y
    sta.b $38
    lda [edgeToX],y
    sec
    sbc.b $38
    bpl SeedAtlasLeftEdgeAt3A
    sep #$20
    inc.b edgeSwap
    eor.b #$FF
    inc a
SeedAtlasLeftEdgeAt3A:
    sep #$20
    sta.b $38
    lda.b #$00
    sta.l WRDIVL
    lda.b $38
    sta.l WRDIVH
    lda.b $3A
    sta.l WRDIVB
    rep #$20
    lda [edgeToY],y
    sec
    sbc.b edgeScanY
    sta.b edgeLeftRows
    nop
    lda.l $004214
    sta.b edgeLeftStep
    lda.b edgeSwap
    beq SeedAtlasLeftEdgeAt6C
    lda.b edgeLeftStep
    eor.w #$FFFF
    inc a
    sta.b edgeLeftStep
SeedAtlasLeftEdgeAt6C:
    lda [edgeToX],y
    sta.b edgeLeftEndX
    lda [edgeFromX],y
    and.w #$00FF
    xba
    sta.w $0644
SeedAtlasLeftEdgeEnd:
.ENDS

; Same for the second slope. Switch back to 16-bit indices for
; output. Write closed windows before the first visible scanline.
.BANK 5 SLOT 0
.ORG $25BD
.SECTION "SeedAtlasRightEdge" FORCE
SeedAtlasRightEdge:
    dec.b edgePending
    ldy.b $3E
    dey
    lda [edgeFromY],y
    sta.b $3A
    lda [edgeToY],y
    sec
    sbc.b $3A
    sta.b $3A
    bne SeedAtlasRightEdgeAt22
    ldy.b $40
    beq SeedAtlasRightEdgeAt1C
    sty.b $3E
    stz.b $40
    bra SeedAtlasRightEdge
SeedAtlasRightEdgeAt1C:
    ldy.b $42
    sty.b $3E
    bra SeedAtlasRightEdge
SeedAtlasRightEdgeAt22:
    stz.b edgeSwap
    lda [edgeFromX],y
    sta.b $38
    lda [edgeToX],y
    sec
    sbc.b $38
    bpl SeedAtlasRightEdgeAt36
    sep #$20
    inc.b edgeSwap
    eor.b #$FF
    inc a
SeedAtlasRightEdgeAt36:
    sep #$20
    sta.b $38
    lda.b #$00
    sta.l WRDIVL
    lda.b $38
    sta.l WRDIVH
    lda.b $3A
    sta.l WRDIVB
    rep #$20
    lda [edgeToY],y
    sec
    sbc.b edgeScanY
    sta.b edgeRightRows
    nop
    lda.l $004214
    sta.b edgeRightStep
    lda.b edgeSwap
    beq SeedAtlasRightEdgeAt68
    lda.b edgeRightStep
    eor.w #$FFFF
    inc a
    sta.b edgeRightStep
SeedAtlasRightEdgeAt68:
    lda [edgeToX],y
    sta.b edgeRightEndX
    lda [edgeFromX],y
    and.w #$00FF
    xba
    sta.w $064C
    rep #$10
    lda.b edgeScanY
    cmp.w #$1388
    bcs TraceAtlasEdges
    lsr a
    inc a
    tax
    lda.w #$0001
    ldy.w #$0000
SeedAtlasRightEdgeLoop87:
    sta [edgeWindowLeft],y
    iny
    iny
    sta [edgeWindowLeft],y
    iny
    iny
    dex
    bne SeedAtlasRightEdgeLoop87
SeedAtlasRightEdgeEnd:
.ENDS

; Order both active spans. Advance 8.8 X and emit the integer bytes
; for visible rows. When either edge expires, find a continuation.
.BANK 5 SLOT 0
.ORG $264F
.SECTION "TraceAtlasEdges" FORCE
TraceAtlasEdges:
    jsr.w OrderAtlasEdges
    lda.b edgeScanY
    asl a
    tay
TraceAtlasEdgesLoop07:
    rep #$20
    inc.b edgeScanY
    lda.b edgeLeftStep
    adc.b edgeLeft
    sta.b edgeLeft
    clc
    lda.b edgeRightStep
    adc.b edgeRight
    sta.b edgeRight
    sep #$20
    lda.b $1B
    bne TraceAtlasEdgesAt26
    lda.b $45
    sta [edgeWindowLeft],y
    lda.b $4D
    sta [edgeWindowRight],y
TraceAtlasEdgesAt26:
    iny
    iny
    dec.b edgeLeftRows
    bne TraceAtlasEdgesAt34
    lda.b edgePending
    beq CloseAtlasWindows
    stz.b $16
    bra ContinueAtlasLeft
TraceAtlasEdgesAt34:
    dec.b edgeRightRows
    bne TraceAtlasEdgesLoop07
    lda.b edgePending
    beq CloseAtlasWindows
    brl ContinueAtlasRight
TraceAtlasEdgesLoop3F:
    dec.b edgeLeftRows
    bne TraceAtlasEdgesLoop07
    lda.b edgePending
    beq CloseAtlasWindows
    lda.b #$01
    sta.b $16
    bra ContinueAtlasLeft
    bra TraceAtlasEdgesLoop07
TraceAtlasEdgesEnd:
.ENDS

; Pad the bottom in pairs with left 1 and right 0. Restore X,Y,P.
.BANK 5 SLOT 0
.ORG $269E
.SECTION "CloseAtlasWindows" FORCE
CloseAtlasWindows:
    rep #$20
    rep #$10
    lda.b edgeScanY
    cmp.w #$00E0
    bcs CloseAtlasWindowsAt28
    asl a
    tay
    lda.w #$00E0
    sec
    sbc.b edgeScanY
    lsr a
    cmp.w #$0000
    beq CloseAtlasWindowsAt28
    tax
    lda.w #$0001
CloseAtlasWindowsLoop1D:
    sta [edgeWindowLeft],y
    iny
    iny
    sta [edgeWindowLeft],y
    iny
    iny
    dex
    bne CloseAtlasWindowsLoop1D
CloseAtlasWindowsAt28:
    ply
    plx
    plp
    rts
CloseAtlasWindowsEnd:
.ENDS

; Find a nonhorizontal edge beginning at the current Y and left
; endpoint. Recompute its step and reorder the active pair.
.BANK 5 SLOT 0
.ORG $26CA
.SECTION "ContinueAtlasLeft" FORCE
ContinueAtlasLeft:
    phy
    sep #$10
    rep #$20
    ldx.b edgeCount
    ldy.b #$00
ContinueAtlasLeftLoop09:
    lda [edgeFromY],y
    cmp.b edgeScanY
    beq ContinueAtlasLeftAt1F
ContinueAtlasLeftLoop0F:
    tya
    clc
    adc.w #$0008
    tay
    dex
    bne ContinueAtlasLeftLoop09
    rep #$10
    ply
    bra CloseAtlasWindows
    sep #$10
ContinueAtlasLeftAt1F:
    cmp [edgeToY],y
    bne ContinueAtlasLeftAt2B
    rep #$10
    ply
    brl CloseAtlasWindows
    sep #$10
ContinueAtlasLeftAt2B:
    lda [edgeFromX],y
    cmp.b edgeLeftEndX
    bne ContinueAtlasLeftLoop0F
    dec.b edgePending
    lda [edgeFromY],y
    sta.b $3A
    lda [edgeToY],y
    sec
    sbc.b $3A
    sta.b $3A
    stz.b edgeSwap
    lda [edgeFromX],y
    sta.b $38
    lda [edgeToX],y
    sec
    sbc.b $38
    bpl ContinueAtlasLeftAt52
    sep #$20
    inc.b edgeSwap
    eor.b #$FF
    inc a
ContinueAtlasLeftAt52:
    sep #$20
    sta.b $38
    lda.b #$00
    sta.l WRDIVL
    lda.b $38
    sta.l WRDIVH
    lda.b $3A
    sta.l WRDIVB
    rep #$20
    lda [edgeToY],y
    sec
    sbc.b edgeScanY
    sta.b edgeLeftRows
    nop
    lda.l $004214
    sta.b edgeLeftStep
    lda.b edgeSwap
    beq ContinueAtlasLeftAt84
    lda.b edgeLeftStep
    eor.w #$FFFF
    inc a
    sta.b edgeLeftStep
ContinueAtlasLeftAt84:
    lda [edgeToX],y
    sta.b edgeLeftEndX
    lda [edgeFromX],y
    and.w #$00FF
    xba
    sta.w $0644
    rep #$10
    sep #$20
    ply
    rep #$20
    jsr.w OrderAtlasEdges
    sep #$20
    lda.b $16
    beq ContinueAtlasLeftAtA4
    brl TraceAtlasEdgesLoop07
ContinueAtlasLeftAtA4:
    lda.b edgeSwap
    beq ContinueAtlasLeftAtAB
    brl TraceAtlasEdgesLoop3F
ContinueAtlasLeftAtAB:
    brl TraceAtlasEdgesAt34
ContinueAtlasLeftEnd:
.ENDS

; Search from the start for the corresponding right endpoint.
; Stop drawing if the chain ends.
.BANK 5 SLOT 0
.ORG $2778
.SECTION "ContinueAtlasRight" FORCE
ContinueAtlasRight:
    phy
    sep #$10
    rep #$20
    ldx.b edgeCount
    ldy.b #$00
ContinueAtlasRightLoop09:
    lda [edgeFromY],y
    cmp.b edgeScanY
    beq ContinueAtlasRightAt20
ContinueAtlasRightLoop0F:
    tya
    clc
    adc.w #$0008
    tay
    dex
    bne ContinueAtlasRightLoop09
    rep #$10
    ply
    brl CloseAtlasWindows
    sep #$10
ContinueAtlasRightAt20:
    cmp [edgeToY],y
    bne ContinueAtlasRightAt2C
    rep #$10
    ply
    brl CloseAtlasWindows
    sep #$10
ContinueAtlasRightAt2C:
    lda [edgeFromX],y
    cmp.b edgeRightEndX
    bne ContinueAtlasRightLoop0F
    dec.b edgePending
    lda [edgeFromY],y
    sta.b $3A
    lda [edgeToY],y
    sec
    sbc.b $3A
    sta.b $3A
    stz.b edgeSwap
    lda [edgeFromX],y
    sta.b $38
    lda [edgeToX],y
    sec
    sbc.b $38
    bpl ContinueAtlasRightAt53
    sep #$20
    inc.b edgeSwap
    eor.b #$FF
    inc a
ContinueAtlasRightAt53:
    sep #$20
    sta.b $38
    lda.b #$00
    sta.l WRDIVL
    lda.b $38
    sta.l WRDIVH
    lda.b $3A
    sta.l WRDIVB
    rep #$20
    lda [edgeToY],y
    sec
    sbc.b edgeScanY
    sta.b edgeRightRows
    nop
    lda.l $004214
    sta.b edgeRightStep
    lda.b edgeSwap
    beq ContinueAtlasRightAt85
    lda.b edgeRightStep
    eor.w #$FFFF
    inc a
    sta.b edgeRightStep
ContinueAtlasRightAt85:
    lda [edgeToX],y
    sta.b edgeRightEndX
    lda [edgeFromX],y
    and.w #$00FF
    xba
    sta.w $064C
    rep #$10
    ply
    rep #$20
    jsr.w OrderAtlasEdges
    sep #$20
    brl TraceAtlasEdgesLoop07
ContinueAtlasRightEnd:
.ENDS

; Compare positions then signed slopes. Swap both four-word records
; and flag the swap for the caller's row count update.
.BANK 5 SLOT 0
.ORG $2819
.SECTION "OrderAtlasEdges" FORCE
OrderAtlasEdges:
    stz.b edgeSwap
    lda.b edgeRight
    cmp.b edgeLeft
    beq OrderAtlasEdgesAt0C
    bcs OrderAtlasEdgesAt44
    bra OrderAtlasEdgesAt12
OrderAtlasEdgesAt0C:
    lda.b edgeRightStep
    cmp.b edgeLeftStep
    bpl OrderAtlasEdgesAt44
OrderAtlasEdgesAt12:
    inc.b edgeSwap
    lda.b edgeLeft
    sta.b $38
    lda.b edgeRight
    sta.b edgeLeft
    lda.b $38
    sta.b edgeRight
    lda.b edgeLeftStep
    sta.b $38
    lda.b edgeRightStep
    sta.b edgeLeftStep
    lda.b $38
    sta.b edgeRightStep
    lda.b edgeLeftRows
    sta.b $38
    lda.b edgeRightRows
    sta.b edgeLeftRows
    lda.b $38
    sta.b edgeRightRows
    lda.b $4A
    sta.b $38
    lda.b $52
    sta.b $4A
    lda.b $38
    sta.b $52
OrderAtlasEdgesAt44:
    rts
OrderAtlasEdgesEnd:
.ENDS
