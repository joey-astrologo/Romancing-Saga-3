; Compare low coordinates against the destination. Set facing and quadrant
; and arrange the unsigned differences for the ratio lookup.
.BANK 1 SLOT 0
.ORG $8A7F
.SECTION "AimTrackFromPivot" FORCE
AimTrackFromPivot:
    lda.w wC1TrackPivotX,y
    cmp.w $0D79
    bcs AimTrackFromPivotAt4E
    lda.w wC1TrackAttrs,y
    ora.b #$40
    sta.w wC1TrackAttrs,y
    lda.w wC1TrackPivotY,y
    cmp.w $0D7A
    bcc AimTrackFromPivotAt33
    lda.b #$00
    sta.w wC1Quadrant,y
    lda.w $0D79
    sec
    sbc.w wC1TrackPivotX,y
    sta.w $0D64
    lda.w wC1TrackPivotY,y
    sec
    sbc.w $0D7A
    sta.w $0D65
    bra FindTrackAngle
AimTrackFromPivotAt33:
    lda.b #$01
    sta.w wC1Quadrant,y
    lda.w $0D79
    sec
    sbc.w wC1TrackPivotX,y
    sta.w $0D65
    lda.w $0D7A
    sec
    sbc.w wC1TrackPivotY,y
    sta.w $0D64
    bra FindTrackAngle
AimTrackFromPivotAt4E:
    lda.w wC1TrackAttrs,y
    and.b #$BF
    sta.w wC1TrackAttrs,y
    lda.w wC1TrackPivotY,y
    cmp.w $0D7A
    bcs AimTrackFromPivotAt79
    lda.b #$02
    sta.w wC1Quadrant,y
    lda.w wC1TrackPivotX,y
    sec
    sbc.w $0D79
    sta.w $0D64
    lda.w $0D7A
    sec
    sbc.w wC1TrackPivotY,y
    sta.w $0D65
    bra FindTrackAngle
AimTrackFromPivotAt79:
    lda.b #$03
    sta.w wC1Quadrant,y
    lda.w wC1TrackPivotX,y
    sec
    sbc.w $0D79
    sta.w $0D65
    lda.w wC1TrackPivotY,y
    sec
    sbc.w $0D7A
    sta.w $0D64
AimTrackFromPivotEnd:
.ENDS

; Divide the first difference shifted by eight by the other. Count E6:BF40
; word thresholds up to the even quotient to set angle within the quadrant.
.BANK 1 SLOT 0
.ORG $8B11
.SECTION "FindTrackAngle" FORCE
FindTrackAngle:
    lda.b #$00
    sta.l WRDIVL
    lda.w $0D64
    sta.l WRDIVH
    lda.w $0D65
    sta.l WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    lda.w #$FFFF
    sta.w $0D66
    lda.l $004214
    and.w #$FFFE
    ldx.w #$FFFE
FindTrackAngleLoop2E:
    inc.w $0D66
    inx
    inx
    cmp.l $E6BF40,x
    bcs FindTrackAngleLoop2E
    sep #$20
    lda.w $0D66
    sta.w wC1TrackSigns,y
    rts
FindTrackAngleEnd:
.ENDS

; Set horizontal flip in quadrants zero and one after applying position.
.BANK 1 SLOT 0
.ORG $8B53
.SECTION "OrbitAndFace" FORCE
OrbitAndFace:
    lda.w $0D65
    and.b #$03
    dec a
    beq OrbitAndFaceAt1D
    dec a
    beq OrbitAndFaceAt2C
    dec a
    beq OrbitAndFaceAt3B
    jsr.w SampleOrbit
    jsr.w OrbitUpperRight
    lda.w wC1TrackAttrs,y
    ora.b #$40
    sta.w wC1TrackAttrs,y
    rts
OrbitAndFaceAt1D:
    jsr.w SampleSwappedOrbit
    jsr.w OrbitLowerRight
    lda.w wC1TrackAttrs,y
    ora.b #$40
    sta.w wC1TrackAttrs,y
    rts
OrbitAndFaceAt2C:
    jsr.w SampleOrbit
    jsr.w OrbitLowerLeft
    lda.w wC1TrackAttrs,y
    and.b #$BF
    sta.w wC1TrackAttrs,y
    rts
