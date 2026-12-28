; A low is byte count and high is signed shift. X points to source, Y destination.
; For a left shift copy backward for overlap, zero the low bytes and rotate bits upward.
.BANK 4 SLOT 0
.ORG $009B
.SECTION "ShiftTradeBytes" FORCE
ShiftTradeBytes:
    sta.b marketShiftBytes
    stx.b tradeReadBits
    sty.b tradeWriteBits
    lda.b marketShiftBytes
    bmi ShiftTradeBytesRight
    xba
    and.w #$0078
    lsr a
    lsr a
    lsr a
    sta.b marketScale
    adc.b tradeWriteBits
    sta.b tradeWriteBits
    sep #$30
    lda.b marketShiftBytes
    tax
    sec
    sbc.b marketScale
    tay
    beq ShiftTradeBytesAt2C
ShiftTradeBytesLoop22:
    dex
    dey
    phy
    lda (tradeReadBits),y
    sta (tradeWriteBits),y
    ply
    bne ShiftTradeBytesLoop22
ShiftTradeBytesAt2C:
    rep #$10
    txy
    beq ShiftTradeBytesAt3C
    ldx.b tradeWriteBits
ShiftTradeBytesLoop33:
    dex
    stz.w $0000,x
    dey
    bne ShiftTradeBytesLoop33
    stx.b tradeWriteBits
ShiftTradeBytesAt3C:
    lda.b #$00
    xba
    lda.b marketShiftBits
    and.b #$07
    beq ShiftTradeBytesAt57
ShiftTradeBytesLoop45:
    pha
    ldx.b tradeWriteBits
    lda.b marketShiftBytes
    tay
    clc
ShiftTradeBytesLoop4C:
    rol.w $0000,x
    inx
    dey
    bne ShiftTradeBytesLoop4C
    pla
    dec a
    bne ShiftTradeBytesLoop45
ShiftTradeBytesAt57:
    rep #$30
    rts
ShiftTradeBytesEnd:
.ENDS

; Advance source for whole bytes, copy forward and clear high bytes.
; Rotate from the most significant end for each remaining bit.
.BANK 4 SLOT 0
.ORG $00F5
.SECTION "ShiftTradeBytesRight" FORCE
ShiftTradeBytesRight:
    ora.w #$00FF
    xba
    eor.w #$FFFF
    inc a
    lsr a
    lsr a
    lsr a
    sta.b marketScale
    clc
    adc.b tradeReadBits
    sta.b tradeReadBits
    sep #$30
    lda.b marketShiftBytes
    tax
    sec
    sbc.b marketScale
    sta.b marketScale
    ldy.b #$00
ShiftTradeBytesRightLoop1E:
    lda (tradeReadBits),y
    sta (tradeWriteBits),y
    dex
    iny
    cpy.b marketScale
    bne ShiftTradeBytesRightLoop1E
    rep #$31
    lda.b marketShiftBytes
    and.w #$00FF
    adc.b tradeWriteBits
    sta.b marketScale
    sep #$20
    txa
    beq ShiftTradeBytesRightAt40
    lda.b #$00
ShiftTradeBytesRightLoop3A:
    sta (tradeWriteBits),y
    iny
    dex
    bne ShiftTradeBytesRightLoop3A
ShiftTradeBytesRightAt40:
    lda.b #$00
    xba
    lda.b marketShiftBits
    eor.b #$FF
    inc a
    and.b #$07
    beq ShiftTradeBytesRightAt5E
ShiftTradeBytesRightLoop4C:
    pha
    ldx.b marketScale
    lda.b marketShiftBytes
    tay
    clc
ShiftTradeBytesRightLoop53:
    dex
    ror.w $0000,x
    dey
    bne ShiftTradeBytesRightLoop53
    pla
    dec a
    bne ShiftTradeBytesRightLoop4C
ShiftTradeBytesRightAt5E:
    rep #$30
    rts
ShiftTradeBytesRightEnd:
.ENDS

; Multiply X:A by unsigned Y into 02:00 using shift and add.
; Carry out of the product or a required doubling saturates at FFFFFFFF.
.BANK 4 SLOT 0
.ORG $0156
.SECTION "MultiplyTradeAmount" FORCE
MultiplyTradeAmount:
    sta.b marketWorkHigh
    stx.b marketWorkTop
    stz.b marketWork
    stz.b marketWorkMid
    clc
    tya
    beq MultiplyTradeAmountAt2A
