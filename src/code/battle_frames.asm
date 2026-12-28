; Reject zero width or height. Derive tile-aligned origin and width,
; draw corners, borders and fill, then restore the caller's origin.
.BANK 62 SLOT 0
.ORG $A414
.SECTION "DrawBattleBox" FORCE
DrawBattleBox:
    lda.b feBoxX
    pha
    lda.b feBoxY
    pha
    lda.b feTextWidth
    beq DrawBattleBoxAt36
    lda.b feBoxHeight
    beq DrawBattleBoxAt36
    jsl.l ComputeBattleBoxWidth
    lda.b feTextFlags
    ora.b #$08
    sta.b feTextFlags
    jsl.l AlignBattleBoxOrigin
    lda.b feBoxX
    sta.b feTextX
    lda.b feBoxY
    sta.b feTextY
    jsr.w DrawBattleCorners
    jsr.w DrawBattleHorizontalEdges
    jsr.w DrawBattleVerticalEdges
    jsr.w FillBattleBox
    lda.b feTextFlags
    and.b #$F7
    sta.b feTextFlags
DrawBattleBoxAt36:
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rtl
DrawBattleBoxEnd:
.ENDS

; Six by two at column 24 row one. Use the OR overlay.
.BANK 62 SLOT 0
.ORG $A451
.SECTION "DrawBattleCornerBox" FORCE
DrawBattleCornerBox:
    lda.b feBoxX
    pha
    lda.b feBoxY
    pha
    lda.b feBoxWidth
    pha
    lda.b feBoxHeight
    pha
    lda.b #$18
    sta.b feBoxX
    lda.b #$01
    sta.b feBoxY
    lda.b #$06
    sta.b feBoxWidth
    lda.b #$02
    sta.b feBoxHeight
    lda.b feBoxX
    sta.b feTextX
    lda.b feBoxY
    sta.b feTextY
    lda.b feTextFlags
    ora.b #$08
    sta.b feTextFlags
    lda.b battleNoticeFlags
    ora.b #$80
    sta.b battleNoticeFlags
    jsr.w DrawBattleCorners
    jsr.w DrawBattleHorizontalEdges
    jsr.w DrawBattleVerticalEdges
    jsr.w FillBattleBox
    lda.b feTextFlags
    and.b #$F7
    sta.b feTextFlags
    lda.b battleNoticeFlags
    and.b #$7F
    sta.b battleNoticeFlags
    pla
    sta.b feBoxHeight
    pla
    sta.b feBoxWidth
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rtl
DrawBattleCornerBoxEnd:
.ENDS

; Same dimensions at the supplied origin, cursor one column earlier.
.BANK 62 SLOT 0
.ORG $A4A6
.SECTION "DrawBattleCompactBox" FORCE
DrawBattleCompactBox:
    lda.b #$06
    sta.b feBoxWidth
    lda.b #$02
    sta.b feBoxHeight
    lda.b feBoxX
    dec a
    sta.b feTextX
    lda.b feBoxY
    sta.b feTextY
    lda.b battleNoticeFlags
    ora.b #$80
    sta.b battleNoticeFlags
    jsr.w DrawBattleCorners
    jsr.w DrawBattleHorizontalEdges
    jsr.w DrawBattleVerticalEdges
    jsr.w FillBattleBox
    lda.b battleNoticeFlags
    and.b #$7F
    sta.b battleNoticeFlags
    rtl
DrawBattleCompactBoxEnd:
.ENDS

; Round width to even and choose one of two shifted graphics sets.
.BANK 62 SLOT 0
.ORG $A4D0
.SECTION "DrawBattleNotice" FORCE
DrawBattleNotice:
    lda.b feBoxX
    pha
    lda.b feBoxY
    pha
    lda.b feTextWidth
    beq DrawBattleNoticeAt3A
    lda.b feBoxHeight
    beq DrawBattleNoticeAt3A
    lda.b feBoxWidth
    bit.b #$01
    beq DrawBattleNoticeAt16
    inc.b feBoxWidth
