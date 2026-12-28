; Prepare the page and wait for the completed command.
.BANK 2 SLOT 0
.ORG $364F
.SECTION "OpenMemberWindow" FORCE
OpenMemberWindow:
    jsr.w LocateMemberPage
    jsr.w DrawMemberWindow
    jsr.w DrawMemberCost
    jsr.w DrawMemberHeading
    jsl.l QueueBattleTextUpload
    jsl.l PlaceBattleRowMarker
    stz.b feRepeatDelay
    jsr.w ReadMemberInput
    lda.b #$E4
    sta.w wFeMarkerY
    rts
OpenMemberWindowEnd:
.ENDS

; Load palette FC20, measure the current list and clamp its cursor.
.BANK 2 SLOT 0
.ORG $366E
.SECTION "DrawMemberWindow" FORCE
DrawMemberWindow:
    jsl.l ClearBattlePixels
    jsl.l BuildBattlePanelMap
    ldx.w #$FC20
    stx.w wFePaletteOffset
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    lda.b #$04
    sta.b feBoxX
    lda.b #$04
    sta.b feBoxY
    jsr.w MeasureMemberRows
    ldy.w #$0000
    lda (battleSlot),y
    asl a
    sta.b feBoxHeight
    jsl.l DrawBattleBox
    jsr.w DrawMemberRows
    jsr.w ClampMemberRow
    jsr.w HighlightMemberRow
    rts
DrawMemberWindowEnd:
.ENDS

; Display the cost in three digits, then select the available point pool.
.BANK 2 SLOT 0
.ORG $36A7
.SECTION "DrawMemberCost" FORCE
DrawMemberCost:
    jsr.w DrawPointDivider
    jsr.w ResolveCommandCost
    lda.b feTextFlags
    ora.b #$08
    sta.b feTextFlags
    lda.b battleNoticeFlags
    ora.b #$04
    sta.b battleNoticeFlags
    lda.b battlePointCost
    sta.b battleRandomLow
    jsr.w SplitBattleByte
    ldx.w #$09D6
    stx.b battleNamePtr
    lda.b #$00
    sta.b feTextBank
    lda.b #$18
    sta.b feTextX
    lda.b #$02
    sta.b feTextY
    lda.b #$03
    sta.b feDigitCount
    jsl.l DrawBattleDigits
    jsr.w IsSideCommand
    bne DrawMemberCostAt3C
    jsr.w DrawSidePoints
    bra DrawMemberCostAt3F
DrawMemberCostAt3C:
    jsr.w DrawMemberPoints
DrawMemberCostAt3F:
    lda.b feTextFlags
    and.b #$F7
    sta.b feTextFlags
    lda.b battleNoticeFlags
    and.b #$FB
    sta.b battleNoticeFlags
    rts
DrawMemberCostEnd:
.ENDS

; Use symbol 8C and the shared commander pool.
.BANK 2 SLOT 0
.ORG $36F3
.SECTION "DrawSidePoints" FORCE
DrawSidePoints:
    lda.b #$8C
    sta.b feGlyphId
    lda.b #$17
    sta.b feColumn
    lda.b #$02
    sta.b feRow
    jsl.l DrawBattleDigit
    lda.b battleSidePoints
    sta.b battleRandomLow
    jsl.l SelectBattleByteDigits
    jsr.w SplitBattleByte
    lda.b #$1C
    sta.b feTextX
    lda.b #$02
    sta.b feTextY
    jsl.l DrawBattleDigits
    rts
DrawSidePointsEnd:
.ENDS

; Bit 20 selects JP and symbol 9C in place of WP and 8C.
.BANK 2 SLOT 0
.ORG $371B
.SECTION "DrawMemberPoints" FORCE
DrawMemberPoints:
    ldy.w #$000D
    lda [battleData],y
    bit.b #$20
    bne DrawMemberPointsAt10
    ldy.w #$001A
    lda.b #$8C
    bra DrawMemberPointsAt15
DrawMemberPointsAt10:
    ldy.w #$001C
    lda.b #$9C
DrawMemberPointsAt15:
    sta.b feGlyphId
    phy
    lda.b #$17
    sta.b feColumn
    lda.b #$02
    sta.b feRow
    jsl.l DrawBattleDigit
    ply
    lda (battleActor),y
    sta.b battleRandomLow
    jsl.l SelectBattleByteDigits
    jsr.w SplitBattleByte
    lda.b #$1C
    sta.b feTextX
    lda.b #$02
    sta.b feTextY
    jsl.l DrawBattleDigits
    rts
