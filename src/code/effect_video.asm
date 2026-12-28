; 25. Write both background window selection bytes.
.BANK 1 SLOT 0
.ORG $50FC
.SECTION "FxSetBgWindows" FORCE
FxSetBgWindows:
    rep #$20
    lda.w wC1Param1
    sta.w wC1BgWindow
    sep #$20
    rts
FxSetBgWindowsEnd:
.ENDS

; 26. Write the OBJ and color window selection byte.
.BANK 1 SLOT 0
.ORG $5107
.SECTION "FxSetObjectWindow" FORCE
FxSetObjectWindow:
    lda.w wC1Param1
    sta.w wC1ObjWindow
    rts
FxSetObjectWindowEnd:
.ENDS

; 27. Update WBGLOG and WOBJLOG together.
.BANK 1 SLOT 0
.ORG $510E
.SECTION "FxSetWindowLogic" FORCE
FxSetWindowLogic:
    rep #$20
    lda.w wC1Param1
    sta.w wC1WindowLogic
    sep #$20
    rts
FxSetWindowLogicEnd:
.ENDS

; 28. Set main and sub screen layer masks.
.BANK 1 SLOT 0
.ORG $5119
.SECTION "FxSetLayers" FORCE
FxSetLayers:
    rep #$20
    lda.w wC1Param1
    sta.w wC1MainLayers
    sep #$20
    rts
FxSetLayersEnd:
.ENDS

; 29. Set the main and sub screen window masks.
.BANK 1 SLOT 0
.ORG $5124
.SECTION "FxSetLayerWindows" FORCE
FxSetLayerWindows:
    rep #$20
    lda.w wC1Param1
    sta.w wC1LayerWindows
    sep #$20
    rts
FxSetLayerWindowsEnd:
.ENDS

; 2A. Set CGWSEL and CGADSUB together.
.BANK 1 SLOT 0
.ORG $512F
.SECTION "FxSetColorMath" FORCE
FxSetColorMath:
    rep #$20
    lda.w wC1Param1
    sta.w wC1ColorMath
    sep #$20
    rts
FxSetColorMathEnd:
.ENDS

; 2B. Replace the COLDATA shadow.
.BANK 1 SLOT 0
.ORG $513A
.SECTION "FxSetFixedColor" FORCE
FxSetFixedColor:
    lda.w wC1Param1
    sta.w wC1FixedColor
    rts
FxSetFixedColorEnd:
.ENDS

; 31. Add a byte to the COLDATA shadow.
.BANK 1 SLOT 0
.ORG $5141
.SECTION "FxAddFixedColor" FORCE
FxAddFixedColor:
    lda.w wC1Param1
    clc
    adc.w wC1FixedColor
    sta.w wC1FixedColor
    rts
FxAddFixedColorEnd:
.ENDS

; 2C. Replace the low two track control bits.
.BANK 1 SLOT 0
.ORG $514C
.SECTION "FxSetTrackMode" FORCE
FxSetTrackMode:
    lda.w wC1TrackControl,y
    and.b #$FC
    ora.w wC1Param1
    sta.w wC1TrackControl,y
    rts
FxSetTrackModeEnd:
.ENDS

; 2D. Use the track actor as the subject.
.BANK 1 SLOT 0
.ORG $5158
.SECTION "FxSetActorMode" FORCE
FxSetActorMode:
    lda.w wC1TrackActor,y
    bra ReplaceActorMode
FxSetActorModeEnd:
.ENDS

; 2E. Use the track target as the subject.
.BANK 1 SLOT 0
.ORG $515D
.SECTION "FxSetTargetMode" FORCE
FxSetTargetMode:
    lda.w wC1TrackTarget,y
FxSetTargetModeEnd:
.ENDS

; Replace the low flag nibble in a party or enemy record.
.BANK 1 SLOT 0
.ORG $5160
.SECTION "ReplaceActorMode" FORCE
ReplaceActorMode:
    bit.b #$80
    bne ReplaceActorModeAt16
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1PartyFlags,x
    and.b #$F0
    ora.w wC1Param1
    sta.w wC1PartyFlags,x
    rts
