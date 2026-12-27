; A supplies facing unless forced by the tile. Mark a changed facing
; dirty, remap diagonal headings and select FF movement deltas from
; pace * 64 + heading * 4. Y indexes the actor and is preserved.
.BANK 0 SLOT 0
.ORG $62C3
.SECTION "PrepareObjectHeading" FORCE
PrepareObjectHeading:
    sta.b $90
    lda.w wObjectSlope,y
    bit.b #$20
    beq UseActorFacing
    lda.w wObjectRedirect,y
    and.b #$03
    bra CompareActorFacing
UseActorFacing:
    lda.b $90
CompareActorFacing:
    cmp.w wObjectFacing,y
    beq SelectHeadingDelta
    sta.w wObjectFacing,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    lda.w wObjectHeading,y
    cmp.b #$04
    bcc SelectHeadingDelta
    cmp.b #$10
    bcs SelectHeadingDelta
    and.b #$02
    lsr a
    ora.b #$02
    sta.w wObjectFacing,y
SelectHeadingDelta:
    lda.w wObjectHeading,y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    sta.b $90
    lda.w wObjectHeading,y
    and.w #$000C
    lsr a
    tax
    lda.l StepAxisMasks,x
    sta.w wObjectSteps,y
    lda.w wObjectPace,y
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b $90
    tax
    lda.l PaceDeltas,x
    sta.w wObjectDeltaX,y
    lda.l PaceDeltas+2,x
    sta.w wObjectDeltaY,y
    sep #$20
    rts
PrepareObjectHeadingEnd:
.ENDS

; Cache three per-pace fields. A is stored whole but the table
; index uses only the low nibble. Y remains the actor offset.
.BANK 0 SLOT 0
.ORG $6876
.SECTION "SetObjectPace" FORCE
SetObjectPace:
    sta.w wObjectPace,y
    rep #$20
    and.w #$000F
    tax
    sep #$20
    lda.l $FF65C3,x
    sta.w wObjectStepWidth,y
    lda.l $FF65CC,x
    sta.w wObjectStepTicks,y
    lda.l $FF65D4,x
    sta.w wFieldObjects+$9,y
    lda.w $D019
    beq ObjectPaceDone
    cpy.w #$0040
    bne ObjectPaceDone
    lda.b #$01
    sta.w $D9F8,y
ObjectPaceDone:
    rts
SetObjectPaceEnd:
.ENDS

; Enter from CheckFieldControls. Suppress input on actions 18 and 19.
; Nonzero movement modes use two alternate handlers.
.BANK 0 SLOT 0
.ORG $7DEF
.SECTION "SelectFieldMoveMode" FORCE
SelectFieldMoveMode:
    lda.w wActionQueue
    cmp.b #$18
    beq ReturnFromFieldControls
    cmp.b #$19
    beq ReturnFromFieldControls
    lda.w wMoveMode
    beq UpdateLeadPace
    cmp.b #$03
    bcc AlternateMoveLow
    jsr.w FinishAlternateExit
    rts
AlternateMoveLow:
    jsr.w FinishActorTakeover
    rts
SelectFieldMoveModeEnd:
.ENDS

; Actor zero. Hold B with a direction to request the next pace
; unless locked. Reflect changes in the running latch at 18.
.BANK 0 SLOT 0
.ORG $7E0B
.SECTION "UpdateLeadPace" FORCE
UpdateLeadPace:
    lda.b #$01
    sta.w wObjectInput
    lda.b dpRunLock
    bne UseWalkingPace
    lda.b dpPadHeld+1
    bit.b #$40
    beq UseWalkingPace
    bit.b #$0F
    beq UseWalkingPace
    lda.w wObjectSpeeds
    and.b #$0F
    inc a
    cmp.w wObjectPace
    beq ContinueLeadRun
    ldy.w #$0000
    jsr.w SetObjectPace
    lda.w wObjectStepWidth
    sta.w wFieldObjects+$2B
    lda.b dpRunActive
    bne LatchLeadRun
    jsr.w MarkLayerActorsDirty
