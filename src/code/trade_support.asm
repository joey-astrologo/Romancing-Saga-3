; Continuation of the alternate vector setup. Blank display, disable transfers,
; initialize sound and loop over the trade entry indefinitely. No caller established.
.BANK 4 SLOT 0
.ORG $42B2
.SECTION "StartStandaloneTrade" FORCE
StartStandaloneTrade:
    lda.b #$80
    sta.w INIDISP
    stz.w NMITIMEN
    stz.w MDMAEN
    stz.w HDMAEN
    lda.b #$01
    sta.w MEMSEL
    jsl.l BootstrapApu
    lda.b #$53
    sta.l $7EF546
    tax
    lda.b #$10
    jsr.w SendTradeCommand
StartStandaloneTradeLoop23:
    jsl.l EnterTradeEngine
    bra StartStandaloneTradeLoop23
StartStandaloneTradeEnd:
.ENDS

; Clear the firm selection page.
.BANK 4 SLOT 0
.ORG $42DB
.SECTION "ClearTradeSupport" FORCE
ClearTradeSupport:
    php
    rep #$30
    stz.w wTradeSupportMask
    lda.w #$00FE
    ldx.w #$1020
    ldy.w #$1021
    mvn $7E,$7E
    plp
    rts
ClearTradeSupportEnd:
.ENDS

; Try three group IDs from the sixteen-byte firm descriptor. Skip unlocked
; or ineligible groups. Combine random byte with member weights including
; the candidate. On reaching 256 set the bit. Otherwise return FFFF at 08.
.BANK 4 SLOT 0
.ORG $42EF
.SECTION "TryTradeGroupUnlock" FORCE
TryTradeGroupUnlock:
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #$0003
TryTradeGroupUnlockLoop0B:
    phy
    phx
    lda.l $EF0A89,x
    bit.w #$0080
    bne TryTradeGroupUnlockAt35
    and.w #$00FF
    sta.b $08
    tay
    lda.w #wTradeGroups
    sta.b tradeReadBits
    jsr.w TradeTestBit16
    bne TryTradeGroupUnlockAt35
    lda.b $08
    asl a
    tax
    lda.l $EF1C70,x
    jsr.w EvaluateTradeCondition
    beq TryTradeGroupUnlockAt35
    bra TryTradeGroupUnlockAt42
TryTradeGroupUnlockAt35:
    plx
    ply
    inx
    dey
    bne TryTradeGroupUnlockLoop0B
    lda.w #$FFFF
    sta.b $08
    bra TryTradeGroupUnlockAtA4
TryTradeGroupUnlockAt42:
    lda.w #wTradeHoldings
    sta.b tradeReadBits
    jsr.w AdvanceTradeSeed
    and.w #$00FF
    sta.b $0A
    lda.b $08
    asl a
    tax
    lda.l romGroupMembersOffsets+$2,x
    sta.b $0C
    lda.l romGroupMembersOffsets,x
    tax
TryTradeGroupUnlockLoop5E:
    phx
    lda.l romGroupMembers,x
    and.w #$00FF
    pha
    tay
    jsr.w TradeTestBit16
    bne TryTradeGroupUnlockAt78
    pla
    sep #$20
    cmp.w wTradeFirm
    rep #$30
    bne TryTradeGroupUnlockAt89
    pha
TryTradeGroupUnlockAt78:
    pla
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF0A88,x
    and.w #$00FF
    adc.b $0A
    sta.b $0A
TryTradeGroupUnlockAt89:
    plx
    inx
    cpx.b $0C
    bne TryTradeGroupUnlockLoop5E
    lda.b $0A
    cmp.w #$0100
    bcs TryTradeGroupUnlockAt98
    bra TryTradeGroupUnlockAt35
TryTradeGroupUnlockAt98:
    pla
    pla
    lda.w #wTradeGroups
    sta.b tradeWriteBits
    ldy.b $08
    jsr.w TradeSetBit16
TryTradeGroupUnlockAtA4:
    rts
TryTradeGroupUnlockEnd:
.ENDS

; Mark bit 5 for group members with owner Y. Values at least 31 select
; held firms by sign bit instead.
.BANK 4 SLOT 0
.ORG $4394
.SECTION "SelectTradeSupport" FORCE
SelectTradeSupport:
    and.w #$00FF
    cmp.w #$0030
    bcs SelectTradeSupportAt53
    asl a
    tax
    lda.l romGroupMembersOffsets+$2,x
    sta.b marketWork
    lda.l romGroupMembersOffsets,x
    tax
    tya
    and.w #$00FF
    sep #$20
    cmp.b #$1F
    bcs SelectTradeSupportAt3C
    sta.b marketWorkMid
