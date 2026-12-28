; A low is already doubled. Clear the plane and choose a printer.
; Flag 2 refreshes the gauge. Flag 1 skips the plane transfer.
.BANK 4 SLOT 0
.ORG $4728
.SECTION "ShowTradeNotice" FORCE
ShowTradeNotice:
    php
    pha
    jsr.w WaitTradePlane
    pla
    rep #$30
    pha
    lda.w #$00FF
    trb.b tacticUpdate
    lda.w #$03FE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0300
    sta.b tradeTextX
    stz.b tradeTextY
    pla
    and.w #$00FF
    tax
    jsr (TradeNoticeHandlers,x)
    lda.b tacticUpdate
    bit.w #$0002
    beq ShowTradeNoticeAt38
    jsr.w CalculateBidDrive
ShowTradeNoticeAt38:
    lda.b tacticUpdate
    bit.w #$0001
    bne ShowTradeNoticeAt52
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
ShowTradeNoticeAt52:
    plp
    rts
ShowTradeNoticeEnd:
.ENDS

; Format a count below 100 with a special caption for one, then center the firm.
.BANK 4 SLOT 0
.ORG $47A0
.SECTION "ShowTradeRound" FORCE
ShowTradeRound:
    lda.w #$0220
    sta.b tradeTextX
    lda.b tradeIntensity
    and.w #$00FF
    cmp.w #$0001
    beq ShowTradeRoundAt20
    cmp.w #$0064
    bcs ShowTradeRoundAt26
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    lda.w #$003F
    bra ShowTradeRoundAt23
ShowTradeRoundAt20:
    lda.w #$003E
ShowTradeRoundAt23:
    jsr.w DrawTradeCaption
ShowTradeRoundAt26:
    lda.w #$0300
    sta.b tradeTextX
    ldx.w #DrawRoundFirmSlot
    jsr.w CenterTradeText
    rts
ShowTradeRoundEnd:
.ENDS

; Render just the selected firm.
.BANK 4 SLOT 0
.ORG $47D4
.SECTION "DrawRoundFirm" FORCE
DrawRoundFirm:
    lda.w wTradeFirm
    jsr.w DrawTradeFirmName
    rts
DrawRoundFirmEnd:
.ENDS

; Center the fixed notice.
.BANK 4 SLOT 0
.ORG $47DB
.SECTION "ShowTradePause" FORCE
ShowTradePause:
    ldx.w #DrawTradePauseSlot
    jsr.w CenterTradeText
    rts
ShowTradePauseEnd:
.ENDS

; Print caption 40.
.BANK 4 SLOT 0
.ORG $47E4
.SECTION "DrawTradePause" FORCE
DrawTradePause:
    lda.w #$0040
    jsr.w DrawTradeCaption
    rts
DrawTradePauseEnd:
.ENDS

; Select locked or one of four outcome captions by CDCB and result sign.
.BANK 4 SLOT 0
.ORG $47EB
.SECTION "ShowTradeDecision" FORCE
ShowTradeDecision:
    ldx.w #TradeDecisionLockedSlot
    lda.w wTradeLocked
    and.w #$00FF
    bne ShowTradeDecisionAt2F
    lda.w $CDCB
    and.w #$00FF
    bne ShowTradeDecisionAt22
    ldx.w #TradeDecision4DSlot
    lda.b tradeResult
    and.w #$0080
    beq ShowTradeDecisionAt2F
    ldx.w #TradeDecision4ESlot
    bra ShowTradeDecisionAt2F
ShowTradeDecisionAt22:
    ldx.w #TradeDecision50Slot
    lda.b tradeResult
    and.w #$0080
    beq ShowTradeDecisionAt2F
    ldx.w #TradeDecision51Slot
ShowTradeDecisionAt2F:
    jsr.w CenterTradeText
    rts
ShowTradeDecisionEnd:
.ENDS

; Display caption 4D.
.BANK 4 SLOT 0
.ORG $4820
.SECTION "TradeDecision4D" FORCE
TradeDecision4D:
    lda.w #$004D
    jsr.w DrawTradeCaption
    rts
TradeDecision4DEnd:
.ENDS

