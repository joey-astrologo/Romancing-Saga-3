; Display the special high-flag message without automatic cleanup.
.BANK 2 SLOT 0
.ORG $CE54
.SECTION "ShowBattleCompletion" FORCE
ShowBattleCompletion:
    ldx.w #$CE71
    stx.b battleData
    lda.b #$C2
    sta.b battleDataBank
    lda.b battleGrowthFlags
    ora.b #$80
    sta.b battleGrowthFlags
    jsr.w ShowPackedBattleMessage
    lda.b battleGrowthFlags
    and.b #$7F
    sta.b battleGrowthFlags
    jsl.l AwaitBattlePress
    rts
ShowBattleCompletionEnd:
.ENDS

; Combine an item label with messages 13 and 29 or 14 and 2A.
; Suppress the normal reward sound in the second case.
.BANK 2 SLOT 0
.ORG $CE72
.SECTION "ShowBattleItemNotice" FORCE
ShowBattleItemNotice:
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    jsr.w LocateBattleItemName
    jsl.l CountBattleGlyphs
    inc a
    sta.b feTextWidth
    lda.b battleEffectFlags
    bit.b #$02
    bne ShowBattleItemNoticeAt22
    lda.b #$13
    pha
    lda.b #$29
    pha
    lda.b #$05
    bra ShowBattleItemNoticeAt2A
ShowBattleItemNoticeAt22:
    lda.b #$14
    pha
    lda.b #$2A
    pha
    lda.b #$09
ShowBattleItemNoticeAt2A:
    cmp.b feTextWidth
    beq ShowBattleItemNoticeAt32
    bcc ShowBattleItemNoticeAt32
    sta.b feTextWidth
ShowBattleItemNoticeAt32:
    lda.b #$04
    sta.b feBoxHeight
    lda.b #$04
    sta.b feBoxX
    lda.b #$04
    sta.b feBoxY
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
    jsl.l CountBattleGlyphs
    asl a
    clc
    adc.b feTextX
    sta.b feTextX
    pla
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b feBoxX
    sta.b feTextX
    inc.b feTextY
    inc.b feTextY
    pla
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    lda.b battleEffectFlags
    bit.b #$02
    bne ShowBattleItemNoticeAt92
    lda.b #$04
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b battleWindowFlags
    ora.b #$04
    sta.b battleWindowFlags
ShowBattleItemNoticeAt92:
    jsl.l QueueBattleTextUpload
    jsl.l AwaitBattlePress
    jsl.l AwaitBattleRelease
    rts
ShowBattleItemNoticeEnd:
.ENDS

; Render the unpacked amount followed by message 17.
.BANK 2 SLOT 0
.ORG $CF11
.SECTION "ShowBattleMoney" FORCE
ShowBattleMoney:
    jsl.l ResetBattleLayer
    lda.b feDigitCount
    clc
    adc.b #$0A
    sta.b feTextWidth
    lda.b #$02
    sta.b feBoxHeight
    lda.b #$04
    sta.b feBoxX
    lda.b #$04
    sta.b feBoxY
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    jsl.l DrawBattleBox
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    jsl.l DrawBattleWideDigits
    lda.b feDigitCount
    asl a
    clc
    adc.b feTextX
    sta.b feTextX
    lda.b #$17
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EE
    sta.b battleNoticeFlags
    lda.b #$04
    sta.b battleSound
    jsl.l TryBattleSound
    jsl.l QueueBattleTextUpload
    jsl.l AwaitBattlePress
    jsl.l AwaitBattleRelease
    lda.b battleWindowFlags
    ora.b #$04
    sta.b battleWindowFlags
    rts
ShowBattleMoneyEnd:
.ENDS

