; Log incoming damage before scaling. Already down or marked
; targets use the LP path. Otherwise compare adjusted damage
; against current HP and then check removal.
.BANK 2 SLOT 0
.ORG $9A53
.SECTION "ApplyBattleDamage" FORCE
ApplyBattleDamage:
    lda.b battleEffectFlags
    bit.b #$10
    bne CheckLifeAfterHit
    rep #$20
    ldy.w #$000C
    lda.b battleDamage
    sta (battleResult),y
    ldy.w #$0014
    lda (battleTarget),y
    sep #$20
    beq HitFallenActor
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$10
    beq CheckDamageMode
HitFallenActor:
    jsr.w DamageFallenTarget
    bra CheckLifeAfterHit
CheckDamageMode:
    jsr.w CheckModeDamageFloor
    bne CheckLifeAfterHit
    jsr.w ScaleModeDamage
    rep #$20
    ldy.w #$0014
    lda (battleTarget),y
    cmp.b battleDamage
    sep #$20
    beq LethalDamage
    bcc LethalDamage
    jsr.w SubtractNonlethalDamage
    bra CheckLifeAfterHit
LethalDamage:
    jsr.w KnockOutTarget
CheckLifeAfterHit:
    jsr.w RemoveSpentActor
    rts
ApplyBattleDamageEnd:
.ENDS

; Mark the result and take one LP unless byte 19 bit 7 protects.
.BANK 2 SLOT 0
.ORG $9A9C
.SECTION "DamageFallenTarget" FORCE
DamageFallenTarget:
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$8000
    sta (battleResult),y
    sep #$20
    ldy.w #$0019
    lda (battleTarget),y
    bit.b #$80
    bne EndFallenDamage
    rep #$20
    ldy.w #$000C
    lda.w #$0001
    sta (battleResult),y
    sep #$20
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$02
    sta (battleResult),y
    ldy.w #$0018
    lda (battleTarget),y
    beq EndFallenDamage
    dec a
    sta (battleTarget),y
EndFallenDamage:
    rts
DamageFallenTargetEnd:
.ENDS

; Zero HP first. Enemies and the designated actor lose all LP.
; A high bit in max LP selects removal without the LP decrement.
.BANK 2 SLOT 0
.ORG $9AD3
.SECTION "KnockOutTarget" FORCE
KnockOutTarget:
    rep #$20
    ldy.w #$0014
    lda.w #$0000
    sta (battleTarget),y
    sep #$20
    ldx.b battleTarget
    cpx.w wGrowthExcluded
    beq RemoveAllLife
    cpx.w #$2280
    bcs CheckSpecialLife
RemoveAllLife:
    ldy.w #$0018
    lda.b #$00
    sta (battleTarget),y
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$01
    sta (battleResult),y
    jmp.w DoneKnockout
CheckSpecialLife:
    ldy.w #$0019
    lda (battleTarget),y
    bit.b #$80
    beq TryAutomaticRevival
    lda.b #$00
    ldy.w #$0005
    sta (battleTarget),y
    ldy.w #$0006
    sta (battleTarget),y
    ldy.w #$0007
    lda (battleTarget),y
    and.b #$80
    ora.b #$04
    sta (battleTarget),y
    rep #$20
    ldy.w #$0001
    lda.w #$0010
    sta (battleResult),y
    sep #$20
    bra ResetPartyAfterKO
KnockOutTargetEnd:
.ENDS

; Consume target byte 9 bit 7 and restore full HP if present.
.BANK 2 SLOT 0
.ORG $9B2C
.SECTION "TryAutomaticRevival" FORCE
TryAutomaticRevival:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$80
    beq LosePartyLife
    and.b #$7F
    sta (battleTarget),y
    rep #$20
    ldy.w #$0016
    lda (battleTarget),y
    ldy.w #$0014
    sta (battleTarget),y
    ldy.w #$000C
    sta (battleResult),y
    ldy.w #$0001
    lda.w #$0020
    sta (battleResult),y
    sep #$20
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$03
    sta (battleResult),y
    bra DoneKnockout
TryAutomaticRevivalEnd:
.ENDS

