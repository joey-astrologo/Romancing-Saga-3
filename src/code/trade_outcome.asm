; Test 32 four-byte records. Recalculate before the last one.
; Dispatch eligible entries by their second byte.
.BANK 4 SLOT 0
.ORG $2209
.SECTION "ProcessTradePeriodEvents" FORCE
ProcessTradePeriodEvents:
    rep #$30
    lda.w #$0000
NextTradePeriodRecord:
    sta.b $08
    cmp.w #$001F
    bne CheckTradePeriodRecord
    pha
    jsr.w ListQualifiedFirms
    pla
CheckTradePeriodRecord:
    asl a
    asl a
    tax
    lda.l $EF0900,x
    jsr.w EvaluateTradeCondition
    beq AdvanceTradePeriodRecord
    lda.b $08
    asl a
    asl a
    tax
    lda.l $EF0901,x
    and.w #$00FF
    asl a
    tax
    jsr (TradePeriodHandlers,x)
AdvanceTradePeriodRecord:
    lda.b $08
    inc a
    cmp.w #$0020
    bne NextTradePeriodRecord
    jsr.w ListTradeParticipants
    sep #$30
    rts
ProcessTradePeriodEventsEnd:
.ENDS

; Mark current notices and participants in the CD80 bitmap
; pair before advancing the period.
.BANK 4 SLOT 0
.ORG $224B
.SECTION "SnapshotTradeNotices" FORCE
SnapshotTradeNotices:
    rep #$30
    stz.w wTradePriorNotices
    lda.w #$003E
    ldx.w #$CD80
    ldy.w #$CD81
    mvn $7E,$7E
    lda.w #$CD80
    sta.b tradeWriteBits
    ldx.w #$0000
ScanPriorNotice:
    phx
    lda.l $EF0980,x
    jsr.w EvaluateTradeCondition
    beq NextPriorNotice
    ply
    phy
    jsr.w TradeSetBit16
NextPriorNotice:
    plx
    inx
    cpx.w #$0080
    bne ScanPriorNotice
    lda.w #$CDA0
    sta.b tradeWriteBits
    sep #$30
    ldx.w wTradeParticipants
    beq EndPriorNotices
RecordPriorMember:
    dex
    phx
    lda.w wTradeParticipantIDs,x
    tay
    jsr.w TradeSetBit8
    plx
    bne RecordPriorMember
EndPriorNotices:
    rts
SnapshotTradeNoticesEnd:
.ENDS

; Scan 128 eligibility predicates, skipping prior notices.
; Display new messages before disabling interrupts and DMA.
.BANK 4 SLOT 0
.ORG $2293
.SECTION "ShowNewTradeNotices" FORCE
ShowNewTradeNotices:
    rep #$30
    lda.w #$0002
    sta.b $C9
    stz.b tradeTextY
    ldy.w #$0000
ScanNewNotice:
    phy
    lda.w #$CD80
    sta.b tradeReadBits
    jsr.w TradeTestBit16
    bne NextTradeNotice
    plx
    phx
    lda.l $EF0980,x
    jsr.w EvaluateTradeCondition
    beq NextTradeNotice
    lda.w #$03FE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    lda.w #$0200
    sta.b tradeTextX
    plx
    phx
    clc
    lda.l $EF0A00,x
    and.w #$00FF
    adc.w #$0145
    jsr.w DrawTradeCaption
    lda.w #$0400
    sta.b $D0
    lda.w #$0800
    sta.b $D2
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w WaitTradePlane
    jsr.w TradeCue1804
    lda.w #$0080
    jsr.w WaitTradeButtons
NextTradeNotice:
    ply
    iny
    cpy.w #$0080
    bne ScanNewNotice
    sep #$30
    jsr.w FadeTradeOut
    lda.b #$00
    sta.l NMITIMEN
    sta.l MDMAEN
    sta.l HDMAEN
    rts
ShowNewTradeNoticesEnd:
.ENDS

; Latch outcome and clear flagged firms from the 256-bit map.
.BANK 4 SLOT 0
.ORG $74A0
.SECTION "SettleTradeBid" FORCE
SettleTradeBid:
    ldx.b #$50
    lda.b tradeResult
    sta.w wTradeResult
    bpl PlayTradeResult
    ldx.b #$49
