; Three long-call entries. The first runs a full encounter.
.BANK 2 SLOT 0
.ORG $0000
.SECTION "BattleServices" FORCE
BattleServices:
    jmp.w EnterBattle
BattlePanelService:
    jmp.w RunBattlePanel
StaffService:
    jmp.w RunStaffRoll
BattleServicesEnd:
.ENDS

; Save caller stack before switching to the combat context.
; Bit 7 of the request bypasses play.
.BANK 2 SLOT 0
.ORG $0009
.SECTION "EnterBattle" FORCE
EnterBattle:
    rep #$20
    tsc
    sta.l wBattleSavedSP
    sep #$20
    jsl.l EnterBattleBank
    jsl.l BlankBattleDisplay
    lda.w wBattleRequest
    bit.b #$80
    bne ReturnFromBattle
    lda.b #$FF
    sta.b battlePhase
    jsr.w InitializeEncounter
EnterBattleEnd:
.ENDS

; The six indirect calls are indexed by phase, not turn order.
; Recheck the exit bit after post-battle events.
.BANK 2 SLOT 0
.ORG $0028
.SECTION "DispatchBattlePhase" FORCE
DispatchBattlePhase:
    lda.b battlePhase
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jsr (BattlePhaseHandlers,x)
    lda.b battleFlags
    bit.b #$01
    beq DispatchBattlePhase
    jsr.w ResolveBattleAwards
    jsr.w FinishBattleMode
    lda.b battleFlags
    bit.b #$01
    beq DispatchBattlePhase
    jsr.w DispatchBattleResult
    jsl.l PublishBattleOutcome
DispatchBattlePhaseEnd:
.ENDS

; Release the busy byte before the long transfer back.
.BANK 2 SLOT 0
.ORG $004F
.SECTION "ReturnFromBattle" FORCE
ReturnFromBattle:
    lda.b #$00
    sta.w $1318
    jml.l LeaveBattleBank
ReturnFromBattleEnd:
.ENDS

; FE offsets indexed by the encounter byte.
.BANK 2 SLOT 0
.ORG $0727
.SECTION "LocateEncounter" FORCE
LocateEncounter:
    lda.w wBattleEncounter
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FE7F5B,x
    sta.b battleData
    sep #$20
    lda.b #$FE
    sta.b battleDataBank
    rts
LocateEncounterEnd:
.ENDS

; Phase 8. Low nibble selects one of sixteen C2 destinations.
.BANK 2 SLOT 0
.ORG $0837
.SECTION "DispatchBattleResult" FORCE
DispatchBattleResult:
    lda.b #$08
    sta.b battlePhase
    lda.b battleOutcome
    rep #$20
    and.w #$000F
    asl a
    tax
    sep #$20
    jmp (BattleResultHandlers,x)
DispatchBattleResultEnd:
.ENDS

; Modes 0B and 0C send a special message. Mode 12 skips
; the window test.
.BANK 2 SLOT 0
.ORG $0869
.SECTION "PresentVictory" FORCE
PresentVictory:
    lda.w wBattleMode
    cmp.b #$12
    beq FinishVictoryPresentation
    cmp.b #$0B
    bne TestVictoryModeC
    lda.b #$02
    bra SetVictoryMessage
TestVictoryModeC:
    cmp.b #$0C
    bne TestVictoryWindow
    inc.b battlePartySize
    lda.b #$0C
    sta.b battleFormation
    jsr.w RefreshGuestPositions
    dec.b battlePartySize
    lda.b #$04
SetVictoryMessage:
    sta.w $0F1B
    lda.b #$13
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    bra FinishVictoryPresentation
TestVictoryWindow:
    lda.b battleWindowFlags
    bit.b #$04
    bne FinishVictoryPresentation
    and.b #$FB
    sta.b battleWindowFlags
    jsl.l AwaitBattlePress
FinishVictoryPresentation:
    jsl.l FadeBattleOut
    rts
PresentVictoryEnd:
.ENDS

; Request message 0F only if FE returns nonzero.
.BANK 2 SLOT 0
.ORG $08AA
.SECTION "PresentResultOne" FORCE
PresentResultOne:
    lda.w wBattleMode
    cmp.b #$12
    bne CheckResultOneMessage
    jsl.l PlayScriptedBattleEnd
    bra EndResultOne
