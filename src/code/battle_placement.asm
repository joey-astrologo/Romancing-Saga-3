; Move the first cursor or freeze it before entering phase two.
.BANK 2 SLOT 0
.ORG $EADD
.SECTION "ChooseFirstPosition" FORCE
ChooseFirstPosition:
    lda.b #$08
    sta.b feWait
    jsl.l WaitBattleFrames
ChooseFirstPositionLoop08:
    jsl.l DrawBattleSecondMarker
    jsl.l ReadBattleRepeat
    bne ChooseFirstPositionLoop08
    ldx.b battleConfirm
    cpx.w #$0080
    bne ChooseFirstPositionAt30
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b battleFirstPosition
    sta.b battleSecondPosition
    ldx.b battleSlot
    stx.b battleFirstChoice
    stz.b feRepeatDelay
    jsr.w ChooseSecondPosition
    bra ChooseFirstPositionLoop08
ChooseFirstPositionAt30:
    cpx.w #$8000
    bne ChooseFirstPositionAt44
    jsl.l AwaitBattleRelease
    lda.b #$02
    sta.b battleSound
    jsl.l TryBattleSound
    jmp.w ChooseFirstPositionAtBC
ChooseFirstPositionAt44:
    cpx.w #$0800
    bne ChooseFirstPositionAt4E
    jsr.w NextFirstPosition
    bra ChooseFirstPositionAtAD
ChooseFirstPositionAt4E:
    cpx.w #$0400
    bne ChooseFirstPositionAt58
    jsr.w PreviousFirstPosition
    bra ChooseFirstPositionAtAD
ChooseFirstPositionAt58:
    cpx.w #$0200
    bne ChooseFirstPositionAt62
    jsr.w PreviousFirstPosition
    bra ChooseFirstPositionAtAD
ChooseFirstPositionAt62:
    cpx.w #$0100
    bne ChooseFirstPositionAt6C
    jsr.w NextFirstPosition
    bra ChooseFirstPositionAtAD
ChooseFirstPositionAt6C:
    cpx.w #$0040
    bne ChooseFirstPositionAt82
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w ShowPlacementResources
    jsl.l AwaitBattleRelease
    bra ChooseFirstPositionAt91
ChooseFirstPositionAt82:
    cpx.w #$4000
    bne ChooseFirstPositionAtB9
    lda.w wBattleRequest
    bit.b #$08
    beq ChooseFirstPositionAtAD
    jsr.w PreviewFormationCommands
ChooseFirstPositionAt91:
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    jsl.l DrawBattleSecondMarker
    jsr.w DrawCommanderHint
    jsr.w DrawFormationTitle
    jsr.w LabelFormationPositions
    jsl.l QueueBattleTextUpload
    jmp.w ChooseFirstPositionLoop08
ChooseFirstPositionAtAD:
    jsl.l DrawBattleSecondMarker
    lda.b #$02
    sta.b feWait
    jsl.l WaitBattleFrames
ChooseFirstPositionAtB9:
    jmp.w ChooseFirstPositionLoop08
ChooseFirstPositionAtBC:
    rts
ChooseFirstPositionEnd:
.ENDS

; Scan forward through up to six navigation bytes.
.BANK 2 SLOT 0
.ORG $EB9A
.SECTION "NextFirstPosition" FORCE
NextFirstPosition:
    ldx.b battleFirstChoice
    phx
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b battleFirstPosition
    jsr.w LocateNavigationByte
    ldx.b battleNamePtr
    stx.b battleFirstChoice
    lda.b #$06
NextFirstPositionLoop16:
    pha
    ldx.b battleNamePtr
    cpx.b battleFirstChoice
    beq NextFirstPositionAt43
    lda [battleNamePtr]
    cmp.b #$FF
    beq NextFirstPositionAt43
    sta.b battleWorkA
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$164B
    sta.b battleResult
    sep #$20
    ldy.w #$0000
    lda (battleResult),y
    cmp.b #$FF
    bne NextFirstPositionAt59
NextFirstPositionAt43:
    ldx.b battleNamePtr
    cpx.b battleSecondChoice
    beq NextFirstPositionAt4E
    inx
    stx.b battleNamePtr
    bra NextFirstPositionAt53
