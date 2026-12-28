; Start at 2000. Scenario 18 selects the random group path directly.
; Finish the roster before emitting sprites and applying special modes.
.BANK 2 SLOT 0
.ORG $1371
.SECTION "AssembleEnemyGroup" FORCE
AssembleEnemyGroup:
    ldx.w #$2000
    stx.b battleActor
    stz.b battleEnemyCount
    lda.w wBattleScenario
    cmp.b #$18
    bne AssembleEnemyGroupAt13
    jsr.w ChooseRandomEnemyGroup
    bra AssembleEnemyGroupAt2B
AssembleEnemyGroupAt13:
    ldx.w wBattleModeData
    stx.b battleData
    lda.b #$FE
    sta.b battleDataBank
    lda.w wBattleMode
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jsr (EnemyGroupHandlers,x)
AssembleEnemyGroupAt2B:
    jsr.w InitializeEnemyActors
    jsl.l SetSingleEnemyFlag
    jsl.l CenterSingleEnemy
    jsr.w SetOpeningEnemyCondition
    jsl.l PublishEnemySpriteList
    jsr.w AdjustScenarioSprites
    jsl.l SetEnemyScale
    jsl.l CountStandingEnemies
    jsr.w ComputeBattleMapPenalty
    jsr.w CheckRosterUnlocks
    rts
AssembleEnemyGroupEnd:
.ENDS

; The selector low nibble chooses the lead rank table.
.BANK 2 SLOT 0
.ORG $13EA
.SECTION "ChooseRandomEnemyGroup" FORCE
ChooseRandomEnemyGroup:
    lda.w wBattleGroupKind
    and.b #$0F
    sta.b battleGroupKind
    jsr.w PickLeadEnemy
ChooseRandomEnemyGroupEnd:
.ENDS

; Stop at capacity. High nibble F selects independent rolls, otherwise
; try duplicates first and then a mixed companion group.
.BANK 2 SLOT 0
.ORG $13F4
.SECTION "FillEnemyGroup" FORCE
FillEnemyGroup:
    lda.b battleGroupCapacity
    cmp.b battleEnemyCount
    beq FillEnemyGroupAt1C
    lda.w wBattleGroupKind
    and.b #$F0
    cmp.b #$F0
    bne FillEnemyGroupAt14
    jsr.w RollIndependentEnemies
    bra FillEnemyGroupAt1C
FillEnemyGroupAt14:
    jsr.w DuplicateLeadEnemy
    beq FillEnemyGroupAt1C
    jsr.w RollMixedCompanions
FillEnemyGroupAt1C:
    rts
FillEnemyGroupEnd:
.ENDS

; Index FE:77BB by group and rank. Keep the chosen ID at 16D2
; and use the second byte to select layout and limits.
.BANK 2 SLOT 0
.ORG $1411
.SECTION "PickLeadEnemy" FORCE
PickLeadEnemy:
    lda.b battleGroupKind
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex32
    sta.b battleWorkWord
    sep #$20
    jsr.w RollEnemyRank
    lda.b battleGroupRank
    rep #$20
    and.w #$00FF
    jsr.w ShiftBattleRightFour
    asl a
    clc
    adc.b battleWorkWord
    tax
    sep #$20
    lda.l $FE77BB,x
    rep #$20
    and.w #$00FF
    sta.w wBattleSpriteIds
    ldy.w #$0000
    ora.w #$8000
    sta (battleActor),y
    sep #$20
    lda.l $FE77BC,x
    sta.b battleLayout
    jsr.w LocateEnemyLayout
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleEnemyCount
    rts
PickLeadEnemyEnd:
.ENDS

; Roll once per remaining place, rejecting oversized or conflicting picks.
.BANK 2 SLOT 0
.ORG $1461
.SECTION "RollIndependentEnemies" FORCE
RollIndependentEnemies:
    lda.b battleGroupCapacity
    sec
    sbc.b battleEnemyCount
RollIndependentEnemiesLoop05:
    pha
    jsr.w RollEnemyRank
    jsl.l ComputeBattleBudget
    lda.b #$01
    sta.b battleRandomLow
    lda.b #$0F
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleGroupBudget
    cmp.b battleRandomLow
    bcc RollIndependentEnemiesAt6A
    lda.b battleGroupKind
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex32
    sta.b battleWorkWord
    sep #$20
    lda.b battleGroupRank
    rep #$20
    and.w #$00FF
    jsr.w ShiftBattleRightFour
    asl a
    clc
    adc.b battleWorkWord
    tax
    sep #$20
    lda.l $FE77BB,x
    rep #$20
    and.w #$00FF
    ldy.w #$0000
    ora.w #$8000
    sta (battleActor),y
    sep #$20
    jsl.l CheckBattleSpriteSize
    bne RollIndependentEnemiesAt6A
    jsl.l RegisterBattleSprite
    bne RollIndependentEnemiesAt6A
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleEnemyCount
RollIndependentEnemiesAt6A:
    pla
    dec a
    bne RollIndependentEnemiesLoop05
    rts
