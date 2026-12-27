; Eight-bit pace selects a mask and positive step magnitude.
; Negate for north. Style bit 6 substitutes a secondary speed.
.BANK 0 SLOT 0
.ORG $830D
.SECTION "PrepareNorthScroll" FORCE
PrepareNorthScroll:
    lda.w wObjectPace
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l CameraPaces,x
    sta.w wPanYMask
    sta.w wLayerYMasks
    sta.w wLayerYMasks+2
    sta.w wFinalYMask
    lda.l CameraPaces+2,x
    eor.w #$FFFF
    inc a
    sta.w wPanYDelta
    sta.w wLayerYDeltas
    sta.w wLayerYDeltas+2
    sta.w wFinalYDelta
    sep #$20
    lda.w wCameraStyle
    and.b #$40
    beq NorthScrollTail
    rep #$20
    lda.l SecondaryCameraPaces,x
    sta.w wLayerYMasks
    lda.l SecondaryCameraPaces+2,x
    eor.w #$FFFF
    inc a
    sta.w wLayerYDeltas
    sep #$20
NorthScrollTail:
    bra AdjustVerticalLayers
PrepareNorthScrollEnd:
.ENDS

; South retains the positive magnitude. Share the vertical modifiers.
.BANK 0 SLOT 0
.ORG $835D
.SECTION "PrepareSouthScroll" FORCE
PrepareSouthScroll:
    lda.w wObjectPace
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l CameraPaces,x
    sta.w wPanYMask
    sta.w wLayerYMasks
    sta.w wLayerYMasks+2
    sta.w wFinalYMask
    lda.l CameraPaces+2,x
    sta.w wPanYDelta
    sta.w wLayerYDeltas
    sta.w wLayerYDeltas+2
    sta.w wFinalYDelta
    sep #$20
    lda.w wCameraStyle
    and.b #$40
    beq AdjustVerticalLayers
    rep #$20
    lda.l SecondaryCameraPaces,x
    sta.w wLayerYMasks
    lda.l SecondaryCameraPaces+2,x
    sta.w wLayerYDeltas
    sep #$20
PrepareSouthScrollEnd:
.ENDS

; When split updates are enabled, halve the signed layer delta or
; thin the timing mask for unit motion.
.BANK 0 SLOT 0
.ORG $83A3
.SECTION "AdjustVerticalLayers" FORCE
AdjustVerticalLayers:
    lda.b dpScrollSplitRow
    beq AdjustDiagonalScroll
    lda.w wLayerYDeltas+2
    cmp.b #$FF
    beq ThinVerticalMask
    dec a
    beq ThinVerticalMask
    rep #$20
    lda.w wLayerYDeltas+2
    and.w #$8000
    lsr.w wLayerYDeltas+2
    ora.w wLayerYDeltas+2
    sta.w wLayerYDeltas+2
    sep #$20
    bra AdjustDiagonalScroll
ThinVerticalMask:
    rep #$20
    lda.w wLayerYMasks+2
    and.w #$AAAA
    sta.w wLayerYMasks+2
    sep #$20
AdjustVerticalLayersEnd:
.ENDS

; Reduce update frequency for extended headings. BG3 has an
; independent enable flag.
.BANK 0 SLOT 0
.ORG $83D3
.SECTION "AdjustDiagonalScroll" FORCE
AdjustDiagonalScroll:
    lda.w wObjectHeading,y
    cmp.b #$08
    bcc FinishDiagonalScroll
    cmp.b #$0C
    bcs CheckExtendedDiagonal
    lda.w wPanYMask
    cmp.b #$AA
    beq SetSparseVertical
    lda.w wPanYMask
    and.b #$AA
    sta.w wPanYMask
    sta.w wLayerYMasks
    sta.w wFinalYMask
    lda.w wBg3ScrollPending
    bne FinishDiagonalScroll
    stz.w wFinalYMask
    stz.w $D962
FinishDiagonalScroll:
    rts
SetSparseVertical:
    rep #$20
    lda.w #$2222
    sta.w wPanYMask
    sta.w wLayerYMasks
    sta.w wFinalYMask
    sep #$20
    lda.w wBg3ScrollPending
    bne SparseVerticalDone
    stz.w wFinalYMask
    stz.w $D962
SparseVerticalDone:
    rts
