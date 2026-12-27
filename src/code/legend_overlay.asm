; Draw five overlay layouts at (152,104). Change the
; main and subscreen masks and fade both palettes before
; clearing the sprites.
.BANK 63 SLOT 0
.ORG $448B
.SECTION "ShowLegendBurst" FORCE
ShowLegendBurst:
    jsr.w ClearLegendObjects
    rep #$20
    lda.l LegendBurst
    clc
    adc.w #$0018
    sta.b dpLegendObjectX
    lda.l LegendBurst+2
    sec
    sbc.w #$0018
    sta.b dpLegendObjectY
    lda.l LegendBurst+4
    sta.b dpLegendObjectFlags
    sep #$20
    lda.l LegendBurst+6
    jsr.w DrawLegendOverlay
    jsr.w PollPresentationFrame
    rep #$20
    lda.l LegendBurst+8
    clc
    adc.w #$0018
    sta.b dpLegendObjectX
    lda.l LegendBurst+10
    sec
    sbc.w #$0018
    sta.b dpLegendObjectY
    lda.l LegendBurst+12
    sta.b dpLegendObjectFlags
    sep #$20
    lda.l LegendBurst+14
    jsr.w DrawLegendOverlay
    jsr.w PollPresentationFrame
    rep #$20
    lda.l LegendBurst+16
    clc
    adc.w #$0018
    sta.b dpLegendObjectX
    lda.l LegendBurst+18
    sec
    sbc.w #$0018
    sta.b dpLegendObjectY
    lda.l LegendBurst+20
    sta.b dpLegendObjectFlags
    sep #$20
    lda.l LegendBurst+22
    jsr.w DrawLegendOverlay
    jsr.w PollPresentationFrame
    rep #$20
    lda.l LegendBurst+24
    clc
    adc.w #$0018
    sta.b dpLegendObjectX
    lda.l LegendBurst+26
    sec
    sbc.w #$0018
    sta.b dpLegendObjectY
    lda.l LegendBurst+28
    sta.b dpLegendObjectFlags
    sep #$20
    lda.l LegendBurst+30
    jsr.w DrawLegendOverlay
    jsr.w PollPresentationFrame
    rep #$20
    lda.l LegendBurst+32
    clc
    adc.w #$0018
    sta.b dpLegendObjectX
    lda.l LegendBurst+34
    sec
    sbc.w #$0018
    sta.b dpLegendObjectY
    lda.l LegendBurst+36
    sta.b dpLegendObjectFlags
    sep #$20
    lda.l LegendBurst+38
    jsr.w DrawLegendOverlay
    jsr.w PollPresentationFrame
    lda.b #$00
    sta.l TS
    lda.b #$FF
    sta.l COLDATA
    jsr.w PollPresentationFrame
    lda.b #$10
    sta.l TS
    lda.b #$03
    sta.l TM
    lda.b #$02
    sta.l CGWSEL
    lda.b #$23
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    jsr.w BiasLegendChannels
    jsr.w PrepareBurstColors
    jsr.w PollPresentationFrame
    lda.b #$20
ShowLegendBurstLoop103:
    pha
    jsr.w PollPresentationFrame
    ldx.w #$0100
    ldy.w #$0100
    stz.b $8F
    lda.b #$10
    sta.b dpLegendColorCount
    jsr.w DecreaseLegendChannels
    jsr.w SendLegendSecondColors
    ldx.w #$0050
    ldy.w #$0020
    lda.b #$80
    jsr.w DimOverlayColors
    jsr.w PollPresentationFrame
    jsr.w BlendLegendHalves
    jsr.w PollPresentationFrame
    pla
    dec a
    bne ShowLegendBurstLoop103
    lda.b #$20
ShowLegendBurstLoop133:
    pha
    jsr.w TickLegendPanel
    ldx.w #$0050
    ldy.w #$0020
    lda.b #$80
    jsr.w DimOverlayColors
    jsr.w TickLegendPanel
    pla
    dec a
    bne ShowLegendBurstLoop133
    jsr.w TickLegendPanel
    lda.b #$04
    sta.l TS
    lda.b #$02
    sta.l TM
    lda.b #$00
    sta.l CGWSEL
    lda.b #$00
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    jsr.w ClearLegendObjects
    jsr.w TickLegendPanel
    rts
ShowLegendBurstEnd:
.ENDS

