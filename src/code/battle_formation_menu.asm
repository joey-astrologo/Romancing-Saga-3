; Enter the combat display bank and post the opening packet.
; Repeat list construction until the menu sets the exit bit.
.BANK 2 SLOT 0
.ORG $E441
.SECTION "ChooseBattleFormation" FORCE
ChooseBattleFormation:
    ldx.b battleCommand
    phx
    ldx.b battleSlot
    phx
    lda.w wBattleSetupFormation
    sta.b battleFormation
    jsl.l SaveAndInstallFeHandlers
    jsl.l RequestBattleAudio
    lda.b #$00
    sta.w wBattleMessage
    jsl.l PresentBattle
    lda.l RDNMI
    lda.b #$81
    sta.l NMITIMEN
    lda.b #$0F
    sta.b feDisplay
    jsl.l ResetBattleMarkers
ChooseBattleFormationLoop2E:
    jsr.w BuildFormationSet
    jsr.w BuildFormationPages
    jsr.w RestoreFormationCursor
    jsr.w OpenFormationMenu
    lda.b battleFlags
    bit.b #$01
    beq ChooseBattleFormationLoop2E
    and.b #$FE
    sta.b battleFlags
    plx
    stx.b battleSlot
    plx
    stx.b battleCommand
    rts
ChooseBattleFormationEnd:
.ENDS

; Initialize both twelve-byte lists. The restricted request
; gets only formation 0F, otherwise filter by active and reserve sizes.
.BANK 2 SLOT 0
.ORG $E48C
.SECTION "BuildFormationPages" FORCE
BuildFormationPages:
    ldx.w #$0000
    txa
BuildFormationPagesLoop04:
    sta.w wBattleFullList,x
    inx
    cpx.w #$0019
    bne BuildFormationPagesLoop04
    lda.w wBattleRequest
    bit.b #$04
    beq BuildFormationPagesAt20
    lda.b #$01
    sta.w wBattleFullList
    lda.b #$0F
    sta.w $1513
    bra BuildFormationPagesAt43
BuildFormationPagesAt20:
    lda.w wPartyCount
    sta.b battleWorkA
    ldx.w #$1512
    stx.b battleSlot
    jsr.w FilterFormationPage
    lda.w wPartyCount
    cmp.b #$06
    beq BuildFormationPagesAt43
    cmp.b #$01
    beq BuildFormationPagesAt43
    dec a
    sta.b battleWorkA
    ldx.w #$151E
    stx.b battleSlot
    jsr.w FilterFormationPage
BuildFormationPagesAt43:
    rts
BuildFormationPagesEnd:
.ENDS

; Walk the terminated D7 list and keep the IDs enabled at 144B.
.BANK 2 SLOT 0
.ORG $E4D0
.SECTION "FilterFormationPage" FORCE
FilterFormationPage:
    lda.b battleWorkA
    rep #$20
    and.w #$00FF
    dec a
    asl a
    tax
    lda.l $D7E5B8,x
    sta.b battleNamePtr
    sep #$20
    lda.b #$D7
    sta.b feTextBank
    stz.b battleWorkB
    ldy.w #$0001
FilterFormationPageLoop1B:
    lda [battleNamePtr]
    cmp.b #$FF
    beq FilterFormationPageAt3F
    sta.b battleRandomLow
    ldx.w #$144B
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w TestBattleBit
    beq FilterFormationPageAt38
    lda.b battleRandomLow
    sta (battleSlot),y
    iny
    inc.b battleWorkB
FilterFormationPageAt38:
    ldx.b battleNamePtr
    inx
    stx.b battleNamePtr
    bra FilterFormationPageLoop1B
FilterFormationPageAt3F:
    ldy.w #$0000
    lda.b battleWorkB
    sta (battleSlot),y
    rts
FilterFormationPageEnd:
.ENDS

