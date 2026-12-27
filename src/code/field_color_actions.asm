; 17/5A. Move the final layer in X then Y. Alternate
; color pairs, brighten, hold, darken, then reverse the pan.
.BANK 0 SLOT 0
.ORG $C68F
.SECTION "SweepThirdPlane" FORCE
SweepThirdPlane:
    ply
    jsr.w RemoveActionAtY
    lda.b #$01
    sta.w wScrollCycle
    rep #$20
    lda.w #$FFFF
    sta.w wScrollFinalX
    lda.w #$FFF8
    sta.w wFieldScrollRateX
    sep #$20
    lda.b #$02
SweepThirdPlaneLoop1B:
    pha
    jsr.w RunFrameWithoutVm
    pla
    dec a
    bne SweepThirdPlaneLoop1B
    jsr.w StopThirdPlane
    lda.b #$01
    sta.w wScrollCycle
    rep #$20
    lda.w #$FFFF
    sta.w wScrollFinalY
    lda.w #$0008
    sta.w wFieldScrollRateY
    sep #$20
    lda.b #$28
SweepThirdPlaneLoop3D:
    pha
    jsr.w RunFrameWithoutVm
    pla
    dec a
    bne SweepThirdPlaneLoop3D
    jsr.w StopThirdPlane
    lda.b #$28
SweepThirdPlaneLoop4A:
    pha
    jsr.w SwapThirdColorPairs
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsl.l BrightenThirdPlane
    pla
    dec a
    bne SweepThirdPlaneLoop4A
    lda.b #$28
SweepThirdPlaneLoop5E:
    pha
    jsr.w SwapThirdColorPairs
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    pla
    dec a
    bne SweepThirdPlaneLoop5E
    lda.b #$14
SweepThirdPlaneLoop6E:
    pha
    jsr.w SwapThirdColorPairs
    jsr.w RunFrameWithoutVm
    jsl.l DimThirdPlane
    jsr.w RunFrameWithoutVm
    jsl.l DimThirdPlane
    pla
    dec a
    bne SweepThirdPlaneLoop6E
    lda.b #$01
    sta.w wScrollCycle
    rep #$20
    lda.w #$FFFF
    sta.w wScrollFinalX
    lda.w #$0008
    sta.w wFieldScrollRateX
    lda.w #$FFFF
    sta.w wScrollFinalY
    lda.w #$FFF8
    sta.w wFieldScrollRateY
    sep #$20
    lda.b #$20
SweepThirdPlaneLoopA7:
    pha
    jsr.w RunFrameWithoutVm
    pla
    dec a
    bne SweepThirdPlaneLoopA7
    jsr.w StopThirdPlane
    lda.b #$01
    sta.w wScrollCycle
    rep #$20
    lda.w #$FFFF
    sta.w wScrollFinalX
    lda.w #$FFF8
    sta.w wFieldScrollRateX
    sep #$20
    lda.b #$04
SweepThirdPlaneLoopC9:
    pha
    jsr.w RunFrameWithoutVm
    pla
    dec a
    bne SweepThirdPlaneLoopC9
    jsr.w StopThirdPlane
    rts
SweepThirdPlaneEnd:
.ENDS

; Exchange the last two five-byte RGB records in each
; group of four. Convert sixteen records and queue colors.
.BANK 0 SLOT 0
.ORG $C764
.SECTION "SwapThirdColorPairs" FORCE
SwapThirdColorPairs:
    rep #$20
    ldx.w #$000A
SwapThirdColorPairsLoop05:
    lda.w $BABA,x
    pha
    lda.w wEffectColorA,x
    sta.w $BABA,x
    pla
    sta.w wEffectColorA,x
    lda.w $BABC,x
    pha
    lda.w wEffectColorSlot,x
    sta.w $BABC,x
    pla
    sta.w wEffectColorSlot,x
    sep #$20
    lda.w $BABE,x
    pha
    lda.w $BAB9,x
    sta.w $BABE,x
    pla
    sta.w $BAB9,x
    rep #$20
    txa
    clc
    adc.w #$0014
    tax
    cpx.w #$005A
    bne SwapThirdColorPairsLoop05
    sep #$20
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$10
    sta.b $8D