; Decrement LP, set KO and reset conflicting transient state.
; Skip the action lock during periodic processing.
.BANK 2 SLOT 0
.ORG $9B5F
.SECTION "LosePartyLife" FORCE
LosePartyLife:
    ldy.w #$0018
    lda (battleTarget),y
    dec a
    sta (battleTarget),y
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$08
    sta (battleResult),y
    ldy.w #$0005
    lda.b #$80
    sta (battleTarget),y
    ldy.w #$0006
    lda.b #$00
    sta (battleTarget),y
    ldy.w #$0007
    lda (battleTarget),y
    and.b #$84
    sta (battleTarget),y
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$01
    sta (battleResult),y
ResetPartyAfterKO:
    ldx.b battleActor
    phx
    ldx.b battleTarget
    stx.b battleActor
    jsr.w ClearActorConditions
    plx
    stx.b battleActor
    ldy.w #$0009
    lda.b #$00
    sta (battleTarget),y
    jsr.w ClearTargetTimers
    jsr.w CheckModeRemoval
    lda.w wBattleMessage
    cmp.b #$06
    beq DoneKnockout
    ldy.w #$0005
    lda (battleTarget),y
    ora.b #$01
    sta (battleTarget),y
DoneKnockout:
    rts
LosePartyLifeEnd:
.ENDS

; Subtract from HP. Clear status bits 18 outside phase 5.
; This path includes a successful hit with zero damage.
.BANK 2 SLOT 0
.ORG $9BBB
.SECTION "SubtractNonlethalDamage" FORCE
SubtractNonlethalDamage:
    rep #$20
    ldy.w #$0014
    lda (battleTarget),y
    sec
    sbc.b battleDamage
    sta (battleTarget),y
    sep #$20
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$01
    sta (battleResult),y
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$08
    beq CheckHitStatusClear
    jsr.w ReplaceBattleCondition
CheckHitStatusClear:
    lda.b battlePhase
    cmp.b #$05
    beq DoneNonlethal
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$18
    beq DoneNonlethal
    and.b #$E7
    sta (battleTarget),y
    lda.w wBattleMessage
    cmp.b #$06
    beq DoneNonlethal
    ldy.w #$0005
    lda (battleTarget),y
    ora.b #$01
    sta (battleTarget),y
DoneNonlethal:
    rts
SubtractNonlethalDamageEnd:
.ENDS

; Mode 12 first actor only. Suppress subtraction below 1501 HP
; when the mode counters permit.
.BANK 2 SLOT 0
.ORG $9C02
.SECTION "CheckModeDamageFloor" FORCE
CheckModeDamageFloor:
    lda.w wBattleMode
    cmp.b #$12
    bne NoModeFloor
    ldx.b battleTarget
    cpx.w #$2000
    bne NoModeFloor
    lda.w $1424
    cmp.b #$05
    beq NoModeFloor
    cmp.b #$06
    bcs NoModeFloor
    lda.w $1426
    bit.b #$0F
    bne NoModeFloor
    ldx.w wBattleFirstEnemyHP
    cpx.w #$05DD
    bcs NoModeFloor
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$01
    sta (battleResult),y
    lda.b #$FF
    bra EndModeFloor
NoModeFloor:
    lda.b #$00
EndModeFloor:
    rts
CheckModeDamageFloorEnd:
.ENDS

; Mode 12 first actor, submode below six. Divide by ten.
.BANK 2 SLOT 0
.ORG $9C3A
.SECTION "ScaleModeDamage" FORCE
ScaleModeDamage:
    lda.w wBattleMode
    cmp.b #$12
    bne EndDamageScale
    ldx.b battleTarget
    cpx.w #$2000
    bne EndDamageScale
    lda.w $1424
    cmp.b #$06
    bcs EndDamageScale
    lda.b #$0A
    sta.b battleRandomLow
    ldx.b battleDamage
    stx.b battleDividend
    jsr.w DivideBattleByByte
    ldx.b battleDivisor
    stx.b battleDamage
EndDamageScale:
    rts
ScaleModeDamageEnd:
.ENDS

