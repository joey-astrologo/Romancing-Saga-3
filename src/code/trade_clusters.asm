; Reset firm output, group weights, series and cluster scratch. Iterate 64
; possible links. Dispatch index is 2 for an unassigned left end plus 4 for right.
.BANK 4 SLOT 0
.ORG $1383
.SECTION "BuildTradeClusters" FORCE
BuildTradeClusters:
    jsl.l TradeReturnLong
    rep #$30
    stz.w wTradeOutput
    lda.w #$07FE
    ldx.w #$BA00
    ldy.w #$BA01
    mvn $7E,$7E
    lda.w #$FFFF
    sta.w wTradeCluster
    lda.w #$001E
    ldx.w #$CD20
    ldy.w #$CD21
    mvn $7E,$7E
    stz.w wTradeClusterTotal
    lda.w #$003E
    ldx.w #$CD40
    ldy.w #$CD41
    mvn $7E,$7E
    stz.w wTradeGroupWeight
    lda.w #$00FE
    ldx.w #$C800
    ldy.w #$C801
    mvn $7E,$7E
    stz.w wTradeClusterFactors
    lda.w #$007E
    ldx.w #$8020
    ldy.w #$8021
    mvn $7E,$7E
    stz.w wTradeClusterRating
    lda.w #$03DE
    ldx.w #$80A0
    ldy.w #$80A1
    mvn $7E,$7E
    stz.w wTradeSeries
    lda.w #$1FFE
    ldx.w #$4000
    ldy.w #$4001
    mvn $7E,$7E
    lda.w #$CDC0
    sta.b tradeReadBits
    sep #$30
    stz.w wTradeClusterCount
    ldy.b #$00
BuildTradeClustersLoop7E:
    phy
    jsr.w TradeTestBit8
    beq BuildTradeClustersAtAC
    stz.b $8C
    pla
    pha
    asl a
    tax
    lda.l $EF2320,x
    tay
    lda.w wTradeCluster,y
    bpl BuildTradeClustersAt98
    lda.b #$02
    tsb.b $8C
BuildTradeClustersAt98:
    lda.l $EF2321,x
    tay
    lda.w wTradeCluster,y
    bpl BuildTradeClustersAtA6
    lda.b #$04
    tsb.b $8C
BuildTradeClustersAtA6:
    txy
    ldx.b $8C
    jsr (TradeClusterHandlers,x)
BuildTradeClustersAtAC:
    ply
    iny
    cpy.b #$40
    bne BuildTradeClustersLoop7E
    lda.w wTradeClusterCount
    sta.b $8C
    lda.b #$00
    tay
BuildTradeClustersEnd:
.ENDS

; For a missing ID search upward for the next used number and relabel
; all its areas. Resume after the replacement and update the working count.
.BANK 4 SLOT 0
.ORG $143D
.SECTION "CompactTradeClusters" FORCE
CompactTradeClusters:
    cmp.w wTradeCluster,y
    beq CompactTradeClustersAt34
    iny
    cpy.b #$20
    bne CompactTradeClusters
    cmp.b $8C
    beq AssignTradeSingletons
    tay
    xba
    tya
CompactTradeClustersLoop11:
    inc a
    cmp.b $8C
    beq AssignTradeSingletons
    ldy.b #$00
CompactTradeClustersLoop18:
    cmp.w wTradeCluster,y
    beq CompactTradeClustersAt24
    iny
    cpy.b #$20
    bne CompactTradeClustersLoop18
    bra CompactTradeClustersLoop11
CompactTradeClustersAt24:
    cmp.w wTradeCluster,y
    bne CompactTradeClustersAt2E
    xba
    sta.w wTradeCluster,y
    xba
CompactTradeClustersAt2E:
    iny
    cpy.b #$20
    bne CompactTradeClustersAt24
    xba
CompactTradeClustersAt34:
    inc a
    sta.w wTradeClusterCount
    ldy.b #$00
    bra CompactTradeClusters
CompactTradeClustersEnd:
.ENDS

; Give isolated areas separate clusters. Sum levels per cluster.
.BANK 4 SLOT 0
.ORG $1479
.SECTION "AssignTradeSingletons" FORCE
AssignTradeSingletons:
    ldy.b #$00
AssignTradeSingletonsLoop02:
    lda.w wTradeCluster,y
    bpl AssignTradeSingletonsAt10
    lda.w wTradeClusterCount
    sta.w wTradeCluster,y
    inc.w wTradeClusterCount
