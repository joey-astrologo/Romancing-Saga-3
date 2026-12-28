; Reuse the area scratch buffer for product bases. Initialize the change
; accumulator from FA91 shifted eight. Iterate products with a sorted modifier list.
.BANK 4 SLOT 0
.ORG $1C3D
.SECTION "BuildTradePrices" FORCE
BuildTradePrices:
    jsl.l TradeReturnLong
    rep #$30
    stz.w wPriceBases
    lda.w #$01FE
    ldx.w #$8000
    ldy.w #$8001
    mvn $7E,$7E
    stz.w wTradeAreaFlags
    lda.w #$001E
    ldx.w #$CD00
    ldy.w #$CD01
    mvn $7E,$7E
    stz.b priceModifier
    stz.w wPriceChange
    stz.w wPriceChangeHigh
    lda.w wTradeBaseMultiplier
    sta.w $8201
    lda.w #$0001
BuildTradePricesLoop35:
    sta.b priceID
    asl a
    asl a
    asl a
    tax
    bra SetTradePriceBase
BuildTradePricesLoop3D:
    ldx.b priceModifier
    lda.l $EF27A0,x
    and.w #$00FF
    cmp.b priceID
    bne BuildTradePricesAt4E
    inc.b priceModifier
    inc.b priceModifier
BuildTradePricesAt4E:
    lda.b priceID
    inc a
    cmp.w #$003E
    bne BuildTradePricesLoop35
    sep #$30
    rts
BuildTradePricesEnd:
.ENDS

; Bit 5 enables the shifted decimal base times a scaled multiplier.
; Bit 6 permits a signed change from the first 26 outputs during an inactive pass.
.BANK 4 SLOT 0
.ORG $1C96
.SECTION "SetTradePriceBase" FORCE
SetTradePriceBase:
    lda.l $EF3080,x
    bit.w #$0020
    beq SetTradePriceBaseAt5B
    pha
    phx
    sep #$20
    lda.l $EF3081,x
    sta.l WRMPYA
    lda.w $CDC9
    sta.l WRMPYB
    rep #$30
    lda.l $EF3082,x
    tay
    lda.w #$0001
    ldx.w #$0000
    jsr.w FormatShiftedTradeAmount
    ldx.w #$0A00
    ldy.w #$0003
    jsr.w ParseTradeAmount
    lda.l RDMPYL
    lsr a
    lsr a
    lsr a
    lsr a
    bne SetTradePriceBaseAt42
    lda.w #$0001
SetTradePriceBaseAt42:
    tay
    lda.b marketWork
    ldx.b marketWorkMid
    jsr.w MultiplyTradeAmount
    lda.b priceID
    asl a
    asl a
    tay
    lda.b marketWork
    sta.w wPriceBases,y
    lda.b marketWorkMid
    sta.w wPriceBasesHigh,y
    plx
    pla
SetTradePriceBaseAt5B:
    bit.w #$0040
    beq BuildTradePricesLoop3D
    lda.w wTradeActive
    and.w #$00FF
    bne StageTradeSupply
    lda.l $EF3083,x
    and.w #$00FF
    beq StageTradeSupply
    phx
    stz.b $90
    bit.w #$0080
    beq SetTradePriceBaseAt82
    ora.w #$FF00
    sta.b $90
    eor.w #$FFFF
    inc a
SetTradePriceBaseAt82:
    pha
    stz.b $8C
    stz.b $8E
    lda.b priceID
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #$001A
SetTradePriceBaseLoop93:
    clc
    lda.b $8C
    adc.w wTradeSeries,x
    sta.b $8C
    lda.b $8E
    adc.w #$0000
    sta.b $8E
    inx
    inx
    dey
    bne SetTradePriceBaseLoop93
    lda.b $8C
    ldx.b $8E
    ply
    jsr.w MultiplyTradeAmount
    lda.b $90
    bpl SetTradePriceBaseAtD0
    lda.b marketWork
    eor.w #$FFFF
    sta.b marketWork
    lda.b marketWorkMid
    eor.w #$FFFF
    sta.b marketWorkMid
    clc
    lda.b marketWork
    adc.w #$0001
    sta.b marketWork
    lda.b marketWorkMid
    adc.w #$0000
    sta.b marketWorkMid
SetTradePriceBaseAtD0:
    clc
    lda.w wPriceChange
    adc.b marketWork
    sta.w wPriceChange
    lda.w wPriceChangeHigh
    adc.b marketWorkMid
    sta.w wPriceChangeHigh
    plx
SetTradePriceBaseEnd:
.ENDS

; Copy series twelve to eleven. Otherwise copy the selected series to scratch
; before overwriting its entries with price indices.
.BANK 4 SLOT 0
.ORG $1D78
.SECTION "StageTradeSupply" FORCE
StageTradeSupply:
    lda.b priceID
    cmp.w #$000C
    bne StageTradeSupplyAt15
    lda.w #$003F
    ldx.w #$42C0
    ldy.w #$4300
    mvn $7E,$7E
    bra StageTradeSupplyAt44