CheckExtendedDiagonal:
    lda.w wPanYMask
    cmp.b #$AA
    beq SetSlowDiagonal
    rep #$20
    lda.w wPanYMask
    and.w #$0022
    sta.w wPanYMask
    sta.w wLayerYMasks
    sep #$20
    rts
SetSlowDiagonal:
    rep #$20
    lda.w #$0202
    sta.w wPanYMask
    sta.w wLayerYMasks
    sep #$20
    rts
AdjustDiagonalScrollEnd:
.ENDS

; Negative horizontal deltas and per-layer update masks.
.BANK 0 SLOT 0
.ORG $8441
.SECTION "PrepareWestScroll" FORCE
PrepareWestScroll:
    lda.w wObjectPace
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l CameraPaces,x
    sta.w wPanXMask
    sta.w wLayerXMasks
    sta.w wLayerXMasks+2
    sta.w wLayerXMasks+4
    sta.w wFinalXMask
    lda.l CameraPaces+2,x
    eor.w #$FFFF
    inc a
    sta.w wPanXDelta
    sta.w wLayerXDeltas
    sta.w wLayerXDeltas+2
    sta.w wLayerXDeltas+4
    sta.w wFinalXDelta
    sep #$20
    lda.w wCameraStyle
    and.b #$40
    beq AdjustHorizontalLayers
    rep #$20
    lda.l SecondaryCameraPaces,x
    sta.w wLayerXMasks
    lda.l SecondaryCameraPaces+2,x
    eor.w #$FFFF
    inc a
    sta.w wLayerXDeltas
    sep #$20
PrepareWestScrollEnd:
.ENDS

; Optional split, signed shifts and independent final layer scale.
; Reduce the mask instead of shifting a unit delta to zero.
.BANK 0 SLOT 0
.ORG $8495
.SECTION "AdjustHorizontalLayers" FORCE
AdjustHorizontalLayers:
    lda.b dpScrollSplitRow
    bne ScaleHorizontalLayer
    jmp.w CheckFinalLayerScale
ScaleHorizontalLayer:
    lda.w wLayerXDeltas+2
    cmp.b #$FF
    beq ScaleUnitMotion
    dec a
    beq ScaleUnitMotion
    lda.w wReservedSpriteMode
    beq HalfHorizontalDelta
    rep #$20
    asl.w wLayerXDeltas
    lda.w wLayerXDeltas+2
    and.w #$8000
    lsr.w wLayerXDeltas+2
    ora.w wLayerXDeltas+2
    sta.w wLayerXDeltas+4
    sta.w wLayerXDeltas+2
    cmp.w #$FFFF
    beq ThinHorizontalMask
    cmp.w #$0001
    beq ThinHorizontalMask
    and.w #$8000
    lsr.w wLayerXDeltas+2
    ora.w wLayerXDeltas+2
    sta.w wLayerXDeltas+2
    sep #$20
    bra CheckFinalLayerScale
ThinHorizontalMask:
    rep #$20
    lda.w wLayerXMasks+2
    and.w #$AAAA
    sta.w wLayerXMasks+2
    sep #$20
    bra CheckFinalLayerScale
HalfHorizontalDelta:
    rep #$20
    lda.w wLayerXDeltas+2
    and.w #$8000
    lsr.w wLayerXDeltas+2
    ora.w wLayerXDeltas+2
    sta.w wLayerXDeltas+2
    sep #$20
    bra CheckFinalLayerScale
ScaleUnitMotion:
    lda.w wReservedSpriteMode
    beq ThinUnitMotion
    rep #$20
    asl.w wLayerXDeltas
    lda.w wLayerXMasks+2
    and.w #$AAAA
    sta.w wLayerXMasks+4
    and.w #$2222
    sta.w wLayerXMasks+2
    sep #$20
    bra CheckFinalLayerScale
ThinUnitMotion:
    rep #$20
    lda.w wLayerXMasks+2
    and.w #$AAAA
    sta.w wLayerXMasks+2
    sep #$20
CheckFinalLayerScale:
    lda.b $36
    beq EndHorizontalScale
    rep #$20
    asl.w wFinalXDelta
    sep #$20
EndHorizontalScale:
    rts
AdjustHorizontalLayersEnd:
.ENDS

