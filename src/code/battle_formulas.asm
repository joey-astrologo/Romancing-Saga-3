; Combine four times power per hit, the integer root of the
; attribute product and a stat bonus. Omit variance in panel mode.
.BANK 2 SLOT 0
.ORG $9007
.SECTION "ComputeStrikePowerD" FORCE
ComputeStrikePowerD:
    lda.b battleDefense
    bit.b #$80
    beq ComputeStrikePowerDAt09
    jmp.w ComputeStrikePowerDAtBE
ComputeStrikePowerDAt09:
    lda.b battlePower
    sta.b battleTerm
    lda.b battleScale
    sta.b battleFactor
    lda.b battleStatA
    sta.b $90
    lda.b battleHits
    sta.b $92
    lda.b battleStatB
    sta.b $94
    lda.b battleProficiency
    sta.b $96
    lda.b battleMultiplier
    sta.b $98
    lda.b battleStatA
    jsr.w CombatStatBonus
    sta.b $9A
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    stz.b $91
    stz.b $93
    stz.b $95
    stz.b $97
    stz.b $99
    stz.b $9B
    rep #$20
    lda.b battleTerm
    asl a
    asl a
    sta.b battleDividend
    lda.b $92
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleWorkWord
    lda.b $90
    sta.b battleDividend
    lda.b $94
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    jsr.w BattleSqrtWord
    lda.b $98
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b battleFactor
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    lda.b $9A
    sta.b battleDividend
    lda.b $98
    clc
    adc.b battleFactor
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b $21
    bit.b #$80
    beq ComputeStrikePowerDAtA1
    ldx.b battleWorkWord
    stx.b battleBasePower
    bra ComputeStrikePowerDAtBE
ComputeStrikePowerDAtA1:
    lda.b #$01
    sta.b battleRandomLow
    lda.b $96
    asl a
    clc
    adc.b $96
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleBasePower
    sep #$20
ComputeStrikePowerDAtBE:
    rts
ComputeStrikePowerDEnd:
.ENDS

; Use half the masked weapon value plus defense, scaled by
; multiplier and action scale, then halved before variance.
.BANK 2 SLOT 0
.ORG $90C6
.SECTION "ComputeWeaponCounterDamage" FORCE
ComputeWeaponCounterDamage:
    lda.b battleScale
    sta.b battleTerm
    lda.b battleDefense
    sta.b battleFactor
    lda.b battleProficiency
    sta.b $92
    lda.b battleMultiplier
    sta.b $94
    lda.b battleWeapon
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0001,x
    and.b #$7F
    lsr a
    sta.b $90
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    stz.b $91
    stz.b $93
    stz.b $95
    rep #$20
    lda.b $90
    clc
    adc.b battleFactor
    sta.b battleDividend
    lda.b $94
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b battleTerm
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    lsr a
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b $92
    asl a
    clc
    adc.b $92
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleDamage
    sep #$20
    rts
ComputeWeaponCounterDamageEnd:
.ENDS

; Use the integer root of the attribute product plus a scaled bonus.
.BANK 2 SLOT 0
.ORG $9139
.SECTION "ComputeUnarmedCounterDamage" FORCE
ComputeUnarmedCounterDamage:
    lda.b battleScale
    sta.b battleTerm
    lda.b battleStatA
    sta.b battleFactor
    lda.b battleStatB
    sta.b $90
    lda.b battleProficiency
    sta.b $92
    lda.b battleMultiplier
    sta.b $94
    lda.b battleStatA
    jsr.w CombatStatBonus
    sta.b $96
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    stz.b $91
    stz.b $93
    stz.b $95
    stz.b $97
    rep #$20
    lda.b battleFactor
    sta.b battleDividend
    lda.b $90
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    jsr.w BattleSqrtWord
    lda.b $94
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b battleTerm
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleWorkWord
    lda.b $96
    sta.b battleDividend
    lda.b $94
    clc
    adc.b battleTerm
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b $92
    asl a
    clc
    adc.b $92
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleDamage
    sep #$20
    rts
ComputeUnarmedCounterDamageEnd:
.ENDS

