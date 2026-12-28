; Set up two window channels and decode the initial layers.
; Clear the 7800 map and preserve half the palette.
.BANK 42 SLOT 0
.ORG $81E9
.SECTION "LoadFirstScene" FORCE
LoadFirstScene:
    sep #$20
    lda.b #$09
    sta.b eaMode
    lda.b #$60
    sta.l OBSEL
    lda.b #$00
    sta.b eaBlend
    lda.b #$33
    sta.b eaMath
    lda.b #$6C
    sta.b eaMap1
    lda.b #$72
    sta.b eaMap2
    lda.b #$7A
    sta.l BG3SC
    lda.b #$42
    sta.l BG12NBA
    lda.b #$06
    sta.l BG34NBA
    lda.b #$20
    sta.b eaBlend
    lda.b #$93
    sta.b eaMath
    lda.b #$E0
    sta.b eaFixedColor
    lda.b #$00
    sta.b eaLayers12
    lda.b #$00
    sta.b eaLayers34
    lda.b #$30
    sta.b eaObjWindow
    lda.b #$00
    sta.b eaWindowLogic
    lda.b #$13
    sta.b eaMainWindow
    sta.b eaSubWindow
    jsr.w ResetSceneWindows
    jsr.w EnableSceneWindows
    ldy.w #$52B6
    ldx.w #$3100
    lda.b #$7E
    xba
    lda.b #$EA
    jsl.l TradeServiceTwo
    ldx.w #$4000
    ldy.w #$4000
    jsr.w SendSceneScratch
    ldy.w #$52B6
    ldx.w #$1200
    lda.b #$7E
    xba
    lda.b #$EA
    jsl.l TradeServiceTwo
    ldx.w #$7000
    ldy.w #$1000
    jsr.w SendSceneScratch
    ldy.w #$52B6
    ldx.w #$1B00
    lda.b #$7E
    xba
    lda.b #$EA
    jsl.l TradeServiceTwo
    ldx.w #$6000
    ldy.w #$0600
    jsr.w SendSceneScratch
    ldy.w #$52B6
    ldx.w #$E000
    lda.b #$7E
    xba
    lda.b #$D8
    jsl.l TradeServiceTwo
    ldx.w #$0000
    ldy.w #$3000
    jsr.w SendSceneScratch
    ldx.w #$FFFF
    jsr.w ClearSceneMap
    stz.b eaPacket
    stz.b $07
    ldx.w #$7800
    ldy.w #$0800
    jsr.w FillSceneWords
    ldy.w #$52B6
    ldx.w #$1900
    lda.b #$7E
    xba
    lda.b #$EA
    jsl.l TradeServiceTwo
    ldx.w #$7C00
    ldy.w #$0800
    jsr.w SendSceneScratch
    ldx.w #$1000
    stx.b eaPacket
    lda.b #$EA
    sta.b eaPacketBank
    lda.b #$00
    xba
    lda.b #$80
    jsr.w LoadSceneColors
    ldx.w #$0000
LoadFirstSceneLoopF5:
    lda.l $EA1100,x
    sta.w $4119,x
    inx
    cpx.w #$0100
    bne LoadFirstSceneLoopF5
LoadFirstSceneEnd:
.ENDS

; Resource 0136 to scratch. Send its sprite tiles and
; retain 64 bytes for palette changes.
.BANK 42 SLOT 0
.ORG $82EB
.SECTION "LoadFirstSceneObjects" FORCE
LoadFirstSceneObjects:
    ldx.w #$0136
    stx.w $0F00
    ldx.w #$52B6
    stx.w $0F02
    jsl.l LoadEnemyPicture
    ldx.w #$532C
    stx.b eaPacket
    lda.b #$7E
    sta.b eaPacketBank
    ldx.w #$2000
    ldy.w #$4000
    jsr.w TransferSceneWords
    ldx.w #$52CC
    stx.b eaPacket
    lda.b #$7E
    sta.b eaPacketBank
    lda.b #$10
    xba
    lda.b #$10
    jsr.w LoadSceneColors
    ldx.w #$0000