; Display caption 4E.
.BANK 4 SLOT 0
.ORG $4829
.SECTION "TradeDecision4E" FORCE
TradeDecision4E:
    lda.w #$004E
    jsr.w DrawTradeCaption
    rts
TradeDecision4EEnd:
.ENDS

; Display caption 50.
.BANK 4 SLOT 0
.ORG $4832
.SECTION "TradeDecision50" FORCE
TradeDecision50:
    lda.w #$0050
    jsr.w DrawTradeCaption
    rts
TradeDecision50End:
.ENDS

; Display caption 51.
.BANK 4 SLOT 0
.ORG $483B
.SECTION "TradeDecision51" FORCE
TradeDecision51:
    lda.w #$0051
    jsr.w DrawTradeCaption
    rts
TradeDecision51End:
.ENDS

; Display caption 4F.
.BANK 4 SLOT 0
.ORG $4844
.SECTION "TradeDecisionLocked" FORCE
TradeDecisionLocked:
    lda.w #$004F
    jsr.w DrawTradeCaption
    rts
TradeDecisionLockedEnd:
.ENDS

; Right align and advance second action to 2.
.BANK 4 SLOT 0
.ORG $484B
.SECTION "ShowSecondTradeOffer" FORCE
ShowSecondTradeOffer:
    lda.w #$03F0
    sta.b tradeTextX
    ldx.w #DrawSecondTradeOfferSlot
    jsr.w RightAlignTradeText
    lda.w wTradeActionTwo
    and.w #$FF00
    ora.w #$0002
    sta.w wTradeActionTwo
    rts
ShowSecondTradeOfferEnd:
.ENDS

; Packed offer and caption 45.
.BANK 4 SLOT 0
.ORG $4865
.SECTION "DrawSecondTradeOffer" FORCE
DrawSecondTradeOffer:
    lda.w #$0008
    ldx.w #$AAAA
    jsr.w DrawTradeAmount
    lda.w #$0045
    jsr.w DrawTradeCaption
    rts
DrawSecondTradeOfferEnd:
.ENDS

; Right align the counter amount.
.BANK 4 SLOT 0
.ORG $4875
.SECTION "ShowTradeCounter" FORCE
ShowTradeCounter:
    lda.w #$03F0
    sta.b tradeTextX
    ldx.w #DrawTradeCounterSlot
    jsr.w RightAlignTradeText
    rts
ShowTradeCounterEnd:
.ENDS

; Packed amount and caption 46.
.BANK 4 SLOT 0
.ORG $4883
.SECTION "DrawTradeCounter" FORCE
DrawTradeCounter:
    lda.w #$0008
    ldx.w #$AACA
    jsr.w DrawTradeAmount
    lda.w #$0046
    jsr.w DrawTradeCaption
    rts
DrawTradeCounterEnd:
.ENDS

; Advance second action after the notice.
.BANK 4 SLOT 0
.ORG $4893
.SECTION "ShowSecondTradePass" FORCE
ShowSecondTradePass:
    lda.w #$03F0
    sta.b tradeTextX
    ldx.w #DrawTradePassSlot
    jsr.w RightAlignTradeText
    lda.w wTradeActionTwo
    and.w #$FF00
    ora.w #$0002
    sta.w wTradeActionTwo
    rts
ShowSecondTradePassEnd:
.ENDS

; Print caption 4B.
.BANK 4 SLOT 0
.ORG $48AD
.SECTION "DrawTradePass" FORCE
DrawTradePass:
    lda.w #$004B
    jsr.w DrawTradeCaption
    rts
DrawTradePassEnd:
.ENDS

; Right align the tactic announcement.
.BANK 4 SLOT 0
.ORG $48B4
.SECTION "ShowSecondTradeTactic" FORCE
ShowSecondTradeTactic:
    lda.w #$03F0
    sta.b tradeTextX
    ldx.w #DrawSecondTradeTacticSlot
    jsr.w RightAlignTradeText
    rts
ShowSecondTradeTacticEnd:
.ENDS

