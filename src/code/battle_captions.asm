; Handle learned actions and enemy names before deciding on the final window.
.BANK 2 SLOT 0
.ORG $C860
.SECTION "ShowActionCaption" FORCE
ShowActionCaption:
    lda.b feTextFlags
    and.b #$7F
    sta.b feTextFlags
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    lda.b battleActionBits
    bit.b #$10
    bne ShowActionCaptionAt43
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$FF
    beq ShowActionCaptionAt43
    ldy.w #$0006
    lda (battleCommand),y
    cmp.b #$80
    bne ShowActionCaptionAt27
    jsr.w ShowSparkCue
ShowActionCaptionAt27:
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    jsr.w LabelEnemyParticipants
    jsr.w ChooseCommandCaption
    lda.b feTextFlags
    bit.b #$80
    beq ShowActionCaptionAt43
    and.b #$7F
    sta.b feTextFlags
    jsl.l ShowBattleHeader
ShowActionCaptionAt43:
    rts
ShowActionCaptionEnd:
.ENDS

; Send cue nine for up to five participants, or only the first for a counter.
.BANK 2 SLOT 0
.ORG $C8A4
.SECTION "ShowSparkCue" FORCE
ShowSparkCue:
    jsl.l SaveBattlePacket
    stz.w wBattlePacketResults
    stz.w wBattlePacketCount
    ldx.w #$0000
    ldy.w #$0000
ShowSparkCueLoop10:
    lda (battleCommand),y
    sta.w wBattlePacketActor,x
    cmp.b #$FF
    beq ShowSparkCueAt21
    lda.b #$09
    sta.w wBattlePacketEffect,x
    inc.w wBattlePacketCount
ShowSparkCueAt21:
    inx
    cpx.w #$0001
    bne ShowSparkCueAt2D
    lda.b battleEffectFlags
    bit.b #$80
    bne ShowSparkCueAt33
ShowSparkCueAt2D:
    iny
    cpy.w #$0005
    bne ShowSparkCueLoop10
ShowSparkCueAt33:
    lda.b #$08
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l ResetBattleMarkers
    jsl.l RestoreBattlePacket
    rts
ShowSparkCueEnd:
.ENDS

; Select active hostile and guest rectangles including mode-specific copies.
.BANK 2 SLOT 0
.ORG $C8E9
.SECTION "LabelEnemyParticipants" FORCE
LabelEnemyParticipants:
    ldx.b battleSlot
    phx
    ldx.b battleActor
    phx
    lda.b battleActionBits
    bit.b #$01
    bne LabelEnemyParticipantsAt7F
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne LabelEnemyParticipantsAt1A
    cmp.w wBattleGuestSlot
    bne LabelEnemyParticipantsAt7F
LabelEnemyParticipantsAt1A:
    ldx.w #$FC48
    stx.w wFePaletteOffset
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    ldy.w #$0000
LabelEnemyParticipantsLoop2D:
    phy
    lda (battleCommand),y
    cmp.b #$FF
    beq LabelEnemyParticipantsAt72
    sta.b battleCommandSide
    sta.b battleBoundSlot
    jsr.w LocateBattleActor
    lda.b battleCommandSide
    cmp.w wBattleGuestSlot
    beq LabelEnemyParticipantsAt4C
    bit.b #$80
    beq LabelEnemyParticipantsAt72
    and.b #$7F
    cmp.b battleEnemyCount
    bcs LabelEnemyParticipantsAt72
LabelEnemyParticipantsAt4C:
    lda.w wBattleMode
    cmp.b #$0A
    bne LabelEnemyParticipantsAt58
    ldx.w #$16C9
    bra LabelEnemyParticipantsAt6D
LabelEnemyParticipantsAt58:
    cmp.b #$0C
    bne LabelEnemyParticipantsAt68
    lda.b battleBoundSlot
    cmp.w wBattleGuestSlot
    beq LabelEnemyParticipantsAt68
    ldx.w #$1681
    bra LabelEnemyParticipantsAt6D
LabelEnemyParticipantsAt68:
    jsr.w LocateActorWork
    ldx.b battleBoundPtr
