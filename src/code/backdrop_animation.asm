; Preserve both indices across environment, backdrop palette, scroll and enemy colors.
.BANK 1 SLOT 0
.ORG $C7D1
.SECTION "AnimateBattleScene" FORCE
AnimateBattleScene:
    phx
    phy
    jsr.w AnimateBattleEnvironment
    jsr.w AnimateBackdropPalette
    jsr.w AnimateBackdropScroll
    jsr.w AnimateEnemyColors
    ply
    plx
    rts
AnimateBattleSceneEnd:
.ENDS

; Scene bit 4 freezes color changes. The low backdrop nibble selects twelve modes.
.BANK 1 SLOT 0
.ORG $C7E2
.SECTION "AnimateBackdropPalette" FORCE
AnimateBackdropPalette:
    lda.w wC1SceneMode
    bit.b #$10
    beq AnimateBackdropPaletteAt08
    rts
AnimateBackdropPaletteAt08:
    lda.w wC1BackdropMode
    and.b #$0F
    dec a
    beq PulseBackdropFour
    dec a
    beq RotateBackdropFour
    dec a
    bne AnimateBackdropPaletteAt19
    jmp.w PulseBackdropTwo
AnimateBackdropPaletteAt19:
    dec a
    bne AnimateBackdropPaletteAt1F
    jmp.w RotateBackdropPair
AnimateBackdropPaletteAt1F:
    dec a
    bne AnimateBackdropPaletteAt25
    jmp.w FlashBackdropPair
AnimateBackdropPaletteAt25:
    dec a
    bne AnimateBackdropPaletteAt2B
    jmp.w RotateBackdropTwo
AnimateBackdropPaletteAt2B:
    dec a
    bne AnimateBackdropPaletteAt31
    jmp.w RotateMatchingTriples
AnimateBackdropPaletteAt31:
    dec a
    bne AnimateBackdropPaletteAt37
    jmp.w PulseBackdropThirdSet
AnimateBackdropPaletteAt37:
    dec a
    bne AnimateBackdropPaletteAt3D
    jmp.w PulseBackdropFourthSet
AnimateBackdropPaletteAt3D:
    dec a
    bne AnimateBackdropPaletteAt43
    jmp.w PulseBackdropThree
AnimateBackdropPaletteAt43:
    dec a
    bne AnimateBackdropPaletteAt49
    jmp.w ReverseBackdropTails
AnimateBackdropPaletteAt49:
    dec a
    bne AnimateBackdropPaletteAt4F
    jmp.w RotateBackdropTail
AnimateBackdropPaletteAt4F:
    rts
AnimateBackdropPaletteEnd:
.ENDS

; Use a four-step ping-pong selection in E6:B000 every eight frames.
.BANK 1 SLOT 0
.ORG $C832
.SECTION "PulseBackdropFour" FORCE
PulseBackdropFour:
    lda.w wC1Frames
    and.b #$1F
    lsr a
    lsr a
    lsr a
    ldx.w #$0020
    dec a
    beq PulseBackdropFourAt1D
    ldx.w #$0040
    dec a
    beq PulseBackdropFourAt1D
    ldx.w #$0020
    dec a
    beq PulseBackdropFourAt1D
    ldx.w #$0000
PulseBackdropFourAt1D:
    rep #$20
    ldy.w #$0000
PulseBackdropFourLoop22:
    lda.l $E6B000,x
    sta.w $CA80,y
    inx
    inx
    iny
    iny
    cpy.w #$0020
    bne PulseBackdropFourLoop22
    sep #$20
    rts
PulseBackdropFourEnd:
.ENDS

; Cycle three colors starting at CA82 on frame 4 modulo 8.
.BANK 1 SLOT 0
.ORG $C867
.SECTION "RotateBackdropFour" FORCE
RotateBackdropFour:
    lda.w wC1Frames
    and.b #$07
    cmp.b #$04
    beq RotateBackdropFourAt0A
    rts
RotateBackdropFourAt0A:
    rep #$20
    lda.w $CA82
    pha
    lda.w $CA84
    sta.w $CA82
    lda.w $CA86
    sta.w $CA84
    pla
    sta.w $CA86
    sep #$20
    rts
RotateBackdropFourEnd:
.ENDS

