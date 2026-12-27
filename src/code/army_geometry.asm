; Resolve signed sine and cosine, scale both by 98 and
; apply opposite signs to B and C. A and D are equal.
.BANK 3 SLOT 0
.ORG $2538
.SECTION "BuildArmyMatrix" FORCE
BuildArmyMatrix:
    jsr.w SignedArmyTrig
    rep #$20
    lda.b armyCosine
    cmp.w #$0100
    bcc BuildArmyMatrixAt12
    lda.w #$0000
    sec
    sbc.b armyCosine
BuildArmyMatrixAt12:
    sta.b $70
    lda.b armyZoom
    sta.b $72
    jsr.w MultiplyArmyWordsWide
    rep #$20
    lda.b armyCosine
    cmp.w #$0100
    bcc BuildArmyMatrixAt2C
    lda.w #$0000
    sec
    sbc.b $75
    sta.b $75
BuildArmyMatrixAt2C:
    lda.b $75
    sta.w $002A
    sta.w $0030
    lda.b armySine
    cmp.w #$0100
    bcc BuildArmyMatrixAt41
    lda.w #$0000
    sec
    sbc.b armySine
BuildArmyMatrixAt41:
    sta.b $70
    lda.b armyZoom
    sta.b $72
    jsr.w MultiplyArmyWordsWide
    rep #$20
    lda.b armySine
    cmp.w #$0100
    bcc BuildArmyMatrixAt5B
    lda.w #$0000
    sec
    sbc.b $75
    sta.b $75
BuildArmyMatrixAt5B:
    lda.b $75
    sta.w $002C
    lda.w #$0000
    sec
    sbc.w $002C
    sta.w $002E
    sep #$20
    rts
BuildArmyMatrixEnd:
.ENDS

; Add a per-line term from FA:B40F before multiplying.
; Generate 112 pairs of signed transform rows.
.BANK 3 SLOT 0
.ORG $25A5
.SECTION "BuildArmyLineMatrices" FORCE
BuildArmyLineMatrices:
    jsr.w SignedArmyTrig
    rep #$20
    lda.w #$0070
    sta.b $2C
    stz.b $2E
    stz.b $30
    lda.b armyCosine
    cmp.w #$0100
    bcc BuildArmyLineMatricesAt1B
    lda.w #$0000
    sec
    sbc.b armyCosine
BuildArmyLineMatricesAt1B:
    sta.b $36
    lda.b armySine
    cmp.w #$0100
    bcc BuildArmyLineMatricesAt2A
    lda.w #$0000
    sec
    sbc.b armySine
BuildArmyLineMatricesAt2A:
    sta.b $38
    stz.b $3A
    stz.b $3C
    lda.b armyCosine
    cmp.w #$0100
    bcc BuildArmyLineMatricesAt39
    inc.b $3A
BuildArmyLineMatricesAt39:
    lda.b armySine
    cmp.w #$0100
    bcc NextArmyMatrixLine
    inc.b $3C
NextArmyMatrixLine:
    ldx.b $2E
    lda.l $FAB40F,x
    sta.b $32
    clc
    adc.b armyZoom
    sta.b $72
    sep #$20
    stz.b $76
    lda.b $36
    sta.l WRMPYA
    lda.b $72
    sta.l WRMPYB
    nop
    nop
    nop
    lda.l $004217
    sta.b $75
    lda.b $36
    sta.l WRMPYA
    lda.b $73
    sta.l WRMPYB
    rep #$20
    nop
    lda.l RDMPYL
    clc
    adc.b $75
    sta.b $75
    lda.b $3A
    beq BuildArmyLineMatricesAt8C
    lda.w #$0000
    sec
    sbc.b $75
    sta.b $75