SwapThirdColorPairsLoop4A:
    rep #$20
    txa
    clc
    adc.w #$0005
    tax
    sep #$20
    jsl.l PackThirdLong
    dec.b $8D
    bne SwapThirdColorPairsLoop4A
    jsl.l QueueThirdLong
    rts
SwapThirdColorPairsEnd:
.ENDS

; 17/5B. Step downward at decreasing rates and pause.
; Reverse, toggle X, pulse the palette and disable TS.
.BANK 0 SLOT 0
.ORG $C7C5
.SECTION "OscillateThirdPlane" FORCE
OscillateThirdPlane:
    ply
    jsr.w RemoveActionAtY
    inc.w wFieldThirdColors
    jsl.l LoadThirdChannels
    jsl.l DimThirdPlane
    lda.b #$01
    sta.w wScrollCycle
    rep #$20
    lda.w #$FFFF
    sta.w wScrollFinalY
    lda.w #$0002
    sta.w wFieldScrollRateY
    sep #$20
    lda.b #$24
OscillateThirdPlaneLoop26:
    pha
    jsr.w RunFrameWithoutVm
    jsr.w ToggleThirdPosition
    pla
    dec a
    bne OscillateThirdPlaneLoop26
    lda.b #$01
    sta.w wScrollCycle
    rep #$20
    lda.w #$FFFF
    sta.w wScrollFinalY
    lda.w #$0001
    sta.w wFieldScrollRateY
    sep #$20
    lda.b #$10
OscillateThirdPlaneLoop48:
    pha
    jsr.w RunFrameWithoutVm
    jsr.w ToggleThirdPosition
    pla
    dec a
    bne OscillateThirdPlaneLoop48
    lda.b #$01
    sta.w wScrollCycle
    rep #$20
    lda.w #$AAAA
    sta.w wScrollFinalY
    lda.w #$0001
    sta.w wFieldScrollRateY
    sep #$20
    lda.b #$10
OscillateThirdPlaneLoop6A:
    pha
    jsr.w RunFrameWithoutVm
    jsr.w ToggleThirdPosition
    pla
    dec a
    bne OscillateThirdPlaneLoop6A
    jsr.w StopThirdPlane
    lda.b #$5A
OscillateThirdPlaneLoop7A:
    pha
    jsr.w RunFrameWithoutVm
    jsr.w ToggleThirdPosition
    pla
    dec a
    bne OscillateThirdPlaneLoop7A
    lda.b #$01
    sta.w wScrollCycle
    rep #$20
    lda.w #$AAAA
    sta.w wScrollFinalY
    lda.w #$FFFF
    sta.w wFieldScrollRateY
    sep #$20
    lda.b #$20
OscillateThirdPlaneLoop9C:
    pha
    jsr.w RunFrameWithoutVm
    jsr.w ToggleThirdPosition
    pla
    dec a
    bne OscillateThirdPlaneLoop9C
    lda.b #$08
OscillateThirdPlaneLoopA9:
    pha
    jsr.w PulseThirdColors
    jsr.w PulseThirdColors
    jsr.w PulseThirdColors
    jsr.w PulseThirdColors
    jsl.l DimThirdPlane
    pla
    dec a
    bne OscillateThirdPlaneLoopA9
    lda.b #$06
OscillateThirdPlaneLoopC0:
    pha
    jsr.w PulseThirdColors
    jsr.w PulseThirdColors
    jsr.w PulseThirdColors
    jsr.w PulseThirdColors
    jsl.l DimThirdPlane
    pla
    dec a
    bne OscillateThirdPlaneLoopC0
    lda.b #$01
    sta.w wScrollCycle
    rep #$20
    lda.w #$FFFF
    sta.w wScrollFinalY
    lda.w #$FFFF
    sta.w wFieldScrollRateY
    sep #$20
    lda.b #$03
