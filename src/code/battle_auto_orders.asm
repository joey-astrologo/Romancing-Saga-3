; Rebuild placement on a formation change. Resolve optional move
; upgrades and retain the twelve-byte combination pointer at 1472.
.BANK 2 SLOT 0
.ORG $452D
.SECTION "PrepareCommanderAction" FORCE
PrepareCommanderAction:
    lda.b battleFormation
    and.b #$7F
    sta.b battleWorkA
    lda.b commanderFormation
    cmp.b battleWorkA
    beq PrepareCommanderActionAt46
    ldy.w #$0008
    sta (battleCommand),y
    sta.w wBattleSetupFormation
    ldy.w #$0007
    lda.b #$03
    sta (battleCommand),y
    lda.b battleFormation
    and.b #$80
    ora.w wBattleSetupFormation
    sta.b battleFormation
    ldx.b battleCommand
    phx
    jsr.w BuildBattlePartyBounds
    jsl.l PublishPartySpriteList
    jsl.l UpdateBattleFrontLine
    lda.b #$0A
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    plx
    stx.b battleCommand
    jsr.w RefreshBattleFormation
    stz.w wBattleOptionHi
    bra PrepareCommanderActionAt74
PrepareCommanderActionAt46:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    beq PrepareCommanderActionAt53
    cmp.b #$05
    bne PrepareCommanderActionAt57
PrepareCommanderActionAt53:
    lda.b commanderFormation
    bra PrepareCommanderActionAt79
PrepareCommanderActionAt57:
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleActionID
    jsr.w LocateOrdinaryAction
    lda.w wBattleRequest
    bit.b #$02
    bne PrepareCommanderActionAt74
    ldy.w #$0006
    lda [battleData],y
    bit.b #$80
    beq PrepareCommanderActionAt74
    jsr.w TryCombinationUpgrade
PrepareCommanderActionAt74:
    ldy.w #$0008
    lda (battleCommand),y
PrepareCommanderActionAt79:
    sta.b battleActionID
    jsr.w SubstituteFormationOrder
    jsr.w LocateBattleCombination
    ldx.b battleAlternate
    stx.w wBattleCombination
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$2B
    bne PrepareCommanderActionAtA5
    lda.b battleModeBits
    ora.b #$40
    sta.b battleModeBits
    ldy.w #$0006
    lda (battleCommand),y
    cmp.b #$80
    bne PrepareCommanderActionAtAF
    lda.b #$80
    sta.w $1543
    bra PrepareCommanderActionAtAF
PrepareCommanderActionAtA5:
    cmp.b #$51
    bne PrepareCommanderActionAtAF
    lda.b battleActionBits
    ora.b #$04
    sta.b battleActionBits
PrepareCommanderActionAtAF:
    rts
PrepareCommanderActionEnd:
.ENDS

; Convert an eligible formation to its linked action before execution.
.BANK 2 SLOT 0
.ORG $45DD
.SECTION "SubstituteFormationOrder" FORCE
SubstituteFormationOrder:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    beq SubstituteFormationOrderAt28
    cmp.b #$05
    beq SubstituteFormationOrderAt28
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$20
    bcs SubstituteFormationOrderAt28
    jsr.w TestFormationOrder
    bne SubstituteFormationOrderAt28
    ldy.w #$0008
    lda.b battleActionID
    sta (battleCommand),y
    lda.b battleActionBits
    ora.b #$02
    sta.b battleActionBits
SubstituteFormationOrderAt28:
    rts
SubstituteFormationOrderEnd:
.ENDS

; Query FE:9C86 only for formation IDs below 20 and non-item orders.
.BANK 2 SLOT 0
.ORG $4606
.SECTION "TestFormationOrder" FORCE
TestFormationOrder:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    beq TestFormationOrderAt29
    cmp.b #$05
    beq TestFormationOrderAt29
    lda.b #$00
    xba
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$20
    bcs TestFormationOrderAt29
    tax
    lda.l $FE9C86,x
    cmp.b #$FF
    beq TestFormationOrderAt29
    sta.b battleActionID
    jsr.w TryCombinationRoster
    bra TestFormationOrderAt2B
TestFormationOrderAt29:
    lda.b #$FF
TestFormationOrderAt2B:
    rts
TestFormationOrderEnd:
.ENDS

; Score each party slot with mode and participation overrides
; before falling back to ordinary command priority and speed.
.BANK 2 SLOT 0
.ORG $4632
.SECTION "RollCommanderInitiative" FORCE
RollCommanderInitiative:
    ldx.b battleCommand
    phx
    stx.b battleSlot
    ldx.w #$153D
    stx.b battleCommand
    ldx.w #$2280
    stx.b battleActor
    jsr.w RollFastStrategy
    ldx.w #$0000
    lda.b battlePartySize
RollCommanderInitiativeLoop17:
    pha
    phx
    jsr.w ScoreSpecialOrder
    bne RollCommanderInitiativeAt52
    jsr.w ScoreStrategyOrder
    bne RollCommanderInitiativeAt52
    jsr.w IsOrderParticipant
    bne RollCommanderInitiativeAt52
    jsr.w ReadCommandPriority
    bne RollCommanderInitiativeAt52
    jsr.w RollEquipmentPriority
    bne RollCommanderInitiativeAt52
    jsr.w BuildCombatStats
    lda.w wBattleSpeed
    asl a
    pha
    lsr a
    sta.b battleRandomHigh
    lda.b #$01
    sta.b battleRandomLow
    jsr.w RollBattleRange
    pla
    clc
    adc.b battleRandomLow
    cmp.b #$03
    bcs RollCommanderInitiativeAt4E
    lda.b #$03
RollCommanderInitiativeAt4E:
    jsl.l ApplyOpeningAdvantage
RollCommanderInitiativeAt52:
    plx
    sta.w wBattleInitiative,x
    inx
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne RollCommanderInitiativeLoop17
    plx
    stx.b battleCommand
    rts
RollCommanderInitiativeEnd:
.ENDS

; Strategy two tests subject level plus 50 for the fast flag.
.BANK 2 SLOT 0
.ORG $46A5
.SECTION "RollFastStrategy" FORCE
RollFastStrategy:
    lda.b battleStrategy
    cmp.b #$02
    bne RollFastStrategyAt21
    ldy.w #$0030
    lda (battleSubject),y
    clc
    adc.b #$32
    sta.b battleWorkA
    jsr.w RollBattlePercent
    cmp.b battleWorkA
    beq RollFastStrategyAt1B
    bcc RollFastStrategyAt1B
    bra RollFastStrategyAt21
RollFastStrategyAt1B:
    lda.b feTextFlags
    ora.b #$40
    sta.b feTextFlags
RollFastStrategyAt21:
    rts
RollFastStrategyEnd:
.ENDS

; For action 2B, separate the leader from the other party members.
.BANK 2 SLOT 0
.ORG $46C7
.SECTION "ScoreSpecialOrder" FORCE
ScoreSpecialOrder:
    lda.b battleModeBits
    bit.b #$40
    beq ScoreSpecialOrderAt27
    ldy.w #$0000
    lda (battleCommand),y
    cmp.b #$00
    bne ScoreSpecialOrderAt2B
    lda.b battleStrategy
    cmp.b #$02
    bne ScoreSpecialOrderAt1F
    lda.b feTextFlags
    bit.b #$40
    beq ScoreSpecialOrderAt23
    lda.b #$FE
    bra ScoreSpecialOrderAt2D
ScoreSpecialOrderAt1F:
    cmp.b #$03
    bne ScoreSpecialOrderAt27
ScoreSpecialOrderAt23:
    lda.b #$03
    bra ScoreSpecialOrderAt2D