; Select 32 bytes in the second group by frame bits 4 and 5.
.BANK 1 SLOT 0
.ORG $C88A
.SECTION "PulseBackdropTwo" FORCE
PulseBackdropTwo:
    lda.w wC1Frames
    and.b #$3F
    lsr a
    lsr a
    lsr a
    lsr a
    ldx.w #$0060
    dec a
    beq CopyBackdropTwo
    ldx.w #$0080
    dec a
    beq CopyBackdropTwo
    ldx.w #$00A0
    dec a
    beq CopyBackdropTwo
    ldx.w #$0080
PulseBackdropTwoEnd:
.ENDS

; Copy one full E6 palette into CA40.
.BANK 1 SLOT 0
.ORG $C8A8
.SECTION "CopyBackdropTwo" FORCE
CopyBackdropTwo:
    rep #$20
    ldy.w #$0000
CopyBackdropTwoLoop05:
    lda.l $E6B000,x
    sta.w $CA40,y
    inx
    inx
    iny
    iny
    cpy.w #$0020
    bne CopyBackdropTwoLoop05
    sep #$20
    rts
CopyBackdropTwoEnd:
.ENDS

; Rotate three colors at CA56 and six at CA82.
.BANK 1 SLOT 0
.ORG $C8C0
.SECTION "RotateBackdropPair" FORCE
RotateBackdropPair:
    lda.w wC1Frames
    and.b #$07
    cmp.b #$04
    beq RotateBackdropPairAt0A
    rts
RotateBackdropPairAt0A:
    rep #$20
    lda.w $CA56
    pha
    lda.w $CA58
    sta.w $CA56
    lda.w $CA5A
    sta.w $CA58
    pla
    sta.w $CA5A
    lda.w $CA82
    pha
    lda.w $CA84
    sta.w $CA82
    lda.w $CA86
    sta.w $CA84
    lda.w $CA88
    sta.w $CA86
    lda.w $CA8A
    sta.w $CA88
    lda.w $CA8C
    sta.w $CA8A
    pla
    sta.w $CA8C
    sep #$20
    rts
RotateBackdropPairEnd:
.ENDS

; Swap palettes at CA60 and CA80 on eight selected frame values.
.BANK 1 SLOT 0
.ORG $C909
.SECTION "FlashBackdropPair" FORCE
FlashBackdropPair:
    lda.w wC1Frames
    cmp.b #$02
    beq FlashBackdropPairAt24
    cmp.b #$04
    beq FlashBackdropPairAt24
    cmp.b #$80
    beq FlashBackdropPairAt24
    cmp.b #$82
    beq FlashBackdropPairAt24
    cmp.b #$86
    beq FlashBackdropPairAt24
    cmp.b #$88
    beq FlashBackdropPairAt24
    cmp.b #$A8
    beq FlashBackdropPairAt24
    cmp.b #$AA
    beq FlashBackdropPairAt24
    rts
FlashBackdropPairAt24:
    rep #$20
    ldx.w #$0000
FlashBackdropPairLoop29:
    lda.w $CA60,x
    pha
    lda.w $CA80,x
    sta.w $CA60,x
    pla
    sta.w $CA80,x
    inx
    inx
    cpx.w #$0020
    bne FlashBackdropPairLoop29
    sep #$20
    rts
FlashBackdropPairEnd:
.ENDS

; Rotate three colors starting at CA52.
.BANK 1 SLOT 0
.ORG $C94A
.SECTION "RotateBackdropTwo" FORCE
RotateBackdropTwo:
    lda.w wC1Frames
    and.b #$07
    cmp.b #$04
    beq RotateBackdropTwoAt0A
    rts
RotateBackdropTwoAt0A:
    rep #$20
    lda.w $CA52
    pha
    lda.w $CA54
    sta.w $CA52
    lda.w $CA56
    sta.w $CA54
    pla
    sta.w $CA56
    sep #$20
    rts
RotateBackdropTwoEnd:
.ENDS

; Apply the same three-word cycle to CA52 and CA92.
.BANK 1 SLOT 0
.ORG $C96D
.SECTION "RotateMatchingTriples" FORCE
RotateMatchingTriples:
    lda.w wC1Frames
    and.b #$07
    cmp.b #$04
    beq RotateMatchingTriplesAt0A
    rts
