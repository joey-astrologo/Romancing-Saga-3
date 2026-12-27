; Increment and send one background palette.
.BANK 63 SLOT 0
.ORG $4AEB
.SECTION "RaiseLegendBackground" FORCE
RaiseLegendBackground:
    ldx.w #$0000
    ldy.w #$0000
    stz.b $8F
    lda.b #$10
    sta.b dpLegendColorCount
    jsr.w IncreaseLegendChannels
    jsr.w SendLegendBackground
    rts
RaiseLegendBackgroundEnd:
.ENDS

; Decrement and send one background palette.
.BANK 63 SLOT 0
.ORG $4AFE
.SECTION "LowerLegendBackground" FORCE
LowerLegendBackground:
    ldx.w #$0000
    ldy.w #$0000
    stz.b $8F
    lda.b #$10
    sta.b dpLegendColorCount
    jsr.w DecreaseLegendChannels
    jsr.w SendLegendBackground
    rts
LowerLegendBackgroundEnd:
.ENDS

; Increment 32 colors at side offset times 128.
.BANK 63 SLOT 0
.ORG $4B11
.SECTION "RaiseLegendGroup" FORCE
RaiseLegendGroup:
    lda.b dpLegendSide
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tax
    tay
    sep #$20
    stz.b $8F
    lda.b #$20
    sta.b dpLegendColorCount
    jsr.w IncreaseLegendChannels
    jsr.w SendLegendGroupColors
    rts
RaiseLegendGroupEnd:
.ENDS

; Decrement the same pair of palettes.
.BANK 63 SLOT 0
.ORG $4B2B
.SECTION "LowerLegendGroup" FORCE
LowerLegendGroup:
    lda.b dpLegendSide
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tax
    tay
    sep #$20
    stz.b $8F
    lda.b #$20
    sta.b dpLegendColorCount
    jsr.w DecreaseLegendChannels
    jsr.w SendLegendGroupColors
    rts
LowerLegendGroupEnd:
.ENDS

; Raise eight entries then lower the next eight.
.BANK 63 SLOT 0
.ORG $4B45
.SECTION "CrossfadeLegendColors" FORCE
CrossfadeLegendColors:
    ldx.w #$0000
    ldy.w #$0000
    stz.b $8F
    lda.b #$08
    sta.b dpLegendColorCount
    jsr.w IncreaseLegendChannels
    lda.b #$08
    sta.b dpLegendColorCount
    jsr.w DecreaseLegendChannels
    jsr.w SendLegendWaveColors
    rts
CrossfadeLegendColorsEnd:
.ENDS

; Advance red, green and blue within each five-byte record.
.BANK 63 SLOT 0
.ORG $4B79
.SECTION "IncreaseLegendChannels" FORCE
IncreaseLegendChannels:
    inc.w wTitlePaletteParts,x
    inx
    rep #$20
    lda.w wTitlePaletteParts,x
    clc
    adc.w #$0020
    sta.w wTitlePaletteParts,x
    inx
    inx
    lda.w wTitlePaletteParts,x
    clc
    adc.w #$0004
    sta.w wTitlePaletteParts,x
    inx
    inx
    sep #$20
    jsr.w ClampLegendColor
    dec.b dpLegendColorCount
    bne IncreaseLegendChannels
    rts
IncreaseLegendChannelsEnd:
.ENDS

; Keep intermediate values even if they go below zero.
.BANK 63 SLOT 0
.ORG $4BA1
.SECTION "DecreaseLegendChannels" FORCE
DecreaseLegendChannels:
    dec.w wTitlePaletteParts,x
    inx
    rep #$20
    lda.w wTitlePaletteParts,x
    sec
    sbc.w #$0020
    sta.w wTitlePaletteParts,x
    inx
    inx
    lda.w wTitlePaletteParts,x
    sec
    sbc.w #$0004
    sta.w wTitlePaletteParts,x
    inx
    inx
    sep #$20
    jsr.w ClampLegendColor
    dec.b dpLegendColorCount
    bne DecreaseLegendChannels
    rts
DecreaseLegendChannelsEnd:
.ENDS

; Clamp each signed channel to five bits before packing
; to BGR555. The source components are not clamped.
.BANK 63 SLOT 0
.ORG $4BC9
.SECTION "ClampLegendColor" FORCE
ClampLegendColor:
    stz.b dpLegendGreenBlue
    lda.w $BB20,x
    bmi BlackLegendRed
    cmp.b #$1F
    bcc PackLegendRed
    lda.b #$1F
    bra PackLegendRed
BlackLegendRed:
    lda.b #$00
