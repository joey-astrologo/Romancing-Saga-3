; For style 3 only, save lead coordinates, place from
; X=0100 and Y minus 0050 and restore the actual position.
.BANK 0 SLOT 0
.ORG $9FA5
.SECTION "PlaceOffsetCamera" FORCE
PlaceOffsetCamera:
    lda.w wMapMode
    cmp.b #$03
    bne PlaceAlignedCamera
    rep #$20
    lda.w wObjectX
    pha
    lda.w #$0100
    sta.w wObjectX
    lda.w wObjectY
    pha
    sec
    sbc.w #$0050
    sta.w wObjectY
    sep #$20
    jsr.w PlaceAlignedCamera
    rep #$20
    pla
    sta.w wObjectY
    pla
    sta.w wObjectX
    sep #$20
    rts
PlaceOffsetCameraEnd:
.ENDS

; For qualifying style 6 coordinates raise lead Y by four,
; initialize the ring and add four to all vertical scroll words.
.BANK 0 SLOT 0
.ORG $9FD5
.SECTION "PlaceAlignedCamera" FORCE
PlaceAlignedCamera:
    lda.w wMapMode
    cmp.b #$06
    bne CenterFieldColumns
    lda.w wObjectY
    bit.b #$07
    bne CenterFieldColumns
    lda.w wObjectX
    bit.b #$08
    bne CenterFieldColumns
    rep #$20
    lda.w wObjectY
    clc
    adc.w #$0004
    sta.w wObjectY
    sep #$20
    jsr.w CenterFieldColumns
    rep #$20
    lda.w wScrollPrimaryY
    clc
    adc.w #$0004
    sta.w wScrollPrimaryY
    lda.w wScrollPlaneY
    clc
    adc.w #$0004
    sta.w wScrollPlaneY
    lda.w wScrollThirdY
    clc
    adc.w #$0004
    sta.w wScrollThirdY
    sep #$20
    rts
PlaceAlignedCameraEnd:
.ENDS

; Wrap pixel origins at lead minus (124,116). Derive the
; left column from tile X minus 17 and the right at +34.
; Optionally double and rewrap the third origin.
.BANK 0 SLOT 0
.ORG $A01E
.SECTION "CenterFieldColumns" FORCE
CenterFieldColumns:
    rep #$20
    lda.w wObjectX
    sec
    sbc.w #$007C
CenterFieldColumnsLoop09:
    cmp.w wMapWidthPx
    bcc CenterFieldColumnsAt14
    sec
    sbc.w wMapWidthPx
    bra CenterFieldColumnsLoop09
CenterFieldColumnsAt14:
    sta.w wWindowAnchorX
    lda.w wObjectY
    sec
    sbc.w #$0074
CenterFieldColumnsLoop1E:
    cmp.w wMapHeightPx
    bcc CenterFieldColumnsAt29
    sec
    sbc.w wMapHeightPx
    bra CenterFieldColumnsLoop1E
CenterFieldColumnsAt29:
    sta.w wWindowAnchorY
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    sep #$20
    sec
    sbc.b #$11
    bcs CenterFieldColumnsAt3D
    clc
    adc.w wMapWidth
CenterFieldColumnsAt3D:
    sta.w wLayerLeft
    sta.w wLayerLowerColumn
    lda.w wLayerLeft
CenterFieldColumnsLoop46:
    sec
    sbc.w wMapPlaneWidth
    bcs CenterFieldColumnsLoop46
    clc
    adc.w wMapPlaneWidth
    sta.w wLayerLeft2
    sta.w wLayerLowerColumn2
    lda.w wLayerLeft
CenterFieldColumnsLoop59:
    sec
    sbc.w wMapThirdWidth
    bcs CenterFieldColumnsLoop59
    clc
    adc.w wMapThirdWidth
    sta.w wLayerLeft3
    sta.w wLayerLowerColumn3
    lda.w wLayerLeft
    clc
    adc.b #$22
    cmp.w wMapWidth
    bcc CenterFieldColumnsAt78
    sec
    sbc.w wMapWidth
CenterFieldColumnsAt78:
    sta.w wLayerRight
    lda.w wLayerLeft2
    clc
    adc.b #$22
    cmp.w wMapPlaneWidth
    bcc CenterFieldColumnsAt8A
    sec
    sbc.w wMapPlaneWidth
CenterFieldColumnsAt8A:
    sta.w wLayerRight2
    sta.w wSplitRight
    lda.w wLayerLeft3
    clc
    adc.b #$22
    cmp.w wMapThirdWidth
    bcc CenterFieldColumnsAt9F
    sec
    sbc.w wMapThirdWidth
CenterFieldColumnsAt9F:
    sta.w wLayerRight3
    lda.b dpScrollDoubleX
    beq CenterFieldRows
    lda.w wMapThirdWidth
    sta.b $8D
    stz.b $8E
    lda.w wLayerLeft3
    rep #$20
    and.w #$00FF
    asl a