RotateMatchingTriplesAt0A:
    rep #$20
    lda.w $CA52
    pha
    lda.w $CA54
    sta.w $CA52
    lda.w $CA56
    sta.w $CA54
    pla
    sta.w $CA56
    lda.w $CA92
    pha
    lda.w $CA94
    sta.w $CA92
    lda.w $CA96
    sta.w $CA94
    pla
    sta.w $CA96
    sep #$20
    rts
RotateMatchingTriplesEnd:
.ENDS

; Use the offsets C0, E0, 100 for CA40.
.BANK 1 SLOT 0
.ORG $C9A4
.SECTION "PulseBackdropThirdSet" FORCE
PulseBackdropThirdSet:
    lda.w wC1Frames
    and.b #$3F
    lsr a
    lsr a
    lsr a
    lsr a
    ldx.w #$00C0
    dec a
    bne PulseBackdropThirdSetAt12
    jmp.w CopyBackdropTwo
PulseBackdropThirdSetAt12:
    ldx.w #$00E0
    dec a
    bne PulseBackdropThirdSetAt1B
    jmp.w CopyBackdropTwo
PulseBackdropThirdSetAt1B:
    ldx.w #$0100
    dec a
    bne PulseBackdropThirdSetAt24
    jmp.w CopyBackdropTwo
PulseBackdropThirdSetAt24:
    ldx.w #$00E0
    jmp.w CopyBackdropTwo
PulseBackdropThirdSetEnd:
.ENDS

; Use offsets 120, 140, 160 for CA40.
.BANK 1 SLOT 0
.ORG $C9CE
.SECTION "PulseBackdropFourthSet" FORCE
PulseBackdropFourthSet:
    lda.w wC1Frames
    and.b #$3F
    lsr a
    lsr a
    lsr a
    lsr a
    ldx.w #$0120
    dec a
    bne PulseBackdropFourthSetAt12
    jmp.w CopyBackdropTwo
PulseBackdropFourthSetAt12:
    ldx.w #$0140
    dec a
    bne PulseBackdropFourthSetAt1B
    jmp.w CopyBackdropTwo
PulseBackdropFourthSetAt1B:
    ldx.w #$0160
    dec a
    bne PulseBackdropFourthSetAt24
    jmp.w CopyBackdropTwo
PulseBackdropFourthSetAt24:
    ldx.w #$0140
    jmp.w CopyBackdropTwo
PulseBackdropFourthSetEnd:
.ENDS

; Select among four palettes at E6:B180 for CA60.
.BANK 1 SLOT 0
.ORG $C9F8
.SECTION "PulseBackdropThree" FORCE
PulseBackdropThree:
    lda.w wC1Frames
    and.b #$38
    lsr a
    lsr a
    lsr a
    ldx.w #$01A0
    dec a
    bne PulseBackdropThreeAt11
    jmp.w PulseBackdropThreeAt38
PulseBackdropThreeAt11:
    ldx.w #$01C0
    dec a
    bne PulseBackdropThreeAt1A
    jmp.w PulseBackdropThreeAt38
PulseBackdropThreeAt1A:
    ldx.w #$01E0
    dec a
    bne PulseBackdropThreeAt23
    jmp.w PulseBackdropThreeAt38
PulseBackdropThreeAt23:
    ldx.w #$01C0
    dec a
    bne PulseBackdropThreeAt2C
    jmp.w PulseBackdropThreeAt38
PulseBackdropThreeAt2C:
    ldx.w #$01A0
    dec a
    bne PulseBackdropThreeAt35
    jmp.w PulseBackdropThreeAt38
PulseBackdropThreeAt35:
    ldx.w #$0180
PulseBackdropThreeAt38:
    rep #$20
    ldy.w #$0000
PulseBackdropThreeLoop3D:
    lda.l $E6B000,x
    sta.w $CA60,y
    inx
    inx
    iny
    iny
    cpy.w #$0020
    bne PulseBackdropThreeLoop3D
    sep #$20
    rts
PulseBackdropThreeEnd:
.ENDS

; Rotate the last four colors in each of three palettes in reverse order.
.BANK 1 SLOT 0
.ORG $CA48
.SECTION "ReverseBackdropTails" FORCE
ReverseBackdropTails:
    lda.w wC1Frames
    and.b #$07
    cmp.b #$04
    beq ReverseBackdropTailsAt0A
    rts