RollIndependentEnemiesEnd:
.ENDS

; Roll a 1..15 threshold per remaining slot. Return Z if full.
.BANK 2 SLOT 0
.ORG $14D0
.SECTION "DuplicateLeadEnemy" FORCE
DuplicateLeadEnemy:
    lda.b battleGroupCapacity
    sec
    sbc.b battleEnemyCount
DuplicateLeadEnemyLoop05:
    pha
    jsl.l ComputeBattleBudget
    lda.b #$01
    sta.b battleRandomLow
    lda.b #$0F
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleGroupBudget
    cmp.b battleRandomLow
    bcs DuplicateLeadEnemyAt24
DuplicateLeadEnemyLoop1B:
    pla
    dec a
    bne DuplicateLeadEnemyLoop05
    lda.b battleEnemyCount
    cmp.b battleGroupCapacity
    rts
DuplicateLeadEnemyAt24:
    rep #$20
    ldy.w #$0000
    lda.w wBattleEnemies
    sta (battleActor),y
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleEnemyCount
    bra DuplicateLeadEnemyLoop1B
DuplicateLeadEnemyEnd:
.ENDS

; Try up to three candidates per successful roll. Search the sorted
; 96-byte group at FE:79BB for a threshold at or below rank.
.BANK 2 SLOT 0
.ORG $150C
.SECTION "RollMixedCompanions" FORCE
RollMixedCompanions:
    jsl.l ComputeBattleGroupLimit
    lda.b battleGroupCapacity
    sec
    sbc.b battleEnemyCount
RollMixedCompanionsLoop09:
    pha
    lda.b #$01
    sta.b battleRandomLow
    lda.b #$0F
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleGroupLimit
    cmp.b battleRandomLow
    bcs RollMixedCompanionsAt20
RollMixedCompanionsLoop1B:
    pla
    dec a
    bne RollMixedCompanionsLoop09
    rts
RollMixedCompanionsAt20:
    lda.b #$03
RollMixedCompanionsLoop22:
    pha
    jsr.w RollCompanionRank
    lda.w wBattleGroupKind
    and.b #$F0
    jsr.w ShiftBattleRightFour
    sta.b battleRandomLow
    lda.b #$60
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$0060
    sta.b battleWorkWord
    sep #$20
    ldx.b battleDividend
RollMixedCompanionsLoop45:
    lda.l $FE79BB,x
    cmp.b battleGroupRank
    beq RollMixedCompanionsAt57
    bcc RollMixedCompanionsAt57
    inx
    inx
    cpx.b battleWorkWord
    bne RollMixedCompanionsLoop45
    bra RollMixedCompanionsAt8E
RollMixedCompanionsAt57:
    lda.l $FE79BC,x
    rep #$20
    and.w #$00FF
    ldy.w #$0000
    ora.w #$8000
    sta (battleActor),y
    sep #$20
    jsl.l CheckBattleSpriteSize
    bne RollMixedCompanionsAt8E
    jsl.l RegisterBattleSprite
    bne RollMixedCompanionsAt8E
    pla
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleEnemyCount
    lda.b battleGroupLimit
    beq RollMixedCompanionsAt92
    dec a
    sta.b battleGroupLimit
    bra RollMixedCompanionsLoop1B
RollMixedCompanionsAt8E:
    pla
    dec a
    bne RollMixedCompanionsLoop22
RollMixedCompanionsAt92:
    pla
    rts
RollMixedCompanionsEnd:
.ENDS

; Preserve scratch across the primary and map rank rolls.
.BANK 2 SLOT 0
.ORG $15A0
.SECTION "RollEnemyRank" FORCE
RollEnemyRank:
    lda.b battleWorkA
    pha
    ldx.b battleWorkWord
    phx
    ldx.b battleTerm
    phx
    ldx.b battleFactor
    phx
    jsr.w CalculateGroupRank
    jsr.w CalculateMapRank
    jsl.l SetBattleGroupRank
    plx
    stx.b battleFactor
    plx
    stx.b battleTerm
    plx
    stx.b battleWorkWord
    pla
    sta.b battleWorkA
    rts
