; Decrement duration. Run landing on expiry and always check radius.
.BANK 0 SLOT 0
.ORG $68A6
.SECTION "TickActorWait" FORCE
TickActorWait:
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    bne TestWaitRadius
    jsr.w FinishActorStep
    lda.b #$01
    sta.w wObjectMode,y
TestWaitRadius:
    jsr.w TestActorRadius
    rts
TickActorWaitEnd:
.ENDS

; Recheck stationary occupancy and radius every sixteen counts.
; Advance animation each tick.
.BANK 0 SLOT 0
.ORG $68BB
.SECTION "TickAnimatedWait" FORCE
TickAnimatedWait:
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    bne TestWaitInterval
    jsr.w FinishActorStep
    lda.b #$01
    sta.w wObjectMode,y
TestWaitInterval:
    lda.w wObjectInput,y
    and.b #$0F
    bne AnimateWait
    jsr.w TestActorTerrain
    jsr.w ProbeObjectStep
    jsr.w TestActorRadius
AnimateWait:
    jsr.w AnimateActorStep
    rts
TickAnimatedWaitEnd:
.ENDS

; On reaching frame 12 hex deactivate this actor and set the
; linked actor's control byte to 38. Link uses offset 3F.
.BANK 0 SLOT 0
.ORG $68E0
.SECTION "TickLinkedAnimation" FORCE
TickLinkedAnimation:
    lda.w wObjectTimer,y
    dec a
    sta.w wObjectTimer,y
    bne EndLinkedFrame
    lda.w wObjectInterval,y
    sta.w wObjectTimer,y
    lda.w wObjectAnim,y
    inc a
    cmp.b #$12
    bne SetLinkedFrame
    lda.b #$00
    sta.w wFieldObjects,y
    tdc
    lda.w wObjectLink,y
    rep #$20
    xba
    lsr a
    lsr a
    tax
    sep #$20
    lda.b #$38
    sta.w wFieldObjects,x
    rts
SetLinkedFrame:
    sta.w wObjectAnim,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
EndLinkedFrame:
    rts
TickLinkedAnimationEnd:
.ENDS

; Inspect task of slot (counter+1). Task 06 releases immediately,
; 07 only when the low frame bits match this actor's index.
.BANK 0 SLOT 0
.ORG $691A
.SECTION "TickActorDependency" FORCE
TickActorDependency:
    lda.w wObjectInput,y
    inc a
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tax
    sep #$20
    lda.w wObjectTask,x
    cmp.b #$06
    beq ReleaseActorDependency
    cmp.b #$07
    bne EndActorDependency
    lda.w $0014
    and.b #$1F
    cmp.b dpLoopIndex
    bne EndActorDependency
ReleaseActorDependency:
    jsr.w FinishActorStep
    lda.b #$01
    sta.w wObjectMode,y
EndActorDependency:
    rts
TickActorDependencyEnd:
.ENDS

; Wait for both pan masks to clear. Repeat the selected direction
; until count runs out. D019 allows immediate continuation.
.BANK 0 SLOT 0
.ORG $6946
.SECTION "TickCameraTask" FORCE
TickCameraTask:
    rep #$20
    lda.w wPanYMask
    ora.w wPanXMask
    beq TestPanCount
    sep #$20
    rts
TestPanCount:
    sep #$20
    dec.w wObjectInput
    beq CompletePanCount
    lda.w wObjectHeading
    jsr.w ForceCameraMotion
    rts
CompletePanCount:
    lda.b #$01
    sta.w wObjectMode
    lda.w wReservedSpriteMode
    bne FetchAfterPan
    rts
FetchAfterPan:
    jmp.w FetchActorTask
TickCameraTaskEnd:
.ENDS

; Use upper bound 16 for the turn roll.
.BANK 0 SLOT 0
.ORG $696F
.SECTION "TickLongWander" FORCE
TickLongWander:
    lda.b #$10
    sta.b dpRangeHigh
    bra AdvanceWander
TickLongWanderEnd:
.ENDS

; Ordinary upper bound four. Rotate the time mask and update
; only on a set bit. Choose direction once per completed cell.
.BANK 0 SLOT 0
.ORG $6975
.SECTION "TickWander" FORCE
TickWander:
    lda.b #$04
    sta.b dpRangeHigh