ScoreSpecialOrderAt27:
    lda.b #$00
    bra ScoreSpecialOrderAt2D
ScoreSpecialOrderAt2B:
    lda.b #$02
ScoreSpecialOrderAt2D:
    rts
ScoreSpecialOrderEnd:
.ENDS

; Strategy two with the flag gives FE or FD. Strategy three gives 03 or 02.
.BANK 2 SLOT 0
.ORG $46F5
.SECTION "ScoreStrategyOrder" FORCE
ScoreStrategyOrder:
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$7F
    cmp.b #$0C
    bcs ScoreStrategyOrderAt35
    lda.b battleStrategy
    cmp.b #$02
    bne ScoreStrategyOrderAt24
    lda.b feTextFlags
    bit.b #$40
    beq ScoreStrategyOrderAt28
    jsr.w IsOrderParticipant
    bne ScoreStrategyOrderAt20
    lda.b #$FE
    bra ScoreStrategyOrderAt37
ScoreStrategyOrderAt20:
    lda.b #$FD
    bra ScoreStrategyOrderAt37
ScoreStrategyOrderAt24:
    cmp.b #$03
    bne ScoreStrategyOrderAt35
ScoreStrategyOrderAt28:
    jsr.w IsOrderParticipant
    bne ScoreStrategyOrderAt31
    lda.b #$03
    bra ScoreStrategyOrderAt37
ScoreStrategyOrderAt31:
    lda.b #$02
    bra ScoreStrategyOrderAt37
ScoreStrategyOrderAt35:
    lda.b #$00
ScoreStrategyOrderAt37:
    rts
ScoreStrategyOrderEnd:
.ENDS

; Compare the individual command actor against the five companion slots.
.BANK 2 SLOT 0
.ORG $472D
.SECTION "IsOrderParticipant" FORCE
IsOrderParticipant:
    ldy.w #$0007
    lda (battleSlot),y
    cmp.b #$02
    beq IsOrderParticipantAt47
    cmp.b #$05
    beq IsOrderParticipantAt47
    lda.b battleOrderFlags
    bit.b #$20
    bne IsOrderParticipantAt1E
    ldy.w #$0005
    lda (battleSlot),y
    and.b #$7F
    cmp.b #$0B
    beq IsOrderParticipantAt47
IsOrderParticipantAt1E:
    ldy.w #$0008
    lda (battleSlot),y
    cmp.b #$2B
    beq IsOrderParticipantAt47
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battleWorkA
    ldy.w #$0000
IsOrderParticipantLoop31:
    lda (battleSlot),y
    cmp.b #$FF
    beq IsOrderParticipantAt3B
    cmp.b battleWorkA
    beq IsOrderParticipantAt43
IsOrderParticipantAt3B:
    iny
    cpy.w #$0005
    bne IsOrderParticipantLoop31
    bra IsOrderParticipantAt47
IsOrderParticipantAt43:
    lda.b #$01
    bra IsOrderParticipantAt49
IsOrderParticipantAt47:
    lda.b #$00
IsOrderParticipantAt49:
    rts
IsOrderParticipantEnd:
.ENDS

; Clear inactive participants or append a score after the party array.
; Combine subject level and the party total above 100 for the ordinary case.
.BANK 2 SLOT 0
.ORG $4777
.SECTION "ScoreCombination" FORCE
ScoreCombination:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    beq ScoreCombinationAt25
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$2B
    beq ScoreCombinationAt16
    cmp.b #$20
    bcs ScoreCombinationAt25
ScoreCombinationAt16:
    ldy.w #$0000
    lda.b #$FF
ScoreCombinationLoop1B:
    sta (battleCommand),y
    iny
    cpy.w #$0005
    bne ScoreCombinationLoop1B
    bra ScoreCombinationAt8A
ScoreCombinationAt25:
    jsr.w CheckItemOrderScore
    bne ScoreCombinationAt7D
    jsr.w CheckLateOrderScore
    bne ScoreCombinationAt7D
    jsr.w ReadCommandPriority
    beq ScoreCombinationAt3C
    cmp.b #$02
    bne ScoreCombinationAt7D
    lda.b #$03
    bra ScoreCombinationAt7D
ScoreCombinationAt3C:
    jsr.w ScoreCombinationStrategy
    bne ScoreCombinationAt7D
    jsr.w ScoreAheadOfParty
    bne ScoreCombinationAt7D
    lda.b #$20
    sta.b $F9
    jsr.w AveragePartnerStat
    ldy.w #$0030
    lda (battleSubject),y
    sta.b battleWorkWord
    stz.b $8B
    lda.b battlePartyTotal
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    cmp.w #$0064
    bcs ScoreCombinationAt6A
    lda.w #$0000
    bra ScoreCombinationAt6E
ScoreCombinationAt6A:
    sec
    sbc.w #$0064
ScoreCombinationAt6E:
    jsr.w ShiftBattleRightThree
    sep #$20
    clc
    adc.w wBattleSideSpeed
    cmp.b #$03
    bcs ScoreCombinationAt7D
    lda.b #$03
ScoreCombinationAt7D:
    sta.b battleWorkA
    lda.b #$00
    xba
    lda.b battlePartySize
    tax
    lda.b battleWorkA
    sta.w wBattleInitiative,x
ScoreCombinationAt8A:
    rts
ScoreCombinationEnd:
.ENDS

; Type two returns the maximum score.
.BANK 2 SLOT 0
.ORG $4802
.SECTION "CheckItemOrderScore" FORCE
CheckItemOrderScore:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    bne CheckItemOrderScoreAt0D
    lda.b #$FF
    bra CheckItemOrderScoreAt0F
CheckItemOrderScoreAt0D:
    lda.b #$00
CheckItemOrderScoreAt0F:
    rts
CheckItemOrderScoreEnd:
.ENDS

; Type five returns one.
.BANK 2 SLOT 0
.ORG $4812
.SECTION "CheckLateOrderScore" FORCE
CheckLateOrderScore:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$05
    bne CheckLateOrderScoreAt0D
    lda.b #$01
    bra CheckLateOrderScoreAt0F
CheckLateOrderScoreAt0D:
    lda.b #$00
CheckLateOrderScoreAt0F:
    rts
CheckLateOrderScoreEnd:
.ENDS

; Use a strategy-dependent early or late score for ordinary targets.
.BANK 2 SLOT 0
.ORG $4822
.SECTION "ScoreCombinationStrategy" FORCE
ScoreCombinationStrategy:
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$7F
    cmp.b #$0C
    bcs ScoreCombinationStrategyAt23
    lda.b battleStrategy
    cmp.b #$02
    bne ScoreCombinationStrategyAt1B
    lda.b feTextFlags
    bit.b #$40
    beq ScoreCombinationStrategyAt1F
    lda.b #$FE
    bra ScoreCombinationStrategyAt25
ScoreCombinationStrategyAt1B:
    cmp.b #$03
    bne ScoreCombinationStrategyAt23
ScoreCombinationStrategyAt1F:
    lda.b #$03
    bra ScoreCombinationStrategyAt25
ScoreCombinationStrategyAt23:
    lda.b #$00
ScoreCombinationStrategyAt25:
    rts
ScoreCombinationStrategyEnd:
.ENDS

; Strategy four uses the maximum party score plus one capped at FF.
.BANK 2 SLOT 0
.ORG $4848
.SECTION "ScoreAheadOfParty" FORCE
ScoreAheadOfParty:
    lda.b battleStrategy
    cmp.b #$04
    bne ScoreAheadOfPartyAt27
    stz.b battleWorkA
    ldx.w #$0000
    lda.b battlePartySize
ScoreAheadOfPartyLoop0D:
    pha
    lda.w wBattleInitiative,x
    cmp.b battleWorkA
    beq ScoreAheadOfPartyAt19
    bcc ScoreAheadOfPartyAt19
    sta.b battleWorkA
