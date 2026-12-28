; Repeat guard and accuracy tests for DB attempts and use the fourth formula.
.BANK 2 SLOT 0
.ORG $6FC6
.SECTION "ResolveStrikeD" FORCE
ResolveStrikeD:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveStrikeDAt47
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
ResolveStrikeDLoop0F:
    jsr.w CheckGuaranteedHit
    bne ResolveStrikeDAt1E
    jsr.w CheckStrikeGuard
    bne ResolveStrikeDAt20
    jsr.w TestStrikeD
    bne ResolveStrikeDAt20
ResolveStrikeDAt1E:
    inc.b battleHits
ResolveStrikeDAt20:
    inc.b battleStrike
    lda.b battleStrike
    cmp.b battleAttempts
    bne ResolveStrikeDLoop0F
    jsr.w SummarizeStrikes
    beq ResolveStrikeDAt44
    jsr.w ComputeStrikePowerD
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveStrikeDAt3E
    jsr.w ApplyBattleDamage
ResolveStrikeDAt3E:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
ResolveStrikeDAt44:
    jsr.w TryFormCounter
ResolveStrikeDAt47:
    rts
ResolveStrikeDEnd:
.ENDS

; Read strength and flags from equipment, allowing status and class
; to force a zero result before applying recovery.
.BANK 2 SLOT 0
.ORG $700E
.SECTION "ResolveItemRecovery" FORCE
ResolveItemRecovery:
    jsr.w SelectActionPresentation
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    lda.b battleWeapon
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0001,x
    sta.b battlePower
    lda.l $FE0002,x
    sta.b battleEffectParameter
    lda.b battleEffectParameter
    bit.b #$80
    beq ResolveItemRecoveryAt62
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$40
    bne ResolveItemRecoveryAt41
    ldy.w #$0003
    lda (battleTarget),y
    bit.b #$20
    beq ResolveItemRecoveryAt46
ResolveItemRecoveryAt41:
    ldx.w #$0000
    bra ResolveItemRecoveryAt55
ResolveItemRecoveryAt46:
    lda.b battlePower
    sta.b battleRandomLow
    lda.b battleScale
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
ResolveItemRecoveryAt55:
    stx.b battleDamage
    jsl.l HalveOffFieldDamage
    jsl.l NegateEquipmentDamage
    jsr.w RestoreCombatHP
ResolveItemRecoveryAt62:
    jsr.w ClearSelectedConditions
    rts
ResolveItemRecoveryEnd:
.ENDS

; Send the current packet first, then reverse the target and resolve
; a single counter with one of two power formulas.
.BANK 2 SLOT 0
.ORG $7074
.SECTION "ResolvePhysicalCounter" FORCE
ResolvePhysicalCounter:
    ldy.w #$0000
    lda (battleCommand),y
    pha
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    jsr.w FinalizeCommandActors
    jsr.w FillTargetFlags
    jsr.w PresentCommandResult
    ldy.w #$0006
    lda.b #$00
    sta (battleCommand),y
    ldx.b battleSlot
    stx.b battleCommand
    jsr.w SwapCombatants
    pla
    ldy.w #$0005
    sta (battleCommand),y
    lda.b battleModeBits
    and.b #$FD
    sta.b battleModeBits
    lda.b battleActionBits
    and.b #$AF
    sta.b battleActionBits
    jsr.w LocateBattleAction
    jsl.l ClearBattlePacket
    jsl.l LoadBattleWeapons
    jsr.w CheckTechniqueMastery
    jsr.w ChargeCommand
    lda.b battleEffectFlags
    bit.b #$80
    beq ResolvePhysicalCounterAt59
    jsr.w ReadPartnerProficiency
    bra ResolvePhysicalCounterAt5C
ResolvePhysicalCounterAt59:
    jsr.w ReadActionProficiency
ResolvePhysicalCounterAt5C:
    jsr.w StartActionPacket
    ldy.w #$0005
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0002
    sta (battleResult),y
    sep #$20
    ldy.w #$0006
    lda (battleCommand),y
    cmp.b #$80
    beq ResolvePhysicalCounterAt89
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    beq ResolvePhysicalCounterAt8C
ResolvePhysicalCounterAt89:
    jsr.w ShowActionCaption
ResolvePhysicalCounterAt8C:
    ldy.w #$0001
    lda [battleData],y
    cmp.b #$02
    beq ResolvePhysicalCounterAt99
    cmp.b #$04
    bne ResolvePhysicalCounterAtA9
ResolvePhysicalCounterAt99:
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra ResolvePhysicalCounterAtE1
ResolvePhysicalCounterAtA9:
    jsr.w ReadActionParameters
    lda.b #$01
    sta.b battleStrike
    sta.b battleHits
    ldy.w #$0005
    sta (battleResult),y
    lda.w wBattlePacketEffect
    ora.b #$80
    sta.w wBattlePacketEffect
    ldy.w #$0001
    lda [battleData],y
    cmp.b #$01
    beq ResolvePhysicalCounterAtD0
    jsr.w UseActorCounterDefense
    jsr.w ComputeWeaponCounterDamage
    bra ResolvePhysicalCounterAtD6
ResolvePhysicalCounterAtD0:
    jsr.w UseActorCounterStats
    jsr.w ComputeUnarmedCounterDamage
ResolvePhysicalCounterAtD6:
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolvePhysicalCounterAtE1
    jsr.w ApplyBattleDamage
ResolvePhysicalCounterAtE1:
    jsr.w CheckBattleEnd
    ldy.w #$0005
    lda.b #$0B
    sta (battleCommand),y
    ldy.w #$0006
    lda.b #$FF
    sta (battleCommand),y
    lda.b battleEffectFlags
    bit.b #$80
    bne ResolvePhysicalCounterAt101
    ldy.w #$0007
    lda (battleActor),y
    ora.b #$40
    sta (battleActor),y
ResolvePhysicalCounterAt101:
    ldy.w #$0009
    lda (battleActor),y
    and.b #$DF
    sta (battleActor),y
    rts
ResolvePhysicalCounterEnd:
.ENDS

; Check guard once, then compute strength power for one attempt.
.BANK 2 SLOT 0
.ORG $717F
.SECTION "ResolveStrengthHit" FORCE
ResolveStrengthHit:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveStrengthHitAt3C
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
    jsr.w CheckGuaranteedHit
    bne ResolveStrengthHitAt19
    jsr.w CheckStrikeGuard
    bne ResolveStrengthHitAt1B
ResolveStrengthHitAt19:
    inc.b battleHits
ResolveStrengthHitAt1B:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveStrengthHitAt39
    jsr.w ComputeStrengthPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveStrengthHitAt33
    jsr.w ApplyBattleDamage
ResolveStrengthHitAt33:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
ResolveStrengthHitAt39:
    jsr.w TryFormCounter
ResolveStrengthHitAt3C:
    rts
ResolveStrengthHitEnd:
.ENDS

; Single guard check and the intelligence formula.
.BANK 2 SLOT 0
.ORG $71BC
.SECTION "ResolveIntelligenceHit" FORCE
ResolveIntelligenceHit:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveIntelligenceHitAt3C
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
    jsr.w CheckGuaranteedHit
    bne ResolveIntelligenceHitAt19
    jsr.w CheckStrikeGuard
    bne ResolveIntelligenceHitAt1B
ResolveIntelligenceHitAt19:
    inc.b battleHits
ResolveIntelligenceHitAt1B:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveIntelligenceHitAt39
    jsr.w ComputeIntelligencePower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveIntelligenceHitAt33
    jsr.w ApplyBattleDamage
ResolveIntelligenceHitAt33:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
ResolveIntelligenceHitAt39:
    jsr.w TryFormCounter