LatchLeadRun:
    lda.b #$01
    sta.b dpRunActive
    bra ApplyTerrainPace
UseWalkingPace:
    lda.b dpRunActive
    beq ResetRunLatch
    jsr.w MarkLayerActorsDirty
ResetRunLatch:
    stz.b dpRunActive
    lda.w wObjectSpeeds
    and.b #$0F
    cmp.w wObjectPace
    beq ApplyTerrainPace
    ldy.w #$0000
    jsr.w SetObjectPace
    lda.w wObjectStepWidth
    sta.w wFieldObjects+$2B
    bra ApplyTerrainPace
ContinueLeadRun:
    lda.b dpRunActive
    bne CheckRunTerrain
    jsr.w MarkLayerActorsDirty
CheckRunTerrain:
    lda.b #$01
    sta.b dpRunActive
    lda.w wObjectFloorFlags
    bit.b #$20
    beq ApplyTerrainPace
    lda.b #$01
    sta.w wSpecialPace
UpdateLeadPaceEnd:
.ENDS

; Terrain can reduce the pace by one or force pace one. The
; special mode selects the extended directions below.
.BANK 0 SLOT 0
.ORG $7E7A
.SECTION "ApplyTerrainPace" FORCE
ApplyTerrainPace:
    lda.w wObjectSlope
    and.b #$90
    cmp.b #$10
    bne CheckSlowTerrain
    lda.w wObjectPace
    beq CheckSlowTerrain
    dec a
    ldy.w #$0000
    jsr.w SetObjectPace
    lda.w wObjectStepWidth
    sta.w wFieldObjects+$2B
CheckSlowTerrain:
    lda.w wObjectFloorFlags
    bit.b #$10
    beq LatchMovementKeys
    lda.b #$02
    sta.w wSpecialPace
    ldy.w #$0000
    lda.b #$01
    jsr.w SetObjectPace
    lda.w wObjectStepWidth
    sta.w wFieldObjects+$2B
ApplyTerrainPaceEnd:
.ENDS

; Stash input and working copy with bit 4 forced high. Clear the
; one-retry latch. The ordinary path always branches to 7EEF.
.BANK 0 SLOT 0
.ORG $7EAF
.SECTION "LatchMovementKeys" FORCE
LatchMovementKeys:
    lda.b dpPadHeld+1
    ora.b #$10
    sta.w wMoveInput
    sta.w wMoveKeys
TestMovementRetry:
    stz.w wMoveRetry
    lda.w wMoveKeys
    bit.b #$10
    bne RunDirectionInput
LatchMovementKeysEnd:
.ENDS

; Choose the first held direction, then reverse the scroll delta
; only for map mode 06.
.BANK 0 SLOT 0
.ORG $7EEF
.SECTION "RunDirectionInput" FORCE
RunDirectionInput:
    jsr.w DecodeMovementKeys
    lda.w $D2D7
    cmp.b #$06
    bne EndDirectionInput
    rep #$20
    lda.w $D967
    eor.w #$FFFF
    inc a
    sta.w $D967
    sep #$20
EndDirectionInput:
    rts
RunDirectionInputEnd:
.ENDS

; Return for a task that must not be replaced by a normal step.
.BANK 0 SLOT 0
.ORG $7F72
.SECTION "SkipLeadStep" FORCE
SkipLeadStep:
    rts
SkipLeadStepEnd:
.ENDS