NextFirstPositionAt4E:
    ldx.w wBattleKeyList
    stx.b battleNamePtr
NextFirstPositionAt53:
    pla
    dec a
    bne NextFirstPositionLoop16
    bra NextFirstPositionAt62
NextFirstPositionAt59:
    pla
    ldx.b battleResult
    stx.b battleSlot
    lda.b battleWorkA
    sta.b battleFirstPosition
NextFirstPositionAt62:
    plx
    stx.b battleFirstChoice
    rts
NextFirstPositionEnd:
.ENDS

; Scan backward, wrapping to the final byte when needed.
.BANK 2 SLOT 0
.ORG $EC00
.SECTION "PreviousFirstPosition" FORCE
PreviousFirstPosition:
    ldx.b battleFirstChoice
    phx
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b battleFirstPosition
    jsr.w LocateNavigationByte
    ldx.b battleNamePtr
    stx.b battleFirstChoice
    lda.b #$06
PreviousFirstPositionLoop16:
    pha
    ldx.b battleNamePtr
    cpx.b battleFirstChoice
    beq PreviousFirstPositionAt43
    lda [battleNamePtr]
    cmp.b #$FF
    beq PreviousFirstPositionAt43
    sta.b battleWorkA
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$164B
    sta.b battleResult
    sep #$20
    ldy.w #$0000
    lda (battleResult),y
    cmp.b #$FF
    bne PreviousFirstPositionAt59
PreviousFirstPositionAt43:
    ldx.b battleNamePtr
    cpx.w wBattleKeyList
    beq PreviousFirstPositionAt4F
    dex
    stx.b battleNamePtr
    bra PreviousFirstPositionAt53
PreviousFirstPositionAt4F:
    ldx.b battleSecondChoice
    stx.b battleNamePtr
PreviousFirstPositionAt53:
    pla
    dec a
    bne PreviousFirstPositionLoop16
    bra PreviousFirstPositionAt62
PreviousFirstPositionAt59:
    pla
    ldx.b battleResult
    stx.b battleSlot
    lda.b battleWorkA
    sta.b battleFirstPosition
PreviousFirstPositionAt62:
    plx
    stx.b battleFirstChoice
    rts
PreviousFirstPositionEnd:
.ENDS

; Require two different positions for a swap. Cancel returns to phase one.
.BANK 2 SLOT 0
.ORG $EC66
.SECTION "ChooseSecondPosition" FORCE
ChooseSecondPosition:
    lda.b #$02
    sta.b battlePhase
    lda.b battleModeBits
    ora.b #$10
    sta.b battleModeBits
    lda.b #$08
    sta.b feWait
    jsl.l WaitBattleFrames
ChooseSecondPositionLoop12:
    jsl.l DrawBattleSecondMarker
    jsl.l DrawBattleFirstMarker
    jsl.l ReadBattleRepeat
    bne ChooseSecondPositionLoop12
    ldx.b battleConfirm
    cpx.w #$0080
    bne ChooseSecondPositionAt3F
    lda.b battleFirstPosition
    cmp.b battleSecondPosition
    bne ChooseSecondPositionAt37
    lda.b #$02
    sta.b feWait
    jsl.l WaitBattleFrames
    bra ChooseSecondPositionLoop12
ChooseSecondPositionAt37:
    jsr.w ExchangeBattlePositions
    jsr.w RefreshExchangedPositions
    bra ChooseSecondPositionAt50
ChooseSecondPositionAt3F:
    cpx.w #$8000
    bne ChooseSecondPositionAt64
    jsl.l AwaitBattleRelease
    lda.b #$02
    sta.b battleSound
    jsl.l TryBattleSound
ChooseSecondPositionAt50:
    lda.b #$E4
    sta.w wFeObjectY
    lda.b battleModeBits
    and.b #$EF
    sta.b battleModeBits
    lda.b #$01
    sta.b battlePhase
    lda.b #$00
    jmp.w ChooseSecondPositionAtE5
