; Action 17/5E. Lower brightness and raise fixed color.
; Expand 128 tiles and schedule separate 1000-byte uploads
; with the palettes and two more FF tile sources.
.BANK 63 SLOT 0
.ORG $7C8A
.SECTION "StartFieldDescent" FORCE
StartFieldDescent:
    lda.b #$0F
StartFieldDescentLoop02:
    pha
    jsl.l WaitForVBlank
    pla
    pha
    sta.b dpDisplayControl
    pla
    dec a
    cmp.b #$01
    bne StartFieldDescentLoop02
    lda.b #$00
    sta.l TM
    lda.b #$3F
    sta.l CGADSUB
    lda.b #$0F
    sta.b dpDisplayControl
    lda.b #$00
StartFieldDescentLoop23:
    pha
    jsl.l WaitForVBlank
    pla
    pha
    ora.b #$E0
    sta.l COLDATA
    pla
    inc a
    cmp.b #$20
    bne StartFieldDescentLoop23
    lda.b #$00
    sta.l TM
    lda.b #$3F
    sta.l CGADSUB
    lda.b #$FF
    sta.l COLDATA
    lda.b #$07
    sta.l BGMODE
    lda.b #$FF
    sta.b dpZoomBank
    rep #$20
    lda.w #$C8AB
    sta.b dpZoomSource
    sep #$20
    ldy.w #$0000
    ldx.w #$0001
    lda.b #$00
    sta.w $E29D
    lda.b #$80
    sta.b $8D
StartFieldDescentLoop6A:
    phy
    jsr.w ExpandZoomTile
    rep #$20
    pla
    clc
    adc.w #$0020
    tay
    sep #$20
    dec.b $8D
    bne StartFieldDescentLoop6A
    jsl.l WaitForVBlank
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.w #$0000
    sta.b $01,x
    lda.w #$5100
    sta.b $03,x
    lda.w #$1000
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    tax
    sep #$20
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$FF
    sta.b $05,x
    rep #$20
    lda.w #$0000
    sta.b $01,x
    lda.w #$D8CB
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    stx.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.w #$0800
    sta.b $01,x
    lda.w #$6100
    sta.b $03,x
    lda.w #$1000
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.w #$1000
    sta.b $01,x
    lda.w #$7100
    sta.b $03,x
    lda.w #$1000
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.w #$1800
    sta.b $01,x
    lda.w #$8100
    sta.b $03,x
    lda.w #$1000
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$FF
    sta.b $05,x
    rep #$20
    lda.w #$7800
    sta.b $01,x
    lda.w #$C8AB
    sta.b $03,x
    lda.w #$1000
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    tax
    sep #$20
    jsl.l WaitForVBlank
    ldx.b dpQueue0100Cursor
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$FF
    sta.b $05,x
    rep #$20
    lda.w #$0080
    sta.b $01,x
    lda.w #$D8CB
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    stx.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$FF
    sta.b $05,x
    rep #$20
    lda.w #$7000
    sta.b $01,x
    lda.w #$C52B
    sta.b $03,x
    lda.w #$1000
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    tax
    sep #$20
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$FF
    sta.b $05,x
    rep #$20
    lda.w #$00C0
    sta.b $01,x
    lda.w #$C88B
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    stx.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    stz.w wZoomBuffer
    stz.b $8D
    lda.b #$00
    sta.b $8E
    jsr.w ClearZoomQuadrant
    lda.b #$10
    sta.b $8E
    jsr.w ClearZoomQuadrant
    lda.b #$20
    sta.b $8E
    jsr.w ClearZoomQuadrant
    lda.b #$30
    sta.b $8E
    jsr.w ClearZoomQuadrant
    jsl.l WaitForVBlank
    lda.b #$00
    sta.l CGADD
    lda.b #$FF
    sta.l CGDATA
    sta.l CGDATA
    lda.b #$3F
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    lda.b #$88
    sta.w wScrollPositions
    lda.b #$FF
    sta.w $D940
    lda.b #$A0
    sta.w wScrollPrimaryY
    lda.b #$FF
    sta.w $D942
    jsl.l WaitForVBlank
    lda.b #$18
    sta.l M7X
    lda.b #$00
    sta.l M7X
    lda.b #$18
    sta.l M7Y
    lda.b #$00
    sta.l M7Y
    lda.b #$00
    sta.l M7A
    lda.b #$20
    sta.l M7A
    lda.b #$00
    sta.l M7B
    lda.b #$00
    sta.l M7B
    lda.b #$00
    sta.l M7C
    lda.b #$00
    sta.l M7C
    lda.b #$00
    sta.l M7D
    lda.b #$20
    sta.l M7D
    lda.b #$80
    sta.l M7SEL
    lda.b #$01
    sta.l TM
    lda.b #$00
    sta.b $9C
    lda.b #$08
    sta.b $9B