; Preserve five existing tasks. Special movement uses the heading
; low bits and a table group offset, then sets actor task 0F.
.BANK 0 SLOT 0
.ORG $7F73
.SECTION "BeginLeadStep" FORCE
BeginLeadStep:
    lda.w wObjectTask
    cmp.b #$0F
    beq SkipLeadStep
    cmp.b #$11
    beq SkipLeadStep
    cmp.b #$12
    beq SkipLeadStep
    cmp.b #$1D
    beq SkipLeadStep
    cmp.b #$1E
    beq SkipLeadStep
    lda.w wSpecialPace
    beq BeginNormalStep
    dec a
    beq FirstSpecialPace
    lda.w wObjectHeading
    rep #$20
    and.w #$0003
    asl a
    asl a
    clc
    adc.w #$0040
    bra ReadSpecialDeltas
FirstSpecialPace:
    lda.w wObjectHeading
    rep #$20
    and.w #$0003
    asl a
    asl a
    clc
    adc.w #$0080
ReadSpecialDeltas:
    tax
    lda.l PaceDeltas,x
    sta.w wObjectDeltaX
    lda.l PaceDeltas+2,x
    sta.w wObjectDeltaY
    lda.w #$FFFF
    sta.w wObjectSteps
    sep #$20
    jsr.w CommitObjectTerrain
    stz.w wObjectPhase
    lda.b #$0F
    sta.w wObjectTask
    stz.w wObjectMode
    rts
BeginLeadStepEnd:
.ENDS

; Commit terrain attributes and set task 02 with the current step
; duration. The task runner advances position on subsequent updates.
.BANK 0 SLOT 0
.ORG $7FD6
.SECTION "BeginNormalStep" FORCE
BeginNormalStep:
    jsr.w CommitObjectTerrain
    lda.w wObjectStepTicks
    sta.w wObjectPhase
    lda.b #$02
    sta.w wObjectTask
    stz.w wObjectMode
    rts
BeginNormalStepEnd:
.ENDS

; Stop running. Search active slots 1..31 at stride 40 for class
; 1 or 3 on the contact plane. A match dispatches through AB2E.
.BANK 0 SLOT 0
.ORG $7FFA
.SECTION "TestLeadContact" FORCE
TestLeadContact:
    lda.b dpRunActive
    beq SaveLeadImpact
    jsr.w MarkLayerActorsDirty
    lda.w wObjectAttr
    ora.b #$80
    sta.w wObjectAttr
    stz.b dpRunActive
SaveLeadImpact:
    rep #$20
    lda.b dpContactMask
    sta.w wLastContact
    sep #$20
    ldy.w #$0040
    lda.b #$01
CheckContactActor:
    pha
    lda.w wFieldObjects,y
    beq NextContactActor
    bit.b #$18
    bne NextContactActor
    lda.w wObjectFlags,y
    and.b #$03
    cmp.b #$03
    beq CompareActorImpact
    cmp.b #$01
    bne NextContactActor
CompareActorImpact:
    jsr.w MatchActorContact
    bcs DispatchActorContact
NextContactActor:
    rep #$20
    tya
    clc
    adc.w #$0040
    tay
    sep #$20
    pla
    inc a
    cmp.b #$20
    bne CheckContactActor
    rts
DispatchActorContact:
    pla
    lda.b #$01
    jsr.w RequestActorAction
    rts
TestLeadContactEnd:
.ENDS

; Short branch trampoline for the Down bit.
.BANK 0 SLOT 0
.ORG $804F
.SECTION "BranchMoveSouth" FORCE
BranchMoveSouth:
    jmp.w TryMoveSouth
BranchMoveSouthEnd:
.ENDS

; Resolve Right, Left, Down, Up in that priority. No direction
; returns the actor to the idle pose and stops running.
.BANK 0 SLOT 0
.ORG $8052
.SECTION "DecodeMovementKeys" FORCE
DecodeMovementKeys:
    lsr a
    bcs BranchMoveEast
    lsr a
    bcs BranchMoveWest
    lsr a
    bcs BranchMoveSouth
    lsr a
    bcs TryMoveNorth
    lda.b dpRunActive
    beq IdleLeadActor
    jsr.w MarkLayerActorsDirty
