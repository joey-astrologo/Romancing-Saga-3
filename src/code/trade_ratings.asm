; Sum signed firm adjustments for FA49 bits 0..254 and shift right twice
; with sign extension. Add to FA69 and clamp to 0..255 in CDDE and FAA9.
.BANK 4 SLOT 0
.ORG $1097
.SECTION "RateTradeHoldings" FORCE
RateTradeHoldings:
    lda.w #wTradeHoldings
    sta.b tradeReadBits
    stz.b $8C
    ldy.w #$0000
RateTradeHoldingsLoop0A:
    phy
    jsr.w TradeTestBit16
    beq RateTradeHoldingsAt2A
    pla
    pha
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$4,x
    and.w #$00FF
    bit.w #$0080
    beq RateTradeHoldingsAt25
    ora.w #$FF00
RateTradeHoldingsAt25:
    clc
    adc.b $8C
    sta.b $8C
RateTradeHoldingsAt2A:
    ply
    iny
    cpy.w #$00FF
    bne RateTradeHoldingsLoop0A
    lda.b $8C
    pha
    asl a
    pla
    ror a
    pha
    asl a
    pla
    ror a
    sta.b $8C
    clc
    lda.w wTradeRating
    and.w #$00FF
    adc.b $8C
    bpl RateTradeHoldingsAt4B
    lda.w #$0000
RateTradeHoldingsAt4B:
    bit.w #$FF00
    beq RateTradeHoldingsAt53
    lda.w #$00FF
RateTradeHoldingsAt53:
    sep #$30
    sta.w wTradeEffectiveRating
    sta.w wTradeSavedRating
    rep #$30
    rts
RateTradeHoldingsEnd:
.ENDS

; Unpack thirteen low-first nibble pairs to 26 levels and leave six zeros.
.BANK 4 SLOT 0
.ORG $10F5
.SECTION "PrepareTradeRatings" FORCE
PrepareTradeRatings:
    rep #$30
    stz.w wTradeAreaLevels
    lda.w #$001E
    ldx.w #$CCE0
    ldy.w #$CCE1
    mvn $7E,$7E
    sep #$30
    ldx.b #$00
    txy
PrepareTradeRatingsLoop16:
    lda.w wTradePackedLevels,x
    and.b #$0F
    sta.w wTradeAreaLevels,y
    iny
    lda.w wTradePackedLevels,x
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w wTradeAreaLevels,y
    iny
    inx
    cpx.b #$0D
    bne PrepareTradeRatingsLoop16
    rep #$30
    ldy.w #$0000
PrepareTradeRatingsEnd:
.ENDS

; Build 32 area factors from EF:23A5 minus four times level. Initialize
; player and group rows. Boost each home using the factor and an extra twelve.
.BANK 4 SLOT 0
.ORG $1129
.SECTION "SeedAreaRatings" FORCE
SeedAreaRatings:
    tya
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.w wTradeAreaLevels,y
    asl a
    asl a
    eor.b #$FF
    inc a
    clc
    adc.l $EF23A5,x
    sta.w wTradeAreaFactor,y
    rep #$30
    iny
    cpy.w #$0020
    bne SeedAreaRatings
    stz.w wTradeWeights
    lda.w #$00FE
    ldx.w #$B900
    ldy.w #$B901
    mvn $7E,$7E
    stz.w wTradeRatings
    lda.w #$03DE
    ldx.w #$C900
    ldy.w #$C901
    mvn $7E,$7E
    jsr.w RateTradeHoldings
    sep #$30
    lda.w wTradeEffectiveRating
    ldx.b #$00
SeedAreaRatingsLoop49:
    sta.w wTradeRatings,x
    inx
    cpx.b #$20
    bne SeedAreaRatingsLoop49
    lda.w wTradeHome
    and.b #$1F
    tax
    phx
    lda.w wTradeAreaFactor,x
    tay
    rep #$30
    lda.w wTradeRating
    and.w #$00FF
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    sep #$30
    plx
    lda.w wTradeRatings,x
    clc
    adc.b $01
    bcs SeedAreaRatingsAt79
    adc.b #$0C
    bcc SeedAreaRatingsAt7B
SeedAreaRatingsAt79:
    lda.b #$FF
SeedAreaRatingsAt7B:
    sta.w wTradeRatings,x
    ldy.b #$00
SeedAreaRatingsLoop80:
    lda.w wTradeRelationBase,y
    beq SeedAreaRatingsAtE9
    phy
    rep #$30
    tya
    asl a
    asl a
    asl a
    asl a
    tax
    asl a
    tay
    sep #$20
    lda.l $EF2905,x
    sta.b $8C
    phx
    ldx.w #$0020
SeedAreaRatingsLoop9C:
    sta.w $C920,y
    iny
    dex
    bne SeedAreaRatingsLoop9C
    rep #$30
    plx
    lda.l $EF2900,x
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$2,x
    and.w #$00FF
    tax
    sta.b $8E
    tya
    clc
    adc.b $8E
    pha
    lda.w wTradeAreaFactor,x
    and.w #$00FF
    tay
    lda.b $8C
    and.w #$00FF
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    sep #$20
    plx
    lda.w wTradeRatings,x
    clc
    adc.b $01
    bcs SeedAreaRatingsAtE1
    adc.b #$0C
    bcc SeedAreaRatingsAtE3
SeedAreaRatingsAtE1:
    lda.b #$FF
SeedAreaRatingsAtE3:
    sta.w wTradeRatings,x
    sep #$30
    ply
