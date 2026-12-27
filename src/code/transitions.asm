; Run the two-byte command at D8E9 and then clear the lead counter.
.BANK 0 SLOT 0
.ORG $53D5
.SECTION "StartLeadTask" FORCE
StartLeadTask:
    jsr.w DispatchLeadTask
    stz.w wFieldObjects+$1B
    rts
StartLeadTaskEnd:
.ENDS

; Y=0. Save the task ID and clear its phase. Tail dispatch via
; twice the task number in the table at 70AA.
.BANK 0 SLOT 0
.ORG $53DC
.SECTION "DispatchLeadTask" FORCE
DispatchLeadTask:
    ldy.w #$0000
    rep #$20
    lda.w #$D8E9
    sta.b dpActorInstruction
    sep #$20
    lda.b #$7E
    sta.b $8F
    lda [dpActorInstruction]
    sta.w wObjectTask,y
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.b #$00
    sta.w wObjectMode,y
    jmp (ActorStartHandlers,x)
DispatchLeadTaskEnd:
.ENDS

; Action 12. Save opposite facing, map and cell. Copy five exit
; bytes into direct page, replacing X or Y unless its override is FF.
.BANK 0 SLOT 0
.ORG $C168
.SECTION "QueueEdgeTransfer" FORCE
QueueEdgeTransfer:
    lda.w wObjectFacing
    and.b #$03
    eor.b #$01
    sta.w wPreviousLocation
    rep #$20
    lda.w wFieldMap
    sta.w wPreviousLocation+$1
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    sta.w wPreviousLocation+$3
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wPreviousLocation+$4
    lda.w wActionQueue+1,y
    ply
    sta.b dpEventArgument
    asl a
    asl a
    clc
    adc.b dpEventArgument
    rep #$20
    and.w #$00FF
    clc
    adc.b dpMapExits
    sta.b dpEventArgument
    sep #$20
    lda.b $2A
    sta.b $8F
    rep #$20
    lda [dpEventArgument]
    sta.b dpExitCopy
    inc.b dpEventArgument
    inc.b dpEventArgument
    lda [dpEventArgument]
    sta.b $30
    inc.b dpEventArgument
    inc.b dpEventArgument
    lda.w #$002E
    sta.b dpMapDescriptor
    sep #$20
    lda [dpEventArgument]
    sta.b $32
    lda.b #$00
    sta.b $2D
    lda.w wExitX
    cmp.b #$FF
    beq TestExitRowOverride
    sta.b $31
TestExitRowOverride:
    lda.w wExitY
    cmp.b #$FF
    beq UseCopiedExit
    sta.b $32
UseCopiedExit:
    jmp.w RetireLocalExit
QueueEdgeTransferEnd:
.ENDS

; Action 10. Record the return location, then use the preceding
; map's continuation pointer plus five times the argument. This
; multiply is eight-bit. The queue index comes back from the stack.
.BANK 0 SLOT 0
.ORG $C1DF
.SECTION "QueueMapExit" FORCE
QueueMapExit:
    lda.w wObjectFacing
    and.b #$03
    eor.b #$01
    sta.w wPreviousLocation
    rep #$20
    lda.w wFieldMap
    sta.w wPreviousLocation+$1
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    sta.w wPreviousLocation+$3
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wPreviousLocation+$4
    lda.w wActionQueue+1,y
    ply
    sta.b dpEventArgument
    asl a
    asl a
    clc
    adc.b dpEventArgument
    rep #$20
    and.w #$00FF
    clc
    adc.b dpMapExits
    sta.b dpMapDescriptor
    sep #$20
    lda.b $2A
    sta.b $2D
QueueMapExitEnd:
.ENDS

; Store the descriptor flags, retire the action and allow fade out.
.BANK 0 SLOT 0
.ORG $C220
.SECTION "RetireLocalExit" FORCE
RetireLocalExit:
    lda [dpMapDescriptor]
    sta.w wNextMapByte
    jsr.w RemoveActionAtY
    stz.w wSkipFadeOut
RetireLocalExitEnd:
.ENDS

; Shared with the FC directory transfer. Disable field input while
; loading. Select the fade path, including the mode 0D service.
.BANK 0 SLOT 0
.ORG $C22B
.SECTION "BeginMapTransfer" FORCE
BeginMapTransfer:
    stz.w wSkipFadeIn
    stz.w wFadeRequest
    stz.w wActionReady
    inc.w wEventFadeBusy
    lda.w wNextMapByte
    and.b #$80
    sta.w wSuppressFades
    bne SelectMapFade
    stz.b dpAlternateVramClear
    lda.w wNextMapByte
    and.b #$30
    cmp.b #$30
    bne SelectMapFade
    inc.b dpAlternateVramClear
