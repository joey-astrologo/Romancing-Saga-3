; 17/53. Cue 47 then start sequence 04 and undo darkening.
.BANK 0 SLOT 0
.ORG $CFCE
.SECTION "RestoreCycleColors" FORCE
RestoreCycleColors:
    ply
    jsr.w RemoveActionAtY
    lda.b #$47
    jsr.w SendFieldCue
    jsr.w LightenFieldCycle
    rts
RestoreCycleColorsEnd:
.ENDS

; 17/40 builds scroll entries with the 6000 mask.
.BANK 0 SLOT 0
.ORG $CFDB
.SECTION "StartFieldLinesHigh" FORCE
StartFieldLinesHigh:
    ply
    jsr.w RemoveActionAtY
    jsr.w SetVerticalLineOffsets
    rts
StartFieldLinesHighEnd:
.ENDS

; 17/51 calls the paced FF:B1E4 effect.
.BANK 0 SLOT 0
.ORG $CFE3
.SECTION "RunLongFieldFlash" FORCE
RunLongFieldFlash:
    ply
    jsr.w RemoveActionAtY
    jsl.l PlayTimedFade
    rts
RunLongFieldFlashEnd:
.ENDS

; 17/50 uses the 2000 mask.
.BANK 0 SLOT 0
.ORG $CFEC
.SECTION "StartFieldLinesLow" FORCE
StartFieldLinesLow:
    ply
    jsr.w RemoveActionAtY
    jsr.w SetTwoAxisLineOffsets
    rts
StartFieldLinesLowEnd:
.ENDS

; 17/41 resets the display mode and horizontal offsets.
.BANK 0 SLOT 0
.ORG $CFF4
.SECTION "RestoreFieldLines" FORCE
RestoreFieldLines:
    ply
    jsr.w RemoveActionAtY
    jsr.w ClearLineOffsets
    rts
RestoreFieldLinesEnd:
.ENDS

; 17/42 clears the phase and sets up indirect HDMA.
.BANK 0 SLOT 0
.ORG $CFFC
.SECTION "InitFieldMosaicLines" FORCE
InitFieldMosaicLines:
    ply
    jsr.w RemoveActionAtY
    stz.w wEffectPosition
    jsr.w StartColorLines
    rts
InitFieldMosaicLinesEnd:
.ENDS

; 17/5C. Start phase F0, vary mosaic size up and down with
; SETINI bit 3 and update the line effects every frame.
; Stop at phase 20, clearing both display registers.
.BANK 0 SLOT 0
.ORG $D007
.SECTION "PulseFieldMosaic" FORCE
PulseFieldMosaic:
    ply
    jsr.w RemoveActionAtY
    jsl.l WaitForVBlank
    lda.b #$03
    sta.l TM
    lda.b #$13
    sta.l TS
    lda.b #$BF
    sta.l CGADSUB
    lda.b #$F0
    sta.w wEffectPosition
    jsl.l WaitForVBlank
    jsr.w StartColorLines
    lda.b #$00
PulseFieldMosaicLoop28:
    pha
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    pla
    pha
    asl a
    asl a
    asl a
    asl a
    ora.b #$03
    sta.b $8D
    sta.l MOSAIC
    lda.b $8D
    lsr a
    and.b #$08
    sta.l SETINI
    pla
    bit.b #$80
    bne PulseFieldMosaicAt5C
    inc a
    cmp.b #$06
    bcc PulseFieldMosaicAt63
    ora.b #$80
    bra PulseFieldMosaicAt63
PulseFieldMosaicAt5C:
    dec a
    cmp.b #$7F
    bne PulseFieldMosaicAt63
    lda.b #$00
PulseFieldMosaicAt63:
    pha
    and.b #$0F
    cmp.b #$03
    bne PulseFieldMosaicAt74
    inc.w wEffectPosition
    lda.w wEffectPosition
    cmp.b #$20
    beq PulseFieldMosaicAt78
PulseFieldMosaicAt74:
    pla
    jmp.w PulseFieldMosaicLoop28
PulseFieldMosaicAt78:
    pla
    jsl.l WaitForVBlank
    lda.b #$00
    sta.l SETINI
    sta.l MOSAIC
    rts
