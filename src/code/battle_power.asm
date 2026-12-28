; Build EB from hits, stat and weapon terms. Word products
; take their low half. Add a 1..3*level draw unless bit 7
; of 21 is set. See combat notes for truncation order.
.BANK 2 SLOT 0
.ORG $8F22
.SECTION "ComputeStrikePower" FORCE
ComputeStrikePower:
    lda.b battleDefense
    bit.b #$80
    beq WidenStrikeTerms
    jmp.w EndStrikePower
WidenStrikeTerms:
    lda.b battlePower
    sta.b battleTerm
    lda.b battleScale
    sta.b $8E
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
    stz.b battleWorkWord+$1
    stz.b battleTerm+$1
    stz.b $8F
    stz.b $91
    stz.b $93
    stz.b $95
    stz.b $97
    stz.b $99
    stz.b $9B
    stz.b $9D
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
    lda.b $8E
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    stz.b battleDividend
    lda.b $94
    cmp.b $9A
    bcc MultiplyWeaponTerm
    sec
    sbc.b $9A
    sta.b battleDividend
MultiplyWeaponTerm:
    lda.b $98
    clc
    adc.b $9C
    adc.b $8E
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b $21
    bit.b #$80
    beq RollStrikePower
    ldx.b battleWorkWord
    stx.b battleBasePower
    bra EndStrikePower
RollStrikePower:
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
EndStrikePower:
    rts
ComputeStrikePowerEnd:
.ENDS

; Four times power plus a scaled stat term and level draw.
; Skip EB update for defense bit 7.
.BANK 2 SLOT 0
.ORG $93E7
.SECTION "ComputeSpellPower" FORCE
ComputeSpellPower:
    lda.b battleDefense
    bit.b #$80
    beq WidenSpellTerms
    jmp.w EndSpellPower
WidenSpellTerms:
    lda.b battlePower
    sta.b battleTerm
    lda.b battleScale
    sta.b $8E
    lda.b battleStatA
    sta.b $90
    lda.b battleProficiency
    sta.b $92
    lda.b battleMultiplier
    sta.b $94
    lda.b battleStatA
    jsr.w CombatStatBonus
    sta.b $96
    stz.b battleWorkWord
    stz.b battleWorkWord+$1
    stz.b battleTerm+$1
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
    lda.b $90
    clc
    adc.w #$0004
    sta.b battleDividend
    lda.b $94
    clc
    adc.b $96
    inc a
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b $8E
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
EndSpellPower:
    rts
ComputeSpellPowerEnd:
.ENDS

; E9 = max(0, EB * (128 - defense - stat21/2) / 128
; minus defense * FE3174). Shift the full 32-bit product.
; Effect flag 10 bypasses this calculation including the clear.
.BANK 2 SLOT 0
.ORG $99D5
.SECTION "ReduceBattleDamage" FORCE
ReduceBattleDamage:
    lda.b battleEffectFlags
    bit.b #$10
    bne EndDamageMath
    stz.b battleDamage
    stz.b battleDamage+$1
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$40
    bne SkipDamageMath
    lda.b battleDefense
    bit.b #$80
    beq CombineDefenses
SkipDamageMath:
    bra EndDamageMath
CombineDefenses:
    lda.b battleDefense
    sta.b battleWorkWord
    stz.b battleWorkWord+$1
    ldy.w #$0021
    lda (battleTarget),y
    rep #$20
    and.w #$00FF
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b battleDefense
    sta.b battleRandomLow
    lda.l $FE3174
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    sta.b battleTerm
    lda.b battleBasePower
    sta.b battleDividend
    lda.w #$0080
    cmp.b battleWorkWord
    beq EndDamageMath
    bcc EndDamageMath
    sec
    sbc.b battleWorkWord
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b battleRemainder
    sta.b battleDivisor
    lda.w #$0007
ShiftDamageProduct:
    lsr.b battleDivisor
    ror.b battleDividend
    sec
    dec a
    bne ShiftDamageProduct
    lda.b battleDividend
    cmp.b battleTerm
    beq EndDamageMath
    bcc EndDamageMath
    sec
    sbc.b battleTerm
    sta.b battleDamage
EndDamageMath:
    sep #$20
    rts
ReduceBattleDamageEnd:
.ENDS

; Resolve action data and apply scenario, actor and FE modifiers.
.BANK 2 SLOT 0
.ORG $9DC9
.SECTION "ModifyBattleDamage" FORCE
ModifyBattleDamage:
    jsr.w RollScenarioDamageProgress
    jsr.w LocateBattleAction
    jsr.w ScaleScenarioDamage
    jsl.l ApplyBattlePowerReserve
    jsr.w ApplySubjectBonus
    jsr.w ReduceMatchingAttribute
    jsl.l ApplyBattleTypeBonus
    jsl.l ApplyBattleFieldBonus
    jsl.l ApplyBattleEquipmentBonus
    jsl.l DoubleBasicDamage
    jsl.l DoubleMarkedDamage
    jsl.l CheckBattleMaximum
    rts
ModifyBattleDamageEnd:
.ENDS