CheckResultOneMessage:
    lda.b #$0A
    sta.b $3F
    jsl.l RestoreBattleAudio
    jsl.l PlayScriptedBattleEnd
    beq WaitResultOne
    lda.b #$0F
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
WaitResultOne:
    jsl.l AwaitBattlePress
EndResultOne:
    jsl.l FadeBattleOut
    rts
PresentResultOneEnd:
.ENDS

; Request message 0E and the CE54 handler on nonzero.
.BANK 2 SLOT 0
.ORG $08D7
.SECTION "PresentDefeat" FORCE
PresentDefeat:
    lda.w wBattleMode
    cmp.b #$12
    bne CheckDefeatMessage
    jsl.l PlayScriptedBattleEnd
    bra FinishDefeat
CheckDefeatMessage:
    lda.b #$0A
    sta.w $093F
    jsl.l RestoreBattleAudio
    jsl.l PlayScriptedBattleEnd
    beq ShowDefeatWindow
    lda.b #$0E
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
ShowDefeatWindow:
    jsr.w ShowBattleCompletion
FinishDefeat:
    jsl.l FadeBattleOut
    rts
PresentDefeatEnd:
.ENDS

; Encounter flag bit zero bypasses message 09.
.BANK 2 SLOT 0
.ORG $0904
.SECTION "PresentEscape" FORCE
PresentEscape:
    rep #$20
    lda.b battleEncounterFlags
    bit.w #$0001
    sep #$20
    bne EndEscapePresentation
    jsl.l ClearBattlePacket
    lda.b #$08
    sta.b $52
    lda.b #$09
    sta.w wBattleMessage
    jsl.l AnimateStandingParty
EndEscapePresentation:
    jsl.l FadeBattleOut
    rts
PresentEscapeEnd:
.ENDS

; Result 4 converts to victory for mode 0F, otherwise escape.
.BANK 2 SLOT 0
.ORG $0925
.SECTION "NormalizeModeResult" FORCE
NormalizeModeResult:
    lda.w wBattleMode
    cmp.b #$0F
    bne NormalizeToEscape
    lda.b #$00
    sta.b battleOutcome
    lda.b #$02
    sta.b battleOutcomeSide
    bra FinishNormalizedResult
NormalizeToEscape:
    lda.b #$03
    sta.b battleOutcome
    lda.b #$00
    sta.b battleOutcomeSide
FinishNormalizedResult:
    jsl.l FadeBattleOut
    rts
NormalizeModeResultEnd:
.ENDS

; Build combat overlays. Bits 2/3 take the short path back
; without incrementing the encounter count.
.BANK 2 SLOT 0
.ORG $0978
.SECTION "InitializeEncounter" FORCE
InitializeEncounter:
    jsl.l ApplyDemoRoster
    jsl.l ResetBattleState
    jsl.l ResetPartyForBattle
    jsl.l NormalizeBattlePlacement
    jsl.l CountBattlePlacement
    jsl.l SetBattleFormationMode
    jsl.l ClampBattleProgress
    jsl.l ClampBattleMembers
    jsl.l ClearBattlePacket
    jsl.l ClearBattleWorkspace
    jsl.l PrepareBattleScroll
    lda.w wBattleRequest
    bit.b #$0C
    beq StartCountedBattle
    lda.b #$00
    sta.b battlePhase
    jsl.l ApplyBackdropOverride
    jsr.w AssembleBattleParty
    jsr.w ChooseBattleFormation
    jsl.l SetBattleFormationMode
    jsr.w FinishBattleMode
    jsl.l FadeBattleOut
    jml.l LeaveBattleBank
InitializeEncounterEnd:
.ENDS

; Saturate the count at FFFF and initialize phase zero.
.BANK 2 SLOT 0
.ORG $09C8
.SECTION "StartCountedBattle" FORCE
StartCountedBattle:
    ldx.w wBattleCount
    cpx.w #$FFFF
    beq BeginEncounterSetup
    inx
    stx.w wBattleCount
BeginEncounterSetup:
    jsr.w ReadEncounterHeader
    jsl.l CheckBattleWindowOption
    jsl.l ResolveBattleAdvantage
    jsl.l PrepareBattleMode12
    jsr.w AssembleBattleParty
    jsr.w AssembleEnemyGroup
    jsr.w PresentEncounter
    jsr.w ShowEncounterIntroduction
    lda.b #$00
    sta.b battlePhase
    rts
StartCountedBattleEnd:
.ENDS

