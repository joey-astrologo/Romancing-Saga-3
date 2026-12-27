; Three long-call entries. The first runs a full encounter.
.BANK 2 SLOT 0
.ORG $0000
.SECTION "BattleServices" FORCE
BattleServices:
    jmp.w EnterBattle
    jmp.w $0064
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
    jsl.l $FEC373
    jsl.l $FEEE93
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
    jsl.l $FEC38B
DispatchBattlePhaseEnd:
.ENDS

; Release the busy byte before the long transfer back.
.BANK 2 SLOT 0
.ORG $004F
.SECTION "ReturnFromBattle" FORCE
ReturnFromBattle:
    lda.b #$00
    sta.w $1318
    jml.l $FEEE58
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
    jsr.w $FA99
    dec.b battlePartySize
    lda.b #$04
SetVictoryMessage:
    sta.w $0F1B
    lda.b #$13
    sta.w wBattleMessage
    jsl.l $FEB839
    bra FinishVictoryPresentation
TestVictoryWindow:
    lda.b battleWindowFlags
    bit.b #$04
    bne FinishVictoryPresentation
    and.b #$FB
    sta.b battleWindowFlags
    jsl.l $FEC194
FinishVictoryPresentation:
    jsl.l $FEC1E5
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
    jsl.l $FEEDE6
    bra EndResultOne
CheckResultOneMessage:
    lda.b #$0A
    sta.b $3F
    jsl.l $FEEEFC
    jsl.l $FEEDE6
    beq WaitResultOne
    lda.b #$0F
    sta.w wBattleMessage
    jsl.l $FEB839
WaitResultOne:
    jsl.l $FEC194
EndResultOne:
    jsl.l $FEC1E5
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
    jsl.l $FEEDE6
    bra FinishDefeat
CheckDefeatMessage:
    lda.b #$0A
    sta.w $093F
    jsl.l $FEEEFC
    jsl.l $FEEDE6
    beq ShowDefeatWindow
    lda.b #$0E
    sta.w wBattleMessage
    jsl.l $FEB839
ShowDefeatWindow:
    jsr.w $CE54
FinishDefeat:
    jsl.l $FEC1E5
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
    jsl.l $FEE34E
    lda.b #$08
    sta.b $52
    lda.b #$09
    sta.w wBattleMessage
    jsl.l $FEEB70
EndEscapePresentation:
    jsl.l $FEC1E5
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
    jsl.l $FEC1E5
    rts
NormalizeModeResultEnd:
.ENDS

; Build combat overlays. Bits 2/3 take the short path back
; without incrementing the encounter count.
.BANK 2 SLOT 0
.ORG $0978
.SECTION "InitializeEncounter" FORCE
InitializeEncounter:
    jsl.l $FEC3C6
    jsl.l $FEC4DE
    jsl.l $FEC5DB
    jsl.l $FEC73B
    jsl.l $FEC785
    jsl.l $FEC7D8
    jsl.l $FEC46C
    jsl.l $FEC482
    jsl.l $FEE34E
    jsl.l $FEBE76
    jsl.l $FEBEBB
    lda.w wBattleRequest
    bit.b #$0C
    beq StartCountedBattle
    lda.b #$00
    sta.b battlePhase
    jsl.l $FEC808
    jsr.w $0C9C
    jsr.w $E441
    jsl.l $FEC7D8
    jsr.w FinishBattleMode
    jsl.l $FEC1E5
    jml.l $FEEE58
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
    jsl.l $FEC5F9
    jsl.l $FEC60B
    jsl.l $FEC6BF
    jsr.w $0C9C
    jsr.w $1371
    jsr.w PresentEncounter
    jsr.w $F346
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
    jsr.w $0408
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
    jsr.w $0412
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
    jmp ($0A6C,x)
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
    jsl.l $FEEEAA
    jsr.w $0C35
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
    jsl.l $FEC194
    bra DoneEncounterIntro
ShowEncounterMessage:
    lda.b #$16
    sta.w wBattleMessage
    jsl.l $FEB839
    jsl.l $FEBD28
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
    jsr.w $CCA5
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
    jsl.l $FED352
    jsr.w $6568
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
    jsl.l $FEB8F4
    jsl.l $FEBD28
    jsl.l $FEE558
    lda.w wBattleFormation
    cmp.b #$00
    bne BeginActorInput
    jsr.w CollectCommanderOrder
    bra FinalizeBattleCommands
