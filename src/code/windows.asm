; A is the slot selector. Derive orientation from the event actor.
; The jump skips a different geometry calculation.
.BANK 0 SLOT 0
.ORG $0C0E
.SECTION "OpenActorWindow" FORCE
OpenActorWindow:
    pha
    lda.w wEventActor
    cmp.b #$FF
    beq OpenUnattachedWindow
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tay
    sep #$20
    lda.w wFieldObjects+$F,y
    and.b #$03
    eor.b #$01
    sta.w wEventParam9D
    jmp.w ChooseActorWindow
OpenActorWindowEnd:
.ENDS

; No actor uses orientation zero. Shared path chooses slot * 4 + direction.
.BANK 0 SLOT 0
.ORG $0C7B
.SECTION "OpenUnattachedWindow" FORCE
OpenUnattachedWindow:
    stz.w wEventParam9D
ChooseActorWindow:
    pla
    sta.w wNextTextSlot
    asl a
    asl a
    clc
    adc.w wEventParam9D
    jsr.w InitializeTextSlot
    jsr.w DrawWindowFrame
    rts
OpenUnattachedWindowEnd:
.ENDS

; 3C uses a fixed origin unless X is FF. Bit 7 of the specification
; selects the slot, leaving seven bits for the window descriptor.
.BANK 0 SLOT 0
.ORG $0C8F
.SECTION "OpenPositionedWindow" FORCE
OpenPositionedWindow:
    stz.b dpWindowWork
    lda.w wWindowX
    inc a
    beq ExtractWindowSlot
    inc.b dpWindowWork
ExtractWindowSlot:
    lda.w wWindowSpec
    pha
    rol a
    rol a
    and.b #$01
    sta.w wNextTextSlot
    pla
    and.b #$7F
    jsr.w PositionAndInitializeSlot
    jsr.w DrawWindowFrame
    rts
OpenPositionedWindowEnd:
.ENDS

; A = slot number. Clear its rectangle in the field map shadow, erase
; the tail and its saved positions, then send the changed area.
.BANK 0 SLOT 0
.ORG $0CAE
.SECTION "ClearWindowSlot" FORCE
ClearWindowSlot:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    stz.w wFieldSlots,x
    rep #$20
    lda.w wSlotFrameOffset,x
    clc
    adc.w #wFieldBuffer
    sta.b dpWindowBase
    sep #$20
    lda.w wSlotFrameHeight,x
    sta.b dpWindowWork
ClearFrameRow:
    lda.w wSlotFrameWidth,x
    sta.b dpWindowWork+$1
    ldy.w #$0000
ClearFrameWord:
    rep #$20
    lda.w #$0000
    sta (dpWindowBase),y
    sep #$20
    iny
    iny
    dec.b dpWindowWork+$1
    bne ClearFrameWord
    rep #$20
    lda.b dpWindowBase
    clc
    adc.w #$0040
    sta.b dpWindowBase
    sep #$20
    dec.b dpWindowWork
    bne ClearFrameRow
    jsr.w EraseWindowTail
    jsr.w ErasePreviousTails
    jsr.w QueueWindowFrame
    rts
ClearWindowSlotEnd:
.ENDS

; Traverse saved three-byte records. The slot offset is included in Y.
.BANK 0 SLOT 0
.ORG $0D02
.SECTION "ErasePreviousTails" FORCE
ErasePreviousTails:
    lda.w wSlotExtraTails,x
    beq NoTailHistory
    sta.b dpWindowBase
    rep #$20
    lda.w #wSlotTailHistory
    sta.b dpWindowWork
    sep #$20
    txy
RestoreTailRecord:
    lda (dpWindowWork),y
    sta.w wSlotTail,x
    rep #$20
    iny
    lda (dpWindowWork),y
    sta.w wSlotTailAddress,x
    sep #$20
    iny
    iny
    phy
    jsr.w EraseWindowTail
    ply
    dec.b dpWindowBase
    bne RestoreTailRecord
NoTailHistory:
    rts
ErasePreviousTailsEnd:
.ENDS

; Clear the extra row or column by orientation. Case 4 falls through
; to clear a horizontal strip after the column.
.BANK 0 SLOT 0
.ORG $0D2E
.SECTION "EraseWindowTail" FORCE
EraseWindowTail:
    lda.w wSlotTail,x
    beq NoTailExtension
    dec a
    beq ClearBottomExtension
    dec a
    beq ClearTopExtension
    dec a
    beq ClearLeftExtension
    dec a
    beq ClearRightExtension
    dec a
    beq ClearBottomExtension
    bra ClearTopExtension
ClearRightExtension:
    rep #$20
    lda.w wSlotTailAddress,x
    tay
    lda.w #$0000
    sta.w $0002,y
    sta.w $0042,y
    sta.w $0082,y
    sta.w $00C2,y
    sep #$20
ClearTopExtension:
    rep #$20
    lda.w wSlotTailAddress,x
    tay
    lda.w #$0000
    sta.w $0000,y
    sta.w $0002,y
    sta.w $0004,y
    sta.w $0006,y
    sep #$20
    bra NoTailExtension
ClearBottomExtension:
    rep #$20
    lda.w wSlotTailAddress,x
    tay
    lda.w #$0000
    sta.w $0040,y
    sta.w $0042,y
    sta.w $0044,y
    sta.w $0046,y
    sep #$20
    bra NoTailExtension
ClearLeftExtension:
    rep #$20
    lda.w wSlotTailAddress,x
    tay
    lda.w #$0000
    sta.w $0000,y
    sta.w $0040,y
    sta.w $0080,y
    sta.w $00C0,y
    sep #$20
NoTailExtension:
    rts
EraseWindowTailEnd:
.ENDS

; Called when FF:277A reaches the bottom edge.
.BANK 0 SLOT 0
.ORG $0DA5
.SECTION "ScrollWindowLong" FORCE
ScrollWindowLong:
    jsr.w ScrollWindow
    rtl
ScrollWindowLongEnd:
.ENDS