StartFieldDescentEnd:
.ENDS

; Change both centers in multiples of eight. Reduce
; scale to half plus a quarter, reset the stamp and repeat.
; After eight passes begin raising fixed color.
.BANK 63 SLOT 0
.ORG $7F30
.SECTION "PulseDescentOrigin" FORCE
PulseDescentOrigin:
    jsl.l WaitForVBlank
    lda.b #$01
    sta.b $90
    lda.b #$01
    sta.b $91
    lda.b #$01
    sta.b $0D
    stz.b $0C
    jsl.l RandomRangeLong
    jsr.w StampDescentTiles
    rep #$20
    lda.w #$2000
    sta.b $96
    sep #$20
    jsl.l WaitForVBlank
    lda.b #$06
    sta.b $0D
    stz.b $0C
    jsl.l RandomRangeLong
    rep #$20
    inc a
    and.w #$00FF
    asl a
    asl a
    asl a
    sep #$20
    sta.l M7X
    xba
    sta.l M7X
    xba
    clc
    adc.b #$78
    sta.w wScrollPositions
    lda.b #$06
    sta.b $0D
    stz.b $0C
    jsl.l RandomRangeLong
    rep #$20
    inc a
    and.w #$00FF
    asl a
    asl a
    asl a
    sep #$20
    sta.l M7Y
    xba
    sta.l M7Y
    xba
    clc
    adc.b #$80
    sta.w wScrollPrimaryY
PulseDescentOriginLoop70:
    sep #$20
    jsl.l WaitForVBlank
    lda.b $96
    sta.l M7A
    lda.b $97
    sta.l M7A
    lda.b $96
    sta.l M7D
    lda.b $97
    sta.l M7D
    lda.b $9C
    beq PulseDescentOriginAtA2
    inc.b $9C
    lda.b $9C
    lsr a
    lsr a
    ora.b #$E0
    sta.l COLDATA
    cmp.b #$FF
    beq FillDescentPattern
PulseDescentOriginAtA2:
    rep #$20
    lda.b $96
    lsr a
    lsr a
    sta.b $99
    lda.b $96
    lsr a
    clc
    adc.b $99
    sta.b $96
    bne PulseDescentOriginLoop70
    sep #$20
    lda.b #$01
    sta.b $90
    lda.b #$01
    sta.b $91
    lda.b #$02
    jsr.w StampDescentTiles
    dec.b $9B
    bne PulseDescentOriginAtCB
    lda.b #$01
    sta.b $9C
PulseDescentOriginAtCB:
    jmp.w PulseDescentOrigin
PulseDescentOriginEnd:
.ENDS

; Populate 32 rows with repeated eight-tile runs.
; Wait between the display and fixed color changes.
.BANK 63 SLOT 0
.ORG $7FFE
.SECTION "FillDescentPattern" FORCE
FillDescentPattern:
    lda.b #$20
    sta.b $90
    lda.b #$08
    sta.b $8D
    ldx.w #$0000
