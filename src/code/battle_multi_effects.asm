; Iterate tagged actors until reaching the result limit or a counter.
.BANK 2 SLOT 0
.ORG $8134
.SECTION "ResolveTargetSide" FORCE
ResolveTargetSide:
    jsr.w ReadTargetSideCount
    stz.w wBattlePacketResults
    stz.b battleTargetIndex
ResolveTargetSideLoop08:
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$80
    ora.b battleTargetIndex
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    jsr.w TestRemovedTarget
    bne ResolveTargetSideAt37
    inc.w wBattlePacketResults
    jsr.w DispatchTargetEffect
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    bit.w #$0002
    bne ResolveTargetSideAt46
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
ResolveTargetSideAt37:
    inc.b battleTargetIndex
    lda.b battleTargetIndex
    cmp.b battleTargetCount
    beq ResolveTargetSideAt46
    lda.w wBattlePacketResults
    cmp.b battleTargetLimit
    bne ResolveTargetSideLoop08
ResolveTargetSideAt46:
    sep #$20
    rts
ResolveTargetSideEnd:
.ENDS

; Skip the primary actor. Test proximity unless both area flags are set.
.BANK 2 SLOT 0
.ORG $817D
.SECTION "ResolveSecondaryTargets" FORCE
ResolveSecondaryTargets:
    lda.b battleEffectFlags
    ora.b #$40
    sta.b battleEffectFlags
    jsr.w ReadTargetSideCount
    lda.b battleTargetCount
    cmp.b #$01
    beq ResolveSecondaryTargetsAt63
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$80
    sta.b battleTargetIndex
ResolveSecondaryTargetsLoop18:
    lda.b battlePrimaryTarget
    cmp.b battleTargetIndex
    beq ResolveSecondaryTargetsAt59
    ldy.w #$0005
    lda [battleData],y
    and.b #$18
    cmp.b #$18
    beq ResolveSecondaryTargetsAt2E
    jsr.w TestVerticalNeighbors
    bne ResolveSecondaryTargetsAt59
ResolveSecondaryTargetsAt2E:
    ldy.w #$0005
    lda.b battleTargetIndex
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    jsr.w TestRemovedTarget
    bne ResolveSecondaryTargetsAt59
    inc.w wBattlePacketResults
    jsr.w DispatchTargetEffect
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    bit.w #$0002
    bne ResolveSecondaryTargetsAt63
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
ResolveSecondaryTargetsAt59:
    inc.b battleTargetIndex
    lda.b battleTargetIndex
    and.b #$7F
    cmp.b battleTargetCount
    bne ResolveSecondaryTargetsLoop18
ResolveSecondaryTargetsAt63:
    sep #$20
    lda.b battleEffectFlags
    and.b #$BF
    sta.b battleEffectFlags
    rts
ResolveSecondaryTargetsEnd:
.ENDS

; Visit party then enemy slots. Record a neutral result for the source actor.
.BANK 2 SLOT 0
.ORG $81E9
.SECTION "ResolveBothSides" FORCE
ResolveBothSides:
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battlePrimaryTarget
    lda.b #$00
    sta.b battleTargetIndex
    sta.b battleTargetTag
    lda.b battlePartySize
    sta.b battleTargetCount
    stz.w wBattlePacketResults
ResolveBothSidesLoop14:
    ldy.w #$0005
    lda.b battleTargetIndex
    sta (battleCommand),y
    lda.b battlePrimaryTarget
    cmp.b battleTargetIndex
    bne ResolveBothSidesAt3B
    ldy.w #$0005
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra ResolveBothSidesAt46
ResolveBothSidesAt3B:
    jsr.w LocateCommandTarget
    jsr.w TestRemovedTarget
    bne ResolveBothSidesAt55
    jsr.w DispatchTargetEffect
ResolveBothSidesAt46:
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    inc.w wBattlePacketResults
ResolveBothSidesAt55:
    inc.b battleTargetIndex
    lda.b battleTargetIndex
    and.b #$7F
    cmp.b battleTargetCount
    bne ResolveBothSidesLoop14
    lda.b battleTargetTag
    cmp.b #$80
    beq ResolveBothSidesAt71
    lda.b #$80
    sta.b battleTargetIndex
    sta.b battleTargetTag
    lda.b battleEnemyCount
    sta.b battleTargetCount
    bra ResolveBothSidesLoop14