SelectTradeSupportLoop21:
    lda.l romGroupMembers,x
    tay
    lda.w wTradeOwners,y
    cmp.b marketWorkMid
    bne SelectTradeSupportAt35
    lda.w wTradeSupportMask,y
    ora.b #$20
    sta.w wTradeSupportMask,y
SelectTradeSupportAt35:
    inx
    cpx.b marketWork
    bne SelectTradeSupportLoop21
    bra SelectTradeSupportAt53
SelectTradeSupportAt3C:
    lda.l romGroupMembers,x
    tay
    lda.w wTradeOwners,y
    bpl SelectTradeSupportAt4E
    lda.w wTradeSupportMask,y
    ora.b #$20
    sta.w wTradeSupportMask,y
SelectTradeSupportAt4E:
    inx
    cpx.b marketWork
    bne SelectTradeSupportAt3C
SelectTradeSupportAt53:
    rep #$30
    rts
SelectTradeSupportEnd:
.ENDS

; Combine selected nonnegative flags by successively multiplying by
; (127 - flag) / 128. For two or more return the complement after scaling.
.BANK 4 SLOT 0
.ORG $43EA
.SECTION "EstimateSupportRisk" FORCE
EstimateSupportRisk:
    lda.w #$01FF
    sta.b $0C
    stz.b $0E
    ldy.w #$0000
EstimateSupportRiskLoop0A:
    lda.w wTradeSupportMask,y
    bit.w #$0020
    beq EstimateSupportRiskAt41
    lda.w wTradeFirmFlags,y
    bit.w #$0080
    bne EstimateSupportRiskAt41
    phy
    sep #$31
    inc.b $0E
    lda.b #$80
    sbc.w wTradeFirmFlags,y
    rep #$30
    and.w #$00FF
    tay
    lda.b $0C
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    lda.b marketWork
    ldx.b marketWorkMid
    ldy.w #$0080
    jsr.w DivideTradeAmount
    lda.b marketWork
    sta.b $0C
    ply
EstimateSupportRiskAt41:
    iny
    cpy.w #$00FF
    bne EstimateSupportRiskLoop0A
    lda.w #$0080
    ldx.b $0E
    cpx.w #$0002
    bcc EstimateSupportRiskAt5B
    lsr.b $0C
    lsr.b $0C
    sec
    lda.w #$007F
    sbc.b $0C
EstimateSupportRiskAt5B:
    sta.b $0C
    rts
EstimateSupportRiskEnd:
.ENDS

; Roll each selected firm. On loss set the high flag, clear its holding,
; accumulate the packed amount and record the selection ordinal in A120.
; Otherwise increase risk up to 7F.
.BANK 4 SLOT 0
.ORG $4448
.SECTION "ResolveTradeSupport" FORCE
ResolveTradeSupport:
    stz.b tradeValue
    stz.b tradeValueMid
    stz.b tradeValueHigh
    stz.b marketValueTop
    sep #$30
    stz.b $1E
    ldy.b #$00
ResolveTradeSupportLoop0E:
    phy
    lda.w wTradeSupportMask,y
    bit.b #$20
    beq ResolveTradeSupportAt80
    inc.b $1E
    lda.w wTradeFirmFlags,y
    bmi ResolveTradeSupportAt80
    jsr.w AdvanceTradeSeed
    and.b #$7F
    clc
    adc.w wTradeFirmFlags,y
    bmi ResolveTradeSupportAt44
    rep #$30
    tya
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.w wTradeFirmFlags,y
    adc.l $EF0A87,x
    bpl ResolveTradeSupportAt3D
    lda.b #$7F
ResolveTradeSupportAt3D:
    sta.w wTradeFirmFlags,y
    sep #$30
    bra ResolveTradeSupportAt80
ResolveTradeSupportAt44:
    lda.b #$80
    sta.w wTradeFirmFlags,y
    rep #$30
    phy
    lda.w #wTradeHoldings
    sta.b tradeWriteBits
    jsr.w TradeClearBit16
    pla
    jsr.w ScaleFirmWeight
    sed
    clc
    lda.b marketWork
    adc.b tradeValue
    sta.b tradeValue
    lda.b marketWorkMid
    adc.b tradeValueMid
    sta.b tradeValueMid
    lda.b marketWorkHigh
    adc.b tradeValueHigh
    sta.b tradeValueHigh
    lda.b marketWorkTop
    adc.b marketValueTop
    sta.b marketValueTop
    cld
    lda.w #$A120
    sta.b tradeWriteBits
    sep #$30
    ldy.b $1E
    dey
    jsr.w TradeSetBit8
