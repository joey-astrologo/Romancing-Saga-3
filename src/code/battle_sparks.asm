; Compare the quotient of offset maximum WP over offset maximum JP
; with the threshold at FE:317D.
.BANK 2 SLOT 0
.ORG $C03D
.SECTION "IsWeaponSpecialist" FORCE
IsWeaponSpecialist:
    ldy.w #$001B
    lda (battleActor),y
    sta.b battleDividend
    stz.b $C5
    lda.l $FE317C
    rep #$20
    and.w #$00FF
    clc
    adc.b battleDividend
    sta.b battleDividend
    sep #$20
    ldy.w #$001D
    lda (battleActor),y
    sta.b battleDivisor
    stz.b $C7
    lda.l $FE317C
    rep #$20
    and.w #$00FF
    clc
    adc.b battleDivisor
    sta.b battleDivisor
    sep #$20
    jsr.w DivideBattleWords
    sep #$20
    lda.l $FE317D
    sta.b battleWorkWord
    stz.b $8B
    ldx.b battleQuotient
    cpx.b battleWorkWord
    bcs IsWeaponSpecialistAt49
    lda.b #$FF
    bra IsWeaponSpecialistAt4B
IsWeaponSpecialistAt49:
    lda.b #$00
IsWeaponSpecialistAt4B:
    rts
IsWeaponSpecialistEnd:
.ENDS

; Reverse both point pools for the second badge test.
.BANK 2 SLOT 0
.ORG $C089
.SECTION "IsSpellSpecialist" FORCE
IsSpellSpecialist:
    ldy.w #$001D
    lda (battleActor),y
    sta.b battleDividend
    stz.b $C5
    lda.l $FE317C
    rep #$20
    and.w #$00FF
    clc
    adc.b battleDividend
    sta.b battleDividend
    sep #$20
    ldy.w #$001B
    lda (battleActor),y
    sta.b battleDivisor
    stz.b $C7
    lda.l $FE317C
    rep #$20
    and.w #$00FF
    clc
    adc.b battleDivisor
    sta.b battleDivisor
    sep #$20
    jsr.w DivideBattleWords
    sep #$20
    lda.l $FE317D
    sta.b battleWorkWord
    stz.b $8B
    ldx.b battleQuotient
    cpx.b battleWorkWord
    bcs IsSpellSpecialistAt49
    lda.b #$FF
    bra IsSpellSpecialistAt4B
IsSpellSpecialistAt49:
    lda.b #$00
IsSpellSpecialistAt4B:
    rts
IsSpellSpecialistEnd:
.ENDS

; Compare a one-based byte roll strictly below the FE threshold.
.BANK 2 SLOT 0
.ORG $C0D5
.SECTION "RollTechniqueDifficulty" FORCE
RollTechniqueDifficulty:
    lda.b battleDifficulty
    sta.b battleWorkB
    lda.b battleEnemyLevel
    sta.b battleWorkC
    lda.b battlePointBias
    sta.b battleWorkD
    jsl.l LookupBattleChance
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
    bcc RollTechniqueDifficultyAt2F
    lda.b #$FF
    bra RollTechniqueDifficultyAt31
RollTechniqueDifficultyAt2F:
    lda.b #$00
RollTechniqueDifficultyAt31:
    rts
RollTechniqueDifficultyEnd:
.ENDS

; Scale the threshold by remaining opportunities over eight.
; Increment the encounter counter on success.
.BANK 2 SLOT 0
.ORG $C107
.SECTION "RollFavoredSpark" FORCE
RollFavoredSpark:
    lda.w wBattleSparkCount
    cmp.b #$08
    bcs RollFavoredSparkAt4A
    lda.b battleDifficulty
    sta.b battleWorkB
    lda.b battleEnemyLevel
    sta.b battleWorkC
    lda.b battlePointBias
    sta.b battleWorkD
    jsl.l LookupBattleChance
    sta.b battleDividend
    stz.b $C5
    lda.b #$08
    sec
    sbc.w wBattleSparkCount
    sta.b battleDivisor
    stz.b $C7
    jsr.w MultiplyBattleWords
    rep #$20
    lda.b battleQuotient
    jsr.w ShiftBattleRightThree
    sta.b battleWorkWord
    sep #$20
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
    bcc RollFavoredSparkAt4E
RollFavoredSparkAt4A:
    lda.b #$FF
    bra RollFavoredSparkAt53
RollFavoredSparkAt4E:
    inc.w wBattleSparkCount
    lda.b #$00
