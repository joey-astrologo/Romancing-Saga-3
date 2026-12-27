; Action 0F with one-byte option. Use the full fade restore.
.BANK 0 SLOT 0
.ORG $BBF7
.SECTION "EnterMenuSix" FORCE
EnterMenuSix:
    ply
    lda.w $D6BE,y
    sta.l $7E0601
    jsr.w RemoveActionAtY
    jsr.w SaveActorSnapshot
    lda.b #$06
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
EnterMenuSixEnd:
.ENDS

; Action 13 supplies town ID. Unlike extended action 10,
; this path restores the existing field via BE47.
.BANK 0 SLOT 0
.ORG $BC29
.SECTION "BeginLocalTrade" FORCE
BeginLocalTrade:
    ply
    lda.w $D6BE,y
    sta.w wTradeLocation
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
    jsr.w ResumeLocalTrade
    rts
BeginLocalTradeEnd:
.ENDS

; Restore the map and previous tile from party state.
; Reinitialize objects, display and palette, then release
; the busy flag and mark the action queue ready.
.BANK 0 SLOT 0
.ORG $BDB2
.SECTION "RebuildFieldAfterMode" FORCE
RebuildFieldAfterMode:
    stz.w wSkipFadeIn
RebuildFieldBody:
    jsr.w InitializeFieldDisplay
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
    lda.w wStoryDefaults
    sta.w wCurrentPlace
    lda.b #$00
    sta.w wPreviousLocation
    lda.w $F549
    sta.w $FE03
    lda.w $F54A
    sta.w $FE04
    rep #$20
    lda.w $F547
    sta.w $FE01
    lda.w wSavedFieldMap
    sta.w wFieldMap
    sep #$20
    jsr.w LoadFieldMap
    jsr.w ResetSpriteSlots
    jsr.w RestoreActorSnapshot
    jsr.w InitializeMapOccupancy
    jsr.w InitializeFieldCamera
    jsr.w LoadLeadTerrain
    jsr.w InitializeMapLeader
    jsr.w SetMapBgMode
    jsl.l LoadFieldMarkerTiles
    jsr.w ApplyMapSpriteFlag
    jsr.w DrawInitialField
    jsr.w RefreshLeaderTile
    jsr.w ReadActorLayerBits
    jsr.w PaintInitialOverlay
    jsr.w RestoreFieldSound
    lda.b #$00
    sta.b dpDisplayControl
    jsr.w $0A22
    stz.w wEventFadeBusy
    lda.b #$01
    sta.w wActionReady
    rts
RebuildFieldAfterModeEnd:
.ENDS

; Select the short restore path after a town session.
.BANK 0 SLOT 0
.ORG $BE47
.SECTION "ResumeLocalTrade" FORCE
ResumeLocalTrade:
    inc.w wFieldRestoreMode
    bra RestoreFieldDisplay
ResumeLocalTradeEnd:
.ENDS

; Normal menu return resets the restore selector.
.BANK 0 SLOT 0
.ORG $BE4C
.SECTION "ResumeMenuField" FORCE
ResumeMenuField:
    stz.w wFieldRestoreMode
ResumeMenuFieldEnd:
.ENDS

; Reload graphics and sound settings, replay saved entries.
.BANK 0 SLOT 0
.ORG $BE4F
.SECTION "RestoreFieldDisplay" FORCE
RestoreFieldDisplay:
    jsr.w InitializeFieldDisplay
    jsl.l InitializeByteScanlines
    jsr.w ResetFieldBufferAndSlots
    jsl.l ClearB000PageLong
    jsl.l ResetBandClocks
    jsr.w InvalidateSpriteList
    jsr.w InitializeWordScanlines
    jsr.w ResetSpriteSlots
    jsr.w HideAllSprites
    jsr.w ClearVram6000
    lda.w $D2E3
    jsl.l LoadBlockSetLong
    lda.w $D2DF
    jsl.l LoadFieldGraphicsLong
    lda.w $D2E0
    jsl.l LoadFieldColorsLong
    lda.w wRestoreListCount
    beq ResumeFieldSound
    ldy.w #$0000
    sty.b $8F
ReplayFieldEntry:
    lda.w wRestoreList,y
    jsr.w QueueActorPalette
    iny
    inc.b $8F
    lda.b $8F
    cmp.w wRestoreListCount
    bne ReplayFieldEntry
