; Multiply each header nibble by 32 in byte arithmetic.
; The hardware product times two gives the plane size.
.BANK 63 SLOT 0
.ORG $06BC
.SECTION "ReadLayoutDimensions" FORCE
ReadLayoutDimensions:
    ldy.w #$0000
    lda [dpLayoutInput],y
    sta.b dpLayoutHeader
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w wMapRows
    lda.b dpLayoutHeader
    and.b #$F0
    asl a
    sta.w wMapColumns
    sta.l WRMPYA
    lda.w wMapRows
    sta.l WRMPYB
    rep #$20
    nop
    nop
    nop
    nop
    lda.l RDMPYL
    asl a
    sta.w wMapBytes
    sep #$20
    rts
ReadLayoutDimensionsEnd:
.ENDS

; Read the fill word and exclusive byte limit. Initialize
; the plane before processing overrides.
.BANK 63 SLOT 0
.ORG $06EF
.SECTION "DecodeFieldLayout" FORCE
DecodeFieldLayout:
    jsr.w ReadLayoutDimensions
    iny
    rep #$20
    lda [dpLayoutInput],y
    sta.w wMapFillWord
    iny
    iny
    lda [dpLayoutInput],y
    sta.b dpLayoutHeader
    iny
    iny
    sep #$20
    jsr.w FillLayoutPlane
    jsr.w RunLayoutCommands
    rts
DecodeFieldLayoutEnd:
.ENDS

; Same header, but keep existing tile words.
.BANK 63 SLOT 0
.ORG $070B
.SECTION "PatchFieldLayout" FORCE
PatchFieldLayout:
    jsr.w ReadLayoutDimensions
    iny
    rep #$20
    lda [dpLayoutInput],y
    sta.w wMapFillWord
    iny
    iny
    lda [dpLayoutInput],y
    sta.b dpLayoutHeader
    iny
    iny
    sep #$20
    jsr.w RunLayoutCommands
    rts
PatchFieldLayoutEnd:
.ENDS

; The leading word gives column and row. Control bytes
; ending in binary 11 use the upper six bits as a selector.
; Only thirteen vectors precede the next routine.
.BANK 63 SLOT 0
.ORG $0724
.SECTION "RunLayoutCommands" FORCE
RunLayoutCommands:
    rep #$20
CheckLayoutLimit:
    cpy.b dpLayoutHeader
    bcs ReadSingleLayoutTileAt13
    lda [dpLayoutInput],y
    sta.b dpLayoutX
    iny
    iny
    sep #$20
    lda [dpLayoutInput],y
    iny
    sta.b dpLayoutFlags
    and.b #$03
    cmp.b #$03
    bne ReadSingleLayoutTile
    lda.b dpLayoutFlags
    lsr a
    rep #$20
    and.w #$007E
    tax
    jmp (LayoutCommandJumps,x)
RunLayoutCommandsEnd:
.ENDS

; Otherwise combine the control and following byte with
; the tile high byte first. Values below 100 hex in the
; ten-bit index denote stamps.
.BANK 63 SLOT 0
.ORG $0749
.SECTION "ReadSingleLayoutTile" FORCE
ReadSingleLayoutTile:
    lda [dpLayoutInput],y
    iny
    sta.b dpLayoutTile
    rep #$20
    lda.b dpLayoutTile
    and.w #$03FF
    cmp.w #$0100
    bcc PlaceSingleStamp
    bra PlaceSingleTile
ReadSingleLayoutTileAt13:
    sep #$20
    rts
ReadSingleLayoutTileEnd:
.ENDS

; A palette override uses the high and low nibbles shifted
; into CGRAM fields. Register animation before expansion.
.BANK 63 SLOT 0
.ORG $075F
.SECTION "PlaceSingleStamp" FORCE
PlaceSingleStamp:
    lda.b dpLayoutTile
    sta.b dpLayoutStamp
    lda.b dpLayoutX
    xba
    sta.b dpLayoutRow
    sep #$20
    stz.b dpLayoutOldColor
    stz.b dpLayoutNewColor
    lda.b dpLayoutAttr
    and.b #$20
    beq PlaceSingleStampAt28
    lda [dpLayoutInput],y
    sta.b dpLayoutOldColor
    and.b #$0F
    asl a
    asl a
    sta.b dpLayoutNewColor
    lda.b dpLayoutOldColor
    lsr a
    lsr a
    and.b #$1C
    sta.b dpLayoutOldColor
    iny
