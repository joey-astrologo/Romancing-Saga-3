; Phase 2. Use one command and nine work bytes per enemy.
; Disable invalid actors with target 0D. Compute initiative and
; count the participating commands before entering phase 4.
.BANK 2 SLOT 0
.ORG $52BC
.SECTION "SelectEnemyCommands" FORCE
SelectEnemyCommands:
    jsr.w SelectWaveScript
    jsr.w TryEnemyCombination
    ldx.w #$1597
    stx.b battleCommand
    ldx.w #$1681
    stx.b battleResult
    ldx.w #$2000
    stx.b battleActor
    jsr.w SelectScenarioPattern
    bne RequestActionPhase
    jsr.w TryDoubleEnemyTurn
    bne RequestActionPhase
    lda.b #$00
NextEnemyCommand:
    pha
    ora.b #$80
    ldy.w #$0000
    sta (battleCommand),y
    jsl.l TestBattleActorState
    bne DisableEnemyTurn
    jsr.w CheckPartyAdvantage
    beq DisableEnemyTurn
    jsr.w ChooseEnemyAction
    bra AdvanceEnemyCommand
DisableEnemyTurn:
    ldy.w #$0005
    lda.b #$0D
    sta (battleCommand),y
    ldy.w #$0005
    lda (battleActor),y
    ora.b #$01
    sta (battleActor),y
AdvanceEnemyCommand:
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
    sep #$20
    pla
    inc a
    cmp.b battleEnemyCount
    bne NextEnemyCommand
    jsr.w AssignEnemyParticipants
    jsr.w ScoreEnemyInitiative
    jsr.w ScoreExtraEnemyTurn
RequestActionPhase:
    jsr.w CountEnemyTurns
    lda.b #$04
    sta.b battlePhase
    rts
SelectEnemyCommandsEnd:
.ENDS

; Start after the player scores. Default enemy score is twice
; effective byte 20 plus a die up to that stat and a modifier.
; Floor at three before applying the first-round bonus.
.BANK 2 SLOT 0
.ORG $5C3E
.SECTION "ScoreEnemyInitiative" FORCE
ScoreEnemyInitiative:
    ldx.b battleCommand
    phx
    ldx.b battleResult
    phx
    ldx.b battleActor
    phx
    lda.b #$80
    sta.b battleCommandSide
    jsr.w LocateSideCommand
    ldx.w #$1597
    stx.b battleCommand
    ldx.w #$2000
    stx.b battleActor
    lda.b #$00
    xba
    lda.b battlePlayerTurns
    tax
    lda.b battleEnemyCount
NextEnemyScore:
    pha
    phx
    jsr.w IsOrderParticipant
    bne StoreEnemyScore
    jsr.w ReadCommandPriority
    bne StoreEnemyScore
    jsr.w BuildCombatStats
    lda.w $147E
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
    adc.b $4F
    cmp.b #$03
    bcs ScaleEnemyScore
    lda.b #$03
ScaleEnemyScore:
    jsr.w ApplyEnemyAdvantage
StoreEnemyScore:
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
    bne NextEnemyScore
    plx
    stx.b battleActor
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
    rts
ScoreEnemyInitiativeEnd:
.ENDS

; Only with flag 04. Append the extra initiative after both sides.
.BANK 2 SLOT 0
.ORG $5CB4
.SECTION "ScoreExtraEnemyTurn" FORCE
ScoreExtraEnemyTurn:
    lda.b $1F
    bit.b #$04
    beq EndExtraScore
    jsr.w ReadCommandPriority
    beq RollExtraInitiative
    cmp.b #$02
    bne StoreExtraScore
    lda.b #$03
    bra StoreExtraScore
RollExtraInitiative:
    lda.b #$20
    sta.b $F9
    jsr.w AveragePartnerStat
    lda.w $147B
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
    bcs ScaleExtraScore
    lda.b #$03
ScaleExtraScore:
    jsr.w ApplyEnemyAdvantage
StoreExtraScore:
    sta.b battleWorkA
    lda.b #$00
    xba
    lda.b battlePlayerTurns
    clc
    adc.b battleEnemyCount
    tax
    lda.b battleWorkA
    sta.w wBattleInitiative,x
EndExtraScore:
    rts
ScoreExtraEnemyTurnEnd:
.ENDS

; Double this byte on round one for enemy advantage 2.
.BANK 2 SLOT 0
.ORG $5CFB
.SECTION "ApplyEnemyAdvantage" FORCE
ApplyEnemyAdvantage:
    sta.b battleWorkA
    lda.b battleRound
    cmp.b #$01
    bne ReturnEnemyScore
    lda.b battleAdvantage
    cmp.b #$02
    bne ReturnEnemyScore
    asl.b battleWorkA
ReturnEnemyScore:
    lda.b battleWorkA
    rts