PlayTradeResult:
    lda.b #$10
    jsr.w SendTradeCommand
    lda.b #$06
    jsr.w ShowTradeNotice
    rep #$30
    lda.w #wTradeHoldings
    sta.b tradeWriteBits
    sep #$30
    ldy.b #$00
CheckFirmRemoval:
    lda.w wTradeFirmFlags,y
    bpl NextFirmRemoval
    phy
    jsr.w TradeClearBit8
    ply
NextFirmRemoval:
    iny
    bne CheckFirmRemoval
SettleTradeBidEnd:
.ENDS

; Copy two ED rows into the result panel and test bit 7.
.BANK 4 SLOT 0
.ORG $74CD
.SECTION "PrepareTradeResult" FORCE
PrepareTradeResult:
    rep #$30
    lda.w #$5CC0
    sta.w $1824
    lda.w #$FFFF
    sta.w $1A02
    jsr.w WaitTradeTransfer
    ldx.w #$5A01
    ldy.w #$620A
CopyResultRow:
    lda.w #$002B
    mvn $ED,$7E
    clc
    tya
    adc.w #$0014
    tay
    cpx.w #$5B09
    bne CopyResultRow
    lda.w #$6000
    sta.b tradeSource
    lda.w #$6800
    sta.b tradeDestination
    lda.w #$1000
    sta.b tradeLength
    jsr.w WaitTradePlane
    lda.w #$0FFE
    ldx.w #$2000
    ldy.w #$2001
    mvn $7E,$7E
    lda.w #$2000
    sta.b $CC
    lda.w #$3000
    sta.b $CE
    lda.w #$0000
    sta.b $C7
    lda.w #$0002
    sta.b $C9
    lda.w #$0002
    sta.b $C3
    lda.b tradeResult
    bit.w #$0080
    beq SettleWonBid
PrepareTradeResultEnd:
.ENDS

; Replace unsigned cash from AAC2. Accumulate packed decimal
; cost, clear decimal mode and subtract with carry cleared.
.BANK 4 SLOT 0
.ORG $7533
.SECTION "SettleLostBid" FORCE
SettleLostBid:
    lda.w #$0080
    jsr.w WaitTradeButtons
    lda.w wTradeCashHigh
    bmi AddLostBidTotal
    ldx.w #$AAC2
    ldy.w #$0004
    jsr.w ParseTradeAmount
    lda.b $00
    sta.w wTradeCash
    lda.b $02
    sta.w wTradeCashMiddle
    lda.b $04
    sta.w wTradeCashHigh
AddLostBidTotal:
    sed
    clc
    lda.w $AA5F
    adc.w $0B14
    sta.w $0B14
    lda.w $AA61
    adc.w $0B16
    sta.w $0B16
    lda.w $AA63
    adc.w $0B18
    sta.w $0B18
    lda.w $AA65
    adc.w $0B1A
    sta.w $0B1A
    cld
    sep #$31
    lda.w wTradeRating
    sbc.b #$02
    bcs StoreLossRating
    lda.b #$00
StoreLossRating:
    sta.w wTradeRating
    bra NormalizeTradeRating
SettleLostBidEnd:
.ENDS

; Replace unsigned cash from AABA. Accumulate the other
; packed decimal total, acquire the firm, saturate rating.
.BANK 4 SLOT 0
.ORG $758D
.SECTION "SettleWonBid" FORCE
SettleWonBid:
    lda.w wTradeCashHigh
    bmi AddWonBidTotal
    ldx.w #$AABA
    ldy.w #$0004
    jsr.w ParseTradeAmount
    lda.b $00
    sta.w wTradeCash
    lda.b $02
    sta.w wTradeCashMiddle
    lda.b $04
    sta.w wTradeCashHigh
AddWonBidTotal:
    sed
    clc
    lda.w $AA67
    adc.w $0B14
    sta.w $0B14
    lda.w $AA69
    adc.w $0B16
    sta.w $0B16
    lda.w $AA6B
    adc.w $0B18
    sta.w $0B18
    lda.w $AA6D
    adc.w $0B1A
    sta.w $0B1A
    cld
    jsr.w AcquireTargetFirm
    sep #$30
    clc
    lda.w wTradeRating
    adc.b #$02
    bcc StoreWinRating
    lda.b #$FF