ReplaceActorModeAt16:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyFlags,x
    and.b #$F0
    ora.w wC1Param1
    sta.w wC1EnemyFlags,x
    rts
ReplaceActorModeEnd:
.ENDS

; 2F. Set control bit 6.
.BANK 1 SLOT 0
.ORG $5188
.SECTION "FxShowTrack" FORCE
FxShowTrack:
    lda.w wC1TrackControl,y
    ora.b #$40
    sta.w wC1TrackControl,y
    rts
FxShowTrackEnd:
.ENDS

; 30. Clear control bit 6.
.BANK 1 SLOT 0
.ORG $5191
.SECTION "FxHideTrack" FORCE
FxHideTrack:
    lda.w wC1TrackControl,y
    and.b #$BF
    sta.w wC1TrackControl,y
    rts
FxHideTrackEnd:
.ENDS

; 21. Invert control bit 5.
.BANK 1 SLOT 0
.ORG $519A
.SECTION "FxToggleTrackOrder" FORCE
FxToggleTrackOrder:
    lda.w wC1TrackControl,y
    eor.b #$20
    sta.w wC1TrackControl,y
    rts
FxToggleTrackOrderEnd:
.ENDS

; B0. Set bit 7 of track ten's control byte.
.BANK 1 SLOT 0
.ORG $51A3
.SECTION "FxActivateExtraSlot" FORCE
FxActivateExtraSlot:
    lda.w $AED6
    ora.b #$80
    sta.w $AED6
    rts
FxActivateExtraSlotEnd:
.ENDS

; 3D. Pass the palette selector to the color stepper.
.BANK 1 SLOT 0
.ORG $51AC
.SECTION "FxBlendPalette" FORCE
FxBlendPalette:
    lda.w wC1Param1
    jmp.w ApproachPalette
FxBlendPaletteEnd:
.ENDS

; 3E. Select eight bytes from the E2:7200 pool.
.BANK 1 SLOT 0
.ORG $51B2
.SECTION "FxLoadFourColors" FORCE
FxLoadFourColors:
    lda.w wC1Param2
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.w #$7200
    tax
    sep #$20
    lda.b #$08
    sta.w $0D64
    jmp.w LoadSelectedColors
FxLoadFourColorsEnd:
.ENDS

; 42. Set five base accent colors and copy two common EC color words to each palette.
.BANK 1 SLOT 0
.ORG $51CC
.SECTION "FxPrimeActorColors" FORCE
FxPrimeActorColors:
    rep #$20
    lda.w #$02B7
    sta.w $CB06
    lda.w #$52D6
    sta.w $CB26
    lda.w #$1195
    sta.w $CB46
    lda.w #$68C0
    sta.w $CB66
    lda.w #$001F
    sta.w $CB86
    lda.l romFieldActors+$3
    tax
    lda.l $EC8002,x
    sta.w $CB02
    sta.w $CB22
    sta.w $CB42
    sta.w $CB62
    sta.w $CB82
    lda.l $EC8004,x
    sta.w $CB04
    sta.w $CB24
    sta.w $CB44
    sta.w $CB64
    sta.w $CB84
    sep #$20
    rts
FxPrimeActorColorsEnd:
.ENDS

; 44. Set the first base accent word to 033B.
.BANK 1 SLOT 0
.ORG $521A
.SECTION "FxChangeAccent" FORCE
FxChangeAccent:
    rep #$20
    lda.w #$033B
    sta.w $CB06
    sep #$20
    rts
FxChangeAccentEnd:
.ENDS

; 3F. Select sixteen bytes from the E2:7380 pool.
.BANK 1 SLOT 0
.ORG $5225
.SECTION "FxLoadEightColors" FORCE
FxLoadEightColors:
    lda.w wC1Param2
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$7380
    tax
    sep #$20
    lda.b #$10
    sta.w $0D64
    bra LoadSelectedColors
FxLoadEightColorsEnd:
.ENDS

; 40. Select 32 bytes from the E2:7B00 pool.
.BANK 1 SLOT 0
.ORG $523F
.SECTION "FxLoadSixteenColors" FORCE
FxLoadSixteenColors:
    lda.w wC1Param2
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$7B00
    tax
    sep #$20
    lda.b #$20
    sta.w $0D64
