; Use eight FE thresholds plus any local lead, capped at FE:9C05.
.BANK 2 SLOT 0
.ORG $DA7C
.SECTION "RaiseGlobalBattleRank" FORCE
RaiseGlobalBattleRank:
    stz.b battleRandomLow
    lda.b #$FF
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$08
    sta.b battleWorkWord
    stz.b $8B
    ldx.w #$0000
RaiseGlobalBattleRankLoop12:
    lda.l $FE9B7D,x
    cmp.b battleRandomLow
    bcs RaiseGlobalBattleRankAt1F
    inx
    dec.b battleWorkWord
    bne RaiseGlobalBattleRankLoop12
RaiseGlobalBattleRankAt1F:
    lda.w wBattleLocalRank
    cmp.w wBattleGlobalRank
    bcs RaiseGlobalBattleRankAt2B
    lda.b #$00
    bra RaiseGlobalBattleRankAt2F
RaiseGlobalBattleRankAt2B:
    sec
    sbc.w wBattleGlobalRank
RaiseGlobalBattleRankAt2F:
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.l $FE9C05
    sta.b battleTerm
    stz.b $8D
    lda.w wGrowthProgress
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    cmp.b battleTerm
    sep #$20
    beq RaiseGlobalBattleRankAt58
    bcc RaiseGlobalBattleRankAt58
    lda.b battleTerm
RaiseGlobalBattleRankAt58:
    sta.w wGrowthProgress
    rts
RaiseGlobalBattleRankEnd:
.ENDS

; Select eight thresholds and a ceiling by the high nibble of enemy zero.
; Add any global lead to the rolled increase.
.BANK 2 SLOT 0
.ORG $DAD8
.SECTION "RaiseLocalBattleRank" FORCE
RaiseLocalBattleRank:
    stz.b battleRandomLow
    lda.b #$FF
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$08
    sta.b battleWorkWord
    stz.b $8B
    rep #$20
    lda.w wBattleEnemies
    and.w #$00F0
    jsr.w ShiftBattleRightFour
    jsr.w ScaleBattleIndex8
    tax
    sep #$20
RaiseLocalBattleRankLoop20:
    lda.l $FE9B85,x
    cmp.b battleRandomLow
    bcs RaiseLocalBattleRankAt2D
    inx
    dec.b battleWorkWord
    bne RaiseLocalBattleRankLoop20
RaiseLocalBattleRankAt2D:
    lda.w wBattleGlobalRank
    cmp.w wBattleLocalRank
    bcs RaiseLocalBattleRankAt39
    lda.b #$00
    bra RaiseLocalBattleRankAt3D
RaiseLocalBattleRankAt39:
    sec
    sbc.w wBattleLocalRank
RaiseLocalBattleRankAt3D:
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    lda.w wBattleEnemies
    and.w #$00F0
    jsr.w ShiftBattleRightFour
    tax
    sep #$20
    lda.l $FE9C06,x
    sta.b battleTerm
    stz.b $8D
    lda.w wBattleGroupRanks,x
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    cmp.b battleTerm
    sep #$20
    beq RaiseLocalBattleRankAt70
    bcc RaiseLocalBattleRankAt70
    lda.b battleTerm
RaiseLocalBattleRankAt70:
    sta.w wBattleGroupRanks,x
    rts
RaiseLocalBattleRankEnd:
.ENDS

; Save high rank nibbles except in scenario 19, which zeros both.
.BANK 2 SLOT 0
.ORG $DB4C
.SECTION "CompareBattleRanks" FORCE
CompareBattleRanks:
    lda.w wBattleScenario
    cmp.b #$19
    bne CompareBattleRanksAt0F
    stz.w wBattleGlobalRank
    stz.w wBattleLocalRank
    bra CompareBattleRanksAt2F
CompareBattleRanksAt0F:
    lda.w wGrowthProgress
    jsr.w ShiftBattleRightFour
    sta.w wBattleGlobalRank
    rep #$20
    lda.w wBattleEnemies
    and.w #$00F0
    jsr.w ShiftBattleRightFour
    tax
    sep #$20
    lda.w wBattleGroupRanks,x
    jsr.w ShiftBattleRightFour
    sta.w wBattleLocalRank
CompareBattleRanksAt2F:
    rts
CompareBattleRanksEnd:
.ENDS