OrbitAndFaceAt3B:
    jsr.w SampleSwappedOrbit
    jsr.w OrbitUpperLeft
    lda.w wC1TrackAttrs,y
    and.b #$BF
    sta.w wC1TrackAttrs,y
    rts
OrbitAndFaceEnd:
.ENDS

; Select axis order and signs by the two high angle bits.
.BANK 1 SLOT 0
.ORG $8B9D
.SECTION "CalculateOrbit" FORCE
CalculateOrbit:
    lda.w $0D65
    and.b #$03
    dec a
    beq SwapOrbitLowerRight
    dec a
    beq SampleOrbitLowerLeft
    dec a
    beq SwapOrbitUpperLeft
    jsr.w SampleOrbit
CalculateOrbitEnd:
.ENDS

; Add horizontal distance and subtract vertical from the pivot.
.BANK 1 SLOT 0
.ORG $8BAE
.SECTION "OrbitUpperRight" FORCE
OrbitUpperRight:
    rep #$20
    lda.w wC1OrbitY
    sec
    sbc.w $0D6A
    sta.w $0D6A
    lda.w wC1OrbitX
    clc
    adc.w $0D68
    sta.w $0D68
    sep #$20
    rts
OrbitUpperRightEnd:
.ENDS

; Use exchanged quarter-wave components.
.BANK 1 SLOT 0
.ORG $8BC7
.SECTION "SwapOrbitLowerRight" FORCE
SwapOrbitLowerRight:
    jsr.w SampleSwappedOrbit
SwapOrbitLowerRightEnd:
.ENDS

; Add both distances.
.BANK 1 SLOT 0
.ORG $8BCA
.SECTION "OrbitLowerRight" FORCE
OrbitLowerRight:
    rep #$20
    lda.w wC1OrbitY
    clc
    adc.w $0D6A
    sta.w $0D6A
    lda.w wC1OrbitX
    clc
    adc.w $0D68
    sta.w $0D68
    sep #$20
    rts
OrbitLowerRightEnd:
.ENDS

; Use regular quarter-wave components.
.BANK 1 SLOT 0
.ORG $8BE3
.SECTION "SampleOrbitLowerLeft" FORCE
SampleOrbitLowerLeft:
    jsr.w SampleOrbit
SampleOrbitLowerLeftEnd:
.ENDS

; Subtract horizontal distance and add vertical.
.BANK 1 SLOT 0
.ORG $8BE6
.SECTION "OrbitLowerLeft" FORCE
OrbitLowerLeft:
    rep #$20
    lda.w wC1OrbitY
    clc
    adc.w $0D6A
    sta.w $0D6A
    lda.w wC1OrbitX
    sec
    sbc.w $0D68
    sta.w $0D68
    sep #$20
    rts
OrbitLowerLeftEnd:
.ENDS

; Use exchanged quarter-wave components.
.BANK 1 SLOT 0
.ORG $8BFF
.SECTION "SwapOrbitUpperLeft" FORCE
SwapOrbitUpperLeft:
    jsr.w SampleSwappedOrbit
SwapOrbitUpperLeftEnd:
.ENDS

; Subtract both distances.
.BANK 1 SLOT 0
.ORG $8C02
.SECTION "OrbitUpperLeft" FORCE
OrbitUpperLeft:
    rep #$20
    lda.w wC1OrbitY
    sec
    sbc.w $0D6A
    sta.w $0D6A
    lda.w wC1OrbitX
    sec
    sbc.w $0D68
    sta.w $0D68
    sep #$20
    rts
OrbitUpperLeftEnd:
.ENDS

; Scale E6:BC40 and BD40 by radius using 8-bit indices and high product bytes.
.BANK 1 SLOT 0
.ORG $8C1B
.SECTION "SampleOrbit" FORCE
SampleOrbit:
    phy
    phx
    sep #$10
    ldx.w $0D64
    lda.l $E6BC40,x
    sta.l WRMPYA
    lda.w $0D66
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D68
    stz.w $0D69
    lda.l $E6BD40,x
    sta.l WRMPYA
    lda.w $0D66
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D6A
    stz.w $0D6B
    rep #$10
    plx
    ply
    rts
