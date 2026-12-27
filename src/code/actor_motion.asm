; Low six bits give the repeat count, high two select pan direction.
; Writes slot zero regardless of calling actor.
.BANK 0 SLOT 0
.ORG $5E1F
.SECTION "StartCameraTask" FORCE
StartCameraTask:
    jsr.w ReadActorParameter
    pha
    and.b #$3F
    sta.w wObjectInput
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w wObjectHeading
    jsr.w ForceCameraMotion
    rts
StartCameraTaskEnd:
.ENDS

; Use the argument as duration and sample the stationary footprint.
.BANK 0 SLOT 0
.ORG $5E36
.SECTION "StartActorWait" FORCE
StartActorWait:
    jsr.w ReadActorParameter
    sta.w wObjectInput,y
    lda.b #$18
    sta.w wObjectHeading,y
    jsr.w TestActorTerrain
    jsr.w ProbeObjectStep
    rts
StartActorWaitEnd:
.ENDS

; Draw duration from 05..3C before sampling the stationary cell.
.BANK 0 SLOT 0
.ORG $5E48
.SECTION "StartRandomWait" FORCE
StartRandomWait:
    jsr.w SkipActorOpcode
    lda.b #$3C
    sta.b dpRangeHigh
    lda.b #$05
    sta.b dpRangeLow
    jsr.w RandomRange
    sta.w wObjectInput,y
    lda.b #$18
    sta.w wObjectHeading,y
    jsr.w TestActorTerrain
    jsr.w ProbeObjectStep
    rts
StartRandomWaitEnd:
.ENDS

; Select a less frequent random change of direction.
.BANK 0 SLOT 0
.ORG $5E65
.SECTION "StartLongWander" FORCE
StartLongWander:
    lda.b #$10
    sta.b dpRangeHigh
    bra ReadWanderCount
StartLongWanderEnd:
.ENDS

; Retain current facing unless the roll is one or facing is special.
.BANK 0 SLOT 0
.ORG $5E6B
.SECTION "StartWander" FORCE
StartWander:
    lda.b #$04
    sta.b dpRangeHigh
ReadWanderCount:
    jsr.w ReadActorParameter
    sta.w wObjectInput,y
    lda.w wObjectFacing,y
    cmp.b #$04
    bcs PickWanderHeading
    stz.b dpRangeLow
    jsr.w RandomRange
    cmp.b #$01
    bne KeepWanderHeading
PickWanderHeading:
    lda.b #$03
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    jmp.w StartDirectedWalk
KeepWanderHeading:
    lda.w wObjectFacing,y
    cmp.b #$05
    bcc UseWanderHeading
    sec
    sbc.b #$05
UseWanderHeading:
    jmp.w StartDirectedWalk
StartWanderEnd:
.ENDS

; Head toward leader X or draw a horizontal direction when aligned.
.BANK 0 SLOT 0
.ORG $5E9E
.SECTION "StartHorizontalPursuit" FORCE
StartHorizontalPursuit:
    jsr.w ReadActorParameter
    sta.w wObjectInput,y
    rep #$20
    lda.w wObjectX,y
    cmp.w wObjectX
    sep #$20
    beq PickHorizontalFirst
    bcc PursueEastFirst
    lda.b #$02
    jmp.w StartDirectedWalk
PursueEastFirst:
    lda.b #$03
    jmp.w StartDirectedWalk
PickHorizontalFirst:
    lda.b #$03
    sta.b dpRangeHigh
    lda.b #$02
    sta.b dpRangeLow
    jsr.w RandomRange
    jmp.w StartDirectedWalk
StartHorizontalPursuitEnd:
.ENDS

; Head toward leader Y or draw a vertical direction when aligned.
.BANK 0 SLOT 0
.ORG $5ECA
.SECTION "StartVerticalPursuit" FORCE
StartVerticalPursuit:
    jsr.w ReadActorParameter
    sta.w wObjectInput,y
    rep #$20
    lda.w wObjectY,y
    cmp.w wObjectY
    sep #$20
    beq PickVerticalFirst
    bcc PursueSouthFirst
    lda.b #$00
    jmp.w StartDirectedWalk