BuildArmyLineMatricesAt8C:
    ldx.b $30
    lda.b $75
    sta.w $29BD,x
    sta.w $2D3F,x
    sep #$20
    stz.b $76
    lda.b $38
    sta.l WRMPYA
    lda.b $72
    sta.l WRMPYB
    nop
    nop
    nop
    lda.l $004217
    sta.b $75
    lda.b $38
    sta.l WRMPYA
    lda.b $73
    sta.l WRMPYB
    rep #$20
    nop
    lda.l RDMPYL
    clc
    adc.b $75
    sta.b $75
    lda.b $3C
    beq BuildArmyLineMatricesAtD3
    lda.w #$0000
    sec
    sbc.b $75
    sta.b $75
BuildArmyLineMatricesAtD3:
    ldx.b $30
    lda.b $75
    sta.w $29BF,x
    lda.w #$0000
    sec
    sbc.b $75
    sta.w $2D3D,x
    inc.b $30
    inc.b $30
    inc.b $30
    inc.b $30
    inc.b $2E
    inc.b $2E
    dec.b $2C
    beq BuildArmyLineMatricesAtF6
    jmp.w NextArmyMatrixLine
BuildArmyLineMatricesAtF6:
    sep #$20
    rts
BuildArmyLineMatricesEnd:
.ENDS

; Add the projected displacement to the center.
; Aspect bits quarter the horizontal or vertical result.
.BANK 3 SLOT 0
.ORG $269E
.SECTION "ProjectArmyPoint" FORCE
ProjectArmyPoint:
    jsr.w AbsoluteArmyTrig
    lda.b armySine
    sta.b armyFactor
    lda.b armyRadius
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.b armyAspect
    bit.b #$01
    beq ProjectArmyPointAt18
    lsr.b armyProductHigh
    lsr.b armyProductHigh
ProjectArmyPointAt18:
    lda.b armyProductHigh
    sta.b armyScreenX
    stz.b $9D
    rep #$20
    lda.b armyAngle
    cmp.w #$0100
    bcs ProjectArmyPointAt30
    lda.b armyCenterX
    clc
    adc.b armyScreenX
    sta.b armyScreenX
    bra ProjectArmyPointAt37
ProjectArmyPointAt30:
    lda.b armyCenterX
    sec
    sbc.b armyScreenX
    sta.b armyScreenX
ProjectArmyPointAt37:
    sep #$20
    lda.b armyCosine
    sta.b armyFactor
    lda.b armyRadius
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.b armyAspect
    bit.b #$02
    beq ProjectArmyPointAt4E
    lsr.b armyProductHigh
    lsr.b armyProductHigh
ProjectArmyPointAt4E:
    lda.b armyProductHigh
    sta.b armyScreenY
    stz.b $9F
    rep #$20
    lda.b armyAngle
    cmp.w #$0080
    bcc ProjectArmyPointAt69
    cmp.w #$0180
    bcs ProjectArmyPointAt69
    lda.b armyCenterY
    clc
    adc.b armyScreenY
    bra ProjectArmyPointAt6E
ProjectArmyPointAt69:
    lda.b armyCenterY
    sec
    sbc.b armyScreenY
ProjectArmyPointAt6E:
    sta.b armyScreenY
    sep #$20
    rts
ProjectArmyPointEnd:
.ENDS

; Reverse the horizontal direction without aspect scaling.
.BANK 3 SLOT 0
.ORG $2711
.SECTION "ProjectArmyScroll" FORCE
ProjectArmyScroll:
    jsr.w AbsoluteArmyTrig
    lda.b armySine
    sta.b armyFactor
    lda.b armyRadius
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.b armyProductHigh
    sta.b armyScreenX
    stz.b $9D
    rep #$20
    lda.b armyAngle
    cmp.w #$0100
    bcs ProjectArmyScrollAt26
    lda.b armyCenterX
    sec
    sbc.b armyScreenX
    sta.b armyScreenX
    bra ProjectArmyScrollAt2D
ProjectArmyScrollAt26:
    lda.b armyCenterX
    clc
    adc.b armyScreenX
    sta.b armyScreenX
ProjectArmyScrollAt2D:
    sep #$20
    lda.b armyCosine
    sta.b armyFactor
    lda.b armyRadius
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.b armyProductHigh
    sta.b armyScreenY
    stz.b $9F
    rep #$20
    lda.b armyAngle
    cmp.w #$0080
    bcc ProjectArmyScrollAt55
    cmp.w #$0180
    bcs ProjectArmyScrollAt55
    lda.b armyCenterY
    clc
    adc.b armyScreenY
    bra ProjectArmyScrollAt5A
