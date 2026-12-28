; Expand the 48 group bits from FA97 to a dense FF-padded list.
; For display, round the count up to triples with a minimum of nine.
.BANK 4 SLOT 0
.ORG $0D1C
.SECTION "BuildTradeGroups" FORCE
BuildTradeGroups:
    rep #$30
    lda.w #$FFFF
    sta.w wTradeGroupIDs
    lda.w #$002E
    ldx.w #$1120
    ldy.w #$1121
    mvn $7E,$7E
    lda.w #wTradeGroups
    sta.b tradeReadBits
    sep #$30
    ldx.b #$00
    txy
BuildTradeGroupsLoop1E:
    phy
    phx
    jsr.w TradeTestBit8
    beq BuildTradeGroupsAt2D
    plx
    pla
    pha
    sta.w wTradeGroupIDs,x
    inx
    phx
BuildTradeGroupsAt2D:
    plx
    ply
    iny
    cpy.b #$30
    bne BuildTradeGroupsLoop1E
    rep #$31
    txa
    adc.w #$0002
    sta.l WRDIVL
    sep #$30
    lda.b #$03
    sta.l WRDIVB
    stx.w wTradeGroupCount
    jsr.w EmptyC4Task
    lda.l RDDIVL
    asl a
    adc.l RDDIVL
    cmp.b #$09
    bcs BuildTradeGroupsAt5B
    lda.b #$09
BuildTradeGroupsAt5B:
    sta.w wTradeGroupCapacity
    rts
BuildTradeGroupsEnd:
.ENDS

; Expand 18 tactic bits from FA9D. Store the actual and padded sizes separately.
.BANK 4 SLOT 0
.ORG $0D7B
.SECTION "BuildTradeTactics" FORCE
BuildTradeTactics:
    rep #$30
    lda.w #$FFFF
    sta.w wTradeTacticIDs
    lda.w #$0010
    ldx.w #$1150
    ldy.w #$1151
    mvn $7E,$7E
    lda.w #wTradeTactics
    sta.b tradeReadBits
    sep #$30
    ldx.b #$00
    txy
BuildTradeTacticsLoop1E:
    phy
    phx
    jsr.w TradeTestBit8
    beq BuildTradeTacticsAt2D
    plx
    pla
    pha
    sta.w wTradeTacticIDs,x
    inx
    phx
BuildTradeTacticsAt2D:
    plx
    ply
    iny
    cpy.b #$12
    bne BuildTradeTacticsLoop1E
    rep #$31
    txa
    adc.w #$0002
    sta.l WRDIVL
    sep #$30
    lda.b #$03
    sta.l WRDIVB
    stx.w wTradeTacticCount
    jsr.w EmptyC4Task
    lda.l RDDIVL
    asl a
    adc.l RDDIVL
    cmp.b #$09
    bcs BuildTradeTacticsAt5B
    lda.b #$09
BuildTradeTacticsAt5B:
    sta.w wTradeTacticCapacity
    rts
BuildTradeTacticsEnd:
.ENDS

; Add the packed bid unit twice per triplet. Store 2, 4, ... 20 as long as the
; running total is below the limit. A nonzero limit reached gets one FF triplet.
.BANK 4 SLOT 0
.ORG $0DDA
.SECTION "BuildTradeBidMultiples" FORCE
BuildTradeBidMultiples:
    stz.w wTradeMultipleCount
    rep #$30
    stz.w wTradeBidMultiples
    lda.w #$001D
    ldx.w #$A122
    ldy.w #$A123
    mvn $7E,$7E
    stz.b marketWork
    stz.b marketWorkMid
    stz.b marketWorkHigh
    stz.b marketWorkTop
    lda.w wTradeBidUnit
    ora.w wTradeBidUnitMid
    ora.w wTradeBidUnitHigh
    ora.w wTradeBidUnitTop
    sep #$30
    bne BuildTradeBidMultiplesAt2D
    rts
BuildTradeBidMultiplesAt2D:
    lda.b #$02
    ldx.b #$00
BuildTradeBidMultiplesLoop31:
    pha
    rep #$31
    sed
    lda.w wTradeBidUnit
    adc.b marketWork
    sta.b marketWork
    lda.w wTradeBidUnitMid
    adc.b marketWorkMid
    sta.b marketWorkMid
    lda.w wTradeBidUnitHigh
    adc.b marketWorkHigh
    sta.b marketWorkHigh
    lda.w wTradeBidUnitTop
    adc.b marketWorkTop
    sta.b marketWorkTop
    clc
    lda.w wTradeBidUnit
    adc.b marketWork
    sta.b marketWork
    lda.w wTradeBidUnitMid
    adc.b marketWorkMid
    sta.b marketWorkMid
    lda.w wTradeBidUnitHigh
    adc.b marketWorkHigh
    sta.b marketWorkHigh
    lda.w wTradeBidUnitTop
    adc.b marketWorkTop
    sta.b marketWorkTop
    sec
    lda.b marketWork
    sbc.w wTradeBidLimit
    lda.b marketWorkMid
    sbc.w wTradeBidLimitMid
    lda.b marketWorkHigh
    sbc.w wTradeBidLimitHigh
    lda.b marketWorkTop
    sbc.w wTradeBidLimitTop
    cld
    sep #$30
    pla
    bcs BuildTradeBidMultiplesAt9D
    sta.w wTradeBidMultiples,x
    sta.w $A123,x
    sta.w $A124,x
    inc a
    inc a
    inx
    inx
    inx
    cpx.b #$1E
    bne BuildTradeBidMultiplesLoop31
    bra BuildTradeBidMultiplesAtBD