; For large parties use learned bits. For smaller ones accumulate
; the valid sets for the full party and optional reserve.
.BANK 2 SLOT 0
.ORG $E517
.SECTION "BuildFormationSet" FORCE
BuildFormationSet:
    stz.w wBattleFormationSet
    stz.w $144C
    stz.w $144D
    stz.w $144E
    lda.w wBattleRequest
    bit.b #$04
    bne BuildFormationSetAt3B
    lda.w wPartyCount
    cmp.b #$05
    bcc BuildFormationSetAt22
    ldx.w $F320
    stx.w wBattleFormationSet
    bra BuildFormationSetAt2A
BuildFormationSetAt22:
    lda.w wPartyCount
    sta.b battleWorkA
    jsr.w IncludeFormationSize
BuildFormationSetAt2A:
    lda.w wPartyCount
    cmp.b #$06
    beq BuildFormationSetAt3B
    cmp.b #$01
    beq BuildFormationSetAt3B
    dec a
    sta.b battleWorkA
    jsr.w IncludeFormationSize
BuildFormationSetAt3B:
    rts
BuildFormationSetEnd:
.ENDS

; Use the size-indexed D7:E5B8 pointer to set formation bits.
.BANK 2 SLOT 0
.ORG $E553
.SECTION "IncludeFormationSize" FORCE
IncludeFormationSize:
    lda.b battleWorkA
    rep #$20
    and.w #$00FF
    dec a
    asl a
    tax
    lda.l $D7E5B8,x
    sta.b battleNamePtr
    sep #$20
    lda.b #$D7
    sta.b feTextBank
IncludeFormationSizeLoop16:
    lda [battleNamePtr]
    cmp.b #$FF
    beq IncludeFormationSizeAt31
    sta.b battleRandomLow
    ldx.w #$144B
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w SetBattleBit
    ldx.b battleNamePtr
    inx
    stx.b battleNamePtr
    bra IncludeFormationSizeLoop16
IncludeFormationSizeAt31:
    rts
IncludeFormationSizeEnd:
.ENDS

; Scan both pages for the low formation ID, choosing a default page
; and row zero if it is absent.
.BANK 2 SLOT 0
.ORG $E585
.SECTION "RestoreFormationCursor" FORCE
RestoreFormationCursor:
    lda.b #$00
    sta.b commanderPage
    ldx.w #$1512
    stx.b battleSlot
    lda.b battleFormation
    and.b #$7F
    sta.b battleWorkA
RestoreFormationCursorLoop0F:
    stz.b commanderRow
    ldy.w #$0001
RestoreFormationCursorLoop14:
    lda (battleSlot),y
    cmp.b battleWorkA
    beq RestoreFormationCursorAt57
    inc.b commanderRow
    iny
    cpy.w #$000C
    bne RestoreFormationCursorLoop14
    ldx.b battleSlot
    cpx.w #$151E
    beq RestoreFormationCursorAt34
    lda.b #$01
    sta.b commanderPage
    ldx.w #$151E
    stx.b battleSlot
    bra RestoreFormationCursorLoop0F
RestoreFormationCursorAt34:
    stz.b commanderRow
    lda.w wPartyCount
    cmp.b #$06
    beq RestoreFormationCursorAt4E
    cmp.b #$01
    beq RestoreFormationCursorAt4E
    lda.b battleFlags
    bit.b #$40
    bne RestoreFormationCursorAt4E
    lda.b #$01
    ldx.w #$151E
    bra RestoreFormationCursorAt53
RestoreFormationCursorAt4E:
    lda.b #$00
    ldx.w #$1512
RestoreFormationCursorAt53:
    sta.b commanderPage
    stx.b battleSlot
RestoreFormationCursorAt57:
    rts
RestoreFormationCursorEnd:
.ENDS

; Draw the page and heading before starting the input loop.
.BANK 2 SLOT 0
.ORG $E5DD
.SECTION "OpenFormationMenu" FORCE
OpenFormationMenu:
    jsr.w DrawFormationPage
    jsr.w DrawNumberedFormationTitle
    jsl.l QueueBattleTextUpload
    jsl.l PlaceBattleRowMarker
    jsr.w HandleFormationInput
    rts
OpenFormationMenuEnd:
.ENDS