; Insert tactic label before caption 47.
.BANK 4 SLOT 0
.ORG $48C2
.SECTION "DrawSecondTradeTactic" FORCE
DrawSecondTradeTactic:
    clc
    lda.w wTradeTacticTwo
    and.w #$00FF
    adc.w #$00BB
    jsr.w DrawTradeCaption
    lda.w #$0047
    jsr.w DrawTradeCaption
    rts
DrawSecondTradeTacticEnd:
.ENDS

; Right align the tactic and send command 18 argument 8.
.BANK 4 SLOT 0
.ORG $48D6
.SECTION "ShowSecondTacticCue" FORCE
ShowSecondTacticCue:
    lda.w #$03F0
    sta.b tradeTextX
    ldx.w #DrawSecondTacticCueSlot
    jsr.w RightAlignTradeText
    lda.w #$0018
    ldx.w #$0008
    ldy.w #$0080
    jsr.w SendTradeCommand
    rts
ShowSecondTacticCueEnd:
.ENDS

; Insert tactic label before caption 4A.
.BANK 4 SLOT 0
.ORG $48F0
.SECTION "DrawSecondTacticCue" FORCE
DrawSecondTacticCue:
    clc
    lda.w wTradeTacticTwo
    and.w #$00FF
    adc.w #$00BB
    jsr.w DrawTradeCaption
    lda.w #$004A
    jsr.w DrawTradeCaption
    rts
DrawSecondTacticCueEnd:
.ENDS

; Read template selector and phrase byte. Prepend the timed follow-up.
.BANK 4 SLOT 0
.ORG $4904
.SECTION "IntroduceSecondTactic" FORCE
IntroduceSecondTactic:
    lda.w #$03F0
    sta.b tradeTextX
    lda.w wTradeTacticTwo
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $EF1ED1,x
    sta.b tacticPhrase
    bne IntroduceSecondTacticAt1C
    lda.b #$01
    tsb.b tacticUpdate
IntroduceSecondTacticAt1C:
    rep #$30
    lda.l $EF1ED0,x
    and.w #$00FF
    tax
    lda.l TradePhraseList,x
    tax
    jsr.w RightAlignTradeText
    lda.w #$143C
    jsr.w PrependTradeNotice
    rts
IntroduceSecondTacticEnd:
.ENDS

; Restart second delay, resolve effect and right align the resulting template.
.BANK 4 SLOT 0
.ORG $4939
.SECTION "ExecuteSecondTactic" FORCE
ExecuteSecondTactic:
    lda.w #$03F0
    sta.b tradeTextX
    lda.w wTradeTacticTwo
    and.w #$00FF
    tay
    asl a
    asl a
    tax
    sep #$30
    sty.b tacticLabel
    lda.w wTradeSideTwo
    sta.w wTradeDelayTwo
    stz.w wTradeActionTwo
    lda.l $EF1ED3,x
    sta.b tacticPhrase
    bne ExecuteSecondTacticAt28
    lda.b #$01
    tsb.b tacticUpdate
ExecuteSecondTacticAt28:
    rep #$30
    lda.l $EF1ED2,x
    and.w #$00FF
    sta.b tacticMessage
    lda.w wTradeTacticTwo
    jsr.w CheckTradeTactic
    bpl ExecuteSecondTacticAt43
    lda.w #$0001
    tsb.b tacticUpdate
    lda.w #$0000
ExecuteSecondTacticAt43:
    tax
    lda.l TradePhraseList,x
    tax
    jsr.w RightAlignTradeText
    rts
ExecuteSecondTacticEnd:
.ENDS

; Print caption and put notice 8 at the head of the queue.
.BANK 4 SLOT 0
.ORG $4986
.SECTION "ShowTradeFollowUp" FORCE
ShowTradeFollowUp:
    lda.w #$03F0
    sta.b tradeTextX
    ldx.w #DrawTradeFollowUpSlot
    jsr.w RightAlignTradeText
    lda.w #$083C
    jsr.w PrependTradeNotice
    rts
ShowTradeFollowUpEnd:
.ENDS

; Print caption 4C.
.BANK 4 SLOT 0
.ORG $499A
.SECTION "DrawTradeFollowUp" FORCE
DrawTradeFollowUp:
    lda.w #$004C
    jsr.w DrawTradeCaption
    rts
