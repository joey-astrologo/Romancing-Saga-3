; A selects a rectangle. Skip FF cells and append one
; four-byte queue entry per visible cell. Address is
; C000 plus Y times 128 plus X.
.BANK 63 SLOT 0
.ORG $8863
.SECTION "StampDescentTiles" FORCE
StampDescentTiles:
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FF88C9,x
    sta.b dpZoomSource
    lda.b $90
    xba
    sta.b $93
    sep #$20
    lda.b #$FF
    sta.b dpZoomBank
    ldy.w #$0000
    lda [dpZoomSource],y
    sta.b $8D
    iny
    lda [dpZoomSource],y
    sta.b $8E
    iny
    ldx.b dpQueue1900Cursor
StampDescentTilesLoop27:
    lda.b $8D
    sta.b $8F
    lda.b $90
    sta.b $94
StampDescentTilesLoop2F:
    lda [dpZoomSource],y
    cmp.b #$FF
    beq StampDescentTilesAt50
    lda.b $93
    rep #$20
    and.w #$00FF
    xba
    lsr a
    clc
    adc.b $94
    ora.w #$C000
    sta.b $00,x
    sep #$20
    lda [dpZoomSource],y
    sta.b $02,x
    inx
    inx
    inx
    inx
StampDescentTilesAt50:
    iny
    inc.b $94
    dec.b $8F
    bne StampDescentTilesLoop2F
    inc.b $93
    dec.b $8E
    bne StampDescentTilesLoop27
    stx.b dpQueue1900Cursor
    lda.b #$00
    sta.b $00,x
    sta.b $01,x
    rts
StampDescentTilesEnd:
.ENDS

; Update the window split before and after setting centers.
; Move by (-1,-12) in a 1024-unit space each frame.
.BANK 63 SLOT 0
.ORG $892A
.SECTION "StepHorizonFrame" FORCE
StepHorizonFrame:
    jsl.l WaitForVBlank
    lda.w wHorizonLight
    sta.l COLDATA
    jsr.w SetHorizonLayers
    rep #$20
    lda.w wScrollPrimaryY
    clc
    adc.w #$00E0
    and.w #$0FFF
    sep #$20
    sta.l M7Y
    xba
    sta.l M7Y
    rep #$20
    lda.w wScrollPositions
    clc
    adc.w #$0080
    and.w #$0FFF
    sep #$20
    sta.l M7X
    xba
    sta.l M7X
    jsr.w SetHorizonLayers
    jsr.w WriteHorizonColors
    jsr.w SlopeHorizonA
    jsr.w SlopeHorizonD
    rep #$20
    lda.w wScrollPrimaryY
    sec
    sbc.w #$000C
    and.w #$03FF
    sta.w wScrollPrimaryY
    lda.w wScrollPositions
    dec a
    and.w #$03FF
    sta.w wScrollPositions
    sep #$20
    rts
StepHorizonFrameEnd:
.ENDS

; Use a vertical center 32 units further down and switch
; both perspective increments to the shallower slope.
.BANK 63 SLOT 0
.ORG $898E
.SECTION "StepHorizonFall" FORCE
StepHorizonFall:
    jsl.l WaitForVBlank
    lda.w wHorizonLight
    sta.l COLDATA
    jsr.w SetHorizonLayers
    rep #$20
    lda.w wScrollPrimaryY
    clc
    adc.w #$0100
    and.w #$0FFF
    sep #$20
    sta.l M7Y
    xba
    sta.l M7Y
    rep #$20
    lda.w wScrollPositions
    clc
    adc.w #$0080
    and.w #$0FFF
    sep #$20
    sta.l M7X
    xba
    sta.l M7X
    jsr.w SetHorizonLayers
    jsr.w WriteHorizonColors
    jsr.w ShallowHorizonA
    jsr.w ShallowHorizonD
    rep #$20
    lda.w wScrollPrimaryY
    sec
    sbc.w #$000C
    and.w #$03FF
    sta.w wScrollPrimaryY
    lda.w wScrollPositions
    dec a
    and.w #$03FF
    sta.w wScrollPositions
    sep #$20
    rts
StepHorizonFallEnd:
.ENDS

; Reset the two off-diagonal terms and write a negative X.
.BANK 63 SLOT 0
.ORG $89F2
.SECTION "InitializeHorizon" FORCE
InitializeHorizon:
    lda.b #$F4
    sta.w wScrollPositions
    lda.b #$FE
    sta.w $D940
    lda.b #$80
    sta.w wScrollPrimaryY
    lda.b #$03
    sta.w $D942
    jsl.l WaitForVBlank
    lda.b #$80
    sta.l M7X
    lda.b #$FF
    sta.l M7X
    lda.b #$00
    sta.l M7B
    lda.b #$00
    sta.l M7B
    lda.b #$00
    sta.l M7C
    lda.b #$00
    sta.l M7C
    rts