BuildTradeBidMultiplesAt9D:
    rep #$30
    lda.w wTradeBidLimit
    ora.w wTradeBidLimitMid
    ora.w wTradeBidLimitHigh
    ora.w wTradeBidLimitTop
    sep #$30
    beq BuildTradeBidMultiplesAtBD
    lda.b #$FF
    sta.w wTradeBidMultiples,x
    sta.w $A123,x
    sta.w $A124,x
    inx
    inx
    inx
BuildTradeBidMultiplesAtBD:
    stx.w wTradeMultipleCount
    cpx.b #$09
    bcs BuildTradeBidMultiplesAtC6
    ldx.b #$09
BuildTradeBidMultiplesAtC6:
    stx.w wTradeMultipleCapacity
    rts
BuildTradeBidMultiplesEnd:
.ENDS

; Start and count come from the four-byte location record. Test each candidate
; with its own rule and leave the rest of the page filled with FF.
.BANK 4 SLOT 0
.ORG $0EA4
.SECTION "ListLocalFirms" FORCE
ListLocalFirms:
    rep #$30
    lda.w #$FFFF
    sta.w wTradeLocalIDs
    lda.w #$00FE
    ldx.w #$0D20
    ldy.w #$0D21
    mvn $7E,$7E
    sep #$30
    lda.w wTradeLocation
    asl a
    asl a
    tax
    lda.l $EF0880,x
    tay
    lda.l $EF0881,x
    tax
    lda.b #$00
ListLocalFirmsLoop28:
    phx
    phy
    pha
    tya
    jsr.w CheckLocalFirm
    beq ListLocalFirmsAt39
    plx
    pla
    sta.w wTradeLocalIDs,x
    pha
    inx
    phx
ListLocalFirmsAt39:
    pla
    ply
    iny
    plx
    dex
    bne ListLocalFirmsLoop28
    sta.w wTradeLocalCount
    rts
ListLocalFirmsEnd:
.ENDS

; Check each group rule, then count down the random selector across matching
; held firms. Wrap if at least one matched. Set all three IDs to FF on failure.
.BANK 4 SLOT 0
.ORG $0EE8
.SECTION "SelectTradeRival" FORCE
SelectTradeRival:
    rep #$30
    lda.w #$0001
SelectTradeRivalLoop05:
    sta.b predicateFirm
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF290D,x
    jsr.w EvaluateTradeCondition
    beq SelectTradeRivalAt3B
    sep #$30
    jsr.w AdvanceTradeSeed
    and.b #$3F
    tax
    stx.b $8C
    ldy.b #$00
SelectTradeRivalLoop22:
    lda.w wTradeOwners,y
    bit.b #$80
    beq SelectTradeRivalAt32
    and.b #$7F
    cmp.b predicateFirm
    bne SelectTradeRivalAt32
    dex
    beq StoreTradeRival
SelectTradeRivalAt32:
    iny
    bne SelectTradeRivalLoop22
    cpx.b $8C
    bne SelectTradeRivalLoop22
    rep #$30
SelectTradeRivalAt3B:
    lda.b predicateFirm
    inc a
    cmp.w #$0015
    bne SelectTradeRivalLoop05
    sep #$30
    lda.b #$FF
    sta.w wTradeFirm
    sta.w wTradeRival
    sta.w wTradeRivalArea
    rts
SelectTradeRivalEnd:
.ENDS

; Store firm, owner and area, then conditionally clear a bit relative to FAA0.
.BANK 4 SLOT 0
.ORG $0F39
.SECTION "StoreTradeRival" FORCE
StoreTradeRival:
    sty.w wTradeFirm
    sta.w wTradeRival
    rep #$30
    tya
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l romFirms+$2,x
    sta.w wTradeRivalArea
    rep #$30
    lda.b predicateFirm
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    phx
    lda.l $EF290E,x
    jsr.w EvaluateTradeCondition
    beq StoreTradeRivalAt3C
    lda.w #$FAA0
    sta.b tradeWriteBits
    plx
    phx
    lda.l $EF290F,x
    and.w #$00FF
    tay
    jsr.w TradeClearBit16