ScoreAheadOfPartyAt19:
    inx
    pla
    dec a
    bne ScoreAheadOfPartyLoop0D
    lda.b battleWorkA
    cmp.b #$FF
    beq ScoreAheadOfPartyAt29
    inc a
    bra ScoreAheadOfPartyAt29
ScoreAheadOfPartyAt27:
    lda.b #$00
ScoreAheadOfPartyAt29:
    rts
ScoreAheadOfPartyEnd:
.ENDS

; Handle physical participants, assigning FF to unarmed moves
; and selecting equipment for other attacks.
.BANK 2 SLOT 0
.ORG $4872
.SECTION "FillCombinationWeapons" FORCE
FillCombinationWeapons:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    beq FillCombinationWeaponsAt82
    cmp.b #$05
    beq FillCombinationWeaponsAt82
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$20
    bcc FillCombinationWeaponsAt85
    cmp.b #$2B
    beq FillCombinationWeaponsAt85
    cmp.b #$50
    bcs FillCombinationWeaponsAt82
    stz.b battleWorkA
    ldx.w #$0000
    ldy.w #$0000
FillCombinationWeaponsLoop26:
    phx
    phy
    lda.w wCommanderParticipants,x
    cmp.b #$FF
    beq FillCombinationWeaponsAt76
    ora.b #$00
    sta (battleCommand),y
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    ldx.b battleCommand
    phx
    jsr.w LocateIndividualCommand
    ldx.b battleCommand
    stx.b battleSlot
    plx
    stx.b battleCommand
    ldy.w #$0005
    lda [battleAlternate],y
    bit.b #$40
    beq FillCombinationWeaponsAt73
    lda.b battleWorkA
    rep #$20
    and.w #$00FF
    clc
    adc.w #$000A
    tay
    sep #$20
    lda.b #$FF
    sta (battleCommand),y
    ldx.b battleCommand
    phx
    ldx.b battleSlot
    stx.b battleCommand
    lda.b #$04
    sta.b commanderPage
    jsr.w RememberAutomaticPage
    plx
    stx.b battleCommand
    bra FillCombinationWeaponsAt76
FillCombinationWeaponsAt73:
    jsr.w SelectStrongestOrderWeapon
FillCombinationWeaponsAt76:
    ply
    plx
    inx
    iny
    inc.b battleWorkA
    lda.b battleWorkA
    cmp.b battlePartySize
    bne FillCombinationWeaponsLoop26
FillCombinationWeaponsAt82:
    jsr.w CopyOrderParticipants
FillCombinationWeaponsAt85:
    rts
FillCombinationWeaponsEnd:
.ENDS

; Filter by class mask and keep a strictly higher single-hit estimate.
.BANK 2 SLOT 0
.ORG $48F8
.SECTION "SelectStrongestOrderWeapon" FORCE
SelectStrongestOrderWeapon:
    lda.b battleWorkA
    pha
    rep #$20
    and.w #$00FF
    clc
    adc.w #$000A
    tay
    sty.b battleResult
    sep #$20
    ldy.w #$0006
    lda [battleAlternate],y
    sta.b battleWorkA
    stz.b battleDefense
    stz.b battleDamage
    stz.b $EA
    lda.b #$00
    sta.b commanderPage
    ldy.w #$0047
SelectStrongestOrderWeaponLoop25:
    phy
    lda (battleActor),y
    cmp.b #$FF
    beq SelectStrongestOrderWeaponAt92
    sta.b battleWeapon
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.b #$00
    xba
    lda.l $FE0000,x
    and.b #$F8
    jsr.w ShiftBattleRightThree
    sta.b battleRandomLow
    tax
    lda.l $FE392B,x
    bit.b battleWorkA
    beq SelectStrongestOrderWeaponAt92
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    lda.l romWeaponActions,x
    sta.b battleActionID
    ldx.b battleResult
    phx
    ldx.b battleSlot
    phx
    lda.b battleWorkA
    pha
    jsr.w EstimatePanelPower
    pla
    sta.b battleWorkA
    plx
    stx.b battleSlot
    plx
    stx.b battleResult
    ldx.b battleBasePower
    cpx.b battleDamage
    beq SelectStrongestOrderWeaponAt92
    bcc SelectStrongestOrderWeaponAt92
    stx.b battleDamage
    ldy.b battleResult
    lda.b battleWeapon
    sta (battleCommand),y
    ldx.b battleCommand
    phx
    ldx.b battleSlot
    stx.b battleCommand
    jsr.w RememberAutomaticPage
    plx
    stx.b battleCommand
SelectStrongestOrderWeaponAt92:
    inc.b commanderPage
    ply
    iny
    cpy.w #$004B
    bne SelectStrongestOrderWeaponLoop25
    pla
    sta.b battleWorkA
    rts
SelectStrongestOrderWeaponEnd:
.ENDS

; Copy all five participant bytes including FF holes.
.BANK 2 SLOT 0
.ORG $4997
.SECTION "CopyOrderParticipants" FORCE
CopyOrderParticipants:
    ldx.w #$0000
    ldy.w #$0000
CopyOrderParticipantsLoop06:
    lda.w wCommanderParticipants,x
    sta (battleCommand),y
    inx
    iny
    cpx.w #$0005
    bne CopyOrderParticipantsLoop06
    rts
CopyOrderParticipantsEnd:
.ENDS

; Walk command, bounds and actor arrays. Each per-slot order byte
; can force defense, a preset command or an automatic selection.
.BANK 2 SLOT 0
.ORG $49AA
.SECTION "IssuePartyOrders" FORCE
IssuePartyOrders:
    ldx.b battleCommand
    phx
    ldx.b battleAlternate
    phx
    lda.b battleAlternateBank
    pha
    ldx.w #$153D
    stx.b battleCommand
    ldx.w #$164B
    stx.b battleResult
    ldx.w #$2280
    stx.b battleActor
    lda.b battleActionBits
    bit.b #$02
    beq IssuePartyOrdersAt25
    lda.b commanderFormation
    sta.b battleActionID
    jsr.w LocateBattleCombination
IssuePartyOrdersAt25:
    stz.b battleInputIndex
IssuePartyOrdersLoop27:
    ldy.w #$0000
    lda.b battleInputIndex
    ora.b #$00
    sta (battleCommand),y
    jsr.w KeepScenarioOrder
    bne IssuePartyOrdersAt6C
    jsl.l TestBattleActorState
    bne IssuePartyOrdersAt5C
    jsr.w TryPresetMemberCommand
    bne IssuePartyOrdersAt6C
    lda [battleAlternate]
    cmp.b #$02
    beq IssuePartyOrdersAt53
    jsr.w SelectOrderBySpecialty
    bne IssuePartyOrdersAt53
    jsr.w ChooseOrderTarget
    jsr.w SetOrderAuxiliary
    bra IssuePartyOrdersAt6C
IssuePartyOrdersAt53:
    ldy.w #$0005
    lda.b #$0C
    sta (battleCommand),y
    bra IssuePartyOrdersAt6C
IssuePartyOrdersAt5C:
    ldy.w #$0005
    lda.b #$0D
    sta (battleCommand),y
    ldy.w #$0005
    lda (battleActor),y
    ora.b #$01
    sta (battleActor),y
IssuePartyOrdersAt6C:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    lda.b battleResult
    clc
    adc.w #$0009
    sta.b battleResult
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    inc.b battleAlternate
    sep #$20
    inc.b battleInputIndex
    lda.b battleInputIndex
    cmp.b battlePartySize
    bne IssuePartyOrdersLoop27
    pla
    sta.b battleAlternateBank
    plx
    stx.b battleAlternate
    plx
    stx.b battleCommand
    rts
