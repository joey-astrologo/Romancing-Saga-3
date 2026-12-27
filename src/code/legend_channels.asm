; Split 16 entries from EB:0300 to the BB25 channel buffer
; and set the active row count to one.
.BANK 63 SLOT 0
.ORG $4D48
.SECTION "LoadSpreadColors" FORCE
LoadSpreadColors:
    rep #$20
    lda.w #$BB25
    sta.b dpLegendChannelPtr
    sep #$20
    phx
    ldy.w #$0000
    ldx.w #$0000
    lda.b #$10
    sta.b dpLegendEntries
LoadSpreadColorsLoop14:
    rep #$20
    lda.l $EB0300,x
    sta.b dpLegendColor
    sep #$20
    inx
    inx
    lda.b dpLegendColor
    and.b #$1F
    sta (dpLegendChannelPtr),y
    iny
    rep #$20
    lda.b dpLegendColor
    and.w #$03E0
    sta (dpLegendChannelPtr),y
    iny
    iny
    lda.b $94
    and.w #$007C
    sta (dpLegendChannelPtr),y
    sep #$20
    iny
    iny
    dec.b dpLegendEntries
    bne LoadSpreadColorsLoop14
    lda.b #$01
    sta.w wTitlePaletteActive
    plx
    rts
LoadSpreadColorsEnd:
.ENDS

; Split 128 entries from EB:0500 and activate eight rows.
.BANK 63 SLOT 0
.ORG $4D90
.SECTION "LoadOrbitColors" FORCE
LoadOrbitColors:
    rep #$20
    lda.w #$BB25
    sta.b dpLegendChannelPtr
    sep #$20
    phx
    ldy.w #$0000
    ldx.w #$0000
    lda.b #$80
    sta.b dpLegendEntries
LoadOrbitColorsLoop14:
    rep #$20
    lda.l $EB0500,x
    sta.b dpLegendColor
    sep #$20
    inx
    inx
    lda.b dpLegendColor
    and.b #$1F
    sta (dpLegendChannelPtr),y
    iny
    rep #$20
    lda.b dpLegendColor
    and.w #$03E0
    sta (dpLegendChannelPtr),y
    iny
    iny
    lda.b $94
    and.w #$007C
    sta (dpLegendChannelPtr),y
    sep #$20
    iny
    iny
    dec.b dpLegendEntries
    bne LoadOrbitColorsLoop14
    lda.b #$08
    sta.w wTitlePaletteActive
    plx
    rts
LoadOrbitColorsEnd:
.ENDS

; Read 32 words at 2016. Use the side byte to choose the
; destination offset in units of 128 bytes.
.BANK 63 SLOT 0
.ORG $4DD8
.SECTION "LoadLegendSide" FORCE
LoadLegendSide:
    lda.b dpLegendSide
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tay
    lda.w #$BB25
    sta.b dpLegendChannelPtr
    sep #$20
    phx
    ldx.w #$0000
    lda.b #$20
    sta.b dpLegendEntries
LoadLegendSideLoop19:
    rep #$20
    lda.w $2016,x
    sta.b dpLegendColor
    sep #$20
    inx
    inx
    lda.b dpLegendColor
    and.b #$1F
    sta (dpLegendChannelPtr),y
    iny
    rep #$20
    lda.b dpLegendColor
    and.w #$03E0
    sta (dpLegendChannelPtr),y
    iny
    iny
    lda.b $94
    and.w #$007C
    sta (dpLegendChannelPtr),y
    sep #$20
    iny
    iny
    dec.b dpLegendEntries
    bne LoadLegendSideLoop19
    plx
    rts
LoadLegendSideEnd:
.ENDS

; Read EB:02C0. Bias the first eight up and the rest down
; by one full range per channel.
.BANK 63 SLOT 0
.ORG $4E1F
.SECTION "PrepareBurstColors" FORCE
PrepareBurstColors:
    rep #$20
    lda.w #$BB25
    sta.b dpLegendChannelPtr
    sep #$20
    phx
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$08
    sta.b dpLegendEntries
PrepareBurstColorsLoop14:
    rep #$20
    lda.l $EB02C0,x
    sta.b dpLegendColor
    sep #$20
    inx
    inx
    lda.b dpLegendColor
    and.b #$1F
    clc
    adc.b #$20
    sta (dpLegendChannelPtr),y
    iny
    rep #$20
    lda.b dpLegendColor
    and.w #$03E0
    clc
    adc.w #$0400
    sta (dpLegendChannelPtr),y
    iny
    iny
    lda.b $94
    and.w #$007C
    clc
    adc.w #$0080
    sta (dpLegendChannelPtr),y
    sep #$20
    iny
    iny
    dec.b dpLegendEntries
    bne PrepareBurstColorsLoop14
    lda.b #$08
    sta.b dpLegendEntries
PrepareBurstColorsLoop50:
    rep #$20
    lda.l $EB02C0,x
    sta.b dpLegendColor
    sep #$20
    inx
    inx
    lda.b dpLegendColor
    and.b #$1F
    sec
    sbc.b #$20
    sta (dpLegendChannelPtr),y
    iny
    rep #$20
    lda.b dpLegendColor
    and.w #$03E0
    sec
    sbc.w #$0400
    sta (dpLegendChannelPtr),y
    iny
    iny
    lda.b $94
    and.w #$007C
    sec
    sbc.w #$0080
    sta (dpLegendChannelPtr),y
    sep #$20
    iny
    iny
    dec.b dpLegendEntries
    bne PrepareBurstColorsLoop50
    plx
    rts
PrepareBurstColorsEnd:
.ENDS

