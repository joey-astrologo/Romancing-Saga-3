; Consume the top three mask bits in order, then the final action.
; Stop on exit and clear the execution latch.
.BANK 2 SLOT 0
.ORG $62AA
.SECTION "ResolveDeferredCommands" FORCE
ResolveDeferredCommands:
    lda.b battleFlags
    bit.b #$01
    bne ResolveDeferredCommandsAt37
    lda.b battleDeferredMask
    beq ResolveDeferredCommandsAt34
    lda.b battleActionBits
    ora.b #$01
    sta.b battleActionBits
    ldx.w #$0000
ResolveDeferredCommandsLoop13:
    asl.b battleDeferredMask
    bcs RunDeferredSlot
ResolveDeferredCommandsLoop17:
    lda.b battleFlags
    bit.b #$01
    bne ResolveDeferredCommandsAt37
    inx
    inx
    cpx.w #$0006
    bne ResolveDeferredCommandsLoop13
    asl.b battleDeferredMask
    bcc ResolveDeferredCommandsAt34
    jsr.w RunFinalCommand
    jsr.w CheckLastMemberAction
    lda.b battleFlags
    bit.b #$01
    bne ResolveDeferredCommandsAt37
ResolveDeferredCommandsAt34:
    jsr.w TryScheduledEnemyExit
ResolveDeferredCommandsAt37:
    stz.b battleDeferredMask
    lda.b battleActionBits
    and.b #$FE
    sta.b battleActionBits
    rts
ResolveDeferredCommandsEnd:
.ENDS

; Read one of three command pointers. Skip an incapacitated subject.
.BANK 2 SLOT 0
.ORG $62EA
.SECTION "RunDeferredSlot" FORCE
RunDeferredSlot:
    phx
    rep #$20
    lda.w wBattleDeferred,x
    sta.b battleCommand
    sep #$20
    jsr.w LocateCommandActor
    ldy.w #$0005
    lda (battleActor),y
    bne RunDeferredSlotAt29
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne RunDeferredSlotAt29
    jsr.w LocateBattleAction
    jsr.w RefreshCommandTarget
    jsr.w RunExtraCommand
    jsr.w CheckLastMemberAction
RunDeferredSlotAt29:
    plx
    bra ResolveDeferredCommandsLoop17
RunDeferredSlotEnd:
.ENDS

; Resolve the final command against the nearest active rectangle.
.BANK 2 SLOT 0
.ORG $6316
.SECTION "RunFinalCommand" FORCE
RunFinalCommand:
    ldx.w wBattleFinalCommand
    stx.b battleCommand
    jsr.w LocateCommandActor
    jsr.w LocateBattleAction
    jsr.w ChooseFrontTarget
    jsr.w RunExtraCommand
    rts
RunFinalCommandEnd:
.ENDS

; Encounter 0400 with one standing member can force ID 1F
; to execute action 94 against the first enemy.
.BANK 2 SLOT 0
.ORG $6328
.SECTION "CheckLastMemberAction" FORCE
CheckLastMemberAction:
    rep #$20
    lda.b battleEncounterFlags
    bit.w #$0400
    sep #$20
    beq CheckLastMemberActionAt8A
    lda.b battleFlags
    bit.b #$01
    bne CheckLastMemberActionAt8A
    lda.b battlePartyStanding
    cmp.b #$01
    bne CheckLastMemberActionAt8A
    ldx.w #$2280
    stx.b battleActor
    lda.b #$00
    sta.b battleCommandSide
CheckLastMemberActionLoop20:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne CheckLastMemberActionAt3B
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$80
    bne CheckLastMemberActionAt3B
    ldy.w #$0000
    lda (battleActor),y
    cmp.b #$1F
    beq CheckLastMemberActionAt51
CheckLastMemberActionAt3B:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleCommandSide
    lda.b battleCommandSide
    cmp.b battlePartySize
    bne CheckLastMemberActionLoop20
    bra CheckLastMemberActionAt8A
