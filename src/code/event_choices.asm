; 24 advance the active slot by one row.
.BANK 0 SLOT 0
.ORG $1EA1
.SECTION "EventNewline" FORCE
EventNewline:
    jsr.w NextTextRow
    jmp.w AdvanceEventByte
EventNewlineEnd:
.ENDS

; Scroll at the row limit. Reset the column and tile state.
; Map word = $2800 + (slot map byte offset + row * $80) / 2.
.BANK 0 SLOT 0
.ORG $1EA7
.SECTION "NextTextRow" FORCE
NextTextRow:
    ldy.w wTextSlotOffset
    lda.w wSlotRow,y
    inc a
    sta.w wSlotRow,y
    cmp.w wSlotHeight,y
    bne ResetTextColumn
    dec a
    sta.w wSlotRow,y
    jsr.w ScrollWindow
ResetTextColumn:
    lda.b #$00
    sta.w wSlotColumn,y
    lda.b #$00
    sta.w wSlotGlyphPhase,y
    rep #$20
    lda.w wSlotNextTile,y
    sta.w wSlotTileStart,y
    sta.b dpTextTile
    sep #$20
    jsl.l AllocateTextTileLong
    rep #$20
    lda.b dpTextTile
    sta.w wSlotNextTile,y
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
    rts
NextTextRowEnd:
.ENDS

; 4F40 reset both axes, starting the tile cursor at $80.
.BANK 0 SLOT 0
.ORG $1EF5
.SECTION "ResetEventWindow" FORCE
ResetEventWindow:
    jsl.l ReleaseSlotTilesLong
    jsr.w FillTextArea
    jsr.w QueueTextArea
    ldy.w wTextSlotOffset
    lda.b #$00
    sta.w wSlotRow,y
    sta.w wSlotColumn,y
    lda.b #$00
    sta.w wSlotGlyphPhase,y
    rep #$20
    lda.w #$0080
    sta.b dpTextTile
    sep #$20
    jsl.l AllocateTextTileLong
    rep #$20
    lda.b dpTextTile
    sta.w wSlotTileStart,y
    sep #$20
    jsl.l AllocateTextTileLong
    rep #$20
    lda.b dpTextTile
    sta.w wSlotNextTile,y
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
    jmp.w AdvanceEventByte
ResetEventWindowEnd:
.ENDS

; 25 start recording from row zero with the first choice selected.
.BANK 0 SLOT 0
.ORG $1F49
.SECTION "BeginEventChoices" FORCE
BeginEventChoices:
    stz.w wRecordingChoice
    stz.w wMenuRows
    stz.w wMenuChoice
    jmp.w AdvanceEventByte
BeginEventChoicesEnd:
.ENDS

; 26 allocate a $20-byte row. Initialize its count and fifteen tile words.
; Save the destination separately, indexed by row * 2.
.BANK 0 SLOT 0
.ORG $1F55
.SECTION "AddEventChoice" FORCE
AddEventChoice:
    lda.w wMenuRows
    rep #$20
    and.w #$00FF
    asl a
    tax
    ldy.w wTextSlotOffset
    lda.w wSlotVram,y
    sta.w wChoiceVram,x
    lda.w wMenuRows
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w #$0000
    sta.w wChoiceRecords,x
    lda.w wSlotTileWord,y
    ldy.w #$000F
    inx
    inx
InitializeChoiceWords:
    sta.w wChoiceRecords,x
    inx
    inx
    dey
    bne InitializeChoiceWords
    sep #$20
    inc.w wMenuRows
    lda.b #$01
    sta.w wRecordingChoice
    jmp.w AdvanceEventByte
AddEventChoiceEnd:
.ENDS

; 31 ignore B. The normal confirm path follows.
.BANK 0 SLOT 0
.ORG $1F97
.SECTION "RequireEventChoice" FORCE
RequireEventChoice:
    lda.b #$01
    sta.w wRequireConfirm
    bra DrawCurrentChoice
RequireEventChoiceEnd:
.ENDS

; 27 allow B to return FF. A or B must be the only bit in its byte.
; Compare both held bytes and wait fifteen calls before repeating.
.BANK 0 SLOT 0
.ORG $1F9E
.SECTION "ConfirmEventChoice" FORCE
ConfirmEventChoice:
    stz.w wRequireConfirm