PursueSouthFirst:
    lda.b #$01
    jmp.w StartDirectedWalk
PickVerticalFirst:
    lda.b #$01
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    jmp.w StartDirectedWalk
StartVerticalPursuitEnd:
.ENDS

; Keep cardinal facing and take an entire byte as count.
.BANK 0 SLOT 0
.ORG $5EF4
.SECTION "StartFacingArc" FORCE
StartFacingArc:
    jsr.w ReadActorParameter
    sta.w wObjectInput,y
    lda.w wObjectFacing,y
    and.b #$03
    sta.w wObjectFacing,y
    bra PrepareArc
StartFacingArcEnd:
.ENDS

; Unpack a six-bit count and two-bit facing. Redraw if changed.
.BANK 0 SLOT 0
.ORG $5F04
.SECTION "StartDirectedArc" FORCE
StartDirectedArc:
    jsr.w ReadActorParameter
    and.b #$3F
    sta.w wObjectInput,y
    rep #$20
    lda [dpActorInstruction]
    asl a
    asl a
    xba
    sep #$20
    and.b #$03
    cmp.w wObjectFacing,y
    beq PrepareArc
    sta.w wObjectFacing,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
StartDirectedArcEnd:
.ENDS

; Select headings 10..13. Both axis masks are FF. Read signed
; deltas from FF:6670 plus four times the direction.
.BANK 0 SLOT 0
.ORG $5F27
.SECTION "PrepareArc" FORCE
PrepareArc:
    lda.w wObjectFacing,y
    clc
    adc.b #$10
    sta.w wObjectHeading,y
    rep #$20
    and.w #$0003
    asl a
    asl a
    sta.b $90
    lda.w #$FFFF
    sta.w wObjectSteps,y
    lda.w #$0080
    clc
    adc.b $90
    tax
    lda.l PaceDeltas,x
    sta.w wObjectDeltaX,y
    lda.l PaceDeltas+2,x
    sta.w wObjectDeltaY,y
    sep #$20
PrepareArcEnd:
.ENDS

; Phase starts at zero. Unless the arrival override applies,
; delegate a leader step. Otherwise check radius, tile and footprint.
.BANK 0 SLOT 0
.ORG $5F56
.SECTION "CheckArcStep" FORCE
CheckArcStep:
    lda.b #$00
    sta.w wObjectPhase,y
    lda.w wArrivalPhase
    bne CheckActorArc
    cpy.w #$0000
    bne CheckActorArc
    lda.w wObjectTask
    pha
    jsr.w AttemptScriptedLeadStep
    pla
    sta.w wObjectTask
    rts
CheckActorArc:
    jsr.w TestActorRadius
    bcs EndArcCheck
    jsr.w TestActorTerrain
    bne CancelActorArc
    jsr.w ProbeObjectStep
    bcs CancelActorArc
    jsr.w CommitObjectTerrain
EndArcCheck:
    rts
CancelActorArc:
    lda.w wObjectAttr,y
    and.b #$7F
    sta.w wObjectAttr,y
    lda.b #$01
    sta.w wObjectMode,y
    rts
CheckArcStepEnd:
.ENDS

; Select the delta group at FF:66F0 for a single arc.
; A non-lead attempt also checks layer and terrain bits before landing.
.BANK 0 SLOT 0
.ORG $5F92
.SECTION "StartLayerArc" FORCE
StartLayerArc:
    jsr.w SkipActorOpcode
    lda.w wObjectFlags,y
    cmp.b #$40
    beq CancelLayerArc
    lda.w wObjectFacing,y
    clc
    adc.b #$1C
    sta.w wObjectHeading,y
    rep #$20
    and.w #$0003
    asl a
    asl a
    sta.b $90
    lda.w #$FFFF
    sta.w wObjectSteps,y
    lda.w #$0100
    clc
    adc.b $90
    tax
    lda.l PaceDeltas,x
    sta.w wObjectDeltaX,y
    lda.l PaceDeltas+2,x
    sta.w wObjectDeltaY,y
    sep #$20
    lda.b #$00
    sta.w wObjectPhase,y
    lda.b #$01
    sta.w wObjectInput,y
    lda.w wArrivalPhase
    bne CheckLayerArc
    cpy.w #$0000
    bne CheckLayerArc
    lda.w wObjectTask
    pha
    jsr.w AttemptScriptedLeadStep
    pla
    sta.w wObjectTask
    rts