; Saturating LP subtraction using the low byte. A zero word
; sets the failed result bit.
.BANK 2 SLOT 0
.ORG $9C5F
.SECTION "ApplyLifeDamage" FORCE
ApplyLifeDamage:
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$02
    sta (battleResult),y
    rep #$20
    ldy.w #$000C
    lda.b battleDamage
    sta (battleResult),y
    sep #$20
    bne DeductLifeDamage
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra CheckRemainingLP
DeductLifeDamage:
    ldy.w #$0018
    lda (battleTarget),y
    cmp.b battleDamage
    bcs SubtractTargetLP
    lda.b #$00
    bra StoreTargetLP
SubtractTargetLP:
    sec
    sbc.b battleDamage
StoreTargetLP:
    sta (battleTarget),y
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$80
    beq CheckRemainingLP
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$8000
    sta (battleResult),y
    sep #$20
CheckRemainingLP:
    jsr.w RemoveSpentActor
    rts
ApplyLifeDamageEnd:
.ENDS

; With zero LP and no exception, clear HP, mark removal and
; invalidate the actor's work record.
.BANK 2 SLOT 0
.ORG $9CB2
.SECTION "RemoveSpentActor" FORCE
RemoveSpentActor:
    ldy.w #$0018
    lda (battleTarget),y
    bne DoneLifeTest
    jsr.w CheckEnemyLifeException
    bne DoneLifeTest
    rep #$20
    ldy.w #$0014
    lda.w #$0000
    sta (battleTarget),y
    sep #$20
    ldy.w #$0007
    lda.b #$80
    sta (battleTarget),y
    lda.b #$00
    ldy.w #$0005
    sta (battleTarget),y
    ldy.w #$0006
    sta (battleTarget),y
    ldy.w #$0009
    sta (battleTarget),y
    ldx.b battleActor
    phx
    ldx.b battleTarget
    stx.b battleActor
    jsr.w ClearActorConditions
    plx
    stx.b battleActor
    jsr.w ClearTargetTimers
    jsr.w InvalidateTargetWork
DoneLifeTest:
    rts
RemoveSpentActorEnd:
.ENDS

; Preserve only the top two bits of +08 and high five of +04.
.BANK 2 SLOT 0
.ORG $9CF6
.SECTION "ClearActorConditions" FORCE
ClearActorConditions:
    ldy.w #$0008
    lda (battleActor),y
    and.b #$C0
    sta (battleActor),y
    ldy.w #$0004
    lda (battleActor),y
    and.b #$F8
    sta (battleActor),y
    jsr.w ChooseBattleArmorClass
    rts
ClearActorConditionsEnd:
.ENDS

; Clear actor offsets 0C..13 inclusive.
.BANK 2 SLOT 0
.ORG $9D0C
.SECTION "ClearTargetTimers" FORCE
ClearTargetTimers:
    ldy.w #$000C
    lda.b #$00
NextTargetTimer:
    sta (battleTarget),y
    iny
    cpy.w #$0014
    bne NextTargetTimer
    rts
ClearTargetTimersEnd:
.ENDS

; In mode 0C flag downed party actors with bit 04 and invalidate
; their command work entries.
.BANK 2 SLOT 0
.ORG $9D1A
.SECTION "CheckModeRemoval" FORCE
CheckModeRemoval:
    lda.w wBattleMode
    cmp.b #$0C
    bne EndModeRemoval
    ldx.b battleTarget
    cpx.w #$2280
    bcc EndModeRemoval
    ldy.w #$0007
    lda (battleTarget),y
    bit.b #$80
    bne EndModeRemoval
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$C0
    beq EndModeRemoval
    ldy.w #$0007
    lda (battleTarget),y
    ora.b #$04
    sta (battleTarget),y
    jsr.w InvalidateTargetWork
EndModeRemoval:
    rts
CheckModeRemovalEnd:
.ENDS

; Dispatch flagged enemies to the special life checks.
.BANK 2 SLOT 0
.ORG $9D47
.SECTION "CheckEnemyLifeException" FORCE
CheckEnemyLifeException:
    ldx.b battleTarget
    cpx.w #$2280
    bcs NoLifeException
    rep #$20
    ldy.w #$0000
    lda (battleTarget),y
    bit.w #$4000
    sep #$20
    beq NoLifeException
    lda.w wBattleMode
    cmp.b #$0D
    bne CheckFlaggedEnemy
    jsr.w AdvanceDuelScore