; Scenario 18 bypasses the header. Otherwise consume six bytes
; including two optional FF overrides and a pair of nibbles.
; Keep a pointer to the payload for the mode-specific reader.
.BANK 2 SLOT 0
.ORG $09F4
.SECTION "ReadEncounterHeader" FORCE
ReadEncounterHeader:
    lda.w wBattleScenario
    cmp.b #$18
    bne ParseEncounterHeader
    lda.w wBattleEncounter
    sta.w $141B
    bra DoneEncounterHeader
ParseEncounterHeader:
    jsr.w LocateEncounter
    ldy.w #$0000
    lda [battleData],y
    sta.w wBattleMode
    ldy.w #$0005
    lda [battleData],y
    cmp.b #$FF
    beq ReadEncounterOverride
    sta.w wBattleBackdrop
ReadEncounterOverride:
    ldy.w #$0001
    lda [battleData],y
    cmp.b #$FF
    beq ReadEncounterNibbles
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex8
    clc
    adc.w #$915B
    sta.w $1438
    sep #$20
ReadEncounterNibbles:
    ldy.w #$0002
    lda [battleData],y
    pha
    and.b #$0F
    sta.w $1422
    pla
    jsr.w ShiftBattleRightFour
    sta.w $1423
    rep #$20
    ldy.w #$0003
    lda [battleData],y
    sta.b battleEncounterFlags
    lda.b battleData
    clc
    adc.w #$0006
    sta.b battleData
    sta.w $1436
    sep #$20
    lda.w wBattleMode
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jmp (EncounterParameterHandlers,x)
DoneEncounterHeader:
    rts
ReadEncounterHeaderEnd:
.ENDS

; Message 1A requests immediate exit with escape code 3.
.BANK 2 SLOT 0
.ORG $0B98
.SECTION "PresentEncounter" FORCE
PresentEncounter:
    jsl.l SaveAndInstallFeHandlers
    jsl.l RequestBattleAudio
    jsr.w SendEncounterOpening
    lda.w wBattleMessage
    cmp.b #$1A
    bne ShowEncounterMessage
    lda.b battleFlags
    ora.b #$01
    sta.b battleFlags
    lda.b #$03
    sta.b battleOutcome
    lda.b #$00
    sta.b battleOutcomeSide
    jsl.l AwaitBattlePress
    bra DoneEncounterIntro
ShowEncounterMessage:
    lda.b #$16
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l ResetBattleMarkers
    jsr.w ComparePartyInitiative
DoneEncounterIntro:
    rts
PresentEncounterEnd:
.ENDS

; Compare average actor byte 20 with the encounter threshold.
; FF leaves the previous advantage intact.
.BANK 2 SLOT 0
.ORG $0BCF
.SECTION "ComparePartyInitiative" FORCE
ComparePartyInitiative:
    lda.w wBattlePriorityTest
    cmp.b #$FF
    beq CheckFixedAdvantage
    ldx.w #$2280
    stx.b battleActor
    stz.b battleDividend
    stz.b battleDividend+$1
    lda.b battlePartySize
SumPartyInitiative:
    pha
    ldy.w #$0020
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    clc
    adc.b battleDividend
    sta.b battleDividend
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne SumPartyInitiative
    lda.b battlePartySize
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    lda.b battleDivisor
    cmp.w wBattlePriorityTest
    bcc EnemyAdvantage
    lda.b #$01
    sta.b battleAdvantage
    lda.b #$2C
    bra ShowAdvantageNotice
EnemyAdvantage:
    lda.b #$02
    sta.b battleAdvantage
    lda.b #$2D
    bra ShowAdvantageNotice
CheckFixedAdvantage:
    lda.b battleFlags
    bit.b #$80
    beq CheckPlayerAdvantage
    lda.b #$16
    bra ShowAdvantageNotice
CheckPlayerAdvantage:
    lda.b battleAdvantage
    cmp.b #$01
    bne EndAdvantage
    lda.b #$27
ShowAdvantageNotice:
    sta.b battleTextID
    jsr.w WaitBattleMessage
EndAdvantage:
    rts
ComparePartyInitiativeEnd:
.ENDS

; Saturating round counter. Enter input after FE and C2 updates.
.BANK 2 SLOT 0
.ORG $1DF4
.SECTION "StartBattleRound" FORCE
StartBattleRound:
    lda.b battleRound
    cmp.b #$FF
    beq BeginRoundWork
    inc.b battleRound
