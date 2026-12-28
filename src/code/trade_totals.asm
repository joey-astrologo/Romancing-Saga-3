; Filter participant IDs by relation times effective rating against 2000.
; Store the three-word sum at CDF4 and return formatted digits.
.BANK 4 SLOT 0
.ORG $0A30
.SECTION "SumParticipantFunds" FORCE
SumParticipantFunds:
    stz.b marketSum
    stz.b marketSumMid
    stz.b marketSumHigh
    sep #$30
    ldx.w wTradeParticipants
    beq SumParticipantFundsAt43
    ldx.b #$00
SumParticipantFundsLoop0F:
    phx
    lda.w wTradeParticipantIDs,x
    tax
    lda.w wTradeOwners,x
    and.b #$7F
    cmp.b #$15
    bcs AddParticipantFunds
    tay
    lda.w wTradeRelations,y
    sta.l WRMPYA
    lda.w wTradeEffectiveRating
    sta.l WRMPYB
    rep #$30
    nop
    nop
    nop
    lda.l RDMPYL
    cmp.w #$2000
    bcs AddParticipantFunds
    sep #$30
SumParticipantFundsLoop3C:
    plx
    inx
    cpx.w wTradeParticipants
    bne SumParticipantFundsLoop0F
SumParticipantFundsAt43:
    rep #$30
    lda.b marketSum
    sta.w wTradeParticipantFunds
    ldx.b marketSumMid
    stx.w $CDF6
    ldy.b marketSumHigh
    sty.w $CDF8
    jsr.w FormatTradeAmount
    rts
SumParticipantFundsEnd:
.ENDS

; Normalize the selected group and shift the scaled product by exponent minus twelve.
; Independent firms use one less bit. Return to the byte index loop.
.BANK 4 SLOT 0
.ORG $0A88
.SECTION "AddParticipantFunds" FORCE
AddParticipantFunds:
    rep #$30
    txa
    jsr.w MeasureTradeGroup
    lda.w #$0A16
    ldx.w #$0008
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    sep #$30
    lda.b $8F
    sta.l WRMPYA
    plx
    phx
    rep #$30
    lda.b marketExponent
    pha
    lda.w wTradeParticipantIDs,x
    and.w #$00FF
    tax
    phx
    lda.w wTradeOwners,x
    and.w #$007F
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l $EF2903,x
    sta.l WRMPYB
    rep #$30
    stz.b tradeValueMid
    stz.b tradeValueHigh
    lda.l RDMPYL
    sta.b tradeValue
    plx
    lda.w wTradeOwners,x
    and.w #$007F
    cmp.w #$0015
    bcc AddParticipantFundsAt5A
    pla
    dec a
    pha
AddParticipantFundsAt5A:
    pla
    sec
    sbc.w #$000C
    and.w #$00FF
    xba
    ora.w #$0006
    ldx.w #$0A16
    txy
    jsr.w ShiftTradeBytes
    clc
    lda.b tradeValue
    adc.b marketSum
    sta.b marketSum
    lda.b tradeValueMid
    adc.b marketSumMid
    sta.b marketSumMid
    lda.b tradeValueHigh
    adc.b marketSumHigh
    sta.b marketSumHigh
    sep #$30
    brl SumParticipantFundsLoop3C
AddParticipantFundsEnd:
.ENDS

; Accumulate ComputeTradeValue results backward from the end of 0C20 into CDEE.
.BANK 4 SLOT 0
.ORG $0B0D
.SECTION "SumParticipantAssets" FORCE
SumParticipantAssets:
    stz.b marketSum
    stz.b marketSumMid
    stz.b marketSumHigh
    lda.w wTradeParticipants
    and.w #$00FF
    beq SumParticipantAssetsAt2D
    tax
SumParticipantAssetsLoop0F:
    dex
    phx
    lda.w wTradeParticipantIDs,x
    jsr.w ComputeTradeValue
    clc
    lda.b tradeValue
    adc.b marketSum
    sta.b marketSum
    lda.b tradeValueMid
    adc.b marketSumMid
    sta.b marketSumMid
    lda.b tradeValueHigh
    adc.b marketSumHigh
    sta.b marketSumHigh
    plx
    bne SumParticipantAssetsLoop0F
SumParticipantAssetsAt2D:
    lda.b marketSum
    sta.w wTradeParticipantAssets
    ldx.b marketSumMid
    stx.w $CDF0
    ldy.b marketSumHigh
    sty.w $CDF2
    jsr.w FormatTradeAmount
    rts
SumParticipantAssetsEnd:
.ENDS