ResolveIntelligenceHitAt3C:
    rts
ResolveIntelligenceHitEnd:
.ENDS

; Single guard check and the endurance formula.
.BANK 2 SLOT 0
.ORG $71F9
.SECTION "ResolveEnduranceHit" FORCE
ResolveEnduranceHit:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveEnduranceHitAt3C
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
    jsr.w CheckGuaranteedHit
    bne ResolveEnduranceHitAt19
    jsr.w CheckStrikeGuard
    bne ResolveEnduranceHitAt1B
ResolveEnduranceHitAt19:
    inc.b battleHits
ResolveEnduranceHitAt1B:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveEnduranceHitAt39
    jsr.w ComputeEndurancePower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveEnduranceHitAt33
    jsr.w ApplyBattleDamage
ResolveEnduranceHitAt33:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
ResolveEnduranceHitAt39:
    jsr.w TryFormCounter
ResolveEnduranceHitAt3C:
    rts
ResolveEnduranceHitEnd:
.ENDS

; Use the same will formula as effect nine on the status panel.
.BANK 2 SLOT 0
.ORG $7236
.SECTION "ResolveWillHit" FORCE
ResolveWillHit:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveWillHitAt3C
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
    jsr.w CheckGuaranteedHit
    bne ResolveWillHitAt19
    jsr.w CheckStrikeGuard
    bne ResolveWillHitAt1B
ResolveWillHitAt19:
    inc.b battleHits
ResolveWillHitAt1B:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveWillHitAt39
    jsr.w ComputeWillPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveWillHitAt33
    jsr.w ApplyBattleDamage
ResolveWillHitAt33:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
ResolveWillHitAt39:
    jsr.w TryFormCounter
ResolveWillHitAt3C:
    rts
ResolveWillHitEnd:
.ENDS

; Mark a direct result and apply the HP-based amount and FE adjustments.
.BANK 2 SLOT 0
.ORG $7273
.SECTION "ResolveRecoverySpell" FORCE
ResolveRecoverySpell:
    jsr.w SelectActionPresentation
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    jsr.w ComputeRecoveryAmount
    jsl.l RaiseEquipmentDamage
    jsl.l HalveOffFieldDamage
    jsl.l NegateEquipmentDamage
    jsr.w RollScenarioRecoveryProgress
    jsr.w RestoreCombatHP
    jsr.w ClearConditionsByLevel
    rts
ResolveRecoverySpellEnd:
.ENDS

; Save the counter weapon in 145A and restore it to the packet
; when the return attack uses animation 66.
.BANK 2 SLOT 0
.ORG $729D
.SECTION "ResolveWeaponCounter" FORCE
ResolveWeaponCounter:
    ldy.w #$0000
    lda (battleCommand),y
    pha
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    jsr.w FinalizeCommandActors
    jsr.w FillTargetFlags
    jsr.w PresentCommandResult
    ldy.w #$0006
    lda.b #$00
    sta (battleCommand),y
    lda.b battleWeapon
    sta.w wBattleCounterWeapon
    ldx.b battleSlot
    stx.b battleCommand
    jsr.w SwapCombatants
    pla
    ldy.w #$0005
    sta (battleCommand),y
    lda.b battleModeBits
    and.b #$FD
    sta.b battleModeBits
    lda.b battleActionBits
    and.b #$AF
    sta.b battleActionBits
    jsr.w LocateBattleAction
    jsl.l ClearBattlePacket
    jsl.l LoadBattleWeapons
    jsr.w CheckTechniqueMastery
    jsr.w ChargeCommand
    jsr.w StartActionPacket
    ldy.w #$0005
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0002
    sta (battleResult),y
    sep #$20
    ldy.w #$0006
    lda (battleCommand),y
    cmp.b #$80
    beq ResolveWeaponCounterAt80
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    beq ResolveWeaponCounterAt83
ResolveWeaponCounterAt80:
    jsr.w ShowActionCaption
ResolveWeaponCounterAt83:
    jsr.w ReadActionParameters
    jsr.w ReadActionProficiency
    jsr.w UseActorCounterDefense
    jsr.w TransferCounterWeapon
    beq ResolveWeaponCounterAtA1
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra ResolveWeaponCounterAtD4
ResolveWeaponCounterAtA1:
    lda.b #$01
    sta.b battleStrike
    sta.b battleHits
    ldy.w #$0005
    sta (battleResult),y
    lda.w wBattlePacketEffect
    ora.b #$06
    sta.w wBattlePacketEffect
    lda.w wBattleCounterWeapon
    sta.w wBattlePacketEquipment
    lda.b #$66
    sta.w wBattleAnimation
    ldy.w #$0006
    lda.b #$00
    sta (battleResult),y
    jsr.w ComputeWeaponCounterDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveWeaponCounterAtD4
    jsr.w ApplyBattleDamage
ResolveWeaponCounterAtD4:
    jsr.w CheckBattleEnd
    ldy.w #$0005
    lda.b #$0B
    sta (battleCommand),y
    ldy.w #$0006
    lda.b #$FF
    sta (battleCommand),y
    ldy.w #$0007
    lda (battleActor),y
    ora.b #$40
    sta (battleActor),y
    ldy.w #$0009
    lda (battleActor),y
    and.b #$DF
    sta (battleActor),y
    rts
ResolveWeaponCounterEnd:
.ENDS

; Resolve one guarded attempt and apply the alternate spell formula.
.BANK 2 SLOT 0
.ORG $73D2
.SECTION "ResolveAlternateSpell" FORCE
ResolveAlternateSpell:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveAlternateSpellAt39
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
    jsr.w CheckGuaranteedHit
    bne ResolveAlternateSpellAt19
    jsr.w CheckStrikeGuard
    bne ResolveAlternateSpellAt1B
ResolveAlternateSpellAt19:
    inc.b battleHits
ResolveAlternateSpellAt1B:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveAlternateSpellAt36
    jsr.w ComputeAlternateSpellPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveAlternateSpellAt33
    jsr.w ApplyBattleDamage
ResolveAlternateSpellAt33:
    jsr.w CheckBattleEnd
ResolveAlternateSpellAt36:
    jsr.w TryFormCounter
ResolveAlternateSpellAt39:
    rts
ResolveAlternateSpellEnd:
.ENDS

; Test the actor immunity byte before guard and accuracy.
; Apply the primary condition under window bit 10.
.BANK 2 SLOT 0
.ORG $740C
.SECTION "ResolveCondition" FORCE
ResolveCondition:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveConditionAt62
    ldy.w #$0063
    lda (battleTarget),y
    bit.b battleAttempts
    beq ResolveConditionAt29
    lda.w wBattlePacketEffect
    and.b #$7F
    sta.w wBattlePacketEffect
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra ResolveConditionAt62
ResolveConditionAt29:
    jsr.w SelectActionPresentation
    stz.b battleHits
    stz.b battleStrike
    jsr.w CheckGuaranteedHit
    bne ResolveConditionAt3F
    jsr.w RollConditionGuard
    bne ResolveConditionAt41
    jsr.w TestStatusAccuracy
    bne ResolveConditionAt41
ResolveConditionAt3F:
    inc.b battleHits
ResolveConditionAt41:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveConditionAt5F
    jsr.w ApplyDamageGuards
    bne ResolveConditionAt5C
    lda.b battleWindowFlags
    ora.b #$10
    sta.b battleWindowFlags
    jsr.w ApplyBattleStatus
    lda.b battleWindowFlags
    and.b #$EF
    sta.b battleWindowFlags
ResolveConditionAt5C:
    jsr.w CheckBattleEnd
ResolveConditionAt5F:
    jsr.w TryFormCounter
ResolveConditionAt62:
    rts
ResolveConditionEnd:
.ENDS

