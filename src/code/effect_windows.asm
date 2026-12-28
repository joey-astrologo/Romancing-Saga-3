; D8. Configure channel 4 with two 112-line word streams or clear its enable bit.
.BANK 1 SLOT 0
.ORG $5531
.SECTION "FxSetScrollHdma" FORCE
FxSetScrollHdma:
    lda.w wC1Param2
    dec a
    beq FxSetScrollHdmaAt0C
    lda.b #$10
    trb.w wC1HdmaMask
    rts
FxSetScrollHdmaAt0C:
    lda.b #$F0
    sta.w $0C68
    sta.w $0C6B
    ldx.w #$A200
    stx.w $0C69
    ldx.w #$A2E0
    stx.w $0C6C
    stz.w $0C6E
    lda.w wC1Param1
    sta.l $004341
    lda.b #$42
    sta.l $004340
    lda.b #$7E
    sta.l $004344
    sta.l $004347
    rep #$20
    lda.w #$0C68
    sta.l $004342
    sep #$20
    lda.b #$10
    tsb.w wC1HdmaMask
    rts
FxSetScrollHdmaEnd:
.ENDS

; D9. Repeat an E6 byte sequence as zero-extended words at A200.
.BANK 1 SLOT 0
.ORG $557C
.SECTION "FxRepeatScrollCurve" FORCE
FxRepeatScrollCurve:
    phy
    ldx.w wC1Param1
    ldy.w #$0000
    lda.l $E60000,x
FxRepeatScrollCurveLoop0B:
    pha
    phx
    lda.l $E60001,x
FxRepeatScrollCurveLoop11:
    pha
    lda.l $E60002,x
    sta.w wC1ScrollLines,y
    lda.b #$00
    sta.w $A201,y
    inx
    iny
    iny
    pla
    dec a
    bne FxRepeatScrollCurveLoop11
    plx
    pla
    dec a
    bne FxRepeatScrollCurveLoop0B
    ply
    rts
FxRepeatScrollCurveEnd:
.ENDS

; DA. Build four-byte value and step pairs. Divide a sample shifted left eight
; by the low seven parameter bits. Bit 7 seeds the value high byte.
.BANK 1 SLOT 0
.ORG $55A8
.SECTION "FxPrepareScrollSteps" FORCE
FxPrepareScrollSteps:
    phy
    ldx.w wC1Param2
    ldy.w #$0000
    lda.l $E60000,x
FxPrepareScrollStepsLoop0B:
    pha
    phx
    lda.l $E60001,x
FxPrepareScrollStepsLoop11:
    pha
    lda.l $E60002,x
    sta.l WRDIVH
    lda.b #$00
    sta.w wC1ScrollValue,y
    sta.l WRDIVL
    lda.w wC1Param1
    and.b #$7F
    sta.l WRDIVB
    lda.b #$00
    sta.w $A403,y
    lda.w wC1Param1
    bit.b #$80
    beq FxPrepareScrollStepsAt3F
    lda.l $E60002,x
    sta.w $A403,y
FxPrepareScrollStepsAt3F:
    rep #$20
    lda.l $004214
    sta.w wC1ScrollStep,y
    sep #$20
    inx
    iny
    iny
    iny
    iny
    pla
    dec a
    bne FxPrepareScrollStepsLoop11
    plx
    pla
    dec a
    bne FxPrepareScrollStepsLoop0B
    ply
    rts
FxPrepareScrollStepsEnd:
.ENDS

; DB. Rotate 256 words through A400, adding a constant to each.
.BANK 1 SLOT 0
.ORG $5602
.SECTION "FxRotateScrollLines" FORCE
FxRotateScrollLines:
    rep #$20
    lda.w wC1ScrollLines
    sta.w $A400
    ldx.w #$0000
FxRotateScrollLinesLoop0B:
    lda.w $A202,x
    clc
    adc.w wC1Param1
    sta.w wC1ScrollLines,x
    inx
    inx
    cpx.w #$0200
    bne FxRotateScrollLinesLoop0B
    sep #$20
    rts
FxRotateScrollLinesEnd:
.ENDS

