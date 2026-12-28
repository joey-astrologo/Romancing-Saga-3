; One input record instead of a command per actor. Process
; forced choices before allowing the player to select.
.BANK 2 SLOT 0
.ORG $1E49
.SECTION "CollectCommanderOrder" FORCE
CollectCommanderOrder:
    lda.b #$00
    sta.b battleCommandSide
    jsr.w LocateSideCommand
    ldx.b commanderList
    stx.b battleCommand
    lda.b battleEffectFlags
    and.b #$F3
    sta.b battleEffectFlags
    ldy.w #$0000
    lda.b #$05
    sta (battleCommand),y
    jsl.l ClearBattleChoiceWork
    jsr.w BuildCommanderMoves
    jsr.w FilterCommanderMoves
    jsl.l GatherBattleItems
    jsr.w RestoreCommanderCursor
    jsr.w ForceCommanderRow
    bne EndCommanderInput
    jsr.w ForceCommanderSpecial
    bne EndCommanderInput
    jsr.w OpenCommanderWindow
    jsr.w FinishCommanderChoice
    beq EndCommanderInput
    lda.b battleWindowFlags
    ora.b #$40
    sta.b battleWindowFlags
    jsr.w SendPartyResultPreview
    lda.b battleWindowFlags
    and.b #$BF
    sta.b battleWindowFlags
    bra CollectCommanderOrder
EndCommanderInput:
    rts
CollectCommanderOrderEnd:
.ENDS

; If subject byte 0B low five bits reach four, use the excess
; to index the two bytes preceding the scenario check.
.BANK 2 SLOT 0
.ORG $1E96
.SECTION "ForceCommanderRow" FORCE
ForceCommanderRow:
    lda.b #$00
    xba
    ldy.w #$000B
    lda (battleSubject),y
    and.b #$1F
    cmp.b #$04
    bcc NoForcedRow
    sec
    sbc.b #$04
    tax
    lda.l ForcedOrderRows,x
    sta.b commanderRow
    lda.b #$00
    sta.b commanderPage
    jsr.w SetCommanderAction
    jsr.w TestCommanderOrder
    jsr.w ConfirmCommanderChoice
    lda.b #$FF
    bra ReturnForcedRow
NoForcedRow:
    lda.b #$00
ReturnForcedRow:
    rts
ForceCommanderRowEnd:
.ENDS

; Mode 12 with bit 04 and without bit 02. Fill a command
; with category 05 and action 56.
.BANK 2 SLOT 0
.ORG $1EC4
.SECTION "ForceCommanderSpecial" FORCE
ForceCommanderSpecial:
    lda.w wBattleMode
    cmp.b #$12
    bne NoForcedSpecial
    lda.b $24
    bit.b #$02
    bne NoForcedSpecial
    bit.b #$04
    beq NoForcedSpecial
    ldy.w #$0000
    lda.b #$05
    sta (battleCommand),y
    ldy.w #$0005
    lda.b #$80
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$05
    sta (battleCommand),y
    ldy.w #$0008
    lda.b #$56
    sta (battleCommand),y
    lda.b #$FF
    bra ReturnForcedSpecial
NoForcedSpecial:
    lda.b #$00
ReturnForcedSpecial:
    rts
ForceCommanderSpecialEnd:
.ENDS

; Mode 12 with bit 02 may require per-member handling
; and a second pass through the window.
.BANK 2 SLOT 0
.ORG $1EF8
.SECTION "FinishCommanderChoice" FORCE
FinishCommanderChoice:
    lda.w wBattleMode
    cmp.b #$12
    bne EndCommanderChoice
    lda.b $24
    bit.b #$02
    beq EndCommanderChoice
    jsr.w ResolveCommanderPresentation
    bne TestCommanderFormation
    jsr.w SendParticipantCues
TestCommanderFormation:
    lda.b battleFormation
    and.b #$7F
    sta.b battleWorkA
    lda.b commanderFormation
    cmp.b battleWorkA
    bne EndCommanderChoice
    lda.b #$FF
    sta.w $142D
    stz.b battleInputIndex
NextCommanderActor:
    jsr.w ReadMemberCommand
    lda.b battleFlags
    bit.b #$01
    bne EndCommanderChoice
    lda.b $25
    bit.b #$10
    beq TestCommanderCount
    and.b #$EF
    sta.b $25
    lda.b #$FF
    bra ReturnCommanderChoice