; Add a term for strength above twice the weapon low three bits.
.BANK 2 SLOT 0
.ORG $91C3
.SECTION "ComputeStrengthPower" FORCE
ComputeStrengthPower:
    lda.b battleDefense
    bit.b #$80
    beq ComputeStrengthPowerAt09
    jmp.w ComputeStrengthPowerAtC2
ComputeStrengthPowerAt09:
    lda.b battlePower
    sta.b battleTerm
    lda.b battleScale
    sta.b battleFactor
    lda.b battleStatA
    sta.b $90
    lda.b battleProficiency
    sta.b $98
    lda.b battleMultiplier
    sta.b $9A
    lda.b battleWeapon
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0001,x
    and.b #$7F
    sta.b $92
    lda.l $FE0000,x
    and.b #$07
    sta.b $94
    asl a
    sta.b $96
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    stz.b $91
    stz.b $93
    stz.b $95
    stz.b $97
    stz.b $99
    stz.b $9B
    rep #$20
    lda.b battleTerm
    asl a
    asl a
    sta.b battleWorkWord
    lda.b $92
    clc
    adc.b $90
    sta.b battleDividend
    lda.b $9A
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    lsr a
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    stz.b battleDividend
    lda.b $90
    cmp.b $96
    bcc ComputeStrengthPowerAt7C
    sec
    sbc.b $96
    sta.b battleDividend
ComputeStrengthPowerAt7C:
    lda.b $94
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b $9A
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b battleFactor
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    lsr a
    lsr a
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b $98
    asl a
    clc
    adc.b $98
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleBasePower
    sep #$20
ComputeStrengthPowerAtC2:
    rts
ComputeStrengthPowerEnd:
.ENDS

; Scale current HP shifted right four by one plus maximum HP
; shifted right six, then add the endurance term.
.BANK 2 SLOT 0
.ORG $9286
.SECTION "ComputeEndurancePower" FORCE
ComputeEndurancePower:
    lda.b battleDefense
    bit.b #$80
    beq ComputeEndurancePowerAt09
    jmp.w ComputeEndurancePowerAtAB
ComputeEndurancePowerAt09:
    lda.b battlePower
    sta.b battleTerm
    lda.b battleScale
    sta.b battleFactor
    lda.b battleStatA
    sta.b $90
    lda.b battleAccuracy
    sta.b $92
    lda.b battleProficiency
    sta.b $98
    lda.b battleMultiplier
    sta.b $9A
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    jsr.w ShiftBattleRightSix
    inc a
    sta.b $94
    ldy.w #$0014
    lda (battleActor),y
    jsr.w ShiftBattleRightFour
    sta.b $96
    sep #$20
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    stz.b $91
    stz.b $93
    stz.b $99
    stz.b $9B
    rep #$20
    lda.b battleTerm
    asl a
    asl a
    sta.b battleWorkWord
    lda.b $96
    sta.b battleDividend
    lda.b battleFactor
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b $94
    sta.b battleDivisor
    jsr.w DivideBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b $9A
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    lda.b $90
    sta.b battleDividend
    lda.b $92
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b $98
    asl a
    clc
    adc.b $98
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleBasePower
    sep #$20
ComputeEndurancePowerAtAB:
    rts
ComputeEndurancePowerEnd:
.ENDS

; Use missing HP in the scaled ratio. Skip variance for a panel request.
.BANK 2 SLOT 0
.ORG $9332
.SECTION "ComputeWillPower" FORCE
ComputeWillPower:
    lda.b battleDefense
    bit.b #$80
    beq ComputeWillPowerAt09
    jmp.w ComputeWillPowerAtB4
