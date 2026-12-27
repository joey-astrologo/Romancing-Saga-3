; When the low ten bits denote a literal, subtract the
; bias and repeat the first word through the whole 7F plane
; with an overlapping MVN. Otherwise tile a stamp.
.BANK 63 SLOT 0
.ORG $0B98
.SECTION "FillLayoutPlane" FORCE
FillLayoutPlane:
    phy
    rep #$20
    lda.w wMapFillWord
    and.w #$03FF
    cmp.w #$0100
    bcs FillLayoutPlaneAt15
    jsr.w MeasureLayoutStamp
FillLayoutPlaneLoop11:
    sep #$20
    ply
    rts
FillLayoutPlaneAt15:
    lda.w wMapFillWord
    sec
    sbc.w #$0100
    sta [dpMapDestination]
    phb
    ldx.b dpMapDestination
    txy
    iny
    iny
    lda.w wMapBytes
    dec a
    dec a
    dec a
    mvn $7F,$7F
    plb
    bra FillLayoutPlaneLoop11
FillLayoutPlaneEnd:
.ENDS

; For layer two adjust the ID using the first remap pair.
; Scan every packed XY nibble in the definition, computing
; the four bounds. Divide rounding up to cover the plane.
.BANK 63 SLOT 0
.ORG $0BC8
.SECTION "MeasureLayoutStamp" FORCE
MeasureLayoutStamp:
    sep #$20
    lda.b dpMapLayer
    cmp.b #$02
    bne MeasureLayoutStampAt18
    tdc
    lda.w wMapFillWord
    sec
    sbc.w wBlockCutA
    clc
    adc.w wBlockBaseA
    rep #$20
    bra MeasureLayoutStampAt1E
MeasureLayoutStampAt18:
    tdc
    lda.w wMapFillWord
    rep #$20
MeasureLayoutStampAt1E:
    asl a
    tax
    lda.w wBlockDirectory,x
    clc
    adc.w #$2400
    sta.b dpFillList
    sep #$20
    ldy.w #$0000
    lda (dpFillList),y
    sta.b dpFillLeft
    stz.b dpFillMaxX
    stz.b dpFillMaxY
    lda.b #$0F
    sta.b dpFillMinX
    sta.b dpFillMinY
MeasureLayoutStampLoop3C:
    iny
    iny
    iny
    lda (dpFillList),y
    sta.b dpFillPosition
    and.b #$0F
    cmp.b dpFillMaxY
    bcc MeasureLayoutStampAt4B
    sta.b dpFillMaxY
MeasureLayoutStampAt4B:
    cmp.b dpFillMinY
    bcs MeasureLayoutStampAt51
    sta.b dpFillMinY
MeasureLayoutStampAt51:
    lda.b dpFillPosition
    lsr a
    lsr a
    lsr a
    lsr a
    cmp.b dpFillMaxX
    bcc MeasureLayoutStampAt5D
    sta.b dpFillMaxX
MeasureLayoutStampAt5D:
    cmp.b dpFillMinX
    bcs MeasureLayoutStampAt63
    sta.b dpFillMinX
MeasureLayoutStampAt63:
    lda.b dpFillLeft
    beq MeasureLayoutStampAt6B
    dec.b dpFillLeft
    bra MeasureLayoutStampLoop3C
MeasureLayoutStampAt6B:
    lda.b dpFillMaxX
    sec
    sbc.b dpFillMinX
    inc a
    sta.b dpFillMaxX
    lda.w wMapColumns
    sta.l WRDIVL
    lda.b #$00
    sta.l WRDIVH
    lda.b dpFillMaxX
    sta.l WRDIVB
    lda.b dpFillMaxY
    sec
    sbc.b dpFillMinY
    inc a
    sta.b dpFillMaxY
    lda.b dpFillMinX
    eor.b #$FF
    inc a
    sta.b dpFillOriginX
    lda.l $004214
    sta.b dpFillColumns
    lda.l RDMPYL
    beq MeasureLayoutStampAtA3
    inc.b dpFillColumns