; Move choice addresses up two tile rows. Free the oldest row of glyph
; groups, then perform two single-tile scrolls with a frame between.
.BANK 0 SLOT 0
.ORG $0DA9
.SECTION "ScrollWindow" FORCE
ScrollWindow:
    phy
    lda.w wMenuRows
    beq FindOutgoingTiles
    rep #$20
    and.w #$00FF
    sta.b dpWindowRows
    ldx.w #$0000
ScrollChoiceAddress:
    lda.w wChoiceVram,x
    sec
    sbc.w #$0040
    sta.w wChoiceVram,x
    inx
    inx
    dec.b dpWindowRows
    bne ScrollChoiceAddress
    sep #$20
FindOutgoingTiles:
    ldx.w wTextSlotOffset
    ldy.w wSlotMapOffset,x
    lda.w wSlotWidth,x
    sta.b dpWindowCopy
FreeOutgoingTile:
    rep #$20
    lda.w wFieldBuffer,y
    sta.b dpWindowRows
    sep #$20
    jsl.l ReleaseTextTileLong
    iny
    iny
    iny
    iny
    dec.b dpWindowCopy
    bne FreeOutgoingTile
    jsr.w ShiftTextTilesUp
    jsr.w QueueTextArea
    jsr.w RunFrameWithoutVm
    jsr.w ShiftTextTilesUp
    jsr.w QueueTextArea
    jsr.w RunFrameWithoutVm
    ply
    rts
ScrollWindowEnd:
.ENDS

; Move height * 2 - 1 rows. Fill the last with blank tile 02 and attributes.
.BANK 0 SLOT 0
.ORG $0DFF
.SECTION "ShiftTextTilesUp" FORCE
ShiftTextTilesUp:
    ldx.w wTextSlotOffset
    lda.w wSlotWidth,x
    asl a
    rep #$20
    and.w #$00FF
    sta.b dpWindowColumns
    lda.w wSlotHeight,x
    and.w #$00FF
    asl a
    dec a
    sta.b dpWindowRows
    ldy.w wSlotMapOffset,x
ShiftTextRow:
    phy
    tya
    clc
    adc.w #$0040
    tax
    lda.b dpWindowColumns
    sta.b dpWindowCopy
ShiftTextWord:
    lda.w wFieldBuffer,x
    sta.w wFieldBuffer,y
    inx
    inx
    iny
    iny
    dec.b dpWindowCopy
    bne ShiftTextWord
    pla
    clc
    adc.w #$0040
    tay
    dec.b dpWindowRows
    bne ShiftTextRow
    sep #$20
    ldx.w wTextSlotOffset
    lda.w wSlotAttribute,x
    xba
    lda.b #$02
    rep #$20
BlankLastTextRow:
    sta.w wFieldBuffer,y
    iny
    iny
    dec.b dpWindowColumns
    bne BlankLastTextRow
    sep #$20
    rts
ShiftTextTilesUpEnd:
.ENDS

; Fill the interior with the slot's blank tile and attribute pair.
.BANK 0 SLOT 0
.ORG $0E56
.SECTION "FillTextArea" FORCE
FillTextArea:
    ldx.w wTextSlotOffset
    lda.w wSlotAttribute,x
    sta.b dpWindowBase+$1
    lda.b #$02
    sta.b dpWindowBase
    lda.w wSlotWidth,x
    asl a
    rep #$20
    and.w #$00FF
    sta.b dpWindowColumns
    lda.w wSlotHeight,x
    and.w #$00FF
    asl a
    sta.b dpWindowRows
    ldy.w wSlotMapOffset,x
FillInteriorRow:
    phy
    lda.b dpWindowColumns
    sta.b dpWindowCopy
FillInteriorTile:
    lda.b dpWindowBase
    sta.w wFieldBuffer,y
    inx
    inx
    iny
    iny
    dec.b dpWindowCopy
    bne FillInteriorTile
    pla
    clc
    adc.w #$0040
    tay
    dec.b dpWindowRows
    bne FillInteriorRow
    sep #$20
    rts
FillTextAreaEnd:
.ENDS

; Each row contributes one descriptor. Step $40 bytes in WRAM and
; $20 words in VRAM. Transfer four bytes per text column.
.BANK 0 SLOT 0
.ORG $0E98
.SECTION "QueueTextArea" FORCE
QueueTextArea:
    rep #$20
    ldx.w wTextSlotOffset
    lda.w wSlotMapOffset,x
    clc
    adc.w #wFieldBuffer
    sta.b dpWindowCopy
    lda.w wSlotMapOffset,x
    lsr a
    clc
    adc.w #$2800
    sta.b dpWindowColumns
    sep #$20
    lda.w wSlotWidth,x
    asl a
    asl a
    sta.b dpWindowRows
    lda.w wSlotHeight,x
    asl a
    sta.b dpWindowRows+$1
    ldx.b dpQueue0100Cursor
QueueInteriorRow:
    lda.b #$80
    sta.b $00,x
    lda.b #$7E
    sta.b $05,x
    lda.b dpWindowRows
    sta.b $06,x
    stz.b $07,x
    rep #$20
    lda.b dpWindowCopy
    sta.b $03,x
    lda.b dpWindowColumns
    sta.b $01,x
    txa
    clc
    adc.w #$0008
    tax
    lda.b dpWindowCopy
    clc
    adc.w #$0040
    sta.b dpWindowCopy
    lda.b dpWindowColumns
    clc
    adc.w #$0020
    sta.b dpWindowColumns
    sep #$20
    dec.b dpWindowRows+$1
    bne QueueInteriorRow
    stz.b $00,x
    stx.b dpQueue0100Cursor
    rts
QueueTextAreaEnd:
.ENDS

; Set both slot number and byte offset (number * $40).
.BANK 0 SLOT 0
.ORG $0EFA
.SECTION "SelectTextSlot" FORCE
SelectTextSlot:
    sta.w wCurrentTextSlot
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w wTextSlotOffset
    sep #$20
    rts