PackLegendRed:
    sta.b dpLegendRgb
    rep #$20
    lda.w $BB21,x
    bmi BlackLegendGreen
    cmp.w #$03E0
    bcc PackLegendGreen
    lda.w #$03E0
    bra PackLegendGreen
BlackLegendGreen:
    lda.w #$0000
PackLegendGreen:
    ora.b dpLegendRgb
    sta.b dpLegendRgb
    lda.w $BB23,x
    bmi BlackLegendBlue
    cmp.w #$007C
    bcc PackLegendBlue
    lda.w #$007C
    bra PackLegendBlue
BlackLegendBlue:
    lda.w #$0000
PackLegendBlue:
    ora.b dpLegendGreenBlue
    sta.b dpLegendGreenBlue
    lda.b dpLegendRgb
    sta.w wLegendColors,y
    iny
    iny
    sep #$20
    rts
ClampLegendColorEnd:
.ENDS

; Transfer sixteen colors to CGRAM 10.
.BANK 63 SLOT 0
.ORG $4C14
.SECTION "SendLegendBackground" FORCE
SendLegendBackground:
    phx
    phy
    ldx.b dpQueue0100Cursor
    lda.b #$7E
    sta.b $05,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$10
    sta.b $01,x
    rep #$20
    lda.w #$C125
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    ply
    plx
    rts
SendLegendBackgroundEnd:
.ENDS

; Transfer sixteen colors to CGRAM 60.
.BANK 63 SLOT 0
.ORG $4C3E
.SECTION "SendLegendWaveColors" FORCE
SendLegendWaveColors:
    phx
    phy
    ldx.b dpQueue0100Cursor
    lda.b #$7E
    sta.b $05,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$60
    sta.b $01,x
    rep #$20
    lda.w #$C125
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    ply
    plx
    rts
SendLegendWaveColorsEnd:
.ENDS

; Transfer sixteen colors to CGRAM 20.
.BANK 63 SLOT 0
.ORG $4C68
.SECTION "SendLegendLayerColors" FORCE
SendLegendLayerColors:
    phx
    phy
    ldx.b dpQueue0100Cursor
    lda.b #$7E
    sta.b $05,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$20
    sta.b $01,x
    rep #$20
    lda.w #$C125
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    ply
    plx
    rts
SendLegendLayerColorsEnd:
.ENDS

; Transfer sixteen colors to CGRAM 50.
.BANK 63 SLOT 0
.ORG $4C92
.SECTION "SendLegendSecondColors" FORCE
SendLegendSecondColors:
    phx
    phy
    ldx.b dpQueue0100Cursor
    lda.b #$7E
    sta.b $05,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$50
    sta.b $01,x
    rep #$20
    lda.w #$C225
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    ply
    plx
    rts
SendLegendSecondColorsEnd:
.ENDS

; Transfer 32 colors to 80 or A0 according to side.
.BANK 63 SLOT 0
.ORG $4CBC
.SECTION "SendLegendGroupColors" FORCE
SendLegendGroupColors:
    phx
    phy
    ldx.b dpQueue0100Cursor
    lda.b #$7E
    sta.b $05,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b dpLegendSide
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b #$80
    sta.b $01,x
    lda.b dpLegendSide
    rep #$20
    and.w #$00FF
    xba
    lsr a
    clc
    adc.w #$C125
    sta.b $03,x
    lda.w #$0040
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    ply
    plx
    rts
SendLegendGroupColorsEnd:
.ENDS

; Expand EB:0300 and add 32 levels per channel for
; delayed entry into the visible range.
.BANK 63 SLOT 0
.ORG $4CF5
.SECTION "BiasLegendChannels" FORCE
BiasLegendChannels:
    rep #$20
    lda.w #$BB25
    sta.b dpLegendRgb
    sep #$20
    phx
    ldy.w #$0050
    ldx.w #$0000
    lda.b #$10
    sta.b $95
BiasLegendColor:
    rep #$20
    lda.l $EB0300,x
    sta.b $93
    sep #$20
    inx
    inx
    lda.b $93
    and.b #$1F
    clc
    adc.b #$20
    sta (dpLegendRgb),y
    iny
    rep #$20
    lda.b $93
    and.w #$03E0
    clc
    adc.w #$0400
    sta (dpLegendRgb),y
    iny
    iny
    lda.b $94
    and.w #$007C
    clc
    adc.w #$0080
    sta (dpLegendRgb),y
    sep #$20
    iny
    iny
    dec.b $95
    bne BiasLegendColor
    lda.b #$01
    sta.w wTitlePaletteActive
    plx
    rts
BiasLegendChannelsEnd:
.ENDS