; Display two tile rows per entry and highlight the saved row.
.BANK 2 SLOT 0
.ORG $E5EF
.SECTION "DrawFormationPage" FORCE
DrawFormationPage:
    jsl.l ClearBattlePixels
    jsl.l BuildBattlePanelMap
    lda.b #$04
    sta.b feBoxX
    lda.b #$04
    sta.b feBoxY
    jsr.w MeasureFormationPage
    ldy.w #$0000
    lda (battleSlot),y
    asl a
    sta.b feBoxHeight
    jsl.l DrawBattleBox
    jsr.w DrawFormationNames
    ldx.w #$0800
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    rts
DrawFormationPageEnd:
.ENDS

; Keep the longest name and a minimum of two columns.
.BANK 2 SLOT 0
.ORG $E61A
.SECTION "MeasureFormationPage" FORCE
MeasureFormationPage:
    lda.b #$02
    sta.b feTextWidth
    ldy.w #$0000
    lda (battleSlot),y
    sta.b battleWorkA
    ldy.w #$0001
    lda.b #$00
MeasureFormationPageLoop10:
    pha
    phy
    lda (battleSlot),y
    cmp.b #$FF
    beq MeasureFormationPageAt29
    sta.b battleLabelId
    jsr.w LocateBattleLabel
    jsl.l CountBattleGlyphs
    cmp.b feTextWidth
    beq MeasureFormationPageAt29
    bcc MeasureFormationPageAt29
    sta.b feTextWidth
MeasureFormationPageAt29:
    ply
    iny
    pla
    inc a
    cmp.b battleWorkA
    bne MeasureFormationPageLoop10
    rts
MeasureFormationPageEnd:
.ENDS

; Resolve each label through FD:0000, preserving the selected row.
.BANK 2 SLOT 0
.ORG $E64C
.SECTION "DrawFormationNames" FORCE
DrawFormationNames:
    lda.b commanderRow
    pha
    lda.b feBoxX
    sta.b feTextX
    lda.b feBoxY
    sta.b feTextY
    stz.b commanderRow
    ldy.w #$0000
    lda (battleSlot),y
    ldy.w #$0001
DrawFormationNamesLoop15:
    pha
    phy
    lda (battleSlot),y
    sta.b battleLabelId
    jsr.w LocateBattleLabel
    lda.b feBoxX
    sta.b feTextX
    jsl.l DrawBattleString
    inc.b feTextY
    inc.b feTextY
    inc.b commanderRow
    ply
    iny
    pla
    dec a
    bne DrawFormationNamesLoop15
    pla
    sta.b commanderRow
    rts
DrawFormationNamesEnd:
.ENDS

; Look up the display number in D7:E5DE and append message 1E.
.BANK 2 SLOT 0
.ORG $E682
.SECTION "DrawNumberedFormationTitle" FORCE
DrawNumberedFormationTitle:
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
    lda.w wBattleRequest
    bit.b #$04
    beq DrawNumberedFormationTitleAt19
    jmp.w DrawNumberedFormationTitleAt9D
DrawNumberedFormationTitleAt19:
    lda.b battleNoticeFlags
    ora.b #$80
    sta.b battleNoticeFlags
    lda.b #$04
    sta.b feBoxX
    lda.b #$01
    sta.b feBoxY
    lda.b battleFormation
    and.b #$7F
    sta.b battleLabelId
    jsr.w LocateBattleLabel
    jsl.l CountBattleGlyphs
    clc
    adc.b #$05
    sta.b feTextWidth
    lda.b #$02
    sta.b feBoxHeight
    jsl.l DrawBattleBox
    lda.b battleNoticeFlags
    and.b #$7F
    sta.b battleNoticeFlags
    ldy.w #$0001
    lda (battleSlot),y
    sta.b battleWorkA
    ldx.w #$0000
DrawNumberedFormationTitleLoop51:
    lda.l $D7E5DE,x
    cmp.b battleWorkA
    beq DrawNumberedFormationTitleAt5C
    inx
    bra DrawNumberedFormationTitleLoop51