LoadFirstSceneObjectsLoop36:
    lda.w $52CC,x
    sta.w $4B1C,x
    inx
    cpx.w #$0040
    bne LoadFirstSceneObjectsLoop36
LoadFirstSceneObjectsEnd:
.ENDS

; Clear the staging buffer. Place a 16 by 20 grid with
; tile indices in row-major order and palette one.
.BANK 42 SLOT 0
.ORG $832D
.SECTION "BuildSceneTileGrid" FORCE
BuildSceneTileGrid:
    ldx.w #$0000
    lda.b #$00
BuildSceneTileGridLoop05:
    sta.w wEaScratch,x
    inx
    sta.w wEaScratch,x
    inx
    cpx.w #$0800
    bne BuildSceneTileGridLoop05
    ldy.w #$0000
    lda.b #$14
    sta.b $42
    ldx.w #$0000
    stx.b $3C
    stz.b $41
BuildSceneTileGridLoop20:
    lda.b $41
    asl a
    rep #$20
    and.w #$00FF
    clc
    adc.b $3C
    tax
    tya
    sep #$20
    sta.w wEaScratch,x
    xba
    ora.b #$04
    sta.w $52B7,x
    iny
    inc.b $41
    lda.b $41
    cmp.b #$10
    bne BuildSceneTileGridLoop20
    stz.b $41
    rep #$20
    lda.b $3C
    clc
    adc.w #$0040
    sta.b $3C
    sep #$20
    dec.b $42
    bne BuildSceneTileGridLoop20
BuildSceneTileGridEnd:
.ENDS

; Send the grid, then install two indirect scroll tables
; for horizontal and vertical BG1 offsets. Enable NMI.
.BANK 42 SLOT 0
.ORG $8380
.SECTION "ConfigureSceneDistortion" FORCE
ConfigureSceneDistortion:
    ldx.w #$6C00
    ldy.w #$0800
    jsr.w SendSceneScratch
    lda.b #$0E
    sta.b $38
    ldy.w #$0000
ConfigureSceneDistortionLoop10:
    lda.b #$90
    sta.w wEaHDMA3,y
    rep #$20
    lda.w #$3389
    sta.w $3358,y
    sep #$20
    iny
    iny
    iny
    dec.b $38
    bne ConfigureSceneDistortionLoop10
    lda.b #$00
    sta.w wEaHDMA3,y
    lda.b #$42
    sta.l DMAP3
    lda.b #$0D
    sta.l BBAD3
    rep #$20
    lda.w #$3357
    sta.l A1TL3
    sep #$20
    lda.b #$7E
    sta.l DASB3
    sta.l A1B3
    lda.b #$E4
    sta.w wEaHDMA4
    ldx.w #$35E1
    stx.w $35B0
    lda.b #$FC
    sta.w $35B2
    ldx.w #$36A9
    stx.w $35B3
    stz.w $35B5
    ldx.w #$0000
    lda.b #$D8
ConfigureSceneDistortionLoop6A:
    sta.w wEaRaster,x
    inx
    stz.w wEaRaster,x
    inx
    cpx.w #$01C0
    bne ConfigureSceneDistortionLoop6A
    lda.b #$42
    sta.l $004340
    lda.b #$0E
    sta.l $004341
    rep #$20
    lda.w #$35AF
    sta.l $004342
    sep #$20
    lda.b #$7E
    sta.l $004347
    sta.l $004344
    lda.w wEaHdma
    ora.b #$18
    sta.w wEaHdma
    jsr.w HideSceneObjects
    lda.b #$16
    sta.b eaSub
    sta.b eaMain
    lda.b #$01
    sta.b eaBrightness
    sta.l INIDISP
    lda.b #$81
    sta.l NMITIMEN
    jsr.w WaitSceneFrame
    jmp.w BeginFirstSequence
ConfigureSceneDistortionEnd:
.ENDS

