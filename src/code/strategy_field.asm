; Action 15 supplies a scenario. A nonzero exit request
; during the alternate opening returns to the title path.
.BANK 0 SLOT 0
.ORG $B92C
.SECTION "StartArmyScenario" FORCE
StartArmyScenario:
    ply
    lda.w $D6BE,y
    sta.w wStrategyIndex
    jsr.w RemoveActionAtY
    lda.b #$80
    sta.w wStrategyMode
    jsr.w SaveActorSnapshot
    jsr.w FadeOutMosaic
    jsr.w InitializeDisplayAndQueues
    jsl.l EnterStrategyMode
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w InitializeDisplayAndQueues
    jsr.w InitializeFieldDisplay
    lda.w wAlternateOpening
    beq ResumeAfterArmy
    lda.w wOpeningAdvance
    beq ResumeAfterArmy
    jml.l RestartFromOpening
ResumeAfterArmy:
    jsl.l InitializeByteScanlines
    lda.b #$00
    sta.b dpDisplayControl
    jsr.w ShowBlackBackdrop
    jsr.w EnableNmiAndWait
    rts
StartArmyScenarioEnd:
.ENDS

; Extended action 18 uses the VM scratch pair instead of
; a queue operand. A 40 response skips event enqueue.
.BANK 0 SLOT 0
.ORG $B978
.SECTION "ShowAutomaticRegion" FORCE
ShowAutomaticRegion:
    ply
    jsr.w RemoveActionAtY
    lda.b #$20
    sta.w wStrategyMode
    lda.w wEventScratch
    sta.w wStrategyIndex
    lda.w $EF01
    sta.w wStrategyEvent
    jsr.w SaveActorSnapshot
    jsr.w FadeOutMosaic
    jsr.w InitializeDisplayAndQueues
    jsl.l EnterStrategyMode
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w InitializeDisplayAndQueues
    lda.w wStrategyMode
    cmp.b #$40
    bne QueueRegionDecision
    jsr.w RebuildFieldAfterMode
    rts
ShowAutomaticRegionEnd:
.ENDS

; Action 16 selects a region. On cancellation restore field.
.BANK 0 SLOT 0
.ORG $B9B5
.SECTION "ShowWorldRegions" FORCE
ShowWorldRegions:
    ply
    lda.w $D6BE,y
    sta.w wStrategyIndex
    jsr.w RemoveActionAtY
    stz.w wStrategyMode
    jsr.w SaveActorSnapshot
    jsr.w FadeOutMosaic
    jsr.w InitializeDisplayAndQueues
    jsl.l EnterStrategyMode
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w InitializeDisplayAndQueues
    lda.w wStrategyMode
    cmp.b #$40
    bne QueueRegionDecision
    jsr.w RebuildFieldAfterMode
    rts
ShowWorldRegionsEnd:
.ENDS

; Restore the field and pass the event word through the
; same queue processor used for local interactions.
.BANK 0 SLOT 0
.ORG $B9EA
.SECTION "QueueRegionDecision" FORCE
QueueRegionDecision:
    jsr.w InitializeDisplayAndQueues
    jsr.w InitializeFieldDisplay
    jsl.l InitializeByteScanlines
    lda.w $D2E3
    jsl.l LoadBlockSetLong
    lda.b #$00
    sta.b dpDisplayControl
    jsr.w ShowBlackBackdrop
    jsr.w EnableNmiAndWait
    rep #$20
    lda.w wStrategyEvent
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    sep #$20
    jsr.w ProcessFieldActions
    jsr.w TickEventVm
    rts
QueueRegionDecisionEnd:
.ENDS

; Alternate 80 entry. Static, caller still unconfirmed.
.BANK 0 SLOT 0
.ORG $BA19
.SECTION "StartArmyAndRefresh" FORCE
StartArmyAndRefresh:
    ply
    lda.w $D6BE,y
    sta.w wStrategyIndex
    jsr.w RemoveActionAtY
    lda.b #$80
    sta.w wStrategyMode
    jsr.w SaveActorSnapshot
    jsr.w FadeOutMosaic
    jsr.w InitializeDisplayAndQueues
    jsl.l EnterStrategyMode
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w InitializeDisplayAndQueues
    jsr.w RebuildFieldAfterMode
    rts
StartArmyAndRefreshEnd:
.ENDS

; Extended action 10 hands off to the C4 task loop.
; Reestablish D=0 and DBR=7E after return.
.BANK 0 SLOT 0
.ORG $BA49
.SECTION "EnterTradeSession" FORCE
EnterTradeSession:
    ply
    jsr.w RemoveActionAtY
    jsr.w SaveActorSnapshot
    jsr.w FadeOutMosaic
    jsr.w InitializeDisplayAndQueues
    jsl.l EnterTradeEngine
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w InitializeDisplayAndQueues
    jsr.w RebuildFieldAfterMode
    rts
EnterTradeSessionEnd:
.ENDS

; Action 1C enters screen 0A with a one-byte selector.
; AAE choice two reaches this via event AB0.
.BANK 0 SLOT 0
.ORG $BA6E
.SECTION "OpenTrainingOptions" FORCE
OpenTrainingOptions:
    ply
    lda.w $D6BE,y
    sta.l $7E0601
    jsr.w RemoveActionAtY
    jsr.w SaveActorSnapshot
    lda.b #$0A
    sta.l wRosterService
    jsr.w FadeOutMosaic
    jsr.w InitializeDisplayAndQueues
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w InitializeDisplayAndQueues
    jsr.w ResumeMenuField
    rts
OpenTrainingOptionsEnd:
.ENDS