; Convert proficiency divided by the parameter to a modifier count.
.BANK 2 SLOT 0
.ORG $746F
.SECTION "ResolveStatModifier" FORCE
ResolveStatModifier:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveStatModifierAt46
    jsr.w SelectActionPresentation
    stz.b battleHits
    stz.b battleStrike
    jsr.w CheckGuaranteedHit
    bne ResolveStatModifierAt1E
    jsr.w RollConditionGuard
    bne ResolveStatModifierAt20
    jsr.w TestStatusAccuracy
    bne ResolveStatModifierAt20
ResolveStatModifierAt1E:
    inc.b battleHits
ResolveStatModifierAt20:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveStatModifierAt43
    lda.b battleProficiency
    sta.b battleDividend
    stz.b $C5
    lda.b battleEffectParameter
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    lda.b battleDivisor
    sta.b battleAttempts
    jsr.w ApplyDamageGuards
    bne ResolveStatModifierAt40
    jsr.w ReduceSelectedStats
ResolveStatModifierAt40:
    jsr.w CheckBattleEnd
ResolveStatModifierAt43:
    jsr.w TryFormCounter
ResolveStatModifierAt46:
    rts
ResolveStatModifierEnd:
.ENDS

; Execute up to four embedded action IDs, skipping FF and target 0C.
; Stop on a counter result or battle exit.
.BANK 2 SLOT 0
.ORG $74B6
.SECTION "ResolveActionChain" FORCE
ResolveActionChain:
    lda.b battleModeBits
    ora.b #$02
    sta.b battleModeBits
    lda.b battleActionBits
    ora.b #$10
    sta.b battleActionBits
    ldy.w #$0000
ResolveActionChainLoop0F:
    phy
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    lda [battleData],y
    cmp.b #$FF
    beq ResolveActionChainAt5C
    ldy.w #$0008
    sta (battleCommand),y
    jsr.w LocateBattleAction
    jsr.w LocateCommandActor
    jsr.w ChooseEmbeddedTarget
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$0C
    beq ResolveActionChainAt5C
    jsr.w PrepareActionEffect
    jsr.w FinalizeCommandActors
    jsr.w FillTargetFlags
    jsr.w PresentCommandResult
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    bit.w #$0002
    sep #$20
    bne ResolveActionChainAt53
    lda.b battleFlags
    bit.b #$01
    beq ResolveActionChainAt5C
ResolveActionChainAt53:
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    ply
    bra ResolveActionChainAt6C
ResolveActionChainAt5C:
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    ply
    iny
    cpy.w #$0004
    bne ResolveActionChainLoop0F
    jsr.w CheckBattleEnd
ResolveActionChainAt6C:
    lda.b battleModeBits
    and.b #$FD
    sta.b battleModeBits
    lda.b battleActionBits
    and.b #$EF
    ora.b #$80
    sta.b battleActionBits
    rts
ResolveActionChainEnd:
.ENDS

; Add the proficiency quotient to the effect parameter and apply
; through the target as the temporary actor.
.BANK 2 SLOT 0
.ORG $7531
.SECTION "ResolveSupportEffect" FORCE
ResolveSupportEffect:
    jsr.w SelectActionPresentation
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    lda.b battleProficiency
    sta.b battleDividend
    stz.b $C5
    lda.b battleEffectParameter
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    lda.b battleDivisor
    clc
    adc.b battleAccuracy
    sta.b battleAttempts
    ldx.b battleActor
    phx
    ldx.b battleTarget
    stx.b battleActor
    jsr.w IncreaseTemporaryStats
    plx
    stx.b battleActor
    rts
ResolveSupportEffectEnd:
.ENDS

; Use the alternate accuracy test after checking immunity.
.BANK 2 SLOT 0
.ORG $7564
.SECTION "ResolveAlternateCondition" FORCE
ResolveAlternateCondition:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveAlternateConditionAt62
    jsr.w SelectActionPresentation
    ldy.w #$0063
    lda (battleTarget),y
    bit.b battleAttempts
    beq ResolveAlternateConditionAt2C
    lda.w wBattlePacketEffect
    and.b #$7F
    sta.w wBattlePacketEffect
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra ResolveAlternateConditionAt62
ResolveAlternateConditionAt2C:
    stz.b battleHits
    stz.b battleStrike
    jsr.w CheckGuaranteedHit
    bne ResolveAlternateConditionAt3F
    jsr.w RollConditionGuard
    bne ResolveAlternateConditionAt41
    jsr.w TestIndexedCondition
    bne ResolveAlternateConditionAt41
ResolveAlternateConditionAt3F:
    inc.b battleHits
ResolveAlternateConditionAt41:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveAlternateConditionAt5F
    jsr.w ApplyDamageGuards
    bne ResolveAlternateConditionAt5C
    lda.b battleWindowFlags
    ora.b #$10
    sta.b battleWindowFlags
    jsr.w ApplyBattleStatus
    lda.b battleWindowFlags
    and.b #$EF
    sta.b battleWindowFlags
ResolveAlternateConditionAt5C:
    jsr.w CheckBattleEnd
ResolveAlternateConditionAt5F:
    jsr.w TryFormCounter
ResolveAlternateConditionAt62:
    rts
ResolveAlternateConditionEnd:
.ENDS

; Optionally restore HP, then clear conditions and the upper half of byte nine.
.BANK 2 SLOT 0
.ORG $75C7
.SECTION "ResolveCure" FORCE
ResolveCure:
    jsr.w SelectActionPresentation
    lda.b battleAccuracy
    beq ResolveCureAt1C
    jsr.w ComputeRecoveryAmount
    jsl.l RaiseEquipmentDamage
    jsl.l HalveOffFieldDamage
    jsl.l NegateEquipmentDamage
    jsr.w RollScenarioRecoveryProgress
    jsr.w RestoreCombatHP
ResolveCureAt1C:
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    lda.b #$FE
    sta.b battleAccuracy
    jsr.w RestoreMaskedAttributes
    jsr.w ClearSelectedConditions
    jsr.w ClearTargetTimers
    ldy.w #$0009
    lda (battleTarget),y
    and.b #$0F
    sta (battleTarget),y
    rts
ResolveCureEnd:
.ENDS

; Send one result and substitute the power byte as the next action ID.
; Restore the original data pointer afterward.
.BANK 2 SLOT 0
.ORG $7608
.SECTION "ResolveNestedEffect" FORCE
ResolveNestedEffect:
    lda.b battleModeBits
    ora.b #$02
    sta.b battleModeBits
    lda.b battleActionBits
    ora.b #$10
    sta.b battleActionBits
    jsr.w ReplaceCommandWeapon
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    jsr.w FinalizeCommandActors
    jsr.w FillTargetFlags
    jsr.w SaveNestedPacket
    jsr.w PresentCommandResult
    ldy.w #$0008
    lda.b battlePower
    sta (battleCommand),y
    lda.b battleActionBits
    ora.b #$40
    sta.b battleActionBits
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    jsr.w LocateBattleAction
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battleWorkA
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b battleWorkA
    bne ResolveNestedEffectAt52
    jsr.w ChooseEmbeddedTarget
ResolveNestedEffectAt52:
    jsr.w PrepareActionEffect
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    lda.b battleModeBits
    and.b #$FD
    sta.b battleModeBits
    lda.b battleActionBits
    and.b #$EF
    sta.b battleActionBits
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    bit.w #$0002
    sep #$20
    bne ResolveNestedEffectAt7B
    lda.b battleActionBits
    ora.b #$40
    sta.b battleActionBits
ResolveNestedEffectAt7B:
    rts
ResolveNestedEffectEnd:
.ENDS