SelectTextSlotEnd:
.ENDS

; For IDs below eight select a block of eight via wTextPreset.
; Load defaults from FD:EB00, then consider the actor-relative path.
.BANK 0 SLOT 0
.ORG $0F0E
.SECTION "PositionWindow" FORCE
PositionWindow:
    pha
    cmp.b #$08
    bcs ScaleWindowPreset
    lda.w wTextPreset
    beq ScaleWindowPreset
    asl a
    asl a
    asl a
    sta.b dpWindowBase
    pla
    clc
    adc.b dpWindowBase
    pha
ScaleWindowPreset:
    pla
    pha
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w #$0074
    sta.b dpWindowReferenceY
    lda.w #$007C
    sta.b dpWindowReferenceX
    lda.w $D0D5
    cmp.w #$0800
    bne ReadWindowAnchor
    lda.w #$006C
    sta.b dpWindowReferenceY
    lda.w #$0074
    sta.b dpWindowReferenceX
ReadWindowAnchor:
    lda.w wWindowAnchorX
    sta.b dpWindowBase
    bmi AddWindowOffsetX
    sec
    sbc.w wWindowOffsetX
    bcc ResolveWindowY
    sta.b dpWindowBase
    bra ResolveWindowY
AddWindowOffsetX:
    clc
    adc.w wWindowOffsetX
    bcc ResolveWindowY
    sta.b dpWindowBase
ResolveWindowY:
    lda.w wWindowAnchorY
    sta.b dpWindowRow
    bmi AddWindowOffsetY
    sec
    sbc.w wWindowOffsetY
    bcc TestFixedCoordinates
    sta.b dpWindowRow
    bra TestFixedCoordinates
AddWindowOffsetY:
    clc
    adc.w wWindowOffsetY
    bcc TestFixedCoordinates
    sta.b dpWindowRow
TestFixedCoordinates:
    sep #$20
    lda.b dpWindowWork
    beq UseDescriptorPosition
    lda.w wWindowX
    sta.w wWindowLeft
    lda.w wWindowY
    sta.w wWindowTop
    bra ReadWindowDimensions
UseDescriptorPosition:
    lda.l $FDEB00,x
    sta.w wWindowLeft
    lda.l $FDEB01,x
    sta.w wWindowTop
ReadWindowDimensions:
    lda.l $FDEB02,x
    sta.w wWindowWidth
    lda.l $FDEB03,x
    sta.w wWindowHeight
    lda.l $FDEB05,x
    sta.w wWindowTail
    lda.l $FDEB06,x
    sta.w wWindowTailPosition
    lda.w wEventActor
    cmp.b #$FF
    beq ChooseWindowAnchor
    pla
    pha
    cmp.b #$20
    bcs ChooseWindowAnchor
    bit.b #$04
    bne AnchorToEventActor
    lda.b #$00
    bra IndexWindowAnchor
PositionWindowEnd:
.ENDS

; The fixed path jumps straight to overlap detection. The other path
; chooses actor or leader, then computes a side and clamps the left edge.
.BANK 0 SLOT 0
.ORG $0FD2
.SECTION "ChooseWindowAnchor" FORCE
ChooseWindowAnchor:
    jmp.w CheckWindowOverlaps
AnchorToEventActor:
    lda.w wEventActor
IndexWindowAnchor:
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tay
    lda.w wFieldObjects+$12,y
    sec
    sbc.b dpWindowRow
    bcc AboveWindowRange
    cmp.w #$00E0
    bcc LimitWindowY
    lda.w #$00E0
LimitWindowY:
    sec
    sbc.b dpWindowReferenceY
    sta.b dpWindowDistance
    bpl ActorBelowReference
    eor.w #$FFFF
    inc a
    cmp.w #$000A
    bcs PickVerticalSide
    lda.w wWindowTail
    and.w #$00FF
    cmp.w #$0001
    beq TestHorizontalTail
    cmp.w #$0005
    beq TestHorizontalTail
    bra PickVerticalSide
ActorBelowReference:
    cmp.w #$000A
    bcs PickVerticalSide
    lda.w wWindowTail
    and.w #$00FF
    cmp.w #$0002
    beq TestHorizontalTail
    cmp.w #$0006
    beq TestHorizontalTail
PickVerticalSide:
    lda.b dpWindowDistance
    bmi PlaceBelowActor
    clc
    adc.b dpWindowReferenceY
    sec
    sbc.w #$0010
    lsr a
    lsr a
    lsr a
    sep #$20
    sec
    sbc.w wWindowHeight
    sta.w wWindowTop
    lda.w wWindowTail
    dec a
    and.b #$04
    eor.b #$01
    sta.w wWindowTail
    bra TestHorizontalTail
AboveWindowRange:
    lda.w #$FFFC
    sec
    sbc.b dpWindowReferenceY
PlaceBelowActor:
    clc
    adc.b dpWindowReferenceY
    clc
    adc.w #$0010
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wWindowTop
    lda.w wWindowTail
    lda.w wWindowTail
    dec a
    and.b #$04
    eor.b #$02
    sta.w wWindowTail
TestHorizontalTail:
    sep #$20
    lda.w wWindowTail
    beq FinishNoHorizontalTail
    cmp.b #$03
    beq FinishNoHorizontalTail
    cmp.b #$04
    beq FinishNoHorizontalTail
    rep #$20
    lda.w wFieldObjects+$10,y
    sec
    sbc.b dpWindowBase
    sec
    sbc.b dpWindowReferenceX
    sta.b dpWindowDistance
    clc
    adc.b dpWindowReferenceX
    lsr a
    lsr a
    lsr a
    sep #$20
    pha
    lda.w wWindowWidth
    lsr a
    sta.w wWindowLeft
    lda.w wWindowTail
    cmp.b #$02
    beq ShiftUpperTail
    cmp.b #$06
    bne ComputeWindowLeft
ShiftUpperTail:
    dec.w wWindowLeft
    dec.w wWindowLeft
