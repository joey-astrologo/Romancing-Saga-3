; Save the candidate ID then evaluate byte 3 of its eight-byte EF:0080 record.
.BANK 4 SLOT 0
.ORG $074E
.SECTION "CheckLocalFirm" FORCE
CheckLocalFirm:
    sta.b marketFactor
    rep #$30
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$3,x
    jsr.w EvaluateTradeCondition
    sep #$30
    rts
CheckLocalFirmEnd:
.ENDS

; Scan condition and owner pairs from EF:5500. For grouped owners 1..20
; require a nonzero relation. Other matched IDs return immediately.
.BANK 4 SLOT 0
.ORG $0763
.SECTION "FindTradeOwner" FORCE
FindTradeOwner:
    and.w #$00FF
    asl a
    tax
    lda.l $EF5D00,x
    tax
FindTradeOwnerLoop0A:
    phx
    lda.l $EF5500,x
    jsr.w EvaluateTradeCondition
    bne FindTradeOwnerAt19
    plx
FindTradeOwnerLoop15:
    inx
    inx
    bra FindTradeOwnerLoop0A
FindTradeOwnerAt19:
    plx
    lda.l $EF5501,x
    and.w #$00FF
    beq FindTradeOwnerAt32
    cmp.w #$0015
    bcs FindTradeOwnerAt32
    tay
    lda.w wTradeRelations,y
    and.w #$00FF
    beq FindTradeOwnerLoop15
    tya
FindTradeOwnerAt32:
    rts
FindTradeOwnerEnd:
.ENDS

; Multiply the firm coefficient by the working weight and global multiplier.
; Format the product shifted by the second record byte, with a minimum of one.
.BANK 4 SLOT 0
.ORG $0796
.SECTION "ScaleFirmWeight" FORCE
ScaleFirmWeight:
    and.w #$00FF
    tay
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l $EF0A80,x
    sta.l WRMPYA
    lda.w wTradeWeights,y
    sta.l WRMPYB
    rep #$30
    lda.l $EF0A81,x
    pha
    lda.l RDMPYL
    ldx.w #$0000
    ldy.w wTradeMultiplier
    jsr.w MultiplyTradeAmount
    lda.b marketWorkMid
    bne ScaleFirmWeightAt35
    lda.w #$0001
ScaleFirmWeightAt35:
    ldx.w #$0000
    ply
    jsr.w FormatShiftedTradeAmount
    rts
ScaleFirmWeightEnd:
.ENDS

; Convert the weighted amount to binary and keep eight significant bits.
; Bit 8 requests the variable factor at EF:0A83 before restoring scale.
.BANK 4 SLOT 0
.ORG $07D3
.SECTION "EstimateTradeBid" FORCE
EstimateTradeBid:
    pha
    jsr.w ScaleFirmWeight
    ldx.w #$0A00
    ldy.w #$0004
    jsr.w ParseTradeAmount
    lda.w #$0A00
    ldx.w #$0008
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    sep #$20
    lda.b $8F
    sta.l WRMPYA
    rep #$30
    pla
    ldx.b marketExponent
    phx
    pha
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l $EF0A82,x
    sta.l WRMPYB
    rep #$30
    pla
    bit.w #$0100
    bne EstimateTradeBidAt4C
    lda.l RDMPYL
    sta.b marketWork
    stz.b marketWorkMid
    bra EstimateTradeBidAt64
EstimateTradeBidAt4C:
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF0A83,x
    and.w #$00FF
    tay
    lda.l RDMPYL
    tax
    jsr.w VaryTradeAmount
EstimateTradeBidAt64:
    stz.b marketWorkHigh
    sec
    pla
    sbc.w #$000A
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
    rts
EstimateTradeBidEnd:
.ENDS

; FF sums all held firms. For grouped owners accumulate all matching bytes.
; Independent owners use the single firm. Return binary at 16 and packed decimal at 00.
.BANK 4 SLOT 0
.ORG $0856
.SECTION "MeasureTradeGroup" FORCE
MeasureTradeGroup:
    stz.b tradeValue
    stz.b tradeValueMid
    stz.b tradeValueHigh
    stz.b marketValueTop
    stz.b marketCompanies
    and.w #$00FF
    cmp.w #$00FF
    bne MeasureTradeGroupAt2C
    sep #$30
    ldy.b #$00
MeasureTradeGroupLoop16:
    lda.w wTradeOwners,y
    bpl MeasureTradeGroupAt25
    phy
    rep #$30
    tya
    jsr.w AddFirmWeight
    sep #$30
    ply
