; Save five current stats, read the defender command, and compare
; the speed margin after weapon penalty against a random roll.
.BANK 2 SLOT 0
.ORG $8727
.SECTION "RollPhysicalCounter" FORCE
RollPhysicalCounter:
    lda.b battleStatA
    pha
    lda.b battleStatB
    pha
    lda.b battleDefense
    pha
    lda.b battleProficiency
    pha
    lda.b battleMultiplier
    pha
    jsr.w ReadCounterDefense
    ldx.b battleCommand
    phx
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    ldx.b battleSlot
    stx.b battleCommand
    jsr.w LocateBattleAction
    jsr.w ReadTargetProficiency
    ldy.w #$0000
    lda [battleData],y
    sta.b battleWorkWord
    stz.b $8B
    lda.b battleProficiency
    rep #$20
    and.w #$00FF
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    plx
    stx.b battleCommand
    ldy.w #$000A
    lda (battleSlot),y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$07
    asl a
    asl a
    sta.b battleTerm
    stz.b $8D
    lda.b battleStatB
    cmp.b battleTerm
    bcc RollPhysicalCounterAt76
    rep #$20
    and.w #$00FF
    sec
    sbc.b battleTerm
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
RollPhysicalCounterAt76:
    ldy.w #$0020
    lda (battleActor),y
    sta.b battleTerm
    ldy.w #$0011
    lda (battleActor),y
    clc
    adc.b battleTerm
    jsr.w CapCombatStat
    sta.b battleTerm
    rep #$20
    lda.b battleWorkWord
    cmp.b battleTerm
    bcs RollPhysicalCounterAt96
    stz.b battleWorkWord
    bra RollPhysicalCounterAt9B
RollPhysicalCounterAt96:
    sec
    sbc.b battleTerm
    sta.b battleWorkWord
RollPhysicalCounterAt9B:
    sep #$20
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq RollPhysicalCounterAtC0
    bcc RollPhysicalCounterAtC0
    pla
    sta.b battleMultiplier
    pla
    sta.b battleProficiency
    pla
    sta.b battleDefense
    pla
    sta.b battleStatB
    pla
    sta.b battleStatA
    lda.b #$00
    bra RollPhysicalCounterAtD4
RollPhysicalCounterAtC0:
    jsr.w ResolvePhysicalCounter
    pla
    sta.b battleMultiplier
    pla
    sta.b battleProficiency
    pla
    sta.b battleDefense
    pla
    sta.b battleStatB
    pla
    sta.b battleStatA
    lda.b #$FF
RollPhysicalCounterAtD4:
    rts
RollPhysicalCounterEnd:
.ENDS

; Include defender speed and deduct half the attacker base speed
; before the temporary modifier. Restore all five stats.
.BANK 2 SLOT 0
.ORG $87FC
.SECTION "RollUnarmedCounter" FORCE
RollUnarmedCounter:
    lda.b battleStatA
    pha
    lda.b battleStatB
    pha
    lda.b battleDefense
    pha
    lda.b battleProficiency
    pha
    lda.b battleMultiplier
    pha
    jsr.w ReadCounterStats
    ldx.b battleCommand
    phx
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    ldx.b battleSlot
    stx.b battleCommand
    jsr.w LocateBattleAction
    jsr.w ReadTargetProficiency
    ldy.w #$0000
    lda [battleData],y
    sta.b battleWorkWord
    stz.b $8B
    lda.b battleStatB
    sta.b battleTerm
    stz.b $8D
    lda.b battleProficiency
    rep #$20
    and.w #$00FF
    lsr a
    clc
    adc.b battleWorkWord
    adc.b battleTerm
    sta.b battleWorkWord
    sep #$20
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    plx
    stx.b battleCommand
    ldy.w #$0020
    lda (battleActor),y
    lsr a
    sta.b battleTerm
    ldy.w #$0011
    lda (battleActor),y
    clc
    adc.b battleTerm
    jsr.w CapCombatStat
    sta.b battleTerm
    rep #$20
    lda.b battleWorkWord
    cmp.b battleTerm
    bcs RollUnarmedCounterAt6F
    stz.b battleWorkWord
    bra RollUnarmedCounterAt74