RollFavoredSparkAt53:
    rts
RollFavoredSparkEnd:
.ENDS

; Require a nonzero threshold and a zero byte roll below the eight-spark cap.
.BANK 2 SLOT 0
.ORG $C15B
.SECTION "RollRareSpark" FORCE
RollRareSpark:
    lda.w wBattleSparkCount
    cmp.b #$08
    bcs RollRareSparkAt2D
    lda.b battleDifficulty
    sta.b battleWorkB
    lda.b battleEnemyLevel
    sta.b battleWorkC
    lda.b battlePointBias
    sta.b battleWorkD
    jsl.l LookupBattleChance
    beq RollRareSparkAt2D
    stz.b battleRandomLow
    lda.b #$FF
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    bne RollRareSparkAt2D
    inc.w wBattleSparkCount
    lda.b #$00
    bra RollRareSparkAt2F
RollRareSparkAt2D:
    lda.b #$FF
RollRareSparkAt2F:
    rts
RollRareSparkEnd:
.ENDS

; Visit sixteen ten-byte records at FE:9E8E. Compare type zero
; lists against all enemy IDs below 100 hex.
.BANK 2 SLOT 0
.ORG $C18B
.SECTION "CheckRosterUnlocks" FORCE
CheckRosterUnlocks:
    ldx.w #$9E8E
    stx.b battleNamePtr
    lda.b #$FE
    sta.b feTextBank
    sta.b battleAlternateBank
    stz.b battleWorkA
CheckRosterUnlocksLoop0D:
    lda.b battleWorkA
    sta.b battleRandomLow
    ldx.w #$F4DA
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w TestBattleBit
    bne CheckRosterUnlocksAt75
    ldy.w #$0000
    lda [battleNamePtr],y
    cmp.b #$00
    bne CheckRosterUnlocksAt75
    ldy.w #$0001
    lda [battleNamePtr],y
    sta.b battleWorkB
    ldx.b battleNamePtr
    inx
    inx
    stx.b battleAlternate
    lda.b #$08
CheckRosterUnlocksLoop37:
    pha
    ldx.w #$2000
    stx.b battleActor
    lda.b battleEnemyCount
CheckRosterUnlocksLoop3F:
    pha
    rep #$20
    ldy.w #$0000
    lda (battleActor),y
    and.w #$1FFF
    cmp.w #$0100
    sep #$20
    bcs CheckRosterUnlocksAt5C
    sta.b battleWorkC
    jsr.w RollEncounterUnlock
    bne CheckRosterUnlocksAt5C
    pla
    pla
    bra CheckRosterUnlocksAt75
CheckRosterUnlocksAt5C:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne CheckRosterUnlocksLoop3F
    ldx.b battleAlternate
    inx
    stx.b battleAlternate
    pla
    dec a
    bne CheckRosterUnlocksLoop37
CheckRosterUnlocksAt75:
    rep #$20
    lda.b battleNamePtr
    clc
    adc.w #$000A
    sta.b battleNamePtr
    sep #$20
    inc.b battleWorkA
    lda.b battleWorkA
    cmp.b #$10
    bne CheckRosterUnlocksLoop0D
    rts
CheckRosterUnlocksEnd:
.ENDS

; Test a newly selected enemy against type zero unlock lists.
.BANK 2 SLOT 0
.ORG $C215
.SECTION "CheckSingleEnemyUnlock" FORCE
CheckSingleEnemyUnlock:
    rep #$20
    ldy.w #$0000
    lda (battleActor),y
    and.w #$1FFF
    cmp.w #$0100
    sep #$20
    bcs CheckSingleEnemyUnlockAt70
    sta.b battleWorkC
    ldx.w #$9E8E
    stx.b battleNamePtr
    lda.b #$FE
    sta.b feTextBank
    sta.b battleAlternateBank
    stz.b battleWorkA
CheckSingleEnemyUnlockLoop20:
    lda.b battleWorkA
    sta.b battleRandomLow
    ldx.w #$F4DA
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w TestBattleBit
    bne CheckSingleEnemyUnlockAt5C
    ldy.w #$0000
    lda [battleNamePtr],y
    cmp.b #$00
    bne CheckSingleEnemyUnlockAt5C
    ldy.w #$0001
    lda [battleNamePtr],y
    sta.b battleWorkB
    ldx.b battleNamePtr
    inx
    inx
    stx.b battleAlternate
    lda.b #$08
