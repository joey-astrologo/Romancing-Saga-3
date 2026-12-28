; Populate the packet and derive stats before dispatching action byte 0A.
; Reject indices above 33 and the five FFFF setup entries.
.BANK 2 SLOT 0
.ORG $6A47
.SECTION "PrepareActionEffect" FORCE
PrepareActionEffect:
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$FF
    beq MarkSkippedAction
    jsr.w FindSecondWeapon
    jsl.l ClearBattlePacket
    jsl.l LoadBattleWeapons
    jsr.w CheckEnemyActionUnlock
    jsr.w SubstituteConditionAction
    jsr.w TryTechniqueSpark
    jsr.w CheckTechniqueMastery
    jsr.w ChargeCommand
    jsr.w ReadActionParameters
    jsr.w ReadActionProficiency
    jsr.w ApplyCommandBoost
    jsr.w BuildCombatStats
    jsr.w StartActionPacket
    lda.b battleActionBits
    bit.b #$20
    bne MarkSkippedAction
    jsr.w ShowActionCaption
    ldy.w #$000A
    lda [battleData],y
    cmp.b #$FF
    beq MarkSkippedAction
    cmp.b #$34
    bcs MarkSkippedAction
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l EffectStatHandlers,x
    cmp.w #$FFFF
    sep #$20
    beq MarkSkippedAction
    jsr (EffectStatHandlers,x)
    jsr.w ReadActionTarget
    jsr.w RouteActionTargets
    bra MarkSkippedActionAt1E
PrepareActionEffectEnd:
.ENDS

; Record the command actor, set result bit zero and suppress playback.
.BANK 2 SLOT 0
.ORG $6AAC
.SECTION "MarkSkippedAction" FORCE
MarkSkippedAction:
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
    lda.b battleActionBits
    ora.b #$80
    sta.b battleActionBits
MarkSkippedActionAt1E:
    rts
MarkSkippedActionEnd:
.ENDS

; Use adjusted strength followed by dexterity.
.BANK 2 SLOT 0
.ORG $6ACB
.SECTION "UseStrengthDexterity" FORCE
UseStrengthDexterity:
    lda.w wBattleStrength
    sta.b battleStatA
    lda.w wBattleDexterity
    sta.b battleStatB
    rts
UseStrengthDexterityEnd:
.ENDS

; Use adjusted strength alone.
.BANK 2 SLOT 0
.ORG $6AD6
.SECTION "UseStrength" FORCE
UseStrength:
    lda.w wBattleStrength
    sta.b battleStatA
    rts
UseStrengthEnd:
.ENDS

; Swap the first two attributes.
.BANK 2 SLOT 0
.ORG $6ADC
.SECTION "UseDexterityStrength" FORCE
UseDexterityStrength:
    lda.w wBattleDexterity
    sta.b battleStatA
    lda.w wBattleStrength
    sta.b battleStatB
    rts
UseDexterityStrengthEnd:
.ENDS

; Pair strength with adjusted speed.
.BANK 2 SLOT 0
.ORG $6AE7
.SECTION "UseStrengthSpeed" FORCE
UseStrengthSpeed:
    lda.w wBattleStrength
    sta.b battleStatA
    lda.w wBattleSpeed
    sta.b battleStatB
    rts
UseStrengthSpeedEnd:
.ENDS

; Add target modifiers to strength and speed, then load byte 1F.
; The speed addition follows CLD, preserving incoming carry.
.BANK 2 SLOT 0
.ORG $6AF2
.SECTION "ReadCounterDefense" FORCE
ReadCounterDefense:
    ldy.w #$001E
    lda (battleTarget),y
    sta.b battleStatA
    ldy.w #$000E
    lda (battleTarget),y
    clc
    adc.b battleStatA
    jsr.w CapCombatStat
    sta.b battleStatA
    ldy.w #$0020
    lda (battleTarget),y
    sta.b battleStatB
    ldy.w #$0011
    lda (battleTarget),y
    cld
    adc.b battleStatB
    jsr.w CapCombatStat
    sta.b battleStatB
    ldy.w #$001F
    lda (battleTarget),y
    sta.b battleDefense
    rts
