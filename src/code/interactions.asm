; Priority A, X, Select, Start on the repeat word. Movement runs
; after this handler unless the command consumes the held directions.
.BANK 0 SLOT 0
.ORG $A7C4
.SECTION "CheckFieldButtons" FORCE
CheckFieldButtons:
    lda.w wPadRepeat
    bit.b #$80
    bne InteractWithField
    bit.b #$40
    bne TryFieldCancelAction
    lda.w wPadRepeat+$1
    bit.b #$20
    bne RequestFieldMenu
    bit.b #$10
    bne JumpFieldPause
    rts
JumpFieldPause:
    jmp.w PauseField
CheckFieldButtonsEnd:
.ENDS

; Reject task 30 on an active actor or a busy leader, then
; enqueue the map-specific word unless it is FFFF.
.BANK 0 SLOT 0
.ORG $A7DE
.SECTION "TryFieldCancelAction" FORCE
TryFieldCancelAction:
    lda.b #$20
    sta.b dpEventArgument
    ldx.w #$0000
CheckCancelTask:
    lda.w wFieldObjects,x
    beq NextCancelTask
    lda.w wObjectTask,x
    cmp.b #$30
    beq CancelActionDone
NextCancelTask:
    rep #$20
    txa
    clc
    adc.w #$0040
    tax
    sep #$20
    dec.b dpEventArgument
    bne CheckCancelTask
    lda.w wObjectTask
    bne CancelActionDone
    rep #$20
    lda.w wFieldCancelAction
    cmp.w #$FFFF
    beq NoCancelAction
    lda.b dpPadHeld
    sta.w wPadPrevious
    lda.w wFieldCancelAction
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    sep #$20
    lda.b #$15
    sta.w wPadRepeatDelay
    stz.b dpPadHeld+1
CancelActionDone:
    rts
NoCancelAction:
    sep #$20
    rts
TryFieldCancelActionEnd:
.ENDS

; Only while the action queue is empty. Test actors first. If no
; new action is pending, test the facing cell.
.BANK 0 SLOT 0
.ORG $A829
.SECTION "InteractWithField" FORCE
InteractWithField:
    lda.w wActionQueue
    cmp.b #$FF
    bne EndInteraction
    jsr.w FindFacingActor
    lda.w wActionQueue
    cmp.b #$FF
    bne EndInteraction
    jsr.w SearchFacingCell
EndInteraction:
    rts
InteractWithFieldEnd:
.ENDS

; Select enqueues 1217 unless forbidden by map flags or a pending
; action. Play the rejection effect when forbidden.
.BANK 0 SLOT 0
.ORG $A83E
.SECTION "RequestFieldMenu" FORCE
RequestFieldMenu:
    lda.w wMapOptions
    and.b #$04
    bne FieldMenuForbidden
    lda.w wActionQueue
    cmp.b #$FF
    bne MenuRequestDone
    ldy.w #$FFFF
    rep #$20
    lda.w #$1217
    jsr.w EnqueueFieldAction
    sep #$20
MenuRequestDone:
    rts
FieldMenuForbidden:
    lda.b #$FF
    jsr.w SendFieldLevel
    lda.b #$01
    jsr.w SendFieldCue
    rts
RequestFieldMenuEnd:
.ENDS

; Lower brightness, inhibit play time and process transfer frames
; until Start repeats. Restore the previous clock inhibit value.
.BANK 0 SLOT 0
.ORG $A865
.SECTION "PauseField" FORCE
PauseField:
    lda.b #$FF
    jsr.w SendFieldLevel
    lda.b #$06
    jsr.w SendFieldCue
    lda.b #$0A
    sta.w $0084
    inc.b $8B
    lda.w wInhibitClock
    pha
    inc.w wInhibitClock
WaitPauseKey:
    jsl.l RunTransferFrame
    lda.w wPadRepeat+$1
    bit.b #$10
    beq WaitPauseKey
    lda.b #$FF
    jsr.w SendFieldLevel
    lda.b #$06
    jsr.w SendFieldCue
    lda.b #$0F
    sta.w $0084
    stz.b $8B
    pla
    sta.w wInhibitClock
    rts
PauseFieldEnd:
.ENDS

; Probe a tile eight pixels ahead. On eligible terrain search a
; zero-terminated list of eight-byte records covering four cells per axis.
.BANK 0 SLOT 0
.ORG $A8FB
.SECTION "SearchFacingCell" FORCE
SearchFacingCell:
    lda.w wObjectFacing
    rep #$20
    and.w #$0003
    asl a
    asl a
    tax
    lda.w wObjectX
    clc
    adc.l FacingDeltas,x
    lsr a
    lsr a
    lsr a
    sta.b dpTileX
    lda.w wObjectY
    clc
    adc.l FacingDeltas+2,x
    lsr a
    lsr a
    lsr a
    sta.b dpTileY
    sep #$20
    jsr.w ReadTerrainCell
    lda.w wTerrainFlags
    bit.b #$80
    bne CheckOtherInteraction
    bit.b #$04
    beq CheckOtherInteraction
    ldx.w #$0000