; For an active subject calculate the growth threshold after the HP pass.
; Limit the level at offset 30 to fifty.
.BANK 2 SLOT 0
.ORG $DFEB
.SECTION "AwardSubjectLevel" FORCE
AwardSubjectLevel:
    lda.b battleFlags
    bit.b #$40
    bne AwardSubjectLevelAt57
    ldy.w #$0007
    lda (battleSubject),y
    bit.b #$80
    bne AwardSubjectLevelAt57
    ldx.b battleSubject
    stx.b battleActor
    jsr.w CalculateHPChance
    lda.b battleGrowthFlags
    ora.b #$20
    sta.b battleGrowthFlags
    jsr.w TestHPGrowth
    lda.b battleGrowthFlags
    and.b #$DF
    sta.b battleGrowthFlags
    jsr.w ReadSubjectThreshold
    ldy.w #$0030
    lda (battleSubject),y
    cmp.b #$32
    bcc AwardSubjectLevelAt37
    lda.b #$32
    sta (battleSubject),y
    bra AwardSubjectLevelAt57
AwardSubjectLevelAt37:
    lda.w wGrowthThresholds
    beq AwardSubjectLevelAt57
    sta.b battleWorkWord
    stz.b $8B
    stz.b battleRandomLow
    lda.b #$FF
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    inc a
    cmp.b battleWorkWord
    sep #$20
    bcc AwardSubjectLevelAt5E
AwardSubjectLevelAt57:
    lda.b battleGrowthFlags
    and.b #$FC
    sta.b battleGrowthFlags
    rts
AwardSubjectLevelAt5E:
    ldy.w #$0030
    lda (battleSubject),y
    inc a
    sta (battleSubject),y
    bra AwardSubjectLevelAt57
AwardSubjectLevelEnd:
.ENDS

; FE:31CB at sixteen-byte stride supplies the base. FF disables growth.
.BANK 2 SLOT 0
.ORG $E053
.SECTION "ReadSubjectThreshold" FORCE
ReadSubjectThreshold:
    lda.w wBattleRank
    sta.b battleWorkA
    ldy.w #$0000
    lda (battleSubject),y
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex16
    tax
    sep #$20
    ldy.w #$0030
    lda (battleSubject),y
    sta.b battleWorkB
    lda.l $FE31CB,x
    cmp.b #$FF
    bne ReadSubjectThresholdAt28
    lda.b #$00
    bra ReadSubjectThresholdAt31
ReadSubjectThresholdAt28:
    clc
    adc.b battleWorkA
    sta.b battleWorkC
    jsl.l GrowthChanceFromScores
ReadSubjectThresholdAt31:
    sta.w wGrowthThresholds
    rts
ReadSubjectThresholdEnd:
.ENDS

; Skip both if F369 is nonzero.
.BANK 2 SLOT 0
.ORG $E088
.SECTION "AwardItemsAndMoney" FORCE
AwardItemsAndMoney:
    jsl.l ResetBattleLayer
    ldx.w #$FC20
    stx.w wFePaletteOffset
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    lda.w $F369
    bne AwardItemsAndMoneyAt1C
    jsr.w TryDropColumns
AwardItemsAndMoneyAt1C:
    jsr.w AwardBattleMoney
    rts
AwardItemsAndMoneyEnd:
.ENDS

; Check four columns in order. Stop after one accepted inventory addition.
.BANK 2 SLOT 0
.ORG $E0A8
.SECTION "TryDropColumns" FORCE
TryDropColumns:
    stz.w wBattleDropColumn
TryDropColumnsLoop03:
    lda.b #$00
    xba
    lda.w wBattleDropColumn
    tax
    lda.l DropRollMaxima,x
    sta.w wBattleDropMax
    jsr.w FindBattleDrop
    beq TryDropColumnsAt21
    jsl.l AddBattleItem
    bne TryDropColumnsAt21
    jsr.w ShowBattleItemNotice
    bra TryDropColumnsAt2B
TryDropColumnsAt21:
    inc.w wBattleDropColumn
    lda.w wBattleDropColumn
    cmp.b #$04
    bne TryDropColumnsLoop03
TryDropColumnsAt2B:
    rts
TryDropColumnsEnd:
.ENDS

; Filter ineligible enemies. The low six bits of 4F index five-byte rows.
; FF skips the roll. FD and FE substitute weapon slots before rolling.
.BANK 2 SLOT 0
.ORG $E0D8
.SECTION "FindBattleDrop" FORCE
FindBattleDrop:
    ldx.w #$2000
    stx.b battleActor
    lda.b battleEnemyCount
FindBattleDropLoop07:
    pha
    rep #$20
    ldy.w #$0000
    lda (battleActor),y
    bit.w #$2000
    sep #$20
    bne FindBattleDropAt7B
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$80
    beq FindBattleDropAt7B
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$04
    bne FindBattleDropAt7B
    ldy.w #$004F
    lda (battleActor),y
    and.b #$3F
    sta.b battleRandomLow
    lda.b #$05
    sta.b battleRandomHigh
    lda.w wBattleDropColumn
    sta.b battleWorkWord
    stz.b $8B
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.b battleWorkWord
    tax
    sep #$20
    lda.b #$00
    xba
    lda.l $FE678B,x
    cmp.b #$FF
    beq FindBattleDropAt7B
    cmp.b #$FD
    bcc FindBattleDropAt65
    sec
    sbc.b #$FD
    clc
    adc.b #$47
    tay
    lda (battleActor),y
    cmp.b #$FF
    beq FindBattleDropAt7B