ReverseBackdropTailsAt0A:
    rep #$20
    lda.w $CA5E
    pha
    lda.w $CA5C
    sta.w $CA5E
    lda.w $CA5A
    sta.w $CA5C
    lda.w $CA58
    sta.w $CA5A
    pla
    sta.w $CA58
    lda.w $CA7E
    pha
    lda.w $CA7C
    sta.w $CA7E
    lda.w $CA7A
    sta.w $CA7C
    lda.w $CA78
    sta.w $CA7A
    pla
    sta.w $CA78
    lda.w $CA9E
    pha
    lda.w $CA9C
    sta.w $CA9E
    lda.w $CA9A
    sta.w $CA9C
    lda.w $CA98
    sta.w $CA9A
    pla
    sta.w $CA98
    sep #$20
    rts
ReverseBackdropTailsEnd:
.ENDS

; Cycle the last six colors of CA40.
.BANK 1 SLOT 0
.ORG $CAA5
.SECTION "RotateBackdropTail" FORCE
RotateBackdropTail:
    lda.w wC1Frames
    and.b #$07
    cmp.b #$04
    beq RotateBackdropTailAt0A
    rts
RotateBackdropTailAt0A:
    rep #$20
    lda.w $CA54
    pha
    lda.w $CA56
    sta.w $CA54
    lda.w $CA58
    sta.w $CA56
    lda.w $CA5A
    sta.w $CA58
    lda.w $CA5C
    sta.w $CA5A
    lda.w $CA5E
    sta.w $CA5C
    pla
    sta.w $CA5E
    sep #$20
    rts
RotateBackdropTailEnd:
.ENDS

; Scene bit 5 freezes scrolling. Select by bits 4..6 of backdrop mode.
.BANK 1 SLOT 0
.ORG $CADA
.SECTION "AnimateBackdropScroll" FORCE
AnimateBackdropScroll:
    lda.w wC1SceneMode
    bit.b #$20
    beq AnimateBackdropScrollAt08
    rts
AnimateBackdropScrollAt08:
    lda.w wC1BackdropMode
    and.b #$70
    lsr a
    lsr a
    lsr a
    lsr a
    dec a
    beq MoveBackdropByFrame
    dec a
    beq ShakeBackdropRows
    dec a
    bne AnimateBackdropScrollAt1D
    jmp.w RotateBackdropWave
AnimateBackdropScrollAt1D:
    dec a
    bne AnimateBackdropScrollAt23
    jmp.w RotateBackdropWave
AnimateBackdropScrollAt23:
    dec a
    bne AnimateBackdropScrollAt29
    jmp.w ScrollBackdropBands
AnimateBackdropScrollAt29:
    dec a
    beq RotateSlowBackdropWave
    rts
AnimateBackdropScrollEnd:
.ENDS

; Index 128 signed X/Y pairs by frame divided by sixteen. Clear both high bytes.
.BANK 1 SLOT 0
.ORG $CB07
.SECTION "MoveBackdropByFrame" FORCE
MoveBackdropByFrame:
    rep #$20
    lda.w wC1Frames
    lsr a
    lsr a
    lsr a
    and.w #$00FE
    tax
    sep #$20
    lda.l BackdropDrift,x
    clc
    adc.w wC1Bg1X
    sta.w wC1Bg1X
    stz.w $1012
    lda.l BackdropDrift+$1,x
    clc
    adc.w wC1Bg1Y
    sta.w wC1Bg1Y
    stz.w $1014
    rts
MoveBackdropByFrameEnd:
.ENDS

; Subtract sixteen from BG1 X. Offset visible sprite Y and BG2 Y in opposite directions.
.BANK 1 SLOT 0
.ORG $CB32
.SECTION "ShakeBackdropRows" FORCE
ShakeBackdropRows:
    lda.w wC1Bg1X
    sec
    sbc.b #$10
    sta.w wC1Bg1X
    stz.w $1012
    ldx.w #$0008
    lda.w wC1Frames
    bit.b #$02
    bne ShakeBackdropRowsAt31
ShakeBackdropRowsLoop16:
    lda.w $CC01,x
    cmp.b #$E0
    beq ShakeBackdropRowsAt20
    inc.w $CC01,x
