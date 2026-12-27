; 17/58 removes the command before the FF window effect.
.BANK 0 SLOT 0
.ORG $B1C5
.SECTION "QueueWindowSweep" FORCE
QueueWindowSweep:
    ply
    jsr.w RemoveActionAtY
    jsl.l WipeFieldEdge
    rts
QueueWindowSweepEnd:
.ENDS

; 17/57 initializes a one-step cycle and both signed deltas.
.BANK 0 SLOT 0
.ORG $B1CE
.SECTION "StartLayerDrift" FORCE
StartLayerDrift:
    ply
    jsr.w RemoveActionAtY
    lda.b #$01
    sta.w wScrollCycle
    rep #$20
    lda.w #$0008
    sta.w wScrollSecondaryY
    lda.w #$0808
    sta.w wScrollSecondaryX
    lda.w #$FFFF
    sta.w $D982
    lda.w #$0001
    sta.w $D986
    sep #$20
    rts
StartLayerDriftEnd:
.ENDS

; Far branch helper for the first actor script action.
.BANK 0 SLOT 0
.ORG $B1F4
.SECTION "JumpToRestoreHeight" FORCE
JumpToRestoreHeight:
    jmp.w SetFreeActorScriptAt91
JumpToRestoreHeightEnd:
.ENDS

; 17/1F. Resolve EF00. For selected movement tasks first
; add the FF:67A0 phase correction. Align both axes,
; load the F8 script selected by EF01 and clear flag 80.
.BANK 0 SLOT 0
.ORG $B1F7
.SECTION "SetFreeActorScript" FORCE
SetFreeActorScript:
    jsr.w ResolveFieldActor
    cpx.w #$FFFF
    beq SetFreeActorScriptAt6A
    lda.w wObjectTask,x
    cmp.b #$0F
    beq JumpToRestoreHeight
    cmp.b #$11
    beq JumpToRestoreHeight
    cmp.b #$12
    beq SetFreeActorScriptAt91
    cmp.b #$1D
    beq SetFreeActorScriptAt91
    cmp.b #$1E
    beq SetFreeActorScriptAt91
    cmp.b #$2E
    beq SetFreeActorScriptAt91
    lda.w wObjectX,x
    and.b #$07
    bne SetFreeActorScriptAt6D
    lda.w wObjectY,x
    and.b #$07
    bne SetFreeActorScriptAt6D
SetFreeActorScriptLoop31:
    rep #$20
    lda.w wObjectSequence,x
    and.w #$F000
    ora.w wFieldScratchArg
    sta.w wObjectSequence,x
    and.w #$0FFF
    asl a
    phx
    tax
    lda.l $F80000,x
    plx
    sta.w wObjectScript,x
    lda.w #$0000
    sta.w wObjectCursor,x
    sep #$20
    lda.b #$01
    sta.w wObjectInput,x
    lda.b #$01
    sta.w wObjectMode,x
    jsr.w LoadActorTerrain
    lda.w wFieldObjects,x
    and.b #$7F
    sta.w wFieldObjects,x
SetFreeActorScriptAt6A:
    jmp.w RemoveFieldAction
SetFreeActorScriptAt6D:
    rep #$20
    lda.w wObjectX,x
SetFreeActorScriptLoop72:
    bit.w #$0007
    beq SetFreeActorScriptAt80
    clc
    adc.w wObjectDeltaX,x
    sta.w wObjectX,x
    bra SetFreeActorScriptLoop72
SetFreeActorScriptAt80:
    lda.w wObjectY,x
SetFreeActorScriptLoop83:
    bit.w #$0007
    beq SetFreeActorScriptLoop31
    clc
    adc.w wObjectDeltaY,x
    sta.w wObjectY,x
    bra SetFreeActorScriptLoop83
SetFreeActorScriptAt91:
    lda.w wObjectPhase,x
    rep #$20
    and.w #$00FF
    asl a
    phx
    tax
    lda.l ArcHeight,x
    plx
    clc
    adc.w wObjectY,x
    sta.w wObjectY,x
    sep #$20
    bra SetFreeActorScriptAt6D
