; Two sweeps over party then enemies. Append only successful results
; and recheck battle state after each nonempty packet.
.BANK 2 SLOT 0
.ORG $D464
.SECTION "ProcessPeriodicDamage" FORCE
ProcessPeriodicDamage:
    stz.b battleEffectIndex
ProcessPeriodicDamageLoop02:
    jsl.l ClearBattlePacket
    lda.b #$06
    sta.w wBattleMessage
    ldx.w #$153D
    stx.b battleCommand
    ldx.w #$0F1D
    stx.b battleResult
    ldx.w #$2280
    stx.b battleActor
    stz.b battleWorkA
ProcessPeriodicDamageLoop1C:
    lda.b battleWorkA
    pha
    ldy.w #$0000
    lda.b battleWorkA
    ora.b #$00
    sta (battleResult),y
    jsr.w CanTakePeriodicDamage
    bne ProcessPeriodicDamageAt54
    lda.b battleEffectIndex
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jsr (PeriodicDamageHandlers,x)
    bne ProcessPeriodicDamageAt54
    ldx.w #$0003
    stx.b battleSlot
    jsr.w ComputeActorFlags
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    inc.w wBattlePacketResults
ProcessPeriodicDamageAt54:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    inc a
    sta.b battleWorkA
    cmp.b battlePartySize
    bne ProcessPeriodicDamageLoop1C
    ldx.w #$1597
    stx.b battleCommand
    ldx.w #$2000
    stx.b battleActor
    stz.b battleWorkA
ProcessPeriodicDamageLoop7C:
    lda.b battleWorkA
    pha
    ldy.w #$0000
    lda.b battleWorkA
    ora.b #$80
    sta (battleResult),y
    jsr.w CanTakePeriodicDamage
    bne ProcessPeriodicDamageAtB4
    lda.b battleEffectIndex
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jsr (PeriodicDamageHandlers,x)
    bne ProcessPeriodicDamageAtB4
    ldx.w #$0003
    stx.b battleSlot
    jsr.w ComputeActorFlags
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    inc.w wBattlePacketResults
ProcessPeriodicDamageAtB4:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    inc a
    sta.b battleWorkA
    cmp.b battleEnemyCount
    bne ProcessPeriodicDamageLoop7C
    lda.w wBattlePacketResults
    beq ProcessPeriodicDamageAtE4
    jsr.w PresentCommandResult
    jsr.w CheckLastMemberAction
    jsr.w RefreshBattleFormation
    lda.b battleFlags
    bit.b #$01
    bne ProcessPeriodicDamageAtEF
ProcessPeriodicDamageAtE4:
    inc.b battleEffectIndex
    lda.b battleEffectIndex
    cmp.b #$02
    beq ProcessPeriodicDamageAtEF
    jmp.w ProcessPeriodicDamageLoop02
ProcessPeriodicDamageAtEF:
    rts
ProcessPeriodicDamageEnd:
.ENDS

; Require field four and exclude class seven.
.BANK 2 SLOT 0
.ORG $D558
.SECTION "ApplyFieldDamage" FORCE
ApplyFieldDamage:
    lda.b battleEnvironment
    and.b #$07
    cmp.b #$04
    bne ApplyFieldDamageAt1D
    ldy.w #$0004
    lda (battleActor),y
    and.b #$07
    cmp.b #$07
    beq ApplyFieldDamageAt1D
    jsr.w ComputePeriodicDamage
    jsr.w DamageCurrentActor
    lda.b #$00
    bra ApplyFieldDamageAt1F
ApplyFieldDamageAt1D:
    lda.b #$FF
ApplyFieldDamageAt1F:
    rts
ApplyFieldDamageEnd:
.ENDS

; Status byte six bit 40 enables the second damage pass.
.BANK 2 SLOT 0
.ORG $D578
.SECTION "ApplyConditionDamage" FORCE
ApplyConditionDamage:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$40
    beq ApplyConditionDamageAt13
    jsr.w ComputePeriodicDamage
    jsr.w DamageCurrentActor
    lda.b #$00
    bra ApplyConditionDamageAt15