ProjectArmyScrollAt55:
    lda.b armyCenterY
    sec
    sbc.b armyScreenY
ProjectArmyScrollAt5A:
    sta.b armyScreenY
    sep #$20
    rts
ProjectArmyScrollEnd:
.ENDS

; Fill 224 closed spans then project a quadrant twice
; per step. Mirror around the center and extend each edge
; over five lines. Preserve the incoming angle.
.BANK 3 SLOT 0
.ORG $2770
.SECTION "BuildArmyWindow" FORCE
BuildArmyWindow:
    ldx.b armyAngle
    phx
    rep #$20
    lda.w #$7F80
    ldx.w #$0000
BuildArmyWindowLoop0B:
    sta.w wCaptionEdges,x
    sta.w $B991,x
    sta.w $B9C9,x
    sta.w $BA01,x
    sta.w $BA39,x
    sta.w $BA71,x
    sta.w $BAA9,x
    sta.w $BAE1,x
    inx
    inx
    cpx.w #$0038
    bcc BuildArmyWindowLoop0B
    stz.b armyAngle
    sep #$20
DrawArmyWindowArc:
    jsr.w AbsoluteArmyTrig
    lda.b armySine
    sta.b armyFactor
    lda.b armyRadius
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.b armyAspect
    bit.b #$01
    beq BuildArmyWindowAt44
    lsr.b armyProductHigh
BuildArmyWindowAt44:
    lda.b armyProductHigh
    sta.b $2C
    stz.b $2D
    rep #$20
    lda.b armyCenterX
    clc
    adc.b $2C
    sec
    sbc.w #$0100
    bcc BuildArmyWindowAt61
    cmp.w #$0100
    bcc BuildArmyWindowAt64
    lda.w #$00FF
    bra BuildArmyWindowAt64
BuildArmyWindowAt61:
    lda.w #$0000
BuildArmyWindowAt64:
    sta.b $2F
    lda.b armyCenterX
    sec
    sbc.b $2C
    sec
    sbc.w #$0100
    bcc BuildArmyWindowAt7B
    cmp.w #$0100
    bcc BuildArmyWindowAt7E
    lda.w #$00FF
    bra BuildArmyWindowAt7E
BuildArmyWindowAt7B:
    lda.w #$0000
BuildArmyWindowAt7E:
    sep #$20
    sta.b $2E
    lda.b armyCosine
    sta.b armyFactor
    lda.b armyRadius
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.b armyAspect
    bit.b #$02
    beq BuildArmyWindowAt95
    lsr.b armyProductHigh
BuildArmyWindowAt95:
    lda.b armyProductHigh
    sta.b $2C
    stz.b $2D
    rep #$20
    lda.b armyCenterY
    sec
    sbc.b $2C
    sec
    sbc.w #$0100
    bcc BuildArmyWindowAtC0
    cmp.w #$00E0
    bcs BuildArmyWindowAtC0
    asl a
    tax
    lda.b $2E
    sta.w wCaptionEdges,x
    sta.w $B95B,x
    sta.w $B95D,x
    sta.w $B95F,x
    sta.w $B961,x
BuildArmyWindowAtC0:
    lda.b armyCenterY
    clc
    adc.b $2C
    sec
    sbc.w #$0100
    bcc BuildArmyWindowAtE3
    cmp.w #$00E0
    bcs BuildArmyWindowAtE3
    asl a
    tax
    lda.b $2E
    sta.w wCaptionEdges,x
    sta.w $B95B,x
    sta.w $B95D,x
    sta.w $B95F,x
    sta.w $B961,x
BuildArmyWindowAtE3:
    sep #$20
    ldx.b armyAngle
    inx
    inx
    stx.b armyAngle
    cpx.w #$0081
    bcs BuildArmyWindowAtF3
    jmp.w DrawArmyWindowArc