TestCommanderCount:
    lda.b battleInputIndex
    cmp.b battlePartySize
    bne NextCommanderActor
EndCommanderChoice:
    lda.b #$00
ReturnCommanderChoice:
    rts
FinishCommanderChoiceEnd:
.ENDS

; Draw rows, header and detail before polling.
.BANK 2 SLOT 0
.ORG $271D
.SECTION "OpenCommanderWindow" FORCE
OpenCommanderWindow:
    jsr.w DrawCommanderWindow
    jsr.w DrawCommanderHeader
    jsr.w RefreshCommanderDetail
    jsl.l QueueBattleTextUpload
    stz.b $19
    jsl.l PlaceBattleRowMarker
    jsr.w ReadCommanderInput
    rts
OpenCommanderWindowEnd:
.ENDS

; Size list, draw frame and populate choices. Request
; 08 suppresses the final cursor.
.BANK 2 SLOT 0
.ORG $2734
.SECTION "DrawCommanderWindow" FORCE
DrawCommanderWindow:
    jsl.l BuildBattlePanelMap
    jsl.l ClearBattlePixels
    ldx.w #$FC20
    stx.w $1919
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    lda.b #$04
    sta.b commanderLeft
    lda.b #$04
    sta.b commanderTop
    jsr.w MeasureCommanderWindow
    ldy.w #$0000
    lda (commanderList),y
    asl a
    sta.b commanderHeight
    jsl.l DrawBattleBox
    jsr.w DrawCommanderRows
    lda.w wBattleRequest
    bit.b #$08
    bne EndCommanderWindow
    jsr.w HighlightCommanderRow
EndCommanderWindow:
    rts
DrawCommanderWindowEnd:
.ENDS

; Preserve the three-byte string pointer across measurement.
.BANK 2 SLOT 0
.ORG $2771
.SECTION "MeasureCommanderWindow" FORCE
MeasureCommanderWindow:
    ldx.b battleNamePtr
    phx
    lda.b $AC
    pha
    lda.b commanderPage
    cmp.b #$00
    bne SelectItemWidth
    jsr.w MeasureCommanderMoves
    bra RestoreCommanderText
SelectItemWidth:
    jsr.w MeasureCommanderItems
RestoreCommanderText:
    pla
    sta.b $AC
    plx
    stx.b battleNamePtr
    rts
MeasureCommanderWindowEnd:
.ENDS

; First row has its own reader. Remaining FF slots do not
; contribute to maximum width.
.BANK 2 SLOT 0
.ORG $278C
.SECTION "MeasureCommanderMoves" FORCE
MeasureCommanderMoves:
    lda.b #$02
    sta.b commanderWidth
    ldy.w #$0001
    lda (commanderList),y
    sta.b $71
    jsr.w LocateBattleLabel
    jsl.l CountBattleGlyphs
    cmp.b commanderWidth
    bcc CountCommanderMoves
    sta.b commanderWidth
CountCommanderMoves:
    ldy.w #$0000
    lda (commanderList),y
    dec a
    beq EndMoveWidth
    ldy.w #$0002
MeasureNextMove:
    pha
    phy
    lda (commanderList),y
    cmp.b #$FF
    beq AdvanceMoveWidth
    sta.b battleActionID
    jsr.w LocateSideCommandName
    jsl.l CountBattleGlyphs
    cmp.b commanderWidth
    beq AdvanceMoveWidth
    bcc AdvanceMoveWidth
    sta.b commanderWidth
AdvanceMoveWidth:
    ply
    iny
    pla
    dec a
    bne MeasureNextMove
EndMoveWidth:
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    rts
MeasureCommanderMovesEnd:
.ENDS

; Entries are ID and count pairs. Reserve extra space for
; counts of ten or more.
.BANK 2 SLOT 0
.ORG $27D5
.SECTION "MeasureCommanderItems" FORCE
MeasureCommanderItems:
    lda.b #$02
    sta.b commanderWidth
    ldy.w #$0000
    lda (commanderList),y
    ldy.w #$0001
MeasureNextItem:
    pha
    phy
    lda (commanderList),y
    cmp.b #$FF
    beq AdvanceItemWidth
    phy
    sta.b $46
    jsr.w LocateBattleItemName
    ply
    iny
    lda (commanderList),y
    cmp.b #$0A
    bcs TwoDigitItemCount
    lda.b #$02
    bra AddItemCountWidth
TwoDigitItemCount:
    lda.b #$03