StoreTradeRivalAt3C:
    plx
    sep #$30
    rts
StoreTradeRivalEnd:
.ENDS

; For owners 1..20 test relation and rule at +0B. For owners 21..30
; test the rule per matching firm. Keep firm IDs in 0C20.
.BANK 4 SLOT 0
.ORG $0F79
.SECTION "ListTradeParticipants" FORCE
ListTradeParticipants:
    lda.w #$FFFF
    sta.w wTradeParticipantIDs
    lda.w #$00FE
    ldx.w #$0C20
    ldy.w #$0C21
    mvn $7E,$7E
    lda.w #$0001
    ldy.w #$0000
ListTradeParticipantsLoop18:
    pha
    phy
    dec a
    tay
    asl a
    asl a
    asl a
    asl a
    tax
    phx
    lda.w wTradeRelationBase,y
    and.w #$00FF
    beq ListTradeParticipantsAt43
    lda.l $EF290B,x
    jsr.w EvaluateTradeCondition
    beq ListTradeParticipantsAt43
    plx
    ply
    sep #$20
    lda.l $EF2900,x
    sta.w wTradeParticipantIDs,y
    rep #$30
    iny
    phy
    phx
ListTradeParticipantsAt43:
    plx
    ply
    pla
    inc a
    cmp.w #$0015
    bne ListTradeParticipantsLoop18
    sep #$30
ListTradeParticipantsLoop4E:
    ldx.b #$00
ListTradeParticipantsLoop50:
    pha
    phx
    phy
    cmp.w wTradeOwners,x
    bne ListTradeParticipantsAt76
    rep #$30
    and.w #$007F
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF290B,x
    jsr.w EvaluateTradeCondition
    sep #$30
    beq ListTradeParticipantsAt76
    ply
    pla
    sta.w wTradeParticipantIDs,y
    iny
    pha
    phy
ListTradeParticipantsAt76:
    ply
    plx
    pla
    inx
    cpx.b #$FF
    bne ListTradeParticipantsLoop50
    inc a
    cmp.b #$1F
    bne ListTradeParticipantsLoop4E
    sty.w wTradeParticipants
    rep #$30
    rts
ListTradeParticipantsEnd:
.ENDS

; Initialize an empty list. Rule 8 controls whether to populate it.
.BANK 4 SLOT 0
.ORG $1002
.SECTION "ListQualifiedFirms" FORCE
ListQualifiedFirms:
    lda.w #$FFFF
    sta.w wTradeQualifiedIds
    lda.w #$00FD
    ldx.w #$0B21
    ldy.w #$0B22
    mvn $7E,$7E
    lda.w #$0008
    jsr.w EvaluateTradeCondition
    php
    ldy.w #$0000
    plp
    beq CollectQualifiedFirmsAt6E
ListQualifiedFirmsEnd:
.ENDS

; Repeat the two participant passes with rule +0C and a separate count.
.BANK 4 SLOT 0
.ORG $1021
.SECTION "CollectQualifiedFirms" FORCE
CollectQualifiedFirms:
    lda.w #$0001
CollectQualifiedFirmsLoop03:
    pha
    phy
    dec a
    tay
    asl a
    asl a
    asl a
    asl a
    tax
    phx
    lda.w wTradeRelationBase,y
    and.w #$00FF
    beq CollectQualifiedFirmsAt2E
    lda.l $EF290C,x
    jsr.w EvaluateTradeCondition
    beq CollectQualifiedFirmsAt2E
    plx
    ply
    sep #$20
    lda.l $EF2900,x
    sta.w wTradeQualifiedIds,y
    rep #$30
    iny
    phy
    phx
CollectQualifiedFirmsAt2E:
    plx
    ply
    pla
    inc a
    cmp.w #$0015
    bne CollectQualifiedFirmsLoop03
    sep #$30
CollectQualifiedFirmsLoop39:
    ldx.b #$00
CollectQualifiedFirmsLoop3B:
    pha
    phx
    phy
    cmp.w wTradeOwners,x
    bne CollectQualifiedFirmsAt61
    rep #$30
    and.w #$007F
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF290C,x
    jsr.w EvaluateTradeCondition
    sep #$30
    beq CollectQualifiedFirmsAt61
    ply
    pla
    sta.w wTradeQualifiedIds,y
    iny
    pha
    phy
CollectQualifiedFirmsAt61:
    ply
    plx
    pla
    inx
    cpx.b #$FF
    bne CollectQualifiedFirmsLoop3B
    inc a
    cmp.b #$1F
    bne CollectQualifiedFirmsLoop39
CollectQualifiedFirmsAt6E:
    sep #$30
    sty.w wTradeQualifiedCount
    rep #$30
    rts
CollectQualifiedFirmsEnd:
.ENDS