DrawMemberPointsEnd:
.ENDS

; Draw the separator at column 1B of row two.
.BANK 2 SLOT 0
.ORG $3758
.SECTION "DrawPointDivider" FORCE
DrawPointDivider:
    jsl.l DrawBattleCornerBox
    lda.b feTextFlags
    ora.b #$08
    sta.b feTextFlags
    lda.b battleNoticeFlags
    ora.b #$04
    sta.b battleNoticeFlags
    lda.b #$1B
    sta.b feColumn
    lda.b #$02
    sta.b feRow
    lda.b #$8A
    sta.b feGlyphId
    jsl.l DrawBattleDigit
    lda.b battleNoticeFlags
    and.b #$FB
    sta.b battleNoticeFlags
    rts
DrawPointDividerEnd:
.ENDS

; Use an enemy name for the special guest, otherwise a party label.
.BANK 2 SLOT 0
.ORG $377F
.SECTION "DrawMemberHeading" FORCE
DrawMemberHeading:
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
    ldx.b battleActor
    cpx.w wGrowthExcluded
    bne DrawMemberHeadingAt23
    jsr.w LocateBattleEnemyName
    bra DrawMemberHeadingAt26
DrawMemberHeadingAt23:
    jsr.w LocateBattleMemberName
DrawMemberHeadingAt26:
    jsl.l CountBattleGlyphs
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
    jsl.l DrawBattleString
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
DrawMemberHeadingEnd:
.ENDS

; Mark unusable choices with attribute 0400 and restore the selected command.
.BANK 2 SLOT 0
.ORG $37DF
.SECTION "DrawMemberRows" FORCE
DrawMemberRows:
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    lda.b commanderRow
    pha
    lda.b feBoxX
    sta.b feTextX
    lda.b feBoxY
    sta.b feTextY
    stz.b commanderRow
    ldy.w #$0000
    lda (battleSlot),y
DrawMemberRowsLoop18:
    pha
    jsr.w PopulateMemberCommand
    jsr.w ValidateMemberChoice
    beq DrawMemberRowsAt29
    ldx.w #$0400
    stx.b feTileAttributes
    jsr.w PaintBattleRow
DrawMemberRowsAt29:
    jsr.w LocateBattleCommandName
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
    bne DrawMemberRowsLoop18
    pla
    sta.b commanderRow
    jsr.w PopulateMemberCommand
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    rts
DrawMemberRowsEnd:
.ENDS

; Use the longest visible name with a two-column minimum.
.BANK 2 SLOT 0
.ORG $3830
.SECTION "MeasureMemberRows" FORCE
MeasureMemberRows:
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    lda.b commanderRow
    pha
    stz.b commanderRow
    lda.b #$02
    sta.b feTextWidth
    ldy.w #$0000
    lda (battleSlot),y
MeasureMemberRowsLoop14:
    pha
    jsr.w PopulateMemberCommand
    jsr.w LocateBattleCommandName
    jsl.l CountBattleGlyphs
    cmp.b feTextWidth
    bcc MeasureMemberRowsAt25
    sta.b feTextWidth
MeasureMemberRowsAt25:
    inc.b commanderRow
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    pla
    dec a
    bne MeasureMemberRowsLoop14
    pla
    sta.b commanderRow
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    rts
MeasureMemberRowsEnd:
.ENDS

; Copy the selected action to byte eight. Weapon and basic pages use
; type zero, only page five writes type one.
.BANK 2 SLOT 0
.ORG $386B
.SECTION "PopulateMemberCommand" FORCE
PopulateMemberCommand:
    lda.b #$00
    xba
    lda.b commanderRow
    clc
    adc.b #$01
    tay
    lda (battleSlot),y
    ldy.w #$0008
    sta (battleCommand),y
    lda.b commanderPage
    cmp.b #$05
    beq PopulateMemberCommandAt43
    cmp.b #$04
    beq PopulateMemberCommandAt33
    pha
    lda.b #$00
    xba
    pla
    clc
    adc.b #$47
    tay
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$00
    sta (battleCommand),y
    bra PopulateMemberCommandAt4D