SelectMapFade:
    lda.b dpAlternateVramClear
    bne BeginAlternateMapFade
    lda.w wMapMode
    cmp.b #$0D
    bne BeginStandardMapFade
    lda.b #$AA
    jsr.w SendFieldCue
    ldx.w #$0000
    jsl.l AnimateActorLayer
BeginStandardMapFade:
    jsr.w FadeOutAndBlank
    jsr.w InitializeDisplayAndQueues
    bra TestLocalReposition
BeginAlternateMapFade:
    jsr.w BeginFixedColorFade
BeginMapTransferEnd:
.ENDS

; Flag 40 preserves the current map. Restore BG3 state, erase
; the old leader footprint and convert destination cells to pixels.
.BANK 0 SLOT 0
.ORG $C270
.SECTION "TestLocalReposition" FORCE
TestLocalReposition:
    lda.w wNextMapByte
    bit.b #$40
    beq ResetBeforeMapLoad
    lda.w wBg3ScrollPending
    beq DisableExitBG3
    lda.w $D2E1
    jsl.l LoadThirdGraphicsLong
    lda.w $D2E2
    jsl.l LoadThirdColorsLong
    bra RelocateLeader
DisableExitBG3:
    jsr.w ClearBg3Vram
    jsr.w LoadFieldTextTiles
RelocateLeader:
    ldy.w #$0000
    jsr.w EraseFootprint
    rep #$20
    ldy.w #$0003
    lda [dpMapDescriptor],y
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wObjectX
    iny
    lda [dpMapDescriptor],y
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wObjectY
    sep #$20
    jmp.w FinishMapPlacement
TestLocalRepositionEnd:
.ENDS

; Reset video and object state. Flag 04 permits a six-bit selector
; in the map word. Refresh that resource if it changed.
.BANK 0 SLOT 0
.ORG $C2B9
.SECTION "ResetBeforeMapLoad" FORCE
ResetBeforeMapLoad:
    jsr.w ResetFieldBufferAndSlots
    jsl.l ClearB000PageLong
    jsl.l ResetBandClocks
    jsr.w InvalidateSpriteList
    jsr.w InitializeWordScanlines
    jsr.w ResetSpriteSlots
    jsr.w HideAllSprites
    jsr.w ClearVram6000
    lda [dpMapDescriptor]
    bit.b #$04
    beq ReadExitDestination
    ldy.w #$0002
    lda [dpMapDescriptor],y
    lsr a
    lsr a
    cmp.w wSavedSoundID
    beq ReadExitDestination
    rep #$20
    ldy.w #$0001
    lda [dpMapDescriptor],y
    and.w #$03FF
    sta.w wFieldMap
    sep #$20
    ldy.w #$0002
    lda [dpMapDescriptor],y
    lsr a
    lsr a
    sta.w wSavedSoundID
    jsr.w RestoreFieldSound
ResetBeforeMapLoadEnd:
.ENDS

; Coordinates use eight pixels per cell. Only the low ten bits of
; the map word select the F8 record. Load and populate actors.
.BANK 0 SLOT 0
.ORG $C301
.SECTION "ReadExitDestination" FORCE
ReadExitDestination:
    rep #$20
    ldy.w #$0003
    lda [dpMapDescriptor],y
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wObjectX
    iny
    lda [dpMapDescriptor],y
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wObjectY
    ldy.w #$0001
    lda [dpMapDescriptor],y
    and.w #$03FF
    sta.w wFieldMap
    sep #$20
    jsr.w LoadFieldMap
    jsr.w ResetSpriteSlots
    jsr.w InitializeMapOccupancy
ReadExitDestinationEnd:
.ENDS

; Restore facing, camera, player and terrain. Test bits 4..5 for
; an alternate arrival animation after preparing the map.
.BANK 0 SLOT 0
.ORG $C333
.SECTION "FinishMapPlacement" FORCE
FinishMapPlacement:
    lda.w wNextMapByte
    and.b #$03
    sta.w wObjectFacing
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
    lda.b dpAlternateVramClear
    bne TestArrivalVisibility
ClearExitBrightness:
    lda.b #$00
    sta.b dpDisplayControl
TestArrivalVisibility:
    lda.w wNextMapByte
    bit.b #$08
    beq SelectArrivalStyle
    lda.w wFieldObjects
    eor.b #$30
    sta.w wFieldObjects
SelectArrivalStyle:
    lda.w wNextMapByte
    and.b #$30
    cmp.b #$10
    bne TestArrival20
    jmp.w BeginArrival10
TestArrival20:
    cmp.b #$20
    beq BeginArrival20
    jmp.w TestMapArrivalMode
FinishMapPlacementEnd:
.ENDS

