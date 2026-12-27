; Clear the cell grid unless patching. Read a byte length,
; then mask and coordinate pairs. Bit zero selects sizes as
; nibbles plus one instead of separate bytes.
.BANK 63 SLOT 0
.ORG $144A
.SECTION "DecodeFieldFlags" FORCE
DecodeFieldFlags:
    rep #$20
    lda.b dpMapCells
    sta.b dpMapDestination
    lda [dpLayoutInput]
    sta.b dpFlagBytes
    sep #$20
    lda.b #$7F
    sta.b dpLayoutOutputBank
    jsr.w ClearFieldGrid
    ldy.w #$0002
DecodeFieldFlagsLoop16:
    rep #$20
    lda.b dpFlagBytes
    sep #$20
    beq InitFieldTerrain
    lda [dpLayoutInput],y
    sta.b dpFlagMask
    iny
    rep #$20
    dec.b dpFlagBytes
    lda [dpLayoutInput],y
    sta.b dpFlagColumn
    iny
    iny
    dec.b dpFlagBytes
    dec.b dpFlagBytes
    sep #$20
    lda.b dpFlagMask
    bit.b #$01
    bne DecodeFieldFlagsAt49
    rep #$20
    lda [dpLayoutInput],y
    sta.b dpFlagWidth
    iny
    iny
    dec.b dpFlagBytes
    dec.b dpFlagBytes
    sep #$20
    bra DecodeFieldFlagsAt60
DecodeFieldFlagsAt49:
    lda [dpLayoutInput],y
    sta.b dpFlagWidth
    iny
    rep #$20
    dec.b dpFlagBytes
    sep #$20
    and.b #$0F
    sta.b dpFlagHeight
    lsr.b dpFlagWidth
    lsr.b dpFlagWidth
    lsr.b dpFlagWidth
    lsr.b dpFlagWidth
DecodeFieldFlagsAt60:
    inc.b dpFlagWidth
    inc.b dpFlagHeight
    jsr.w ToggleFieldRectangle
    bra DecodeFieldFlagsLoop16
DecodeFieldFlagsEnd:
.ENDS

; Initialize terrain from the next byte when enabled. Save
; the pointer including this byte for the second pass.
.BANK 63 SLOT 0
.ORG $14B3
.SECTION "InitFieldTerrain" FORCE
InitFieldTerrain:
    rep #$20
    lda.b dpTileGrid
    sta.b dpMapDestination
    sep #$20
    lda.b #$7F
    sta.b dpLayoutOutputBank
    lda [dpLayoutInput],y
    sta.b dpTerrainFill
    jsr.w FillFieldGrid
    rep #$20
    tya
    clc
    adc.b dpLayoutInput
    sta.w wTerrainStream
    sep #$20
    lda.b dpLayoutBank
    sta.w wTerrainStreamBank
    rts
InitFieldTerrainEnd:
.ENDS

; Read fill and alternate values. If equal the next byte
; gives the second value. Alternate runs between writes and
; skips, preserving stamp updates on skipped cells.
.BANK 63 SLOT 0
.ORG $14D7
.SECTION "DecodeFieldTerrain" FORCE
DecodeFieldTerrain:
    rep #$20
    lda.b dpTileGrid
    sta.b dpMapDestination
    lda.w wTerrainStream
    sta.b dpLayoutInput
    lda.w wPlaneCells
    lsr a
    sta.b dpTerrainRemaining
    sep #$20
    lda.w wTerrainStreamBank
    sta.b dpLayoutBank
    lda.b #$7F
    sta.b dpLayoutOutputBank
    ldy.w #$0000
    lda [dpLayoutInput],y
    sta.b dpTerrainFill
    iny
    lda [dpLayoutInput],y
    sta.b dpTerrainAlternate
    sta.b dpTerrainValue
    iny
    cmp.b dpTerrainFill
    bne DecodeFieldTerrainAt34
    lda [dpLayoutInput],y
    sta.b dpTerrainAlternate
    iny
DecodeFieldTerrainAt34:
    lda [dpLayoutInput],y
    beq ApplyTerrainRunAt31
DecodeFieldTerrainEnd:
.ENDS

