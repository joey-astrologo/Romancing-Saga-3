; Actor byte five bits 18 block application. Otherwise install
; an exclusive condition or increment the low level through three.
.BANK 2 SLOT 0
.ORG $A0CB
.SECTION "MergeBattleCondition" FORCE
MergeBattleCondition:
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$18
    beq MergeBattleConditionAt19
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra MergeBattleConditionAt4F
MergeBattleConditionAt19:
    lda.b battlePower
    bit.b #$0C
    beq MergeBattleConditionAt32
    ldy.w #$0006
    lda (battleTarget),y
    bit.b #$0F
    bne MergeBattleConditionAt4F
    lda (battleTarget),y
    and.b #$F0
    ora.b battlePower
    sta (battleTarget),y
    bra MergeBattleConditionAt4F
MergeBattleConditionAt32:
    ldy.w #$0006
    lda (battleTarget),y
    and.b #$0F
    bit.b #$0C
    bne MergeBattleConditionAt4F
    cmp.b #$03
    beq MergeBattleConditionAt4F
    inc a
    sta.b battleWorkA
    ldy.w #$0006
    lda (battleTarget),y
    and.b #$F0
    ora.b battleWorkA
    sta (battleTarget),y
MergeBattleConditionAt4F:
    rts
MergeBattleConditionEnd:
.ENDS

; Clear the old condition, reroll its type and compute a new duration
; using the first enemy proficiency at 202E.
.BANK 2 SLOT 0
.ORG $A11B
.SECTION "ReplaceBattleCondition" FORCE
ReplaceBattleCondition:
    ldx.b battleSlot
    phx
    lda.b battleProficiency
    pha
    ldy.w #$0005
    lda (battleTarget),y
    and.b #$F7
    sta (battleTarget),y
    ldy.w #$0006
    lda (battleTarget),y
    and.b #$F0
    sta (battleTarget),y
    jsr.w PickBattleCondition
    jsr.w MergeBattleCondition
    ldy.w #$000D
    lda.b #$00
    sta (battleTarget),y
    sty.b battleSlot
    lda.w $202E
    sta.b battleProficiency
    jsr.w ExtendConditionTimer
    pla
    sta.b battleProficiency
    plx
    stx.b battleSlot
    rts
ReplaceBattleConditionEnd:
.ENDS

; Select one of four low condition bits.
.BANK 2 SLOT 0
.ORG $A151
.SECTION "PickBattleCondition" FORCE
PickBattleCondition:
    stz.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    tax
    lda.l ConditionChoices,x
    sta.b battlePower
    rts
PickBattleConditionEnd:
.ENDS

; Add a positive level and HP term plus a 1..64 roll to the selected
; duration byte. Saturate at FF.
.BANK 2 SLOT 0
.ORG $A16B
.SECTION "ExtendConditionTimer" FORCE
ExtendConditionTimer:
    ldy.b battleSlot
    lda (battleTarget),y
    sta.b battleWorkWord
    stz.b $8B
    lda.b battleProficiency
    clc
    adc.b #$40
    sta.b battleTerm
    stz.b $8D
    rep #$20
    ldy.w #$0014
    lda (battleTarget),y
    jsr.w ShiftBattleRightFour
    sta.b battleFactor
    lda.b battleTerm
    cmp.b battleFactor
    bcs ExtendConditionTimerAt28
    lda.w #$0000
    bra ExtendConditionTimerAt2B
ExtendConditionTimerAt28:
    sec
    sbc.b battleFactor
ExtendConditionTimerAt2B:
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b #$40
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    cmp.w #$00FF
    sep #$20
    beq ExtendConditionTimerAt52
    bcc ExtendConditionTimerAt52
    lda.b #$FF
ExtendConditionTimerAt52:
    ldy.b battleSlot
    sta (battleTarget),y
    rts
ExtendConditionTimerEnd:
.ENDS

; Check the two high affinity bits. A rejected pair sets result bit zero.
.BANK 2 SLOT 0
.ORG $A1C2
.SECTION "CheckCharmPair" FORCE
CheckCharmPair:
    ldy.w #$0003
    lda (battleActor),y
    and.b #$C0
    beq CheckCharmPairAt2B
    cmp.b #$80
    bne CheckCharmPairAt15
    lda (battleTarget),y
    bit.b #$40
    bne CheckCharmPairAt27
    bra CheckCharmPairAt2B