DrawCurrentChoice:
    stz.w wRecordingChoice
    lda.w wMenuChoice
    jsr.w HighlightChoice
    lda.w wMenuChoice
    jsr.w QueueChoiceTiles
    jsr.w RunSpriteFrame
    lda.b #$0F
    sta.b dpChoiceDelay
WaitForChoiceInput:
    jsr.w RunFrameWithoutVm
    jsr.w PulseChoiceColor
    lda.b dpPadHeld
    cmp.b dpChoicePrevious
    bne UpdateChoiceInput
    lda.b dpPadHeld+1
    cmp.b dpChoicePrevious+1
    bne UpdateChoiceInput
    dec.b dpChoiceDelay
    bne WaitForChoiceInput
UpdateChoiceInput:
    lda.b #$0F
    sta.b dpChoiceDelay
    lda.b dpPadHeld
    sta.b dpChoicePrevious
    cmp.b #$80
    beq AcceptEventChoice
    lda.b dpPadHeld+1           ; High byte includes B and directions
    sta.b dpChoicePrevious+1
    lda.b dpPadHeld+1
    cmp.b #$80
    beq CancelEventChoice
    lda.b dpPadHeld+1
    and.b #$0F
    beq WaitForChoiceInput
    jsr.w ChoiceReturnStub
    lda.w wMenuChoice
    jsr.w UnhighlightChoice
    lda.w wMenuChoice
    jsr.w QueueChoiceTiles
    jsr.w RunFrameWithoutVm
    lda.b dpPadHeld+1
    and.b #$0A
    beq MoveToNextChoice
    dec.w wMenuChoice
    lda.w wMenuChoice
    cmp.b #$FF
    bne DrawCurrentChoice
WrapToLastChoice:
    lda.w wMenuRows
    dec a
    sta.w wMenuChoice
    jsr.w RunLightFrame
    bra DrawCurrentChoice
MoveToNextChoice:
    inc.w wMenuChoice
    lda.w wMenuChoice
    cmp.w wMenuRows
    bne DrawNextChoice
    stz.w wMenuChoice
DrawNextChoice:
    jsr.w RunLightFrame
    jmp.w DrawCurrentChoice
CancelEventChoice:
    lda.w wRequireConfirm
    bne WaitForChoiceInput
    jsr.w ChoiceReturnStub
    lda.b #$FF
    sta.w wMenuChoice
AcceptEventChoice:
    jsr.w ChoiceReturnStub
    stz.w wHighlightPhase
    jsr.w PulseChoiceColor
    jsr.w RunLightFrame
    jmp.w AdvanceEventByte
ConfirmEventChoiceEnd:
.ENDS

; 4F34 return $80 + slot or FF in scratch. ID $12 also accepts IDs $21..28.
.BANK 0 SLOT 0
.ORG $2047
.SECTION "FindPartyCharacter" FORCE
FindPartyCharacter:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.b dpEventArgument
    lda.b #$80
    sta.b dpEventArgument+$2
    lda.w wPartyCount
    sta.b dpEventArgument+$1
    ldx.w #$0000
MatchPartyCharacter:
    lda.w wPartyMembers,x
    cmp.b dpEventArgument
    beq SavePartyMatch
    lda.b dpEventArgument
    cmp.b #$12
    bne NextPartyCharacter
    lda.w wPartyMembers,x
    cmp.b #$21
    bcc NextPartyCharacter
    cmp.b #$29
    bcc SavePartyMatch
NextPartyCharacter:
    rep #$20
    txa
    clc
    adc.w #$0080
    tax
    sep #$20
    inc.b dpEventArgument+$2
    dec.b dpEventArgument+$1
    bne MatchPartyCharacter
    lda.b #$FF
    sta.w wEventScratch
    jmp.w AdvanceEventByte
SavePartyMatch:
    lda.b dpEventArgument+$2
    sta.w wEventScratch
    jmp.w AdvanceEventByte
FindPartyCharacterEnd:
.ENDS

