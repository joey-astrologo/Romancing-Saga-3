; Continue BeginScrollUpdate. Freeze holds the camera masks, not the
; pattern deltas. Wrap the map anchor separately from the PPU offset.
; Crossing bit 3 requires a new tile column.
.BANK 0 SLOT 0
.ORG $872A
.SECTION "AdvanceFieldScrollX" FORCE
AdvanceFieldScrollX:
    rep #$20
    lda.b dpFrameFreeze
    bne ApplyMainScrollX
    lsr.w wPanXMask
    bcc ApplyMainScrollX
    lda.w wPanXDelta
    clc
    adc.b dpNewPlaneIndex
    sta.b dpNewPlaneIndex
ApplyMainScrollX:
    lda.b dpNewPlaneIndex
    beq AdvanceFieldScrollY
    lda.w wScrollPositions
    clc
    adc.b dpNewPlaneIndex
    sta.w wScrollPositions
    lda.w wWindowAnchorX
    sta.b dpEventArgument
    clc
    adc.b dpNewPlaneIndex
    cmp.w wMapWidthPx
    bcc SaveHorizontalAnchor
    bmi WrapWestAnchor
    sec
    sbc.w wMapWidthPx
    bra SaveHorizontalAnchor
WrapWestAnchor:
    clc
    adc.w wMapWidthPx
SaveHorizontalAnchor:
    sta.w wWindowAnchorX
    sep #$20
    eor.b dpEventArgument
    bit.b #$08
    beq AdvanceFieldScrollY
    lda.b $A6
    bne EnterWestColumn
    jsr.w ShiftPrimaryEast
    bra AdvanceFieldScrollY
EnterWestColumn:
    jsr.w ShiftPrimaryWest
    bra AdvanceFieldScrollY
AdvanceFieldScrollXEnd:
.ENDS

; Vertical motion refreshes a row when the new anchor is divisible
; by eight. The sign of the delta selects the entering edge.
.BANK 0 SLOT 0
.ORG $877C
.SECTION "AdvanceFieldScrollY" FORCE
AdvanceFieldScrollY:
    rep #$20
    lda.b dpFrameFreeze
    bne ApplyMainScrollY
    lsr.w wPanYMask
    bcc ApplyMainScrollY
    lda.b dpScrollStepY
    clc
    adc.w wPanYDelta
    sta.b dpScrollStepY
ApplyMainScrollY:
    lda.b dpScrollStepY
    beq CheckSecondaryScroll
    lda.w wScrollPositions+$2
    clc
    adc.b dpScrollStepY
    sta.w wScrollPositions+$2
    lda.w wWindowAnchorY
    clc
    adc.b dpScrollStepY
    cmp.w wMapHeightPx
    bcc SaveVerticalAnchor
    bmi WrapNorthAnchor
    sec
    sbc.w wMapHeightPx
    bra SaveVerticalAnchor
WrapNorthAnchor:
    clc
    adc.w wMapHeightPx
SaveVerticalAnchor:
    sta.w wWindowAnchorY
    sep #$20
    and.b #$07
    bne CheckSecondaryScroll
    lda.b $A9
    bne EnterNorthRow
    jsr.w ShiftPrimarySouth
    bra CheckSecondaryScroll
EnterNorthRow:
    jsr.w ShiftPrimaryNorth
    bra CheckSecondaryScroll
AdvanceFieldScrollYEnd:
.ENDS

; Layer two must be present and enabled by the style high byte.
; Consume one horizontal and one vertical mask bit if unfrozen.
.BANK 0 SLOT 0
.ORG $87CA
.SECTION "CheckSecondaryScroll" FORCE
CheckSecondaryScroll:
    sep #$20
    lda.w wMapLayout
    and.b #$40
    beq SkipSecondaryScroll
    lda.w wCameraStyle+1
    and.b #$80
    beq ReadSecondaryScroll
SkipSecondaryScroll:
    jmp.w CheckFinalScroll
ReadSecondaryScroll:
    rep #$20
    stz.b dpNewPlaneIndex
    lda.b dpFrameFreeze
    bne ReadSecondaryY
    lsr.w wLayerXMasks
    bcc ReadSecondaryY
    lda.w wLayerXDeltas
    sta.b dpNewPlaneIndex