ChooseSecondPositionAt64:
    cpx.w #$0800
    bne ChooseSecondPositionAt6F
    jsr.w NextSecondPosition
    jmp.w ChooseSecondPositionAtD2
ChooseSecondPositionAt6F:
    cpx.w #$0400
    bne ChooseSecondPositionAt79
    jsr.w PreviousSecondPosition
    bra ChooseSecondPositionAtD2
ChooseSecondPositionAt79:
    cpx.w #$0200
    bne ChooseSecondPositionAt83
    jsr.w PreviousSecondPosition
    bra ChooseSecondPositionAtD2
ChooseSecondPositionAt83:
    cpx.w #$0100
    bne ChooseSecondPositionAt8D
    jsr.w NextSecondPosition
    bra ChooseSecondPositionAtD2
ChooseSecondPositionAt8D:
    cpx.w #$0040
    bne ChooseSecondPositionAtA3
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w ShowPlacementResources
    jsl.l AwaitBattleRelease
    bra ChooseSecondPositionAtB2
ChooseSecondPositionAtA3:
    cpx.w #$4000
    bne ChooseSecondPositionAtE2
    lda.w wBattleRequest
    bit.b #$08
    beq ChooseSecondPositionAtD2
    jsr.w PreviewFormationCommands
ChooseSecondPositionAtB2:
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    jsl.l DrawBattleSecondMarker
    jsl.l DrawBattleFirstMarker
    jsr.w DrawCommanderHint
    jsr.w DrawFormationTitle
    jsr.w LabelFormationPositions
    jsl.l QueueBattleTextUpload
    jmp.w ChooseSecondPositionLoop12
ChooseSecondPositionAtD2:
    jsl.l DrawBattleSecondMarker
    jsl.l DrawBattleFirstMarker
    lda.b #$02
    sta.b feWait
    jsl.l WaitBattleFrames
ChooseSecondPositionAtE2:
    jmp.w ChooseSecondPositionLoop12
ChooseSecondPositionAtE5:
    rts
ChooseSecondPositionEnd:
.ENDS

; Skip the first cursor and empty bounds while advancing.
.BANK 2 SLOT 0
.ORG $ED4C
.SECTION "NextSecondPosition" FORCE
NextSecondPosition:
    ldx.b $A8
    phx
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b battleSecondPosition
    jsr.w LocateNavigationByte
    ldx.b battleNamePtr
    stx.b $A8
    lda.b #$06
NextSecondPositionLoop16:
    pha
    ldx.b battleNamePtr
    cpx.b $A8
    beq NextSecondPositionAt47
    lda [battleNamePtr]
    cmp.b #$FF
    beq NextSecondPositionAt47
    cmp.b battleFirstPosition
    beq NextSecondPositionAt47
    sta.b battleWorkA
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$164B
    sta.b battleResult
    sep #$20
    ldy.w #$0000
    lda (battleResult),y
    cmp.b #$FF
    bne NextSecondPositionAt5D
NextSecondPositionAt47:
    ldx.b battleNamePtr
    cpx.b battleSecondChoice
    beq NextSecondPositionAt52
    inx
    stx.b battleNamePtr
    bra NextSecondPositionAt57
NextSecondPositionAt52:
    ldx.w wBattleKeyList
    stx.b battleNamePtr
NextSecondPositionAt57:
    pla
    dec a
    bne NextSecondPositionLoop16
    bra NextSecondPositionAt66
NextSecondPositionAt5D:
    pla
    ldx.b battleResult
    stx.b battleFirstChoice
    lda.b battleWorkA
    sta.b battleSecondPosition
NextSecondPositionAt66:
    plx
    stx.b $A8
    rts
NextSecondPositionEnd:
.ENDS

; Skip the first cursor and empty bounds while reversing.
.BANK 2 SLOT 0
.ORG $EDB6
.SECTION "PreviousSecondPosition" FORCE
PreviousSecondPosition:
    ldx.b $A8
    phx
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b battleSecondPosition
    jsr.w LocateNavigationByte
    ldx.b battleNamePtr
    stx.b $A8
    lda.b #$06
