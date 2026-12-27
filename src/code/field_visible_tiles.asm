; Make the bounds exclusive, adjust ID through cutoff B
; and resolve its packed triple list.
.BANK 63 SLOT 0
.ORG $17D1
.SECTION "PatchVisibleStamp" FORCE
PatchVisibleStamp:
    inc.b dpPatchBottom
    inc.b dpPatchRight
    lda.b dpLayoutStamp
    sec
    sbc.w wBlockCutB
    clc
    adc.w wBlockBaseB
    sta.b dpLayoutStamp
    tdc
    lda.b dpLayoutStamp
    rep #$20
    asl a
    tax
    lda.w wBlockDirectory,x
    clc
    adc.w #$2400
    sta.b dpLayoutList
    sep #$20
    ldy.w #$0000
    lda (dpLayoutList),y
    sta.b dpLayoutLeft
PatchVisibleStampEnd:
.ENDS

; Reflect packed offsets per axis. Skip out-of-range Y
; and wrap the horizontal coordinate before clipping.
.BANK 63 SLOT 0
.ORG $17FA
.SECTION "ProjectStampCell" FORCE
ProjectStampCell:
    iny
    iny
    iny
    lda (dpLayoutList),y
    sta.b dpLayoutOffset
    lda.b dpLayoutAttr
    bit.b #$80
    beq ProjectStampCellAt13
    lda.b dpLayoutOffset
    eor.b #$0F
    sta.b dpLayoutOffset
ProjectStampCellAt13:
    lda.b dpLayoutAttr
    bit.b #$40
    beq ProjectStampCellAt1F
    lda.b dpLayoutOffset
    eor.b #$F0
    sta.b dpLayoutOffset
ProjectStampCellAt1F:
    lda.b dpLayoutOffset
    and.b #$0F
    clc
    adc.b dpLayoutRow
    sta.b dpPatchY
    cmp.w wMapRows
    bcs ClipStampColumnAt38
    sta.l WRMPYA
    lda.w wMapColumns
    sta.l WRMPYB
    lda.b dpLayoutOffset
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.b dpLayoutColumn
ProjectStampCellLoop41:
    cmp.b #$F0
    bcs ProjectStampCellAt50
    cmp.w wMapColumns
    bcc ClipStampColumn
    sec
    sbc.w wMapColumns
    bra ProjectStampCellLoop41
ProjectStampCellAt50:
    cmp.w wMapColumns
    bcc ClipStampColumn
    clc
    adc.w wMapColumns
    bra ProjectStampCellAt50
ProjectStampCellEnd:
.ENDS

; Resolve the visible X interval including horizontal wrap
; and the minimum width adjustment.
.BANK 63 SLOT 0
.ORG $1855
.SECTION "ClipStampColumn" FORCE
ClipStampColumn:
    sta.b dpPatchX
    lda.b dpPatchLeft
    cmp.b dpPatchRight
    bcs ClipStampColumnAt24
    lda.b dpPatchRight
    sec
    sbc.b dpPatchLeft
    cmp.b #$20
    bcs ClipStampColumnAt18
    lda.b dpPatchLeft
    clc
    adc.b #$22
    sta.b dpPatchRight
ClipStampColumnAt18:
    lda.b dpPatchX
    cmp.b dpPatchLeft
    bcc ClipStampColumnAt38
    cmp.b dpPatchRight
    bcs ClipStampColumnAt38
    bra ClipStampColumnAt3B
ClipStampColumnAt24:
    lda.b dpPatchX
    cmp.b dpPatchLeft
    bcs ClipStampColumnAt3B
    cmp.b dpPatchRight
    bcs ClipStampColumnAt38
    lda.b dpPatchX
    clc
    adc.w wMapColumns
    sta.b dpPatchVisibleX
    bra ClipStampRow
ClipStampColumnAt38:
    jmp.w NextVisibleStampCell
ClipStampColumnAt3B:
    lda.b dpPatchX
    sta.b dpPatchVisibleX
ClipStampColumnEnd:
.ENDS

; Check the top and bottom bounds, allowing wrapped Y.
.BANK 63 SLOT 0
.ORG $1894
.SECTION "ClipStampRow" FORCE
ClipStampRow:
    lda.b dpPatchTop
    cmp.b dpPatchBottom
    bcs ClipStampRowAt12
    lda.b dpPatchY
    cmp.b dpPatchTop
    bcc NextVisibleStampCell
    cmp.b dpPatchBottom
    bcs NextVisibleStampCell
    bra ClipStampRowAt26