PopulateMemberCommandAt33:
    ldy.w #$000A
    lda.b #$FF
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$00
    sta (battleCommand),y
    bra PopulateMemberCommandAt4D
PopulateMemberCommandAt43:
    ldy.w #$0007
    lda.b #$01
    sta (battleCommand),y
    jsr.w EncodeSpellSchool
PopulateMemberCommandAt4D:
    rts
PopulateMemberCommandEnd:
.ENDS

; Category below five becomes FF, otherwise use 80 plus category minus five.
.BANK 2 SLOT 0
.ORG $38B9
.SECTION "EncodeSpellSchool" FORCE
EncodeSpellSchool:
    jsr.w LocateBattleAction
    ldy.w #$000C
    lda [battleData],y
    and.b #$0F
    cmp.b #$05
    bcs EncodeSpellSchoolAt12
    lda.b #$FF
    bra EncodeSpellSchoolAt18
EncodeSpellSchoolAt12:
    sec
    sbc.b #$05
    clc
    adc.b #$80
EncodeSpellSchoolAt18:
    ldy.w #$000A
    sta (battleCommand),y
    rts
EncodeSpellSchoolEnd:
.ENDS

; Restore the disabled or alternating style for the old row.
.BANK 2 SLOT 0
.ORG $38D7
.SECTION "ClearMemberHighlight" FORCE
ClearMemberHighlight:
    jsr.w ValidateMemberChoice
    bne ClearMemberHighlightAt15
    lda.b commanderRow
    bit.b #$01
    bne ClearMemberHighlightAt10
    ldx.w #$0000
    bra ClearMemberHighlightAt18
ClearMemberHighlightAt10:
    ldx.w #$0C00
    bra ClearMemberHighlightAt18
ClearMemberHighlightAt15:
    ldx.w #$0400
ClearMemberHighlightAt18:
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    rts
ClearMemberHighlightEnd:
.ENDS

; Choose 0800 for usable commands and 0400 for disabled ones.
.BANK 2 SLOT 0
.ORG $38F5
.SECTION "HighlightMemberRow" FORCE
HighlightMemberRow:
    jsr.w ValidateMemberChoice
    bne HighlightMemberRowAt0A
    ldx.w #$0800
    bra HighlightMemberRowAt0D
HighlightMemberRowAt0A:
    ldx.w #$0400
HighlightMemberRowAt0D:
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    rts
HighlightMemberRowEnd:
.ENDS

; Recolor the selected row, shortening the span for the disabled style.
.BANK 2 SLOT 0
.ORG $3908
.SECTION "PaintBattleRow" FORCE
PaintBattleRow:
    lda.b feBoxX
    pha
    lda.b feBoxY
    pha
    ldx.b feTileAttributes
    cpx.w #$0400
    bne PaintBattleRowAt1A
    lda.b feBoxWidth
    inc a
    inc a
    lsr a
    sta.b feColumnCount
    lda.b #$04
    sta.b feColumn
    bra PaintBattleRowAt20
PaintBattleRowAt1A:
    lda.b #$10
    sta.b feColumnCount
    stz.b feColumn
PaintBattleRowAt20:
    lda.b commanderRow
    asl a
    clc
    adc.b #$04
    sta.b feRow
    jsl.l SetBattleTileStrip
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rts
PaintBattleRowEnd:
.ENDS

; Preserve box geometry while clearing the row at twice the index plus four.
.BANK 2 SLOT 0
.ORG $393B
.SECTION "ClearBattleRow" FORCE
ClearBattleRow:
    lda.b feBoxX
    pha
    lda.b feBoxY
    pha
    lda.b #$04
    sta.b feBoxX
    lda.b commanderRow
    asl a
    clc
    adc.b #$04
    sta.b feBoxY
    jsl.l DrawBattleBoxRow
    lda.b feBoxX
    sta.b feTextX
    lda.b feBoxY
    sta.b feTextY
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rts
ClearBattleRowEnd:
.ENDS

; Empty lists and out-of-range positions select row zero.
.BANK 2 SLOT 0
.ORG $3960
.SECTION "ClampMemberRow" FORCE
ClampMemberRow:
    ldy.w #$0000
    lda (battleSlot),y
    beq ClampMemberRowAt0C
    dec a
    cmp.b commanderRow
    bcs ClampMemberRowAt0E
ClampMemberRowAt0C:
    stz.b commanderRow