IssuePartyOrdersEnd:
.ENDS

; Return FF for members outside the active scripted group in mode 12.
.BANK 2 SLOT 0
.ORG $4A46
.SECTION "KeepScenarioOrder" FORCE
KeepScenarioOrder:
    lda.w wBattleMode
    cmp.b #$12
    bne KeepScenarioOrderAt32
    lda.b battleOrderFlags
    bit.b #$02
    beq KeepScenarioOrderAt32
    lda.b feVideoFlags
    bit.b #$08
    bne KeepScenarioOrderAt32
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battleWorkA
    ldx.w #$0000
KeepScenarioOrderLoop1D:
    lda.w wCommanderParticipants,x
    cmp.b #$FF
    beq KeepScenarioOrderAt28
    cmp.b battleWorkA
    beq KeepScenarioOrderAt32
KeepScenarioOrderAt28:
    inx
    cpx.w #$0005
    bne KeepScenarioOrderLoop1D
    lda.b #$FF
    bra KeepScenarioOrderAt34
KeepScenarioOrderAt32:
    lda.b #$00
KeepScenarioOrderAt34:
    rts
KeepScenarioOrderEnd:
.ENDS

; Dispatch on actor byte 7B copied from the character template.
.BANK 2 SLOT 0
.ORG $4A7B
.SECTION "SelectOrderBySpecialty" FORCE
SelectOrderBySpecialty:
    sta.b battleWorkA
    jsl.l ClearBattleCandidates
    ldy.w #$007B
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jmp (BattleSpecialtyOrders,x)
SelectOrderBySpecialtyEnd:
.ENDS

; Prefer a scored action under strategy six. Otherwise try the first weapon
; and fall back to unarmed for excluded groups.
.BANK 2 SLOT 0
.ORG $4AA4
.SECTION "ChooseWeaponOrder" FORCE
ChooseWeaponOrder:
    lda.b battleStrategy
    cmp.b #$06
    bcc ChooseWeaponOrderAt0B
    jsr.w TryWeaponTechnique
    beq ChooseWeaponOrderAt53
ChooseWeaponOrderAt0B:
    ldy.w #$0047
    lda (battleActor),y
    cmp.b #$FF
    beq ChooseWeaponOrderAt3F
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$F8
    cmp.b #$48
    beq ChooseWeaponOrderAt3F
    cmp.b #$50
    beq ChooseWeaponOrderAt3F
    cmp.b #$58
    beq ChooseWeaponOrderAt3F
    cmp.b #$68
    beq ChooseWeaponOrderAt3F
    cmp.b #$C0
    beq ChooseWeaponOrderAt3F
    ldy.w #$0047
    lda (battleActor),y
    bra ChooseWeaponOrderAt41
ChooseWeaponOrderAt3F:
    lda.b #$FF
ChooseWeaponOrderAt41:
    ldy.w #$000A
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$00
    sta (battleCommand),y
    jsr.w DeriveWeaponCommand
    jsr.w TestActionReach
ChooseWeaponOrderAt53:
    lda.b #$00
    sta.b commanderPage
    jsr.w RememberAutomaticPage
    lda.b #$00
    rts
ChooseWeaponOrderEnd:
.ENDS

; Locate the weapon list or supply the generic technique group.
.BANK 2 SLOT 0
.ORG $4B01
.SECTION "TryWeaponTechnique" FORCE
TryWeaponTechnique:
    ldy.w #$0047
    lda (battleActor),y
    cmp.b #$FF
    beq TryWeaponTechniqueAt17
    sta.b battleItemId
    jsr.w LocateWeaponTechniques
    bne TryWeaponTechniqueAt17
    ldy.w #$0047
    lda (battleActor),y
    bra TryWeaponTechniqueAt2B
TryWeaponTechniqueAt17:
    lda.l romArtCategories+$1
    sta.b battleWorkWord
    stz.b $8B
    ldx.w #$0002
    stx.b battleFirstChoice
    ldx.w #$FFFF
    stx.b battleSecondChoice
    lda.b #$FF
TryWeaponTechniqueAt2B:
    ldy.w #$000A
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$00
    sta (battleCommand),y
    lda.b battleStrategy
    cmp.b #$06
    bne TryWeaponTechniqueAt42
    jsr.w CollectAutoTechniques
    bra TryWeaponTechniqueAt42
TryWeaponTechniqueAt42:
    rts
TryWeaponTechniqueEnd:
.ENDS

; Score usable learned techniques and two possible weapon actions.
.BANK 2 SLOT 0
.ORG $4B44
.SECTION "CollectAutoTechniques" FORCE
CollectAutoTechniques:
    stz.w wBattleChoiceCount
    ldy.w #$0037
CollectAutoTechniquesLoop06:
    phy
    lda (battleActor),y
    cmp.b #$FF
    beq CollectAutoTechniquesAt3E
    ldy.w #$0008
    sta (battleCommand),y
    jsl.l FilterBattleCandidate
    bne CollectAutoTechniquesAt3E
    jsr.w CanUseAutoAction
    bne CollectAutoTechniquesAt3E
    lda.w wBattleChoiceCount
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    ldy.w #$0008
    lda (battleCommand),y
    sta.w wBattleChoiceScores,x
    ldy.w #$000D
    lda [battleData],y
    and.b #$1F
    sta.w $0A5A,x
    inc.w wBattleChoiceCount
CollectAutoTechniquesAt3E:
    ply
    iny
    cpy.w #$003F
    bne CollectAutoTechniquesLoop06
    jsr.w AddAutoWeaponActions
    lda.w wBattleChoiceCount
    beq CollectAutoTechniquesAt64
    cmp.b #$01
    bne CollectAutoTechniquesAt59
    lda.w wBattleChoiceScores
    sta.w wBattleChoices
    bra CollectAutoTechniquesAt5D
CollectAutoTechniquesAt59:
    jsl.l SortBattleCandidates
CollectAutoTechniquesAt5D:
    jsr.w PickScoredAction
    lda.b #$00
    bra CollectAutoTechniquesAt66
CollectAutoTechniquesAt64:
    lda.b #$FF
CollectAutoTechniquesAt66:
    rts
CollectAutoTechniquesEnd:
.ENDS

; Only equipped IDs 08..4F with learned actions can add candidates.
.BANK 2 SLOT 0
.ORG $4BAB
.SECTION "AddAutoWeaponActions" FORCE
AddAutoWeaponActions:
    ldy.w #$0047
    lda (battleActor),y
    cmp.b #$08
    bcc AddAutoWeaponActionsAt64
    cmp.b #$50
    bcs AddAutoWeaponActionsAt64
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.b #$02
AddAutoWeaponActionsLoop19:
    pha
    phx
    lda.l $FE0002,x
    cmp.b #$FF
    beq AddAutoWeaponActionsAt5E
    ldy.w #$0008
    sta (battleCommand),y
    sta.b battleRandomLow
    ldx.w #$F50A
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w TestBattleBit
    beq AddAutoWeaponActionsAt5E
    jsr.w CanUseAutoAction
    bne AddAutoWeaponActionsAt5E
    lda.w wBattleChoiceCount
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    ldy.w #$000D
    lda [battleData],y
    and.b #$1F
    sta.w $0A5A,x
    ldy.w #$0008
    lda (battleCommand),y
    sta.w wBattleChoiceScores,x
    inc.w wBattleChoiceCount
AddAutoWeaponActionsAt5E:
    plx
    inx
    pla
    dec a
    bne AddAutoWeaponActionsLoop19
AddAutoWeaponActionsAt64:
    rts
AddAutoWeaponActionsEnd:
.ENDS