FxLoadSixteenColorsEnd:
.ENDS

; Copy the selected E2 span to a working palette or the blend target for selector 10.
.BANK 1 SLOT 0
.ORG $5258
.SECTION "LoadSelectedColors" FORCE
LoadSelectedColors:
    lda.w wC1Param1
    cmp.b #$10
    beq LoadSelectedColorsAt28
    phy
    jsr.w ResolveEffectPalette
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tay
    sep #$20
LoadSelectedColorsLoop18:
    lda.l $E20000,x
    sta.w wC1Palette,y
    inx
    iny
    dec.w $0D64
    bne LoadSelectedColorsLoop18
    ply
    rts
LoadSelectedColorsAt28:
    phy
    ldy.w #$0000
LoadSelectedColorsLoop2C:
    lda.l $E20000,x
    sta.w wC1BlendTarget,y
    inx
    iny
    dec.w $0D64
    bne LoadSelectedColorsLoop2C
    ply
    rts
LoadSelectedColorsEnd:
.ENDS

; 43. Copy one saved palette to a working slot or the blend target.
.BANK 1 SLOT 0
.ORG $5294
.SECTION "FxCopySavedPalette" FORCE
FxCopySavedPalette:
    phy
    lda.w wC1Param2
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tay
    sep #$20
    lda.w wC1Param1
    cmp.b #$10
    beq FxCopySavedPaletteAt3C
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w #$0010
    sta.w $0D6F
FxCopySavedPaletteLoop29:
    lda.w wC1SavedColors,y
    sta.w wC1Palette,x
    inx
    inx
    iny
    iny
    dec.w $0D6F
    bne FxCopySavedPaletteLoop29
    sep #$20
    ply
    rts
FxCopySavedPaletteAt3C:
    rep #$20
    ldx.w #$0000
FxCopySavedPaletteLoop41:
    lda.w wC1SavedColors,y
    sta.w wC1BlendTarget,x
    inx
    inx
    iny
    iny
    cpx.w #$0020
    bne FxCopySavedPaletteLoop41
    sep #$20
    ply
    rts
FxCopySavedPaletteEnd:
.ENDS

; B2. Group weapon classes into attribute offsets 0, 2, 4 or 8.
.BANK 1 SLOT 0
.ORG $52E8
.SECTION "FxSetWeaponPalette" FORCE
FxSetWeaponPalette:
    lda.w wC1TrackWeapon,y
    cmp.b #$01
    beq FxSetWeaponPaletteAt2F
    cmp.b #$02
    beq FxSetWeaponPaletteAt2F
    cmp.b #$06
    beq FxSetWeaponPaletteAt2F
    cmp.b #$07
    beq FxSetWeaponPaletteAt33
    cmp.b #$0C
    beq FxSetWeaponPaletteAt33
    cmp.b #$03
    beq FxSetWeaponPaletteAt37
    cmp.b #$04
    beq FxSetWeaponPaletteAt37
    cmp.b #$05
    beq FxSetWeaponPaletteAt2F
    cmp.b #$08
    beq FxSetWeaponPaletteAt3B
    cmp.b #$09
    beq FxSetWeaponPaletteAt3B
    cmp.b #$0A
    beq FxSetWeaponPaletteAt3B
FxSetWeaponPaletteAt2F:
    lda.b #$00
    bra FxSetTrackPaletteAt08
FxSetWeaponPaletteAt33:
    lda.b #$02
    bra FxSetTrackPaletteAt08
FxSetWeaponPaletteAt37:
    lda.b #$04
    bra FxSetTrackPaletteAt08
FxSetWeaponPaletteAt3B:
    lda.b #$08
    bra FxSetTrackPaletteAt08
FxSetWeaponPaletteEnd:
.ENDS

; 41. Rotate bit 7 of the selector into bit 0 and replace the low attribute nibble.
.BANK 1 SLOT 0
.ORG $5327
.SECTION "FxSetTrackPalette" FORCE
FxSetTrackPalette:
    lda.w wC1Param1
    asl a
    bcc FxSetTrackPaletteAt08
    ora.b #$01
