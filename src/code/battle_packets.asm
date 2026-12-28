; Suppression flags can skip either packet. Normal resolution
; sends message seven and checks battle state after playback.
.BANK 2 SLOT 0
.ORG $6652
.SECTION "PresentCommandResult" FORCE
PresentCommandResult:
    lda.b battleActionBits
    bit.b #$A0
    beq PresentCommandResultAt0C
    and.b #$5F
    sta.b battleActionBits
    bra PresentCommandResultAt69
PresentCommandResultAt0C:
    bit.b #$40
    beq PresentCommandResultAt16
    and.b #$BF
    sta.b battleActionBits
    bra PresentCommandResultAt40
PresentCommandResultAt16:
    lda.w wBattleMessage
    cmp.b #$06
    bne PresentCommandResultAt27
    jsl.l RemapGuestResults
    jsl.l PlayBattleStatusEffects
    bra PresentCommandResultAt40
PresentCommandResultAt27:
    jsr.w CaptureStageState
    jsr.w PlaySecondWeaponCue
    jsl.l RunBattleAnimation
    jsl.l EndBattleDemo
    jsl.l PlayBattleStatusEffects
    jsl.l PlayBattleGroupEffect
    jsr.w ShowEnemyStageText
PresentCommandResultAt40:
    lda.b #$07
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l ResetBattleMarkers
    jsr.w ShowGuestModeResults
    jsr.w ShowFirstEnemyExitText
    jsr.w ShowTransformationText
    jsr.w ShowTransformationCue
    jsr.w ResumeBattleStage
    jsr.w AdvanceDuelEnemy
    lda.b battleOutcome
    cmp.b #$00
    bne PresentCommandResultAt69
    jsl.l PlayScriptedBattleEnd
PresentCommandResultAt69:
    lda.b $21
    and.b #$9F
    sta.b $21
    rts
PresentCommandResultEnd:
.ENDS

; Roll the environment change, then populate participants or one subject.
.BANK 2 SLOT 0
.ORG $66C2
.SECTION "FinalizeCommandActors" FORCE
FinalizeCommandActors:
    jsr.w TryActionEnvironment
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    beq FinalizeCommandActorsAt1A
    cmp.b #$05
    beq FinalizeCommandActorsAt1A
    jsr.w IsSideCommand
    bne FinalizeCommandActorsAt1A
    jsr.w FillParticipantFlags
    bra FinalizeCommandActorsAt1D
FinalizeCommandActorsAt1A:
    jsr.w FillSingleActorFlags
FinalizeCommandActorsAt1D:
    jsl.l RemapBattleOrigin
    rts
FinalizeCommandActorsEnd:
.ENDS

; Visit up to five active IDs. The short form stops after the first.
; Flag words start at packet actor plus 10.
.BANK 2 SLOT 0
.ORG $66E4
.SECTION "FillParticipantFlags" FORCE
FillParticipantFlags:
    ldx.b battleCommand
    phx
    ldx.b battleResult
    phx
    ldx.b battleSlot
    phx
    ldx.b battleTarget
    phx
    ldx.b battleActor
    phx
    ldx.w #$0F01
    stx.b battleResult
    ldx.w #$0010
    stx.b battleSlot
    stz.w wBattlePacketCount
    ldx.w #$0000
FillParticipantFlagsLoop1F:
    phx
    lda.w wBattlePacketActor,x
    cmp.b #$FF
    beq FillParticipantFlagsAt4B
    sta.b battleCommandSide
    jsr.w LocateIndividualCommand
    jsr.w LocateBattleActor
    lda.b battleEffectFlags
    bit.b #$80
    bne FillParticipantFlagsAt3C
    ldy.w #$0006
    lda.b #$00
    sta (battleCommand),y
FillParticipantFlagsAt3C:
    jsr.w ClearCommandConcealment
    jsr.w ComputeActorFlags
    inc.w wBattlePacketCount
    ldx.b battleSlot
    inx
    inx
    stx.b battleSlot
FillParticipantFlagsAt4B:
    plx
    inx
    cpx.w #$0001
    bne FillParticipantFlagsAt63
    lda.b battleEffectFlags
    bit.b #$80
    beq FillParticipantFlagsAt63
    and.b #$7F
    sta.b battleEffectFlags
    lda.b #$01
    sta.w wBattlePacketCount
    bra FillParticipantFlagsAt79
FillParticipantFlagsAt63:
    cpx.w #$0005
    bne FillParticipantFlagsLoop1F
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battleCommandSide
    jsr.w LocateSideCommand
    ldy.w #$0006
    lda.b #$00
    sta (battleSlot),y
FillParticipantFlagsAt79:
    plx
    stx.b battleActor
    plx
    stx.b battleTarget
    plx
    stx.b battleSlot
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
    rts
FillParticipantFlagsEnd:
.ENDS

