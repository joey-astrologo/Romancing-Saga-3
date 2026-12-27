; Route wrapping maps to the separate setup at 9FA5. Otherwise
; clamp X against the camera bounds, preferring the minimum when
; the walkable interval is less than 32 cells wide.
.BANK 0 SLOT 0
.ORG $9D6E
.SECTION "InitializeFieldCamera" FORCE
InitializeFieldCamera:
    lda.w wWrapEdges
    beq ClampCameraLeft
    jmp.w PlaceOffsetCamera
ClampCameraLeft:
    rep #$20
    lda.w wObjectX
    cmp.w wCameraMinX
    bcc UseLeftCameraLimit
    cmp.w wCameraMaxX
    bcc ComputeLayerColumns
    sep #$20
    lda.w wEastBound
    sec
    sbc.w wWestBound
    cmp.b #$20
    bcs UseRightCameraLimit
    rep #$20
    lda.w wCameraMinX
    bra ComputeLayerColumns
UseRightCameraLimit:
    rep #$20
    lda.w wCameraMaxX
    bra ComputeLayerColumns
UseLeftCameraLimit:
    lda.w wCameraMinX
InitializeFieldCameraEnd:
.ENDS

; Subtract 17 cells, clamping the result at zero. Initialize the
; 34-column window. A map effect can override layer two.
.BANK 0 SLOT 0
.ORG $9DA3
.SECTION "ComputeLayerColumns" FORCE
ComputeLayerColumns:
    lsr a
    lsr a
    lsr a
    sep #$20
    sec
    sbc.b #$11
    bcs SetLeftColumn
    lda.b #$00
SetLeftColumn:
    sta.w wLayerLeft
    sta.w $D906
    sta.w $D901
    sta.w $D907
    sta.w $D902
    sta.w $D908
    sta.w $D936
    clc
    adc.b #$22
    sta.w wLayerRight
    sta.w $D904
    sta.w $D937
    sta.w $D905
    lda.w wMapScrollMode
    and.b #$60
    cmp.b #$60
    bne WrapLayerColumns
    lda.w wCameraStyle
    bit.b #$04
    bne OverrideLayerTwoColumn
    lda.b #$70
    sta.w $D901
    sta.w $D907
    clc
    adc.b #$22
    sta.w $D904
    bra WrapLayerColumns
OverrideLayerTwoColumn:
    lda.b #$70
    sta.w $D901
    sta.w $D907
    clc
    adc.b #$22
    sta.w $D904
ComputeLayerColumnsEnd:
.ENDS

; Reduce layer two and three columns against their own widths.
.BANK 0 SLOT 0
.ORG $9E01
.SECTION "WrapLayerColumns" FORCE
WrapLayerColumns:
    lda.w $D902
    sec
    sbc.w $D0D4
    bcc ReduceSecondColumn
    sta.w $D902
    sta.w $D908
    bra WrapLayerColumns
ReduceSecondColumn:
    lda.w $D901
    sec
    sbc.w wMapPlaneWidth
    bcc ReduceLastRight
    sta.w $D901
    sta.w $D907
    sta.w $D936
    bra ReduceSecondColumn
ReduceLastRight:
    lda.w $D905
    sec
    sbc.w $D0D4
    bcc ReduceSecondRight
    sta.w $D905
    bra ReduceLastRight
ReduceSecondRight:
    lda.w $D904
    sec
    sbc.w wMapPlaneWidth
    bcc DoubleFinalLayerScroll
    sta.w $D904
    sta.w $D937
    bra ReduceSecondRight
WrapLayerColumnsEnd:
.ENDS

; Optionally double the last horizontal origin with wraparound.
.BANK 0 SLOT 0
.ORG $9E45
.SECTION "DoubleFinalLayerScroll" FORCE
DoubleFinalLayerScroll:
    lda.b $36
    beq ComputeLayerRows
    lda.w $D0D4
    sta.b dpEventArgument
    stz.b $8E
    lda.w $D902
    rep #$20
    and.w #$00FF
    asl a
WrapDoubledColumn:
    cmp.b dpEventArgument
    bcc StoreDoubledColumn
    sec
    sbc.b dpEventArgument
    bra WrapDoubledColumn
StoreDoubledColumn:
    sep #$20
    sta.w $D902
    sta.w $D908
    clc
    adc.b #$22
    sta.w $D905
    cmp.w $D0D4
    bcc ComputeLayerRows
    sec
    sbc.w $D0D4
    sta.w $D905
DoubleFinalLayerScrollEnd:
.ENDS

; Clamp Y, subtract 16 cells and initialize a 30-row window.
; Mode 0C moves the second layer down an additional 12 cells.
.BANK 0 SLOT 0
.ORG $9E7C
.SECTION "ComputeLayerRows" FORCE
ComputeLayerRows:
    lda.w wSouthBound
    sec
    sbc.w wNorthBound
    cmp.b #$1C
    bcc UseTopCameraLimit
    rep #$20
    lda.w wObjectY
    cmp.w wCameraMinY
    bcc UseTopCameraLimit
    cmp.w wCameraMaxY
    bcc ScaleTopCameraRow
    lda.w wCameraMaxY
    bra ScaleTopCameraRow