ComputeWindowLeft:
    pla
    sec
    sbc.w wWindowLeft
    bcs AcceptWindowLeft
    clc
    adc.w wWindowLeft
    sta.w wWindowTailPosition
    lda.b #$00
    sta.w wWindowLeft
    bra TestRightEdge
FinishNoHorizontalTail:
    jmp.w ClampTailPosition
AcceptWindowLeft:
    pha
    lda.w wWindowLeft
    sta.w wWindowTailPosition
    pla
    sta.w wWindowLeft
TestRightEdge:
    clc
    adc.w wWindowWidth
    cmp.b #$20
    bcc AdjustWindowTail
    sec
    sbc.b #$20
    sta.b dpWindowExcess
    clc
    adc.w wWindowTailPosition
    sta.w wWindowTailPosition
    lda.w wWindowLeft
    sec
    sbc.b dpWindowExcess
    sta.w wWindowLeft
AdjustWindowTail:
    dec.w wWindowTailPosition
    dec.w wWindowTailPosition
    lda.w wWindowTail
    beq EndWindowPosition
    cmp.b #$03
    beq EndWindowPosition
    cmp.b #$04
    beq EndWindowPosition
    cmp.b #$03
    bcc OffsetNormalTail
    dec.w wWindowTailPosition
    lda.w wWindowTailPosition
    bmi FlipTailTowardLeft
    cmp.b #$02
    bcs EndWindowPosition
FlipTailTowardLeft:
    clc
    adc.b #$05
    sta.w wWindowTailPosition
    lda.w wWindowTail
    and.b #$0B
    sta.w wWindowTail
    bra EndWindowPosition
OffsetNormalTail:
    inc.w wWindowTailPosition
    inc.w wWindowTailPosition
    inc.w wWindowTailPosition
    lda.w wWindowTailPosition
    clc
    adc.b #$05
    cmp.w wWindowWidth
    bcc EndWindowPosition
    lda.w wWindowTailPosition
    sec
    sbc.b #$04
    sta.w wWindowTailPosition
    lda.w wWindowTail
    ora.b #$04
    sta.w wWindowTail
EndWindowPosition:
    jmp.w ClampTailPosition
ChooseWindowAnchorEnd:
.ENDS

; Leave two tiles to the left and six to the right. Then compare all
; four slot rectangles. A conflict waits, closes and steps the field.
.BANK 0 SLOT 0
.ORG $121D
.SECTION "ClampTailPosition" FORCE
ClampTailPosition:
    sep #$20
    lda.w wWindowTailPosition
    cmp.b #$02
    bcs CheckRightTailMargin
    lda.b #$02
    sta.w wWindowTailPosition
    bra CheckWindowOverlaps
CheckRightTailMargin:
    lda.w wWindowWidth
    sec
    sbc.w wWindowTailPosition
    cmp.b #$06
    bcs CheckWindowOverlaps
    lda.w wWindowWidth
    sec
    sbc.b #$06
    sta.w wWindowTailPosition
CheckWindowOverlaps:
    ldy.w #$0000
    lda.b #$00
    sta.b dpWindowCopy
CompareActiveWindow:
    lda.w wFieldSlots,y
    beq NextWindowRectangle
    lda.w wWindowLeft
    cmp.w wSlotLeft,y
    bcs CompareRightEdge
    clc
    adc.w wWindowWidth
    cmp.w wSlotLeft,y
    bcc NextWindowRectangle
    bra CompareWindowY
CompareRightEdge:
    lda.w wSlotLeft,y
    clc
    adc.w wSlotFrameWidth,y
    cmp.w wWindowLeft
    bcc NextWindowRectangle
CompareWindowY:
    lda.w wWindowTop
    cmp.w wSlotTop,y
    bcs CompareLowerEdge
    clc
    adc.w wWindowHeight
    cmp.w wSlotTop,y
    bcc NextWindowRectangle
    bra CloseOverlappingSlot
CompareLowerEdge:
    lda.w wSlotTop,y
    clc
    adc.w wSlotFrameHeight,y
    cmp.w wWindowTop
    bcc NextWindowRectangle
CloseOverlappingSlot:
    phx
    phy
    pha
    lda.b dpWindowCopy
    sta.w wCurrentTextSlot
    sty.w wTextSlotOffset
    jsr.w WaitForDialogue
    jsr.w CloseCurrentSlot
    jsr.w RunFrameWithoutVm
    pla
    ply
    plx
NextWindowRectangle:
    rep #$20
    tya
    clc
    adc.w #$0040
    tay
    sep #$20
    inc.b dpWindowCopy
    cpy.w #$0100
    bne CompareActiveWindow
    pla
    rts
ClampTailPositionEnd:
.ENDS

; Set the text origin and dimensions, allocate two tile groups and
; compute the VRAM destination and pause prompt for this slot.
.BANK 0 SLOT 0
.ORG $12B5
.SECTION "InitializeTextSlot" FORCE
InitializeTextSlot:
    stz.b dpWindowWork
PositionAndInitializeSlot:
    jsr.w PositionWindow
    pha
    cmp.b #$08
    bcs LookupWindowDescriptor
    lda.w wTextPreset
    beq LookupWindowDescriptor
    asl a
    asl a
    asl a
    sta.b dpWindowBase
    pla
    clc
    adc.b dpWindowBase
    pha
