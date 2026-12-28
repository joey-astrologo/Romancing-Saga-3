; Request a buffer swap. Select a reciprocal ramp, opposing bands or a
; full per-band matrix transform from the script parameter.
.BANK 1 SLOT 0
.ORG $AD0C
.SECTION "BuildEffectMatrices" FORCE
BuildEffectMatrices:
    lda.w wC1Param1
    dec a
    beq BuildEffectMatricesAt21
    dec a
    beq BuildEffectMatricesAt30
    dec a
    beq BuildEffectMatricesAt3F
    dec a
    beq BuildEffectMatricesAt4B
    phy
    inc.w wC1SwapB
    jsr.w BuildScaleDivisors
    jsr.w SelectMatrixBuffer
    jsr.w SelectMatrixQuadrant
    jsr.w TransformMatrixBands
    ply
    rts
BuildEffectMatricesAt21:
    phy
    inc.w wC1SwapB
    jsr.w SelectMatrixBuffer
    jsr.w ClearMatrixDiagonals
    jsr.w ScaleMatrixUp
    ply
    rts
BuildEffectMatricesAt30:
    phy
    inc.w wC1SwapB
    jsr.w SelectMatrixBuffer
    jsr.w ClearMatrixDiagonals
    jsr.w ScaleMatrixDown
    ply
    rts
BuildEffectMatricesAt3F:
    phy
    inc.w wC1SwapB
    jsr.w SelectMatrixBuffer
    jsr.w SplitMatrixWithGap
    ply
    rts
BuildEffectMatricesAt4B:
    phy
    inc.w wC1SwapB
    jsr.w SelectMatrixBuffer
    jsr.w SplitMatrixRows
    ply
    rts
BuildEffectMatricesEnd:
.ENDS

; Leave a gap of fifteen lines between the opposing sections.
.BANK 1 SLOT 0
.ORG $AD63
.SECTION "SplitMatrixWithGap" FORCE
SplitMatrixWithGap:
    rep #$20
    ldx.w #$0000
SplitMatrixWithGapLoop05:
    lda.w wC1EffectScratch
    sta.w $03FA,y
    lda.w $0D84
    sta.w wC1ScrollLines,x
    inx
    inx
    iny
    iny
    iny
    iny
    cpx.w #$0080
    bne SplitMatrixWithGapLoop05
SplitMatrixWithGapLoop1C:
    lda.w #$0000
    sta.w wC1ScrollLines,x
    inx
    inx
    iny
    iny
    iny
    iny
    cpx.w #$009E
    bne SplitMatrixWithGapLoop1C
SplitMatrixWithGapLoop2D:
    lda.w $0D82
    sta.w $03FA,y
    lda.w $0D86
    sta.w wC1ScrollLines,x
    inx
    inx
    iny
    iny
    iny
    iny
    cpx.w #$01C0
    bne SplitMatrixWithGapLoop2D
    inc.w wC1EffectScratch
    dec.w $0D82
    inc.w $0D84
    dec.w $0D86
    sep #$20
    rts
SplitMatrixWithGapEnd:
.ENDS

; Write two sections divided at line 64. Move paired values in opposite directions.
.BANK 1 SLOT 0
.ORG $ADB6
.SECTION "SplitMatrixRows" FORCE
SplitMatrixRows:
    rep #$20
    ldx.w #$0000
SplitMatrixRowsLoop05:
    lda.w wC1EffectScratch
    sta.w $03FA,y
    lda.w $0D84
    sta.w wC1ScrollLines,x
    inx
    inx
    iny
    iny
    iny
    iny
    cpx.w #$0080
    bne SplitMatrixRowsLoop05
SplitMatrixRowsLoop1C:
    lda.w $0D82
    sta.w $03FA,y
    lda.w $0D86
    sta.w wC1ScrollLines,x
    inx
    inx
    iny
    iny
    iny
    iny
    cpx.w #$01C0
    bne SplitMatrixRowsLoop1C
    inc.w wC1EffectScratch
    dec.w $0D82
    inc.w $0D84
    dec.w $0D86
    sep #$20
    rts