MeasureLayoutStampAtA3:
    lda.w wMapRows
    sta.l WRDIVL
    lda.b #$00
    sta.l WRDIVH
    lda.b dpFillMaxY
    sta.l WRDIVB
    lda.b dpFillMinY
    eor.b #$FF
    inc a
    sta.b dpFillOriginY
    sta.b dpLayoutRow
    nop
    nop
    lda.l $004214
    sta.b dpFillRows
    lda.l RDMPYL
    beq TileLayoutStamp
    inc.b dpFillRows
MeasureLayoutStampEnd:
.ENDS

; Repeat from the negated minimum corner in steps equal to
; the bounding box. Restore A16 for the caller.
.BANK 63 SLOT 0
.ORG $0C97
.SECTION "TileLayoutStamp" FORCE
TileLayoutStamp:
    lda.b dpFillOriginX
    sta.b dpLayoutColumn
    lda.b dpFillColumns
    sta.b dpFillAcross
TileLayoutStampLoop08:
    lda.w wMapFillWord
    sta.b dpLayoutStamp
    stz.b dpLayoutAttr
    jsr.w PutLayoutStamp
    lda.b dpLayoutColumn
    clc
    adc.b dpFillMaxX
    sta.b dpLayoutColumn
    dec.b dpFillAcross
    bne TileLayoutStampLoop08
    lda.b dpLayoutRow
    clc
    adc.b dpFillMaxY
    sta.b dpLayoutRow
    dec.b dpFillRows
    bne TileLayoutStamp
    rep #$20
    rts
TileLayoutStampEnd:
.ENDS

; Apply the larger eligible nonzero remap threshold first.
; The two directory words are offsets into the same pool.
.BANK 63 SLOT 0
.ORG $0CC2
.SECTION "PutLayoutStamp" FORCE
PutLayoutStamp:
    lda.w wBlockCutA
    beq PutLayoutStampAt3C
    cmp.w wBlockCutB
    bcs PutLayoutStampAt46
PutLayoutStampLoop0A:
    lda.w wBlockCutB
    beq PutLayoutStampAt23
    cmp.b dpLayoutStamp
    beq PutLayoutStampAt15
    bcs PutLayoutStampAt23
PutLayoutStampAt15:
    lda.b dpLayoutStamp
    sec
    sbc.w wBlockCutB
    clc
    adc.w wBlockBaseB
    sta.b dpLayoutStamp
    bra FindLayoutStamp
PutLayoutStampAt23:
    lda.w wBlockCutA
    beq FindLayoutStamp
    cmp.b dpLayoutStamp
    beq PutLayoutStampAt2E
    bcs FindLayoutStamp
PutLayoutStampAt2E:
    lda.b dpLayoutStamp
    sec
    sbc.w wBlockCutA
    clc
    adc.w wBlockBaseA
    sta.b dpLayoutStamp
    bra FindLayoutStamp
PutLayoutStampAt3C:
    lda.w wBlockCutB
    beq FindLayoutStamp
    cmp.w wBlockCutA
    bcs PutLayoutStampLoop0A
PutLayoutStampAt46:
    lda.w wBlockCutA
    beq PutLayoutStampAt5F
    cmp.b dpLayoutStamp
    beq PutLayoutStampAt51
    bcs PutLayoutStampAt5F
PutLayoutStampAt51:
    lda.b dpLayoutStamp
    sec
    sbc.w wBlockCutA
    clc
    adc.w wBlockBaseA
    sta.b dpLayoutStamp
    bra FindLayoutStamp
PutLayoutStampAt5F:
    lda.w wBlockCutB
    beq FindLayoutStamp
    cmp.b dpLayoutStamp
    beq PutLayoutStampAt6A
    bcs FindLayoutStamp
PutLayoutStampAt6A:
    lda.b dpLayoutStamp
    sec
    sbc.w wBlockCutB
    clc
    adc.w wBlockBaseB
    sta.b dpLayoutStamp
FindLayoutStamp:
    lda.b dpLayoutOutputBank
    sta.b dpLayoutCellBank
    tdc
    lda.b dpLayoutStamp
    rep #$20
    asl a
    tax
    lda.w wBlockDirectory,x
    clc
    adc.w #$2400
    sta.b dpLayoutList
    lda.w wBlockTerrain,x
    clc
    adc.w #$2400
    sta.b dpStampTerrain
    sep #$20
    ldy.w #$0000
    lda (dpLayoutList),y
    sta.b dpLayoutLeft
PutLayoutStampEnd:
.ENDS