ApplyConditionDamageAt13:
    lda.b #$FF
ApplyConditionDamageAt15:
    rts
ApplyConditionDamageEnd:
.ENDS

; Resolve the current command against its own actor.
.BANK 2 SLOT 0
.ORG $D58E
.SECTION "DamageCurrentActor" FORCE
DamageCurrentActor:
    ldx.b battleActor
    stx.b battleTarget
    ldy.w #$0000
    lda (battleCommand),y
    ldy.w #$0005
    sta (battleCommand),y
    jsr.w ApplyBattleDamage
    jsr.w CheckBattleEnd
    rts
DamageCurrentActorEnd:
.ENDS

; Two sweeps for passive and formation healing, each with its own
; result count, display and exit check.
.BANK 2 SLOT 0
.ORG $D5A3
.SECTION "ProcessPeriodicRecovery" FORCE
ProcessPeriodicRecovery:
    stz.b battleEffectIndex
ProcessPeriodicRecoveryLoop02:
    jsl.l ClearBattlePacket
    lda.b #$06
    sta.w wBattleMessage
    ldx.w #$153D
    stx.b battleCommand
    ldx.w #$0F1D
    stx.b battleResult
    ldx.w #$2280
    stx.b battleActor
    stz.b battleWorkA
ProcessPeriodicRecoveryLoop1C:
    lda.b battleWorkA
    pha
    ldy.w #$0000
    lda.b battleWorkA
    ora.b #$00
    sta (battleResult),y
    jsr.w CanReceivePeriodicRecovery
    bne ProcessPeriodicRecoveryAt54
    lda.b battleEffectIndex
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jsr (PeriodicRecoveryHandlers,x)
    bne ProcessPeriodicRecoveryAt54
    ldx.w #$0003
    stx.b battleSlot
    jsr.w ComputeActorFlags
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    inc.w wBattlePacketResults
ProcessPeriodicRecoveryAt54:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    inc a
    sta.b battleWorkA
    cmp.b battlePartySize
    bne ProcessPeriodicRecoveryLoop1C
    ldx.w #$1597
    stx.b battleCommand
    ldx.w #$2000
    stx.b battleActor
    stz.b battleWorkA
ProcessPeriodicRecoveryLoop7C:
    lda.b battleWorkA
    pha
    ldy.w #$0000
    lda.b battleWorkA
    ora.b #$80
    sta (battleResult),y
    jsr.w CanReceivePeriodicRecovery
    bne ProcessPeriodicRecoveryAtB4
    lda.b battleEffectIndex
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jsr (PeriodicRecoveryHandlers,x)
    bne ProcessPeriodicRecoveryAtB4
    ldx.w #$0003
    stx.b battleSlot
    jsr.w ComputeActorFlags
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    inc.w wBattlePacketResults
ProcessPeriodicRecoveryAtB4:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    inc a
    sta.b battleWorkA
    cmp.b battleEnemyCount
    bne ProcessPeriodicRecoveryLoop7C
    lda.w wBattlePacketResults
    beq ProcessPeriodicRecoveryAtE4
    jsr.w PresentCommandResult
    jsr.w CheckLastMemberAction
    jsr.w RefreshBattleFormation
    lda.b battleFlags
    bit.b #$01
    bne ProcessPeriodicRecoveryAtEF
ProcessPeriodicRecoveryAtE4:
    inc.b battleEffectIndex
    lda.b battleEffectIndex
    cmp.b #$02
    beq ProcessPeriodicRecoveryAtEF
    jmp.w ProcessPeriodicRecoveryLoop02
ProcessPeriodicRecoveryAtEF:
    rts
ProcessPeriodicRecoveryEnd:
.ENDS

; Equipment flag 10 bypasses the FE environment test.
.BANK 2 SLOT 0
.ORG $D697
.SECTION "TryPassiveRecovery" FORCE
TryPassiveRecovery:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$10
    bne TryPassiveRecoveryAt0F
    jsl.l CompareBattleEnvironment
    bne TryPassiveRecoveryAt19