SeedAreaRatingsAtE9:
    iny
    cpy.b #$14
    bne SeedAreaRatingsLoop80
    ldy.b #$14
SeedAreaRatingsLoopF0:
    phy
    rep #$30
    tya
    asl a
    asl a
    asl a
    asl a
    tax
    asl a
    tay
    sep #$20
    lda.l $EF2905,x
    ldx.w #$0020
SeedAreaRatingsLoop104:
    sta.w $C920,y
    iny
    dex
    bne SeedAreaRatingsLoop104
    sep #$30
    ply
    iny
    cpy.b #$1E
    bne SeedAreaRatingsLoopF0
    rep #$30
    stz.w wTradeMultiplier
    ldy.w #$0000
SeedAreaRatingsEnd:
.ENDS

; Filter the 26 levels with EF:23AD predicates. Multiply sum by 32,
; add the saved base and saturate on carry.
.BANK 4 SLOT 0
.ORG $1244
.SECTION "SumTradeLevels" FORCE
SumTradeLevels:
    phy
    tya
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF23AD,x
    jsr.w EvaluateTradeCondition
    beq SumTradeLevelsAt20
    ply
    phy
    lda.w wTradeAreaLevels,y
    and.w #$00FF
    clc
    adc.w wTradeMultiplier
    sta.w wTradeMultiplier
SumTradeLevelsAt20:
    ply
    iny
    cpy.w #$001A
    bne SumTradeLevels
    lda.w wTradeMultiplier
    asl a
    asl a
    asl a
    asl a
    asl a
    adc.w wTradeBaseMultiplier
    bcc SumTradeLevelsAt37
    lda.w #$FFFF
SumTradeLevelsAt37:
    sta.w wTradeMultiplier
    sep #$30
    ldy.b #$00
SumTradeLevelsEnd:
.ENDS

; Apply contributions for all nonzero owners, including the high bit.
.BANK 4 SLOT 0
.ORG $1282
.SECTION "WeighPresentFirms" FORCE
WeighPresentFirms:
    lda.w wTradeOwners,y
    beq CheckTradeLinks
    jsr.w WeighTradeFirm
WeighPresentFirmsEnd:
.ENDS

; Build a 64-bit edge mask from the EF:22E0 rule IDs.
.BANK 4 SLOT 0
.ORG $128A
.SECTION "CheckTradeLinks" FORCE
CheckTradeLinks:
    iny
    bne WeighPresentFirms
    rep #$30
    stz.w wTradeLinks
    stz.w wTradeLinks1
    stz.w wTradeLinks2
    stz.w wTradeLinks3
    lda.w #$CDC0
    sta.b tradeWriteBits
    ldx.w #$0000
CheckTradeLinksLoop19:
    phx
    lda.l $EF22E0,x
    jsr.w EvaluateTradeCondition
    beq CheckTradeLinksAt28
    ply
    phy
    jsr.w TradeSetBit16
CheckTradeLinksAt28:
    plx
    inx
    cpx.w #$0040
    bne CheckTradeLinksLoop19
    sep #$30
    rts
CheckTradeLinksEnd:
.ENDS

; Clamp level plus signed offset at zero, multiply by the firm coefficient
; and divide by four. Cap at FF. Add the scaled weight to the area rating,
; mapping held firms to player row zero. Signed reductions use plain subtraction.
.BANK 4 SLOT 0
.ORG $12BC
.SECTION "WeighTradeFirm" FORCE
WeighTradeFirm:
    rep #$30
    phy
    tya
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$2,x
    and.w #$00FF
    tay
    phy
    sep #$20
    lda.w wTradeAreaLevels,y
    clc
    adc.l romFirms+$7,x
    bpl WeighTradeFirmAt1F
    lda.b #$00
WeighTradeFirmAt1F:
    rep #$30
    and.w #$00FF
    tay
    lda.l romFirms+$6,x
    and.w #$00FF
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    lda.b marketWork
    lsr a
    lsr a
    bit.w #$FF00
    beq WeighTradeFirmAt3E
    lda.w #$00FF
WeighTradeFirmAt3E:
    sep #$20
    plx
    ply
    sta.w wTradeWeights,y
    rep #$30
    pha
    phx
    phy
    tay
    lda.w wTradeAreaFactor,x
    and.w #$00FF
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    ply
    lda.w wTradeOwners,y
    and.w #$00FF
    bit.w #$0080
    beq WeighTradeFirmAt66
    lda.w #$0000
WeighTradeFirmAt66:
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $8C
    pla
    ora.b $8C
    tax
    sep #$20
    clc
    lda.w wTradeRatings,x
    adc.b $01
    bcc WeighTradeFirmAt7D
    lda.b #$FF
WeighTradeFirmAt7D:
    sta.w wTradeRatings,x
    rep #$30
    pla
    phy
    tax
    tya
    txy
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l romFirms+$5,x
    pha
    bpl WeighTradeFirmAt97
    eor.b #$FF
    inc a
WeighTradeFirmAt97:
    rep #$30
    and.w #$00FF
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    lsr.b marketWork
    lsr.b marketWork
    sep #$20
    pla
    rep #$30
    bpl WeighTradeFirmAtB5
    lda.w wTradeMultiplier
    sec
    sbc.b marketWork
    bra WeighTradeFirmAtC0
WeighTradeFirmAtB5:
    lda.w wTradeMultiplier
    clc
    adc.b marketWork
    bcc WeighTradeFirmAtC0
    lda.w #$FFFF
WeighTradeFirmAtC0:
    sta.w wTradeMultiplier
    ply
    sep #$30
    rts
WeighTradeFirmEnd:
.ENDS
