; Only mode 0E reads this table. Seek the first ten-byte pattern
; without a conflicting inactive enemy and map it to the trailing ID list.
.BANK 2 SLOT 0
.ORG $5338
.SECTION "SelectWaveScript" FORCE
SelectWaveScript:
    lda.w wBattleMode
    cmp.b #$0E
    beq SelectWaveScriptAt0A
    jmp.w SelectWaveScriptAtA3
SelectWaveScriptAt0A:
    ldx.w wBattleModeTail
    stx.b battleNamePtr
    lda.b #$FE
    sta.b feTextBank
    sta.b battleAlternateBank
    sta.b battleDataBank
    ldy.w #$0000
    lda [battleNamePtr],y
    bne SelectWaveScriptAt21
    jmp.w SelectWaveScriptAt9D
SelectWaveScriptAt21:
    sta.b battleRandomLow
    lda.b #$0A
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    inc.b battleNamePtr
    lda.b battleDividend
    clc
    adc.b battleNamePtr
    sta.b battleData
    sep #$20
    lda.b battleRandomLow
SelectWaveScriptLoop39:
    pha
    ldx.w #$2000
    stx.b battleActor
    ldx.b battleNamePtr
    stx.b battleAlternate
    lda.b battleEnemyCount
SelectWaveScriptLoop45:
    pha
    rep #$20
    ldy.w #$0000
    lda (battleActor),y
    and.w #$1FFF
    sta.b battleWorkWord
    lda [battleAlternate]
    cmp.w #$FFFF
    beq SelectWaveScriptAt6C
    cmp.b battleWorkWord
    bne SelectWaveScriptAt67
    ldy.w #$0000
    lda (battleActor),y
    bit.w #$2000
    beq SelectWaveScriptAt6C
SelectWaveScriptAt67:
    sep #$20
    pla
    bra SelectWaveScriptAt8B
SelectWaveScriptAt6C:
    rep #$20
    inc.b battleAlternate
    inc.b battleAlternate
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne SelectWaveScriptLoop45
    lda [battleData]
    sta.w wBattleScriptIndex
    jsr.w LocateEnemyScript
    pla
    bra SelectWaveScriptAtA3
SelectWaveScriptAt8B:
    rep #$20
    lda.b battleNamePtr
    clc
    adc.w #$000A
    sta.b battleNamePtr
    inc.b battleData
    sep #$20
    pla
    dec a
    bne SelectWaveScriptLoop39
SelectWaveScriptAt9D:
    ldx.w #$FFFF
    stx.w wBattleScriptPtr
SelectWaveScriptAtA3:
    rts
SelectWaveScriptEnd:
.ENDS

; Test first-three-round flags or a one-through-eight roll.
; Allow three attempts before abandoning the combination.
.BANK 2 SLOT 0
.ORG $53DC
.SECTION "TryEnemyCombination" FORCE
TryEnemyCombination:
    ldx.w wBattleScriptPtr
    cpx.w #$FFFF
    bne TryEnemyCombinationAt0B
    jmp.w TryEnemyCombinationAt67
TryEnemyCombinationAt0B:
    stx.b battleNamePtr
    lda.b #$FE
    sta.b feTextBank
    ldy.w #$0000
    lda [battleNamePtr],y
    sta.b battleWorkA
    lda.b #$00
    xba
    lda.b battleRound
    cmp.b #$04
    bcs TryEnemyCombinationAt2B
    dec a
    tax
    lda.l EnemyRoundBits,x
    bit.b battleWorkA
    bne TryEnemyCombinationAt49
TryEnemyCombinationAt2B:
    lda.b #$01
    sta.b battleRandomLow
    lda.b #$08
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    ldy.w #$0000
    lda [battleNamePtr],y
    and.b #$07
    beq TryEnemyCombinationAt67
    sta.b battleWorkA
    lda.b battleRandomLow
    cmp.b battleWorkA
    beq TryEnemyCombinationAt49
    bcs TryEnemyCombinationAt67
TryEnemyCombinationAt49:
    lda.b #$80
    sta.b battleCommandSide
    jsr.w LocateSideCommand
    ldx.b battleSlot
    stx.b battleCommand
    ldy.w #$0000
    lda.b #$80
    sta (battleCommand),y
    lda.b #$03
