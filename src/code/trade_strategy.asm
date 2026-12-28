; Use owner minus one for both an eight-byte group row and a 32-byte plan.
; Gauge high byte selects one of three sets of six probability and choice bytes.
.BANK 4 SLOT 0
.ORG $6B78
.SECTION "ChooseRivalBid" FORCE
ChooseRivalBid:
    rep #$30
    lda.w #$AA43
    sta.b tradeOther
    lda.w wTradeRival
    and.w #$007F
    dec a
    asl a
    asl a
    asl a
    sta.b rivalGroupRow
    asl a
    asl a
    sta.b rivalPlan
    tax
    sep #$20
    lda.l $EF2AE3,x
    sta.w wTradeSideOne
    ldy.w #$0006
    lda.b tradeGaugeHigh
    cmp.l $EF2AEC,x
    bcs ChooseRivalBidAt48
    cmp.l $EF2AED,x
    bcs ChooseRivalBidAt3D
ChooseRivalBidLoop32:
    lda.l $EF2AFA,x
    pha
    inx
    dey
    bne ChooseRivalBidLoop32
    bra ChooseRivalBidAt51
ChooseRivalBidAt3D:
    lda.l $EF2AF4,x
    pha
    inx
    dey
    bne ChooseRivalBidAt3D
    bra ChooseRivalBidAt51
ChooseRivalBidAt48:
    lda.l $EF2AEE,x
    pha
    inx
    dey
    bne ChooseRivalBidAt48
ChooseRivalBidAt51:
    pla
    sta.b rivalGroupChance
    pla
    sta.b rivalSupportChance
    pla
    sta.b rivalTactic
    pla
    sta.b rivalTacticChance
    pla
    sta.b rivalReferenceTactic
    pla
    sta.b rivalReferenceChance
    rep #$30
    lda.w wTradeFirm
    jsr.w TradeRivalReference
    sep #$20
    cmp.w wTradeFirm
    bne RollRivalTactic
    jsr.w AdvanceTradeSeed
    clc
    adc.b rivalReferenceChance
    bcc RollRivalTactic
    lda.b rivalReferenceTactic
    bra CheckRivalBudget
ChooseRivalBidEnd:
.ENDS

; If the reference-firm chance failed, try the general threshold.
; Successive random bits bias the choice toward the first alternatives.
.BANK 4 SLOT 0
.ORG $6BF6
.SECTION "RollRivalTactic" FORCE
RollRivalTactic:
    jsr.w AdvanceTradeSeed
    clc
    adc.b rivalTacticChance
    bcc RollRivalSupport
    jsr.w AdvanceTradeSeed
    ldx.b rivalPlan
    lsr a
    bcc RollRivalTacticAt14
    lda.b rivalTactic
    bra CheckRivalBudget
RollRivalTacticAt14:
    lsr a
    bcc RollRivalTacticAt1D
    lda.l $EF2AE4,x
    bra CheckRivalBudget
RollRivalTacticAt1D:
    lsr a
    bcc RollRivalTacticAt26
    lda.l $EF2AE5,x
    bra CheckRivalBudget
RollRivalTacticAt26:
    lsr a
    bcc RollRivalTacticAt2F
    lda.l $EF2AE6,x
    bra CheckRivalBudget
RollRivalTacticAt2F:
    lda.l $EF2AE7,x
RollRivalTacticEnd:
.ENDS

; Compare packed tactic cost against AA5F. Unaffordable choices reset the timer.
.BANK 4 SLOT 0
.ORG $6C29
.SECTION "CheckRivalBudget" FORCE
CheckRivalBudget:
    sta.w wTradeTacticOne
    rep #$30
    jsr.w FormatTacticPrice
    sed
    sec
    lda.w wTradeFundsOne
    sbc.b marketWork
    lda.w wTradeFundsOneMid
    sbc.b marketWorkMid
    lda.w wTradeFundsOneHigh
    sbc.b marketWorkHigh
    lda.w wTradeFundsOneTop
    sbc.b marketWorkTop
    cld
    bcs CheckRivalBudgetAt2E
    sep #$30
    lda.b #$04
    sta.w wTradeSideOne
    stz.w wTradeActionOne
    brl SetRivalTimer
