; Clear layer bits 1..3, refresh the kind and immediately dispatch.
.BANK 0 SLOT 0
.ORG $6334
.SECTION "ChangeActorKind" FORCE
ChangeActorKind:
    lda.w wObjectLayer,y
    and.b #$F1
    sta.w wObjectLayer,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    jsr.w ReadActorParameter
    sta.w wObjectKind,y
    jsr.w LoadActorGraphics
    jmp.w FetchActorTask
ChangeActorKindEnd:
.ENDS

; Merge script number with high flags. Use its low 12 bits to
; index F8:0000 words, clear cursor and fetch without yielding.
.BANK 0 SLOT 0
.ORG $6350
.SECTION "SwitchActorScript" FORCE
SwitchActorScript:
    jsr.w AdvanceActorThree
    rep #$20
    lda.w wObjectSequence,y
    and.w #$F000
    ora [dpActorInstruction]
    sta.w wObjectSequence,y
    and.w #$0FFF
    asl a
    tax
    lda.l $F80000,x
    sta.w wObjectScript,y
    lda.w #$0000
    sta.w wObjectCursor,y
    sep #$20
    jmp.w FetchActorTask
SwitchActorScriptEnd:
.ENDS

; Set explicit animation frame and special facing 4.
.BANK 0 SLOT 0
.ORG $6377
.SECTION "SetActorPose" FORCE
SetActorPose:
    jsr.w ReadActorParameter
    sta.w wObjectAnim,y
    lda.b #$04
    sta.w wObjectFacing,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    lda.b #$01
    sta.w wObjectMode,y
    rts
SetActorPoseEnd:
.ENDS

; Reset facing and frame. Use a random 14..32 delay.
.BANK 0 SLOT 0
.ORG $6390
.SECTION "StartRandomPose" FORCE
StartRandomPose:
    jsr.w SkipActorOpcode
    lda.b #$00
    sta.w wObjectAnim,y
    lda.b #$00
    sta.w wObjectFacing,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    lda.b #$32
    sta.b dpRangeHigh
    lda.b #$14
    sta.b dpRangeLow
    jsr.w RandomRange
    sta.w wObjectInput,y
    rts
StartRandomPoseEnd:
.ENDS

; Set facing to 5..8, derive heading and walk seven steps.
.BANK 0 SLOT 0
.ORG $63B4
.SECTION "StartSpecialWalk" FORCE
StartSpecialWalk:
    jsr.w SkipActorOpcode
    lda.b #$00
    sta.w wObjectAnim,y
    lda.w wObjectFacing,y
    cmp.b #$05
    bcc NormalizeSpecialFacing
    sec
    sbc.b #$05
NormalizeSpecialFacing:
    and.b #$03
    sta.w wObjectHeading,y
    clc
    adc.b #$05
    sta.w wObjectFacing,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    lda.b #$07
    sta.w wObjectInput,y
    lda.w wObjectFacing,y
    jsr.w RedirectActorHeading
    jmp.w StartFacingWalk
StartSpecialWalkEnd:
.ENDS

; Set facing to 5..8 and hold the first frame for eight ticks.
.BANK 0 SLOT 0
.ORG $63E7
.SECTION "StartSpecialPose" FORCE
StartSpecialPose:
    jsr.w SkipActorOpcode
    lda.b #$00
    sta.w wObjectAnim,y
    lda.w wObjectFacing,y
    and.b #$03
    clc
    adc.b #$05
    sta.w wObjectFacing,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    lda.b #$08
    sta.w wObjectInput,y
    rts
StartSpecialPoseEnd:
.ENDS