CheckSingleEnemyUnlockLoop4A:
    pha
    jsr.w RollEncounterUnlock
    bne CheckSingleEnemyUnlockAt53
    pla
    bra CheckSingleEnemyUnlockAt5C
CheckSingleEnemyUnlockAt53:
    ldx.b battleAlternate
    inx
    stx.b battleAlternate
    pla
    dec a
    bne CheckSingleEnemyUnlockLoop4A
CheckSingleEnemyUnlockAt5C:
    rep #$20
    lda.b battleNamePtr
    clc
    adc.w #$000A
    sta.b battleNamePtr
    sep #$20
    inc.b battleWorkA
    lda.b battleWorkA
    cmp.b #$10
    bne CheckSingleEnemyUnlockLoop20
CheckSingleEnemyUnlockAt70:
    rts
CheckSingleEnemyUnlockEnd:
.ENDS

; Type one records test the ID of an individual hostile action.
.BANK 2 SLOT 0
.ORG $C286
.SECTION "CheckEnemyActionUnlock" FORCE
CheckEnemyActionUnlock:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    beq CheckEnemyActionUnlockAt72
    jsr.w IsSideCommand
    beq CheckEnemyActionUnlockAt72
    ldx.w #$9E8E
    stx.b battleNamePtr
    lda.b #$FE
    sta.b feTextBank
    sta.b battleAlternateBank
    stz.b battleWorkA
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleWorkC
CheckEnemyActionUnlockLoop22:
    lda.b battleWorkA
    sta.b battleRandomLow
    ldx.w #$F4DA
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w TestBattleBit
    bne CheckEnemyActionUnlockAt5E
    ldy.w #$0000
    lda [battleNamePtr],y
    cmp.b #$01
    bne CheckEnemyActionUnlockAt5E
    ldy.w #$0001
    lda [battleNamePtr],y
    sta.b battleWorkB
    ldx.b battleNamePtr
    inx
    inx
    stx.b battleAlternate
    lda.b #$08
CheckEnemyActionUnlockLoop4C:
    pha
    jsr.w RollEncounterUnlock
    bne CheckEnemyActionUnlockAt55
    pla
    bra CheckEnemyActionUnlockAt5E
CheckEnemyActionUnlockAt55:
    ldx.b battleAlternate
    inx
    stx.b battleAlternate
    pla
    dec a
    bne CheckEnemyActionUnlockLoop4C
CheckEnemyActionUnlockAt5E:
    rep #$20
    lda.b battleNamePtr
    clc
    adc.w #$000A
    sta.b battleNamePtr
    sep #$20
    inc.b battleWorkA
    lda.b battleWorkA
    cmp.b #$10
    bne CheckEnemyActionUnlockLoop22
CheckEnemyActionUnlockAt72:
    rts
CheckEnemyActionUnlockEnd:
.ENDS

; Match the candidate byte, optionally double the chance and set
; the permanent bit at F4DA before writing the notice ID.
.BANK 2 SLOT 0
.ORG $C2F9
.SECTION "RollEncounterUnlock" FORCE
RollEncounterUnlock:
    lda [battleAlternate]
    cmp.b #$FF
    beq RollEncounterUnlockAt4D
    cmp.b battleWorkC
    bne RollEncounterUnlockAt4D
    lda.b battleWorkB
    sta.b battleWorkWord
    stz.b $8B
    lda.b battleWindowFlags
    bit.b #$08
    beq RollEncounterUnlockAt1C
    rep #$20
    asl.b battleWorkWord
    sep #$20
RollEncounterUnlockAt1C:
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq RollEncounterUnlockAt2E
    bcc RollEncounterUnlockAt2E
    bra RollEncounterUnlockAt4D
RollEncounterUnlockAt2E:
    lda.b battleWorkA
    sta.b battleRandomLow
    ldx.w #$F4DA
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w SetBattleBit
    lda.b #$00
    xba
    lda.b battleEncounterUnlocks
    tax
    lda.b battleWorkA
    sta.w wBattleUnlockIds,x
    lda.b #$00
    bra RollEncounterUnlockAt4F
RollEncounterUnlockAt4D:
    lda.b #$FF
RollEncounterUnlockAt4F:
    rts
RollEncounterUnlockEnd:
.ENDS