RollUnarmedCounterAt6F:
    sec
    sbc.b battleTerm
    sta.b battleWorkWord
RollUnarmedCounterAt74:
    sep #$20
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq RollUnarmedCounterAt99
    bcc RollUnarmedCounterAt99
    pla
    sta.b battleMultiplier
    pla
    sta.b battleProficiency
    pla
    sta.b battleDefense
    pla
    sta.b battleStatB
    pla
    sta.b battleStatA
    lda.b #$00
    bra RollUnarmedCounterAtAD
RollUnarmedCounterAt99:
    jsr.w ResolvePhysicalCounter
    pla
    sta.b battleMultiplier
    pla
    sta.b battleProficiency
    pla
    sta.b battleDefense
    pla
    sta.b battleStatB
    pla
    sta.b battleStatA
    lda.b #$FF
RollUnarmedCounterAtAD:
    rts
RollUnarmedCounterEnd:
.ENDS

; Flag 80 forces a return attack. Otherwise apply the weapon penalty
; and half-speed comparison before the theft path.
.BANK 2 SLOT 0
.ORG $88AA
.SECTION "RollWeaponCounter" FORCE
RollWeaponCounter:
    lda.b battleStatA
    pha
    lda.b battleStatB
    pha
    lda.b battleDefense
    pha
    lda.b battleProficiency
    pha
    lda.b battleMultiplier
    pha
    ldy.w #$0006
    lda (battleSlot),y
    cmp.b #$80
    bne RollWeaponCounterAt1B
    jmp.w RollWeaponCounterAtC6
RollWeaponCounterAt1B:
    jsr.w ReadCounterDefense
    ldx.b battleCommand
    phx
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    ldx.b battleSlot
    stx.b battleCommand
    jsr.w LocateBattleAction
    ldy.w #$0000
    lda [battleData],y
    sta.b battleWorkWord
    jsr.w ReadTargetProficiency
    lda.b battleProficiency
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    stz.b $8B
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    plx
    stx.b battleCommand
    ldy.w #$000A
    lda (battleSlot),y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$07
    asl a
    asl a
    sta.b battleTerm
    stz.b $8D
    lda.b battleStatB
    cmp.b battleTerm
    bcc RollWeaponCounterAt7B
    rep #$20
    and.w #$00FF
    sec
    sbc.b battleTerm
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
RollWeaponCounterAt7B:
    ldy.w #$0020
    lda (battleActor),y
    lsr a
    sta.b battleTerm
    ldy.w #$0011
    lda (battleActor),y
    clc
    adc.b battleTerm
    jsr.w CapCombatStat
    sta.b battleTerm
    rep #$20
    lda.b battleWorkWord
    cmp.b battleTerm
    bcs RollWeaponCounterAt9C
    stz.b battleWorkWord
    bra RollWeaponCounterAtA1
RollWeaponCounterAt9C:
    sec
    sbc.b battleTerm
    sta.b battleWorkWord
RollWeaponCounterAtA1:
    sep #$20
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq RollWeaponCounterAtC6
    bcc RollWeaponCounterAtC6
    pla
    sta.b battleMultiplier
    pla
    sta.b battleProficiency
    pla
    sta.b battleDefense
    pla
    sta.b battleStatB
    pla
    sta.b battleStatA
    lda.b #$00
    bra RollWeaponCounterAtDA
RollWeaponCounterAtC6:
    jsr.w ResolveWeaponCounter
    pla
    sta.b battleMultiplier
    pla
    sta.b battleProficiency
    pla
    sta.b battleDefense
    pla
    sta.b battleStatB
    pla
    sta.b battleStatA
    lda.b #$FF
