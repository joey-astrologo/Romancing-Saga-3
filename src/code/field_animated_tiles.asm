; Wait for delay, reload the period and issue the optional
; distance-sensitive cue at its chosen frame. Use the slot
; type to select an FF offset word.
.BANK 63 SLOT 0
.ORG $16B5
.SECTION "TickSmallSlot" FORCE
TickSmallSlot:
    dec.w wSmallDelay,x
    beq TickSmallSlotAt06
    rts
TickSmallSlotAt06:
    lda.w wSmallPeriod,x
    sta.w wSmallDelay,x
    lda.w wSmallFrame,x
    cmp.w wSmallOnFrame,x
    bne TickSmallSlotAt23
    rep #$20
    lda.w wSmallColumn,x
    sta.b dpSmallLocation
    sep #$20
    lda.w wSmallCue,x
    jsr.w PlayNearbyStampCue
TickSmallSlotAt23:
    tdc
    lda.w wSmallSlots,x
    rep #$20
    asl a
    phx
    tax
    lda.l SmallFrameOffsets,x
    sta.b dpSmallStream
    sep #$20
    lda.b #$FF
    sta.b dpSmallBank
    plx
    lda.b #$00
    xba
    lda.w wSmallFrame,x
    tay
TickSmallSlotEnd:
.ENDS

; 80 rewinds the offset. If the cue belongs to frame zero,
; check distance again at the wrap.
.BANK 63 SLOT 0
.ORG $16F5
.SECTION "ReadSmallFrame" FORCE
ReadSmallFrame:
    lda [dpSmallStream],y
    cmp.b #$81
    beq DelaySmallFrame
    cmp.b #$80
    bne AnimateMapStamp
    ldy.w #$0000
    stz.w wSmallFrame,x
    lda.w wSmallOnFrame,x
    bne ReadSmallFrame
    rep #$20
    lda.w wSmallColumn,x
    sta.b dpSmallLocation
    sep #$20
    lda.w wSmallCue,x
    jsr.w PlayNearbyStampCue
    bra ReadSmallFrame
ReadSmallFrameEnd:
.ENDS

; 81 overrides the delay using the following byte. No
; instance of this token in the fifteen reviewed types.
.BANK 63 SLOT 0
.ORG $171B
.SECTION "DelaySmallFrame" FORCE
DelaySmallFrame:
    iny
    lda [dpSmallStream],y
    sta.w wSmallDelay,x
    inc.w wSmallFrame,x
    inc.w wSmallFrame,x
    rts
DelaySmallFrameEnd:
.ENDS

; Add the frame offset to the stamp base. Redraw in 7F,
; then restore the original ID and adapt the palette bits
; for the visible patch. Select ring bounds by layer.
.BANK 63 SLOT 0
.ORG $1728
.SECTION "AnimateMapStamp" FORCE
AnimateMapStamp:
    inc.w wSmallFrame,x
    clc
    adc.w wSmallBase,x
    xba
    lda.w wSmallFlip,x
    rep #$20
    xba
    pha
    sta.b dpLayoutStamp
    lda.w wSmallPlane,x
    sta.b dpMapDestination
    lda.w wSmallFromPalette,x
    sta.b dpLayoutOldColor
    sep #$20
    lda.b #$7F
    sta.b dpLayoutOutputBank
    lda.w wSmallColumn,x
    sta.b dpLayoutColumn
    lda.w wSmallRow,x
    sta.b dpLayoutRow
    phx
    jsr.w PutLayoutStamp
    plx
    rep #$20
    pla
    sta.b dpLayoutStamp
    lda.w wSmallFromPalette,x
    beq AnimateMapStampAt48
    sep #$20
    lda.b dpLayoutAttr
    and.b #$E3
    ora.w wSmallToPalette,x
    sec
    sbc.b #$04
    sta.b dpLayoutAttr
AnimateMapStampAt48:
    sep #$20
    lda.w wSmallColumn,x
    sta.b dpLayoutColumn
    lda.w wSmallRow,x
    sta.b dpLayoutRow
    lda.b #$00
    xba
    lda.w wSmallLayer,x
    tay
    lda.w wLayerLeft,y
    sta.b dpPatchLeft
    lda.w wLayerRight,y
    sta.b dpPatchRight
    lda.w wLayerRingLeft,y
    sta.b dpPatchRingX
    lda.w wLayerTop,y
    sta.b dpPatchTop
    lda.w wLayerBottom,y
    sta.b dpPatchBottom
    lda.w wLayerRingTop,y
    sta.b dpPatchRingY
    rep #$20
    tya
    asl a
    tay
    lda.w wLayerNW,y
    and.w #$FC00
    sta.b dpPatchPage
    sep #$20
    phx
    jsr.w PatchVisibleStamp
    plx
    rts
AnimateMapStampEnd:
.ENDS