BeginActorInput:
    stz.b battleInputIndex
CollectActorInput:
    jsr.w $1FD6
    lda.b battleFlags
    bit.b #$01
    bne FinalizeBattleCommands
    lda.b battleInputIndex
    cmp.b battlePartySize
    bne CollectActorInput
    jsr.w $2556
    jsr.w $2600
    jsl.l $FED729
FinalizeBattleCommands:
    lda.b #$E4
    sta.w $CC05
    jsl.l $FEB8F4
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
    jsr.w $3C90
    jsr.w $396F
    jsr.w $366E
    jsr.w $36A7
    jsr.w $377F
    bra RestoreEscapeInput
CheckEscapeConfirm:
    jsr.w $3C5F
    ldx.b battleConfirm
    cpx.w #$0080
    bne CancelBattleEscape
    lda.b #$10
    sta.b battleSound
    jsl.l $FEEF22
    jsr.w $3A4C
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
    jsl.l $FEEF22
RestoreEscapeInput:
    jsr.w $3CFE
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
    jsr.w $52A0
    lda.w wBattleFormation
    cmp.b #$00
    bne RequestEnemyPhase
    jsr.w $452D
    jsr.w $49AA
    jsr.w $4872
    jsr.w $50F1
    jsr.w $514E
    jsr.w $4EA4
    jsr.w $4632
    jsr.w $4777
    jsr.w $5256
    ldx.b battleCommand
    phx
    jsr.w $2600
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
    jsr.w $D464
    bne RequestNextRound
    jsr.w $D5A3
    bne RequestNextRound
    jsr.w $D886
    jsl.l $FEEA6C
    jsl.l $FEEAAA
    jsr.w $D979
    jsl.l $FEE919
    jsr.w $F57F
    jsr.w $F67C
    jsr.w $F7A9
    jsr.w $FA5A
    ldx.b battleConfirm
    bne ShowNextRound
    ldx.w #$FC20
    stx.w $1919
    jsl.l $FEBD77
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    jsr.w $3DDF
    jsl.l $FEC194
    lda.b #$10
    sta.b battleSound
    jsl.l $FEEF22
ShowNextRound:
    lda.b #$16
    sta.w wBattleMessage
    jsl.l $FEB839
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
    jsl.l $FEE979
    jsr.w $FB47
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
    jsr.w $F40F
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
    jsl.l $FEEB47
    lda.w wBattleMode
    cmp.b #$0D
    beq EndVictoryRewards
    jsr.w AwardBattleGrowth
    jsr.w $DFEB
    jsr.w $E088
    jsr.w $E230
EndVictoryRewards:
    rts
ResolveBattleAwardsEnd:
.ENDS

; Scenario 19 skips the last reward roll.
.BANK 2 SLOT 0
.ORG $DA6B
.SECTION "PrepareBattleRewards" FORCE
PrepareBattleRewards:
    jsr.w $DB4C
    jsr.w $DA7C
    lda.w wBattleScenario
    cmp.b #$19
    beq EndRewardSetup
    jsr.w $DAD8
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
    jsl.l $FEECFE
    jsl.l $FEED0C
    lda.w wBattleRequest
    bit.b #$0C
    bne DefaultBattleExit
    lda.w wBattleMode
    cmp.b #$0B
    bne TestExitModeC
    jsr.w $E2D6
    bra RestoreBattleContext
TestExitModeC:
    cmp.b #$0C
    bne TestExitModeD
    jsr.w $E303
    bra RestoreBattleContext
TestExitModeD:
    cmp.b #$0D
    bne TestExitMode10
    jsr.w $E309
    bra RestoreBattleContext
TestExitMode10:
    cmp.b #$10
    bne DefaultBattleExit
    jsr.w $E3E5
    bra RestoreBattleContext
DefaultBattleExit:
    jsl.l $FEEC2F
    jsl.l $FEEC6E
RestoreBattleContext:
    jsl.l $FEC5DB
    jsr.w $1022
    jsl.l $FEC46C
    jsl.l $FEC482
    jsl.l $FEED6B
    rts
FinishBattleModeEnd:
.ENDS
