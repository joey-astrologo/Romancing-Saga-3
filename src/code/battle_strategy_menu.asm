; Build, draw and process the seven-entry strategy list.
.BANK 2 SLOT 0
.ORG $3390
.SECTION "ChooseBattleStrategy" FORCE
ChooseBattleStrategy:
    jsr.w ListBattleStrategies
    jsr.w FindBattleStrategy
    jsr.w DrawStrategyBox
    jsr.w DrawStrategyHeader
    jsl.l QueueBattleTextUpload
    stz.b feRepeatDelay
    jsl.l PlaceBattleRowMarker
    jsr.w ReadStrategyInput
    rts
ChooseBattleStrategyEnd:
.ENDS

; Populate 1509 with a count and IDs zero through six.
.BANK 2 SLOT 0
.ORG $33AA
.SECTION "ListBattleStrategies" FORCE
ListBattleStrategies:
    ldx.w #$1509
    stx.b commanderPreviousList
    lda.b #$00
    ldy.w #$0001
ListBattleStrategiesLoop0A:
    sta (commanderPreviousList),y
    inc a
    iny
    cpy.w #$0008
    bne ListBattleStrategiesLoop0A
    ldy.w #$0000
    lda.b #$07
    sta (commanderPreviousList),y
    lda.b battleStrategy
    sta.b battleOrderId
    rts
ListBattleStrategiesEnd:
.ENDS

; Match the active strategy, wrapping to row zero if absent.
.BANK 2 SLOT 0
.ORG $33C9
.SECTION "FindBattleStrategy" FORCE
FindBattleStrategy:
    stz.b commanderRow
    ldy.w #$0000
    lda (commanderPreviousList),y
    ldy.w #$0001
FindBattleStrategyLoop0A:
    pha
    lda (commanderPreviousList),y
    cmp.b battleOrderId
    beq FindBattleStrategyAt1C
    inc.b commanderRow
    iny
    pla
    dec a
    bne FindBattleStrategyLoop0A
    stz.b commanderRow
    bra FindBattleStrategyAt1D
FindBattleStrategyAt1C:
    pla
FindBattleStrategyAt1D:
    rts
FindBattleStrategyEnd:
.ENDS

; Measure the labels and draw a double-height row per option.
.BANK 2 SLOT 0
.ORG $33E7
.SECTION "DrawStrategyBox" FORCE
DrawStrategyBox:
    jsl.l ClearBattlePixels
    jsl.l BuildBattlePanelMap
    lda.b #$04
    sta.b feBoxX
    lda.b #$04
    sta.b feBoxY
    jsr.w MeasureStrategyRows
    ldy.w #$0000
    lda (commanderPreviousList),y
    asl a
    sta.b feBoxHeight
    jsl.l DrawBattleBox
    jsr.w DrawStrategyRows
    ldx.w #$0800
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    rts
DrawStrategyBoxEnd:
.ENDS

; Preserve the cursor across the seven names.
.BANK 2 SLOT 0
.ORG $3412
.SECTION "DrawStrategyRows" FORCE
DrawStrategyRows:
    lda.b commanderRow
    pha
    lda.b feBoxX
    sta.b feTextX
    lda.b feBoxY
    sta.b feTextY
    stz.b commanderRow
    ldy.w #$0000
    lda (commanderPreviousList),y
DrawStrategyRowsLoop12:
    pha
    jsr.w ReadStrategyRow
    jsr.w LocateBattleModeLabel
    lda.b feBoxX
    sta.b feTextX
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    inc.b feTextY
    inc.b feTextY
    inc.b commanderRow
    pla
    dec a
    bne DrawStrategyRowsLoop12
    pla
    sta.b commanderRow
    jsr.w ReadStrategyRow
    rts
DrawStrategyRowsEnd:
.ENDS

; Return at least two columns even for short names.
.BANK 2 SLOT 0
.ORG $344A
.SECTION "MeasureStrategyRows" FORCE
MeasureStrategyRows:
    lda.b commanderRow
    pha
    stz.b commanderRow
    lda.b #$02
    sta.b feTextWidth
    ldy.w #$0000
    lda (commanderPreviousList),y