; Replace BG2 Y with one minus its previous value.
.BANK 42 SLOT 0
.ORG $843D
.SECTION "ToggleSceneOffset" FORCE
ToggleSceneOffset:
    rep #$20
    lda.w #$0001
    sec
    sbc.b eaY2
    sta.b eaY2
    sep #$20
    rts
ToggleSceneOffsetEnd:
.ENDS

; Six timed five-byte descriptors. Draw intact actors
; until the selected phase, then start their motion slots.
; Each group lasts sixteen ticks.
.BANK 42 SLOT 0
.ORG $8468
.SECTION "DrawSceneActors" FORCE
DrawSceneActors:
    sep #$20
    stz.b $44
    ldx.w #$0000
DrawSceneActorsLoop07:
    lda.l $EA844A,x
    inx
    cmp.w wEaSpawnGroup
    bne TestSceneSpawnTime
    lda.w wEaSpawnWait
    bne DrawSceneActorsAt6C
    jsr.w AllocateSceneMotion
    lda.l $EA844A,x
    inx
    sta.w wEaMotionX,y
    lda.l $EA844A,x
    inx
    sec
    sbc.b #$08
    sta.w wEaMotionY,y
    lda.l $EA844A,x
    inx
    inx
    cmp.b #$04
    bne DrawSceneActorsAt3B
    lda.b #$01
    sta.w wEaMotionKind,y
DrawSceneActorsAt3B:
    cmp.b #$0F
    bne DrawSceneActorsAt4C
    lda.b #$02
    sta.w wEaMotionKind,y
    lda.w wEaMotionX,y
    adc.b #$02
    sta.w wEaMotionX,y
DrawSceneActorsAt4C:
    cmp.b #$10
    bne DrawSceneActorsAt5D
    lda.b #$03
    sta.w wEaMotionKind,y
    lda.w wEaMotionX,y
    sbc.b #$02
    sta.w wEaMotionX,y
DrawSceneActorsAt5D:
    lda.b #$E0
    sta.b $08
    stz.b $09
    lda.b $44
    jsr.w SetSceneObject
    bra DrawSceneActorsAtA0
TestSceneSpawnTime:
    bcs DrawIntactSceneActor
DrawSceneActorsAt6C:
    inx
    inx
    inx
    inx
    bra DrawSceneActorsAtA0
DrawIntactSceneActor:
    lda.l $EA844A,x
    inx
    sta.b $06
    stz.b $07
    lda.l $EA844A,x
    inx
    sec
    sbc.b eaY2
    sta.b $08
    stz.b $09
    lda.b #$38
    sta.b $0A
    lda.l $EA844A,x
    inx
    sta.b $0B
    lda.l $EA844A,x
    inx
    sta.b $0C
    phx
    lda.b $44
    jsr.w SetSceneObject
    plx
DrawSceneActorsAtA0:
    inc.b $44
    lda.b $44
    cmp.b #$06
    beq DrawSceneActorsAtAB
    brl DrawSceneActorsLoop07
DrawSceneActorsAtAB:
    lda.w wEaSpawnWait
    inc a
    cmp.b #$10
    bne DrawSceneActorsAtB8
    inc.w wEaSpawnGroup
    lda.b #$00
DrawSceneActorsAtB8:
    sta.w wEaSpawnWait
    rts
DrawSceneActorsEnd:
.ENDS

; Advance to frame 55 and hold. Change tile every eight.
.BANK 42 SLOT 0
.ORG $8524
.SECTION "AnimateSceneCenter" FORCE
AnimateSceneCenter:
    lda.b #$70
    sta.b $06
    stz.b $07
    rep #$20
    lda.w #$0060
    sec
    sbc.b eaY2
    sta.b $08
    sep #$20
    lda.b #$38
    sta.b $0A
    lda.w $52A1
    cmp.b #$37
    beq AnimateSceneCenterAt1E
    inc a
AnimateSceneCenterAt1E:
    sta.w $52A1
    lsr a
    lsr a
    lsr a
    clc
    adc.b #$08
    sta.b $0B
    lda.b #$01
    sta.b $0C
    lda.b #$3C
    jsr.w SetSceneObject
    rts
AnimateSceneCenterEnd:
.ENDS