; DC. Save the first pair after the 256th, select a layer reference,
; rotate values and optionally add or subtract each step.
.BANK 1 SLOT 0
.ORG $5621
.SECTION "FxStepScrollCurve" FORCE
FxStepScrollCurve:
    phy
    lda.w wC1Param1
    rep #$20
    and.w #$00FF
    lsr a
    lsr a
    lsr a
    tax
    lda.w wC1Bg1X,x
    sta.w $0D64
    lda.w wC1ScrollValue
    sta.w $A802
    lda.w wC1ScrollStep
    sta.w $A804
    ldx.w #$0000
    ldy.w #$0000
    lda.w wC1Param1
    and.w #$0003
    beq IncreaseScrollCurve
    dec a
    beq DecreaseScrollCurve
FxStepScrollCurveLoop30:
    lda.w $A406,x
    sta.w wC1ScrollValue,x
    xba
    and.w #$00FF
    clc
    adc.w $0D64
    sta.w wC1ScrollLines,y
    lda.w $A408,x
    sta.w wC1ScrollStep,x
    inx
    inx
    inx
    inx
    iny
    iny
    cpx.w #$0400
    bne FxStepScrollCurveLoop30
    sep #$20
    ply
    rts
FxStepScrollCurveEnd:
.ENDS

; Add each step before taking the integer byte plus reference.
.BANK 1 SLOT 0
.ORG $5677
.SECTION "IncreaseScrollCurve" FORCE
IncreaseScrollCurve:
    lda.w $A406,x
    clc
    adc.w $A408,x
    sta.w wC1ScrollValue,x
    xba
    and.w #$00FF
    clc
    adc.w $0D64
    sta.w wC1ScrollLines,y
    lda.w $A408,x
    sta.w wC1ScrollStep,x
    inx
    inx
    inx
    inx
    iny
    iny
    cpx.w #$0400
    bne IncreaseScrollCurve
    sep #$20
    ply
    rts
IncreaseScrollCurveEnd:
.ENDS

; Subtract each step before taking the integer byte plus reference.
.BANK 1 SLOT 0
.ORG $56A1
.SECTION "DecreaseScrollCurve" FORCE
DecreaseScrollCurve:
    lda.w $A406,x
    sec
    sbc.w $A408,x
    sta.w wC1ScrollValue,x
    xba
    and.w #$00FF
    clc
    adc.w $0D64
    sta.w wC1ScrollLines,y
    lda.w $A408,x
    sta.w wC1ScrollStep,x
    inx
    inx
    inx
    inx
    iny
    iny
    cpx.w #$0400
    bne DecreaseScrollCurve
    sep #$20
    ply
    rts
DecreaseScrollCurveEnd:
.ENDS

; D7. Visit 224 pairs backwards with carry and store swapped values.
.BANK 1 SLOT 0
.ORG $56CB
.SECTION "FxIntegrateScrollLines" FORCE
FxIntegrateScrollLines:
    phy
    rep #$20
    ldx.w #$0380
    ldy.w #$01C0
FxIntegrateScrollLinesLoop09:
    lda.w wC1ScrollValue,x
    adc.w wC1ScrollStep,x
    sta.w wC1ScrollValue,x
    xba
    sta.w wC1ScrollLines,y
    dex
    dex
    dex
    dex
    dey
    dey
    bne FxIntegrateScrollLinesLoop09
    sep #$20
    ply
    rts
FxIntegrateScrollLinesEnd:
.ENDS

; DD. Expand the selected data into AA08.
.BANK 1 SLOT 0
.ORG $56ED
.SECTION "FxLoadWindowShape" FORCE
FxLoadWindowShape:
    phy
    ldx.w wC1Param1
    ldy.w #$AA08
    jsr.w ExpandRepeatedSamples
    ply
    rts
FxLoadWindowShapeEnd:
.ENDS

; DE. Center two windows on the target. Channel 6 writes four boundaries per line
; starting at WH0. A clear low bit disables the channel.
.BANK 1 SLOT 0
.ORG $56F9
.SECTION "FxSetWindowHdma" FORCE
FxSetWindowHdma:
    lda.w wC1Param1
    bit.b #$01
    bne FxSetWindowHdmaAt0D
    lda.b #$40
    trb.w wC1HdmaMask
    rts
