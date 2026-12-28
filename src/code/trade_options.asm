; Rival 1A suppresses three options. Also hide pooled funds if their total
; is zero. Keep only nonempty choices via five WRAM offsets.
.BANK 4 SLOT 0
.ORG $67EE
.SECTION "ListBidOptions" FORCE
ListBidOptions:
    lda.w wTradeRival
    cmp.b #$1A
    bne ListBidOptionsAt10
    stz.w wTradeTacticCount
    stz.w wTradeMultipleCount
    stz.w wTradeParticipants
ListBidOptionsAt10:
    ldx.w wTradeParticipants
    rep #$30
    lda.w wTradeParticipantFunds
    ora.w $CDF6
    ora.w $CDF8
    sep #$30
    bne ListBidOptionsAt24
    ldx.b #$00
ListBidOptionsAt24:
    stx.b marketWork
    stz.w wTradeOptionCount
    ldx.b #$00
ListBidOptionsLoop2B:
    rep #$30
    lda.l TradeOptionCounts,x
    tay
    lda.w $0000,y
    and.w #$00FF
    sep #$30
    beq ListBidOptionsAt48
    lda.w wTradeOptionCount
    tay
    txa
    lsr a
    sta.w wTradeOptions,y
    inc.w wTradeOptionCount
ListBidOptionsAt48:
    inx
    inx
    cpx.b #$0A
    bne ListBidOptionsLoop2B
    rts
ListBidOptionsEnd:
.ENDS

; Leave the existing negotiation alone if locked.
.BANK 4 SLOT 0
.ORG $6847
.SECTION "CheckBidLock" FORCE
CheckBidLock:
    lda.w wTradeLocked
    beq PrepareBidOptions
    rts
CheckBidLockEnd:
.ENDS

; Compute the group funds, active lists and captions. Queue the tilemap
; transfer then locate the saved selection or use the first valid item.
.BANK 4 SLOT 0
.ORG $684D
.SECTION "PrepareBidOptions" FORCE
PrepareBidOptions:
    stz.w wTradeLocked
    jsr.w WaitTradeTransfer
    rep #$30
    jsr.w SumParticipantFunds
    sep #$30
    jsr.w BuildTradeGroups
    jsr.w BuildTradeTactics
    jsr.w BuildTradeBidMultiples
    jsr.w ListBidOptions
    rep #$30
    jsr.w SaveBidRows
    jsr.w RenderBidOptions
    lda.w #$61A0
    sta.b tradeSource
    lda.w #$68D0
    sta.b tradeDestination
    lda.w #$0300
    sta.b tradeLength
    sep #$30
    lda.b #$03
    sta.b tradeTransfer
    stz.b tradeDone
    ldx.b #$FF
    lda.w wTradeOptionCount
    beq StartNegotiation
    lda.w wTradeSelection
    and.b #$07
    ldx.b #$00
PrepareBidOptionsLoop46:
    cmp.w wTradeOptions,x
    beq StartNegotiation
    inx
    cpx.w wTradeOptionCount
    bne PrepareBidOptionsLoop46
    ldx.b #$00
PrepareBidOptionsEnd:
.ENDS