; Apply optional masks to an eligible party target. Mark a guest separately.
.BANK 2 SLOT 0
.ORG $7684
.SECTION "ResolveAllyFlags" FORCE
ResolveAllyFlags:
    jsr.w SelectActionPresentation
    jsl.l CheckTargetProtection
    bne ResolveAllyFlagsAt74
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne ResolveAllyFlagsAt74
    cmp.w wBattleGuestSlot
    bne ResolveAllyFlagsAt30
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$80
    sta (battleResult),y
    bra ResolveAllyFlagsAt74
ResolveAllyFlagsAt30:
    ldy.w #$0007
    lda (battleTarget),y
    bit.b #$84
    bne ResolveAllyFlagsAt74
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$C0
    bne ResolveAllyFlagsAt74
    lda.b battleAccuracy
    cmp.b #$FF
    beq ResolveAllyFlagsAt51
    ldy.w #$0009
    lda (battleTarget),y
    ora.b battleAccuracy
    sta (battleTarget),y
ResolveAllyFlagsAt51:
    lda.b battlePower
    cmp.b #$FF
    beq ResolveAllyFlagsAt74
    lda.b battlePower
    and.b #$F8
    sta.b battleWorkA
    ldy.w #$0004
    lda (battleTarget),y
    ora.b battleWorkA
    sta (battleTarget),y
    lda.b battlePower
    and.b #$07
    sta.b battleWorkA
    lda (battleTarget),y
    and.b #$F8
    ora.b battleWorkA
    sta (battleTarget),y
ResolveAllyFlagsAt74:
    rts
ResolveAllyFlagsEnd:
.ENDS

; Keep the high two bits of byte eight and install the new form.
; Values 10 and 04 also replace the low class bits.
.BANK 2 SLOT 0
.ORG $76F9
.SECTION "ResolveFormChange" FORCE
ResolveFormChange:
    jsr.w SelectActionPresentation
    jsl.l CheckTargetProtection
    bne ResolveFormChangeAt5A
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$80
    bne ResolveFormChangeAt5A
    ldx.b battleActor
    phx
    ldx.b battleTarget
    stx.b battleActor
    jsr.w ClearActorConditions
    plx
    stx.b battleActor
    ldy.w #$0008
    lda (battleTarget),y
    and.b #$C0
    ora.b battlePower
    sta (battleTarget),y
    lda.b battlePower
    cmp.b #$10
    bne ResolveFormChangeAt4B
    ldy.w #$0004
    lda (battleTarget),y
    and.b #$F8
    ora.b #$01
    sta (battleTarget),y
    bra ResolveFormChangeAt5A
ResolveFormChangeAt4B:
    cmp.b #$04
    bne ResolveFormChangeAt5A
    ldy.w #$0004
    lda (battleTarget),y
    and.b #$F8
    ora.b #$04
    sta (battleTarget),y
ResolveFormChangeAt5A:
    rts
ResolveFormChangeEnd:
.ENDS

; Reverse targeting, choose ED or 15 from actor flags and test
; whether to apply the returning attack.
.BANK 2 SLOT 0
.ORG $7754
.SECTION "ResolveFormCounter" FORCE
ResolveFormCounter:
    ldy.w #$0000
    lda (battleCommand),y
    pha
    jsr.w FinalizeCommandActors
    jsr.w FillTargetFlags
    jsr.w PresentCommandResult
    ldy.w #$0006
    lda.b #$00
    sta (battleCommand),y
    ldx.b battleSlot
    stx.b battleCommand
    jsr.w SwapCombatants
    pla
    ldy.w #$0005
    sta (battleCommand),y
    lda.b battleModeBits
    and.b #$FD
    sta.b battleModeBits
    lda.b battleActionBits
    and.b #$AF
    sta.b battleActionBits
    jsr.w ComputeReturnIntelligence
    ldx.b battleAlternate
    stx.b battleData
    lda.b battleAlternateBank
    sta.b battleDataBank
    jsl.l ClearBattlePacket
    jsl.l LoadBattleWeapons
    jsr.w StartActionPacket
    ldy.w #$0008
    lda (battleActor),y
    bit.b #$02
    bne ResolveFormCounterAt52
    lda.b #$ED
    bra ResolveFormCounterAt54
ResolveFormCounterAt52:
    lda.b #$15
ResolveFormCounterAt54:
    sta.w wBattleAnimation
    ldy.w #$0005
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    jsr.w CheckOppositeForm
    beq ResolveFormCounterAt76
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra ResolveFormCounterAt9F
ResolveFormCounterAt76:
    jsr.w ReadActionParameters
    jsr.w ReadActionProficiency
    lda.b #$01
    sta.b battleStrike
    sta.b battleHits
    ldy.w #$0005
    sta (battleResult),y
    ldy.w #$0006
    lda.b #$00
    sta (battleResult),y
    jsr.w ComputeFormCounterPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveFormCounterAt9F
    jsr.w ApplyBattleDamage
ResolveFormCounterAt9F:
    jsr.w ClearActorConditions
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0002
    sta (battleResult),y
    sep #$20
    jsr.w CheckBattleEnd
    lda.b #$FF
    rts
ResolveFormCounterEnd:
.ENDS

; Apply one guard and contest followed by a will-based formula.
.BANK 2 SLOT 0
.ORG $780A
.SECTION "ResolveWillContest" FORCE
ResolveWillContest:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveWillContestAt41
    jsr.w SelectActionPresentation
    stz.b battleHits
    stz.b battleStrike
    jsr.w CheckGuaranteedHit
    bne ResolveWillContestAt1E
    jsr.w RollConditionGuard
    bne ResolveWillContestAt20
    jsr.w TestWillContest
    bne ResolveWillContestAt20
ResolveWillContestAt1E:
    inc.b battleHits
ResolveWillContestAt20:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveWillContestAt3E
    jsr.w ComputeFractionalPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveWillContestAt38
    jsr.w ApplyBattleDamage
ResolveWillContestAt38:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
ResolveWillContestAt3E:
    jsr.w TryFormCounter
ResolveWillContestAt41:
    rts
ResolveWillContestEnd:
.ENDS

; Require an intersection of class bits or an exact low type before the hit roll.
.BANK 2 SLOT 0
.ORG $784C
.SECTION "ResolveClassStrike" FORCE
ResolveClassStrike:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveClassStrikeAt74
    ldy.w #$0003
    lda (battleTarget),y
    and.b #$E0
    bit.b battleEffectParameter
    bne ResolveClassStrikeAt39
    lda.b battleEffectParameter
    and.b #$1F
    sta.b battleWorkA
    lda (battleTarget),y
    and.b #$1F
    cmp.b battleWorkA
    beq ResolveClassStrikeAt39
    lda.w wBattlePacketEffect
    and.b #$7F
    sta.w wBattlePacketEffect
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra ResolveClassStrikeAt74
ResolveClassStrikeAt39:
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
    jsr.w CheckGuaranteedHit
    bne ResolveClassStrikeAt4F
    jsr.w CheckStrikeGuard
    bne ResolveClassStrikeAt51
    jsr.w TestStrikeC
    bne ResolveClassStrikeAt51
ResolveClassStrikeAt4F:
    inc.b battleHits
ResolveClassStrikeAt51:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveClassStrikeAt71
    lda.w wBattleIntelligence
    sta.b battleStatB
    jsr.w ComputeSpellPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveClassStrikeAt6E
    jsr.w ApplyBattleDamage
ResolveClassStrikeAt6E:
    jsr.w CheckBattleEnd
ResolveClassStrikeAt71:
    jsr.w TryFormCounter
ResolveClassStrikeAt74:
    rts
ResolveClassStrikeEnd:
.ENDS