; Require a free actor, fewer than ten sprite slots in use,
; no split active and compatible terrain in both neighboring cells.
.BANK 0 SLOT 0
.ORG $6408
.SECTION "StartActorSplit" FORCE
StartActorSplit:
    jsr.w SkipActorOpcode
    jsr.w FindFreeActor
    cpx.w #$0800
    beq SkipActorSplit
    lda.w wSplitActive
    bne SkipActorSplit
    lda.w wSpriteSlotCount
    cmp.b #$0A
    bcs SkipActorSplit
    rep #$20
    lda.w wObjectX,y
    lsr a
    lsr a
    lsr a
    sep #$20
    dec a
    sta.b dpTileX
    rep #$20
    lda.w wObjectY,y
    lsr a
    lsr a
    lsr a
    sta.b dpTileY
    sep #$20
    jsr.w ReadTerrainCell
    lda.w wTerrain
    and.b #$C0
    cmp.b #$C0
    beq SkipActorSplit
    and.w wObjectFlags,y
    bne SkipActorSplit
    inc.b dpTileX
    inc.b dpTileX
    jsr.w ReadTerrainCell
    lda.w wTerrain
    and.b #$C0
    cmp.b #$C0
    beq SkipActorSplit
    and.w wObjectFlags,y
    bne SkipActorSplit
    inc.w wSplitActive
    lda.b #$00
    sta.w wObjectAnim,y
    lda.b #$04
    sta.w wObjectFacing,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    lda.b #$08
    sta.w wObjectInput,y
    rts
StartActorSplitEnd:
.ENDS

; Request a new task after failing preflight.
.BANK 0 SLOT 0
.ORG $6479
.SECTION "SkipActorSplit" FORCE
SkipActorSplit:
    lda.b #$01
    sta.w wObjectMode,y
    rts
SkipActorSplitEnd:
.ENDS

; Use high two bits for facing and low six for duration.
; Reload the animation timer unless actor bit 2 inhibits it.
.BANK 0 SLOT 0
.ORG $647F
.SECTION "StartTimedTurn" FORCE
StartTimedTurn:
    jsr.w ReadActorParameter
    and.b #$3F
    sta.w wObjectInput,y
    lda [dpActorInstruction]
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w wObjectFacing,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    lda.w wObjectFlags,y
    bit.b #$04
    bne EndTimedTurn
    lda.w wObjectInterval,y
    sta.w wObjectTimer,y
EndTimedTurn:
    rts
StartTimedTurnEnd:
.ENDS

; Normalize special facing first. Lookup order N,S,W,E to E,W,N,S.
.BANK 0 SLOT 0
.ORG $64A8
.SECTION "TurnActorRight" FORCE
TurnActorRight:
    jsr.w SkipActorOpcode
    lda.w wObjectFacing,y
    phx
    cmp.b #$05
    bcc IndexRightTurn
    sec
    sbc.b #$05
IndexRightTurn:
    rep #$20
    and.w #$0003
    tax
    sep #$20
    lda.l ActorTurnsRight,x
    plx
    sta.w wObjectFacing,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    lda.b #$01
    sta.w wObjectMode,y
    rts
TurnActorRightEnd:
.ENDS

; Turn counterclockwise with the inverse lookup.
.BANK 0 SLOT 0
.ORG $64D4
.SECTION "TurnActorLeft" FORCE
TurnActorLeft:
    jsr.w SkipActorOpcode
    lda.w wObjectFacing,y
    phx
    cmp.b #$05
    bcc IndexLeftTurn
    sec
    sbc.b #$05
IndexLeftTurn:
    rep #$20
    and.w #$0003
    tax
    sep #$20
    lda.l ActorTurnsLeft,x
    plx
    sta.w wObjectFacing,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    lda.b #$01
    sta.w wObjectMode,y
    rts
TurnActorLeftEnd:
.ENDS

; Request another task when actor lookup fails.
.BANK 0 SLOT 0
.ORG $6508
.SECTION "EndMissingFaceTarget" FORCE
EndMissingFaceTarget:
    lda.b #$01
    sta.w wObjectMode,y
    rts
EndMissingFaceTargetEnd:
.ENDS

; Borrow EF00 to resolve the target, restore it, then compare
; the actors in pixel space.
.BANK 0 SLOT 0
.ORG $650E
.SECTION "FaceActor" FORCE
FaceActor:
    lda.w wEventScratch
    pha
    jsr.w ReadActorParameter
    sta.w wEventScratch
    phy
    jsr.w ResolveFieldActor
    ply
    pla
    sta.w wEventScratch
    cpx.w #$FFFF
    beq EndMissingFaceTarget
    rep #$20
    lda.w wObjectX,x
    sta.b $90
    lda.w wObjectY,x
    sta.b $93
    bra FaceActorPoint
FaceActorEnd:
.ENDS