AdvanceWander:
    lda.w wObjectStepWidth,y
    lsr a
    bcc SkipWanderMotion
    ora.b #$80
    sta.w wObjectStepWidth,y
    jsr.w ApplyActorDeltas
    lda.w wObjectPhase,y
    dec a
    sta.w wObjectPhase,y
    bne AnimateWander
    jsr.w FinishActorStep
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    bne RollWanderTurn
    lda.b #$01
    sta.w wObjectMode,y
    bra AnimateWander
RollWanderTurn:
    stz.b dpRangeLow
    jsr.w RandomRange
    cmp.b #$01
    bne CheckWanderStep
    lda.b #$03
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    sta.w wObjectHeading,y
    jsr.w PrepareObjectHeading
TickWanderEnd:
.ENDS

; Retain leader task across the normal move service. End NPC
; motion on collision. Animate even on a skipped tick.
.BANK 0 SLOT 0
.ORG $69BB
.SECTION "CheckWanderStep" FORCE
CheckWanderStep:
    lda.w wArrivalPhase
    bne CheckWanderTile
    cpy.w #$0000
    bne CheckWanderTile
    lda.w wObjectTask
    pha
    jsr.w AttemptScriptedLeadStep
    pla
    sta.w wObjectTask
    rts
CheckWanderTile:
    jsr.w TestActorRadius
    bcs EndWanderTick
    jsr.w TestActorTerrain
    bne StopWandering
    jsr.w ProbeObjectStep
    bcs StopWandering
    jsr.w CommitObjectTerrain
    lda.w wObjectStepTicks,y
    sta.w wObjectPhase,y
AnimateWander:
    jsr.w AnimateActorStep
EndWanderTick:
    rts
SkipWanderMotion:
    sta.w wObjectStepWidth,y
    jsr.w AnimateActorStep
    rts
StopWandering:
    lda.w wObjectAttr,y
    and.b #$7F
    sta.w wObjectAttr,y
    lda.b #$01
    sta.w wObjectMode,y
    rts
CheckWanderStepEnd:
.ENDS

; A blocked move zeros the phase without retiring. Zero phase
; jumps directly to the next roll, skipping the range initialization.
.BANK 0 SLOT 0
.ORG $6A02
.SECTION "TickRedirectableWander" FORCE
TickRedirectableWander:
    lda.w wObjectPhase,y
    beq RerollWander
    lda.b #$04
    sta.b dpRangeHigh
    lda.w wObjectStepWidth,y
    lsr a
    bcc SkipWanderMotion
    ora.b #$80
    sta.w wObjectStepWidth,y
    jsr.w ApplyActorDeltas
    lda.w wObjectPhase,y
    dec a
    sta.w wObjectPhase,y
    bne AnimateReroll
    jsr.w FinishActorStep
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    bne RerollWander
    lda.b #$01
    sta.w wObjectMode,y
    bra AnimateReroll
RerollWander:
    stz.b dpRangeLow
    jsr.w RandomRange
    cmp.b #$01
    bne TryWanderAgain
    lda.b #$03
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    sta.w wObjectHeading,y
    jsr.w PrepareObjectHeading
TryWanderAgain:
    lda.w wArrivalPhase
    bne TestRerolledTile
    cpy.w #$0000
    bne TestRerolledTile
    lda.w wObjectTask
    pha
    jsr.w AttemptScriptedLeadStep
    pla
    sta.w wObjectTask
    rts
TestRerolledTile:
    jsr.w TestActorRadius
    bcs EndReroll
    jsr.w TestActorTerrain
    bne ClearWanderPhase
    jsr.w ProbeObjectStep
    bcs ClearWanderPhase
    jsr.w CommitObjectTerrain
    lda.w wObjectStepTicks,y
    sta.w wObjectPhase,y
AnimateReroll:
    jsr.w AnimateActorStep
EndReroll:
    rts
TickRedirectableWanderEnd:
.ENDS

; Keep the same command active.
.BANK 0 SLOT 0
.ORG $6A86
.SECTION "ClearWanderPhase" FORCE
ClearWanderPhase:
    lda.b #$00
    sta.w wObjectPhase,y
    rts
ClearWanderPhaseEnd:
.ENDS