TryPassiveRecoveryAt0F:
    jsr.w ComputePassiveRecovery
    jsr.w HealCurrentActor
    lda.b #$00
    bra TryPassiveRecoveryAt1B
TryPassiveRecoveryAt19:
    lda.b #$FF
TryPassiveRecoveryAt1B:
    rts
TryPassiveRecoveryEnd:
.ENDS

; Party only. Formation one uses the standing-member formula.
; Flag 80 in other formations enables condition recovery.
.BANK 2 SLOT 0
.ORG $D6B3
.SECTION "TryFormationRecovery" FORCE
TryFormationRecovery:
    ldx.b battleActor
    cpx.w #$2280
    bcc TryFormationRecoveryAt3F
    lda.w wBattleMode
    cmp.b #$12
    bne TryFormationRecoveryAt14
    lda.b battleOrderFlags
    bit.b #$02
    bne TryFormationRecoveryAt3F
TryFormationRecoveryAt14:
    lda.w wBattleFormation
    cmp.b #$01
    bne TryFormationRecoveryAt2F
    lda.b battleFormationEffect
    bit.b #$40
    beq TryFormationRecoveryAt3F
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$80
    bne TryFormationRecoveryAt3F
    jsr.w ComputeFormationRecovery
    bra TryFormationRecoveryAt38
TryFormationRecoveryAt2F:
    lda.b battleFormationEffect
    bit.b #$80
    beq TryFormationRecoveryAt3F
    jsr.w ComputeConditionRecovery
TryFormationRecoveryAt38:
    jsr.w HealCurrentActor
    lda.b #$00
    bra TryFormationRecoveryAt41
TryFormationRecoveryAt3F:
    lda.b #$FF
TryFormationRecoveryAt41:
    rts
TryFormationRecoveryEnd:
.ENDS

; Use the current actor as the recovery destination.
.BANK 2 SLOT 0
.ORG $D6F5
.SECTION "HealCurrentActor" FORCE
HealCurrentActor:
    ldx.b battleActor
    stx.b battleTarget
    jsr.w RestoreCombatHP
    rts
HealCurrentActorEnd:
.ENDS

; Reject absent, removed and high-status targets.
.BANK 2 SLOT 0
.ORG $D6FD
.SECTION "CanTakePeriodicDamage" FORCE
CanTakePeriodicDamage:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne CanTakePeriodicDamageAt10
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$C0
CanTakePeriodicDamageAt10:
    rts
CanTakePeriodicDamageEnd:
.ENDS

; The second pass can include downed members.
.BANK 2 SLOT 0
.ORG $D70E
.SECTION "CanReceivePeriodicRecovery" FORCE
CanReceivePeriodicRecovery:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne CanReceivePeriodicRecoveryAt1F
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$40
    bne CanReceivePeriodicRecoveryAt1F
    lda.b battleEffectIndex
    cmp.b #$01
    beq CanReceivePeriodicRecoveryAt1F
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$80
CanReceivePeriodicRecoveryAt1F:
    rts
CanReceivePeriodicRecoveryEnd:
.ENDS

; Maximum HP over eight plus FE:3175 minus twice adjusted endurance.
; Clamp to zero through 999.
.BANK 2 SLOT 0
.ORG $D72E
.SECTION "ComputePeriodicDamage" FORCE
ComputePeriodicDamage:
    lda.l $FE3175
    sta.b battleTerm
    stz.b $8D
    ldy.w #$0021
    lda (battleActor),y
    sta.b battleWorkWord
    stz.b $8B
    ldy.w #$0010
    lda (battleActor),y
    clc
    adc.b battleWorkWord
    jsr.w CapCombatStat
    rep #$20
    and.w #$00FF
    asl a
    sta.b battleWorkWord
    ldy.w #$0016
    lda (battleActor),y
    jsr.w ShiftBattleRightThree
    clc
    adc.b battleTerm
    cmp.b battleWorkWord
    bcs ComputePeriodicDamageAt38
    lda.w #$0000
    bra ComputePeriodicDamageAt3B
