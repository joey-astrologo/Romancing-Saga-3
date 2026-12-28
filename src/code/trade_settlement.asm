; Compare the current list with the CDA0 bitmap. Announce arrivals and
; recheck prior firms for departures. Rule 8 enables the final count message.
.BANK 4 SLOT 0
.ORG $230C
.SECTION "ShowTradeParticipantChanges" FORCE
ShowTradeParticipantChanges:
    rep #$30
    lda.w #$CDA0
    sta.b tradeReadBits
    lda.w #$0002
    sta.b $C9
    stz.b tradeTextY
    sep #$30
    lda.w wTradeParticipants
    beq ShowTradeParticipantChangesAt6D
    ldx.b #$00
ShowTradeParticipantChangesLoop17:
    phx
    lda.w wTradeParticipantIDs,x
    tay
    jsr.w TradeTestBit8
    bne ShowTradeParticipantChangesAt66
    plx
    phx
    rep #$30
    phx
    lda.w #$03FE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    lda.w #$0200
    sta.b tradeTextX
    lda.w #$014A
    jsr.w DrawTradeCaption
    lda.w #$0320
    sta.b tradeTextX
    plx
    lda.w wTradeParticipantIDs,x
    jsr.w DrawTradeFirmName
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w WaitTradePlane
    jsr.w TradeCue1804
    lda.w #$0080
    jsr.w WaitTradeButtons
    sep #$30
ShowTradeParticipantChangesAt66:
    plx
    inx
    cpx.w wTradeParticipants
    bne ShowTradeParticipantChangesLoop17
ShowTradeParticipantChangesAt6D:
    ldy.b #$00
ShowTradeParticipantChangesLoop6F:
    phy
    lda.b #$A0
    sta.b tradeReadBits
    lda.b #$CD
    sta.b $A9
    jsr.w TradeTestBit8
    beq ShowTradeParticipantChangesAtE5
    ply
    phy
    lda.w wTradeOwners,y
    and.b #$7F
    cmp.b #$15
    bcs ShowTradeParticipantChangesAt8F
    tay
    lda.w wTradeRelations,y
    beq ShowTradeParticipantChangesAtA5
    tya
ShowTradeParticipantChangesAt8F:
    rep #$30
    and.w #$00FF
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF290B,x
    jsr.w EvaluateTradeCondition
    sep #$30
    bne ShowTradeParticipantChangesAtE5
ShowTradeParticipantChangesAtA5:
    rep #$30
    lda.w #$03FE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    lda.w #$0200
    sta.b tradeTextX
    lda.w #$014B
    jsr.w DrawTradeCaption
    lda.w #$0320
    sta.b tradeTextX
    pla
    pha
    jsr.w DrawTradeFirmName
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w WaitTradePlane
    jsr.w TradeCue1804
    lda.w #$0080
    jsr.w WaitTradeButtons
    sep #$30
ShowTradeParticipantChangesAtE5:
    ply
    iny
    cpy.b #$FF
    bne ShowTradeParticipantChangesLoop6F
    rep #$30
    lda.w #$0008
    jsr.w EvaluateTradeCondition
    beq ShowTradeParticipantChangesAt13A
    lda.w #$03FE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    lda.w #$0200
    sta.b tradeTextX
    lda.w #$014D
    jsr.w DrawTradeCaption
    lda.w wTradeQualifiedCount
    and.w #$00FF
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    lda.w #$014E
    jsr.w DrawTradeCaption
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w WaitTradePlane
    jsr.w TradeCue1804
    lda.w #$0080
    jsr.w WaitTradeButtons
ShowTradeParticipantChangesAt13A:
    sep #$30
    rts
ShowTradeParticipantChangesEnd:
.ENDS

; Perturb area growth from series 1. Fold fractional remainders into a pool.
.BANK 4 SLOT 0
.ORG $2449
.SECTION "UpdateTradeEconomy" FORCE
UpdateTradeEconomy:
    rep #$30
    stz.b settlePool
    lda.w #$0000
UpdateTradeEconomyLoop07:
    pha
    asl a
    tay
    lda.w wTradeAreaSize,y
    lsr a
    lsr a
    clc
    adc.w #$0666
    tax
    ldy.w #$0080
    jsr.w VaryTradeAmount
    ply
    phy
    sep #$30
    lda.b $01
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.w wTradeAreaLevels,y
    sta.w wTradeAreaLevels,y
    rep #$31
    lda.b $01
    and.w #$001F
    adc.b settlePool
    sta.b settlePool
    pla
    inc a
    cmp.w #$001A
    bne UpdateTradeEconomyLoop07
UpdateTradeEconomyEnd:
.ENDS