DrawNumberedFormationTitleAt5C:
    txa
    inc a
    sta.b battleRandomLow
    jsr.w SplitBattleByte
    ldx.w #$09D8
    stx.b battleNamePtr
    lda.b #$00
    sta.b feTextBank
    lda.b #$01
    sta.b feDigitCount
    jsl.l DrawBattleWideDigits
    inc.b feTextX
    inc.b feTextX
    lda.b #$1E
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    lda.b feTextX
    clc
    adc.b #$08
    sta.b feTextX
    lda.b battleFormation
    and.b #$7F
    sta.b battleLabelId
    jsr.w LocateBattleLabel
    jsl.l DrawBattleString
DrawNumberedFormationTitleAt9D:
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
DrawNumberedFormationTitleEnd:
.ENDS

; Display only the name, preserving the list rectangle.
.BANK 2 SLOT 0
.ORG $E72F
.SECTION "DrawFormationTitle" FORCE
DrawFormationTitle:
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
    lda.w wBattleRequest
    bit.b #$04
    bne DrawFormationTitleAt51
    lda.b #$04
    sta.b feBoxX
    lda.b #$01
    sta.b feBoxY
    lda.b battleFormation
    and.b #$7F
    sta.b battleLabelId
    jsr.w LocateBattleLabel
    jsl.l CountBattleGlyphs
    sta.b feTextWidth
    lda.b #$02
    sta.b feBoxHeight
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    lda.b battleNoticeFlags
    ora.b #$80
    sta.b battleNoticeFlags
    jsl.l DrawBattleBox
    lda.b battleNoticeFlags
    and.b #$7F
    sta.b battleNoticeFlags
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    jsl.l DrawBattleString
DrawFormationTitleAt51:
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
DrawFormationTitleEnd:
.ENDS

; A selects, B leaves, directions move, Y shows resources,
; X opens help and R attempts escape in ordinary mode.
.BANK 2 SLOT 0
.ORG $E790
.SECTION "HandleFormationInput" FORCE
HandleFormationInput:
    jsl.l ReadBattleRepeat
    bne HandleFormationInput
    ldx.b battleConfirm
    cpx.w #$0080
    bne HandleFormationInputAt13
    jsr.w AcceptFormation
    jmp.w HandleFormationInputAtCC
HandleFormationInputAt13:
    cpx.w #$8000
    bne HandleFormationInputAt3E
    jsl.l AwaitBattleRelease
    lda.w wBattleRequest
    bit.b #$0C
    beq HandleFormationInputAt27
    lda.b #$06
    bra HandleFormationInputAt29
HandleFormationInputAt27:
    lda.b #$02
HandleFormationInputAt29:
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b battleFlags
    ora.b #$01
    sta.b battleFlags
    lda.b battleEffectFlags
    ora.b #$04
    sta.b battleEffectFlags
    jmp.w HandleFormationInputAtCC
HandleFormationInputAt3E:
    cpx.w #$0800
    bne HandleFormationInputAt49
    jsr.w PreviousFormationRow
    jmp.w HandleFormationInputAtBD
HandleFormationInputAt49:
    cpx.w #$0400
    bne HandleFormationInputAt53
    jsr.w NextFormationRow
    bra HandleFormationInputAtBD
HandleFormationInputAt53:
    cpx.w #$0200
    bne HandleFormationInputAt5D
    jsr.w SlideFormationLeft
    bra HandleFormationInputAtC5
HandleFormationInputAt5D:
    cpx.w #$0100
    bne HandleFormationInputAt67
    jsr.w SlideFormationRight
    bra HandleFormationInputAtC5
HandleFormationInputAt67:
    cpx.w #$0040
    bne HandleFormationInputAt7D
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w ShowPlacementResources
    jsl.l AwaitBattleRelease
    bra HandleFormationInputAtB7
HandleFormationInputAt7D:
    cpx.w #$4000
    bne HandleFormationInputAtAB
    lda.w wBattleRequest
    bit.b #$08
    beq HandleFormationInputAtB7
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    lda.b #$E4
    sta.w wFeMarkerY
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w PreviewFormationHelp
    jsl.l QueueBattleTextUpload
    jsl.l AwaitBattleRelease
    bra HandleFormationInputAtB7