ComputePeriodicDamageAt38:
    sec
    sbc.b battleWorkWord
ComputePeriodicDamageAt3B:
    cmp.w #$03E7
    beq ComputePeriodicDamageAt45
    bcc ComputePeriodicDamageAt45
    lda.w #$03E7
ComputePeriodicDamageAt45:
    sta.b battleDamage
    sep #$20
    rts
ComputePeriodicDamageEnd:
.ENDS

; Multiply a quarter endurance by maximum HP over 32.
; Cap at one tenth of maximum HP.
.BANK 2 SLOT 0
.ORG $D778
.SECTION "ComputePassiveRecovery" FORCE
ComputePassiveRecovery:
    ldy.w #$0021
    lda (battleActor),y
    sta.b battleDividend
    stz.b $C5
    ldy.w #$0010
    lda (battleActor),y
    clc
    adc.b battleDividend
    jsr.w CapCombatStat
    sta.b battleDividend
    rep #$20
    lsr.b battleDividend
    lsr.b battleDividend
    ldy.w #$0016
    lda (battleActor),y
    jsr.w ShiftBattleRightFive
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDamage
    ldy.w #$0016
    lda (battleActor),y
    sta.b battleDividend
    sep #$20
    lda.b #$0A
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    rep #$20
    lda.b battleDamage
    cmp.b battleDivisor
    beq ComputePassiveRecoveryAt49
    bcc ComputePassiveRecoveryAt49
    lda.b battleDivisor
ComputePassiveRecoveryAt49:
    sta.b battleDamage
    sep #$20
    rts
ComputePassiveRecoveryEnd:
.ENDS

; Add the low formation multiplier times a level term to maximum HP
; over 32 and limit the result to 99.
.BANK 2 SLOT 0
.ORG $D7C6
.SECTION "ComputeFormationRecovery" FORCE
ComputeFormationRecovery:
    lda.b battleFormationEffect
    and.b #$03
    sta.b battleRandomLow
    lda.l $FE3172
    sta.b battleRandomHigh
    lda.b battleFlags
    bit.b #$40
    bne ComputeFormationRecoveryAt1C
    ldy.w #$0030
    lda (battleSubject),y
    clc
    adc.b battleRandomHigh
    sta.b battleRandomHigh
ComputeFormationRecoveryAt1C:
    jsr.w MultiplyBattleBytes
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    jsr.w ShiftBattleRightFive
    clc
    adc.b battleDividend
    cmp.w #$0063
    beq ComputeFormationRecoveryAt36
    bcc ComputeFormationRecoveryAt36
    lda.w #$0063
ComputeFormationRecoveryAt36:
    sta.b battleDamage
    sep #$20
    rts
ComputeFormationRecoveryEnd:
.ENDS

; Clear selected conditions and choose one HP or a scaled value
; up to 99 based on maximum HP over sixteen.
.BANK 2 SLOT 0
.ORG $D801
.SECTION "ComputeConditionRecovery" FORCE
ComputeConditionRecovery:
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$08
    beq ComputeConditionRecoveryAt27
    ldx.b battleActor
    stx.b battleTarget
    jsr.w ReplaceBattleCondition
    lda.b #$00
    ldy.w #$0005
    sta (battleActor),y
    ldy.w #$000C
    sta (battleActor),y
    ldy.w #$0006
    lda (battleActor),y
    and.b #$4F
    sta (battleActor),y
    bra ComputeConditionRecoveryAt54
ComputeConditionRecoveryAt27:
    lda.b #$00
    ldy.w #$000C
    sta (battleActor),y
    ldy.w #$000D
    sta (battleActor),y
    ldy.w #$0006
    lda (battleActor),y
    and.b #$40
    sta (battleActor),y
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$80
    beq ComputeConditionRecoveryAt4D
    lda.b #$01
    sta.b battleDamage
    stz.b $EA
    bra ComputeConditionRecoveryAt84
ComputeConditionRecoveryAt4D:
    ldy.w #$0005
    lda.b #$00
    sta (battleActor),y