PulseFieldMosaicEnd:
.ENDS

; 17/4C. FF:06B8 requests the 6800 transfer.
.BANK 0 SLOT 0
.ORG $D08F
.SECTION "ReloadFieldGraphic" FORCE
ReloadFieldGraphic:
    ply
    jsr.w RemoveActionAtY
    jsl.l DrawFixedStampLong
    rts
ReloadFieldGraphicEnd:
.ENDS

; 17/4B. Clear brightness, run one tick and enter 0B6A.
.BANK 0 SLOT 0
.ORG $D098
.SECTION "BlankFieldForTransfer" FORCE
BlankFieldForTransfer:
    ply
    jsr.w RemoveActionAtY
    lda.b #$00
    sta.b dpDisplayControl
    jsr.w RunFrameWithoutVm
    jsr.w ShowBlackBackdrop
    rts
BlankFieldForTransferEnd:
.ENDS

; 17/45. Show frames 21..23 with facing 4. Finish at
; facing 3 frame 0, marking every frame dirty.
.BANK 0 SLOT 0
.ORG $D0A7
.SECTION "AnimateSecondActor" FORCE
AnimateSecondActor:
    ply
    jsr.w RemoveActionAtY
    stz.w $D8D6
    lda.w wActorOneAttribute
    and.b #$BF
    sta.w wActorOneAttribute
    lda.b #$04
    sta.w wActorOneFacing
    lda.b #$21
    sta.w wActorOneFrame
    lda.w wActorOneAttribute
    ora.b #$80
    sta.w wActorOneAttribute
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    lda.b #$04
    sta.w wActorOneFacing
    lda.b #$22
    sta.w wActorOneFrame
    lda.w wActorOneAttribute
    ora.b #$80
    sta.w wActorOneAttribute
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    lda.b #$04
    sta.w wActorOneFacing
    lda.b #$23
    sta.w wActorOneFrame
    lda.w wActorOneAttribute
    ora.b #$80
    sta.w wActorOneAttribute
    jsr.w RunFrameWithoutVm
    lda.b #$03
    sta.w wActorOneFacing
    lda.b #$00
    sta.w wActorOneFrame
    lda.w wActorOneAttribute
    ora.b #$80
    sta.w wActorOneAttribute
    jsr.w RunFrameWithoutVm
    rts
AnimateSecondActorEnd:
.ENDS

; 17/46 enables pose remapping in AdjustFieldPose.
.BANK 0 SLOT 0
.ORG $D111
.SECTION "SelectSpecialPose" FORCE
SelectSpecialPose:
    ply
    jsr.w RemoveActionAtY
    lda.b #$01
    sta.w wSpecialActorPose
    rts
SelectSpecialPoseEnd:
.ENDS

; 17/43. Enable wrapping, clear special pose and run
; lead task 1B with parameter 5B.
.BANK 0 SLOT 0
.ORG $D11B
.SECTION "StartLeadTask5B" FORCE
StartLeadTask5B:
    ply
    jsr.w RemoveActionAtY
    lda.b #$01
    sta.w wWrapEdges
    sta.w $D8D6
    stz.w wSpecialActorPose
    lda.b #$1B
    sta.w wArrivalTask
    lda.b #$5B
    sta.w wArrivalArgument
    jsr.w StartLeadTask
    rts
StartLeadTask5BEnd:
.ENDS

; 17/44. Use task 1B with parameter CF.
.BANK 0 SLOT 0
.ORG $D138
.SECTION "StartLeadTaskCF" FORCE
StartLeadTaskCF:
    ply
    jsr.w RemoveActionAtY
    lda.b #$1B
    sta.w wArrivalTask
    lda.b #$CF
    sta.w wArrivalArgument
    jsr.w StartLeadTask
    rts
StartLeadTaskCFEnd:
.ENDS

; 17/3D calls the level increment.
.BANK 0 SLOT 0
.ORG $D14A
.SECTION "RaiseFieldScroll" FORCE
RaiseFieldScroll:
    ply
    jsr.w RemoveActionAtY
    jsr.w IncreaseSceneScroll
    rts
RaiseFieldScrollEnd:
.ENDS