FillDescentPatternLoop0B:
    lda.b #$10
    sta.b $8F
FillDescentPatternLoop0F:
    lda.b #$08
    sta.b $8E
    lda.b $8D
FillDescentPatternLoop15:
    sta.w wZoomBuffer,x
    inc a
    inx
    dec.b $8E
    bne FillDescentPatternLoop15
    dec.b $8F
    bne FillDescentPatternLoop0F
    lda.b $8D
    clc
    adc.b #$10
    and.b #$7F
    sta.b $8D
    dec.b $90
    bne FillDescentPatternLoop0B
    stz.b $8D
    lda.b #$00
    sta.b $8E
    jsr.w ClearZoomQuadrant
    lda.b #$00
    sta.l DMAP0
    lda.b #$10
    sta.b $8E
    jsr.w ClearZoomQuadrant
    lda.b #$00
    sta.l DMAP0
    lda.b #$20
    sta.b $8E
    jsr.w ClearZoomQuadrant
    lda.b #$00
    sta.l DMAP0
    lda.b #$30
    sta.b $8E
    jsr.w ClearZoomQuadrant
    lda.b #$00
    sta.l DMAP0
    jsl.l WaitForVBlank
    lda.b #$00
    sta.l CGADD
    lda.l $FFD8CB
    sta.l CGDATA
    lda.l $FFD8CC
    sta.l CGDATA
    lda.b #$14
FillDescentPatternLoop81:
    pha
    jsl.l WaitForVBlank
    pla
    dec a
    bne FillDescentPatternLoop81
    jsr.w ClearLegendObjects
    jsl.l WaitForVBlank
    lda.b #$10
    sta.l TM
    jsl.l WaitForVBlank
    lda.b #$E0
    sta.l COLDATA
    lda.b #$78
FillDescentPatternLoopA3:
    pha
    jsl.l WaitForVBlank
    pla
    dec a
    bne FillDescentPatternLoopA3
    rep #$20
    lda.w #$0060
    sta.b dpLegendObjectX
    lda.w #$0050
    sta.b dpLegendObjectY
    lda.w #$0800
    sta.b dpLegendObjectFlags
    lda.w #$0000
    sep #$20
    jsr.w DrawLegendOverlay
    rep #$20
    lda.w #$0040
    sta.b dpLegendObjectX
    lda.w #$00E0
    sta.b dpLegendObjectY
    lda.w #$0008
    sta.b $AB
    sep #$20
    lda.b #$18
    sta.w wHorizonLight
FillDescentPatternLoopDD:
    rep #$20
    lda.b dpLegendObjectY
    cmp.w #$0100
    bcs BeginHorizonPass
    lda.b dpLegendObjectX
    cmp.w #$0110
    bcs BeginHorizonPass
    clc
    adc.w #$0008
    sta.b dpLegendObjectX
    lda.b dpLegendObjectY
    sec
    sbc.b $AB
    sta.b dpLegendObjectY
    lda.w #$0800
    sta.b dpLegendObjectFlags
    lda.w #$0000
    sep #$20
    jsr.w RefreshDescentObject
    lda.w wHorizonLight
    beq FillDescentPatternLoopDD
    dec a
    sta.w wHorizonLight
    ora.b #$E0
    sta.l COLDATA
    bra FillDescentPatternLoopDD
FillDescentPatternEnd:
.ENDS

; Cross from below the visible area to line 128, pause
; 420 updates and retreat to 280. Reduce scale every fourth tick.
.BANK 63 SLOT 0
.ORG $8116
.SECTION "BeginHorizonPass" FORCE
BeginHorizonPass:
    sep #$20
    lda.b #$5A