RollEnemyRankEnd:
.ENDS

; Substitute the global progress roll for the primary roll.
.BANK 2 SLOT 0
.ORG $15C3
.SECTION "RollCompanionRank" FORCE
RollCompanionRank:
    lda.b battleWorkA
    pha
    ldx.b battleWorkWord
    phx
    ldx.b battleTerm
    phx
    ldx.b battleFactor
    phx
    jsr.w CalculateCompanionRank
    jsr.w CalculateMapRank
    jsl.l SetBattleGroupRank
    plx
    stx.b battleFactor
    plx
    stx.b battleTerm
    plx
    stx.b battleWorkWord
    pla
    sta.b battleWorkA
    rts
RollCompanionRankEnd:
.ENDS

; Zero adjustment selects F533 plus group. Otherwise apply
; a signed-magnitude delta to F532 and clamp the base to a byte.
.BANK 2 SLOT 0
.ORG $15E6
.SECTION "CalculateGroupRank" FORCE
CalculateGroupRank:
    lda.w wBattleRankAdjust
    beq CalculateGroupRankAt3E
    lda.w wGrowthProgress
    sta.b battleWorkWord
    stz.b $8B
    lda.w wBattleRankAdjust
    rep #$20
    and.w #$00FF
    bit.w #$0080
    beq CalculateGroupRankAt2E
    and.w #$FF7F
    sta.b battleTerm
    lda.b battleWorkWord
    cmp.b battleTerm
    bcs CalculateGroupRankAt29
    lda.w #$0000
    bra CalculateGroupRankAt31
CalculateGroupRankAt29:
    sec
    sbc.b battleTerm
    bra CalculateGroupRankAt31
CalculateGroupRankAt2E:
    clc
    adc.b battleWorkWord
CalculateGroupRankAt31:
    cmp.w #$00FF
    sep #$20
    beq CalculateGroupRankAt47
    bcc CalculateGroupRankAt47
    lda.b #$FF
    bra CalculateGroupRankAt47
CalculateGroupRankAt3E:
    lda.b #$00
    xba
    lda.b battleGroupKind
    tax
    lda.w wBattleGroupRanks,x
CalculateGroupRankAt47:
    sta.b battleWorkA
    sta.b battleRandomLow
    lda.b #$07
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    jsr.w ShiftBattleRightThree
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b battleWorkA
    jsr.w ShiftBattleRightThree
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b battleWorkA
    jsr.w ShiftBattleRightThree
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.w wPartyCount
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b #$08
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    sta.b battleTerm
    stz.b $8D
    rep #$20
    lda.b battleWorkWord
    cmp.b battleTerm
    bcs CalculateGroupRankAtC2
    lda.w #$0000
    bra CalculateGroupRankAtC5
CalculateGroupRankAtC2:
    sec
    sbc.b battleTerm
CalculateGroupRankAtC5:
    sta.b battleWorkWord
    sep #$20
    rts
CalculateGroupRankEnd:
.ENDS

; Combine the map high nibble and party size, then subtract 1..8 with a floor.
.BANK 2 SLOT 0
.ORG $16B0
.SECTION "CalculateMapRank" FORCE
CalculateMapRank:
    lda.w wBattleMapFlags
    rep #$20
    and.w #$00F0
    sta.b battleTerm
    sep #$20
    lda.w wPartyCount
    rep #$20
    and.w #$00FF
    clc
    adc.b battleTerm
    sta.b battleTerm
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b #$08
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    sta.b battleFactor
    stz.b $8F
    rep #$20
    lda.b battleTerm
    cmp.b battleFactor
    bcs CalculateMapRankAt39
    lda.w #$0000
    bra CalculateMapRankAt3C
CalculateMapRankAt39:
    sec
    sbc.b battleFactor
CalculateMapRankAt3C:
    sta.b battleTerm
    sep #$20
    rts
CalculateMapRankEnd:
.ENDS