; 17/3E calls the level decrement.
.BANK 0 SLOT 0
.ORG $D152
.SECTION "LowerFieldScroll" FORCE
LowerFieldScroll:
    ply
    jsr.w RemoveActionAtY
    jsr.w DecreaseSceneScroll
    rts
LowerFieldScrollEnd:
.ENDS

; 17/3F copies the event scratch word to D8E4.
.BANK 0 SLOT 0
.ORG $D15A
.SECTION "SetTimedTriggerAction" FORCE
SetTimedTriggerAction:
    ply
    jsr.w RemoveActionAtY
    rep #$20
    lda.w wEventScratch
    sta.w wTimedTriggerAction
    sep #$20
    rts
SetTimedTriggerActionEnd:
.ENDS

; Cycle through seven groups of four colors. Two passes
; raise the bias by two every three ticks, then six passes
; lower it by two every two ticks. Finish at -56.
.BANK 0 SLOT 0
.ORG $D169
.SECTION "DarkenFieldCycle" FORCE
DarkenFieldCycle:
    stz.w wEffectChannelBias
    lda.b #$02
DarkenFieldCycleLoop05:
    pha
    lda.b #$00
DarkenFieldCycleLoop08:
    pha
    rep #$20
    and.w #$0003
    asl a
    asl a
    asl a
    sta.b $8D
    sep #$20
    pla
    pha
    and.b #$04
    lsr a
    lsr a
    clc
    adc.b #$FC
    jsr.w QueueCycleColors
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    inc.w wEffectChannelBias
    inc.w wEffectChannelBias
    pla
    inc a
    cmp.b #$07
    bne DarkenFieldCycleLoop08
    pla
    dec a
    bne DarkenFieldCycleLoop05
    lda.b #$06
DarkenFieldCycleLoop3C:
    pha
    lda.b #$00
DarkenFieldCycleLoop3F:
    pha
    rep #$20
    and.w #$0003
    asl a
    asl a
    asl a
    sta.b $8D
    sep #$20
    pla
    pha
    and.b #$04
    lsr a
    lsr a
    clc
    adc.b #$FC
    jsr.w QueueCycleColors
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    lda.w wEffectChannelBias
    sec
    sbc.b #$02
    sta.w wEffectChannelBias
    pla
    inc a
    cmp.b #$07
    bne DarkenFieldCycleLoop3F
    pla
    dec a
    bne DarkenFieldCycleLoop3C
    rts
DarkenFieldCycleEnd:
.ENDS

; Queue timed sequence 04. Traverse the seven groups in
; reverse six times and approach zero bias from below.
; Finish on FD offset 18.
.BANK 0 SLOT 0
.ORG $D1DB
.SECTION "LightenFieldCycle" FORCE
LightenFieldCycle:
    rep #$20
    lda.w #$041A
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    sep #$20
    lda.b #$06
LightenFieldCycleLoop0F:
    pha
    lda.b #$06
LightenFieldCycleLoop12:
    pha
    rep #$20
    and.w #$0003
    asl a
    asl a
    asl a
    sta.b $8D
    sep #$20
    pla
    pha
    and.b #$04
    lsr a
    lsr a
    clc
    adc.b #$FC
    jsr.w QueueCycleColors
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    lda.w wEffectChannelBias
    beq LightenFieldCycleAt44
    lda.w wEffectChannelBias
    clc
    adc.b #$02
    sta.w wEffectChannelBias
    bmi LightenFieldCycleAt44
    stz.w wEffectChannelBias
LightenFieldCycleAt44:
    pla
    dec a
    bpl LightenFieldCycleLoop12
    pla
    dec a
    bne LightenFieldCycleLoop0F
    rep #$20
    lda.w #$0018
    sta.b $8D
    sep #$20
    lda.b #$FD
    jsr.w QueueCycleColors
    jsr.w RunFrameWithoutVm
    rts
LightenFieldCycleEnd:
.ENDS