LookupWindowDescriptor:
    pla
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$EB00
    sta.b dpWindowBase
    sep #$20
    lda.b #$FD
    sta.b dpWindowBase+$2
    lda.w wNextTextSlot
    sta.w wCurrentTextSlot
    inc.w wNextTextSlot
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w wTextSlotOffset
    tax
    sep #$20
    lda.w wWindowLeft
    sta.w wSlotLeft,x
    lda.w wWindowTop
    sta.w wSlotTop,x
    ldy.w #$0002
    lda [dpWindowBase],y
    sta.w wSlotFrameWidth,x
    iny
    lda [dpWindowBase],y
    sta.w wSlotFrameHeight,x
    iny
    lda [dpWindowBase],y
    sta.w wSlotAttribute,x
    iny
    lda.w wWindowTail
    sta.w wSlotTail,x
    lda.b #$00
    sta.w wSlotExtraTails,x
    iny
    lda.w wWindowTailPosition
    sta.w wSlotTailPosition,x
    iny
    lda [dpWindowBase],y
    sta.w wSlotInsetX,x
    iny
    lda [dpWindowBase],y
    sta.w wSlotInsetY,x
    iny
    lda [dpWindowBase],y
    sta.w wSlotWidth,x
    iny
    lda [dpWindowBase],y
    sta.w wSlotHeight,x
    stz.w wSlotGlyphPhase,x
    stz.w wSlotColumn,x
    stz.w wSlotRow,x
    lda.w wCurrentTextSlot
    rep #$20
    and.w #$00FF
    xba
    lsr a
    clc
    adc.w #$C898
    sta.w wSlotTileBuffer,x
    lda.w #$0080
    sta.b dpTextTile
    sep #$20
    phx
    jsl.l AllocateTextTileLong
    plx
    rep #$20
    lda.b dpTextTile
    sta.w wSlotTileStart,x
    sep #$20
    phx
    jsl.l AllocateTextTileLong
    plx
    rep #$20
    lda.b dpTextTile
    sta.w wSlotNextTile,x
    lda.w #$2400
    sta.w wSlotTileWord,x
    sep #$20
    lda.w wSlotTop,x
    clc
    adc.w wSlotInsetY,x
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    sta.b dpWindowBase
    lda.w wSlotLeft,x
    clc
    adc.w wSlotInsetX,x
    and.w #$00FF
    asl a
    clc
    adc.b dpWindowBase
    sta.w wSlotMapOffset,x
    lsr a
    clc
    adc.w #$2800
    sta.w wSlotVram,x
    lda.w wSlotTop,x
    clc
    adc.w wSlotFrameHeight,x
    sec
    sbc.w #$0003
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    sta.b dpWindowBase
    lda.w wSlotLeft,x
    clc
    adc.w wSlotFrameWidth,x
    sec
    sbc.w #$0003
    and.w #$00FF
    clc
    adc.b dpWindowBase
    clc
    adc.w #$2800
    sta.w wSlotPromptVram,x
    sep #$20
    rts
InitializeTextSlotEnd:
.ENDS

; Fill the inset region. The map byte offset is Y * 64 + X * 2.
.BANK 0 SLOT 0
.ORG $13E7
.SECTION "DrawWindowFrame" FORCE
DrawWindowFrame:
    lda.w wCurrentTextSlot
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w wSlotTop,x
    and.w #$00FF
    xba
    lsr a
    lsr a
    sta.b dpWindowBase
    lda.w wSlotLeft,x
    and.w #$00FF
    asl a
    clc
    adc.b dpWindowBase
    sta.w wSlotFrameOffset,x
    clc
    adc.w #wFieldBuffer
    sta.b dpWindowBase
    clc
    adc.w #$0042
    sta.b dpWindowRow
    sep #$20
    lda.w wSlotFrameWidth,x
    dec a
    dec a
    sta.b dpWindowWork+$2
    lda.w wSlotFrameHeight,x
    dec a
    dec a
    sta.b dpWindowWork+$1
BeginInsetRow:
    lda.b dpWindowWork+$2
    sta.b dpWindowWork
    ldy.w #$0000
FillFrameInset:
    lda.b #$02
    sta (dpWindowRow),y
    iny
    lda.w wSlotAttribute,x
    sta (dpWindowRow),y
    iny
    dec.b dpWindowWork
    bne FillFrameInset
    rep #$20
    lda.b dpWindowRow
    clc
    adc.w #$0040
    sta.b dpWindowRow
    sep #$20
    dec.b dpWindowWork+$1
    bne BeginInsetRow
DrawWindowFrameEnd:
.ENDS

; Emit both upper rows. The middle alternates two border tiles.
.BANK 0 SLOT 0
.ORG $1450
.SECTION "DrawWindowTop" FORCE
DrawWindowTop:
    rep #$20
    lda.b dpWindowBase
    sta.b dpWindowRow
    sep #$20
    lda.w wSlotAttribute,x
    xba
    lda.b #$04
    rep #$20
    sta (dpWindowRow)
    ldy.w #$0002
    inc a
    sta (dpWindowRow),y
    sep #$20
    iny
    iny
    lda.w wSlotFrameWidth,x
    dec a
    dec a
    dec a
    dec a
    sta.b dpWindowWork
    sta.b dpWindowWork+$1
    lda.w wSlotAttribute,x
    xba
    lda.b #$0C
AlternateTopTiles:
    rep #$20
    sta (dpWindowRow),y
    iny
    iny
    inc a
    sep #$20
    dec.b dpWindowWork
    beq TopRightCorner
    rep #$20
    sta (dpWindowRow),y
    iny
    iny
    dec a
    sep #$20
    dec.b dpWindowWork
    bne AlternateTopTiles
TopRightCorner:
    lda.b #$08
    rep #$20
    sta (dpWindowRow),y
    inc a
    iny
    iny
    sta (dpWindowRow),y
    sep #$20
    ldy.w #$0040
    lda.b #$14
    rep #$20
    sta (dpWindowRow),y
    iny
    iny
    inc a
    sta (dpWindowRow),y
    sep #$20
    iny
    iny
    lda.b #$1C
AlternateInnerTop:
    rep #$20
    sta (dpWindowRow),y
    iny
    iny
    inc a
    sep #$20
    dec.b dpWindowWork+$1
    beq InnerTopRight
    rep #$20
    sta (dpWindowRow),y
    iny
    iny
    dec a
    sep #$20
    dec.b dpWindowWork+$1
    bne AlternateInnerTop
InnerTopRight:
    lda.b #$18
    rep #$20
    sta (dpWindowRow),y
    inc a
    iny
    iny
    sta (dpWindowRow),y
    sep #$20
    rep #$20