RestoreFieldDisplayEnd:
.ENDS

; Choose between restoring the stored pair and the defaults.
.BANK 0 SLOT 0
.ORG $BE9F
.SECTION "ResumeFieldSound" FORCE
ResumeFieldSound:
    lda.w $D8F5
    beq UseDefaultFieldSound
    lda.w $D2E1
    jsl.l LoadThirdGraphicsLong
    lda.w $D2E2
    jsl.l LoadThirdColorsLong
    bra RestoreFieldLayers
UseDefaultFieldSound:
    jsr.w ClearBg3Vram
    jsr.w LoadFieldTextTiles
ResumeFieldSoundEnd:
.ENDS

; Copy color math and layer masks back to hardware.
; Map mode 0E requires a separate window configuration.
.BANK 0 SLOT 0
.ORG $BEBA
.SECTION "RestoreFieldLayers" FORCE
RestoreFieldLayers:
    jsr.w HideAllSprites
    jsr.w ClearVram6000
    lda.w wMainLayers
    sta.l TM
    lda.w wSubLayers
    sta.l TS
    lda.w wColorWindow
    sta.l CGWSEL
    lda.w wColorMath
    sta.l CGADSUB
    lda.w wFixedColor
    sta.l COLDATA
    lda.b #$00
    sta.l SETINI
    lda.w wMapMode
    cmp.b #$0E
    bne InvalidateFieldSprites
    lda.b #$08
    sta.l SETINI
    lda.b #$17
    sta.w wMainLayers
    sta.l TM
    lda.b #$17
    sta.w wSubLayers
    sta.l TS
    lda.b #$13
    sta.l TMW
    lda.b #$00
    sta.l TSW
    lda.b #$33
    sta.l W12SEL
    sta.l W34SEL
    sta.l WOBJSEL
    lda.b #$11
    sta.w $D77B
    lda.b #$60
    sta.b $9C
    stz.b $9D
    jsr.w DrawFieldIris
RestoreFieldLayersEnd:
.ENDS

; Mark active objects in all 32 slots for redraw.
.BANK 0 SLOT 0
.ORG $BF30
.SECTION "InvalidateFieldSprites" FORCE
InvalidateFieldSprites:
    ldy.w #$0000
    lda.b #$20
    sta.b $8D
CheckRestoredObject:
    lda.w wFieldObjects,y
    beq NextRestoredObject
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    lda.b #$FF
    sta.w wObjectSprite,y
NextRestoredObject:
    rep #$20
    tya
    clc
    adc.w #$0040
    tay
    sep #$20
    dec.b $8D
    bne CheckRestoredObject
InvalidateFieldSpritesEnd:
.ENDS

; Run shared field services. Local trade consumes D017 and
; returns via the short display update.
.BANK 0 SLOT 0
.ORG $BF57
.SECTION "RefreshFieldObjects" FORCE
RefreshFieldObjects:
    jsr.w InitializeFieldCamera
    jsr.w SetMapBgMode
    jsl.l LoadFieldMarkerTiles
    jsr.w ApplyMapSpriteFlag
    jsr.w DrawInitialField
    jsr.w ReadActorLayerBits
    jsr.w BuildScenePatterns
    jsr.w PaintInitialOverlay
    lda.w $D8DD
    beq TestRestoreMode
    jsr.w ApplySceneScroll
TestRestoreMode:
    lda.b #$00
    sta.b dpDisplayControl
    lda.w wFieldRestoreMode
    beq ResumeWithFieldFade
    stz.w wFieldRestoreMode
    jsr.w ShowBlackBackdrop
    jsr.w EnableNmiAndWait
    rts
RefreshFieldObjectsEnd:
.ENDS

; Keep the queue blocked while restoring fades.
.BANK 0 SLOT 0
.ORG $BF8B
.SECTION "ResumeWithFieldFade" FORCE
ResumeWithFieldFade:
    inc.w wEventFadeBusy
    lda.b #$FF
    sta.w wSuppressFades
    sta.w wFadeRequest
    stz.w wSkipFadeOut
    stz.w wActionReady
    jsr.w $0A22
    stz.w wEventFadeBusy
    lda.b #$01
    sta.w wActionReady
    rts
ResumeWithFieldFadeEnd:
.ENDS
