; Append an eight-byte FD:E000 to VRAM 3000 transfer
; of 0800 bytes. Service the queue before clearing blanks.
.BANK 0 SLOT 0
.ORG $1AD7
.SECTION "UploadDiagramTiles" FORCE
UploadDiagramTiles:
    ldx.b dpQueue0100Cursor
    lda.b #$88
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.w #$E000
    sta.b $03,x
    lda.w #$3000
    sta.b $01,x
    lda.w #$0800
    sta.b $06,x
    sep #$20
    lda.b #$FD
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l RunTransferFrame
UploadDiagramTilesEnd:
.ENDS

; Reset 32 tile words.
.BANK 0 SLOT 0
.ORG $1B05
.SECTION "ClearDiagramBlanks" FORCE
ClearDiagramBlanks:
    rep #$20
    ldx.w #$0000
ZeroDiagramWord:
    lda.w #$0000
    sta.w wTileBlank,x
    inx
    inx
    cpx.w #$0040
    bne ZeroDiagramWord
    sep #$20
    rts
ClearDiagramBlanksEnd:
.ENDS

; Long-call veneer for nested event dispatch.
.BANK 0 SLOT 0
.ORG $1B1A
.SECTION "PushEventLong" FORCE
PushEventLong:
    jsr.w PushOrStartEvent
    rtl
PushEventLongEnd:
.ENDS

; Long-call veneer for directory selection.
.BANK 0 SLOT 0
.ORG $1B1E
.SECTION "SelectEventLong" FORCE
SelectEventLong:
    jsr.w SelectEventRange
    rtl
SelectEventLongEnd:
.ENDS

; Action 14. Bit 80 of the region response requests a full
; field rebuild. Otherwise use the returned event.
.BANK 0 SLOT 0
.ORG $B85D
.SECTION "EnterMapService" FORCE
EnterMapService:
    ply
    lda.w $D6BE,y
    sta.w $0601
    stz.w wMenuService
    jsr.w RemoveActionAtY
    jsr.w FadeOutMosaic
    jsr.w InitializeDisplayAndQueues
    jsl.l CallMapService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w InitializeDisplayAndQueues
    lda.w wMapRegionReturn
    bit.b #$80
    beq QueueMapServiceResult
    jsr.w RebuildFieldAfterMode
    rts
EnterMapServiceEnd:
.ENDS

; Restore timing and pass the pair to field dispatch.
.BANK 0 SLOT 0
.ORG $B88F
.SECTION "QueueMapServiceResult" FORCE
QueueMapServiceResult:
    jsr.w InitializeDisplayAndQueues
    jsr.w InitializeFieldDisplay
    lda.w $D2E3
    jsl.l LoadBlockSetLong
    jsl.l InitializeByteScanlines
    lda.b #$00
    sta.b dpDisplayControl
    jsr.w ShowBlackBackdrop
    jsr.w EnableNmiAndWait
    rep #$20
    lda.w wMapEvent
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    sep #$20
    jsr.w ProcessFieldActions
    jsr.w TickEventVm
    rts
QueueMapServiceResultEnd:
.ENDS

; Extended action 64, first scratch byte is the option.
; Honor the separate opening exit latch before display setup.
.BANK 0 SLOT 0
.ORG $B8BE
.SECTION "EnterAutoMapService" FORCE
EnterAutoMapService:
    ply
    jsr.w RemoveActionAtY
    lda.b #$01
    sta.w wMenuService
    lda.w wEventScratch
    sta.w $0601
    jsr.w FadeOutMosaic
    jsr.w InitializeDisplayAndQueues
    jsl.l CallMapService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w InitializeDisplayAndQueues
    stz.w wSkipFadeIn
    jsr.w InitializeFieldDisplay
    lda.w wAlternateOpening
    beq RestoreAutoMap
    lda.w wOpeningAdvance
    beq RestoreAutoMap
    jml.l RestartFromOpening
RestoreAutoMap:
    jsl.l InitializeByteScanlines
    stz.w wSkipFadeOut
    stz.w wFadeRequest
    stz.w wSuppressFades
    stz.w wActionReady
    inc.w wEventFadeBusy
    jsr.w ResetFieldBufferAndSlots
    jsl.l ClearB000PageLong
    jsl.l ResetBandClocks
    jsr.w InvalidateSpriteList
    jsr.w InitializeWordScanlines
    jsr.w HideAllSprites
    jsr.w ClearVram6000
    jsr.w ShowBlackBackdrop
    jsr.w EnableNmiAndWait
    rts
EnterAutoMapServiceEnd:
.ENDS

; Extended 17 invokes C5 service 09. Restore the current
; field after formation selection.
.BANK 0 SLOT 0
.ORG $BAC9
.SECTION "OpenTournamentBoard" FORCE
OpenTournamentBoard:
    ply
    jsr.w RemoveActionAtY
    jsr.w SaveActorSnapshot
    lda.b #$09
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
    jsr.w ResumeLocalTrade
    rts
OpenTournamentBoardEnd:
.ENDS