; Use two lines and messages 18 and 19 when credit exceeds capacity.
.BANK 2 SLOT 0
.ORG $CF70
.SECTION "ShowBattleMoneyLimit" FORCE
ShowBattleMoneyLimit:
    jsl.l ResetBattleLayer
    lda.b feDigitCount
    clc
    adc.b #$0B
    sta.b feTextWidth
    lda.b #$04
    sta.b feBoxHeight
    lda.b #$04
    sta.b feBoxX
    lda.b #$04
    sta.b feBoxY
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    jsl.l DrawBattleBox
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    jsl.l DrawBattleWideDigits
    lda.b feDigitCount
    asl a
    clc
    adc.b feTextX
    sta.b feTextX
    lda.b #$18
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b feBoxX
    sta.b feTextX
    inc.b feTextY
    inc.b feTextY
    lda.b #$19
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EE
    sta.b battleNoticeFlags
    jsl.l QueueBattleTextUpload
    jsl.l AwaitBattlePress
    jsl.l AwaitBattleRelease
    lda.b battleWindowFlags
    ora.b #$04
    sta.b battleWindowFlags
    rts
ShowBattleMoneyLimitEnd:
.ENDS

; The side selects either placement or duel index for D7:E630.
.BANK 2 SLOT 0
.ORG $CFDA
.SECTION "ShowDuelSlot" FORCE
ShowDuelSlot:
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    lda.b #$04
    sta.b feBoxX
    lda.b #$01
    sta.b feBoxY
    lda.b #$03
    sta.b feTextWidth
    lda.b #$02
    sta.b feBoxHeight
    jsl.l DrawBattleBox
    lda.b battleCommandSide
    bit.b #$80
    bne ShowDuelSlotAt38
    lda.b feTextWidth
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex16
    clc
    adc.w #$FF28
    tax
    sep #$20
    lda.w wBattlePlacementFilter
    bra ShowDuelSlotAt3E
ShowDuelSlotAt38:
    ldx.w #$0000
    lda.w wBattleDuelIndex
ShowDuelSlotAt3E:
    stx.w wFeScroll
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.w #$E630
    sta.b battleAlternate
    sep #$20
    lda.b #$D7
    sta.b battleAlternateBank
    jsr.w DrawPlacementPair
    lda.b battleCommandSide
    bit.b #$80
    bne ShowDuelSlotAt64
    lda.b #$06
    sta.b battleSound
    jsl.l TryBattleSound
ShowDuelSlotAt64:
    jsl.l ShowBattleHeader
    rts
ShowDuelSlotEnd:
.ENDS

; Draw the first member name and optionally the number of victories.
.BANK 2 SLOT 0
.ORG $D043
.SECTION "ShowDuelResult" FORCE
ShowDuelResult:
    jsl.l ResetBattleLayer
    ldx.w #$2280
    stx.b battleActor
    jsr.w LocateBattleMemberName
    jsl.l CountBattleGlyphs
    clc
    adc.b #$05
    sta.b feTextWidth
    lda.b #$02
    sta.b feBoxHeight
    lda.b #$04
    sta.b feBoxX
    lda.b #$04
    sta.b feBoxY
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
    jsl.l CountBattleGlyphs
    asl a
    clc
    adc.b feBoxX
    sta.b feTextX
    lda.w wBattleDuelWins
    cmp.w wBattleDuelParam
    beq ShowDuelResultAt65
    sta.b battleRandomLow
    lda.b #$01
    sta.b feDigitCount
    jsr.w SplitBattleByte
    ldx.w #$09D8
    stx.b battleNamePtr
    lda.b #$00
    sta.b feTextBank
    jsl.l DrawBattleWideDigits
    inc.b feTextX
    inc.b feTextX
    lda.b #$1A
    bra ShowDuelResultAt67
ShowDuelResultAt65:
    lda.b #$1B
ShowDuelResultAt67:
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EE
    sta.b battleNoticeFlags
    lda.b #$04
    sta.b battleSound
    jsl.l TryBattleSound
    jsl.l QueueBattleTextUpload
    jsl.l AwaitBattlePress
    jsl.l AwaitBattleRelease
    lda.b battleWindowFlags
    ora.b #$04
    sta.b battleWindowFlags
    rts
ShowDuelResultEnd:
.ENDS

; Use a wider window and the alternate second line at ID DC or higher.
.BANK 2 SLOT 0
.ORG $D0D4
.SECTION "ShowMasteryNotice" FORCE
ShowMasteryNotice:
    jsl.l ResetBattleLayer
    lda.b battleActionID
    cmp.b #$DC
    bcs ShowMasteryNoticeAt0E
    lda.b #$07
    bra ShowMasteryNoticeAt10