RollWeaponCounterAtDA:
    rts
RollWeaponCounterEnd:
.ENDS

; Compare with half the sum of target bytes 62 and 23.
.BANK 2 SLOT 0
.ORG $8985
.SECTION "RollConditionGuard" FORCE
RollConditionGuard:
    ldy.w #$0062
    lda (battleTarget),y
    sta.b battleWorkWord
    stz.b $8B
    ldy.w #$0023
    lda (battleTarget),y
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    lsr a
    sta.b battleWorkWord
    sep #$20
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq RollConditionGuardAt2F
    bcc RollConditionGuardAt2F
    lda.b #$00
    bra RollConditionGuardAt32
RollConditionGuardAt2F:
    jsr.w RecordStrikeMiss
RollConditionGuardAt32:
    rts
RollConditionGuardEnd:
.ENDS

; The drain check uses a quarter of the same sum.
.BANK 2 SLOT 0
.ORG $89B8
.SECTION "RollDrainGuard" FORCE
RollDrainGuard:
    ldy.w #$0062
    lda (battleTarget),y
    sta.b battleWorkWord
    stz.b $8B
    ldy.w #$0023
    lda (battleTarget),y
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    lsr a
    lsr a
    sta.b battleWorkWord
    sep #$20
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq RollDrainGuardAt30
    bcc RollDrainGuardAt30
    lda.b #$00
    bra RollDrainGuardAt33
RollDrainGuardAt30:
    jsr.w RecordStrikeMiss
RollDrainGuardAt33:
    rts
RollDrainGuardEnd:
.ENDS

; Compare the reaction base directly and mark the short participant path.
.BANK 2 SLOT 0
.ORG $89EC
.SECTION "RollCombinationCounter" FORCE
RollCombinationCounter:
    lda.b battleStatA
    pha
    lda.b battleStatB
    pha
    lda.b battleDefense
    pha
    lda.b battleProficiency
    pha
    lda.b battleMultiplier
    pha
    ldx.b battleCommand
    phx
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    jsr.w ReadTargetProficiency
    ldx.b battleSlot
    stx.b battleCommand
    jsr.w LocateBattleAction
    ldy.w #$0000
    lda [battleData],y
    sta.b battleWorkWord
    stz.b $8B
    ldy.w #$0001
    lda [battleData],y
    cmp.b #$01
    beq RollCombinationCounterAt39
    jsr.w ReadCounterDefense
    bra RollCombinationCounterAt3C
RollCombinationCounterAt39:
    jsr.w ReadCounterStats
RollCombinationCounterAt3C:
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    plx
    stx.b battleCommand
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq RollCombinationCounterAt68
    bcc RollCombinationCounterAt68
    pla
    sta.b battleMultiplier
    pla
    sta.b battleProficiency
    pla
    sta.b battleDefense
    pla
    sta.b battleStatB
    pla
    sta.b battleStatA
    lda.b #$00
    bra RollCombinationCounterAt82
RollCombinationCounterAt68:
    lda.b battleEffectFlags
    ora.b #$80
    sta.b battleEffectFlags
    jsr.w ResolvePhysicalCounter
    pla
    sta.b battleMultiplier
    pla
    sta.b battleProficiency
    pla
    sta.b battleDefense
    pla
    sta.b battleStatB
    pla
    sta.b battleStatA
    lda.b #$FF
RollCombinationCounterAt82:
    rts
RollCombinationCounterEnd:
.ENDS

; Add accuracy and both adjusted attributes. Subtract twice the
; target speed term and apply the shared penalty.
.BANK 2 SLOT 0
.ORG $8C59
.SECTION "TestStrikeD" FORCE
TestStrikeD:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$20
    bne TestStrikeDAt67
    lda.b battleAccuracy
    sta.b battleWorkWord
    stz.b $8B
    lda.b battleStatA
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b battleStatB
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    ldy.w #$0020
    lda (battleTarget),y
    sta.b battleTerm
    ldy.w #$0011
    lda (battleTarget),y
    clc
    adc.b battleTerm
    jsr.w CapCombatStat
    sta.b battleTerm
    rep #$20
    asl.b battleTerm
    lda.b battleWorkWord
    cmp.b battleTerm
    bcs TestStrikeDAt4D
    stz.b battleWorkWord
    bra TestStrikeDAt52