SetFreeActorScriptEnd:
.ENDS

; X is a slot offset. Read the underlying cell at pixel
; coordinates divided by eight and copy four result bytes.
.BANK 0 SLOT 0
.ORG $B2A3
.SECTION "LoadActorTerrain" FORCE
LoadActorTerrain:
    rep #$20
    lda.w wObjectX,x
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileX
    rep #$20
    lda.w wObjectY,x
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileY
    phx
    jsr.w ReadTerrainCell
    plx
    rep #$20
    lda.w wTerrain
    sta.w wObjectTerrain,x
    lda.w wTerrainFlags
    sta.w wObjectSlope,x
    sep #$20
    rts
LoadActorTerrainEnd:
.ENDS

; Far branch helper for the second actor script action.
.BANK 0 SLOT 0
.ORG $B2D1
.SECTION "JumpToLockedHeight" FORCE
JumpToLockedHeight:
    jmp.w SetLockedActorScriptAt91
JumpToLockedHeightEnd:
.ENDS

; 17/20. Same alignment and script setup, setting flag 80.
; Both paths retire the action when no slot is found.
.BANK 0 SLOT 0
.ORG $B2D4
.SECTION "SetLockedActorScript" FORCE
SetLockedActorScript:
    jsr.w ResolveFieldActor
    cpx.w #$FFFF
    beq SetLockedActorScriptAt6A
    lda.w wObjectTask,x
    cmp.b #$0F
    beq JumpToLockedHeight
    cmp.b #$11
    beq JumpToLockedHeight
    cmp.b #$12
    beq SetLockedActorScriptAt91
    cmp.b #$1D
    beq SetLockedActorScriptAt91
    cmp.b #$1E
    beq SetLockedActorScriptAt91
    cmp.b #$2E
    beq SetLockedActorScriptAt91
    lda.w wObjectX,x
    and.b #$07
    bne SetLockedActorScriptAt6D
    lda.w wObjectY,x
    and.b #$07
    bne SetLockedActorScriptAt6D
SetLockedActorScriptLoop31:
    rep #$20
    lda.w wObjectSequence,x
    and.w #$F000
    ora.w wFieldScratchArg
    sta.w wObjectSequence,x
    and.w #$0FFF
    asl a
    phx
    tax
    lda.l $F80000,x
    plx
    sta.w wObjectScript,x
    lda.w #$0000
    sta.w wObjectCursor,x
    sep #$20
    lda.b #$01
    sta.w wObjectInput,x
    lda.b #$01
    sta.w wObjectMode,x
    jsr.w LoadActorTerrain
    lda.w wFieldObjects,x
    ora.b #$80
    sta.w wFieldObjects,x
SetLockedActorScriptAt6A:
    jmp.w RemoveFieldAction
SetLockedActorScriptAt6D:
    rep #$20
    lda.w wObjectX,x
SetLockedActorScriptLoop72:
    bit.w #$0007
    beq SetLockedActorScriptAt80
    clc
    adc.w wObjectDeltaX,x
    sta.w wObjectX,x
    bra SetLockedActorScriptLoop72
SetLockedActorScriptAt80:
    lda.w wObjectY,x
SetLockedActorScriptLoop83:
    bit.w #$0007
    beq SetLockedActorScriptLoop31
    clc
    adc.w wObjectDeltaY,x
    sta.w wObjectY,x
    bra SetLockedActorScriptLoop83
SetLockedActorScriptAt91:
    lda.w wObjectPhase,x
    rep #$20
    and.w #$00FF
    asl a
    phx
    tax
    lda.l ArcHeight,x
    plx
    clc
    adc.w wObjectY,x
    sta.w wObjectY,x
    sep #$20
    bra SetLockedActorScriptAt6D
SetLockedActorScriptEnd:
.ENDS