; Turn toward slot zero.
.BANK 0 SLOT 0
.ORG $6534
.SECTION "FaceLeader" FORCE
FaceLeader:
    jsr.w SkipActorOpcode
    rep #$20
    lda.w wObjectX
    sta.b $90
    lda.w wObjectY
    sta.b $93
    bra FaceActorPoint
FaceLeaderEnd:
.ENDS

; Convert the two operand bytes to pixel coordinates.
.BANK 0 SLOT 0
.ORG $6545
.SECTION "FaceCell" FORCE
FaceCell:
    jsr.w AdvanceActorThree
    rep #$20
    lda [dpActorInstruction]
    sta.b $90
    xba
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.b $93
    lda.b $90
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.b $90
FaceCellEnd:
.ENDS

; Compare absolute differences. Prefer vertical on ties and
; derive the sign from saved differences.
.BANK 0 SLOT 0
.ORG $6561
.SECTION "FaceActorPoint" FORCE
FaceActorPoint:
    lda.w wObjectX,y
    sec
    sbc.b $90
    sta.b dpTileX
    bcs SaveFaceDistanceX
    eor.w #$FFFF
    inc a
SaveFaceDistanceX:
    sta.b $90
    lda.w wObjectY,y
    sec
    sbc.b $93
    sta.b dpTileY
    bcs CompareFaceDistance
    eor.w #$FFFF
    inc a
CompareFaceDistance:
    cmp.b $90
    bcs FacePointVertical
    lda.b dpTileX
    bmi FacePointEast
    lda.w #$0002
    bra ApplyPointFacing
FacePointEast:
    lda.w #$0003
    bra ApplyPointFacing
FacePointVertical:
    lda.b dpTileY
    bmi FacePointSouth
    lda.w #$0000
    bra ApplyPointFacing
FacePointSouth:
    lda.w #$0001
    bra ApplyPointFacing
FaceActorPointEnd:
.ENDS

; Request redraw only for a changed direction.
.BANK 0 SLOT 0
.ORG $659F
.SECTION "ApplyPointFacing" FORCE
ApplyPointFacing:
    sep #$20
    cmp.w wObjectFacing,y
    beq FinishPointFacing
    sta.w wObjectFacing,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
FinishPointFacing:
    lda.b #$01
    sta.w wObjectMode,y
    rts
ApplyPointFacingEnd:
.ENDS

; Arm the proximity condition and immediately fetch again.
.BANK 0 SLOT 0
.ORG $65B7
.SECTION "SetActorRadius" FORCE
SetActorRadius:
    jsr.w ReadActorParameter
    sta.w wObjectRadius,y
    jmp.w FetchActorTask
SetActorRadiusEnd:
.ENDS

; Select the byte offset used by the proximity condition.
.BANK 0 SLOT 0
.ORG $65C0
.SECTION "SetActorBranch" FORCE
SetActorBranch:
    jsr.w ReadActorParameter
    sta.w wObjectBranch,y
    jmp.w FetchActorTask
SetActorBranchEnd:
.ENDS

; Release occupancy, record leader coordinates in the target
; table and move until coincident. Release the actor on arrival.
.BANK 0 SLOT 0
.ORG $65C9
.SECTION "MergeWithLeader" FORCE
MergeWithLeader:
    jsr.w SkipActorOpcode
    lda.w wFieldObjects,y
    ora.b #$18
    sta.w wFieldObjects,y
    lda.w wObjectSlope,y
    and.b #$C0
    sta.w wObjectSlope,y
    lda.b #$00
    sta.w wObjectRedirect,y
    jsr.w EraseFootprint
    lda.b #$FF
    sta.w wObjectInput,y
    lda.b dpLoopIndex
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.w wObjectX
    sta.b $93
    lda.w wObjectY
    sta.b dpMapDestination
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w $E1DB,x
    rep #$20
    lda.b $93
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wObjectTargets,x
    jsr.w AimAtPoint
    pha
    lda.w wObjectMode,y
    beq StartMergeStep
    jsr.w ReleaseActorPalette
    jsr.w EraseFootprint
    lda.b #$00
    sta.w wFieldObjects,y
    pla
    rts
StartMergeStep:
    pla
    jmp.w StartDirectedWalk
MergeWithLeaderEnd:
.ENDS