ClipStampRowAt12:
    lda.b dpPatchY
    cmp.b dpPatchTop
    bcs ClipStampRowAt26
    cmp.b dpPatchBottom
    bcs NextVisibleStampCell
    lda.b dpPatchY
    clc
    adc.w wMapRows
    sta.b dpPatchVisibleY
    bra QueueStampWord
ClipStampRowAt26:
    lda.b dpPatchY
    sta.b dpPatchVisibleY
ClipStampRowEnd:
.ENDS

; Form a VRAM address by combining the page, column and
; five-bit ring row. Toggle screen on the second 32 columns.
; Append the destination and adjusted word at cursor 12.
.BANK 63 SLOT 0
.ORG $18BE
.SECTION "QueueStampWord" FORCE
QueueStampWord:
    rep #$20
    lda.b dpPatchPage
    sta.b dpPatchVram
    sep #$20
    lda.b dpPatchVisibleX
    sec
    sbc.b dpPatchLeft
    clc
    adc.b dpPatchRingX
    cmp.b #$20
    bcc QueueStampWordAt20
    cmp.b #$40
    bcs QueueStampWordAt20
    pha
    lda.b dpPatchVramHi
    eor.b #$04
    sta.b dpPatchVramHi
    pla
QueueStampWordAt20:
    and.b #$1F
    sta.b dpPatchVram
    lda.b dpPatchVisibleY
    sec
    sbc.b dpPatchTop
    clc
    adc.b dpPatchRingY
    rep #$20
    and.w #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.b dpPatchVram
    ldx.b dpQueue1900Cursor
    sta.b $00,x
    dey
    dey
    lda.b dpLayoutStamp
    and.w #$DC00
    eor (dpLayoutList),y
    sta.b $02,x
    inx
    inx
    inx
    inx
    stz.b $00,x
    stx.b dpQueue1900Cursor
    iny
    iny
    sep #$20
NextVisibleStampCell:
    lda.b dpLayoutLeft
    beq QueueStampWordAt5C
    dec.b dpLayoutLeft
    jmp.w ProjectStampCell
QueueStampWordAt5C:
    rts
QueueStampWordEnd:
.ENDS

; X indexes an eight-byte chest. Bits 6..7 select the 7F
; plane. Rewrite the stamp and retain the base ID.
.BANK 63 SLOT 0
.ORG $191B
.SECTION "DrawChestStage" FORCE
DrawChestStage:
    rep #$20
    and.w #$00FF
    sta.b dpLayoutStamp
    pha
    lda.w wChests,x
    and.w #$00C0
    asl a
    asl a
    xba
    asl a
    tay
    lda.w wMapMode,y
    sta.b dpMapDestination
    stz.b dpLayoutOldColor
    sep #$20
    lda.b #$7F
    sta.b dpLayoutOutputBank
    lda.w wChestX,x
    sta.b dpLayoutColumn
    lda.w wChestY,x
    sta.b dpLayoutRow
    phx
    jsr.w PutLayoutStamp
    plx
    rep #$20
    pla
    sta.b dpLayoutStamp
    sep #$20
    lda.w wChestX,x
    sta.b dpLayoutColumn
    lda.w wChestY,x
    sta.b dpLayoutRow
    rep #$20
    lda.w wChests,x
    asl a
    asl a
    xba
    dec a
    and.w #$0003
    tay
    sep #$20
DrawChestStageEnd:
.ENDS

; Use the zero-based layer to load bounds and VRAM base.
; Enter the projection loop without cutoff B remapping.
.BANK 63 SLOT 0
.ORG $196A
.SECTION "SetPatchLayer" FORCE
SetPatchLayer:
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
    inc.b dpPatchBottom
    inc.b dpPatchRight
    tdc
    lda.b dpLayoutStamp
    rep #$20
    asl a
    tax
    lda.w wBlockDirectory,x
    clc
    adc.w #$2400
    sta.b dpLayoutList
    sep #$20
    ldy.w #$0000
    lda (dpLayoutList),y
    sta.b dpLayoutLeft
    jmp.w ProjectStampCell
SetPatchLayerEnd:
.ENDS

; Set DBR to 7F. Primary flag 80 toggles the priority bit
; of the corresponding word. X advances by one, Y by two.
.BANK 63 SLOT 0
.ORG $19B7
.SECTION "ApplyMapPriority" FORCE
ApplyMapPriority:
    rep #$20
    ldx.b dpMapCells
    lda.w wMapLayerOne
    sta.b $99
    lda.w wPlaneCells
    sta.b $93
    sep #$20
    lda.b #$7F
    pha
    plb
    ldy.w #$0001