; Only party IDs 0D..A9 outside the guest and shared cases qualify.
; Adjust the chance by the point cost.
.BANK 2 SLOT 0
.ORG $C349
.SECTION "CheckTechniqueMastery" FORCE
CheckTechniqueMastery:
    lda.b battleActionBits
    bit.b #$10
    bne CheckTechniqueMasteryAt4C
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne CheckTechniqueMasteryAt4C
    cmp.w wBattleGuestSlot
    beq CheckTechniqueMasteryAt4C
    jsr.w IsSideCommand
    beq CheckTechniqueMasteryAt4C
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$0D
    bcc CheckTechniqueMasteryAt4C
    cmp.b #$AA
    bcs CheckTechniqueMasteryAt4C
    sta.b battleActionID
    jsr.w ComputeActionCost
    lda.b battlePointCost
    sta.b battleRandomLow
    lda.l $FE3177
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    lsr a
    lsr a
    sep #$20
    sta.b battleAvoidCost
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battleAvoidActor
    jsr.w QueueTechniqueMastery
CheckTechniqueMasteryAt4C:
    rts
CheckTechniqueMasteryEnd:
.ENDS

; Exclude learned and already queued IDs. Store at most four
; actor and action pairs at 16E8 for the post-battle pass.
.BANK 2 SLOT 0
.ORG $C396
.SECTION "QueueTechniqueMastery" FORCE
QueueTechniqueMastery:
    lda.b battleMasteryCount
    cmp.b #$04
    beq QueueTechniqueMasteryAt6E
    lda.b battleActionID
    sta.b battleRandomLow
    ldx.w #$F50A
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w TestBattleBit
    bne QueueTechniqueMasteryAt6E
    ldx.w #$0000
QueueTechniqueMasteryLoop1B:
    lda.w wBattleMasteryIds,x
    cmp.b #$FF
    beq QueueTechniqueMasteryAt26
    cmp.b battleActionID
    beq QueueTechniqueMasteryAt6E
QueueTechniqueMasteryAt26:
    inx
    inx
    cpx.w #$0008
    bne QueueTechniqueMasteryLoop1B
    stz.b battleRandomLow
    lda.b #$FF
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.l $FE3176
    cmp.b battleAvoidCost
    beq QueueTechniqueMasteryAt6E
    bcc QueueTechniqueMasteryAt6E
    sec
    sbc.b battleAvoidCost
    sta.b battleWorkWord
    stz.b $8B
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    inc a
    cmp.b battleWorkWord
    sep #$20
    beq QueueTechniqueMasteryAt57
    bcs QueueTechniqueMasteryAt6E
QueueTechniqueMasteryAt57:
    lda.b battleMasteryCount
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.b battleAvoidActor
    sta.w wBattleMasterySlots,x
    lda.b battleActionID
    sta.w wBattleMasteryIds,x
    inc.b battleMasteryCount
QueueTechniqueMasteryAt6E:
    rts
QueueTechniqueMasteryEnd:
.ENDS

; Add a random term and maximum HP shifted right five after summing.
; Cap the contribution at 100 and the running total at 1000.
.BANK 2 SLOT 0
.ORG $C405
.SECTION "AddTargetPrize" FORCE
AddTargetPrize:
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    sta.b battleWorkWord
    ldy.w #$0016
    lda (battleTarget),y
    clc
    adc.b battleWorkWord
    jsr.w ShiftBattleRightFive
    cmp.w #$0064
    beq AddTargetPrizeAt1F
    bcc AddTargetPrizeAt1F
    lda.w #$0064
AddTargetPrizeAt1F:
    clc
    adc.w wBattlePrize
    cmp.w #$03E8
    beq AddTargetPrizeAt2D
    bcc AddTargetPrizeAt2D
    lda.w #$03E8
AddTargetPrizeAt2D:
    sta.w wBattlePrize
    sep #$20
    rts
AddTargetPrizeEnd:
.ENDS

; Visit equipped slots until the current page or an empty slot.
; Accept an earlier ordinary weapon for the additional power term.
.BANK 2 SLOT 0
.ORG $C438
.SECTION "FindSecondWeapon" FORCE
FindSecondWeapon:
    jsr.w CanCombineWeapons
    bne FindSecondWeaponAt4C
    ldy.w #$0000
    lda (battleCommand),y
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.w wBattleInputHistory,x
    sta.b battleWorkA
    stz.b battleWorkB
    ldy.w #$0047
FindSecondWeaponLoop1D:
    lda.b battleWorkA
    cmp.b battleWorkB
    beq FindSecondWeaponAt44
    lda (battleActor),y
    cmp.b #$FF
    beq FindSecondWeaponAt44
    sta.w wBattleOtherWeapon
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$F8
    bit.b #$80
    bne FindSecondWeaponAt44
    cmp.b #$48
    bcc FindSecondWeaponAt4D