ComputeWillPowerAt09:
    lda.b battlePower
    sta.b battleTerm
    lda.b battleScale
    sta.b battleFactor
    lda.b battleStatA
    sta.b $90
    lda.b battleAccuracy
    sta.b $92
    lda.b battleProficiency
    sta.b $98
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    jsr.w ShiftBattleRightSix
    inc a
    sta.b $94
    ldy.w #$0014
    lda (battleActor),y
    sta.b battleWorkWord
    ldy.w #$0016
    lda (battleActor),y
    sec
    sbc.b battleWorkWord
    jsr.w ShiftBattleRightFour
    sta.b $96
    sep #$20
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    stz.b $91
    stz.b $93
    stz.b $99
    rep #$20
    lda.b battleTerm
    sta.b battleDividend
    lda.b $96
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b battleFactor
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b $94
    sta.b battleDivisor
    jsr.w DivideBattleWords
    lda.b battleQuotient
    sta.b battleWorkWord
    lda.b $90
    sta.b battleDividend
    lda.b $92
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    sep #$20
    lda.b $21
    bit.b #$80
    beq ComputeWillPowerAt97
    ldx.b battleWorkWord
    stx.b battleBasePower
    bra ComputeWillPowerAtB4
ComputeWillPowerAt97:
    lda.b #$01
    sta.b battleRandomLow
    lda.b $98
    asl a
    clc
    adc.b $98
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleBasePower
    sep #$20
ComputeWillPowerAtB4:
    rts
ComputeWillPowerEnd:
.ENDS

; Multiply by one plus proficiency divided by the effect parameter.
.BANK 2 SLOT 0
.ORG $946A
.SECTION "ComputeAlternateSpellPower" FORCE
ComputeAlternateSpellPower:
    lda.b battleDefense
    bit.b #$80
    beq ComputeAlternateSpellPowerAt09
    jmp.w ComputeAlternateSpellPowerAt86
ComputeAlternateSpellPowerAt09:
    lda.b battlePower
    sta.b battleTerm
    lda.b battleScale
    sta.b battleFactor
    lda.b battleStatA
    sta.b $90
    lda.b battleEffectParameter
    sta.b $92
    lda.b battleProficiency
    sta.b $94
    lda.b battleMultiplier
    sta.b $96
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    stz.b $91
    stz.b $93
    stz.b $95
    stz.b $97
    rep #$20
    lda.b battleTerm
    asl a
    asl a
    sta.b battleWorkWord
    lda.b battleFactor
    sta.b battleDividend
    lda.b $90
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    clc
    adc.b $96
    pha
    lda.b $94
    sta.b battleDividend
    lda.b $92
    sta.b battleDivisor
    jsr.w DivideBattleWords
    lda.b battleQuotient
    inc a
    sta.b battleDividend
    pla
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b $94
    asl a
    clc
    adc.b $94
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleBasePower
    sep #$20
ComputeAlternateSpellPowerAt86:
    rts
ComputeAlternateSpellPowerEnd:
.ENDS

; Add four to the attribute and one to multiplier plus bonus.
; Scale the low product and divide by four before variance.
.BANK 2 SLOT 0
.ORG $94F1
.SECTION "ComputeFormCounterPower" FORCE
ComputeFormCounterPower:
    lda.b battleDefense
    bit.b #$80
    beq ComputeFormCounterPowerAt09
    jmp.w ComputeFormCounterPowerAt74
ComputeFormCounterPowerAt09:
    lda.b battleScale
    sta.b battleTerm
    lda.b battleStatA
    sta.b battleFactor
    lda.b battleProficiency
    sta.b $90
    lda.b battleMultiplier
    sta.b $92
    lda.b battleStatA
    jsr.w CombatStatBonus
    sta.b $94
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    stz.b $91
    stz.b $93
    stz.b $95
    rep #$20
    lda.b battleFactor
    clc
    adc.w #$0004
    sta.b battleDividend
    lda.b $92
    clc
    adc.b $94
    inc a
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b battleTerm
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    lsr a
    lsr a
    clc
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b $90
    asl a
    clc
    adc.b $90
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleBasePower
    sep #$20
ComputeFormCounterPowerAt74:
    rts
ComputeFormCounterPowerEnd:
.ENDS

; Scale one eighth of the target maximum HP and add variance.
.BANK 2 SLOT 0
.ORG $9566
.SECTION "ComputeFractionalPower" FORCE
ComputeFractionalPower:
    lda.b battleDefense
    bit.b #$80
    beq ComputeFractionalPowerAt09
    jmp.w ComputeFractionalPowerAt4F
