; Relabel every member of the right cluster with the left ID.
.BANK 4 SLOT 0
.ORG $17DD
.SECTION "MergeTradeClusters" FORCE
MergeTradeClusters:
    tyx
    lda.l $EF2320,x
    tay
    lda.w wTradeCluster,y
    xba
    lda.l $EF2321,x
    tay
    lda.w wTradeCluster,y
    ldy.b #$00
MergeTradeClustersLoop14:
    cmp.w wTradeCluster,y
    bne MergeTradeClustersAt1E
    xba
    sta.w wTradeCluster,y
    xba
MergeTradeClustersAt1E:
    iny
    cpy.b #$20
    bne MergeTradeClustersLoop14
    rts
MergeTradeClustersEnd:
.ENDS

; Copy the right ID to the free left end.
.BANK 4 SLOT 0
.ORG $1801
.SECTION "AttachLeftArea" FORCE
AttachLeftArea:
    tyx
    lda.l $EF2320,x
    tay
    lda.l $EF2321,x
    tax
    lda.w wTradeCluster,x
    sta.w wTradeCluster,y
    rts
AttachLeftAreaEnd:
.ENDS

; Copy the left ID to the free right end.
.BANK 4 SLOT 0
.ORG $1813
.SECTION "AttachRightArea" FORCE
AttachRightArea:
    tyx
    lda.l $EF2321,x
    tay
    lda.l $EF2320,x
    tax
    lda.w wTradeCluster,x
    sta.w wTradeCluster,y
    rts
AttachRightAreaEnd:
.ENDS

; Allocate the next ID and assign it to both endpoints.
.BANK 4 SLOT 0
.ORG $1825
.SECTION "PairTradeAreas" FORCE
PairTradeAreas:
    tyx
    lda.l $EF2320,x
    tay
    lda.l $EF2321,x
    tax
    lda.w wTradeClusterCount
    sta.w wTradeCluster,x
    sta.w wTradeCluster,y
    inc.w wTradeClusterCount
    rts
PairTradeAreasEnd:
.ENDS

; First sum member bonuses by owner. Unless the group bit is enabled,
; quarter the player bonus. Add to each eligible firm with saturation.
.BANK 4 SLOT 0
.ORG $183D
.SECTION "ApplyTradeGroupWeight" FORCE
ApplyTradeGroupWeight:
    lda.b #$00
    xba
    phx
    lda.l romGroupMembers,x
    tax
    lda.w wTradeOwners,x
    beq ApplyTradeGroupWeightAt27
    bpl ApplyTradeGroupWeightAt12
    lda.b #$00
ApplyTradeGroupWeightAt12:
    tay
    rep #$30
    txa
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l $EF0A8C,x
    adc.w wTradeGroupBonus,y
    sta.w wTradeGroupBonus,y
ApplyTradeGroupWeightAt27:
    plx
    inx
    cpx.b $8C
    bne ApplyTradeGroupWeight
    rep #$30
    ply
    phy
    jsr.w TradeTestBit16
    sep #$20
    bne ApplyTradeGroupWeightAt3E
    lsr.w wTradeGroupBonus
    lsr.w wTradeGroupBonus
ApplyTradeGroupWeightAt3E:
    lda.b #$00
    xba
    ldx.b $8E
ApplyTradeGroupWeightLoop43:
    phx
    lda.l romGroupMembers,x
    tax
    lda.w wTradeOwners,x
    beq ApplyTradeGroupWeightAt65
    bpl ApplyTradeGroupWeightAt52
    lda.b #$00
ApplyTradeGroupWeightAt52:
    cmp.b #$15
    bcs ApplyTradeGroupWeightAt65
    tay
    lda.w wTradeGroupBonus,y
    clc
    adc.w wTradeGroupWeight,x
    bcc ApplyTradeGroupWeightAt62
    lda.b #$FF
ApplyTradeGroupWeightAt62:
    sta.w wTradeGroupWeight,x
ApplyTradeGroupWeightAt65:
    plx
    inx
    cpx.b $8C
    bne ApplyTradeGroupWeightLoop43
    brl NextTradeWeight
ApplyTradeGroupWeightEnd:
.ENDS