FindSecondWeaponAt44:
    inc.b battleWorkB
    iny
    cpy.w #$004B
    bne FindSecondWeaponLoop1D
FindSecondWeaponAt4C:
    rts
FindSecondWeaponAt4D:
    jsr.w EstimateSecondWeapon
    bra FindSecondWeaponAt4C
FindSecondWeaponEnd:
.ENDS

; Check side, targeting, actor status, byte 64, member ID and property one.
.BANK 2 SLOT 0
.ORG $C48A
.SECTION "CanCombineWeapons" FORCE
CanCombineWeapons:
    jsr.w IsSideCommand
    beq CanCombineWeaponsAt45
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne CanCombineWeaponsAt45
    ldy.w #$0005
    lda [battleData],y
    and.b #$3E
    cmp.b #$04
    bne CanCombineWeaponsAt45
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$20
    bne CanCombineWeaponsAt45
    ldy.w #$0064
    lda (battleActor),y
    and.b #$7F
    bne CanCombineWeaponsAt45
    ldy.w #$0000
    lda (battleActor),y
    cmp.b #$10
    beq CanCombineWeaponsAt45
    lda.b #$00
    sta.w wBattleBonusMode
    ldx.w #$0001
    stx.w wBattleBonusMask
    jsl.l TestBattleEquipment
    beq CanCombineWeaponsAt49
CanCombineWeaponsAt45:
    lda.b #$FF
    bra CanCombineWeaponsAt49
CanCombineWeaponsAt49:
    rts
CanCombineWeaponsEnd:
.ENDS

; Temporarily substitute the other weapon default. Apply reduction
; and modifiers, save damage at EF and arm the reserve flag.
.BANK 2 SLOT 0
.ORG $C4D4
.SECTION "EstimateSecondWeapon" FORCE
EstimateSecondWeapon:
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    lda.w wBattleOtherWeapon
    sta.b battleWeapon
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$F8
    jsr.w ShiftBattleRightThree
    sta.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    lda.l romWeaponActions,x
    sta.b battleActionID
    sta.w wBattleOtherAction
    ldy.w #$0008
    lda (battleCommand),y
    pha
    lda.b battleActionID
    sta (battleCommand),y
    jsr.w LocateBattleAction
    jsr.w ResolveBattleDefense
    jsr.w EstimatePanelPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    pla
    ldy.w #$0008
    sta (battleCommand),y
    ldx.b battleDamage
    stx.b $EF
    lda.b feRowFlags
    ora.b #$20
    sta.b feRowFlags
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    rts
EstimateSecondWeaponEnd:
.ENDS

; One in four mode 12 recoveries increment 1429.
.BANK 2 SLOT 0
.ORG $C538
.SECTION "RollScenarioRecoveryProgress" FORCE
RollScenarioRecoveryProgress:
    lda.w wBattleMode
    cmp.b #$12
    bne RollScenarioRecoveryProgressAt17
    stz.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    bne RollScenarioRecoveryProgressAt17
    inc.w wBattleStageHigh
RollScenarioRecoveryProgressAt17:
    rts
RollScenarioRecoveryProgressEnd:
.ENDS

; One in four mode 12 damage calculations increment 1428.
.BANK 2 SLOT 0
.ORG $C550
.SECTION "RollScenarioDamageProgress" FORCE
RollScenarioDamageProgress:
    lda.w wBattleMode
    cmp.b #$12
    bne RollScenarioDamageProgressAt17
    stz.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    bne RollScenarioDamageProgressAt17
    inc.w wBattleStageLow
RollScenarioDamageProgressAt17:
    rts
RollScenarioDamageProgressEnd:
.ENDS

; Check result eligibility and locate a six-byte effect record.
.BANK 2 SLOT 0
.ORG $C568
.SECTION "ApplyActionExtras" FORCE
ApplyActionExtras:
    lda.b battlePower
    pha
    lda.b battleAttempts
    pha
    ldx.b battleSlot
    phx
    jsr.w CanApplyActionExtra
    bne ApplyActionExtrasAt19
    jsr.w LocateBattleAction
    jsr.w IndexBattleSixByteEntry
    bne ApplyActionExtrasAt19
    jsr.w ApplyExtraFields
ApplyActionExtrasAt19:
    jsr.w CheckBattleEnd
    plx
    stx.b battleSlot
    pla
    sta.b battleAttempts
    pla
    sta.b battlePower
    rts
ApplyActionExtrasEnd:
.ENDS