SplitMatrixRowsEnd:
.ENDS

; Clear A and D across 256 four-byte rows.
.BANK 1 SLOT 0
.ORG $ADF8
.SECTION "ClearMatrixDiagonals" FORCE
ClearMatrixDiagonals:
    phy
    rep #$20
    lda.w #$0000
    ldx.w #$0100
ClearMatrixDiagonalsLoop09:
    sta.w $0000,y
    sta.w $0402,y
    iny
    iny
    iny
    iny
    dex
    bne ClearMatrixDiagonalsLoop09
    sep #$20
    ply
    rts
ClearMatrixDiagonalsEnd:
.ENDS

; Start at line 116 and fill 116 rows backward using FFFF/(1+16*i).
.BANK 1 SLOT 0
.ORG $AE12
.SECTION "ScaleMatrixUp" FORCE
ScaleMatrixUp:
    rep #$20
    tya
    clc
    adc.w #$01D0
    tay
    lda.w #$0001
    sta.w $0D6C
    sep #$20
    lda.b #$74
    sta.w $0D6F
ScaleMatrixUpLoop15:
    rep #$20
    lda.w #$FFFF
    sta.w wC1MathLeft
    lda.w $0D6C
    sta.w wC1MathRight
    sep #$20
    jsr.w DividePresentationWords
    rep #$20
    lda.w wC1MathResult
    sta.w $0000,y
    sta.w $0402,y
    dey
    dey
    dey
    dey
    lda.w $0D6C
    clc
    adc.w #$0010
    sta.w $0D6C
    sep #$20
    dec.w $0D6F
    beq ScaleMatrixUpAt4B
    jmp.w ScaleMatrixUpLoop15
ScaleMatrixUpAt4B:
    rts
ScaleMatrixUpEnd:
.ENDS

; Use the same reciprocal series in ascending order.
.BANK 1 SLOT 0
.ORG $AE5E
.SECTION "ScaleMatrixDown" FORCE
ScaleMatrixDown:
    rep #$20
    tya
    clc
    adc.w #$01D0
    tay
    lda.w #$0001
    sta.w $0D6C
    sep #$20
    lda.b #$74
    sta.w $0D6F
ScaleMatrixDownLoop15:
    rep #$20
    lda.w #$FFFF
    sta.w wC1MathLeft
    lda.w $0D6C
    sta.w wC1MathRight
    sep #$20
    jsr.w DividePresentationWords
    rep #$20
    lda.w wC1MathResult
    sta.w $0000,y
    sta.w $0402,y
    iny
    iny
    iny
    iny
    lda.w $0D6C
    clc
    adc.w #$0010
    sta.w $0D6C
    sep #$20
    dec.w $0D6F
    beq ScaleMatrixDownAt4B
    jmp.w ScaleMatrixDownLoop15
ScaleMatrixDownAt4B:
    rts
ScaleMatrixDownEnd:
.ENDS

; Calculate a matrix for each of 37 bands, writing six copies per band.
.BANK 1 SLOT 0
.ORG $AEAA
.SECTION "TransformMatrixBands" FORCE
TransformMatrixBands:
    rep #$20
    stz.w $0D6C
    sep #$20
    lda.b #$25
    sta.w $0D6F
TransformMatrixBandsLoop0C:
    rep #$20
    lda.w #$FFFF
    sta.w wC1MathLeft
    phx
    ldx.w $0D6C
    lda.w wC1EffectBuffer,x
    sta.w wC1MathRight
    plx
    sep #$20
    jsr.w DividePresentationWords
    jsr.w CallMatrixQuadrant
    rep #$20
    lda.w wC1Mode7A
    sta.w $0000,y
    sta.w $0004,y
    sta.w $0008,y
    sta.w $000C,y
    sta.w $0010,y
    sta.w $0014,y
    lda.w wC1Mode7B
    sta.w $0002,y
    sta.w $0006,y
    sta.w $000A,y
    sta.w $000E,y
    sta.w $0012,y
    sta.w $0016,y
    lda.w wC1Mode7C
    sta.w $0400,y
    sta.w $0404,y
    sta.w $0408,y
    sta.w $040C,y
    sta.w $0410,y
    sta.w $0414,y
    lda.w wC1Mode7D
    sta.w $0402,y
    sta.w $0406,y
    sta.w $040A,y
    sta.w $040E,y
    sta.w $0412,y
    sta.w $0416,y
    tya
    clc
    adc.w #$0018
    tay
    inc.w $0D6C
    inc.w $0D6C
    sep #$20
    dec.w $0D6F
    beq TransformMatrixBandsAt93
    jmp.w TransformMatrixBandsLoop0C