ComputeConditionRecoveryAt54:
    lda.b battleFormationEffect
    and.b #$03
    sta.b battleRandomLow
    ldy.w #$0030
    lda (battleSubject),y
    clc
    adc.l $FE3172
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    jsr.w ShiftBattleRightFour
    clc
    adc.b battleDividend
    cmp.w #$0063
    beq ComputeConditionRecoveryAt80
    bcc ComputeConditionRecoveryAt80
    lda.w #$0063
ComputeConditionRecoveryAt80:
    sta.b battleDamage
    sep #$20
ComputeConditionRecoveryAt84:
    rts
ComputeConditionRecoveryEnd:
.ENDS

; Advance mode 12 counters. The low nibble at 1428 selects the next
; ordinary stage in groups of four.
.BANK 2 SLOT 0
.ORG $D886
.SECTION "UpdateEncounterStage" FORCE
UpdateEncounterStage:
    lda.w wBattleMode
    cmp.b #$12
    bne UpdateEncounterStageAt32
    jsr.w AdvanceStageChances
    lda.w wBattlePattern
    cmp.b #$06
    bcs UpdateEncounterStageAt32
    jsr.w DecayRecoveryProgress
    jsr.w ReconcileStageProgress
    jsr.w TryStageFive
    lda.w wBattlePattern
    cmp.b #$04
    beq UpdateEncounterStageAt32
    cmp.b #$05
    beq UpdateEncounterStageAt32
    lda.w wBattleStageLow
    and.b #$0F
    lsr a
    lsr a
    sta.w wBattlePattern
    jsr.w RebuildStageEnemy
UpdateEncounterStageAt32:
    rts
UpdateEncounterStageEnd:
.ENDS

; Increase the first four stages' two thresholds up to eight.
.BANK 2 SLOT 0
.ORG $D8B9
.SECTION "AdvanceStageChances" FORCE
AdvanceStageChances:
    lda.w wBattlePattern
    cmp.b #$04
    bcs AdvanceStageChancesAt1D
    lda.w wBattleStageRollB
    cmp.b #$08
    beq AdvanceStageChancesAt0F
    inc a
AdvanceStageChancesAt0F:
    sta.w wBattleStageRollB
    lda.w wBattleStageRollA
    cmp.b #$08
    beq AdvanceStageChancesAt1A
    inc a
AdvanceStageChancesAt1A:
    sta.w wBattleStageRollA
AdvanceStageChancesAt1D:
    rts
AdvanceStageChancesEnd:
.ENDS

; Below 1501 HP, optionally execute two forced actions before
; entering stage five and displaying two messages.
.BANK 2 SLOT 0
.ORG $D8D7
.SECTION "TryStageFive" FORCE
TryStageFive:
    lda.w wBattlePattern
    cmp.b #$05
    beq TryStageFiveAt5A
    cmp.b #$06
    bcs TryStageFiveAt5A
    ldx.w wBattleFirstEnemyHP
    cpx.w #$05DD
    bcs TryStageFiveAt5A
    lda.w wBattlePattern
    cmp.b #$04
    beq TryStageFiveAt3A
    ldx.w #$1597
    stx.b battleCommand
    ldx.w #$2000
    stx.b battleActor
    lda.b #$D9
    sta.b battleActionID
    lda.b #$00
    sta.b battleTargetTag
    jsr.w ExecuteScenarioAction
    lda.b #$D7
    sta.b battleActionID
    lda.b #$80
    sta.b battleTargetTag
    jsr.w ExecuteScenarioAction
TryStageFiveAt3A:
    lda.b #$05
    sta.w wBattlePattern
    jsr.w RebuildStageEnemy
    ldx.w #$D932
    stx.b battleData
    lda.b #$C2
    sta.b battleDataBank
    jsr.w ShowPackedBattleMessage
    ldx.w #$D933
    stx.b battleData
    lda.b #$C2
    sta.b battleDataBank
    jsr.w ShowPackedBattleMessage
TryStageFiveAt5A:
    rts
TryStageFiveEnd:
.ENDS