MeasureStrategyRowsLoop0E:
    pha
    jsr.w ReadStrategyRow
    jsr.w LocateBattleModeLabel
    jsl.l CountBattleGlyphs
    cmp.b feTextWidth
    bcc MeasureStrategyRowsAt1F
    sta.b feTextWidth
MeasureStrategyRowsAt1F:
    inc.b commanderRow
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    pla
    dec a
    bne MeasureStrategyRowsLoop0E
    pla
    sta.b commanderRow
    rts
MeasureStrategyRowsEnd:
.ENDS

; Preserve the list geometry and display message 22 at row one.
.BANK 2 SLOT 0
.ORG $3479
.SECTION "DrawStrategyHeader" FORCE
DrawStrategyHeader:
    lda.b feBoxX
    pha
    lda.b feBoxY
    pha
    lda.b feBoxWidth
    pha
    lda.b feBoxHeight
    pha
    lda.b feTextWidth
    pha
    lda.b #$04
    sta.b feBoxX
    lda.b #$01
    sta.b feBoxY
    lda.b #$02
    sta.b feTextWidth
    lda.b #$02
    sta.b feBoxHeight
    lda.b battleNoticeFlags
    ora.b #$80
    sta.b battleNoticeFlags
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    jsl.l DrawBattleBox
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    lda.b battleNoticeFlags
    and.b #$7F
    sta.b battleNoticeFlags
    lda.b #$22
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    pla
    sta.b feTextWidth
    pla
    sta.b feBoxHeight
    pla
    sta.b feBoxWidth
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rts
DrawStrategyHeaderEnd:
.ENDS

; Fetch the byte after the length prefix and row offset.
.BANK 2 SLOT 0
.ORG $34D5
.SECTION "ReadStrategyRow" FORCE
ReadStrategyRow:
    lda.b #$00
    xba
    lda.b commanderRow
    clc
    adc.b #$01
    tay
    lda (commanderPreviousList),y
    sta.b battleOrderId
    rts
ReadStrategyRowEnd:
.ENDS

; A selects, B cancels, Y shows party resources and R tries escape.
.BANK 2 SLOT 0
.ORG $34E3
.SECTION "ReadStrategyInput" FORCE
ReadStrategyInput:
    jsl.l ReadBattleRepeat
    bne ReadStrategyInput
    ldx.b battleConfirm
    cpx.w #$0080
    bne ReadStrategyInputAt1C
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w CommitStrategy
    bne ReadStrategyInputAt53
    bra ReadStrategyInputAt74
ReadStrategyInputAt1C:
    cpx.w #$8000
    bne ReadStrategyInputAt2B
    lda.b #$02
    sta.b battleSound
    jsl.l TryBattleSound
    bra ReadStrategyInputAt74
ReadStrategyInputAt2B:
    cpx.w #$0800
    bne ReadStrategyInputAt35
    jsr.w PreviousStrategy
    bra ReadStrategyInputAt65
ReadStrategyInputAt35:
    cpx.w #$0400
    bne ReadStrategyInputAt3F
    jsr.w NextStrategy
    bra ReadStrategyInputAt65
ReadStrategyInputAt3F:
    cpx.w #$0040
    bne ReadStrategyInputAt5B
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w ShowPartyResources
    jsl.l AwaitBattleRelease
ReadStrategyInputAt53:
    jsr.w DrawStrategyBox
    jsr.w DrawStrategyHeader
    bra ReadStrategyInputAt65
ReadStrategyInputAt5B:
    cpx.w #$0010
    bne ReadStrategyInputAt6D
    jsr.w TryStrategyEscape
    beq ReadStrategyInputAt74
ReadStrategyInputAt65:
    jsl.l PlaceBattleRowMarker
    jsl.l QueueBattleTextUpload
ReadStrategyInputAt6D:
    jsl.l PlaceBattleRowMarker
    jmp.w ReadStrategyInput
ReadStrategyInputAt74:
    rts
ReadStrategyInputEnd:
.ENDS