FindBattleDropAt65:
    sta.w $0946
    stz.b battleRandomLow
    lda.w wBattleDropMax
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    bne FindBattleDropAt7B
    pla
    lda.b #$FF
    bra FindBattleDropAt8E
FindBattleDropAt7B:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    beq FindBattleDropAt8E
    jmp.w FindBattleDropLoop07
FindBattleDropAt8E:
    rts
FindBattleDropEnd:
.ENDS

; Total eligible contributions and cap the wallet at 10000.
; Exactly 10000 still uses the regular message.
.BANK 2 SLOT 0
.ORG $E167
.SECTION "AwardBattleMoney" FORCE
AwardBattleMoney:
    ldx.w #$2000
    stx.b battleActor
    lda.b battleEnemyCount
AwardBattleMoneyLoop07:
    pha
    rep #$20
    ldy.w #$0000
    lda (battleActor),y
    bit.w #$2000
    sep #$20
    bne AwardBattleMoneyAt2B
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$80
    beq AwardBattleMoneyAt2B
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$04
    bne AwardBattleMoneyAt2B
    jsr.w AddEnemyPrize
AwardBattleMoneyAt2B:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne AwardBattleMoneyLoop07
    ldx.w wBattlePrize
    beq AwardBattleMoneyAt6D
    stx.b battleDividend
    jsl.l SelectBattleWordDigits
    jsr.w SplitBattleWord
    rep #$20
    lda.w wMenuWallet
    clc
    adc.w wBattlePrize
    tax
    cpx.w #$2710
    sep #$20
    beq AwardBattleMoneyAt67
    bcc AwardBattleMoneyAt67
    ldx.w #$2710
    stx.w wMenuWallet
    jsr.w ShowBattleMoneyLimit
    bra AwardBattleMoneyAt6D
AwardBattleMoneyAt67:
    stx.w wMenuWallet
    jsr.w ShowBattleMoney
AwardBattleMoneyAt6D:
    rts
AwardBattleMoneyEnd:
.ENDS

; Add a random amount from one through the base before scaling.
; The running prize cannot exceed 1000.
.BANK 2 SLOT 0
.ORG $E1D5
.SECTION "AddEnemyPrize" FORCE
AddEnemyPrize:
    ldy.w #$004F
    lda (battleActor),y
    and.b #$3F
    sta.b battleRandomLow
    lda.b #$05
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    lda.l $FE678F,x
    beq AddEnemyPrizeAt5A
    sta.b battleWorkWord
    stz.b $8B
    sta.b battleRandomHigh
    lda.b #$01
    sta.b battleRandomLow
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleDividend
    sep #$20
    lda.l $FE317B
    clc
    adc.b battleMoneyFactor
    sta.b battleDivisor
    stz.b $C7
    jsr.w MultiplyBattleWords
    rep #$20
    lda.b battleQuotient
    clc
    adc.w wBattlePrize
    cmp.w #$03E8
    beq AddEnemyPrizeAt55
    bcc AddEnemyPrizeAt55
    lda.w #$03E8
AddEnemyPrizeAt55:
    sta.w wBattlePrize
    sep #$20
AddEnemyPrizeAt5A:
    rts
AddEnemyPrizeEnd:
.ENDS

; For each active recipient mark the learned bit at F50A
; and display the corresponding notice.
.BANK 2 SLOT 0
.ORG $E230
.SECTION "CommitTechniqueMastery" FORCE
CommitTechniqueMastery:
    jsl.l ResetBattleLayer
    ldx.w #$FC20
    stx.w wFePaletteOffset
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    lda.b battleMasteryCount
    beq CommitTechniqueMasteryAt4F
    ldx.w #$0000
CommitTechniqueMasteryLoop1B:
    phx
    lda.w wBattleMasterySlots,x
    cmp.b #$FF
    beq CommitTechniqueMasteryAt47
    sta.b battleCommandSide
    lda.w wBattleMasteryIds,x
    sta.b battleRandomLow
    sta.b battleActionID
    jsr.w LocateBattleActor
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne CommitTechniqueMasteryAt47
    ldx.w #$F50A
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w SetBattleBit
    jsr.w ShowMasteryNotice
CommitTechniqueMasteryAt47:
    plx
    inx
    inx
    cpx.w #$0008
    bne CommitTechniqueMasteryLoop1B
CommitTechniqueMasteryAt4F:
    rts
CommitTechniqueMasteryEnd:
.ENDS