FxSetWindowHdmaAt0D:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w wC1WindowAX
    sta.w wC1WindowBX
    lda.w $0D66
    sta.w wC1WindowAY
    sta.w wC1WindowBY
    sep #$20
    stz.w wC1WindowARadius
    stz.w wC1WindowBRadius
    stz.w wC1WindowAHeight
    stz.w wC1WindowBHeight
    stz.w $0D5A
    jsr.w ClearWindowRows
    lda.b #$F0
    sta.w $0C61
    sta.w $0C64
    ldx.w #$8600
    stx.w $0C62
    ldx.w #$87C0
    stx.w $0C65
    stz.w $0C67
    lda.b #$44
    sta.l DMAP6
    lda.b #$26
    sta.l BBAD6
    lda.b #$7E
    sta.l A1B6
    sta.l DASB6
    rep #$20
    lda.w #$0C61
    sta.l A1TL6
    sep #$20
    lda.b #$40
    tsb.w wC1HdmaMask
    rts
FxSetWindowHdmaEnd:
.ENDS

; Initialize 0400 bytes in each window buffer to repeated FF 00 pairs.
.BANK 1 SLOT 0
.ORG $5772
.SECTION "ClearWindowRows" FORCE
ClearWindowRows:
    rep #$20
    ldx.w #$0000
    lda.w #$00FF
ClearWindowRowsLoop08:
    sta.w wC1WindowRowsA,x
    sta.w wC1WindowRowsB,x
    inx
    inx
    cpx.w #$0400
    bne ClearWindowRowsLoop08
    sep #$20
    rts
ClearWindowRowsEnd:
.ENDS

; E0/E1. Select either or both centers using bits 6 and 7.
.BANK 1 SLOT 0
.ORG $578A
.SECTION "FxPlotWindows" FORCE
FxPlotWindows:
    lda.w wC1Param1
    pha
    bit.b #$40
    beq FxPlotWindowsAt0B
    jsr.w PlotFirstWindow
FxPlotWindowsAt0B:
    pla
    bit.b #$80
    bne PlotSecondWindow
    rts
FxPlotWindowsEnd:
.ENDS

; Scale the first Y coordinate by four and use interleaved offset zero.
.BANK 1 SLOT 0
.ORG $579B
.SECTION "PlotFirstWindow" FORCE
PlotFirstWindow:
    rep #$20
    lda.w wC1WindowAX
    sta.w $0D30
    lda.w wC1WindowAY
    asl a
    asl a
    sta.w $0D32
    sep #$20
    lda.w wC1WindowARadius
    sta.w $0D34
    lda.w wC1WindowAHeight
    sta.w $0D36
    ldx.w #$0000
    jmp.w PlotRoundedWindow
PlotFirstWindowEnd:
.ENDS

; Scale the second Y coordinate by four and use interleaved offset two.
.BANK 1 SLOT 0
.ORG $57BF
.SECTION "PlotSecondWindow" FORCE
PlotSecondWindow:
    rep #$20
    lda.w wC1WindowBX
    sta.w $0D30
    lda.w wC1WindowBY
    asl a
    asl a
    sta.w $0D32
    sep #$20
    lda.w wC1WindowBRadius
    sta.w $0D34
    lda.w wC1WindowBHeight
    sta.w $0D36
    ldx.w #$0002
    jmp.w PlotRoundedWindow
PlotSecondWindowEnd:
.ENDS

; E4. Bit 7 selects which parameter set to pass to 915A.
.BANK 1 SLOT 0
.ORG $57E3
.SECTION "FxPlotSelectedWindow" FORCE
FxPlotSelectedWindow:
    lda.w wC1Param1
    bit.b #$80
    bne FxPlotSelectedWindowAt31
    rep #$20
    lda.w wC1WindowAX
    sta.w $0D30
    lda.w wC1WindowAY
    asl a
    asl a
    sta.w $0D32
    lda.w wC1WindowARadius
    and.w #$00FF
    sta.w $0D34
    sep #$20
    lda.w wC1WindowAHeight
    sta.w $0D36
    lda.w wC1Param1
    ldx.w #$0000
    jmp.w PlotWindowShape
FxPlotSelectedWindowAt31:
    rep #$20
    lda.w wC1WindowBX
    sta.w $0D30
    lda.w wC1WindowBY
    asl a
    asl a
    sta.w $0D32
    lda.w wC1WindowBRadius
    and.w #$00FF
    sta.w $0D34
    sep #$20
    lda.w wC1WindowBHeight
    sta.w $0D36
    lda.w wC1Param1
    ldx.w #$0002
    jmp.w PlotWindowShape
FxPlotSelectedWindowEnd:
.ENDS