; Try the scored list first under strategy six, then a school default.
.BANK 2 SLOT 0
.ORG $4C10
.SECTION "ChooseSpellOrder" FORCE
ChooseSpellOrder:
    lda.b battleStrategy
    cmp.b #$06
    bne ChooseSpellOrderAt0B
    jsr.w CollectAutoSpells
    beq ChooseSpellOrderAt49
ChooseSpellOrderAt0B:
    lda.b battleWorkA
    cmp.b #$00
    beq ChooseSpellOrderAt47
    ldy.w #$0008
    lda.b #$FF
    sta (battleCommand),y
    lda.b #$00
    xba
    ldy.w #$007B
    lda (battleActor),y
    cmp.b #$07
    beq ChooseSpellOrderAt42
    sec
    sbc.b #$01
    tax
    lda.l PreferredSchools,x
    sta.b battleWorkB
    ldy.w #$0058
    lda (battleActor),y
    beq ChooseSpellOrderAt47
    bit.b battleWorkB
    beq ChooseSpellOrderAt42
    ldy.w #$0008
    lda.l romSpellOrders,x
    sta (battleCommand),y
ChooseSpellOrderAt42:
    jsr.w ChooseSchoolDefault
    bra ChooseSpellOrderAt49
ChooseSpellOrderAt47:
    lda.b #$FF
ChooseSpellOrderAt49:
    rts
ChooseSpellOrderEnd:
.ENDS

; Require a school before considering a spell instead of a weapon.
.BANK 2 SLOT 0
.ORG $4C60
.SECTION "ChooseHybridOrder" FORCE
ChooseHybridOrder:
    ldy.w #$0058
    lda (battleActor),y
    beq ChooseHybridOrderAt1D
    lda.b battleStrategy
    cmp.b #$06
    bne ChooseHybridOrderAt12
    jsr.w CompareHybridPools
    bra ChooseHybridOrderAt25
ChooseHybridOrderAt12:
    lda.b battleWorkA
    cmp.b #$00
    beq ChooseHybridOrderAt1D
    jsr.w RollBattleBit
    bne ChooseHybridOrderAt22
ChooseHybridOrderAt1D:
    jsr.w ChooseWeaponOrder
    bra ChooseHybridOrderAt25
ChooseHybridOrderAt22:
    jsr.w ChooseSchoolDefault
ChooseHybridOrderAt25:
    rts
ChooseHybridOrderEnd:
.ENDS

; Compare WP and JP on one path, otherwise use a second random test.
.BANK 2 SLOT 0
.ORG $4C86
.SECTION "CompareHybridPools" FORCE
CompareHybridPools:
    jsr.w RollBattleBit
    bne CompareHybridPoolsAt19
    ldy.w #$001A
    lda (battleActor),y
    sta.b battleWorkA
    ldy.w #$001C
    lda (battleActor),y
    cmp.b battleWorkA
    beq CompareHybridPoolsAt1E
    bcc CompareHybridPoolsAt1E
    bra CompareHybridPoolsAt23
CompareHybridPoolsAt19:
    jsr.w RollBattleBit
    bne CompareHybridPoolsAt23
CompareHybridPoolsAt1E:
    jsr.w ChooseWeaponOrder
    bra CompareHybridPoolsAt26
CompareHybridPoolsAt23:
    jsr.w ChooseSpellOrder
CompareHybridPoolsAt26:
    rts
CompareHybridPoolsEnd:
.ENDS

; Randomly select physical or one of the spells at offsets 40..42.
.BANK 2 SLOT 0
.ORG $4CAD
.SECTION "ChooseSpecialOrder" FORCE
ChooseSpecialOrder:
    jsr.w RollBattleBit
    bne ChooseSpecialOrderAt0A
    jsr.w ChooseWeaponOrder
    bra ChooseSpecialOrderAt40
ChooseSpecialOrderAt0A:
    stz.b battleRandomLow
    lda.b #$02
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    clc
    adc.b #$40
    tay
    lda (battleActor),y
    cmp.b #$FF
    beq ChooseSpecialOrderAt3E
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$01
    sta (battleCommand),y
    jsr.w TestMemberPoints
    bne ChooseSpecialOrderAt3E
    lda.b #$05
    sta.b commanderPage
    jsr.w RememberAutomaticPage
    lda.b #$00
    bra ChooseSpecialOrderAt40
ChooseSpecialOrderAt3E:
    lda.b #$FF
ChooseSpecialOrderAt40:
    rts
ChooseSpecialOrderEnd:
.ENDS

; Use the requested ID or select the first set school bit after filtering.
.BANK 2 SLOT 0
.ORG $4CEE
.SECTION "ChooseSchoolDefault" FORCE
ChooseSchoolDefault:
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$FF
    bne ChooseSchoolDefaultAt41
    ldy.w #$0058
    lda (battleActor),y
    sta.b battleWorkA
    sta.b battleRandomLow
    jsr.w CountBattleBits
    lda.b battleRandomHigh
    cmp.b #$01
    beq ChooseSchoolDefaultAt2E
    jsr.w RollBattleBit
    bne ChooseSchoolDefaultAt28
    lda.b battleWorkA
    and.b #$F0
    sta.b battleWorkA
    bra ChooseSchoolDefaultAt2E
ChooseSchoolDefaultAt28:
    lda.b battleWorkA
    and.b #$0C
    sta.b battleWorkA
ChooseSchoolDefaultAt2E:
    ldx.w #$0000
ChooseSchoolDefaultLoop31:
    asl.b battleWorkA
    bcs ChooseSchoolDefaultAt38
    inx
    bra ChooseSchoolDefaultLoop31
ChooseSchoolDefaultAt38:
    ldy.w #$0008
    lda.l romSpellOrders,x
    sta (battleCommand),y
ChooseSchoolDefaultAt41:
    ldy.w #$0007
    lda.b #$01
    sta (battleCommand),y
    jsr.w TestMemberPoints
    bne ChooseSchoolDefaultAt5B
    jsr.w EncodeSpellSchool
    lda.b #$05
    sta.b commanderPage
    jsr.w RememberAutomaticPage
    lda.b #$00
    bra ChooseSchoolDefaultAt5D
ChooseSchoolDefaultAt5B:
    lda.b #$FF
ChooseSchoolDefaultAt5D:
    rts
ChooseSchoolDefaultEnd:
.ENDS

; Score the eight equipped spell positions and remember page five.
.BANK 2 SLOT 0
.ORG $4D4C
.SECTION "CollectAutoSpells" FORCE
CollectAutoSpells:
    lda.b battleWorkA
    pha
    ldy.w #$0007
    lda.b #$01
    sta (battleCommand),y
    stz.w wBattleChoiceCount
    ldy.w #$003F
CollectAutoSpellsLoop10:
    phy
    lda (battleActor),y
    cmp.b #$FF
    beq CollectAutoSpellsAt42
    ldy.w #$0008
    sta (battleCommand),y
    jsr.w CanUseAutoAction
    bne CollectAutoSpellsAt42
    lda.w wBattleChoiceCount
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    ldy.w #$0008
    lda (battleCommand),y
    sta.w wBattleChoiceScores,x
    ldy.w #$000D
    lda [battleData],y
    and.b #$1F
    sta.w $0A5A,x
    inc.w wBattleChoiceCount
CollectAutoSpellsAt42:
    ply
    iny
    cpy.w #$0047
    bne CollectAutoSpellsLoop10
    lda.w wBattleChoiceCount
    beq CollectAutoSpellsAt72
    cmp.b #$01
    bne CollectAutoSpellsAt5A
    lda.w wBattleChoiceScores
    sta.w wBattleChoices
    bra CollectAutoSpellsAt5E
CollectAutoSpellsAt5A:
    jsl.l SortBattleCandidates