AddItemCountWidth:
    sta.b battleWorkA
    jsl.l CountBattleGlyphs
    clc
    adc.b battleWorkA
    cmp.b commanderWidth
    beq AdvanceItemWidth
    bcc AdvanceItemWidth
    sta.b commanderWidth
AdvanceItemWidth:
    ply
    iny
    iny
    pla
    dec a
    bne MeasureNextItem
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    rts
MeasureCommanderItemsEnd:
.ENDS

; Select renderer by current page.
.BANK 2 SLOT 0
.ORG $281C
.SECTION "DrawCommanderRows" FORCE
DrawCommanderRows:
    lda.b commanderPage
    cmp.b #$00
    bne SelectCommanderItems
    jsr.w DrawCommanderMoves
    bra EndDrawCommanderRows
SelectCommanderItems:
    jsr.w DrawCommanderItems
EndDrawCommanderRows:
    rts
DrawCommanderRowsEnd:
.ENDS

; Walk one-byte move IDs. Recompute the selected action
; after restoring the original row.
.BANK 2 SLOT 0
.ORG $282B
.SECTION "DrawCommanderMoves" FORCE
DrawCommanderMoves:
    ldx.b commanderList
    phx
    lda.b commanderRow
    pha
    lda.b commanderTop
    sta.b commanderLine
    stz.b commanderRow
    ldy.w #$0000
    lda (commanderList),y
    beq RestoreCommanderMove
DrawNextCommanderMove:
    pha
    jsr.w SetCommanderAction
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$FE
    beq DrawCommanderMoveText
    jsr.w TestCommanderOrder
    beq DrawCommanderMoveText
    ldx.w #$0400
    stx.b commanderPalette
    jsr.w PaintBattleRow
DrawCommanderMoveText:
    lda.b commanderLeft
    sta.b commanderColumn
    jsr.w PrintCommanderMove
    inc.b commanderLine
    inc.b commanderLine
    inc.b commanderRow
    pla
    dec a
    bne DrawNextCommanderMove
RestoreCommanderMove:
    pla
    sta.b commanderRow
    jsr.w SetCommanderAction
    plx
    stx.b commanderList
    rts
DrawCommanderMovesEnd:
.ENDS

; Row zero uses the formation reader. Later entries use
; the action name reader. Restore caller text pointer.
.BANK 2 SLOT 0
.ORG $2873
.SECTION "PrintCommanderMove" FORCE
PrintCommanderMove:
    ldx.b battleNamePtr
    phx
    lda.b $AC
    pha
    lda.b battleWorkA
    pha
    lda.b #$00
    xba
    lda.b commanderRow
    clc
    adc.b #$01
    tay
    cpy.w #$0001
    bne ReadCommanderMoveName
    lda (commanderList),y
    sta.b $71
    jsr.w LocateBattleLabel
    bra WriteCommanderMove
ReadCommanderMoveName:
    lda (commanderList),y
    sta.b battleActionID
    jsr.w LocateSideCommandName
WriteCommanderMove:
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    pla
    sta.b battleWorkA
    pla
    sta.b $AC
    plx
    stx.b battleNamePtr
    rts
PrintCommanderMoveEnd:
.ENDS

; Two bytes per list entry, two tile rows per choice.
.BANK 2 SLOT 0
.ORG $28AE
.SECTION "DrawCommanderItems" FORCE
DrawCommanderItems:
    ldx.b commanderList
    phx
    lda.b commanderRow
    pha
    lda.b commanderTop
    sta.b commanderLine
    stz.b commanderRow
    ldy.w #$0000
    lda (commanderList),y
    beq RestoreCommanderItem
DrawNextCommanderItem:
    pha
    jsr.w SetCommanderAction
    lda.b commanderLeft
    sta.b commanderColumn
    jsr.w PrintCommanderItem
    inc.b commanderLine
    inc.b commanderLine
    inc.b commanderRow
    pla
    dec a
    bne DrawNextCommanderItem
RestoreCommanderItem:
    pla
    sta.b commanderRow
    jsr.w SetCommanderAction
    plx
    stx.b commanderList
    rts
DrawCommanderItemsEnd:
.ENDS