; Set the single actor count and compute one presentation word.
.BANK 2 SLOT 0
.ORG $676D
.SECTION "FillSingleActorFlags" FORCE
FillSingleActorFlags:
    ldx.b battleCommand
    phx
    ldx.b battleResult
    phx
    ldx.b battleSlot
    phx
    ldx.b battleTarget
    phx
    ldx.b battleActor
    phx
    ldx.w #$0F01
    stx.b battleResult
    ldx.w #$0010
    stx.b battleSlot
    lda.w wBattlePacketActor
    sta.b battleCommandSide
    lda.b #$01
    sta.w wBattlePacketCount
    jsr.w LocateIndividualCommand
    jsr.w LocateBattleActor
    ldy.w #$0006
    lda.b #$00
    sta (battleCommand),y
    jsr.w ClearCommandConcealment
    jsr.w ComputeActorFlags
    plx
    stx.b battleActor
    plx
    stx.b battleTarget
    plx
    stx.b battleSlot
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
    rts
FillSingleActorFlagsEnd:
.ENDS

; Revisit each fourteen-byte result, updating status at offset three
; and checking for cancellation of linked orders.
.BANK 2 SLOT 0
.ORG $67B3
.SECTION "FillTargetFlags" FORCE
FillTargetFlags:
    ldx.b battleCommand
    phx
    ldx.b battleResult
    phx
    ldx.b battleSlot
    phx
    ldx.b battleTarget
    phx
    ldx.b battleActor
    phx
    ldx.w #$0F1D
    stx.b battleResult
    ldx.w #$0003
    stx.b battleSlot
    lda.w wBattlePacketResults
    beq FillTargetFlagsAt46
FillTargetFlagsLoop1E:
    pha
    ldy.w #$0000
    lda (battleResult),y
    sta.b battleCommandSide
    jsr.w LocateIndividualCommand
    jsr.w LocateBattleActor
    jsr.w ComputeActorFlags
    jsr.w CancelDisabledOrder
    jsl.l RemapBattleResult
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    pla
    dec a
    bne FillTargetFlagsLoop1E
FillTargetFlagsAt46:
    plx
    stx.b battleActor
    plx
    stx.b battleTarget
    plx
    stx.b battleSlot
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
    rts
FillTargetFlagsEnd:
.ENDS

; Find the affected participant in the side command and invalidate its
; target if removal, a condition or spell suppression prevents the action.
.BANK 2 SLOT 0
.ORG $6809
.SECTION "CancelDisabledOrder" FORCE
CancelDisabledOrder:
    ldx.b battleSlot
    phx
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battleCommandSide
    jsr.w LocateSideCommand
    ldy.w #$0000
    lda (battleSlot),y
    cmp.b #$FF
    beq CancelDisabledOrderAt43
    ldy.w #$0007
    lda (battleSlot),y
    cmp.b #$02
    beq CancelDisabledOrderAt43
    cmp.b #$05
    beq CancelDisabledOrderAt43
    ldy.w #$0005
    lda (battleSlot),y
    and.b #$7F
    cmp.b #$0B
    beq CancelDisabledOrderAt43
    ldy.w #$0000
CancelDisabledOrderLoop31:
    phy
    lda (battleSlot),y
    cmp.b #$FF
    beq CancelDisabledOrderAt3C
    cmp.b battleCommandSide
    beq CancelDisabledOrderAt47
CancelDisabledOrderAt3C:
    ply
    iny
    cpy.w #$0005
    bne CancelDisabledOrderLoop31
CancelDisabledOrderAt43:
    plx
    stx.b battleSlot
    rts
CancelDisabledOrderAt47:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne CancelDisabledOrderAt72
    ldy.w #$0005
    lda (battleActor),y
    bne CancelDisabledOrderAt72
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$0F
    bne CancelDisabledOrderAt72
    ldy.w #$0007
    lda (battleSlot),y
    cmp.b #$04
    bne CancelDisabledOrderAt3C
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$20
    beq CancelDisabledOrderAt3C
CancelDisabledOrderAt72:
    ldy.w #$0005
    lda.b #$0D
    sta (battleSlot),y
    ply
    bra CancelDisabledOrderAt43
CancelDisabledOrderEnd:
.ENDS

; Apply FE flags and conditional pose logic. Set the fallback low bit
; when mask F98E has no matching bits.
.BANK 2 SLOT 0
.ORG $6885
.SECTION "ComputeActorFlags" FORCE
ComputeActorFlags:
    jsl.l SetPrimaryBattleConditions
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    sep #$20
    bne ComputeActorFlagsAt15
    jsl.l AddSecondaryBattleConditions
    jsr.w AddCommandPose
ComputeActorFlagsAt15:
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    bit.w #$F98E
    bne ComputeActorFlagsAt25
    ora.w #$0001
    sta (battleResult),y
ComputeActorFlagsAt25:
    sep #$20
    rts