SampleOrbitEnd:
.ENDS

; Exchange the horizontal and vertical destinations.
.BANK 1 SLOT 0
.ORG $8C61
.SECTION "SampleSwappedOrbit" FORCE
SampleSwappedOrbit:
    phy
    phx
    sep #$10
    ldx.w $0D64
    lda.l $E6BC40,x
    sta.l WRMPYA
    lda.w $0D66
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D6A
    stz.w $0D6B
    lda.l $E6BD40,x
    sta.l WRMPYA
    lda.w $0D66
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D68
    stz.w $0D69
    rep #$10
    plx
    ply
    rts
SampleSwappedOrbitEnd:
.ENDS

; Combine the four rotated products with quadrant-dependent signs.
.BANK 1 SLOT 0
.ORG $8CA7
.SECTION "RotateEllipse" FORCE
RotateEllipse:
    jsr.w SampleEllipse
    lda.w $0D65
    and.b #$03
    dec a
    beq RotateEllipseAt32
    dec a
    beq RotateEllipseAt53
    dec a
    beq RotateEllipseAt74
    rep #$20
    lda.w wC1OrbitY
    sec
    sbc.w $0D70
    clc
    adc.w $0D72
    sta.w $0D6A
    lda.w wC1OrbitX
    clc
    adc.w $0D6E
    clc
    adc.w $0D74
    sta.w $0D68
    sep #$20
    rts
RotateEllipseAt32:
    rep #$20
    lda.w wC1OrbitY
    clc
    adc.w $0D70
    clc
    adc.w $0D72
    sta.w $0D6A
    lda.w wC1OrbitX
    clc
    adc.w $0D6E
    sec
    sbc.w $0D74
    sta.w $0D68
    sep #$20
    rts
RotateEllipseAt53:
    rep #$20
    lda.w wC1OrbitY
    clc
    adc.w $0D70
    sec
    sbc.w $0D72
    sta.w $0D6A
    lda.w wC1OrbitX
    sec
    sbc.w $0D6E
    sec
    sbc.w $0D74
    sta.w $0D68
    sep #$20
    rts
RotateEllipseAt74:
    rep #$20
    lda.w wC1OrbitY
    sec
    sbc.w $0D70
    sec
    sbc.w $0D72
    sta.w $0D6A
    lda.w wC1OrbitX
    sec
    sbc.w $0D6E
    clc
    adc.w $0D74
    sta.w $0D68
    sep #$20
    rts
RotateEllipseEnd:
.ENDS

; Select quarter waves, apply separate scales, then split by secondary phase.
.BANK 1 SLOT 0
.ORG $8D3C
.SECTION "SampleEllipse" FORCE
SampleEllipse:
    lda.w $0D65
    bit.b #$01
    bne SampleEllipseAt0C
    jsr.w SampleOrbit
    bra SampleEllipseAt0F
SampleEllipseAt0C:
    jsr.w SampleSwappedOrbit
SampleEllipseAt0F:
    jsr.w ScaleOrbitAxes
    lda.w wC1OrbitPhase
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    stz.w $0D6F
    stz.w $0D71
    stz.w $0D73
    stz.w $0D75
    lda.w $1066
    and.b #$03
    dec a
    bne SampleEllipseAt34
    jmp.w MultiplyOddPhase
SampleEllipseAt34:
    dec a
    bne SampleEllipseAt3A
    jmp.w ReverseEllipsePhase
SampleEllipseAt3A:
    dec a
    bne SampleEllipseAt40
    jmp.w ReverseOddEllipsePhase
SampleEllipseAt40:
    bra MultiplyEvenPhase
SampleEllipseEnd:
.ENDS

; Advance by half a turn before the even phase products.
.BANK 1 SLOT 0
.ORG $8D7E
.SECTION "ReverseEllipsePhase" FORCE
ReverseEllipsePhase:
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0200
    sta.w $0D64
    sep #$20
ReverseEllipsePhaseEnd:
.ENDS