; E2. Add to byte 4 of the selected window.
.BANK 1 SLOT 0
.ORG $583E
.SECTION "FxAddWindowRadius" FORCE
FxAddWindowRadius:
    lda.w wC1Param1
    bit.b #$80
    bne FxAddWindowRadiusAt12
    lda.w wC1WindowARadius
    clc
    adc.w wC1Param2
    sta.w wC1WindowARadius
    rts
FxAddWindowRadiusAt12:
    lda.w wC1WindowBRadius
    clc
    adc.w wC1Param2
    sta.w wC1WindowBRadius
    rts
FxAddWindowRadiusEnd:
.ENDS

; E3. Add to byte 5 of the selected window.
.BANK 1 SLOT 0
.ORG $585B
.SECTION "FxAddWindowHeight" FORCE
FxAddWindowHeight:
    lda.w wC1Param1
    bit.b #$80
    bne FxAddWindowHeightAt12
    lda.w wC1WindowAHeight
    clc
    adc.w wC1Param2
    sta.w wC1WindowAHeight
    rts
FxAddWindowHeightAt12:
    lda.w wC1WindowBHeight
    clc
    adc.w wC1Param2
    sta.w wC1WindowBHeight
    rts
FxAddWindowHeightEnd:
.ENDS

; DF. Select window A, B or both and apply a placement mode.
.BANK 1 SLOT 0
.ORG $5878
.SECTION "FxAnchorWindows" FORCE
FxAnchorWindows:
    lda.w wC1Param1
    ldx.w #$0CB0
    bit.b #$40
    beq FxAnchorWindowsAt0D
    jsr.w SelectWindowAnchor
FxAnchorWindowsAt0D:
    ldx.w #$0CF0
    lda.w wC1Param1
    bit.b #$80
    bne SelectWindowAnchor
    rts
FxAnchorWindowsEnd:
.ENDS

; Low six bits choose track, target bottom, fixed offset, top, right or left.
.BANK 1 SLOT 0
.ORG $5890
.SECTION "SelectWindowAnchor" FORCE
SelectWindowAnchor:
    and.b #$3F
    beq SelectWindowAnchorAt17
    dec a
    beq SelectWindowAnchorAt30
    dec a
    beq SelectWindowAnchorAt4B
    dec a
    beq SelectWindowAnchorAt6A
    dec a
    beq SelectWindowAnchorAt85
    dec a
    bne SelectWindowAnchorAt16
    jmp.w SelectWindowAnchorAtA0
SelectWindowAnchorAt16:
    rts
SelectWindowAnchorAt17:
    lda.w wC1TrackXHigh,y
    bit.b #$01
    beq SelectWindowAnchorAt1F
    rts
SelectWindowAnchorAt1F:
    rep #$20
    lda.w wC1TrackX,y
    sta.w $0000,x
    lda.w wC1TrackY,y
    sta.w $0002,x
    sep #$20
    rts
SelectWindowAnchorAt30:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w $0000,x
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w $0002,x
    sep #$20
    rts
SelectWindowAnchorAt4B:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0010
    sta.w $0000,x
    lda.w $0D66
    sec
    sbc.w #$0010
    sta.w $0002,x
    sep #$20
    rts
SelectWindowAnchorAt6A:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w $0000,x
    lda.w $0D66
    sec
    sbc.w $0D68
    sta.w $0002,x
    sep #$20
    rts
SelectWindowAnchorAt85:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    sta.w $0000,x
    lda.w $0D66
    sta.w $0002,x
    sep #$20
    rts
SelectWindowAnchorAtA0:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sec
    sbc.w $0D6A
    sta.w $0000,x
    lda.w $0D66
    sta.w $0002,x
    sep #$20
    rts
SelectWindowAnchorEnd:
.ENDS

; 78/80. Select actor for upward displacement.
.BANK 1 SLOT 0
.ORG $594B
.SECTION "FxActorUp" FORCE
FxActorUp:
    lda.w wC1TrackActor,y
    bra FxTargetUpAt03
FxActorUpEnd:
.ENDS

; 70. Subtract first byte from Y.
.BANK 1 SLOT 0
.ORG $5950
.SECTION "FxTargetUp" FORCE
FxTargetUp:
    lda.w wC1TrackTarget,y
FxTargetUpAt03:
    pha
    lda.w wC1Param1
    sta.w $0D68
    stz.w $0D69
    rep #$20
    stz.w $0D66
    stz.w $0D64
    stz.w $0D6A
    sep #$20
    pla
    jmp.w OffsetActorPosition
FxTargetUpEnd:
.ENDS