; Use global progress and a fixed four in place of party size.
.BANK 2 SLOT 0
.ORG $16F1
.SECTION "CalculateCompanionRank" FORCE
CalculateCompanionRank:
    stz.b battleWorkWord
    stz.b $8B
    lda.w wGrowthProgress
    sta.b battleWorkA
    sta.b battleRandomLow
    lda.b #$07
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    jsr.w ShiftBattleRightThree
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b battleWorkA
    jsr.w ShiftBattleRightThree
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b battleWorkA
    jsr.w ShiftBattleRightThree
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    adc.w #$0004
    sta.b battleWorkWord
    sep #$20
    lda.b #$01
    sta.b battleRandomLow
    lda.b #$08
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    sta.b battleTerm
    stz.b $8D
    rep #$20
    lda.b battleWorkWord
    cmp.b battleTerm
    bcs CalculateCompanionRankAt76
    lda.w #$0000
    bra CalculateCompanionRankAt79
CalculateCompanionRankAt76:
    sec
    sbc.b battleTerm
CalculateCompanionRankAt79:
    sta.b battleWorkWord
    sep #$20
    rts
CalculateCompanionRankEnd:
.ENDS

; Read capacity, height and width before ten coordinate bytes.
; Navigation uses the corresponding 15-byte D7 row.
.BANK 2 SLOT 0
.ORG $176F
.SECTION "LocateEnemyLayout" FORCE
LocateEnemyLayout:
    lda.b battleLayout
    sta.b battleRandomLow
    lda.b #$0D
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$756B
    sta.b battleData
    sep #$20
    lda.b #$FE
    sta.b battleDataBank
    lda.b battleLayout
    sta.b battleRandomLow
    lda.b #$0F
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$E0C0
    sta.w wBattleRowList
    adc.w #$000A
    sta.w wBattleRowTail
    sep #$20
    ldy.w #$0000
    lda [battleData],y
    sta.b battleGroupCapacity
    ldy.w #$0002
    lda [battleData],y
    sta.b battleMaxWidth
    ldy.w #$0001
    lda [battleData],y
    sta.b battleMaxHeight
    ldx.b battleData
    inx
    inx
    inx
    stx.b battleData
    rts
LocateEnemyLayoutEnd:
.ENDS

; Use navigation row eleven with the second pointer five bytes later.
.BANK 2 SLOT 0
.ORG $17C5
.SECTION "SelectSoloEnemyLayout" FORCE
SelectSoloEnemyLayout:
    lda.b #$0B
    sta.b battleRandomLow
    sta.b battleLayout
    lda.b #$0F
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$E0C0
    sta.w wBattleRowList
    adc.w #$0005
    sta.w wBattleRowTail
    sep #$20
    rts
SelectSoloEnemyLayoutEnd:
.ENDS

; Set the rank group and stop after its first selection.
.BANK 2 SLOT 0
.ORG $17E6
.SECTION "SpawnLeadOnly" FORCE
SpawnLeadOnly:
    lda.w wBattleGroupKind
    and.b #$0F
    sta.b battleGroupKind
    jsr.w PickLeadEnemy
    rts
SpawnLeadOnlyEnd:
.ENDS

; Forward to the combined lead and companion builder.
.BANK 2 SLOT 0
.ORG $17F1
.SECTION "SpawnRandomGroup" FORCE
SpawnRandomGroup:
    jsr.w ChooseRandomEnemyGroup
    rts
SpawnRandomGroupEnd:
.ENDS

; Read ID and layout from offsets two and four. Roll only for companions.
.BANK 2 SLOT 0
.ORG $17F5
.SECTION "SpawnFixedLead" FORCE
SpawnFixedLead:
    lda.b #$01
    sta.b battleEnemyCount
    lda.w wBattleGroupKind
    and.b #$0F
    sta.b battleGroupKind
    rep #$20
    ldy.w #$0002
    lda [battleData],y
    sta.w wBattleSpriteIds
    ldy.w #$0000
    ora.w #$8000
    sta (battleActor),y
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    ldy.w #$0004
    lda [battleData],y
    sta.b battleLayout
    jsr.w LocateEnemyLayout
    jsr.w RollEnemyRank
    jsr.w FillEnemyGroup
    rts
SpawnFixedLeadEnd:
.ENDS

; One unflagged word becomes a hostile actor in slot zero.
.BANK 2 SLOT 0
.ORG $182D
.SECTION "SpawnSingleEnemy" FORCE
SpawnSingleEnemy:
    lda.b #$01
    sta.b battleEnemyCount
    rep #$20
    ldy.w #$0000
    lda [battleData],y
    ora.w #$8000
    ldy.w #$0000
    sta (battleActor),y
    sep #$20
    jsr.w SelectSoloEnemyLayout
    rts
SpawnSingleEnemyEnd:
.ENDS