; Skip movement at phase zero. Restore the count on failure so
; the next tick can repeat the attempt.
.BANK 0 SLOT 0
.ORG $6A8C
.SECTION "TickRetryWalk" FORCE
TickRetryWalk:
    lda.w wObjectPhase,y
    beq DecrementRetryCount
    lda.w wObjectStepWidth,y
    lsr a
    bcc SkipRetryMotion
    ora.b #$80
    sta.w wObjectStepWidth,y
    jsr.w ApplyActorDeltas
    lda.w wObjectPhase,y
    dec a
    sta.w wObjectPhase,y
    bne AnimateRetry
    jsr.w FinishActorStep
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    bne ContinueRetryWalk
    lda.b #$01
    sta.w wObjectMode,y
    bra AnimateRetry
DecrementRetryCount:
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
ContinueRetryWalk:
    lda.w wArrivalPhase
    bne TestRetryCell
    cpy.w #$0000
    bne TestRetryCell
    lda.w wObjectTask
    pha
    jsr.w AttemptScriptedLeadStep
    pla
    sta.w wObjectTask
    rts
TestRetryCell:
    jsr.w TestActorRadius
    bcs EndRetryTick
    jsr.w TestActorTerrain
    bne KeepRetryCount
    jsr.w ProbeObjectStep
    bcs KeepRetryCount
    jsr.w CommitObjectTerrain
    lda.w wObjectStepTicks,y
    sta.w wObjectPhase,y
AnimateRetry:
    jsr.w AnimateActorStep
EndRetryTick:
    rts
SkipRetryMotion:
    sta.w wObjectStepWidth,y
    jsr.w AnimateActorStep
    rts
KeepRetryCount:
    lda.w wObjectInput,y
    inc a
    sta.w wObjectInput,y
    rts
TickRetryWalkEnd:
.ENDS

; Select a new facing from FF:6802 every fourth frame.
.BANK 0 SLOT 0
.ORG $6B03
.SECTION "TickTurningWalk" FORCE
TickTurningWalk:
    lda.b dpVBlankCounter
    and.b #$03
    bne TickWalkResetTimer
    lda.w wObjectFacing,y
    rep #$20
    and.w #$0003
    tax
    sep #$20
    lda.l TurningFacings,x
    sta.w wObjectFacing,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
TickTurningWalkEnd:
.ENDS

; Reset the animation timer before the ordinary walk update.
; The immediate load is overwritten.
.BANK 0 SLOT 0
.ORG $6B23
.SECTION "TickWalkResetTimer" FORCE
TickWalkResetTimer:
    lda.b #$00
    lda.w wObjectInterval,y
    sta.w wObjectTimer,y
TickWalkResetTimerEnd:
.ENDS

; Rotate step mask. On set bits apply deltas and count down
; phase. Each complete unit decrements the command count.
.BANK 0 SLOT 0
.ORG $6B2B
.SECTION "TickActorWalk" FORCE
TickActorWalk:
    lda.w wObjectStepWidth,y
    lsr a
    bcc SkipWalkMotion
    ora.b #$80
    sta.w wObjectStepWidth,y
    jsr.w ApplyActorDeltas
    lda.w wObjectPhase,y
    dec a
    sta.w wObjectPhase,y
    bne AnimateContinuedWalk
    jsr.w FinishActorStep
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    bne ContinueActorWalk
    lda.b #$01
    sta.w wObjectMode,y
    bra AnimateContinuedWalk
TickActorWalkEnd:
.ENDS

; Revalidate terrain and occupancy for the next unit. Mark
; completion on failure or leave a radius branch intact.
.BANK 0 SLOT 0
.ORG $6B55
.SECTION "ContinueActorWalk" FORCE
ContinueActorWalk:
    lda.w wArrivalPhase
    bne TestContinuedWalk
    cpy.w #$0000
    bne TestContinuedWalk
    lda.w wObjectTask
    pha
    jsr.w AttemptScriptedLeadStep
    pla
    sta.w wObjectTask
    rts
TestContinuedWalk:
    jsr.w TestActorRadius
    bcs EndWalkTick
    jsr.w TestActorTerrain
    bne StopContinuedWalk
    jsr.w ProbeObjectStep
    bcs StopContinuedWalk
    jsr.w CommitObjectTerrain
    lda.w wObjectStepTicks,y
    sta.w wObjectPhase,y
AnimateContinuedWalk:
    jsr.w AnimateActorStep