MultiplyTradeAmountLoop0C:
    lsr a
    tay
    bcc MultiplyTradeAmountAt1F
    clc
    lda.b marketWorkHigh
    adc.b marketWork
    sta.b marketWork
    lda.b marketWorkTop
    adc.b marketWorkMid
    sta.b marketWorkMid
    bcs MultiplyTradeAmountAt2B
MultiplyTradeAmountAt1F:
    tya
    beq MultiplyTradeAmountAt2A
    asl.b marketWorkHigh
    rol.b marketWorkTop
    bcs MultiplyTradeAmountAt2B
    bra MultiplyTradeAmountLoop0C
MultiplyTradeAmountAt2A:
    rts
MultiplyTradeAmountAt2B:
    lda.w #$FFFF
    sta.b marketWork
    sta.b marketWorkMid
    bra MultiplyTradeAmountAt2A
MultiplyTradeAmountEnd:
.ENDS

; Divide X:A by Y into 02:00, leaving remainder at 06:04.
; Normalize the divisor by shifting until negative. A zero divisor returns all ones.
.BANK 4 SLOT 0
.ORG $018A
.SECTION "DivideTradeAmount" FORCE
DivideTradeAmount:
    sta.b marketWorkHigh
    stx.b marketWorkTop
    ldx.w #$0011
    tya
    beq DivideTradeAmountAt34
    bmi DivideTradeAmountAt10
DivideTradeAmountLoop0C:
    inx
    asl a
    bpl DivideTradeAmountLoop0C
DivideTradeAmountAt10:
    stz.b marketFactor
    sta.b marketFactorMid
    stz.b marketWork
    stz.b marketWorkMid
DivideTradeAmountLoop18:
    sec
    lda.b marketWorkHigh
    sbc.b marketFactor
    tay
    lda.b marketWorkTop
    sbc.b marketFactorMid
    bcc DivideTradeAmountAt28
    sty.b marketWorkHigh
    sta.b marketWorkTop
DivideTradeAmountAt28:
    rol.b marketWork
    rol.b marketWorkMid
    lsr.b marketFactorMid
    ror.b marketFactor
    dex
    bne DivideTradeAmountLoop18
DivideTradeAmountLoop33:
    rts
DivideTradeAmountAt34:
    lda.w #$FFFF
    sta.b marketWork
    sta.b marketWorkMid
    bra DivideTradeAmountLoop33
DivideTradeAmountEnd:
.ENDS

; Convert binary Y:X:A to packed decimal in 06:04:02:00.
; The three decimal weights are 1, 65536 and 4294967296. Return with decimal mode clear.
.BANK 4 SLOT 0
.ORG $01C7
.SECTION "FormatTradeAmount" FORCE
FormatTradeAmount:
    sed
    sta.b marketNumber
    stx.b marketNumberMid
    sty.b marketNumberHigh
    stz.b marketWork
    stz.b marketWorkMid
    stz.b marketWorkHigh
    stz.b marketWorkTop
    lda.w #$0001
    sta.b marketFactor
    stz.b marketFactorMid
    stz.b marketFactorHigh
    stz.b marketFactorTop
    lda.b marketNumber
    jsr.w AccumulateTradeDigits
    lda.w #$5536
    sta.b marketFactor
    lda.w #$0006
    sta.b marketFactorMid
    stz.b marketFactorHigh
    stz.b marketFactorTop
    lda.b marketNumberMid
    jsr.w AccumulateTradeDigits
    lda.w #$7296
    sta.b marketFactor
    lda.w #$9496
    sta.b marketFactorMid
    lda.w #$0042
    sta.b marketFactorHigh
    stz.b marketFactorTop
    lda.b marketNumberHigh
    jsr.w AccumulateTradeDigits
    cld
    rts
FormatTradeAmountEnd:
.ENDS

; Add successive doublings of the packed decimal weight for each set bit of A.
.BANK 4 SLOT 0
.ORG $0211
.SECTION "AccumulateTradeDigits" FORCE
AccumulateTradeDigits:
    beq AccumulateTradeDigitsAt3B