; Advance past the enemy word and set mode bit 20.
.BANK 2 SLOT 0
.ORG $1846
.SECTION "SpawnScriptedEnemy" FORCE
SpawnScriptedEnemy:
    jsr.w SpawnSingleEnemy
    ldx.b battleData
    inx
    inx
    stx.b battleData
    lda.b battleModeBits
    ora.b #$20
    sta.b battleModeBits
    jsr.w SelectSoloEnemyLayout
    rts
SpawnScriptedEnemyEnd:
.ENDS

; Retain two parameters at offsets four and five.
.BANK 2 SLOT 0
.ORG $1859
.SECTION "SpawnParameterizedEnemy" FORCE
SpawnParameterizedEnemy:
    ldy.w #$0004
    lda [battleData],y
    sta.w wBattleModeParamA
    ldy.w #$0005
    lda [battleData],y
    sta.w wBattleModeParamB
    jsr.w SpawnScriptedEnemy
    rts
SpawnParameterizedEnemyEnd:
.ENDS

; Read the leading count and enemy words. Pass the tail to FE for placement.
.BANK 2 SLOT 0
.ORG $186D
.SECTION "SpawnCountedEnemies" FORCE
SpawnCountedEnemies:
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    ldy.w #$0000
    lda [battleData],y
    sta.b battleEnemyCount
    ldx.b battleData
    inx
    stx.b battleData
SpawnCountedEnemiesLoop12:
    pha
    rep #$20
    lda [battleData]
    ora.w #$8000
    ldy.w #$0000
    sta (battleActor),y
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    inc.b battleData
    inc.b battleData
    sep #$20
    pla
    dec a
    bne SpawnCountedEnemiesLoop12
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    lda.b battleEnemyCount
    rep #$20
    and.w #$00FF
    asl a
    inc a
    clc
    adc.b battleData
    sta.b battleData
    sep #$20
    jsl.l LocateEncounterRows
    rts
SpawnCountedEnemiesEnd:
.ENDS

; Choose the indexed word after the header and apply both high flags.
.BANK 2 SLOT 0
.ORG $18B9
.SECTION "SpawnDuelOpponent" FORCE
SpawnDuelOpponent:
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    lda.b #$01
    sta.b battleEnemyCount
    lda.w wBattleDuelIndex
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.b battleData
    sta.b battleData
    ldy.w #$0001
    lda [battleData],y
    ora.w #$C000
    ldy.w #$0000
    sta (battleActor),y
    sep #$20
    jsr.w SelectSoloEnemyLayout
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    rts
SpawnDuelOpponentEnd:
.ENDS

; Compact up to five IDs, skipping FFFF. Byte zero selects layout.
.BANK 2 SLOT 0
.ORG $18EA
.SECTION "SpawnWaveEnemies" FORCE
SpawnWaveEnemies:
    stz.b battleEnemyCount
    ldy.w #$0001
SpawnWaveEnemiesLoop05:
    phy
    rep #$20
    lda [battleData],y
    cmp.w #$FFFF
    beq SpawnWaveEnemiesAt23
    ora.w #$8000
    ldy.w #$0000
    sta (battleActor),y
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleEnemyCount
SpawnWaveEnemiesAt23:
    sep #$20
    ply
    iny
    iny
    cpy.w #$000B
    bne SpawnWaveEnemiesLoop05
    ldy.w #$0000
    lda [battleData],y
    sta.b battleLayout
    jsr.w LocateEnemyLayout
    lda.b battleModeBits
    ora.b #$20
    sta.b battleModeBits
    rts
SpawnWaveEnemiesEnd:
.ENDS

; The word list ends with a one-byte layout ID.
.BANK 2 SLOT 0
.ORG $1928
.SECTION "SpawnEnemiesWithLayout" FORCE
SpawnEnemiesWithLayout:
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    ldy.w #$0000
    lda [battleData],y
    sta.b battleEnemyCount
    ldx.b battleData
    inx
    stx.b battleData
SpawnEnemiesWithLayoutLoop12:
    pha
    rep #$20
    lda [battleData]
    ora.w #$8000
    ldy.w #$0000
    sta (battleActor),y
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    inc.b battleData
    inc.b battleData
    sep #$20
    pla
    dec a
    bne SpawnEnemiesWithLayoutLoop12
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    lda.b battleEnemyCount
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.w #$0001
    tay
    sep #$20
    lda [battleData],y
    sta.b battleLayout
    jsr.w LocateEnemyLayout
    rts
SpawnEnemiesWithLayoutEnd:
.ENDS