CheckLastMemberActionAt51:
    lda.b battleActionBits
    ora.b #$01
    sta.b battleActionBits
    lda.b battleWindowFlags
    ora.b #$20
    sta.b battleWindowFlags
    jsr.w LocateIndividualCommand
    ldy.w #$0005
    lda.b #$80
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$00
    sta (battleCommand),y
    ldy.w #$0008
    lda.b #$94
    sta (battleCommand),y
    jsr.w LocateBattleAction
    jsr.w LocateCommandTarget
    jsr.w RunExtraCommand
    lda.b battleActionBits
    and.b #$EE
    sta.b battleActionBits
    lda.b battleWindowFlags
    and.b #$DF
    sta.b battleWindowFlags
CheckLastMemberActionAt8A:
    rts
CheckLastMemberActionEnd:
.ENDS

; Modes 0F and 13 can end combat on the prescribed round
; after an optional action. Supply outcome four if none is set.
.BANK 2 SLOT 0
.ORG $63B3
.SECTION "TryScheduledEnemyExit" FORCE
TryScheduledEnemyExit:
    lda.w wBattleMode
    cmp.b #$0F
    beq TryScheduledEnemyExitAt0B
    cmp.b #$13
    bne TryScheduledEnemyExitAt7F
TryScheduledEnemyExitAt0B:
    lda.w wBattleListParamA
    cmp.b #$FF
    beq TryScheduledEnemyExitAt7F
    cmp.b battleRound
    bne TryScheduledEnemyExitAt7F
    ldx.w #$1597
    stx.b battleCommand
    ldx.w #$2000
    stx.b battleActor
    ldy.w #$0047
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    lda.w wBattleListParamB
    cmp.b #$FF
    beq TryScheduledEnemyExitAt6B
    ldy.w #$0008
    sta (battleCommand),y
    cmp.b #$AA
    bcc TryScheduledEnemyExitAt4A
    cmp.b #$D4
    bcs TryScheduledEnemyExitAt4A
    ldy.w #$0007
    lda.b #$01
    sta (battleCommand),y
    jsr.w EncodeSpellSchool
    bra TryScheduledEnemyExitAt51
TryScheduledEnemyExitAt4A:
    ldy.w #$0007
    lda.b #$00
    sta (battleCommand),y
TryScheduledEnemyExitAt51:
    jsr.w LocateBattleAction
    ldy.w #$0005
    lda.b #$FF
    sta (battleCommand),y
    jsl.l SetEnemyCommandSide
    jsr.w RetargetCommand
    jsr.w RunExtraCommand
    lda.b battleOutcome
    cmp.b #$FF
    bne TryScheduledEnemyExitAt73
TryScheduledEnemyExitAt6B:
    lda.b #$04
    sta.b battleOutcome
    lda.b #$00
    sta.b battleOutcomeSide
TryScheduledEnemyExitAt73:
    lda.b battleFlags
    ora.b #$01
    sta.b battleFlags
    lda.b feVideoFlags
    ora.b #$01
    sta.b feVideoFlags
TryScheduledEnemyExitAt7F:
    rts
TryScheduledEnemyExitEnd:
.ENDS

; Mode 12 can execute D9 followed by D6 or D7 at stage-specific rates.
.BANK 2 SLOT 0
.ORG $6433
.SECTION "TryScenarioActionPair" FORCE
TryScenarioActionPair:
    lda.w wBattleMode
    cmp.b #$12
    bne TryScenarioActionPairAt81
    lda.b battleFlags
    bit.b #$01
    bne TryScenarioActionPairAt81
    ldx.w #$1597
    stx.b battleCommand
    ldx.w #$2000
    stx.b battleActor
    lda.w wBattlePattern
    cmp.b #$00
    bne TryScenarioActionPairAt22
    lda.b #$08
    bra TryScenarioActionPairAt28
TryScenarioActionPairAt22:
    cmp.b #$01
    bne TryScenarioActionPairAt43
    lda.b #$04
TryScenarioActionPairAt28:
    sta.b battleRandomHigh
    lda.b #$01
    sta.b battleRandomLow
    lda.w wBattleStageFlags
    cmp.b #$0F
    beq TryScenarioActionPairAt81
    jsr.w RollBattleRange
    lda.b battleRandomLow
    cmp.w wBattleStageRollA
    beq TryScenarioActionPairAt65
    bcc TryScenarioActionPairAt65
    bra TryScenarioActionPairAt81