TryEnemyCombinationLoop5D:
    pha
    jsr.w RollEnemyCombination
    beq TryEnemyCombinationAt68
    pla
    dec a
    bne TryEnemyCombinationLoop5D
TryEnemyCombinationAt67:
    rts
TryEnemyCombinationAt68:
    pla
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$50
    bcs TryEnemyCombinationAt76
    lda.b #$03
    bra TryEnemyCombinationAt78
TryEnemyCombinationAt76:
    lda.b #$04
TryEnemyCombinationAt78:
    ldy.w #$0007
    sta (battleCommand),y
    jsr.w LocateBattleAction
    jsl.l SetEnemyCommandSide
    jsr.w RetargetCommand
    bra TryEnemyCombinationAt67
TryEnemyCombinationEnd:
.ENDS

; Clear the participant array, choose one of four mask and ID pairs
; and require any or all requested members before publishing it.
.BANK 2 SLOT 0
.ORG $5468
.SECTION "RollEnemyCombination" FORCE
RollEnemyCombination:
    ldx.w #$0000
    lda.b #$FF
RollEnemyCombinationLoop05:
    sta.w wBattleEnemyParticipants,x
    inx
    cpx.w #$0005
    bne RollEnemyCombinationLoop05
    stz.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    asl a
    inc a
    clc
    adc.b battleNamePtr
    sta.b battleAlternate
    sep #$20
    lda.b #$FE
    sta.b battleAlternateBank
    ldx.w #$2000
    stx.b battleActor
    ldy.w #$0000
    lda [battleAlternate],y
    sta.b battleWorkA
    ldx.w #$0000
    stz.b battleWorkB
    stz.b battleWorkC
    stz.b battleWorkD
RollEnemyCombinationLoop40:
    lsr.b battleWorkA
    bcc RollEnemyCombinationAt55
    lda.b battleWorkD
    ora.b #$80
    sta.w wBattleEnemyParticipants,x
    inx
    inc.b battleWorkB
    jsr.w TestParticipantAvailability
    bne RollEnemyCombinationAt55
    inc.b battleWorkC
RollEnemyCombinationAt55:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleWorkD
    lda.b battleWorkD
    cmp.b battleEnemyCount
    bne RollEnemyCombinationLoop40
    ldy.w #$0000
    lda [battleAlternate],y
    bit.b #$80
    beq RollEnemyCombinationAt78
    lda.b battleWorkC
    bne RollEnemyCombinationAt7E
    bra RollEnemyCombinationAt9C
RollEnemyCombinationAt78:
    lda.b battleWorkC
    cmp.b battleWorkB
    bne RollEnemyCombinationAt9C
RollEnemyCombinationAt7E:
    lda.b battleModeBits
    ora.b #$04
    sta.b battleModeBits
    ldy.w #$0001
    lda [battleAlternate],y
    ldy.w #$0008
    sta (battleCommand),y
    sta.b battleActionID
    jsr.w LocateBattleCombination
    ldx.b battleAlternate
    stx.w wBattleEnemyCombination
    lda.b #$00
    bra RollEnemyCombinationAt9E
RollEnemyCombinationAt9C:
    lda.b #$FF
RollEnemyCombinationAt9E:
    rts
RollEnemyCombinationEnd:
.ENDS

; Mode 12 temporarily overrides enemy byte 0B using the stage at 1424.
.BANK 2 SLOT 0
.ORG $5507
.SECTION "SelectScenarioPattern" FORCE
SelectScenarioPattern:
    lda.w wBattleMode
    cmp.b #$12
    beq SelectScenarioPatternAt0B
    lda.b #$00
    bra SelectScenarioPatternAt2B
SelectScenarioPatternAt0B:
    stz.w wBattleExtraCommands
    ldy.w #$000B
    lda (battleActor),y
    pha
    lda.w wBattlePattern
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jsr (ScenarioEnemyPatterns,x)
    pla
    ldy.w #$000B
    sta (battleActor),y
    lda.b #$FF
SelectScenarioPatternAt2B:
    rts
SelectScenarioPatternEnd:
.ENDS