CollectAutoSpellsAt5E:
    jsr.w PickScoredAction
    jsr.w EncodeSpellSchool
    lda.b #$05
    sta.b commanderPage
    jsr.w RememberAutomaticPage
    pla
    sta.b battleWorkA
    lda.b #$00
    bra CollectAutoSpellsAt77
CollectAutoSpellsAt72:
    pla
    sta.b battleWorkA
    lda.b #$FF
CollectAutoSpellsAt77:
    rts
CollectAutoSpellsEnd:
.ENDS

; Check points, flag restrictions, enemy targeting and the effect bit mask.
.BANK 2 SLOT 0
.ORG $4DC4
.SECTION "CanUseAutoAction" FORCE
CanUseAutoAction:
    jsr.w TestMemberPoints
    bne CanUseAutoActionAt30
    ldy.w #$000D
    lda [battleData],y
    bit.b #$C0
    bne CanUseAutoActionAt30
    ldy.w #$0005
    lda [battleData],y
    bit.b #$04
    beq CanUseAutoActionAt30
    ldy.w #$000A
    lda [battleData],y
    sta.b battleRandomLow
    ldx.w #$4DF7
    stx.b battleBits
    lda.b #$C2
    sta.b battleBitsBank
    jsr.w TestBattleBit
    beq CanUseAutoActionAt30
    lda.b #$00
    bra CanUseAutoActionAt32
CanUseAutoActionAt30:
    lda.b #$FF
CanUseAutoActionAt32:
    rts
CanUseAutoActionEnd:
.ENDS

; Visit candidates in score order until a roll accepts one or the list ends.
.BANK 2 SLOT 0
.ORG $4DFE
.SECTION "PickScoredAction" FORCE
PickScoredAction:
    ldx.w #$0000
    lda.w wBattleChoiceCount
PickScoredActionLoop06:
    pha
    phx
    ldy.w #$0008
    lda.w wBattleChoices,x
    sta (battleCommand),y
    jsr.w RollBattleBit
    bne PickScoredActionAt19
    plx
    pla
    bra PickScoredActionAt1F
PickScoredActionAt19:
    plx
    inx
    pla
    dec a
    bne PickScoredActionLoop06
PickScoredActionAt1F:
    rts
PickScoredActionEnd:
.ENDS

; Strategy zero tries the preferred enemy before default navigation.
; Otherwise use the common retargeting logic and scenario override.
.BANK 2 SLOT 0
.ORG $4E1E
.SECTION "ChooseOrderTarget" FORCE
ChooseOrderTarget:
    ldx.b battleActor
    phx
    jsr.w LocateBattleAction
    ldy.w #$0005
    lda [battleData],y
    bit.b #$04
    beq ChooseOrderTargetAt41
    lda.b battleStrategy
    cmp.b #$00
    bne ChooseOrderTargetAt41
    lda.w wBattlePreferredTarget
    cmp.b #$FF
    beq ChooseOrderTargetAt3C
    and.b #$7F
    cmp.b battleEnemyCount
    bcs ChooseOrderTargetAt3C
    ora.b #$80
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$80
    bne ChooseOrderTargetAt3C
    ldy.w #$0005
    lda.w wBattlePreferredTarget
    sta (battleCommand),y
    bra ChooseOrderTargetAt4B
ChooseOrderTargetAt3C:
    jsr.w StartEnemyCursor
    bra ChooseOrderTargetAt4B
ChooseOrderTargetAt41:
    jsl.l SetEnemyCommandSide
    jsr.w RetargetCommand
    jsr.w RedirectScenarioTarget
ChooseOrderTargetAt4B:
    plx
    stx.b battleActor
    rts
ChooseOrderTargetEnd:
.ENDS

; In mode 0A choose enemy one with probability one eighth, else zero.
.BANK 2 SLOT 0
.ORG $4E6D
.SECTION "RedirectScenarioTarget" FORCE
RedirectScenarioTarget:
    lda.w wBattleMode
    cmp.b #$0A
    bne RedirectScenarioTargetAt28
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    beq RedirectScenarioTargetAt28
    stz.b battleRandomLow
    lda.b #$07
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    bne RedirectScenarioTargetAt21
    lda.b #$81
    bra RedirectScenarioTargetAt23
RedirectScenarioTargetAt21:
    lda.b #$80
RedirectScenarioTargetAt23:
    ldy.w #$0005
    sta (battleCommand),y
RedirectScenarioTargetAt28:
    rts
RedirectScenarioTargetEnd:
.ENDS

; Strategy five stores 28 at command byte nine.
.BANK 2 SLOT 0
.ORG $4E96
.SECTION "SetOrderAuxiliary" FORCE
SetOrderAuxiliary:
    lda.b battleStrategy
    cmp.b #$05
    bne SetOrderAuxiliaryAt0D
    ldy.w #$0009
    lda.b #$28
    sta (battleCommand),y
SetOrderAuxiliaryAt0D:
    rts
SetOrderAuxiliaryEnd:
.ENDS

; Initialize member cues, then override valid combination participants.
.BANK 2 SLOT 0
.ORG $4EA4
.SECTION "SendOrderCues" FORCE
SendOrderCues:
    lda.w wBattleMode
    cmp.b #$12
    bne SendOrderCuesAt17
    lda.b battleOrderFlags
    bit.b #$02
    beq SendOrderCuesAt17
    lda.b feVideoFlags
    bit.b #$08
    beq SendOrderCuesAt85
    and.b #$F7
    sta.b feVideoFlags
SendOrderCuesAt17:
    jsl.l ClearBattlePacket
    jsr.w BuildOrderCues
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    beq SendOrderCuesAt7C
    cmp.b #$05
    beq SendOrderCuesAt7C
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$20
    bcc SendOrderCuesAt7C
    cmp.b #$2B
    beq SendOrderCuesAt7C
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$03
    bne SendOrderCuesAt45
    lda.b #$01
    bra SendOrderCuesAt47
SendOrderCuesAt45:
    lda.b #$02
SendOrderCuesAt47:
    sta.b battleWorkA
    ldy.w #$0000
SendOrderCuesLoop4C:
    phy
    lda (battleCommand),y
    cmp.b #$FF
    beq SendOrderCuesAt75
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    jsr.w TestParticipantAvailability
    bne SendOrderCuesAt75
    lda.b #$00
    xba
    lda.b battleCommandSide
    tax
    ldy.w #$000A
    lda (battleActor),y
    bit.b #$80
    beq SendOrderCuesAt70
    lda.b #$03
    bra SendOrderCuesAt72
SendOrderCuesAt70:
    lda.b battleWorkA
SendOrderCuesAt72:
    sta.w wBattlePacketEffect,x
SendOrderCuesAt75:
    ply
    iny
    cpy.w #$0005
    bne SendOrderCuesLoop4C
SendOrderCuesAt7C:
    lda.b #$08
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
SendOrderCuesAt85:
    rts
SendOrderCuesEnd:
.ENDS

; Walk one entry per party member, preserving the commander slot.
.BANK 2 SLOT 0
.ORG $4F2A
.SECTION "BuildOrderCues" FORCE
BuildOrderCues:
    ldx.b battleCommand
    phx
    stx.b battleSlot
    ldx.w #$153D
    stx.b battleCommand
    ldx.w #$2280
    stx.b battleActor
    ldx.w #$0000
    lda.b battlePartySize
BuildOrderCuesLoop14:
    pha
    phx
    ldy.w #$0000
    lda (battleCommand),y
    sta.w wBattlePacketActor,x
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$80
    bne BuildOrderCuesAt30
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$C0
    beq BuildOrderCuesAt34
BuildOrderCuesAt30:
    lda.b #$FF
    bra BuildOrderCuesAt6E