ReadCounterDefenseEnd:
.ENDS

; Same two capped sums, leaving the defense byte alone.
.BANK 2 SLOT 0
.ORG $6B22
.SECTION "ReadCounterStats" FORCE
ReadCounterStats:
    ldy.w #$001E
    lda (battleTarget),y
    sta.b battleStatA
    ldy.w #$000E
    lda (battleTarget),y
    clc
    adc.b battleStatA
    jsr.w CapCombatStat
    sta.b battleStatA
    ldy.w #$0020
    lda (battleTarget),y
    sta.b battleStatB
    ldy.w #$0011
    lda (battleTarget),y
    cld
    adc.b battleStatB
    jsr.w CapCombatStat
    sta.b battleStatB
    rts
ReadCounterStatsEnd:
.ENDS

; Temporarily evaluate the acting slot through the target pointer.
.BANK 2 SLOT 0
.ORG $6B4B
.SECTION "UseActorCounterDefense" FORCE
UseActorCounterDefense:
    ldx.b battleTarget
    phx
    ldx.b battleActor
    stx.b battleTarget
    jsr.w ReadCounterDefense
    plx
    stx.b battleTarget
    rts
UseActorCounterDefenseEnd:
.ENDS

; Read both attributes without replacing defense.
.BANK 2 SLOT 0
.ORG $6B59
.SECTION "UseActorCounterStats" FORCE
UseActorCounterStats:
    ldx.b battleTarget
    phx
    ldx.b battleActor
    stx.b battleTarget
    jsr.w ReadCounterStats
    plx
    stx.b battleTarget
    rts
UseActorCounterStatsEnd:
.ENDS

; Effect 04 uses the item fields directly.
.BANK 2 SLOT 0
.ORG $6B67
.SECTION "KeepItemStats" FORCE
KeepItemStats:
    rts
KeepItemStatsEnd:
.ENDS

; Effect 06 reads strength.
.BANK 2 SLOT 0
.ORG $6B68
.SECTION "UseFlatStrength" FORCE
UseFlatStrength:
    lda.w wBattleStrength
    sta.b battleStatA
    rts
UseFlatStrengthEnd:
.ENDS

; Effect 07 reads intelligence.
.BANK 2 SLOT 0
.ORG $6B6E
.SECTION "UseFlatIntelligence" FORCE
UseFlatIntelligence:
    lda.w wBattleIntelligence
    sta.b battleStatA
    rts
UseFlatIntelligenceEnd:
.ENDS

; Effect 08 reads endurance.
.BANK 2 SLOT 0
.ORG $6B74
.SECTION "UseFlatEndurance" FORCE
UseFlatEndurance:
    lda.w wBattleEndurance
    sta.b battleStatA
    rts
UseFlatEnduranceEnd:
.ENDS

; Effect 09 also serves the panel estimate.
.BANK 2 SLOT 0
.ORG $6B7A
.SECTION "UseFlatWill" FORCE
UseFlatWill:
    lda.w wBattleWill
    sta.b battleStatA
    rts
UseFlatWillEnd:
.ENDS

; Effect 0A uses intelligence for recovery.
.BANK 2 SLOT 0
.ORG $6B80
.SECTION "UseRecoveryIntelligence" FORCE
UseRecoveryIntelligence:
    lda.w wBattleIntelligence
    sta.b battleStatA
    rts
UseRecoveryIntelligenceEnd:
.ENDS

; Effect 0C supplies the spell power attribute.
.BANK 2 SLOT 0
.ORG $6B86
.SECTION "UseSpellIntelligence" FORCE
UseSpellIntelligence:
    lda.w wBattleIntelligence
    sta.b battleStatA
    rts
UseSpellIntelligenceEnd:
.ENDS