ClampMemberRowAt0E:
    rts
ClampMemberRowEnd:
.ENDS

; Pages are spaced twelve bytes apart starting at 14A5.
.BANK 2 SLOT 0
.ORG $396F
.SECTION "LocateMemberPage" FORCE
LocateMemberPage:
    lda.b commanderPage
    sta.b battleRandomLow
    lda.b #$0C
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$14A5
    sta.b battleSlot
    sep #$20
    rts
LocateMemberPageEnd:
.ENDS

; A validates and targets, B backs up, directions navigate.
; Y shows party resources, L defends and R tries escape.
.BANK 2 SLOT 0
.ORG $3987
.SECTION "ReadMemberInput" FORCE
ReadMemberInput:
    jsl.l ReadBattleRepeat
    bne ReadMemberInput
    ldx.b battleConfirm
    cpx.w #$0080
    bne ReadMemberInputAt4B
    jsr.w SaveMemberCursor
    jsr.w ValidateMemberChoice
    beq ReadMemberInputAt24
    lda.b #$01
    sta.b battleSound
    jsl.l TryBattleSound
    jsl.l AwaitBattleRelease
    jmp.w ReadMemberInputAtB5
ReadMemberInputAt24:
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w ChooseMemberTarget
    lda.b battleEffectFlags
    bit.b #$08
    bne ReadMemberInputAt38
    jmp.w EndMemberInput
ReadMemberInputAt38:
    and.b #$F7
    sta.b battleEffectFlags
ReadMemberInputLoop3C:
    jsr.w LocateMemberPage
    jsr.w DrawMemberWindow
    jsr.w DrawMemberCost
    jsr.w DrawMemberHeading
    jmp.w ReadMemberInputAtB5
ReadMemberInputAt4B:
    cpx.w #$8000
    bne ReadMemberInputAt60
    jsr.w SaveMemberCursor
    jsr.w BackUpMemberInput
    bne ReadMemberInputAtB5
    lda.b battleEffectFlags
    ora.b #$04
    sta.b battleEffectFlags
    bra EndMemberInput
ReadMemberInputAt60:
    cpx.w #$0800
    bne ReadMemberInputAt6A
    jsr.w PreviousMemberRow
    bra ReadMemberInputAtB5
ReadMemberInputAt6A:
    cpx.w #$0400
    bne ReadMemberInputAt74
    jsr.w NextMemberRow
    bra ReadMemberInputAtB5
ReadMemberInputAt74:
    cpx.w #$0200
    bne ReadMemberInputAt7E
    jsr.w PreviousMemberPage
    bra ReadMemberInputAtBD
ReadMemberInputAt7E:
    cpx.w #$0100
    bne ReadMemberInputAt88
    jsr.w NextMemberPage
    bra ReadMemberInputAtBD
ReadMemberInputAt88:
    cpx.w #$0040
    bne ReadMemberInputAt9F
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w ShowPartyResources
    jsl.l AwaitBattleRelease
    jmp.w ReadMemberInputLoop3C
ReadMemberInputAt9F:
    cpx.w #$0020
    bne ReadMemberInputAtAB
    jsr.w TryMemberDefense
    beq EndMemberInput
    bra ReadMemberInputAtB5
ReadMemberInputAtAB:
    cpx.w #$0010
    bne ReadMemberInputAtBD
    jsr.w TryBattleEscape
    beq EndMemberInput
ReadMemberInputAtB5:
    jsl.l PlaceBattleRowMarker
    jsl.l QueueBattleTextUpload
ReadMemberInputAtBD:
    jsl.l PlaceBattleRowMarker
    jmp.w ReadMemberInput
ReadMemberInputEnd:
.ENDS

; Shared exit for confirmation, cancellation, defense and escape.
.BANK 2 SLOT 0
.ORG $3A4B
.SECTION "EndMemberInput" FORCE
EndMemberInput:
    rts
EndMemberInputEnd:
.ENDS

; Update volatile history. Action byte 0D bit seven inhibits the saved copy.
.BANK 2 SLOT 0
.ORG $3A4C
.SECTION "SaveMemberCursor" FORCE
SaveMemberCursor:
    jsr.w LocateBattleAction
    lda.b battleInputIndex
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.b commanderPage
    sta.w wBattleInputHistory,x
    lda.b commanderRow
    sta.w wBattleRowHistory,x
    ldy.w #$000D
    lda [battleData],y
    bit.b #$80
    bne SaveMemberCursorAt2D
    lda.w wBattleInputHistory,x
    sta.w wBattleActorOptions,x
    lda.w wBattleRowHistory,x
    sta.w wBattleActorRows,x
