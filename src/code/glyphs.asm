; Long entry for line starts. Search from the tile at A5.
.BANK 63 SLOT 0
.ORG $1F78
.SECTION "AllocateTextTileLong" FORCE
AllocateTextTileLong:
    jsr.w AllocateTextTile
    rtl
AllocateTextTileLongEnd:
.ENDS

; Long entry from both glyph readers. The VM cursor has advanced.
.BANK 63 SLOT 0
.ORG $1F7C
.SECTION "DrawEventGlyph" FORCE
DrawEventGlyph:
    jsr.w SelectGlyphPhase
    rtl
DrawEventGlyphEnd:
.ENDS

; Free the single tile group named by D2.
.BANK 63 SLOT 0
.ORG $1F84
.SECTION "ReleaseTextTileLong" FORCE
ReleaseTextTileLong:
    jsr.w ReleaseTextTile
    rtl
ReleaseTextTileLongEnd:
.ENDS

; Free every tile group owned by this slot.
.BANK 63 SLOT 0
.ORG $1F88
.SECTION "ReleaseSlotTilesLong" FORCE
ReleaseSlotTilesLong:
    jsr.w ReleaseSlotTiles
    rtl
ReleaseSlotTilesLongEnd:
.ENDS

; A8, X16, DBR=7E. Normalize 50..FF to 0..AF and 2000..23FF
; to 0..3FF. Font groups of eight use a $100-byte stride.
; The phase selects a bit alignment in the two-tile drawing buffer.
.BANK 63 SLOT 0
.ORG $1F8C
.SECTION "SelectGlyphPhase" FORCE
SelectGlyphPhase:
    ldy.w wTextSlotOffset
    rep #$20
    lda.w wSlotTileBuffer,y
    sta.b dpGlyphBuffer
    lda.w wSlotTileStart,y
    sta.b dpLeftTile
    lda.w wSlotNextTile,y
    sta.b dpRightTile
    ldx.b dpGlyphCode
    txa
    cmp.w #$2000
    bcs NormalizeGlyphCode
    sec
    sbc.w #$0050
    clc
    adc.w #$2000
NormalizeGlyphCode:
    sec
    sbc.w #$2000
    sta.b dpGlyphCode
    and.w #$0007
    asl a
    asl a
    asl a
    asl a
    sta.b dpGlyphOffset
    lda.b dpGlyphCode
    and.w #$03F8
    asl a
    asl a
    asl a
    asl a
    asl a
    and.w #$7F00
    clc
    adc.b dpGlyphOffset
    sta.b dpGlyphOffset
    sep #$20
    jsr.w BuildGlyphPlanes
    ldy.w wTextSlotOffset
    lda.w wSlotGlyphPhase,y
    rep #$20
    and.w #$000E
    tax
    sep #$20
    jmp (GlyphPhaseHandlers,x)
SelectGlyphPhaseEnd:
.ENDS

; Read paired font bytes from EC, eight scanlines then seven.
; Shift the word for ink and combine the original with shifted copies
; for the surround. The second pass extends it vertically.
.BANK 63 SLOT 0
.ORG $1FF7
.SECTION "BuildGlyphPlanes" FORCE
BuildGlyphPlanes:
    rep #$20
    stz.w wGlyphLeft
    stz.w wGlyphRight
    sep #$20
    ldx.b dpGlyphOffset
    ldy.w #$0000
ReadFontRow:
    lda.l romJapaneseFont,x
    xba
    lda.l $EC0008,x
    rep #$20
    sta.b dpGlyphCode
    lsr a
    sep #$20
    sta.w wGlyphRight+$3,y
    xba
    sta.w wGlyphLeft+$3,y
    xba
    rep #$20
    ora.b dpGlyphCode
    lsr a
    ora.b dpGlyphCode
    sep #$20
    sta.w wGlyphRight+$2,y
    xba
    sta.w wGlyphLeft+$2,y
    iny
    iny
    inx
    cpy.w #$0010
    bne CheckFontRows
    rep #$20
    txa
    clc
    adc.w #$0078
    tax
    sep #$20
CheckFontRows:
    cpy.w #$001E
    bne ReadFontRow
    ldx.w #$0000
    ldy.w #$0000
ExtendOutline:
    lda.w wGlyphLeft+$3,x
    ora.w wGlyphLeft,y
    sta.w wGlyphLeft,y
    lda.w wGlyphLeft+$3,x
    ora.w wGlyphLeft+$4,y
    sta.w wGlyphLeft+$4,y
    inx
    inx
    iny
    iny
    cpx.w #$003C
    bne ExtendOutline
    rts
BuildGlyphPlanesEnd:
.ENDS

