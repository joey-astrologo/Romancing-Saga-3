; Save 0800 bytes of map around secondary caption 07.
.BANK 3 SLOT 0
.ORG $3A0A
.SECTION "FadeIntoRegion" FORCE
FadeIntoRegion:
    ldx.w #$D159
    stx.b captionSource
    ldx.w #$5A65
    stx.b captionSecondPtr
    lda.b #$7F
    sta.b captionSourceBank
    lda.b #$7F
    sta.b captionSecondBank
    ldy.w #$0000
FadeIntoRegionLoop15:
    lda [captionSecondPtr],y
    sta [captionSource],y
    iny
    cpy.w #$0800
    bcc FadeIntoRegionLoop15
    lda.b #$00
    sta.l TM
    sta.w $0022
    jsr.w EnableStrategyDisplay
    lda.b #$0F
    sta.w $0000
    lda.b #$01
    trb.b armyMessageMode
    lda.b #$07
    jsr.w PlayPrimaryCaption
    lda.b #$13
    sta.w $0022
    ldx.w #$D159
    stx.b captionSource
    ldx.w #$5A65
    stx.b captionSecondPtr
    lda.b #$7F
    sta.b captionSourceBank
    lda.b #$7F
    sta.b captionSecondBank
    ldy.w #$0000
FadeIntoRegionLoop53:
    lda [captionSource],y
    sta [captionSecondPtr],y
    iny
    cpy.w #$0800
    bcc FadeIntoRegionLoop53
    rts
FadeIntoRegionEnd:
.ENDS

; Copy the first quadrant to the transition layer.
.BANK 3 SLOT 0
.ORG $3A68
.SECTION "EnterRegionTop" FORCE
EnterRegionTop:
    lda.b #$00
    sta.l TM
    sta.w $0022
    lda.b #$40
    tsb.w $0003
    jsr.w EnableStrategyDisplay
    ldx.w #$5A65
    stx.b captionSecondPtr
    ldx.w #$5265
    stx.b captionSource
    jsr.w CopyRegionQuadrant
    jmp.w ScrollRegion
EnterRegionTopEnd:
.ENDS

; Source starts sixteen cells to the right.
.BANK 3 SLOT 0
.ORG $3A89
.SECTION "EnterRegionBottom" FORCE
EnterRegionBottom:
    lda.b #$00
    sta.l TM
    sta.w $0022
    lda.b #$40
    tsb.w $0003
    jsr.w EnableStrategyDisplay
    ldx.w #$5A85
    stx.b captionSecondPtr
    ldx.w #$5265
    stx.b captionSource
    jsr.w CopyRegionQuadrant
    jmp.w ScrollRegion
EnterRegionBottomEnd:
.ENDS

; Source starts sixteen rows lower.
.BANK 3 SLOT 0
.ORG $3AAA
.SECTION "EnterRegionLeft" FORCE
EnterRegionLeft:
    lda.b #$00
    sta.l TM
    sta.w $0022
    lda.b #$40
    tsb.w $0003
    jsr.w EnableStrategyDisplay
    ldx.w #$5E65
    stx.b captionSecondPtr
    ldx.w #$5265
    stx.b captionSource
    jsr.w CopyRegionQuadrant
    jmp.w ScrollRegion
EnterRegionLeftEnd:
.ENDS

; Copy the lower right quadrant.
.BANK 3 SLOT 0
.ORG $3ACB
.SECTION "EnterRegionRight" FORCE
EnterRegionRight:
    lda.b #$00
    sta.l TM
    sta.w $0022
    lda.b #$40
    tsb.w $0003
    jsr.w EnableStrategyDisplay
    ldx.w #$5E85
    stx.b captionSecondPtr
    ldx.w #$5265
    stx.b captionSource
    jsr.w CopyRegionQuadrant
    jmp.w ScrollRegion
EnterRegionRightEnd:
.ENDS

; Copy sixteen rows of sixteen words with a 64-byte pitch.
.BANK 3 SLOT 0
.ORG $3AEC
.SECTION "CopyRegionQuadrant" FORCE
CopyRegionQuadrant:
    lda.b #$7F
    sta.b captionSourceBank
    sta.b captionSecondBank
    ldy.w #$0010
    sty.b $2C
    sty.b $2E
    ldy.w #$0000
    rep #$20