BuildOrderCuesAt34:
    jsl.l TestBattleCritical
    beq BuildOrderCuesAt3E
    lda.b #$04
    bra BuildOrderCuesAt6E
BuildOrderCuesAt3E:
    jsr.w DefendOutsideCombination
    ldy.w #$000A
    lda (battleActor),y
    bit.b #$80
    bne BuildOrderCuesAt53
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$0C
    bne BuildOrderCuesAt57
BuildOrderCuesAt53:
    lda.b #$03
    bra BuildOrderCuesAt6E
BuildOrderCuesAt57:
    cmp.b #$0D
    bne BuildOrderCuesAt5F
    lda.b #$FF
    bra BuildOrderCuesAt6E
BuildOrderCuesAt5F:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$00
    bne BuildOrderCuesAt6C
    lda.b #$01
    bra BuildOrderCuesAt6E
BuildOrderCuesAt6C:
    lda.b #$02
BuildOrderCuesAt6E:
    plx
    sta.w wBattlePacketEffect,x
    inx
    inc.w wBattlePacketCount
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne BuildOrderCuesLoop14
    plx
    stx.b battleCommand
    rts
BuildOrderCuesEnd:
.ENDS

; Under strategy one, nonparticipants receive target 0C.
.BANK 2 SLOT 0
.ORG $4FBC
.SECTION "DefendOutsideCombination" FORCE
DefendOutsideCombination:
    lda.b battleOrderFlags
    ora.b #$20
    sta.b battleOrderFlags
    lda.b battleStrategy
    cmp.b #$01
    bne DefendOutsideCombinationAt18
    jsr.w IsOrderParticipant
    bne DefendOutsideCombinationAt18
    ldy.w #$0005
    lda.b #$0C
    sta (battleCommand),y
DefendOutsideCombinationAt18:
    lda.b battleOrderFlags
    and.b #$DF
    sta.b battleOrderFlags
    rts
DefendOutsideCombinationEnd:
.ENDS

; Search FE:3E4B by ID and test each candidate against learned bits,
; participants and the level roll. On success mark command byte six.
.BANK 2 SLOT 0
.ORG $4FDB
.SECTION "TryCombinationUpgrade" FORCE
TryCombinationUpgrade:
    ldx.w #$3E4B
    stx.b battleNamePtr
    lda.b #$FE
    sta.b feTextBank
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleWorkA
TryCombinationUpgradeLoop10:
    ldy.w #$0000
    lda [battleNamePtr],y
    cmp.b battleWorkA
    beq TryCombinationUpgradeAt30
    ldy.w #$0001
    lda [battleNamePtr],y
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.w #$0002
    adc.b battleNamePtr
    sta.b battleNamePtr
    sep #$20
    bra TryCombinationUpgradeLoop10
TryCombinationUpgradeAt30:
    ldy.w #$0001
    lda [battleNamePtr],y
    ldx.b battleNamePtr
    inx
    inx
    stx.b battleNamePtr
TryCombinationUpgradeLoop3B:
    pha
    ldy.w #$0000
    lda [battleNamePtr],y
    sta.b battleActionID
    jsr.w IsCombinationLearned
    bne TryCombinationUpgradeAt60
    jsr.w TryCombinationRoster
    bne TryCombinationUpgradeAt60
    ldy.w #$0001
    lda [battleNamePtr],y
    sta.b $43
    lda.w $2033
    sta.b $44
    stz.b $45
    jsr.w RollTechniqueDifficulty
    beq TryCombinationUpgradeAt6C
TryCombinationUpgradeAt60:
    ldx.b battleNamePtr
    inx
    inx
    stx.b battleNamePtr
    pla
    dec a
    bne TryCombinationUpgradeLoop3B
    bra TryCombinationUpgradeAt8B
TryCombinationUpgradeAt6C:
    pla
    ldy.w #$0006
    lda.b #$80
    sta (battleCommand),y
    ldy.w #$0008
    lda.b battleActionID
    sta (battleCommand),y
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$FF
    bne TryCombinationUpgradeAt8B
    jsl.l SetEnemyCommandSide
    jsr.w RetargetCommand
TryCombinationUpgradeAt8B:
    rts
TryCombinationUpgradeEnd:
.ENDS

; Temporarily replace the five participants. Restore the old roster on failure.
.BANK 2 SLOT 0
.ORG $5067
.SECTION "TryCombinationRoster" FORCE
TryCombinationRoster:
    ldx.b battleCommand
    phx
    ldx.b battleActor
    phx
    ldx.w #$0000
TryCombinationRosterLoop09:
    lda.w wCommanderParticipants,x
    sta.w wBattleSavedParticipants,x
    inx
    cpx.w #$0005
    bne TryCombinationRosterLoop09
    ldx.w #$0000
    lda.b #$FF
TryCombinationRosterLoop1A:
    sta.w wCommanderParticipants,x
    inx
    cpx.w #$0005
    bne TryCombinationRosterLoop1A
    jsr.w LocateBattleCombination
    jsr.w CollectCommandActors
    bne TryCombinationRosterAt3A
    jsr.w ValidateParticipants
    bne TryCombinationRosterAt3A
    plx
    stx.b battleActor
    plx
    stx.b battleCommand
    lda.b #$00
    bra TryCombinationRosterAt51
TryCombinationRosterAt3A:
    ldx.w #$0000
TryCombinationRosterLoop3D:
    lda.w wBattleSavedParticipants,x
    sta.w wCommanderParticipants,x
    inx
    cpx.w #$0005
    bne TryCombinationRosterLoop3D
    plx
    stx.b battleActor
    plx
    stx.b battleCommand
    lda.b #$FF
TryCombinationRosterAt51:
    rts
TryCombinationRosterEnd:
.ENDS

; Map ID minus 20 through FE:3F4B and test the bit at F52A.
.BANK 2 SLOT 0
.ORG $50B9
.SECTION "IsCombinationLearned" FORCE
IsCombinationLearned:
    lda.b #$00
    xba
    lda.b battleActionID
    sec
    sbc.b #$20
    tax
    lda.l $FE3F4B,x
    sta.b battleRandomLow
    ldx.w #$F52A
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w TestBattleBit
    rts
IsCombinationLearnedEnd:
.ENDS

; Set the same mapped bit after acquisition.
.BANK 2 SLOT 0
.ORG $50D5
.SECTION "LearnCombination" FORCE
LearnCombination:
    lda.b #$00
    xba
    lda.b battleActionID
    sec
    sbc.b #$20
    tax
    lda.l $FE3F4B,x
    sta.b battleRandomLow
    ldx.w #$F52A
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w SetBattleBit
    rts
LearnCombinationEnd:
.ENDS

; Copy equipment from bytes 0A..0E into each participant command.
.BANK 2 SLOT 0
.ORG $50F1
.SECTION "AssignPhysicalPartners" FORCE
AssignPhysicalPartners:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$03
    bne AssignPhysicalPartnersAt5C
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$20
    bcc AssignPhysicalPartnersAt5C
    cmp.b #$2B
    beq AssignPhysicalPartnersAt5C
    ldx.w #$000A
    ldy.w #$0000
AssignPhysicalPartnersLoop1C:
    phy
    phx
    lda (battleCommand),y
    cmp.b #$05
    beq AssignPhysicalPartnersAt53
    cmp.b #$FF
    beq AssignPhysicalPartnersAt53
    sta.b battleCommandSide
    sta.b battleBoundSlot
    txy
    ldx.b battleCommand
    phx
    lda (battleCommand),y
    pha
    jsr.w LocateIndividualCommand
    jsr.w LocateActorWork
    ldx.b battleBoundPtr
    stx.b battleResult
    pla
    ldy.w #$000A
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$00
    sta (battleCommand),y
    jsr.w DeriveWeaponCommand
    jsr.w TestActionReach
    plx
    stx.b battleCommand