IdleLeadActor:
    stz.b dpRunActive
    lda.w wObjectAnim
    cmp.b #$04
    bcc SetIdlePose
    lda.b #$01
    sta.w wObjectFacing
SetIdlePose:
    lda.w wObjectAnim
    inc a
    and.b #$02
    sta.w wObjectAnim
    lda.b #$01
    sta.w wFieldObjects+$8
    lda.w wObjectAttr
    ora.b #$80
    sta.w wObjectAttr
    rts
DecodeMovementKeysEnd:
.ENDS

; Forward the Right bit to the east test.
.BANK 0 SLOT 0
.ORG $808A
.SECTION "BranchMoveEast" FORCE
BranchMoveEast:
    jmp.w TryMoveEast
BranchMoveEastEnd:
.ENDS

; Forward the Left bit to the west test.
.BANK 0 SLOT 0
.ORG $808D
.SECTION "BranchMoveWest" FORCE
BranchMoveWest:
    jmp.w TryMoveWest
BranchMoveWestEnd:
.ENDS

; Special pace and slope bits override the cardinal heading.
; Pass the adjusted facing to the common vertical test.
.BANK 0 SLOT 0
.ORG $8090
.SECTION "TryMoveNorth" FORCE
TryMoveNorth:
    lda.w wSpecialPace
    beq NorthSlope
    asl a
    asl a
    clc
    adc.b #$0C
    bra SetNorthHeading
NorthSlope:
    lda.w wObjectRedirect
    bit.b #$40
    beq NorthOverride
    bit.b #$80
    beq NorthSlopeWest
    and.b #$04
    clc
    adc.b #$07
    sta.w wObjectHeading
    lda.b #$03
    bra NorthFacingReady
NorthSlopeWest:
    and.b #$04
    clc
    adc.b #$04
    sta.w wObjectHeading
    lda.b #$02
    bra NorthFacingReady
NorthOverride:
    lda.w wRedirectEnabled
    beq FaceNorth
    lda.w wRedirectFlags
    bit.b #$40
    beq FaceNorth
    bit.b #$80
    beq NorthOverrideWest
    and.b #$01
    asl a
    asl a
    clc
    adc.b #$07
    sta.w wObjectHeading
    lda.b #$03
    bra NorthFacingReady
NorthOverrideWest:
    and.b #$01
    asl a
    asl a
    clc
    adc.b #$04
    sta.w wObjectHeading
    lda.b #$02
    bra NorthFacingReady
FaceNorth:
    lda.b #$00
SetNorthHeading:
    sta.w wObjectHeading
    lda.b #$00
NorthFacingReady:
    ldy.w #$0000
    jmp.w CheckVerticalMove
TryMoveNorthEnd:
.ENDS

; On a blocked vertical attempt try at most one horizontal bit.
; Terrain tests may have substituted a direction in the working copy.
.BANK 0 SLOT 0
.ORG $80F8
.SECTION "RetryAlongHorizontal" FORCE
RetryAlongHorizontal:
    lda.w wMoveRetry
    bne VerticalBlocked
    lda.w wMoveKeys
    and.b #$03
    sta.w wMoveKeys
    inc.w wMoveRetry
    lsr a
    bcc RetryLeftKey
    jmp.w TryMoveEast
RetryLeftKey:
    lsr a
    bcc VerticalBlocked
    jmp.w TryMoveWest
VerticalBlocked:
    lda.b dpRunActive
    beq EndBlockedVertical
    jsr.w MarkLayerActorsDirty
    lda.w wObjectAttr
    ora.b #$80
    sta.w wObjectAttr
    stz.b dpRunActive
EndBlockedVertical:
    rts
RetryAlongHorizontalEnd:
.ENDS

; A footprint overlap takes the common actor-contact path.
.BANK 0 SLOT 0
.ORG $8126
.SECTION "VerticalContact" FORCE
VerticalContact:
    jmp.w TestLeadContact