; Scale the limit by proficiency and use action byte one as the nested ID.
; Select all actors on one side or accumulate repeated single attacks.
.BANK 2 SLOT 0
.ORG $78C1
.SECTION "ResolveRepeatedAction" FORCE
ResolveRepeatedAction:
    lda.b battleProficiency
    sta.b battleDividend
    stz.b $C5
    ldy.w #$0003
    lda [battleData],y
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    lda.b battleDivisor
    clc
    adc.b battleAttempts
    sta.b battleTargetLimit
    ldy.w #$0001
    lda [battleData],y
    ldy.w #$0008
    sta (battleCommand),y
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    ldy.w #$0005
    lda [battleData],y
    and.b #$20
    cmp.b #$20
    bne ResolveRepeatedActionAt43
    jsr.w LocateBattleAction
    lda.b battleTargetLimit
    pha
    jsr.w ReadActionParameters
    pla
    sta.b battleTargetLimit
    jsr.w ResolveTargetSide
    bra ResolveRepeatedActionAt52
ResolveRepeatedActionAt43:
    jsr.w LocateBattleAction
    lda.b battleTargetLimit
    pha
    jsr.w ReadActionParameters
    pla
    sta.b battleTargetLimit
    jsr.w AccumulateRepeatedPower
ResolveRepeatedActionAt52:
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    rts
ResolveRepeatedActionEnd:
.ENDS

; Reject excluded target classes and append a return result after damage.
.BANK 2 SLOT 0
.ORG $791A
.SECTION "ResolveDrain" FORCE
ResolveDrain:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveDrainAt6C
    ldy.w #$0003
    lda (battleTarget),y
    bit.b battleAccuracy
    beq ResolveDrainAt29
    lda.w wBattlePacketEffect
    and.b #$7F
    sta.w wBattlePacketEffect
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra ResolveDrainAt6C
ResolveDrainAt29:
    jsr.w SelectActionPresentation
    stz.b battleHits
    stz.b battleStrike
    jsr.w CheckGuaranteedHit
    bne ResolveDrainAt3A
    jsr.w RollDrainGuard
    bne ResolveDrainAt3C
ResolveDrainAt3A:
    inc.b battleHits
ResolveDrainAt3C:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveDrainAt69
    jsr.w ComputeDrainPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveDrainAt63
    jsr.w ApplyBattleDamage
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    jsr.w HealActingCombatant
ResolveDrainAt63:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
ResolveDrainAt69:
    jsr.w TryFormCounter
ResolveDrainAt6C:
    rts
ResolveDrainEnd:
.ENDS

; Use the drain formula without immediately appending a return result.
.BANK 2 SLOT 0
.ORG $7987
.SECTION "ResolveGroupDrain" FORCE
ResolveGroupDrain:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveGroupDrainAt5D
    ldy.w #$0003
    lda (battleTarget),y
    bit.b battleAccuracy
    beq ResolveGroupDrainAt29
    lda.w wBattlePacketEffect
    and.b #$7F
    sta.w wBattlePacketEffect
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra ResolveGroupDrainAt5D
ResolveGroupDrainAt29:
    jsr.w SelectActionPresentation
    stz.b battleHits
    stz.b battleStrike
    jsr.w CheckGuaranteedHit
    bne ResolveGroupDrainAt3A
    jsr.w RollDrainGuard
    bne ResolveGroupDrainAt3C
ResolveGroupDrainAt3A:
    inc.b battleHits
ResolveGroupDrainAt3C:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveGroupDrainAt5A
    jsr.w ComputeDrainPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveGroupDrainAt54
    jsr.w ApplyBattleDamage
ResolveGroupDrainAt54:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
ResolveGroupDrainAt5A:
    jsr.w TryFormCounter
ResolveGroupDrainAt5D:
    rts
ResolveGroupDrainEnd:
.ENDS

; Test immunity and class flags before transferring a computed amount
; through two successive results.
.BANK 2 SLOT 0
.ORG $79E5
.SECTION "ResolveTransfer" FORCE
ResolveTransfer:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveTransferAt67
    ldy.w #$0063
    lda (battleTarget),y
    bit.b #$80
    bne ResolveTransferAt1A
    ldy.w #$0003
    lda (battleTarget),y
    bit.b battleEffectParameter
    beq ResolveTransferAt32
ResolveTransferAt1A:
    lda.w wBattlePacketEffect
    and.b #$7F
    sta.w wBattlePacketEffect
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra ResolveTransferAt67
ResolveTransferAt32:
    jsr.w SelectActionPresentation
    stz.b battleHits
    stz.b battleStrike
    jsr.w CheckGuaranteedHit
    bne ResolveTransferAt43
    jsr.w RollConditionGuard
    bne ResolveTransferAt45
ResolveTransferAt43:
    inc.b battleHits
ResolveTransferAt45:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveTransferAt64
    jsr.w ComputeTransferAmount
    jsr.w ApplyLifeDamage
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    jsr.w ResolveReturnResource
    jsr.w CheckBattleEnd
ResolveTransferAt64:
    jsr.w TryFormCounter
ResolveTransferAt67:
    rts
ResolveTransferEnd:
.ENDS

; Store the command and action ID. Proficiency at least power enables bit 10.
.BANK 2 SLOT 0
.ORG $7A4D
.SECTION "ScheduleDelayedAction" FORCE
ScheduleDelayedAction:
    lda.b battleActionBits
    bit.b #$01
    beq ScheduleDelayedActionAt0B
    jsr.w ResolveDelayedAction
    bra ScheduleDelayedActionAt34
ScheduleDelayedActionAt0B:
    jsr.w SelectActionPresentation
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleStoredAction
    ldx.b battleCommand
    stx.w wBattleFinalCommand
    lda.b battleProficiency
    cmp.b battlePower
    bcc ScheduleDelayedActionAt34
    lda.b battleDeferredMask
    ora.b #$10
    sta.b battleDeferredMask
ScheduleDelayedActionAt34:
    rts
ScheduleDelayedActionEnd:
.ENDS

; Map the stored ID to its animation and apply one delayed hit.
.BANK 2 SLOT 0
.ORG $7A82
.SECTION "ResolveDelayedAction" FORCE
ResolveDelayedAction:
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleWorkA
    ldx.w #$0000
ResolveDelayedActionLoop0A:
    lda.l DelayedEffectPairs,x
    cmp.b battleWorkA
    beq ResolveDelayedActionAt16
    inx
    inx
    bra ResolveDelayedActionLoop0A
ResolveDelayedActionAt16:
    inx
    lda.l DelayedEffectPairs,x
    sta.w wBattleAnimation
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveDelayedActionAt45
    lda.b #$01
    sta.b battleHits
    sta.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveDelayedActionAt45
    jsr.w ComputeDelayedPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveDelayedActionAt42
    jsr.w ApplyBattleDamage
ResolveDelayedActionAt42:
    jsr.w CheckBattleEnd
ResolveDelayedActionAt45:
    rts
ResolveDelayedActionEnd:
.ENDS

; Check eligibility, immunity, guard and charm before applying status.
.BANK 2 SLOT 0
.ORG $7AD0
.SECTION "ResolveCharmEffect" FORCE
ResolveCharmEffect:
    jsr.w CheckBattleInterception
    bne ResolveCharmEffectAt58
    jsr.w CheckCharmPair
    bne ResolveCharmEffectAt58
    ldy.w #$0063
    lda (battleTarget),y
    bit.b battleAttempts
    beq ResolveCharmEffectAt2B
    lda.w wBattlePacketEffect
    and.b #$7F
    sta.w wBattlePacketEffect
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra ResolveCharmEffectAt58
ResolveCharmEffectAt2B:
    jsr.w SelectActionPresentation
    stz.b battleHits
    stz.b battleStrike
    jsr.w CheckGuaranteedHit
    bne ResolveCharmEffectAt41
    jsr.w CheckStrikeGuard
    bne ResolveCharmEffectAt43
    jsr.w TestCharmContest
    bne ResolveCharmEffectAt43