; 17/24. Store the metadata slot, start lead movement and
; set state 1 and event variable FE.
.BANK 0 SLOT 0
.ORG $B380
.SECTION "BeginTakeoverOne" FORCE
BeginTakeoverOne:
    phy
    lda.w wActionMetadata,y
    sta.w wMoveTargetSlot
    lda.w wFieldObjects
    ora.b #$18
    sta.w wFieldObjects
    ldy.w #$0000
    jsr.w EraseFootprint
    lda.w wMoveTargetSlot
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tay
    sep #$20
    jsr.w ChooseTakeoverTask
    inc.w wActionBusy
    lda.b #$01
    sta.w wMoveMode
    lda.b #$FE
    sta.b $8D
    lda.b #$01
    jsr.w WriteEventFlag
    ply
    jmp.w RemoveFieldAction
BeginTakeoverOneEnd:
.ENDS

; 17/25. As above, with state and FE both set to 2.
.BANK 0 SLOT 0
.ORG $B3BB
.SECTION "BeginTakeoverTwo" FORCE
BeginTakeoverTwo:
    phy
    lda.w wActionMetadata,y
    sta.w wMoveTargetSlot
    lda.w wFieldObjects
    ora.b #$18
    sta.w wFieldObjects
    ldy.w #$0000
    jsr.w EraseFootprint
    lda.w wMoveTargetSlot
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tay
    sep #$20
    jsr.w ChooseTakeoverTask
    inc.w wActionBusy
    lda.b #$02
    sta.w wMoveMode
    lda.b #$FE
    sta.b $8D
    lda.b #$02
    jsr.w WriteEventFlag
    ply
    jmp.w RemoveFieldAction
BeginTakeoverTwoEnd:
.ENDS

; Wait for scrolling to stop. Deactivate the target, move
; its facing, script, timing, shape and graphic ID to the lead
; and rebuild the sprite.
.BANK 0 SLOT 0
.ORG $B3F6
.SECTION "FinishActorTakeover" FORCE
FinishActorTakeover:
    lda.w wLayerYMasks
    ora.w wLayerXMasks
    ora.w wPanYMask
    ora.w wPanXMask
    beq FinishActorTakeoverAt1A
    stz.w wObjectMode
    stz.w wObjectTask
    lda.b #$01
    sta.w wObjectInput
    rts
FinishActorTakeoverAt1A:
    stz.w wObjectTask
    lda.w wFieldObjects
    eor.b #$18
    sta.w wFieldObjects
    stz.w wActionBusy
    stz.w wMoveMode
    lda.w wMoveTargetSlot
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tay
    sep #$20
    lda.w wObjectLayer,y
    and.b #$F1
    sta.w wObjectLayer
    stz.w wObjectAnim
    lda.b #$00
    sta.w wFieldObjects,y
    lda.w wObjectFacing,y
    sta.w wObjectFacing
    rep #$20
    lda.w wObjectScript,y
    sta.w wObjectScript
    stz.w wObjectCursor
    lda.w #$8001
    sta.w wObjectSequence
    sep #$20
    phy
    ldy.w #$0000
    lda.b #$02
    sta.w wObjectSpeeds
    jsr.w SetObjectPace
    ply
    lda.w wObjectStepWidth
    sta.w wObjectRepeat
    lda.w wObjectInterval,y
    sta.w wObjectInterval
    sta.w wObjectTimer
    lda.w wObjectFlags,y
    sta.w wObjectFlags
    lda.w wShapeColumns,y
    sta.w wShapeColumns
    lda.w wShapeRows,y
    sta.w wShapeRows
    lda.w wShapeShift,y
    sta.w wShapeShift
    rep #$20
    lda.w wShapeOffset,y
    sta.w wShapeOffset
    lda.w wShapePlaneIndex,y
    sta.w wShapePlaneIndex
    sep #$20
    lda.b #$01
    sta.w wObjectMode
    stz.w wObjectTask
    lda.w wObjectKind,y
    sta.w wObjectKind
    ldy.w #$0000
    jsr.w LoadActorGraphics
    rts