TestStrikeDAt4D:
    sec
    sbc.b battleTerm
    sta.b battleWorkWord
TestStrikeDAt52:
    sep #$20
    jsr.w ApplyAccuracyPenalty
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq TestStrikeDAt6C
    bcc TestStrikeDAt6C
TestStrikeDAt67:
    jsr.w RecordStrikeMiss
    bra TestStrikeDAt6F
TestStrikeDAt6C:
    jsr.w RecordStrikeHit
TestStrikeDAt6F:
    rts
TestStrikeDEnd:
.ENDS

; Multiply accuracy by the one-based target index. The earlier
; addition of half proficiency is overwritten before being stored.
.BANK 2 SLOT 0
.ORG $8D0E
.SECTION "TestIndexedCondition" FORCE
TestIndexedCondition:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$20
    bne TestIndexedConditionAt48
    lda.b battleStatA
    sta.b battleWorkWord
    stz.b $8B
    lda.b battleProficiency
    rep #$20
    and.w #$00FF
    lsr a
    clc
    adc.b battleWorkWord
    sep #$20
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$7F
    inc a
    sta.b battleRandomLow
    lda.b battleAccuracy
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq TestIndexedConditionAt4D
    bcc TestIndexedConditionAt4D
TestIndexedConditionAt48:
    jsr.w RecordStrikeMiss
    bra TestIndexedConditionAt50
TestIndexedConditionAt4D:
    jsr.w RecordStrikeHit
TestIndexedConditionAt50:
    rts
TestIndexedConditionEnd:
.ENDS

; Add will and half the multiplier to accuracy.
.BANK 2 SLOT 0
.ORG $8D5F
.SECTION "TestWillContest" FORCE
TestWillContest:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$20
    bne TestWillContestAt3C
    lda.b battleAccuracy
    sta.b battleWorkWord
    stz.b $8B
    lda.b battleStatA
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b battleMultiplier
    rep #$20
    and.w #$00FF
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq TestWillContestAt41
    bcc TestWillContestAt41
TestWillContestAt3C:
    jsr.w RecordStrikeMiss
    bra TestWillContestAt44
TestWillContestAt41:
    jsr.w RecordStrikeHit
TestWillContestAt44:
    rts
TestWillContestEnd:
.ENDS

; Double the positive charm advantage before adding accuracy.
.BANK 2 SLOT 0
.ORG $8DA4
.SECTION "TestCharmContest" FORCE
TestCharmContest:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$20
    bne TestCharmContestAt40
    lda.b battleAccuracy
    sta.b battleWorkWord
    stz.b $8B
    ldy.w #$0024
    lda (battleTarget),y
    sta.b battleWorkA
    lda.b battleStatA
    cmp.b battleWorkA
    bcs TestCharmContestAt20
    lda.b #$00
    bra TestCharmContestAt23
TestCharmContestAt20:
    sec
    sbc.b battleWorkA
TestCharmContestAt23:
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq TestCharmContestAt45
    bcc TestCharmContestAt45
TestCharmContestAt40:
    jsr.w RecordStrikeMiss
    bra TestCharmContestAt48
TestCharmContestAt45:
    jsr.w RecordStrikeHit
TestCharmContestAt48:
    rts
TestCharmContestEnd:
.ENDS

; Subtract adjusted speed, doubled base endurance with modifier
; and actor byte 32 from the combined attack score.
.BANK 2 SLOT 0
.ORG $8DED
.SECTION "TestConditionalStrike" FORCE
TestConditionalStrike:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$20
    beq TestConditionalStrikeAt0C
    jmp.w TestConditionalStrikeAt9D