CheckLayerArc:
    jsr.w TestActorRadius
    bcs EndLayerArcCheck
    lda.b #$01
    sta.w wMaskBypass
    jsr.w TestActorTerrainWithMask
    bne CancelLayerArc
    lda.w wObjectFlags,y
    bit.b #$80
    beq CancelLayerArc
    lda.w wTerrain
    bit.b #$40
    bne CancelLayerArc
    lda.w $D8FD
    bit.b #$80
    bne CancelLayerArc
    jsr.w ProbeObjectStep
    bcs CancelLayerArc
    jsr.w CommitObjectTerrain
EndLayerArcCheck:
    rts
CancelLayerArc:
    lda.w wObjectAttr,y
    and.b #$7F
    sta.w wObjectAttr,y
    lda.b #$01
    sta.w wObjectMode,y
    rts
StartLayerArcEnd:
.ENDS

; Clear deltas for a vertical arc at the same cell.
.BANK 0 SLOT 0
.ORG $6026
.SECTION "StartStationaryArc" FORCE
StartStationaryArc:
    jsr.w ReadActorParameter
    sta.w wObjectInput,y
    lda.w wObjectFacing,y
    and.b #$03
    clc
    adc.b #$18
    sta.w wObjectHeading,y
    rep #$20
    lda.w #$FFFF
    sta.w wObjectSteps,y
    lda.w #$0000
    sta.w wObjectDeltaX,y
    sta.w wObjectDeltaY,y
    sep #$20
    jmp.w CheckArcStep
StartStationaryArcEnd:
.ENDS

; Retain facing and use full-byte count with the short deltas.
.BANK 0 SLOT 0
.ORG $604D
.SECTION "StartShortFacingArc" FORCE
StartShortFacingArc:
    jsr.w ReadActorParameter
    sta.w wObjectInput,y
    lda.w wObjectFacing,y
    and.b #$03
    sta.w wObjectFacing,y
    bra PrepareShortArc
StartShortFacingArcEnd:
.ENDS

; Six-bit count, two-bit direction as for the longer arc.
.BANK 0 SLOT 0
.ORG $605D
.SECTION "StartDirectedShortArc" FORCE
StartDirectedShortArc:
    jsr.w ReadActorParameter
    and.b #$3F
    sta.w wObjectInput,y
    rep #$20
    lda [dpActorInstruction]
    asl a
    asl a
    xba
    sep #$20
    and.b #$03
    cmp.w wObjectFacing,y
    beq PrepareShortArc
    sta.w wObjectFacing,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
StartDirectedShortArcEnd:
.ENDS

; Select headings 14..17 and FF:6630 deltas.
.BANK 0 SLOT 0
.ORG $6080
.SECTION "PrepareShortArc" FORCE
PrepareShortArc:
    lda.w wObjectFacing,y
    clc
    adc.b #$14
    sta.w wObjectHeading,y
    rep #$20
    and.w #$0003
    asl a
    asl a
    sta.b $90
    lda.w #$FFFF
    sta.w wObjectSteps,y
    lda.w #$0040
    clc
    adc.b $90
    tax
    lda.l PaceDeltas,x
    sta.w wObjectDeltaX,y
    lda.l PaceDeltas+2,x
    sta.w wObjectDeltaY,y
    sep #$20
    jmp.w CheckArcStep
PrepareShortArcEnd:
.ENDS

; Low six bits give the number of steps, high two the direction.
.BANK 0 SLOT 0
.ORG $60D8
.SECTION "StartPackedWalk" FORCE
StartPackedWalk:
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
StartPackedWalkEnd:
.ENDS