CheckCharmPairAt15:
    cmp.b #$40
    bne CheckCharmPairAt21
    lda (battleTarget),y
    bit.b #$80
    bne CheckCharmPairAt27
    bra CheckCharmPairAt2B
CheckCharmPairAt21:
    lda (battleTarget),y
    and.b #$C0
    beq CheckCharmPairAt2B
CheckCharmPairAt27:
    lda.b #$00
    bra CheckCharmPairAt3B
CheckCharmPairAt2B:
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    lda.b #$FF
CheckCharmPairAt3B:
    rts
CheckCharmPairEnd:
.ENDS

; Copy selected saved bytes 67..6D back to 1E..24.
.BANK 2 SLOT 0
.ORG $A1FE
.SECTION "RestoreMaskedAttributes" FORCE
RestoreMaskedAttributes:
    lda.b battleAccuracy
    sta.b battleWorkA
    ldx.w #$0067
    ldy.w #$001E
RestoreMaskedAttributesLoop0A:
    asl.b battleWorkA
    bcs RestoreMaskedAttributesAt16
RestoreMaskedAttributesLoop0E:
    inx
    iny
    cpy.w #$0025
    bne RestoreMaskedAttributesLoop0A
    rts
RestoreMaskedAttributesAt16:
    phy
    txy
    lda (battleTarget),y
    ply
    sta (battleTarget),y
    bra RestoreMaskedAttributesLoop0E
RestoreMaskedAttributesEnd:
.ENDS

; Shift the power mask through offsets 0E..13 and add DB as a byte.
.BANK 2 SLOT 0
.ORG $A21D
.SECTION "IncreaseTemporaryStats" FORCE
IncreaseTemporaryStats:
    lda.b battlePower
    sta.b battleWorkA
    ldy.w #$000E
IncreaseTemporaryStatsLoop07:
    asl.b battleWorkA
    bcs IncreaseTemporaryStatsAt12
IncreaseTemporaryStatsLoop0B:
    iny
    cpy.w #$0014
    bne IncreaseTemporaryStatsLoop07
    rts
IncreaseTemporaryStatsAt12:
    lda (battleActor),y
    clc
    adc.b battleAttempts
    sta (battleActor),y
    bra IncreaseTemporaryStatsLoop0B
IncreaseTemporaryStatsEnd:
.ENDS

; Restore half the saved value or subtract DB with a floor of zero.
.BANK 2 SLOT 0
.ORG $A238
.SECTION "ReduceSelectedStats" FORCE
ReduceSelectedStats:
    lda.b battlePower
    sta.b battleWorkA
    ldx.w #$0067
    ldy.w #$001E
ReduceSelectedStatsLoop0A:
    asl.b battleWorkA
    bcs ReduceSelectedStatsAt16
ReduceSelectedStatsLoop0E:
    inx
    iny
    cpy.w #$0025
    bne ReduceSelectedStatsLoop0A
    rts
ReduceSelectedStatsAt16:
    lda.b battleAttempts
    bit.b #$80
    beq ReduceSelectedStatsAt26
    phy
    txy
    lda (battleTarget),y
    lsr a
    ply
    sta (battleTarget),y
    bra ReduceSelectedStatsLoop0E
ReduceSelectedStatsAt26:
    phy
    txy
    lda (battleTarget),y
    cmp.b battleAttempts
    bcs ReduceSelectedStatsAt32
    lda.b #$00
    bra ReduceSelectedStatsAt35
ReduceSelectedStatsAt32:
    sec
    sbc.b battleAttempts
ReduceSelectedStatsAt35:
    ply
    sta (battleTarget),y
    bra ReduceSelectedStatsLoop0E
ReduceSelectedStatsEnd:
.ENDS

; When bit zero is set apply the half or subtraction rule to 5B..5F.
.BANK 2 SLOT 0
.ORG $A272
.SECTION "ReduceSavedDefenses" FORCE
ReduceSavedDefenses:
    lda.b battlePower
    bit.b #$01
    beq ReduceSavedDefensesAt35
    ldx.w #$0072
    ldy.w #$005B
ReduceSavedDefensesLoop0C:
    lda.b battleAttempts
    bit.b #$80
    beq ReduceSavedDefensesAt1C
    phy
    txy
    lda (battleTarget),y
    lsr a
    ply
    sta (battleTarget),y
    bra ReduceSavedDefensesAt2E