; Choose pattern nine on odd rounds and ten on even rounds.
.BANK 2 SLOT 0
.ORG $5547
.SECTION "AlternateScenarioPattern" FORCE
AlternateScenarioPattern:
    lda.b battleRound
    bit.b #$01
    beq AlternateScenarioPatternAt0A
    lda.b #$09
    bra AlternateScenarioPatternAt0C
AlternateScenarioPatternAt0A:
    lda.b #$0A
AlternateScenarioPatternAt0C:
    sta.b battleWorkA
    ldy.w #$000B
    lda.b battleWorkA
    sta (battleActor),y
    jsr.w QueueScenarioEnemyCommand
    jsr.w ScoreEnemyInitiative
    rts
AlternateScenarioPatternEnd:
.ENDS

; Run nine and optionally ten before spacing additional turns.
.BANK 2 SLOT 0
.ORG $5563
.SECTION "ChainScenarioPair" FORCE
ChainScenarioPair:
    ldy.w #$000B
    lda.b #$09
    sta (battleActor),y
    jsr.w QueueScenarioEnemyCommand
    inc.w wBattleExtraCommands
    jsr.w RollBattleBit
    bne ChainScenarioPairAt1F
    ldy.w #$000B
    lda.b #$0A
    sta (battleActor),y
    jsr.w QueueScenarioEnemyCommand
    inc.w wBattleExtraCommands
ChainScenarioPairAt1F:
    jsr.w SpaceScenarioTurns
    rts
ChainScenarioPairEnd:
.ENDS

; Try nine and optionally 12. The literal 13 is overwritten by a load,
; so that instruction pair does not update the pattern.
.BANK 2 SLOT 0
.ORG $5586
.SECTION "ChainScenarioTriple" FORCE
ChainScenarioTriple:
    ldy.w #$000B
    lda.b #$09
    sta (battleActor),y
    jsr.w QueueScenarioEnemyCommand
    inc.w wBattleExtraCommands
    jsr.w RollBattleBit
    bne ChainScenarioTripleAt1F
    ldy.w #$000B
    lda.b #$12
    sta (battleActor),y
    jsr.w QueueScenarioEnemyCommand
    inc.w wBattleExtraCommands
ChainScenarioTripleAt1F:
    jsr.w RollBattleBit
    bne ChainScenarioTripleAt1F
    ldy.w #$000B
    lda.b #$13
    lda (battleActor),y
    jsr.w QueueScenarioEnemyCommand
    inc.w wBattleExtraCommands
    jsr.w SpaceScenarioTurns
    rts
ChainScenarioTripleEnd:
.ENDS

; Run 10 and 11. Both optional extensions read back byte 0B
; in place of storing the immediate pattern.
.BANK 2 SLOT 0
.ORG $55BB
.SECTION "ChainScenarioFour" FORCE
ChainScenarioFour:
    ldy.w #$000B
    lda.b #$10
    sta (battleActor),y
    jsr.w QueueScenarioEnemyCommand
    inc.w wBattleExtraCommands
    ldy.w #$000B
    lda.b #$11
    sta (battleActor),y
    jsr.w QueueScenarioEnemyCommand
    inc.w wBattleExtraCommands
    jsr.w RollBattleBit
    bne ChainScenarioFourAt2C
    ldy.w #$000B
    lda.b #$12
    lda (battleActor),y
    jsr.w QueueScenarioEnemyCommand
    inc.w wBattleExtraCommands
ChainScenarioFourAt2C:
    jsr.w RollBattleBit
    bne ChainScenarioFourAt3E
    ldy.w #$000B
    lda.b #$13
    lda (battleActor),y
    jsr.w QueueScenarioEnemyCommand
    inc.w wBattleExtraCommands
ChainScenarioFourAt3E:
    jsr.w SpaceScenarioTurns
    rts
ChainScenarioFourEnd:
.ENDS

; Record a random slot, then reuse it or choose an unmarked slot.
.BANK 2 SLOT 0
.ORG $55FD
.SECTION "ChainMarkedOptions" FORCE
ChainMarkedOptions:
    stz.w wBattleUsedOptions
    ldy.w #$000B
    lda.b #$0D
    sta (battleActor),y
    jsr.w QueueScenarioEnemyCommand
    inc.w wBattleExtraCommands
    jsr.w RollBattleBit
    bne ChainMarkedOptionsAt19
    lda.b #$0E
    bra ChainMarkedOptionsAt1B