; One triple per group starting at eight. A zero type
; spawns a pair, separated by 25 pixels.
.BANK 42 SLOT 0
.ORG $85C9
.SECTION "SpawnSceneParticles" FORCE
SpawnSceneParticles:
    lda.w wEaSpawnWait
    bne SpawnSceneParticlesAt0C
    lda.w wEaSpawnGroup
    cmp.b #$08
    bcs SpawnSceneParticlesAt0D
SpawnSceneParticlesAt0C:
    rts
SpawnSceneParticlesAt0D:
    sec
    sbc.b #$08
    rep #$20
    and.w #$00FF
    sta.b $38
    asl a
    clc
    adc.b $38
    tax
    sep #$20
    jsr.w AllocateSceneMotion
    lda.l $EA8557,x
    bne SpawnSceneParticlesAt55
    lda.b #$02
    sta.w wEaMotionKind,y
    lda.l $EA8558,x
    sta.b $40
    sta.w wEaMotionX,y
    lda.l $EA8559,x
    sta.b $41
    sta.w wEaMotionY,y
    jsr.w AllocateSceneMotion
    lda.b #$03
    sta.w wEaMotionKind,y
    lda.b $40
    clc
    adc.b #$19
    sta.w wEaMotionX,y
    lda.b $41
    sta.w wEaMotionY,y
    bra SpawnSceneParticlesAt66
SpawnSceneParticlesAt55:
    sta.w wEaMotionKind,y
    lda.l $EA8558,x
    sta.w wEaMotionX,y
    lda.l $EA8559,x
    sta.w wEaMotionY,y
SpawnSceneParticlesAt66:
    rts
SpawnSceneParticlesEnd:
.ENDS

; Read one of six callbacks through the direct-page
; trampoline. Active slots draw at OAM indices 10..38.
.BANK 42 SLOT 0
.ORG $863C
.SECTION "UpdateSceneMotion" FORCE
UpdateSceneMotion:
    ldx.w #$0000
    lda.b #$0A
    sta.b eaSpritesLeft
UpdateSceneMotionLoop07:
    lda.w wEaMotionKind,x
    beq NextMovingSceneActor
    dec a
    phx
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l SceneMotionHandlers,x
    sta.b eaCallback
    sep #$20
    plx
    jmp ($067B)
DrawMovingSceneActor:
    lda.w wEaMotionX,x
    sta.b $06
    lda.w wEaMotionXHi,x
    sta.b $07
    lda.w wEaMotionY,x
    sta.b $08
    lda.w wEaMotionYHi,x
    sta.b $09
    lda.b eaSpritesLeft
    jsr.w SetSceneObject
NextMovingSceneActor:
    inc.b eaSpritesLeft
    inx
    cpx.w #$001D
    bne UpdateSceneMotionLoop07
    rts
UpdateSceneMotionEnd:
.ENDS

; Follow the first velocity curve, starting at tile four.
; Hide on tick 62.
.BANK 42 SLOT 0
.ORG $86A5
.SECTION "RaiseSceneParticle" FORCE
RaiseSceneParticle:
    ldy.w #$867F
    sty.b eaMotion
    jsr.w StepSceneMotion
    lda.w wEaAge,x
    inc a
    sta.w wEaAge,x
    sta.b $38
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.b #$04
    sta.b $0B
    stz.b $0C
    lda.b #$38
    sta.b $0A
    lda.b $38
    cmp.b #$3E
    bne RaiseSceneParticleAt2E
    stz.w wEaMotionKind,x
    lda.b #$E0
    sta.w wEaMotionY,x
RaiseSceneParticleAt2E:
    brl DrawMovingSceneActor
RaiseSceneParticleEnd:
.ENDS

; Use tile zero as the start of the animation.
.BANK 42 SLOT 0
.ORG $86D6
.SECTION "RaiseSceneLeft" FORCE
RaiseSceneLeft:
    lda.b #$00
    sta.b $3C
    bra RaiseScenePair
RaiseSceneLeftEnd:
.ENDS