BeginRoundWork:
    jsl.l ResetBattleRound
    jsr.w RefreshBattleFormation
    lda.b #$01
    sta.b battlePhase
    rts
StartBattleRoundEnd:
.ENDS

; F329 selects the single versus per-actor input path.
; A pending exit skips the remaining actors.
.BANK 2 SLOT 0
.ORG $1E08
.SECTION "CollectBattleCommands" FORCE
CollectBattleCommands:
    jsl.l ResetBattleLayer
    jsl.l ResetBattleMarkers
    jsl.l UpdateBattleFrontLine
    lda.w wBattleFormation
    cmp.b #$00
    bne BeginActorInput
    jsr.w CollectCommanderOrder
    bra FinalizeBattleCommands
BeginActorInput:
    stz.b battleInputIndex
CollectActorInput:
    jsr.w ReadMemberCommand
    lda.b battleFlags
    bit.b #$01
    bne FinalizeBattleCommands
    lda.b battleInputIndex
    cmp.b battlePartySize
    bne CollectActorInput
    jsr.w RollPartyInitiative
    jsr.w CountPartyCommands
    jsl.l MarkDefendingActors
FinalizeBattleCommands:
    lda.b #$E4
    sta.w $CC05
    jsl.l ResetBattleLayer
    lda.b #$03
    sta.b battlePhase
    rts
CollectBattleCommandsEnd:
.ENDS

; Request bit zero blocks escape. Require confirmation 0080
; before writing outcome 3 and setting the exit bit.
.BANK 2 SLOT 0
.ORG $3BE1
.SECTION "TryBattleEscape" FORCE
TryBattleEscape:
    lda.w wBattleRequest
    bit.b #$01
    beq CheckEscapeConfirm
    jsr.w ShowEscapeBlocked
    jsr.w LocateMemberPage
    jsr.w DrawMemberWindow
    jsr.w DrawMemberCost
    jsr.w DrawMemberHeading
    bra RestoreEscapeInput
CheckEscapeConfirm:
    jsr.w PromptMemberEscape
    ldx.b battleConfirm
    cpx.w #$0080
    bne CancelBattleEscape
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w SaveMemberCursor
    lda.b #$03
    sta.b battleOutcome
    lda.b #$00
    sta.b battleOutcomeSide
    lda.b battleFlags
    ora.b #$01
    sta.b battleFlags
    lda.b #$00
    bra EndEscapeInput
CancelBattleEscape:
    lda.b #$02
    sta.b battleSound
    jsl.l TryBattleSound
RestoreEscapeInput:
    jsr.w RestoreMemberLabel
    lda.b #$FF
EndEscapeInput:
    rts
TryBattleEscapeEnd:
.ENDS

; The default formation runs the long party setup sequence
; before advancing from phase 3 to 2.
.BANK 2 SLOT 0
.ORG $44EF
.SECTION "PreparePartyTurn" FORCE
PreparePartyTurn:
    lda.b #$00
    sta.b battleCommandSide
    jsr.w LocateSideCommand
    ldx.b battleSlot
    stx.b battleCommand
    jsr.w AppendScenarioTurn
    lda.w wBattleFormation
    cmp.b #$00
    bne RequestEnemyPhase
    jsr.w PrepareCommanderAction
    jsr.w IssuePartyOrders
    jsr.w FillCombinationWeapons
    jsr.w AssignPhysicalPartners
    jsr.w AssignSpellPartners
    jsr.w SendOrderCues
    jsr.w RollCommanderInitiative
    jsr.w ScoreCombination
    jsr.w ConsumeCommanderItem
    ldx.b battleCommand
    phx
    jsr.w CountPartyCommands
    plx
    stx.b battleCommand
RequestEnemyPhase:
    lda.b #$02
    sta.b battlePhase
    rts
PreparePartyTurnEnd:
.ENDS

; Stop the three periodic passes on the first nonzero return.
; Otherwise perform round maintenance and restore phase zero.
.BANK 2 SLOT 0
.ORG $D1FF
.SECTION "EndBattleRound" FORCE
EndBattleRound:
    jsr.w TryBackdropEvent
    jsr.w TickBattleConditions
    bne RequestNextRound
    jsr.w ProcessPeriodicDamage
    bne RequestNextRound
    jsr.w ProcessPeriodicRecovery
    bne RequestNextRound
    jsr.w UpdateEncounterStage
    jsl.l AdvanceBattleCounter
    jsl.l RecoverBattleResources
    jsr.w ShowEightPositions
    jsl.l ExpireBattleLock
    jsr.w TryWaveRefill
    jsr.w InstallScriptedWave
    jsr.w CheckMemberArrival
    jsr.w CheckGuestFormation
    ldx.b battleConfirm
    bne ShowNextRound
    ldx.w #$FC20
    stx.w $1919
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    jsr.w ShowPartyResources
    jsl.l AwaitBattlePress
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
ShowNextRound:
    lda.b #$16
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
RequestNextRound:
    lda.b #$00
    sta.b battlePhase
    rts