HandleFormationInputAtAB:
    cpx.w #$0010
    bne HandleFormationInputAtC5
    jsr.w TryFormationEscape
    beq HandleFormationInputAtCC
    bra HandleFormationInputAtBD
HandleFormationInputAtB7:
    jsr.w DrawFormationPage
    jsr.w DrawNumberedFormationTitle
HandleFormationInputAtBD:
    jsl.l PlaceBattleRowMarker
    jsl.l QueueBattleTextUpload
HandleFormationInputAtC5:
    jsl.l PlaceBattleRowMarker
    jmp.w HandleFormationInput
HandleFormationInputAtCC:
    rts
HandleFormationInputEnd:
.ENDS

; In edit mode rebuild actors, bounds and sprites after a change
; and open the placement editor when there is more than one member.
.BANK 2 SLOT 0
.ORG $E85D
.SECTION "AcceptFormation" FORCE
AcceptFormation:
    lda.w wBattleRequest
    bit.b #$0C
    bne AcceptFormationAt19
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b #$02
    sta.b feWait
    jsl.l WaitBattleFrames
    bra AcceptFormationAt81
AcceptFormationAt19:
    lda.b battleFormation
    and.b #$7F
    sta.b battleWorkA
    lda.b #$00
    xba
    lda.b commanderRow
    clc
    adc.b #$01
    tay
    lda (battleSlot),y
    cmp.b battleWorkA
    bne AcceptFormationAt38
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    bra AcceptFormationAt72
AcceptFormationAt38:
    sta.b battleFormation
    sta.w wBattleSetupFormation
    lda.b #$06
    sta.b battleSound
    jsl.l TryBattleSound
    jsl.l WaitBattleFrame
    jsr.w ReconcileReserve
    jsl.l CopyPartyToBattle
    jsl.l UnpackBattleOptions
    jsl.l CountBattlePlacement
    jsl.l SetBattleFormationMode
    jsr.w ClearPartyBounds
    jsr.w RebuildPartyCombatStats
    jsr.w BuildBattlePartyBounds
    jsl.l PublishPartySpriteList
    lda.b #$0A
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
AcceptFormationAt72:
    lda.w wPartyCount
    cmp.b #$01
    beq AcceptFormationAt81
    lda.b #$E4
    sta.w wFeMarkerY
    jsr.w EditFormationPositions
AcceptFormationAt81:
    rts
AcceptFormationEnd:
.ENDS

; Check the page and active count before moving a reserve in or out.
.BANK 2 SLOT 0
.ORG $E8DF
.SECTION "ReconcileReserve" FORCE
ReconcileReserve:
    lda.w wPartyCount
    cmp.b #$06
    beq ReconcileReserveAt23
    cmp.b #$01
    beq ReconcileReserveAt23
    cmp.b battlePartySize
    bne ReconcileReserveAt1A
    lda.b commanderPage
    cmp.b #$01
    bne ReconcileReserveAt23
    jsr.w MoveMemberToReserve
    bra ReconcileReserveAt23
ReconcileReserveAt1A:
    lda.b commanderPage
    cmp.b #$00
    bne ReconcileReserveAt23
    jsr.w ActivateReserve
ReconcileReserveAt23:
    rts
ReconcileReserveEnd:
.ENDS

; Map the last active position to five.
.BANK 2 SLOT 0
.ORG $E903
.SECTION "MoveMemberToReserve" FORCE
MoveMemberToReserve:
    lda.b battlePartySize
    dec a
    sta.b battleWorkA
    ldx.w #$0000
MoveMemberToReserveLoop08:
    lda.w wBattlePlacement,x
    cmp.b #$FF
    beq MoveMemberToReserveAt1A
    cmp.b battleWorkA
    bne MoveMemberToReserveAt1A
    lda.b #$05
    sta.w wBattlePlacement,x
    bra MoveMemberToReserveAt20
MoveMemberToReserveAt1A:
    inx
    cpx.w #$0005
    bne MoveMemberToReserveLoop08