EndWalkTick:
    rts
SkipWalkMotion:
    sta.w wObjectStepWidth,y
    jsr.w AnimateActorStep
    rts
StopContinuedWalk:
    lda.b #$01
    sta.w wObjectMode,y
    rts
ContinueActorWalkEnd:
.ENDS

; On roll one re-aim toward leader Y, breaking ties randomly.
; Reuse the wandering step checks.
.BANK 0 SLOT 0
.ORG $6B94
.SECTION "TickVerticalPursuit" FORCE
TickVerticalPursuit:
    lda.w wObjectStepWidth,y
    lsr a
    bcc SkipVerticalPursuit
    ora.b #$80
    sta.w wObjectStepWidth,y
    jsr.w ApplyActorDeltas
    lda.w wObjectPhase,y
    dec a
    sta.w wObjectPhase,y
    bne AnimateVerticalPursuit
    jsr.w FinishActorStep
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    bne RollVerticalTurn
    lda.b #$01
    sta.w wObjectMode,y
    bra AnimateVerticalPursuit
RollVerticalTurn:
    lda.b #$03
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    cmp.b #$01
    bne ResumeVerticalPursuit
    rep #$20
    lda.w wObjectY,y
    cmp.w wObjectY
    sep #$20
    beq PickVerticalAgain
    bcc PursueSouthAgain
    lda.b #$00
    bra ChangeVerticalHeading
PursueSouthAgain:
    lda.b #$01
    bra ChangeVerticalHeading
PickVerticalAgain:
    lda.b #$01
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
ChangeVerticalHeading:
    sta.w wObjectHeading,y
    jsr.w PrepareObjectHeading
ResumeVerticalPursuit:
    jmp.w CheckWanderStep
AnimateVerticalPursuit:
    jsr.w AnimateActorStep
    rts
SkipVerticalPursuit:
    sta.w wObjectStepWidth,y
    jsr.w AnimateActorStep
    rts
TickVerticalPursuitEnd:
.ENDS

; Same selection on the X axis.
.BANK 0 SLOT 0
.ORG $6C0C
.SECTION "TickHorizontalPursuit" FORCE
TickHorizontalPursuit:
    lda.w wObjectStepWidth,y
    lsr a
    bcc SkipVerticalPursuit
    ora.b #$80
    sta.w wObjectStepWidth,y
    jsr.w ApplyActorDeltas
    lda.w wObjectPhase,y
    dec a
    sta.w wObjectPhase,y
    bne AnimateVerticalPursuit
    jsr.w FinishActorStep
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    bne RollHorizontalTurn
    lda.b #$01
    sta.w wObjectMode,y
    bra AnimateVerticalPursuit
RollHorizontalTurn:
    lda.b #$03
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    cmp.b #$01
    bne ResumeHorizontalPursuit
    rep #$20
    lda.w wObjectX,y
    cmp.w wObjectX
    sep #$20
    beq PickHorizontalAgain
    bcc PursueEastAgain
    lda.b #$02
    bra ChangeHorizontalHeading
PursueEastAgain:
    lda.b #$03
    bra ChangeHorizontalHeading
PickHorizontalAgain:
    lda.b #$03
    sta.b dpRangeHigh
    lda.b #$02
    sta.b dpRangeLow
    jsr.w RandomRange
ChangeHorizontalHeading:
    sta.w wObjectHeading,y
    jsr.w PrepareObjectHeading
ResumeHorizontalPursuit:
    jmp.w CheckWanderStep
TickHorizontalPursuitEnd:
.ENDS

; Apply movement, subtract signed vertical component, then
; add the phase correction to Y for sorting. Sixteen ticks per unit.
.BANK 0 SLOT 0
.ORG $6C6D
.SECTION "TickActorArc" FORCE
TickActorArc:
    jsr.w ApplyActorDeltas
    lda.w wObjectPhase,y
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.w wObjectY,y
    sec
    sbc.l ArcDelta,x
    sta.w wObjectY,y
    clc
    adc.l ArcHeight+2,x
    sta.b dpObjectKey
    sep #$20
    lda.w wObjectPhase,y
    inc a
    sta.w wObjectPhase,y
    cmp.b #$10
    bne AnimateArc
    lda.b #$00
    sta.w wObjectPhase,y
    jsr.w FinishActorStep
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    bne ContinueActorArc
    lda.b #$01
    sta.w wObjectMode,y
    bra AnimateArc