CenterFieldColumnsLoopB6:
    cmp.b $8D
    bcc CenterFieldColumnsAtBF
    sec
    sbc.b $8D
    bra CenterFieldColumnsLoopB6
CenterFieldColumnsAtBF:
    sep #$20
    sta.w wLayerLeft3
    sta.w wLayerLowerColumn3
    clc
    adc.b #$22
    sta.w wLayerRight3
    cmp.w wMapThirdWidth
    bcc CenterFieldRows
    sec
    sbc.w wMapThirdWidth
    sta.w wLayerRight3
CenterFieldColumnsEnd:
.ENDS

; Start 16 rows above the lead with a 30-row offset to SW.
; Reduce the third layer separately by its height.
.BANK 0 SLOT 0
.ORG $A0F7
.SECTION "CenterFieldRows" FORCE
CenterFieldRows:
    rep #$20
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sep #$20
    sec
    sbc.b #$10
    bcs CenterFieldRowsAt13
    clc
    adc.w wMapHeight
CenterFieldRowsAt13:
    sta.w wLayerTop
    sta.w wLayerTop2
    sta.w wSplitTop
    sta.w wLayerTop3
    sta.w wLayerRightRow
    sta.w wLayerRightRow2
    sta.w wLayerRightRow3
    clc
    adc.b #$1E
    cmp.w wMapHeight
    bcc CenterFieldRowsAt34
    sec
    sbc.w wMapHeight
CenterFieldRowsAt34:
    sta.w wLayerBottom
    sta.w wLayerBottom2
    sta.w wLayerBottom3
CenterFieldRowsLoop3D:
    lda.w wLayerTop3
    sec
    sbc.w wMapThirdHeight
    bcc CenterFieldRowsAt4B
    sta.w wLayerTop3
    bra CenterFieldRowsLoop3D
CenterFieldRowsAt4B:
    lda.w wLayerRightRow3
    sec
    sbc.w wMapThirdHeight
    bcc CenterFieldRowsAt59
    sta.w wLayerRightRow3
    bra CenterFieldRowsAt4B
CenterFieldRowsAt59:
    lda.w wLayerBottom3
    sec
    sbc.w wMapThirdHeight
    bcc AdjustQuarterPlane
    sta.w wLayerBottom3
    bra CenterFieldRowsAt59
CenterFieldRowsEnd:
.ENDS

; Mode 3 removes a quarter of each secondary coordinate,
; then biases by three columns and minus one row.
.BANK 0 SLOT 0
.ORG $A15E
.SECTION "AdjustQuarterPlane" FORCE
AdjustQuarterPlane:
    lda.w wMapMode
    cmp.b #$03
    bne MirrorFieldPlane
    lda.w wLayerLeft2
    lsr a
    lsr a
    sta.b $8D
    lda.w wLayerLeft2
    sec
    sbc.b $8D
    inc a
    inc a
    inc a
    sta.w wLayerLeft2
    sta.w wLayerLowerColumn2
    clc
    adc.b #$22
    sta.w wLayerRight2
    cmp.w wMapPlaneWidth
    bcc AdjustQuarterPlaneAt2F
    sec
    sbc.w wMapPlaneWidth
    sta.w wLayerRight2
AdjustQuarterPlaneAt2F:
    lda.w wLayerTop2
    lsr a
    lsr a
    sta.b $8D
    lda.w wLayerTop2
    sec
    sbc.b $8D
    dec a
    sta.w wLayerTop2
    sta.w wSplitTop
    sta.w wLayerRightRow2
    clc
    adc.b #$1E
    cmp.w wMapPlaneHeight
    bcc AdjustQuarterPlaneAt52
    sec
    sbc.w wMapPlaneHeight
AdjustQuarterPlaneAt52:
    sta.w wLayerBottom2
AdjustQuarterPlaneEnd:
.ENDS

; Mode 6 reflects X around half the primary width. Continue
; into the shared ring reset.
.BANK 0 SLOT 0
.ORG $A1B3
.SECTION "MirrorFieldPlane" FORCE
MirrorFieldPlane:
    lda.w wMapMode
    cmp.b #$06
    bne ResetLayerOffsets
    lda.w wMapWidth
    lsr a
    sta.b $8D
    sec
    sbc.w wLayerLeft
    clc
    adc.b $8D
    cmp.w wMapPlaneWidth
    bcc MirrorFieldPlaneAt1D
    sec
    sbc.w wMapPlaneWidth
MirrorFieldPlaneAt1D:
    sta.w wLayerLeft2
    sta.w wLayerLowerColumn2
    clc
    adc.b #$22
    cmp.w wMapPlaneWidth
    bcc MirrorFieldPlaneAt2F
    sec
    sbc.w wMapPlaneWidth
MirrorFieldPlaneAt2F:
    sta.w wLayerRight2
    sta.w wSplitRight
MirrorFieldPlaneEnd:
.ENDS