; 79/81. Select actor for downward displacement.
.BANK 1 SLOT 0
.ORG $596E
.SECTION "FxActorDown" FORCE
FxActorDown:
    lda.w wC1TrackActor,y
    bra FxTargetDownAt03
FxActorDownEnd:
.ENDS

; 71. Add first byte to Y.
.BANK 1 SLOT 0
.ORG $5973
.SECTION "FxTargetDown" FORCE
FxTargetDown:
    lda.w wC1TrackTarget,y
FxTargetDownAt03:
    pha
    lda.w wC1Param1
    sta.w $0D6A
    stz.w $0D6B
    rep #$20
    stz.w $0D66
    stz.w $0D68
    stz.w $0D64
    sep #$20
    pla
    jmp.w OffsetActorPosition
FxTargetDownEnd:
.ENDS

; 7A/82. Select actor for rightward displacement.
.BANK 1 SLOT 0
.ORG $5991
.SECTION "FxActorRight" FORCE
FxActorRight:
    lda.w wC1TrackActor,y
    bra FxTargetRightAt03
FxActorRightEnd:
.ENDS

; 72. Add first byte to X.
.BANK 1 SLOT 0
.ORG $5996
.SECTION "FxTargetRight" FORCE
FxTargetRight:
    lda.w wC1TrackTarget,y
FxTargetRightAt03:
    pha
    lda.w wC1Param1
    sta.w $0D66
    stz.w $0D67
    rep #$20
    stz.w $0D64
    stz.w $0D68
    stz.w $0D6A
    sep #$20
    pla
    jmp.w OffsetActorPosition
FxTargetRightEnd:
.ENDS

; 7B/83. Select actor for leftward displacement.
.BANK 1 SLOT 0
.ORG $59B4
.SECTION "FxActorLeft" FORCE
FxActorLeft:
    lda.w wC1TrackActor,y
    bra FxTargetLeftAt03
FxActorLeftEnd:
.ENDS

; 73. Subtract first byte from X.
.BANK 1 SLOT 0
.ORG $59B9
.SECTION "FxTargetLeft" FORCE
FxTargetLeft:
    lda.w wC1TrackTarget,y
FxTargetLeftAt03:
    pha
    lda.w wC1Param1
    sta.w $0D64
    stz.w $0D65
    rep #$20
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    sep #$20
    pla
    jmp.w OffsetActorPosition
FxTargetLeftEnd:
.ENDS

; 7C/84. Select actor for upper right displacement.
.BANK 1 SLOT 0
.ORG $59D7
.SECTION "FxActorUpRight" FORCE
FxActorUpRight:
    lda.w wC1TrackActor,y
    bra FxTargetUpRightAt03
FxActorUpRightEnd:
.ENDS

; 74. Subtract first byte from Y and add second to X.
.BANK 1 SLOT 0
.ORG $59DC
.SECTION "FxTargetUpRight" FORCE
FxTargetUpRight:
    lda.w wC1TrackTarget,y
FxTargetUpRightAt03:
    pha
    lda.w wC1Param1
    sta.w $0D68
    stz.w $0D69
    lda.w wC1Param2
    sta.w $0D66
    stz.w $0D67
    rep #$20
    stz.w $0D64
    stz.w $0D6A
    sep #$20
    pla
    jmp.w OffsetActorPosition
FxTargetUpRightEnd:
.ENDS

; 7D/85. Select actor for upper left displacement.
.BANK 1 SLOT 0
.ORG $5A00
.SECTION "FxActorUpLeft" FORCE
FxActorUpLeft:
    lda.w wC1TrackActor,y
    bra FxTargetUpLeftAt03
FxActorUpLeftEnd:
.ENDS

; 75. Subtract parameters from Y then X.
.BANK 1 SLOT 0
.ORG $5A05
.SECTION "FxTargetUpLeft" FORCE
FxTargetUpLeft:
    lda.w wC1TrackTarget,y
FxTargetUpLeftAt03:
    pha
    lda.w wC1Param1
    sta.w $0D68
    stz.w $0D69
    lda.w wC1Param2
    sta.w $0D64
    stz.w $0D65
    rep #$20
    stz.w $0D66
    stz.w $0D6A
    sep #$20
    pla
    jmp.w OffsetActorPosition
FxTargetUpLeftEnd:
.ENDS