UseTopCameraLimit:
    rep #$20
    lda.w wCameraMinY
ScaleTopCameraRow:
    lsr a
    lsr a
    lsr a
    sep #$20
    sec
    sbc.b #$10
    bcs SetTopRow
    lda.b #$00
SetTopRow:
    sta.w wLayerTop
    sta.w $D90C
    sta.w $D90A
    sta.w $D93E
    sta.w $D90D
    sta.w $D90B
    sta.w $D90E
    clc
    adc.b #$1E
    sta.w wLayerBottom
    sta.w $D910
    sta.w $D911
    lda.w wMapMode
    cmp.b #$0C
    bne AdjustFinalLayerOrigin
    lda.w $D90A
    clc
    adc.b #$0C
    sta.w $D90A
    sta.w $D93E
    sta.w $D90D
    clc
    adc.b #$1E
    sta.w $D910
ComputeLayerRowsEnd:
.ENDS

; Map modes 04 and 07 change the final layer bounds independently.
.BANK 0 SLOT 0
.ORG $9EE9
.SECTION "AdjustFinalLayerOrigin" FORCE
AdjustFinalLayerOrigin:
    lda.w wMapMode
    cmp.b #$04
    bne CheckCameraModeSeven
    lda.w $D90B
    sec
    sbc.b #$06
    sta.w $D90B
    sta.w $D90E
    clc
    adc.b #$1E
    sta.w $D911
    lda.b #$00
    sta.w $D902
    sta.w $D908
    clc
    adc.b #$22
    sta.w $D905
    bra WrapLayerRows
CheckCameraModeSeven:
    lda.w wMapMode
    cmp.b #$07
    bne WrapLayerRows
    lda.b #$08
    sta.w $D902
    sta.w $D908
    clc
    adc.b #$22
    sta.w $D905
AdjustFinalLayerOriginEnd:
.ENDS

; Reduce the other layer bounds by their respective heights.
.BANK 0 SLOT 0
.ORG $9F27
.SECTION "WrapLayerRows" FORCE
WrapLayerRows:
    lda.w $D90A
    sec
    sbc.w wMapPlaneHeight
    bcc WrapSecondBottom
    sta.w $D90A
    sta.w $D93E
    sta.w $D90D
    bra WrapLayerRows
WrapSecondBottom:
    lda.w $D910
    sec
    sbc.w wMapPlaneHeight
    bcc WrapFinalTop
    sta.w $D910
    bra WrapSecondBottom
WrapFinalTop:
    lda.w $D90B
    sec
    sbc.w $D0D0
    bcc WrapFinalBottom
    sta.w $D90B
    sta.w $D90E
    bra WrapFinalTop
WrapFinalBottom:
    lda.w $D911
    sec
    sbc.w $D0D0
    bcc ComputeFieldAnchors
    sta.w $D911
    bra WrapFinalBottom
WrapLayerRowsEnd:
.ENDS

; The X and Y anchors equal eight times the first column and row
; plus 12 pixels, reduced modulo the primary dimensions.
.BANK 0 SLOT 0
.ORG $9F68
.SECTION "ComputeFieldAnchors" FORCE
ComputeFieldAnchors:
    rep #$20
    lda.w wLayerLeft
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.w #$000C
ReduceAnchorX:
    cmp.w wMapWidthPx
    bcc StoreAnchorX
    sec
    sbc.w wMapWidthPx
    bra ReduceAnchorX
StoreAnchorX:
    sta.w wWindowAnchorX
    lda.w wLayerTop
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.w #$000C
ReduceAnchorY:
    cmp.w wMapHeightPx
    bcc StoreAnchorY
    sec
    sbc.w wMapHeightPx
    bra ReduceAnchorY
StoreAnchorY:
    sta.w wWindowAnchorY
    sep #$20
    jmp.w ResetLayerOffsets
ComputeFieldAnchorsEnd:
.ENDS