; Store a cell pair and pick a heading toward the target.
; An actor already there can retire the task immediately.
.BANK 0 SLOT 0
.ORG $662A
.SECTION "WalkToCell" FORCE
WalkToCell:
    jsr.w AdvanceActorThree
    lda.b #$FF
    sta.w wObjectInput,y
    lda.b dpLoopIndex
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda [dpActorInstruction]
    sta.w wObjectTargets,x
    sta.b $93
    and.w #$FF00
    xba
    asl a
    asl a
    asl a
    sta.b dpMapDestination
    lda.b $93
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.b $93
    sep #$20
    jsr.w AimAtPoint
    pha
    lda.w wObjectMode,y
    beq StartCellWalk
    pla
    rts
StartCellWalk:
    pla
    jmp.w StartDirectedWalk
WalkToCellEnd:
.ENDS

; Use the direction returned by the pursuit roll.
.BANK 0 SLOT 0
.ORG $6666
.SECTION "PursueLeader" FORCE
PursueLeader:
    jsr.w ReadActorParameter
    sta.w wObjectInput,y
    jsr.w AimTowardLeader
    jmp.w StartDirectedWalk
PursueLeaderEnd:
.ENDS

; Invert the selected direction.
.BANK 0 SLOT 0
.ORG $6672
.SECTION "EvadeLeader" FORCE
EvadeLeader:
    jsr.w ReadActorParameter
    sta.w wObjectInput,y
    jsr.w AimTowardLeader
    eor.b #$01
    jmp.w StartDirectedWalk
EvadeLeaderEnd:
.ENDS

; Set the two high attribute bits.
.BANK 0 SLOT 0
.ORG $6680
.SECTION "MarkActorRefresh" FORCE
MarkActorRefresh:
    jsr.w SkipActorOpcode
    lda.w wObjectAttr,y
    ora.b #$C0
    sta.w wObjectAttr,y
    lda.b #$01
    sta.w wObjectMode,y
    rts
MarkActorRefreshEnd:
.ENDS

; Clear occupancy and set actor flag 10 with layer bits 30.
.BANK 0 SLOT 0
.ORG $6691
.SECTION "RaiseActorLayer" FORCE
RaiseActorLayer:
    jsr.w SkipActorOpcode
    jsr.w EraseFootprint
    lda.w wObjectFlags,y
    ora.b #$10
    sta.w wObjectFlags,y
    lda.w wObjectLayer,y
    ora.b #$30
    sta.w wObjectLayer,y
    lda.b #$01
    sta.w wObjectMode,y
    rts
RaiseActorLayerEnd:
.ENDS

; Clear flag 10 and select layer 20.
.BANK 0 SLOT 0
.ORG $66AD
.SECTION "LowerActorLayer" FORCE
LowerActorLayer:
    jsr.w SkipActorOpcode
    jsr.w EraseFootprint
    lda.w wObjectFlags,y
    and.b #$EF
    sta.w wObjectFlags,y
    lda.w wObjectLayer,y
    and.b #$CF
    ora.b #$20
    sta.w wObjectLayer,y
    lda.b #$01
    sta.w wObjectMode,y
    rts
LowerActorLayerEnd:
.ENDS

; Restore ordinary contact and test the current cell.
.BANK 0 SLOT 0
.ORG $66CB
.SECTION "EnableActorCollision" FORCE
EnableActorCollision:
    jsr.w SkipActorOpcode
    lda.w wFieldObjects,y
    and.b #$E7
    sta.w wFieldObjects,y
    bra RefreshStationaryActor
EnableActorCollisionEnd:
.ENDS

; Set flags 18. Clear redirection and release the stamped mask.
.BANK 0 SLOT 0
.ORG $66D8
.SECTION "DisableActorCollision" FORCE
DisableActorCollision:
    jsr.w SkipActorOpcode
    lda.w wFieldObjects,y
    ora.b #$18
    sta.w wFieldObjects,y
    lda.w wObjectSlope,y
    and.b #$C0
    sta.w wObjectSlope,y
    lda.b #$00
    sta.w wObjectRedirect,y
    bra UnstampTaskActor
DisableActorCollisionEnd:
.ENDS