; Effect 0D supplies the alternate spell attribute.
.BANK 2 SLOT 0
.ORG $6B8C
.SECTION "UseGuardedIntelligence" FORCE
UseGuardedIntelligence:
    lda.w wBattleIntelligence
    sta.b battleStatA
    rts
UseGuardedIntelligenceEnd:
.ENDS

; Read the resistance mask and scale before selecting will.
.BANK 2 SLOT 0
.ORG $6B92
.SECTION "UseConditionWill" FORCE
UseConditionWill:
    ldy.w #$0002
    lda [battleData],y
    sta.b battleAttempts
    ldy.w #$0003
    lda [battleData],y
    sta.b battleScale
    lda.w wBattleWill
    sta.b battleStatA
    rts
UseConditionWillEnd:
.ENDS

; Effect 0F loads will only.
.BANK 2 SLOT 0
.ORG $6BA6
.SECTION "UseModifierWill" FORCE
UseModifierWill:
    lda.w wBattleWill
    sta.b battleStatA
    rts
UseModifierWillEnd:
.ENDS

; A chained action resolves its own parameters.
.BANK 2 SLOT 0
.ORG $6BAC
.SECTION "KeepChainStats" FORCE
KeepChainStats:
    rts
KeepChainStatsEnd:
.ENDS

; The support path uses the previously resolved fields.
.BANK 2 SLOT 0
.ORG $6BAD
.SECTION "KeepSupportStats" FORCE
KeepSupportStats:
    rts
KeepSupportStatsEnd:
.ENDS

; Load bytes two and three and will for the alternate condition test.
.BANK 2 SLOT 0
.ORG $6BAE
.SECTION "UseAlternateConditionWill" FORCE
UseAlternateConditionWill:
    ldy.w #$0002
    lda [battleData],y
    sta.b battleAttempts
    ldy.w #$0003
    lda [battleData],y
    sta.b battleScale
    lda.w wBattleWill
    sta.b battleStatA
    rts
UseAlternateConditionWillEnd:
.ENDS

; Effect 13 may also restore HP.
.BANK 2 SLOT 0
.ORG $6BC2
.SECTION "KeepCureStats" FORCE
KeepCureStats:
    rts
KeepCureStatsEnd:
.ENDS

; Effect 14 runs another action.
.BANK 2 SLOT 0
.ORG $6BC3
.SECTION "KeepNestedStats" FORCE
KeepNestedStats:
    rts
KeepNestedStatsEnd:
.ENDS

; Effect 15 merges target flags.
.BANK 2 SLOT 0
.ORG $6BC4
.SECTION "KeepAllyStats" FORCE
KeepAllyStats:
    rts
KeepAllyStatsEnd:
.ENDS

; Effect 16 sets a form.
.BANK 2 SLOT 0
.ORG $6BC5
.SECTION "KeepFormStats" FORCE
KeepFormStats:
    rts
KeepFormStatsEnd:
.ENDS

; Add the acting member modifier to byte 22 and cap it.
.BANK 2 SLOT 0
.ORG $6BC6
.SECTION "ComputeReturnIntelligence" FORCE
ComputeReturnIntelligence:
    ldy.w #$0022
    lda (battleActor),y
    sta.b battleStatA
    ldy.w #$000F
    lda (battleActor),y
    clc
    adc.b battleStatA
    jsr.w CapCombatStat
    sta.b battleStatA
    rts
ComputeReturnIntelligenceEnd:
.ENDS

; Effect 18 supplies will.
.BANK 2 SLOT 0
.ORG $6BDB
.SECTION "UseContestWill" FORCE
UseContestWill:
    lda.w wBattleWill
    sta.b battleStatA
    rts
UseContestWillEnd:
.ENDS

; Effect 19 uses dexterity and strength in that order.
.BANK 2 SLOT 0
.ORG $6BE1
.SECTION "UseClassStrikeStats" FORCE
UseClassStrikeStats:
    lda.w wBattleDexterity
    sta.b battleStatA
    lda.w wBattleStrength
    sta.b battleStatB
    rts