OscillateThirdPlaneLoopEC:
    pha
    jsr.w PulseThirdColors
    jsr.w PulseThirdColors
    jsr.w PulseThirdColors
    jsr.w PulseThirdColors
    jsl.l DimThirdPlane
    pla
    dec a
    bne OscillateThirdPlaneLoopEC
    lda.b #$00
    sta.l TS
    jsr.w StopThirdPlane
    rts
OscillateThirdPlaneEnd:
.ENDS

; Pair two field ticks with subtract and add color steps.
.BANK 0 SLOT 0
.ORG $C8D0
.SECTION "PulseThirdColors" FORCE
PulseThirdColors:
    jsl.l DimThirdPlane
    jsr.w RunFrameWithoutVm
    jsr.w ToggleThirdPosition
    jsl.l BrightenThirdPlane
    jsr.w RunFrameWithoutVm
    jsr.w ToggleThirdPosition
    rts
PulseThirdColorsEnd:
.ENDS

; Invert bits 1 and 2 of the third X scroll.
.BANK 0 SLOT 0
.ORG $C8E5
.SECTION "ToggleThirdPosition" FORCE
ToggleThirdPosition:
    lda.w wScrollThirdX
    eor.b #$06
    sta.w wScrollThirdX
    rts
ToggleThirdPositionEnd:
.ENDS

; Isolated alternative. Use A as source offset and caller
; destination in 90. Continue after skipping the default.
.BANK 0 SLOT 0
.ORG $C8EE
.SECTION "QueueFourThirdColors" FORCE
QueueFourThirdColors:
    sta.b $8D
    stz.b $8E
    bra QueueThirdColorsAtEightAt0D
QueueFourThirdColorsEnd:
.ENDS

; Default destination is CGRAM 8. Read eight bytes at
; EC:A000 plus 32 times the palette ID plus the offset.
.BANK 0 SLOT 0
.ORG $C8F4
.SECTION "QueueThirdColorsAtEight" FORCE
QueueThirdColorsAtEight:
    sta.b $8D
    stz.b $8E
    rep #$20
    lda.w #$0008
    sta.b $90
    sep #$20
QueueThirdColorsAtEightAt0D:
    lda.w wFieldThirdColors
    ldx.b dpQueue0100Cursor
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc.w #$A000
    clc
    adc.b $8D
    sta.b $03,x
    inc a
    inc a
    sta.b $8D
    sep #$20
    lda.b #$EC
    sta.b $8F
    sta.b $05,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.b $90
    sta.b $01,x
    lda.w #$0008
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    rts
QueueThirdColorsAtEightEnd:
.ENDS

; Disconnected local delay with a stacked byte counter.
.BANK 0 SLOT 0
.ORG $C93F
.SECTION "WaitFortyFieldTicks" FORCE
WaitFortyFieldTicks:
    lda.b #$28
WaitFortyFieldTicksLoop02:
    pha
    jsr.w RunFrameWithoutVm
    pla
    dec a
    bne WaitFortyFieldTicksLoop02
    rts
WaitFortyFieldTicksEnd:
.ENDS

; Clear both masks and both rates without resetting position.
.BANK 0 SLOT 0
.ORG $C94A
.SECTION "StopThirdPlane" FORCE
StopThirdPlane:
    rep #$20
    stz.w wScrollFinalX
    stz.w wFieldScrollRateX
    stz.w wScrollFinalY
    stz.w wFieldScrollRateY
    sep #$20
    rts
StopThirdPlaneEnd:
.ENDS

; 17/33. Resolve EF00 and convert the slot offset to an
; actor index for the FF:9351 transition. Ignore missing slots.
.BANK 0 SLOT 0
.ORG $C95B
.SECTION "TransitionFromActor" FORCE
TransitionFromActor:
    ply
    jsr.w RemoveActionAtY
    jsr.w ResolveFieldActor
    cpx.w #$FFFF
    beq TransitionFromActorAt18
    rep #$20
    txa
    asl a
    asl a
    xba
    sep #$20
    jsl.l BeginEncounterZoom