; 4B only reset facing on change.
.BANK 0 SLOT 0
.ORG $2095
.SECTION "SelectEventActor" FORCE
SelectEventActor:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    cmp.w wEventActor
    beq KeepActorFacing
    sta.w wEventActor
    lda.b #$FF
    sta.w wEventFacing
KeepActorFacing:
    jmp.w AdvanceEventByte
SelectEventActorEnd:
.ENDS

; 4F33 copy two object coordinates and request BG3 scroll restoration.
; FF resets the actor to zero but remains in A. With DBR=7E, X=3FC0
; crosses the bank boundary and loads X/Y from 7F:196A/196C, outside
; the field actor array. Do not fold this case into the slot-zero path.
.BANK 0 SLOT 0
.ORG $20AD
.SECTION "CaptureEventOrigin" FORCE
CaptureEventOrigin:
    lda.w wEventActor
    cmp.b #$FF
    bne ScaleOriginActor
    lda.b #$00
    sta.w wEventActor
    lda.b #$FF                  ; The following load also supplies the offset calculation
    sta.w wEventFacing
ScaleOriginActor:
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tax
    lda.w wFieldObjects+$10,x
    sta.w wTextOriginX
    lda.w wFieldObjects+$12,x
    sta.w wTextOriginY
    lda.w #$FFF4
    sta.w wTextScrollX
    lda.w #$FFF4
    sta.w wTextScrollY
    sep #$20
    lda.b #$01
    sta.w wBg3ScrollPending
    sta.w wResetScrollAfterEvent
    jmp.w AdvanceEventByte
CaptureEventOriginEnd:
.ENDS

; 4F31 store three adjacent little-endian words at F323.
.BANK 0 SLOT 0
.ORG $20EC
.SECTION "ReadEventTriple" FORCE
ReadEventTriple:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    sta.w wEventTriple
    inc.b dpEventCursor
    inc.b dpEventCursor
    lda [dpEventCursor]
    sta.w wEventTriple+$2
    inc.b dpEventCursor
    inc.b dpEventCursor
    lda [dpEventCursor]
    sta.w wEventTriple+$4
    inc.b dpEventCursor
    sep #$20
    jmp.w AdvanceEventByte
ReadEventTripleEnd:
.ENDS

; 4F30 pass the pair to 1622 for a second byte below six.
.BANK 0 SLOT 0
.ORG $210E
.SECTION "ReadWindowParameters" FORCE
ReadWindowParameters:
    ldx.w wTextSlotOffset
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.b dpEventArgument
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    cmp.b #$06
    bcs EndWindowParameters
    sta.b dpEventArgument+$1
    jsr.w AppendWindowTail
EndWindowParameters:
    jmp.w AdvanceEventByte
ReadWindowParametersEnd:
.ENDS

; 28 activate or select slot zero.
.BANK 0 SLOT 0
.ORG $212F
.SECTION "OpenFirstSlot" FORCE
OpenFirstSlot:
    ldy.w #$0000
    lda.w wFieldSlots,y
    bne ReuseFirstSlot
    lda.b #$00
    jsr.w OpenActorWindow
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    jmp.w AdvanceEventByte
OpenFirstSlotEnd:
.ENDS

; 29 activate or select slot one.
.BANK 0 SLOT 0
.ORG $2149
.SECTION "OpenSecondSlot" FORCE
OpenSecondSlot:
    ldy.w #$0040
    lda.w wFieldSlots,y
    bne ReuseSecondSlot
    lda.b #$01
    jsr.w OpenActorWindow
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    jmp.w AdvanceEventByte
OpenSecondSlotEnd:
.ENDS

; Switch active slot. Add a newline only for a nonzero column.
.BANK 0 SLOT 0
.ORG $2163
.SECTION "ReuseFirstSlot" FORCE
ReuseFirstSlot:
    lda.b #$00
    bra SelectOccupiedSlot
ReuseSecondSlot:
    lda.b #$01
SelectOccupiedSlot:
    jsr.w SelectTextSlot
    ldy.w wTextSlotOffset
    lda.w wSlotColumn,y
    beq EndSlotSelection
    jsr.w NextTextRow
EndSlotSelection:
    jmp.w AdvanceEventByte