; Apply terrain redirection. Convert diagonal bits to a horizontal
; facing without replacing the heading used for deltas.
.BANK 0 SLOT 0
.ORG $60E8
.SECTION "StartDirectedWalk" FORCE
StartDirectedWalk:
    jsr.w RedirectActorHeading
    sta.w wObjectHeading,y
    cmp.b #$04
    bcc StartFacingWalk
    and.b #$03
    cmp.b #$02
    bcs FaceEastForDiagonal
    lda.b #$02
    bra StartFacingWalk
FaceEastForDiagonal:
    lda.b #$03
StartDirectedWalkEnd:
.ENDS

; Set deltas and handle slot zero, preserving the task ID.
.BANK 0 SLOT 0
.ORG $60FE
.SECTION "StartFacingWalk" FORCE
StartFacingWalk:
    jsr.w PrepareObjectHeading
    lda.w wArrivalPhase
    bne CheckScriptedWalk
    cpy.w #$0000
    bne CheckScriptedWalk
    lda.w wObjectTask
    pha
    jsr.w AttemptScriptedLeadStep
    pla
    sta.w wObjectTask
    rts
StartFacingWalkEnd:
.ENDS

; Skip blocking for task 30 or actor bit 10. A range branch
; preempts the step. Otherwise install terrain and reload phase.
.BANK 0 SLOT 0
.ORG $613C
.SECTION "CheckScriptedWalk" FORCE
CheckScriptedWalk:
    lda.w wObjectTask,y
    cmp.b #$30
    beq SampleScriptedWalk
    lda.w wFieldObjects,y
    and.b #$10
    bne SampleScriptedWalk
    jsr.w TestActorRadius
    bcs EndScriptedWalkCheck
    jsr.w TestActorTerrain
    bne BlockScriptedWalk
    jsr.w ProbeObjectStep
    bcs CancelScriptedWalk
    bra AcceptScriptedWalk
SampleScriptedWalk:
    jsr.w TestActorTerrain
AcceptScriptedWalk:
    jsr.w CommitObjectTerrain
    lda.w wObjectStepTicks,y
    sta.w wObjectPhase,y
EndScriptedWalkCheck:
    rts
CheckScriptedWalkEnd:
.ENDS

; Task 3C tries the next facing on a terrain obstruction only.
; Other failures clear the redraw request and end the command.
.BANK 0 SLOT 0
.ORG $6168
.SECTION "BlockScriptedWalk" FORCE
BlockScriptedWalk:
    lda.w wObjectTask,y
    cmp.b #$3C
    bne CancelScriptedWalk
    lda.w wObjectFacing,y
    inc a
    and.b #$03
    jmp.w StartDirectedWalk
CancelScriptedWalk:
    lda.w wObjectAttr,y
    and.b #$7F
    sta.w wObjectAttr,y
    lda.b #$01
    sta.w wObjectMode,y
    rts
BlockScriptedWalkEnd:
.ENDS

; Same packed argument. A blocked NPC retries this opcode.
.BANK 0 SLOT 0
.ORG $6186
.SECTION "StartRetryWalk" FORCE
StartRetryWalk:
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
    jsr.w RedirectActorHeading
    sta.w wObjectHeading,y
    cmp.b #$04
    bcc PrepareRetryWalk
    and.b #$03
    cmp.b #$02
    bcs FaceRetryEast
    lda.b #$02
    bra PrepareRetryWalk
FaceRetryEast:
    lda.b #$03
PrepareRetryWalk:
    jsr.w PrepareObjectHeading
    lda.w wArrivalPhase
    bne CheckRetryWalk
    cpy.w #$0000
    bne CheckRetryWalk
    lda.w wObjectTask
    pha
    jsr.w AttemptScriptedLeadStep
    pla
    sta.w wObjectTask
    rts