StoreWinRating:
    sta.w wTradeRating
SettleWonBidEnd:
.ENDS

; Move one point toward 40 after either result.
.BANK 4 SLOT 0
.ORG $75E3
.SECTION "NormalizeTradeRating" FORCE
NormalizeTradeRating:
    lda.w wTradeRating
    cmp.b #$40
    beq AdjustTradeDebt
    bcc IncreaseLowRating
    dec.w wTradeRating
    bra AdjustTradeDebt
IncreaseLowRating:
    inc.w wTradeRating
NormalizeTradeRatingEnd:
.ENDS

; Negative balance uses a three-word addition.
.BANK 4 SLOT 0
.ORG $75F4
.SECTION "AdjustTradeDebt" FORCE
AdjustTradeDebt:
    stz.b $B6
    rep #$30
    lda.w wTradeCashHigh
    bpl RefreshAfterBid
    ldx.w #$AABA
    ldy.w #$0004
    jsr.w ParseTradeAmount
    clc
    lda.b $00
    adc.w wTradeCash
    sta.w wTradeCash
    lda.b $02
    adc.w wTradeCashMiddle
    sta.w wTradeCashMiddle
    lda.b $04
    adc.w wTradeCashHigh
    sta.w wTradeCashHigh
AdjustTradeDebtEnd:
.ENDS

; Unlock any resulting notices and rebuild the ownership list.
.BANK 4 SLOT 0
.ORG $761F
.SECTION "RefreshAfterBid" FORCE
RefreshAfterBid:
    jsr.w UpdateTradeUnlocks
    sep #$30
    jsr.w RebuildTradeHoldings
    jsr.w UpdateRivalRecord
    rts
RefreshAfterBidEnd:
.ENDS

; Set the selected bit. Only owners below 15 are tested
; against the EF2900 leading company records.
.BANK 4 SLOT 0
.ORG $762B
.SECTION "AcquireTargetFirm" FORCE
AcquireTargetFirm:
    lda.w #wTradeHoldings
    sta.b tradeWriteBits
    lda.w wTradeFirm
    and.w #$00FF
    pha
    tay
    jsr.w TradeSetBit16
    lda.w $CDCB
    and.w #$00FF
    beq DisplayPurchasedFirm
    lda.w #$0080
    jsr.w WaitTradeButtons
    pla
    rts
DisplayPurchasedFirm:
    jsr.w TradeCue1804
    pla
    jsr.w ShowAcquiredFirm
    jsr.w WaitTradePlane
    lda.w #$0003
    tsb.b tradeTransfer
    jsr.w WaitTradeTransfer
    lda.w #$0004
    tsb.b $A3
    lda.w #$0080
    jsr.w WaitTradeButtons
    lda.w wTradeFirm
    and.w #$00FF
    tay
    lda.w wTradeOwners,y
    and.w #$007F
    cmp.w #$0015
    bcs EndAcquisition
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l $EF2900,x
    cmp.w wTradeFirm
    bne EndAcquisition
AcquireTargetFirmEnd:
.ENDS

; Clear former owner and relation. Scan related firms
; with the low two bits of a roll as a gate.
.BANK 4 SLOT 0
.ORG $768B
.SECTION "TryRelatedAcquisitions" FORCE
TryRelatedAcquisitions:
    sep #$30
    tyx
    lda.w wTradeOwners,x
    stz.w wTradeOwners,x
    and.b #$7F
    tax
    stz.w wTradeRelations,x
    ldy.b #$00
CheckRelatedFirm:
    pha
    phy
    cmp.w wTradeOwners,y
    bne NextRelatedFirm
    jsr.w AdvanceTradeSeed
    and.b #$03
    beq NextRelatedFirm
    ply
    phy
    jsr.w TradeSetBit8
    clc
    lda.w wTradeRating
    adc.b #$01
    bcc StoreRelatedRating
    lda.b #$FF