ReuseFirstSlotEnd:
.ENDS

; Called on movement, cancellation and confirmation. No side effects here.
.BANK 0 SLOT 0
.ORG $217A
.SECTION "ChoiceReturnStub" FORCE
ChoiceReturnStub:
    rts
ChoiceReturnStubEnd:
.ENDS

; 2A skip the close service for an empty slot.
.BANK 0 SLOT 0
.ORG $217B
.SECTION "CloseEventWindow" FORCE
CloseEventWindow:
    ldy.w wTextSlotOffset
    lda.w wFieldSlots,y
    beq AdvanceAfterClose
    jsr.w CloseCurrentSlot
AdvanceAfterClose:
    jmp.w AdvanceEventByte
CloseEventWindowEnd:
.ENDS

; Finalize display, optionally restore BG3 scroll and select the first
; remaining slot. Slot zero is the fallback when all are closed.
.BANK 0 SLOT 0
.ORG $2189
.SECTION "CloseCurrentSlot" FORCE
CloseCurrentSlot:
    jsl.l ReleaseSlotTilesLong
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    lda.w wCurrentTextSlot
    jsr.w ClearWindowSlot
    lda.w wResetScrollAfterEvent
    beq WaitTextClosed
    lda.w $D2D8
    and.b #$20
    bne ResetTextScroll
    stz.w wBg3ScrollPending
ResetTextScroll:
    stz.w wResetScrollAfterEvent
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    lda.b #$00
    sta.l BG3VOFS
    sta.l BG3VOFS
    lda.b #$00
    sta.l BG3HOFS
    sta.l BG3HOFS
WaitTextClosed:
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    lda.w wFieldSlots
    bne PreferFirstSlot
    lda.w wFieldSlots+$40
    bne PreferSecondSlot
    lda.w wFieldSlots+$80
    bne PreferThirdSlot
    lda.w wFieldSlots+$C0
    bne PreferFourthSlot
PreferFirstSlot:
    lda.b #$00
SwitchRemainingSlot:
    jsr.w SelectTextSlot
    rts
PreferSecondSlot:
    lda.b #$01
    bra SwitchRemainingSlot
PreferThirdSlot:
    lda.b #$02
    bra SwitchRemainingSlot
PreferFourthSlot:
    lda.b #$03
    bra SwitchRemainingSlot
CloseCurrentSlotEnd:
.ENDS

; 48 index, count, bytes. Treat a zero count as one at runtime.
; The lossless archive requires an explicit positive count.
.BANK 0 SLOT 0
.ORG $21FD
.SECTION "FillEventScratch" FORCE
FillEventScratch:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    bne SetFillCount
    lda.b #$01
SetFillCount:
    sta.b dpEventArgument
FillNextEventByte:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.w wEventScratch,x
    inx
    dec.b dpEventArgument
    bne FillNextEventByte
    jmp.w AdvanceEventByte
FillEventScratchEnd:
.ENDS

; Select palette 1 for the old row.
.BANK 0 SLOT 0
.ORG $382B
.SECTION "UnhighlightChoice" FORCE
UnhighlightChoice:
    rep #$20
    pha
    lda.w #$0400
    sta.b dpEventArgument
    bra SetChoicePalette
UnhighlightChoiceEnd:
.ENDS

; Select palette 3 for the new row.
.BANK 0 SLOT 0
.ORG $3835
.SECTION "HighlightChoice" FORCE
HighlightChoice:
    rep #$20
    pha
    lda.w #$0C00
    sta.b dpEventArgument
    bra SetChoicePalette
HighlightChoiceEnd:
.ENDS

; Replace bits 10..12 in the counted tile words. Assumes nonzero count.
.BANK 0 SLOT 0
.ORG $383F
.SECTION "SetChoicePalette" FORCE
SetChoicePalette:
    pla                         ; Both entry branches have M=0.
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax                         ; 32-byte choice record
    lda.w wChoiceRecords,x
    tay
ChangeChoiceWord:
    lda.w wChoiceTileWords,x
    and.w #$E3FF
    ora.b dpEventArgument       ; palette mask selected before the branch
    sta.w wChoiceTileWords,x
    inx
    inx
    dey
    bne ChangeChoiceWord
    sep #$20
    rts