ShowMasteryNoticeAt0E:
    lda.b #$0A
ShowMasteryNoticeAt10:
    sta.b battleWorkA
    jsr.w LocatePlayerActionName
    jsl.l CountBattleGlyphs
    inc a
    cmp.b battleWorkA
    bcs ShowMasteryNoticeAt20
    lda.b battleWorkA
ShowMasteryNoticeAt20:
    sta.b feTextWidth
    lda.b #$04
    sta.b feBoxHeight
    lda.b #$04
    sta.b feBoxX
    lda.b #$04
    sta.b feBoxY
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
    jsl.l CountBattleGlyphs
    asl a
    clc
    adc.b feTextX
    sta.b feTextX
    lda.b battleActionID
    cmp.b #$DC
    bcs ShowMasteryNoticeAt56
    lda.b #$1D
    bra ShowMasteryNoticeAt58
ShowMasteryNoticeAt56:
    lda.b #$12
ShowMasteryNoticeAt58:
    pha
    lda.b #$2B
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b feBoxX
    sta.b feTextX
    inc.b feTextY
    inc.b feTextY
    pla
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    lda.b #$04
    sta.b battleSound
    jsl.l TryBattleSound
    jsl.l QueueBattleTextUpload
    jsl.l AwaitBattlePress
    jsl.l AwaitBattleRelease
    lda.b battleWindowFlags
    ora.b #$04
    sta.b battleWindowFlags
    rts
ShowMasteryNoticeEnd:
.ENDS

; FF skips. The top pair sets height in two-row increments.
; Code 15 selects its own message. All others add 32 hex.
.BANK 2 SLOT 0
.ORG $D16B
.SECTION "ShowPackedBattleMessage" FORCE
ShowPackedBattleMessage:
    lda [battleData]
    cmp.b #$FF
    bne ShowPackedBattleMessageAt09
    jmp.w ShowPackedBattleMessageAt93
ShowPackedBattleMessageAt09:
    jsl.l ResetBattleMarkers
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    lda.b #$04
    sta.b feBoxX
    sta.b feTextX
    lda.b #$04
    sta.b feBoxY
    sta.b feTextY
    lda.b #$0A
    sta.b feTextWidth
    lda [battleData]
    pha
    and.b #$C0
    jsr.w ShiftBattleRightFive
    sta.b feBoxHeight
    bne ShowPackedBattleMessageAt37
    jsl.l QueueBattleTextUpload
    bra ShowPackedBattleMessageAt5C
ShowPackedBattleMessageAt37:
    lda.w wFeMainScreen
    and.b #$FB
    sta.w wFeMainScreen
    jsl.l DrawBattleBox
    jsl.l SplitBattleWindowFromCommand
    jsl.l QueueBattleTextUpload
    lda.w wFeMainScreen
    ora.b #$04
    sta.w wFeMainScreen
    lda.b #$01
    sta.w wFeScrollSpeed
    jsl.l AnimateBattleSplit
ShowPackedBattleMessageAt5C:
    pla
    and.b #$3F
    cmp.b #$15
    beq ShowPackedBattleMessageAt66
    clc
    adc.b #$32
ShowPackedBattleMessageAt66:
    sta.b battleTextID
    jsr.w LocateBattleMessage
    lda.b feRowFlags
    ora.b #$10
    sta.b feRowFlags
    jsl.l DrawBattleMessage
    lda.b battleNoticeFlags
    and.b #$EF
    sta.b battleNoticeFlags
    lda.b feRowFlags
    and.b #$EF
    sta.b feRowFlags
    jsl.l QueueBattleTextUpload
    jsl.l WaitBattleSecond
    lda.b battleGrowthFlags
    bit.b #$80
    bne ShowPackedBattleMessageAt93
    jsl.l ResetBattleLayer
ShowPackedBattleMessageAt93:
    rts
ShowPackedBattleMessageEnd:
.ENDS