ResolveBothSidesAt71:
    rts
ResolveBothSidesEnd:
.ENDS

; Resolve each attempt under bit 10 and add the base powers.
; Summarize hits before applying reduction and modifiers once.
.BANK 2 SLOT 0
.ORG $825B
.SECTION "AccumulateRepeatedPower" FORCE
AccumulateRepeatedPower:
    lda.b battleEffectFlags
    ora.b #$10
    sta.b battleEffectFlags
    stz.b battleStrike
    stz.b battleHits
    stz.b battleCombinedPower
    stz.b $EE
AccumulateRepeatedPowerLoop0E:
    lda.b battleStrike
    pha
    lda.b battleHits
    pha
    stz.b battleBasePower
    stz.b $EC
    jsr.w DispatchTargetEffect
    rep #$20
    lda.b battleBasePower
    clc
    adc.b battleCombinedPower
    sta.b battleCombinedPower
    sep #$20
    pla
    sta.b battleHits
    pla
    sta.b battleStrike
    lda.b battleStrike
    bne AccumulateRepeatedPowerAt38
    ldy.w #$0006
    lda (battleResult),y
    sta.w wBattleSavedEffect
AccumulateRepeatedPowerAt38:
    jsr.w CountEmbeddedHit
    inc.b battleStrike
    lda.b battleStrike
    cmp.b battleTargetLimit
    bne AccumulateRepeatedPowerLoop0E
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
    jsr.w SummarizeStrikes
    beq AccumulateRepeatedPowerAt71
    ldx.b battleCombinedPower
    stx.b battleBasePower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne AccumulateRepeatedPowerAt71
    jsr.w ApplyBattleDamage
AccumulateRepeatedPowerAt71:
    jsr.w CheckBattleEnd
    rts
AccumulateRepeatedPowerEnd:
.ENDS

; Collect damage across valid targets and build one combined return.
.BANK 2 SLOT 0
.ORG $82D0
.SECTION "DrainTargetSide" FORCE
DrainTargetSide:
    jsr.w ReadTargetSideCount
    stz.w wBattlePacketResults
    stz.b battleTargetIndex
    stz.b battleCombinedPower
    stz.b $EE
DrainTargetSideLoop0C:
    stz.b battleDamage
    stz.b $EA
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$80
    ora.b battleTargetIndex
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    jsr.w TestRemovedTarget
    bne DrainTargetSideAt35
    jsr.w DispatchTargetEffect
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    inc.w wBattlePacketResults
DrainTargetSideAt35:
    rep #$20
    lda.b battleDamage
    clc
    adc.b battleCombinedPower
    sta.b battleCombinedPower
    sep #$20
    inc.b battleTargetIndex
    lda.b battleTargetIndex
    cmp.b battleTargetCount
    bne DrainTargetSideLoop0C
    ldx.b battleCombinedPower
    stx.b battleDamage
    jsr.w HealActingCombatant
    rts
DrainTargetSideEnd:
.ENDS

; Schedule on the first pass and select nearby targets on replay.
.BANK 2 SLOT 0
.ORG $8320
.SECTION "ResolveDelayedArea" FORCE
ResolveDelayedArea:
    lda.b battleActionBits
    bit.b #$01
    bne ResolveDelayedAreaAt0B
    jsr.w ScheduleDelayedAction
    bra ResolveDelayedAreaAt1A
ResolveDelayedAreaAt0B:
    ldy.w #$0005
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    sta.b battlePrimaryTarget
    jsr.w ResolveNearbyTargets
ResolveDelayedAreaAt1A:
    rts
ResolveDelayedAreaEnd:
.ENDS

; Accept the primary target or a rectangle passing the alternate overlap test.
.BANK 2 SLOT 0
.ORG $833B
.SECTION "ResolveNearbyTargets" FORCE
ResolveNearbyTargets:
    jsr.w ReadTargetSideCount
    stz.w wBattlePacketResults
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$80
    sta.b battleTargetIndex