CheckRetryWalk:
    jsr.w TestActorRadius
    bcs EndRetryWalkCheck
    jsr.w TestActorTerrain
    bne RewindBlockedWalk
    jsr.w ProbeObjectStep
    bcs RewindBlockedWalk
    jsr.w CommitObjectTerrain
    lda.w wObjectStepTicks,y
    sta.w wObjectPhase,y
EndRetryWalkCheck:
    rts
StartRetryWalkEnd:
.ENDS

; Back up two bytes and request a new dispatch next frame.
.BANK 0 SLOT 0
.ORG $61DE
.SECTION "RewindBlockedWalk" FORCE
RewindBlockedWalk:
    rep #$20
    lda.w wObjectCursor,y
    dec a
    dec a
    sta.w wObjectCursor,y
    sep #$20
    lda.w wObjectAttr,y
    and.b #$7F
    sta.w wObjectAttr,y
    lda.b #$01
    sta.w wObjectMode,y
    rts
RewindBlockedWalkEnd:
.ENDS

; Add four to the packed direction before redirection.
.BANK 0 SLOT 0
.ORG $61F8
.SECTION "WalkHeadingGroupFour" FORCE
WalkHeadingGroupFour:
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
    ora.b #$04
    jmp.w StartDirectedWalk
WalkHeadingGroupFourEnd:
.ENDS

; Add eight to the packed direction.
.BANK 0 SLOT 0
.ORG $620D
.SECTION "WalkHeadingGroupEight" FORCE
WalkHeadingGroupEight:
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
    ora.b #$08
    jmp.w StartDirectedWalk
WalkHeadingGroupEightEnd:
.ENDS

; Add twelve to the packed direction.
.BANK 0 SLOT 0
.ORG $6222
.SECTION "WalkHeadingGroupTwelve" FORCE
WalkHeadingGroupTwelve:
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
    ora.b #$0C
    jmp.w StartDirectedWalk
WalkHeadingGroupTwelveEnd:
.ENDS

; Select group four but supply current facing to the redirector.
.BANK 0 SLOT 0
.ORG $6237
.SECTION "StrafeGroupFour" FORCE
StrafeGroupFour:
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
    ora.b #$04
    sta.w wObjectHeading,y
    lda.w wObjectFacing,y
    jsr.w RedirectActorHeading
    jmp.w StartFacingWalk
StrafeGroupFourEnd:
.ENDS

; Preserve facing with group eight.
.BANK 0 SLOT 0
.ORG $6255
.SECTION "StrafeGroupEight" FORCE
StrafeGroupEight:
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
    ora.b #$08
    sta.w wObjectHeading,y
    lda.w wObjectFacing,y
    jsr.w RedirectActorHeading
    jmp.w StartFacingWalk
StrafeGroupEightEnd:
.ENDS

; Preserve facing with group twelve.
.BANK 0 SLOT 0
.ORG $6273
.SECTION "StrafeGroupTwelve" FORCE
StrafeGroupTwelve:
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
    ora.b #$0C
    sta.w wObjectHeading,y
    lda.w wObjectFacing,y
    jsr.w RedirectActorHeading
    jmp.w StartFacingWalk
StrafeGroupTwelveEnd:
.ENDS

; Entire operand is count. Mask current facing to a cardinal.
.BANK 0 SLOT 0
.ORG $6291
.SECTION "WalkCurrentFacing" FORCE
WalkCurrentFacing:
    jsr.w ReadActorParameter
    sta.w wObjectInput,y
    lda.w wObjectFacing,y
    and.b #$03
    sta.w wObjectFacing,y
    jmp.w StartDirectedWalk
WalkCurrentFacingEnd:
.ENDS

; Use operand heading for motion and actor facing for display.
.BANK 0 SLOT 0
.ORG $62A2
.SECTION "WalkFacingFixed" FORCE
WalkFacingFixed:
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
    sta.w wObjectHeading,y
    lda.w wObjectFacing,y
    and.b #$03
    sta.w wObjectFacing,y
    jsr.w RedirectActorHeading
    jmp.w StartFacingWalk
WalkFacingFixedEnd:
.ENDS