FinishActorTakeoverEnd:
.ENDS

; Select task 13 or a direction-specific form of task 0C
; from relative horizontal location and lead facing.
.BANK 0 SLOT 0
.ORG $B4B1
.SECTION "ChooseTakeoverTask" FORCE
ChooseTakeoverTask:
    lda.b #$13
    sta.w wArrivalTask
    lda.w wObjectFacing
    and.b #$02
    lsr a
    inc a
    sta.w wArrivalArgument
    cmp.b #$01
    bne ChooseTakeoverTaskAt59
    lda.w wObjectX,y
    cmp.w wObjectX
    beq ChooseTakeoverTaskAt59
    bcs ChooseTakeoverTaskAt3C
    lda.w wObjectFacing
    and.b #$03
    beq ChooseTakeoverTaskAt30
    lda.b #$0C
    sta.w wArrivalTask
    lda.b #$41
    sta.w wArrivalArgument
    bra ChooseTakeoverTaskAt59
ChooseTakeoverTaskAt30:
    lda.b #$0C
    sta.w wArrivalTask
    lda.b #$01
    sta.w wArrivalArgument
    bra ChooseTakeoverTaskAt59
ChooseTakeoverTaskAt3C:
    lda.w wObjectFacing
    and.b #$03
    beq ChooseTakeoverTaskAt4F
    lda.b #$0C
    sta.w wArrivalTask
    lda.b #$81
    sta.w wArrivalArgument
    bra ChooseTakeoverTaskAt59
ChooseTakeoverTaskAt4F:
    lda.b #$0C
    sta.w wArrivalTask
    lda.b #$C1
    sta.w wArrivalArgument
ChooseTakeoverTaskAt59:
    jsr.w StartLeadTask
    rts
ChooseTakeoverTaskEnd:
.ENDS

; From the facing cell test. Record the location, swap with
; F313..F316 when FE was one and restore the party graphic.
; Reset FE and use movement state 3 while returning.
.BANK 0 SLOT 0
.ORG $B50E
.SECTION "LeaveAlternateActor" FORCE
LeaveAlternateActor:
    lda.w wFieldObjects
    ora.b #$18
    sta.w wFieldObjects
    lda.b #$13
    sta.w wArrivalTask
    lda.w wObjectFacing
    and.b #$02
    lsr a
    inc a
    sta.w wArrivalArgument
    jsr.w StartLeadTask
    inc.w wActionBusy
    lda.b #$03
    sta.w wMoveMode
    rep #$20
    lda.w wFieldMap
    sta.w wMapSavedNumber
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    sta.w wMapSavedPosition
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w $D8F7
    lda.w wObjectFacing
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.w $D8F9
    sta.w $D8F9
    jsr.w FindSavedActorSlot
    lda.b #$FE
    jsr.w ReadEventFlag
    dec a
    bne LeaveAlternateActorAt70
    rep #$20
    lda.w #$2417
    sta.w wObjectEvent,y
    lda.w wMoveReturnTile
    sta.w wMapSavedPosition
    lda.w wMoveReturnMap
    sta.w wMapSavedNumber
    sep #$20
    bra LeaveAlternateActorAt80
LeaveAlternateActorAt70:
    rep #$20
    lda.w wMapSavedPosition
    sta.w wMoveReturnTile
    lda.w wMapSavedNumber
    sta.w wMoveReturnMap
    sep #$20