ResolveNearbyTargetsLoop0F:
    lda.b battlePrimaryTarget
    cmp.b battleTargetIndex
    beq ResolveNearbyTargetsAt1A
    jsr.w TestHorizontalNeighbors
    bne ResolveNearbyTargetsAt45
ResolveNearbyTargetsAt1A:
    ldy.w #$0005
    lda.b battleTargetIndex
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    jsr.w TestRemovedTarget
    bne ResolveNearbyTargetsAt45
    inc.w wBattlePacketResults
    jsr.w DispatchTargetEffect
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    bit.w #$0002
    bne ResolveNearbyTargetsAt4F
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
ResolveNearbyTargetsAt45:
    inc.b battleTargetIndex
    lda.b battleTargetIndex
    and.b #$7F
    cmp.b battleTargetCount
    bne ResolveNearbyTargetsLoop0F
ResolveNearbyTargetsAt4F:
    sep #$20
    rts
ResolveNearbyTargetsEnd:
.ENDS

; Append the command actor as another target.
.BANK 2 SLOT 0
.ORG $838D
.SECTION "ResolveSubjectAgain" FORCE
ResolveSubjectAgain:
    ldy.w #$0000
    lda (battleCommand),y
    ldy.w #$0005
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    inc.w wBattlePacketResults
    jsr.w DispatchTargetEffect
    rts
ResolveSubjectAgainEnd:
.ENDS

; Reserve the first result for the chosen target and visit the whole side.
.BANK 2 SLOT 0
.ORG $83A1
.SECTION "ResolveClassSide" FORCE
ResolveClassSide:
    ldy.w #$0005
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    lda.b #$01
    sta.w wBattlePacketResults
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    jsr.w ReadTargetSideCount
    stz.b battleTargetIndex
ResolveClassSideLoop20:
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$80
    ora.b battleTargetIndex
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    jsr.w TestRemovedTarget
    bne ResolveClassSideAt4F
    inc.w wBattlePacketResults
    jsr.w DispatchTargetEffect
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    bit.w #$0002
    bne ResolveClassSideAt57
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
ResolveClassSideAt4F:
    inc.b battleTargetIndex
    lda.b battleTargetIndex
    cmp.b battleTargetCount
    bne ResolveClassSideLoop20
ResolveClassSideAt57:
    sep #$20
    rts
ResolveClassSideEnd:
.ENDS

; Sum base power across up to five available participants.
; Scale the total before applying the final damage pipeline.
.BANK 2 SLOT 0
.ORG $83FB
.SECTION "ResolvePartnerTotal" FORCE
ResolvePartnerTotal:
    lda.b battleEffectFlags
    ora.b #$30
    sta.b battleEffectFlags
    stz.b battleCombinedPower
    stz.b $EE
    stz.b battlePartnerIndex
    ldy.w #$0000
ResolvePartnerTotalLoop0F:
    phy
    lda (battleCommand),y
    cmp.b #$FF
    beq ResolvePartnerTotalAt54
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    jsr.w TestParticipantAvailability
    bne ResolvePartnerTotalAt54
    jsr.w ApplyCommandBoost
    jsr.w ReadPartnerProficiency
    jsr.w BuildCombatStats
    stz.b battleBasePower
    stz.b $EC
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    jsr.w PreparePartnerAction
    jsr.w DispatchTargetEffect
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    and.w #$FFFE
    sta (battleResult),y
    lda.b battleBasePower
    clc
    adc.b battleCombinedPower
    sta.b battleCombinedPower
    sep #$20
ResolvePartnerTotalAt54:
    inc.b battlePartnerIndex
    ply
    iny
    cpy.w #$0005
    bne ResolvePartnerTotalLoop0F
    lda.b battleEffectFlags
    and.b #$CF
    sta.b battleEffectFlags
    jsr.w ReadActionParameters
    ldy.w #$0002
    lda [battleData],y
    sta.b battleScale
    ldx.b battleCombinedPower
    beq ResolvePartnerTotalAt8D
    stx.b battleBasePower
    ldy.w #$000B
    lda (battleResult),y
    and.b #$7F
    sta (battleResult),y
    jsr.w ScalePartnerPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolvePartnerTotalAt8D
    jsr.w ApplyBattleDamage