; Positive horizontal version. Share horizontal adjustments.
.BANK 0 SLOT 0
.ORG $8536
.SECTION "PrepareEastScroll" FORCE
PrepareEastScroll:
    lda.w wObjectPace
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l CameraPaces,x
    sta.w wPanXMask
    sta.w wLayerXMasks
    sta.w wLayerXMasks+2
    sta.w wLayerXMasks+4
    sta.w wFinalXMask
    lda.l CameraPaces+2,x
    sta.w wPanXDelta
    sta.w wLayerXDeltas
    sta.w wLayerXDeltas+2
    sta.w wLayerXDeltas+4
    sta.w wFinalXDelta
    sep #$20
    lda.w wCameraStyle
    and.b #$40
    beq ShareHorizontalScale
    rep #$20
    lda.l SecondaryCameraPaces,x
    sta.w wLayerXMasks
    lda.l SecondaryCameraPaces+2,x
    sta.w wLayerXDeltas
    sep #$20
ShareHorizontalScale:
    jmp.w AdjustHorizontalLayers
PrepareEastScrollEnd:
.ENDS

; Heading at actor offset 20 selects one of 28 bank-local paths.
.BANK 0 SLOT 0
.ORG $8585
.SECTION "SelectCameraMotion" FORCE
SelectCameraMotion:
    lda.w wObjectHeading
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jmp (CameraHeadings,x)
SelectCameraMotionEnd:
.ENDS

; Temporarily bypass the camera bounds, restoring the prior flag.
.BANK 0 SLOT 0
.ORG $8594
.SECTION "ForceCameraMotion" FORCE
ForceCameraMotion:
    sta.b $A5
    lda.w wWrapEdges
    pha
    lda.b #$01
    sta.w wWrapEdges
    lda.b $A5
    jsr.w DispatchCameraMotion
    pla
    sta.w wWrapEdges
    rts
ForceCameraMotionEnd:
.ENDS

; A contains the explicit heading. Use the same table as normal movement.
.BANK 0 SLOT 0
.ORG $85A9
.SECTION "DispatchCameraMotion" FORCE
DispatchCameraMotion:
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jmp (CameraHeadings,x)
DispatchCameraMotionEnd:
.ENDS

; Headings 18..1B return without updating the masks.
.BANK 0 SLOT 0
.ORG $85ED
.SECTION "IgnoreCameraStep" FORCE
IgnoreCameraStep:
    rts
IgnoreCameraStepEnd:
.ENDS

; Run the north and west boundary checks in sequence.
.BANK 0 SLOT 0
.ORG $85EE
.SECTION "ScrollNorthWest" FORCE
ScrollNorthWest:
    jsr.w CheckNorthCamera
    jmp.w CheckWestCamera
ScrollNorthWestEnd:
.ENDS

; Run south then west.
.BANK 0 SLOT 0
.ORG $85F4
.SECTION "ScrollSouthWest" FORCE
ScrollSouthWest:
    jsr.w CheckSouthCamera
    jmp.w CheckWestCamera
ScrollSouthWestEnd:
.ENDS

; Run south then east.
.BANK 0 SLOT 0
.ORG $85FA
.SECTION "ScrollSouthEast" FORCE
ScrollSouthEast:
    jsr.w CheckSouthCamera
    jmp.w CheckEastCamera
ScrollSouthEastEnd:
.ENDS

; Run north then east.
.BANK 0 SLOT 0
.ORG $8600
.SECTION "ScrollNorthEast" FORCE
ScrollNorthEast:
    jsr.w CheckNorthCamera
    jmp.w CheckEastCamera
ScrollNorthEastEnd:
.ENDS

; North with the continuous-mask adjustment.
.BANK 0 SLOT 0
.ORG $8606
.SECTION "SteadyNorthScroll" FORCE
SteadyNorthScroll:
    jsr.w CheckNorthCamera
    bra SetContinuousVertical
SteadyNorthScrollEnd:
.ENDS

; South with the continuous-mask adjustment.
.BANK 0 SLOT 0
.ORG $860B
.SECTION "SteadySouthScroll" FORCE
SteadySouthScroll:
    jsr.w CheckSouthCamera
SteadySouthScrollEnd:
.ENDS

; Replace active vertical masks with FFFF for the selected layers.
.BANK 0 SLOT 0
.ORG $860E
.SECTION "SetContinuousVertical" FORCE
SetContinuousVertical:
    lda.w wPanYMask
    beq EndSteadyVertical
    rep #$20
    lda.w #$FFFF
    sta.w wPanYMask
    sta.w wLayerYMasks
    sta.w wFinalYMask
    sep #$20
EndSteadyVertical:
    rts