DrawWindowTopEnd:
.ENDS

; Repeat a two-row border down the left and right edges.
.BANK 0 SLOT 0
.ORG $14E1
.SECTION "DrawWindowSides" FORCE
DrawWindowSides:
    lda.w #$0080
    clc
    adc.b dpWindowRow
    sta.b dpWindowRow
    lda.w wSlotFrameWidth,x
    and.w #$00FF
    dec a
    dec a
    asl a
    sta.b dpWindowWork+$1
    tay
    sep #$20
    lda.w wSlotFrameHeight,x
    dec a
    dec a
    lsr a
    sta.b dpWindowWork
DrawSidePair:
    lda.w wSlotAttribute,x
    xba
    lda.b #$20
    rep #$20
    ldy.w #$0000
    sta (dpWindowRow),y
    iny
    iny
    inc a
    sta (dpWindowRow),y
    sep #$20
    ldy.b dpWindowWork+$1
    lda.b #$22
    rep #$20
    sta (dpWindowRow),y
    iny
    iny
    inc a
    sta (dpWindowRow),y
    lda.b dpWindowRow
    clc
    adc.w #$0040
    sta.b dpWindowRow
    sep #$20
    lda.w wSlotAttribute,x
    xba
    lda.b #$30
    rep #$20
    ldy.w #$0000
    sta (dpWindowRow),y
    iny
    iny
    inc a
    sta (dpWindowRow),y
    sep #$20
    ldy.b dpWindowWork+$1
    lda.b #$32
    rep #$20
    sta (dpWindowRow),y
    iny
    iny
    inc a
    sta (dpWindowRow),y
    lda.b dpWindowRow
    clc
    adc.w #$0040
    sta.b dpWindowRow
    sep #$20
    dec.b dpWindowWork
    bne DrawSidePair
DrawWindowSidesEnd:
.ENDS

; Build the bottom two rows and set the active byte. Skip the tail
; dispatcher if there is no tail.
.BANK 0 SLOT 0
.ORG $1559
.SECTION "DrawWindowBottom" FORCE
DrawWindowBottom:
    lda.w wSlotFrameHeight,x
    dec a
    dec a
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    clc
    adc.b dpWindowBase
    sta.b dpWindowRow
    sep #$20
    lda.w wSlotAttribute,x
    xba
    lda.b #$06
    rep #$20
    sta (dpWindowRow)
    ldy.w #$0002
    inc a
    sta (dpWindowRow),y
    sep #$20
    iny
    iny
    lda.w wSlotFrameWidth,x
    dec a
    dec a
    dec a
    dec a
    sta.b dpWindowWork
    sta.b dpWindowWork+$1
    lda.w wSlotAttribute,x
    xba
    lda.b #$0E
AlternateInnerBottom:
    rep #$20
    sta (dpWindowRow),y
    inc a
    iny
    iny
    sep #$20
    dec.b dpWindowWork
    beq InnerBottomRight
    rep #$20
    sta (dpWindowRow),y
    dec a
    iny
    iny
    sep #$20
    dec.b dpWindowWork
    bne AlternateInnerBottom
InnerBottomRight:
    lda.b #$0A
    rep #$20
    sta (dpWindowRow),y
    inc a
    iny
    iny
    sta (dpWindowRow),y
    sep #$20
    rep #$20
    lda.b dpWindowRow
    clc
    adc.w #$0040
    sta.b dpWindowRow
    sep #$20
    lda.w wSlotAttribute,x
    xba
    lda.b #$16
    rep #$20
    sta (dpWindowRow)
    ldy.w #$0002
    inc a
    sta (dpWindowRow),y
    sep #$20
    iny
    iny
    lda.b #$1E
AlternateBottomTiles:
    rep #$20
    sta (dpWindowRow),y
    iny
    iny
    inc a
    sep #$20
    dec.b dpWindowWork+$1
    beq BottomRightCorner
    rep #$20
    sta (dpWindowRow),y
    iny
    iny
    dec a
    sep #$20
    dec.b dpWindowWork+$1
    bne AlternateBottomTiles
BottomRightCorner:
    lda.b #$1A
    rep #$20
    sta (dpWindowRow),y
    inc a
    iny
    iny
    sta (dpWindowRow),y
    sep #$20
    lda.b #$01
    sta.w wFieldSlots,x
    lda.w wSlotTail,x
    bne DispatchWindowTail
SendWindowFrame:
    jsr.w QueueWindowFrame
    rts
DrawWindowBottomEnd:
.ENDS

; Push a synthetic RTS address for the shared upload call at 160C.
; Then save X for the selected handler to pull. Types are one-based.
.BANK 0 SLOT 0
.ORG $1610
.SECTION "DispatchWindowTail" FORCE
DispatchWindowTail:
    ldy.w #SendWindowFrame-1
    phy
    dec a
    rep #$20
    and.w #$00FF
    asl a
    phx
    tax
    sep #$20
    jmp (WindowTailHandlers,x)
DispatchWindowTailEnd:
.ENDS

; Save the current type and map address before installing another tail.
; The caller restricts the new zero-based orientation to 0..5.
.BANK 0 SLOT 0
.ORG $1622
.SECTION "AppendWindowTail" FORCE
AppendWindowTail:
    lda.w wSlotExtraTails,x
    asl a
    clc
    adc.w wSlotExtraTails,x
    rep #$20
    and.w #$00FF
    sta.b dpWindowWork
    txa
    clc
    adc.b dpWindowWork
    tay
    lda.w wSlotTailAddress,x
    sta.w wSlotTailHistory+$1,y
    sep #$20
    lda.w wSlotTail,x
    sta.w wSlotTailHistory,y
    inc.w wSlotExtraTails,x
    lda.b dpWindowBase
    sta.w wSlotTailPosition,x
    lda.b dpWindowBase+$1
    inc a
    sta.w wSlotTail,x
    bra DispatchWindowTail
AppendWindowTailEnd:
.ENDS