DrawBattleNoticeAt16:
    lda.b battleNoticeFlags
    bit.b #$40
    bne DrawBattleNoticeAt20
    ora.b #$20
    sta.b battleNoticeFlags
DrawBattleNoticeAt20:
    lda.b feBoxX
    sta.b feTextX
    lda.b feBoxY
    sta.b feTextY
    jsr.w DrawBattleCorners
    jsr.w DrawBattleHorizontalEdges
    jsr.w DrawBattleVerticalEdges
    jsr.w FillBattleBox
    lda.b battleNoticeFlags
    and.b #$9F
    sta.b battleNoticeFlags
DrawBattleNoticeAt3A:
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rtl
DrawBattleNoticeEnd:
.ENDS

; Preserve origin and draw tile 60 at the selected command.
.BANK 62 SLOT 0
.ORG $A511
.SECTION "DrawCommandPointer" FORCE
DrawCommandPointer:
    lda.b feBoxX
    pha
    lda.b feBoxY
    pha
    lda.b feTextFlags
    ora.b #$08
    sta.b feTextFlags
    jsr.w LocateBattleCommand
    lda.b feBoxX
    sta.b feColumn
    lda.b feBoxY
    sta.b feRow
    lda.b #$60
    sta.b feGlyphId
    jsl.l DrawBattleFrameTile
    lda.b feTextFlags
    and.b #$F7
    sta.b feTextFlags
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rtl
DrawCommandPointerEnd:
.ENDS

; Cap both ends and repeat tile 0A across the adjusted width.
.BANK 62 SLOT 0
.ORG $A53D
.SECTION "DrawBattleBoxRow" FORCE
DrawBattleBoxRow:
    lda.b feBoxX
    pha
    lda.b feBoxY
    pha
    jsl.l ComputeBattleBoxWidth
    lda.b feTextFlags
    ora.b #$08
    sta.b feTextFlags
    jsl.l AlignBattleBoxOrigin
    lda.b feBoxX
    dec a
    dec a
    sta.b feColumn
    lda.b feBoxY
    sta.b feRow
    lda.b #$0C
    sta.b feGlyphId
    jsl.l DrawBattleFrameTile
    lda.b feBoxX
    clc
    adc.b feBoxWidth
    sta.b feColumn
    lda.b feBoxY
    sta.b feRow
    lda.b #$0E
    sta.b feGlyphId
    jsl.l DrawBattleFrameTile
    lda.b feBoxX
    sta.b feColumn
    lda.b feBoxY
    sta.b feRow
    jsr.w LocateBattlePixels
    ldx.b feBufferAddress
    stx.b feBufferNext
    lda.b #$0A
    sta.b feGlyphId
    jsr.w LocateBattleFrameTile
    ldx.b feGlyphOffset
    stx.b feGlyphNext
    lda.b feTextFlags
    ora.b #$05
    sta.b feTextFlags
    lda.b feBoxWidth
    inc a
    lsr a
DrawBattleBoxRowLoop5D:
    pha
    jsl.l DrawBattleFrameTile
    jsr.w AdvanceBattlePixels
    inc.b feColumn
    inc.b feColumn
    pla
    dec a
    bne DrawBattleBoxRowLoop5D
    lda.b feTextFlags
    and.b #$F2
    sta.b feTextFlags
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rtl
DrawBattleBoxRowEnd:
.ENDS