PreviousSecondPositionLoop16:
    pha
    ldx.b battleNamePtr
    cpx.b $A8
    beq PreviousSecondPositionAt47
    lda [battleNamePtr]
    cmp.b #$FF
    beq PreviousSecondPositionAt47
    cmp.b battleFirstPosition
    beq PreviousSecondPositionAt47
    sta.b battleWorkA
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$164B
    sta.b battleResult
    sep #$20
    ldy.w #$0000
    lda (battleResult),y
    cmp.b #$FF
    bne PreviousSecondPositionAt5D
PreviousSecondPositionAt47:
    ldx.b battleNamePtr
    cpx.w wBattleKeyList
    beq PreviousSecondPositionAt53
    dex
    stx.b battleNamePtr
    bra PreviousSecondPositionAt57
PreviousSecondPositionAt53:
    ldx.b battleSecondChoice
    stx.b battleNamePtr
PreviousSecondPositionAt57:
    pla
    dec a
    bne PreviousSecondPositionLoop16
    bra PreviousSecondPositionAt66
PreviousSecondPositionAt5D:
    pla
    ldx.b battleResult
    stx.b battleFirstChoice
    lda.b battleWorkA
    sta.b battleSecondPosition
PreviousSecondPositionAt66:
    plx
    stx.b $A8
    rts
PreviousSecondPositionEnd:
.ENDS

; Swap only the two placement values and leave their actor records in place.
.BANK 2 SLOT 0
.ORG $EE20
.SECTION "ExchangeBattlePositions" FORCE
ExchangeBattlePositions:
    lda.b #$06
    sta.b battleSound
    jsl.l TryBattleSound
    jsl.l WaitBattleFrame
    lda.b #$00
    xba
    lda.b battleFirstPosition
    sta.b battleWorkA
    jsr.w FindPlacementIndex
    lda.w wBattlePlacement,x
    sta.b battleWorkB
    stx.b battleCommand
    lda.b battleSecondPosition
    sta.b battleWorkA
    jsr.w FindPlacementIndex
    lda.w wBattlePlacement,x
    sta.b battleWorkC
    lda.b battleWorkB
    sta.w wBattlePlacement,x
    ldx.b battleCommand
    lda.b battleWorkC
    sta.w wBattlePlacement,x
    rts
ExchangeBattlePositionsEnd:
.ENDS

; Match the selected position in the first five entries or return index five.
.BANK 2 SLOT 0
.ORG $EE56
.SECTION "FindPlacementIndex" FORCE
FindPlacementIndex:
    ldx.w #$0000
FindPlacementIndexLoop03:
    lda.w wBattlePlacement,x
    cmp.b battleWorkA
    beq FindPlacementIndexAt10
    inx
    cpx.w #$0005
    bne FindPlacementIndexLoop03
FindPlacementIndexAt10:
    rts
FindPlacementIndexEnd:
.ENDS

; Rebuild combat copies, stats, bounds and the placement presentation.
.BANK 2 SLOT 0
.ORG $EE67
.SECTION "RefreshExchangedPositions" FORCE
RefreshExchangedPositions:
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
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    jsr.w DrawCommanderHint
    jsr.w DrawFormationTitle
    jsr.w LabelFormationPositions
    jsl.l QueueBattleTextUpload
    rts
RefreshExchangedPositionsEnd:
.ENDS

; Seek a position in the D7 navigation list.
.BANK 2 SLOT 0
.ORG $EEA3
.SECTION "LocateNavigationByte" FORCE
LocateNavigationByte:
    sta.b battleWorkA
    ldx.w wBattleKeyList
    stx.b battleNamePtr
    lda.b #$D7
    sta.b feTextBank
LocateNavigationByteLoop0B:
    lda [battleNamePtr]
    cmp.b battleWorkA
    beq LocateNavigationByteAt18
    ldx.b battleNamePtr
    inx
    stx.b battleNamePtr
    bra LocateNavigationByteLoop0B
LocateNavigationByteAt18:
    rts
LocateNavigationByteEnd:
.ENDS