; 7E/86. Select actor for lower right displacement.
.BANK 1 SLOT 0
.ORG $5A29
.SECTION "FxActorDownRight" FORCE
FxActorDownRight:
    lda.w wC1TrackActor,y
    bra FxTargetDownRightAt03
FxActorDownRightEnd:
.ENDS

; 76. Add parameters to Y then X.
.BANK 1 SLOT 0
.ORG $5A2E
.SECTION "FxTargetDownRight" FORCE
FxTargetDownRight:
    lda.w wC1TrackTarget,y
FxTargetDownRightAt03:
    pha
    lda.w wC1Param1
    sta.w $0D6A
    stz.w $0D6B
    lda.w wC1Param2
    sta.w $0D66
    stz.w $0D67
    rep #$20
    stz.w $0D64
    stz.w $0D68
    sep #$20
    pla
    jmp.w OffsetActorPosition
FxTargetDownRightEnd:
.ENDS

; 7F/87. Select actor for lower left displacement.
.BANK 1 SLOT 0
.ORG $5A52
.SECTION "FxActorDownLeft" FORCE
FxActorDownLeft:
    lda.w wC1TrackActor,y
    bra FxTargetDownLeftAt03
FxActorDownLeftEnd:
.ENDS

; 77. Add first byte to Y and subtract second from X.
.BANK 1 SLOT 0
.ORG $5A57
.SECTION "FxTargetDownLeft" FORCE
FxTargetDownLeft:
    lda.w wC1TrackTarget,y
FxTargetDownLeftAt03:
    pha
    lda.w wC1Param1
    sta.w $0D6A
    stz.w $0D6B
    lda.w wC1Param2
    sta.w $0D64
    stz.w $0D65
    rep #$20
    stz.w $0D66
    stz.w $0D68
    sep #$20
    pla
    jmp.w OffsetActorPosition
FxTargetDownLeftEnd:
.ENDS

; 9E. Invert the horizontal sign bit into actor flip bit 6.
.BANK 1 SLOT 0
.ORG $5A7B
.SECTION "FxFaceMovement" FORCE
FxFaceMovement:
    lda.w wC1TrackActor,y
    bit.b #$80
    jsr.w LocatePresentationActor
    ldx.w $0D64
    lda.w wC1TrackSigns,y
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    and.b #$40
    eor.b #$40
    sta.w $0D64
    lda.w wC1TrackActor,y
    bit.b #$80
    bne FxFaceMovementAt2E
    lda.w wC1PartyAttrs,x
    and.b #$BF
    ora.w $0D64
    sta.w wC1PartyAttrs,x
    rts
FxFaceMovementAt2E:
    lda.w wC1EnemyAttrs,x
    and.b #$BF
    ora.w $0D64
    sta.w wC1EnemyAttrs,x
    rts
FxFaceMovementEnd:
.ENDS

; 9F. Replace both upper actor attribute bits.
.BANK 1 SLOT 0
.ORG $5AB5
.SECTION "FxSetActorFlips" FORCE
FxSetActorFlips:
    lda.w wC1TrackActor,y
    bit.b #$80
    bne FxSetActorFlipsAt19
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1PartyAttrs,x
    and.b #$3F
    ora.w wC1Param1
    sta.w wC1PartyAttrs,x
    rts
FxSetActorFlipsAt19:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyAttrs,x
    and.b #$3F
    ora.w wC1Param1
    sta.w wC1EnemyAttrs,x
    rts
FxSetActorFlipsEnd:
.ENDS

; 91. Invert enemy horizontal flip.
.BANK 1 SLOT 0
.ORG $5AE0
.SECTION "FxMirrorEnemy" FORCE
FxMirrorEnemy:
    lda.w wC1TrackActor,y
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyAttrs,x
    eor.b #$40
    sta.w wC1EnemyAttrs,x
    rts
FxMirrorEnemyEnd:
.ENDS

; 88. Invert party horizontal flip.
.BANK 1 SLOT 0
.ORG $5AF2
.SECTION "FxMirrorParty" FORCE
FxMirrorParty:
    lda.w wC1TrackActor,y
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1PartyAttrs,x
    eor.b #$40
    sta.w wC1PartyAttrs,x
    rts
FxMirrorPartyEnd:
.ENDS

; 89. Invert party vertical flip.
.BANK 1 SLOT 0
.ORG $5B04
.SECTION "FxInvertParty" FORCE
FxInvertParty:
    lda.w wC1TrackActor,y
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1PartyAttrs,x
    eor.b #$80
    sta.w wC1PartyAttrs,x
    rts