; High bit set selects an EF:4880 condition and fallback amount.
; Otherwise read amount from the second EF:3C80 slot byte.
.BANK 4 SLOT 0
.ORG $18AB
.SECTION "CheckTradeProductSlot" FORCE
CheckTradeProductSlot:
    ldx.b productSlot
    lda.l $EF3C80,x
    bpl CheckTradeProductSlotAt24
    and.b #$7F
    tax
    lda.l $EF4882,x
    phx
    rep #$30
    jsr.w EvaluateTradeCondition
    sep #$20
    bne CheckTradeProductSlotAt23
    plx
    lda.l $EF4881,x
    bne CheckTradeProductSlotAt2A
    brl NextProductSlot
CheckTradeProductSlotAt23:
    plx
CheckTradeProductSlotAt24:
    ldx.b productSlot
    lda.l $EF3C81,x
CheckTradeProductSlotAt2A:
    rep #$30
    and.w #$00FF
    sta.b $8E
    ldy.b productSlot
    lda.b productID
    asl a
    asl a
    asl a
    tax
    lda.l $EF3080,x
    and.w #$0040
    bne VaryTradeProduct
    lda.b $8E
    asl a
    asl a
    asl a
    asl a
    sta.b productAmount
    stz.b productAmountHigh
    brl ApplyTradeProductFactors
CheckTradeProductSlotEnd:
.ENDS

; Combine firm and product variation around 63. Scale the deviation by
; record byte 4, add 1000 hex and apply to the weighted amount.
.BANK 4 SLOT 0
.ORG $18FA
.SECTION "VaryTradeProduct" FORCE
VaryTradeProduct:
    sep #$20
    ldx.b productFirm
    lda.w wTradeVariation,x
    ldx.b productID
    clc
    adc.w wTradeItemVariation,x
    adc.b #$C1
    sta.b $92
    bpl VaryTradeProductAt16
    eor.b #$FF
    inc a
VaryTradeProductAt16:
    rep #$30
    and.w #$00FF
    tay
    lda.b productID
    asl a
    asl a
    asl a
    tax
    lda.l $EF3084,x
    and.w #$00FF
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    lda.b $92
    and.w #$0080
    beq VaryTradeProductAt3E
    lda.b marketWork
    eor.w #$FFFF
    inc a
    sta.b marketWork
VaryTradeProductAt3E:
    lda.b marketWork
    clc
    adc.w #$1000
    bpl VaryTradeProductAt49
    lda.w #$0000
VaryTradeProductAt49:
    tay
    sep #$20
    ldx.b productFirm
    lda.w wTradeWeights,x
    sta.l WRMPYA
    lda.b $8E
    sta.l WRMPYB
    rep #$30
    ldx.w #$0000
    nop
    lda.l RDMPYL
    jsr.w MultiplyTradeAmount
    lda.b $01
    sta.b productAmount
    lda.b $03
    and.w #$00FF
    sta.b productAmountHigh
    lsr.b productAmountHigh
    ror.b productAmount
    lsr.b productAmountHigh
    ror.b productAmount
    lsr.b productAmountHigh
    ror.b productAmount
    lsr.b productAmountHigh
    ror.b productAmount
VaryTradeProductEnd:
.ENDS

; Test EF:3480 coefficients in order. Each active stage calls ScaleTradeProduct.
; Sources include earlier series, levels, multiplier, area size and owner ratings.
.BANK 4 SLOT 0
.ORG $197D
.SECTION "ApplyTradeProductFactors" FORCE
ApplyTradeProductFactors:
    lda.b productID
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF3481,x
    and.w #$00FF
    beq ApplyTradeProductFactorsAt75
    phx
    sep #$20
    sta.l WRMPYA
    ldy.b productArea
    lda.w wTradeAreaFactor,y
    sta.l WRMPYB
    rep #$30
    lda.w wTradeCluster,y
    and.w #$00FF
    asl a
    sta.b $8E
    lda.l $EF3480,x
    and.w #$00FF
    xba
    lsr a
    lsr a
    ora.b $8E
    tay
    lda.w wTradeSeries,y
    tay
    ldx.w #$0000
    lda.l RDMPYL
    jsr.w MultiplyTradeAmount
    plx
    phx
    lda.l $EF3481,x
    and.w #$FF00
    clc
    adc.b marketWork
    sta.b marketWork
    lda.w #$0000
    adc.b marketWorkMid
    sta.b marketWorkMid
    and.w #$FFF0
    beq ApplyTradeProductFactorsAt6A
    lda.w #$FFFF
    sta.b marketWork
    lda.w #$000F
    sta.b marketWorkMid