ResolvePartnerTotalAt8D:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
    rts
ResolvePartnerTotalEnd:
.ENDS

; Repeat combination accumulation per valid target with an FE veto.
.BANK 2 SLOT 0
.ORG $848F
.SECTION "ResolvePartnerSide" FORCE
ResolvePartnerSide:
    jsr.w ReadTargetSideCount
    stz.w wBattlePacketResults
    stz.b battleTargetIndex
ResolvePartnerSideLoop08:
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$80
    ora.b battleTargetIndex
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    jsr.w TestRemovedTarget
    beq ResolvePartnerSideAt1E
    jmp.w ResolvePartnerSideAtC6
ResolvePartnerSideAt1E:
    lda.b battleEffectFlags
    ora.b #$30
    sta.b battleEffectFlags
    stz.b battlePartnerIndex
    stz.b battleCombinedPower
    stz.b $EE
    ldy.w #$0000
ResolvePartnerSideLoop2D:
    phy
    lda (battleCommand),y
    cmp.b #$FF
    beq ResolvePartnerSideAt72
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    jsr.w TestParticipantAvailability
    bne ResolvePartnerSideAt72
    jsr.w ApplyCommandBoost
    jsr.w ReadPartnerProficiency
    jsr.w BuildCombatStats
    stz.b battleBasePower
    stz.b $EC
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    jsr.w PreparePartnerAction
    jsr.w DispatchTargetEffect
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    and.w #$FFFE
    sta (battleResult),y
    lda.b battleBasePower
    clc
    adc.b battleCombinedPower
    sta.b battleCombinedPower
    sep #$20
ResolvePartnerSideAt72:
    inc.b battlePartnerIndex
    ply
    iny
    cpy.w #$0005
    bne ResolvePartnerSideLoop2D
    lda.b battleEffectFlags
    and.b #$CF
    sta.b battleEffectFlags
    jsl.l TestActionImmunity
    bne ResolvePartnerSideAtB7
    jsr.w ReadActionParameters
    ldy.w #$0002
    lda [battleData],y
    sta.b battleScale
    ldx.b battleCombinedPower
    beq ResolvePartnerSideAtB1
    stx.b battleBasePower
    ldy.w #$000B
    lda (battleResult),y
    and.b #$7F
    sta (battleResult),y
    jsr.w ScalePartnerPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne ResolvePartnerSideAtB1
    jsr.w ApplyBattleDamage
ResolvePartnerSideAtB1:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
ResolvePartnerSideAtB7:
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    inc.w wBattlePacketResults
ResolvePartnerSideAtC6:
    inc.b battleTargetIndex
    lda.b battleTargetIndex
    cmp.b battleTargetCount
    beq ResolvePartnerSideAtD1
    jmp.w ResolvePartnerSideLoop08
ResolvePartnerSideAtD1:
    rts
ResolvePartnerSideEnd:
.ENDS

; Use stat 23 and the combination level for one target.
.BANK 2 SLOT 0
.ORG $8561
.SECTION "ResolveSinglePartnerSpell" FORCE
ResolveSinglePartnerSpell:
    jsr.w UseAlternateConditionWill
    jsr.w AveragePartnerLevels
    lda.b #$23
    sta.b battleStatOffset
    jsr.w AveragePartnerStat
    lda.w wBattleSideSpeed
    sta.b battleStatA
    jsr.w DispatchTargetEffect
    rts
ResolveSinglePartnerSpellEnd:
.ENDS

; Use stat 23 for an entire side.
.BANK 2 SLOT 0
.ORG $8577
.SECTION "ResolveGroupPartnerSpell" FORCE
ResolveGroupPartnerSpell:
    jsr.w UseAlternateConditionWill
    jsr.w AveragePartnerLevels
    lda.b #$23
    sta.b battleStatOffset
    jsr.w AveragePartnerStat
    lda.w wBattleSideSpeed
    sta.b battleStatA
    jsr.w ResolveTargetSide
    rts