SaveMemberCursorAt2D:
    rts
SaveMemberCursorEnd:
.ENDS

; Move up with wrap and refresh the command and point display.
.BANK 2 SLOT 0
.ORG $3A7A
.SECTION "PreviousMemberRow" FORCE
PreviousMemberRow:
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w ClearMemberHighlight
    lda.b commanderRow
    beq PreviousMemberRowAt13
    dec.b commanderRow
    bra PreviousMemberRowAt1B
PreviousMemberRowAt13:
    ldy.w #$0000
    lda (battleSlot),y
    dec a
    sta.b commanderRow
PreviousMemberRowAt1B:
    jsr.w PopulateMemberCommand
    jsr.w HighlightMemberRow
    jsl.l ClearBattleRightMargin
    jsr.w DrawMemberCost
    rts
PreviousMemberRowEnd:
.ENDS

; Move down with wrap and refresh the command and point display.
.BANK 2 SLOT 0
.ORG $3AA3
.SECTION "NextMemberRow" FORCE
NextMemberRow:
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w ClearMemberHighlight
    ldy.w #$0000
    lda (battleSlot),y
    dec a
    cmp.b commanderRow
    beq NextMemberRowAt19
    inc.b commanderRow
    bra NextMemberRowAt1B
NextMemberRowAt19:
    stz.b commanderRow
NextMemberRowAt1B:
    jsr.w PopulateMemberCommand
    jsr.w HighlightMemberRow
    jsl.l ClearBattleRightMargin
    jsr.w DrawMemberCost
    rts
NextMemberRowEnd:
.ENDS

; Search at most five alternatives. Restore the old pointer on failure.
.BANK 2 SLOT 0
.ORG $3ACC
.SECTION "PreviousMemberPage" FORCE
PreviousMemberPage:
    lda.b commanderPage
    sta.b battleWorkA
    ldx.b battleSlot
    stx.b battleFirstChoice
    ldy.w #$0000
    lda.b #$05
PreviousMemberPageLoop0D:
    pha
    lda.b commanderPage
    beq PreviousMemberPageAt22
    rep #$20
    lda.b battleSlot
    sec
    sbc.w #$000C
    sta.b battleSlot
    sep #$20
    dec.b commanderPage
    bra PreviousMemberPageAt2B
PreviousMemberPageAt22:
    ldx.w #$14E1
    stx.b battleSlot
    lda.b #$05
    sta.b commanderPage
PreviousMemberPageAt2B:
    lda (battleSlot),y
    bne PreviousMemberPageAt49
    pla
    dec a
    bne PreviousMemberPageLoop0D
    lda.b #$01
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b battleWorkA
    sta.b commanderPage
    ldx.b battleFirstChoice
    stx.b battleSlot
    jsl.l AwaitBattleRelease
    bra PreviousMemberPageAt6C
PreviousMemberPageAt49:
    dec a
    cmp.b commanderRow
    bcs PreviousMemberPageAt50
    stz.b commanderRow
PreviousMemberPageAt50:
    pla
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsl.l SlideBattleRowsLeft
    jsr.w DrawMemberWindow
    jsr.w DrawMemberCost
    jsr.w DrawMemberHeading
    jsl.l RevealBattleRowsLeft
    stz.b feRepeatDelay
PreviousMemberPageAt6C:
    rts
PreviousMemberPageEnd:
.ENDS

; Skip empty pages and wrap spells to the first weapon.
.BANK 2 SLOT 0
.ORG $3B39
.SECTION "NextMemberPage" FORCE
NextMemberPage:
    lda.b commanderPage
    sta.b battleWorkA
    ldx.b battleSlot
    stx.b battleFirstChoice
    ldy.w #$0000
    lda.b #$05
NextMemberPageLoop0D:
    pha
    lda.b commanderPage
    cmp.b #$05
    beq NextMemberPageAt24
    rep #$20
    lda.b battleSlot
    clc
    adc.w #$000C
    sta.b battleSlot
    sep #$20
    inc.b commanderPage
    bra NextMemberPageAt2D