ResolveCharmEffectAt41:
    inc.b battleHits
ResolveCharmEffectAt43:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveCharmEffectAt55
    jsr.w ApplyDamageGuards
    bne ResolveCharmEffectAt52
    jsr.w ApplyBattleStatus
ResolveCharmEffectAt52:
    jsr.w CheckBattleEnd
ResolveCharmEffectAt55:
    jsr.w TryFormCounter
ResolveCharmEffectAt58:
    rts
ResolveCharmEffectEnd:
.ENDS

; Use the alternate accuracy and combined attribute formula.
.BANK 2 SLOT 0
.ORG $7B29
.SECTION "ResolveConditionalStrike" FORCE
ResolveConditionalStrike:
    jsr.w CheckBattleInterception
    bne ResolveConditionalStrikeAt41
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
    jsr.w ResolveBattleDefense
    jsr.w CheckGuaranteedHit
    bne ResolveConditionalStrikeAt1E
    jsr.w CheckStrikeGuard
    bne ResolveConditionalStrikeAt20
    jsr.w TestConditionalStrike
    bne ResolveConditionalStrikeAt20
ResolveConditionalStrikeAt1E:
    inc.b battleHits
ResolveConditionalStrikeAt20:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveConditionalStrikeAt3E
    jsr.w ComputeConditionalPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveConditionalStrikeAt38
    jsr.w ApplyBattleDamage
ResolveConditionalStrikeAt38:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
ResolveConditionalStrikeAt3E:
    jsr.w TryFormCounter
ResolveConditionalStrikeAt41:
    rts
ResolveConditionalStrikeEnd:
.ENDS

; Check the extra veto before repeating the normal strike test.
.BANK 2 SLOT 0
.ORG $7B6B
.SECTION "ResolveScreenedStrike" FORCE
ResolveScreenedStrike:
    jsr.w CheckBattleInterception
    bne ResolveScreenedStrikeAt49
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
ResolveScreenedStrikeLoop0C:
    jsr.w ResolveBattleDefense
    jsr.w TestClassDefeat
    bne ResolveScreenedStrikeAt43
    jsr.w CheckGuaranteedHit
    bne ResolveScreenedStrikeAt23
    jsr.w CheckStrikeGuard
    bne ResolveScreenedStrikeAt25
    jsr.w TestStrikeA
    bne ResolveScreenedStrikeAt25
ResolveScreenedStrikeAt23:
    inc.b battleHits
ResolveScreenedStrikeAt25:
    inc.b battleStrike
    lda.b battleStrike
    cmp.b battleAttempts
    bne ResolveScreenedStrikeLoop0C
    jsr.w SummarizeStrikes
    beq ResolveScreenedStrikeAt46
    jsr.w ComputeStrikePower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveScreenedStrikeAt43
    jsr.w ApplyBattleDamage
ResolveScreenedStrikeAt43:
    jsr.w CheckBattleEnd
ResolveScreenedStrikeAt46:
    jsr.w TryFormCounter
ResolveScreenedStrikeAt49:
    rts
ResolveScreenedStrikeEnd:
.ENDS

; Set request bit zero and apply support processing.
.BANK 2 SLOT 0
.ORG $7BB5
.SECTION "ResolveEscapeLock" FORCE
ResolveEscapeLock:
    lda.w wBattleRequest
    ora.b #$01
    sta.w wBattleRequest
    jsr.w ResolveSupportEffect
    rts
ResolveEscapeLockEnd:
.ENDS

; Set the turn lock to cost divided by parameter plus power plus one.
; Replace the middle field bits with 20.
.BANK 2 SLOT 0
.ORG $7BC1
.SECTION "LockBattleField" FORCE
LockBattleField:
    jsr.w SelectActionPresentation
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    lda.b battlePointCost
    sta.b battleDividend
    stz.b $C5
    lda.b battleEffectParameter
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    lda.b battleDivisor
    clc
    adc.b battlePower
    inc a
    sta.b battleLockTurns
    lda.b battleEnvironment
    and.b #$C7
    ora.b #$20
    sta.b battleEnvironment
    lda.b battleFlags
    ora.b #$20
    sta.b battleFlags
    rts
LockBattleFieldEnd:
.ENDS

; Schedule the first deferred command or execute it with animation 81.
.BANK 2 SLOT 0
.ORG $7BF6
.SECTION "DeferStrengthHit" FORCE
DeferStrengthHit:
    lda.b battleActionBits
    bit.b #$01
    beq DeferStrengthHitAt10
    lda.b #$81
    sta.w wBattleAnimation
    jsr.w ResolveStrengthHit
    bra DeferStrengthHitAt29
DeferStrengthHitAt10:
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    ldx.b battleCommand
    stx.w wBattleDeferred
    lda.b battleDeferredMask
    ora.b #$80
    sta.b battleDeferredMask
DeferStrengthHitAt29:
    rts
DeferStrengthHitEnd:
.ENDS

; Resolve the prepared status with the standard accuracy check.
.BANK 2 SLOT 0
.ORG $7C20
.SECTION "ResolvePreparedCondition" FORCE
ResolvePreparedCondition:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolvePreparedConditionAt56
    jsr.w SelectActionPresentation
    ldy.w #$0063
    lda (battleTarget),y
    bit.b battleAttempts
    beq ResolvePreparedConditionAt2C
    lda.w wBattlePacketEffect
    and.b #$7F
    sta.w wBattlePacketEffect
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra ResolvePreparedConditionAt56
ResolvePreparedConditionAt2C:
    stz.b battleHits
    stz.b battleStrike
    jsr.w CheckGuaranteedHit
    bne ResolvePreparedConditionAt3F
    jsr.w RollConditionGuard
    bne ResolvePreparedConditionAt41
    jsr.w TestStatusAccuracy
    bne ResolvePreparedConditionAt41
ResolvePreparedConditionAt3F:
    inc.b battleHits
ResolvePreparedConditionAt41:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolvePreparedConditionAt53
    jsr.w ApplyDamageGuards
    bne ResolvePreparedConditionAt50
    jsr.w ApplyBattleStatus
ResolvePreparedConditionAt50:
    jsr.w CheckBattleEnd
ResolvePreparedConditionAt53:
    jsr.w TryFormCounter
ResolvePreparedConditionAt56:
    rts
ResolvePreparedConditionEnd:
.ENDS

; Finalize the first packet and redirect recovery to the counter actor.
.BANK 2 SLOT 0
.ORG $7C77
.SECTION "ResolveReturnRecovery" FORCE
ResolveReturnRecovery:
    jsr.w SelectActionPresentation
    jsr.w FinalizeCommandActors
    jsr.w FillTargetFlags
    jsr.w PresentCommandResult
    ldy.w #$0006
    lda.b #$00
    sta (battleCommand),y
    ldx.b battleSlot
    stx.b battleCommand
    ldx.b battleTarget
    stx.b battleActor
    ldy.w #$0000
    lda (battleCommand),y
    ldy.w #$0005
    sta (battleCommand),y
    lda.b battleModeBits
    and.b #$FD
    sta.b battleModeBits
    lda.b battleActionBits
    and.b #$AF
    sta.b battleActionBits
    jsr.w LocateBattleAction
    jsl.l ClearBattlePacket
    jsl.l LoadBattleWeapons
    jsr.w CheckTechniqueMastery
    jsr.w ChargeCommand
    jsr.w ReadActionProficiency
    jsr.w StartActionPacket
    ldy.w #$0005
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0003
    sta (battleResult),y
    sep #$20
    jsr.w ShowActionCaption
    jsr.w ComputeRecoveryAmount
    jsl.l RaiseEquipmentDamage
    jsl.l HalveOffFieldDamage
    jsl.l NegateEquipmentDamage
    jsr.w RestoreCombatHP
    jsr.w ClearConditionsByLevel
    ldy.w #$0006
    lda.b #$FF
    sta (battleCommand),y
    rts