; Use tile eight as the start of the animation.
.BANK 42 SLOT 0
.ORG $86DC
.SECTION "RaiseSceneRight" FORCE
RaiseSceneRight:
    lda.b #$08
    sta.b $3C
RaiseSceneRightEnd:
.ENDS

; Shared velocity stream and 62-tick lifetime.
.BANK 42 SLOT 0
.ORG $86E0
.SECTION "RaiseScenePair" FORCE
RaiseScenePair:
    ldy.w #$8683
    sty.b eaMotion
    jsr.w StepSceneMotion
    lda.w wEaAge,x
    inc a
    sta.w wEaAge,x
    sta.b $38
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.b $3C
    sta.b $0B
    stz.b $0C
    lda.b #$38
    sta.b $0A
    lda.b $38
    cmp.b #$3E
    bne RaiseScenePairAt2E
    stz.w wEaMotionKind,x
    lda.b #$E0
    sta.w wEaMotionY,x
RaiseScenePairAt2E:
    brl DrawMovingSceneActor
RaiseScenePairEnd:
.ENDS

; Stop when the low Y byte falls below five.
.BANK 42 SLOT 0
.ORG $8711
.SECTION "RaiseSceneMarker" FORCE
RaiseSceneMarker:
    ldy.w #$8685
    sty.b eaMotion
    jsr.w StepSceneMotion
    inc.w wEaAge,x
    lda.b #$0C
    sta.b $0B
    stz.b $0C
    lda.b #$38
    sta.b $0A
    lda.w wEaMotionY,x
    cmp.b #$05
    bcs RaiseSceneMarkerAt24
    stz.w wEaMotionKind,x
    lda.b #$E0
    sta.w wEaMotionY,x
RaiseSceneMarkerAt24:
    brl DrawMovingSceneActor
RaiseSceneMarkerEnd:
.ENDS

; Spawn a rising trail at tick 80. Move left every fourth
; tick after that and hide at tick 200.
.BANK 42 SLOT 0
.ORG $8772
.SECTION "DriftSceneLeft" FORCE
DriftSceneLeft:
    ldy.w #$8738
    sty.b eaMotion
    jsr.w StepSceneMotion
    lda.w wEaAge,x
    inc a
    sta.w wEaAge,x
    sta.b $38
    cmp.b #$50
    bcc DriftSceneLeftAt4A
    bne DriftSceneLeftAt3C
    jsr.w AllocateSceneMotion
    lda.b #$01
    sta.w wEaMotionKind,y
    lda.w wEaMotionX,x
    clc
    adc.b #$14
    sta.w wEaMotionX,y
    lda.w wEaMotionY,x
    sta.w wEaMotionY,y
    lda.b #$10
    sta.w wEaMotionIndex,y
    lda.w wEaMotionY,x
    clc
    adc.b #$F8
    sta.w wEaMotionY,x
DriftSceneLeftAt3C:
    lda.w wEaDrift,x
    inc a
    and.b #$03
    sta.w wEaDrift,x
    bne DriftSceneLeftAt4A
    dec.w wEaMotionX,x
DriftSceneLeftAt4A:
    lda.b #$38
    sta.b $0A
    lda.b #$11
    sta.b $0B
    lda.b #$01
    sta.b $0C
    lda.b $38
    cmp.b #$C8
    bne DriftSceneLeftAt64
    stz.w wEaMotionKind,x
    lda.b #$E0
    sta.w wEaMotionY,x
DriftSceneLeftAt64:
    brl DrawMovingSceneActor
DriftSceneLeftEnd:
.ENDS