ApplyMapPriorityLoop17:
    lda.w $0000,x
    bpl ApplyMapPriorityAt22
    lda ($99),y
    eor.b #$20
    sta ($99),y
ApplyMapPriorityAt22:
    inx
    iny
    iny
    cpy.b $93
    bcc ApplyMapPriorityLoop17
    lda.b #$7E
    pha
    plb
ApplyMapPriorityEnd:
.ENDS

; If enabled, repeat for BG2 using cell flag 40. Advance
; mask rows by primary width and tile rows by plane width.
.BANK 63 SLOT 0
.ORG $19E4
.SECTION "ApplySecondPriority" FORCE
ApplySecondPriority:
    lda.w wMapLayout
    bit.b #$40
    beq ApplySecondPriorityAt63
    rep #$20
    lda.b dpMapCells
    sta.b $93
    lda.w wMapWidth
    sta.b $9F
    ldx.w wMapLayerTwo
    sep #$20
    lda.w wMapPlaneWidth
    sta.b $9C
    lda.w wMapPlaneHeight
    sta.b $9D
    lda.b #$7F
    pha
    plb
    inx
    stz.b $8E
ApplySecondPriorityLoop28:
    rep #$20
    lda.b $93
    sta.b $96
    sep #$20
    stz.b $8D
ApplySecondPriorityLoop32:
    lda ($96)
    bit.b #$40
    beq ApplySecondPriorityAt40
    lda.w $0000,x
    eor.b #$20
    sta.w $0000,x
ApplySecondPriorityAt40:
    inx
    inx
    rep #$20
    inc.b $96
    sep #$20
    inc.b $8D
    lda.b $8D
    cmp.b $9C
    bne ApplySecondPriorityLoop32
    rep #$20
    lda.b $9F
    clc
    adc.b $93
    sta.b $93
    sep #$20
    inc.b $8E
    lda.b $8E
    cmp.b $9D
    bne ApplySecondPriorityLoop28
ApplySecondPriorityAt63:
    lda.b #$7E
    pha
    plb
    rts
ApplySecondPriorityEnd:
.ENDS

; Choose a pair by slope bit zero. Use the first ID.
.BANK 63 SLOT 0
.ORG $1A4C
.SECTION "ResetActionTile" FORCE
ResetActionTile:
    lda.b #$FF
    jsl.l SendFieldLevelLong
    tdc
    lda.w wObjectSlope
    and.b #$01
    asl a
    clc
    adc.w wTileActionBase
    rep #$20
    sta.b dpLayoutStamp
    bra DrawActionTile
ResetActionTileEnd:
.ENDS

; Issue a cue selected by the same bit and use the next ID.
.BANK 63 SLOT 0
.ORG $1A63
.SECTION "SetActionTile" FORCE
SetActionTile:
    lda.b #$FF
    jsl.l SendFieldLevelLong
    lda.w wObjectSlope
    bit.b #$01
    bne SetActionTileAt12
    lda.w wTileCueA
    bra SetActionTileAt15
SetActionTileAt12:
    lda.w wTileCueB
SetActionTileAt15:
    jsl.l SendFieldCueLong
    tdc
    lda.w wObjectSlope
    and.b #$01
    asl a
    clc
    adc.w wTileActionBase
    inc a
    rep #$20
    sta.b dpLayoutStamp
SetActionTileEnd:
.ENDS

; Apply the stamp at (action X minus 7, action Y minus 10).
; Use the common projection path with layer zero.
.BANK 63 SLOT 0
.ORG $1A8C
.SECTION "DrawActionTile" FORCE
DrawActionTile:
    pha
    lda.w wMapLayerOne
    sta.b dpMapDestination
    stz.b dpLayoutOldColor
    sep #$20
    lda.b #$7F
    sta.b dpLayoutOutputBank
    lda.w wTileActionX
    sec
    sbc.b #$07
    sta.b dpLayoutColumn
    lda.w wTileActionY
    sec
    sbc.b #$0A
    sta.b dpLayoutRow
    phx
    jsr.w PutLayoutStamp
    plx
    rep #$20
    pla
    sta.b dpLayoutStamp
    sep #$20
    lda.w wTileActionX
    sec
    sbc.b #$07
    sta.b dpLayoutColumn
    lda.w wTileActionY
    sec
    sbc.b #$0A
    sta.b dpLayoutRow
    ldy.w #$0000
    jmp.w SetPatchLayer
DrawActionTileEnd:
.ENDS