PlaceSingleStampAt28:
    phy
    jsr.w CheckAnimatedStamp
    jsr.w PutLayoutStamp
    ply
    rep #$20
    jmp.w CheckLayoutLimit
PlaceSingleStampEnd:
.ENDS

; Strip the 0100 bias and draw with both steps equal to one.
.BANK 63 SLOT 0
.ORG $0794
.SECTION "PlaceSingleTile" FORCE
PlaceSingleTile:
    lda.b dpLayoutTile
    sec
    sbc.w #$0100
    sta.b dpLayoutTile
    lda.w #$0101
    sta.b dpLayoutWidth
    lda.w #$0101
    sta.b dpLayoutStepX
    stz.b dpLayoutStagger
    jmp.w DrawRawGrid
PlaceSingleTileEnd:
.ENDS

; Full width, height and both step bytes. Choose stamp or
; literal from the decoded index.
.BANK 63 SLOT 0
.ORG $07AB
.SECTION "PlaceSpacedStamps" FORCE
PlaceSpacedStamps:
    jsr.w ReadGridParameters
    stz.b dpLayoutStagger
SelectGridWriter:
    lda.b dpLayoutTile
    and.w #$03FF
    cmp.w #$0100
    bcc PlaceSpacedStampsAt1A
    lda.b dpLayoutTile
    sec
    sbc.w #$0100
    sta.b dpLayoutTile
    jmp.w DrawRawGrid
PlaceSpacedStampsAt1A:
    jmp.w DrawLayoutGrid
PlaceSpacedStampsEnd:
.ENDS

; Nibbles for both dimensions and both steps.
.BANK 63 SLOT 0
.ORG $07C8
.SECTION "PlacePackedGrid" FORCE
PlacePackedGrid:
    jsr.w ReadPackedParameters
    stz.b dpLayoutStagger
    bra SelectGridWriter
PlacePackedGridEnd:
.ENDS

; Byte dimensions and nibble steps.
.BANK 63 SLOT 0
.ORG $07CF
.SECTION "PlaceMixedGrid" FORCE
PlaceMixedGrid:
    jsr.w ReadMixedParameters
    stz.b dpLayoutStagger
    bra SelectGridWriter
PlaceMixedGridEnd:
.ENDS

; Offset alternate rows by half the X step. Halve Y step.
.BANK 63 SLOT 0
.ORG $07D6
.SECTION "PlaceStaggeredGrid" FORCE
PlaceStaggeredGrid:
    jsr.w ReadGridParameters
    sep #$20
    lda.b dpLayoutStepX
    lsr a
    sta.b dpLayoutStagger
    lsr.b dpLayoutStepY
    rep #$20
    bra SelectGridWriter
PlaceStaggeredGridEnd:
.ENDS

; Compact dimensions and steps, same staggering.
.BANK 63 SLOT 0
.ORG $07E6
.SECTION "PlacePackedStagger" FORCE
PlacePackedStagger:
    jsr.w ReadPackedParameters
    sep #$20
    lda.b dpLayoutStepX
    lsr a
    sta.b dpLayoutStagger
    lsr.b dpLayoutStepY
    rep #$20
    bra SelectGridWriter
PlacePackedStaggerEnd:
.ENDS

; Byte dimensions with packed staggered step.
.BANK 63 SLOT 0
.ORG $07F6
.SECTION "PlaceMixedStagger" FORCE
PlaceMixedStagger:
    jsr.w ReadMixedParameters
    sep #$20
    lda.b dpLayoutStepX
    lsr a
    sta.b dpLayoutStagger
    lsr.b dpLayoutStepY
    rep #$20
    bra SelectGridWriter
PlaceMixedStaggerEnd:
.ENDS

; Length then step vector and big-endian tile word.
.BANK 63 SLOT 0
.ORG $0806
.SECTION "ReadLayoutLine" FORCE
ReadLayoutLine:
    sep #$20
    lda [dpLayoutInput],y
    inc a
    sta.b dpLayoutWidth
    iny
    rep #$20
    lda [dpLayoutInput],y
    clc
    adc.w #$0101
    sta.b dpLayoutStepX
    iny
    iny
    lda [dpLayoutInput],y
    xba
    sta.b dpLayoutTile
    iny
    iny