ShakeBackdropRowsAt20:
    inx
    inx
    inx
    inx
    cpx.w #$0200
    bne ShakeBackdropRowsLoop16
    rep #$20
    dec.w wC1Bg2Y
    sep #$20
    rts
ShakeBackdropRowsAt31:
    lda.w $CC01,x
    cmp.b #$E0
    beq ShakeBackdropRowsAt3B
    dec.w $CC01,x
ShakeBackdropRowsAt3B:
    inx
    inx
    inx
    inx
    cpx.w #$0200
    bne ShakeBackdropRowsAt31
    rep #$20
    inc.w wC1Bg2Y
    sep #$20
    rts
ShakeBackdropRowsEnd:
.ENDS

; Rotate on frame 2 modulo 4 only.
.BANK 1 SLOT 0
.ORG $CB7E
.SECTION "RotateSlowBackdropWave" FORCE
RotateSlowBackdropWave:
    lda.w wC1Frames
    and.b #$03
    cmp.b #$02
    beq RotateBackdropWave
    rts
RotateSlowBackdropWaveEnd:
.ENDS

; Rotate 32 words through the spare word at 76F9.
.BANK 1 SLOT 0
.ORG $CB88
.SECTION "RotateBackdropWave" FORCE
RotateBackdropWave:
    ldx.w #$0000
    rep #$20
    lda.w wC1Hdma2Values
    sta.w $76F9
RotateBackdropWaveLoop0B:
    lda.w $76BB,x
    sta.w wC1Hdma2Values,x
    inx
    inx
    cpx.w #$0040
    bne RotateBackdropWaveLoop0B
    sep #$20
    rts
RotateBackdropWaveEnd:
.ENDS

; Decrement outer offsets each frame and the middle offset on odd frames.
.BANK 1 SLOT 0
.ORG $CBA3
.SECTION "ScrollBackdropBands" FORCE
ScrollBackdropBands:
    rep #$20
    dec.w wC1Hdma2Values
    dec.w $76BD
    sep #$20
    lda.w wC1Frames
    bit.b #$01
    bne ScrollBackdropBandsAt12
    rts
ScrollBackdropBandsAt12:
    rep #$20
    dec.w $76BB
    sep #$20
    rts
ScrollBackdropBandsEnd:
.ENDS

; Scene bit 3 suppresses animation. Bit 7 selects working or base palette.
.BANK 1 SLOT 0
.ORG $CBBD
.SECTION "AnimateEnemyColors" FORCE
AnimateEnemyColors:
    lda.w wC1SceneMode
    bit.b #$08
    beq AnimateEnemyColorsAt08
    rts
AnimateEnemyColorsAt08:
    and.b #$07
    dec a
    beq AlternateEnemyHighlights
    dec a
    beq CycleEnemyColorsA
    dec a
    bne AnimateEnemyColorsAt16
    jmp.w CycleEnemyColorsB
AnimateEnemyColorsAt16:
    rts
AnimateEnemyColorsEnd:
.ENDS

; Alternate between two sets of four colors for both slots 5 and 6.
.BANK 1 SLOT 0
.ORG $CBD4
.SECTION "AlternateEnemyHighlights" FORCE
AlternateEnemyHighlights:
    ldx.w #$0000
    lda.w wC1Frames
    bit.b #$01
    bne AlternateEnemyHighlightsAt0D
    ldx.w #$0020
AlternateEnemyHighlightsAt0D:
    lda.w wC1SceneMode
    bit.b #$80
    beq AlternateEnemyHighlightsAt41
    rep #$20
    lda.l $E6B40E,x
    sta.w $CAAE
    sta.w $CACE
    lda.l $E6B410,x
    sta.w $CAB0
    sta.w $CAD0
    lda.l $E6B412,x
    sta.w $CAB2
    sta.w $CAD2
    lda.l $E6B41E,x
    sta.w $CABE
    sta.w $CADE
    sep #$20
    rts
AlternateEnemyHighlightsAt41:
    rep #$20
    lda.l $E6B40E,x
    sta.w $CBAE
    sta.w $CBCE
    lda.l $E6B410,x
    sta.w $CBB0
    sta.w $CBD0
    lda.l $E6B412,x
    sta.w $CBB2
    sta.w $CBD2
    lda.l $E6B41E,x
    sta.w $CBBE
    sta.w $CBDE
    sep #$20
    rts