; Draw four quadrants with destination pitch 0200 and source
; pitch 0100. The bottom left quadrant is submitted a second time.
.BANK 62 SLOT 0
.ORG $A5B7
.SECTION "DrawBattleFrameTile" FORCE
DrawBattleFrameTile:
    jsr.w LocateBattlePixels
    jsr.w LocateBattleFrameTile
    ldx.b feBufferAddress
    phx
    ldx.b feGlyphOffset
    phx
    lda.b feTextFlags
    and.b #$CF
    sta.b feTextFlags
    jsr.w DrawBattleFramePart
    rep #$20
    lda.b feGlyphOffset
    clc
    adc.w #$0010
    sta.b feGlyphOffset
    lda.b feBufferAddress
    clc
    adc.w #$0010
    sta.b feBufferAddress
    sep #$20
    lda.b feTextFlags
    ora.b #$10
    sta.b feTextFlags
    jsr.w DrawBattleFramePart
    rep #$20
    pla
    clc
    adc.w #$0100
    sta.b feGlyphOffset
    pla
    clc
    adc.w #$0200
    sta.b feBufferAddress
    sep #$20
    lda.b feTextFlags
    and.b #$EF
    ora.b #$20
    sta.b feTextFlags
    jsr.w DrawBattleFramePart
    rep #$20
    lda.b feGlyphOffset
    clc
    adc.w #$0010
    sta.b feGlyphOffset
    lda.b feBufferAddress
    clc
    adc.w #$0010
    sta.b feBufferAddress
    sep #$20
    lda.b feTextFlags
    ora.b #$10
    sta.b feTextFlags
    jsr.w DrawBattleFramePart
    lda.b feTextFlags
    and.b #$EF
    sta.b feTextFlags
    jsr.w DrawBattleFramePart
    lda.b feTextFlags
    and.b #$CF
    sta.b feTextFlags
    rtl
DrawBattleFrameTileEnd:
.ENDS

; Tile IDs 2,6,4,8 in column order. Extend two columns to the left.
.BANK 62 SLOT 0
.ORG $A633
.SECTION "DrawBattleCorners" FORCE
DrawBattleCorners:
    lda.b feBoxX
    pha
    lda.b feBoxY
    pha
    lda.b feBoxX
    dec a
    dec a
    sta.b feColumn
    lda.b feBoxY
    dec a
    sta.b feRow
    lda.b #$02
    sta.b feGlyphId
    jsl.l DrawBattleFrameTile
    lda.b feBoxY
    clc
    adc.b feBoxHeight
    dec a
    sta.b feRow
    lda.b #$06
    sta.b feGlyphId
    jsl.l DrawBattleFrameTile
    lda.b feBoxX
    clc
    adc.b feBoxWidth
    sta.b feColumn
    lda.b feBoxY
    dec a
    sta.b feRow
    lda.b #$04
    sta.b feGlyphId
    jsl.l DrawBattleFrameTile
    lda.b feBoxY
    clc
    adc.b feBoxHeight
    dec a
    sta.b feRow
    lda.b #$08
    sta.b feGlyphId
    jsl.l DrawBattleFrameTile
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rts
DrawBattleCornersEnd:
.ENDS

; Tile 3 across the top, tile 7 across the bottom.
.BANK 62 SLOT 0
.ORG $A687
.SECTION "DrawBattleHorizontalEdges" FORCE
DrawBattleHorizontalEdges:
    lda.b feBoxX
    pha
    lda.b feBoxY
    pha
    lda.b feTextFlags
    and.b #$FA
    sta.b feTextFlags
    lda.b feBoxX
    sta.b feColumn
    lda.b feBoxY
    dec a
    sta.b feRow
    jsr.w LocateBattlePixels
    ldx.b feBufferAddress
    stx.b feBufferNext
    lda.b #$03
    sta.b feGlyphId
    jsr.w LocateBattleFrameTile
    ldx.b feGlyphOffset
    stx.b feGlyphNext
    lda.b feTextFlags
    ora.b #$05
    sta.b feTextFlags
    lda.b feBoxWidth
    inc a
    lsr a
DrawBattleHorizontalEdgesLoop31:
    pha
    jsl.l DrawBattleFrameTile
    jsr.w AdvanceBattlePixels
    inc.b feColumn
    inc.b feColumn
    pla
    dec a
    bne DrawBattleHorizontalEdgesLoop31
    lda.b feTextFlags
    and.b #$FA
    sta.b feTextFlags
    lda.b feBoxY
    clc
    adc.b feBoxHeight
    dec a
    sta.b feRow
    lda.b feBoxX
    sta.b feColumn
    jsr.w LocateBattlePixels
    ldx.b feBufferAddress
    stx.b feBufferNext
    lda.b #$07
    sta.b feGlyphId
    jsr.w LocateBattleFrameTile
    ldx.b feGlyphOffset
    stx.b feGlyphNext
    lda.b feTextFlags
    ora.b #$04
    sta.b feTextFlags
    lda.b feBoxWidth
    inc a
    lsr a