SelectLineWriter:
    lda.b dpLayoutTile
    and.w #$03FF
    cmp.w #$0100
    bcc ReadLayoutLineAt30
    lda.b dpLayoutTile
    sec
    sbc.w #$0100
    sta.b dpLayoutTile
    jmp.w DrawRawLine
ReadLayoutLineAt30:
    jmp.w DrawLayoutLine
ReadLayoutLineEnd:
.ENDS

; Length then packed steps, horizontal in the upper nibble.
.BANK 63 SLOT 0
.ORG $0839
.SECTION "ReadCompactLine" FORCE
ReadCompactLine:
    sep #$20
    lda [dpLayoutInput],y
    inc a
    sta.b dpLayoutWidth
    iny
    lda [dpLayoutInput],y
    sta.b dpLayoutStepX
    and.b #$0F
    inc a
    sta.b dpLayoutStepY
    lda.b dpLayoutStepX
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    sta.b dpLayoutStepX
    iny
    rep #$20
    lda [dpLayoutInput],y
    xba
    sta.b dpLayoutTile
    iny
    iny
    jmp.w SelectLineWriter
ReadCompactLineEnd:
.ENDS

; Negate the unpacked horizontal increment.
.BANK 63 SLOT 0
.ORG $0860
.SECTION "ReadReverseLine" FORCE
ReadReverseLine:
    sep #$20
    lda [dpLayoutInput],y
    inc a
    sta.b dpLayoutWidth
    iny
    lda [dpLayoutInput],y
    sta.b dpLayoutStepX
    and.b #$0F
    inc a
    sta.b dpLayoutStepY
    lda.b dpLayoutStepX
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    eor.b #$FF
    inc a
    sta.b dpLayoutStepX
    iny
    rep #$20
    lda [dpLayoutInput],y
    xba
    sta.b dpLayoutTile
    iny
    iny
    jmp.w SelectLineWriter
ReadReverseLineEnd:
.ENDS

; Full byte dimensions and unit steps.
.BANK 63 SLOT 0
.ORG $088A
.SECTION "ReadLayoutRectangle" FORCE
ReadLayoutRectangle:
    rep #$20
    lda [dpLayoutInput],y
    clc
    adc.w #$0101
    sta.b dpLayoutWidth
    iny
    iny
SetUnitLayoutSteps:
    lda.w #$0101
    sta.b dpLayoutStepX
    stz.b dpLayoutStagger
    lda [dpLayoutInput],y
    xba
    iny
    iny
    sta.b dpLayoutTile
    jmp.w SelectGridWriter
ReadLayoutRectangleEnd:
.ENDS

; Packed dimensions and unit steps.
.BANK 63 SLOT 0
.ORG $08A7
.SECTION "ReadCompactRectangle" FORCE
ReadCompactRectangle:
    sep #$20
    lda [dpLayoutInput],y
    iny
    sta.b dpLayoutWidth
    and.b #$0F
    inc a
    sta.b dpLayoutHeight
    lda.b dpLayoutWidth
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    sta.b dpLayoutWidth
    rep #$20
    bra SetUnitLayoutSteps
ReadCompactRectangleEnd:
.ENDS

; Packed dimensions followed by the destination pair.
.BANK 63 SLOT 0
.ORG $08C0
.SECTION "ReadCompactCopy" FORCE
ReadCompactCopy:
    sep #$20
    lda [dpLayoutInput],y
    iny
    sta.b dpLayoutWidth
    and.b #$0F
    inc a
    sta.b dpLayoutHeight
    lda.b dpLayoutWidth
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    sta.b dpLayoutWidth
    rep #$20
    bra ReadCopyTarget
ReadCompactCopyEnd:
.ENDS

; Full dimensions. The initial coordinates are the source.
.BANK 63 SLOT 0
.ORG $08D9
.SECTION "CopyLayoutRectangle" FORCE
CopyLayoutRectangle:
    rep #$20
    lda [dpLayoutInput],y
    clc
    adc.w #$0101
    sta.b dpLayoutWidth
    iny
    iny
ReadCopyTarget:
    lda [dpLayoutInput],y
    sta.b dpLayoutStepX
    iny
    iny
    sep #$20
    jmp.w CopyMapCells
CopyLayoutRectangleEnd:
.ENDS