LeaveAlternateActorAt80:
    lda.b #$FE
    sta.b $8D
    lda.b #$00
    jsr.w WriteEventFlag
    lda.b #$00
    sta.w wObjectAnim
    rep #$20
    lda.w #$2000
    sta.w wObjectOamFlags
    sep #$20
    ldy.w #$0000
    lda.b #$01
    jsr.w SetObjectPace
    rep #$20
    lda.w #$8000
    sta.w wObjectSequence
    and.w #$0FFF
    asl a
    phx
    tax
    lda.l $F80000,x
    plx
    sta.w wObjectScript
    stz.w wObjectCursor
    sep #$20
    lda.b #$00
    sta.w wObjectFlags
    ldy.w #$0000
    lda.w $F001
    sta.w wObjectKind
    jsr.w LoadActorGraphics
    lda.b #$07
    sta.w wObjectTimer
    stz.w wObjectAnim
    lda.b #$04
    sta.w wObjectFrames
    lda.w wObjectStepWidth
    sta.w wObjectRepeat
    lda.w wObjectPace
    sta.w wObjectSpeeds
    lda.w wObjectInterval
    sta.w wObjectTimer
    ldy.w #$0000
    jsr.w TestActorTerrain
    lda.w wObjectFlags
    and.b #$0F
    sta.w wObjectFlags
    lda.w wTerrain
    and.b #$C0
    beq LeaveAlternateActorAt102
    eor.b #$C0
LeaveAlternateActorAt102:
    sta.b $90
    lda.w wObjectFlags
    ora.b $90
    sta.w wObjectFlags
    and.b #$C0
    beq LeaveAlternateActorAt11E
    bit.b #$80
    beq LeaveAlternateActorAt11E
    lda.w wObjectLayer
    ora.b #$10
    sta.w wObjectLayer
    bra LeaveAlternateActorAt126
LeaveAlternateActorAt11E:
    lda.w wObjectLayer
    and.b #$EF
    sta.w wObjectLayer
LeaveAlternateActorAt126:
    rts
LeaveAlternateActorEnd:
.ENDS

; Wait for scrolling, clear busy and recalculate the lead
; footprint and terrain flags.
.BANK 0 SLOT 0
.ORG $B635
.SECTION "FinishAlternateExit" FORCE
FinishAlternateExit:
    lda.w wLayerYMasks
    ora.w wLayerXMasks
    ora.w wPanYMask
    ora.w wPanXMask
    beq FinishAlternateExitAt1A
    stz.w wObjectMode
    stz.w wObjectTask
    lda.b #$01
    sta.w wObjectInput
    rts
FinishAlternateExitAt1A:
    stz.w wObjectTask
    lda.w wFieldObjects
    eor.b #$18
    sta.w wFieldObjects
    stz.w wActionBusy
    stz.w wMoveMode
    rep #$20
    lda.w wObjectX
    sta.b $99
    lda.w wObjectY
    sta.b $9C
    sep #$20
    ldy.w #$0000
    jsr.w TestProposedFootprint
    lda.b $9C
    sta.w wShapeShift
    lda.b $9F
    sta.w wShapeColumns
    lda.b $A0
    sta.w wShapeRows
    rep #$20
    lda.b $A2
    sta.w wShapeOffset
    lda.b $A5
    sta.w wShapePlaneIndex
    sep #$20
    lda.w wTerrain
    jsr.w StampFootprint
    rts
FinishAlternateExitEnd:
.ENDS

; Shared exit even when the requested actor is missing.
.BANK 0 SLOT 0
.ORG $B698
.SECTION "RetireGraphicAction" FORCE
RetireGraphicAction:
    jmp.w RemoveFieldAction
RetireGraphicActionEnd:
.ENDS

; 17/21. Select the graphic by EF01 after clearing layer
; bits and marking the actor dirty.
.BANK 0 SLOT 0
.ORG $B69B
.SECTION "SetActorGraphic" FORCE
SetActorGraphic:
    jsr.w ResolveFieldActor
    cpx.w #$FFFF
    beq RetireGraphicAction
    phy
    txy
    lda.w wObjectLayer,y
    and.b #$F1
    sta.w wObjectLayer,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    lda.w wFieldScratchArg
    sta.w wObjectKind,y
    jsr.w LoadActorGraphics
    ply
    bra RetireGraphicAction
SetActorGraphicEnd:
.ENDS