TransitionFromActorAt18:
    rts
TransitionFromActorEnd:
.ENDS

; 17/34 resets the display and enters the field restore.
.BANK 0 SLOT 0
.ORG $C974
.SECTION "RedrawFieldService" FORCE
RedrawFieldService:
    ply
    jsr.w RemoveActionAtY
    jsr.w InitializeDisplayAndQueues
    jsr.w ResumeMenuField
    rts
RedrawFieldServiceEnd:
.ENDS

; 17/35 rebuilds sprites before expanding the visible region.
.BANK 0 SLOT 0
.ORG $C97F
.SECTION "OpenFieldIris" FORCE
OpenFieldIris:
    ply
    jsr.w RemoveActionAtY
    jsr.w BuildSpriteShadow
    jsr.w GrowFieldIris
    rts
OpenFieldIrisEnd:
.ENDS

; 17/36 shrinks the window and disables the main screen.
.BANK 0 SLOT 0
.ORG $C98A
.SECTION "CloseFieldIris" FORCE
CloseFieldIris:
    ply
    jsr.w RemoveActionAtY
    jsr.w ShrinkFieldIris
    rts
CloseFieldIrisEnd:
.ENDS

; 17/60 enters the alternate FF:7AA8 mask path.
.BANK 0 SLOT 0
.ORG $C992
.SECTION "SetFieldWindowMask" FORCE
SetFieldWindowMask:
    ply
    jsr.w RemoveActionAtY
    jsr.w RevealFieldObjects
    rts
SetFieldWindowMaskEnd:
.ENDS

; 17/6A resets the active count.
.BANK 0 SLOT 0
.ORG $C99A
.SECTION "ClearTimedSlotCount" FORCE
ClearTimedSlotCount:
    ply
    jsr.w RemoveActionAtY
    stz.w wTimedSlotCount
    rts
ClearTimedSlotCountEnd:
.ENDS

; 17/6B copies EF00 to the count.
.BANK 0 SLOT 0
.ORG $C9A2
.SECTION "SetTimedSlotCount" FORCE
SetTimedSlotCount:
    ply
    jsr.w RemoveActionAtY
    lda.w wEventScratch
    sta.w wTimedSlotCount
    rts
SetTimedSlotCountEnd:
.ENDS

; 17/79 looks up object palette ID 2C.
.BANK 0 SLOT 0
.ORG $C9AD
.SECTION "BeginPalette2C" FORCE
BeginPalette2C:
    ply
    jsr.w RemoveActionAtY
    jsl.l PulsePalette2C
    rts
BeginPalette2CEnd:
.ENDS

; 17/7A uses the saved 16-color work area.
.BANK 0 SLOT 0
.ORG $C9B6
.SECTION "FinishPalette2C" FORCE
FinishPalette2C:
    ply
    jsr.w RemoveActionAtY
    jsl.l DarkenPalette2C
    rts
FinishPalette2CEnd:
.ENDS

; 17/7D configures windows and color math in FF:76A6.
.BANK 0 SLOT 0
.ORG $C9BF
.SECTION "StartLayerWindow" FORCE
StartLayerWindow:
    ply
    jsr.w RemoveActionAtY
    jsl.l SplitFieldLines
    rts
StartLayerWindowEnd:
.ENDS

; 17/7F indexes eight-byte chest records. Test the flag
; in the third byte and write the current stage or stage+1.
.BANK 0 SLOT 0
.ORG $C9C8
.SECTION "AdvanceChestFlag" FORCE
AdvanceChestFlag:
    ply
    jsr.w RemoveActionAtY
    lda.w wChestIndex
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.w $D0F1,x
    jsl.l ReadChestFlagLong
    bne AdvanceChestFlagAt20
    lda.w wChestStage
    bra AdvanceChestFlagAt24
AdvanceChestFlagAt20:
    lda.w wChestStage
    inc a
AdvanceChestFlagAt24:
    jsl.l DrawChestStageLong
    rts