ChainMarkedOptionsAt19:
    lda.b #$0F
ChainMarkedOptionsAt1B:
    ldy.w #$000B
    sta (battleActor),y
    jsr.w QueueScenarioEnemyCommand
    inc.w wBattleExtraCommands
    jsr.w SpaceScenarioTurns
    rts
ChainMarkedOptionsEnd:
.ENDS

; Run patterns nine and ten in order.
.BANK 2 SLOT 0
.ORG $5627
.SECTION "ChainBothOptions" FORCE
ChainBothOptions:
    ldy.w #$000B
    lda.b #$09
    sta (battleActor),y
    jsr.w QueueScenarioEnemyCommand
    inc.w wBattleExtraCommands
    ldy.w #$000B
    lda.b #$0A
    sta (battleActor),y
    jsr.w QueueScenarioEnemyCommand
    inc.w wBattleExtraCommands
    jsr.w SpaceScenarioTurns
    rts
ChainBothOptionsEnd:
.ENDS

; Starting after the party commands, halve the score per extra slot.
.BANK 2 SLOT 0
.ORG $5645
.SECTION "SpaceScenarioTurns" FORCE
SpaceScenarioTurns:
    jsr.w ScoreEnemyInitiative
    lda.b #$00
    xba
    lda.b battlePlayerTurns
    tax
    lda.w wBattleInitiative,x
    lsr a
    sta.b battleWorkA
    lda.w wBattleExtraCommands
SpaceScenarioTurnsLoop12:
    pha
    lda.b battleWorkA
    sta.w wBattleNextSpeed,x
    lsr.b battleWorkA
    inx
    pla
    dec a
    bne SpaceScenarioTurnsLoop12
    rts
SpaceScenarioTurnsEnd:
.ENDS

; Under flag 08, queue two commands and halve initiative for the second.
.BANK 2 SLOT 0
.ORG $5665
.SECTION "TryDoubleEnemyTurn" FORCE
TryDoubleEnemyTurn:
    lda.b battleGrowthFlags
    bit.b #$08
    beq TryDoubleEnemyTurnAt3F
    ldy.w #$000B
    lda (battleActor),y
    pha
    lda.b #$02
TryDoubleEnemyTurnLoop0E:
    pha
    jsr.w QueueScenarioEnemyCommand
    ldy.w #$000B
    lda (battleActor),y
    and.b #$E0
    ora.b #$05
    sta (battleActor),y
    pla
    dec a
    bne TryDoubleEnemyTurnLoop0E
    ldx.b battleActor
    phx
    jsr.w ScoreEnemyInitiative
    plx
    stx.b battleActor
    lda.b #$00
    xba
    lda.b battlePlayerTurns
    tax
    lda.w wBattleInitiative,x
    lsr a
    sta.w wBattleNextSpeed,x
    pla
    ldy.w #$000B
    sta (battleActor),y
    lda.b #$FF
TryDoubleEnemyTurnAt3F:
    rts
TryDoubleEnemyTurnEnd:
.ENDS

; Build a command for actor 80 or emit inactive target 0D.
; Advance the command pointer by fifteen.
.BANK 2 SLOT 0
.ORG $56A5
.SECTION "QueueScenarioEnemyCommand" FORCE
QueueScenarioEnemyCommand:
    ldy.w #$0000
    lda.b #$80
    sta (battleCommand),y
    jsl.l TestBattleActorState
    bne QueueScenarioEnemyCommandAt17
    jsr.w CheckPartyAdvantage
    beq QueueScenarioEnemyCommandAt17
    jsr.w ChooseEnemyAction
    bra QueueScenarioEnemyCommandAt27
QueueScenarioEnemyCommandAt17:
    ldy.w #$0005
    lda.b #$0D
    sta (battleCommand),y
    ldy.w #$0005
    lda (battleActor),y
    ora.b #$01
    sta (battleActor),y
QueueScenarioEnemyCommandAt27:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    sep #$20
    rts
QueueScenarioEnemyCommandEnd:
.ENDS