; Read four words from EC:C400 + 32*A + offset.
; Scale in BB25 and append a CGRAM transfer at 48.
.BANK 0 SLOT 0
.ORG $D239
.SECTION "QueueCycleColors" FORCE
QueueCycleColors:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b $8D
    tax
    lda.l $ECC400,x
    sta.w wEffectColors
    lda.l $ECC402,x
    sta.w $BB27
    lda.l $ECC404,x
    sta.w $BB29
    lda.l $ECC406,x
    sta.w $BB2B
    sep #$20
    jsr.w ScaleCycleColors
    ldx.b dpQueue0100Cursor
    rep #$20
    lda.w #$BB25
    sta.b $03,x
    lda.w #$0008
    sta.b $06,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    lda.b #$48
    sta.b $01,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    rts
QueueCycleColorsEnd:
.ENDS

; Walk the four words through DP 90.
.BANK 0 SLOT 0
.ORG $D292
.SECTION "ScaleCycleColors" FORCE
ScaleCycleColors:
    rep #$20
    lda.w #$BB25
    sta.b $90
    sep #$20
    lda.b #$04
    sta.b $92
ScaleCycleColorsLoop0D:
    jsr.w ScaleFieldColor
    rep #$20
    inc.b $90
    inc.b $90
    sep #$20
    dec.b $92
    bne ScaleCycleColorsLoop0D
    rts
ScaleCycleColorsEnd:
.ENDS

; Extract the three five-bit components of one BGR555
; word, bias them independently and recombine.
.BANK 0 SLOT 0
.ORG $D2AF
.SECTION "ScaleFieldColor" FORCE
ScaleFieldColor:
    lda ($90)
    and.b #$1F
    jsr.w BiasFieldChannel
    sta.b $94
    stz.b $95
    rep #$20
    lda ($90)
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    and.b #$1F
    jsr.w BiasFieldChannel
    rep #$20
    and.w #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.b $94
    sta.b $94
    lda ($90)
    sep #$20
    xba
    lsr a
    lsr a
    and.b #$1F
    jsr.w BiasFieldChannel
    asl a
    asl a
    ora.b $95
    sta.b $95
    rep #$20
    lda.b $94
    sta ($90)
    sep #$20
    rts
ScaleFieldColorEnd:
.ENDS

; Add the signed cycle bias. Negative becomes zero and
; values of 32 or more become 31.
.BANK 0 SLOT 0
.ORG $D2F3
.SECTION "BiasFieldChannel" FORCE
BiasFieldChannel:
    clc
    adc.w wEffectChannelBias
    bpl BiasFieldChannelAt08
    lda.b #$00
BiasFieldChannelAt08:
    cmp.b #$20
    bcc BiasFieldChannelAt0E
    lda.b #$1F
BiasFieldChannelAt0E:
    rts
BiasFieldChannelEnd:
.ENDS

; Select one of seven IDs at FC:F400 + 7*set. Add the
; alternate byte and choose the EC page by layout bits
; 0..1. Destination is 16 times the one-based index.
.BANK 0 SLOT 0
.ORG $D302
.SECTION "QueueFieldPalette" FORCE
QueueFieldPalette:
    rep #$20
    and.w #$00FF
    sta.b $8D
    lda.w wFieldColorSet
    and.w #$00FF
    sta.b $90
    asl a
    asl a
    asl a
    sec
    sbc.b $90
    clc
    adc.b $8D
    tax
    lda.b dpQueue0100Cursor
    sec
    sbc.w #$0100
    tay
    sep #$20
    inc.b $8D
    asl.b $8D
    asl.b $8D
    asl.b $8D
    asl.b $8D
    lda.l $FCF400,x
    clc
    adc.b $93
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    pha
    lda.w wMapLayout
    and.w #$0003
    xba
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$A400
    sta.b $90
    pla
    clc
    adc.b $90
    sta.w $0103,y
    lda.w #$0020
    sta.w $0106,y
    sep #$20
    lda.b #$EC
    sta.w $0105,y
    lda.b $8D
    sta.w $0101,y
    lda.b #$40
    sta.w $0100,y
    lda.b #$00
    sta.w $0108,y
    rep #$20
    tya
    clc
    adc.w #$0008
    clc
    adc.w #$0100
    sta.b dpQueue0100Cursor
    sep #$20
    rts
QueueFieldPaletteEnd:
.ENDS

; Search active object IDs from the end. Queue 32 bytes
; from EC:8000 + 32*replacement into the matching OBJ row.
; Return without appending when absent.
.BANK 0 SLOT 0
.ORG $D385
.SECTION "ReplaceObjectPalette" FORCE
ReplaceObjectPalette:
    lda.b #$00
    xba
    lda.w wObjectPaletteCount
    tax