AdvanceChestFlagEnd:
.ENDS

; 17/7E uses the alternate FF:7770 window path.
.BANK 0 SLOT 0
.ORG $C9F1
.SECTION "ChangeLayerWindow" FORCE
ChangeLayerWindow:
    ply
    jsr.w RemoveActionAtY
    jsl.l FoldFieldVertically
    rts
ChangeLayerWindowEnd:
.ENDS

; 17/7C loads the FF:7328 display and clears BG3 offsets.
.BANK 0 SLOT 0
.ORG $C9FA
.SECTION "StartThirdWindow" FORCE
StartThirdWindow:
    ply
    jsr.w RemoveActionAtY
    jsl.l SplitFieldColumns
    rts
StartThirdWindowEnd:
.ENDS

; 17/80 clears the scanline mode before entering FF:74A4.
.BANK 0 SLOT 0
.ORG $CA03
.SECTION "ResumeThirdWindow" FORCE
ResumeThirdWindow:
    ply
    jsr.w RemoveActionAtY
    jsl.l WaveFieldColumns
    rts
ResumeThirdWindowEnd:
.ENDS

; 17/7B. Look up an actor. Pair the two FF effects while
; preserving the slot index on the stack.
.BANK 0 SLOT 0
.ORG $CA0C
.SECTION "PulseActorPalette" FORCE
PulseActorPalette:
    ply
    jsr.w RemoveActionAtY
    lda.w wEventScratch
    jsr.w ResolveFieldActor
    cpx.w #$FFFF
    beq PulseActorPaletteAt19
    phx
    jsl.l PulseActorRow
    plx
    jsl.l DarkenActorRow
PulseActorPaletteAt19:
    rts
PulseActorPaletteEnd:
.ENDS

; 17/69 replaces palette 81 with 80 and graphic D9
; with 80, then performs 32 steps at two ticks each.
.BANK 0 SLOT 0
.ORG $CA26
.SECTION "ReplacePalette81" FORCE
ReplacePalette81:
    ply
    jsr.w RemoveActionAtY
    lda.w wObjectPaletteCount
    sta.b $8D
    ldy.w #$0000
ReplacePalette81Loop0C:
    lda.w wObjectPalettes,y
    cmp.b #$81
    beq ReplacePalette81At19
    iny
    dec.b $8D
    bne ReplacePalette81Loop0C
    rts
ReplacePalette81At19:
    lda.b #$80
    sta.w wObjectPalettes,y
    tya
    clc
    adc.b #$08
    sta.w wEffectColorSlot
    ldx.w #$0040
    lda.b #$1F
    sta.b $8D
ReplacePalette81Loop2C:
    lda.w wFieldObjects,x
    beq ReplacePalette81At3D
    lda.w wObjectKind,x
    cmp.b #$D9
    bne ReplacePalette81At3D
    lda.b #$80
    sta.w wObjectKind,x
ReplacePalette81At3D:
    rep #$20
    txa
    clc
    adc.w #$0040
    tax
    sep #$20
    dec.b $8D
    bne ReplacePalette81Loop2C
    inc.w wEventFadeBusy
    stz.w wActionReady
    lda.b #$81
    sta.w wEffectColorA
    lda.b #$80
    sta.w wEffectColorB
    jsl.l SplitObjectPair
    lda.b #$20
ReplacePalette81Loop61:
    pha
    jsl.l BlendObjectRow
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    pla
    dec a
    bne ReplacePalette81Loop61
    stz.w wEventFadeBusy
    lda.b #$01
    sta.w wActionReady
    rts
ReplacePalette81End:
.ENDS

; 17/82. Require object palette BC. For graphic 5E set
; the active and layer bytes and run a 32-step transition.
.BANK 0 SLOT 0
.ORG $CA9F
.SECTION "ExposePaletteBC" FORCE
ExposePaletteBC:
    ply
    jsr.w RemoveActionAtY
    lda.w wObjectPaletteCount
    sta.b $8D
    ldy.w #$0000