UseClassStrikeStatsEnd:
.ENDS

; Read the base count before the proficiency adjustment.
.BANK 2 SLOT 0
.ORG $6BEC
.SECTION "ReadRepeatCount" FORCE
ReadRepeatCount:
    ldy.w #$0002
    lda [battleData],y
    sta.b battleAttempts
    rts
ReadRepeatCountEnd:
.ENDS

; Effect 1B supplies intelligence for draining.
.BANK 2 SLOT 0
.ORG $6BF4
.SECTION "UseDrainIntelligence" FORCE
UseDrainIntelligence:
    lda.w wBattleIntelligence
    sta.b battleStatA
    rts
UseDrainIntelligenceEnd:
.ENDS

; Share the single-target drain setup.
.BANK 2 SLOT 0
.ORG $6BFA
.SECTION "UseGroupDrainIntelligence" FORCE
UseGroupDrainIntelligence:
    jsr.w UseDrainIntelligence
    rts
UseGroupDrainIntelligenceEnd:
.ENDS

; Take a parameter from byte two and use intelligence.
.BANK 2 SLOT 0
.ORG $6BFE
.SECTION "UseTransferIntelligence" FORCE
UseTransferIntelligence:
    ldy.w #$0002
    lda [battleData],y
    sta.b battleAttempts
    lda.w wBattleIntelligence
    sta.b battleStatA
    rts
UseTransferIntelligenceEnd:
.ENDS

; Effect 1E sets up a deferred action.
.BANK 2 SLOT 0
.ORG $6C0B
.SECTION "UseDelayedIntelligence" FORCE
UseDelayedIntelligence:
    lda.w wBattleIntelligence
    sta.b battleStatA
    rts
UseDelayedIntelligenceEnd:
.ENDS

; Load mask, scale and charm.
.BANK 2 SLOT 0
.ORG $6C11
.SECTION "UseCharmCondition" FORCE
UseCharmCondition:
    ldy.w #$0002
    lda [battleData],y
    sta.b battleAttempts
    ldy.w #$0003
    lda [battleData],y
    sta.b battleScale
    lda.w wBattleCharm
    sta.b battleStatA
    rts
UseCharmConditionEnd:
.ENDS

; Read attempts and combine adjusted strength and speed.
.BANK 2 SLOT 0
.ORG $6C25
.SECTION "UseConditionalStrike" FORCE
UseConditionalStrike:
    ldy.w #$0002
    lda [battleData],y
    sta.b battleAttempts
    lda.w wBattleStrength
    sta.b battleStatA
    lda.w wBattleSpeed
    sta.b battleStatB
    rts
UseConditionalStrikeEnd:
.ENDS

; Use strength and speed for effect 22.
.BANK 2 SLOT 0
.ORG $6C37
.SECTION "UseScreenedStrike" FORCE
UseScreenedStrike:
    lda.w wBattleStrength
    sta.b battleStatA
    lda.w wBattleSpeed
    sta.b battleStatB
    rts
UseScreenedStrikeEnd:
.ENDS

; Effect 23 sets the escape restriction.
.BANK 2 SLOT 0
.ORG $6C42
.SECTION "KeepLockStats" FORCE
KeepLockStats:
    rts
KeepLockStatsEnd:
.ENDS

; Effect 24 uses cost and action parameters.
.BANK 2 SLOT 0
.ORG $6C43
.SECTION "KeepFieldStats" FORCE
KeepFieldStats:
    rts
KeepFieldStatsEnd:
.ENDS

; Effect 25 sets up a delayed strike.
.BANK 2 SLOT 0
.ORG $6C44
.SECTION "UseDeferredStrength" FORCE
UseDeferredStrength:
    lda.w wBattleStrength
    sta.b battleStatA
    rts
UseDeferredStrengthEnd:
.ENDS