FxInvertPartyEnd:
.ENDS

; 8F. Toggle rotated tile composition.
.BANK 1 SLOT 0
.ORG $5B16
.SECTION "FxRotateParty" FORCE
FxRotateParty:
    lda.w wC1TrackActor,y
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1PartyFlags,x
    eor.b #$40
    sta.w wC1PartyFlags,x
    rts
FxRotatePartyEnd:
.ENDS

; 8E. Ignore enemy targets, otherwise use party pose path.
.BANK 1 SLOT 0
.ORG $5B28
.SECTION "FxSetTargetPose" FORCE
FxSetTargetPose:
    lda.w wC1TrackTarget,y
    bit.b #$80
    beq FxSetTargetPoseAt08
    rts
FxSetTargetPoseAt08:
    bra UpdatePartyPose
FxSetTargetPoseEnd:
.ENDS

; 8A. Supply the actor to the party pose path.
.BANK 1 SLOT 0
.ORG $5B32
.SECTION "FxSetActorPose" FORCE
FxSetActorPose:
    lda.w wC1TrackActor,y
FxSetActorPoseEnd:
.ENDS

; Write the pose index and rebuild the selected record's tiles.
.BANK 1 SLOT 0
.ORG $5B35
.SECTION "UpdatePartyPose" FORCE
UpdatePartyPose:
    pha
    jsr.w LocatePartyImage
    phy
    ldy.w $0D64
    lda.w wC1Param1
    sta.w wC1PartyPose,y
    jsr.w ComposePartyPose
    ply
    pla
UpdatePartyPoseEnd:
.ENDS

; A selects the first 0800 bytes for slots 0..3, the second half otherwise.
.BANK 1 SLOT 0
.ORG $5B48
.SECTION "QueuePartyPose" FORCE
QueuePartyPose:
    cmp.b #$04
    bcs QueuePartyPoseAt25
    lda.b #$7E
    sta.w wC1DmaBank
    rep #$20
    lda.w #$6600
    sta.w wC1DmaSource
    lda.w #$5800
    sta.w wC1DmaVram
    lda.w #$0800
    sta.w wC1DmaBytes
    sep #$20
    lda.b #$80
    tsb.w wC1Transfer
    rts
QueuePartyPoseAt25:
    lda.b #$7E
    sta.w wC1DmaBank
    rep #$20
    lda.w #$6E00
    sta.w wC1DmaSource
    lda.w #$5C00
    sta.w wC1DmaVram
    lda.w #$0800
    sta.w wC1DmaBytes
    sep #$20
    lda.b #$80
    tsb.w wC1Transfer
    rts
QueuePartyPoseEnd:
.ENDS

; EC. Select center A for the signed displacement.
.BANK 1 SLOT 0
.ORG $5B8E
.SECTION "FxShiftFirstWindow" FORCE
FxShiftFirstWindow:
    ldx.w #$0CB0
    bra MoveWindowCenter
FxShiftFirstWindowEnd:
.ENDS

; ED. Select center B for the signed displacement.
.BANK 1 SLOT 0
.ORG $5B93
.SECTION "FxShiftSecondWindow" FORCE
FxShiftSecondWindow:
    ldx.w #$0CF0
FxShiftSecondWindowEnd:
.ENDS

; Sign extend the parameter bytes separately and add to the center words.
.BANK 1 SLOT 0
.ORG $5B96
.SECTION "MoveWindowCenter" FORCE
MoveWindowCenter:
    lda.w wC1Param1
    bit.b #$80
    bne MoveWindowCenterAt17
    rep #$20
    and.w #$00FF
    clc
    adc.w $0000,x
    sta.w $0000,x
    sep #$20
    bra MoveWindowCenterAt25
MoveWindowCenterAt17:
    rep #$20
    ora.w #$FF00
    clc
    adc.w $0000,x
    sta.w $0000,x
    sep #$20
MoveWindowCenterAt25:
    lda.w wC1Param2
    bit.b #$80
    bne MoveWindowCenterAt3B
    rep #$20
    and.w #$00FF
    clc
    adc.w $0002,x
    sta.w $0002,x
    sep #$20
    rts
MoveWindowCenterAt3B:
    rep #$20
    ora.w #$FF00
    clc
    adc.w $0002,x
    sta.w $0002,x
    sep #$20
    rts