VerticalContactEnd:
.ENDS

; South uses the other side of the vertical slope encoding.
.BANK 0 SLOT 0
.ORG $8129
.SECTION "TryMoveSouth" FORCE
TryMoveSouth:
    lda.w wSpecialPace
    beq SouthSlope
    asl a
    asl a
    clc
    adc.b #$0D
    bra SetSouthHeading
SouthSlope:
    lda.w wObjectRedirect
    bit.b #$20
    beq SouthOverride
    bit.b #$80
    beq SouthSlopeEast
    and.b #$04
    clc
    adc.b #$05
    sta.w wObjectHeading
    lda.b #$02
    bra SouthFacingReady
SouthSlopeEast:
    and.b #$04
    clc
    adc.b #$06
    sta.w wObjectHeading
    lda.b #$03
    bra SouthFacingReady
SouthOverride:
    lda.w wRedirectEnabled
    beq FaceSouth
    lda.w wRedirectFlags
    bit.b #$40
    beq FaceSouth
    bit.b #$80
    beq SouthOverrideEast
    and.b #$01
    asl a
    asl a
    clc
    adc.b #$05
    sta.w wObjectHeading
    lda.b #$02
    bra SouthFacingReady
SouthOverrideEast:
    and.b #$01
    asl a
    asl a
    clc
    adc.b #$06
    sta.w wObjectHeading
    lda.b #$03
    bra SouthFacingReady
FaceSouth:
    lda.b #$01
SetSouthHeading:
    sta.w wObjectHeading
    lda.b #$01
SouthFacingReady:
    ldy.w #$0000
TryMoveSouthEnd:
.ENDS

; Set up actor zero, test terrain first and then occupied bits.
; Bypass clears both tile words and the contact mask.
.BANK 0 SLOT 0
.ORG $818E
.SECTION "CheckVerticalMove" FORCE
CheckVerticalMove:
    jsr.w PrepareObjectHeading
    lda.w wTileBypass
    beq ProbeVerticalTile
    rep #$20
    stz.w wNextContact
    stz.w wTerrain
    stz.w wTerrainFlags
    sep #$20
    jsr.w SelectCameraMotion
    jmp.w BeginLeadStep
VerticalActorBlocked:
    jmp.w VerticalContact
ProbeVerticalTile:
    ldy.w #$0000
    jsr.w TestLeadTerrain
    bne VerticalTileBlocked
    jsr.w ProbeObjectStep
    bcs VerticalActorBlocked
    rep #$20
    lda.b dpContactMask
    sta.w wNextContact
    sep #$20
    jsr.w SelectCameraMotion
    jmp.w BeginLeadStep
VerticalTileBlocked:
    jmp.w RetryAlongHorizontal
CheckVerticalMoveEnd:
.ENDS

; Select a leftward heading from pace, tile flags or map override.
.BANK 0 SLOT 0
.ORG $81CB
.SECTION "TryMoveWest" FORCE
TryMoveWest:
    lda.w wSpecialPace
    beq WestSlope
    asl a
    asl a
    clc
    adc.b #$0E
    bra SetWestHeading
WestSlope:
    lda.w wObjectRedirect
    bit.b #$10
    beq WestOverride
    bit.b #$80
    beq WestSlopeNorth
    and.b #$04
    clc
    adc.b #$05
    bra SetWestHeading
WestSlopeNorth:
    and.b #$04
    clc
    adc.b #$04
    bra SetWestHeading
WestOverride:
    lda.w wRedirectEnabled
    beq FaceWest
    lda.w wRedirectFlags
    bit.b #$20
    beq FaceWest
    bit.b #$80
    beq WestOverrideNorth
    and.b #$01
    asl a
    asl a
    clc
    adc.b #$05
    bra SetWestHeading
WestOverrideNorth:
    and.b #$01
    asl a
    asl a
    clc
    adc.b #$04
    bra SetWestHeading
