; Ramp down the fixed color and hold for 120 frames.
; Redraw five objects while raising the primary origin
; 110 times. Change palettes at two pairs of Y thresholds.
.BANK 63 SLOT 0
.ORG $5034
.SECTION "RunLegendSpread" FORCE
RunLegendSpread:
    jsr.w LoadSpreadColors
    jsl.l BiasObjectPalettes
    jsr.w PollPresentationFrame
    lda.b #$3F
    sta.l CGADSUB
    lda.b #$FF
    sta.l COLDATA
    lda.b #$FF
RunLegendSpreadLoop18:
    pha
    jsr.w PollPresentationFrame
    jsl.l LowerObjectPalettes
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    pla
    dec a
    cmp.b #$DF
    beq RunLegendSpreadAt32
    sta.l COLDATA
    bra RunLegendSpreadLoop18
RunLegendSpreadAt32:
    lda.b #$78
RunLegendSpreadLoop34:
    pha
    jsr.w PollPresentationFrame
    pla
    dec a
    bne RunLegendSpreadLoop34
    lda.b #$6E
RunLegendSpreadLoop3E:
    pha
    jsr.w RaiseSpreadOrigin
    jsr.w DrawLegendSpread
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    lda.w wTitleBG1Y
    cmp.b #$E0
    beq RunLegendSpreadAt5E
    cmp.b #$E2
    beq RunLegendSpreadAt6B
    cmp.b #$B0
    beq RunLegendSpreadAt5E
    cmp.b #$B2
    bne RunLegendSpreadAt6B
RunLegendSpreadAt5E:
    jsl.l LowerObjectPalettes
    jsr.w PollPresentationFrame
    jsl.l RaiseObjectPalettes
    bra RunLegendSpreadAt6E
RunLegendSpreadAt6B:
    jsr.w PollPresentationFrame
RunLegendSpreadAt6E:
    pla
    dec a
    bne RunLegendSpreadLoop3E
    rts
RunLegendSpreadEnd:
.ENDS

; Five eight-byte records expand to sixteen bytes each
; at BC25. Clear all four trailing words per record.
.BANK 63 SLOT 0
.ORG $50A7
.SECTION "InitializeLegendSpread" FORCE
InitializeLegendSpread:
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$05
    sta.b $8E
InitializeLegendSpreadLoop0A:
    lda.b #$04
    sta.b $8D
InitializeLegendSpreadLoop0E:
    rep #$20
    lda.l LegendSpread,x
    sta.w wSpreadX,y
    iny
    iny
    inx
    inx
    sep #$20
    dec.b $8D
    bne InitializeLegendSpreadLoop0E
    lda.b #$04
    sta.b $8D
InitializeLegendSpreadLoop25:
    rep #$20
    lda.w #$0000
    sta.w wSpreadX,y
    iny
    iny
    sep #$20
    dec.b $8D
    bne InitializeLegendSpreadLoop25
    dec.b $8E
    bne InitializeLegendSpreadLoop0A
    rts
InitializeLegendSpreadEnd:
.ENDS

; Derive the five distance terms by repeated halving.
; Use half the distance as X displacement and the full
; value in Y. Draw layouts 3 through 7.
.BANK 63 SLOT 0
.ORG $5109
.SECTION "DrawLegendSpread" FORCE
DrawLegendSpread:
    jsr.w ClearLegendObjects
    rep #$20
    lda.w #$00F4
    sec
    sbc.w wTitleBG1Y
    sta.b $AB
    lda.w #$0070
    sec
    sbc.b $AB
    asl a
    sta.w $BC6D
    lsr a
    sta.w $BC5D
    lsr a
    sta.w $BC4D
    lsr a
    sta.w $BC3D
    lsr a
    sta.w wSpreadDistance
    sep #$20
    ldx.w #$0000
    lda.b #$05
DrawLegendSpreadLoop2F:
    pha
    rep #$20
    lda.w wSpreadDistance,x
    lsr a
    sta.b dpLegendObjectX
    lda.w wSpreadX,x
    sec
    sbc.b dpLegendObjectX
    clc
    adc.w #$00B0
    sta.b dpLegendObjectX
    lda.w #$00E4
    sec
    sbc.w wTitleBG1Y
    clc
    adc.w wSpreadY,x
    clc
    adc.w wSpreadDistance,x
    sta.b dpLegendObjectY
    lda.w wSpreadFlags,x
    sta.b dpLegendObjectFlags
    sep #$20
    lda.w wSpreadLayout,x
    phx
    jsr.w DrawLegendOverlay
    plx
    rep #$20
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    pla
    dec a
    bne DrawLegendSpreadLoop2F
    rts
DrawLegendSpreadEnd:
.ENDS

; Raise COLDATA after three palette changes per step.
.BANK 63 SLOT 0
.ORG $517C
.SECTION "RampLegendOverlay" FORCE
RampLegendOverlay:
    lda.b #$A2
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    lda.b #$00
RampLegendOverlayLoop0E:
    pha
    jsr.w CycleLegendPalette
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w CycleLegendPalette
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w CycleLegendPalette
    jsr.w PollPresentationFrame
    pla
    pha
    ora.b #$E0
    sta.l COLDATA
    jsr.w ApplyLegendWave
    pla
    inc a
    cmp.b #$20
    bne RampLegendOverlayLoop0E
    rts