CheckRivalBudgetAt2E:
    brl PayRivalTactic
CheckRivalBudgetEnd:
.ENDS

; Try support before a cash bid. For a group choose one of eight IDs
; and compare the combined selection risk against the rival threshold.
.BANK 4 SLOT 0
.ORG $6C5A
.SECTION "RollRivalSupport" FORCE
RollRivalSupport:
    jsr.w AdvanceTradeSeed
    clc
    adc.b rivalSupportChance
    bcs RollRivalSupportAt0B
    brl ChooseRivalCash
RollRivalSupportAt0B:
    jsr.w AdvanceTradeSeed
    clc
    adc.b rivalGroupChance
    bcc SelectIndividualSupport
    jsr.w AdvanceTradeSeed
    xba
    lda.b #$00
    xba
    and.b #$07
    clc
    adc.b rivalGroupRow
    tax
    lda.l $EF2EA0,x
    sta.w wTradeTacticOne
    rep #$30
    ldy.w wTradeRival
    jsr.w SelectTradeSupport
    jsr.w EstimateSupportRisk
    ldx.b rivalPlan
    lda.l $EF2AEB,x
    and.w #$00FF
    cmp.b $0C
    sep #$30
    bcs RollRivalSupportAt4F
    jsr.w ClearTradeSupport
    lda.b #$04
    sta.w wTradeSideOne
    stz.w wTradeActionOne
    brl SetRivalTimer
RollRivalSupportAt4F:
    rep #$30
    lda.w #$1A3C
    jsr.w EnqueueTradeNotice
    bra ApplyRivalSupport
RollRivalSupportEnd:
.ENDS

; Test one other firm's risk. The helper can return FF. Mark bit 5
; and pass the individual flag to valuation.
.BANK 4 SLOT 0
.ORG $6CB3
.SECTION "SelectIndividualSupport" FORCE
SelectIndividualSupport:
    jsr.w PickAlternateRivalFirm
    ldx.b rivalPlan
    lda.w wTradeFirmFlags,y
    cmp.l $EF2AEB,x
    bcc SelectIndividualSupportAt14
    stz.w wTradeActionOne
    brl SetRivalTimer
SelectIndividualSupportAt14:
    lda.w wTradeSupportMask,y
    ora.b #$20
    sta.w wTradeSupportMask,y
    tya
    sta.w wTradeTacticOne
    rep #$30
    tya
    ora.w #$0400
SelectIndividualSupportEnd:
.ENDS

; Roll losses, value remaining support, derive the bid step and queue
; a contribution or a pass. Group entry retains A from the queued notice.
.BANK 4 SLOT 0
.ORG $6CD9
.SECTION "ApplyRivalSupport" FORCE
ApplyRivalSupport:
    pha
    jsr.w ResolveTradeSupport
    pla
    ora.w #$0100
    jsr.w EstimateSupportAmount
    jsr.w ClearTradeSupport
    lda.b marketWork
    sta.w wTradeOfferOne
    lda.b marketWorkMid
    sta.w wTradeOfferOneMid
    lda.b marketWorkHigh
    sta.w wTradeOfferOneHigh
    lda.b marketWorkTop
    sta.w wTradeOfferOneTop
    ldx.w #$AA4F
    ldy.w #$0004
    jsr.w ParseTradeAmount
    lda.b marketWork
    ldx.b marketWorkMid
    ldy.b marketWorkHigh
    jsr.w DeriveBidUnit
    lda.b $08
    sta.w wTradeStepCountOne
    lda.b $0A
    ldx.b $0C
    ldy.b $0E
    jsr.w FormatTradeAmount
    lda.b marketWork
    sta.w wTradeStepOne
    lda.b marketWorkMid
    sta.w wTradeStepOneMid
    lda.b marketWorkHigh
    sta.w wTradeStepOneHigh
    lda.b marketWorkTop
    sta.w wTradeStepOneTop
    lda.w wTradeOfferOne
    ora.w wTradeOfferOneMid
    ora.w wTradeOfferOneHigh
    ora.w wTradeOfferOneTop
    bne ApplyRivalSupportAt6C
    lda.w #$1C3C
    jsr.w EnqueueTradeNotice
    bra SetRivalTimer