; Set heading 18 and update occupancy.
.BANK 0 SLOT 0
.ORG $66F2
.SECTION "RefreshStationaryActor" FORCE
RefreshStationaryActor:
    lda.b #$18
    sta.w wObjectHeading,y
    jsr.w TestActorTerrain
    jsr.w ProbeObjectStep
    lda.b #$01
    sta.w wObjectMode,y
    rts
RefreshStationaryActorEnd:
.ENDS

; Remove footprint and retire the command.
.BANK 0 SLOT 0
.ORG $6703
.SECTION "UnstampTaskActor" FORCE
UnstampTaskActor:
    jsr.w EraseFootprint
    lda.b #$01
    sta.w wObjectMode,y
    rts
UnstampTaskActorEnd:
.ENDS

; Clear flags 38 and preserve bit 20 for kinds FD and above.
.BANK 0 SLOT 0
.ORG $670C
.SECTION "ShowTaskActor" FORCE
ShowTaskActor:
    jsr.w SkipActorOpcode
    lda.w wFieldObjects,y
    and.b #$C7
    sta.w wFieldObjects,y
    lda.w wObjectKind,y
    cmp.b #$FD
    bcc RefreshStationaryActor
    lda.w wFieldObjects,y
    ora.b #$20
    sta.w wFieldObjects,y
    bra RefreshStationaryActor
ShowTaskActorEnd:
.ENDS

; Set flags 38, clear slope direction and release occupancy.
.BANK 0 SLOT 0
.ORG $6728
.SECTION "HideTaskActor" FORCE
HideTaskActor:
    jsr.w SkipActorOpcode
    lda.w wFieldObjects,y
    ora.b #$38
    sta.w wFieldObjects,y
    lda.w wObjectSlope,y
    and.b #$C0
    sta.w wObjectSlope,y
    lda.b #$00
    sta.w wObjectRedirect,y
    bra UnstampTaskActor
HideTaskActorEnd:
.ENDS

; Invert bit zero and immediately dispatch.
.BANK 0 SLOT 0
.ORG $6742
.SECTION "ToggleArrivalPhase" FORCE
ToggleArrivalPhase:
    jsr.w SkipActorOpcode
    lda.w wArrivalPhase
    eor.b #$01
    sta.w wArrivalPhase
    jmp.w FetchActorTask
ToggleArrivalPhaseEnd:
.ENDS

; Release resources and footprint then clear active byte.
.BANK 0 SLOT 0
.ORG $6750
.SECTION "RemoveTaskActor" FORCE
RemoveTaskActor:
    jsr.w SkipActorOpcode
    jsr.w ReleaseActorPalette
    jsr.w EraseFootprint
    lda.b #$00
    sta.w wFieldObjects,y
    rts
RemoveTaskActorEnd:
.ENDS

; Erase footprint, set X and Y to eight times the two operand
; bytes and test the stationary cell before dispatch.
.BANK 0 SLOT 0
.ORG $675F
.SECTION "PlaceTaskActor" FORCE
PlaceTaskActor:
    jsr.w AdvanceActorThree
    jsr.w EraseFootprint
    rep #$20
    lda [dpActorInstruction]
    sta.b $90
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wObjectX,y
    lda.b $91
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wObjectY,y
    sep #$20
    lda.b #$18
    sta.w wObjectHeading,y
    jsr.w TestActorTerrain
    jsr.w ProbeObjectStep
    jmp.w FetchActorTask
PlaceTaskActorEnd:
.ENDS

; Install the next word as the actor event.
.BANK 0 SLOT 0
.ORG $678F
.SECTION "BindActorEvent" FORCE
BindActorEvent:
    jsr.w AdvanceActorThree
    rep #$20
    lda [dpActorInstruction]
    sta.w wObjectEvent,y
    sep #$20
    jmp.w FetchActorTask
BindActorEventEnd:
.ENDS

; Replace cursor with zero-extended byte operand.
.BANK 0 SLOT 0
.ORG $679E
.SECTION "SeekActorScript" FORCE
SeekActorScript:
    jsr.w ReadActorParameter
    rep #$20
    and.w #$00FF
    sta.w wObjectCursor,y
    sep #$20
    jmp.w FetchActorTask
SeekActorScriptEnd:
.ENDS