InitializeHorizonEnd:
.ENDS

; Two indirect runs of 100 and 124 words. Seed scale at 0180.
.BANK 63 SLOT 0
.ORG $8A2F
.SECTION "SetupHorizonA" FORCE
SetupHorizonA:
    lda.b #$E4
    sta.w wHorizonA
    lda.b #$FC
    sta.w $2011
    lda.b #$00
    sta.w $2014
    rep #$20
    lda.w #$2016
    sta.w wHorizonAFirst
    lda.w #$20DE
    sta.w wHorizonALast
    lda.w #$0180
    sta.w wHorizonScale
    sep #$20
    rts
SetupHorizonAEnd:
.ENDS

; Fill from the bottom with a 24-bit accumulator. Add four
; times the current sample each row. Enable channel four.
.BANK 63 SLOT 0
.ORG $8A55
.SECTION "SlopeHorizonA" FORCE
SlopeHorizonA:
    rep #$20
    stz.b $8D
    lda.w wHorizonScale
    ldx.w #$01BE
SlopeHorizonALoop0A:
    sta.w wHorizonXValues,x
    sta.b $8E
    asl a
    asl a
    clc
    adc.b $8D
    sta.b $8D
    sep #$20
    lda.b #$00
    adc.b $8F
    sta.b $8F
    rep #$20
    lda.b $8E
    dex
    dex
    cpx.w #$FFFE
    bne SlopeHorizonALoop0A
    sep #$20
    lda.b #$10
    trb.b dpPendingHdma
    lda.b #$42
    sta.l $004340
    lda.b #$1B
    sta.l $004341
    rep #$20
    lda.w #$200E
    sta.l $004342
    sep #$20
    lda.b #$7E
    sta.l $004344
    sta.l $004347
    lda.b #$10
    tsb.b dpPendingHdma
    rts
SlopeHorizonAEnd:
.ENDS

; Parallel descriptor pair for the other diagonal.
.BANK 63 SLOT 0
.ORG $8AAA
.SECTION "SetupHorizonD" FORCE
SetupHorizonD:
    lda.b #$E4
    sta.w wHorizonD
    lda.b #$FC
    sta.w $21D9
    lda.b #$00
    sta.w $21DC
    rep #$20
    lda.w #$21DE
    sta.w wHorizonDFirst
    lda.w #$22A6
    sta.w wHorizonDLast
    sep #$20
    rts
SetupHorizonDEnd:
.ENDS

; Apply the same recurrence through channel five.
.BANK 63 SLOT 0
.ORG $8ACA
.SECTION "SlopeHorizonD" FORCE
SlopeHorizonD:
    rep #$20
    stz.b $8D
    lda.w wHorizonScale
    ldx.w #$01BE
SlopeHorizonDLoop0A:
    sta.w wHorizonYValues,x
    sta.b $8E
    asl a
    asl a
    clc
    adc.b $8D
    sta.b $8D
    sep #$20
    lda.b #$00
    adc.b $8F
    sta.b $8F
    rep #$20
    lda.b $8E
    dex
    dex
    cpx.w #$FFFE
    bne SlopeHorizonDLoop0A
    sep #$20
    lda.b #$20
    trb.b dpPendingHdma
    lda.b #$42
    sta.l DMAP5
    lda.b #$1E
    sta.l BBAD5
    rep #$20
    lda.w #$21D6
    sta.l A1TL5
    sep #$20
    lda.b #$7E
    sta.l A1B5
    sta.l DASB5
    lda.b #$20
    tsb.b dpPendingHdma
    rts
SlopeHorizonDEnd:
.ENDS

; Use twice the current sample as the increment.
.BANK 63 SLOT 0
.ORG $8B1F
.SECTION "ShallowHorizonA" FORCE
ShallowHorizonA:
    rep #$20
    stz.b $8D
    lda.w wHorizonScale
    ldx.w #$01BE
ShallowHorizonALoop0A:
    sta.w wHorizonXValues,x
    sta.b $8E
    asl a
    clc
    adc.b $8D
    sta.b $8D
    sep #$20
    lda.b #$00
    adc.b $8F
    sta.b $8F
    rep #$20
    lda.b $8E
    dex
    dex
    cpx.w #$FFFE
    bne ShallowHorizonALoop0A
    sep #$20
    lda.b #$10
    trb.b dpPendingHdma
    lda.b #$42
    sta.l $004340
    lda.b #$1B
    sta.l $004341
    rep #$20
    lda.w #$200E
    sta.l $004342
    sep #$20
    lda.b #$7E
    sta.l $004344
    sta.l $004347
    lda.b #$10
    tsb.b dpPendingHdma
    rts