; Divide 0200 by the second list count. Apply its separate relation threshold of 0200.
.BANK 4 SLOT 0
.ORG $0B4D
.SECTION "SumQualifiedFunds" FORCE
SumQualifiedFunds:
    lda.w wTradeQualifiedCount
    and.w #$00FF
    tay
    lda.w #$0200
    ldx.w #$0000
    jsr.w DivideTradeAmount
    lda.b marketWork
    sta.w wTradeShare
    stz.b marketSum
    stz.b marketSumMid
    stz.b marketSumHigh
    sep #$30
    ldx.w wTradeQualifiedCount
    beq SumQualifiedFundsAt58
    ldx.b #$00
SumQualifiedFundsLoop24:
    phx
    lda.w wTradeQualifiedIds,x
    tax
    lda.w wTradeOwners,x
    and.b #$7F
    cmp.b #$15
    bcs AddQualifiedFunds
    tay
    lda.w wTradeRelations,y
    sta.l WRMPYA
    lda.w wTradeQualifiedCount
    sta.l WRMPYB
    rep #$30
    nop
    nop
    nop
    lda.l RDMPYL
    cmp.w #$0200
    bcs AddQualifiedFunds
    sep #$30
SumQualifiedFundsLoop51:
    plx
    inx
    cpx.w wTradeQualifiedCount
    bne SumQualifiedFundsLoop24
SumQualifiedFundsAt58:
    rep #$30
    lda.b marketSum
    sta.w wTradeQualifiedFunds
    ldx.b marketSumMid
    stx.w $CDEA
    ldy.b marketSumHigh
    sty.w $CDEC
    jsr.w FormatTradeAmount
    rts
SumQualifiedFundsEnd:
.ENDS

; Use exponent minus ten and accumulate the qualifying values for CDE8.
.BANK 4 SLOT 0
.ORG $0BBA
.SECTION "AddQualifiedFunds" FORCE
AddQualifiedFunds:
    rep #$30
    txa
    jsr.w MeasureTradeGroup
    lda.w #$0A16
    ldx.w #$0008
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    sep #$30
    lda.b $8F
    sta.l WRMPYA
    plx
    phx
    rep #$30
    lda.b marketExponent
    pha
    lda.w wTradeQualifiedIds,x
    and.w #$00FF
    tax
    phx
    lda.w wTradeOwners,x
    and.w #$007F
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l $EF2903,x
    sta.l WRMPYB
    rep #$30
    stz.b tradeValueMid
    stz.b tradeValueHigh
    lda.l RDMPYL
    sta.b tradeValue
    plx
    lda.w wTradeOwners,x
    and.w #$007F
    cmp.w #$0015
    bcc AddQualifiedFundsAt5A
    pla
    dec a
    pha
AddQualifiedFundsAt5A:
    pla
    sec
    sbc.w #$000A
    and.w #$00FF
    xba
    ora.w #$0006
    ldx.w #$0A16
    txy
    jsr.w ShiftTradeBytes
    clc
    lda.b tradeValue
    adc.b marketSum
    sta.b marketSum
    lda.b tradeValueMid
    adc.b marketSumMid
    sta.b marketSumMid
    lda.b tradeValueHigh
    adc.b marketSumHigh
    sta.b marketSumHigh
    sep #$30
    brl SumQualifiedFundsLoop51
AddQualifiedFundsEnd:
.ENDS

; Sum the 0B21 list in reverse order into CDE2, then format.
.BANK 4 SLOT 0
.ORG $0C3F
.SECTION "SumQualifiedAssets" FORCE
SumQualifiedAssets:
    stz.b marketSum
    stz.b marketSumMid
    stz.b marketSumHigh
    lda.w wTradeQualifiedCount
    and.w #$00FF
    beq SumQualifiedAssetsAt2D
    tax
SumQualifiedAssetsLoop0F:
    dex
    phx
    lda.w wTradeQualifiedIds,x
    jsr.w ComputeTradeValue
    clc
    lda.b tradeValue
    adc.b marketSum
    sta.b marketSum
    lda.b tradeValueMid
    adc.b marketSumMid
    sta.b marketSumMid
    lda.b tradeValueHigh
    adc.b marketSumHigh
    sta.b marketSumHigh
    plx
    bne SumQualifiedAssetsLoop0F
SumQualifiedAssetsAt2D:
    lda.b marketSum
    sta.w wTradeQualifiedAssets
    ldx.b marketSumMid
    stx.w $CDE4
    ldy.b marketSumHigh
    sty.w $CDE6
    jsr.w FormatTradeAmount
    rts
SumQualifiedAssetsEnd:
.ENDS