BeginHorizonPassLoop04:
    pha
    jsl.l WaitForVBlank
    pla
    dec a
    bne BeginHorizonPassLoop04
    jsr.w InitializeHorizon
    lda.b #$00
    sta.l M7SEL
    jsr.w SetupHorizonA
    jsr.w SetupHorizonD
    jsr.w SetupHorizonColors
    lda.b #$E0
    sta.w wHorizonLight
    lda.b #$3F
    sta.w wHorizonMath
    rep #$20
    lda.w #$0118
    sta.w wHorizonY
    stz.w $0014
    sep #$20
BeginHorizonPassLoop36:
    jsr.w StepHorizonFrame
    rep #$20
    lda.w wHorizonY
    cmp.w #$0080
    bcc BeginHorizonPassAt63
    sec
    sbc.w #$0002
    sta.w wHorizonY
    sep #$20
    lda.w $0014
    bit.b #$03
    bne BeginHorizonPassLoop36
    rep #$20
    lda.w wHorizonScale
    sec
    sbc.w #$0001
    sta.w wHorizonScale
    sep #$20
    bra BeginHorizonPassLoop36
BeginHorizonPassAt63:
    sep #$20
    ldx.w #$01A4
BeginHorizonPassLoop68:
    phx
    jsr.w StepHorizonFrame
    plx
    dex
    bne BeginHorizonPassLoop68
    sep #$20
BeginHorizonPassLoop72:
    jsr.w StepHorizonFrame
    rep #$20
    lda.w wHorizonY
    cmp.w #$0118
    bcs BeginHorizonPassAt8A
    clc
    adc.w #$0002
    sta.w wHorizonY
    sep #$20
    bra BeginHorizonPassLoop72
BeginHorizonPassAt8A:
    sep #$20
    ldx.w #$003C
BeginHorizonPassLoop8F:
    phx
    jsr.w StepHorizonFrame
    plx
    dex
    bne BeginHorizonPassLoop8F
    rep #$20
    lda.w #$0090
    sta.b $D8
    lda.w #$FFD0
    sta.b $9F
    sep #$20
    lda.b #$04
    sta.b $DA
    lda.b #$01
    sta.b $A1
    rep #$20
    lda.w #$0004
    sta.w $0014
    sep #$20
BeginHorizonPassEnd:
.ENDS

; Double the frame count for the next split displacement.
; Spawn new falling layouts with random X and drift. Lighten
; the background over the last 32 units of scale.
.BANK 63 SLOT 0
.ORG $81CD
.SECTION "AccelerateHorizon" FORCE
AccelerateHorizon:
    sep #$20
    jsr.w StepHorizonFall
    rep #$20
    lda.w wHorizonY
    bpl AccelerateHorizonAt11
    cmp.w #$FF80
    bcc AccelerateHorizonAt20
AccelerateHorizonAt11:
    lda.w $0014
    asl a
    sta.b dpLegendObjectFlags
    lda.w wHorizonY
    sec
    sbc.b dpLegendObjectFlags
    sta.w wHorizonY
AccelerateHorizonAt20:
    lda.w wHorizonY
    bpl AccelerateHorizonAt6D
    sep #$20
    lda.w wHorizonLight
    and.b #$1F
    bne AccelerateHorizonAtAB
    rep #$20
    lda.b dpLegendObjectY
    bmi AccelerateHorizonAt39
    cmp.w #$00E0
    bcs AccelerateHorizonAt6F
AccelerateHorizonAt39:
    sep #$20
    lda.b #$00
    xba
    lda.b $DA
    bpl AccelerateHorizonAt46
    xba
    lda.b #$FF
    xba
AccelerateHorizonAt46:
    rep #$20
    clc
    adc.b $D8
    sta.b $D8
    cmp.w #$0100
    bcs AccelerateHorizonAt6F
    lda.b dpLegendObjectY
    clc
    adc.w #$0020
    sta.b dpLegendObjectY
    lda.w #$3000
    sta.b dpLegendObjectFlags
    lda.b $D8
    sta.b dpLegendObjectX
    sep #$20
    lda.b $A1
    jsr.w ClearLegendObjects
    jsr.w DrawLegendOverlay