BuildArmyWindowAtF3:
    plx
    stx.b armyAngle
    rts
BuildArmyWindowEnd:
.ENDS

; Draw the second aperture. Leave the advanced angle in 96.
.BANK 3 SLOT 0
.ORG $2867
.SECTION "BuildOtherArmyWindow" FORCE
BuildOtherArmyWindow:
    rep #$20
    lda.w #$7F80
    ldx.w #$0000
BuildOtherArmyWindowLoop08:
    sta.w wCaptionOtherEdges,x
    sta.w $BB91,x
    sta.w $BBC9,x
    sta.w $BC01,x
    sta.w $BC39,x
    sta.w $BC71,x
    sta.w $BCA9,x
    sta.w $BCE1,x
    inx
    inx
    cpx.w #$0038
    bcc BuildOtherArmyWindowLoop08
    stz.b armyAngle
    sep #$20
DrawOtherArmyArc:
    jsr.w AbsoluteArmyTrig
    lda.b armySine
    sta.b armyFactor
    lda.b armyRadius
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.b armyAspect
    bit.b #$01
    beq BuildOtherArmyWindowAt41
    lsr.b armyProductHigh
BuildOtherArmyWindowAt41:
    lda.b armyProductHigh
    sta.b $2C
    stz.b $2D
    rep #$20
    lda.b armyCenterX
    clc
    adc.b $2C
    sec
    sbc.w #$0100
    bcc BuildOtherArmyWindowAt5E
    cmp.w #$0100
    bcc BuildOtherArmyWindowAt61
    lda.w #$00FF
    bra BuildOtherArmyWindowAt61
BuildOtherArmyWindowAt5E:
    lda.w #$0000
BuildOtherArmyWindowAt61:
    sta.b $2F
    lda.b armyCenterX
    sec
    sbc.b $2C
    sec
    sbc.w #$0100
    bcc BuildOtherArmyWindowAt78
    cmp.w #$0100
    bcc BuildOtherArmyWindowAt7B
    lda.w #$00FF
    bra BuildOtherArmyWindowAt7B
BuildOtherArmyWindowAt78:
    lda.w #$0000
BuildOtherArmyWindowAt7B:
    sep #$20
    sta.b $2E
    lda.b armyCosine
    sta.b armyFactor
    lda.b armyRadius
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.b armyAspect
    bit.b #$02
    beq BuildOtherArmyWindowAt92
    lsr.b armyProductHigh
BuildOtherArmyWindowAt92:
    lda.b armyProductHigh
    sta.b $2C
    stz.b $2D
    rep #$20
    lda.b armyCenterY
    sec
    sbc.b $2C
    sec
    sbc.w #$0100
    bcc BuildOtherArmyWindowAtBD
    cmp.w #$00E0
    bcs BuildOtherArmyWindowAtBD
    asl a
    tax
    lda.b $2E
    sta.w wCaptionOtherEdges,x
    sta.w $BB5B,x
    sta.w $BB5D,x
    sta.w $BB5F,x
    sta.w $BB61,x
BuildOtherArmyWindowAtBD:
    lda.b armyCenterY
    clc
    adc.b $2C
    sec
    sbc.w #$0100
    bcc BuildOtherArmyWindowAtE0
    cmp.w #$00E0
    bcs BuildOtherArmyWindowAtE0
    asl a
    tax
    lda.b $2E
    sta.w wCaptionOtherEdges,x
    sta.w $BB5B,x
    sta.w $BB5D,x
    sta.w $BB5F,x
    sta.w $BB61,x
BuildOtherArmyWindowAtE0:
    sep #$20
    ldx.b armyAngle
    inx
    inx
    stx.b armyAngle
    cpx.w #$0081
    bcs BuildOtherArmyWindowAtF0
    jmp.w DrawOtherArmyArc
BuildOtherArmyWindowAtF0:
    rts
BuildOtherArmyWindowEnd:
.ENDS