TransformMatrixBandsAt93:
    rts
TransformMatrixBandsEnd:
.ENDS

; Tail dispatch through the slot loaded by SelectMatrixQuadrant.
; This temporary use of 11B0 replaces the command pointer until the next script read.
.BANK 1 SLOT 0
.ORG $AF3E
.SECTION "CallMatrixQuadrant" FORCE
CallMatrixQuadrant:
    jmp (wC1Handler)
CallMatrixQuadrantEnd:
.ENDS

; Positive diagonal and positive B.
.BANK 1 SLOT 0
.ORG $AF41
.SECTION "MatrixQuadrantZero" FORCE
MatrixQuadrantZero:
    jsr.w PositiveMatrixDiagonal
    jmp.w PositiveMatrixB
MatrixQuadrantZeroEnd:
.ENDS

; Negative diagonal and positive B.
.BANK 1 SLOT 0
.ORG $AF47
.SECTION "MatrixQuadrantOne" FORCE
MatrixQuadrantOne:
    jsr.w NegativeMatrixDiagonal
    jmp.w PositiveMatrixB
MatrixQuadrantOneEnd:
.ENDS

; Negative diagonal and positive C.
.BANK 1 SLOT 0
.ORG $AF4D
.SECTION "MatrixQuadrantTwo" FORCE
MatrixQuadrantTwo:
    jsr.w NegativeMatrixDiagonal
    jmp.w PositiveMatrixC
MatrixQuadrantTwoEnd:
.ENDS

; Positive diagonal and positive C.
.BANK 1 SLOT 0
.ORG $AF53
.SECTION "MatrixQuadrantThree" FORCE
MatrixQuadrantThree:
    jsr.w PositiveMatrixDiagonal
    jmp.w PositiveMatrixC
MatrixQuadrantThreeEnd:
.ENDS

; Combine the high byte of the low product with the upper product.
; Negate for both diagonal entries.
.BANK 1 SLOT 0
.ORG $AF59
.SECTION "NegativeMatrixDiagonal" FORCE
NegativeMatrixDiagonal:
    lda.l $E6BD40,x
    sta.l WRMPYA
    lda.w wC1MathResult
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D6A
    stz.w $0D6B
    lda.w $1056
    sta.l WRMPYB
    nop
    nop
    nop
    rep #$20
    lda.l RDMPYL
    clc
    adc.w $0D6A
    sta.w $0D6A
    lda.w #$0000
    sec
    sbc.w $0D6A
    sta.w wC1Mode7A
    sta.w wC1Mode7D
    sep #$20
    rts
NegativeMatrixDiagonalEnd:
.ENDS

; Use the same E6:BD40 scale without negation.
.BANK 1 SLOT 0
.ORG $AF9D
.SECTION "PositiveMatrixDiagonal" FORCE
PositiveMatrixDiagonal:
    lda.l $E6BD40,x
    sta.l WRMPYA
    lda.w wC1MathResult
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D6A
    stz.w $0D6B
    lda.w $1056
    sta.l WRMPYB
    nop
    nop
    nop
    rep #$20
    lda.l RDMPYL
    clc
    adc.w $0D6A
    sta.w wC1Mode7A
    sta.w wC1Mode7D
    sep #$20
    rts
PositiveMatrixDiagonalEnd:
.ENDS