AccumulateTradeDigitsLoop02:
    lsr a
    tax
    bcc AccumulateTradeDigitsAt1F
    clc
    lda.b marketFactor
    adc.b marketWork
    sta.b marketWork
    lda.b marketFactorMid
    adc.b marketWorkMid
    sta.b marketWorkMid
    lda.b marketFactorHigh
    adc.b marketWorkHigh
    sta.b marketWorkHigh
    lda.b marketFactorTop
    adc.b marketWorkTop
    sta.b marketWorkTop
AccumulateTradeDigitsAt1F:
    clc
    lda.b marketFactor
    adc.b marketFactor
    sta.b marketFactor
    lda.b marketFactorMid
    adc.b marketFactorMid
    sta.b marketFactorMid
    lda.b marketFactorHigh
    adc.b marketFactorHigh
    sta.b marketFactorHigh
    lda.b marketFactorTop
    adc.b marketFactorTop
    sta.b marketFactorTop
    txa
    bne AccumulateTradeDigitsLoop02
AccumulateTradeDigitsAt3B:
    rts
AccumulateTradeDigitsEnd:
.ENDS

; X addresses Y packed decimal words. Shift left one digit then compare against
; doubled decimal divisors. Accumulate their binary powers at 04:02:00.
.BANK 4 SLOT 0
.ORG $024D
.SECTION "ParseTradeAmount" FORCE
ParseTradeAmount:
    stz.b marketShiftBytes
    stz.b marketScale
    stz.b marketExponent
    stz.b marketPrecision
    lda.w $0000,x
    sta.b marketShiftBytes
    dey
    beq ParseTradeAmountAt25
    lda.w $0002,x
    sta.b marketScale
    dey
    beq ParseTradeAmountAt25
    lda.w $0004,x
    sta.b marketExponent
    dey
    beq ParseTradeAmountAt25
    lda.w $0006,x
    sta.b marketPrecision
ParseTradeAmountAt25:
    ldx.w #$0004
ParseTradeAmountLoop28:
    asl.b marketShiftBytes
    rol.b marketScale
    rol.b marketExponent
    rol.b marketPrecision
    dex
    bne ParseTradeAmountLoop28
    stz.b marketWork
    stz.b marketWorkMid
    stz.b marketWorkHigh
    sed
ParseTradeAmountLoop3A:
    lda.w #$0001
    sta.b marketFactorTop
    stz.b marketNumber
    stz.b marketNumberMid
    stz.b marketNumberHigh
    lda.w #$0010
    sta.b marketWorkTop
    stz.b marketFactor
    stz.b marketFactorMid
    stz.b marketFactorHigh
    lda.b marketShiftBytes
    ora.b marketScale
    ora.b marketExponent
    ora.b marketPrecision
    bne ParseTradeAmountAt5D
    brl SubtractTradePowerAt81
ParseTradeAmountAt5D:
    sec
    lda.b marketShiftBytes
    sbc.b marketWorkTop
    lda.b marketScale
    sbc.b marketFactor
    lda.b marketExponent
    sbc.b marketFactorMid
    lda.b marketPrecision
    sbc.b marketFactorHigh
    bcc SubtractTradePower
    asl.b marketFactorTop
    rol.b marketNumber
    rol.b marketNumberMid
    clc
    lda.b marketWorkTop
    adc.b marketWorkTop
    sta.b marketWorkTop
    lda.b marketFactor
    adc.b marketFactor
    sta.b marketFactor
    lda.b marketFactorMid
    adc.b marketFactorMid
    sta.b marketFactorMid
    lda.b marketFactorHigh
    adc.b marketFactorHigh
    sta.b marketFactorHigh
    bra ParseTradeAmountAt5D
ParseTradeAmountEnd:
.ENDS

; Merge the matching bit and form half the divisor by shifting one digit then
; multiplying by five in decimal mode. Final right shift compensates for the scale.
.BANK 4 SLOT 0
.ORG $02DE
.SECTION "SubtractTradePower" FORCE
SubtractTradePower:
    lda.b marketFactorTop
    tsb.b marketWork
    lda.b marketNumber
    tsb.b marketWorkMid
    lda.b marketNumberMid
    tsb.b marketWorkHigh
    ldx.w #$0004