ComputeFractionalPowerAt09:
    lda.b battleScale
    sta.b battleTerm
    lda.b battleProficiency
    sta.b battleFactor
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    rep #$20
    ldy.w #$0016
    lda (battleTarget),y
    jsr.w ShiftBattleRightThree
    sta.b battleDividend
    lda.b battleTerm
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b battleFactor
    asl a
    clc
    adc.b battleFactor
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleBasePower
    sep #$20
ComputeFractionalPowerAt4F:
    rts
ComputeFractionalPowerEnd:
.ENDS

; Add proficiency times target endurance above fifteen after adjustment.
.BANK 2 SLOT 0
.ORG $95B6
.SECTION "ComputeConditionalPower" FORCE
ComputeConditionalPower:
    lda.b battleDefense
    bit.b #$80
    beq ComputeConditionalPowerAt09
    jmp.w ComputeConditionalPowerAtA1
ComputeConditionalPowerAt09:
    lda.b battlePower
    sta.b battleTerm
    lda.b battleStatA
    sta.b battleFactor
    lda.b battleMultiplier
    sta.b $90
    lda.b battleProficiency
    sta.b battleDividend
    stz.b $C5
    lda.b battleAttempts
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    lda.b battleDivisor
    inc a
    sta.b $92
    ldy.w #$0021
    lda (battleTarget),y
    sta.b $94
    ldy.w #$0010
    lda (battleTarget),y
    clc
    adc.b $94
    jsr.w CapCombatStat
    cmp.b #$0F
    bcs ComputeConditionalPowerAt41
    stz.b $94
    bra ComputeConditionalPowerAt46
ComputeConditionalPowerAt41:
    sec
    sbc.b #$0F
    sta.b $94
ComputeConditionalPowerAt46:
    lda.b battleProficiency
    sta.b $96
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    stz.b $91
    stz.b $93
    stz.b $95
    stz.b $97
    rep #$20
    lda.b battleTerm
    asl a
    asl a
    clc
    adc.b $90
    sta.b battleDividend
    lda.b $92
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleWorkWord
    lda.b $94
    sta.b battleDividend
    lda.b $96
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b $96
    asl a
    clc
    adc.b $96
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleBasePower
    sep #$20
ComputeConditionalPowerAtA1:
    rts
ComputeConditionalPowerEnd:
.ENDS

; Scale the adjusted attribute and multiplier before adding variance.
.BANK 2 SLOT 0
.ORG $9658
.SECTION "ComputeDelayedPower" FORCE
ComputeDelayedPower:
    lda.b battleDefense
    bit.b #$80
    beq ComputeDelayedPowerAt09
    jmp.w ComputeDelayedPowerAt76
ComputeDelayedPowerAt09:
    lda.b battleScale
    sta.b battleTerm
    lda.b battleStatA
    sta.b battleFactor
    lda.b battleProficiency
    sta.b $90
    lda.b battleMultiplier
    sta.b $92
    lda.b battleStatA
    jsr.w CombatStatBonus
    sta.b $94
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    stz.b $91
    stz.b $93
    stz.b $95
    rep #$20
    lda.b battleFactor
    clc
    adc.w #$0004
    sta.b battleDividend
    lda.b $92
    clc
    adc.b $94
    inc a
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b battleTerm
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    lsr a
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b $90
    asl a
    clc
    adc.b $90
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleBasePower
    sep #$20
ComputeDelayedPowerAt76:
    rts
ComputeDelayedPowerEnd:
.ENDS

; Combine the cost term, hit contribution, scaled intelligence
; and weapon value above half defense.
.BANK 2 SLOT 0
.ORG $96CF
.SECTION "ComputeIntelligencePower" FORCE
ComputeIntelligencePower:
    lda.b battleDefense
    bit.b #$80
    beq ComputeIntelligencePowerAt09
    jmp.w ComputeIntelligencePowerAtEA