ResolveReturnRecoveryEnd:
.ENDS

; After damage select animation and parameter from the effect index.
.BANK 2 SLOT 0
.ORG $7CF7
.SECTION "ResolveIndexedStrike" FORCE
ResolveIndexedStrike:
    jsr.w CheckBattleInterception
    bne ResolveIndexedStrikeAt59
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
    jsr.w ResolveBattleDefense
    jsr.w CheckGuaranteedHit
    bne ResolveIndexedStrikeAt1E
    jsr.w CheckStrikeGuard
    bne ResolveIndexedStrikeAt20
    jsr.w TestConditionalStrike
    bne ResolveIndexedStrikeAt20
ResolveIndexedStrikeAt1E:
    inc.b battleHits
ResolveIndexedStrikeAt20:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveIndexedStrikeAt56
    jsr.w ComputeConditionalPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveIndexedStrikeAt38
    jsr.w ApplyBattleDamage
ResolveIndexedStrikeAt38:
    jsr.w CheckBattleEnd
    jsr.w ComputeStrikeEffectIndex
    lda.b #$00
    xba
    lda.w wBattleEffectIndex
    tax
    lda.l StrikeAnimations,x
    sta.w wBattleAnimation
    lda.l $FE9B58,x
    sta.w wBattleEffectParameter
    jsr.w ApplyIndexedExtras
ResolveIndexedStrikeAt56:
    jsr.w TryFormCounter
ResolveIndexedStrikeAt59:
    rts
ResolveIndexedStrikeEnd:
.ENDS

; Check guard, apply the item formula and then ordinary damage modifiers.
.BANK 2 SLOT 0
.ORG $7D56
.SECTION "ResolveItemHit" FORCE
ResolveItemHit:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveItemHitAt3C
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
    jsr.w CheckGuaranteedHit
    bne ResolveItemHitAt19
    jsr.w CheckStrikeGuard
    bne ResolveItemHitAt1B
ResolveItemHitAt19:
    inc.b battleHits
ResolveItemHitAt1B:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveItemHitAt39
    jsr.w ComputeItemPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveItemHitAt33
    jsr.w ApplyBattleDamage
ResolveItemHitAt33:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
ResolveItemHitAt39:
    jsr.w TryFormCounter
ResolveItemHitAt3C:
    rts
ResolveItemHitEnd:
.ENDS

; Combine the first hit with twice the first party member contribution
; when that actor is available. Restore the original command and packet.
.BANK 2 SLOT 0
.ORG $7D93
.SECTION "ResolvePartnerStrike" FORCE
ResolvePartnerStrike:
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    ldx.b battleActor
    phx
    lda.b battleEffectFlags
    ora.b #$10
    sta.b battleEffectFlags
    stz.b battleStrike
    stz.b battleHits
    stz.b battleCombinedPower
    stz.b $EE
    ldy.w #$0008
    lda (battleCommand),y
    pha
    lda.b battleStrike
    pha
    lda.b battleHits
    pha
    stz.b battleBasePower
    stz.b $EC
    jsr.w ResolveStrikeA
    ldx.b battleBasePower
    stx.b battleCombinedPower
    pla
    sta.b battleHits
    pla
    sta.b battleStrike
    ldy.w #$0006
    lda (battleResult),y
    sta.w wBattleSavedEffect
    jsr.w CountEmbeddedHit
    ldy.w #$0000
    lda (battleCommand),y
    pha
    lda.b #$00
    sta (battleCommand),y
    ldx.w #$2280
    stx.b battleActor
    jsr.w TestParticipantAvailability
    beq ResolvePartnerStrikeAt56
    jmp.w ResolvePartnerStrikeAtD8
ResolvePartnerStrikeAt56:
    ldy.w #$0047
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$F8
    cmp.b #$48
    beq ResolvePartnerStrikeAt86
    cmp.b #$50
    beq ResolvePartnerStrikeAt86
    cmp.b #$58
    beq ResolvePartnerStrikeAt86
    cmp.b #$68
    beq ResolvePartnerStrikeAt86
    cmp.b #$C0
    beq ResolvePartnerStrikeAt86
    ldy.w #$0047
    lda (battleActor),y
    bra ResolvePartnerStrikeAt88
ResolvePartnerStrikeAt86:
    lda.b #$FF
ResolvePartnerStrikeAt88:
    ldy.w #$000A
    sta (battleCommand),y
    sta.b battleWeapon
    ldy.w #$0007
    lda.b #$00
    sta (battleCommand),y
    jsr.w DeriveWeaponCommand
    jsr.w LocateBattleAction
    jsr.w ReadActionParameters
    jsr.w ReadActionProficiency
    jsr.w BuildCombatStats
    ldy.w #$000A
    lda [battleData],y
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jsr (EffectStatHandlers,x)
    lda.b battleStrike
    pha
    lda.b battleHits
    pha
    stz.b battleBasePower
    stz.b $EC
    jsr.w DispatchTargetEffect
    rep #$20
    lda.b battleBasePower
    asl a
    clc
    adc.b battleCombinedPower
    sta.b battleCombinedPower
    sep #$20
    pla
    sta.b battleHits
    pla
    sta.b battleStrike
    jsr.w CountEmbeddedHit
ResolvePartnerStrikeAtD8:
    inc.b battleStrike
    pla
    ldy.w #$0000
    sta (battleCommand),y
    pla
    ldy.w #$0008
    sta (battleCommand),y
    lda.b battleEffectFlags
    and.b #$EF
    sta.b battleEffectFlags
    ldy.w #$0006
    lda.w wBattleSavedEffect
    sta (battleResult),y
    ldy.w #$000B
    lda (battleResult),y
    and.b #$7F
    sta (battleResult),y
    plx
    stx.b battleActor
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    jsr.w SummarizeStrikes
    beq ResolvePartnerStrikeAt11D
    ldx.b battleCombinedPower
    stx.b battleBasePower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolvePartnerStrikeAt11D
    jsr.w ApplyBattleDamage
ResolvePartnerStrikeAt11D:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
    rts
ResolvePartnerStrikeEnd:
.ENDS

; Apply exactly 100 and clear the low pair and bit three at result offset 0B.
.BANK 2 SLOT 0
.ORG $7EB7
.SECTION "ResolveFixedRecovery" FORCE
ResolveFixedRecovery:
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    ldx.w #$0064
    stx.b battleDamage
    jsr.w RestoreCombatHP
    ldy.w #$000B
    lda (battleResult),y
    and.b #$F4
    sta (battleResult),y
    rts
ResolveFixedRecoveryEnd:
.ENDS

; As in the four-ID chain, with bit 40 suppressing intermediate playback.
.BANK 2 SLOT 0
.ORG $7ED7
.SECTION "ResolveMutedChain" FORCE
ResolveMutedChain:
    lda.b battleModeBits
    ora.b #$02
    sta.b battleModeBits
    lda.b battleActionBits
    ora.b #$10
    sta.b battleActionBits
    ldy.w #$0000