; Use E6:BC40 to set B and negate for C.
.BANK 1 SLOT 0
.ORG $AFD7
.SECTION "PositiveMatrixB" FORCE
PositiveMatrixB:
    lda.l $E6BC40,x
    sta.l WRMPYA
    lda.w wC1MathResult
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D6A
    stz.w $0D6B
    lda.w $1056
    sta.l WRMPYB
    nop
    nop
    nop
    rep #$20
    lda.l RDMPYL
    clc
    adc.w $0D6A
    sta.w wC1Mode7B
    lda.w #$0000
    sec
    sbc.w wC1Mode7B
    sta.w wC1Mode7C
    sep #$20
    rts
PositiveMatrixBEnd:
.ENDS

; Exchange the off-diagonal signs.
.BANK 1 SLOT 0
.ORG $B018
.SECTION "PositiveMatrixC" FORCE
PositiveMatrixC:
    lda.l $E6BC40,x
    sta.l WRMPYA
    lda.w wC1MathResult
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.w $0D6A
    stz.w $0D6B
    lda.w $1056
    sta.l WRMPYB
    nop
    nop
    nop
    rep #$20
    lda.l RDMPYL
    clc
    adc.w $0D6A
    sta.w wC1Mode7C
    lda.w #$0000
    sec
    sbc.w wC1Mode7C
    sta.w wC1Mode7B
    sep #$20
    rts
PositiveMatrixCEnd:
.ENDS

; Fold the phase, multiply the scale by the sample, then divide the difference
; by 19 with fractional remainder. Build 38 increasing or decreasing divisors.
.BANK 1 SLOT 0
.ORG $B059
.SECTION "BuildScaleDivisors" FORCE
BuildScaleDivisors:
    lda.w $0D5D
    bit.b #$01
    beq BuildScaleDivisorsAt14
    lda.b #$FF
    sec
    sbc.w wC1ScalePhase
    rep #$20
    and.w #$00FF
    bra BuildScaleDivisorsAt1C
BuildScaleDivisorsAt14:
    rep #$20
    lda.w wC1ScalePhase
    and.w #$00FF
BuildScaleDivisorsAt1C:
    tax
    lda.w wC1ScaleBase
    sta.w wC1MathLeft
    sep #$20
    lda.l $E6BD40,x
    sta.w wC1MathRight
    jsr.w MultiplyBattleWord
    stz.w $0D64
    rep #$20
    lda.w $1056
    sta.w $0D65
    lda.w wC1ScaleBase
    sec
    sbc.w $0D65
    cmp.w #$0000
    bne BuildScaleDivisorsAt49
    lda.w #$0000
BuildScaleDivisorsAt49:
    sta.l WRDIVL
    sep #$20
    lda.b #$13
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l $004214
    sta.w $0D69
    sep #$20
    stz.w $0D68
    lda.l RDMPYL
    sta.l WRDIVH
    lda.b #$00
    sta.l WRDIVL
    lda.b #$13
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    lda.l $004214
    clc
    adc.w $0D68
    sta.w $0D68
    lda.w $0D5D
    bit.b #$01
    bne BuildScaleDivisorsAtC9
    rep #$20
    stz.w $0D64
    lda.w wC1ScaleBase
    sta.w $0D65
    ldx.w #$0000
    ldx.w #$0000
BuildScaleDivisorsLoopA6:
    lda.w $0D65
    sta.w wC1EffectBuffer,x
    lda.w $0D64
    clc
    adc.w $0D68
    sta.w $0D64
    lda.w $0D66
    adc.w $0D6A
    sta.w $0D66
    inx
    inx
    cpx.w #$004C
    bne BuildScaleDivisorsLoopA6
    sep #$20
    rts
BuildScaleDivisorsAtC9:
    rep #$20
    stz.w $0D64
    lda.w wC1ScaleBase
    sta.w $0D65
    ldx.w #$0000
BuildScaleDivisorsLoopD7:
    lda.w $0D65
    sta.w wC1EffectBuffer,x
    lda.w $0D64
    sec
    sbc.w $0D68
    sta.w $0D64
    lda.w $0D66
    sbc.w $0D6A
    sta.w $0D66
    inx
    inx
    cpx.w #$004C
    bne BuildScaleDivisorsLoopD7
    sep #$20
    rts