; Obtain components in 0D6E,70,72,74 from the high bytes of four products.
.BANK 1 SLOT 0
.ORG $8D8C
.SECTION "MultiplyEvenPhase" FORCE
MultiplyEvenPhase:
    lda.l $E6BD40,x
    sta.l WRMPYA
    lda.w $0D68
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D6E
    lda.w $0D6A
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D70
    lda.l $E6BC40,x
    sta.l WRMPYA
    lda.w $0D68
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D72
    lda.w $0D6A
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D74
    rts
MultiplyEvenPhaseEnd:
.ENDS

; Advance by half a turn before the odd phase products.
.BANK 1 SLOT 0
.ORG $8DE5
.SECTION "ReverseOddEllipsePhase" FORCE
ReverseOddEllipsePhase:
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0200
    sta.w $0D64
    sep #$20
ReverseOddEllipsePhaseEnd:
.ENDS

; Exchange wave tables and negate the middle two components and primary angle.
.BANK 1 SLOT 0
.ORG $8DF3
.SECTION "MultiplyOddPhase" FORCE
MultiplyOddPhase:
    lda.l $E6BC40,x
    sta.l WRMPYA
    lda.w $0D68
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D6E
    lda.w $0D6A
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D70
    lda.l $E6BD40,x
    sta.l WRMPYA
    lda.w $0D68
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D72
    lda.w $0D6A
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D74
    rep #$20
    lda.w #$0000
    sec
    sbc.w $0D70
    sta.w $0D70
    lda.w #$0000
    sec
    sbc.w $0D72
    sta.w $0D72
    lda.w #$0000
    sec
    sbc.w $0D64
    sta.w $0D64
    sep #$20
    rts
MultiplyOddPhaseEnd:
.ENDS

; Apply the two scale factors before adding signed offsets.
.BANK 1 SLOT 0
.ORG $8E6E
.SECTION "CalculateEllipse" FORCE
CalculateEllipse:
    lda.w $0D65
    and.b #$03
    dec a
    beq CalculateEllipseAt17
    dec a
    beq CalculateEllipseAt20
    dec a
    beq CalculateEllipseAt29
    jsr.w SampleOrbit
    jsr.w ScaleOrbitAxes
    jmp.w OrbitUpperRight
CalculateEllipseAt17:
    jsr.w SampleSwappedOrbit
    jsr.w ScaleOrbitAxes
    jmp.w OrbitLowerRight
CalculateEllipseAt20:
    jsr.w SampleOrbit
    jsr.w ScaleOrbitAxes
    jmp.w OrbitLowerLeft
CalculateEllipseAt29:
    jsr.w SampleSwappedOrbit
    jsr.w ScaleOrbitAxes
    jmp.w OrbitUpperLeft
CalculateEllipseEnd:
.ENDS

; Scale X by (upper nibble+1)/16 and Y by (lower nibble+1)/16.
.BANK 1 SLOT 0
.ORG $8EA0
.SECTION "ScaleOrbitAxes" FORCE
ScaleOrbitAxes:
    lda.w $0D6C
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    sta.l WRMPYA
    lda.w $0D68
    sta.l WRMPYB
    nop
    nop
    nop
    rep #$20
    lda.l RDMPYL
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w $0D68
    sep #$20
    lda.w $0D6C
    and.b #$0F
    inc a
    sta.l WRMPYA
    lda.w $0D6A
    sta.l WRMPYB
    nop
    nop
    nop
    rep #$20
    lda.l RDMPYL
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w $0D6A
    sep #$20
    rts
ScaleOrbitAxesEnd:
.ENDS

; Work toward the sixteen colors at 0A40 by one step per channel.
.BANK 1 SLOT 0
.ORG $8EE9
.SECTION "ApproachPalette" FORCE
ApproachPalette:
    jsr.w ResolveEffectPalette
    phy
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    ldy.w #$0A40
    lda.b #$10
    sta.w $0D64
ApproachPaletteLoop19:
    jsr.w ApproachColor
    inx
    inx
    iny
    iny
    dec.w $0D64
    bne ApproachPaletteLoop19
    ply
    rts
ApproachPaletteEnd:
.ENDS