ComputeActorFlagsEnd:
.ENDS

; Combine pending action, defense, formation and command type.
; A defensive pose replaces both action pose bits.
.BANK 2 SLOT 0
.ORG $68AD
.SECTION "AddCommandPose" FORCE
AddCommandPose:
    lda.w wBattleMessage
    cmp.b #$06
    beq AddCommandPoseAt7C
    ldy.w #$0005
    lda (battleActor),y
    bne AddCommandPoseAt73
    lda.b battleWindowFlags
    bit.b #$40
    bne AddCommandPoseAt73
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$40
    beq AddCommandPoseAt31
    jsr.w CheckOrdinaryCommand
    bne AddCommandPoseAt31
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$0008
    sta (battleResult),y
    sep #$20
    bra AddCommandPoseAt73
AddCommandPoseAt31:
    ldy.w #$0006
    lda (battleCommand),y
    cmp.b #$00
    beq AddCommandPoseAt73
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$7F
    cmp.b #$0C
    bcs AddCommandPoseAt73
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$00
    bne AddCommandPoseAt5D
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$0008
    sta (battleResult),y
    sep #$20
    bra AddCommandPoseAt73
AddCommandPoseAt5D:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$20
    bne AddCommandPoseAtB7
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$0004
    sta (battleResult),y
    sep #$20
AddCommandPoseAt73:
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$0C
    beq AddCommandPoseAtA7
AddCommandPoseAt7C:
    ldy.w #$0005
    lda (battleActor),y
    bne AddCommandPoseAtB7
    ldy.w #$000A
    lda (battleActor),y
    bit.b #$80
    beq AddCommandPoseAt95
    ldy.w #$0006
    lda (battleCommand),y
    cmp.b #$00
    bne AddCommandPoseAtA7
AddCommandPoseAt95:
    ldy.w #$000A
    lda (battleActor),y
    bit.b #$40
    beq AddCommandPoseAtB7
    ldy.w #$0006
    lda (battleCommand),y
    cmp.b #$00
    bne AddCommandPoseAtB7
AddCommandPoseAtA7:
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    and.w #$FFF3
    ora.w #$0002
    sta (battleResult),y
    sep #$20
AddCommandPoseAtB7:
    rts
AddCommandPoseEnd:
.ENDS

; For an offensive action clear actor byte nine bit 20 unless inhibited.
.BANK 2 SLOT 0
.ORG $6965
.SECTION "ClearCommandConcealment" FORCE
ClearCommandConcealment:
    lda.b battleModeBits
    bit.b #$80
    beq ClearCommandConcealmentAt0C
    and.b #$7F
    sta.b battleModeBits
    bra ClearCommandConcealmentAt21
ClearCommandConcealmentAt0C:
    jsr.w LocateBattleAction
    ldy.w #$0005
    lda [battleData],y
    bit.b #$04
    beq ClearCommandConcealmentAt21
    ldy.w #$0009
    lda (battleActor),y
    and.b #$DF
    sta (battleActor),y
ClearCommandConcealmentAt21:
    rts
ClearCommandConcealmentEnd:
.ENDS

; The high bit selects 1597 instead of 153D. Low bits multiply by fifteen.
.BANK 2 SLOT 0
.ORG $6987
.SECTION "LocateIndividualCommand" FORCE
LocateIndividualCommand:
    lda.b battleCommandSide
    and.b #$7F
    sta.b battleRandomLow
    lda.b #$0F
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    lda.b battleCommandSide
    bit.b #$80
    bne LocateIndividualCommandAt1A
    ldx.w #$153D
    bra LocateIndividualCommandAt1D
LocateIndividualCommandAt1A:
    ldx.w #$1597
LocateIndividualCommandAt1D:
    rep #$20
    txa
    clc
    adc.b battleDividend
    sta.b battleCommand
    sep #$20
    rts
LocateIndividualCommandEnd:
.ENDS

; Nonzero lock time suppresses changes. Action byte 0B bit seven bypasses
; the one-in-four roll. Pass the remaining seven bits to FE.
.BANK 2 SLOT 0
.ORG $69AF
.SECTION "TryActionEnvironment" FORCE
TryActionEnvironment:
    lda.b battleLockTurns
    bne TryActionEnvironmentAt2F
    jsr.w LocateBattleAction
    ldy.w #$000B
    lda [battleData],y
    bit.b #$80
    bne TryActionEnvironmentAt1D
    stz.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    bne TryActionEnvironmentAt2F
TryActionEnvironmentAt1D:
    lda.b #$00
    xba
    ldy.w #$000B
    lda [battleData],y
    beq TryActionEnvironmentAt2F
    and.b #$7F
    sta.b battleWorkA
    jsl.l ChangeBattleEnvironment
TryActionEnvironmentAt2F:
    rts
TryActionEnvironmentEnd:
.ENDS