DrawBattleHorizontalEdgesLoop6F:
    pha
    jsl.l DrawBattleFrameTile
    jsr.w AdvanceBattlePixels
    inc.b feColumn
    inc.b feColumn
    pla
    dec a
    bne DrawBattleHorizontalEdgesLoop6F
    lda.b feTextFlags
    and.b #$FA
    sta.b feTextFlags
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rts
DrawBattleHorizontalEdgesEnd:
.ENDS

; Tile 0C on the left, 0E on the right. Two rows per iteration.
.BANK 62 SLOT 0
.ORG $A713
.SECTION "DrawBattleVerticalEdges" FORCE
DrawBattleVerticalEdges:
    lda.b feBoxX
    pha
    lda.b feBoxY
    pha
    lda.b feTextFlags
    and.b #$FA
    sta.b feTextFlags
    lda.b feBoxX
    dec a
    dec a
    sta.b feColumn
    lda.b feBoxY
    sta.b feRow
    jsr.w LocateBattlePixels
    ldx.b feBufferAddress
    stx.b feBufferNext
    lda.b #$0C
    sta.b feGlyphId
    jsr.w LocateBattleFrameTile
    ldx.b feGlyphOffset
    stx.b feGlyphNext
    lda.b feTextFlags
    ora.b #$05
    sta.b feTextFlags
    lda.b feBoxHeight
    lsr a
DrawBattleVerticalEdgesLoop31:
    pha
    jsl.l DrawBattleFrameTile
    inc.b feRow
    inc.b feRow
    rep #$20
    lda.b feBufferNext
    clc
    adc.w #$0400
    sta.b feBufferNext
    sep #$20
    pla
    dec a
    bne DrawBattleVerticalEdgesLoop31
    lda.b feTextFlags
    and.b #$FA
    sta.b feTextFlags
    lda.b feBoxX
    clc
    adc.b feBoxWidth
    sta.b feColumn
    lda.b feBoxY
    sta.b feRow
    jsr.w LocateBattlePixels
    ldx.b feBufferAddress
    stx.b feBufferNext
    lda.b #$0E
    sta.b feGlyphId
    jsr.w LocateBattleFrameTile
    ldx.b feGlyphOffset
    stx.b feGlyphNext
    lda.b feTextFlags
    ora.b #$05
    sta.b feTextFlags
    lda.b feBoxHeight
    lsr a
DrawBattleVerticalEdgesLoop76:
    pha
    jsl.l DrawBattleFrameTile
    inc.b feRow
    inc.b feRow
    rep #$20
    lda.b feBufferNext
    clc
    adc.w #$0400
    sta.b feBufferNext
    sep #$20
    pla
    dec a
    bne DrawBattleVerticalEdgesLoop76
    lda.b feTextFlags
    and.b #$FA
    sta.b feTextFlags
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rts
DrawBattleVerticalEdgesEnd:
.ENDS

; Repeat tile 0A in two by two steps. Recompute destination each row.
.BANK 62 SLOT 0
.ORG $A7AF
.SECTION "FillBattleBox" FORCE
FillBattleBox:
    lda.b feBoxX
    pha
    lda.b feBoxY
    pha
    lda.b feTextFlags
    and.b #$FB
    sta.b feTextFlags
    lda.b #$0A
    sta.b feGlyphId
    jsr.w LocateBattleFrameTile
    ldx.b feGlyphOffset
    stx.b feGlyphNext
    lda.b feTextFlags
    ora.b #$04
    sta.b feTextFlags
    lda.b feBoxY
    sta.b feRow
    lda.b feBoxHeight
    lsr a
FillBattleBoxLoop24:
    pha
    lda.b feBoxX
    sta.b feColumn
    lda.b feTextFlags
    and.b #$FE
    sta.b feTextFlags
    jsr.w LocateBattlePixels
    ldx.b feBufferAddress
    stx.b feBufferNext
    lda.b feTextFlags
    ora.b #$01
    sta.b feTextFlags
    lda.b feBoxWidth
    inc a
    lsr a