AlternateEnemyHighlightsEnd:
.ENDS

; Use frame bits 2..3 for thirteen colors from E6:B446.
.BANK 1 SLOT 0
.ORG $CC42
.SECTION "CycleEnemyColorsA" FORCE
CycleEnemyColorsA:
    lda.w wC1Frames
    rep #$20
    and.w #$000C
    asl a
    asl a
    asl a
    tax
    ldy.w #$0000
    lda.w wC1SceneMode
    bit.w #$0080
    beq CycleEnemyColorsAAt2C
    rep #$20
CycleEnemyColorsALoop19:
    lda.l $E6B446,x
    sta.w $CAA6,y
    inx
    inx
    iny
    iny
    cpy.w #$001A
    bne CycleEnemyColorsALoop19
    sep #$20
    rts
CycleEnemyColorsAAt2C:
    rep #$20
CycleEnemyColorsALoop2E:
    lda.l $E6B446,x
    sta.w $CBA6,y
    inx
    inx
    iny
    iny
    cpy.w #$001A
    bne CycleEnemyColorsALoop2E
    sep #$20
    rts
CycleEnemyColorsAEnd:
.ENDS

; Use the same cadence with source E6:B4C6.
.BANK 1 SLOT 0
.ORG $CC83
.SECTION "CycleEnemyColorsB" FORCE
CycleEnemyColorsB:
    lda.w wC1Frames
    rep #$20
    and.w #$000C
    asl a
    asl a
    asl a
    tax
    ldy.w #$0000
    lda.w wC1SceneMode
    bit.w #$0080
    beq CycleEnemyColorsBAt2C
    rep #$20
CycleEnemyColorsBLoop19:
    lda.l $E6B4C6,x
    sta.w $CAA6,y
    inx
    inx
    iny
    iny
    cpy.w #$001A
    bne CycleEnemyColorsBLoop19
    sep #$20
    rts
CycleEnemyColorsBAt2C:
    rep #$20
CycleEnemyColorsBLoop2E:
    lda.l $E6B4C6,x
    sta.w $CBA6,y
    inx
    inx
    iny
    iny
    cpy.w #$001A
    bne CycleEnemyColorsBLoop2E
    sep #$20
    rts
CycleEnemyColorsBEnd:
.ENDS

; Effect bit 6 enables environment updates. Environment bit 2 takes precedence.
.BANK 1 SLOT 0
.ORG $CCC4
.SECTION "AnimateBattleEnvironment" FORCE
AnimateBattleEnvironment:
    lda.w wC1EffectMode
    bit.b #$40
    bne AnimateBattleEnvironmentAt08
    rts
AnimateBattleEnvironmentAt08:
    lda.w wC1Environment
    bit.b #$04
    beq AnimateBattleEnvironmentAt12
    jmp.w FadeEnvironmentColors
AnimateBattleEnvironmentAt12:
    and.b #$38
    lsr a
    lsr a
    lsr a
    dec a
    beq DriftEnvironmentWave
    dec a
    beq RotateEnvironmentPairs
    dec a
    beq CycleEnvironmentColors
    dec a
    beq ScrollEnvironmentX
    rts
AnimateBattleEnvironmentEnd:
.ENDS

; Rotate the low bytes of 32 words while incrementing each sample.
.BANK 1 SLOT 0
.ORG $CCE8
.SECTION "DriftEnvironmentWave" FORCE
DriftEnvironmentWave:
    ldx.w #$0000
    lda.w wC1Hdma3Values
    sta.w $776C
DriftEnvironmentWaveLoop09:
    lda.w $772E,x
    inc a
    sta.w wC1Hdma3Values,x
    inx
    inx
    cpx.w #$0040
    bne DriftEnvironmentWaveLoop09
    rts
DriftEnvironmentWaveEnd:
.ENDS

; Every fourth frame rotate two low bytes through the extra tail entries.
.BANK 1 SLOT 0
.ORG $CD00
.SECTION "RotateEnvironmentPairs" FORCE
RotateEnvironmentPairs:
    lda.w wC1Frames
    and.b #$03
    cmp.b #$03
    beq RotateEnvironmentPairsAt0A
    rts
RotateEnvironmentPairsAt0A:
    ldx.w #$0000
    lda.w wC1Hdma3Values
    sta.w $776C
    lda.w $772E
    sta.w $776E