; Low commands require a free action head. Actions 18/19 have
; an extra leader check. Forward a word or defer the entire command.
.BANK 0 SLOT 0
.ORG $67AE
.SECTION "EnqueueActorAction" FORCE
EnqueueActorAction:
    jsr.w AdvanceActorThree
    lda [dpActorInstruction]
    cmp.b #$0C
    bcc CheckActorQueueHead
    cmp.b #$18
    beq TestLeaderForAction
    cmp.b #$19
    bne ForwardActorAction
TestLeaderForAction:
    lda.w wObjectSequence
    bne CheckActorQueueHead
    lda.w wObjectAttr
    and.b #$0F
    bne CheckActorQueueHead
    lda.w wObjectMode
    bne CheckActorQueueHead
    lda.w wObjectTask
    bne RetryActorAction
CheckActorQueueHead:
    lda.w wActionQueue
    cmp.b #$FF
    bne RetryActorAction
ForwardActorAction:
    rep #$20
    lda [dpActorInstruction]
    phy
    jsr.w EnqueueFieldAction
    ply
    sep #$20
    jmp.w FetchActorTask
EnqueueActorActionEnd:
.ENDS

; Rewind three bytes and return until the next frame.
.BANK 0 SLOT 0
.ORG $67EA
.SECTION "RetryActorAction" FORCE
RetryActorAction:
    rep #$20
    lda.w wObjectCursor,y
    dec a
    dec a
    dec a
    sta.w wObjectCursor,y
    sep #$20
    lda.b #$01
    sta.w wObjectMode,y
    rts
RetryActorActionEnd:
.ENDS

; Cap the stored low nibble at three and preserve the upper half.
.BANK 0 SLOT 0
.ORG $67FD
.SECTION "IncreaseActorPace" FORCE
IncreaseActorPace:
    jsr.w SkipActorOpcode
    lda.w wObjectSpeeds,y
    and.b #$0F
    inc a
    cmp.b #$04
    bcs FinishPaceIncrease
    jsr.w SetObjectPace
    lda.w wObjectSpeeds,y
    and.b #$F0
    ora.w wObjectPace,y
    sta.w wObjectSpeeds,y
    lda.w wObjectStepWidth,y
    sta.w wObjectRepeat,y
FinishPaceIncrease:
    jmp.w FetchActorTask
IncreaseActorPaceEnd:
.ENDS

; Stop at zero. Refresh the saved movement mask on success.
.BANK 0 SLOT 0
.ORG $6821
.SECTION "DecreaseActorPace" FORCE
DecreaseActorPace:
    jsr.w SkipActorOpcode
    lda.w wObjectSpeeds,y
    and.b #$0F
    dec a
    bmi FinishPaceDecrease
    jsr.w SetObjectPace
    lda.w wObjectSpeeds,y
    and.b #$F0
    ora.w wObjectPace,y
    sta.w wObjectSpeeds,y
    lda.w wObjectStepWidth,y
    sta.w wObjectRepeat,y
FinishPaceDecrease:
    jmp.w FetchActorTask
DecreaseActorPaceEnd:
.ENDS

; Return immediately.
.BANK 0 SLOT 0
.ORG $6843
.SECTION "IgnoreActorTask" FORCE
IgnoreActorTask:
    rts
IgnoreActorTaskEnd:
.ENDS

; Replace bits 4..5 with the operand's low two bits.
.BANK 0 SLOT 0
.ORG $6844
.SECTION "SetActorLayerBits" FORCE
SetActorLayerBits:
    jsr.w ReadActorParameter
    and.b #$03
    asl a
    asl a
    asl a
    asl a
    sta.b dpActorScratch
    lda.w wObjectLayer,y
    and.b #$CF
    ora.b dpActorScratch
    sta.w wObjectLayer,y
    jmp.w FetchActorTask
SetActorLayerBitsEnd:
.ENDS

; Install pace and save both low nibble and timing mask.
.BANK 0 SLOT 0
.ORG $685C
.SECTION "SetScriptPace" FORCE
SetScriptPace:
    jsr.w ReadActorParameter
    jsr.w SetObjectPace
    lda.w wObjectSpeeds,y
    and.b #$F0
    ora.w wObjectPace,y
    sta.w wObjectSpeeds,y
    lda.w wObjectStepWidth,y
    sta.w wObjectRepeat,y
    jmp.w FetchActorTask
SetScriptPaceEnd:
.ENDS