; Fill the first table with 80,7F, a closed interval.
.BANK 3 SLOT 0
.ORG $2958
.SECTION "CloseArmyWindow" FORCE
CloseArmyWindow:
    rep #$20
    lda.w #$7F80
    ldx.w #$0000
CloseArmyWindowLoop08:
    sta.w wCaptionEdges,x
    sta.w $B991,x
    sta.w $B9C9,x
    sta.w $BA01,x
    sta.w $BA39,x
    sta.w $BA71,x
    sta.w $BAA9,x
    sta.w $BAE1,x
    inx
    inx
    cpx.w #$0038
    bcc CloseArmyWindowLoop08
    sep #$20
    rts
CloseArmyWindowEnd:
.ENDS

; Fold a 512-step angle into the first quadrant and
; restore signs independently for sine and cosine.
.BANK 3 SLOT 0
.ORG $2984
.SECTION "SignedArmyTrig" FORCE
SignedArmyTrig:
    phx
    rep #$20
    lda.b armyAngle
    cmp.w #$0101
    bcc SignedArmyTrigAt60
    cmp.w #$0180
    bcc SignedArmyTrigAt35
    sta.b armySine
    lda.w #$0200
    sec
    sbc.b armySine
    asl a
    tax
    lda.l $FAB5EF,x
    sep #$20
    sta.b armySine
    lda.b #$00
    sec
    sbc.b armySine
    sta.b armySine
    lda.b #$FF
    sta.b $93
    xba
    sta.b armyCosine
    stz.b $95
    bra SignedArmyTrigAt9A
    rep #$20
SignedArmyTrigAt35:
    sec
    sbc.w #$0100
    asl a
    tax
    lda.l $FAB5EF,x
    sep #$20
    sta.b armySine
    lda.b #$00
    sec
    sbc.b armySine
    sta.b armySine
    lda.b #$FF
    sta.b $93
    xba
    sta.b armyCosine
    lda.b #$00
    sec
    sbc.b armyCosine
    sta.b armyCosine
    lda.b #$FF
    sta.b $95
    bra SignedArmyTrigAt9A
    rep #$20
SignedArmyTrigAt60:
    cmp.w #$0081
    bcc SignedArmyTrigAt89
    sta.b armySine
    lda.w #$0100
    sec
    sbc.b armySine
    asl a
    tax
    lda.l $FAB5EF,x
    sep #$20
    sta.b armySine
    stz.b $93
    xba
    sta.b armyCosine
    lda.b #$00
    sec
    sbc.b armyCosine
    sta.b armyCosine
    lda.b #$FF
    sta.b $95
    bra SignedArmyTrigAt9A
SignedArmyTrigAt89:
    asl a
    tax
    lda.l $FAB5EF,x
    sep #$20
    sta.b armySine
    stz.b $93
    xba
    sta.b armyCosine
    stz.b $95
SignedArmyTrigAt9A:
    plx
    rts
SignedArmyTrigEnd:
.ENDS

; Same FA:B5EF quarter-wave lookup with no sign changes.
.BANK 3 SLOT 0
.ORG $2A20
.SECTION "AbsoluteArmyTrig" FORCE
AbsoluteArmyTrig:
    phx
    rep #$20
    lda.b armyAngle
    cmp.w #$0101
    bcc AbsoluteArmyTrigAt23
    cmp.w #$0180
    bcc AbsoluteArmyTrigAt1B
    sta.b armySine
    lda.w #$0200
    sec
    sbc.b armySine
    bra ReadArmyQuarterWave
    rep #$20
AbsoluteArmyTrigAt1B:
    sec
    sbc.w #$0100
    bra ReadArmyQuarterWave
    rep #$20
AbsoluteArmyTrigAt23:
    cmp.w #$0081
    bcc ReadArmyQuarterWave
    sta.b armySine
    lda.w #$0100
    sec
    sbc.b armySine
ReadArmyQuarterWave:
    asl a
    tax
    lda.l $FAB5EF,x
    sep #$20
    sta.b armySine
    stz.b $93
    xba
    sta.b armyCosine
    stz.b $95
    plx
    rts
AbsoluteArmyTrigEnd:
.ENDS