NextMemberPageAt24:
    ldx.w #$14A5
    stx.b battleSlot
    lda.b #$00
    sta.b commanderPage
NextMemberPageAt2D:
    lda (battleSlot),y
    bne NextMemberPageAt4B
    pla
    dec a
    bne NextMemberPageLoop0D
    lda.b #$01
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b battleWorkA
    sta.b commanderPage
    ldx.b battleFirstChoice
    stx.b battleSlot
    jsl.l AwaitBattleRelease
    bra NextMemberPageAt6E
NextMemberPageAt4B:
    dec a
    cmp.b commanderRow
    bcs NextMemberPageAt52
    stz.b commanderRow
NextMemberPageAt52:
    pla
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsl.l SlideBattleRowsRight
    jsr.w DrawMemberWindow
    jsr.w DrawMemberCost
    jsr.w DrawMemberHeading
    jsl.l RevealBattleRowsRight
    stz.b feRepeatDelay
NextMemberPageAt6E:
    rts
NextMemberPageEnd:
.ENDS

; Exclude the scenario guest. On confirmation write target 0C
; and advance to the next actor.
.BANK 2 SLOT 0
.ORG $3BA8
.SECTION "TryMemberDefense" FORCE
TryMemberDefense:
    lda.w wBattleMode
    cmp.b #$0C
    bne TryMemberDefenseAt11
    ldy.w #$0000
    lda (battleCommand),y
    cmp.w wBattleGuestSlot
    beq TryMemberDefenseAt36
TryMemberDefenseAt11:
    jsr.w PromptMemberDefense
    ldx.b battleConfirm
    cpx.w #$0080
    bne TryMemberDefenseAt33
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    ldy.w #$0005
    lda.b #$0C
    sta (battleCommand),y
    jsr.w SaveMemberCursor
    inc.b battleInputIndex
    lda.b #$00
    bra TryMemberDefenseAt38
TryMemberDefenseAt33:
    jsr.w RestoreMemberLabel
TryMemberDefenseAt36:
    lda.b #$FF
TryMemberDefenseAt38:
    rts
TryMemberDefenseEnd:
.ENDS

; Replace the row with message 25 and wait for a key.
.BANK 2 SLOT 0
.ORG $3C2E
.SECTION "PromptMemberDefense" FORCE
PromptMemberDefense:
    jsr.w ClearBattleRow
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    ldx.w #$0800
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    lda.b #$25
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    jsl.l QueueBattleTextUpload
    jsl.l AwaitBattleRelease
    jsl.l AwaitBattlePress
    rts
PromptMemberDefenseEnd:
.ENDS

; Use message zero and the same confirmation sequence.
.BANK 2 SLOT 0
.ORG $3C5F
.SECTION "PromptMemberEscape" FORCE
PromptMemberEscape:
    jsr.w ClearBattleRow
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    ldx.w #$0800
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    lda.b #$00
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    jsl.l QueueBattleTextUpload
    jsl.l AwaitBattleRelease
    jsl.l AwaitBattlePress
    rts
PromptMemberEscapeEnd:
.ENDS

; Display message one with the error cue and restore box geometry.
.BANK 2 SLOT 0
.ORG $3C90
.SECTION "ShowEscapeBlocked" FORCE
ShowEscapeBlocked:
    lda.b feBoxX
    pha
    lda.b feBoxY
    pha
    lda.b feTextWidth
    pha
    lda.b feBoxHeight
    pha
    lda.b #$E4
    sta.w wFeMarkerY
    sta.w wFeObjectY
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    lda.b #$04
    sta.b feBoxX
    lda.b #$04
    sta.b feBoxY
    lda.b #$07
    sta.b feTextWidth
    lda.b #$02
    sta.b feBoxHeight
    jsl.l DrawBattleBox
    jsl.l QueueBattleTextUpload
    lda.b #$01
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b #$01
    sta.b battleTextID
    jsr.w LocateBattleMessage
    lda.b feRowFlags
    ora.b #$10
    sta.b feRowFlags
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    lda.b feRowFlags
    and.b #$EF
    sta.b feRowFlags
    jsl.l QueueBattleTextUpload
    jsl.l AwaitBattleRelease
    pla
    sta.b feBoxHeight
    pla
    sta.b feTextWidth
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rts
ShowEscapeBlockedEnd:
.ENDS

