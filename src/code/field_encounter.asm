; Action 19 passes its own ID as scenario.
.BANK 0 SLOT 0
.ORG $BFA8
.SECTION "RequestBattleNineteen" FORCE
RequestBattleNineteen:
    lda.b #$19
    sta.w wBattleScenario
    bra CheckBattleSuppression
RequestBattleNineteenEnd:
.ENDS

; Action 18 does likewise and keeps the zero-length branch.
.BANK 0 SLOT 0
.ORG $BFAF
.SECTION "RequestBattleEighteen" FORCE
RequestBattleEighteen:
    lda.b #$18
    sta.w wBattleScenario
    bra CheckBattleSuppression
RequestBattleEighteenEnd:
.ENDS

; When D0A4 is set require request bit 10. A suppressed
; request only retires its packet.
.BANK 0 SLOT 0
.ORG $BFB6
.SECTION "CheckBattleSuppression" FORCE
CheckBattleSuppression:
    lda.w wEncounterSuppress
    beq PrepareEncounterActors
    lda.w wBattleRequest
    and.b #$10
    bne PrepareEncounterActors
    ply
    jsr.w RemoveActionAtY
    rts
CheckBattleSuppressionEnd:
.ENDS

; Flush pending actions. Metadata FF uses the lead and
; opposite facing. Otherwise index the contact actor by
; slot times 64, with the same fallback for facing >= 4.
.BANK 0 SLOT 0
.ORG $BFC7
.SECTION "PrepareEncounterActors" FORCE
PrepareEncounterActors:
    ply
    stz.w wActionQueueOffset
    stz.w $D6BC
    lda.b #$FF
    sta.w wActionQueue
    inc.w wEventFadeBusy
    lda.w wActionMetadataHigh,y
    sta.w wBattleEventByte
    lda.w wActionMetadata,y
    sta.w wBattleContactSlot
    cmp.b #$FF
    bne PrepareEncounterActorsAt41
    lda.w wObjectFacing
    and.b #$03
    eor.b #$01
    sta.w wBattleContactFacing
    phy
    stz.b dpRunActive
    lda.w wObjectSpeeds
    ldy.w #$0000
    jsr.w SetObjectPace
    lda.w wObjectStepWidth
    sta.w wObjectRepeat
    ply
    ldx.w #$0000
    bra SetEncounterContext
PrepareEncounterActorsAt41:
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tax
    sep #$20
    lda.w wObjectFacing,x
    cmp.b #$04
    bcc PrepareEncounterActorsAt5F
    lda.w wObjectFacing
    and.b #$03
    eor.b #$01
    sta.w wBattleContactFacing
    bra SetEncounterContext
PrepareEncounterActorsAt5F:
    and.b #$03
    sta.w wBattleContactFacing
PrepareEncounterActorsEnd:
.ENDS

; Select backdrop by floor, copy encounter and map flags,
; and record lead direction and a pace change corrected for
; the slope bit. Request bit 10 bypasses the normal cue.
.BANK 0 SLOT 0
.ORG $C02B
.SECTION "SetEncounterContext" FORCE
SetEncounterContext:
    lda.w wObjectFloorFlags,x
    rep #$20
    and.w #$0003
    tax
    sep #$20
    lda.w wFieldBackdrop,x
    sta.w wBattleBackdrop
    lda.w wFieldBattleFlags
    sta.w wBattleMapFlags
    lda.w wActionSecond,y
    sta.w wBattleEncounter
    lda.w wObjectFacing
    and.b #$03
    sta.w wBattleLeadFacing
    stz.w wBattlePaceChanged
    lda.w wObjectSpeeds
    cmp.w wObjectPace
    beq SetEncounterContextAt45
    lda.w wObjectSlope
    and.b #$90
    cmp.b #$10
    bne SetEncounterContextAt42
    lda.w wObjectSpeeds
    dec a
    cmp.w wObjectPace
    beq SetEncounterContextAt45
SetEncounterContextAt42:
    inc.w wBattlePaceChanged
SetEncounterContextAt45:
    stz.w wActionQueueOffset
    stz.w $D6BC
    lda.b #$FF
    sta.w wActionQueue
    lda.w wBattleRequest
    and.b #$10
    bne RunEncounterBank
    lda.w wActionMetadata,y
    cmp.b #$20
    bcc SetEncounterContextAt60
    lda.b #$00
SetEncounterContextAt60:
    pha
SetEncounterContextLoop61:
    lda.w wSoundCommand
    bne SetEncounterContextLoop61
    lda.b #$8E
    sta.w wSoundCommand
    lda.b #$01
    sta.w wSoundArgument
    jsl.l SubmitEventMailbox
    lda.b #$FF
    jsr.w SendFieldLevel
    lda.b #$46
    jsr.w SendFieldCue
    pla
    jsl.l BeginEncounterZoom
SetEncounterContextEnd:
.ENDS

; Clear field display state and call C2. Restore D and DBR
; on return. A pair of opening flags can force a restart.
.BANK 0 SLOT 0
.ORG $C0AE
.SECTION "RunEncounterBank" FORCE
RunEncounterBank:
    jsr.w InitializeDisplayAndQueues
    jsl.l BattleServices
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    stz.w $D09F
    jsr.w InitializeDisplayAndQueues
    lda.w wAlternateOpening
    beq RestoreEncounterField
    lda.w wOpeningAdvance
    beq RestoreEncounterField
    jsr.w InitializeFieldDisplay
    jml.l RestartFromOpening
RunEncounterBankEnd:
.ENDS

; Restore field state and correct the secondary scroll origin
; for arrival mode 20. Normally enqueue event 0408.
.BANK 0 SLOT 0
.ORG $C0D9
.SECTION "RestoreEncounterField" FORCE
RestoreEncounterField:
    jsr.w ResumeLocalTrade
    lda.w wNextMapByte
    and.b #$30
    cmp.b #$20
    bne RestoreEncounterFieldAt1B
    lda.b #$0E
    sta.w $D77B
    rep #$20
    lda.w #$FFFC
    sta.w wScrollLowerX
    sep #$20
RestoreEncounterFieldAt1B:
    lda.w wBattleRequest
    and.b #$10
    bne RestoreEncounterFieldAt2F
    rep #$20
    lda.w #$0408
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    sep #$20
RestoreEncounterFieldAt2F:
    rts
RestoreEncounterFieldEnd:
.ENDS