FillBattleBoxLoop40:
    pha
    jsl.l DrawBattleFrameTile
    jsr.w AdvanceBattlePixels
    inc.b feColumn
    inc.b feColumn
    pla
    dec a
    bne FillBattleBoxLoop40
    inc.b feRow
    inc.b feRow
    pla
    dec a
    bne FillBattleBoxLoop24
    lda.b feTextFlags
    and.b #$FA
    sta.b feTextFlags
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rts
FillBattleBoxEnd:
.ENDS

; Select copy, masked composition, shifted planes or inclusive OR.
.BANK 62 SLOT 0
.ORG $A814
.SECTION "DrawBattleFramePart" FORCE
DrawBattleFramePart:
    lda.b battleNoticeFlags
    bit.b #$04
    bne DrawBattleFramePartAt13
    bit.b #$60
    bne DrawBattleFramePartAt18
    bit.b #$80
    bne DrawBattleFramePartAt1D
    jsr.w CopyBattleFrame
    bra DrawBattleFramePartAt20
DrawBattleFramePartAt13:
    jsr.w MaskBattleFrame
    bra DrawBattleFramePartAt20
DrawBattleFramePartAt18:
    jsr.w PrepareShiftedFrame
    bra DrawBattleFramePartAt20
DrawBattleFramePartAt1D:
    jsr.w OverlayBattleFrame
DrawBattleFramePartAt20:
    rts
DrawBattleFramePartEnd:
.ENDS

; Copy eight pairs of plane bytes from FE:F000 plus offset.
.BANK 62 SLOT 0
.ORG $A835
.SECTION "CopyBattleFrame" FORCE
CopyBattleFrame:
    ldx.b feBufferAddress
    stx.b feBufferPtr
    ldx.b feGlyphOffset
    ldy.w #$0000
    lda.b #$08
CopyBattleFrameLoop0B:
    pha
    lda.l $FEF000,x
    sta (feBufferPtr),y
    inx
    iny
    lda.l $FEF000,x
    sta (feBufferPtr),y
    inx
    iny
    pla
    dec a
    bne CopyBattleFrameLoop0B
    rts
CopyBattleFrameEnd:
.ENDS

; Combine both source planes for the first byte. Clear plane
; zero bits from the destination high byte before setting plane one.
.BANK 62 SLOT 0
.ORG $A856
.SECTION "MaskBattleFrame" FORCE
MaskBattleFrame:
    lda.b battleWorkA
    pha
    lda.b battleWorkB
    pha
    ldx.b feBufferAddress
    stx.b feBufferPtr
    ldx.b feGlyphOffset
    ldy.w #$0000
    lda.b #$08
MaskBattleFrameLoop11:
    pha
    lda.l $FEF000,x
    sta.b battleWorkA
    inx
    lda.l $FEF000,x
    sta.b battleWorkB
    inx
    lda.b battleWorkA
    ora.b battleWorkB
    sta (feBufferPtr),y
    iny
    lda.b battleWorkA
    eor.b #$FF
    sta.b battleWorkA
    lda (feBufferPtr),y
    and.b battleWorkA
    ora.b battleWorkB
    sta (feBufferPtr),y
    iny
    pla
    dec a
    bne MaskBattleFrameLoop11
    pla
    sta.b battleWorkB
    pla
    sta.b battleWorkA
    rts
MaskBattleFrameEnd:
.ENDS