MoveMemberToReserveAt20:
    rts
MoveMemberToReserveEnd:
.ENDS

; Replace position five with the final active index.
.BANK 2 SLOT 0
.ORG $E924
.SECTION "ActivateReserve" FORCE
ActivateReserve:
    ldx.w #$0000
ActivateReserveLoop03:
    lda.w wBattlePlacement,x
    cmp.b #$FF
    beq ActivateReserveAt17
    cmp.b #$05
    bne ActivateReserveAt17
    lda.w wPartyCount
    dec a
    sta.w wBattlePlacement,x
    bra ActivateReserveAt1D
ActivateReserveAt17:
    inx
    cpx.w #$0005
    bne ActivateReserveLoop03
ActivateReserveAt1D:
    rts
ActivateReserveEnd:
.ENDS

; Initialize two cursors and enter phase one until the editor returns.
.BANK 2 SLOT 0
.ORG $E942
.SECTION "EditFormationPositions" FORCE
EditFormationPositions:
    ldx.b battleSlot
    phx
    jsr.w ResetPositionCursors
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    jsl.l DrawBattleSecondMarker
    jsr.w DrawCommanderHint
    jsr.w DrawFormationTitle
    jsr.w LabelFormationPositions
    jsl.l QueueBattleTextUpload
    lda.b #$01
    sta.b battlePhase
    lda.b battleModeBits
    ora.b #$08
    sta.b battleModeBits
    stz.b feRepeatDelay
    jsr.w ChooseFirstPosition
    lda.b #$E4
    sta.w wFeMarkerY
    sta.w wFeObjectY
    lda.b battleModeBits
    and.b #$F7
    sta.b battleModeBits
    lda.b #$00
    sta.b battlePhase
    plx
    stx.b battleSlot
    rts
EditFormationPositionsEnd:
.ENDS

; Both pointers begin at 164B and the navigation end is base plus five.
.BANK 2 SLOT 0
.ORG $E986
.SECTION "ResetPositionCursors" FORCE
ResetPositionCursors:
    ldx.w #$164B
    stx.b battleSlot
    stx.b battleFirstChoice
    lda.b #$00
    sta.b battleFirstPosition
    sta.b battleSecondPosition
    rep #$20
    lda.w wBattleKeyList
    clc
    adc.w #$0005
    sta.b battleSecondChoice
    sep #$20
    rts
ResetPositionCursorsEnd:
.ENDS

; Wrap upward through the counted list.
.BANK 2 SLOT 0
.ORG $E9A1
.SECTION "PreviousFormationRow" FORCE
PreviousFormationRow:
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w RestoreFormationStripe
    lda.b commanderRow
    beq PreviousFormationRowAt13
    dec.b commanderRow
    bra PreviousFormationRowAt1B
PreviousFormationRowAt13:
    ldy.w #$0000
    lda (battleSlot),y
    dec a
    sta.b commanderRow
PreviousFormationRowAt1B:
    ldx.w #$0800
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    rts
PreviousFormationRowEnd:
.ENDS

; Wrap downward through the counted list.
.BANK 2 SLOT 0
.ORG $E9C5
.SECTION "NextFormationRow" FORCE
NextFormationRow:
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w RestoreFormationStripe
    ldy.w #$0000
    lda (battleSlot),y
    dec a
    cmp.b commanderRow
    beq NextFormationRowAt19
    inc.b commanderRow
    bra NextFormationRowAt1B
NextFormationRowAt19:
    stz.b commanderRow
NextFormationRowAt1B:
    ldx.w #$0800
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    rts
NextFormationRowEnd:
.ENDS

; Rebuild the list and title between the left transition calls.
.BANK 2 SLOT 0
.ORG $E9E9
.SECTION "SlideFormationLeft" FORCE
SlideFormationLeft:
    jsr.w ToggleFormationPage
    bne SlideFormationLeftAt13
    jsl.l SlideBattleRowsLeft
    jsr.w DrawFormationPage
    jsr.w DrawNumberedFormationTitle
    jsl.l RevealBattleRowsLeft