AssignPhysicalPartnersAt53:
    plx
    inx
    ply
    iny
    cpy.w #$0005
    bne AssignPhysicalPartnersLoop1C
AssignPhysicalPartnersAt5C:
    rts
AssignPhysicalPartnersEnd:
.ENDS

; Dispatch two or three spell contributions by combination flags.
.BANK 2 SLOT 0
.ORG $514E
.SECTION "AssignSpellPartners" FORCE
AssignSpellPartners:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$04
    bne AssignSpellPartnersAt2C
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$50
    bcc AssignSpellPartnersAt2C
    ldy.w #$0007
    lda [battleAlternate],y
    bit.b #$02
    bne AssignSpellPartnersAt24
    bit.b #$01
    bne AssignSpellPartnersAt29
    jsr.w AssignThreePartnerSchools
    bra AssignSpellPartnersAt2C
AssignSpellPartnersAt24:
    jsr.w AssignBestPartnerSchools
    bra AssignSpellPartnersAt2C
AssignSpellPartnersAt29:
    jsr.w AssignTwoPartnerSchools
AssignSpellPartnersAt2C:
    rts
AssignSpellPartnersEnd:
.ENDS

; FE fills the packet school indices. Use each low seven bits.
.BANK 2 SLOT 0
.ORG $517B
.SECTION "AssignThreePartnerSchools" FORCE
AssignThreePartnerSchools:
    stz.b battlePartnerIndex
    ldx.w #$0000
AssignThreePartnerSchoolsLoop05:
    phx
    lda.w wCommanderParticipants,x
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    jsl.l SetBattleSchoolLevel
    plx
    lda.w wBattlePacketEquipment,x
    and.b #$7F
    sta.w wBattlePartnerSchool
    phx
    ldx.b battleCommand
    phx
    jsr.w LocateIndividualCommand
    jsr.w AssignSchoolCommand
    plx
    stx.b battleCommand
    inc.b battlePartnerIndex
    plx
    inx
    cpx.w #$0003
    bne AssignThreePartnerSchoolsLoop05
    rts
AssignThreePartnerSchoolsEnd:
.ENDS

; Select the strongest known school separately for three participants.
.BANK 2 SLOT 0
.ORG $51AD
.SECTION "AssignBestPartnerSchools" FORCE
AssignBestPartnerSchools:
    ldx.b battleCommand
    phx
    ldx.w #$0000
AssignBestPartnerSchoolsLoop06:
    phx
    lda.w wCommanderParticipants,x
    sta.b battleCommandSide
    jsr.w LocateIndividualCommand
    jsr.w LocateBattleActor
    jsr.w ChooseStrongestSchool
    plx
    inx
    cpx.w #$0003
    bne AssignBestPartnerSchoolsLoop06
    plx
    stx.b battleCommand
    rts
AssignBestPartnerSchoolsEnd:
.ENDS

; Keep the first strictly highest proficiency among six set bits.
.BANK 2 SLOT 0
.ORG $51CD
.SECTION "ChooseStrongestSchool" FORCE
ChooseStrongestSchool:
    ldy.w #$0058
    lda (battleActor),y
    sta.b battleWorkA
    stz.b battleProficiency
    ldx.w #$0000
    ldy.w #$002A
ChooseStrongestSchoolLoop0F:
    asl.b battleWorkA
    bcs ChooseStrongestSchoolAt25
ChooseStrongestSchoolLoop13:
    iny
    inx
    cpx.w #$0006
    bne ChooseStrongestSchoolLoop0F
    ldy.w #$0007
    lda.b #$01
    sta (battleCommand),y
    jsr.w EncodeSpellSchool
    rts
ChooseStrongestSchoolAt25:
    lda (battleActor),y
    cmp.b battleProficiency
    beq ChooseStrongestSchoolLoop13
    bcc ChooseStrongestSchoolLoop13
    phy
    sta.b battleProficiency
    ldy.w #$0008
    lda.l romSpellOrders,x
    sta (battleCommand),y
    ply
    bra ChooseStrongestSchoolLoop13
ChooseStrongestSchoolEnd:
.ENDS

; Read two packet school indices and give each actor a default spell.
.BANK 2 SLOT 0
.ORG $5209
.SECTION "AssignTwoPartnerSchools" FORCE
AssignTwoPartnerSchools:
    stz.b battlePartnerIndex
    ldx.w #$0000
AssignTwoPartnerSchoolsLoop05:
    phx
    lda.w wCommanderParticipants,x
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    jsl.l SetCombinedBattleLevel
    plx
    lda.w wBattlePacketEquipment,x
    and.b #$7F
    sta.w wBattlePartnerSchool
    phx
    ldx.b battleCommand
    phx
    jsr.w LocateIndividualCommand
    jsr.w AssignSchoolCommand
    plx
    stx.b battleCommand
    inc.b battlePartnerIndex
    plx
    inx
    cpx.w #$0002
    bne AssignTwoPartnerSchoolsLoop05
    rts
AssignTwoPartnerSchoolsEnd:
.ENDS

; Translate the school index through D7:E5B2 and set command type one.
.BANK 2 SLOT 0
.ORG $523B
.SECTION "AssignSchoolCommand" FORCE
AssignSchoolCommand:
    lda.b #$00
    xba
    lda.w wBattlePartnerSchool
    tax
    ldy.w #$0008
    lda.l romSpellOrders,x
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$01
    sta (battleCommand),y
    jsr.w EncodeSpellSchool
    rts
AssignSchoolCommandEnd:
.ENDS

; Decrement a positive stack count among 32 ID and quantity pairs.
.BANK 2 SLOT 0
.ORG $5256
.SECTION "ConsumeCommanderItem" FORCE
ConsumeCommanderItem:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    bne ConsumeCommanderItemAt2C
    ldy.w #$000A
    lda (battleCommand),y
    sta.b battleWorkA
    ldx.w #$0000
ConsumeCommanderItemLoop13:
    lda.w $F32A,x
    cmp.b battleWorkA
    beq ConsumeCommanderItemAt23
    inx
    inx
    cpx.w #$0040
    bne ConsumeCommanderItemLoop13
    bra ConsumeCommanderItemAt2C
ConsumeCommanderItemAt23:
    lda.w $F32B,x
    beq ConsumeCommanderItemAt2C
    dec a
    sta.w $F32B,x
ConsumeCommanderItemAt2C:
    rts
ConsumeCommanderItemEnd:
.ENDS

; Save the selected page and row zero in both cursor histories.
.BANK 2 SLOT 0
.ORG $5283
.SECTION "RememberAutomaticPage" FORCE
RememberAutomaticPage:
    ldy.w #$0000
    lda (battleCommand),y
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.b commanderPage
    sta.w wBattleActorOptions,x
    sta.w wBattleInputHistory,x
    stz.w wBattleActorRows,x
    stz.w wBattleRowHistory,x
    rts
RememberAutomaticPageEnd:
.ENDS

; A successful mode 12 special order adds one party turn.
.BANK 2 SLOT 0
.ORG $52A0
.SECTION "AppendScenarioTurn" FORCE
AppendScenarioTurn:
    lda.w wBattleMode
    cmp.b #$12
    bne AppendScenarioTurnAt1B
    lda.w wBattleFormation
    cmp.b #$00
    beq AppendScenarioTurnAt1B
    jsr.w AddScenarioOrder
    jsr.w ForceCommanderSpecial
    beq AppendScenarioTurnAt1B
    jsr.w ScoreCombination
    inc.b battlePlayerTurns
AppendScenarioTurnAt1B:
    rts
AppendScenarioTurnEnd:
.ENDS