ApplyRivalSupportAt6C:
    lda.w #$183C
    jsr.w EnqueueTradeNotice
ApplyRivalSupportEnd:
.ENDS

; Recompute target coin count. Apply timer doubling and halving flags.
.BANK 4 SLOT 0
.ORG $6D4B
.SECTION "SetRivalTimer" FORCE
SetRivalTimer:
    rep #$30
    ldx.w #$AA43
    jsr.w SetTradeCoinGoal
    sep #$30
    lda.w wTradeEffects
    bit.b #$04
    beq SetRivalTimerAt14
    asl.w wTradeSideOne
SetRivalTimerAt14:
    bit.b #$08
    beq SetRivalTimerAt1B
    lsr.w wTradeSideOne
SetRivalTimerAt1B:
    rts
SetRivalTimerEnd:
.ENDS

; Vary the plan fraction, clamp to FF and find the difference between bids.
.BANK 4 SLOT 0
.ORG $6D67
.SECTION "ChooseRivalCash" FORCE
ChooseRivalCash:
    rep #$30
    ldx.b rivalPlan
    lda.l $EF2AE1,x
    and.w #$00FF
    tay
    lda.l $EF2AE2,x
    and.w #$00FF
    tax
    jsr.w VaryTradeAmount
    lda.b marketWork
    inc a
    bit.w #$FF00
    beq ChooseRivalCashAt22
    ora.w #$00FF
ChooseRivalCashAt22:
    sep #$20
    sta.b rivalFraction
    rep #$30
    sed
    sec
    lda.w wTradeBidTwo
    sbc.w wTradeBidOne
    sta.b rivalGap
    lda.w wTradeBidTwoMid
    sbc.w wTradeBidOneMid
    sta.b rivalGapMid
    lda.w wTradeBidTwoHigh
    sbc.w wTradeBidOneHigh
    sta.b rivalGapHigh
    lda.w wTradeBidTwoTop
    sbc.w wTradeBidOneTop
    sta.b rivalGapTop
    cld
    bcs CoverBidGap
    brl IncreaseLeadingBid
ChooseRivalCashEnd:
.ENDS

; If funds cannot exceed the gap, offer everything. Otherwise add a fraction
; of the remainder to the gap.
.BANK 4 SLOT 0
.ORG $6DB7
.SECTION "CoverBidGap" FORCE
CoverBidGap:
    sed
    sec
    lda.w wTradeFundsOne
    sbc.b rivalGap
    sta.b marketWork
    lda.w wTradeFundsOneMid
    sbc.b rivalGapMid
    sta.b marketWorkMid
    lda.w wTradeFundsOneHigh
    sbc.b rivalGapHigh
    sta.b marketWorkHigh
    lda.w wTradeFundsOneTop
    sbc.b rivalGapTop
    sta.b marketWorkTop
    cld
    bcs CoverBidGapAt3C
CoverBidGapLoop21:
    lda.w wTradeFundsOne
    sta.w wTradeOfferOne
    lda.w wTradeFundsOneMid
    sta.w wTradeOfferOneMid
    lda.w wTradeFundsOneHigh
    sta.w wTradeOfferOneHigh
    lda.w wTradeFundsOneTop
    sta.w wTradeOfferOneTop
    brl DebitRivalCash
CoverBidGapAt3C:
    lda.b marketWork
    ora.b marketWorkMid
    ora.b marketWorkHigh
    ora.b marketWorkTop
    beq CoverBidGapLoop21
    ldx.w #$0A00
    ldy.w #$0004
    jsr.w ParseTradeAmount
    lda.w #$0A00
    ldx.w #$0010
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    lda.b marketExponent
    pha
    lda.b rivalFraction
    and.w #$00FF
    ldx.w #$0000
    ldy.b marketScale
    jsr.w MultiplyTradeAmount
    stz.b marketWorkHigh
    pla
    sec
    sbc.w #$0008
    and.w #$00FF
    xba
    ora.w #$0006
    ldx.w #$0A00
    txy
    jsr.w ShiftTradeBytes
    lda.b marketWork
    ldx.b marketWorkMid
    ldy.b marketWorkHigh
    jsr.w FormatTradeAmount
    sed
    clc
    lda.b marketWork
    adc.b rivalGap
    sta.w wTradeOfferOne
    lda.b marketWorkMid
    adc.b rivalGapMid
    sta.w wTradeOfferOneMid
    lda.b marketWorkHigh
    adc.b rivalGapHigh
    sta.w wTradeOfferOneHigh
    lda.b marketWorkTop
    adc.b rivalGapTop
    sta.w wTradeOfferOneTop
    cld
    bra DebitRivalCash