FxSetTrackPaletteAt08:
    sta.w $0D64
    lda.w wC1TrackAttrs,y
    and.b #$F0
    ora.w $0D64
    sta.w wC1TrackAttrs,y
    rts
FxSetTrackPaletteEnd:
.ENDS

; 3B. Add a byte to the INIDISP shadow.
.BANK 1 SLOT 0
.ORG $533E
.SECTION "FxAddBrightness" FORCE
FxAddBrightness:
    lda.w wC1Param1
    clc
    adc.w wC1VideoShadow
    sta.w wC1VideoShadow
    rts
FxAddBrightnessEnd:
.ENDS

; 37. Replace the INIDISP shadow including the blank bit.
.BANK 1 SLOT 0
.ORG $5349
.SECTION "FxSetBrightness" FORCE
FxSetBrightness:
    lda.w wC1Param1
    sta.w wC1VideoShadow
    rts
FxSetBrightnessEnd:
.ENDS

; 38. Replace the MOSAIC shadow.
.BANK 1 SLOT 0
.ORG $5350
.SECTION "FxSetMosaic" FORCE
FxSetMosaic:
    lda.w wC1Param1
    sta.w wC1Mosaic
    rts
FxSetMosaicEnd:
.ENDS

; 45. Add to the MOSAIC shadow.
.BANK 1 SLOT 0
.ORG $5357
.SECTION "FxAddMosaic" FORCE
FxAddMosaic:
    lda.w wC1Param1
    clc
    adc.w wC1Mosaic
    sta.w wC1Mosaic
    rts
FxAddMosaicEnd:
.ENDS

; 39. Choose the track target or result two or three as a center reference.
.BANK 1 SLOT 0
.ORG $5362
.SECTION "FxAimAtResult" FORCE
FxAimAtResult:
    lda.w wC1Param1
    dec a
    beq FxAimAtResultAt0E
    dec a
    beq FxAimAtResultAt13
    lda.w wC1TrackTarget,y
    bra FxAimAtResultAt16
FxAimAtResultAt0E:
    lda.w $0F2B
    bra FxAimAtResultAt16
FxAimAtResultAt13:
    lda.w $0F39
FxAimAtResultAt16:
    jsr.w MeasureActorCenter
    lda.w $0D64
    sta.w $0D79
    lda.w $0D66
    sta.w $0D7A
    jmp.w AimTrackFromPivot
FxAimAtResultEnd:
.ENDS

; 3A. Use the lower edge of the target.
.BANK 1 SLOT 0
.ORG $538A
.SECTION "FxAimAtTargetBase" FORCE
FxAimAtTargetBase:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    lda.w $0D64
    sta.w $0D79
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w $0D7A
    jmp.w AimTrackFromPivot
FxAimAtTargetBaseEnd:
.ENDS

; 02. Assign the tile in angular sectors 1 and 16.
.BANK 1 SLOT 0
.ORG $53A3
.SECTION "FxTileNearZero" FORCE
FxTileNearZero:
    jsr.w AngleSector
    cmp.b #$01
    beq SetSectorTile
    cmp.b #$10
    beq SetSectorTile
    rts
FxTileNearZeroEnd:
.ENDS

; 03. Assign the tile in sectors 2, 3, 14 and 15.
.BANK 1 SLOT 0
.ORG $53AF
.SECTION "FxTileNearDiagonal" FORCE
FxTileNearDiagonal:
    jsr.w AngleSector
    cmp.b #$02
    beq SetSectorTile
    cmp.b #$03
    beq SetSectorTile
    cmp.b #$0E
    beq SetSectorTile
    cmp.b #$0F
    beq SetSectorTile
    rts
FxTileNearDiagonalEnd:
.ENDS

; 04. Assign the tile in sectors 4, 5, 12 and 13.
.BANK 1 SLOT 0
.ORG $53C3
.SECTION "FxTileNearQuarter" FORCE
FxTileNearQuarter:
    jsr.w AngleSector
    cmp.b #$04
    beq SetSectorTile
    cmp.b #$05
    beq SetSectorTile
    cmp.b #$0C
    beq SetSectorTile
    cmp.b #$0D
    beq SetSectorTile
    rts