LabelEnemyParticipantsAt6D:
    stx.b battleSlot
    jsr.w CenterEnemyLabel
LabelEnemyParticipantsAt72:
    ply
    iny
    cpy.w #$0005
    bne LabelEnemyParticipantsLoop2D
    lda.b feTextFlags
    ora.b #$80
    sta.b feTextFlags
LabelEnemyParticipantsAt7F:
    plx
    stx.b battleActor
    plx
    stx.b battleSlot
    rts
LabelEnemyParticipantsEnd:
.ENDS

; Center over the bounds with a left limit of two and a row ceiling of 25.
.BANK 2 SLOT 0
.ORG $C96F
.SECTION "CenterEnemyLabel" FORCE
CenterEnemyLabel:
    jsr.w LocateBattleEnemyName
    jsl.l CountBattleGlyphs
    inc a
    sta.b feTextWidth
    jsl.l ComputeBattleBoxWidth
    lda.b feBoxWidth
    sta.b battleWorkA
    ldy.w #$0004
    lda (battleSlot),y
    sta.b battleWorkB
    ldy.w #$0007
    lda (battleSlot),y
    cmp.b battleWorkA
    bcc CenterEnemyLabelAt2D
    beq CenterEnemyLabelAt2D
    sec
    sbc.b battleWorkA
    lsr a
    clc
    adc.b battleWorkB
    bra CenterEnemyLabelAt40
CenterEnemyLabelAt2D:
    sta.b battleWorkC
    lda.b battleWorkA
    sec
    sbc.b battleWorkC
    lsr a
    sta.b battleWorkC
    lda.b battleWorkB
    cmp.b battleWorkC
    bcc CenterEnemyLabelAt44
    sec
    sbc.b battleWorkC
CenterEnemyLabelAt40:
    cmp.b #$02
    bcs CenterEnemyLabelAt46
CenterEnemyLabelAt44:
    lda.b #$02
CenterEnemyLabelAt46:
    sta.b feBoxX
    jsl.l AlignBattleBoxOrigin
    ldy.w #$0005
    lda (battleSlot),y
    cmp.b #$19
    bcc CenterEnemyLabelAt57
    lda.b #$19
CenterEnemyLabelAt57:
    sta.b feBoxY
    lda.b #$02
    sta.b feBoxHeight
    lda.b battleNoticeFlags
    ora.b #$40
    sta.b battleNoticeFlags
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    jsl.l DrawBattleNotice
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    jsl.l DrawBattleString
    rts
CenterEnemyLabelEnd:
.ENDS

; Test the special encounter scene, then filter ordinary names by ID and side.
.BANK 2 SLOT 0
.ORG $C9E7
.SECTION "ChooseCommandCaption" FORCE
ChooseCommandCaption:
    jsr.w PlaySpecialEncounterScene
    beq ChooseCommandCaptionAt3C
    jsr.w ShowSpecialOrderName
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    bcs ChooseCommandCaptionAt39
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne ChooseCommandCaptionAt2C
    cmp.w wBattleGuestSlot
    beq ChooseCommandCaptionAt2C
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$08
    beq ChooseCommandCaptionAt39
    lda.b #$0A
    bra ChooseCommandCaptionAt2E
ChooseCommandCaptionAt2C:
    lda.b #$0D
ChooseCommandCaptionAt2E:
    sta.b battleWorkA
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b battleWorkA
    bcc ChooseCommandCaptionAt3C
ChooseCommandCaptionAt39:
    jsr.w DrawCommandCaption
ChooseCommandCaptionAt3C:
    rts
ChooseCommandCaptionEnd:
.ENDS

; Show the first animation, replace the action with 93, display messages
; 36 and 37, then finish with animation 0A and increment 1435.
.BANK 2 SLOT 0
.ORG $CA24
.SECTION "PlaySpecialEncounterScene" FORCE
PlaySpecialEncounterScene:
    jsr.w CanPlaySpecialScene
    beq PlaySpecialEncounterSceneAt08
    jmp.w PlaySpecialEncounterSceneAtA2