ApplyTradeProductFactorsAt6A:
    lda.b marketWork
    xba
    asl a
    lda.b $01
    rol a
    jsr.w ScaleTradeProduct
    plx
ApplyTradeProductFactorsAt75:
    lda.l $EF3483,x
    and.w #$00FF
    beq ApplyTradeProductFactorsAtB8
    phx
    sep #$20
    pha
    pla
    sta.b $8E
    bpl ApplyTradeProductFactorsAt8A
    eor.b #$FF
    inc a
ApplyTradeProductFactorsAt8A:
    sta.l WRMPYA
    lda.l $EF3484,x
    ldy.b productArea
    clc
    adc.w wTradeAreaLevels,y
    pha
    eor.b $8E
    sta.b $8E
    pla
    bpl ApplyTradeProductFactorsAtA3
    eor.b #$FF
    inc a
ApplyTradeProductFactorsAtA3:
    sta.l WRMPYB
    rep #$30
    lda.w #$0000
    ldx.b $8D
    bmi ApplyTradeProductFactorsAtB4
    lda.l RDMPYL
ApplyTradeProductFactorsAtB4:
    jsr.w ScaleTradeProduct
    plx
ApplyTradeProductFactorsAtB8:
    lda.l $EF3485,x
    and.w #$00FF
    beq ApplyTradeProductFactorsAt105
    phx
    sep #$20
    pha
    pla
    sta.b $8F
    bpl ApplyTradeProductFactorsAtCD
    eor.b #$FF
    inc a
ApplyTradeProductFactorsAtCD:
    tay
    lda.l $EF3486,x
    rep #$30
    bit.w #$0080
    beq ApplyTradeProductFactorsAtDC
    ora.w #$FF00
ApplyTradeProductFactorsAtDC:
    sta.b $90
    lda.w $CDC9
    and.w #$00FF
    adc.b $90
    pha
    eor.b $8E
    sta.b $8E
    pla
    bpl ApplyTradeProductFactorsAtF2
    eor.w #$FFFF
    inc a
ApplyTradeProductFactorsAtF2:
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    lda.b marketWork
    ldx.b $8E
    bpl ApplyTradeProductFactorsAt101
    lda.w #$0000
ApplyTradeProductFactorsAt101:
    jsr.w ScaleTradeProduct
    plx
ApplyTradeProductFactorsAt105:
    lda.l $EF3487,x
    and.w #$00FF
    beq ApplyTradeProductFactorsAt13E
    phx
    tay
    sep #$20
    stz.b $8F
    lda.l $EF3488,x
    sta.b $8E
    bpl ApplyTradeProductFactorsAt11E
    dec.b $8F
ApplyTradeProductFactorsAt11E:
    lda.b productArea
    asl a
    tax
    lda.w $4041,x
    rep #$31
    adc.b $8E
    sta.b $8E
    bpl ApplyTradeProductFactorsAt132
    lda.w #$0000
    bra ApplyTradeProductFactorsAt13A
ApplyTradeProductFactorsAt132:
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    lda.b marketWork
ApplyTradeProductFactorsAt13A:
    jsr.w ScaleTradeProduct
    plx
ApplyTradeProductFactorsAt13E:
    lda.l $EF3489,x
    and.w #$00FF
    beq ApplyTradeProductFactorsAt197
    phx
    sep #$20
    sta.b $8F
    bit.b #$80
    beq ApplyTradeProductFactorsAt153
    eor.b #$FF
    inc a
ApplyTradeProductFactorsAt153:
    sta.l WRMPYA
    ldy.b productArea
    lda.w wTradeAreaFactor,y
    sta.l WRMPYB
    lda.w wTradeCluster,y
    asl a
    tax
    rep #$30
    ldy.w $4080,x
    lda.l RDMPYL
    xba
    and.w #$00FF
    tax
    lda.l RDMPYL
    and.w #$00FF
    xba
    jsr.w MultiplyTradeAmount
    lda.b marketWorkMid
    lsr a
    lsr a
    ldx.b $8E
    bpl ApplyTradeProductFactorsAt18A
    eor.w #$FFFF
    inc a
ApplyTradeProductFactorsAt18A:
    clc
    adc.w #$0080
    bpl ApplyTradeProductFactorsAt193
    lda.w #$0000
ApplyTradeProductFactorsAt193:
    jsr.w ScaleTradeProduct
    plx