; Use ascending negative offsets for the same five layouts,
; then brighten the fixed color and fade the overlay out.
.BANK 63 SLOT 0
.ORG $45FC
.SECTION "ShowOffsetBurst" FORCE
ShowOffsetBurst:
    jsr.w ClearLegendObjects
    jsr.w BiasLegendChannels
    ldx.w #$0050
    ldy.w #$0020
    lda.b #$80
    jsr.w DimOverlayColors
    jsr.w PollPresentationFrame
    lda.b #$15
    sta.l TM
    lda.b #$00
    sta.l TS
    lda.b #$00
    sta.l CGWSEL
    lda.b #$00
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    rep #$20
    lda.l LegendBurst
    sec
    sbc.w #$0028
    sta.b dpLegendObjectX
    lda.l LegendBurst+2
    sec
    sbc.w #$0020
    sta.b dpLegendObjectY
    lda.l LegendBurst+4
    sta.b dpLegendObjectFlags
    sep #$20
    lda.l LegendBurst+6
    jsr.w DrawLegendOverlay
    jsr.w PollPresentationFrame
    rep #$20
    lda.l LegendBurst+8
    sec
    sbc.w #$0030
    sta.b dpLegendObjectX
    lda.l LegendBurst+10
    sec
    sbc.w #$0028
    sta.b dpLegendObjectY
    lda.l LegendBurst+12
    sta.b dpLegendObjectFlags
    sep #$20
    lda.l LegendBurst+14
    jsr.w DrawLegendOverlay
    jsr.w PollPresentationFrame
    rep #$20
    lda.l LegendBurst+16
    sec
    sbc.w #$0038
    sta.b dpLegendObjectX
    lda.l LegendBurst+18
    sec
    sbc.w #$0030
    sta.b dpLegendObjectY
    lda.l LegendBurst+20
    sta.b dpLegendObjectFlags
    sep #$20
    lda.l LegendBurst+22
    jsr.w DrawLegendOverlay
    jsr.w PollPresentationFrame
    rep #$20
    lda.l LegendBurst+24
    sec
    sbc.w #$0040
    sta.b dpLegendObjectX
    lda.l LegendBurst+26
    sec
    sbc.w #$0038
    sta.b dpLegendObjectY
    lda.l LegendBurst+28
    sta.b dpLegendObjectFlags
    sep #$20
    lda.l LegendBurst+30
    jsr.w DrawLegendOverlay
    jsr.w PollPresentationFrame
    rep #$20
    lda.l LegendBurst+32
    sec
    sbc.w #$0058
    sta.b dpLegendObjectX
    lda.l LegendBurst+34
    sec
    sbc.w #$0050
    sta.b dpLegendObjectY
    lda.l LegendBurst+36
    sta.b dpLegendObjectFlags
    sep #$20
    lda.l LegendBurst+38
    jsr.w DrawLegendOverlay
    jsr.w PollPresentationFrame
    lda.b #$00
    sta.l TS
    lda.b #$00
    sta.l CGWSEL
    lda.b #$3F
    sta.l CGADSUB
    lda.b #$FF
    sta.l COLDATA
    jsr.w PollPresentationFrame
    lda.b #$03
    sta.l TM
    lda.b #$14
    sta.l TS
    lda.b #$02
    sta.l CGWSEL
    lda.b #$23
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    jsr.w PollPresentationFrame
    lda.b #$3F
ShowOffsetBurstLoop138:
    pha
    cmp.b #$20
    bcc ShowOffsetBurstAt14F
    ldx.w #$0100
    ldy.w #$0100
    stz.b $8F
    lda.b #$10
    sta.b dpLegendColorCount
    jsr.w DecreaseLegendChannels
    jsr.w SendLegendSecondColors
ShowOffsetBurstAt14F:
    ldx.w #$0050
    ldy.w #$0020
    lda.b #$80
    jsr.w DimOverlayColors
    jsr.w PollPresentationFrame
    pla
    dec a
    bne ShowOffsetBurstLoop138
    jsr.w ClearLegendObjects
    jsr.w PollPresentationFrame
    lda.b #$03
    sta.l TM
    rts
ShowOffsetBurstEnd:
.ENDS

; Start 144 movements with repeated waits and wave updates.
; Set color three from X minus D0 only in the 32-step range.
.BANK 63 SLOT 0
.ORG $4867
.SECTION "PanLegendSky" FORCE
PanLegendSky:
    jsr.w PollPresentationFrame
    lda.b #$13
    sta.l TM
    lda.b #$04
    sta.l TS
    lda.b #$23
    sta.l CGADSUB
    jsr.w ApplyLegendWave
    jsr.w PrepareSkyColors
    jsr.w PollPresentationFrame
    ldx.w #$0090