; Each triple has a tile word and XY nibbles. Reflect the
; offsets in a 16 by 16 box using the two flip flags. Wrap
; X and skip the negative Y margin.
.BANK 63 SLOT 0
.ORG $0D5E
.SECTION "WriteLayoutStampCell" FORCE
WriteLayoutStampCell:
    iny
    iny
    iny
    lda (dpLayoutList),y
    sta.b dpLayoutOffset
    lda.b dpLayoutAttr
    bit.b #$80
    beq WriteLayoutStampCellAt13
    lda.b dpLayoutOffset
    eor.b #$0F
    sta.b dpLayoutOffset
WriteLayoutStampCellAt13:
    lda.b dpLayoutAttr
    bit.b #$40
    beq WriteLayoutStampCellAt1F
    lda.b dpLayoutOffset
    eor.b #$F0
    sta.b dpLayoutOffset
WriteLayoutStampCellAt1F:
    lda.b dpLayoutOffset
    and.b #$0F
    clc
    adc.b dpLayoutRow
    cmp.w wMapRows
    bcc WriteLayoutStampCellAt38
    cmp.b #$F0
    bcs WriteLayoutStampCellAt35
    sec
    sbc.w wMapRows
    bra WriteLayoutStampCellAt38
WriteLayoutStampCellAt35:
    jmp.w NextStampCell
WriteLayoutStampCellAt38:
    sta.l WRMPYA
    lda.w wMapWidth
    sta.l WRMPYB
    tdc
    lda.b dpLayoutOffset
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.b dpLayoutColumn
WriteLayoutStampCellLoop4D:
    cmp.b #$F0
    bcs WriteLayoutStampCellAt5C
    cmp.w wMapColumns
    bcc StoreLayoutStampCell
    sec
    sbc.w wMapColumns
    bra WriteLayoutStampCellLoop4D
WriteLayoutStampCellAt5C:
    cmp.w wMapColumns
    bcc StoreLayoutStampCell
    clc
    adc.w wMapColumns
    bra WriteLayoutStampCellAt5C
WriteLayoutStampCellEnd:
.ENDS

; Use primary stride to write non-FF terrain IDs and the
; current plane stride for words. XOR flip bits, replacing
; the palette only on a matching nonzero override.
.BANK 63 SLOT 0
.ORG $0DC5
.SECTION "StoreLayoutStampCell" FORCE
StoreLayoutStampCell:
    rep #$20
    sta.b dpStampColumn
    clc
    adc.l RDMPYL
    clc
    adc.b dpTileGrid
    tax
    sep #$20
    lda (dpStampTerrain)
    cmp.b #$FF
    beq StoreLayoutStampCellAt19
    sta.l $7F0000,x
StoreLayoutStampCellAt19:
    lda.w wMapColumns
    sta.l WRMPYB
    rep #$20
    inc.b dpStampTerrain
    lda.b dpStampColumn
    clc
    adc.l RDMPYL
    asl a
    clc
    adc.b dpMapDestination
    tax
    dey
    dey
    lda.b dpLayoutOldColor
    beq StoreLayoutStampCellAt66
    lda (dpLayoutList),y
    sep #$20
    xba
    and.b #$1C
    cmp.b dpLayoutOldColor
    bne StoreLayoutStampCellAt64
    rep #$20
    lda.b dpLayoutStamp
    and.w #$C000
    eor (dpLayoutList),y
    and.w #$E3FF
    sta.l $7F0000,x
    sep #$20
    lda.b dpLayoutNewColor
    xba
    lda.b #$00
    rep #$20
    ora.l $7F0000,x
    sta.l $7F0000,x
    bra StoreLayoutStampCellAt71
StoreLayoutStampCellAt64:
    rep #$20
StoreLayoutStampCellAt66:
    lda.b dpLayoutStamp
    and.w #$C000
    eor (dpLayoutList),y
    sta.l $7F0000,x
StoreLayoutStampCellAt71:
    iny
    iny
    sep #$20
NextStampCell:
    lda.b dpLayoutLeft
    beq StoreLayoutStampCellAt7E
    dec.b dpLayoutLeft
    jmp.w WriteLayoutStampCell
StoreLayoutStampCellAt7E:
    rts
StoreLayoutStampCellEnd:
.ENDS