SubtractTradePowerLoop0F:
    lsr.b marketFactorHigh
    ror.b marketFactorMid
    ror.b marketFactor
    ror.b marketWorkTop
    dex
    bne SubtractTradePowerLoop0F
    clc
    lda.b marketWorkTop
    adc.b marketWorkTop
    sta.b marketFactorTop
    lda.b marketFactor
    adc.b marketFactor
    sta.b marketNumber
    lda.b marketFactorMid
    adc.b marketFactorMid
    sta.b marketNumberMid
    lda.b marketFactorHigh
    adc.b marketFactorHigh
    sta.b marketNumberHigh
    lda.b marketFactorTop
    adc.b marketFactorTop
    sta.b marketFactorTop
    lda.b marketNumber
    adc.b marketNumber
    sta.b marketNumber
    lda.b marketNumberMid
    adc.b marketNumberMid
    sta.b marketNumberMid
    lda.b marketNumberHigh
    adc.b marketNumberHigh
    sta.b marketNumberHigh
    lda.b marketFactorTop
    adc.b marketWorkTop
    sta.b marketWorkTop
    lda.b marketNumber
    adc.b marketFactor
    sta.b marketFactor
    lda.b marketNumberMid
    adc.b marketFactorMid
    sta.b marketFactorMid
    lda.b marketNumberHigh
    adc.b marketFactorHigh
    sta.b marketFactorHigh
    sec
    lda.b marketShiftBytes
    sbc.b marketWorkTop
    sta.b marketShiftBytes
    lda.b marketScale
    sbc.b marketFactor
    sta.b marketScale
    lda.b marketExponent
    sbc.b marketFactorMid
    sta.b marketExponent
    lda.b marketPrecision
    sbc.b marketFactorHigh
    sta.b marketPrecision
    bcc SubtractTradePowerAt81
    brl ParseTradeAmountLoop3A
SubtractTradePowerAt81:
    lsr.b marketWorkHigh
    ror.b marketWorkMid
    ror.b marketWork
    cld
    rts
SubtractTradePowerEnd:
.ENDS

; Format X:A with a zero high word. Shift the eight-byte decimal result by Y bits.
.BANK 4 SLOT 0
.ORG $0367
.SECTION "FormatShiftedTradeAmount" FORCE
FormatShiftedTradeAmount:
    phy
    ldy.w #$0000
    jsr.w FormatTradeAmount
    pla
    and.w #$00FF
    xba
    ora.w #$0008
    ldx.w #$0A00
    txy
    jsr.w ShiftTradeBytes
    rts
FormatShiftedTradeAmountEnd:
.ENDS

; Normalize the work value and the rival component. Divide by a coefficient
; from EF:2903 and adjust the exponent, then round and clamp to 1..255.
.BANK 4 SLOT 0
.ORG $037E
.SECTION "UpdateRivalRelation" FORCE
UpdateRivalRelation:
    lda.w #$0A00
    ldx.w #$0010
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    lda.b marketScale
    pha
    sec
    lda.b marketExponent
    sbc.w #$0003
    pha
    lda.w wTradeRival
    and.w #$00FF
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF2900,x
    jsr.w MeasureTradeGroup
    lda.w #$0A16
    ldx.w #$0008
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    pla
    plx
    sec
    sbc.b marketExponent
    pha
    phx
    lda.w wTradeRival
    and.w #$00FF
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    rep #$20
    lda.b $8F
    sta.l WRMPYA
    lda.l $EF2903,x
    sta.l WRMPYB
    rep #$30
    nop
    nop
    plx
    lda.l RDMPYL
    tay
    lda.w #$0000
    jsr.w DivideTradeAmount
    stz.b marketWorkHigh
    pla
    and.w #$00FF
    xba
    ora.w #$0006
    ldx.w #$0A00
    txy
    jsr.w ShiftTradeBytes
    lda.b marketWork
    lsr a
    adc.w #$0000
    sta.b marketWork
    lda.b $01
    beq UpdateRivalRelationAt8A
    lda.w #$00FF
    bra UpdateRivalRelationAt91
UpdateRivalRelationAt8A:
    ora.b marketWork
    bne UpdateRivalRelationAt91
    lda.w #$0001
UpdateRivalRelationAt91:
    sep #$30
    ldy.w wTradeRival
    sta.w wTradeRelations,y
    rep #$30
    rts
UpdateRivalRelationEnd:
.ENDS