AssignTradeSingletonsAt10:
    asl a
    tax
    rep #$21
    lda.w wTradeAreaLevels,y
    and.w #$00FF
    adc.w wTradeClusterTotal,x
    sta.w wTradeClusterTotal,x
    sep #$30
    iny
    cpy.b #$20
    bne AssignTradeSingletonsLoop02
    ldx.b #$00
AssignTradeSingletonsEnd:
.ENDS

; Form rounded area shares using (level << 8) divided by cluster total,
; then halved. The divide helper supplies the zero-denominator result.
.BANK 4 SLOT 0
.ORG $14A2
.SECTION "ComputeTradeShares" FORCE
ComputeTradeShares:
    phx
    rep #$30
    lda.w wTradeCluster,x
    and.w #$00FF
    asl a
    tay
    lda.w wTradeClusterTotal,y
    tay
    lda.w $CCDF,x
    and.w #$FF00
    ldx.w #$0000
    jsr.w DivideTradeAmount
    lda.b marketWork
    lsr a
    sep #$30
    adc.b #$00
    plx
    sta.w wTradeAreaFactor,x
    inx
    cpx.b #$20
    bne ComputeTradeShares
    ldy.b #$00
ComputeTradeSharesEnd:
.ENDS

; Weight four EF:23A0 bytes per area into its cluster.
.BANK 4 SLOT 0
.ORG $14CF
.SECTION "MixTradeFactors" FORCE
MixTradeFactors:
    phy
    rep #$30
    tya
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    clc
    adc.w #$0004
    sta.b $8C
    lda.w wTradeAreaFactor,y
    sta.l WRMPYA
    lda.w wTradeCluster,y
    and.w #$00FF
    asl a
    asl a
    dec a
    tay
    sep #$20
MixTradeFactorsLoop23:
    lda.l romTradeAreas,x
    sta.l WRMPYB
    inx
    iny
    nop
    nop
    lda.l RDMPYL
    asl a
    lda.l RDMPYH
    rol a
    adc.w wTradeClusterFactors,y
    sta.w wTradeClusterFactors,y
    cpx.b $8C
    bne MixTradeFactorsLoop23
    sep #$30
    ply
    iny
    cpy.b #$20
    bne MixTradeFactors
    rep #$20
    lda.w #$80A0
    sta.b $8C
    sep #$30
    ldx.b #$00
MixTradeFactorsEnd:
.ENDS

; Accumulate each owner row against the area shares. Saturate on carry.
.BANK 4 SLOT 0
.ORG $1525
.SECTION "MixTradeRatings" FORCE
MixTradeRatings:
    phx
    lda.w wTradeAreaFactor,x
    sta.l WRMPYA
    rep #$30
    lda.w wTradeCluster,x
    and.w #$00FF
    tay
MixTradeRatingsLoop11:
    sep #$20
    lda.w wTradeRatings,x
    sta.l WRMPYB
    rep #$31
    txa
    adc.w #$0020
    tax
    lda.l RDMPYL
    adc.w #$0040
    asl a
    xba
    sep #$20
    adc.w wTradeClusterRating,y
    bcc MixTradeRatingsAt33
    lda.b #$FF
MixTradeRatingsAt33:
    sta.w wTradeClusterRating,y
    rep #$31
    tya
    adc.w #$0020
    tay
    cpx.w #$03E0
    bcc MixTradeRatingsLoop11
    sep #$30
    plx
    inx
    cpx.b #$20
    bne MixTradeRatings
MixTradeRatingsEnd:
.ENDS

; For each of 48 groups read a range from EF:1C00 and clear owner totals.
.BANK 4 SLOT 0
.ORG $156F
.SECTION "BeginTradeGroupWeights" FORCE
BeginTradeGroupWeights:
    rep #$31
    lda.w #wTradeGroups
    sta.b tradeReadBits
    lda.w #$0000
BeginTradeGroupWeightsLoop0A:
    pha
    stz.w wTradeGroupBonus
    lda.w #$001E
    ldx.w #$8480
    ldy.w #$8481
    mvn $7E,$7E
    pla
    pha
    asl a
    tax
    lda.l romGroupMembersOffsets+$2,x
    sta.b $8C
    lda.l romGroupMembersOffsets,x
    sta.b $8E
    tax
    sep #$20
    brl ApplyTradeGroupWeight
BeginTradeGroupWeightsEnd:
.ENDS