TickActorArcEnd:
.ENDS

; Start another unit at phase zero if clear.
.BANK 0 SLOT 0
.ORG $6CB1
.SECTION "ContinueActorArc" FORCE
ContinueActorArc:
    lda.w wArrivalPhase
    bne TestContinuedArc
    cpy.w #$0000
    bne TestContinuedArc
    lda.w wObjectTask
    pha
    jsr.w AttemptScriptedLeadStep
    pla
    sta.w wObjectTask
    rts
TestContinuedArc:
    jsr.w TestActorRadius
    bcs EndArcTick
    jsr.w TestActorTerrain
    bne StopContinuedArc
    jsr.w ProbeObjectStep
    bcs StopContinuedArc
    jsr.w CommitObjectTerrain
    lda.b #$00
    sta.w wObjectPhase,y
AnimateArc:
    jsr.w AnimateActorStep
EndArcTick:
    rts
StopContinuedArc:
    lda.b #$01
    sta.w wObjectMode,y
    rts
ContinueActorArcEnd:
.ENDS

; Use the preceding slot's position, facing, active byte and
; animation frame. Bias the draw key by 24 pixels.
.BANK 0 SLOT 0
.ORG $6CE8
.SECTION "TickFollowPrevious" FORCE
TickFollowPrevious:
    rep #$20
    lda.w $D96A,y
    sta.w wObjectX,y
    lda.w $D96C,y
    sta.w wObjectY,y
    clc
    adc.w #$0018
    sta.b dpObjectKey
    sep #$20
    lda.w $D969,y
    cmp.w wObjectFacing,y
    beq FollowActorFrame
    sta.w wObjectFacing,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
FollowActorFrame:
    lda.w $D95A,y
    sta.w wFieldObjects,y
    lda.w $D964,y
    cmp.w wObjectAnim,y
    beq EndFollowActor
    sta.w wObjectAnim,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
EndFollowActor:
    rts
TickFollowPreviousEnd:
.ENDS

; Count down, test landing on expiry and animate.
.BANK 0 SLOT 0
.ORG $6D2B
.SECTION "TickTimedTurn" FORCE
TickTimedTurn:
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    bne AnimateTimedTurn
    jsr.w FinishActorStep
    lda.b #$01
    sta.w wObjectMode,y
AnimateTimedTurn:
    jsr.w AnimateActorStep
    rts
TickTimedTurnEnd:
.ENDS

; Shared jump to the skipped-tick mask store.
.BANK 0 SLOT 0
.ORG $6D40
.SECTION "SkipTargetTick" FORCE
SkipTargetTick:
    jmp.w SkipPursuitMotion
SkipTargetTickEnd:
.ENDS

; Recompute the target after each unit. On arrival task 30
; deactivates the actor. Other tasks return normally.
.BANK 0 SLOT 0
.ORG $6D43
.SECTION "TickWalkToCell" FORCE
TickWalkToCell:
    lda.w wObjectStepWidth,y
    lsr a
    bcc SkipTargetTick
    ora.b #$80
    sta.w wObjectStepWidth,y
    jsr.w ApplyActorDeltas
    lda.w wObjectPhase,y
    dec a
    sta.w wObjectPhase,y
    bne AnimateCellWalk
    jsr.w FinishActorStep
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    bne LoadWalkTarget
    lda.b #$01
    sta.w wObjectMode,y
    bra AnimateCellWalk
LoadWalkTarget:
    stz.b dpHeadingTrials
    lda.b dpLoopIndex
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.w $E1DB,x
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.b dpMapDestination
    lda.w wObjectTargets,x
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.b $93
    sep #$20
    jsr.w AimAtPoint
    pha
    lda.w wObjectMode,y
    beq ContinueCellWalk
    lda.w wObjectTask,y
    cmp.b #$30
    bne EndCellWalk
    jsr.w ReleaseActorPalette
    jsr.w EraseFootprint
    lda.b #$00
    sta.w wFieldObjects,y
EndCellWalk:
    pla
    rts
ContinueCellWalk:
    pla
    bra RetryPursuitHeading
AnimateCellWalk:
    jmp.w AnimatePursuit