TryScenarioActionPairAt43:
    cmp.b #$02
    bne TryScenarioActionPairAt4B
    lda.b #$08
    bra TryScenarioActionPairAt51
TryScenarioActionPairAt4B:
    cmp.b #$03
    bne TryScenarioActionPairAt81
    lda.b #$04
TryScenarioActionPairAt51:
    sta.b battleRandomHigh
    lda.b #$01
    sta.b battleRandomLow
    jsr.w RollBattleRange
    lda.b battleRandomLow
    cmp.w wBattleStageRollB
    beq TryScenarioActionPairAt69
    bcc TryScenarioActionPairAt69
    bra TryScenarioActionPairAt81
TryScenarioActionPairAt65:
    lda.b #$D6
    bra TryScenarioActionPairAt6B
TryScenarioActionPairAt69:
    lda.b #$D7
TryScenarioActionPairAt6B:
    pha
    lda.b #$D9
    sta.b battleActionID
    lda.b #$00
    sta.b battleTargetTag
    jsr.w ExecuteScenarioAction
    pla
    sta.b battleActionID
    lda.b #$80
    sta.b battleTargetTag
    jsr.w ExecuteScenarioAction
TryScenarioActionPairAt81:
    rts
TryScenarioActionPairEnd:
.ENDS

; Build one command from the first enemy with target F3 and action 42.
.BANK 2 SLOT 0
.ORG $64B5
.SECTION "ExecuteScenarioAction" FORCE
ExecuteScenarioAction:
    ldy.w #$0000
    lda.b #$80
    sta (battleCommand),y
    ldy.w #$0005
    lda.b battleTargetTag
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$00
    sta (battleCommand),y
    ldy.w #$0008
    lda.b battleActionID
    sta (battleCommand),y
    jsr.w LocateBattleAction
    jsr.w LocateCommandTarget
    jsr.w RunExtraCommand
    rts
ExecuteScenarioActionEnd:
.ENDS

; Run the normal effect, participant, result, display and formation phases.
.BANK 2 SLOT 0
.ORG $64DB
.SECTION "RunExtraCommand" FORCE
RunExtraCommand:
    jsr.w PrepareActionEffect
    jsr.w FinalizeCommandActors
    jsr.w FillTargetFlags
    jsr.w PresentCommandResult
    jsr.w RefreshBattleFormation
    rts
RunExtraCommandEnd:
.ENDS

; Among bounds tagged 81 prefer the smallest left edge on the party side
; or the largest right edge on the enemy side.
.BANK 2 SLOT 0
.ORG $64EB
.SECTION "ChooseFrontTarget" FORCE
ChooseFrontTarget:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne ChooseFrontTargetAt16
    lda.b #$00
    pha
    lda.b #$80
    pha
    lda.b battleEnemyCount
    ldx.w #$1681
    bra ChooseFrontTargetAt21
ChooseFrontTargetAt16:
    lda.b #$FF
    pha
    lda.b #$00
    pha
    lda.b battlePartySize
    ldx.w #$164B
ChooseFrontTargetAt21:
    sta.b battleWorkA
    pla
    sta.b battleWorkB
    pla
    sta.b battleWorkC
    ldy.w #$0005
    lda.b battleWorkB
    sta (battleCommand),y
    stx.b battleSlot
ChooseFrontTargetLoop32:
    ldy.w #$0000
    lda (battleSlot),y
    cmp.b #$81
    bne ChooseFrontTargetAt67
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne ChooseFrontTargetAt4F
    ldy.w #$0004
    lda (battleSlot),y
    cmp.b battleWorkC
    bcs ChooseFrontTargetAt67
    bra ChooseFrontTargetAt5A
ChooseFrontTargetAt4F:
    ldy.w #$0006
    lda (battleSlot),y
    cmp.b battleWorkC
    beq ChooseFrontTargetAt67
    bcc ChooseFrontTargetAt67
ChooseFrontTargetAt5A:
    sta.b battleWorkC
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$80
    ora.b battleWorkB
    sta (battleCommand),y