; High bit reduces level using a varied CC scale. The low seven bits
; remove a rounded proportion and feed the pool separately.
.BANK 4 SLOT 0
.ORG $2487
.SECTION "ApplyAreaLossFlags" FORCE
ApplyAreaLossFlags:
    sep #$30
    lda.b #$CC
    sta.l WRMPYA
    ldy.b #$00
ApplyAreaLossFlagsLoop0A:
    lda.w wTradeAreaFlags,y
    bpl ApplyAreaLossFlagsAt2F
    phy
    lda.w wTradeAreaLevels,y
    sta.l WRMPYB
    nop
    nop
    nop
    rep #$30
    lda.l RDMPYL
    tax
    ldy.w #$0020
    jsr.w VaryTradeAmount
    sep #$30
    ply
    lda.b $01
    sta.w wTradeAreaLevels,y
ApplyAreaLossFlagsAt2F:
    iny
    cpy.b #$1A
    bne ApplyAreaLossFlagsLoop0A
    ldy.b #$00
ApplyAreaLossFlagsLoop36:
    lda.w wTradeAreaFlags,y
    and.b #$7F
    beq ApplyAreaLossFlagsAt8C
    phy
    sta.l WRMPYA
    lda.w wTradeAreaLevels,y
    sta.l WRMPYB
    nop
    nop
    nop
    rep #$30
    lda.l RDMPYL
    pha
    tax
    ldy.w #$0080
    jsr.w VaryTradeAmount
    lda.b marketWork
    sta.l WRDIVL
    sep #$30
    lda.b #$0A
    sta.l WRDIVB
    rep #$31
    pla
    adc.w #$007F
    sep #$30
    asl a
    xba
    rol a
    ply
    phy
    eor.b #$FF
    inc a
    clc
    adc.w wTradeAreaLevels,y
    sta.w wTradeAreaLevels,y
    rep #$31
    lda.b settlePool
    adc.l RDDIVL
    sta.b settlePool
    sep #$30
    ply
ApplyAreaLossFlagsAt8C:
    iny
    cpy.b #$1A
    bne ApplyAreaLossFlagsLoop36
ApplyAreaLossFlagsEnd:
.ENDS

; Enforce the EF:23AC limit per area and return scaled excess to the pool.
.BANK 4 SLOT 0
.ORG $2518
.SECTION "CapTradeAreaLevels" FORCE
CapTradeAreaLevels:
    lda.b #$19
    sta.l WRMPYA
    rep #$30
    ldy.w #$0000
CapTradeAreaLevelsLoop0B:
    tya
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l $EF23AC,x
    cmp.w wTradeAreaLevels,y
    bcs CapTradeAreaLevelsAt47
    phy
    sec
    lda.w wTradeAreaLevels,y
    sbc.l $EF23AC,x
    sta.l WRMPYB
    lda.l $EF23AC,x
    sta.w wTradeAreaLevels,y
    rep #$30
    nop
    lda.l RDMPYL
    tax
    ldy.w #$0023
    jsr.w VaryTradeAmount
    clc
    lda.b settlePool
    adc.b marketWork
    sta.b settlePool
    ply
CapTradeAreaLevelsAt47:
    rep #$30
    iny
    cpy.w #$001A
    bne CapTradeAreaLevelsLoop0B
CapTradeAreaLevelsEnd:
.ENDS

; Apply series 19 with rounding, then add a variable contribution to the pool.
.BANK 4 SLOT 0
.ORG $2567
.SECTION "ReduceTradeAreaLevels" FORCE
ReduceTradeAreaLevels:
    sep #$30
    lda.b #$00
ReduceTradeAreaLevelsLoop04:
    pha
    tax
    asl a
    tay
    lda.w wTradeAreaLevels,x
    sta.l WRMPYA
    lda.w $46C0,y
    sta.l WRMPYB
    nop
    nop
    nop
    rep #$31
    lda.l RDMPYL
    adc.w #$0080
    xba
    and.w #$00FF
    sta.b $8C
    lda.w wTradeAreaLevels,x
    and.w #$00FF
    sec
    sbc.b $8C
    sep #$30
    sta.w wTradeAreaLevels,x
    rep #$30
    lda.l RDMPYL
    tax
    ldy.w #$0020
    jsr.w VaryTradeAmount
    lda.b marketWork
    ldx.w #$0000
    ldy.w #$000F
    jsr.w DivideTradeAmount
    clc
    lda.b settlePool
    adc.b marketWork
    sta.b settlePool
    sep #$30
    pla
    inc a
    cmp.b #$1A
    bne ReduceTradeAreaLevelsLoop04
ReduceTradeAreaLevelsEnd:
.ENDS

; Sum absolute six-byte values in firm ID order. At the first different area
; store this total, advance the area and retry the same firm. FE has area 26.
.BANK 4 SLOT 0
.ORG $25C4
.SECTION "SumAreaActivity" FORCE
SumAreaActivity:
    lda.b #$06
    sta.l WRMPYA
    rep #$30
    lda.w #$0000
    tay