; Compare and change each BGR555 component separately. Preserve unrelated bits.
.BANK 1 SLOT 0
.ORG $8F10
.SECTION "ApproachColor" FORCE
ApproachColor:
    lda.l wC1WorkingColors,x
    and.b #$1F
    sta.w $0D65
    lda.w $0000,y
    and.b #$1F
    cmp.w $0D65
    beq ApproachColorAt2B
    bcc ApproachColorAt1B
    inc.w $0D65
    inc.w $0D65
ApproachColorAt1B:
    dec.w $0D65
    lda.l wC1WorkingColors,x
    and.b #$E0
    ora.w $0D65
    sta.l wC1WorkingColors,x
ApproachColorAt2B:
    rep #$20
    lda.l wC1WorkingColors,x
    and.w #$03E0
    sta.w $0D66
    lda.w $0000,y
    and.w #$03E0
    cmp.w $0D66
    beq ApproachColorAt75
    bcc ApproachColorAt56
    lda.w $0D66
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    inc a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D66
ApproachColorAt56:
    lda.w $0D66
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    dec a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D66
    lda.l wC1WorkingColors,x
    and.w #$FC1F
    ora.w $0D66
    sta.l wC1WorkingColors,x
ApproachColorAt75:
    sep #$20
    lda.l $7ECA01,x
    lsr a
    lsr a
    sta.w $0D65
    lda.w $0001,y
    lsr a
    lsr a
    cmp.w $0D65
    beq ApproachColorAtA8
    bcc ApproachColorAt92
    inc.w $0D65
    inc.w $0D65
ApproachColorAt92:
    lda.w $0D65
    dec a
    asl a
    asl a
    sta.w $0D65
    lda.l $7ECA01,x
    and.b #$03
    ora.w $0D65
    sta.l $7ECA01,x
ApproachColorAtA8:
    rts
ApproachColorEnd:
.ENDS

; For a negative selector use 8 plus the palette ID indexed by its low two bits.
.BANK 1 SLOT 0
.ORG $8FB9
.SECTION "ResolveEffectPalette" FORCE
ResolveEffectPalette:
    bit.b #$80
    bne ResolveEffectPaletteAt05
    rts
ResolveEffectPaletteAt05:
    phx
    rep #$20
    and.w #$0003
    tax
    sep #$20
    lda.w wC1PaletteSlots,x
    clc
    adc.b #$08
    plx
    rts
ResolveEffectPaletteEnd:
.ENDS

; Compare the first two IDs and insert into an empty slot or replace slot three.
.BANK 1 SLOT 0
.ORG $8FCF
.SECTION "RecordEnemyPalette" FORCE
RecordEnemyPalette:
    lda.w wC1PaletteSlots
    cmp.w wC1EnemyPalette,y
    beq RecordEnemyPaletteAt2C
    cmp.b #$00
    bne RecordEnemyPaletteAt13
    lda.w wC1EnemyPalette,y
    sta.w wC1PaletteSlots
    rts
RecordEnemyPaletteAt13:
    lda.w $11BB
    cmp.w wC1EnemyPalette,y
    beq RecordEnemyPaletteAt2C
    cmp.b #$00
    bne RecordEnemyPaletteAt26
    lda.w wC1EnemyPalette,y
    sta.w $11BB
    rts
RecordEnemyPaletteAt26:
    lda.w wC1EnemyPalette,y
    sta.w $11BC
RecordEnemyPaletteAt2C:
    rts
RecordEnemyPaletteEnd:
.ENDS

; Shift the selection mask through eight backgrounds, five party and three enemy
; palettes. The separate 104F bit 0 also rotates the blend target.
.BANK 1 SLOT 0
.ORG $8FFC
.SECTION "RotateSelectedColors" FORCE
RotateSelectedColors:
    rep #$20
    phx
    ldx.w #$0000
    lda.w wC1EffectFlags
RotateSelectedColorsLoop09:
    pha
    bit.w #$0001
    beq RotateSelectedColorsAt12
    jsr.w RotatePaletteColors
RotateSelectedColorsAt12:
    txa
    clc
    adc.w #$0020
    tax
    pla
    lsr a
    cpx.w #$0100
    bne RotateSelectedColorsLoop09