; Restore the original row style and command after declining.
.BANK 2 SLOT 0
.ORG $3CFE
.SECTION "RestoreMemberLabel" FORCE
RestoreMemberLabel:
    jsr.w ClearBattleRow
    lda.b commanderRow
    bit.b #$01
    bne RestoreMemberLabelAt0E
    ldx.w #$0000
    bra RestoreMemberLabelAt11
RestoreMemberLabelAt0E:
    ldx.w #$0C00
RestoreMemberLabelAt11:
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    jsr.w HighlightMemberRow
    jsr.w LocateBattleCommandName
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    rts
RestoreMemberLabelEnd:
.ENDS

; Seek the previous editable actor or signal the scenario page at the limit.
.BANK 2 SLOT 0
.ORG $3D25
.SECTION "BackUpMemberInput" FORCE
BackUpMemberInput:
    ldx.b battleActor
    phx
    lda.w wBattleMode
    cmp.b #$12
    bne BackUpMemberInputAt22
    lda.b battleOrderFlags
    bit.b #$02
    beq BackUpMemberInputAt22
    ldy.w #$0000
    lda (battleCommand),y
    cmp.w wBattleFirstInput
    bne BackUpMemberInputAt22
    lda.b feVideoFlags
    ora.b #$10
    sta.b feVideoFlags
    bra BackUpMemberInputAt64
BackUpMemberInputAt22:
    ldy.w #$0000
    lda (battleCommand),y
    cmp.b #$00
    beq BackUpMemberInputAt4D
    sta.b battleWorkA
    bra BackUpMemberInputAt34
BackUpMemberInputLoop2F:
    jsr.w CanReopenMember
    beq BackUpMemberInputAt60
BackUpMemberInputAt34:
    ldx.b battleActor
    cpx.w #$2280
    bcc BackUpMemberInputAt4D
    beq BackUpMemberInputAt4D
    rep #$20
    lda.b battleActor
    sec
    sbc.w #$0080
    sta.b battleActor
    sep #$20
    dec.b battleWorkA
    bra BackUpMemberInputLoop2F
BackUpMemberInputAt4D:
    lda.b #$01
    sta.b battleSound
    jsl.l TryBattleSound
    jsl.l AwaitBattleRelease
    plx
    stx.b battleActor
    lda.b #$FF
    bra BackUpMemberInputAt71
BackUpMemberInputAt60:
    lda.b battleWorkA
    sta.b battleInputIndex
BackUpMemberInputAt64:
    lda.b #$02
    sta.b battleSound
    jsl.l TryBattleSound
    plx
    stx.b battleActor
    lda.b #$00
BackUpMemberInputAt71:
    rts
BackUpMemberInputEnd:
.ENDS

; Skip forced commands, active conditions and scripted participants.
.BANK 2 SLOT 0
.ORG $3D97
.SECTION "CanReopenMember" FORCE
CanReopenMember:
    ldx.b battleCommand
    phx
    lda.b battleWorkA
    sta.b battleCommandSide
    jsr.w LocateIndividualCommand
    jsr.w CheckScriptedParticipant
    beq CanReopenMemberAt14
    plx
    stx.b battleCommand
    bra CanReopenMemberAt45
CanReopenMemberAt14:
    plx
    stx.b battleCommand
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne CanReopenMemberAt45
    ldy.w #$0005
    lda (battleActor),y
    bne CanReopenMemberAt45
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$04
    bne CanReopenMemberAt45
    and.b #$03
    cmp.b #$03
    beq CanReopenMemberAt45
    ldy.w #$000B
    lda (battleActor),y
    and.b #$1F
    cmp.b #$04
    bcs CanReopenMemberAt45
    lda.b #$00
    bra CanReopenMemberAt47
CanReopenMemberAt45:
    lda.b #$FF
CanReopenMemberAt47:
    rts
CanReopenMemberEnd:
.ENDS

; Draw HP and LP at formation coordinates except for hidden actors and guests.
.BANK 2 SLOT 0
.ORG $3DDF
.SECTION "ShowPartyResources" FORCE
ShowPartyResources:
    ldx.b battleActor
    phx
    lda.b #$E4
    sta.w wFeMarkerY
    sta.w wFeObjectY
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    ldx.w #$2280
    stx.b battleActor
    jsr.w LocateBattleFormationBonus
    lda.b feTextFlags
    ora.b #$08
    sta.b feTextFlags
    lda.b #$00