ReplaceObjectPaletteLoop07:
    lda.w wObjectPaletteCount,x
    cmp.b $8D
    beq ReplaceObjectPaletteAt12
    dex
    bne ReplaceObjectPaletteLoop07
    rts
ReplaceObjectPaletteAt12:
    dex
    txa
    clc
    adc.b #$08
    asl a
    asl a
    asl a
    asl a
    sta.b $8F
    ldx.b dpQueue0100Cursor
    lda.b #$EC
    sta.b $05,x
    lda.b $8F
    sta.b $01,x
    lda.b #$40
    sta.b $00,x
    lda.b #$00
    sta.b $08,x
    rep #$20
    lda.b $8E
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc.w #$8000
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    rts
ReplaceObjectPaletteEnd:
.ENDS

; Apply all seven IDs in order to CGRAM rows 1..7.
.BANK 0 SLOT 0
.ORG $D3D4
.SECTION "QueueFieldPaletteSet" FORCE
QueueFieldPaletteSet:
    rep #$20
    and.w #$00FF
    sta.b $8D
    asl a
    asl a
    asl a
    sec
    sbc.b $8D
    tax
    lda.b dpQueue0100Cursor
    sec
    sbc.w #$0100
    tay
    sep #$20
    lda.b #$10
    sta.b $8D
    lda.b #$07
    sta.b $8E
QueueFieldPaletteSetLoop1F:
    lda.l $FCF400,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    pha
    lda.w wMapLayout
    and.w #$0003
    xba
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$A400
    sta.b $90
    pla
    clc
    adc.b $90
    sta.w $0103,y
    lda.w #$0020
    sta.w $0106,y
    sep #$20
    lda.b #$EC
    sta.w $0105,y
    lda.b $8D
    sta.w $0101,y
    clc
    adc.b #$10
    sta.b $8D
    lda.b #$40
    sta.w $0100,y
    rep #$20
    tya
    clc
    adc.w #$0008
    tay
    sep #$20
    inx
    dec.b $8E
    bne QueueFieldPaletteSetLoop1F
    lda.b #$00
    sta.w $0100,y
    rep #$20
    tya
    clc
    adc.w #$0100
    sta.b dpQueue0100Cursor
    sep #$20
    rts
QueueFieldPaletteSetEnd:
.ENDS

; 17/3B. Cycle four sizes forever, advancing the field at
; 06AA each time. No local RTS.
.BANK 0 SLOT 0
.ORG $D457
.SECTION "LoopFieldMosaic" FORCE
LoopFieldMosaic:
    ply
    jsr.w RemoveActionAtY
    lda.b #$00
LoopFieldMosaicLoop06:
    pha
    jsr.w RunFieldFrame
    pla
    inc a
    pha
    and.b #$03
    asl a
    asl a
    asl a
    asl a
    ora.b #$03
    sta.l MOSAIC
    pla
    jmp.w LoopFieldMosaicLoop06
LoopFieldMosaicEnd:
.ENDS

; 17/37. Alternate horizontal masks on adjacent scanlines.
.BANK 0 SLOT 0
.ORG $D474
.SECTION "CloseStripedWindow" FORCE
CloseStripedWindow:
    ply
    jsr.w RemoveActionAtY
    jsr.w WipeAlternatingLines
    rts
CloseStripedWindowEnd:
.ENDS

; 17/38 uses the camera-relative scanline effect.
.BANK 0 SLOT 0
.ORG $D47C
.SECTION "CloseScrolledWindow" FORCE
CloseScrolledWindow:
    ply
    jsr.w RemoveActionAtY
    jsr.w SplitFieldWindow
    rts
CloseScrolledWindowEnd:
.ENDS

; 17/39 enters the DD0C line and brightness loop.
.BANK 0 SLOT 0
.ORG $D484
.SECTION "RunFieldLineFade" FORCE
RunFieldLineFade:
    ply
    jsr.w RemoveActionAtY
    jsr.w FadeFieldLines
    rts
RunFieldLineFadeEnd:
.ENDS