RotateSelectedColorsLoop1F:
    pha
    bit.w #$0001
    beq RotateSelectedColorsAt28
    jsr.w RotatePartyColors
RotateSelectedColorsAt28:
    txa
    clc
    adc.w #$0020
    tax
    pla
    lsr a
    cpx.w #$01A0
    bne RotateSelectedColorsLoop1F
RotateSelectedColorsLoop35:
    pha
    bit.w #$0001
    beq RotateSelectedColorsAt3E
    jsr.w RotatePaletteColors
RotateSelectedColorsAt3E:
    txa
    clc
    adc.w #$0020
    tax
    pla
    lsr a
    cpx.w #$0200
    bne RotateSelectedColorsLoop35
    plx
    lda.w $104F
    bit.w #$0001
    bne RotateBlendColors
    sep #$20
    rts
RotateSelectedColorsEnd:
.ENDS

; A16. Rotate words 1..15 in the target palette, preserving word zero.
.BANK 1 SLOT 0
.ORG $9053
.SECTION "RotateBlendColors" FORCE
RotateBlendColors:
    lda.w $0A42
    pha
    lda.w $0A44
    sta.w $0A42
    lda.w $0A46
    sta.w $0A44
    lda.w $0A48
    sta.w $0A46
    lda.w $0A4A
    sta.w $0A48
    lda.w $0A4C
    sta.w $0A4A
    lda.w $0A4E
    sta.w $0A4C
    lda.w $0A50
    sta.w $0A4E
    lda.w $0A52
    sta.w $0A50
    lda.w $0A54
    sta.w $0A52
    lda.w $0A56
    sta.w $0A54
    lda.w $0A58
    sta.w $0A56
    lda.w $0A5A
    sta.w $0A58
    lda.w $0A5C
    sta.w $0A5A
    lda.w $0A5E
    sta.w $0A5C
    pla
    sta.w $0A5E
    sep #$20
    rts
RotateBlendColorsEnd:
.ENDS

; A16. Rotate the fifteen nonzero slots for background and enemy palettes.
.BANK 1 SLOT 0
.ORG $90B2
.SECTION "RotatePaletteColors" FORCE
RotatePaletteColors:
    lda.w $CA02,x
    pha
    lda.w $CA04,x
    sta.w $CA02,x
    lda.w $CA06,x
    sta.w $CA04,x
    lda.w $CA08,x
    sta.w $CA06,x
    lda.w $CA0A,x
    sta.w $CA08,x
    lda.w $CA0C,x
    sta.w $CA0A,x
    lda.w $CA0E,x
    sta.w $CA0C,x
    lda.w $CA10,x
    sta.w $CA0E,x
    lda.w $CA12,x
    sta.w $CA10,x
    lda.w $CA14,x
    sta.w $CA12,x
    lda.w $CA16,x
    sta.w $CA14,x
    lda.w $CA18,x
    sta.w $CA16,x
    lda.w $CA1A,x
    sta.w $CA18,x
    lda.w $CA1C,x
    sta.w $CA1A,x
    lda.w $CA1E,x
    sta.w $CA1C,x
    pla
    sta.w $CA1E,x
    rts
RotatePaletteColorsEnd:
.ENDS

; A16. Party slots preserve the first four colors, rotating the last twelve.
.BANK 1 SLOT 0
.ORG $910F
.SECTION "RotatePartyColors" FORCE
RotatePartyColors:
    lda.w $CA08,x
    pha
    lda.w $CA0A,x
    sta.w $CA08,x
    lda.w $CA0C,x
    sta.w $CA0A,x
    lda.w $CA0E,x
    sta.w $CA0C,x
    lda.w $CA10,x
    sta.w $CA0E,x
    lda.w $CA12,x
    sta.w $CA10,x
    lda.w $CA14,x
    sta.w $CA12,x
    lda.w $CA16,x
    sta.w $CA14,x
    lda.w $CA18,x
    sta.w $CA16,x
    lda.w $CA1A,x
    sta.w $CA18,x
    lda.w $CA1C,x
    sta.w $CA1A,x
    lda.w $CA1E,x
    sta.w $CA1C,x
    pla
    sta.w $CA1E,x
    rts
RotatePartyColorsEnd:
.ENDS