; Increase 1429, then subtract the decay from its low nibble with a floor.
.BANK 2 SLOT 0
.ORG $D934
.SECTION "DecayRecoveryProgress" FORCE
DecayRecoveryProgress:
    inc.w wBattleStageHigh
    lda.w wBattleStageHigh
    and.b #$0F
    cmp.w wBattleStageDecay
    bcs DecayRecoveryProgressAt11
    lda.b #$00
    bra DecayRecoveryProgressAt15
DecayRecoveryProgressAt11:
    sec
    sbc.w wBattleStageDecay
DecayRecoveryProgressAt15:
    sta.b battleWorkA
    lda.w wBattleStageHigh
    and.b #$F0
    ora.b battleWorkA
    sta.w wBattleStageHigh
    rts
DecayRecoveryProgressEnd:
.ENDS

; Add any lead in the low recovery nibble to the damage counter.
.BANK 2 SLOT 0
.ORG $D956
.SECTION "ReconcileStageProgress" FORCE
ReconcileStageProgress:
    lda.w wBattleStageHigh
    and.b #$0F
    sta.b battleWorkA
    lda.w wBattleStageLow
    and.b #$0F
    sta.b battleWorkB
    lda.b battleWorkA
    cmp.b battleWorkB
    bcs ReconcileStageProgressAt18
    lda.b #$00
    bra ReconcileStageProgressAt1B
ReconcileStageProgressAt18:
    sec
    sbc.b battleWorkB
ReconcileStageProgressAt1B:
    clc
    adc.w wBattleStageLow
    sta.w wBattleStageLow
    rts
ReconcileStageProgressEnd:
.ENDS

; Mode 0A with encounter bit two displays item F0 and eight results.
; Mark seven rectangles with 99 and the chosen one with zero.
.BANK 2 SLOT 0
.ORG $D979
.SECTION "ShowEightPositions" FORCE
ShowEightPositions:
    lda.w wBattleMode
    cmp.b #$0A
    beq ShowEightPositionsAt0A
    jmp.w ShowEightPositionsAtB4
ShowEightPositionsAt0A:
    jsr.w TagRandomBattleLayout
    rep #$20
    lda.b battleEncounterFlags
    bit.w #$0002
    sep #$20
    bne ShowEightPositionsAt1B
    jmp.w ShowEightPositionsAtB4
ShowEightPositionsAt1B:
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    lda.b #$F0
    sta.b battleItemId
    jsr.w LocateBattleItemName
    ldx.w #$153D
    stx.b battleCommand
    jsr.w DrawFixedBattleLabel
    jsl.l ShowBattleHeader
    jsl.l ClearBattlePacket
    ldx.w #$1597
    stx.b battleCommand
    ldx.w #$0F1D
    stx.b battleResult
    ldx.w #$1681
    stx.b battleSlot
    ldx.w #$2000
    stx.b battleActor
    lda.b #$00
ShowEightPositionsLoop50:
    pha
    ora.b #$80
    cmp.w wBattleLayoutChoice
    bne ShowEightPositionsAt5C
    lda.b #$00
    bra ShowEightPositionsAt5E
ShowEightPositionsAt5C:
    lda.b #$63
ShowEightPositionsAt5E:
    ldy.w #$000C
    sta (battleResult),y
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$01
    sta (battleResult),y
    ldy.w #$0000
    lda.b #$80
    sta (battleResult),y
    ldy.w #$0005
    lda (battleSlot),y
    ldy.w #$0001
    sta (battleResult),y
    ldy.w #$0004
    lda (battleSlot),y
    inc a
    ldy.w #$0002
    sta (battleResult),y
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    lda.b battleSlot
    clc
    adc.w #$0009
    sta.b battleSlot
    sep #$20
    pla
    inc a
    cmp.b #$08
    bne ShowEightPositionsLoop50
    lda.b #$08
    sta.w wBattlePacketResults
    lda.b #$10
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l ResetBattleMarkers
ShowEightPositionsAtB4:
    rts
ShowEightPositionsEnd:
.ENDS