AccelerateHorizonAt6D:
    bra AccelerateHorizonAtB0
AccelerateHorizonAt6F:
    sep #$20
    lda.b #$01
    sta.b $0D
    stz.b $0C
    jsl.l RandomRangeLong
    inc a
    sta.b $A1
    lda.b #$C8
    sta.b $0D
    stz.b $0C
    jsl.l RandomRangeLong
    rep #$20
    and.w #$00FF
    clc
    adc.w #$001E
    sta.b $D8
    sec
    sbc.w #$0080
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b $DA
    rep #$20
    lda.w #$FFD8
    sta.b dpLegendObjectY
    sep #$20
    bra AccelerateHorizonAtB0
AccelerateHorizonAtAB:
    jsr.w ClearLegendObjects
    bra AccelerateHorizonAtB0
AccelerateHorizonAtB0:
    rep #$20
    lda.w wHorizonScale
    sec
    sbc.w #$0004
    sta.w wHorizonScale
    bmi SpinDescentAway
    beq AccelerateHorizonAtD3
    cmp.w #$0020
    bcs AccelerateHorizonAtD3
    sep #$20
    sta.b dpLegendObjectFlags
    lda.b #$20
    sec
    sbc.b dpLegendObjectFlags
    ora.b #$E0
    sta.w wHorizonLight
AccelerateHorizonAtD3:
    jmp.w AccelerateHorizon
AccelerateHorizonEnd:
.ENDS

; Pass 010E to the C1 loader. Apply a signed rotation,
; decelerating to a fixed angle as scale falls through 0210.
.BANK 63 SLOT 0
.ORG $82A3
.SECTION "SpinDescentAway" FORCE
SpinDescentAway:
    rep #$20
    lda.w #$010E
    sta.w $EF00
    sep #$20
    jsr.w ClearLegendObjects
    jsl.l WaitForVBlank
    lda.b #$00
    sta.l TM
    lda.b #$E0
    sta.l COLDATA
    lda.b #$00
    sta.l CGADD
    lda.b #$FF
    sta.l CGDATA
    sta.l CGDATA
    jsr.w LoadZoomPattern
    rep #$20
    lda.b dpZoomScale
    sta.b dpZoomRadius
    sep #$20
    jsr.w ProjectZoomAngle
    jsl.l WaitForVBlank
    rep #$20
    lda.b dpZoomCos
    sep #$20
    sta.l M7A
    xba
    sta.l M7A
    xba
    sta.l M7D
    xba
    sta.l M7D
    rep #$20
    lda.b dpZoomSin
    sep #$20
    sta.l M7B
    xba
    sta.l M7B
    rep #$20
    xba
    eor.w #$FFFF
    inc a
    sep #$20
    sta.l M7C
    xba
    sta.l M7C
    lda.b #$11
    sta.l TM
    rep #$20
    lda.w #$2000
    sta.b dpZoomScale
    lda.w #$0080
    sta.b dpZoomRate
    lda.w #$0016
    sta.b dpZoomAngle
    lda.w #$0064
    sta.b dpZoomSpeed
    sep #$20
    lda.b #$20
    sta.b dpZoomTicks
SpinDescentAwayLoop9B:
    rep #$20
    lda.b dpZoomScale
    sta.b dpZoomRadius
    sep #$20
    jsr.w ProjectZoomAngle
    jsl.l WaitForVBlank
    rep #$20
    lda.b dpZoomCos
    sep #$20
    sta.l M7A
    xba
    sta.l M7A
    xba
    sta.l M7D
    xba
    sta.l M7D
    rep #$20
    lda.b dpZoomSin
    sep #$20
    sta.l M7B
    xba
    sta.l M7B
    rep #$20
    xba
    eor.w #$FFFF
    inc a
    sep #$20
    sta.l M7C
    xba
    sta.l M7C
    rep #$20
    lda.b dpZoomSpeed
    lsr a
    clc
    adc.b dpZoomAngle