ExposePaletteBCLoop0C:
    lda.w wObjectPalettes,y
    cmp.b #$BC
    beq ExposePaletteBCAt19
    iny
    dec.b $8D
    bne ExposePaletteBCLoop0C
    rts
ExposePaletteBCAt19:
    tya
    clc
    adc.b #$08
    sta.w wEffectColorSlot
    ldx.w #$0040
    lda.b #$1F
    sta.b $8D
ExposePaletteBCLoop27:
    lda.w wFieldObjects,x
    beq ExposePaletteBCAt42
    lda.w wObjectKind,x
    cmp.b #$5E
    bne ExposePaletteBCAt42
    lda.b #$01
    sta.w wFieldObjects,x
    lda.w wObjectLayer,x
    and.b #$CF
    ora.b #$20
    sta.w wObjectLayer,x
ExposePaletteBCAt42:
    rep #$20
    txa
    clc
    adc.w #$0040
    tax
    sep #$20
    dec.b $8D
    bne ExposePaletteBCLoop27
    inc.w wEventFadeBusy
    stz.w wActionReady
    lda.b #$BC
    sta.w wEffectColorA
    jsl.l SplitBlackPair
    lda.b #$20
ExposePaletteBCLoop61:
    pha
    jsl.l BlendObjectRow
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    pla
    dec a
    bne ExposePaletteBCLoop61
    stz.w wEventFadeBusy
    lda.b #$01
    sta.w wActionReady
    rts
ExposePaletteBCEnd:
.ENDS

; 17/71 sets up two indirect HDMA runs in FF:794D.
.BANK 0 SLOT 0
.ORG $CB18
.SECTION "BuildFieldLineTable" FORCE
BuildFieldLineTable:
    ply
    jsr.w RemoveActionAtY
    jsl.l FoldFieldOut
    rts
BuildFieldLineTableEnd:
.ENDS

; 17/72 draws actors five times, ticking them only before
; the first draw. Finish with FF:7991.
.BANK 0 SLOT 0
.ORG $CB21
.SECTION "RefreshFieldLineTable" FORCE
RefreshFieldLineTable:
    ply
    jsr.w RemoveActionAtY
    jsl.l WaitForVBlank
    jsr.w UpdateFieldObjects
    jsr.w HideAllSprites
    jsr.w BuildSpriteShadow
    jsl.l WaitForVBlank
    jsr.w HideAllSprites
    jsr.w BuildSpriteShadow
    jsl.l WaitForVBlank
    jsr.w HideAllSprites
    jsr.w BuildSpriteShadow
    jsl.l WaitForVBlank
    jsr.w HideAllSprites
    jsr.w BuildSpriteShadow
    jsl.l WaitForVBlank
    jsr.w HideAllSprites
    jsr.w BuildSpriteShadow
    jsl.l WaitForVBlank
    jsl.l FoldFieldIn
    rts
RefreshFieldLineTableEnd:
.ENDS

; 17/6C clears 16 alternate color records and applies rate
; +1 through mask 8888. Eight changes separated by 48 ticks.
.BANK 0 SLOT 0
.ORG $CB63
.SECTION "DriftFromBlack" FORCE
DriftFromBlack:
    ply
    jsr.w RemoveActionAtY
    inc.w wEventFadeBusy
    stz.w wActionReady
    lda.b #$07
    sta.w wEffectColorSlot
    jsl.l SplitFieldSpecial
    rep #$20
    ldx.w #$0000
DriftFromBlackLoop18:
    stz.w wEffectOtherColors,x
    inx
    inx
    cpx.w #$0050
    bne DriftFromBlackLoop18
    sep #$20
    lda.b #$01
    sta.w wScrollCycle
    rep #$20
    lda.w #$8888
    sta.w wScrollSecondaryY
    lda.w #$0001
    sta.w wFieldSecondRateY
    sep #$20
    lda.b #$08