ComputeIntelligencePowerAt09:
    lda.b battlePower
    sta.b battleTerm
    lda.b battleScale
    sta.b battleFactor
    lda.b battleStatA
    sta.b $90
    lda.b battleHits
    sta.b $92
    lda.b battleProficiency
    sta.b $96
    lda.b battleMultiplier
    sta.b $98
    lda.b battleDefense
    lsr a
    sta.b $9A
    lda.b battleStatA
    jsr.w CombatStatBonus
    sta.b $9C
    lda.b battleWeapon
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0001,x
    and.b #$7F
    sta.b $94
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    stz.b $91
    stz.b $93
    stz.b $95
    stz.b $97
    stz.b $99
    stz.b $9B
    stz.b $9D
    lda.b battleAccuracy
    sta.b battleRandomLow
    lda.b battlePointCost
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    sta.b battleWorkWord
    lda.b battleTerm
    asl a
    asl a
    sta.b battleDividend
    lda.b $92
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    lda.w #$0032
    sec
    sbc.b $98
    sta.b battleDividend
    lda.b $90
    jsr.w ScaleBattleIndex8
    clc
    adc.b battleDividend
    sta.b battleDividend
    lda.b $98
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    jsr.w ShiftBattleRightFive
    sta.b battleDividend
    lda.b battleFactor
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    stz.b battleDividend
    lda.b $94
    cmp.b $9A
    bcc ComputeIntelligencePowerAtB7
    sec
    sbc.b $9A
    sta.b battleDividend
ComputeIntelligencePowerAtB7:
    lda.b $98
    clc
    adc.b $9C
    adc.b battleFactor
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b $96
    asl a
    clc
    adc.b $96
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleBasePower
    sep #$20
ComputeIntelligencePowerAtEA:
    rts
ComputeIntelligencePowerEnd:
.ENDS

; Clamp maximum HP to 999 via two subtractions and combine it with
; the Stat A bonus shifted left five. Variance depends on Stat A.
.BANK 2 SLOT 0
.ORG $97BA
.SECTION "ComputeItemPower" FORCE
ComputeItemPower:
    lda.b battleDefense
    bit.b #$80
    beq ComputeItemPowerAt09
    jmp.w ComputeItemPowerAt91
ComputeItemPowerAt09:
    lda.b battlePower
    sta.b battleTerm
    lda.b battleScale
    sta.b battleFactor
    lda.b battleStatA
    sta.b $90
    lda.b battleStatA
    jsr.w CombatStatBonus
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex32
    sta.b $92
    ldy.w #$0016
    lda (battleActor),y
    cmp.w #$03E7
    beq ComputeItemPowerAt35
    bcc ComputeItemPowerAt35
    lda.w #$0000
    bra ComputeItemPowerAt3D
ComputeItemPowerAt35:
    sta.b $94
    lda.w #$03E7
    sec
    sbc.b $94
ComputeItemPowerAt3D:
    sta.b $94
    lda.w #$03E7
    sec
    sbc.b $94
    sta.b $94
    sep #$20
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    stz.b $91
    rep #$20
    lda.b battleTerm
    asl a
    asl a
    sta.b battleWorkWord
    lda.b $94
    clc
    adc.b $92
    sta.b battleDividend
    lda.b battleFactor
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    lsr a
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b $90
    asl a
    clc
    adc.b $90
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleBasePower
    sep #$20
ComputeItemPowerAt91:
    rts
ComputeItemPowerEnd:
.ENDS

; Include one eighth of maximum HP and two random terms.
; Actor byte nine bit 40 doubles the result.
.BANK 2 SLOT 0
.ORG $984C
.SECTION "ComputeRecoveryAmount" FORCE
ComputeRecoveryAmount:
    stz.b battleDamage
    stz.b $EA
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$40
    bne ComputeRecoveryAmountAt16
    ldy.w #$0003
    lda (battleTarget),y
    bit.b #$20
    beq ComputeRecoveryAmountAt19
ComputeRecoveryAmountAt16:
    jmp.w ComputeRecoveryAmountAt9C