TickWalkToCellEnd:
.ENDS

; On roll one choose a direction toward the leader. A8 counts
; fresh heading attempts. Also used by directed cell motion.
.BANK 0 SLOT 0
.ORG $6DB3
.SECTION "TickPursuit" FORCE
TickPursuit:
    lda.w wObjectStepWidth,y
    lsr a
    bcc SkipPursuitMotion
    ora.b #$80
    sta.w wObjectStepWidth,y
    jsr.w ApplyActorDeltas
    lda.w wObjectPhase,y
    dec a
    sta.w wObjectPhase,y
    bne AnimatePursuit
    jsr.w FinishActorStep
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    bne RollPursuit
    lda.b #$01
    sta.w wObjectMode,y
    bra AnimatePursuit
RollPursuit:
    stz.b dpHeadingTrials
    lda.b #$03
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    cmp.b #$01
    bne ContinuePursuit
    jsr.w AimTowardLeader
RetryPursuitHeading:
    inc.b dpHeadingTrials
    sta.w wObjectHeading,y
    jsr.w PrepareObjectHeading
ContinuePursuit:
    lda.w wArrivalPhase
    bne TestPursuitStep
    cpy.w #$0000
    bne TestPursuitStep
    lda.w wObjectTask
    pha
    jsr.w AttemptScriptedLeadStep
    pla
    sta.w wObjectTask
    rts
TickPursuitEnd:
.ENDS

; Retry a newly chosen blocked direction once at random.
; Cancel on a second obstruction or if no direction was chosen.
.BANK 0 SLOT 0
.ORG $6E0D
.SECTION "TestPursuitStep" FORCE
TestPursuitStep:
    jsr.w TestActorRadius
    bcs EndPursuitTick
    jsr.w TestActorTerrain
    bne TestPursuitRetry
    jsr.w ProbeObjectStep
    bcs TestPursuitRetry
    jsr.w CommitObjectTerrain
    lda.w wObjectStepTicks,y
    sta.w wObjectPhase,y
AnimatePursuit:
    jsr.w AnimateActorStep
EndPursuitTick:
    rts
SkipPursuitMotion:
    sta.w wObjectStepWidth,y
    jsr.w AnimateActorStep
    rts
TestPursuitRetry:
    lda.b dpHeadingTrials
    dec a
    bne StopPursuit
    lda.b #$03
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    bra RetryPursuitHeading
StopPursuit:
    lda.w wObjectAttr,y
    and.b #$7F
    sta.w wObjectAttr,y
    lda.b #$01
    sta.w wObjectMode,y
    rts
TestPursuitStepEnd:
.ENDS

; Reverse the pursuit direction when the roll selects a change.
.BANK 0 SLOT 0
.ORG $6E4E
.SECTION "TickEvasion" FORCE
TickEvasion:
    lda.w wObjectStepWidth,y
    lsr a
    bcc SkipEvasionMotion
    ora.b #$80
    sta.w wObjectStepWidth,y
    jsr.w ApplyActorDeltas
    lda.w wObjectPhase,y
    dec a
    sta.w wObjectPhase,y
    bne AnimateEvasion
    jsr.w FinishActorStep
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    bne RollEvasion
    lda.b #$01
    sta.w wObjectMode,y
    bra AnimateEvasion
RollEvasion:
    stz.b dpHeadingTrials
    lda.b #$03
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    cmp.b #$01
    bne ContinueEvasion
    jsr.w AimTowardLeader
    eor.b #$01
RetryEvasionHeading:
    inc.b dpHeadingTrials
    sta.w wObjectHeading,y
    jsr.w PrepareObjectHeading
ContinueEvasion:
    lda.w wArrivalPhase
    bne TestEvasionStep
    cpy.w #$0000
    bne TestEvasionStep
    lda.w wObjectTask
    pha
    jsr.w AttemptScriptedLeadStep
    pla
    sta.w wObjectTask
    rts
TickEvasionEnd:
.ENDS

; Apply the same one-retry rule as pursuit.
.BANK 0 SLOT 0
.ORG $6EAA
.SECTION "TestEvasionStep" FORCE
TestEvasionStep:
    jsr.w TestActorRadius
    bcs EndEvasionTick
    jsr.w TestActorTerrain
    bne TestEvasionRetry
    jsr.w ProbeObjectStep
    bcs TestEvasionRetry
    jsr.w CommitObjectTerrain
    lda.w wObjectStepTicks,y
    sta.w wObjectPhase,y