BuildScaleDivisorsEnd:
.ENDS

; Low two bits of 0D63 select the handler and whether to reflect the sample index.
.BANK 1 SLOT 0
.ORG $B153
.SECTION "SelectMatrixQuadrant" FORCE
SelectMatrixQuadrant:
    lda.w wC1MatrixQuadrant
    and.b #$03
    dec a
    beq SelectMatrixQuadrantAt20
    dec a
    beq SelectMatrixQuadrantAt35
    dec a
    beq SelectMatrixQuadrantAt47
    rep #$20
    lda.w wC1MatrixAngle
    and.w #$00FF
    tax
    lda.w #MatrixQuadrantZero
    sta.w wC1Handler
    sep #$20
    rts
SelectMatrixQuadrantAt20:
    lda.b #$FF
    sec
    sbc.w wC1MatrixAngle
    rep #$20
    and.w #$00FF
    tax
    lda.w #MatrixQuadrantOne
    sta.w wC1Handler
    sep #$20
    rts
SelectMatrixQuadrantAt35:
    rep #$20
    lda.w wC1MatrixAngle
    and.w #$00FF
    tax
    lda.w #MatrixQuadrantTwo
    sta.w wC1Handler
    sep #$20
    rts
SelectMatrixQuadrantAt47:
    lda.b #$FF
    sec
    sbc.w wC1MatrixAngle
    rep #$20
    and.w #$00FF
    tax
    lda.w #MatrixQuadrantThree
    sta.w wC1Handler
    sep #$20
    rts
SelectMatrixQuadrantEnd:
.ENDS

; Use the swap flag to return either 8208 or 8A08 in Y.
.BANK 1 SLOT 0
.ORG $B1AF
.SECTION "SelectMatrixBuffer" FORCE
SelectMatrixBuffer:
    lda.w wC1SwapB
    bit.b #$80
    bne SelectMatrixBufferAt0B
    ldy.w #$8208
    rts
SelectMatrixBufferAt0B:
    ldy.w #$8A08
    rts
SelectMatrixBufferEnd:
.ENDS

; Clear both copies and install channels 1 and 3 for M7A/B and M7C/D,
; with two 120-line entries in each indirect table.
.BANK 1 SLOT 0
.ORG $B1BE
.SECTION "InstallMatrixHdma" FORCE
InstallMatrixHdma:
    rep #$20
    lda.w #$0000
    ldx.w #$0000
InstallMatrixHdmaLoop08:
    sta.w $8200,x
    sta.w wC1WindowRowsA,x
    sta.w $8A00,x
    sta.w wC1WindowRowsB,x
    inx
    inx
    cpx.w #$0400
    bne InstallMatrixHdmaLoop08
    sep #$20
    lda.b #$F8
    sta.w $0CA2
    sta.w $0CA5
    sta.w $0CA9
    sta.w $0CAC
    ldx.w #$8200
    stx.w $0CA3
    ldx.w #$83E0
    stx.w $0CA6
    stz.w $0CA8
    ldx.w #$8600
    stx.w $0CAA
    ldx.w #$87E0
    stx.w $0CAD
    stz.w $0CAF
    lda.b #$1B
    sta.l $004311
    lda.b #$1D
    sta.l BBAD3
    lda.b #$43
    sta.l $004310
    sta.l DMAP3
    lda.b #$7E
    sta.l $004314
    sta.l $004317
    sta.l A1B3
    sta.l DASB3
    rep #$20
    lda.w #$0CA2
    sta.l $004312
    lda.w #$0CA9
    sta.l A1TL3
    stz.w wC1ScaleBase
    stz.w wC1ScalePhase
    stz.w wC1MatrixAngle
    sep #$20
    lda.b #$0A
    tsb.w wC1HdmaMask
    lda.b #$07
    sta.w wC1BgMode
    rts
InstallMatrixHdmaEnd:
.ENDS