ApplyTradeProductFactorsAt197:
    lda.l $EF348A,x
    and.w #$00FF
    beq ApplyTradeProductFactorsAt219
    phx
    tay
    ldx.b productFirm
    lda.w wTradeOwners,x
    and.w #$00FF
    bit.w #$0080
    beq ApplyTradeProductFactorsAt1B2
    lda.w #$0000
ApplyTradeProductFactorsAt1B2:
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $8E
    ora.b productArea
    tax
    lda.w $C8FF,x
    and.w #$FF00
    sta.l WRDIVL
    ldx.b productArea
    lda.w wTradeCluster,x
    and.w #$001F
    ora.b $8E
    tax
    lda.w wTradeClusterRating,x
    and.w #$00FF
    lsr a
    eor.w #$FFFF
    inc a
    clc
    adc.w #$00E0
    sep #$20
    sta.l WRDIVB
    rep #$30
    jsr.w EmptyC4Task
    nop
    lda.l RDDIVL
    sec
    sbc.w #$0154
    sta.b $8E
    bpl ApplyTradeProductFactorsAt1FC
    eor.w #$FFFF
    inc a
ApplyTradeProductFactorsAt1FC:
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    lda.b $01
    ldx.b $8E
    bpl ApplyTradeProductFactorsAt20C
    eor.w #$FFFF
    inc a
ApplyTradeProductFactorsAt20C:
    clc
    adc.w #$0080
    bpl ApplyTradeProductFactorsAt215
    lda.w #$0000
ApplyTradeProductFactorsAt215:
    jsr.w ScaleTradeProduct
    plx
ApplyTradeProductFactorsAt219:
    lda.l $EF348B,x
    bit.w #$0080
    bne StoreTradeProduct
    and.w #$0003
    sta.b $8E
    lda.b productArea
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.b $8E
    tax
    lda.l romTradeAreas,x
    and.w #$00FF
    jsr.w ScaleTradeProduct
    sep #$30
    ldy.b productArea
    lda.w wTradeCluster,y
    asl a
    asl a
    ora.b $8E
    tay
    lda.w wTradeClusterFactors,y
    rep #$30
    jsr.w ScaleTradeProduct
ApplyTradeProductFactorsEnd:
.ENDS

; Apply the group weight and save one output per firm slot. Bit 6 requests
; accumulation in the series, with bit 0 selecting cluster versus area.
.BANK 4 SLOT 0
.ORG $1BCC
.SECTION "StoreTradeProduct" FORCE
StoreTradeProduct:
    ldy.b productFirm
    lda.w wTradeGroupWeight,y
    and.w #$00FF
    xba
    tay
    lda.b productAmount
    ldx.b productAmountHigh
    jsr.w MultiplyTradeAmount
    lda.b marketWorkMid
    sta.b productAmount
    ldy.b productSlot
    sta.w wTradeOutput,y
    lda.b productID
    asl a
    asl a
    asl a
    tax
    asl a
    asl a
    sta.b $8E
    lda.l $EF3080,x
    bit.w #$0040
    beq StoreTradeProductAt54
    bit.w #$0001
    beq StoreTradeProductAt40
    ldy.b productArea
    lda.w wTradeCluster,y
    and.w #$00FF
    ora.b $8E
    asl a
    tay
    bra StoreTradeProductAt46
StoreTradeProductAt40:
    lda.b productArea
    ora.b $8E
    asl a
    tay
StoreTradeProductAt46:
    lda.w wTradeSeries,y
    clc
    adc.b productAmount
    bcc StoreTradeProductAt51
    lda.w #$FFFF
StoreTradeProductAt51:
    sta.w wTradeSeries,y
StoreTradeProductAt54:
    brl NextProductSlot
StoreTradeProductEnd:
.ENDS

; Multiply 16:14 by A, shift right seven and retain the low 24 bits.
.BANK 4 SLOT 0
.ORG $1C23
.SECTION "ScaleTradeProduct" FORCE
ScaleTradeProduct:
    tay
    lda.b productAmount
    ldx.b productAmountHigh
    jsr.w MultiplyTradeAmount
    lda.b marketWork
    xba
    asl a
    lda.b $01
    rol a
    sta.b productAmount
    lda.b $03
    and.w #$00FF
    rol a
    sta.b productAmountHigh
    rts
ScaleTradeProductEnd:
.ENDS