; Temporarily use the highlighted formation for the commander page.
.BANK 2 SLOT 0
.ORG $EEBC
.SECTION "PreviewFormationCommands" FORCE
PreviewFormationCommands:
    ldx.b battleSlot
    phx
    lda.b battleFormation
    pha
    lda.b commanderPage
    pha
    lda.b #$E4
    sta.w wFeMarkerY
    sta.w wFeObjectY
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b #$00
    sta.b battleCommandSide
    jsr.w LocateSideCommand
    ldx.b battleSlot
    stx.b battleCommand
    lda.b commanderPage
    cmp.b #$00
    bne PreviewFormationCommandsAt2F
    ldx.w #$1512
    bra PreviewFormationCommandsAt32
PreviewFormationCommandsAt2F:
    ldx.w #$151E
PreviewFormationCommandsAt32:
    stx.b battleSlot
    lda.b #$00
    xba
    lda.b commanderRow
    clc
    adc.b #$01
    tay
    lda (battleSlot),y
    sta.b battleFormation
    lda.b #$00
    sta.b commanderPage
    jsr.w BuildCommanderMoves
    jsr.w DrawCommanderWindow
    jsr.w DrawCommanderHeader
    jsl.l QueueBattleTextUpload
    jsl.l AwaitBattleRelease
    pla
    sta.b commanderPage
    pla
    sta.b battleFormation
    plx
    stx.b battleSlot
    rts
PreviewFormationCommandsEnd:
.ENDS

; Fill six nine-byte records with FF.
.BANK 2 SLOT 0
.ORG $EF1C
.SECTION "ClearPartyBounds" FORCE
ClearPartyBounds:
    lda.b #$FF
    ldx.w #$0000
    ldy.w #$0036
ClearPartyBoundsLoop08:
    sta.w wBattlePartyBounds,x
    inx
    dey
    bne ClearPartyBoundsLoop08
    rts
ClearPartyBoundsEnd:
.ENDS

; Preserve the formation around the help text lookup.
.BANK 2 SLOT 0
.ORG $EF2C
.SECTION "PreviewFormationHelp" FORCE
PreviewFormationHelp:
    lda.b battleFormation
    pha
    lda.w wBattleRequest
    bit.b #$04
    bne PreviewFormationHelpAt47
    lda.b #$04
    sta.b feBoxX
    lda.b #$04
    sta.b feBoxY
    lda.b #$0A
    sta.b feTextWidth
    lda.b #$04
    sta.b feBoxHeight
    jsl.l DrawBattleBox
    lda.b #$00
    xba
    lda.b commanderRow
    clc
    adc.b #$01
    tay
    lda (battleSlot),y
    sta.b battleFormation
    jsr.w LocateFormationHelp
    lda.b battleGrowthFlags
    ora.b #$40
    sta.b battleGrowthFlags
    jsl.l DrawBattleMessage
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    lda.b battleGrowthFlags
    and.b #$BF
    sta.b battleGrowthFlags
    jsr.w DrawFormationTitle
PreviewFormationHelpAt47:
    pla
    sta.b battleFormation
    rts
PreviewFormationHelpEnd:
.ENDS

; Show message 21 for the commander formation.
.BANK 2 SLOT 0
.ORG $EF77
.SECTION "DrawCommanderHint" FORCE
DrawCommanderHint:
    lda.w wBattleFormation
    cmp.b #$00
    bne DrawCommanderHintAt39
    lda.w wBattleRequest
    bit.b #$04
    bne DrawCommanderHintAt39
    lda.b battleNoticeFlags
    ora.b #$80
    sta.b battleNoticeFlags
    lda.b #$04
    sta.b feBoxX
    lda.b #$04
    sta.b feBoxY
    lda.b #$08
    sta.b feTextWidth
    lda.b #$02
    sta.b feBoxHeight
    jsl.l DrawBattleBox
    lda.b #$21
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$6F
    sta.b battleNoticeFlags
DrawCommanderHintAt39:
    rts
DrawCommanderHintEnd:
.ENDS