ReadSecondaryY:
    stz.b dpScrollStepY
    lda.b dpFrameFreeze
    bne SecondaryMasksReady
    lsr.w wLayerYMasks
    bcc SecondaryMasksReady
    lda.w wLayerYDeltas
    sta.b dpScrollStepY
SecondaryMasksReady:
    sep #$20
CheckSecondaryScrollEnd:
.ENDS

; Rotate two repeating bit masks and add their signed steps.
.BANK 0 SLOT 0
.ORG $8801
.SECTION "AddSecondaryScrollCycle" FORCE
AddSecondaryScrollCycle:
    lda.w wScrollCycle
    beq AdvanceSecondaryY
    rep #$20
    lsr.w wScrollSecondaryX
    bcc RotateSecondaryY
    lda.w #$8000
    tsb.w wScrollSecondaryX
    lda.b dpNewPlaneIndex
    clc
    adc.w wScrollSecondaryX+2
    sta.b dpNewPlaneIndex
RotateSecondaryY:
    lsr.w wScrollSecondaryY
    bcc AdvanceSecondaryY
    lda.w #$8000
    tsb.w wScrollSecondaryY
    lda.b dpScrollStepY
    clc
    adc.w wScrollSecondaryY+2
    sta.b dpScrollStepY
AddSecondaryScrollCycleEnd:
.ENDS

; Detect row crossings from the previous offset and the signed step.
.BANK 0 SLOT 0
.ORG $882E
.SECTION "AdvanceSecondaryY" FORCE
AdvanceSecondaryY:
    sep #$20
    lda.b dpScrollStepY
    beq AdvanceSplitLayers
    rep #$20
    lda.w wScrollPositions+$A
    pha
    clc
    adc.b dpScrollStepY
    sta.w wScrollPositions+$A
    pla
    sep #$20
    and.b #$07
    beq AdvanceSplitLayers
    clc
    adc.b dpScrollStepY
    beq QueueSecondaryRow
    cmp.b #$08
    bcc AdvanceSplitLayers
QueueSecondaryRow:
    lda.b $A9
    bne EnterSecondaryNorth
    jsr.w ShiftSecondarySouth
    bra AdvanceSplitLayers
EnterSecondaryNorth:
    jsr.w ShiftSecondaryNorth
AdvanceSecondaryYEnd:
.ENDS

; Optional split positions have independent horizontal countdowns.
.BANK 0 SLOT 0
.ORG $885C
.SECTION "AdvanceSplitLayers" FORCE
AdvanceSplitLayers:
    lda.b dpScrollSplitRow
    beq TestExtraHorizontal
    rep #$20
    lda.b dpFrameFreeze
    bne TestExtraHorizontal
    lsr.w wLayerXMasks+2
    bcc TestExtraHorizontal
    lda.w wScrollPositions+$6
    clc
    adc.w wLayerXDeltas+2
    sta.w wScrollPositions+$6
TestExtraHorizontal:
    sep #$20
    lda.w wReservedSpriteMode
    beq AdvanceSecondaryX
    rep #$20
    lda.b dpFrameFreeze
    bne AdvanceSecondaryX
    lsr.w wLayerXMasks+4
    bcc AdvanceSecondaryX
    lda.w wScrollPositions+$8
    clc
    adc.w wLayerXDeltas+4
    sta.w wScrollPositions+$8
    sep #$20
AdvanceSplitLayersEnd:
.ENDS

; Detect an entering column using the previous low three bits.
.BANK 0 SLOT 0
.ORG $8893
.SECTION "AdvanceSecondaryX" FORCE
AdvanceSecondaryX:
    lda.b dpNewPlaneIndex
    beq AdvanceSplitY
    rep #$20
    lda.w wScrollPositions+$4
    pha
    clc
    adc.b dpNewPlaneIndex
    sta.w wScrollPositions+$4
    pla
    sep #$20
    and.b #$07
    beq AdvanceSplitY
    clc
    adc.b dpNewPlaneIndex
    beq QueueSecondaryColumn
    cmp.b #$08
    bcc AdvanceSplitY
QueueSecondaryColumn:
    lda.b $A6
    bne EnterSecondaryWest
    jsr.w ShiftSecondaryEast
    bra AdvanceSplitY
EnterSecondaryWest:
    jsr.w ShiftSecondaryWest
AdvanceSecondaryXEnd:
.ENDS