ShallowHorizonAEnd:
.ENDS

; Mirror the shallower slope for M7D.
.BANK 63 SLOT 0
.ORG $8B73
.SECTION "ShallowHorizonD" FORCE
ShallowHorizonD:
    rep #$20
    stz.b $8D
    lda.w wHorizonScale
    ldx.w #$01BE
ShallowHorizonDLoop0A:
    sta.w wHorizonYValues,x
    sta.b $8E
    asl a
    clc
    adc.b $8D
    sta.b $8D
    sep #$20
    lda.b #$00
    adc.b $8F
    sta.b $8F
    rep #$20
    lda.b $8E
    dex
    dex
    cpx.w #$FFFE
    bne ShallowHorizonDLoop0A
    sep #$20
    lda.b #$20
    trb.b dpPendingHdma
    lda.b #$42
    sta.l DMAP5
    lda.b #$1E
    sta.l BBAD5
    rep #$20
    lda.w #$21D6
    sta.l A1TL5
    sep #$20
    lda.b #$7E
    sta.l A1B5
    sta.l DASB5
    lda.b #$20
    tsb.b dpPendingHdma
    rts
ShallowHorizonDEnd:
.ENDS

; Pair the math and fixed color latches on channel one.
.BANK 63 SLOT 0
.ORG $8BC7
.SECTION "SetupHorizonColors" FORCE
SetupHorizonColors:
    lda.b #$E4
    sta.w wHorizonRamp
    lda.b #$FC
    sta.w $23A1
    lda.b #$00
    sta.w wHorizonStop
    rep #$20
    lda.w #$23A6
    sta.w wHorizonFirst
    lda.w #$246E
    sta.w wHorizonLast
    sep #$20
    rts
SetupHorizonColorsEnd:
.ENDS

; Swap light and math to hardware order, then add a
; clamped gradient on either side of the moving boundary.
.BANK 63 SLOT 0
.ORG $8BE7
.SECTION "WriteHorizonColors" FORCE
WriteHorizonColors:
    rep #$20
    lda.w wHorizonLight
    xba
    ldx.w #$0000
WriteHorizonColorsLoop09:
    sta.w wHorizonColors,x
    inx
    inx
    cpx.w #$01C0
    bcc WriteHorizonColorsLoop09
    sep #$20
    jsr.w LightBelowHorizon
    jsr.w LightAboveHorizon
    lda.b #$02
    trb.b dpPendingHdma
    lda.b #$41
    sta.l $004310
    lda.b #$31
    sta.l $004311
    rep #$20
    lda.w #$239E
    sta.l $004312
    sep #$20
    lda.b #$7E
    sta.l $004314
    sta.l $004317
    lda.b #$02
    tsb.b dpPendingHdma
    rts
WriteHorizonColorsEnd:
.ENDS

; Handle a partially clipped eight-line run when the
; split lies up to 56 lines above the visible area.
.BANK 63 SLOT 0
.ORG $8C2C
.SECTION "LightBelowHorizon" FORCE
LightBelowHorizon:
    lda.b #$07
    sta.b $8D
    rep #$20
    lda.w wHorizonY
    cmp.w #$FFC8
    bcs LightBelowHorizonAt16
    cmp.w #$00E0
    bcc LightBelowHorizonAt64
    sep #$20
    rts
LightBelowHorizonAt16:
    eor.w #$FFFF
    inc a
    sta.b $90
    lsr a
    lsr a
    lsr a
    sta.b $8D
    lda.w #$0008
    sec
    sbc.b $8D
    sta.b $8D
    lda.b $90
    and.w #$0007
    beq LightBelowHorizonAt5D
    sta.b $90
    lda.w #$0008
    sec
    sbc.b $90
    sta.b $90
    sep #$20
    ldx.w #$0000
LightBelowHorizonLoop3F:
    lda.b #$3F
    sta.w wHorizonColors,x
    inx
    lda.w wHorizonLight
    and.b #$1F
    clc
    adc.b $8D
    cmp.b #$20
    bcc LightBelowHorizonAt53
    lda.b #$1F
LightBelowHorizonAt53:
    ora.b #$E0
    sta.w wHorizonColors,x
    inx
    dec.b $90
    bne LightBelowHorizonLoop3F
LightBelowHorizonAt5D:
    ldx.w #$0000
    sep #$20
    bra LightBelowHorizonAt68