; In the numbered view step through the bounds and D7 glyph pairs.
.BANK 2 SLOT 0
.ORG $EFB1
.SECTION "LabelFormationPositions" FORCE
LabelFormationPositions:
    lda.w wBattleRequest
    bit.b #$04
    beq LabelFormationPositionsAt35
    ldx.w #$164B
    stx.b battleCommand
    ldx.w #$E630
    stx.b battleAlternate
    lda.b #$D7
    sta.b battleAlternateBank
    lda.b #$00
LabelFormationPositionsLoop17:
    pha
    jsr.w FramePlacementLabel
    jsr.w DrawPlacementPair
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$0009
    sta.b battleCommand
    inc.b battleAlternate
    inc.b battleAlternate
    sep #$20
    pla
    inc a
    cmp.w wPartyCount
    bne LabelFormationPositionsLoop17
LabelFormationPositionsAt35:
    rts
LabelFormationPositionsEnd:
.ENDS

; Position a three-column label beyond the right edge of the rectangle.
.BANK 2 SLOT 0
.ORG $EFE7
.SECTION "FramePlacementLabel" FORCE
FramePlacementLabel:
    ldx.b battleAlternate
    phx
    lda.b battleAlternateBank
    pha
    ldy.w #$0006
    lda (battleCommand),y
    clc
    adc.b #$05
    sta.b feBoxX
    ldy.w #$0003
    lda (battleCommand),y
    inc a
    sta.b feBoxY
    lda.b #$03
    sta.b feTextWidth
    lda.b #$02
    sta.b feBoxHeight
    jsl.l DrawBattleBox
    pla
    sta.b battleAlternateBank
    plx
    stx.b battleAlternate
    rts
FramePlacementLabelEnd:
.ENDS

; Render two glyphs separated by two columns.
.BANK 2 SLOT 0
.ORG $F012
.SECTION "DrawPlacementPair" FORCE
DrawPlacementPair:
    ldx.b battleAlternate
    phx
    lda.b battleAlternateBank
    pha
    ldy.w #$0001
    lda [battleAlternate],y
    pha
    ldy.w #$0000
    lda [battleAlternate],y
    sta.b feGlyphId
    lda.b feTextFlags
    ora.b #$08
    sta.b feTextFlags
    lda.b feTextX
    sta.b feColumn
    lda.b feTextY
    sta.b feRow
    jsl.l DrawBattleFrameTile
    inc.b feColumn
    inc.b feColumn
    pla
    sta.b feGlyphId
    jsl.l DrawBattleFrameTile
    lda.b feTextFlags
    and.b #$F7
    sta.b feTextFlags
    pla
    sta.b battleAlternateBank
    plx
    stx.b battleAlternate
    rts
DrawPlacementPairEnd:
.ENDS

; Use the ordinary display outside the editor. In the extended view
; include the reserve at the final position if present.
.BANK 2 SLOT 0
.ORG $F04F
.SECTION "ShowPlacementResources" FORCE
ShowPlacementResources:
    ldx.b battleActor
    phx
    lda.w wBattleRequest
    bit.b #$0C
    bne ShowPlacementResourcesAt0F
    jsr.w ShowPartyResources
    bra ShowPlacementResourcesAt7C
ShowPlacementResourcesAt0F:
    lda.b #$E4
    sta.w wFeMarkerY
    sta.w wFeObjectY
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    ldx.w #$2280
    stx.b battleActor
    jsr.w LocateBattleFormationBonus
    ldx.b battleNamePtr
    stx.b battleAlternate
    lda.b feTextFlags
    ora.b #$08
    sta.b feTextFlags
    lda.b battlePartySize
ShowPlacementResourcesLoop33:
    pha
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$80
    bne ShowPlacementResourcesAt40
    jsr.w FramePlacementResources
ShowPlacementResourcesAt40:
    rep #$20
    inc.b battleNamePtr
    inc.b battleNamePtr
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne ShowPlacementResourcesLoop33
    lda.b battleFlags
    bit.b #$40
    bne ShowPlacementResourcesAt76
    ldx.b battleSubject
    stx.b battleActor
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$80
    bne ShowPlacementResourcesAt76
    rep #$20
    lda.b battleAlternate
    clc
    adc.w #$000A
    sta.b battleNamePtr
    sep #$20
    jsr.w FramePlacementResources