; Swap the coordinate bytes for stamp placement. Derive
; exclusive limits, handle wrapping near F0 and stagger rows.
.BANK 63 SLOT 0
.ORG $08F0
.SECTION "DrawLayoutGrid" FORCE
DrawLayoutGrid:
    lda.b dpLayoutTile
    sta.b dpLayoutStamp
    lda.b dpLayoutX
    xba
    sta.b dpLayoutRow
    sep #$20
    stz.b dpLayoutOldColor
    stz.b dpLayoutNewColor
    lda.b dpLayoutAttr
    and.b #$20
    beq DrawLayoutGridAt28
    lda [dpLayoutInput],y
    sta.b dpLayoutOldColor
    and.b #$0F
    asl a
    asl a
    sta.b dpLayoutNewColor
    lda.b dpLayoutOldColor
    lsr a
    lsr a
    and.b #$1C
    sta.b dpLayoutOldColor
    iny
DrawLayoutGridAt28:
    lda.b dpLayoutWidth
    clc
    adc.b dpLayoutX
    sta.b dpLayoutWidth
    lda.b dpLayoutHeight
    clc
    adc.b dpLayoutY
    sta.b dpLayoutHeight
    stz.b dpLayoutParity
DrawLayoutGridLoop38:
    lda.b dpLayoutWidth
    sta.b dpLayoutLimit
DrawLayoutGridLoop3C:
    rep #$20
    lda.b dpLayoutTile
    sta.b dpLayoutStamp
    sep #$20
    phy
    jsr.w CheckAnimatedStamp
    jsr.w PutLayoutStamp
    ply
    lda.b dpLayoutColumn
    clc
    adc.b dpLayoutStepX
    sta.b dpLayoutColumn
    lda.b dpLayoutLimit
    cmp.b #$F0
    bcs DrawLayoutGridAt61
    lda.b dpLayoutColumn
    cmp.b #$F0
    bcs DrawLayoutGridLoop3C
    bra DrawLayoutGridAt65
DrawLayoutGridAt61:
    lda.b dpLayoutColumn
    bpl DrawLayoutGridAt6B
DrawLayoutGridAt65:
    lda.b dpLayoutColumn
    cmp.b dpLayoutLimit
    bcc DrawLayoutGridLoop3C
DrawLayoutGridAt6B:
    lda.b dpLayoutX
    sta.b dpLayoutColumn
    inc.b dpLayoutParity
    lda.b #$01
    bit.b dpLayoutParity
    beq DrawLayoutGridAt7E
    lda.b dpLayoutColumn
    clc
    adc.b dpLayoutStagger
    sta.b dpLayoutColumn
DrawLayoutGridAt7E:
    lda.b dpLayoutRow
    clc
    adc.b dpLayoutStepY
    sta.b dpLayoutRow
    lda.b dpLayoutHeight
    cmp.b #$F0
    bcs DrawLayoutGridAt93
    lda.b dpLayoutRow
    cmp.b #$F0
    bcs DrawLayoutGridLoop38
    bra DrawLayoutGridAt97
DrawLayoutGridAt93:
    lda.b dpLayoutRow
    bpl DrawLayoutGridAt9D
DrawLayoutGridAt97:
    lda.b dpLayoutRow
    cmp.b dpLayoutHeight
    bcc DrawLayoutGridLoop38
DrawLayoutGridAt9D:
    rep #$20
    jmp.w CheckLayoutLimit
DrawLayoutGridEnd:
.ENDS

; Repeat a stamp for the specified count, adding the
; two deltas independently in byte arithmetic.
.BANK 63 SLOT 0
.ORG $0992
.SECTION "DrawLayoutLine" FORCE
DrawLayoutLine:
    lda.b dpLayoutTile
    sta.b dpLayoutStamp
    lda.b dpLayoutX
    xba
    sta.b dpLayoutRow
    sep #$20
    stz.b dpLayoutOldColor
    stz.b dpLayoutNewColor
    lda.b dpLayoutAttr
    and.b #$20
    beq DrawLayoutLineAt28
    lda [dpLayoutInput],y
    sta.b dpLayoutOldColor
    and.b #$0F
    asl a
    asl a
    sta.b dpLayoutNewColor
    lda.b dpLayoutOldColor
    lsr a
    lsr a
    and.b #$1C
    sta.b dpLayoutOldColor
    iny
