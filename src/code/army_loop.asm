; Save registers, D, DBR and the caller NMI pointer. Run in
; native mode with D=0300, DBR=7F. Bit 7 takes priority.
.BANK 3 SLOT 0
.ORG $0000
.SECTION "EnterStrategyMode" FORCE
EnterStrategyMode:
    phb
    php
    rep #$20
    pha
    rep #$10
    phx
    phy
    phd
    clc
    xce
    lda.w #$0300
    tcd
    sep #$20
    lda.b #$7F
    pha
    plb
    rep #$20
    lda.l wNmiTarget
    sta.l $000401
    sep #$20
    lda.l $001302
    sta.l $000403
    lda.b #$00
    sta.l wOpeningAdvance
    lda.l wStrategyIndex
    sta.b armyRegion
    sta.b armyOrigin
    stz.b armyOptions
    lda.l wStrategyMode
    bit.b #$80
    bne EnterArmyMode
    bit.b #$10
    bne EnterThirdStrategyMode
    bit.b #$20
    beq EnterWorldRegion
    lda.b #$10
    tsb.b armyOptions
EnterStrategyModeEnd:
.ENDS

; Bit 5 of request sets option 10 for automatic selection.
.BANK 3 SLOT 0
.ORG $004E
.SECTION "EnterWorldRegion" FORCE
EnterWorldRegion:
    jsr.w InstallFirstC3VBlank
    bra FinishStrategyMode
EnterWorldRegionEnd:
.ENDS

; Prepare C6 service 0270, then install the battle NMI.
.BANK 3 SLOT 0
.ORG $0053
.SECTION "EnterArmyMode" FORCE
EnterArmyMode:
    lda.b #$70
    sta.l cpuMailbox
    lda.b #$02
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
    jsr.w InstallSecondC3VBlank
    bra FinishStrategyMode
EnterArmyModeEnd:
.ENDS

; Bit 4 selects FC03. AE4 reaches it through extended action 1A.
.BANK 3 SLOT 0
.ORG $0068
.SECTION "EnterThirdStrategyMode" FORCE
EnterThirdStrategyMode:
    lda.b #$08
    tsb.b armyOptions
    jsr.w InstallThirdC3VBlank
EnterThirdStrategyModeEnd:
.ENDS

; Disable video before the shared NMI pointer restore.
.BANK 3 SLOT 0
.ORG $006F
.SECTION "FinishStrategyMode" FORCE
FinishStrategyMode:
    jsr.w BlankStrategyDisplay
FinishStrategyModeEnd:
.ENDS

; Force blank. Disable NMI, DMA and HDMA.
.BANK 3 SLOT 0
.ORG $1F46
.SECTION "BlankStrategyDisplay" FORCE
BlankStrategyDisplay:
    lda.b #$80
    sta.l INIDISP
    sta.w $0000
    lda.b #$00
    sta.l NMITIMEN
    sta.l MDMAEN
    sta.l HDMAEN
    rts
BlankStrategyDisplayEnd:
.ENDS

; Brightness one, NMI and auto joypad.
.BANK 3 SLOT 0
.ORG $1F5E
.SECTION "EnableStrategyDisplay" FORCE
EnableStrategyDisplay:
    lda.b #$01
    sta.l INIDISP
    sta.w $0000
    lda.b #$81
    sta.l NMITIMEN
    rts
EnableStrategyDisplayEnd:
.ENDS

; Dim and wait for Start release, press and release.
; Restore previous brightness, consume the press.
.BANK 3 SLOT 0
.ORG $1F6E
.SECTION "PauseStrategy" FORCE
PauseStrategy:
    lda.w $0000
    pha
    lda.b #$09
    sta.w $0000
    stz.b armyFrameReady
WaitPauseReleased:
    jsr.w StepArmyRandom
    lda.b armyFrameReady
    beq WaitPauseReleased
    lda.b armyKeyHigh
    bit.b #$10
    bne WaitPauseReleased
    stz.b armyFrameReady
WaitPausePressed:
    jsr.w StepArmyRandom
    lda.b armyFrameReady
    beq WaitPausePressed
    lda.b armyKeyHigh
    bit.b #$10
    beq WaitPausePressed
    stz.b armyFrameReady
WaitResumeReleased:
    jsr.w StepArmyRandom
    lda.b armyFrameReady
    beq WaitResumeReleased
    lda.b armyKeyHigh
    bit.b #$10
    bne WaitResumeReleased
    pla
    sta.w $0000
    ldx.w #$0000
    stx.b armyKeys
    rts
PauseStrategyEnd:
.ENDS

; Require two changes to the sampled input word.
.BANK 3 SLOT 0
.ORG $1FAE
.SECTION "WaitTwoStrategyChanges" FORCE
WaitTwoStrategyChanges:
    ldx.b armyKeys
    stx.b armyPrevious