; Duplicate eight row pairs for independent adjacent tile shifts.
.BANK 62 SLOT 0
.ORG $A897
.SECTION "PrepareShiftedFrame" FORCE
PrepareShiftedFrame:
    ldx.b feGlyphOffset
    lda.l $FEF000,x
    sta.w wFeInk
    sta.w wFeInkSpill
    lda.l $FEF001,x
    sta.w wFeOutline
    sta.w wFeOutlineSpill
    lda.l $FEF002,x
    sta.w $0A79
    sta.w $0A7A
    lda.l $FEF003,x
    sta.w $0A89
    sta.w $0A8A
    lda.l $FEF004,x
    sta.w $0A7B
    sta.w $0A7C
    lda.l $FEF005,x
    sta.w $0A8B
    sta.w $0A8C
    lda.l $FEF006,x
    sta.w $0A7D
    sta.w $0A7E
    lda.l $FEF007,x
    sta.w $0A8D
    sta.w $0A8E
    lda.l $FEF008,x
    sta.w $0A7F
    sta.w $0A80
    lda.l $FEF009,x
    sta.w $0A8F
    sta.w $0A90
    lda.l $FEF00A,x
    sta.w $0A81
    sta.w $0A82
    lda.l $FEF00B,x
    sta.w $0A91
    sta.w $0A92
    lda.l $FEF00C,x
    sta.w $0A83
    sta.w $0A84
    lda.l $FEF00D,x
    sta.w $0A93
    sta.w $0A94
    lda.l $FEF00E,x
    sta.w $0A85
    sta.w $0A86
    lda.l $FEF00F,x
    sta.w $0A95
    sta.w $0A96
    ldx.b feBufferAddress
    stx.b feBufferPtr
    jsr.w SelectBattleShift
    jsr.w CombineShiftedFrame
    rts
PrepareShiftedFrameEnd:
.ENDS

; D7 descriptors give right and left shifts. FF skips that tile.
; Merge the result with the existing planes.
.BANK 62 SLOT 0
.ORG $A944
.SECTION "CombineShiftedFrame" FORCE
CombineShiftedFrame:
    ldx.b feShiftOffset
    stx.b feShiftPtr
    lda.b #$D7
    sta.b feShiftBank
    ldy.w #$0000
    lda [feShiftPtr],y
    beq CombineShiftedFrameAt46
    cmp.b #$FF
    beq CombineShiftedFrameAt6D
CombineShiftedFrameLoop13:
    lsr.w wFeInk
    lsr.w $0A79
    lsr.w $0A7B
    lsr.w $0A7D
    lsr.w $0A7F
    lsr.w $0A81
    lsr.w $0A83
    lsr.w $0A85
    lsr.w wFeOutline
    lsr.w $0A89
    lsr.w $0A8B
    lsr.w $0A8D
    lsr.w $0A8F
    lsr.w $0A91
    lsr.w $0A93
    lsr.w $0A95
    dec a
    bne CombineShiftedFrameLoop13
CombineShiftedFrameAt46:
    ldx.w #$0000
    txy
CombineShiftedFrameLoop4A:
    lda (feBufferPtr),y
    ora.w wFeInk,x
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w wFeOutline,x
    sta (feBufferPtr),y
    iny
    inx
    inx
    cpx.w #$0010
    bne CombineShiftedFrameLoop4A
    rep #$20
    lda.b feBufferPtr
    clc
    adc.w #$0010
    sta.b feBufferPtr
    sep #$20
CombineShiftedFrameAt6D:
    ldy.w #$0001
    lda [feShiftPtr],y
    beq CombineShiftedFrameAtAB
    cmp.b #$FF
    beq CombineShiftedFrameAtC6
CombineShiftedFrameLoop78:
    asl.w wFeInkSpill
    asl.w $0A7A
    asl.w $0A7C
    asl.w $0A7E
    asl.w $0A80
    asl.w $0A82
    asl.w $0A84
    asl.w $0A86
    asl.w wFeOutlineSpill
    asl.w $0A8A
    asl.w $0A8C
    asl.w $0A8E
    asl.w $0A90
    asl.w $0A92
    asl.w $0A94
    asl.w $0A96
    dec a
    bne CombineShiftedFrameLoop78
CombineShiftedFrameAtAB:
    ldx.w #$0000
    txy
CombineShiftedFrameLoopAF:
    lda (feBufferPtr),y
    ora.w wFeInkSpill,x
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w wFeOutlineSpill,x
    sta (feBufferPtr),y
    iny
    inx
    inx
    cpx.w #$0010
    bne CombineShiftedFrameLoopAF