CopyRegionQuadrantLoop12:
    lda [captionSecondPtr],y
    sta [captionSource],y
    iny
    iny
    dec.b $2C
    bne CopyRegionQuadrantLoop12
    ldy.w #$0010
    sty.b $2C
    lda.b captionSecondPtr
    clc
    adc.w #$0040
    sta.b captionSecondPtr
    lda.b captionSource
    clc
    adc.w #$0040
    sta.b captionSource
    ldy.w #$0000
    dec.b $2E
    bne CopyRegionQuadrantLoop12
    sep #$20
    jsr.w TransferArmyPanel
    lda.b #$17
    sta.w $0022
    rts
CopyRegionQuadrantEnd:
.ENDS

; Configure indirect channel four, BG3VOFS or BG3HOFS.
; Fourteen bands repeat a sixteen-word displacement pattern.
.BANK 3 SLOT 0
.ORG $3B2F
.SECTION "ScrollRegion" FORCE
ScrollRegion:
    lda.b #$42
    sta.l $004340
    lda.b #$12
    sta.l $004341
    lda.b armyRegionEdge
    cmp.b #$03
    bcc ScrollRegionAt18
    lda.b #$11
    sta.l $004341
ScrollRegionAt18:
    rep #$20
    stz.w $000C
    stz.w $0014
    lda.w #$0E78
    sta.l $004342
    sep #$20
    lda.b #$7F
    sta.l $004344
    sta.l $004347
    ldx.w #$0000
ScrollRegionLoop36:
    lda.b #$90
    sta.w wRegionBands,x
    rep #$20
    lda.w #$0ECD
    sta.w $0E79,x
    sep #$20
    inx
    inx
    inx
    cpx.w #$002A
    bcc ScrollRegionLoop36
    stz.w wRegionBands,x
    ldx.w #$0000
    lda.b armyRegionEdge
    cmp.b #$03
    rep #$20
    bcc ScrollRegionAt6E
ScrollRegionLoop5B:
    lda.l RegionHorizontalWave,x
    sta.w wRegionDisplacement,x
    sta.w wRegionPhase,x
    inx
    inx
    cpx.w #$0020
    bcc ScrollRegionLoop5B
    bra ScrollRegionAt7F
ScrollRegionAt6E:
    lda.l RegionVerticalWave,x
    sta.w wRegionDisplacement,x
    sta.w wRegionPhase,x
    inx
    inx
    cpx.w #$0020
    bcc ScrollRegionAt6E
ScrollRegionAt7F:
    sep #$20
    lda.b #$10
    tsb.w $0042
    ldx.w #$0018
    stx.b $2C
    stz.b $32
ScrollRegionEnd:
.ENDS

; Rotate phase and add a fresh signed origin on each of
; 24 frames. Ramp brightness every other frame, then clear the layer.
.BANK 3 SLOT 0
.ORG $3BBC
.SECTION "StepRegionScroll" FORCE
StepRegionScroll:
    lda.b #$00
    xba
    lda.b armyRegionEdge
    rep #$20
    asl a
    tax
    jsr (RegionScrollHandlers-2,x)
    sta.b $2E
    ldx.w #$0000
    lda.w wRegionPhase,x
    sta.b $30
StepRegionScrollLoop16:
    lda.w $0FAF,x
    sta.w wRegionPhase,x
    clc
    adc.b $2E
    sta.w wRegionDisplacement,x
    inx
    inx
    cpx.w #$001E
    bcc StepRegionScrollLoop16
    lda.b $30
    sta.w wRegionPhase,x
    clc
    adc.b $2E
    sta.w wRegionDisplacement,x
    sep #$20
    inc.b $32
    lda.b $32
    lsr a
    bcs StepRegionScrollAt59
    lda.b armyMessageMode
    bit.b #$01
    bne StepRegionScrollAt4F
    lda.w $0000
    cmp.b #$0F
    bcs StepRegionScrollAt59
    inc.w $0000
    bra StepRegionScrollAt59
StepRegionScrollAt4F:
    lda.w $0000
    cmp.b #$02
    bcc StepRegionScrollAt59
    dec.w $0000
StepRegionScrollAt59:
    jsr.w WaitStrategyFrame
    dec.b $2C
    bne StepRegionScroll
    lda.b #$10
    trb.w $0042
    lda.b armyMessageMode
    bit.b #$01
    bne StepRegionScrollAt6F
    lda.b #$0F
    bra StepRegionScrollAt71
StepRegionScrollAt6F:
    lda.b #$01