FirstStrategyChange:
    jsr.w WaitStrategyFrame
    jsr.w TickArmyEffects
    jsr.w PulseArmyColors
    ldx.b armyPrevious
    cpx.b armyKeys
    beq FirstStrategyChange
    ldx.b armyKeys
    stx.b armyPrevious
SecondStrategyChange:
    jsr.w WaitStrategyFrame
    jsr.w TickArmyEffects
    jsr.w PulseArmyColors
    ldx.b armyPrevious
    cpx.b armyKeys
    beq SecondStrategyChange
    rts
WaitTwoStrategyChangesEnd:
.ENDS

; Start pauses unless state 80 or option 08 suppresses it.
; Wait for the NMI latch while servicing 22F4.
.BANK 3 SLOT 0
.ORG $1FD5
.SECTION "WaitStrategyFrame" FORCE
WaitStrategyFrame:
    lda.b armyKeyHigh
    bit.b #$10
    beq ClearStrategyFrame
    lda.b armyState
    bit.b #$80
    bne ClearStrategyFrame
    lda.b armyOptions
    bit.b #$08
    bne ClearStrategyFrame
    jsr.w PauseStrategy
ClearStrategyFrame:
    stz.b armyFrameReady
AwaitStrategyNmi:
    jsr.w StepArmyRandom
    lda.b armyFrameReady
    beq AwaitStrategyNmi
    rts
WaitStrategyFrameEnd:
.ENDS

; Count down A or consume existing input through release.
.BANK 3 SLOT 0
.ORG $1FF4
.SECTION "WaitStrategyPress" FORCE
WaitStrategyPress:
    ldx.b armyKeys
    bne WaitStrategyRelease
    stz.b armyKeys
    stz.b armyKeyHigh
PollStrategyPress:
    pha
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    ldx.b armyKeys
    beq ContinueStrategyPress
    pla
    bra WaitStrategyRelease
ContinueStrategyPress:
    pla
    dec a
    bne PollStrategyPress
ClearStrategyInput:
    stz.b armyKeys
    stz.b armyKeyHigh
    rts
WaitStrategyRelease:
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    ldx.b armyKeys
    bne WaitStrategyRelease
    bra ClearStrategyInput
WaitStrategyPressEnd:
.ENDS

; A frame waits, including a zero-length fast return.
.BANK 3 SLOT 0
.ORG $201F
.SECTION "DelayStrategyFrames" FORCE
DelayStrategyFrames:
    cmp.b #$00
    beq EndStrategyDelay
CountStrategyDelay:
    pha
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    pla
    dec a
    bne CountStrategyDelay
EndStrategyDelay:
    rts
DelayStrategyFramesEnd:
.ENDS

; Second NMI installed. Initialize equipment and display,
; allow pausing after the first setup waits. Evaluate the
; scenario once before entering the regular frame loop.
.BANK 3 SLOT 0
.ORG $432C
.SECTION "InitializeArmyBattle" FORCE
InitializeArmyBattle:
    lda.b #$20
    tsb.b armyOptions
    lda.b #$08
    tsb.b armyOptions
    stz.b armyState
    jsr.w InitializeArmyScreen
    lda.b #$62
    sta.l OBSEL
    lda.b #$19
    sta.l BGMODE
    sta.w $0003
    lda.b #$00
    sta.l BG12NBA
    jsr.w InitializeArmyScenario
    jsr.w SaveCaptionColors
    jsr.w SnapshotArmyScreen
    lda.b armyState
    bit.b #$80
    bne LoadArmyScenario
    lda.b #$00
    jsr.w RequestArmySet
    lda.b #$FF
    jsr.w ArmyControl82
    jsr.w ResetArmyControl
LoadArmyScenario:
    ldx.b armyScenario
    lda.l $EFC061,x
    jsr.w PlaySecondaryCaption
    jsr.w MirrorArmyLayer
    jsr.w StartArmyPresentation
    jsr.w WaitStrategyFrame
    lda.b #$08
    trb.b armyOptions
    jsr.w IntroduceArmyScenario
    jsr.w WaitStrategyFrame
    jsr.w ApplyArmyItemBonus
    jsr.w WaitStrategyFrame
    jsr.w StartArmyScript
    jsr.w WaitStrategyFrame
    jsr.w EvaluateArmyScenario
    jsr.w WaitStrategyFrame
InitializeArmyBattleEnd:
.ENDS