ResolveMutedChainLoop0F:
    phy
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    lda [battleData],y
    cmp.b #$FF
    beq ResolveMutedChainAt5C
    ldy.w #$0008
    sta (battleCommand),y
    jsr.w LocateBattleAction
    jsr.w LocateCommandActor
    jsr.w ChooseEmbeddedTarget
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$0C
    beq ResolveMutedChainAt5C
    jsr.w PrepareActionEffect
    jsr.w FinalizeCommandActors
    jsr.w FillTargetFlags
    jsr.w PresentCommandResult
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    bit.w #$0002
    sep #$20
    bne ResolveMutedChainAt53
    lda.b battleFlags
    bit.b #$01
    beq ResolveMutedChainAt5C
ResolveMutedChainAt53:
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    ply
    bra ResolveMutedChainAt72
ResolveMutedChainAt5C:
    lda.b battleActionBits
    ora.b #$40
    sta.b battleActionBits
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    ply
    iny
    cpy.w #$0004
    bne ResolveMutedChainLoop0F
    jsr.w CheckBattleEnd
ResolveMutedChainAt72:
    lda.b battleModeBits
    and.b #$FD
    sta.b battleModeBits
    lda.b battleActionBits
    and.b #$AF
    ora.b #$80
    sta.b battleActionBits
    rts
ResolveMutedChainEnd:
.ENDS

; Set target LP to zero. The special caller appends a subject result
; and assigns outcome 0F.
.BANK 2 SLOT 0
.ORG $7F58
.SECTION "ResolveFinalBlow" FORCE
ResolveFinalBlow:
    ldy.w #$0005
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    ldy.w #$0005
    lda.b #$01
    sta (battleResult),y
    ldy.w #$0006
    lda.b #$00
    sta (battleResult),y
    ldy.w #$0018
    lda.b #$00
    sta (battleTarget),y
    jsr.w RemoveSpentActor
    jsr.w CheckBattleEnd
    lda.b battleWindowFlags
    bit.b #$20
    beq ResolveFinalBlowAt4F
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    ldy.w #$0000
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    ldy.w #$0005
    lda.b #$80
    sta (battleActor),y
    inc.w wBattlePacketResults
    lda.b #$0F
    sta.b battleOutcome
ResolveFinalBlowAt4F:
    rts
ResolveFinalBlowEnd:
.ENDS

; Require the target class before testing guard and accuracy.
.BANK 2 SLOT 0
.ORG $7FA8
.SECTION "ResolveClassCondition" FORCE
ResolveClassCondition:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveClassConditionAt66
    jsr.w SelectActionPresentation
    ldy.w #$0003
    lda (battleTarget),y
    and.b #$E0
    bit.b battlePower
    bne ResolveClassConditionAt3C
    lda.b battlePower
    and.b #$1F
    sta.b battleWorkA
    lda (battleTarget),y
    and.b #$1F
    cmp.b battleWorkA
    beq ResolveClassConditionAt3C
    lda.w wBattlePacketEffect
    and.b #$7F
    sta.w wBattlePacketEffect
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra ResolveClassConditionAt66
ResolveClassConditionAt3C:
    stz.b battleStrike
    stz.b battleHits
    jsr.w CheckGuaranteedHit
    bne ResolveClassConditionAt4F
    jsr.w RollConditionGuard
    bne ResolveClassConditionAt51
    jsr.w TestClassCondition
    bne ResolveClassConditionAt51
ResolveClassConditionAt4F:
    inc.b battleHits
ResolveClassConditionAt51:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq ResolveClassConditionAt63
    jsr.w ApplyDamageGuards
    bne ResolveClassConditionAt60
    jsr.w RedirectActiveCommand
ResolveClassConditionAt60:
    jsr.w CheckBattleEnd
ResolveClassConditionAt63:
    jsr.w TryFormCounter
ResolveClassConditionAt66:
    rts
ResolveClassConditionEnd:
.ENDS

; Preserve the high environment bits and set the field and stage to four.
.BANK 2 SLOT 0
.ORG $800F
.SECTION "BeginBattleStageFour" FORCE
BeginBattleStageFour:
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    lda.b battleEnvironment
    and.b #$C0
    ora.b #$04
    sta.b battleEnvironment
    lda.b #$04
    sta.w wBattlePattern
    jsr.w RebuildStageEnemy
    rts
BeginBattleStageFourEnd:
.ENDS

; Use the pair indexed by stage minus six to set the effect and field.
.BANK 2 SLOT 0
.ORG $802E
.SECTION "ApplyBattleStageField" FORCE
ApplyBattleStageField:
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    jsr.w ChooseUnusedStage
    lda.w wBattlePattern
    rep #$20
    and.w #$00FF
    sec
    sbc.w #$0006
    asl a
    tax
    sep #$20
    lda.l StageFieldPairs,x
    sta.w wBattleStageEffect
    lda.b $21
    ora.b #$01
    sta.b $21
    lda.l StageFieldPairs+$1,x
    sta.b battleWorkA
    lda.b battleEnvironment
    and.b #$C0
    ora.b battleWorkA
    sta.b battleEnvironment
    rts
ApplyBattleStageFieldEnd:
.ENDS

; Replace the packet actor and set result bit 15 on success.
.BANK 2 SLOT 0
.ORG $8073
.SECTION "ResolveActorSwap" FORCE
ResolveActorSwap:
    jsr.w FindFallenMember
    bne ResolveActorSwapAt26
    jsr.w PickSwapPartner
    ldy.w #$0000
    lda.w wBattleSwapSlot
    sta (battleResult),y
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$8000
    sta (battleResult),y
    sep #$20
    lda.b battleOrderFlags
    ora.b #$40
    sta.b battleOrderFlags
    bra ResolveActorSwapAt3E
ResolveActorSwapAt26:
    ldy.w #$0000
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
ResolveActorSwapAt3E:
    rts
ResolveActorSwapEnd:
.ENDS

; Clear temporary conditions and reset both stage thresholds.
.BANK 2 SLOT 0
.ORG $80B2
.SECTION "ResetStageConditions" FORCE
ResetStageConditions:
    jsr.w SelectActionPresentation
    lda.b #$FE
    sta.b battleAccuracy
    jsr.w RestoreMaskedAttributes
    lda.b #$3F
    sta.b battleEffectParameter
    jsr.w ClearSelectedConditions
    jsr.w ClearTargetTimers
    ldy.w #$0008
    lda (battleTarget),y
    and.b #$C0
    sta (battleTarget),y
    ldy.w #$0009
    lda (battleTarget),y
    and.b #$0F
    sta (battleTarget),y
    stz.w wBattleStageRollA
    stz.w wBattleStageRollB
    rts
ResetStageConditionsEnd:
.ENDS

; Repeated strike with an explicit command override and status bypass.
.BANK 2 SLOT 0
.ORG $80DF
.SECTION "ResolveFinalStrike" FORCE
ResolveFinalStrike:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne ResolveFinalStrikeAt54
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
ResolveFinalStrikeLoop0F:
    ldy.w #$0006
    lda (battleCommand),y
    cmp.b #$80
    beq ResolveFinalStrikeAt2B
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$FE
    bne ResolveFinalStrikeAt2B
    jsr.w CheckStrikeGuard
    bne ResolveFinalStrikeAt2D
    jsr.w TestStrikeC
    bne ResolveFinalStrikeAt2D
ResolveFinalStrikeAt2B:
    inc.b battleHits
ResolveFinalStrikeAt2D:
    inc.b battleStrike
    lda.b battleStrike
    cmp.b battleAttempts
    bne ResolveFinalStrikeLoop0F
    jsr.w SummarizeStrikes
    beq ResolveFinalStrikeAt51
    jsr.w ComputeStrikePower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolveFinalStrikeAt4B
    jsr.w ApplyBattleDamage
ResolveFinalStrikeAt4B:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
ResolveFinalStrikeAt51:
    jsr.w TryFormCounter
ResolveFinalStrikeAt54:
    rts
ResolveFinalStrikeEnd:
.ENDS