; Wrap from row zero to count minus one.
.BANK 2 SLOT 0
.ORG $3558
.SECTION "PreviousStrategy" FORCE
PreviousStrategy:
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w ClearStrategyHighlight
    lda.b commanderRow
    beq PreviousStrategyAt13
    dec.b commanderRow
    bra PreviousStrategyAt1B
PreviousStrategyAt13:
    ldy.w #$0000
    lda (commanderPreviousList),y
    dec a
    sta.b commanderRow
PreviousStrategyAt1B:
    jsr.w ReadStrategyRow
    ldx.w #$0800
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    rts
PreviousStrategyEnd:
.ENDS

; Wrap at the final entry.
.BANK 2 SLOT 0
.ORG $357F
.SECTION "NextStrategy" FORCE
NextStrategy:
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w ClearStrategyHighlight
    ldy.w #$0000
    lda (commanderPreviousList),y
    dec a
    cmp.b commanderRow
    beq NextStrategyAt19
    inc.b commanderRow
    bra NextStrategyAt1B
NextStrategyAt19:
    stz.b commanderRow
NextStrategyAt1B:
    jsr.w ReadStrategyRow
    ldx.w #$0800
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    rts
NextStrategyEnd:
.ENDS

; Request bit zero disables escape. Confirmation sets outcome three.
.BANK 2 SLOT 0
.ORG $35A6
.SECTION "TryStrategyEscape" FORCE
TryStrategyEscape:
    lda.w wBattleRequest
    bit.b #$01
    beq TryStrategyEscapeAt12
    jsr.w ShowEscapeBlocked
    jsr.w DrawStrategyBox
    jsr.w DrawStrategyHeader
    bra TryStrategyEscapeAt3E
TryStrategyEscapeAt12:
    jsr.w PromptMemberEscape
    ldx.b battleConfirm
    cpx.w #$0080
    bne TryStrategyEscapeAt36
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b #$03
    sta.b battleOutcome
    lda.b #$00
    sta.b battleOutcomeSide
    lda.b battleFlags
    ora.b #$01
    sta.b battleFlags
    lda.b #$00
    bra TryStrategyEscapeAt58
TryStrategyEscapeAt36:
    lda.b #$02
    sta.b battleSound
    jsl.l TryBattleSound
TryStrategyEscapeAt3E:
    jsr.w ClearBattleRow
    ldx.w #$0800
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    jsr.w LocateBattleModeLabel
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    lda.b #$FF
TryStrategyEscapeAt58:
    rts
TryStrategyEscapeEnd:
.ENDS

; Reapply alternating row attributes before moving.
.BANK 2 SLOT 0
.ORG $35FF
.SECTION "ClearStrategyHighlight" FORCE
ClearStrategyHighlight:
    lda.b commanderRow
    bit.b #$01
    bne ClearStrategyHighlightAt0B
    ldx.w #$0000
    bra ClearStrategyHighlightAt0E
ClearStrategyHighlightAt0B:
    ldx.w #$0C00
ClearStrategyHighlightAt0E:
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    rts
ClearStrategyHighlightEnd:
.ENDS

; Store the chosen strategy. Zero also asks for a preferred target
; with a temporary action ID, restoring the original afterward.
.BANK 2 SLOT 0
.ORG $3613
.SECTION "CommitStrategy" FORCE
CommitStrategy:
    lda.b battleOrderId
    sta.b battleStrategy
    cmp.b #$00
    bne CommitStrategyAt39
    ldy.w #$0008
    lda (battleCommand),y
    pha
    lda.b #$00
    sta (battleCommand),y
    ldx.b battleSubject
    stx.b battleActor
    jsr.w ChooseMemberTarget
    pla
    ldy.w #$0008
    sta (battleCommand),y
    lda.b battleEffectFlags
    bit.b #$08
    beq CommitStrategyAt2D
    and.b #$F7
    sta.b battleEffectFlags
    lda.b #$FF
    bra CommitStrategyAt3B
CommitStrategyAt2D:
    ldy.w #$0005
    lda (battleCommand),y
    sta.w wBattlePreferredTarget
    lda.b #$FF
    sta (battleCommand),y
CommitStrategyAt39:
    lda.b #$00
CommitStrategyAt3B:
    rts
CommitStrategyEnd:
.ENDS