SetChoicePaletteEnd:
.ENDS

; Advance a 63-step reflected phase. Queue a two-byte palette write.
.BANK 0 SLOT 0
.ORG $3860
.SECTION "PulseChoiceColor" FORCE
PulseChoiceColor:
    lda.w wHighlightPhase
    inc a
    cmp.b #$3F
    bne SaveHighlightPhase
    lda.b #$00
SaveHighlightPhase:
    sta.w wHighlightPhase
    cmp.b #$20
    bcc LookupHighlightColor
    sta.b dpEventArgument
    lda.b #$3F
    sec
    sbc.b dpEventArgument
LookupHighlightColor:
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l ChoiceGradient,x
    sta.w wHighlightColor
    ldx.b dpQueue0100Cursor
    lda.w #$0002
    sta.b $06,x
    lda.w #$D58E
    sta.b $03,x
    sep #$20
    lda.b #$40
    sta.b $00,x
    lda.b #$7E
    sta.b $05,x
    lda.b #$0F
    sta.b $01,x
    stz.b $08,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    rts
PulseChoiceColorEnd:
.ENDS

; Expand each tile into a 2x2 group. Queue two adjacent VRAM rows
; at destinations spaced by $20 words. Y enters zero from the palette loop.
.BANK 0 SLOT 0
.ORG $38AE
.SECTION "QueueChoiceTiles" FORCE
QueueChoiceTiles:
    rep #$20
    and.w #$00FF
    asl a
    pha
    tax
    lda.w wChoiceVram,x
    ldx.b dpQueue0100Cursor
    sta.b $01,x
    clc
    adc.w #$0020
    sta.b $09,x
    pla
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w wChoiceRecords,x
    sta.b dpEventArgument
    sta.b dpEventTemp
ExpandChoiceTile:
    lda.w wChoiceTileWords,x    ; Y must start at zero
    sta.w wChoiceTopTiles,y
    inc a
    sta.w wChoiceTopTiles+$2,y
    clc
    adc.w #$000F
    sta.w wChoiceBottomTiles,y
    inc a
    sta.w wChoiceBottomTiles+$2,y
    inx
    inx
    iny
    iny
    iny
    iny
    dec.b dpEventArgument
    bne ExpandChoiceTile
    lda.b dpEventTemp
    asl a
    asl a
    ldx.b dpQueue0100Cursor
    sta.b $06,x
    sta.b $0E,x
    lda.w #$BB25
    sta.b $03,x
    lda.w #$BB65
    sta.b $0B,x
    txa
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
QueueChoiceTilesEnd:
.ENDS

; 4F06 copy each of three maxima into the preceding current byte.
; CompareMemberPairs tests these same fields.
.BANK 0 SLOT 0
.ORG $391B
.SECTION "RestoreMemberPairs" FORCE
RestoreMemberPairs:
    lda.l wPartyCountLong
    sta.b dpEventArgument
    ldx.w #$0000
RestoreNextMember:
    lda.w wMemberPairs+$1,x
    sta.w wMemberPairs,x
    lda.w wMemberPairs+$3,x
    sta.w wMemberPairs+$2,x
    lda.w wMemberPairs+$5,x
    sta.w wMemberPairs+$4,x
    rep #$20
    txa
    clc
    adc.w #$0080
    tax
    sep #$20
    dec.b dpEventArgument
    bne RestoreNextMember
    jmp.w AdvanceEventByte
RestoreMemberPairsEnd:
.ENDS

; 4F19 add a 24-bit amount. Fill the wallet to 10000 before carrying
; the excess into the reserve. Large additions use a third byte.
.BANK 0 SLOT 0
.ORG $3947
.SECTION "CreditPartyFunds" FORCE
CreditPartyFunds:
    lda.w wEventScratch+$3
    bne CreditLargeAmount
    rep #$20
    lda.w wEventScratch+$1
    cmp.w #$2710
    bcs CreditLargeAmount
    lda.w wEventScratch+$1
    clc
    adc.w $F31A
    cmp.w #$2710
    bcc StoreWallet
    sec
    sbc.w #$2710
    clc
    adc.w wLocalReserve
    sta.w wLocalReserve
    lda.w #$0000
    adc.w wLocalReserve+$2
    sta.w wLocalReserve+$2
    lda.w #$2710