; Update input and order durations. Scenario mask 01 permits
; early exit on input. Two nonempty sides allow simulation.
.BANK 3 SLOT 0
.ORG $4398
.SECTION "TickArmyBattle" FORCE
TickArmyBattle:
    jsr.w WaitStrategyFrame
    jsr.w PublishArmyBands
    jsr.w UpdateArmyKeys
    jsr.w TickCaptionTimerA
    jsr.w TickArmyTimers
    jsr.w TickArmyLocks
    jsr.w AccumulateArmyOrderTime
    lda.w wArmyPartyGroups
    beq UpdateArmyDisplay
    lda.w wArmyEnemyGroups
    beq UpdateArmyDisplay
    ldx.b armyScenario
    lda.l $EFC06D,x
    bit.b #$01
    beq CheckArmyState
    ldx.b armyKeys
    beq CheckArmyState
    lda.b #$01
    sta.l wOpeningAdvance
    bra LeaveArmyBattle
CheckArmyState:
    lda.b #$80
    bit.b armyState
    bne CheckArmyFreeze
    jsr.w DispatchArmySelection
    lda.b armyState
    bit.b #$10
    bne RefreshArmyFrame
CheckArmyFreeze:
    lda.b armyOptions
    bit.b #$40
    bne RefreshArmyFrame
    lda.b armyState
    bit.b #$01
    bne TickAlternateArmy
    jsr.w StepPartyArmy
    bra RefreshArmyFrame
TickAlternateArmy:
    jsr.w StepEnemyArmy
TickArmyBattleEnd:
.ENDS

; C5 service 0C precedes the normal scenario decision.
.BANK 3 SLOT 0
.ORG $43F0
.SECTION "RefreshArmyFrame" FORCE
RefreshArmyFrame:
    jsr.w TickArmyEffects
UpdateArmyDisplay:
    jsr.w PulseArmyColors
    lda.b #$0C
    sta.l wRosterService
    jsl.l CallMenuService
    bra CheckArmyOutcome
RefreshArmyFrameEnd:
.ENDS

; Isolated Y button test. No fallthrough from
; 4400. Keep the predecessor unresolved.
.BANK 3 SLOT 0
.ORG $4402
.SECTION "TestArmyCancelKey" FORCE
TestArmyCancelKey:
    lda.b armyKeyHigh
    bit.b #$40
    bne LeaveArmyBattle
TestArmyCancelKeyEnd:
.ENDS

; An explicit exit takes priority over scripted resolution.
.BANK 3 SLOT 0
.ORG $4408
.SECTION "CheckArmyOutcome" FORCE
CheckArmyOutcome:
    lda.w wArmyExit
    beq TryArmyScript
    sta.l wStrategyResult
    bra LeaveArmyBattle
TryArmyScript:
    jsr.w EvaluateArmyScenario
    lda.l wStrategyResult
    bne LeaveArmyBattle
    jmp.w TickArmyBattle
CheckArmyOutcomeEnd:
.ENDS

; Wait for video, blank, recount and record statistics.
.BANK 3 SLOT 0
.ORG $441F
.SECTION "LeaveArmyBattle" FORCE
LeaveArmyBattle:
    jsr.w WaitStrategyFrame
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    lda.b armyState
    bit.b #$80
    bne BlankAfterArmy
    lda.b #$00
    jsr.w ArmyControl80
BlankAfterArmy:
    lda.b #$08
    tsb.b armyOptions
    jsr.w FinishArmyPresentation
    jsr.w BlankStrategyDisplay
    jsr.w CountSurvivingArmyTypes
    jsr.w RecordArmyHistory
    lda.b #$20
    trb.b armyOptions
    rts
LeaveArmyBattleEnd:
.ENDS

; Only for matching leader ID. Compare against scaled
; starting counts, saturate the first history byte.
.BANK 3 SLOT 0
.ORG $4448
.SECTION "RecordArmyHistory" FORCE
RecordArmyHistory:
    ldx.w #$0000
    lda.w $6F04
    cmp.l wPartyLeaderLong,x
    bne EndArmyHistory
    lda.w wArmyEnemyStart
    sta.b armyScale
    stz.b $64
    lda.b #$05
    jsr.w ScaleArmyPercent
    lda.w wArmyEnemyCount
    cmp.b armyScale
    beq TestPartySurvival
    bcs RecordDominantArmyOrder
TestPartySurvival:
    lda.w wArmyPartyStart
    sta.b armyScale
    stz.b $64
    lda.b #$63
    jsr.w ScaleArmyPercent
    lda.w wArmyPartyCount
    sec
    sbc.w wArmyPartyExcluded
    cmp.b armyScale
    bcc RecordDominantArmyOrder
    lda.l wArmyHistory
    clc
    adc.b #$01
    sta.l wArmyHistory
    bcc RecordDominantArmyOrder
    lda.b #$FF
    sta.l wArmyHistory
RecordArmyHistoryEnd:
.ENDS

; Six candidate word offsets. Keep earliest on equal totals,
; then saturate the corresponding persistent byte.
.BANK 3 SLOT 0
.ORG $4493
.SECTION "RecordDominantArmyOrder" FORCE
RecordDominantArmyOrder:
    rep #$20
    lda.w #$0006
    sta.b armyTemp
    ldy.w #$0000
    ldx.w #$0002