; A points to input. Y is its bit width. Find the highest set bit, then
; extract X bits into aligned 8E:8C and keep the starting bit at 90.
.BANK 4 SLOT 0
.ORG $041A
.SECTION "NormalizeTradeValue" FORCE
NormalizeTradeValue:
    stz.b marketShiftBytes
    stz.b marketScale
    sta.b tradeReadBits
    stx.b marketPrecision
NormalizeTradeValueLoop08:
    dey
    phy
    jsr.w TradeTestBit16
    bne NormalizeTradeValueAt13
    ply
    bne NormalizeTradeValueLoop08
    phy
NormalizeTradeValueAt13:
    pla
    inc a
    sec
    sbc.b marketPrecision
    bpl NormalizeTradeValueAt1D
    lda.w #$0000
NormalizeTradeValueAt1D:
    sta.b marketExponent
    tay
NormalizeTradeValueLoop20:
    phy
    jsr.w TradeTestBit16
    clc
    beq NormalizeTradeValueAt28
    sec
NormalizeTradeValueAt28:
    ror.b marketScale
    ror.b marketShiftBytes
    ply
    iny
    dec.b marketPrecision
    bne NormalizeTradeValueLoop20
    rts
NormalizeTradeValueEnd:
.ENDS

; Use signed Mode 7 partial products with 6D and 4E. Add 3039 with the
; original carry sequence, writing the next two seed words. Restore DB and P.
.BANK 4 SLOT 0
.ORG $044D
.SECTION "AdvanceTradeSeed" FORCE
AdvanceTradeSeed:
    php
    phb
    sep #$20
    lda.b #$00
    pha
    plb
    lda.b tradeSeedLo
    sta.w M7A
    lda.b tradeSeedLoHigh
    sta.w M7A
    lda.b #$6D
    sta.w M7B
    lda.w $2134
    sta.b marketShiftBytes
    lda.w $2135
    sta.b marketShiftBits
    lda.w $2136
    sta.b marketScale
    lda.b #$4E
    sta.w M7B
    clc
    lda.w $2134
    adc.b marketShiftBits
    sta.b marketShiftBits
    lda.w $2135
    adc.b marketScale
    sta.b marketScale
    lda.w $2136
    adc.b #$00
    sta.b $8F
    lda.b tradeSeedHi
    sta.w M7A
    lda.b tradeSeedHiHigh
    sta.w M7A
    lda.b #$6D
    sta.w M7B
    lda.w $2134
    adc.b marketScale
    sta.b marketScale
    lda.w $2135
    adc.b $8F
    sta.b $8F
    lda.b #$4E
    sta.w M7B
    clc
    lda.w $2134
    adc.b $8F
    sta.b $8F
    rep #$21
    lda.b marketShiftBytes
    adc.w #$0039
    sta.b tradeSeedLo
    lda.b marketScale
    adc.w #$0030
    sta.b tradeSeedHi
    plb
    plp
    rts
AdvanceTradeSeedEnd:
.ENDS

; X is the basis and Y the spread. Scale the signed seed byte by Y, bias
; by 4000 and multiply the basis by the resulting byte before shifting right seven.
.BANK 4 SLOT 0
.ORG $04CB
.SECTION "VaryTradeAmount" FORCE
VaryTradeAmount:
    php
    phb
    phx
    sep #$20
    lda.b #$00
    pha
    plb
    jsr.w AdvanceTradeSeed
    lda.b tradeSeedHi
    bpl VaryTradeAmountAt13
    eor.b #$FF
    inc a
VaryTradeAmountAt13:
    rep #$20
    and.w #$00FF
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    lda.b tradeSeedHi
    and.w #$0080
    beq VaryTradeAmountAt2D
    lda.b marketWork
    eor.w #$FFFF
    inc a
    sta.b marketWork
VaryTradeAmountAt2D:
    clc
    lda.b marketWork
    adc.w #$4000
    sep #$20
    asl a
    xba
    rol a
    rep #$30
    and.w #$00FF
    tay
    pla
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    sep #$20
    lda.b marketWork
    asl a
    lda.b $01
    rol a
    sta.b marketWork
    lda.b marketWorkMid
    rol a
    sta.b $01
    lda.b #$00
    rol a
    sta.b marketWorkMid
    plb
    plp
    rts
VaryTradeAmountEnd:
.ENDS