; Set the split row, map destinations and wrapped transfer addresses.
; Clear scroll positions and one-shot masks before mode overrides.
.BANK 0 SLOT 0
.ORG $A1E8
.SECTION "ResetLayerOffsets" FORCE
ResetLayerOffsets:
    rep #$20
    lda.w $D90A
    and.w #$00FF
    sta.w $D93A
    lda.b dpScrollSplitRow
    and.w #$00FF
    sec
    sbc.w $D93A
    asl a
    asl a
    asl a
    asl a
    asl a
    and.w #$03FF
    pha
    clc
    adc.w #$5800
    sta.w $D93A
    pla
    clc
    adc.w #$5C02
    sta.w $D93C
    lda.w #$5000
    sta.w $D924
    lda.w #$5800
    sta.w $D926
    lda.w #$2800
    sta.w $D928
    lda.w #$5402
    sta.w $D92A
    lda.w #$5C02
    sta.w $D92C
    lda.w #$2C02
    sta.w $D92E
    lda.w #$53C0
    sta.w $D930
    lda.w #$5BC0
    sta.w $D932
    lda.w #$2BC0
    sta.w $D934
    lda.w #$0000
    sta.w wScrollPositions
    sta.w wScrollPositions+$2
    sta.w wScrollPositions+$4
    sta.w wScrollPositions+$6
    sta.w wScrollPositions+$8
    sta.w wScrollPositions+$A
    sta.w wScrollPositions+$C
    sta.w wScrollPositions+$E
    sta.w $D94F
    stz.w wPanXMask
    stz.w wPanYMask
    stz.w wLayerXMasks
    stz.w $D957
    stz.w $D959
    stz.w wLayerYMasks
    stz.w $D95D
    stz.w wFinalXMask
    stz.w wFinalYMask
    lda.w wReservedSpriteMode
    and.w #$00FF
    beq CheckPinnedLayers
    lda.w #$0058
    sta.w wScrollPositions+$C
ResetLayerOffsetsEnd:
.ENDS

; Mode 03 offsets layer two. Style high bits can pin individual
; layers to the origin rather than the initial camera position.
.BANK 0 SLOT 0
.ORG $A291
.SECTION "CheckPinnedLayers" FORCE
CheckPinnedLayers:
    sep #$20
    lda.w wMapMode
    cmp.b #$03
    bne CheckPinnedSecond
    rep #$20
    lda.w #$FFFC
    sta.w wScrollPositions+$4
    sep #$20
CheckPinnedSecond:
    lda.w $D977
    bit.b #$80
    beq CheckPinnedThird
    lda.b #$00
    sta.w $D901
    sta.w $D907
    clc
    adc.b #$22
    sta.w $D904
    sta.w $D937
    lda.b #$00
    sta.w $D90A
    sta.w $D93E
    sta.w $D90D
    clc
    adc.b #$1E
    sta.w $D910
CheckPinnedThird:
    lda.w wCameraStyle
    bit.b #$80
    beq InitializeLayerCursors
    lda.b #$00
    sta.w $D902
    sta.w $D908
    clc
    adc.b #$22
    sta.w $D905
    lda.b #$00
    sta.w $D90B
    sta.w $D90E
    clc
    adc.b #$1E
    sta.w $D911
CheckPinnedLayersEnd:
.ENDS

; Reset the streaming cursors. Horizontal extension subtracts
; 12 pixels from the origin and primary anchor.
.BANK 0 SLOT 0
.ORG $A2F0
.SECTION "InitializeLayerCursors" FORCE
InitializeLayerCursors:
    lda.b #$00
    sta.w $D912
    sta.w $D913
    sta.w $D938
    sta.w $D914
    sta.w $D91B
    sta.w $D91C
    sta.w $D91D
    lda.b #$02
    sta.w $D915
    sta.w $D916
    sta.w $D939
    sta.w $D917
    lda.b #$00
    sta.w $D91E
    sta.w $D91F
    sta.w $D920
    lda.b #$00
    sta.w $D918
    sta.w $D919
    sta.w $D91A
    lda.b #$1E
    sta.w $D921
    sta.w $D922
    sta.w $D923
    lda.w wMapOptions
    bit.b #$10
    beq AdjustSmallMapAnchor
OffsetWideMap:
    rep #$20
    lda.w #$FFF4
    sta.w wScrollPositions
    sta.w wScrollPositions+$4
    sta.w wScrollPositions+$E
    lda.w wWindowAnchorX
    sec
    sbc.w #$000C
    sta.w wWindowAnchorX
    sep #$20
    jmp.w EndCameraSetup
InitializeLayerCursorsEnd:
.ENDS

; For small non-wrapping maps set the layer offsets to 1F8 and
; move both anchors back eight pixels.
.BANK 0 SLOT 0
.ORG $A35A
.SECTION "AdjustSmallMapAnchor" FORCE
AdjustSmallMapAnchor:
    rep #$20
    lda.w wPlaneCells
    cmp.w #$0800
    bne EndCameraSetup
    sep #$20
    lda.w wWrapEdges
    bne EndCameraSetup
    rep #$20
    lda.w #$01F8
    sta.w wScrollPositions
    sta.w wScrollPositions+$2
    sta.w wScrollPositions+$4
    sta.w wScrollPositions+$6
    sta.w wScrollPositions+$A
    sta.w wScrollPositions+$C
    sta.w wScrollPositions+$E
    sta.w $D94F
    lda.w wWindowAnchorX
    sec
    sbc.w #$0008
    sta.w wWindowAnchorX
    lda.w wWindowAnchorY
    sec
    sbc.w #$0008
    sta.w wWindowAnchorY
EndCameraSetup:
    sep #$20
    rts
AdjustSmallMapAnchorEnd:
.ENDS