ComputeRecoveryAmountAt19:
    lda.b battleScale
    sta.b battleTerm
    lda.b battleStatA
    sta.b battleFactor
    lda.b battleProficiency
    sta.b $92
    lda.b battleMultiplier
    sta.b $94
    rep #$20
    ldy.w #$0016
    lda (battleTarget),y
    jsr.w ShiftBattleRightThree
    sta.b $90
    sep #$20
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    stz.b $93
    stz.b $95
    lda.b #$01
    sta.b battleRandomLow
    lda.b battleFactor
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleFactor
    adc.b $94
    sta.b battleDividend
    lda.b battleTerm
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleWorkWord
    lda.b battleWorkWord
    clc
    adc.b $90
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b $92
    asl a
    clc
    adc.b $92
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleDamage
    sep #$20
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$40
    beq ComputeRecoveryAmountAt9C
    rep #$20
    asl.b battleDamage
    sep #$20
ComputeRecoveryAmountAt9C:
    rts
ComputeRecoveryAmountEnd:
.ENDS

; A matching class vetoes drain. Otherwise scale Stat A and add
; four times base power and variance.
.BANK 2 SLOT 0
.ORG $98E9
.SECTION "ComputeDrainPower" FORCE
ComputeDrainPower:
    stz.b battleBasePower
    stz.b $EC
    ldy.w #$0003
    lda (battleTarget),y
    bit.b battleAccuracy
    bne ComputeDrainPowerAt85
    lda.b battlePower
    rep #$20
    and.w #$00FF
    asl a
    asl a
    sta.b battleTerm
    sep #$20
    lda.b battleScale
    sta.b battleFactor
    lda.b battleStatA
    sta.b $90
    lda.b battleProficiency
    sta.b $92
    lda.b battleMultiplier
    sta.b $94
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8F
    stz.b $91
    stz.b $93
    stz.b $95
    rep #$20
    lda.b $90
    sta.b battleDividend
    lda.b $94
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b battleFactor
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    lsr a
    lsr a
    clc
    adc.b battleTerm
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b $92
    asl a
    clc
    adc.b $92
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleBasePower
    sep #$20
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$40
    beq ComputeDrainPowerAt85
    rep #$20
    asl.b battleBasePower
    sep #$20
ComputeDrainPowerAt85:
    rts
ComputeDrainPowerEnd:
.ENDS

; Check condition, defense, class and immunity before using DB.
; Actor byte nine bit 40 doubles the amount.
.BANK 2 SLOT 0
.ORG $996F
.SECTION "ComputeTransferAmount" FORCE
ComputeTransferAmount:
    stz.b battleDamage
    stz.b $EA
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$40
    bne ComputeTransferAmountAt3A
    lda.b battleDefense
    bit.b #$80
    bne ComputeTransferAmountAt3A
    ldy.w #$0003
    lda (battleTarget),y
    bit.b battleEffectParameter
    bne ComputeTransferAmountAt3A
    ldy.w #$0063
    lda (battleTarget),y
    bit.b #$80
    bne ComputeTransferAmountAt3A
    lda.b battleAttempts
    sta.b battleDamage
    stz.b $EA
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$40
    beq ComputeTransferAmountAt3A
    rep #$20
    asl.b battleDamage
    sep #$20
ComputeTransferAmountAt3A:
    rts
ComputeTransferAmountEnd:
.ENDS

; Multiply a quarter of the combined power by scale, then add
; four times the base action power.
.BANK 2 SLOT 0
.ORG $99AA
.SECTION "ScalePartnerPower" FORCE
ScalePartnerPower:
    lda.b battlePower
    sta.b battleTerm
    lda.b battleScale
    sta.b battleFactor
    stz.b battleWorkWord
    stz.b $8B
    stz.b $8D
    stz.b $8F
    rep #$20
    lda.b battleBasePower
    lsr a
    lsr a
    sta.b battleDividend
    lda.b battleFactor
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleTerm
    asl a
    asl a
    clc
    adc.b battleQuotient
    sta.b battleBasePower
    sep #$20
    rts
ScalePartnerPowerEnd:
.ENDS