RampLegendOverlayEnd:
.ENDS

; Five rotations per brightness step. Disable all layers
; and color math after one last update.
.BANK 63 SLOT 0
.ORG $51B5
.SECTION "FadeOrbitBrightness" FORCE
FadeOrbitBrightness:
    lda.b #$0F
FadeOrbitBrightnessLoop02:
    pha
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    pla
    pha
    sta.l INIDISP
    sta.b dpDisplayControl
    pla
    dec a
    bne FadeOrbitBrightnessLoop02
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    lda.b #$00
    sta.l TM
    sta.l TS
    sta.l CGADSUB
    sta.l COLDATA
    rts
FadeOrbitBrightnessEnd:
.ENDS

; Decrease CGRAM entry three while advancing palette and wave.
.BANK 63 SLOT 0
.ORG $51FB
.SECTION "DimLegendEntry" FORCE
DimLegendEntry:
    lda.b #$1F
DimLegendEntryLoop02:
    pha
    jsr.w CycleLegendPalette
    jsr.w PollPresentationFrame
    pla
    pha
    sta.b $8D
    asl a
    asl a
    sta.b $8E
    rep #$20
    asl a
    asl a
    asl a
    ora.b $8D
    sta.b $8D
    sep #$20
    lda.b #$03
    sta.l CGADD
    lda.b $8D
    sta.l CGDATA
    lda.b $8E
    sta.l CGDATA
    jsr.w ApplyLegendWave
    pla
    dec a
    bpl DimLegendEntryLoop02
    rts
DimLegendEntryEnd:
.ENDS

; Use five frames per step for entry three. Restore the layer
; masks and clear the color window.
.BANK 63 SLOT 0
.ORG $5231
.SECTION "LightLegendEntry" FORCE
LightLegendEntry:
    jsr.w PollPresentationFrame
    lda.b #$32
    sta.l TM
    lda.b #$04
    sta.l TS
    lda.b #$02
    sta.l CGWSEL
    lda.b #$32
    sta.l CGADSUB
    lda.b #$00
LightLegendEntryLoop1D:
    pha
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    pla
    pha
    sta.b $8D
    asl a
    asl a
    sta.b $8E
    rep #$20
    asl a
    asl a
    asl a
    ora.b $8D
    sta.b $8D
    sep #$20
    lda.b #$03
    sta.l CGADD
    lda.b $8D
    sta.l CGDATA
    lda.b $8E
    sta.l CGDATA
    pla
    inc a
    cmp.b #$20
    bne LightLegendEntryLoop1D
    lda.b #$16
    sta.l TM
    lda.b #$00
    sta.l TS
    lda.b #$00
    sta.l CGWSEL
    rts
LightLegendEntryEnd:
.ENDS

; Rotate five times per descending intensity step.
.BANK 63 SLOT 0
.ORG $529C
.SECTION "DimOrbitEntry" FORCE
DimOrbitEntry:
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    lda.b #$13
    sta.l TM
    lda.b #$04
    sta.l TS
    lda.b #$02
    sta.l CGWSEL
    lda.b #$33
    sta.l CGADSUB
    lda.b #$1F
DimOrbitEntryLoop20:
    pha
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    pla
    pha
    sta.b $8D
    asl a
    asl a
    sta.b $8E
    rep #$20
    asl a
    asl a
    asl a
    ora.b $8D
    sta.b $8D
    sep #$20
    lda.b #$03
    sta.l CGADD
    lda.b $8D
    sta.l CGDATA
    lda.b $8E
    sta.l CGDATA
    pla
    dec a
    bpl DimOrbitEntryLoop20
    rts
DimOrbitEntryEnd:
.ENDS

; Raise the entry with just a wave update each step.
.BANK 63 SLOT 0
.ORG $5305
.SECTION "BrightenSkyEntry" FORCE
BrightenSkyEntry:
    lda.b #$00
BrightenSkyEntryLoop02:
    pha
    jsr.w PollPresentationFrame
    pla
    pha
    sta.b $8D
    asl a
    asl a
    sta.b $8E
    rep #$20
    asl a
    asl a
    asl a
    ora.b $8D
    sta.b $8D
    sep #$20
    lda.b #$03
    sta.l CGADD
    lda.b $8D
    sta.l CGDATA
    lda.b $8E
    sta.l CGDATA
    jsr.w ApplyLegendWave
    pla
    inc a
    cmp.b #$20
    bne BrightenSkyEntryLoop02
    rts
BrightenSkyEntryEnd:
.ENDS

; Cycle the palette before each wave update.
.BANK 63 SLOT 0
.ORG $533A
.SECTION "BrightenLegendEntry" FORCE
BrightenLegendEntry:
    lda.b #$00
BrightenLegendEntryLoop02:
    pha
    jsr.w CycleLegendPalette
    jsr.w PollPresentationFrame
    pla
    pha
    sta.b $8D
    asl a
    asl a
    sta.b $8E
    rep #$20
    asl a
    asl a
    asl a
    ora.b $8D
    sta.b $8D
    sep #$20
    lda.b #$03
    sta.l CGADD
    lda.b $8D
    sta.l CGDATA
    lda.b $8E
    sta.l CGDATA
    jsr.w ApplyLegendWave
    pla
    inc a
    cmp.b #$20
    bne BrightenLegendEntryLoop02
    rts
BrightenLegendEntryEnd:
.ENDS