; Bottom edge, four by two tiles with horizontal flip.
.BANK 0 SLOT 0
.ORG $1654
.SECTION "DrawBottomTailFlipped" FORCE
DrawBottomTailFlipped:
    plx
    lda.w wSlotTailPosition,x
    asl a
    sta.b dpWindowBase
    stz.b dpWindowBase+$1
    lda.w wSlotFrameHeight,x
    dec a
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    clc
    adc.b dpWindowBase
    clc
    adc.w wSlotFrameOffset,x
    clc
    adc.w #wFieldBuffer
    sta.b dpWindowBase
    sta.w wSlotTailAddress,x
    sep #$20
    lda.w wSlotAttribute,x
    ora.b #$40
    xba
    lda.b #$2D
    clc
    adc.w wTextMode
    rep #$20
    sta (dpWindowBase)
    ldy.w #$0002
    dec a
    sta (dpWindowBase),y
    iny
    iny
    sep #$20
    lda.b #$2B
    clc
    adc.w wTextMode
    rep #$20
    sta (dpWindowBase),y
    iny
    iny
    dec a
    sta (dpWindowBase),y
    sep #$20
    lda.b #$3D
    clc
    adc.w wTextMode
    rep #$20
    ldy.w #$0040
    sta (dpWindowBase),y
    iny
    iny
    dec a
    sta (dpWindowBase),y
    iny
    iny
    sep #$20
    lda.b #$3B
    clc
    adc.w wTextMode
    rep #$20
    sta (dpWindowBase),y
    iny
    iny
    dec a
    sta (dpWindowBase),y
    sep #$20
    rts
DrawBottomTailFlippedEnd:
.ENDS

; Bottom edge, unflipped. wTextMode offsets the tile IDs.
.BANK 0 SLOT 0
.ORG $16CE
.SECTION "DrawBottomTail" FORCE
DrawBottomTail:
    plx
    lda.w wSlotTailPosition,x
    asl a
    sta.b dpWindowBase
    stz.b dpWindowBase+$1
    lda.w wSlotFrameHeight,x
    dec a
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    clc
    adc.b dpWindowBase
    clc
    adc.w wSlotFrameOffset,x
    clc
    adc.w #wFieldBuffer
    sta.b dpWindowBase
    sta.w wSlotTailAddress,x
    sep #$20
    lda.w wSlotAttribute,x
    xba
    lda.b #$2A
    clc
    adc.w wTextMode
    rep #$20
    sta (dpWindowBase)
    ldy.w #$0002
    inc a
    sta (dpWindowBase),y
    iny
    iny
    inc a
    sta (dpWindowBase),y
    iny
    iny
    inc a
    sta (dpWindowBase),y
    sep #$20
    lda.b #$3A
    clc
    adc.w wTextMode
    rep #$20
    ldy.w #$0040
    sta (dpWindowBase),y
    iny
    iny
    inc a
    sta (dpWindowBase),y
    iny
    iny
    inc a
    sta (dpWindowBase),y
    iny
    iny
    inc a
    sta (dpWindowBase),y
    sep #$20
    rts
DrawBottomTailEnd:
.ENDS

; Top edge, vertical flip. Starts one tile row above the frame.
.BANK 0 SLOT 0
.ORG $1734
.SECTION "DrawTopTail" FORCE
DrawTopTail:
    plx
    lda.w wSlotTailPosition,x
    asl a
    rep #$20
    and.w #$00FF
    clc
    adc.w wSlotFrameOffset,x
    clc
    adc.w #wFieldBuffer
    sec
    sbc.w #$0040
    sta.b dpWindowBase
    sta.w wSlotTailAddress,x
    sep #$20
    lda.w wSlotAttribute,x
    ora.b #$80
    xba
    lda.b #$3A
    clc
    adc.w wTextMode
    rep #$20
    sta (dpWindowBase)
    ldy.w #$0002
    inc a
    sta (dpWindowBase),y
    iny
    iny
    sep #$20
    lda.b #$3C
    clc
    adc.w wTextMode
    rep #$20
    sta (dpWindowBase),y
    iny
    iny
    inc a
    sta (dpWindowBase),y
    sep #$20
    lda.b #$2A
    clc
    adc.w wTextMode
    rep #$20
    ldy.w #$0040
    sta (dpWindowBase),y
    iny
    iny
    inc a
    sta (dpWindowBase),y
    iny
    iny
    sep #$20
    lda.b #$2C
    clc
    adc.w wTextMode
    rep #$20
    sta (dpWindowBase),y
    iny
    iny
    inc a
    sta (dpWindowBase),y
    sep #$20
    rts
DrawTopTailEnd:
.ENDS

; Top edge, both axes flipped.
.BANK 0 SLOT 0
.ORG $17A4
.SECTION "DrawTopTailFlipped" FORCE
DrawTopTailFlipped:
    plx
    lda.w wSlotTailPosition,x
    asl a
    rep #$20
    and.w #$00FF
    clc
    adc.w wSlotFrameOffset,x
    clc
    adc.w #wFieldBuffer
    sec
    sbc.w #$0040
    sta.b dpWindowBase
    sta.w wSlotTailAddress,x
    sep #$20
    lda.w wSlotAttribute,x
    ora.b #$C0
    xba
    lda.b #$3D
    clc
    adc.w wTextMode
    rep #$20
    sta (dpWindowBase)
    ldy.w #$0002
    dec a
    sta (dpWindowBase),y
    iny
    iny
    dec a
    sta (dpWindowBase),y
    iny
    iny
    dec a
    sta (dpWindowBase),y
    sep #$20
    lda.b #$2D
    clc
    adc.w wTextMode
    rep #$20
    ldy.w #$0040
    sta (dpWindowBase),y
    iny
    iny
    dec a
    sta (dpWindowBase),y
    iny
    iny
    dec a
    sta (dpWindowBase),y
    iny
    iny
    dec a
    sta (dpWindowBase),y
    sep #$20
    rts