EndBattleRoundEnd:
.ENDS

; One roll in four checks the high bit of the backdrop entry.
.BANK 2 SLOT 0
.ORG $D260
.SECTION "TryBackdropEvent" FORCE
TryBackdropEvent:
    stz.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    bne EndBackdropEvent
    lda.b #$00
    xba
    lda.w wBattleBackdrop
    tax
    lda.l $FE9C16,x
    bit.b #$80
    beq EndBackdropEvent
    and.b #$7F
    sta.b battleWorkA
    jsl.l ChangeBattleEnvironment
    jsr.w ResumeBattleStage
EndBackdropEvent:
    rts
TryBackdropEventEnd:
.ENDS

; Only outcome 0 with side 2 reaches ordinary rewards.
; Modes 12 and 0D skip different parts of the sequence.
.BANK 2 SLOT 0
.ORG $DA2E
.SECTION "ResolveBattleAwards" FORCE
ResolveBattleAwards:
    lda.b #$06
    sta.b battlePhase
    lda.b $25
    bit.b #$01
    beq CheckVictoryRewards
    jsr.w ShowEncounterExitText
    bra EndVictoryRewards
CheckVictoryRewards:
    lda.b battleOutcome
    cmp.b #$00
    bne EndVictoryRewards
    lda.b battleOutcomeSide
    cmp.b #$02
    bne EndVictoryRewards
    lda.w wBattleMode
    cmp.b #$12
    beq EndVictoryRewards
    jsr.w PrepareBattleRewards
    jsl.l PlayBattleWinPose
    lda.w wBattleMode
    cmp.b #$0D
    beq EndVictoryRewards
    jsr.w AwardBattleGrowth
    jsr.w AwardSubjectLevel
    jsr.w AwardItemsAndMoney
    jsr.w CommitTechniqueMastery
EndVictoryRewards:
    rts
ResolveBattleAwardsEnd:
.ENDS

; Scenario 19 skips the last reward roll.
.BANK 2 SLOT 0
.ORG $DA6B
.SECTION "PrepareBattleRewards" FORCE
PrepareBattleRewards:
    jsr.w CompareBattleRanks
    jsr.w RaiseGlobalBattleRank
    lda.w wBattleScenario
    cmp.b #$19
    beq EndRewardSetup
    jsr.w RaiseLocalBattleRank
EndRewardSetup:
    rts
PrepareBattleRewardsEnd:
.ENDS

; Phase 7. Select special exits by encounter mode, then merge
; before refreshing the common field-facing state.
.BANK 2 SLOT 0
.ORG $E280
.SECTION "FinishBattleMode" FORCE
FinishBattleMode:
    lda.b #$07
    sta.b battlePhase
    jsl.l RestoreBattleFormation
    jsl.l RestoreBattleWeapons
    lda.w wBattleRequest
    bit.b #$0C
    bne DefaultBattleExit
    lda.w wBattleMode
    cmp.b #$0B
    bne TestExitModeC
    jsr.w RestorePairedMember
    bra RestoreBattleContext
TestExitModeC:
    cmp.b #$0C
    bne TestExitModeD
    jsr.w DropGuestAndRestore
    bra RestoreBattleContext
TestExitModeD:
    cmp.b #$0D
    bne TestExitMode10
    jsr.w FinishDuelMember
    bra RestoreBattleContext
TestExitMode10:
    cmp.b #$10
    bne DefaultBattleExit
    jsr.w RestorePlacedMembers
    bra RestoreBattleContext
DefaultBattleExit:
    jsl.l RestoreBattleMembers
    jsl.l StoreBattleOptions
RestoreBattleContext:
    jsl.l ResetPartyForBattle
    jsr.w RestoreFieldCombatStats
    jsl.l ClampBattleProgress
    jsl.l ClampBattleMembers
    jsl.l ClearEscapeState
    rts
FinishBattleModeEnd:
.ENDS
