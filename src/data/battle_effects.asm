; Setup by effect, including five disabled entries tested before dispatch.
.BANK 2 SLOT 0
.ORG $69DF
.SECTION "EffectStatHandlers" FORCE
EffectStatHandlers:
    .DW UseStrengthDexterity, UseStrength, UseDexterityStrength, UseStrengthSpeed
    .DW KeepItemStats, $FFFF, UseFlatStrength, UseFlatIntelligence
    .DW UseFlatEndurance, UseFlatWill, UseRecoveryIntelligence, $FFFF
    .DW UseSpellIntelligence, UseGuardedIntelligence, UseConditionWill, UseModifierWill
    .DW KeepChainStats, KeepSupportStats, UseAlternateConditionWill, KeepCureStats
    .DW KeepNestedStats, KeepAllyStats, KeepFormStats, $FFFF
    .DW UseContestWill, UseClassStrikeStats, ReadRepeatCount, UseDrainIntelligence
    .DW UseGroupDrainIntelligence, UseTransferIntelligence, UseDelayedIntelligence, $FFFF
    .DW UseCharmCondition, UseConditionalStrike, UseScreenedStrike, KeepLockStats
    .DW KeepFieldStats, UseDeferredStrength, UsePreparedCondition, $FFFF
    .DW UseIndexedStrike, UseItemIntelligence, UsePartnerStrike, KeepFixedStats
    .DW KeepSequenceStats, KeepFinalStats, KeepClassStats, KeepStageStats
    .DW KeepStageFieldStats, KeepSwapStats, KeepResetStats, UseFinalStrikeStats
EffectStatHandlersEnd:
.ENDS

; Per-target execution by effect. All 52 slots have destinations.
.BANK 2 SLOT 0
.ORG $6E85
.SECTION "EffectHandlers" FORCE
EffectHandlers:
    .DW ResolveStrikeA, ResolveStrikeB, ResolveStrikeC, ResolveStrikeD
    .DW ResolveItemRecovery, ResolvePhysicalCounter, ResolveStrengthHit, ResolveIntelligenceHit
    .DW ResolveEnduranceHit, ResolveWillHit, ResolveRecoverySpell, ResolveWeaponCounter
    .DW ResolveSpellHit, ResolveAlternateSpell, ResolveCondition, ResolveStatModifier
    .DW ResolveActionChain, ResolveSupportEffect, ResolveAlternateCondition, ResolveCure
    .DW ResolveNestedEffect, ResolveAllyFlags, ResolveFormChange, ResolveFormCounter
    .DW ResolveWillContest, ResolveClassStrike, ResolveRepeatedAction, ResolveDrain
    .DW ResolveGroupDrain, ResolveTransfer, ScheduleDelayedAction, ResolveDelayedAction
    .DW ResolveCharmEffect, ResolveConditionalStrike, ResolveScreenedStrike, ResolveEscapeLock
    .DW LockBattleField, DeferStrengthHit, ResolvePreparedCondition, ResolveReturnRecovery
    .DW ResolveIndexedStrike, ResolveItemHit, ResolvePartnerStrike, ResolveFixedRecovery
    .DW ResolveMutedChain, ResolveFinalBlow, ResolveClassCondition, BeginBattleStageFour
    .DW ApplyBattleStageField, ResolveActorSwap, ResetStageConditions, ResolveFinalStrike
EffectHandlersEnd:
.ENDS

; IDs 20..5F use C2 code addresses. The consumer copies one word to
; 0A00 and checks FFFF before the indirect jump in C2.
.BANK 23 SLOT 0
.ORG $E52A
.SECTION "CombinationHandlers" FORCE
CombinationHandlers:
    .DW ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal
    .DW ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal
    .DW ResolvePartnerTotal, ResolvePartnerSide, $FFFF, $FFFF
    .DW ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal
    .DW ResolvePartnerTotal, $FFFF, $FFFF, $FFFF
    .DW ResolvePartnerSide, ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal
    .DW ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal
    .DW ResolvePartnerSide, ResolvePartnerSide, ResolvePartnerSide, $FFFF
    .DW ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal
    .DW ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerSide
    .DW ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal
    .DW ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal, ResolvePartnerTotal
    .DW ResolvePartnerSide, ResolveDelayedCombination, ResolvePartnerSide, ResolvePartnerTotal
    .DW ResolveDelayedCombination, ResolveGroupPartnerSpell, ResolveScenarioCombination, ResolvePartnerSide
    .DW ResolvePartnerTotal, ResolvePartnerSelfEffects, ResolvePartnerSide, ResolveGroupPartnerSpell
    .DW ResolveSinglePartnerSpell, ResolvePartnerTotal, ResolvePartnerSide, ResolveGroupPartnerSpell
CombinationHandlersEnd:
.ENDS