SumAreaActivityLoop0C:
    stz.b settleAreaValue
    stz.b settleAreaMid
    stz.b settleAreaHigh
SumAreaActivityLoop12:
    pha
    phy
    sep #$30
    sta.l WRMPYB
    rep #$30
    asl a
    asl a
    asl a
    tax
    sep #$20
    tya
    cmp.l romFirms+$2,x
    bne SumAreaActivityAt54
    rep #$31
    lda.l RDMPYL
    tax
    lda.w wTradeFirmValuesHigh,x
    bmi SumAreaActivityAt7E
    lda.w wTradeFirmValues,x
    adc.b settleAreaValue
    sta.b settleAreaValue
    lda.w wTradeFirmValuesMid,x
    adc.b settleAreaMid
    sta.b settleAreaMid
    lda.w wTradeFirmValuesHigh,x
    adc.b settleAreaHigh
    sta.b settleAreaHigh
SumAreaActivityLoop4A:
    ply
    pla
    inc a
    cmp.w #$00FF
    bne SumAreaActivityLoop12
    pha
    phy
SumAreaActivityAt54:
    ply
    tya
    sep #$30
    sta.l WRMPYB
    rep #$30
    nop
    nop
    nop
    lda.l RDMPYL
    tax
    lda.b settleAreaValue
    sta.w wSettlementAreas,x
    lda.b settleAreaMid
    sta.w wSettlementAreasMid,x
    lda.b settleAreaHigh
    sta.w wSettlementAreasHigh,x
    iny
    pla
    cmp.w #$00FF
    bne SumAreaActivityLoop0C
    bra AllocateAreaGrowth
SumAreaActivityAt7E:
    sec
    lda.b settleAreaValue
    sbc.w wTradeFirmValues,x
    sta.b settleAreaValue
    lda.b settleAreaMid
    sbc.w wTradeFirmValuesMid,x
    sta.b settleAreaMid
    lda.b settleAreaHigh
    sbc.w wTradeFirmValuesHigh,x
    sta.b settleAreaHigh
    bra SumAreaActivityLoop4A
SumAreaActivityEnd:
.ENDS

; For each full 32 pooled units find the greatest of the first 26 sums,
; halve that sum and draw a possible level increase.
.BANK 4 SLOT 0
.ORG $265A
.SECTION "AllocateAreaGrowth" FORCE
AllocateAreaGrowth:
    lda.b settlePool
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    beq PackTradeLevels
AllocateAreaGrowthLoop09:
    pha
    stz.b settleAreaValue
    stz.b settleAreaMid
    stz.b settleAreaHigh
    ldx.w #$0000
    txy
    stx.b settleBestOffset
    sty.b settleBestArea
AllocateAreaGrowthLoop18:
    sec
    lda.b settleAreaValue
    sbc.w wSettlementAreas,x
    lda.b settleAreaMid
    sbc.w wSettlementAreasMid,x
    lda.b settleAreaHigh
    sbc.w wSettlementAreasHigh,x
    bcs AllocateAreaGrowthAt3D
    stx.b settleBestOffset
    sty.b settleBestArea
    lda.w wSettlementAreas,x
    sta.b settleAreaValue
    lda.w wSettlementAreasMid,x
    sta.b settleAreaMid
    lda.w wSettlementAreasHigh,x
    sta.b settleAreaHigh
AllocateAreaGrowthAt3D:
    inx
    inx
    inx
    inx
    inx
    inx
    iny
    cpx.w #$009C
    bne AllocateAreaGrowthLoop18
    ldx.b settleBestOffset
    lsr.w wSettlementAreasHigh,x
    ror.w wSettlementAreasMid,x
    ror.w wSettlementAreas,x
    jsr.w AdvanceTradeSeed
    clc
    adc.w #$D1EB
    bcs AllocateAreaGrowthAt6D
    sep #$20
    ldy.b settleBestArea
    lda.w wTradeAreaLevels,y
    inc a
    sta.w wTradeAreaLevels,y
    rep #$30
    pla
    dec a
    pha
AllocateAreaGrowthAt6D:
    pla
    bne AllocateAreaGrowthLoop09
AllocateAreaGrowthEnd:
.ENDS

; Clamp each to 1..15. Store even area in the low nibble.
.BANK 4 SLOT 0
.ORG $26CA
.SECTION "PackTradeLevels" FORCE
PackTradeLevels:
    sep #$30
    ldx.b #$00
PackTradeLevelsLoop04:
    lda.w wTradeAreaLevels,x
    bne PackTradeLevelsAt0B
    lda.b #$01
PackTradeLevelsAt0B:
    cmp.b #$10
    bcc PackTradeLevelsAt11
    lda.b #$0F