ResolveTradeSupportAt80:
    ply
    iny
    cpy.b #$FF
    bne ResolveTradeSupportLoop0E
    rep #$30
    rts
ResolveTradeSupportEnd:
.ENDS

; Test direct group membership or three IDs for the requested firm.
; Sum variable bids for selected firms, then normalize and scale the total.
.BANK 4 SLOT 0
.ORG $44D1
.SECTION "EstimateSupportAmount" FORCE
EstimateSupportAmount:
    pha
    and.w #$FF00
    sta.b $22
    pla
    bit.w #$0400
    bne EstimateSupportAmountAt12
    phx
    jsr.w FindSupportTarget
    bra EstimateSupportAmountAt38
EstimateSupportAmountAt12:
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    tax
    phx
    lda.l $EF0A89,x
    jsr.w FindSupportTarget
    bne EstimateSupportAmountAt38
    plx
    phx
    lda.l $EF0A8A,x
    jsr.w FindSupportTarget
    bne EstimateSupportAmountAt38
    plx
    phx
    lda.l $EF0A8B,x
    jsr.w FindSupportTarget
EstimateSupportAmountAt38:
    plx
    sta.b $1E
    stz.b $20
    stz.b tradeValue
    stz.b tradeValueMid
    stz.b tradeValueHigh
    stz.b marketValueTop
    ldy.w #$0000
EstimateSupportAmountLoop48:
    lda.w wTradeSupportMask,y
    bit.w #$0020
    beq EstimateSupportAmountAt8F
    lda.w wTradeFirmFlags,y
    bit.w #$0080
    bne EstimateSupportAmountAt8F
    phy
    inc.b $20
    tya
    asl a
    asl a
    asl a
    asl a
    tax
    clc
    lda.l $EF0A85,x
    and.w #$00FF
    adc.b $1E
    sta.b $1E
    tya
    ora.b $22
    jsr.w EstimateTradeBid
    sed
    clc
    lda.b marketWork
    adc.b tradeValue
    sta.b tradeValue
    lda.b marketWorkMid
    adc.b tradeValueMid
    sta.b tradeValueMid
    lda.b marketWorkHigh
    adc.b tradeValueHigh
    sta.b tradeValueHigh
    lda.b marketWorkTop
    adc.b marketValueTop
    sta.b marketValueTop
    cld
    ply
EstimateSupportAmountAt8F:
    iny
    cpy.w #$00FF
    bne EstimateSupportAmountLoop48
    lda.b $22
    bit.w #$0400
    bne EstimateSupportAmountAtA7
    lda.b $20
    cmp.w #$0002
    bcs EstimateSupportAmountAtB1
    stz.b $1E
    bra EstimateSupportAmountAtB1
EstimateSupportAmountAtA7:
    bit.w #$0200
    bne EstimateSupportAmountAtB1
    lda.w #$0002
    sta.b $1E
EstimateSupportAmountAtB1:
    ldx.w #$0A16
    ldy.w #$0004
    jsr.w ParseTradeAmount
    lda.w #$0A00
    ldx.w #$0010
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    lda.b marketExponent
    pha
    lda.b marketScale
    ldx.w #$0000
    ldy.b $1E
    jsr.w MultiplyTradeAmount
    stz.b marketWorkHigh
    pla
    dec a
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
EstimateSupportAmountEnd:
.ENDS

; Scan one group for the target firm. Return coefficient and flag bit 9.
.BANK 4 SLOT 0
.ORG $45C0
.SECTION "FindSupportTarget" FORCE
FindSupportTarget:
    and.w #$00FF
    cmp.w #$0030
    bcs FindSupportTargetAt3D
    asl a
    tax
    lda.l romGroupMembersOffsets+$2,x
    sta.b marketWork
    lda.l romGroupMembersOffsets,x
    tax
FindSupportTargetLoop15:
    lda.l romGroupMembers,x
    sep #$20
    cmp.w wTradeFirm
    rep #$30
    bne FindSupportTargetAt38
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w #$0200
    tsb.b $22
    lda.l $EF0A85,x
    and.w #$00FF
    bra FindSupportTargetAt40
FindSupportTargetAt38:
    inx
    cpx.b marketWork
    bne FindSupportTargetLoop15
FindSupportTargetAt3D:
    lda.w #$0000
FindSupportTargetAt40:
    rts