PlaySpecialEncounterSceneAt08:
    jsl.l SaveBattlePacket
    lda.b #$09
    sta.w wBattleAnimation
    lda.b #$11
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    ldx.w #$FC20
    stx.w wFePaletteOffset
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    ldx.w #$CAC7
    stx.b battleData
    lda.b #$C2
    sta.b battleDataBank
    jsr.w ShowPackedBattleMessage
    ldy.w #$0008
    lda.b #$93
    sta (battleCommand),y
    jsr.w LocateBattleAction
    lda.b #$36
    sta.b battleTextID
PlaySpecialEncounterSceneLoop44:
    jsr.w LocateBattleMessage
    jsl.l CountBattleGlyphs
    inc a
    sta.b feTextWidth
    lda.b #$02
    sta.b feBoxHeight
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    jsr.w FrameSpokenAction
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    jsl.l DrawBattleString
    jsl.l QueueBattleTextUpload
    jsl.l WaitBattleSecond
    jsl.l ResetBattleLayer
    lda.b battleTextID
    cmp.b #$37
    beq PlaySpecialEncounterSceneAt7B
    inc.b battleTextID
    bra PlaySpecialEncounterSceneLoop44
PlaySpecialEncounterSceneAt7B:
    lda.b battleNoticeFlags
    and.b #$EE
    sta.b battleNoticeFlags
    lda.b #$0A
    sta.w wBattleAnimation
    lda.b #$11
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l RestoreBattlePacket
    ldx.w #$FC20
    stx.w wFePaletteOffset
    jsl.l LoadBattlePanelColors
    inc.w wBattleSceneCount
    lda.b #$00
PlaySpecialEncounterSceneAtA2:
    rts
PlaySpecialEncounterSceneEnd:
.ENDS

; Require encounter bit 0200, enemy zero ID 12B and party member 0F.
.BANK 2 SLOT 0
.ORG $CAC8
.SECTION "CanPlaySpecialScene" FORCE
CanPlaySpecialScene:
    rep #$20
    lda.w $0903
    bit.w #$0200
    sep #$20
    beq CanPlaySpecialSceneAt41
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$80
    bne CanPlaySpecialSceneAt41
    rep #$20
    ldy.w #$0000
    lda (battleTarget),y
    and.w #$1FFF
    cmp.w #$012B
    sep #$20
    bne CanPlaySpecialSceneAt41
    jsr.w IsSideCommand
    beq CanPlaySpecialSceneAt41
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne CanPlaySpecialSceneAt41
    ldy.w #$0000
    lda (battleActor),y
    cmp.b #$0F
    bne CanPlaySpecialSceneAt41
    lda.b #$00
    bra CanPlaySpecialSceneAt43
CanPlaySpecialSceneAt41:
    lda.b #$FF
CanPlaySpecialSceneAt43:
    rts
CanPlaySpecialSceneEnd:
.ENDS

; Display side command 2B for actor zero on the special order path.
.BANK 2 SLOT 0
.ORG $CB0C
.SECTION "ShowSpecialOrderName" FORCE
ShowSpecialOrderName:
    lda.w wBattleFormation
    cmp.b #$00
    bne ShowSpecialOrderNameAt26
    lda.b battleModeBits
    bit.b #$40
    beq ShowSpecialOrderNameAt26
    ldy.w #$0000
    lda (battleCommand),y
    cmp.b #$00
    bne ShowSpecialOrderNameAt26
    lda.b #$2B
    sta.b battleActionID
    jsr.w LocateSideCommandName
    jsr.w DrawFixedBattleLabel
    lda.b feTextFlags
    ora.b #$80
    sta.b feTextFlags
ShowSpecialOrderNameAt26:
    rts
ShowSpecialOrderNameEnd:
.ENDS