ReduceSavedDefensesAt1C:
    phy
    txy
    lda (battleTarget),y
    cmp.b battleAttempts
    bcs ReduceSavedDefensesAt28
    lda.b #$00
    bra ReduceSavedDefensesAt2B
ReduceSavedDefensesAt28:
    sec
    sbc.b battleAttempts
ReduceSavedDefensesAt2B:
    ply
    sta (battleTarget),y
ReduceSavedDefensesAt2E:
    inx
    iny
    cpy.w #$0060
    bne ReduceSavedDefensesLoop0C
ReduceSavedDefensesAt35:
    rts
ReduceSavedDefensesEnd:
.ENDS

; Double scratch 8A for an explicit guard or matching formation posture.
.BANK 2 SLOT 0
.ORG $A2A8
.SECTION "DoubleDefendingTerm" FORCE
DoubleDefendingTerm:
    jsr.w LocateTargetCommand
    ldy.w #$0005
    lda (battleSlot),y
    cmp.b #$0C
    beq DoubleDefendingTermAt32
    ldy.w #$000A
    lda (battleTarget),y
    beq DoubleDefendingTermAt38
    bit.b #$80
    beq DoubleDefendingTermAt20
    ldy.w #$0006
    lda (battleSlot),y
    cmp.b #$00
    bne DoubleDefendingTermAt32
DoubleDefendingTermAt20:
    ldy.w #$000A
    lda (battleTarget),y
    bit.b #$40
    beq DoubleDefendingTermAt38
    ldy.w #$0006
    lda (battleSlot),y
    cmp.b #$00
    bne DoubleDefendingTermAt38
DoubleDefendingTermAt32:
    rep #$20
    asl.b battleWorkWord
    sep #$20
DoubleDefendingTermAt38:
    rts
DoubleDefendingTermEnd:
.ENDS

; Classify result byte six before adding a nested attack to the totals.
.BANK 2 SLOT 0
.ORG $A2E1
.SECTION "CountEmbeddedHit" FORCE
CountEmbeddedHit:
    ldy.w #$0006
    lda (battleResult),y
    cmp.b #$02
    beq CountEmbeddedHitAt16
    cmp.b #$01
    beq CountEmbeddedHitAt16
    cmp.b #$00
    beq CountEmbeddedHitAt1B
    jsr.w RecordStrikeMiss
    bra CountEmbeddedHitAt1D
CountEmbeddedHitAt16:
    jsr.w RecordStrikeGuard
    bra CountEmbeddedHitAt1D
CountEmbeddedHitAt1B:
    inc.b battleHits
CountEmbeddedHitAt1D:
    rts
CountEmbeddedHitEnd:
.ENDS

; Recheck the four equipped items for armor flag 40.
.BANK 2 SLOT 0
.ORG $A46A
.SECTION "RestoreArmorFlag" FORCE
RestoreArmorFlag:
    ldy.w #$004B
RestoreArmorFlagLoop03:
    phy
    lda (battleTarget),y
    cmp.b #$FF
    beq RestoreArmorFlagAt2B
    sec
    sbc.b #$60
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    lda.l romArmor+$8,x
    bit.b #$40
    beq RestoreArmorFlagAt2B
    ldy.w #$0007
    lda (battleTarget),y
    ora.b #$10
    sta (battleTarget),y
RestoreArmorFlagAt2B:
    ply
    iny
    cpy.w #$004F
    bne RestoreArmorFlagLoop03
    rts
RestoreArmorFlagEnd:
.ENDS

; For power one append a result for the attacker. A full LP pool
; switches to an HP return based on the target maximum.
.BANK 2 SLOT 0
.ORG $A49D
.SECTION "ResolveReturnResource" FORCE
ResolveReturnResource:
    lda.b battlePower
    cmp.b #$01
    bne ResolveReturnResourceAt48
    ldy.w #$0000
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    inc.w wBattlePacketResults
    ldx.b battleTarget
    phx
    ldx.b battleActor
    stx.b battleTarget
    jsl.l CopyTargetDamageFlags
    plx
    stx.b battleTarget
    ldx.b battleDamage
    beq ResolveReturnResourceAt40
    ldy.w #$0019
    lda (battleActor),y
    sta.b battleWorkA
    ldy.w #$0018
    lda (battleActor),y
    cmp.b battleWorkA
    bcc ResolveReturnResourceAt45
    rep #$20
    ldy.w #$0016
    lda (battleTarget),y
    sta.b battleDamage
    sep #$20