StoreRelatedRating:
    sta.w wTradeRating
    ply
    phy
    rep #$30
    phy
    jsr.w TradeCue1804
    pla
    jsr.w ShowAcquiredFirm
    jsr.w WaitTradePlane
    lda.w #$0080
    jsr.w WaitTradeButtons
    sep #$30
NextRelatedFirm:
    ply
    pla
    iny
    cpy.b #$FF
    bne CheckRelatedFirm
EndAcquisition:
    rep #$30
    rts
TryRelatedAcquisitionsEnd:
.ENDS

; Test 18 conditions. Grant a new bit and show it only once.
.BANK 4 SLOT 0
.ORG $76DD
.SECTION "UpdateTradeUnlocks" FORCE
UpdateTradeUnlocks:
    lda.w #$0000
ScanTradeUnlocks:
    pha
    asl a
    asl a
    asl a
    tax
    lda.l romTradeTactics,x
    jsr.w EvaluateTradeCondition
    beq NextTradeUnlock
    lda.w #wTradeTactics
    sta.b tradeReadBits
    sta.b tradeWriteBits
    ply
    phy
    jsr.w TradeTestBit16
    bne NextTradeUnlock
    ply
    phy
    jsr.w TradeSetBit16
    jsr.w TradeCue1804
    pla
    pha
    jsr.w ShowTradeUnlock
    jsr.w WaitTradePlane
    lda.w #$0003
    tsb.b tradeTransfer
    jsr.w WaitTradeTransfer
    lda.w #$0004
    tsb.b $A3
    lda.w #$0080
    jsr.w WaitTradeButtons
NextTradeUnlock:
    pla
    inc a
    cmp.w #$0012
    bne ScanTradeUnlocks
    rts
UpdateTradeUnlocksEnd:
.ENDS

; Skip when owner ID is out of range or relation is zero.
.BANK 4 SLOT 0
.ORG $7727
.SECTION "UpdateRivalRecord" FORCE
UpdateRivalRecord:
    lda.w wTradeRival
    cmp.b #$15
    bcs EndRivalRecord
    tax
    lda.w wTradeRelations,x
    beq EndRivalRecord
    rep #$30
    ldx.w #$0B14
    ldy.w #$0004
    jsr.w ParseTradeAmount
    jsr.w UpdateRivalRelation
    sep #$30
EndRivalRecord:
    rts
UpdateRivalRecordEnd:
.ENDS

; Preserve firm number over the result window clear.
.BANK 4 SLOT 0
.ORG $7745
.SECTION "ShowAcquiredFirm" FORCE
ShowAcquiredFirm:
    pha
    jsr.w ClearTradeResult
    lda.w #$0080
    sta.b tradeTextX
    stz.b tradeTextY
    pla
    jsr.w DrawTradeFirmName
    stz.b tradeTextX
    lda.w #$0052
    jsr.w DrawTradeCaption
    stz.b $D0
    lda.w #$0400
    sta.b $D2
    lda.w #$0001
    tsb.b tradeUpdate
    rts
ShowAcquiredFirmEnd:
.ENDS

; Use notice index plus 55 and a second fixed message.
.BANK 4 SLOT 0
.ORG $7769
.SECTION "ShowTradeUnlock" FORCE
ShowTradeUnlock:
    pha
    jsr.w ClearTradeResult
    stz.b tradeTextX
    stz.b tradeTextY
    clc
    pla
    adc.w #$0055
    jsr.w DrawTradeCaption
    lda.w #$00A0
    sta.b tradeTextX
    lda.w #$0054
    jsr.w DrawTradeCaption
    stz.b $D0
    lda.w #$0400
    sta.b $D2
    lda.w #$0001
    tsb.b tradeUpdate
    rts
ShowTradeUnlockEnd:
.ENDS

; Copy forward one byte apart, repeating the seed byte.
.BANK 4 SLOT 0
.ORG $7791
.SECTION "ClearTradeResult" FORCE
ClearTradeResult:
    jsr.w WaitTradePlane
    lda.w #$03FE
    ldx.w #$2000
    ldy.w #$2001
    mvn $7E,$7E
    rts
ClearTradeResultEnd:
.ENDS