PanLegendSkyLoop21:
    phx
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    rep #$20
    lda.w wScrollPositions
    sec
    sbc.w #$00D0
    cmp.w #$0020
    bcs PanLegendSkyAt76
    sep #$20
    sta.b dpLegendObjectFlags
    asl a
    asl a
    sta.b $8E
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    ora.b dpLegendObjectFlags
    sta.b dpLegendObjectFlags
    sep #$20
    lda.b #$03
    sta.l CGADD
    lda.b dpLegendObjectFlags
    sta.l CGDATA
    lda.b $8E
    sta.l CGDATA
PanLegendSkyAt76:
    sep #$20
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w AdvanceLegendSky
    jsr.w ApplyLegendWave
    plx
    dex
    beq PanLegendSkyAt97
    jmp.w PanLegendSkyLoop21
PanLegendSkyAt97:
    rts
PanLegendSkyEnd:
.ENDS

; Use the opposite X threshold and ramp fixed color over
; the final steps. Cycle the palette during the first 32.
.BANK 63 SLOT 0
.ORG $48FF
.SECTION "ReturnLegendSky" FORCE
ReturnLegendSky:
    jsr.w PollPresentationFrame
    ldx.w #$0090
ReturnLegendSkyLoop06:
    phx
    cpx.w #$0071
    bcc ReturnLegendSkyAt0F
    jsr.w BlendLegendHalves
ReturnLegendSkyAt0F:
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    plx
    phx
    cpx.w #$0020
    bcs ReturnLegendSkyAt3C
    txa
    sta.b dpLegendObjectFlags
    lda.b #$20
    sec
    sbc.b dpLegendObjectFlags
    ora.b #$E0
    sta.l COLDATA
    lda.b #$00
    sta.l TS
    lda.b #$02
    sta.l CGWSEL
    lda.b #$B2
    sta.l CGADSUB
ReturnLegendSkyAt3C:
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    rep #$20
    lda.w wScrollPositions
    sec
    sbc.w #$FFD0
    cmp.w #$0020
    bcs ReturnLegendSkyAt8A
    sep #$20
    sta.b dpLegendObjectFlags
    asl a
    asl a
    sta.b $8E
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    ora.b dpLegendObjectFlags
    sta.b dpLegendObjectFlags
    sep #$20
    lda.b #$03
    sta.l CGADD
    lda.b dpLegendObjectFlags
    sta.l CGDATA
    lda.b $8E
    sta.l CGDATA
ReturnLegendSkyAt8A:
    sep #$20
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w AdvanceLegendReturn
    jsr.w ApplyLegendWave
    plx
    dex
    beq ReturnLegendSkyAtAB
    jmp.w ReturnLegendSkyLoop06
ReturnLegendSkyAtAB:
    rts
ReturnLegendSkyEnd:
.ENDS

; Rotate each mask right. Move by minus one on carry.
; In the sixteen-position band at D0, blend the two rows.
.BANK 63 SLOT 0
.ORG $49AB
.SECTION "AdvanceLegendSky" FORCE
AdvanceLegendSky:
    rep #$20
    lsr.w wPanXMask
    bcc AdvanceLegendSkyAt27
    lda.w wPanXMask
    ora.w #$8000
    sta.w wPanXMask
    lda.w wScrollPositions
    dec a
    sta.w wScrollPositions
    sec
    sbc.w #$00D0
    cmp.w #$0010
    bcs AdvanceLegendSkyAt27
    sep #$20
    jsr.w CrossfadeLegendColors
    rep #$20
AdvanceLegendSkyAt27:
    lsr.w wPanYMask
    bcc AdvanceLegendSkyAt3C
    lda.w wPanYMask
    ora.w #$8000
    sta.w wPanYMask
    lda.w wTitleBG1Y
    dec a
    sta.w wTitleBG1Y
AdvanceLegendSkyAt3C:
    sep #$20
    rts
AdvanceLegendSkyEnd:
.ENDS

; Rotate both masks and step without the palette call.
.BANK 63 SLOT 0
.ORG $49EA
.SECTION "AdvanceLegendReturn" FORCE
AdvanceLegendReturn:
    rep #$20
    lsr.w wPanXMask
    bcc AdvanceLegendReturnAt17
    lda.w wPanXMask
    ora.w #$8000
    sta.w wPanXMask
    lda.w wScrollPositions
    dec a
    sta.w wScrollPositions
AdvanceLegendReturnAt17:
    lsr.w wPanYMask
    bcc AdvanceLegendReturnAt2C
    lda.w wPanYMask
    ora.w #$8000
    sta.w wPanYMask
    lda.w wTitleBG1Y
    dec a
    sta.w wTitleBG1Y