LightBelowHorizonAt64:
    asl a
    tax
    sep #$20
LightBelowHorizonAt68:
    cpx.w #$01C0
    bcs LightBelowHorizonAtA8
    lda.b #$3F
    sta.w wHorizonColors,x
    inx
    lda.w wHorizonLight
    and.b #$1F
    clc
    adc.b $8D
    cmp.b #$20
    bcc LightBelowHorizonAt81
    lda.b #$1F
LightBelowHorizonAt81:
    ora.b #$E0
    sta.w wHorizonColors,x
    inx
    ldy.w #$0007
LightBelowHorizonLoop8A:
    cpx.w #$01C0
    bcs LightBelowHorizonAtA8
    rep #$20
    lda.w wHorizonColors-2,x
    sta.w wHorizonColors,x
    sep #$20
    inx
    inx
    dey
    bne LightBelowHorizonLoop8A
    dec.b $8D
    lda.b $8D
    cmp.b #$FF
    beq LightBelowHorizonAtA8
    bra LightBelowHorizonAt68
LightBelowHorizonAtA8:
    rts
LightBelowHorizonEnd:
.ENDS

; Step back up to nine groups, stopping at the screen edge.
.BANK 63 SLOT 0
.ORG $8CD5
.SECTION "LightAboveHorizon" FORCE
LightAboveHorizon:
    rep #$20
    lda.w wHorizonY
    bmi LightAboveHorizonAt0C
    cmp.w #$0118
    bcc LightAboveHorizonAt0F
LightAboveHorizonAt0C:
    sep #$20
    rts
LightAboveHorizonAt0F:
    asl a
    tax
    sep #$20
    lda.b #$08
    sta.b $8F
LightAboveHorizonLoop17:
    lda.b #$08
    sta.b $90
LightAboveHorizonLoop1B:
    cpx.w #$01C0
    bcs LightAboveHorizonAt3F
    lda.b #$3F
    sta.b $8D
    lda.w wHorizonLight
    and.b #$1F
    clc
    adc.b $8F
    cmp.b #$20
    bcc LightAboveHorizonAt32
    lda.b #$1F
LightAboveHorizonAt32:
    ora.b #$E0
    sta.b $8E
    rep #$20
    lda.b $8D
    sta.w wHorizonColors,x
    sep #$20
LightAboveHorizonAt3F:
    dex
    dex
    dec.b $90
    bne LightAboveHorizonLoop1B
    dec.b $8F
    lda.b $8F
    cmp.b #$FF
    bne LightAboveHorizonLoop17
    rts
LightAboveHorizonEnd:
.ENDS

; Leave only sprites above the split. Enable BG1 below it.
; Divide counts above 127 across two runs.
.BANK 63 SLOT 0
.ORG $8D23
.SECTION "SetHorizonLayers" FORCE
SetHorizonLayers:
    ldx.w #$0000
    rep #$20
    lda.w wHorizonY
    cmp.w #$00E0
    bcc SetHorizonLayersAt11
    bmi SetHorizonLayersAt33
    bra SetHorizonLayersAt48
SetHorizonLayersAt11:
    sep #$20
    cmp.b #$80
    bcc SetHorizonLayersAt29
    lda.b #$7F
    sta.w wHorizonScreen,x
    inx
    lda.b #$10
    sta.w wHorizonScreen,x
    inx
    lda.w wHorizonY
    sec
    sbc.b #$7F
SetHorizonLayersAt29:
    sta.w wHorizonScreen,x
    inx
    lda.b #$10
    sta.w wHorizonScreen,x
    inx
SetHorizonLayersAt33:
    sep #$20
    lda.b #$01
    sta.w wHorizonScreen,x
    inx
    lda.b #$11
    sta.w wHorizonScreen,x
    inx
    lda.b #$00
    sta.w wHorizonScreen,x
    bra SetHorizonLayersAt5B
SetHorizonLayersAt48:
    sep #$20
    lda.b #$01
    sta.w wHorizonScreen,x
    inx
    lda.b #$10
    sta.w wHorizonScreen,x
    inx
    lda.b #$00
    sta.w wHorizonScreen,x
SetHorizonLayersAt5B:
    lda.b #$08
    trb.b dpPendingHdma
    lda.b #$00
    sta.l DMAP3
    lda.b #$2C
    sta.l BBAD3
    rep #$20
    lda.w #$2004
    sta.l A1TL3
    sep #$20
    lda.b #$7E
    sta.l A1B3
    sta.l DASB3
    lda.b #$08
    tsb.b dpPendingHdma
    rts
SetHorizonLayersEnd:
.ENDS