FaceWest:
    lda.b #$02
SetWestHeading:
    sta.w wObjectHeading
    lda.b #$02
    ldy.w #$0000
    jmp.w CheckHorizontalMove
TryMoveWestEnd:
.ENDS

; A blocked horizontal move can retry Down or Up once.
.BANK 0 SLOT 0
.ORG $821F
.SECTION "RetryAlongVertical" FORCE
RetryAlongVertical:
    lda.w wMoveRetry
    bne HorizontalBlocked
    lda.w wMoveKeys
    and.b #$0C
    sta.w wMoveKeys
    inc.w wMoveRetry
    lsr a
    lsr a
    lsr a
    bcs RetrySouth
    lsr a
    bcs RetryNorth
HorizontalBlocked:
    lda.b dpRunActive
    beq EndBlockedHorizontal
    jsr.w MarkLayerActorsDirty
    lda.w wObjectAttr
    ora.b #$80
    sta.w wObjectAttr
    stz.b dpRunActive
EndBlockedHorizontal:
    rts
RetryAlongVerticalEnd:
.ENDS

; Transfer the two retry directions and contact to their handlers.
.BANK 0 SLOT 0
.ORG $8249
.SECTION "RetrySouth" FORCE
RetrySouth:
    jmp.w TryMoveSouth
RetryNorth:
    jmp.w TryMoveNorth
HorizontalActorBlocked:
    jmp.w TestLeadContact
RetrySouthEnd:
.ENDS

; Select a rightward heading with the corresponding slope variants.
.BANK 0 SLOT 0
.ORG $8252
.SECTION "TryMoveEast" FORCE
TryMoveEast:
    lda.w wSpecialPace
    beq EastSlope
    asl a
    asl a
    clc
    adc.b #$0F
    bra SetEastHeading
EastSlope:
    lda.w wObjectRedirect
    bit.b #$08
    beq EastOverride
    bit.b #$80
    beq EastSlopeSouth
    and.b #$04
    clc
    adc.b #$07
    bra SetEastHeading
EastSlopeSouth:
    and.b #$04
    clc
    adc.b #$06
    bra SetEastHeading
EastOverride:
    lda.w wRedirectEnabled
    beq FaceEast
    lda.w wRedirectFlags
    bit.b #$20
    beq FaceEast
    bit.b #$80
    beq EastOverrideSouth
    and.b #$01
    asl a
    asl a
    clc
    adc.b #$07
    bra SetEastHeading
EastOverrideSouth:
    and.b #$01
    asl a
    asl a
    clc
    adc.b #$06
    bra SetEastHeading
FaceEast:
    lda.b #$03
SetEastHeading:
    sta.w wObjectHeading
    lda.b #$03
    ldy.w #$0000
TryMoveEastEnd:
.ENDS

; Same order as vertical. Success stores the footprint mask and
; calls the direction-dependent update before starting the step.
.BANK 0 SLOT 0
.ORG $82A3
.SECTION "CheckHorizontalMove" FORCE
CheckHorizontalMove:
    jsr.w PrepareObjectHeading
    lda.w wTileBypass
    beq ProbeHorizontalTile
    rep #$20
    stz.w wNextContact
    stz.w wTerrain
    stz.w wTerrainFlags
    sep #$20
    jsr.w SelectCameraMotion
    jmp.w BeginLeadStep
ProbeHorizontalTile:
    ldy.w #$0000
    jsr.w TestLeadTerrain
    bne HorizontalTileBlocked
    jsr.w ProbeObjectStep
    bcs HorizontalActorBlocked
    rep #$20
    lda.b dpContactMask
    sta.w wNextContact
    sep #$20
    jsr.w SelectCameraMotion
    jmp.w BeginLeadStep
HorizontalTileBlocked:
    jmp.w RetryAlongVertical
CheckHorizontalMoveEnd:
.ENDS