CombineShiftedFrameAtC6:
    rts
CombineShiftedFrameEnd:
.ENDS

; OR both planes with the existing eight rows.
.BANK 62 SLOT 0
.ORG $AA0B
.SECTION "OverlayBattleFrame" FORCE
OverlayBattleFrame:
    lda.b battleWorkA
    pha
    ldx.b feBufferAddress
    stx.b feBufferPtr
    ldx.b feGlyphOffset
    ldy.w #$0000
    lda.b #$08
OverlayBattleFrameLoop0E:
    pha
    lda (feBufferPtr),y
    sta.b battleWorkA
    lda.l $FEF000,x
    ora.b battleWorkA
    sta (feBufferPtr),y
    inx
    iny
    lda (feBufferPtr),y
    sta.b battleWorkA
    lda.l $FEF000,x
    ora.b battleWorkA
    sta (feBufferPtr),y
    inx
    iny
    pla
    dec a
    bne OverlayBattleFrameLoop0E
    pla
    sta.b battleWorkA
    rts
OverlayBattleFrameEnd:
.ENDS

; Repeat attribute changes across 70 two-column cells.
.BANK 62 SLOT 0
.ORG $AA3E
.SECTION "SetBattleTileStrip" FORCE
SetBattleTileStrip:
    lda.b feColumn
    pha
    jsr.w LocateBattleMap
    ldx.b feMapAddress
    stx.b feMapNext
    lda.b feTextFlags
    ora.b #$02
    sta.b feTextFlags
    lda.b feColumnCount
SetBattleTileStripLoop12:
    pha
    jsr.w SetBattleTileAttributes
    inc.b feColumn
    inc.b feColumn
    ldx.b feMapNext
    inx
    inx
    inx
    inx
    stx.b feMapNext
    pla
    dec a
    bne SetBattleTileStripLoop12
    lda.b feTextFlags
    and.b #$FD
    sta.b feTextFlags
    pla
    sta.b feColumn
    rtl
SetBattleTileStripEnd:
.ENDS

; Preserve priority and tile bits in a two by two map area.
.BANK 62 SLOT 0
.ORG $AA6E
.SECTION "SetBattleTileAttributes" FORCE
SetBattleTileAttributes:
    ldx.b feBufferPtr
    phx
    jsr.w LocateBattleMap
    ldx.b feMapAddress
    stx.b feBufferPtr
    rep #$20
    ldy.w #$0000
    lda (feBufferPtr),y
    and.w #$23FF
    ora.b feTileAttributes
    sta (feBufferPtr),y
    iny
    iny
    lda (feBufferPtr),y
    and.w #$23FF
    ora.b feTileAttributes
    sta (feBufferPtr),y
    lda.w #$0040
    tay
    lda (feBufferPtr),y
    and.w #$23FF
    ora.b feTileAttributes
    sta (feBufferPtr),y
    iny
    iny
    lda (feBufferPtr),y
    and.w #$23FF
    ora.b feTileAttributes
    sta (feBufferPtr),y
    sep #$20
    plx
    stx.b feBufferPtr
    rts
SetBattleTileAttributesEnd:
.ENDS

; Use command byte zero and the word at 60 to locate the pointer.
; Phase six moves it one column right.
.BANK 62 SLOT 0
.ORG $AAAF
.SECTION "LocateBattleCommand" FORCE
LocateBattleCommand:
    ldx.b battleResult
    phx
    ldy.w #$0000
    lda (battleCommand),y
    sta.b $5F
    ldx.b $60
    stx.b battleResult
    ldy.w #$0004
    lda (battleResult),y
    sec
    sbc.b #$02
    sta.b feBoxX
    lda.b battlePhase
    cmp.b #$06
    bne LocateBattleCommandAt20
    inc.b feBoxX
LocateBattleCommandAt20:
    ldy.w #$0003
    lda (battleResult),y
    sta.b feBoxY
    plx
    stx.b battleResult
    rts
LocateBattleCommandEnd:
.ENDS