FxTileNearQuarterEnd:
.ENDS

; 05. Assign the tile in sectors 6, 7, 10 and 11.
.BANK 1 SLOT 0
.ORG $53D7
.SECTION "FxTileNearBackDiagonal" FORCE
FxTileNearBackDiagonal:
    jsr.w AngleSector
    cmp.b #$06
    beq SetSectorTile
    cmp.b #$07
    beq SetSectorTile
    cmp.b #$0A
    beq SetSectorTile
    cmp.b #$0B
    beq SetSectorTile
    rts
FxTileNearBackDiagonalEnd:
.ENDS

; 06. Assign the tile in sectors 8 and 9.
.BANK 1 SLOT 0
.ORG $53EB
.SECTION "FxTileNearHalf" FORCE
FxTileNearHalf:
    jsr.w AngleSector
    cmp.b #$08
    beq SetSectorTile
    cmp.b #$09
    beq SetSectorTile
    rts
FxTileNearHalfEnd:
.ENDS

; Return one plus the number of whole 64-unit sectors.
.BANK 1 SLOT 0
.ORG $53F7
.SECTION "AngleSector" FORCE
AngleSector:
    rep #$20
    stz.w $0D64
    lda.w wC1TrackSigns,y
AngleSectorLoop08:
    inc.w $0D64
    sec
    sbc.w #$0040
    bcs AngleSectorLoop08
    sep #$20
    lda.w $0D64
    rts
AngleSectorEnd:
.ENDS

; Copy the operand word to the track tile.
.BANK 1 SLOT 0
.ORG $540E
.SECTION "SetSectorTile" FORCE
SetSectorTile:
    rep #$20
    lda.w wC1Param1
    sta.w wC1TrackTile,y
    sep #$20
    rts
SetSectorTileEnd:
.ENDS

; 48. Copy the current track coordinates into the pivot words.
.BANK 1 SLOT 0
.ORG $5419
.SECTION "FxPivotOnTrack" FORCE
FxPivotOnTrack:
    rep #$20
    lda.w wC1TrackX,y
    sta.w wC1TrackPivotX,y
    lda.w wC1TrackY,y
    sta.w wC1TrackPivotY,y
    sep #$20
    rts
FxPivotOnTrackEnd:
.ENDS

; 49. Exchange actor and target IDs.
.BANK 1 SLOT 0
.ORG $542A
.SECTION "FxSwapEndpoints" FORCE
FxSwapEndpoints:
    lda.w wC1TrackActor,y
    pha
    lda.w wC1TrackTarget,y
    sta.w wC1TrackActor,y
    pla
    sta.w wC1TrackTarget,y
    rts
FxSwapEndpointsEnd:
.ENDS

; 4A. Build through A8D0 and wait for a frame.
.BANK 1 SLOT 0
.ORG $5439
.SECTION "FxPrepareLayerA" FORCE
FxPrepareLayerA:
    jsr.w StampEffectPattern
    jmp.w WaitPresentationFrame
FxPrepareLayerAEnd:
.ENDS

; CF. Build through A982 and wait for a frame.
.BANK 1 SLOT 0
.ORG $543F
.SECTION "FxPrepareLayerB" FORCE
FxPrepareLayerB:
    jsr.w StampMode7Block
    jmp.w WaitPresentationFrame
FxPrepareLayerBEnd:
.ENDS

; 4B. Use the selected shadow to derive the VRAM destination. Bit 1 requests
; a second 0800-byte transfer from 9E00.
.BANK 1 SLOT 0
.ORG $5445
.SECTION "FxUploadSelectedMap" FORCE
FxUploadSelectedMap:
    ldx.w #$9600
    stx.w wC1DmaSource
    lda.w wC1Param1
    lsr a
    lsr a
    lsr a
    lsr a
    ldx.w $101E
    dec a
    beq FxUploadSelectedMapAt28
    ldx.w wC1Mosaic
    dec a
    beq FxUploadSelectedMapAt28
    ldx.w wC1Bg2Map
    dec a
    beq FxUploadSelectedMapAt28
    ldx.w #$2A00
    stx.w wC1DmaSource
    ldx.w $101E