StoreWallet:
    sta.w $F31A
    sep #$20
    jmp.w AdvanceEventByte
CreditLargeAmount:
    rep #$20
    lda.w wEventScratch+$1
    clc
    adc.w $F31A
    sta.b dpEventDivisor
    sep #$20
    lda.b #$00
    adc.w wEventScratch+$3
    sta.b dpEventQuotient
    rep #$20
    lda.b dpEventDivisor
    sec
    sbc.w #$2710
    sta.b dpEventDivisor
    sep #$20
    bcs AddLargeExcess
    dec.b dpEventQuotient
AddLargeExcess:
    stz.b $97
    rep #$20
    lda.b dpEventDivisor
    clc
    adc.w wLocalReserve
    sta.w wLocalReserve
    lda.b dpEventQuotient
    adc.w wLocalReserve+$2
    sta.w wLocalReserve+$2
    lda.w #$2710
    sta.w $F31A
    sep #$20
    jmp.w AdvanceEventByte
CreditPartyFundsEnd:
.ENDS

; 4F38 add the double word at scratch + 1, low word first.
.BANK 0 SLOT 0
.ORG $39C5
.SECTION "CreditReserveFunds" FORCE
CreditReserveFunds:
    rep #$20
    lda.w wEventScratch+$1
    clc
    adc.w wLocalReserve
    sta.w wLocalReserve
    lda.w wEventScratch+$3
    adc.w wLocalReserve+$2
    sta.w wLocalReserve+$2
    sep #$20
    jmp.w AdvanceEventByte
CreditReserveFundsEnd:
.ENDS

; 4F05 read x, y, long address. Place a three-digit byte on the slot
; tilemap with a six-byte VRAM transfer.
.BANK 0 SLOT 0
.ORG $39DF
.SECTION "QueueWindowDigits" FORCE
QueueWindowDigits:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    sta.b dpEventTemp
    inc.b dpEventCursor
    inc.b dpEventCursor
    lda [dpEventCursor]
    sta.b dpEventArgument
    inc.b dpEventCursor
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.b dpEventArgument+$2
    ldx.w #$0000
    lda [dpEventArgument]
    sta.b dpEventArgument
    lda.b #$64
    sta.b dpEventArgument+$1
    jsr.w EmitWindowDigit
    lda.b #$0A
    sta.b dpEventArgument+$1
    jsr.w EmitWindowDigit
    lda.b dpEventArgument
    clc
    adc.b #$70
    sta.w wDecimalGlyphs,x
    inx
    lda.b #$20
    sta.w wDecimalGlyphs,x
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    ldy.w wTextSlotOffset
    lda.w wSlotMapOffset,y
    lsr a
    clc
    adc.w #$2800
    sta.b dpEventArgument
    lda.b dpEventTemp+$1
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b dpEventArgument
    sta.b dpEventArgument
    lda.b dpEventTemp
    and.w #$00FF
    clc
    adc.b dpEventArgument
    sta.b $01,x
    lda.w #$BB25
    sta.b $03,x
    lda.w #$0006
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jmp.w AdvanceEventByte
QueueWindowDigitsEnd:
.ENDS

; Repeated subtraction for the hundreds and tens places.
.BANK 0 SLOT 0
.ORG $3A66
.SECTION "EmitWindowDigit" FORCE
EmitWindowDigit:
    stz.b dpEventArgument+$2
    lda.b dpEventArgument
CountWindowDigit:
    sec
    sbc.b dpEventArgument+$1
    bcc StoreWindowDigit
    inc.b dpEventArgument+$2
    bra CountWindowDigit
StoreWindowDigit:
    clc
    adc.b dpEventArgument+$1
    sta.b dpEventArgument
    lda.b dpEventArgument+$2
    clc
    adc.b #$70
    sta.w wDecimalGlyphs,x
    inx
    lda.b #$20
    sta.w wDecimalGlyphs,x
    inx
    rts
EmitWindowDigitEnd:
.ENDS