DrawTradeFollowUpEnd:
.ENDS

; Print first offer and advance first action to 2.
.BANK 4 SLOT 0
.ORG $49A1
.SECTION "ShowFirstTradeOffer" FORCE
ShowFirstTradeOffer:
    lda.w #$0210
    sta.b tradeTextX
    lda.w #$0008
    ldx.w #$AA4F
    jsr.w DrawTradeAmount
    lda.w #$0045
    jsr.w DrawTradeCaption
    lda.w wTradeActionOne
    and.w #$FF00
    ora.w #$0002
    sta.w wTradeActionOne
    rts
ShowFirstTradeOfferEnd:
.ENDS

; Introduce the first side tactic by name.
.BANK 4 SLOT 0
.ORG $49C2
.SECTION "ShowFirstTradeTactic" FORCE
ShowFirstTradeTactic:
    lda.w #$0210
    sta.b tradeTextX
    clc
    lda.w wTradeTacticOne
    and.w #$00FF
    adc.w #$00BB
    jsr.w DrawTradeCaption
    lda.w #$0047
    jsr.w DrawTradeCaption
    rts
ShowFirstTradeTacticEnd:
.ENDS

; Use EF:1ED0 template and prepend the first side follow-up.
.BANK 4 SLOT 0
.ORG $49DB
.SECTION "IntroduceFirstTactic" FORCE
IntroduceFirstTactic:
    lda.w #$0210
    sta.b tradeTextX
    lda.w wTradeTacticOne
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $EF1ED1,x
    sta.b tacticPhrase
    bne IntroduceFirstTacticAt1C
    lda.b #$01
    tsb.b tacticUpdate
IntroduceFirstTacticAt1C:
    rep #$30
    lda.l $EF1ED0,x
    and.w #$00FF
    tax
    lda.l TradePhraseList,x
    tax
    jsr.w RunTradePrinter
    lda.w #$203C
    jsr.w PrependTradeNotice
    rts
IntroduceFirstTacticEnd:
.ENDS

; Restart the first delay, apply the tactic and adjust label for this side.
.BANK 4 SLOT 0
.ORG $4A10
.SECTION "ExecuteFirstTactic" FORCE
ExecuteFirstTactic:
    lda.w #$0210
    sta.b tradeTextX
    lda.w wTradeTacticOne
    and.w #$00FF
    tay
    asl a
    asl a
    tax
    sep #$30
    sty.b tacticLabel
    lda.w wTradeSideOne
    sta.w wTradeDelayOne
    stz.w wTradeActionOne
    lda.l $EF1ED3,x
    sta.b tacticPhrase
    bne ExecuteFirstTacticAt28
    lda.b #$01
    tsb.b tacticUpdate
ExecuteFirstTacticAt28:
    rep #$30
    lda.l $EF1ED2,x
    and.w #$00FF
    sta.b tacticMessage
    lda.w wTradeTacticOne
    jsr.w CheckTradeTactic
    bpl ExecuteFirstTacticAt43
    lda.w #$0001
    tsb.b tacticUpdate
    lda.w #$0000
ExecuteFirstTacticAt43:
    tax
    sep #$21
    lda.b tacticLabel
    sbc.b #$12
    sta.b tacticLabel
    rep #$30
    lda.l TradePhraseList,x
    tax
    jsr.w RunTradePrinter
    rts
ExecuteFirstTacticEnd:
.ENDS

; Print caption 4B and set first action to 2.
.BANK 4 SLOT 0
.ORG $4A67
.SECTION "ShowFirstTradePass" FORCE
ShowFirstTradePass:
    lda.w #$0210
    sta.b tradeTextX
    lda.w #$004B
    jsr.w DrawTradeCaption
    lda.w wTradeActionOne
    and.w #$FF00
    ora.w #$0002
    sta.w wTradeActionOne
    rts
ShowFirstTradePassEnd:
.ENDS