TestConditionalStrikeAt0C:
    lda.b battleAccuracy
    sta.b battleWorkWord
    stz.b $8B
    lda.b battleStatA
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b battleStatB
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b battleProficiency
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    ldy.w #$0020
    lda (battleTarget),y
    sta.b battleTerm
    stz.b $8D
    ldy.w #$0011
    lda (battleTarget),y
    clc
    adc.b battleTerm
    jsr.w CapCombatStat
    sta.b battleTerm
    ldy.w #$0021
    lda (battleTarget),y
    asl a
    sta.b battleWorkA
    ldy.w #$0010
    lda (battleTarget),y
    clc
    adc.b battleWorkA
    jsr.w CapCombatStat
    clc
    adc.b battleTerm
    sta.b battleTerm
    ldy.w #$0032
    lda (battleTarget),y
    rep #$20
    and.w #$00FF
    clc
    adc.b battleTerm
    sta.b battleTerm
    lda.b battleWorkWord
    cmp.b battleTerm
    bcs TestConditionalStrikeAt83
    stz.b battleWorkWord
    bra TestConditionalStrikeAt88
TestConditionalStrikeAt83:
    sec
    sbc.b battleTerm
    sta.b battleWorkWord
TestConditionalStrikeAt88:
    sep #$20
    jsr.w ApplyAccuracyPenalty
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq TestConditionalStrikeAtA2
    bcc TestConditionalStrikeAtA2
TestConditionalStrikeAt9D:
    jsr.w RecordStrikeMiss
    bra TestConditionalStrikeAtA5
TestConditionalStrikeAtA2:
    jsr.w RecordStrikeHit
TestConditionalStrikeAtA5:
    rts
TestConditionalStrikeEnd:
.ENDS

; Compare accuracy directly, respecting concealment.
.BANK 2 SLOT 0
.ORG $8E93
.SECTION "TestClassCondition" FORCE
TestClassCondition:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$20
    bne TestClassConditionAt1F
    lda.b battleAccuracy
    sta.b battleWorkWord
    stz.b $8B
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq TestClassConditionAt24
    bcc TestClassConditionAt24
TestClassConditionAt1F:
    jsr.w RecordStrikeMiss
    bra TestClassConditionAt27
TestClassConditionAt24:
    jsr.w RecordStrikeHit
TestClassConditionAt27:
    rts
TestClassConditionEnd:
.ENDS

; Combine the parameter, defense and a quarter proficiency.
; Subtract the adjusted speed and apply the penalty.
.BANK 2 SLOT 0
.ORG $8EBB
.SECTION "TestWeaponTransfer" FORCE
TestWeaponTransfer:
    lda.b battleEffectParameter
    sta.b battleWorkWord
    stz.b $8B
    lda.b battleDefense
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b battleProficiency
    rep #$20
    and.w #$00FF
    lsr a
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    ldy.w #$0020
    lda (battleTarget),y
    sta.b battleTerm
    stz.b $8D
    ldy.w #$0011
    lda (battleTarget),y
    clc
    adc.b battleTerm
    jsr.w CapCombatStat
    sta.b battleTerm
    rep #$20
    lda.b battleWorkWord
    cmp.b battleTerm
    bcs TestWeaponTransferAt46
    stz.b battleWorkWord
    bra TestWeaponTransferAt4B
TestWeaponTransferAt46:
    sec
    sbc.b battleTerm
    sta.b battleWorkWord
TestWeaponTransferAt4B:
    sep #$20
    jsr.w ApplyAccuracyPenalty
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq TestWeaponTransferAt64
    bcc TestWeaponTransferAt64
    lda.b #$FF
    bra TestWeaponTransferAt66
TestWeaponTransferAt64:
    lda.b #$00
TestWeaponTransferAt66:
    rts
TestWeaponTransferEnd:
.ENDS