ShowPartyResourcesLoop23:
    pha
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne ShowPartyResourcesAt37
    ldx.b battleActor
    cpx.w wGrowthExcluded
    beq ShowPartyResourcesAt37
    jsr.w DrawActorResources
ShowPartyResourcesAt37:
    rep #$20
    inc.b battleNamePtr
    inc.b battleNamePtr
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    inc a
    cmp.b battlePartySize
    bne ShowPartyResourcesLoop23
    jsl.l QueueBattleTextUpload
    lda.b feTextFlags
    and.b #$F7
    sta.b feTextFlags
    plx
    stx.b battleActor
    rts
ShowPartyResourcesEnd:
.ENDS

; Draw the four fixed glyphs, then current and maximum values.
.BANK 2 SLOT 0
.ORG $3E3A
.SECTION "DrawActorResources" FORCE
DrawActorResources:
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    ldy.w #$0001
    lda [battleNamePtr],y
    sta.b feBoxX
    ldy.w #$0000
    lda [battleNamePtr],y
    sta.b feBoxY
    jsl.l DrawBattleCompactBox
    lda.b feTextX
    sta.b feColumn
    lda.b feTextY
    sta.b feRow
    lda.b battleNoticeFlags
    ora.b #$04
    sta.b battleNoticeFlags
    lda.b #$8B
    sta.b feGlyphId
    jsl.l DrawBattleDigit
    lda.b feColumn
    clc
    adc.b #$04
    sta.b feColumn
    lda.b #$8A
    sta.b feGlyphId
    jsl.l DrawBattleDigit
    inc.b feRow
    jsl.l DrawBattleDigit
    lda.b feColumn
    sec
    sbc.b #$04
    sta.b feColumn
    lda.b #$9B
    sta.b feGlyphId
    jsl.l DrawBattleDigit
    lda.b battleNoticeFlags
    and.b #$FB
    sta.b battleNoticeFlags
    jsr.w DrawBattleHpPair
    jsr.w DrawBattleLpPair
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    rts
DrawActorResourcesEnd:
.ENDS

; Read two words from actor offsets 14 and 16. Print three digits per field.
.BANK 2 SLOT 0
.ORG $3E9F
.SECTION "DrawBattleHpPair" FORCE
DrawBattleHpPair:
    lda.b feTextX
    pha
    lda.b feTextY
    pha
    rep #$20
    ldy.w #$0014
    lda (battleActor),y
    sta.b battleDividend
    sep #$20
    jsr.w SplitBattleWord
    ldx.w #$09D6
    stx.b battleNamePtr
    lda.b #$00
    sta.b feTextBank
    inc.b feTextX
    lda.b #$03
    sta.b feDigitCount
    jsl.l DrawBattleDigits
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    sta.b battleDividend
    sep #$20
    jsl.l SelectBattleWordDigits
    jsr.w SplitBattleWord
    lda.b feTextX
    clc
    adc.b #$04
    sta.b feTextX
    jsl.l DrawBattleDigits
    pla
    sta.b feTextY
    pla
    sta.b feTextX
    rts
DrawBattleHpPairEnd:
.ENDS

; Mask off each high flag before printing the two-digit fields.
.BANK 2 SLOT 0
.ORG $3EEA
.SECTION "DrawBattleLpPair" FORCE
DrawBattleLpPair:
    lda.b feTextX
    pha
    lda.b feTextY
    pha
    inc.b feTextX
    inc.b feTextY
    ldy.w #$0018
    lda (battleActor),y
    and.b #$7F
    sta.b battleRandomLow
    jsr.w SplitBattleByte
    ldx.w #$09D7
    stx.b battleNamePtr
    lda.b #$00
    sta.b feTextBank
    inc.b feTextX
    lda.b #$02
    sta.b feDigitCount
    jsl.l DrawBattleDigits
    ldy.w #$0019
    lda (battleActor),y
    and.b #$7F
    sta.b battleRandomLow
    jsl.l SelectBattleByteDigits
    jsr.w SplitBattleByte
    lda.b feTextX
    clc
    adc.b #$03
    sta.b feTextX
    jsl.l DrawBattleDigits
    pla
    sta.b feTextY
    pla
    sta.b feTextX
    rts
DrawBattleLpPairEnd:
.ENDS