SpinDescentAwayLoopEC:
    cmp.w #$0168
    bcc SpinDescentAwayAtF7
    sec
    sbc.w #$0168
    bra SpinDescentAwayLoopEC
SpinDescentAwayAtF7:
    sta.b dpZoomAngle
    dec.b dpZoomSpeed
    bne SpinDescentAwayAt102
    lda.w #$0001
    sta.b dpZoomSpeed
SpinDescentAwayAt102:
    lda.b dpZoomScale
    cmp.w #$0210
    bcs SpinDescentAwayAt113
    sec
    sbc.w #$0020
    sta.b dpZoomScale
    sep #$20
    bra SpinDescentAwayAt122
SpinDescentAwayAt113:
    sec
    sbc.b dpZoomRate
    sta.b dpZoomScale
    bmi SpinDescentAwayAt13F
    sep #$20
    lda.b dpZoomRate
    cmp.b #$01
    bne SpinDescentAwayAt129
SpinDescentAwayAt122:
    lda.b dpDisplayControl
    beq SpinDescentAwayAt13F
    dec a
    sta.b dpDisplayControl
SpinDescentAwayAt129:
    dec.b dpZoomTicks
    bne SpinDescentAwayAt13C
    lda.b #$20
    sta.b dpZoomTicks
    lda.b dpZoomRate
    lsr a
    sta.b dpZoomRate
    bne SpinDescentAwayAt13C
    lda.b #$01
    sta.b dpZoomRate
SpinDescentAwayAt13C:
    jmp.w SpinDescentAwayLoop9B
SpinDescentAwayAt13F:
    sep #$20
    jsl.l BlackBackdropLong
    rtl
SpinDescentAwayEnd:
.ENDS

; Jump with the angle still in A16.
.BANK 63 SLOT 0
.ORG $83E9
.SECTION "RouteZoomThird" FORCE
RouteZoomThird:
    jmp.w ProjectZoomThird
RouteZoomThirdEnd:
.ENDS

; Keep the short branch in range.
.BANK 63 SLOT 0
.ORG $83EC
.SECTION "RouteZoomSecond" FORCE
RouteZoomSecond:
    jmp.w ProjectZoomSecond
RouteZoomSecondEnd:
.ENDS

; First quadrant. Look up the angle and its complement.
; The high sixteen bits of each scaled result start at A0.
.BANK 63 SLOT 0
.ORG $83EF
.SECTION "ProjectZoomAngle" FORCE
ProjectZoomAngle:
    rep #$20
    lda.b dpZoomAngle
    cmp.w #$010E
    bcs ProjectZoomFourth
    cmp.w #$00B4
    bcs RouteZoomThird
    cmp.w #$005A
    bcs RouteZoomSecond
    tax
    sep #$20
    sta.b dpZoomQuadrant
    lda.l romQuarterCircle,x
    sta.b dpZoomSample
    jsr.w MultiplyZoomSample
    rep #$20
    lda.b dpZoomProduct
    sta.b dpZoomSin
    sep #$20
    lda.b #$5A
    sec
    sbc.b dpZoomQuadrant
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l romQuarterCircle,x
    sta.b dpZoomSample
    jsr.w MultiplyZoomSample
    rep #$20
    lda.b dpZoomProduct
    sta.b dpZoomCos
    sep #$20
    rts
ProjectZoomAngleEnd:
.ENDS