; Advance the optional vertical split only while unfrozen.
.BANK 0 SLOT 0
.ORG $88BF
.SECTION "AdvanceSplitY" FORCE
AdvanceSplitY:
    lda.b dpScrollSplitRow
    beq FinishSecondaryScroll
    rep #$20
    lda.b dpFrameFreeze
    bne FinishSecondaryScroll
    lsr.w wLayerYMasks+2
    bcc FinishSecondaryScroll
    lda.w wScrollPositions+$C
    clc
    adc.w wLayerYDeltas+2
    sta.w wScrollPositions+$C
FinishSecondaryScroll:
    sep #$20
AdvanceSplitYEnd:
.ENDS

; BG3 can move independently of player motion. Style bit 7
; suppresses the camera contribution but allows periodic stepping.
.BANK 0 SLOT 0
.ORG $88DA
.SECTION "CheckFinalScroll" FORCE
CheckFinalScroll:
    lda.w wBg3ScrollPending
    bne ReadFinalScroll
    rts
ReadFinalScroll:
    rep #$20
    stz.b dpNewPlaneIndex
    stz.b dpScrollStepY
    sep #$20
    lda.w wCameraStyle
    and.b #$80
    bne AddFinalScrollCycle
    rep #$20
    lda.b dpFrameFreeze
    bne ReadFinalY
    lsr.w wFinalXMask
    bcc ReadFinalY
    lda.w wFinalXDelta
    sta.b dpNewPlaneIndex
ReadFinalY:
    lda.b dpFrameFreeze
    bne AddFinalScrollCycle
    lsr.w wFinalYMask
    bcc AddFinalScrollCycle
    lda.w wFinalYDelta
    sta.b dpScrollStepY
CheckFinalScrollEnd:
.ENDS

; Add the periodic offsets for the third layer.
.BANK 0 SLOT 0
.ORG $890D
.SECTION "AddFinalScrollCycle" FORCE
AddFinalScrollCycle:
    sep #$20
    lda.w wScrollCycle
    beq AdvanceFinalY
    rep #$20
    lsr.w wScrollFinalX
    bcc RotateFinalY
    lda.w #$8000
    tsb.w wScrollFinalX
    lda.b dpNewPlaneIndex
    clc
    adc.w wScrollFinalX+2
    sta.b dpNewPlaneIndex
RotateFinalY:
    lsr.w wScrollFinalY
    bcc AdvanceFinalY
    lda.w #$8000
    tsb.w wScrollFinalY
    lda.b dpScrollStepY
    clc
    adc.w wScrollFinalY+2
    sta.b dpScrollStepY
AddFinalScrollCycleEnd:
.ENDS

; Update BG3 Y and request the entering row on a boundary.
.BANK 0 SLOT 0
.ORG $893C
.SECTION "AdvanceFinalY" FORCE
AdvanceFinalY:
    sep #$20
    lda.b dpScrollStepY
    beq AdvanceFinalX
    rep #$20
    lda.w $D94F
    pha
    clc
    adc.b dpScrollStepY
    sta.w $D94F
    pla
    sep #$20
    and.b #$07
    clc
    adc.b dpScrollStepY
    beq QueueFinalRow
    cmp.b #$08
    bcc AdvanceFinalX
QueueFinalRow:
    lda.b $A9
    bne EnterFinalNorth
    jsr.w ShiftThirdSouth
    bra AdvanceFinalX
EnterFinalNorth:
    jsr.w ShiftThirdNorth
AdvanceFinalYEnd:
.ENDS

; Update BG3 X and request the entering column on a boundary.
.BANK 0 SLOT 0
.ORG $8968
.SECTION "AdvanceFinalX" FORCE
AdvanceFinalX:
    lda.b dpNewPlaneIndex
    beq EndFinalScroll
    rep #$20
    lda.w wScrollPositions+$E
    pha
    clc
    adc.b dpNewPlaneIndex
    sta.w wScrollPositions+$E
    pla
    sep #$20
    and.b #$07
    clc
    adc.b dpNewPlaneIndex
    beq QueueFinalColumn
    cmp.b #$08
    bcc EndFinalScroll
QueueFinalColumn:
    lda.b $A6
    bne EnterFinalWest
    jsr.w ShiftThirdEast
    bra EndFinalScroll
EnterFinalWest:
    jsr.w ShiftThirdWest
EndFinalScroll:
    rts
AdvanceFinalXEnd:
.ENDS