; Offset Y by 150 hex and reset the actor animation to 8030.
.BANK 0 SLOT 0
.ORG $C384
.SECTION "BeginArrival20" FORCE
BeginArrival20:
    lda.b #$0E
    sta.w $D77B
    rep #$20
    lda.w #$FFFC
    sta.w wScrollPositions+$4
    sep #$20
    rep #$20
    lda.w wObjectY
    clc
    adc.w #$0150
    sta.w wObjectY
    sep #$20
    inc.w wActionBusy
    jsr.w $0A22
    rep #$20
    lda.w #$8030
    sta.w wFieldObjects+$C
    and.w #$0FFF
    asl a
    tax
    lda.l $F80000,x
    sta.w wFieldObjects+$19
    lda.w #$0000
    sta.w wFieldObjects+$1B
    sep #$20
    lda.b #$01
    sta.w wObjectInput
    lda.b #$01
    sta.w wObjectMode
    stz.w wActionBusy
    stz.w wEventFadeBusy
    lda.b #$01
    sta.w wActionReady
    rts
BeginArrival20End:
.ENDS

; Map mode 01 shifts slots zero and one left by four pixels then
; queues 17/51. Mode 02 uses a separate entrance sequence.
.BANK 0 SLOT 0
.ORG $C3D9
.SECTION "TestMapArrivalMode" FORCE
TestMapArrivalMode:
    lda.w wMapMode
    cmp.b #$02
    beq BeginArrivalModeTwo
    cmp.b #$01
    beq ArrivalModeOne
    jmp.w CompleteNormalArrival
ArrivalModeOne:
    rep #$20
    lda.w wObjectX
    sec
    sbc.w #$0004
    sta.w wObjectX
    lda.w $D9EA
    sec
    sbc.w #$0004
    sta.w $D9EA
    sep #$20
    jsr.w $0A22
    stz.w wEventFadeBusy
    stz.w wActionReady
    rep #$20
    lda.w #$5117
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    sep #$20
    rts
TestMapArrivalModeEnd:
.ENDS

; Displace Y by 1A0 hex, wait 70 frame calls then run task 1B.
.BANK 0 SLOT 0
.ORG $C416
.SECTION "BeginArrivalModeTwo" FORCE
BeginArrivalModeTwo:
    rep #$20
    lda.w #$FFFC
    sta.w wScrollPositions+$4
    lda.w wObjectY
    clc
    adc.w #$01A0
    sta.w wObjectY
    sep #$20
    jsr.w $0A22
    lda.b #$46
WaitBeforeTask1B:
    pha
    jsr.w RunFrameWithoutVm
    pla
    dec a
    bne WaitBeforeTask1B
    lda.b #$1B
    sta.w wArrivalTask
    lda.w wObjectFacing
    lda.b #$68
    sta.w $D8EA
    jsr.w StartLeadTask
    stz.w wEventFadeBusy
WaitForTask1B:
    jsr.w RunFrameWithoutVm
    lda.w wObjectTask
    cmp.b #$1B
    bne ReleaseArrivalModeTwo
    lda.w wObjectMode
    beq WaitForTask1B
ReleaseArrivalModeTwo:
    stz.w wEventFadeBusy
    lda.b #$01
    sta.w wActionReady
    rts
BeginArrivalModeTwoEnd:
.ENDS

; Mode 0D wraps the fade with two FF services. Clear busy and
; allow action processing after returning to the field.
.BANK 0 SLOT 0
.ORG $C462
.SECTION "CompleteNormalArrival" FORCE
CompleteNormalArrival:
    lda.w wMapMode
    cmp.b #$0D
    bne RegularMapFadeIn
    ldx.w #$0000
    jsl.l SeedGrayPalette
    jsr.w $0A22
    jsl.l RestoreGrayPalette
    bra EnableFieldAfterArrival
RegularMapFadeIn:
    jsr.w $0A22
EnableFieldAfterArrival:
    stz.w wEventFadeBusy
    lda.b #$01
    sta.w wActionReady
    rts
CompleteNormalArrivalEnd:
.ENDS

; Save a terrain bit for landing, move 128 pixels up and run task
; 10 at pace three. Preserve the previous pace on the stack.
.BANK 0 SLOT 0
.ORG $C485
.SECTION "BeginArrival10" FORCE
BeginArrival10:
    rep #$20
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileX
    rep #$20
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileY
    jsr.w ReadTerrainCell
    lda.w wTerrainFlags
    and.b #$40
    ora.b #$01
    sta.w wArrivalPhase
    rep #$20
    lda.w wObjectY
    sec
    sbc.w #$0080
    sta.w wObjectY
    sep #$20
    lda.b #$66
    jsr.w SendFieldCue
    lda.b #$98
    sta.w wFieldObjects
    lda.w wObjectPace
    pha
    lda.b #$03
    sta.w wObjectPace
    lda.b #$10
    sta.w wArrivalTask
    lda.w wObjectFacing
    lda.b #$44
    sta.w $D8EA
    jsr.w StartLeadTask
    lda.w wObjectAttr
    ora.b #$80
    sta.w wObjectAttr
    jsr.w $0A22
    stz.w wEventFadeBusy