AnimateEvasion:
    jsr.w AnimateActorStep
EndEvasionTick:
    rts
SkipEvasionMotion:
    sta.w wObjectStepWidth,y
    jsr.w AnimateActorStep
    rts
TestEvasionRetry:
    lda.b dpHeadingTrials
    dec a
    bne StopEvasion
    lda.b #$03
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    bra RetryEvasionHeading
StopEvasion:
    lda.w wObjectAttr,y
    and.b #$7F
    sta.w wObjectAttr,y
    lda.b #$01
    sta.w wObjectMode,y
    rts
TestEvasionStepEnd:
.ENDS

; Hold the split lock and advance the animation in eight- then
; sixteen-tick intervals. Release on reaching frame nine.
.BANK 0 SLOT 0
.ORG $6EEB
.SECTION "TickActorSplit" FORCE
TickActorSplit:
    lda.b #$01
    sta.w wSplitActive
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    beq AdvanceSplitFrame
    rts
AdvanceSplitFrame:
    lda.b #$08
    sta.w wObjectInput,y
    lda.w wObjectAnim,y
    inc a
    sta.w wObjectAnim,y
    cmp.b #$04
    bcc RedrawSplitActor
    lda.b #$10
    sta.w wObjectInput,y
    lda.w wObjectAnim,y
    cmp.b #$07
    beq SplitActorPair
    cmp.b #$09
    bcc RedrawSplitActor
    lda.b #$01
    sta.w wObjectMode,y
    stz.w wSplitActive
    bra RedrawSplitActor
TickActorSplitEnd:
.ENDS

; At frame seven copy into the first free slot if still available.
; Move each eight pixels apart and invalidate the copy's sprite.
.BANK 0 SLOT 0
.ORG $6F24
.SECTION "SplitActorPair" FORCE
SplitActorPair:
    jsr.w FindFreeActor
    cpx.w #$0800
    beq RedrawSplitActor
    jsr.w CopyActorRecord
    rep #$20
    lda.w wObjectX,y
    sec
    sbc.w #$0008
    sta.w wObjectX,y
    lda.w wObjectX,x
    clc
    adc.w #$0008
    sta.w wObjectX,x
    sep #$20
    lda.w wObjectAttr,x
    ora.b #$80
    sta.w wObjectAttr,x
    lda.b #$FF
    sta.w wObjectSprite,x
RedrawSplitActor:
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    rts
SplitActorPairEnd:
.ENDS

; Advance once every eight ticks through frame five.
.BANK 0 SLOT 0
.ORG $6F5D
.SECTION "TickSpecialPose" FORCE
TickSpecialPose:
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    beq AdvanceSpecialPose
    rts
AdvanceSpecialPose:
    lda.b #$08
    sta.w wObjectInput,y
    lda.w wObjectAnim,y
    inc a
    sta.w wObjectAnim,y
    cmp.b #$05
    bcc RedrawSpecialPose
    lda.b #$01
    sta.w wObjectMode,y
RedrawSpecialPose:
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    rts
TickSpecialPoseEnd:
.ENDS

; Y = source and X = destination. Preserve both offsets.
.BANK 0 SLOT 0
.ORG $6F85
.SECTION "CopyActorRecord" FORCE
CopyActorRecord:
    phy
    phx
    lda.b #$40
    sta.b $90
CopyActorByte:
    lda.w wFieldObjects,y
    sta.w wFieldObjects,x
    iny
    inx
    dec.b $90
    bne CopyActorByte
    plx
    ply
    rts
CopyActorRecordEnd:
.ENDS

; Return X = first inactive offset or 0800 when all 32 are used.
.BANK 0 SLOT 0
.ORG $6F9A
.SECTION "FindFreeActor" FORCE
FindFreeActor:
    lda.b #$20
    sta.b $90
    ldx.w #$0000
CheckFreeActor:
    lda.w wFieldObjects,x
    beq EndFreeActorSearch
    rep #$20
    txa
    clc
    adc.w #$0040
    tax
    sep #$20
    dec.b $90
    bne CheckFreeActor
EndFreeActorSearch:
    rts
FindFreeActorEnd:
.ENDS