ResolveReturnResourceAt40:
    jsr.w HealActingCombatant
    bra ResolveReturnResourceAt48
ResolveReturnResourceAt45:
    jsr.w RestoreCombatLP
ResolveReturnResourceAt48:
    rts
ResolveReturnResourceEnd:
.ENDS

; Record the amount and add to the subject LP up to its maximum
; unless that maximum has the high bit set.
.BANK 2 SLOT 0
.ORG $A4E6
.SECTION "RestoreCombatLP" FORCE
RestoreCombatLP:
    rep #$20
    ldy.w #$000C
    lda.b battleDamage
    sta (battleResult),y
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    ldy.w #$0019
    lda (battleActor),y
    bit.b #$80
    bne RestoreCombatLPAt3B
    sta.b battleWorkA
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$03
    sta (battleResult),y
    ldy.w #$0018
    lda (battleActor),y
    clc
    adc.b battleDamage
    cmp.b battleWorkA
    beq RestoreCombatLPAt39
    bcc RestoreCombatLPAt39
    lda.b battleWorkA
RestoreCombatLPAt39:
    sta (battleActor),y
RestoreCombatLPAt3B:
    rts
RestoreCombatLPEnd:
.ENDS

; Each effect bit clears a specific condition group. Reset the
; duration bytes only when their corresponding group is empty.
.BANK 2 SLOT 0
.ORG $A522
.SECTION "ClearSelectedConditions" FORCE
ClearSelectedConditions:
    lda.b battleEffectParameter
    bit.b #$10
    beq ClearSelectedConditionsAt0F
    ldy.w #$0005
    lda (battleTarget),y
    and.b #$BF
    sta (battleTarget),y
ClearSelectedConditionsAt0F:
    lda.b battleEffectParameter
    bit.b #$20
    beq ClearSelectedConditionsAt1E
    ldy.w #$0006
    lda (battleTarget),y
    and.b #$7F
    sta (battleTarget),y
ClearSelectedConditionsAt1E:
    lda.b battleEffectParameter
    bit.b #$08
    beq ClearSelectedConditionsAt2D
    ldy.w #$0005
    lda (battleTarget),y
    and.b #$DF
    sta (battleTarget),y
ClearSelectedConditionsAt2D:
    lda.b battleEffectParameter
    bit.b #$04
    beq ClearSelectedConditionsAt48
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$08
    beq ClearSelectedConditionsAt3F
    jsr.w ReplaceBattleCondition
ClearSelectedConditionsAt3F:
    ldy.w #$0005
    lda (battleTarget),y
    and.b #$E7
    sta (battleTarget),y
ClearSelectedConditionsAt48:
    lda.b battleEffectParameter
    bit.b #$02
    beq ClearSelectedConditionsAt69
    ldy.w #$0006
    lda (battleTarget),y
    bit.b #$06
    beq ClearSelectedConditionsAt60
    ldy.w #$0005
    lda (battleTarget),y
    ora.b #$01
    sta (battleTarget),y
ClearSelectedConditionsAt60:
    ldy.w #$0006
    lda (battleTarget),y
    and.b #$F0
    sta (battleTarget),y
ClearSelectedConditionsAt69:
    lda.b battleEffectParameter
    bit.b #$01
    beq ClearSelectedConditionsAt78
    ldy.w #$0006
    lda (battleTarget),y
    and.b #$BF
    sta (battleTarget),y
ClearSelectedConditionsAt78:
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$38
    bne ClearSelectedConditionsAt88
    ldy.w #$000C
    lda.b #$00
    sta (battleTarget),y
ClearSelectedConditionsAt88:
    ldy.w #$0006
    lda (battleTarget),y
    bit.b #$0F
    bne ClearSelectedConditionsAt98
    ldy.w #$000D
    lda.b #$00
    sta (battleTarget),y
ClearSelectedConditionsAt98:
    rts
ClearSelectedConditionsEnd:
.ENDS

; Scan at most two threshold and cure-mask pairs in FE:2E20.
.BANK 2 SLOT 0
.ORG $A5BB
.SECTION "ClearConditionsByLevel" FORCE
ClearConditionsByLevel:
    lda.b battleEffectParameter
    cmp.b #$FF
    beq ClearConditionsByLevelAt26
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    ldy.w #$0002
ClearConditionsByLevelLoop13:
    lda.l $FE2E20,x
    cmp.b #$FF
    beq ClearConditionsByLevelAt26
    cmp.b battleProficiency
    beq ClearConditionsByLevelAt27
    bcc ClearConditionsByLevelAt27
    inx
    inx
    dey
    bne ClearConditionsByLevelLoop13