SlideFormationLeftAt13:
    rts
SlideFormationLeftEnd:
.ENDS

; Rebuild the list and title between the right transition calls.
.BANK 2 SLOT 0
.ORG $E9FD
.SECTION "SlideFormationRight" FORCE
SlideFormationRight:
    jsr.w ToggleFormationPage
    bne SlideFormationRightAt13
    jsl.l SlideBattleRowsRight
    jsr.w DrawFormationPage
    jsr.w DrawNumberedFormationTitle
    jsl.l RevealBattleRowsRight
SlideFormationRightAt13:
    rts
SlideFormationRightEnd:
.ENDS

; Switch between 1512 and 151E when allowed, rejecting empty pages.
.BANK 2 SLOT 0
.ORG $EA11
.SECTION "ToggleFormationPage" FORCE
ToggleFormationPage:
    lda.b commanderPage
    sta.b battleWorkA
    ldx.b battleSlot
    stx.b battleFirstChoice
    lda.w wBattleRequest
    bit.b #$08
    beq ToggleFormationPageAt2C
    lda.b commanderPage
    cmp.b #$00
    bne ToggleFormationPageAt1C
    lda.b #$01
    ldx.w #$151E
    bra ToggleFormationPageAt21
ToggleFormationPageAt1C:
    lda.b #$00
    ldx.w #$1512
ToggleFormationPageAt21:
    sta.b commanderPage
    stx.b battleSlot
    ldy.w #$0000
    lda (battleSlot),y
    bne ToggleFormationPageAt44
ToggleFormationPageAt2C:
    lda.b #$01
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b battleWorkA
    sta.b commanderPage
    ldx.b battleFirstChoice
    stx.b battleSlot
    jsl.l AwaitBattleRelease
    lda.b #$FF
    bra ToggleFormationPageAt55
ToggleFormationPageAt44:
    dec a
    cmp.b commanderRow
    bcs ToggleFormationPageAt4B
    stz.b commanderRow
ToggleFormationPageAt4B:
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b #$00
ToggleFormationPageAt55:
    rts
ToggleFormationPageEnd:
.ENDS

; Reset the old row using its parity.
.BANK 2 SLOT 0
.ORG $EA67
.SECTION "RestoreFormationStripe" FORCE
RestoreFormationStripe:
    lda.b commanderRow
    bit.b #$01
    bne RestoreFormationStripeAt0B
    ldx.w #$0000
    bra RestoreFormationStripeAt0E
RestoreFormationStripeAt0B:
    ldx.w #$0C00
RestoreFormationStripeAt0E:
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    rts
RestoreFormationStripeEnd:
.ENDS

; Check request restrictions and return outcome three after confirmation.
.BANK 2 SLOT 0
.ORG $EA7B
.SECTION "TryFormationEscape" FORCE
TryFormationEscape:
    lda.w wBattleRequest
    bit.b #$0C
    bne TryFormationEscapeAt61
    bit.b #$01
    beq TryFormationEscapeAt16
    jsr.w ShowEscapeBlocked
    jsr.w DrawFormationPage
    jsr.w DrawNumberedFormationTitle
    bra TryFormationEscapeAt42
TryFormationEscapeAt16:
    jsr.w PromptMemberEscape
    ldx.b battleConfirm
    cpx.w #$0080
    bne TryFormationEscapeAt3A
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
    bra TryFormationEscapeAt61
TryFormationEscapeAt3A:
    lda.b #$02
    sta.b battleSound
    jsl.l TryBattleSound
TryFormationEscapeAt42:
    jsr.w ClearBattleRow
    ldx.w #$0800
    stx.b feTileAttributes
    jsr.w PaintBattleRow
    lda.b #$00
    xba
    lda.b #$01
    clc
    adc.b commanderRow
    tay
    lda (battleSlot),y
    sta.b battleLabelId
    jsr.w LocateBattleLabel
    jsl.l DrawBattleString
TryFormationEscapeAt61:
    rts
TryFormationEscapeEnd:
.ENDS