; Select message 23 or 24 according to the strategy two roll.
.BANK 2 SLOT 0
.ORG $CB33
.SECTION "ShowStrategyRoll" FORCE
ShowStrategyRoll:
    lda.w wBattleFormation
    cmp.b #$00
    bne ShowStrategyRollAt45
    lda.b battleStrategy
    cmp.b #$02
    bne ShowStrategyRollAt45
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    lda.b feTextFlags
    bit.b #$40
    beq ShowStrategyRollAt27
    lda.b #$04
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b #$23
    bra ShowStrategyRollAt29
ShowStrategyRollAt27:
    lda.b #$24
ShowStrategyRollAt29:
    sta.b battleTextID
    jsr.w LocateBattleMessage
    ldy.w #$0000
    lda (battleCommand),y
    pha
    lda.b #$00
    sta (battleCommand),y
    jsr.w DrawFixedBattleLabel
    jsl.l ShowBattleHeader
    pla
    ldy.w #$0000
    sta (battleCommand),y
ShowStrategyRollAt45:
    rts
ShowStrategyRollEnd:
.ENDS

; Items, guests, reactions and combinations use distinct label paths.
.BANK 2 SLOT 0
.ORG $CB79
.SECTION "DrawCommandCaption" FORCE
DrawCommandCaption:
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne DrawCommandCaptionAt79
    ldy.w #$0000
    lda (battleCommand),y
    cmp.w wBattleGuestSlot
    bne DrawCommandCaptionAt2E
    lda.w wBattleMode
    cmp.b #$0C
    beq DrawCommandCaptionAt79
    lda.w wBattleMode
    cmp.b #$0B
    bne DrawCommandCaptionAt2E
    lda.w $2285
    bit.b #$FE
    bne DrawCommandCaptionAt79
DrawCommandCaptionAt2E:
    ldy.w #$0006
    lda (battleCommand),y
    cmp.b #$80
    beq DrawCommandCaptionAt79
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$03
    bcs DrawCommandCaptionAt79
    cmp.b #$02
    bne DrawCommandCaptionAt53
    ldy.w #$000A
    lda (battleCommand),y
    sta.b battleItemId
    jsr.w LocateBattleItemName
    jsr.w DrawFixedBattleLabel
    bra DrawCommandCaptionAt7C
DrawCommandCaptionAt53:
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$0D
    bcc DrawCommandCaptionAt79
    cmp.b #$91
    beq DrawCommandCaptionAt79
    lda.b battleActionBits
    bit.b #$01
    bne DrawCommandCaptionAt79
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    bit.w #$0002
    sep #$20
    bne DrawCommandCaptionAt79
    jsr.w DrawSpokenAction
    bra DrawCommandCaptionAt7C
DrawCommandCaptionAt79:
    jsr.w DrawFixedAction
DrawCommandCaptionAt7C:
    lda.b feTextFlags
    ora.b #$80
    sta.b feTextFlags
    rts
DrawCommandCaptionEnd:
.ENDS

; Render the action above the actor and append message 28.
.BANK 2 SLOT 0
.ORG $CBFC
.SECTION "DrawSpokenAction" FORCE
DrawSpokenAction:
    jsr.w LocateBattleCommandName
    jsl.l CountBattleGlyphs
    inc a
    inc a
    sta.b feTextWidth
    lda.b #$02
    sta.b feBoxHeight
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    jsr.w FrameSpokenAction
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    jsl.l DrawBattleString
    lda.b #$28
    sta.b battleTextID
    jsr.w LocateBattleMessage
    lda.b feTextWidth
    dec a
    dec a
    asl a
    sta.b battleWorkA
    lda.b feTextX
    clc
    adc.b battleWorkA
    sta.b feTextX
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EE
    sta.b battleNoticeFlags
    rts
DrawSpokenActionEnd:
.ENDS

; Resolve the command label first.
.BANK 2 SLOT 0
.ORG $CC3E
.SECTION "DrawFixedAction" FORCE
DrawFixedAction:
    jsr.w LocateBattleCommandName
DrawFixedActionEnd:
.ENDS