ApplyEnemyAdvantageEnd:
.ENDS

; Z set for party advantage 1 on the first round.
.BANK 2 SLOT 0
.ORG $5D0E
.SECTION "CheckPartyAdvantage" FORCE
CheckPartyAdvantage:
    lda.b battleRound
    cmp.b #$01
    bne EndAdvantageTest
    lda.b battleAdvantage
    cmp.b #$01
EndAdvantageTest:
    rts
CheckPartyAdvantageEnd:
.ENDS

; Scan six enemy commands. Count non-FF actor IDs. For marked
; abilities apply status bit 20 to each participating actor.
.BANK 2 SLOT 0
.ORG $5D19
.SECTION "CountEnemyTurns" FORCE
CountEnemyTurns:
    ldx.w #$1597
    stx.b battleCommand
    stz.b battleEnemyTurns
CheckEnemySlot:
    ldx.b battleCommand
    cpx.w #$15F1
    bne ReadEnemyActor
    rts
ReadEnemyActor:
    ldy.w #$0000
    lda (battleCommand),y
    cmp.b #$FF
    beq NextCountedCommand
    inc.b battleEnemyTurns
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$7F
    cmp.b #$0C
    bcs NextCountedCommand
    jsr.w LocateBattleAction
    ldy.w #$0005
    lda [battleData],y
    bit.b #$80
    beq NextCountedCommand
    ldy.w #$0000
MarkCommandActor:
    phy
    lda (battleCommand),y
    cmp.b #$FF
    beq AdvanceCommandActor
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    ldy.w #$0007
    lda (battleActor),y
    ora.b #$20
    sta (battleActor),y
AdvanceCommandActor:
    ply
    iny
    cpy.w #$0005
    bne MarkCommandActor
NextCountedCommand:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    sep #$20
    bra CheckEnemySlot
CountEnemyTurnsEnd:
.ENDS

; Phase 4. Record proficiency use, build execution order,
; then consume it. Phase 5 is the end-of-round pass.
.BANK 2 SLOT 0
.ORG $60CA
.SECTION "RunBattleTurns" FORCE
RunBattleTurns:
    jsr.w RecordActionUsage
    jsr.w SortBattleCommands
    jsr.w ExecuteTurnOrder
    lda.b #$05
    sta.b battlePhase
    rts
RunBattleTurnsEnd:
.ENDS

; Ignore reserved targets and two status tests. OR bit 15
; shifted right by action category into actor word 34.
; Category 15 is a sentinel.
.BANK 2 SLOT 0
.ORG $60D8
.SECTION "RecordActionUsage" FORCE
RecordActionUsage:
    ldx.w #$153D
    stx.b battleCommand
    ldx.w #$2280
    stx.b battleActor
    lda.b battlePartySize
CheckUsageTarget:
    pha
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$7F
    cmp.b #$0C
    bcs AdvanceUsageActor
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$04
    bne AdvanceUsageActor
    and.b #$03
    cmp.b #$03
    beq AdvanceUsageActor
    jsr.w LocateBattleAction
    ldx.w #$8000
    stx.b battleWorkWord
    ldy.w #$000C
    lda [battleData],y
    rep #$20
    and.w #$000F
    beq MergeUsageMask
    cmp.w #$000F
    beq AdvanceUsageActor
ShiftUsageMask:
    lsr.b battleWorkWord
    dec a
    bne ShiftUsageMask
MergeUsageMask:
    ldy.w #$0034
    lda (battleActor),y
    ora.b battleWorkWord
    sta (battleActor),y
    sep #$20
AdvanceUsageActor:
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
    bne CheckUsageTarget
    rts
RecordActionUsageEnd:
.ENDS

; Repeatedly select the greatest positive unsigned speed.
; First candidate wins ties. Clear each consumed score and
; terminate the word list with FFFF.
.BANK 2 SLOT 0
.ORG $6141
.SECTION "SortBattleCommands" FORCE
SortBattleCommands:
    stz.w wBattleTurnCursor     ; During sorting A0 holds the best pointer, A2 its score index.
    stz.w wBattleTurnCursor+$1
    lda.b battlePlayerTurns
    clc
    adc.b battleEnemyTurns
    sta.b battleWorkA
SelectFastestCommand:
    ldx.w #$153D
    stx.b battleCommand
    ldx.w #$FFFF
    stx.b battleResult
    stz.b battleSlot
    stz.b $A3
    lda.b battleWorkA
    sta.b battleWorkC
    sta.b battleWorkWord
    stz.b battleWorkWord+$1
    stz.b battleWorkB
    ldx.w #$0000
CompareCommandSpeed:
    phx
    lda.w wBattleInitiative,x
    cmp.b battleWorkB
    beq NextCommandSpeed
    bcc NextCommandSpeed
    sta.b battleWorkB
    stx.b battleSlot
    ldx.b battleCommand
    stx.b battleResult