DrawLayoutLineAt28:
    rep #$20
    lda.b dpLayoutTile
    sta.b dpLayoutStamp
    sep #$20
    phy
    jsr.w CheckAnimatedStamp
    jsr.w PutLayoutStamp
    ply
    lda.b dpLayoutColumn
    clc
    adc.b dpLayoutStepX
    sta.b dpLayoutColumn
    lda.b dpLayoutRow
    clc
    adc.b dpLayoutStepY
    sta.b dpLayoutRow
    dec.b dpLayoutWidth
    bne DrawLayoutLineAt28
    rep #$20
    jmp.w CheckLayoutLimit
DrawLayoutLineEnd:
.ENDS

; Fill a stepped rectangle with a literal tile.
.BANK 63 SLOT 0
.ORG $09E1
.SECTION "DrawRawGrid" FORCE
DrawRawGrid:
    sep #$20
    lda.b dpLayoutWidth
    clc
    adc.b dpLayoutX
    sta.b dpLayoutWidth
    lda.b dpLayoutHeight
    clc
    adc.b dpLayoutY
    sta.b dpLayoutHeight
    stz.b dpLayoutParity
    lda.b dpLayoutX
    sta.b dpLayoutStartX
DrawRawGridLoop16:
    lda.b dpLayoutWidth
    sta.b dpLayoutLimit
DrawRawGridLoop1A:
    jsr.w WriteRawMapCell
    lda.b dpLayoutX
    clc
    adc.b dpLayoutStepX
    sta.b dpLayoutX
    cmp.b dpLayoutLimit
    bcc DrawRawGridLoop1A
    lda.b dpLayoutStartX
    sta.b dpLayoutX
    inc.b dpLayoutParity
    lda.b #$01
    bit.b dpLayoutParity
    beq DrawRawGridAt3B
    lda.b dpLayoutX
    clc
    adc.b dpLayoutStagger
    sta.b dpLayoutX
DrawRawGridAt3B:
    lda.b dpLayoutY
    clc
    adc.b dpLayoutStepY
    sta.b dpLayoutY
    cmp.b dpLayoutHeight
    bcc DrawRawGridLoop16
    rep #$20
    jmp.w CheckLayoutLimit
DrawRawGridEnd:
.ENDS

; Compute the 7F word offset using the current plane width.
; Preserve the extra height addition on the out-of-range path.
.BANK 63 SLOT 0
.ORG $0A2C
.SECTION "WriteRawMapCell" FORCE
WriteRawMapCell:
    lda.b dpLayoutY
    cmp.w wMapRows
    bcc WriteRawMapCellAt0B
    clc
    adc.w wMapRows
WriteRawMapCellAt0B:
    sta.l WRMPYA
    lda.w wMapColumns
    sta.l WRMPYB
    tdc
    lda.b dpLayoutX
    rep #$20
    clc
    adc.l RDMPYL
    asl a
    clc
    adc.b dpMapDestination
    tax
    lda.b dpLayoutTile
    sta.l $7F0000,x
    sep #$20
    rts
WriteRawMapCellEnd:
.ENDS

; Iterate rows and columns in forward order. Aliased
; rectangles can see words written by earlier iterations.
.BANK 63 SLOT 0
.ORG $0A5A
.SECTION "CopyMapCells" FORCE
CopyMapCells:
    sep #$20
    lda.b dpLayoutWidth
    clc
    adc.b dpLayoutX
    sta.b dpLayoutWidth
    lda.b dpLayoutHeight
    clc
    adc.b dpLayoutY
    sta.b dpLayoutHeight
    stz.b dpLayoutParity
    lda.b dpLayoutX
    sta.b dpLayoutStartX
    lda.b dpLayoutStepX
    sta.b dpLayoutStagger
CopyMapCellsLoop1A:
    lda.b dpLayoutWidth
    sta.b dpLayoutLimit
CopyMapCellsLoop1E:
    jsr.w CopyMapCell
    inc.b dpLayoutX
    inc.b dpLayoutStepX
    lda.b dpLayoutX
    cmp.b dpLayoutLimit
    bcc CopyMapCellsLoop1E
    lda.b dpLayoutStartX
    sta.b dpLayoutX
    lda.b dpLayoutStagger
    sta.b dpLayoutStepX
    inc.b dpLayoutStepY
    inc.b dpLayoutY
    lda.b dpLayoutY
    cmp.b dpLayoutHeight
    bcc CopyMapCellsLoop1A
    rep #$20
    jmp.w CheckLayoutLimit
CopyMapCellsEnd:
.ENDS