CheckChestBounds:
    lda.w wChests,x
    beq CheckOtherInteraction
    lda.w wChests+3,x
    dec a
    cmp.b dpTileX
    bcs NextChestRecord
    clc
    adc.b #$04
    cmp.b dpTileX
    bcc NextChestRecord
    lda.w wChests+4,x
    dec a
    cmp.b dpTileY
    bcs NextChestRecord
    clc
    adc.b #$04
    cmp.b dpTileY
    bcc NextChestRecord
    bra OpenFieldChest
NextChestRecord:
    rep #$20
    txa
    clc
    adc.w #$0008
    tax
    sep #$20
    bra CheckChestBounds
CheckOtherInteraction:
    lda.b #$FE
    jsr.w ReadEventFlag
    cmp.b #$00
    beq NoTileInteraction
    lda.w wTerrain
    bit.b #$20
    beq NoTileInteraction
    and.b #$C0
    cmp.b #$C0
    beq NoTileInteraction
    jsr.w LeaveAlternateActor
NoTileInteraction:
    rts
SearchFacingCellEnd:
.ENDS

; Save the record index and content key, ask the FF service to
; check it, then dispatch by bits 3..2. One type enqueues its own word.
.BANK 0 SLOT 0
.ORG $A97E
.SECTION "OpenFieldChest" FORCE
OpenFieldChest:
    stz.b dpPadHeld+1
    rep #$20
    txa
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wChestIndex
    lda.w wChests+2,x
    sta.w wChestPayload
    jsl.l ReadChestFlagLong
    bne EndChestInteraction
    lda.b #$FF
    jsr.w SendFieldLevel
    lda.w wChestSound
    jsr.w SendFieldCue
    lda.w wChestStage
    inc a
    phx
    jsl.l DrawChestStageLong
    plx
    lda.w wChests,x
    and.b #$0C
    beq GiveChestFunds
    lsr a
    lsr a
    dec a
    beq SelectChestMultiplier
    dec a
    beq QueueChestAction
EndChestInteraction:
    rts
QueueChestAction:
    rep #$20
    lda.w wChests+5,x
    phy
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    ply
    sep #$20
    rts
OpenFieldChestEnd:
.ENDS

; Multiply an eight-bit count by 1, 10, 100 or 1000. Pass the
; 24-bit result at EF01 through action 08 with argument 02.
.BANK 0 SLOT 0
.ORG $A9CC
.SECTION "GiveChestFunds" FORCE
GiveChestFunds:
    jmp.w GiveChestItem
SelectChestMultiplier:
    lda.w wChests+1,x
    sta.b dpEventArgument
    stz.b $8E
    lda.w wChests,x
    and.b #$03
    beq ChestOnes
    dec a
    beq ChestTens
    dec a
    beq ChestHundreds
    rep #$20
    lda.w #$03E8
    sta.b $90
    bra MultiplyChestReward
ChestOnes:
    rep #$20
    lda.w #$0001
    sta.b $90
    bra MultiplyChestReward
ChestTens:
    rep #$20
    lda.w #$000A
    sta.b $90
    bra MultiplyChestReward
ChestHundreds:
    rep #$20
    lda.w #$0064
    sta.b $90
    bra MultiplyChestReward
MultiplyChestReward:
    stz.b $93
    lda.w #$0000
AddChestUnit:
    clc
    adc.b $90
    bcc NextChestUnit
    inc.b $93
NextChestUnit:
    dec.b dpEventArgument
    bne AddChestUnit
    sta.w $EF01
    sep #$20
    lda.b $93
    sta.w $EF03
    rep #$20
    lda.w #$0208
    phy
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    ply
    sep #$20
    rts
GiveChestFundsEnd:
.ENDS

; Copy the item parameter to EF01 for action 08 with argument 01.
.BANK 0 SLOT 0
.ORG $AA31
.SECTION "GiveChestItem" FORCE
GiveChestItem:
    lda.w wChests+1,x
    sta.w $EF01
    rep #$20
    lda.w #$0108
    phy
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    ply
    sep #$20
    rts
GiveChestItemEnd:
.ENDS