ClearConditionsByLevelAt26:
    rts
ClearConditionsByLevelAt27:
    inx
    lda.l $FE2E20,x
    sta.b battleEffectParameter
    jsr.w ClearSelectedConditions
    bra ClearConditionsByLevelAt26
ClearConditionsByLevelEnd:
.ENDS

; Check class, immunity and modified resistance before an immediate defeat.
.BANK 2 SLOT 0
.ORG $A5EE
.SECTION "TestClassDefeat" FORCE
TestClassDefeat:
    ldy.w #$0003
    lda (battleTarget),y
    and.b #$E0
    bit.b battleEffectParameter
    bne TestClassDefeatAt1C
    lda.b battleEffectParameter
    and.b #$1F
    sta.b battleWorkA
    ldy.w #$0003
    lda (battleTarget),y
    and.b #$1F
    cmp.b battleWorkA
    bne TestClassDefeatAt78
TestClassDefeatAt1C:
    ldy.w #$0063
    lda (battleTarget),y
    bit.b #$80
    bne TestClassDefeatAt6E
    ldy.w #$0062
    lda (battleTarget),y
    sta.b battleWorkWord
    stz.b $8B
    ldy.w #$0012
    lda (battleTarget),y
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    lda.w #$0064
    cmp.b battleWorkWord
    beq TestClassDefeatAt5D
    bcc TestClassDefeatAt5D
    sec
    sbc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq TestClassDefeatAt5D
    bcs TestClassDefeatAt6E
TestClassDefeatAt5D:
    sep #$20
    jsr.w ApplyClassDefeat
    lda.w wBattlePacketEffect
    ora.b #$80
    sta.w wBattlePacketEffect
    lda.b #$FF
    bra TestClassDefeatAt7A
TestClassDefeatAt6E:
    lda.w wBattlePacketEffect
    ora.b #$80
    sta.w wBattlePacketEffect
    stz.b battleDefense
TestClassDefeatAt78:
    lda.b #$00
TestClassDefeatAt7A:
    rts
TestClassDefeatEnd:
.ENDS

; Use all remaining HP as damage and adjust the resulting flags.
.BANK 2 SLOT 0
.ORG $A669
.SECTION "ApplyClassDefeat" FORCE
ApplyClassDefeat:
    ldy.w #$0005
    lda.b #$01
    sta (battleResult),y
    ldy.w #$0006
    lda.b #$00
    sta (battleResult),y
    rep #$20
    ldy.w #$0014
    lda (battleTarget),y
    sta.b battleDamage
    sep #$20
    jsr.w ApplyBattleDamage
    ldy.w #$000B
    lda (battleResult),y
    and.b #$0F
    sta (battleResult),y
    ldy.w #$000B
    lda (battleResult),y
    and.b #$03
    cmp.b #$03
    beq ApplyClassDefeatAt4C
    and.b #$FC
    sta (battleResult),y
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    beq ApplyClassDefeatAt4C
    lda.b battleWindowFlags
    bit.b #$10
    beq ApplyClassDefeatAt4C
    ldy.w #$0005
    lda (battleTarget),y
    ora.b #$04
    sta (battleTarget),y
ApplyClassDefeatAt4C:
    rts
ApplyClassDefeatEnd:
.ENDS

; Consult a terminated list of action ID and required proficiency.
.BANK 2 SLOT 0
.ORG $A6B6
.SECTION "CheckAreaLevel" FORCE
CheckAreaLevel:
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleWorkA
    ldx.w #$0000
CheckAreaLevelLoop0A:
    lda.l AreaRequirements,x
    cmp.b #$FF
    beq CheckAreaLevelAt29
    cmp.b battleWorkA
    beq CheckAreaLevelAt1A
    inx
    inx
    bra CheckAreaLevelLoop0A
CheckAreaLevelAt1A:
    inx
    lda.l AreaRequirements,x
    cmp.b battleProficiency
    beq CheckAreaLevelAt29
    bcc CheckAreaLevelAt29
    lda.b #$FF
    bra CheckAreaLevelAt2B
CheckAreaLevelAt29:
    lda.b #$00
CheckAreaLevelAt2B:
    rts
CheckAreaLevelEnd:
.ENDS