; Walk seven IDs from EF:1FD0. Mode 6 adds a chance test.
; Check reservation, apply effect, clear bit and queue continuation.
.BANK 4 SLOT 0
.ORG $4A7F
.SECTION "ProcessReservedTactics" FORCE
ProcessReservedTactics:
    lda.w #$0001
    tsb.b tacticUpdate
    lda.b tacticPending
ProcessReservedTacticsLoop07:
    sta.b tacticPending
    tax
    lda.w #$A110
    sta.b tradeReadBits
    lda.l $EF1FD0,x
    and.w #$00FF
    sta.b tacticID
    tay
    asl a
    asl a
    asl a
    sta.b tacticOffset
    tax
    lda.l romTradeTactics+$7,x
    and.w #$0006
    cmp.w #$0006
    bne ProcessReservedTacticsAt42
    lda.l romTradeTactics+$5,x
    and.w #$00FF
    sta.b $00
    jsr.w AdvanceTradeSeed
    clc
    and.w #$007F
    adc.b $00
    bit.w #$0080
    beq ProcessReservedTacticsAt99
ProcessReservedTacticsAt42:
    jsr.w TradeTestBit16
    beq ProcessReservedTacticsAt99
    sep #$30
    lda.b tacticID
    sta.b tacticLabel
    asl a
    asl a
    tax
    lda.l $EF1ED3,x
    sta.b tacticPhrase
    beq ProcessReservedTacticsAt5C
    lda.b #$01
    trb.b tacticUpdate
ProcessReservedTacticsAt5C:
    rep #$30
    lda.l $EF1ED2,x
    and.w #$00FF
    sta.b tacticMessage
    lda.b tacticID
    cmp.w #$0012
    bcs ProcessReservedTacticsAt73
    jsr.w RunReservedSecondTactic
    bra ProcessReservedTacticsAt76
ProcessReservedTacticsAt73:
    jsr.w RunReservedFirstTactic
ProcessReservedTacticsAt76:
    lda.w #$A110
    sta.b tradeWriteBits
    ldx.b tacticPending
    lda.l $EF1FD0,x
    and.w #$00FF
    tay
    jsr.w TradeClearBit16
    lda.b tacticPending
    inc a
    cmp.w #$0007
    beq ProcessReservedTacticsAtA4
    sta.b tacticPending
    lda.w #$223C
    jsr.w PrependTradeNotice
    rts
ProcessReservedTacticsAt99:
    lda.b tacticPending
    inc a
    cmp.w #$0007
    beq ProcessReservedTacticsAtA4
    brl ProcessReservedTacticsLoop07
ProcessReservedTacticsAtA4:
    rts
ProcessReservedTacticsEnd:
.ENDS

; Apply and right align. A negative result suppresses the notice.
.BANK 4 SLOT 0
.ORG $4B24
.SECTION "RunReservedSecondTactic" FORCE
RunReservedSecondTactic:
    lda.w #$03F0
    sta.b tradeTextX
    ldx.b tacticOffset
    lda.l romTradeTactics+$3,x
    jsr.w RunTacticEffect
    bpl RunReservedSecondTacticAt18
    lda.w #$0001
    tsb.b tacticUpdate
    lda.w #$0000
RunReservedSecondTacticAt18:
    tax
    lda.l TradePhraseList,x
    tax
    jsr.w RightAlignTradeText
    rts
RunReservedSecondTacticEnd:
.ENDS

; Apply and render directly with adjusted label index.
.BANK 4 SLOT 0
.ORG $4B46
.SECTION "RunReservedFirstTactic" FORCE
RunReservedFirstTactic:
    lda.w #$0210
    sta.b tradeTextX
    ldx.b tacticOffset
    lda.l romTradeTactics+$3,x
    jsr.w RunTacticEffect
    bpl RunReservedFirstTacticAt18
    lda.w #$0001
    tsb.b tacticUpdate
    lda.w #$0000
RunReservedFirstTacticAt18:
    tax
    sep #$21
    lda.b tacticLabel
    sbc.b #$12
    sta.b tacticLabel
    rep #$30
    lda.l TradePhraseList,x
    tax
    jsr.w RunTradePrinter
    rts
RunReservedFirstTacticEnd:
.ENDS