SetContinuousVerticalEnd:
.ENDS

; West with the continuous-mask adjustment.
.BANK 0 SLOT 0
.ORG $8624
.SECTION "SteadyWestScroll" FORCE
SteadyWestScroll:
    jsr.w CheckWestCamera
    bra SetContinuousHorizontal
SteadyWestScrollEnd:
.ENDS

; East with the continuous-mask adjustment.
.BANK 0 SLOT 0
.ORG $8629
.SECTION "SteadyEastScroll" FORCE
SteadyEastScroll:
    jsr.w CheckEastCamera
SteadyEastScrollEnd:
.ENDS

; Replace active horizontal masks with FFFF for the selected layers.
.BANK 0 SLOT 0
.ORG $862C
.SECTION "SetContinuousHorizontal" FORCE
SetContinuousHorizontal:
    lda.w wPanXMask
    beq EndSteadyHorizontal
    rep #$20
    lda.w #$FFFF
    sta.w wPanXMask
    sta.w wLayerXMasks
    sta.w wFinalXMask
    sep #$20
EndSteadyHorizontal:
    rts
SetContinuousHorizontalEnd:
.ENDS

; Unless wrapping, require min Y < player Y <= max Y.
.BANK 0 SLOT 0
.ORG $8642
.SECTION "CheckNorthCamera" FORCE
CheckNorthCamera:
    lda.w wWrapEdges
    bne PanNorth
    rep #$20
    lda.w wObjectY
    beq EndNorthPan
    dec a
    cmp.w wCameraMinY
    sep #$20
    bcc EndNorthPan
    rep #$20
    lda.w wCameraMaxY
    cmp.w wObjectY
    sep #$20
    bcc EndNorthPan
PanNorth:
    jsr.w PrepareNorthScroll
EndNorthPan:
    sep #$20
    rts
CheckNorthCameraEnd:
.ENDS

; Unless wrapping, require min Y <= player Y < max Y.
.BANK 0 SLOT 0
.ORG $8668
.SECTION "CheckSouthCamera" FORCE
CheckSouthCamera:
    lda.w wWrapEdges
    bne PanSouth
    rep #$20
    lda.w wObjectY
    cmp.w wCameraMinY
    sep #$20
    bcc EndSouthPan
    rep #$20
    lda.w wCameraMaxY
    dec a
    cmp.w wObjectY
    sep #$20
    bcc EndSouthPan
PanSouth:
    jsr.w PrepareSouthScroll
EndSouthPan:
    rts
CheckSouthCameraEnd:
.ENDS

; Test left boundary and follow position before scheduling west.
; Map mode 03 suppresses this update even when wrapping.
.BANK 0 SLOT 0
.ORG $868A
.SECTION "CheckWestCamera" FORCE
CheckWestCamera:
    lda.w wWrapEdges
    bne TestWestMapMode
    rep #$20
    lda.w wObjectX
    beq EndWestPan
    lda.w wObjectX
    sec
    sbc.w wWindowAnchorX
    cmp.w #$007C
    beq CheckLeftLimit
    lda.w wCameraMaxX
    cmp.w wObjectX
    bcc EndWestPan
CheckLeftLimit:
    lda.w wObjectX
    dec a
    cmp.w wCameraMinX
    bcc EndWestPan
    sep #$20
TestWestMapMode:
    lda.w wMapMode
    cmp.b #$03
    beq EndWestPan
    jsr.w PrepareWestScroll
EndWestPan:
    sep #$20
    rts
CheckWestCameraEnd:
.ENDS

; Test right boundary and follow position before scheduling east.
.BANK 0 SLOT 0
.ORG $86C2
.SECTION "CheckEastCamera" FORCE
CheckEastCamera:
    lda.w wWrapEdges
    bne TestEastMapMode
    rep #$20
    lda.w wObjectX
    sec
    sbc.w wWindowAnchorX
    cmp.w #$007C
    beq CheckRightLimit
    lda.w wObjectX
    cmp.w wCameraMinX
    bcc EndEastPan
CheckRightLimit:
    lda.w wCameraMaxX
    dec a
    cmp.w wObjectX
    bcc EndEastPan
    sep #$20
TestEastMapMode:
    lda.w wMapMode
    cmp.b #$03
    beq EndEastPan
    jsr.w PrepareEastScroll
EndEastPan:
    sep #$20
    rts
CheckEastCameraEnd:
.ENDS