NextCommandSpeed:
    jsr.w AdvanceCommandCandidate
    plx
    inx
    cpx.b battleWorkWord
    bne CompareCommandSpeed
    ldx.b battleResult
    cpx.w #$FFFF
    beq TerminateTurnOrder
    cpx.w #$1597
    bcs PrepareSortedEnemy
    jsl.l ClampEnemyPriority
    bra AppendCommandPointer
PrepareSortedEnemy:
    jsl.l ClampPartyPriority
AppendCommandPointer:
    rep #$20
    lda.b battleResult
    ldx.w wBattleTurnCursor
    sta.w wBattleTurnOrder,x
    sep #$20
    lda.b #$00
    ldx.b battleSlot
    sta.w wBattleInitiative,x
    ldx.w wBattleTurnCursor
    inx
    inx
    stx.w wBattleTurnCursor
    bra SelectFastestCommand
TerminateTurnOrder:
    rep #$20
    lda.w #$FFFF
    ldx.w wBattleTurnCursor
    sta.w wBattleTurnOrder,x
    sep #$20
    rts
SortBattleCommandsEnd:
.ENDS

; Switch to enemy records at the side boundary. Redirect an FF
; slot to the side-specific fallback returned in A2.
.BANK 2 SLOT 0
.ORG $61C5
.SECTION "AdvanceCommandCandidate" FORCE
AdvanceCommandCandidate:
    dec.b battleWorkC
    lda.b battleWorkC
    cmp.b battleEnemyTurns
    bne StepCandidatePointer
    ldx.w #$1597
    stx.b battleCommand
    bra EndCandidateStep
StepCandidatePointer:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    sep #$20
    ldy.w #$0000
    lda (battleCommand),y
    cmp.b #$FF
    bne EndCandidateStep
    ldx.b battleSlot
    phx
    ldx.b battleCommand
    cpx.w #$1597
    bcs UseEnemyFallback
    lda.b #$00
    bra FindFallbackSlot
UseEnemyFallback:
    lda.b #$80
FindFallbackSlot:
    sta.b battleCommandSide
    jsr.w LocateSideCommand
    ldx.b battleSlot
    stx.b battleCommand
    plx
    stx.b battleSlot
EndCandidateStep:
    rts
AdvanceCommandCandidateEnd:
.ENDS

; Consume word pointers from 1611. Validate the actor or special
; command and resolve the target before execution. Restore the
; command pointer before advancing. Exit early on flag 01.
.BANK 2 SLOT 0
.ORG $6206
.SECTION "ExecuteTurnOrder" FORCE
ExecuteTurnOrder:
    lda.b #$17
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    stz.w wBattleTurnCursor
    stz.w wBattleTurnCursor+$1
    jsr.w ShowStrategyRoll
NextBattleCommand:
    rep #$20
    ldx.w wBattleTurnCursor
    lda.w wBattleTurnOrder,x
    sta.b battleCommand
    cmp.w #$FFFF
    sep #$20
    bne ValidateBattleCommand
    jsr.w ResolveDeferredCommands
    jsr.w TryScenarioActionPair
    bra EndTurnOrder
ValidateBattleCommand:
    ldx.b battleCommand
    phx
    jsr.w ShowEncounterRoundText
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    bcs CheckSpecialCommand
    jsr.w LocateCommandActor
    jsr.w CheckTurnDisabled
    bne AdvanceTurnOrder
    jsr.w RestrictImpairedCommand
    bra ResolveOrderedAction
CheckSpecialCommand:
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$7F
    cmp.b #$0B
    bcs AdvanceTurnOrder
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$0D
    beq AdvanceTurnOrder
    ldx.b battleSubject
    stx.b battleActor
ResolveOrderedAction:
    jsr.w LocateBattleAction
    jsr.w RefreshCommandTarget
    jsl.l CheckBattleReorder
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$7F
    cmp.b #$0C
    bcs AdvanceTurnOrder
    jsr.w PrepareActionEffect
    jsr.w FinalizeCommandActors
    jsr.w FillTargetFlags
    jsr.w PresentCommandResult
AdvanceTurnOrder:
    plx
    stx.b battleCommand
    ldx.w wBattleTurnCursor
    inx
    inx
    stx.w wBattleTurnCursor
    jsr.w ExecuteSwapAttack
    jsr.w ShowPendingItemNotice
    jsr.w CheckLastMemberAction
    lda.b battleFlags
    bit.b #$01
    bne EndTurnOrder
    jsr.w RefreshInterceptParty
    jsr.w RefreshBattleFormation
    jmp.w NextBattleCommand
EndTurnOrder:
    rts
ExecuteTurnOrderEnd:
.ENDS