WaitForTask10:
    jsr.w RunFrameWithoutVm
    lda.w wObjectTask
    cmp.b #$10
    bne FinishArrival10
    lda.w wObjectMode
    beq WaitForTask10
BeginArrival10End:
.ENDS

; Select the landing effect and wait 20 frames before restoration.
.BANK 0 SLOT 0
.ORG $C4F8
.SECTION "FinishArrival10" FORCE
FinishArrival10:
    lda.w wArrivalPhase
    bit.b #$40
    bne AlternateLandingSound
    lda.b #$4D
    bra PlayLandingSound
AlternateLandingSound:
    lda.b #$8E
PlayLandingSound:
    jsr.w SendFieldCue
    lda.b #$1A
    sta.w wObjectAnim
    lda.b #$04
    sta.w wObjectFacing
    lda.w wObjectAttr
    ora.b #$80
    sta.w wObjectAttr
    lda.b #$14
HoldLandingPose:
    pha
    jsr.w RunFrameWithoutVm
    pla
    dec a
    bne HoldLandingPose
    lda.b #$80
    lda.b #$01
    sta.w wActionReady
    lda.b #$81
    sta.w wFieldObjects
    stz.w wArrivalPhase
    pla
    sta.w wObjectPace
    rts
FinishArrival10End:
.ENDS

; Map option 40 sets bit 3 of offset 17 in every active record.
.BANK 0 SLOT 0
.ORG $C538
.SECTION "ApplyMapSpriteFlag" FORCE
ApplyMapSpriteFlag:
    lda.w wMapOptions
    and.b #$40
    beq EndMapFlags
    lda.b #$20
    sta.b dpEventArgument
    ldx.w #$0000
FlagMapActor:
    lda.w wFieldObjects,x
    beq NextMapFlagSlot
    lda.w wFieldObjects+$17,x
    ora.b #$08
    sta.w wFieldObjects+$17,x
NextMapFlagSlot:
    rep #$20
    txa
    clc
    adc.w #$0040
    tax
    sep #$20
    dec.b dpEventArgument
    bne FlagMapActor
EndMapFlags:
    rts
ApplyMapSpriteFlagEnd:
.ENDS

; Select PPU mode 1 or 9 from bit 5 of the map options.
.BANK 0 SLOT 0
.ORG $C562
.SECTION "SetMapBgMode" FORCE
SetMapBgMode:
    lda.w wMapOptions
    and.b #$20
    lsr a
    lsr a
    ora.b #$01
    sta.l BGMODE
    rts
SetMapBgModeEnd:
.ENDS

; Unless a transfer is pending, find the lead cell in the FFFF-ended
; word list. Enqueue the corresponding command with actor FFFF.
; Commands below 10 clear the current pad word.
.BANK 0 SLOT 0
.ORG $EA6B
.SECTION "TestFieldTrigger" FORCE
TestFieldTrigger:
    lda.w wEventFadeBusy
    bne EndTriggerTest
    rep #$20
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    sta.b dpEventArgument
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b $8E
    ldx.w #$0000
    rep #$20
TestTriggerWord:
    lda.w wTriggerCells,x
    cmp.b dpEventArgument
    beq QueueTriggerWord
    inx
    inx
    cmp.w #$FFFF
    bne TestTriggerWord
    sep #$20
    rts
QueueTriggerWord:
    phy
    txy
    lda.w wTriggerActions,y
    ldy.w #$FFFF
    pha
    jsr.w EnqueueFieldAction
    pla
    and.w #$00FF
    cmp.w #$0010
    bcs RestoreTriggerY
    stz.b dpPadHeld
RestoreTriggerY:
    ply
    sep #$20
EndTriggerTest:
    rts
TestFieldTriggerEnd:
.ENDS

; Reuse cached terrain and a temporary stationary heading while
; updating layer and tile effects. Restore heading on return.
.BANK 0 SLOT 0
.ORG $EAB5
.SECTION "RefreshLeaderTile" FORCE
RefreshLeaderTile:
    rep #$20
    lda.w wObjectTerrain
    sta.w wTerrain
    lda.w wObjectSlope
    sta.w wTerrainFlags
    sep #$20
    lda.w wObjectHeading
    pha
    lda.b #$18
    sta.w wObjectHeading
    ldy.w #$0000
    jsr.w RefreshActorLayer
    pla
    sta.w wObjectHeading
    rts
RefreshLeaderTileEnd:
.ENDS