ResolveGroupPartnerSpellEnd:
.ENDS

; Schedule using the subject level and stat 22.
; On replay include secondary targets after the primary result.
.BANK 2 SLOT 0
.ORG $858D
.SECTION "ResolveDelayedCombination" FORCE
ResolveDelayedCombination:
    lda.b #$22
    sta.b battleStatOffset
    jsr.w AveragePartnerStat
    jsr.w AveragePartnerLevels
    lda.b battleActionBits
    bit.b #$01
    bne ResolveDelayedCombinationAt1C
    ldy.w #$0030
    lda (battleSubject),y
    sta.b battleProficiency
    jsr.w ScheduleDelayedAction
    bra ResolveDelayedCombinationAt3A
ResolveDelayedCombinationAt1C:
    ldy.w #$0005
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    sta.b battlePrimaryTarget
    jsr.w ResolveDelayedAction
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    jsr.w ResolveSecondaryTargets
ResolveDelayedCombinationAt3A:
    rts
ResolveDelayedCombinationEnd:
.ENDS

; Each active participant becomes both the source and target.
.BANK 2 SLOT 0
.ORG $85C8
.SECTION "ResolvePartnerSelfEffects" FORCE
ResolvePartnerSelfEffects:
    stz.w wBattlePacketResults
    stz.b battlePartnerIndex
    ldy.w #$0000
ResolvePartnerSelfEffectsLoop08:
    phy
    lda (battleCommand),y
    cmp.b #$FF
    beq ResolvePartnerSelfEffectsAt46
    ldy.w #$0005
    sta (battleCommand),y
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    jsr.w TestParticipantAvailability
    bne ResolvePartnerSelfEffectsAt46
    ldx.b battleActor
    stx.b battleTarget
    jsr.w ReadPartnerProficiency
    jsr.w BuildCombatStats
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    jsr.w DispatchTargetEffect
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    inc.w wBattlePacketResults
ResolvePartnerSelfEffectsAt46:
    inc.b battlePartnerIndex
    ply
    iny
    cpy.w #$0005
    bne ResolvePartnerSelfEffectsLoop08
    rts
ResolvePartnerSelfEffectsEnd:
.ENDS

; Use a quarter of the sum at 1B00 and 1B02 for eligible party
; members and append a final result for enemy zero.
.BANK 2 SLOT 0
.ORG $8618
.SECTION "ResolveScenarioCombination" FORCE
ResolveScenarioCombination:
    lda.b #$80
    sta.w wBattlePacketActor
    lda.w wBattlePattern
    cmp.b #$05
    beq ResolveScenarioCombinationAt2C
    lda.b battleEnvironment
    and.b #$07
    cmp.b #$04
    bne ResolveScenarioCombinationAt2C
    lda.b battleEnvironment
    and.b #$F8
    sta.b battleEnvironment
    lda.w wBattleStageLow
    and.b #$0F
    lsr a
    lsr a
    sta.w wBattlePattern
    jsr.w RebuildStageEnemy
    lda.b #$08
    sta.w wBattleAnimation
ResolveScenarioCombinationAt2C:
    rep #$20
    lda.w $1B00
    clc
    adc.w $1B02
    lsr a
    lsr a
    sta.b battleDamage
    sep #$20
    lda.b battlePartySize
    sta.b battleTargetCount
    stz.w wBattlePacketResults
    stz.b battleTargetIndex
ResolveScenarioCombinationLoop44:
    ldy.w #$0005
    lda.b battleTargetIndex
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    jsr.w TestRemovedTarget
    bne ResolveScenarioCombinationAt7D
    ldy.w #$0005
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    jsr.w RestoreCombatHP
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    inc.w wBattlePacketResults
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
ResolveScenarioCombinationAt7D:
    inc.b battleTargetIndex
    lda.b battleTargetIndex
    cmp.b battleTargetCount
    bne ResolveScenarioCombinationLoop44
    ldy.w #$0005
    lda.b #$80
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    ldy.w #$0005
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    jsr.w RestoreCombatHP
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    inc.w wBattlePacketResults
    rts
ResolveScenarioCombinationEnd:
.ENDS