StageTradeSupplyAt15:
    lda.l $EF3080,x
    bit.w #$0020
    beq StageTradeSupplyAt44
    lda.b priceID
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    adc.w #$4000
    tax
    ldy.w #$8204
    lda.w #$003F
    mvn $7E,$7E
    lda.b priceID
    asl a
    asl a
    asl a
    tax
    lda.l $EF3080,x
    and.w #$0001
    beq PriceByArea
    bra PriceByCluster
StageTradeSupplyAt44:
    brl BuildTradePricesLoop3D
StageTradeSupplyEnd:
.ENDS

; Evaluate and store one price at a time in area order.
.BANK 4 SLOT 0
.ORG $1DBF
.SECTION "PriceByArea" FORCE
PriceByArea:
    stz.b $1C
    stz.b priceOffset
    lda.w #$0000
PriceByAreaLoop07:
    sta.b priceArea
    stz.b priceTotal
    jsr.w AddTradeDemand
    jsr.w CalculateTradeIndex
    jsr.w StoreTradeIndex
    inc.b priceOffset
    inc.b priceOffset
    lda.b priceArea
    inc a
    cmp.w #$001A
    bne PriceByAreaLoop07
    bra StageTradeSupplyAt44
PriceByAreaEnd:
.ENDS

; Sum demand across member areas, calculate once, then broadcast to all members.
.BANK 4 SLOT 0
.ORG $1DE1
.SECTION "PriceByCluster" FORCE
PriceByCluster:
    stz.b $1C
    stz.b priceOffset
    lda.w #$0000
    sep #$30
PriceByClusterLoop09:
    stz.b priceTotal
    stz.b $21
    ldx.b #$00
PriceByClusterLoop0F:
    cmp.w wTradeCluster,x
    bne PriceByClusterAt21
    pha
    phx
    rep #$30
    stx.b priceArea
    jsr.w AddTradeDemand
    sep #$30
    plx
    pla
PriceByClusterAt21:
    inx
    cpx.b #$1A
    bne PriceByClusterLoop0F
    pha
    rep #$30
    jsr.w CalculateTradeIndex
    sep #$30
    pla
    ldx.b #$00
PriceByClusterLoop31:
    cmp.w wTradeCluster,x
    bne PriceByClusterAt43
    pha
    phx
    rep #$30
    stx.b priceArea
    jsr.w StoreTradeIndex
    sep #$30
    plx
    pla
PriceByClusterAt43:
    inx
    cpx.b #$1A
    bne PriceByClusterLoop31
    inc.b priceOffset
    inc.b priceOffset
    inc a
    cmp.w wTradeClusterCount
    bne PriceByClusterLoop09
    rep #$30
    bra StageTradeSupplyAt44
PriceByClusterEnd:
.ENDS

; Adjust the level and scale by EF:348E. Optional area byte either
; doubles demand on an ID match or supplies a multiplier with five fractional bits.
.BANK 4 SLOT 0
.ORG $1E37
.SECTION "AddTradeDemand" FORCE
AddTradeDemand:
    lda.b priceID
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.b priceArea
    stz.b priceDemand
    sep #$20
    lda.w wTradeAreaLevels,y
    clc
    adc.l $EF348F,x
    bmi AddTradeDemandAt2E
    sta.l WRMPYA
    lda.l $EF348E,x
    sta.l WRMPYB
    rep #$30
    nop
    nop
    nop
    lda.l RDMPYL
    sta.b priceDemand
AddTradeDemandAt2E:
    rep #$30
    ldx.b priceModifier
    lda.l $EF27A0,x
    and.w #$00FF
    cmp.b priceID
    bne AddTradeDemandAt86
    lda.b priceArea
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $8C
    lda.l $EF27A1,x
    tay
    and.w #$001F
    ora.b $8C
    tax
    tya
    bit.w #$0080
    beq AddTradeDemandAt66
    lda.l romTradeAreas,x
    and.w #$00FF
    cmp.b priceID
    bne AddTradeDemandAt86
    asl.b priceDemand
    bra AddTradeDemandAt86
AddTradeDemandAt66:
    lda.l romTradeAreas,x
    and.w #$00FF
    tay
    lda.b priceDemand
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    asl.b marketWork
    rol.b marketWorkMid
    asl.b marketWork
    rol.b marketWorkMid
    asl.b marketWork
    rol.b marketWorkMid
    lda.b $01
    sta.b priceDemand
AddTradeDemandAt86:
    lda.b priceTotal
    clc
    adc.b priceDemand
    bcc AddTradeDemandAt90
    lda.w #$FFFF
AddTradeDemandAt90:
    sta.b priceTotal
    rts
AddTradeDemandEnd:
.ENDS