StepRegionScrollAt71:
    sta.w $0000
    lda.b #$04
    trb.w $0022
    lda.b #$40
    trb.w $0003
    ldx.w #$0000
    stx.w $0014
    stx.w $000C
    stz.b $2E
    stz.b $2F
    ldx.w #$0400
    stx.b $30
    lda.b #$7F
    sta.b captionSourceBank
    ldx.w #$5265
    stx.b captionSource
    jsr.w FillArmyWords
    jsr.w TransferArmyPanel
    rts
StepRegionScrollEnd:
.ENDS

; Increase BG3 vertical offset ten pixels.
.BANK 3 SLOT 0
.ORG $3CA8
.SECTION "RegionScrollUp" FORCE
RegionScrollUp:
    lda.w $0014
    clc
    adc.w #$000A
    sta.w $0014
    rts
RegionScrollUpEnd:
.ENDS

; Decrease BG3 vertical offset ten pixels.
.BANK 3 SLOT 0
.ORG $3CB3
.SECTION "RegionScrollDown" FORCE
RegionScrollDown:
    lda.w $0014
    sec
    sbc.w #$000A
    sta.w $0014
    rts
RegionScrollDownEnd:
.ENDS

; Increase BG3 horizontal offset ten pixels.
.BANK 3 SLOT 0
.ORG $3CBE
.SECTION "RegionScrollLeft" FORCE
RegionScrollLeft:
    lda.w $000C
    clc
    adc.w #$000A
    sta.w $000C
    rts
RegionScrollLeftEnd:
.ENDS

; Decrease BG3 horizontal offset ten pixels.
.BANK 3 SLOT 0
.ORG $3CC9
.SECTION "RegionScrollRight" FORCE
RegionScrollRight:
    lda.w $000C
    sec
    sbc.w #$000A
    sta.w $000C
    rts
RegionScrollRightEnd:
.ENDS

; Start caption 1B and clear the main screen mask.
.BANK 3 SLOT 0
.ORG $3CD6
.SECTION "AcceptRegionEvent" FORCE
AcceptRegionEvent:
    jsr.w WaitStrategyFrame
    lda.b #$01
    trb.b armyMessageMode
    lda.b #$1B
    jsr.w PlayPrimaryCaption
    stz.w $0022
    rts
AcceptRegionEventEnd:
.ENDS

; Remove any visible name before the exit transition.
.BANK 3 SLOT 0
.ORG $3CE6
.SECTION "LeaveRegionTransition" FORCE
LeaveRegionTransition:
    jsr.w WaitStrategyFrame
    lda.b armyCursor
    cmp.b #$FF
    beq LeaveRegionTransitionAt0F
    jsr.w ClearArmyText
    jsr.w WaitStrategyFrame
LeaveRegionTransitionAt0F:
    lda.b #$01
    tsb.b armyMessageMode
    lda.b #$00
    xba
    lda.b armyRegionEdge
    asl a
    tax
    jsr (RegionExitHandlers,x)
    rts
LeaveRegionTransitionEnd:
.ENDS

; Subtract four brightness steps per frame until below four.
.BANK 3 SLOT 0
.ORG $3D0E
.SECTION "DimRegion" FORCE
DimRegion:
    dec.w $0000
    dec.w $0000
    dec.w $0000
    dec.w $0000
    jsr.w WaitStrategyFrame
    lda.w $0000
    cmp.b #$04
    bcs DimRegion
    rts
DimRegionEnd:
.ENDS

; Stage the top right quadrant in the lower half.
.BANK 3 SLOT 0
.ORG $3D25
.SECTION "LeaveRegionTop" FORCE
LeaveRegionTop:
    lda.b #$40
    tsb.w $0003
    ldx.w #$5A85
    stx.b captionSecondPtr
    ldx.w #$5665
    stx.b captionSource
    jsr.w CopyRegionQuadrant
    jmp.w ScrollRegion
LeaveRegionTopEnd:
.ENDS

; Stage the top left quadrant in the lower half.
.BANK 3 SLOT 0
.ORG $3D3A
.SECTION "LeaveRegionBottom" FORCE
LeaveRegionBottom:
    lda.b #$40
    tsb.w $0003
    ldx.w #$5A65
    stx.b captionSecondPtr
    ldx.w #$5665
    stx.b captionSource
    jsr.w CopyRegionQuadrant
    jmp.w ScrollRegion
LeaveRegionBottomEnd:
.ENDS

; Stage the bottom right quadrant on the right.
.BANK 3 SLOT 0
.ORG $3D4F
.SECTION "LeaveRegionLeft" FORCE
LeaveRegionLeft:
    lda.b #$40
    tsb.w $0003
    ldx.w #$5E85
    stx.b captionSecondPtr
    ldx.w #$5285
    stx.b captionSource
    jsr.w CopyRegionQuadrant
    jmp.w ScrollRegion