; Read at (93,94) then store at (AE,AF). Both offsets
; use the same word plane base and byte width.
.BANK 63 SLOT 0
.ORG $0A9C
.SECTION "CopyMapCell" FORCE
CopyMapCell:
    lda.b dpLayoutY
    sta.l WRMPYA
    lda.w wMapColumns
    sta.l WRMPYB
    lda.b dpLayoutOutputBank
    sta.b dpLayoutCellBank
    tdc
    lda.b dpLayoutX
    rep #$20
    clc
    adc.l RDMPYL
    asl a
    clc
    adc.b dpMapDestination
    sta.b dpLayoutScratch
    lda [dpLayoutScratch]
    sta.b dpLayoutScratch
    sep #$20
    lda.b dpLayoutStepY
    sta.l WRMPYA
    lda.w wMapColumns
    sta.l WRMPYB
    tdc
    lda.b dpLayoutStepX
    rep #$20
    clc
    adc.l RDMPYL
    asl a
    clc
    adc.b dpMapDestination
    tax
    lda.b dpLayoutScratch
    sta.l $7F0000,x
    sep #$20
    rts
CopyMapCellEnd:
.ENDS

; Step both coordinates for each literal word.
.BANK 63 SLOT 0
.ORG $0AE8
.SECTION "DrawRawLine" FORCE
DrawRawLine:
    sep #$20
DrawRawLineLoop02:
    jsr.w WriteRawMapCell
    lda.b dpLayoutX
    clc
    adc.b dpLayoutStepX
    sta.b dpLayoutX
    lda.b dpLayoutY
    clc
    adc.b dpLayoutStepY
    sta.b dpLayoutY
    dec.b dpLayoutWidth
    bne DrawRawLineLoop02
    rep #$20
    jmp.w CheckLayoutLimit
DrawRawLineEnd:
.ENDS

; Two pairs of byte parameters incremented as whole words,
; then the byte-swapped tile value.
.BANK 63 SLOT 0
.ORG $0B04
.SECTION "ReadGridParameters" FORCE
ReadGridParameters:
    lda [dpLayoutInput],y
    clc
    adc.w #$0101
    sta.b dpLayoutWidth
    iny
    iny
    lda [dpLayoutInput],y
    clc
    adc.w #$0101
    sta.b dpLayoutStepX
    iny
    iny
    lda [dpLayoutInput],y
    xba
    sta.b dpLayoutTile
    iny
    iny
    rts
ReadGridParametersEnd:
.ENDS

; Separate size increments with step nibbles plus one.
.BANK 63 SLOT 0
.ORG $0B20
.SECTION "ReadMixedParameters" FORCE
ReadMixedParameters:
    lda [dpLayoutInput],y
    sta.b dpLayoutWidth
    iny
    iny
    sep #$20
    inc.b dpLayoutWidth
    inc.b dpLayoutHeight
    lda [dpLayoutInput],y
    sta.b dpLayoutStepX
    and.b #$0F
    inc a
    sta.b dpLayoutStepY
    lsr.b dpLayoutStepX
    lsr.b dpLayoutStepX
    lsr.b dpLayoutStepX
    lsr.b dpLayoutStepX
    inc.b dpLayoutStepX
    rep #$20
    iny
    lda [dpLayoutInput],y
    xba
    sta.b dpLayoutTile
    iny
    iny
    rts
ReadMixedParametersEnd:
.ENDS

; Unpack width, height and both steps from two bytes.
.BANK 63 SLOT 0
.ORG $0B4A
.SECTION "ReadPackedParameters" FORCE
ReadPackedParameters:
    sep #$20
    lda [dpLayoutInput],y
    sta.b dpLayoutWidth
    and.b #$0F
    inc a
    sta.b dpLayoutHeight
    lsr.b dpLayoutWidth
    lsr.b dpLayoutWidth
    lsr.b dpLayoutWidth
    lsr.b dpLayoutWidth
    inc.b dpLayoutWidth
    iny
    lda [dpLayoutInput],y
    sta.b dpLayoutStepX
    and.b #$0F
    inc a
    sta.b dpLayoutStepY
    lsr.b dpLayoutStepX
    lsr.b dpLayoutStepX
    lsr.b dpLayoutStepX
    lsr.b dpLayoutStepX
    inc.b dpLayoutStepX
    iny
    rep #$20
    lda [dpLayoutInput],y
    xba
    sta.b dpLayoutTile
    iny
    iny
    rts
ReadPackedParametersEnd:
.ENDS