; During the last fourteen counts derive frame from half the
; counter. At frame six randomize facing and delay and request 6C.
.BANK 0 SLOT 0
.ORG $6FB5
.SECTION "TickRandomPose" FORCE
TickRandomPose:
    lda.w wObjectInput,y
    cmp.b #$0E
    bcs DecrementPoseDelay
    lsr a
    sta.b $90
    lda.b #$06
    sec
    sbc.b $90
    sta.w wObjectAnim,y
    cmp.b #$06
    bne RedrawRandomPose
    lda.b #$04
    sta.b dpRangeHigh
    lda.b #$00
    stz.b dpRangeLow
    jsr.w RandomRange
    sta.w wObjectFacing,y
    lda.b #$32
    sta.b dpRangeHigh
    lda.b #$14
    stz.b dpRangeLow
    jsr.w RandomRange
    sta.w wObjectInput,y
    lda.b #$6C
    jsr.w SendFieldCue
RedrawRandomPose:
    lda.w wObjectInput,y
    dec a
    sta.w wObjectInput,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    rts
DecrementPoseDelay:
    dec a
    sta.w wObjectInput,y
    rts
TickRandomPoseEnd:
.ENDS

; Walk one tick, then at phase reload use stored pace plus two
; if the task has not retired.
.BANK 0 SLOT 0
.ORG $7001
.SECTION "TickAcceleratedWalk" FORCE
TickAcceleratedWalk:
    jsr.w TickActorWalk
    lda.w wObjectStepTicks,y
    cmp.w wObjectPhase,y
    bne EndAcceleratedWalk
    lda.w wObjectMode,y
    bne EndAcceleratedWalk
    lda.w wObjectSpeeds,y
    and.b #$0F
    inc a
    inc a
    jsr.w SetObjectPace
    lda.w wObjectMode,y
    beq EndAcceleratedWalk
EndAcceleratedWalk:
    rts
TickAcceleratedWalkEnd:
.ENDS

; Shared no-op vector. It does not itself retire the task.
.BANK 0 SLOT 0
.ORG $7021
.SECTION "IgnoreActorTick" FORCE
IgnoreActorTick:
    rts
IgnoreActorTickEnd:
.ENDS

; Rotate X mask right. If low bit set, apply signed delta.
; Correct a single wrap at the map width, including underflow.
.BANK 0 SLOT 0
.ORG $7132
.SECTION "ApplyActorDeltas" FORCE
ApplyActorDeltas:
    lda.w wObjectSteps,y
    lsr a
    sta.w wObjectSteps,y
    bcc ApplyActorDeltaY
    ora.b #$80
    sta.w wObjectSteps,y
    rep #$20
    lda.w wObjectDeltaX,y
    clc
    adc.w wObjectX,y
    sta.w wObjectX,y
    bmi WrapActorLeft
    sec
    sbc.w wMapWidthPx
    bcc EndDeltaX
    sta.w wObjectX,y
    bra EndDeltaX
WrapActorLeft:
    clc
    adc.w wMapWidthPx
    bcc EndDeltaX
    sta.w wObjectX,y
EndDeltaX:
    sep #$20
ApplyActorDeltasEnd:
.ENDS

; Rotate Y mask independently, wrap by height and update the
; draw key on a vertical tick. Leave key unchanged on a clear bit.
.BANK 0 SLOT 0
.ORG $7164
.SECTION "ApplyActorDeltaY" FORCE
ApplyActorDeltaY:
    lda.w wObjectStepsY,y
    lsr a
    sta.w wObjectStepsY,y
    bcc EndActorDeltas
    ora.b #$80
    sta.w wObjectStepsY,y
    rep #$20
    lda.w wObjectDeltaY,y
    clc
    adc.w wObjectY,y
    sta.w wObjectY,y
    bmi WrapActorNorth
    sec
    sbc.w wMapHeightPx
    bcc SetActorDrawKey
    sta.w wObjectY,y
    bra SetActorDrawKey
WrapActorNorth:
    clc
    adc.w wMapHeightPx
    bcc SetActorDrawKey
    sta.w wObjectY,y
SetActorDrawKey:
    lda.w wObjectY,y
    sta.b dpObjectKey
    sep #$20
EndActorDeltas:
    rts
ApplyActorDeltaYEnd:
.ENDS