; Compare adjusted demand to supply, recording special flags for 9 and 11.
; Average supply with the scaled demand. Center the ratio on 128, apply
; product sensitivity to the deviation and constrain the result to 1..3FFF.
.BANK 4 SLOT 0
.ORG $1ECA
.SECTION "CalculateTradeIndex" FORCE
CalculateTradeIndex:
    lda.b priceID
    asl a
    asl a
    asl a
    tax
    lda.l $EF3087,x
    and.w #$00FF
    tay
    lda.b priceTotal
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    lda.b marketWork
    xba
    asl a
    lda.b $01
    rol a
    sta.b priceDemand
    stz.b priceFlags
    ldy.b priceOffset
    cmp.w wPriceSupply,y
    bcc CalculateTradeIndexAt60
    ldy.b priceOffset
    lda.w wPriceSupply,y
    sta.b $8C
    lsr a
    sta.w wPriceSupply,y
    lda.b priceID
    cmp.w #$0009
    bne CalculateTradeIndexAt56
    lda.b $8D
    lsr a
    tax
    lda.b $8D
    lsr a
    lda.b $8B
    and.w #$FF00
    ror a
    ldy.b priceDemand
    jsr.w DivideTradeAmount
    lda.w #$007F
    sec
    sbc.b marketWork
    sta.b priceFlags
    bra CalculateTradeIndexAt60
CalculateTradeIndexAt56:
    cmp.w #$000B
    bne CalculateTradeIndexAt60
    lda.w #$0080
    sta.b priceFlags
CalculateTradeIndexAt60:
    lda.b priceID
    asl a
    asl a
    asl a
    tax
    phx
    lda.l $EF3086,x
    and.w #$00FF
    tay
    lda.b priceTotal
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    ldy.b priceOffset
    lda.w wPriceSupply,y
    clc
    adc.b $01
    ror a
    sta.w wPriceSupply,y
    bne CalculateTradeIndexAtA9
    plx
    phx
    lda.l $EF3086,x
    and.w #$00FF
    tay
    lda.w #$8000
    ldx.w #$0000
    jsr.w DivideTradeAmount
    lda.b marketWork
    clc
    adc.w #$0080
    sta.b priceIndex
    lda.b marketWorkMid
    adc.w #$0000
    sta.b priceIndexHigh
    bra CalculateTradeIndexAtD3
CalculateTradeIndexAtA9:
    tay
    lda.b priceTotal
    clc
    adc.b $01
    sta.b marketWork
    lda.w #$0000
    adc.w #$0000
    sta.b marketWorkMid
    lda.b $01
    tax
    lda.b marketWork
    and.w #$00FF
    xba
    jsr.w DivideTradeAmount
    lda.b marketWorkMid
    lsr a
    sta.b priceIndexHigh
    lda.b marketWork
    ror a
    sta.b priceIndex
    lsr.b priceIndexHigh
    ror.b priceIndex
CalculateTradeIndexAtD3:
    plx
    lda.l $EF3085,x
    and.w #$00FF
    tay
    sec
    lda.b priceIndex
    sbc.w #$0080
    sta.b priceIndex
    lda.b priceIndexHigh
    sbc.w #$0000
    sta.b priceIndexHigh
    sta.b $8C
    bpl CalculateTradeIndexAt108
    eor.w #$FFFF
    sta.b priceIndexHigh
    lda.b priceIndex
    eor.w #$FFFF
    sta.b priceIndex
    clc
    adc.w #$0001
    sta.b priceIndex
    lda.b priceIndexHigh
    adc.w #$0000
    sta.b priceIndexHigh
CalculateTradeIndexAt108:
    lda.b priceIndex
    ldx.b priceIndexHigh
    jsr.w MultiplyTradeAmount
    lda.b $01
    sta.b priceIndex
    lda.b $03
    and.w #$00FF
    sta.b priceIndexHigh
    lda.b $8C
    bpl CalculateTradeIndexAt139
    lda.b priceIndexHigh
    eor.w #$FFFF
    sta.b priceIndexHigh
    lda.b priceIndex
    eor.w #$FFFF
    sta.b priceIndex
    clc
    adc.w #$0001
    sta.b priceIndex
    lda.b priceIndexHigh
    adc.w #$0000
    sta.b priceIndexHigh
CalculateTradeIndexAt139:
    clc
    lda.b priceIndex
    adc.w #$0080
    sta.b priceIndex
    lda.b priceIndexHigh
    adc.w #$0000
    sta.b priceIndexHigh
    ora.b priceIndex
    bne CalculateTradeIndexAt14E
    inc.b priceIndex
CalculateTradeIndexAt14E:
    lda.b priceIndex
    and.w #$C000
    ora.b priceIndexHigh
    beq CalculateTradeIndexAt15E
    lda.w #$3FFF
    sta.b priceIndex
    stz.b priceIndexHigh
CalculateTradeIndexAt15E:
    rts
CalculateTradeIndexEnd:
.ENDS

; Write the word at (product * 32 + area) * 2. Merge this area's flags.
.BANK 4 SLOT 0
.ORG $2029
.SECTION "StoreTradeIndex" FORCE
StoreTradeIndex:
    lda.b priceID
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.b priceArea
    asl a
    tax
    lda.b priceIndex
    sta.w wTradeSeries,x
    sep #$30
    ldx.b priceArea
    lda.w wTradeAreaFlags,x
    ora.b priceFlags
    sta.w wTradeAreaFlags,x
    rep #$30
    rts
StoreTradeIndexEnd:
.ENDS