PackTradeLevelsAt11:
    sta.w wTradeAreaLevels,x
    inx
    cpx.b #$1A
    bne PackTradeLevelsLoop04
    ldx.b #$00
    txy
PackTradeLevelsLoop1C:
    lda.w $CCE1,x
    asl a
    asl a
    asl a
    asl a
    ora.w wTradeAreaLevels,x
    sta.w wTradePackedLevels,y
    inx
    inx
    iny
    cpy.b #$0D
    bne PackTradeLevelsLoop1C
PackTradeLevelsEnd:
.ENDS

; Add the signed total of held firms. Clamp cash to plus or minus 10 trillion.
.BANK 4 SLOT 0
.ORG $26FA
.SECTION "SettleTradeCash" FORCE
SettleTradeCash:
    rep #$31
    lda.w wTradeCash
    adc.w wTradeHeldValue
    sta.w wTradeCash
    lda.w wTradeCashMiddle
    adc.w wTradeHeldValueMid
    sta.w wTradeCashMiddle
    lda.w wTradeCashHigh
    adc.w wTradeHeldValueHigh
    sta.w wTradeCashHigh
    bpl SettleTradeCashAt48
    clc
    lda.w wTradeCash
    adc.w #$A000
    lda.w wTradeCashMiddle
    adc.w #$4E72
    lda.w wTradeCashHigh
    adc.w #$0918
    bcs RefreshTradeRelations
    lda.w #$6000
    sta.w wTradeCash
    lda.w #$B18D
    sta.w wTradeCashMiddle
    lda.w #$F6E7
    sta.w wTradeCashHigh
    bra RefreshTradeRelations
SettleTradeCashAt48:
    sec
    lda.w #$A000
    sbc.w wTradeCash
    lda.w #$4E72
    sbc.w wTradeCashMiddle
    lda.w #$0918
    sbc.w wTradeCashHigh
    bcs RefreshTradeRelations
    lda.w #$A000
    sta.w wTradeCash
    lda.w #$4E72
    sta.w wTradeCashMiddle
    lda.w #$0918
    sta.w wTradeCashHigh
SettleTradeCashEnd:
.ENDS

; Update each group retaining its reference firm, then clip the shifted
; price change to a word and store as the next base.
.BANK 4 SLOT 0
.ORG $2769
.SECTION "RefreshTradeRelations" FORCE
RefreshTradeRelations:
    sep #$30
    lda.b #$01
RefreshTradeRelationsLoop04:
    sta.w wTradeRival
    rep #$30
    and.w #$00FF
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l $EF2900,x
    tay
    lda.w wTradeRival
    cmp.w wTradeOwners,y
    bne RefreshTradeRelationsAt39
    rep #$30
    tya
    jsr.w CalculateTradeCash
    ldx.w #$0A00
    ldy.w #$0004
    jsr.w ParseTradeAmount
    ldx.w wTradeRival
    jsr.w AddRivalIncome
    jsr.w UpdateRivalRelation
RefreshTradeRelationsAt39:
    sep #$30
    lda.w wTradeRival
    inc a
    cmp.b #$15
    bne RefreshTradeRelationsLoop04
    rep #$30
    ldx.w $8201
    lda.w wPriceChangeHigh
    bpl RefreshTradeRelationsAt52
    ldx.w #$0000
    bra RefreshTradeRelationsAt5A
RefreshTradeRelationsAt52:
    and.w #$FF00
    beq RefreshTradeRelationsAt5A
    ldx.w #$FFFF
RefreshTradeRelationsAt5A:
    stx.w wTradeBaseMultiplier
    sep #$30
    rts
RefreshTradeRelationsEnd:
.ENDS

; Add each matching firm value to the three-word cash accumulator.
.BANK 4 SLOT 0
.ORG $27C9
.SECTION "AddRivalIncome" FORCE
AddRivalIncome:
    sep #$30
    lda.b #$06
    sta.l WRMPYA
    txa
    ldy.b #$00
AddRivalIncomeLoop0B:
    cmp.w wTradeOwners,y
    bne AddRivalIncomeAt38
    pha
    tya
    sta.l WRMPYB
    rep #$31
    nop
    nop
    nop
    lda.l RDMPYL
    tax
    lda.w wTradeFirmValues,x
    adc.b marketWork
    sta.b marketWork
    lda.w wTradeFirmValuesMid,x
    adc.b marketWorkMid
    sta.b marketWorkMid
    lda.w wTradeFirmValuesHigh,x
    adc.b marketWorkHigh
    sta.b marketWorkHigh
    sep #$30
    pla
AddRivalIncomeAt38:
    iny
    bne AddRivalIncomeLoop0B
    rep #$30
    rts
AddRivalIncomeEnd:
.ENDS