LeaveRegionLeftEnd:
.ENDS

; Stage the bottom left quadrant on the right.
.BANK 3 SLOT 0
.ORG $3D64
.SECTION "LeaveRegionRight" FORCE
LeaveRegionRight:
    lda.b #$40
    tsb.w $0003
    ldx.w #$5E65
    stx.b captionSecondPtr
    ldx.w #$5285
    stx.b captionSource
    jsr.w CopyRegionQuadrant
    jmp.w ScrollRegion
LeaveRegionRightEnd:
.ENDS

; Walk three pixels per axis, eight with Y held.
; Left compares against 10 before decrement, allowing 0F.
.BANK 3 SLOT 0
.ORG $3D79
.SECTION "MoveRegionMarker" FORCE
MoveRegionMarker:
    ldx.w #$0003
    stx.b $2C
    lda.b armyKeyHigh
    bit.b #$40
    beq MoveRegionMarkerAt10
    ldx.w #$0008
    stx.b $2C
MoveRegionMarkerAt10:
    lda.b armyKeyHigh
    bit.b #$08
    bne MoveRegionMarkerAt28
    bit.b #$04
    bne MoveRegionMarkerAt3E
MoveRegionMarkerLoop1A:
    ldx.b $2C
    lda.b armyKeyHigh
    bit.b #$01
    bne MoveRegionMarkerAt4B
    bit.b #$02
    bne MoveRegionMarkerAt58
    bra MoveRegionMarkerAt63
MoveRegionMarkerAt28:
    lda.b regionY
    cmp.b #$00
    bcc MoveRegionMarkerLoop1A
    sec
    sbc.b #$01
    sta.b regionY
    bcc MoveRegionMarkerAt3A
    dex
    bne MoveRegionMarkerAt28
    bra MoveRegionMarkerLoop1A
MoveRegionMarkerAt3A:
    stz.b regionY
    bra MoveRegionMarkerLoop1A
MoveRegionMarkerAt3E:
    lda.b regionY
    cmp.b #$C0
    bcs MoveRegionMarkerLoop1A
    inc.b regionY
    dex
    bne MoveRegionMarkerAt3E
    bra MoveRegionMarkerLoop1A
MoveRegionMarkerAt4B:
    lda.b regionX
    cmp.b #$F0
    bcs MoveRegionMarkerAt63
    inc.b regionX
    dex
    bne MoveRegionMarkerAt4B
    bra MoveRegionMarkerAt63
MoveRegionMarkerAt58:
    lda.b regionX
    cmp.b #$10
    bcc MoveRegionMarkerAt63
    dec.b regionX
    dex
    bne MoveRegionMarkerAt58
MoveRegionMarkerAt63:
    lda.b regionX
    sta.w wArmyOam
    lda.b regionY
    sta.w $3E26
    rts
MoveRegionMarkerEnd:
.ENDS

; Test enabled rectangles against X..X+8 and Y+8..Y+16
; in order. Clear the name if no point intersects.
.BANK 3 SLOT 0
.ORG $3DE7
.SECTION "FindRegionPoint" FORCE
FindRegionPoint:
    lda.b regionCount
    bne FindRegionPointAt07
    jmp.w HighlightRegionPointAt84
FindRegionPointAt07:
    sta.b $2C
    stz.b $32
    lda.b regionX
    sta.b $2E
    sta.b $34
    clc
    adc.b #$08
    sta.b $2F
    lda.b regionY
    clc
    adc.b #$08
    sta.b $30
    sta.b $35
    clc
    adc.b #$08
    sta.b $31
    ldx.w #$0000
TestNextRegionPoint:
    lda.w wRegionActive,x
    beq FindRegionPointAt52
    lda.w wRegionY,x
    sta.b regionRow
    cmp.b $31
    beq FindRegionPointAt37
    bcs FindRegionPointAt52
FindRegionPointAt37:
    clc
    adc.w wRegionHeight,x
    cmp.b $30
    bcc FindRegionPointAt52
    lda.w wRegionX,x
    sta.b regionColumn
    cmp.b $2F
    beq FindRegionPointAt4A
    bcs FindRegionPointAt52
FindRegionPointAt4A:
    clc
    adc.w wRegionWidth,x
    cmp.b $2E
    bcs HighlightRegionPoint