; FF introduces a word count. A zero replaces the alternate
; value, followed by another zero for early termination.
.BANK 63 SLOT 0
.ORG $150F
.SECTION "ReadTerrainRun" FORCE
ReadTerrainRun:
    lda [dpLayoutInput],y
    beq ReadTerrainRunAt18
    stz.b dpTerrainRunHi
    sta.b dpTerrainRun
    cmp.b #$FF
    bne ApplyTerrainRun
    iny
    rep #$20
    lda [dpLayoutInput],y
    sta.b dpTerrainRun
    sep #$20
    iny
    bra ApplyTerrainRun
ReadTerrainRunAt18:
    iny
    lda [dpLayoutInput],y
    sta.b dpTerrainValue
    sta.b dpTerrainAlternate
    iny
    bra DecodeFieldTerrainAt34
ReadTerrainRunEnd:
.ENDS

; Advance the output even on a skip. An explicit FF value
; writes the fill byte. Stop after half the plane byte count.
.BANK 63 SLOT 0
.ORG $1531
.SECTION "ApplyTerrainRun" FORCE
ApplyTerrainRun:
    iny
ApplyTerrainRunLoop01:
    lda.b dpTerrainValue
    cmp.b dpTerrainFill
    beq ApplyTerrainRunAt0F
    cmp.b #$FF
    bne ApplyTerrainRunAt0D
    lda.b dpTerrainFill
ApplyTerrainRunAt0D:
    sta [dpMapDestination]
ApplyTerrainRunAt0F:
    rep #$20
    dec.b dpTerrainRemaining
    beq ApplyTerrainRunAt2F
    inc.b dpMapDestination
    dec.b dpTerrainRun
    sep #$20
    bne ApplyTerrainRunLoop01
    lda.b dpTerrainValue
    cmp.b dpTerrainFill
    beq ApplyTerrainRunAt29
    lda.b dpTerrainFill
    sta.b dpTerrainValue
    bra ReadTerrainRun
ApplyTerrainRunAt29:
    lda.b dpTerrainAlternate
    sta.b dpTerrainValue
    bra ReadTerrainRun
ApplyTerrainRunAt2F:
    sep #$20
ApplyTerrainRunAt31:
    rts
ApplyTerrainRunEnd:
.ENDS

; Strip the packing bit and XOR each cell. The row stride
; is the primary width. Preserve the source cursor in Y.
.BANK 63 SLOT 0
.ORG $1563
.SECTION "ToggleFieldRectangle" FORCE
ToggleFieldRectangle:
    phy
    lda.b dpFlagMask
    and.b #$FE
    sta.b dpFlagMask
    lda.b dpFlagRow
    sta.l WRMPYA
    lda.w wMapWidth
    sta.l WRMPYB
    tdc
    lda.b dpFlagColumn
    rep #$20
    clc
    adc.l RDMPYL
    tay
    sep #$20
ToggleFieldRectangleLoop21:
    lda.b dpFlagWidth
    sta.b dpFlagAcross
    phy
ToggleFieldRectangleLoop26:
    lda [dpMapDestination],y
    eor.b dpFlagMask
    sta [dpMapDestination],y
    iny
    dec.b dpFlagAcross
    bne ToggleFieldRectangleLoop26
    rep #$20
    pla
    clc
    adc.w wMapWidth
    tay
    sep #$20
    dec.b dpFlagHeight
    bne ToggleFieldRectangleLoop21
    ply
    rts
ToggleFieldRectangleEnd:
.ENDS

; Entry for the flag grid. Terrain enters with its fill byte.
.BANK 63 SLOT 0
.ORG $15A4
.SECTION "ClearFieldGrid" FORCE
ClearFieldGrid:
    lda.b #$00
ClearFieldGridEnd:
.ENDS

; D8F3 is nonzero during a partial redraw. Otherwise seed
; one byte and propagate through width times height in 7F.
.BANK 63 SLOT 0
.ORG $15A6
.SECTION "FillFieldGrid" FORCE
FillFieldGrid:
    ldx.w wKeepTerrain
    bne FillFieldGridAt2D
    phy
    sta [dpMapDestination]
    lda.w wMapHeight
    sta.l WRMPYA
    lda.w wMapWidth
    sta.l WRMPYB
    rep #$20
    phb
    ldx.b dpMapDestination
    ldy.b dpMapDestination
    iny
    lda.l RDMPYL
    sta.b dpTerrainRemaining
    dec a
    dec a
    mvn $7F,$7F
    plb
    sep #$20
    ply
FillFieldGridAt2D:
    rts
FillFieldGridEnd:
.ENDS