; Draw a two-row window and adjust layer three scroll according to side.
.BANK 2 SLOT 0
.ORG $CC41
.SECTION "DrawFixedBattleLabel" FORCE
DrawFixedBattleLabel:
    jsl.l CountBattleGlyphs
    sta.b feTextWidth
    ldx.w #$FC20
    stx.w wFePaletteOffset
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    lda.b #$19
    sta.w wFeLayerThreeMap
    lda.b #$04
    sta.b feBoxX
    lda.b #$01
    sta.b feBoxY
    lda.b #$02
    sta.b feBoxHeight
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    jsl.l DrawBattleBox
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    jsl.l DrawBattleString
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne DrawFixedBattleLabelAt57
    lda.b feTextWidth
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex16
    clc
    adc.w #$FF28
    tax
    sep #$20
    bra DrawFixedBattleLabelAt5A
DrawFixedBattleLabelAt57:
    ldx.w #$0000
DrawFixedBattleLabelAt5A:
    stx.w wFeScroll
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    rts
DrawFixedBattleLabelEnd:
.ENDS

; Display a message at four, four and wait for a press and release.
.BANK 2 SLOT 0
.ORG $CCA5
.SECTION "WaitBattleMessage" FORCE
WaitBattleMessage:
    jsr.w LocateBattleMessage
    jsl.l CountBattleGlyphs
    sta.b feTextWidth
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    lda.b #$04
    sta.b feBoxX
    lda.b #$04
    sta.b feBoxY
    lda.b #$02
    sta.b feBoxHeight
    jsl.l DrawBattleBox
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    jsl.l QueueBattleTextUpload
    jsl.l AwaitBattlePress
    jsl.l AwaitBattleRelease
    rts
WaitBattleMessageEnd:
.ENDS

; Position the speech window and draw its pointer.
.BANK 2 SLOT 0
.ORG $CCE9
.SECTION "FrameSpokenAction" FORCE
FrameSpokenAction:
    jsl.l ClearBattlePixels
    lda.b battleNoticeFlags
    ora.b #$01
    sta.b battleNoticeFlags
    ldx.w #$FC40
    stx.w wFePaletteOffset
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    jsr.w PositionSpokenAction
    jsl.l DrawBattleNotice
    jsl.l DrawCommandPointer
    rts
FrameSpokenActionEnd:
.ENDS

; Resolve the actor bounds. Offset the left edge for the narrow box
; and the special rightmost twelve-column case.
.BANK 2 SLOT 0
.ORG $CD0F
.SECTION "PositionSpokenAction" FORCE
PositionSpokenAction:
    ldx.b battleResult
    phx
    lda.w wBattleMode
    cmp.b #$0B
    bne PositionSpokenActionAt0E
    lda.b #$00
    bra PositionSpokenActionAt13
PositionSpokenActionAt0E:
    ldy.w #$0000
    lda (battleCommand),y
PositionSpokenActionAt13:
    sta.b battleBoundSlot
    jsr.w LocateActorWork
    ldx.b battleBoundPtr
    stx.b battleResult
    jsl.l ComputeBattleBoxWidth
    ldy.w #$0004
    lda (battleResult),y
    sta.b feBoxX
    jsl.l AlignBattleBoxOrigin
    lda.b feTextWidth
    dec a
    dec a
    sta.b battleWorkA
    lda.b feBoxX
    sec
    sbc.b battleWorkA
    cmp.b #$17
    bcc PositionSpokenActionAt40
    sec
    sbc.b #$17
    clc
    adc.b feBoxX
PositionSpokenActionAt40:
    sta.b feBoxX
    ldy.w #$0004
    lda (battleResult),y
    cmp.b #$1C
    bne PositionSpokenActionAt55
    lda.b feTextWidth
    cmp.b #$0C
    bne PositionSpokenActionAt55
    dec.b feBoxX
    bra PositionSpokenActionAt5D
PositionSpokenActionAt55:
    lda.b feBoxWidth
    cmp.b #$07
    bcs PositionSpokenActionAt5D
    inc.b feBoxX
PositionSpokenActionAt5D:
    ldy.w #$0003
    lda (battleResult),y
    sec
    sbc.b feBoxHeight
    sta.b feBoxY
    plx
    stx.b battleResult
    rts
PositionSpokenActionEnd:
.ENDS