RotateEnvironmentPairsLoop19:
    lda.w $7730,x
    sta.w wC1Hdma3Values,x
    lda.w $7732,x
    sta.w $772E,x
    inx
    inx
    cpx.w #$0040
    bne RotateEnvironmentPairsLoop19
    rts
RotateEnvironmentPairsEnd:
.ENDS

; Copy the current environment origin to BG2 X.
.BANK 1 SLOT 0
.ORG $CD2D
.SECTION "ScrollEnvironmentX" FORCE
ScrollEnvironmentX:
    rep #$20
    lda.w wC1EnvironmentX
    sta.w wC1Bg2X
    sep #$20
ScrollEnvironmentXEnd:
.ENDS

; On odd frames increment the origin and rotate the low bytes one position.
.BANK 1 SLOT 0
.ORG $CD37
.SECTION "AdvanceEnvironmentWave" FORCE
AdvanceEnvironmentWave:
    lda.w wC1Frames
    bit.b #$01
    bne AdvanceEnvironmentWaveAt08
    rts
AdvanceEnvironmentWaveAt08:
    inc.w wC1EnvironmentX
    ldx.w #$0000
    lda.w wC1Hdma3Values
    sta.w $776C
AdvanceEnvironmentWaveLoop14:
    lda.w $772E,x
    sta.w wC1Hdma3Values,x
    inx
    inx
    cpx.w #$0040
    bne AdvanceEnvironmentWaveLoop14
    rts
AdvanceEnvironmentWaveEnd:
.ENDS

; Update the wave, then copy a palette pair phase from E2:7A50.
; Idle phase advances an E4 index until byte 09 starts a cycle.
.BANK 1 SLOT 0
.ORG $CD59
.SECTION "CycleEnvironmentColors" FORCE
CycleEnvironmentColors:
    jsr.w AdvanceEnvironmentWave
    lda.w wC1EnvironmentPhase
    rep #$20
    and.w #$00FF
    and.w #$00FE
    asl a
    asl a
    asl a
    tax
    ldy.w #$0000
CycleEnvironmentColorsLoop15:
    lda.l $E27A50,x
    sta.w $CA20,y
    inx
    inx
    iny
    iny
    cpy.w #$0020
    bne CycleEnvironmentColorsLoop15
    sep #$20
    lda.w wC1EnvironmentPhase
    cmp.b #$00
    beq CycleEnvironmentColorsAt3B
    inc a
    sta.w wC1EnvironmentPhase
    cmp.b #$0D
    beq CycleEnvironmentColorsAt37
    rts
CycleEnvironmentColorsAt37:
    stz.w wC1EnvironmentPhase
    rts
CycleEnvironmentColorsAt3B:
    ldx.w wC1EnvironmentIndex
    inx
    stx.w wC1EnvironmentIndex
    lda.l $E40000,x
    cmp.b #$09
    beq CycleEnvironmentColorsAt4B
    rts
CycleEnvironmentColorsAt4B:
    lda.b #$01
    sta.w wC1EnvironmentPhase
    rts
CycleEnvironmentColorsEnd:
.ENDS

; Every fourth frame approach eight colors from the selected target buffer.
; At phase 7C perturb the BG2 horizontal offset from F30D.
.BANK 1 SLOT 0
.ORG $CDAA
.SECTION "FadeEnvironmentColors" FORCE
FadeEnvironmentColors:
    ldy.w #$7775
    lda.w wC1Frames
    bit.b #$03
    beq FadeEnvironmentColorsAt0B
    rts
FadeEnvironmentColorsAt0B:
    bit.b #$80
    bne FadeEnvironmentColorsAt12
    ldy.w #$7795
FadeEnvironmentColorsAt12:
    ldx.w #$0020
FadeEnvironmentColorsLoop15:
    jsr.w ApproachColor
    iny
    iny
    inx
    inx
    cpx.w #$0030
    bne FadeEnvironmentColorsLoop15
    lda.w wC1Frames
    and.b #$FC
    cmp.b #$7C
    beq FadeEnvironmentColorsAt2B
    rts
FadeEnvironmentColorsAt2B:
    lda.w $F30D
    asl a
    adc.w wC1Bg2X
    sta.w wC1Bg2X
    rts
FadeEnvironmentColorsEnd:
.ENDS