; 141F bit 7 chooses division over multiplication.
.BANK 2 SLOT 0
.ORG $9DF5
.SECTION "ScaleScenarioDamage" FORCE
ScaleScenarioDamage:
    lda.w $141F
    cmp.b #$01
    beq FinishScenarioDamage
    bit.b #$80
    bne DivideScenarioDamage
    and.b #$7F
    sta.b battleDividend
    stz.b battleDividend+$1
    ldx.b battleDamage
    stx.b battleDivisor
    jsr.w MultiplyBattleWords
    sep #$20
    ldx.b battleQuotient
    stx.b battleDamage
    bra FinishScenarioDamage
DivideScenarioDamage:
    and.b #$7F
    sta.b battleRandomLow
    ldx.b battleDamage
    stx.b battleDividend
    jsr.w DivideBattleByByte
    ldx.b battleDivisor
    stx.b battleDamage
FinishScenarioDamage:
    rts
ScaleScenarioDamageEnd:
.ENDS

; Require opposite side and every action attribute covered.
; Subtract the percentage from the alternate action record.
.BANK 2 SLOT 0
.ORG $9E25
.SECTION "ReduceMatchingAttribute" FORCE
ReduceMatchingAttribute:
    ldx.b battleSlot
    phx
    lda.b $54
    cmp.b #$FF
    beq RestoreAttributeSlot
    ldy.w #$0000
    lda (battleCommand),y
    and.b #$80
    sta.b battleWorkA
    ldx.w $1647
    stx.b battleSlot
    lda (battleSlot),y
    and.b #$80
    cmp.b battleWorkA
    beq RestoreAttributeSlot
    lda.b $54
    sta.b battleActionID
    jsr.w LocateAlternateAction
    ldy.w #$0003
    lda [$AD],y
    sta.b battleWorkA
    ldy.w #$0004
    lda [battleData],y
    bit.b battleWorkA
    beq RestoreAttributeSlot
    sta.b battleWorkB
    lda.b battleWorkA
    eor.b #$FF
    bit.b battleWorkB
    bne RestoreAttributeSlot
    ldx.b battleDamage
    stx.b battleDividend
    ldy.w #$0000
    lda [$AD],y
    sta.b battleDivisor
    stz.b battleDivisor+$1
    jsr.w MultiplyBattleWords
    sep #$20
    ldx.b battleQuotient
    stx.b battleDividend
    lda.b #$64
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    rep #$20
    lda.b battleDamage
    sec
    sbc.b battleDivisor
    sta.b battleDamage
    sep #$20
RestoreAttributeSlot:
    plx
    stx.b battleSlot
    rts
ReduceMatchingAttributeEnd:
.ENDS

; Party damage multiplier (128 + subject byte 30) / 128
; using a 32-bit intermediate.
.BANK 2 SLOT 0
.ORG $9E91
.SECTION "ApplySubjectBonus" FORCE
ApplySubjectBonus:
    lda.b battleFlags
    bit.b #$40
    bne EndSubjectBonus
    ldy.w #$0007
    lda (battleSubject),y
    bit.b #$80
    bne EndSubjectBonus
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne EndSubjectBonus
    ldy.w #$0030
    lda (battleSubject),y
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0080
    sta.b battleDividend
    lda.b battleDamage
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    lda.b battleRemainder
    sta.b battleDivisor
    lda.w #$0007
ShiftActorProduct:
    lsr.b battleDivisor
    ror.b battleDividend
    sec
    dec a
    bne ShiftActorProduct
    lda.b battleDividend
    sta.b battleDamage
    sep #$20
EndSubjectBonus:
    rts
ApplySubjectBonusEnd:
.ENDS

; A nonzero FE veto bypasses the normal write.
.BANK 2 SLOT 0
.ORG $9EDA
.SECTION "ApplyDamageGuards" FORCE
ApplyDamageGuards:
    jsl.l ConsumeTargetBarrier
    bne EndDamageGuards
    jsl.l CopyTargetDamageFlags
    jsl.l CopyTargetIncapacity
    jsr.w CheckDefendingCommand
    jsl.l CapBattleDamage
    lda.b #$00
EndDamageGuards:
    rts
ApplyDamageGuardsEnd:
.ENDS

; Halve damage for target 0C or a matching combination of
; actor byte A and the target command's byte 6.
.BANK 2 SLOT 0
.ORG $9EF2
.SECTION "CheckDefendingCommand" FORCE
CheckDefendingCommand:
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$FE
    bne EndDefendingCheck
    jsr.w LocateTargetCommand
    ldy.w #$0005
    lda (battleSlot),y
    cmp.b #$0C
    beq HalveDefendedDamage
    ldy.w #$000A
    lda (battleTarget),y
    beq EndDefendingCheck
    bit.b #$80
    beq CheckActedDefense
    ldy.w #$0006
    lda (battleSlot),y
    cmp.b #$FF
    beq HalveDefendedDamage
CheckActedDefense:
    ldy.w #$000A
    lda (battleTarget),y
    bit.b #$40
    beq EndDefendingCheck
    ldy.w #$0006
    lda (battleSlot),y
    cmp.b #$FF
    beq EndDefendingCheck
HalveDefendedDamage:
    rep #$20
    lsr.b battleDamage
    sep #$20
EndDefendingCheck:
    rts
CheckDefendingCommandEnd:
.ENDS