; Extended 19. Wait for the request byte to clear, submit
; two FF commands and transfer to EA:8000.
.BANK 0 SLOT 0
.ORG $BAF4
.SECTION "EnterSceneService" FORCE
EnterSceneService:
    ply
    jsr.w RemoveActionAtY
    lda.b #$01
    sta.w $D000
    jsr.w WaitFieldSoundPort
WaitForSceneService:
    lda.w $1C00
    bne WaitForSceneService
    lda.b #$10
    sta.w $1C00
    lda.b #$00
    sta.w $1C10
    lda.b #$54
    sta.w $1C01
    jsl.l SubmitBlankedCommand
    lda.b #$80
    sta.w $1C00
    lda.b #$00
    sta.w $1C01
    lda.b #$FF
    sta.w $1C02
    jsl.l SubmitEventMailbox
    jsr.w SaveActorSnapshot
    jsl.l WaitForVBlank
    jsr.w InitializeDisplayAndQueues
    jsl.l InstallEaVideoHandler
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w InitializeDisplayAndQueues
    jsr.w ResumeLocalTrade
    jsl.l WaitForVBlank
    stz.w wMapMode
    rts
EnterSceneServiceEnd:
.ENDS

; Extended 1A. C3 mode 10 takes a caption number from
; the shared index selected by event AE4.
.BANK 0 SLOT 0
.ORG $BB54
.SECTION "EnterStrategyCaption" FORCE
EnterStrategyCaption:
    ply
    jsr.w RemoveActionAtY
    jsl.l WaitForVBlank
    jsr.w InitializeDisplayAndQueues
    lda.b #$10
    sta.w wStrategyMode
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
    jsr.w ResumeLocalTrade
    rts
EnterStrategyCaptionEnd:
.ENDS

; Extended 1B. AF1 transfers to C2:0006. Any return
; would reach the self-loop at BB98.
.BANK 0 SLOT 0
.ORG $BB7C
.SECTION "EnterFinalBattleService" FORCE
EnterFinalBattleService:
    ply
    jsr.w RemoveActionAtY
    jsl.l WaitForVBlank
    jsr.w InitializeDisplayAndQueues
    jsl.l StaffService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
HaltAfterFinalService:
    bra HaltAfterFinalService
EnterFinalBattleServiceEnd:
.ENDS

; Extended 16 selects menu service 07.
.BANK 0 SLOT 0
.ORG $BB9A
.SECTION "EnterMenuSeven" FORCE
EnterMenuSeven:
    ply
    jsr.w RemoveActionAtY
    jsr.w SaveActorSnapshot
    lda.b #$07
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
EnterMenuSevenEnd:
.ENDS

; Action 1B passes one option to service 08.
.BANK 0 SLOT 0
.ORG $BBC5
.SECTION "EnterFieldShop" FORCE
EnterFieldShop:
    ply
    lda.w $D6BE,y
    sta.l wRosterLookup
    jsr.w RemoveActionAtY
    jsr.w SaveActorSnapshot
    lda.b #$08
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
EnterFieldShopEnd:
.ENDS

; Extended 4E uses the standard graphics upload.
.BANK 0 SLOT 0
.ORG $CDC5
.SECTION "RestoreDiagramTiles" FORCE
RestoreDiagramTiles:
    ply
    jsr.w RemoveActionAtY
    inc.b dpAlternateVramClear
    jsr.w ClearBg3Vram
    jsl.l RunTransferFrame
    jsr.w LoadFieldTextTiles
    jsl.l RunTransferFrame
    stz.b dpAlternateVramClear
    rts
RestoreDiagramTilesEnd:
.ENDS

; Extended 4D switches to the diagram tiles across two
; transfer frames. Used by formation lessons and army cards.
.BANK 0 SLOT 0
.ORG $CDDC
.SECTION "ShowDiagramTiles" FORCE
ShowDiagramTiles:
    ply
    jsr.w RemoveActionAtY
    inc.b dpAlternateVramClear
    jsr.w ClearBg3Vram
    jsl.l RunTransferFrame
    jsr.w UploadDiagramTiles
    jsl.l RunTransferFrame
    stz.b dpAlternateVramClear
    rts
ShowDiagramTilesEnd:
.ENDS

; Static alternate entry for a valid actor.
.BANK 0 SLOT 0
.ORG $CDF3
.SECTION "TestActorService" FORCE
TestActorService:
    ply
    jsr.w RemoveActionAtY
    jsr.w ResolveFieldActor
    cpx.w #$FFFF
    beq NoActorService
    jsl.l AnimateActorLayer
    rts
TestActorServiceEnd:
.ENDS

; Extended 4F. Skip the long call on FFFF.
.BANK 0 SLOT 0
.ORG $CE04
.SECTION "RunActorService" FORCE
RunActorService:
    ply
    jsr.w RemoveActionAtY
    jsr.w ResolveFieldActor
    cpx.w #$FFFF
    beq NoActorService
    jsl.l DrawActorOnMap
    rts
NoActorService:
    rts
RunActorServiceEnd:
.ENDS