; Run the condition precheck before loading mask, scale and will.
.BANK 2 SLOT 0
.ORG $6C4A
.SECTION "UsePreparedCondition" FORCE
UsePreparedCondition:
    jsr.w PickBattleCondition
    ldy.w #$0002
    lda [battleData],y
    sta.b battleAttempts
    ldy.w #$0003
    lda [battleData],y
    sta.b battleScale
    lda.w wBattleWill
    sta.b battleStatA
    rts
UsePreparedConditionEnd:
.ENDS

; Effect 28 uses an action count and the strength and speed pair.
.BANK 2 SLOT 0
.ORG $6C61
.SECTION "UseIndexedStrike" FORCE
UseIndexedStrike:
    ldy.w #$0002
    lda [battleData],y
    sta.b battleAttempts
    lda.w wBattleStrength
    sta.b battleStatA
    lda.w wBattleSpeed
    sta.b battleStatB
    rts
UseIndexedStrikeEnd:
.ENDS

; Effect 29 supplies intelligence for the item formula.
.BANK 2 SLOT 0
.ORG $6C73
.SECTION "UseItemIntelligence" FORCE
UseItemIntelligence:
    lda.w wBattleIntelligence
    sta.b battleStatA
    rts
UseItemIntelligenceEnd:
.ENDS

; Effect 2A begins with strength and dexterity.
.BANK 2 SLOT 0
.ORG $6C79
.SECTION "UsePartnerStrike" FORCE
UsePartnerStrike:
    lda.w wBattleStrength
    sta.b battleStatA
    lda.w wBattleDexterity
    sta.b battleStatB
    rts
UsePartnerStrikeEnd:
.ENDS

; Effect 2B uses a constant amount.
.BANK 2 SLOT 0
.ORG $6C84
.SECTION "KeepFixedStats" FORCE
KeepFixedStats:
    rts
KeepFixedStatsEnd:
.ENDS

; Effect 2C interprets a sequence.
.BANK 2 SLOT 0
.ORG $6C85
.SECTION "KeepSequenceStats" FORCE
KeepSequenceStats:
    rts
KeepSequenceStatsEnd:
.ENDS

; Effect 2D clears LP directly.
.BANK 2 SLOT 0
.ORG $6C86
.SECTION "KeepFinalStats" FORCE
KeepFinalStats:
    rts
KeepFinalStatsEnd:
.ENDS

; Effect 2E tests the class parameter.
.BANK 2 SLOT 0
.ORG $6C87
.SECTION "KeepClassStats" FORCE
KeepClassStats:
    rts
KeepClassStatsEnd:
.ENDS

; Effect 2F switches stage.
.BANK 2 SLOT 0
.ORG $6C88
.SECTION "KeepStageStats" FORCE
KeepStageStats:
    rts
KeepStageStatsEnd:
.ENDS

; Effect 30 reads its own stage pair.
.BANK 2 SLOT 0
.ORG $6C89
.SECTION "KeepStageFieldStats" FORCE
KeepStageFieldStats:
    rts
KeepStageFieldStatsEnd:
.ENDS

; Effect 31 replaces the result actor.
.BANK 2 SLOT 0
.ORG $6C8A
.SECTION "KeepSwapStats" FORCE
KeepSwapStats:
    rts
KeepSwapStatsEnd:
.ENDS

; Effect 32 clears stage fields.
.BANK 2 SLOT 0
.ORG $6C8B
.SECTION "KeepResetStats" FORCE
KeepResetStats:
    rts
KeepResetStatsEnd:
.ENDS

; Effect 33 takes dexterity before strength.
.BANK 2 SLOT 0
.ORG $6C8C
.SECTION "UseFinalStrikeStats" FORCE
UseFinalStrikeStats:
    lda.w wBattleDexterity
    sta.b battleStatA
    lda.w wBattleStrength
    sta.b battleStatB
    rts
UseFinalStrikeStatsEnd:
.ENDS