; Latch pad state. Project the leader footprint one bit horizontally
; or one row vertically and adjust the plane byte when it spills.
.BANK 0 SLOT 0
.ORG $AA47
.SECTION "FindFacingActor" FORCE
FindFacingActor:
    rep #$20
    lda.b dpPadHeld
    sta.w wPadPrevious
    sep #$20
    lda.b #$15
    sta.w wPadRepeatDelay
    rep #$20
    lda.w wNextContact
    sta.w wLastContact
    lda.w wShapePlaneIndex
    sta.b dpContactIndex
    sep #$20
    lda.w wObjectFacing
    and.b #$03
    beq ProjectContactUp
    dec a
    beq ProjectContactDown
    dec a
    beq ProjectContactLeft
    rep #$20
    lda.w #$0000
    asl.w wLastContact
    rol a
    beq ScanInteractionSlots
    inc.b dpContactIndex
    sep #$20
    pha
    lda.w $D8F1
    sta.w wLastContact
    pla
    sta.w $D8F1
    bra ScanInteractionSlots
ProjectContactLeft:
    rep #$20
    lda.w #$0000
    lsr.w wLastContact
    ror a
    beq ScanInteractionSlots
    dec.b dpContactIndex
    sep #$20
    xba
    pha
    lda.w wLastContact
    sta.w $D8F1
    pla
    sta.w wLastContact
    bra ScanInteractionSlots
ProjectContactUp:
    rep #$20
    lda.b dpContactIndex
    sec
    sbc.w wPlaneStride
    bcs StoreUpperPlaneIndex
    sta.b dpContactIndex
    lda.w wPlaneCells
    lsr a
    lsr a
    lsr a
    clc
    adc.b dpContactIndex
StoreUpperPlaneIndex:
    sta.b dpContactIndex
    sep #$20
    bra ScanInteractionSlots
ProjectContactDown:
    rep #$20
    lda.b dpContactIndex
    clc
    adc.w wPlaneStride
    sta.b dpContactIndex
    lda.w wPlaneCells
    lsr a
    lsr a
    lsr a
    cmp.b dpContactIndex
    bcs ScanInteractionSlots
    sta.b dpContactMask
    lda.b dpContactIndex
    sec
    sbc.b dpContactMask
    sta.b dpContactIndex
    sep #$20
FindFacingActorEnd:
.ENDS

; Skip inactive, excluded and class 2 actors. Type FD also requires
; matching low X bytes. A successful selection consumes direction input.
.BANK 0 SLOT 0
.ORG $AAE4
.SECTION "ScanInteractionSlots" FORCE
ScanInteractionSlots:
    sep #$20
    ldy.w #$0040
    lda.b #$01
CheckInteractionActor:
    pha
    lda.w wFieldObjects,y
    beq AdvanceInteractionActor
    bit.b #$18
    bne AdvanceInteractionActor
    lda.w wObjectFlags,y
    and.b #$03
    cmp.b #$02
    beq AdvanceInteractionActor
    jsr.w MatchActorContact
    bcs CheckSpecialActor
AdvanceInteractionActor:
    rep #$20
    tya
    clc
    adc.w #$0040
    tay
    sep #$20
    pla
    inc a
    cmp.b #$20
    bne CheckInteractionActor
    rts
CheckSpecialActor:
    lda.w wObjectKind,y
    cmp.b #$FD
    bne ActivateActor
    lda.w wObjectX,y
    cmp.w wObjectX
    bne IgnoreSpecialActor
ActivateActor:
    pla
    lda.b #$01
    jsr.w RequestActorAction
    stz.b dpPadHeld+1
    rts
IgnoreSpecialActor:
    pla
    rts
ScanInteractionSlotsEnd:
.ENDS

; Save the interaction tag, enqueue the slot word at offset 38 if
; allowed, and turn the actor or leader to face the other participant.
.BANK 0 SLOT 0
.ORG $AB2E
.SECTION "RequestActorAction" FORCE
RequestActorAction:
    sta.w wActionTag
    lda.w wEventFadeBusy
    bne ReturnActorAction
    lda.w wActionQueue
    cmp.b #$FF
    bne ReturnActorAction
    rep #$20
    lda.w wObjectEvent,y
    pha
    jsr.w EnqueueFieldAction
    pla
    sep #$20
    cmp.b #$18
    beq ReturnActorAction
    cmp.b #$19
    beq ReturnActorAction
    lda.w wObjectFlags,y
    and.b #$08
    bne ReturnActorAction
    lda.w wObjectFacing,y
    sta.w wEventFacing
    lda.w wActionTag
    bne TurnTargetActor
    lda.w wObjectFacing,y
    and.b #$03
    eor.b #$01
    sta.w wObjectFacing
    bra ResetActorPose
TurnTargetActor:
    lda.w wObjectFacing
    and.b #$03
    eor.b #$01
    sta.w wObjectFacing,y
ResetActorPose:
    lda.b #$00
    sta.w wObjectAnim,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
ReturnActorAction:
    rts
RequestActorActionEnd:
.ENDS