CoverBidGapEnd:
.ENDS

; Already ahead. Apply the same fraction to all remaining funds.
.BANK 4 SLOT 0
.ORG $6E61
.SECTION "IncreaseLeadingBid" FORCE
IncreaseLeadingBid:
    ldx.w #$AA5F
    ldy.w #$0004
    jsr.w ParseTradeAmount
    lda.w #$0A00
    ldx.w #$0010
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    lda.b marketExponent
    pha
    lda.b rivalFraction
    and.w #$00FF
    ldx.w #$0000
    ldy.b marketScale
    jsr.w MultiplyTradeAmount
    stz.b marketWorkHigh
    pla
    sec
    sbc.w #$0008
    and.w #$00FF
    xba
    ora.w #$0006
    ldx.w #$0A00
    txy
    jsr.w ShiftTradeBytes
    lda.b marketWork
    ldx.b marketWorkMid
    ldy.b marketWorkHigh
    jsr.w FormatTradeAmount
    lda.b marketWork
    sta.w wTradeOfferOne
    lda.b marketWorkMid
    sta.w wTradeOfferOneMid
    lda.b marketWorkHigh
    sta.w wTradeOfferOneHigh
    lda.b marketWorkTop
    sta.w wTradeOfferOneTop
IncreaseLeadingBidEnd:
.ENDS

; Set step to one decimal place right with low bit on. Subtract from the
; available funds and schedule ten updates. Empty amount resets the timer.
.BANK 4 SLOT 0
.ORG $6EB8
.SECTION "DebitRivalCash" FORCE
DebitRivalCash:
    lda.w #$FC08
    ldx.w #$AA4F
    ldy.w #$AA57
    jsr.w ShiftTradeBytes
    lda.w #$0001
    tsb.w wTradeStepOne
    lda.w #$000A
    sta.w wTradeStepCountOne
    sed
    sec
    lda.w wTradeFundsOne
    sbc.w wTradeOfferOne
    sta.w wTradeFundsOne
    lda.w wTradeFundsOneMid
    sbc.w wTradeOfferOneMid
    sta.w wTradeFundsOneMid
    lda.w wTradeFundsOneHigh
    sbc.w wTradeOfferOneHigh
    sta.w wTradeFundsOneHigh
    lda.w wTradeFundsOneTop
    sbc.w wTradeOfferOneTop
    sta.w wTradeFundsOneTop
    cld
    lda.w wTradeOfferOne
    ora.w wTradeOfferOneMid
    ora.w wTradeOfferOneHigh
    ora.w wTradeOfferOneTop
    beq DebitRivalCashAt56
    lda.w #$183C
    jsr.w EnqueueTradeNotice
    brl SetRivalTimer
DebitRivalCashAt56:
    sep #$30
    lda.b #$04
    sta.w wTradeSideOne
    stz.w wTradeActionOne
    brl SetRivalTimer
DebitRivalCashEnd:
.ENDS