; Phase 0. Reset both halves and place an aligned glyph. Publish only
; the first tile group. The next phase is E, two pixels before the edge.
.BANK 63 SLOT 0
.ORG $2067
.SECTION "ComposeAtZero" FORCE
ComposeAtZero:
    jsr.w ShiftGlyphBuffer
    jsr.w InitializeRightTiles
    jsr.w InitializeLeftTiles
    rep #$20
    lda.b dpGlyphBuffer
    sta.b dpUpperEdge
    clc
    adc.w #$0040
    sta.b dpLowerEdge
    lda.b dpGlyphBuffer
    clc
    adc.w #$0010
    sta.b dpUpperPointer1
    lda.b dpGlyphBuffer
    clc
    adc.w #$0050
    sta.b dpLowerPointer1
    sep #$20
    ldy.w #$0000
    ldx.w #$0000
ComposeZeroRow:
    iny
    lda.w wGlyphLeft,x
    eor.b #$FF
    and (dpUpperEdge),y
    sta (dpUpperEdge),y
    lda.w wGlyphRight,x
    eor.b #$FF
    and (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    lda.w wGlyphLeft+$10,x
    eor.b #$FF
    and (dpLowerEdge),y
    sta (dpLowerEdge),y
    lda.w wGlyphRight+$10,x
    eor.b #$FF
    and (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    dey
    rep #$20
    lda.w wGlyphLeft,x
    ora (dpUpperEdge),y
    sta (dpUpperEdge),y
    lda.w wGlyphRight,x
    ora (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    lda.w wGlyphLeft+$10,x
    ora (dpLowerEdge),y
    sta (dpLowerEdge),y
    lda.w wGlyphRight+$10,x
    ora (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    sep #$20
    inx
    inx
    iny
    iny
    cpy.w #$0010
    bne ComposeZeroRow
    jsr.w UploadLeftGlyphTiles
    jsr.w PlaceLeftGlyphTiles
    jmp.w AdvanceGlyphSlot
ComposeAtZeroEnd:
.ENDS

; Phase 2. Shift the pair right twice. Upload the left group and rotate
; to the next. This path resets the phase without advancing the column.
.BANK 63 SLOT 0
.ORG $20EC
.SECTION "ComposeAtTwo" FORCE
ComposeAtTwo:
    jsr.w ShiftGlyphBuffer
    jsr.w InitializeRightTiles
    rep #$20
    lda.b dpGlyphBuffer
    sta.b dpUpperEdge
    clc
    adc.w #$0040
    sta.b dpLowerEdge
    lda.b dpGlyphBuffer
    clc
    adc.w #$0010
    sta.b dpUpperPointer1
    lda.b dpGlyphBuffer
    clc
    adc.w #$0050
    sta.b dpLowerPointer1
    sep #$20
    ldx.w #$0000
    ldy.w #$0000
ComposeTwoRow:
    lda.w wGlyphLeft,x
    xba
    lda.w wGlyphRight,x
    rep #$20
    lsr a
    lsr a
    sep #$20
    pha
    ora (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    pla
    eor.b #$FF
    iny
    and (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    dey
    xba
    pha
    ora (dpUpperEdge),y
    sta (dpUpperEdge),y
    pla
    eor.b #$FF
    iny
    and (dpUpperEdge),y
    sta (dpUpperEdge),y
    lda.w wGlyphLeft+$1,x
    xba
    lda.w wGlyphRight+$1,x
    rep #$20
    lsr a
    lsr a
    sep #$20
    ora (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    xba
    ora (dpUpperEdge),y
    sta (dpUpperEdge),y
    dey
    lda.w wGlyphLeft+$10,x
    xba
    lda.w wGlyphRight+$10,x
    rep #$20
    lsr a
    lsr a
    sep #$20
    pha
    ora (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    pla
    eor.b #$FF
    iny
    and (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    dey
    xba
    pha
    ora (dpLowerEdge),y
    sta (dpLowerEdge),y
    pla
    eor.b #$FF
    iny
    and (dpLowerEdge),y
    sta (dpLowerEdge),y
    lda.w wGlyphLeft+$11,x
    xba
    lda.w wGlyphRight+$11,x
    rep #$20
    lsr a
    lsr a
    sep #$20
    ora (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    xba
    ora (dpLowerEdge),y
    sta (dpLowerEdge),y
    iny
    inx
    inx
    cpy.w #$0010
    beq FlushPhaseTwo
    jmp.w ComposeTwoRow
FlushPhaseTwo:
    jsr.w UploadLeftGlyphTiles
    jsr.w RotateGlyphTiles
    ldy.w wTextSlotOffset
    lda.b #$00
    sta.w wSlotGlyphPhase,y
    jmp.w CommitGlyphTiles
ComposeAtTwoEnd:
.ENDS

; Phase 4. Shift left four into three bytes. Merge both planes across
; the boundary in each of the upper and lower tile rows.
.BANK 63 SLOT 0
.ORG $21B1
.SECTION "ComposeAtFour" FORCE
ComposeAtFour:
    jsr.w ShiftGlyphBuffer
    jsr.w InitializeRightTiles
    rep #$20
    lda.b dpGlyphBuffer
    sta.b dpUpperEdge
    clc
    adc.w #$0040
    sta.b dpLowerEdge
    lda.b dpGlyphBuffer
    clc
    adc.w #$0010
    sta.b dpUpperPointer1
    clc
    adc.w #$0010
    sta.b dpUpperPointer2
    lda.b dpGlyphBuffer
    clc
    adc.w #$0050
    sta.b dpLowerPointer1
    clc
    adc.w #$0010
    sta.b dpLowerPointer2
    sep #$20
    ldx.w #$0000
    ldy.w #$0000
ComposeFourRow:
    lda.w wGlyphLeft,x
    xba
    lda.w wGlyphRight,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    pha
    ora (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    pla
    eor.b #$FF
    iny
    and (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    dey
    xba
    pha
    ora (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    pla
    eor.b #$FF
    iny
    and (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    dey
    lda.b dpGlyphCode
    ora (dpUpperEdge),y
    sta (dpUpperEdge),y
    lda.b dpGlyphCode
    eor.b #$FF
    iny
    and (dpUpperEdge),y
    sta (dpUpperEdge),y
    lda.w wGlyphLeft+$1,x
    xba
    lda.w wGlyphRight+$1,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    ora (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    xba
    ora (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    lda.b dpGlyphCode
    ora (dpUpperEdge),y
    sta (dpUpperEdge),y
    dey
    lda.w wGlyphLeft+$10,x
    xba
    lda.w wGlyphRight+$10,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    pha
    ora (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    pla
    eor.b #$FF
    iny
    and (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    dey
    xba
    pha
    ora (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    pla
    eor.b #$FF
    iny
    and (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    dey
    lda.b dpGlyphCode
    ora (dpLowerEdge),y
    sta (dpLowerEdge),y
    lda.b dpGlyphCode
    eor.b #$FF
    iny
    and (dpLowerEdge),y
    sta (dpLowerEdge),y
    lda.w wGlyphLeft+$11,x
    xba
    lda.w wGlyphRight+$11,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    ora (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    xba
    ora (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    lda.b dpGlyphCode
    ora (dpLowerEdge),y
    sta (dpLowerEdge),y
    iny
    inx
    inx
    cpy.w #$0010
    beq FlushPhaseFour
    jmp.w ComposeFourRow
FlushPhaseFour:
    jsr.w UploadLeftGlyphTiles
    jsr.w UploadRightGlyphTiles
    jsr.w PlaceRightGlyphTiles
    jsr.w RotateGlyphTiles
    jmp.w AdvanceGlyphSlot
ComposeAtFourEnd:
.ENDS

; Phase 6. As above with a two-bit left shift and a third spill byte.
.BANK 63 SLOT 0
.ORG $22DC
.SECTION "ComposeAtSix" FORCE
ComposeAtSix:
    jsr.w ShiftGlyphBuffer
    jsr.w InitializeRightTiles
    rep #$20
    lda.b dpGlyphBuffer
    sta.b dpUpperEdge
    clc
    adc.w #$0040
    sta.b dpLowerEdge
    lda.b dpGlyphBuffer
    clc
    adc.w #$0010
    sta.b dpUpperPointer1
    clc
    adc.w #$0010
    sta.b dpUpperPointer2
    lda.b dpGlyphBuffer
    clc
    adc.w #$0050
    sta.b dpLowerPointer1
    clc
    adc.w #$0010
    sta.b dpLowerPointer2
    sep #$20
    ldx.w #$0000
    ldy.w #$0000
ComposeSixRow:
    lda.w wGlyphLeft,x
    xba
    lda.w wGlyphRight,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    pha
    ora (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    pla
    eor.b #$FF
    iny
    and (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    dey
    xba
    pha
    ora (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    pla
    eor.b #$FF
    iny
    and (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    dey
    lda.b dpGlyphCode
    ora (dpUpperEdge),y
    sta (dpUpperEdge),y
    lda.b dpGlyphCode
    eor.b #$FF
    iny
    and (dpUpperEdge),y
    sta (dpUpperEdge),y
    lda.w wGlyphLeft+$1,x
    xba
    lda.w wGlyphRight+$1,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    ora (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    xba
    ora (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    lda.b dpGlyphCode
    ora (dpUpperEdge),y
    sta (dpUpperEdge),y
    dey
    lda.w wGlyphLeft+$10,x
    xba
    lda.w wGlyphRight+$10,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    pha
    ora (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    pla
    eor.b #$FF
    iny
    and (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    dey
    xba
    pha
    ora (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    pla
    eor.b #$FF
    iny
    and (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    dey
    lda.b dpGlyphCode
    ora (dpLowerEdge),y
    sta (dpLowerEdge),y
    lda.b dpGlyphCode
    eor.b #$FF
    iny
    and (dpLowerEdge),y
    sta (dpLowerEdge),y
    lda.w wGlyphLeft+$11,x
    xba
    lda.w wGlyphRight+$11,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    ora (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    xba
    ora (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    lda.b dpGlyphCode
    ora (dpLowerEdge),y
    sta (dpLowerEdge),y
    iny
    inx
    inx
    cpy.w #$0010
    beq FlushPhaseSix
    jmp.w ComposeSixRow
FlushPhaseSix:
    jsr.w UploadLeftGlyphTiles
    jsr.w UploadRightGlyphTiles
    jsr.w PlaceRightGlyphTiles
    jsr.w RotateGlyphTiles
    jmp.w AdvanceGlyphSlot
ComposeAtSixEnd:
.ENDS

; Phase 8. Aligned on the second tile, overlapping two tile groups.
.BANK 63 SLOT 0
.ORG $23EF
.SECTION "ComposeAtEight" FORCE
ComposeAtEight:
    jsr.w ShiftGlyphBuffer
    jsr.w InitializeRightTiles
    rep #$20
    lda.b dpGlyphBuffer
    clc
    adc.w #$0010
    sta.b dpUpperPointer1
    clc
    adc.w #$0010
    sta.b dpUpperPointer2
    lda.b dpGlyphBuffer
    clc
    adc.w #$0050
    sta.b dpLowerPointer1
    clc
    adc.w #$0010
    sta.b dpLowerPointer2
    sep #$20
    ldx.w #$0000
    ldy.w #$0000
ComposeEightRow:
    iny
    lda.w wGlyphLeft,x
    eor.b #$FF
    and (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    lda.w wGlyphLeft+$10,x
    eor.b #$FF
    and (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    lda.w wGlyphRight,x
    eor.b #$FF
    and (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    lda.w wGlyphRight+$10,x
    eor.b #$FF
    and (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    dey
    rep #$20
    lda.w wGlyphLeft,x
    ora (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    lda.w wGlyphLeft+$10,x
    ora (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    lda.w wGlyphRight,x
    ora (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    lda.w wGlyphRight+$10,x
    ora (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    sep #$20
    iny
    iny
    inx
    inx
    cpy.w #$0010
    bne ComposeEightRow
    jsr.w UploadLeftGlyphTiles
    jsr.w UploadRightGlyphTiles
    jsr.w PlaceRightGlyphTiles
    jsr.w RotateGlyphTiles
    jmp.w AdvanceGlyphSlot
ComposeAtEightEnd:
.ENDS

; Phase A. Start at the second tile and shift a pair right twice.
.BANK 63 SLOT 0
.ORG $2479
.SECTION "ComposeAtTen" FORCE
ComposeAtTen:
    jsr.w ShiftGlyphBuffer
    jsr.w InitializeRightTiles
    rep #$20
    lda.b dpGlyphBuffer
    clc
    adc.w #$0010
    sta.b dpUpperPointer1
    clc
    adc.w #$0010
    sta.b dpUpperPointer2
    lda.b dpGlyphBuffer
    clc
    adc.w #$0050
    sta.b dpLowerPointer1
    clc
    adc.w #$0010
    sta.b dpLowerPointer2
    sep #$20
    ldx.w #$0000
    ldy.w #$0000
ComposeTenRow:
    lda.w wGlyphLeft,x
    xba
    lda.w wGlyphRight,x
    rep #$20
    lsr a
    lsr a
    sep #$20
    pha
    ora (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    pla
    eor.b #$FF
    iny
    and (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    dey
    xba
    pha
    ora (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    pla
    eor.b #$FF
    iny
    and (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    lda.w wGlyphLeft+$1,x
    xba
    lda.w wGlyphRight+$1,x
    rep #$20
    lsr a
    lsr a
    sep #$20
    ora (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    xba
    ora (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    dey
    lda.w wGlyphLeft+$10,x
    xba
    lda.w wGlyphRight+$10,x
    rep #$20
    lsr a
    lsr a
    sep #$20
    pha
    ora (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    pla
    eor.b #$FF
    iny
    and (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    dey
    xba
    pha
    ora (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    pla
    eor.b #$FF
    iny
    and (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    lda.w wGlyphLeft+$11,x
    xba
    lda.w wGlyphRight+$11,x
    rep #$20
    lsr a
    lsr a
    sep #$20
    ora (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    xba
    ora (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    iny
    inx
    inx
    cpy.w #$0010
    beq FlushPhaseTen
    jmp.w ComposeTenRow
FlushPhaseTen:
    jsr.w UploadLeftGlyphTiles
    jsr.w UploadRightGlyphTiles
    jsr.w PlaceRightGlyphTiles
    jsr.w RotateGlyphTiles
    jmp.w AdvanceGlyphSlot
ComposeAtTenEnd:
.ENDS

; Phase C. Shift left four across the second through fourth tiles.
.BANK 63 SLOT 0
.ORG $253E
.SECTION "ComposeAtTwelve" FORCE
ComposeAtTwelve:
    jsr.w ShiftGlyphBuffer
    jsr.w InitializeRightTiles
    rep #$20
    lda.b dpGlyphBuffer
    clc
    adc.w #$0010
    sta.b dpUpperPointer1
    clc
    adc.w #$0010
    sta.b dpUpperPointer2
    clc
    adc.w #$0010
    sta.b dpUpperEdge
    lda.b dpGlyphBuffer
    clc
    adc.w #$0050
    sta.b dpLowerPointer1
    clc
    adc.w #$0010
    sta.b dpLowerPointer2
    clc
    adc.w #$0010
    sta.b dpLowerEdge
    sep #$20
    ldx.w #$0000
    ldy.w #$0000
ComposeTwelveRow:
    lda.w wGlyphLeft,x
    xba
    lda.w wGlyphRight,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    pha
    ora (dpUpperEdge),y
    sta (dpUpperEdge),y
    pla
    eor.b #$FF
    iny
    and (dpUpperEdge),y
    sta (dpUpperEdge),y
    dey
    xba
    pha
    ora (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    pla
    eor.b #$FF
    iny
    and (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    dey
    lda.b dpGlyphCode
    ora (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    lda.b dpGlyphCode
    eor.b #$FF
    iny
    and (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    lda.w wGlyphLeft+$1,x
    xba
    lda.w wGlyphRight+$1,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    ora (dpUpperEdge),y
    sta (dpUpperEdge),y
    xba
    ora (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    lda.b dpGlyphCode
    ora (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    dey
    lda.w wGlyphLeft+$10,x
    xba
    lda.w wGlyphRight+$10,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    pha
    ora (dpLowerEdge),y
    sta (dpLowerEdge),y
    pla
    eor.b #$FF
    iny
    and (dpLowerEdge),y
    sta (dpLowerEdge),y
    dey
    xba
    pha
    ora (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    pla
    eor.b #$FF
    iny
    and (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    dey
    lda.b dpGlyphCode
    ora (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    lda.b dpGlyphCode
    eor.b #$FF
    iny
    and (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    lda.w wGlyphLeft+$11,x
    xba
    lda.w wGlyphRight+$11,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    ora (dpLowerEdge),y
    sta (dpLowerEdge),y
    xba
    ora (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    lda.b dpGlyphCode
    ora (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    iny
    inx
    inx
    cpy.w #$0010
    beq FlushPhaseTwelve
    jmp.w ComposeTwelveRow
FlushPhaseTwelve:
    jsr.w UploadLeftGlyphTiles
    jsr.w UploadRightGlyphTiles
    jsr.w PlaceRightGlyphTiles
    jsr.w RotateGlyphTiles
    jmp.w AdvanceGlyphSlot
ComposeAtTwelveEnd:
.ENDS

; Phase E. Keep the halves prepared at phase zero. Merge the next glyph
; fourteen pixels from the start, shifting two bits into the spill byte.
.BANK 63 SLOT 0
.ORG $266B
.SECTION "ComposeAtFourteen" FORCE
ComposeAtFourteen:
    rep #$20
    lda.b dpGlyphBuffer
    clc
    adc.w #$0010
    sta.b dpUpperPointer1
    clc
    adc.w #$0010
    sta.b dpUpperPointer2
    clc
    adc.w #$0010
    sta.b dpUpperEdge
    lda.b dpGlyphBuffer
    clc
    adc.w #$0050
    sta.b dpLowerPointer1
    clc
    adc.w #$0010
    sta.b dpLowerPointer2
    clc
    adc.w #$0010
    sta.b dpLowerEdge
    sep #$20
    ldx.w #$0000
    ldy.w #$0000
ComposeFourteenRow:
    lda.w wGlyphLeft,x
    xba
    lda.w wGlyphRight,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    pha
    ora (dpUpperEdge),y
    sta (dpUpperEdge),y
    pla
    eor.b #$FF
    iny
    and (dpUpperEdge),y
    sta (dpUpperEdge),y
    dey
    xba
    pha
    ora (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    pla
    eor.b #$FF
    iny
    and (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    dey
    lda.b dpGlyphCode
    ora (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    lda.b dpGlyphCode
    eor.b #$FF
    iny
    and (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    lda.w wGlyphLeft+$1,x
    xba
    lda.w wGlyphRight+$1,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    ora (dpUpperEdge),y
    sta (dpUpperEdge),y
    xba
    ora (dpUpperPointer2),y
    sta (dpUpperPointer2),y
    lda.b dpGlyphCode
    ora (dpUpperPointer1),y
    sta (dpUpperPointer1),y
    dey
    lda.w wGlyphLeft+$10,x
    xba
    lda.w wGlyphRight+$10,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    pha
    ora (dpLowerEdge),y
    sta (dpLowerEdge),y
    pla
    eor.b #$FF
    iny
    and (dpLowerEdge),y
    sta (dpLowerEdge),y
    dey
    xba
    pha
    ora (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    pla
    eor.b #$FF
    iny
    and (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    dey
    lda.b dpGlyphCode
    ora (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    lda.b dpGlyphCode
    eor.b #$FF
    iny
    and (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    lda.w wGlyphLeft+$11,x
    xba
    lda.w wGlyphRight+$11,x
    stz.b dpGlyphCode
    rep #$20
    asl a
    rol.b dpGlyphCode
    asl a
    rol.b dpGlyphCode
    sep #$20
    ora (dpLowerEdge),y
    sta (dpLowerEdge),y
    xba
    ora (dpLowerPointer2),y
    sta (dpLowerPointer2),y
    lda.b dpGlyphCode
    ora (dpLowerPointer1),y
    sta (dpLowerPointer1),y
    iny
    inx
    inx
    cpy.w #$0010
    beq FlushPhaseFourteen
    jmp.w ComposeFourteenRow
FlushPhaseFourteen:
    jsr.w UploadLeftGlyphTiles
    jsr.w UploadRightGlyphTiles
    jsr.w PlaceRightGlyphTiles
    jsr.w RotateGlyphTiles
    jmp.w AdvanceGlyphSlot
ComposeAtFourteenEnd:
.ENDS

; Add fourteen modulo sixteen. If recording, append the placed tile to
; the active choice. Advance the map word and column. Wrap and scroll
; at the row limit, preserving the right tile across the long call.
.BANK 63 SLOT 0
.ORG $277A
.SECTION "AdvanceGlyphSlot" FORCE
AdvanceGlyphSlot:
    ldy.w wTextSlotOffset
    lda.w wSlotGlyphPhase,y
    clc
    adc.b #$0E
    and.b #$0F
    sta.w wSlotGlyphPhase,y
    rep #$20
    lda.w wRecordingChoice
    and.w #$00FF
    beq AdvanceGlyphColumn
    lda.w wMenuRows
    and.w #$00FF
    dec a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b dpGlyphCode
    tax
    lda.w wChoiceRecords,x
    inc a
    sta.w wChoiceRecords,x
    dec a
    asl a
    clc
    adc.b dpGlyphCode
    tax
    lda.w wSlotTileWord,y
    ora.b dpPlacedTile
    sta.w wChoiceTileWords,x
AdvanceGlyphColumn:
    ldy.w wTextSlotOffset
    rep #$20
    lda.w wSlotVram,y
    inc a
    inc a
    sta.w wSlotVram,y
    sep #$20
    lda.w wSlotColumn,y
    inc a
    sta.w wSlotColumn,y
    cmp.w wSlotWidth,y
    bne CommitGlyphTiles
    lda.w wSlotRow,y
    inc a
    sta.w wSlotRow,y
    cmp.w wSlotHeight,y
    bne ResetGlyphColumn
    dec a
    sta.w wSlotRow,y
    ldy.b dpRightTile
    phy
    jsl.l ScrollWindowLong
    ply
    sty.b dpRightTile
ResetGlyphColumn:
    ldy.w wTextSlotOffset
    lda.b #$00
    sta.w wSlotColumn,y
    rep #$20
    lda.b dpRightTile
    sta.b dpLeftTile
    sep #$20
    jsr.w AllocateTextTile
    lda.b #$00
    sta.w wSlotGlyphPhase,y
    rep #$20
    lda.w wSlotRow,y
    and.w #$00FF
    xba
    lsr a
    clc
    adc.w wSlotMapOffset,y
    lsr a
    clc
    adc.w #$2800
    sta.w wSlotVram,y
    sep #$20
AdvanceGlyphSlotEnd:
.ENDS

; Save both tile cursors. The phase-two exit enters here directly.
.BANK 63 SLOT 0
.ORG $281B
.SECTION "CommitGlyphTiles" FORCE
CommitGlyphTiles:
    rep #$20
    ldy.w wTextSlotOffset
    lda.b dpLeftTile
    sta.w wSlotTileStart,y
    lda.b dpRightTile
    sta.w wSlotNextTile,y
    sep #$20
    rts
CommitGlyphTilesEnd:
.ENDS

; Mark left tile ownership and combine the index with slot attributes.
.BANK 63 SLOT 0
.ORG $282D
.SECTION "PlaceLeftGlyphTiles" FORCE
PlaceLeftGlyphTiles:
    ldy.w wTextSlotOffset
    rep #$20
    lda.b dpLeftTile
    jsr.w ClaimGlyphTiles
    lda.b dpLeftTile
    sta.b dpPlacedTile
    lda.w wSlotTileWord,y
    ora.b dpLeftTile
    sep #$20
    jsr.w WriteGlyphMapBlock
    rts
PlaceLeftGlyphTilesEnd:
.ENDS

; Use the right tile index for a glyph spanning two groups.
.BANK 63 SLOT 0
.ORG $2846
.SECTION "PlaceRightGlyphTiles" FORCE
PlaceRightGlyphTiles:
    ldy.w wTextSlotOffset
    rep #$20
    lda.b dpRightTile
    jsr.w ClaimGlyphTiles
    lda.b dpRightTile
    sta.b dpPlacedTile
    lda.w wSlotTileWord,y
    ora.b dpRightTile
    sep #$20
    jsr.w WriteGlyphMapBlock
    rts
PlaceRightGlyphTilesEnd:
.ENDS

; Store four adjacent tile references in the map shadow and slot.
; Append two four-byte transfers one row apart and restore X.
.BANK 63 SLOT 0
.ORG $285F
.SECTION "WriteGlyphMapBlock" FORCE
WriteGlyphMapBlock:
    phx
    rep #$20
    pha
    lda.w wSlotVram,y
    sec
    sbc.w #$2800
    asl a
    clc
    adc.w #wFieldBuffer
    sta.b dpTextMapPointer
    pla
    sta.w wSlotTileBlock,y
    sta (dpTextMapPointer)
    inc.b dpTextMapPointer
    inc.b dpTextMapPointer
    inc a
    sta.w wSlotTileBlock+$2,y
    sta (dpTextMapPointer)
    pha
    lda.b dpTextMapPointer
    clc
    adc.w #$003E
    sta.b dpTextMapPointer
    pla
    clc
    adc.w #$000F
    sta.w wSlotTileBlock+$4,y
    sta (dpTextMapPointer)
    inc.b dpTextMapPointer
    inc.b dpTextMapPointer
    inc a
    sta.w wSlotTileBlock+$6,y
    sta (dpTextMapPointer)
    ldx.b dpQueue0100Cursor
    lda.w wSlotVram,y
    sta.b $01,x
    clc
    adc.w #$0020
    sta.b $09,x
    tya
    clc
    adc.w #wSlotTileBlock
    sta.b $03,x
    clc
    adc.w #$0004
    sta.b $0B,x
    lda.w #$0004
    sta.b $06,x
    sta.b $0E,x
    lda.b dpQueue0100Cursor
    clc
    adc.w #$0010
    sta.b dpQueue0100Cursor
    sep #$20
    lda.b #$7E
    sta.b $05,x
    sta.b $0D,x
    lda.b #$80
    sta.b $00,x
    sta.b $08,x
    stz.b $10,x
    plx
    rts
WriteGlyphMapBlockEnd:
.ENDS

; Convert a tile number to its group and store slot number plus one.
.BANK 63 SLOT 0
.ORG $28D9
.SECTION "ClaimGlyphTiles" FORCE
ClaimGlyphTiles:
    pha
    lsr a
    lsr a
    and.w #$00F8
    sta.b dpGlyphOffset
    pla
    lsr a
    and.w #$0007
    ora.b dpGlyphOffset
    clc
    adc.w #wTileOwners
    sta.b dpGlyphOffset
    sep #$20
    lda.w wCurrentTextSlot
    inc a
    sta (dpGlyphOffset)
    rep #$20
    rts
ClaimGlyphTilesEnd:
.ENDS

; Only release matching owner bytes.
.BANK 63 SLOT 0
.ORG $290B
.SECTION "ReleaseSlotTiles" FORCE
ReleaseSlotTiles:
    ldx.w #$0000
    lda.w wCurrentTextSlot
    inc a
CheckTileOwner:
    cmp.w wTileOwners,x
    bne NextTileOwner
    stz.w wTileOwners,x
NextTileOwner:
    inx
    cpx.w #$0100
    bne CheckTileOwner
    rts
ReleaseSlotTilesEnd:
.ENDS

; Shift the right group into the left group, two rows of 32 bytes.
.BANK 63 SLOT 0
.ORG $2921
.SECTION "ShiftGlyphBuffer" FORCE
ShiftGlyphBuffer:
    rep #$20
    ldx.b dpGlyphBuffer
    ldy.w #$0010
CopyRightTileWord:
    lda.w $0020,x
    sta.w $0000,x
    lda.w $0060,x
    sta.w $0040,x
    inx
    inx
    dey
    bne CopyRightTileWord
    sep #$20
    rts
ShiftGlyphBufferEnd:
.ENDS

; Promote the right tile to left before finding another free group.
.BANK 63 SLOT 0
.ORG $293C
.SECTION "RotateGlyphTiles" FORCE
RotateGlyphTiles:
    rep #$20
    lda.b dpRightTile
    sta.b dpLeftTile
    sep #$20
    jsr.w AllocateTextTile
    rts
RotateGlyphTilesEnd:
.ENDS

; Queue two 32-byte tile rows to VRAM $3000 + left index * 8.
.BANK 63 SLOT 0
.ORG $2948
.SECTION "UploadLeftGlyphTiles" FORCE
UploadLeftGlyphTiles:
    rep #$20
    lda.b dpLeftTile
    asl a
    asl a
    asl a
    clc
    adc.w #$3000
    ldx.b dpQueue0100Cursor
    sta.b $01,x
    clc
    adc.w #$0080
    sta.b $09,x
    lda.b dpGlyphBuffer
    sta.b $03,x
    clc
    adc.w #$0040
    sta.b $0B,x
    lda.w #$0020
    sta.b $06,x
    sta.b $0E,x
    lda.b dpQueue0100Cursor
    clc
    adc.w #$0010
    sta.b dpQueue0100Cursor
    sep #$20
    lda.b #$7E
    sta.b $05,x
    sta.b $0D,x
    lda.b #$80
    sta.b $00,x
    sta.b $08,x
    stz.b $10,x
    rts
UploadLeftGlyphTilesEnd:
.ENDS

; Same layout at the right index, reading the second half of each row.
.BANK 63 SLOT 0
.ORG $2987
.SECTION "UploadRightGlyphTiles" FORCE
UploadRightGlyphTiles:
    rep #$20
    lda.b dpRightTile
    asl a
    asl a
    asl a
    clc
    adc.w #$3000
    ldx.b dpQueue0100Cursor
    sta.b $01,x
    clc
    adc.w #$0080
    sta.b $09,x
    lda.b dpGlyphBuffer
    clc
    adc.w #$0020
    sta.b $03,x
    clc
    adc.w #$0040
    sta.b $0B,x
    lda.w #$0020
    sta.b $06,x
    sta.b $0E,x
    lda.b dpQueue0100Cursor
    clc
    adc.w #$0010
    sta.b dpQueue0100Cursor
    sep #$20
    lda.b #$7E
    sta.b $05,x
    sta.b $0D,x
    lda.b #$80
    sta.b $00,x
    sta.b $08,x
    stz.b $10,x
    rts
UploadRightGlyphTilesEnd:
.ENDS

; Search the owner array from the current group. Wrap at 256 to 32.
; No failure exit for a full pool. Convert the group back to a tile.
.BANK 63 SLOT 0
.ORG $29CA
.SECTION "AllocateTextTile" FORCE
AllocateTextTile:
    rep #$20
    lda.b dpRightTile
    lsr a
    lsr a
    and.w #$00F8
    sta.b dpGlyphOffset
    lda.b dpRightTile
    lsr a
    and.w #$0007
    ora.b dpGlyphOffset
    tax
    sep #$20
FindFreeGroup:
    lda.w wTileOwners,x
    beq ReserveFreeGroup
    inx
    cpx.w #$0100
    bcc FindFreeGroup
    ldx.w #$0020
    bra FindFreeGroup
ReserveFreeGroup:
    lda.w wCurrentTextSlot
    inc a
    sta.w wTileOwners,x
    rep #$20
    txa
    asl a
    sta.b dpGlyphOffset
    asl a
    and.w #$03E0
    sta.b dpRightTile
    lda.b dpGlyphOffset
    and.w #$000E
    ora.b dpRightTile
    sta.b dpRightTile
    sep #$20
    rts
AllocateTextTileEnd:
.ENDS

; Clear one owner byte. Preserve X.
.BANK 63 SLOT 0
.ORG $2A0F
.SECTION "ReleaseTextTile" FORCE
ReleaseTextTile:
    phx
    rep #$20
    lda.b dpReleaseTile
    lsr a
    lsr a
    and.w #$00F8
    sta.b dpGlyphOffset
    lda.b dpReleaseTile
    lsr a
    and.w #$0007
    ora.b dpGlyphOffset
    tax
    sep #$20
    stz.w wTileOwners,x
    plx
    rts
ReleaseTextTileEnd:
.ENDS

; Copy the blank template into the left group, two rows.
.BANK 63 SLOT 0
.ORG $2A2B
.SECTION "InitializeLeftTiles" FORCE
InitializeLeftTiles:
    rep #$20
    lda.b dpGlyphBuffer
    clc
    adc.w #$0040
    sta.b dpUpperPointer1
    ldx.w #$0000
    ldy.w #$0000
InitializeUpperLeft:
    lda.l wTileBlankLong,x
    sta (dpGlyphBuffer),y
    inx
    inx
    iny
    iny
    cpx.w #$0020
    bne InitializeUpperLeft
    ldy.w #$0000
InitializeLowerLeft:
    lda.l wTileBlankLong,x
    sta (dpUpperPointer1),y
    inx
    inx
    iny
    iny
    cpx.w #$0040
    bne InitializeLowerLeft
    sep #$20
    rts
InitializeLeftTilesEnd:
.ENDS

; Copy the same template into the right group.
.BANK 63 SLOT 0
.ORG $2A5F
.SECTION "InitializeRightTiles" FORCE
InitializeRightTiles:
    rep #$20
    lda.b dpGlyphBuffer
    clc
    adc.w #$0020
    sta.b dpUpperPointer1
    clc
    adc.w #$0040
    sta.b dpLowerPointer1
    ldy.w #$0000
    ldx.w #$0000
InitializeUpperRight:
    lda.w wTileBlank,x
    sta (dpUpperPointer1),y
    inx
    inx
    iny
    iny
    cpx.w #$0020
    bne InitializeUpperRight
    ldy.w #$0000
InitializeLowerRight:
    lda.l wTileBlankLong,x
    sta (dpLowerPointer1),y
    inx
    inx
    iny
    iny
    cpx.w #$0040
    bne InitializeLowerRight
    sep #$20
    rts
InitializeRightTilesEnd:
.ENDS