FindRegionPointAt52:
    rep #$20
    txa
    clc
    adc.w #$000B
    tax
    sep #$20
    inc.b $32
    dec.b $2C
    bne TestNextRegionPoint
    lda.b #$FF
    cmp.b armyCursor
    bne FindRegionPointAt6B
    jmp.w HighlightRegionPointAt84
FindRegionPointAt6B:
    jsr.w ClearRegionHook
    lda.b #$FF
    sta.b armyCursor
    jsr.w ClearArmyText
    lda.b #$04
    trb.w $0022
    jmp.w HighlightRegionPointAt84
FindRegionPointEnd:
.ENDS

; Skip an unchanged point or a nameless FF label.
; Otherwise display the ten-byte FD:1DC0 entry on BG3.
.BANK 3 SLOT 0
.ORG $3E64
.SECTION "HighlightRegionPoint" FORCE
HighlightRegionPoint:
    lda.b $32
    cmp.b armyCursor
    beq HighlightRegionPointAt84
    pha
    lda.b armyCursor
    cmp.b #$FF
    beq HighlightRegionPointAt18
    phx
    jsr.w ClearRegionHook
    jsr.w ClearArmyText
    jsr.w WaitStrategyFrame
    plx
HighlightRegionPointAt18:
    pla
    sta.b armyCursor
    lda.b regionColumn
    lsr a
    lsr a
    lsr a
    sta.b regionColumn
    sta.b regionLeft
    lda.b regionRow
    lsr a
    lsr a
    lsr a
    inc a
    sta.b regionRow
    sta.b regionTop
    lda.b #$01
    sta.b regionLength
    ldy.w #$0000
    sty.b $E7
    sty.b $E9
    ldy.w #$2100
    sty.b $2E
    lda.b #$00
    xba
    lda.w wRegionName,x
    cmp.b #$FF
    beq HighlightRegionPointAt84
    sta.b armyFactor
    lda.b #$0A
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    rep #$20
    lda.b armyProduct
    clc
    adc.w #$1DC0
    sta.b regionText
    clc
    adc.w #$000A
    sta.b regionTextLimit
    sep #$20
    lda.b #$FD
    sta.b regionTextBank
    jsr.w ResetArmyTypesetter
    lda.b #$7C
    trb.b regionStyle
    lda.b #$10
    tsb.b regionStyle
    jsr.w DrawArmyText
    lda.b $DB
    sta.b regionLength
    lda.w $0022
    ora.b #$04
    sta.w $0022
    jsr.w ShowRegionHook
HighlightRegionPointAt84:
    rts
HighlightRegionPointEnd:
.ENDS

; Empty call before removing a highlight.
.BANK 3 SLOT 0
.ORG $3EE9
.SECTION "ClearRegionHook" FORCE
ClearRegionHook:
    rts
ClearRegionHookEnd:
.ENDS

; Empty call after displaying a name.
.BANK 3 SLOT 0
.ORG $3EEA
.SECTION "ShowRegionHook" FORCE
ShowRegionHook:
    rts
ShowRegionHookEnd:
.ENDS

; Issue the paired 19 and FF sound requests.
.BANK 3 SLOT 0
.ORG $3EEB
.SECTION "PlayRegionEffect" FORCE
PlayRegionEffect:
    jsr.w ResetArmyControl
    lda.b #$19
    jsr.w RequestArmySet
    lda.b #$FF
    jsr.w ArmyControl81GroupThree
    rts
PlayRegionEffectEnd:
.ENDS

; Target the selected row at speed four using the shared
; vector helper. Apply the signed increments to the marker.
.BANK 3 SLOT 0
.ORG $3EF9
.SECTION "ApproachRegionPoint" FORCE
ApproachRegionPoint:
    lda.b regionTarget
    sta.b armyFactor
    lda.b #$0B
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    lda.w wRegionX,x
    sta.b $2C
    stz.b $2D
    lda.w wRegionY,x
    sta.b $2E
    stz.b $2F
    lda.b #$04
    sta.b armyRadius
    stz.b $91
    lda.b regionX
    sta.b armyCenterX
    stz.b $8B
    lda.b regionY
    sta.b armyCenterY
    stz.b $85
    jsr.w ScaleArmyDirection
    lda.b regionX
    clc
    adc.b $2C
    sta.b regionX
    sta.w wArmyOam
    lda.b regionY
    clc
    adc.b $2E
    sta.b regionY
    sta.w $3E26
    rts
ApproachRegionPointEnd:
.ENDS