; Subtract from both balances. ID 24 uses the qualified-firm pool.
.BANK 4 SLOT 0
.ORG $6F1B
.SECTION "PayRivalTactic" FORCE
PayRivalTactic:
    sed
    sec
    lda.w wTradeFundsOne
    sbc.b marketWork
    sta.w wTradeFundsOne
    lda.w wTradeFundsOneMid
    sbc.b marketWorkMid
    sta.w wTradeFundsOneMid
    lda.w wTradeFundsOneHigh
    sbc.b marketWorkHigh
    sta.w wTradeFundsOneHigh
    lda.w wTradeFundsOneTop
    sbc.b marketWorkTop
    sta.w wTradeFundsOneTop
    sec
    lda.w wTradeReserveOne
    sbc.b marketWork
    sta.w wTradeReserveOne
    lda.w wTradeReserveOneMid
    sbc.b marketWorkMid
    sta.w wTradeReserveOneMid
    lda.w wTradeReserveOneHigh
    sbc.b marketWorkHigh
    sta.w wTradeReserveOneHigh
    lda.w wTradeReserveOneTop
    sbc.b marketWorkTop
    sta.w wTradeReserveOneTop
    cld
    lda.w wTradeTacticOne
    and.w #$00FF
    cmp.w #$0024
    beq CheckRivalPool
    lda.w #$1E3C
    jsr.w EnqueueTradeNotice
PayRivalTacticLoop55:
    brl SetRivalTimer
PayRivalTacticEnd:
.ENDS

; Test the count and owner rule. No funds switches to ID 25.
.BANK 4 SLOT 0
.ORG $6F73
.SECTION "CheckRivalPool" FORCE
CheckRivalPool:
    lda.w wTradeQualifiedCount
    and.w #$00FF
    beq CheckRivalPoolAt1D
    lda.w wTradeRival
    and.w #$007F
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF290C,x
    jsr.w EvaluateTradeCondition
    bne CheckRivalPoolAt29
CheckRivalPoolAt1D:
    sep #$30
    lda.b #$04
    sta.w wTradeSideOne
    stz.w wTradeActionOne
    bra PayRivalTacticLoop55
CheckRivalPoolAt29:
    lda.w #$1E3C
    jsr.w EnqueueTradeNotice
    jsr.w SumQualifiedFunds
    lda.w wTradeQualifiedFunds
    ora.w $CDEA
    ora.w $CDEC
    bne ApplyRivalPool
    sep #$30
    lda.b #$25
    sta.w wTradeTacticOne
    bra PayRivalTacticLoop55
CheckRivalPoolEnd:
.ENDS

; Commit the six-byte sum and derive steps. Decrease qualifying group
; relations by five using the carry cleared before SBC.
.BANK 4 SLOT 0
.ORG $6FB9
.SECTION "ApplyRivalPool" FORCE
ApplyRivalPool:
    lda.w wTradeQualifiedFunds
    ldx.w $CDEA
    ldy.w $CDEC
    jsr.w FormatTradeAmount
    lda.b marketWork
    sta.w wTradeOfferOne
    lda.b marketWorkMid
    sta.w wTradeOfferOneMid
    lda.b marketWorkHigh
    sta.w wTradeOfferOneHigh
    lda.b marketWorkTop
    sta.w wTradeOfferOneTop
    lda.w wTradeQualifiedFunds
    ldx.w $CDEA
    ldy.w $CDEC
    jsr.w DeriveBidUnit
    lda.b $08
    sta.w wTradeStepCountOne
    lda.b $0A
    ldx.b $0C
    ldy.b $0E
    jsr.w FormatTradeAmount
    lda.b marketWork
    sta.w wTradeStepOne
    lda.b marketWorkMid
    sta.w wTradeStepOneMid
    lda.b marketWorkHigh
    sta.w wTradeStepOneHigh
    lda.b marketWorkTop
    sta.w wTradeStepOneTop
    sep #$30
    ldy.b #$00
ApplyRivalPoolLoop52:
    lda.w wTradeQualifiedIds,y
    tax
    rep #$30
    lda.w wTradeOwners,x
    and.w #$007F
    cmp.w #$0015
    bcs ApplyRivalPoolAt76
    tax
    lda.w wTradeRelations,x
    and.w #$00FF
    cmp.w wTradeShare
    bcc ApplyRivalPoolAt76
    sep #$31
    sbc.b #$04
    sta.w wTradeRelations,x
ApplyRivalPoolAt76:
    sep #$30
    iny
    cpy.w wTradeQualifiedCount
    bne ApplyRivalPoolLoop52
    brl SetRivalTimer
ApplyRivalPoolEnd:
.ENDS