FindSupportTargetEnd:
.ENDS

; Read magnitude and decimal shift from the eight-byte tactic descriptor.
; IDs outside the 64 entries return zero.
.BANK 4 SLOT 0
.ORG $4601
.SECTION "FormatTacticPrice" FORCE
FormatTacticPrice:
    stz.b marketWork
    stz.b marketWorkMid
    stz.b marketWorkHigh
    stz.b marketWorkTop
    and.w #$00FF
    cmp.w #$0040
    bcs FormatTacticPriceAt2C
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    lda.l romTradeTactics+$2,x
    and.w #$00FF
    tay
    lda.l romTradeTactics+$1,x
    and.w #$00FF
    ldx.w #$0000
    jsr.w FormatShiftedTradeAmount
FormatTacticPriceAt2C:
    rts
FormatTacticPriceEnd:
.ENDS

; Start at 800. For each leading zero of a nonzero 48-bit input multiply by
; 29/32. Divide normalized input by this scale and force an odd result at 0A.
.BANK 4 SLOT 0
.ORG $462E
.SECTION "DeriveBidUnit" FORCE
DeriveBidUnit:
    sta.b $0A
    stx.b $0C
    sty.b $0E
    lda.w #$0A0A
    sta.b tradeReadBits
    sep #$10
    lda.w #$0320
    ldy.b #$30
DeriveBidUnitLoop12:
    dey
    phy
    pha
    sep #$30
    jsr.w TradeTestBit8
    bne DeriveBidUnitAt34
    rep #$30
    pla
    ldx.w #$0000
    ldy.w #$001D
    jsr.w MultiplyTradeAmount
    lda.b marketWork
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$10
    ply
    bra DeriveBidUnitLoop12
DeriveBidUnitAt34:
    pla
    sta.b $08
    pla
    sta.b $09
    pla
    rep #$30
    lda.w #$0A0A
    ldx.w #$0010
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    lda.b marketScale
    sta.l WRDIVL
    lda.b marketExponent
    pha
    lda.w #$0A08
    ldx.w #$0008
    ldy.w #$0010
    jsr.w NormalizeTradeValue
    sep #$20
    lda.b $8F
    sta.l WRDIVB
    rep #$20
    pla
    sec
    sbc.b marketExponent
    sta.b marketExponent
    stz.b $0C
    stz.b $0E
    lda.l RDDIVL
    sta.b $0A
    lda.b marketExponent
    and.w #$00FF
    xba
    ora.w #$0006
    ldx.w #$0A0A
    txy
    jsr.w ShiftTradeBytes
    lda.w #$0001
    tsb.b $0A
    rts
DeriveBidUnitEnd:
.ENDS

; For a small normalized input return directly. Otherwise shift to bit 7,
; add 437 and apply the 314/256 scale repeatedly before the final conversion.
.BANK 4 SLOT 0
.ORG $46BC
.SECTION "ScaleTradeCoinCount" FORCE
ScaleTradeCoinCount:
    sta.b marketWork
    stx.b marketWorkMid
    sty.b marketWorkHigh
    lda.w #$0A00
    ldx.w #$0001
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    lda.b marketExponent
    pha
    lda.w #$0A00
    ldx.w #$0008
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    lda.b $8F
    and.w #$00FF
    cmp.w #$0006
    bcc ScaleTradeCoinCountAt68
ScaleTradeCoinCountLoop2B:
    bit.w #$0080
    bne ScaleTradeCoinCountAt33
    asl a
    bra ScaleTradeCoinCountLoop2B
ScaleTradeCoinCountAt33:
    clc
    adc.w #$01B5
    sta.b marketWork
    stz.b marketWorkMid
    pla
    beq ScaleTradeCoinCountAt58
ScaleTradeCoinCountLoop3E:
    dec a
    pha
    lda.b marketWork
    ldx.b marketWorkMid
    ldy.w #$013A
    jsr.w MultiplyTradeAmount
    lda.b $01
    sta.b marketWork
    lda.b $03
    and.w #$00FF
    sta.b marketWorkMid
    pla
    bne ScaleTradeCoinCountLoop3E
ScaleTradeCoinCountAt58:
    lda.b marketWork
    ldx.b marketWorkMid
    ldy.w #$01E1
    jsr.w MultiplyTradeAmount
    lda.b marketWorkMid
    dec a
    sta.b marketWork
    rts
ScaleTradeCoinCountAt68:
    sta.b marketWork
    pla
    rts
ScaleTradeCoinCountEnd:
.ENDS