NoLifeException:
    lda.b #$00
    bra EndLifeException
CheckFlaggedEnemy:
    jsr.w TryEnemyTransformation
EndLifeException:
    rts
CheckEnemyLifeExceptionEnd:
.ENDS

; FF marks the first byte of the target's nine-byte entry.
.BANK 2 SLOT 0
.ORG $9D6E
.SECTION "InvalidateTargetWork" FORCE
InvalidateTargetWork:
    ldx.b battleSlot
    phx
    ldy.w #$0005
    lda (battleCommand),y
    sta.b $5F
    jsr.w LocateActorWork
    ldx.b $60
    stx.b battleSlot
    ldy.w #$0000
    lda.b #$FF
    sta (battleSlot),y
    plx
    stx.b battleSlot
    rts
InvalidateTargetWorkEnd:
.ENDS

; Test special outcomes first. Check the party before the enemy
; side. No standing party gives 2/0, no enemies gives 0/2.
.BANK 2 SLOT 0
.ORG $9D8A
.SECTION "CheckBattleEnd" FORCE
CheckBattleEnd:
    jsl.l CheckLeaderLoss
    bne MarkBattleExit
    jsl.l CheckPartyRemoval
    bne MarkBattleExit
    jsl.l CountStandingParty
    bne TestEnemySurvivors
    lda.b #$02
    sta.b battleOutcome
    lda.b #$00
    sta.b battleOutcomeSide
    bra MarkBattleExit
TestEnemySurvivors:
    jsl.l CountStandingEnemies
    bne CheckOtherOutcomes
    lda.b #$00
    sta.b battleOutcome
    lda.b #$02
    sta.b battleOutcomeSide
    bra MarkBattleExit
CheckOtherOutcomes:
    jsl.l ResolveScriptedBattle
    bne MarkBattleExit
    jsl.l UpdateBattleFrontLine
    bra DoneBattleEndCheck
MarkBattleExit:
    lda.b battleFlags
    ora.b #$01
    sta.b battleFlags
DoneBattleEndCheck:
    rts
CheckBattleEndEnd:
.ENDS

; Create a self-target result and preserve the previous target.
.BANK 2 SLOT 0
.ORG $A3EF
.SECTION "HealActingCombatant" FORCE
HealActingCombatant:
    ldx.b battleTarget
    phx
    ldy.w #$0000
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    inc.w $0F1C
    ldx.b battleActor
    stx.b battleTarget
    jsl.l CopyTargetDamageFlags
    jsr.w RestoreCombatHP
    plx
    stx.b battleTarget
    rts
HealActingCombatantEnd:
.ENDS

; Cap requested amount at 999, then apply mode scaling. Cap HP
; at the actor maximum. Nonzero healing clears the KO bit.
.BANK 2 SLOT 0
.ORG $A40E
.SECTION "RestoreCombatHP" FORCE
RestoreCombatHP:
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$03
    sta (battleResult),y
    rep #$20
    ldy.w #$0016
    lda (battleTarget),y
    sta.b battleWorkWord
    lda.b battleDamage
    cmp.w #$03E7
    beq StoreHealingRequest
    bcc StoreHealingRequest
    lda.w #$03E7
StoreHealingRequest:
    sta.b battleDamage
    ldy.w #$000C
    lda.b battleDamage
    sta (battleResult),y
    sep #$20
    jsr.w ScaleModeDamage
    rep #$20
    ldy.w #$0014
    lda (battleTarget),y
    clc
    adc.b battleDamage
    cmp.b battleWorkWord
    beq StoreRestoredHP
    bcc StoreRestoredHP
    lda.b battleWorkWord
StoreRestoredHP:
    sta (battleTarget),y
    sep #$20
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$03
    sta (battleResult),y
    ldx.b battleDamage
    beq DoneRestoringHP
    ldy.w #$0005
    lda (battleTarget),y
    and.b #$7F
    sta (battleTarget),y
    jsr.w RestoreArmorFlag
DoneRestoringHP:
    rts
RestoreCombatHPEnd:
.ENDS