ShowPlacementResourcesAt76:
    lda.b feTextFlags
    and.b #$F7
    sta.b feTextFlags
ShowPlacementResourcesAt7C:
    jsl.l QueueBattleTextUpload
    plx
    stx.b battleActor
    rts
ShowPlacementResourcesEnd:
.ENDS

; Adjust the horizontal origin for the reserve and draw three fixed symbols.
.BANK 2 SLOT 0
.ORG $F0D3
.SECTION "FramePlacementResources" FORCE
FramePlacementResources:
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    ldy.w #$0001
    lda [battleNamePtr],y
    dec a
    sta.b feBoxX
    ldx.b battleActor
    cpx.w #$2500
    beq FramePlacementResourcesAt1C
    lda.b feBoxX
    sec
    sbc.b #$08
    sta.b feBoxX
FramePlacementResourcesAt1C:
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
    inc.b feRow
    lda.b #$8D
    sta.b feGlyphId
    jsl.l DrawBattleDigit
    dec.b feRow
    lda.b feColumn
    clc
    adc.b #$05
    sta.b feColumn
    lda.b #$9B
    sta.b feGlyphId
    jsl.l DrawBattleDigit
    lda.b battleNoticeFlags
    and.b #$FB
    sta.b battleNoticeFlags
    jsr.w DrawPlacementHpLp
    jsr.w DrawPlacementPoints
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    rts
FramePlacementResourcesEnd:
.ENDS

; Print three HP digits and two LP digits on one line.
.BANK 2 SLOT 0
.ORG $F13E
.SECTION "DrawPlacementHpLp" FORCE
DrawPlacementHpLp:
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
    ldy.w #$0018
    lda (battleActor),y
    and.b #$7F
    sta.b battleRandomLow
    jsr.w SplitBattleByte
    lda.b feTextX
    clc
    adc.b #$05
    sta.b feTextX
    ldx.w #$09D7
    stx.b battleNamePtr
    lda.b #$00
    sta.b feTextBank
    lda.b #$02
    sta.b feDigitCount
    jsl.l DrawBattleDigits
    pla
    sta.b feTextY
    pla
    sta.b feTextX
    rts
DrawPlacementHpLpEnd:
.ENDS

; Print three digits each from actor bytes 59 and 5A.
.BANK 2 SLOT 0
.ORG $F190
.SECTION "DrawPlacementPoints" FORCE
DrawPlacementPoints:
    lda.b feTextX
    pha
    lda.b feTextY
    pha
    inc.b feTextY
    ldy.w #$0059
    lda (battleActor),y
    sta.b battleRandomLow
    jsr.w SplitBattleByte
    ldx.w #$09D6
    stx.b battleNamePtr
    lda.b #$00
    sta.b feTextBank
    inc.b feTextX
    lda.b #$03
    sta.b feDigitCount
    jsl.l DrawBattleDigits
    ldy.w #$005A
    lda (battleActor),y
    sta.b battleRandomLow
    jsr.w SplitBattleByte
    ldx.w #$09D6
    stx.b battleNamePtr
    lda.b #$00
    sta.b feTextBank
    lda.b feTextX
    clc
    adc.b #$04
    sta.b feTextX
    lda.b #$03
    sta.b feDigitCount
    jsl.l DrawBattleDigits
    pla
    sta.b feTextY
    pla
    sta.b feTextX
    rts
DrawPlacementPointsEnd:
.ENDS

; In the numbered view snap a position beyond the active count to the reserve.
.BANK 2 SLOT 0
.ORG $F1DE
.SECTION "NormalizeReserveCursor" FORCE
NormalizeReserveCursor:
    lda.w wBattleRequest
    bit.b #$04
    beq NormalizeReserveCursorAt1A
    lda.b battleFirstPosition
    cmp.b #$05
    beq NormalizeReserveCursorAt1A
    cmp.b battlePartySize
    bcc NormalizeReserveCursorAt1A
    lda.b #$05
    sta.b battleFirstPosition
    ldx.w #$1678
    stx.b battleSlot
NormalizeReserveCursorAt1A:
    rts
NormalizeReserveCursorEnd:
.ENDS