; Spawn the partner at tick 80. Then move right every
; eighth tick and hide at tick 200.
.BANK 42 SLOT 0
.ORG $87D9
.SECTION "DriftSceneRight" FORCE
DriftSceneRight:
    ldy.w #$8738
    sty.b eaMotion
    jsr.w StepSceneMotion
    lda.w wEaAge,x
    inc a
    sta.w wEaAge,x
    sta.b $38
    cmp.b #$50
    bcc DriftSceneRightAt4D
    bne DriftSceneRightAt3F
    jsr.w AllocateSceneMotion
    lda.b #$04
    sta.w wEaMotionKind,y
    lda.w wEaMotionX,x
    sec
    sbc.b #$0C
    sta.w wEaMotionX,y
    lda.w wEaMotionY,x
    clc
    adc.b #$13
    sta.w wEaMotionY,y
    lda.b #$08
    sta.w wEaMotionIndex,y
    lda.w wEaMotionX,x
    clc
    adc.b #$08
    sta.w wEaMotionX,x
DriftSceneRightAt3F:
    lda.w wEaDrift,x
    inc a
    and.b #$07
    sta.w wEaDrift,x
    bne DriftSceneRightAt4D
    inc.w wEaMotionX,x
DriftSceneRightAt4D:
    lda.b #$38
    sta.b $0A
    lda.b #$12
    sta.b $0B
    lda.b #$01
    sta.b $0C
    lda.b $38
    cmp.b #$C8
    bne DriftSceneRightAt67
    stz.w wEaMotionKind,x
    lda.b #$E0
    sta.w wEaMotionY,x
DriftSceneRightAt67:
    brl DrawMovingSceneActor
DriftSceneRightEnd:
.ENDS

; A motion index selects duration then upward speed.
; Subtract speed from the split Y coordinate every frame.
.BANK 42 SLOT 0
.ORG $8843
.SECTION "StepSceneMotion" FORCE
StepSceneMotion:
    lda.b #$EA
    sta.b eaMotionBank
    lda.w wEaMotionIndex,x
    rep #$20
    and.w #$00FF
    asl a
    tay
    lda [eaMotion],y
    sta.b $38
    sep #$20
    inc.w wEaMotionTick,x
    lda.w wEaMotionTick,x
    cmp.b $38
    bcc StepSceneMotionAt24
    inc.w wEaMotionIndex,x
    stz.w wEaMotionTick,x
StepSceneMotionAt24:
    lda.w wEaMotionY,x
    sec
    sbc.b $39
    sta.w wEaMotionY,x
    lda.w wEaMotionYHi,x
    sbc.b #$00
    sta.w wEaMotionYHi,x
    rts
StepSceneMotionEnd:
.ENDS

; Use the first inactive slot. Full occupancy selects
; overflow slot 29, outside the regular tick loop.
.BANK 42 SLOT 0
.ORG $8879
.SECTION "AllocateSceneMotion" FORCE
AllocateSceneMotion:
    ldy.w #$0000
AllocateSceneMotionLoop03:
    lda.w wEaMotionKind,y
    beq AllocateSceneMotionAt0E
    iny
    cpy.w #$001D
    bne AllocateSceneMotionLoop03
AllocateSceneMotionAt0E:
    lda.b #$00
    sta.w wEaMotionKind,y
    sta.w wEaMotionX,y
    sta.w wEaMotionXHi,y
    sta.w wEaMotionY,y
    sta.w wEaMotionYHi,y
    sta.w wEaAge,y
    sta.w wEaDrift,y
    sta.w $4EE9,y
    sta.w wEaMotionIndex,y
    sta.w wEaMotionTick,y
    rts
AllocateSceneMotionEnd:
.ENDS

; Clear ten arrays of thirty bytes.
.BANK 42 SLOT 0
.ORG $88A8
.SECTION "ClearSceneMotion" FORCE
ClearSceneMotion:
    ldx.w #$0000
    lda.b #$00
ClearSceneMotionLoop05:
    sta.w wEaMotionKind,x
    inx
    cpx.w #$012C
    bne ClearSceneMotionLoop05
    rts
ClearSceneMotionEnd:
.ENDS

; Negate the supplied base offset for BG1.
.BANK 42 SLOT 0
.ORG $88B7
.SECTION "SetSceneVertical" FORCE
SetSceneVertical:
    rep #$20
    lda.b $0E
    and.w #$00FF
    eor.w #$FFFF
    inc a
    sta.b eaY1
    sep #$20
    rts
SetSceneVerticalEnd:
.ENDS