AdvanceLegendReturnAt2C:
    sep #$20
    rts
AdvanceLegendReturnEnd:
.ENDS

; Move the primary Y origin up by one.
.BANK 63 SLOT 0
.ORG $4A19
.SECTION "RaiseSpreadOrigin" FORCE
RaiseSpreadOrigin:
    rep #$20
    lda.w wTitleBG1Y
    dec a
    sta.w wTitleBG1Y
    sep #$20
    rts
RaiseSpreadOriginEnd:
.ENDS

; Step COLDATA down twice as slowly as the wave update.
.BANK 63 SLOT 0
.ORG $4A25
.SECTION "DarkenLegendFixed" FORCE
DarkenLegendFixed:
    jsr.w PollPresentationFrame
    lda.b #$03
    sta.l TM
    lda.b #$3F
    sta.l CGADSUB
    lda.b #$FF
    sta.l COLDATA
    lda.b #$00
    lda.b #$FF
DarkenLegendFixedLoop19:
    pha
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    pla
    dec a
    cmp.b #$DF
    beq DarkenLegendFixedAt32
    sta.l COLDATA
    bra DarkenLegendFixedLoop19
DarkenLegendFixedAt32:
    jsr.w PollPresentationFrame
    lda.b #$04
    sta.l TS
    lda.b #$23
    sta.l CGADSUB
    jsr.w ApplyLegendWave
    rts
DarkenLegendFixedEnd:
.ENDS

; Split EB:0120 into channels. Bias the first sixteen
; colors down before the transition.
.BANK 63 SLOT 0
.ORG $4A6A
.SECTION "DarkenLegendTiles" FORCE
DarkenLegendTiles:
    rep #$20
    lda.w #$0120
    sta.b $8D
    sep #$20
    lda.b #$EB
    sta.b $8F
    ldx.w #$BB25
    stx.b $90
    jsr.w SplitEffectPalette
    lda.b #$10
    sta.b dpLegendEntries
    ldx.w #$0000
    jsr.w BiasLegendSide
    rts
DarkenLegendTilesEnd:
.ENDS

; Repeat the expansion and return the main screen to BG2/3.
.BANK 63 SLOT 0
.ORG $4A8A
.SECTION "RestoreLegendTiles" FORCE
RestoreLegendTiles:
    rep #$20
    lda.w #$0120
    sta.b $8D
    sep #$20
    lda.b #$EB
    sta.b $8F
    ldx.w #$BB25
    stx.b $90
    jsr.w SplitEffectPalette
    jsr.w TickLegendPanel
    lda.b #$06
    sta.l TM
    lda.b #$01
    sta.l TS
    rts
RestoreLegendTilesEnd:
.ENDS

; The side byte selects a 128-byte offset for 32 colors.
.BANK 63 SLOT 0
.ORG $4AAF
.SECTION "DarkenLegendSide" FORCE
DarkenLegendSide:
    lda.b dpLegendSide
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tax
    lda.w #$0020
    sta.b dpLegendEntries
    sep #$20
DarkenLegendSideEnd:
.ENDS

; Subtract a full channel range, leaving room to ramp up.
.BANK 63 SLOT 0
.ORG $4AC0
.SECTION "BiasLegendSide" FORCE
BiasLegendSide:
    lda.w wTitlePaletteParts,x
    sec
    sbc.b #$20
    sta.w wTitlePaletteParts,x
    inx
    rep #$20
    lda.w wTitlePaletteParts,x
    sec
    sbc.w #$0400
    sta.w wTitlePaletteParts,x
    inx
    inx
    lda.w wTitlePaletteParts,x
    sec
    sbc.w #$0080
    sta.w wTitlePaletteParts,x
    sep #$20
    inx
    inx
    dec.b dpLegendEntries
    bne BiasLegendSide
    rts
BiasLegendSideEnd:
.ENDS

; Decrease eight entries and increase eight. Commit the
; combined palette through the shared transfer routine.
.BANK 63 SLOT 0
.ORG $4B5F
.SECTION "BlendLegendHalves" FORCE
BlendLegendHalves:
    ldx.w #$0000
    ldy.w #$0000
    stz.b $8F
    lda.b #$08
    sta.b dpLegendColorCount
    jsr.w DecreaseLegendChannels
    lda.b #$08
    sta.b dpLegendColorCount
    jsr.w IncreaseLegendChannels
    jsr.w SendLegendWaveColors
    rts
BlendLegendHalvesEnd:
.ENDS