DriftFromBlackLoop3B:
    pha
    jsr.w WaitEightFieldTicks
    jsr.w WaitEightFieldTicks
    jsr.w WaitEightFieldTicks
    jsr.w WaitEightFieldTicks
    jsr.w WaitEightFieldTicks
    jsr.w WaitEightFieldTicks
    jsl.l BlendObjectRow
    pla
    dec a
    bne DriftFromBlackLoop3B
    stz.w wEventFadeBusy
    rep #$20
    lda.w #$0000
    sta.w wScrollSecondaryY
    sta.w wFieldSecondRateY
    sep #$20
    lda.b #$01
    sta.w wActionReady
    rts
DriftFromBlackEnd:
.ENDS

; 17/74. Split three EF bytes into five-bit components.
; Run 32 updates with three transfer frames between them.
.BANK 0 SLOT 0
.ORG $CBCF
.SECTION "BlendFieldToRGB" FORCE
BlendFieldToRGB:
    ply
    jsr.w RemoveActionAtY
    inc.w wEventFadeBusy
    stz.w wActionReady
    lda.w wEventScratch
    and.b #$1F
    sta.w wEffectRed
    rep #$20
    lda.w wFieldScratchArg
    and.w #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w wEffectGreen
    lda.w wFieldScratchNext
    and.w #$001F
    asl a
    asl a
    sta.w wEffectBlue
    sep #$20
    jsl.l GatherEffectColors
    jsl.l SaveEffectColors
    lda.b #$20
BlendFieldToRGBLoop39:
    pha
    jsl.l ApproachFieldRGB
    jsl.l RunTransferFrame
    jsl.l RunTransferFrame
    jsl.l RunTransferFrame
    pla
    dec a
    bne BlendFieldToRGBLoop39
    stz.w wEventFadeBusy
    lda.b #$01
    sta.w wActionReady
    rts
BlendFieldToRGBEnd:
.ENDS

; 17/75. Reverse with FF:B614 and reset the field buffer.
.BANK 0 SLOT 0
.ORG $CC26
.SECTION "RestoreFieldRGB" FORCE
RestoreFieldRGB:
    ply
    jsr.w RemoveActionAtY
    inc.w wEventFadeBusy
    stz.w wActionReady
    lda.b #$20
RestoreFieldRGBLoop0C:
    pha
    jsl.l RecoverEffectColors
    jsl.l RunTransferFrame
    jsl.l RunTransferFrame
    jsl.l RunTransferFrame
    pla
    dec a
    bne RestoreFieldRGBLoop0C
    jsr.w ResetFieldBufferAndSlots
    stz.w wEventFadeBusy
    lda.b #$01
    sta.w wActionReady
    rts
RestoreFieldRGBEnd:
.ENDS

; 17/73 fills each split record with 1F,03E0,007C, using
; the same pacing with a negative rate.
.BANK 0 SLOT 0
.ORG $CC53
.SECTION "DriftFromWhite" FORCE
DriftFromWhite:
    ply
    jsr.w RemoveActionAtY
    inc.w wEventFadeBusy
    stz.w wActionReady
    lda.b #$07
    sta.w wEffectColorSlot
    jsl.l SplitDimFieldSpecial
    sep #$20
    ldx.w #$0000
DriftFromWhiteLoop18:
    lda.b #$1F
    sta.w wEffectOtherColors,x
    rep #$20
    lda.w #$03E0
    sta.w $BB76,x
    lda.w #$007C
    sta.w $BB78,x
    sep #$20
    inx
    inx
    inx
    inx
    inx
    cpx.w #$0050
    bne DriftFromWhiteLoop18
    lda.b #$01
    sta.w wScrollCycle
    rep #$20
    lda.w #$8888
    sta.w wScrollSecondaryY
    lda.w #$FFFF
    sta.w wFieldSecondRateY
    sep #$20
    lda.b #$08