; Same two-way bias with EB:01C0.
.BANK 63 SLOT 0
.ORG $4EA9
.SECTION "PrepareReturnColors" FORCE
PrepareReturnColors:
    rep #$20
    lda.w #$BB25
    sta.b dpLegendChannelPtr
    sep #$20
    phx
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$08
    sta.b dpLegendEntries
PrepareReturnColorsLoop14:
    rep #$20
    lda.l $EB01C0,x
    sta.b dpLegendColor
    sep #$20
    inx
    inx
    lda.b dpLegendColor
    and.b #$1F
    clc
    adc.b #$20
    sta (dpLegendChannelPtr),y
    iny
    rep #$20
    lda.b dpLegendColor
    and.w #$03E0
    clc
    adc.w #$0400
    sta (dpLegendChannelPtr),y
    iny
    iny
    lda.b $94
    and.w #$007C
    clc
    adc.w #$0080
    sta (dpLegendChannelPtr),y
    sep #$20
    iny
    iny
    dec.b dpLegendEntries
    bne PrepareReturnColorsLoop14
    lda.b #$08
    sta.b dpLegendEntries
PrepareReturnColorsLoop50:
    rep #$20
    lda.l $EB01C0,x
    sta.b dpLegendColor
    sep #$20
    inx
    inx
    lda.b dpLegendColor
    and.b #$1F
    sec
    sbc.b #$20
    sta (dpLegendChannelPtr),y
    iny
    rep #$20
    lda.b dpLegendColor
    and.w #$03E0
    sec
    sbc.w #$0400
    sta (dpLegendChannelPtr),y
    iny
    iny
    lda.b $94
    and.w #$007C
    sec
    sbc.w #$0080
    sta (dpLegendChannelPtr),y
    sep #$20
    iny
    iny
    dec.b dpLegendEntries
    bne PrepareReturnColorsLoop50
    plx
    rts
PrepareReturnColorsEnd:
.ENDS

; Copy all sixteen from EB:01C0 without bias.
.BANK 63 SLOT 0
.ORG $4F33
.SECTION "PrepareSkyColors" FORCE
PrepareSkyColors:
    rep #$20
    lda.w #$BB25
    sta.b dpLegendChannelPtr
    sep #$20
    phx
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$10
    sta.b dpLegendEntries
PrepareSkyColorsLoop14:
    rep #$20
    lda.l $EB01C0,x
    sta.b dpLegendColor
    sep #$20
    inx
    inx
    lda.b dpLegendColor
    and.b #$1F
    sta (dpLegendChannelPtr),y
    iny
    rep #$20
    lda.b dpLegendColor
    and.w #$03E0
    sta (dpLegendChannelPtr),y
    iny
    iny
    lda.b $94
    and.w #$007C
    sta (dpLegendChannelPtr),y
    sep #$20
    iny
    iny
    dec.b dpLegendEntries
    bne PrepareSkyColorsLoop14
    plx
    rts
PrepareSkyColorsEnd:
.ENDS

; Bias EB:01A0 down into BC25 and clear the packed output
; row at C225.
.BANK 63 SLOT 0
.ORG $4F76
.SECTION "PrepareLayerColors" FORCE
PrepareLayerColors:
    rep #$20
    lda.w #$BC25
    sta.b dpLegendChannelPtr
    sep #$20
    phx
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$10
    sta.b dpLegendEntries
PrepareLayerColorsLoop14:
    rep #$20
    lda.l $EB01A0,x
    sta.b dpLegendColor
    sep #$20
    inx
    inx
    lda.b dpLegendColor
    and.b #$1F
    sec
    sbc.b #$20
    sta (dpLegendChannelPtr),y
    iny
    rep #$20
    lda.b dpLegendColor
    and.w #$03E0
    sec
    sbc.w #$0400
    sta (dpLegendChannelPtr),y
    iny
    iny
    lda.b $94
    and.w #$007C
    sec
    sbc.w #$0080
    sta (dpLegendChannelPtr),y
    sep #$20
    iny
    iny
    dec.b dpLegendEntries
    bne PrepareLayerColorsLoop14
    ldx.w #$0000
    rep #$20
PrepareLayerColorsLoop51:
    stz.w wLegendSecondColors,x
    inx
    inx
    cpx.w #$0020
    bne PrepareLayerColorsLoop51
    sep #$20
    plx
    rts
PrepareLayerColorsEnd:
.ENDS

; Start at offset 40 within EB:0400. Bias all channels down
; and clear the output row at C125.
.BANK 63 SLOT 0
.ORG $4FD5
.SECTION "PrepareOrbitBackdrop" FORCE
PrepareOrbitBackdrop:
    rep #$20
    lda.w #$BB25
    sta.b dpLegendChannelPtr
    sep #$20
    phx
    ldx.w #$0040
    ldy.w #$0000
    lda.b #$10
    sta.b dpLegendEntries
PrepareOrbitBackdropLoop14:
    rep #$20
    lda.l $EB0400,x
    sta.b dpLegendColor
    sep #$20
    inx
    inx
    lda.b dpLegendColor
    and.b #$1F
    sec
    sbc.b #$20
    sta (dpLegendChannelPtr),y
    iny
    rep #$20
    lda.b dpLegendColor
    and.w #$03E0
    sec
    sbc.w #$0400
    sta (dpLegendChannelPtr),y
    iny
    iny
    lda.b $94
    and.w #$007C
    sec
    sbc.w #$0080
    sta (dpLegendChannelPtr),y
    sep #$20
    iny
    iny
    dec.b dpLegendEntries
    bne PrepareOrbitBackdropLoop14
    ldx.w #$0000
    rep #$20
PrepareOrbitBackdropLoop51:
    stz.w wLegendColors,x
    inx
    inx
    cpx.w #$0020
    bne PrepareOrbitBackdropLoop51
    sep #$20
    plx
    rts
PrepareOrbitBackdropEnd:
.ENDS