; Subtract 270 degrees and negate the complementary sample.
.BANK 63 SLOT 0
.ORG $8437
.SECTION "ProjectZoomFourth" FORCE
ProjectZoomFourth:
    sec
    sbc.w #$010E
    and.w #$00FF
    tax
    sep #$20
    sta.b dpZoomQuadrant
    lda.l romQuarterCircle,x
    sta.b dpZoomSample
    jsr.w MultiplyZoomSample
    rep #$20
    lda.b dpZoomProduct
    sta.b dpZoomCos
    sep #$20
    lda.b #$5A
    sec
    sbc.b dpZoomQuadrant
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l romQuarterCircle,x
    sta.b dpZoomSample
    jsr.w MultiplyZoomSample
    rep #$20
    lda.b dpZoomProduct
    eor.w #$FFFF
    inc a
    sta.b dpZoomSin
    sep #$20
    rts
ProjectZoomFourthEnd:
.ENDS

; Subtract 180 and negate both components.
.BANK 63 SLOT 0
.ORG $8477
.SECTION "ProjectZoomThird" FORCE
ProjectZoomThird:
    sec
    sbc.w #$00B4
    and.w #$00FF
    tax
    sep #$20
    sta.b dpZoomQuadrant
    lda.l romQuarterCircle,x
    sta.b dpZoomSample
    jsr.w MultiplyZoomSample
    rep #$20
    lda.b dpZoomProduct
    eor.w #$FFFF
    inc a
    sta.b dpZoomSin
    sep #$20
    lda.b #$5A
    sec
    sbc.b dpZoomQuadrant
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l romQuarterCircle,x
    sta.b dpZoomSample
    jsr.w MultiplyZoomSample
    rep #$20
    lda.b dpZoomProduct
    eor.w #$FFFF
    inc a
    sta.b dpZoomCos
    sep #$20
    rts
ProjectZoomThirdEnd:
.ENDS

; Subtract 90 and negate the first component.
.BANK 63 SLOT 0
.ORG $84BB
.SECTION "ProjectZoomSecond" FORCE
ProjectZoomSecond:
    sec
    sbc.w #$005A
    and.w #$00FF
    tax
    sep #$20
    sta.b dpZoomQuadrant
    lda.l romQuarterCircle,x
    sta.b dpZoomSample
    jsr.w MultiplyZoomSample
    rep #$20
    lda.b dpZoomProduct
    eor.w #$FFFF
    inc a
    sta.b dpZoomCos
    sep #$20
    lda.b #$5A
    sec
    sbc.b dpZoomQuadrant
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l romQuarterCircle,x
    sta.b dpZoomSample
    jsr.w MultiplyZoomSample
    rep #$20
    lda.b dpZoomProduct
    sta.b dpZoomSin
    sep #$20
    rts
ProjectZoomSecondEnd:
.ENDS

; Shift and add eight bits into a 24-bit product at 9F.
.BANK 63 SLOT 0
.ORG $84FB
.SECTION "MultiplyZoomSample" FORCE
MultiplyZoomSample:
    rep #$20
    lda.b dpZoomRadius
    sta.b dpZoomFactor
    stz.b dpZoomFraction
    sep #$20
    stz.b $9B
    stz.b $A1
    lda.b #$08
    sta.b $9E
MultiplyZoomSampleLoop12:
    lsr.b dpZoomSample
    bcc MultiplyZoomSampleAt27
    rep #$20
    lda.b dpZoomFactor
    clc
    adc.b dpZoomFraction
    sta.b dpZoomFraction
    sep #$20
    lda.b $9B
    adc.b $A1
    sta.b $A1
MultiplyZoomSampleAt27:
    asl.b dpZoomFactor
    rol.b $9A
    rol.b $9B
    dec.b $9E
    bne MultiplyZoomSampleLoop12
    rts
MultiplyZoomSampleEnd:
.ENDS

; Clear the sprite buffer, draw one overlay and wait for blank.
.BANK 63 SLOT 0
.ORG $852D
.SECTION "RefreshDescentObject" FORCE
RefreshDescentObject:
    jsr.w ClearLegendObjects
    jsr.w DrawLegendOverlay
    jsl.l WaitForVBlank
    rts
RefreshDescentObjectEnd:
.ENDS