CompareArmyOrders:
    lda.w wArmyClassTicks,y
    cmp.w wArmyClassTicks,x
    bcs NextArmyDuration
    txy
NextArmyDuration:
    inx
    inx
    dec.b armyTemp
    bne CompareArmyOrders
    tya
    lsr a
    tax
    sep #$20
    lda.l wArmyHistory,x
    clc
    adc.b #$01
    sta.l wArmyHistory,x
    bcc EndArmyHistory
    lda.b #$FF
    sta.l wArmyHistory,x
EndArmyHistory:
    rts
RecordDominantArmyOrderEnd:
.ENDS

; Only while word 2A is zero. Increment a nibble-selected
; counter and the EFD789 class counter with saturation.
.BANK 3 SLOT 0
.ORG $44C8
.SECTION "AccumulateArmyOrderTime" FORCE
AccumulateArmyOrderTime:
    ldx.b $2A
    cpx.w #$0001
    bcs EndArmyTime
    lda.b #$00
    xba
    lda.w wArmyPartyOrder
    rep #$20
    pha
    asl a
    asl a
    tax
    sep #$20
    lda.b #$00
    xba
    lda.l $EFD471,x
    and.b #$0F
    rep #$20
    asl a
    tax
    lda.w wArmyOrderTicks,x
    cmp.w #$FFFF
    beq IncrementClassDuration
    inc.w wArmyOrderTicks,x
IncrementClassDuration:
    sep #$20
    plx
    lda.b #$00
    xba
    lda.l $EFD789,x
    asl a
    tax
    rep #$20
    lda.w wArmyClassTicks,x
    clc
    adc.w #$0001
    sta.w wArmyClassTicks,x
    bcc EndArmyTime
    lda.w #$FFFF
    sta.w wArmyClassTicks,x
EndArmyTime:
    sep #$20
    rts
AccumulateArmyOrderTimeEnd:
.ENDS

; Clear the result and condition bits each evaluation.
; Read an EF bank script address from the scenario record.
.BANK 3 SLOT 0
.ORG $4729
.SECTION "EvaluateArmyScenario" FORCE
EvaluateArmyScenario:
    lda.l $000400
    ora.b #$02
    sta.l $000400
    lda.b #$00
    sta.l wStrategyResult
    rep #$20
    stz.w wArmyConditions
    lda.w #$FFFF
    sta.w $7F64
    sta.w $7F66
    sta.w $7F68
    lda.w $0080
    sta.w $0082
    ldx.b armyScenario
    lda.l $EFC067,x
    sta.b armyScript
    sep #$20
    lda.b #$EF
    sta.b armyScriptBank
    ldy.w #$0000
    jsr.w InterpretArmyScript
    lda.l $000400
    and.b #$FD
    sta.l $000400
    rts
EvaluateArmyScenarioEnd:
.ENDS

; Five counters per side. Ignore bit 7 units and ensure
; class zero is represented even when none survived.
.BANK 3 SLOT 0
.ORG $4BFC
.SECTION "CountSurvivingArmyTypes" FORCE
CountSurvivingArmyTypes:
    stz.w wArmyPartyTypes
    stz.w $81EC
    stz.w $81ED
    stz.w $81EE
    stz.w $81EF
    ldx.w #$0000
    lda.w wArmyPartyStart
    sta.b armyTemp
CountPartySoldier:
    lda.w $6F31,x
    bit.b #$80
    bne NextPartySoldier
    phx
    lda.b #$00
    xba
    lda.w $6F36,x
    tax
    inc.w wArmyPartyTypes,x
    plx
NextPartySoldier:
    jsr.w NextArmyTroop
    sep #$20
    dec.b armyTemp
    bne CountPartySoldier
    lda.w wArmyPartyTypes
    bne CountEnemySoldiers
    inc.w wArmyPartyTypes
CountEnemySoldiers:
    stz.w wArmyEnemyTypes
    stz.w $81F1
    stz.w $81F2
    stz.w $81F3
    stz.w $81F4
    ldx.w #$0000
    lda.w wArmyEnemyStart
    sta.b armyTemp
CountEnemySoldier:
    lda.w $75C1,x
    bit.b #$80
    bne NextEnemySoldier
    phx
    lda.b #$00
    xba
    lda.w $75C6,x
    tax
    inc.w wArmyEnemyTypes,x
    plx
NextEnemySoldier:
    jsr.w NextArmyTroop
    sep #$20
    dec.b armyTemp
    bne CountEnemySoldier
    lda.w wArmyEnemyTypes
    bne EndArmyCount
    inc.w wArmyEnemyTypes
EndArmyCount:
    rts
CountSurvivingArmyTypesEnd:
.ENDS