ChooseFrontTargetAt67:
    rep #$20
    lda.b battleSlot
    clc
    adc.w #$0009
    sta.b battleSlot
    sep #$20
    inc.b battleWorkB
    dec.b battleWorkA
    bne ChooseFrontTargetLoop32
    jsr.w LocateCommandTarget
    rts
ChooseFrontTargetEnd:
.ENDS

; Compare party size with three active counts to decide the high flag.
.BANK 2 SLOT 0
.ORG $6568
.SECTION "RefreshBattleFormation" FORCE
RefreshBattleFormation:
    lda.b battlePartySize
    cmp.b battlePartyEligible
    bne RefreshBattleFormationAt0E
    cmp.b battlePartyStanding
    bne RefreshBattleFormationAt0E
    cmp.b battlePartyInitial
    beq RefreshBattleFormationAt14
RefreshBattleFormationAt0E:
    lda.b battleFormation
    ora.b #$80
    bra RefreshBattleFormationAt18
RefreshBattleFormationAt14:
    lda.b battleFormation
    and.b #$7F
RefreshBattleFormationAt18:
    sta.b battleFormation
    jsr.w ApplyFormationSpeed
    rts
RefreshBattleFormationEnd:
.ENDS

; A broken formation restores saved speed. Otherwise apply at most
; three quarters of the saved byte as a bonus or penalty.
.BANK 2 SLOT 0
.ORG $6586
.SECTION "ApplyFormationSpeed" FORCE
ApplyFormationSpeed:
    ldx.b battleActor
    phx
    ldx.w #$2280
    stx.b battleActor
    lda.b battleFormation
    and.b #$7F
    sta.b battleRandomLow
    lda.b #$0B
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$68CB
    sta.b battleNamePtr
    sep #$20
    lda.b #$FE
    sta.b $AC
    lda.b battleFormation
    bit.b #$80
    bne ApplyFormationSpeedAt32
    ldy.w #$000A
    lda [battleNamePtr],y
    sta.b battleFormationEffect
ApplyFormationSpeedAt32:
    lda.b battlePartySize
ApplyFormationSpeedLoop34:
    pha
    lda.b battleFormation
    bit.b #$80
    beq ApplyFormationSpeedAt44
    ldy.w #$000A
    lda.b #$00
    sta (battleActor),y
    bra ApplyFormationSpeedAt7F
ApplyFormationSpeedAt44:
    ldy.w #$0005
    lda [battleNamePtr],y
    ldy.w #$000A
    sta (battleActor),y
    and.b #$03
    beq ApplyFormationSpeedAt7F
    sta.b battleRandomLow
    ldy.w #$0069
    lda (battleActor),y
    lsr a
    lsr a
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldy.w #$000A
    lda (battleActor),y
    bit.b #$04
    bne ApplyFormationSpeedAt75
    ldy.w #$0069
    lda (battleActor),y
    clc
    adc.b battleDividend
    bra ApplyFormationSpeedAt84
ApplyFormationSpeedAt75:
    ldy.w #$0069
    lda (battleActor),y
    sec
    sbc.b battleDividend
    bra ApplyFormationSpeedAt84
ApplyFormationSpeedAt7F:
    ldy.w #$0069
    lda (battleActor),y
ApplyFormationSpeedAt84:
    ldy.w #$0020
    sta (battleActor),y
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    inc.b battleNamePtr
    sep #$20
    pla
    dec a
    bne ApplyFormationSpeedLoop34
    plx
    stx.b battleActor
    rts
ApplyFormationSpeedEnd:
.ENDS

; Only party actions at or above 0D present an item before clearing bit two.
.BANK 2 SLOT 0
.ORG $6625
.SECTION "ShowPendingItemNotice" FORCE
ShowPendingItemNotice:
    lda.b battleEffectFlags
    bit.b #$02
    beq ShowPendingItemNoticeAt26
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne ShowPendingItemNoticeAt26
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$0D
    bcc ShowPendingItemNoticeAt26
    ldy.w #$000A
    lda (battleCommand),y
    sta.b battleItemId
    jsr.w ShowBattleItemNotice
    jsl.l ResetBattleLayer
ShowPendingItemNoticeAt26:
    lda.b battleEffectFlags
    and.b #$FD
    sta.b battleEffectFlags
    rts
ShowPendingItemNoticeEnd:
.ENDS