MeasureTradeGroupAt25:
    iny
    bne MeasureTradeGroupLoop16
    rep #$30
    bra MeasureTradeGroupAt58
MeasureTradeGroupAt2C:
    tay
    lda.w wTradeOwners,y
    and.w #$007F
    cmp.w #$0015
    bcs MeasureTradeGroupAt54
    sep #$30
    ldy.b #$00
MeasureTradeGroupLoop3C:
    cmp.w wTradeOwners,y
    bne MeasureTradeGroupAt4D
    pha
    phy
    rep #$30
    tya
    jsr.w AddFirmWeight
    sep #$30
    ply
    pla
MeasureTradeGroupAt4D:
    iny
    bne MeasureTradeGroupLoop3C
    rep #$30
    bra MeasureTradeGroupAt58
MeasureTradeGroupAt54:
    tya
    jsr.w AddFirmWeight
MeasureTradeGroupAt58:
    ldx.w #$0A16
    ldy.w #$0004
    jsr.w ParseTradeAmount
    lda.b marketWork
    ldx.b tradeValue
    sta.b tradeValue
    stx.b marketWork
    lda.b marketWorkMid
    ldx.b tradeValueMid
    sta.b tradeValueMid
    stx.b marketWorkMid
    lda.b marketWorkHigh
    ldx.b tradeValueHigh
    sta.b tradeValueHigh
    stx.b marketWorkHigh
    ldx.b marketValueTop
    stz.b marketValueTop
    stx.b marketWorkTop
    rts
MeasureTradeGroupEnd:
.ENDS

; Add four packed words with decimal carry and count the firm.
.BANK 4 SLOT 0
.ORG $08D6
.SECTION "AddFirmWeight" FORCE
AddFirmWeight:
    jsr.w ScaleFirmWeight
    sed
    clc
    lda.b tradeValue
    adc.b marketWork
    sta.b tradeValue
    lda.b tradeValueMid
    adc.b marketWorkMid
    sta.b tradeValueMid
    lda.b tradeValueHigh
    adc.b marketWorkHigh
    sta.b tradeValueHigh
    lda.b marketValueTop
    adc.b marketWorkTop
    sta.b marketValueTop
    cld
    inc.b marketCompanies
    rts
AddFirmWeightEnd:
.ENDS

; FF uses the saved cash words. Grouped owners combine relation, coefficient
; and normalized assets. Independent owners follow the individual scale path.
.BANK 4 SLOT 0
.ORG $08F7
.SECTION "CalculateTradeCash" FORCE
CalculateTradeCash:
    and.w #$00FF
    cmp.w #$00FF
    bne CalculateTradeCashAt15
    lda.w wTradeCash
    ldx.w wTradeCashMiddle
    ldy.w wTradeCashHigh
    jsr.w FormatTradeAmount
    rts
CalculateTradeCashAt15:
    tay
    lda.w wTradeOwners,y
    and.w #$007F
    cmp.w #$0015
    bcs CalculateTradeCashAt7B
    pha
    tya
    jsr.w MeasureTradeGroup
    pla
    tay
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.w wTradeRelations,y
    sta.l WRMPYA
    lda.l $EF2903,x
    sta.l WRMPYB
    rep #$30
    lda.w #$0A16
    ldx.w #$0010
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    lda.b marketExponent
    pha
    lda.l RDMPYL
    ldx.w #$0000
    ldy.b marketScale
    jsr.w MultiplyTradeAmount
    stz.b marketWorkHigh
    pla
    sec
    sbc.w #$000C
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
    rts
CalculateTradeCashAt7B:
    pha
    tya
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l $EF0A80,x
    sta.l WRMPYA
    lda.w wTradeWeights,y
    sta.l WRMPYB
    rep #$30
    ply
    lda.l $EF0A81,x
    pha
    tya
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF2903,x
    and.w #$00FF
    tay
    lda.w wTradeMultiplier
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    lda.l RDMPYL
    tay
    lda.b marketWork
    xba
    asl a
    lda.b $01
    rol a
    pha
    lda.b $03
    and.w #$00FF
    rol a
    tax
    pla
    jsr.w MultiplyTradeAmount
    lda.b marketWorkMid
    ldx.w #$0000
    ply
    jsr.w FormatShiftedTradeAmount
    rts
CalculateTradeCashEnd:
.ENDS