DrawTopTailFlippedEnd:
.ENDS

; Left edge, two by four tiles, starting one column outside the frame.
.BANK 0 SLOT 0
.ORG $1802
.SECTION "DrawLeftTail" FORCE
DrawLeftTail:
    plx
    lda.w wSlotTailPosition,x
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    clc
    adc.w wSlotFrameOffset,x
    clc
    adc.w #wFieldBuffer
    dec a
    dec a
    sta.b dpWindowBase
    sta.w wSlotTailAddress,x
    sep #$20
    lda.w wSlotAttribute,x
    xba
    lda.b #$2E
    rep #$20
    sta (dpWindowBase)
    ldy.w #$0002
    inc a
    sta (dpWindowBase),y
    sep #$20
    lda.b #$3E
    ldy.w #$0040
    rep #$20
    sta (dpWindowBase),y
    iny
    iny
    inc a
    sta (dpWindowBase),y
    sep #$20
    lda.b #$40
    ldy.w #$0080
    rep #$20
    sta (dpWindowBase),y
    iny
    iny
    inc a
    sta (dpWindowBase),y
    sep #$20
    lda.b #$50
    ldy.w #$00C0
    rep #$20
    sta (dpWindowBase),y
    iny
    iny
    inc a
    sta (dpWindowBase),y
    sep #$20
    rts
DrawLeftTailEnd:
.ENDS

; Right edge, horizontal flip. Start in the rightmost column.
.BANK 0 SLOT 0
.ORG $1862
.SECTION "DrawRightTail" FORCE
DrawRightTail:
    plx
    lda.w wSlotFrameWidth,x
    dec a
    asl a
    sta.b dpWindowBase
    stz.b dpWindowBase+$1
    lda.w wSlotTailPosition,x
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    clc
    adc.b dpWindowBase
    clc
    adc.w wSlotFrameOffset,x
    clc
    adc.w #wFieldBuffer
    sta.b dpWindowBase
    sta.w wSlotTailAddress,x
    sep #$20
    lda.w wSlotAttribute,x
    ora.b #$40
    xba
    lda.b #$2F
    rep #$20
    sta (dpWindowBase)
    ldy.w #$0002
    dec a
    sta (dpWindowBase),y
    sep #$20
    lda.b #$3F
    ldy.w #$0040
    rep #$20
    sta (dpWindowBase),y
    iny
    iny
    dec a
    sta (dpWindowBase),y
    sep #$20
    lda.b #$41
    ldy.w #$0080
    rep #$20
    sta (dpWindowBase),y
    dec a
    iny
    iny
    sta (dpWindowBase),y
    sep #$20
    lda.b #$51
    ldy.w #$00C0
    rep #$20
    sta (dpWindowBase),y
    iny
    iny
    dec a
    sta (dpWindowBase),y
    sep #$20
    rts
DrawRightTailEnd:
.ENDS

; Expand the transfer rectangle for tails. Saved tails include both
; extra rows. Restore the slot offset after appending the descriptors.
.BANK 0 SLOT 0
.ORG $18DA
.SECTION "QueueWindowFrame" FORCE
QueueWindowFrame:
    rep #$20
    lda.w wSlotFrameOffset,x
    clc
    adc.w #wFieldBuffer
    sta.b dpWindowBase
    lda.w wSlotFrameOffset,x
    lsr a
    clc
    adc.w #$2800
    sta.b dpWindowRow
    sep #$20
    lda.w wSlotExtraTails,x
    beq SizeSingleTail
    lda.w wSlotFrameWidth,x
    asl a
    sta.b dpWindowWork
    lda.w wSlotFrameHeight,x
    inc a
    inc a
    sta.b dpWindowWork+$1
    rep #$20
    lda.b dpWindowRow
    sec
    sbc.w #$0020
    sta.b dpWindowRow
    lda.b dpWindowBase
    sec
    sbc.w #$0040
    sta.b dpWindowBase
    sep #$20
    bra StartFrameTransfers
SizeSingleTail:
    lda.w wSlotTail,x
    cmp.b #$03
    bne FrameWidthWithTail
    rep #$20
    dec.b dpWindowRow
    dec.b dpWindowBase
    dec.b dpWindowBase
    sep #$20
FrameWidthWithTail:
    lda.w wSlotFrameWidth,x
    asl a
    sta.b dpWindowWork
    lda.w wSlotTail,x
    cmp.b #$03
    bcc FrameHeightWithTail
    cmp.b #$05
    bcs FrameHeightWithTail
    inc.b dpWindowWork
    inc.b dpWindowWork
FrameHeightWithTail:
    lda.w wSlotFrameHeight,x
    sta.b dpWindowWork+$1
    lda.w wSlotTail,x
    beq StartFrameTransfers
    inc.b dpWindowWork+$1
    dec a
    beq StartFrameTransfers
    cmp.b #$04
    beq StartFrameTransfers
    rep #$20
    lda.b dpWindowRow
    sec
    sbc.w #$0020
    sta.b dpWindowRow
    lda.b dpWindowBase
    sec
    sbc.w #$0040
    sta.b dpWindowBase
    sep #$20
StartFrameTransfers:
    phx
    ldx.b dpQueue0100Cursor
QueueFrameRow:
    lda.b #$80
    sta.b $00,x
    lda.b #$7E
    sta.b $05,x
    lda.b dpWindowWork
    sta.b $06,x
    stz.b $07,x
    rep #$20
    lda.b dpWindowBase
    sta.b $03,x
    lda.b dpWindowRow
    sta.b $01,x
    txa
    clc
    adc.w #$0008
    tax
    lda.b dpWindowBase
    clc
    adc.w #$0040
    sta.b dpWindowBase
    lda.b dpWindowRow
    clc
    adc.w #$0020
    sta.b dpWindowRow
    sep #$20
    dec.b dpWindowWork+$1
    bne QueueFrameRow
    stz.b $00,x
    stx.b dpQueue0100Cursor
    plx
    rts
QueueWindowFrameEnd:
.ENDS