; Finish the groups, then add a baseline of sixteen per firm, capped at FF.
.BANK 4 SLOT 0
.ORG $159F
.SECTION "NextTradeWeight" FORCE
NextTradeWeight:
    rep #$30
    pla
    inc a
    cmp.w #$0030
    bne BeginTradeGroupWeightsLoop0A
    sep #$30
    ldx.b #$00
NextTradeWeightLoop0D:
    clc
    lda.w wTradeGroupWeight,x
    adc.b #$10
    bcc NextTradeWeightAt17
    lda.b #$FF
NextTradeWeightAt17:
    sta.w wTradeGroupWeight,x
    inx
    bne NextTradeWeightLoop0D
    lda.b #$00
    stz.b $8D
NextTradeWeightEnd:
.ENDS

; Multiply cluster total by four and distribute using each share.
.BANK 4 SLOT 0
.ORG $15C0
.SECTION "DistributeTradeSizes" FORCE
DistributeTradeSizes:
    sta.b $8C
    asl a
    tax
    rep #$30
    lda.w wTradeClusterTotal,x
    asl a
    asl a
    tay
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    lda.b marketWork
    sta.b $8E
    lda.b marketWorkMid
    sta.b $90
DistributeTradeSizesLoop1A:
    lda.w wTradeCluster,x
    and.w #$00FF
    cmp.b $8C
    bne DistributeTradeSizesAt3C
    phx
    lda.w wTradeAreaFactor,x
    and.w #$00FF
    tay
    lda.b $8E
    ldx.b $90
    jsr.w MultiplyTradeAmount
    plx
    txa
    asl a
    tay
    lda.b $01
    sta.w wTradeAreaSize,y
DistributeTradeSizesAt3C:
    inx
    cpx.w #$0020
    bne DistributeTradeSizesLoop1A
    sep #$30
    lda.b $8C
    inc a
    cmp.w wTradeClusterCount
    bne DistributeTradeSizes
DistributeTradeSizesEnd:
.ENDS

; Active pass fills 384 bytes by propagating the word 001F from its low byte.
; Otherwise draw one six-bit random value per entry.
.BANK 4 SLOT 0
.ORG $160C
.SECTION "FillTradeVariation" FORCE
FillTradeVariation:
    rep #$10
    ldx.w #$0000
    lda.w wTradeActive
    beq FillTradeVariationAt20
    rep #$30
    lda.w #$001F
    sta.w wTradeVariation
    lda.w #$017E
    ldx.w #$84A0
    ldy.w #$84A1
    mvn $7E,$7E
    bra RunTradeProducts
FillTradeVariationAt20:
    jsr.w AdvanceTradeSeed
    and.b #$3F
    sta.w wTradeVariation,x
    inx
    cpx.w #$0180
    bne FillTradeVariationAt20
FillTradeVariationEnd:
.ENDS

; Evaluate product IDs 1..61. Bit 7 enables the firm slot range.
; Dispatch the low even selector after all the firms for this product.
.BANK 4 SLOT 0
.ORG $163A
.SECTION "RunTradeProducts" FORCE
RunTradeProducts:
    sep #$30
    lda.b #$01
    stz.b $0D
RunTradeProductsLoop06:
    sta.b productID
    rep #$30
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    lda.l $EF3080,x
    and.w #$0080
    beq RunTradeProductsAt62
    txa
    lsr a
    lsr a
    tax
    lda.l $EF4782,x
    sta.b $8C
    lda.l $EF4780,x
    cmp.b $8C
    beq RunTradeProductsAt62
    tax
RunTradeProductsLoop2D:
    phx
    lda.l $EF4480,x
    sta.b productSlot
    lsr a
    lsr a
    lsr a
    sta.b productFirm
    tay
    lda.w wTradeOwners,y
    and.w #$00FF
    beq NextProductSlot
    lda.b productFirm
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$2,x
    and.w #$00FF
    sta.b productArea
    lda.w #$0000
    sep #$20
    brl CheckTradeProductSlot
NextProductSlot:
    rep #$30
    plx
    inx
    inx
    cpx.b $8C
    bne RunTradeProductsLoop2D
RunTradeProductsAt62:
    lda.b productID
    asl a
    asl a
    asl a
    tax
    lda.l $EF3080,x
    and.w #$001E
    tax
    jsr (TradeProductHandlers,x)
    sep #$30
    lda.b productID
    inc a
    cmp.b #$3E
    bne RunTradeProductsLoop06
    sep #$30
    rts
RunTradeProductsEnd:
.ENDS