; Print item name and align its quantity to the right.
.BANK 2 SLOT 0
.ORG $28E0
.SECTION "PrintCommanderItem" FORCE
PrintCommanderItem:
    ldx.b battleNamePtr
    phx
    lda.b $AC
    pha
    lda.b #$00
    xba
    lda.b commanderRow
    asl a
    clc
    adc.b #$01
    tay
    phy
    lda (commanderList),y
    sta.b $46
    jsr.w LocateBattleItemName
    jsl.l DrawBattleString
    ply
    iny
    lda (commanderList),y
    sta.b battleRandomLow
    jsl.l SelectBattleByteDigits
    jsr.w SplitBattleByte
    lda.b commanderWidth
    sec
    sbc.b $1A
    asl a
    clc
    adc.b commanderColumn
    sta.b commanderColumn
    jsl.l DrawBattleWideDigits
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    pla
    sta.b $AC
    plx
    stx.b battleNamePtr
    rts
PrintCommanderItemEnd:
.ENDS

; Write action type, ID and source to command bytes 7, 8
; and A. Action 56 selects category five.
.BANK 2 SLOT 0
.ORG $2925
.SECTION "SetCommanderAction" FORCE
SetCommanderAction:
    lda.b #$00
    xba
    lda.b commanderPage
    cmp.b #$00
    bne ChooseCommanderItem
    lda.b commanderRow
    clc
    adc.b #$01
    tay
    lda (commanderList),y
    bra SetCommanderCategory
ChooseCommanderItem:
    lda.b commanderRow
    asl a
    clc
    adc.b #$01
    tay
    lda (commanderList),y
    ldy.w #$000A
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$02
    sta (battleCommand),y
    jsr.w ResolveCommanderItem
SetCommanderCategory:
    ldy.w #$0008
    sta (battleCommand),y
    cmp.b #$56
    bne MapCommanderCategory
    lda.b #$05
    bra StoreCommanderCategory
MapCommanderCategory:
    jsr.w LocateBattleAction
    lda.b commanderPage
    cmp.b #$01
    beq EndSetCommanderAction
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$50
    bcs HighCommanderCategory
    lda.b #$03
    bra StoreCommanderCategory
HighCommanderCategory:
    lda.b #$04
StoreCommanderCategory:
    ldy.w #$0007
    sta (battleCommand),y
EndSetCommanderAction:
    rts
SetCommanderActionEnd:
.ENDS

; Map selected item through FE record flags and FE379F.
.BANK 2 SLOT 0
.ORG $297B
.SECTION "ResolveCommanderItem" FORCE
ResolveCommanderItem:
    ldy.w #$000A
    lda (battleCommand),y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$F8
    jsr.w ShiftBattleRightThree
    sta.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    lda.l romWeaponActions,x
    ldy.w #$0008
    sta (battleCommand),y
    rts
ResolveCommanderItemEnd:
.ENDS

; Select heading 1F or 20 and restore layout after display.
.BANK 2 SLOT 0
.ORG $3230
.SECTION "DrawCommanderHeader" FORCE
DrawCommanderHeader:
    lda.b commanderLeft
    pha
    lda.b commanderTop
    pha
    lda.b $7C
    pha
    lda.b commanderHeight
    pha
    lda.b commanderWidth
    pha
    lda.b battleNoticeFlags
    ora.b #$80
    sta.b battleNoticeFlags
    lda.b commanderPage
    cmp.b #$00
    bne SelectCommanderItemHeader
    lda.b #$1F
    pha
    lda.b #$03
    bra PrintCommanderHeader
SelectCommanderItemHeader:
    lda.b #$20
    pha
    lda.b #$06
PrintCommanderHeader:
    sta.b commanderWidth
    pla
    sta.b battleTextID
    lda.b #$04
    sta.b commanderTop
    lda.b #$01
    sta.b commanderTop
    lda.b #$02
    sta.b commanderHeight
    jsl.l DrawBattleBox
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$6F
    sta.b battleNoticeFlags
    pla
    sta.b commanderWidth
    pla
    sta.b commanderHeight
    pla
    sta.b $7C
    pla
    sta.b commanderTop
    pla
    sta.b commanderLeft
    rts
DrawCommanderHeaderEnd:
.ENDS

; Only the moves page calls the detail routine.
.BANK 2 SLOT 0
.ORG $3289
.SECTION "RefreshCommanderDetail" FORCE
RefreshCommanderDetail:
    lda.b commanderPage
    cmp.b #$00
    bne EndCommanderDetail
    ldx.b battleSubject
    stx.b battleActor
    jsr.w DrawMemberCost
EndCommanderDetail:
    rts
RefreshCommanderDetailEnd:
.ENDS