MoveWindowCenterEnd:
.ENDS

; EB. Select window records by bits 6 and 7.
.BANK 1 SLOT 0
.ORG $5BE0
.SECTION "FxOffsetWindowWords" FORCE
FxOffsetWindowWords:
    ldx.w #$0CB9
    lda.w wC1Param1
    bit.b #$40
    beq FxOffsetWindowWordsAt0D
    jsr.w AddFourWindowWords
FxOffsetWindowWordsAt0D:
    ldx.w #$0CF9
    lda.w wC1Param1
    bit.b #$80
    bne AddFourWindowWords
    rts
FxOffsetWindowWordsEnd:
.ENDS

; Update four words at seven-byte intervals.
.BANK 1 SLOT 0
.ORG $5BF8
.SECTION "AddFourWindowWords" FORCE
AddFourWindowWords:
    lda.b #$04
    sta.w $0D6F
AddFourWindowWordsLoop05:
    rep #$20
    lda.w $0000,x
    clc
    adc.w wC1Param2
    sta.w $0000,x
    sep #$20
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne AddFourWindowWordsLoop05
    rts
AddFourWindowWordsEnd:
.ENDS

; EA. Both tests use bit 6 here, including the second window.
.BANK 1 SLOT 0
.ORG $5C18
.SECTION "FxOffsetWindowBytes" FORCE
FxOffsetWindowBytes:
    ldx.w #$0CB8
    lda.w wC1Param1
    bit.b #$40
    beq FxOffsetWindowBytesAt0D
    jsr.w AddFourWindowBytes
FxOffsetWindowBytesAt0D:
    ldx.w #$0CF8
    lda.w wC1Param1
    bit.b #$40
    bne AddFourWindowBytes
    rts
FxOffsetWindowBytesEnd:
.ENDS

; Update four bytes at seven-byte intervals.
.BANK 1 SLOT 0
.ORG $5C30
.SECTION "AddFourWindowBytes" FORCE
AddFourWindowBytes:
    lda.b #$04
    sta.w $0D6F
AddFourWindowBytesLoop05:
    lda.w $0000,x
    clc
    adc.w wC1Param2
    sta.w $0000,x
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne AddFourWindowBytesLoop05
    rts
AddFourWindowBytesEnd:
.ENDS

; E8/E9. Pass track offset and selected records to the two interleaved paths.
.BANK 1 SLOT 0
.ORG $5C4C
.SECTION "FxDrawWindowRecords" FORCE
FxDrawWindowRecords:
    phy
    sty.w $0D64
    ldy.w #$0CB0
    ldx.w #$0000
    lda.w wC1Param1
    bit.b #$40
    beq FxDrawWindowRecordsAt14
    jsr.w SelectWindowGeometry
FxDrawWindowRecordsAt14:
    ply
    phy
    sty.w $0D64
    ldy.w #$0CF0
    ldx.w #$0002
    lda.w wC1Param1
    bit.b #$80
    beq FxDrawWindowRecordsAt29
    jsr.w SelectWindowGeometry
FxDrawWindowRecordsAt29:
    ply
    rts
FxDrawWindowRecordsEnd:
.ENDS

; E7. Use E8 at the parameter offset. Modes 10 and 20 install four byte/word
; triples into seven-byte records. Other modes replace only the word at +6.
.BANK 1 SLOT 0
.ORG $5C77
.SECTION "FxLoadWindowRecords" FORCE
FxLoadWindowRecords:
    phy
    ldx.w wC1Param2
    ldy.w #$0CB0
    lda.w wC1Param1
    bit.b #$80
    beq FxLoadWindowRecordsAt11
    ldy.w #$0CF0
FxLoadWindowRecordsAt11:
    and.b #$70
    cmp.b #$10
    beq FxLoadWindowRecordsAt28
    cmp.b #$20
    beq FxLoadWindowRecordsAt28
    rep #$20
    lda.l $E80000,x
    sta.w $0006,y
    sep #$20
    ply
    rts
FxLoadWindowRecordsAt28:
    lda.b #$04
    sta.w $0D6F
FxLoadWindowRecordsLoop2D:
    lda.l $E80000,x
    sta.w $0008,y
    rep #$20
    lda.l $E80001,x
    sta.w $0009,y
    sep #$20
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    dec.w $0D6F
    bne FxLoadWindowRecordsLoop2D
    ply
    rts
FxLoadWindowRecordsEnd:
.ENDS