DriftFromWhiteLoop4E:
    pha
    jsr.w WaitEightFieldTicks
    jsr.w WaitEightFieldTicks
    jsr.w WaitEightFieldTicks
    jsr.w WaitEightFieldTicks
    jsr.w WaitEightFieldTicks
    jsr.w WaitEightFieldTicks
    jsl.l BlendObjectRow
    pla
    dec a
    bne DriftFromWhiteLoop4E
    stz.w wEventFadeBusy
    rep #$20
    lda.w #$0000
    sta.w wScrollSecondaryY
    sta.w wFieldSecondRateY
    sep #$20
    lda.b #$01
    sta.w wActionReady
    rts
DriftFromWhiteEnd:
.ENDS

; One of six repeated groups per drift step.
.BANK 0 SLOT 0
.ORG $CCD2
.SECTION "WaitEightFieldTicks" FORCE
WaitEightFieldTicks:
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    rts
WaitEightFieldTicksEnd:
.ENDS

; 17/61. Read the two IDs and slot from EF00..02. Make
; 32 changes with four ticks per step.
.BANK 0 SLOT 0
.ORG $CCEB
.SECTION "BlendFieldColorSlots" FORCE
BlendFieldColorSlots:
    ply
    jsr.w RemoveActionAtY
    inc.w wEventFadeBusy
    stz.w wActionReady
    lda.w wEventScratch
    sta.w wEffectColorA
    lda.w wFieldScratchArg
    sta.w wEffectColorB
    lda.w wFieldScratchNext
    sta.w wEffectColorSlot
    jsl.l SplitFieldPair
    lda.b #$20
BlendFieldColorSlotsLoop22:
    pha
    jsl.l BlendObjectRow
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    pla
    dec a
    bne BlendFieldColorSlotsLoop22
    stz.w wEventFadeBusy
    lda.b #$01
    sta.w wActionReady
    rts
BlendFieldColorSlotsEnd:
.ENDS

; 17/76. Hold the action gate closed across FF:BD54.
.BANK 0 SLOT 0
.ORG $CD2B
.SECTION "CommitFieldColors" FORCE
CommitFieldColors:
    ply
    jsr.w RemoveActionAtY
    inc.w wEventFadeBusy
    stz.w wActionReady
    jsl.l BlendTwoFieldRows
    stz.w wEventFadeBusy
    lda.b #$01
    sta.w wActionReady
    rts
CommitFieldColorsEnd:
.ENDS

; 17/3A enters the F9FF scanline animation.
.BANK 0 SLOT 0
.ORG $CD42
.SECTION "RunFieldWarp" FORCE
RunFieldWarp:
    ply
    jsr.w RemoveActionAtY
    jsr.w RotateFieldWindow
    rts
RunFieldWarpEnd:
.ENDS

; 17/3C. Replace palettes 02 and 2F by F0 and F1 and
; the field set by FE. Flash CGADSUB between 43 and 03
; twice, then restore all three selections.
.BANK 0 SLOT 0
.ORG $CD4A
.SECTION "FlashFieldColors" FORCE
FlashFieldColors:
    ply
    jsr.w RemoveActionAtY
    lda.b #$02
    sta.b $8D
    lda.b #$F0
    sta.b $8E
    jsr.w ReplaceObjectPalette
    lda.b #$2F
    sta.b $8D
    lda.b #$F1
    sta.b $8E
    jsr.w ReplaceObjectPalette
    lda.b #$FE
    jsr.w QueueFieldPaletteSet
    jsr.w RunFrameWithoutVm
    lda.b #$43
    sta.l CGADSUB
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    lda.b #$03
    sta.l CGADSUB
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    lda.b #$43
    sta.l CGADSUB
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    lda.b #$03
    sta.l CGADSUB
    lda.b #$02
    sta.b $8D
    lda.b #$02
    sta.b $8E
    jsr.w ReplaceObjectPalette
    lda.b #$2F
    sta.b $8D
    lda.b #$2F
    sta.b $8E
    jsr.w ReplaceObjectPalette
    lda.w $D2E0
    jsr.w QueueFieldPaletteSet
    jsr.w RunFrameWithoutVm
    rts
FlashFieldColorsEnd:
.ENDS