FxUploadSelectedMapAt28:
    rep #$20
    txa
    and.w #$FC00
    sta.w wC1DmaVram
    lda.w #$0800
    sta.w wC1DmaBytes
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    jsr.w TransferBattleFrame
    lda.w wC1Param1
    bit.b #$02
    bne FxUploadSelectedMapAt49
    rts
FxUploadSelectedMapAt49:
    rep #$20
    lda.w #$9E00
    sta.w wC1DmaSource
    lda.w wC1DmaVram
    clc
    adc.w #$0400
    sta.w wC1DmaVram
    sep #$20
    jmp.w TransferBattleFrame
FxUploadSelectedMapEnd:
.ENDS

; D0. Write 1000 bytes in single-port mode, then restore paired increment settings.
.BANK 1 SLOT 0
.ORG $54A5
.SECTION "FxUploadLinearMap" FORCE
FxUploadLinearMap:
    lda.w wC1Param1
    rep #$20
    and.w #$00FF
    xba
    asl a
    asl a
    asl a
    asl a
    sta.w wC1DmaVram
    lda.w #$9600
    sta.w wC1DmaSource
    lda.w #$1000
    sta.w wC1DmaBytes
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    stz.w wC1VramIncrement
    stz.w wC1TransferMode
    jsr.w TransferBattleFrame
    lda.b #$80
    sta.w wC1VramIncrement
    lda.b #$01
    sta.w wC1TransferMode
    rts
FxUploadLinearMapEnd:
.ENDS

; 4C. Use the BG3 or BG2 map base for the clear service.
.BANK 1 SLOT 0
.ORG $54DC
.SECTION "FxClearSelectedMap" FORCE
FxClearSelectedMap:
    lda.w wC1Param1
    cmp.b #$03
    beq FxClearSelectedMapAt0C
    lda.w wC1Bg2Map
    bra FxClearSelectedMapAt0F
FxClearSelectedMapAt0C:
    lda.w wC1Bg3Map
FxClearSelectedMapAt0F:
    rep #$20
    xba
    and.w #$FC00
    tax
    sep #$20
    jmp.w ClearBattleMap
FxClearSelectedMapEnd:
.ENDS

; D1. Zero 1000 bytes in four parallel 0400-byte spans.
.BANK 1 SLOT 0
.ORG $54F7
.SECTION "FxClearEffectMaps" FORCE
FxClearEffectMaps:
    rep #$20
    lda.w #$0000
    ldx.w #$0000
FxClearEffectMapsLoop08:
    sta.w wC1EffectBuffer,x
    sta.w $9A00,x
    sta.w $9E00,x
    sta.w wC1ScrollLines,x
    inx
    inx
    cpx.w #$0400
    bne FxClearEffectMapsLoop08
    sep #$20
    rts
FxClearEffectMapsEnd:
.ENDS

; 33. Set the BG12NBA shadow.
.BANK 1 SLOT 0
.ORG $5515
.SECTION "FxSetTileBases" FORCE
FxSetTileBases:
    lda.w wC1Param1
    sta.w wC1TileBases
    rts
FxSetTileBasesEnd:
.ENDS

; 34. Set the BG1SC shadow.
.BANK 1 SLOT 0
.ORG $551C
.SECTION "FxSetBg1Map" FORCE
FxSetBg1Map:
    lda.w wC1Param1
    sta.w wC1Bg1Map
    rts
FxSetBg1MapEnd:
.ENDS

; 35. Set the BG2SC shadow.
.BANK 1 SLOT 0
.ORG $5523
.SECTION "FxSetBg2Map" FORCE
FxSetBg2Map:
    lda.w wC1Param1
    sta.w wC1Bg2Map
    rts
FxSetBg2MapEnd:
.ENDS

; 36. Set the BG3SC shadow.
.BANK 1 SLOT 0
.ORG $552A
.SECTION "FxSetBg3Map" FORCE
FxSetBg3Map:
    lda.w wC1Param1
    sta.w wC1Bg3Map
    rts
FxSetBg3MapEnd:
.ENDS
