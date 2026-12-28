; Copy the tactic parameter into side one and its delay.
.BANK 4 SLOT 0
.ORG $2D89
.SECTION "SetFirstTradeDelay" FORCE
SetFirstTradeDelay:
    ldx.b tacticOffset
    sep #$20
    lda.l romTradeTactics+$4,x
    sta.w wTradeSideOne
    sta.w wTradeDelayOne
    rep #$30
    lda.b tacticMessage
    rts
SetFirstTradeDelayEnd:
.ENDS

.DEFINE TradeBlockRoll $0010

; XBA centers the variable result on the sign boundary. A negative
; add that clears C has crossed zero. A positive add that sets C has
; crossed FFFF. The block flag is consumed even on an unopposed roll.
; Random signed movement around 8000. The positive path can be blocked by
; effect bit 4. On overflow or underflow record a result and stop motion.
.BANK 4 SLOT 0
.ORG $2D9C
.SECTION "RollTradeGaugeFirst" FORCE
RollTradeGaugeFirst:
    lda.w #$0002
    tsb.b tacticUpdate
    ldx.b tacticOffset
    lda.l romTradeTactics+$4,x
    and.w #$00FF
    tay
    ldx.w #$0080
    jsr.w VaryTradeAmount
    lda.b marketWork
    xba
    sec
    sbc.w #$8000
    sta.b $8C
    bpl CheckFirstRollBlock
    jsr.w TradeCue197E
    clc
    lda.b $8C
    adc.b tradeGauge
    bcs FinishFirstLoss
    dec.b tradeResult
    stz.b tradeDrive
    stz.b tradeVelocity
    lda.w #$0000
FinishFirstLoss:
    bra CommitFirstRoll
CheckFirstRollBlock:
    inc.b tacticAttempts
    lda.w wTradeEffects
    bit.w #TradeBlockRoll
    beq RaiseOnFirstRoll
    lda.w #TradeBlockRoll
    trb.w wTradeEffects
    jsr.w TradeCue197C
    lda.w #$0016
    rts
RaiseOnFirstRoll:
    jsr.w TradeCue197A
    clc
    lda.b $8C
    adc.b tradeGauge
    bcc CommitFirstRoll
    inc.b tradeResult
    stz.b tradeDrive
    stz.b tradeVelocity
    lda.w #$FFFF
CommitFirstRoll:
    sta.b tradeGauge
    lda.w #TradeBlockRoll
    trb.w wTradeEffects
    lda.b tacticMessage
    rts
RollTradeGaugeFirstEnd:
.ENDS

; As above with the block check and attempt counter on the negative path.
.BANK 4 SLOT 0
.ORG $2E06
.SECTION "RollTradeGaugeSecond" FORCE
RollTradeGaugeSecond:
    lda.w #$0002
    tsb.b tacticUpdate
    ldx.b tacticOffset
    lda.l romTradeTactics+$4,x
    and.w #$00FF
    tay
    ldx.w #$0080
    jsr.w VaryTradeAmount
    lda.b marketWork
    xba
    sec
    sbc.w #$8000
    sta.b $8C
    bpl RaiseOnSecondRoll
    inc.b tacticAttempts
    lda.w wTradeEffects
    bit.w #TradeBlockRoll
    beq LowerOnSecondRoll
    lda.w #TradeBlockRoll
    trb.w wTradeEffects
    jsr.w TradeCue197C
    lda.w #$0016
    rts
LowerOnSecondRoll:
    jsr.w TradeCue197A
    clc
    lda.b $8C
    adc.b tradeGauge
    bcs FinishSecondLoss
    dec.b tradeResult
    stz.b tradeDrive
    stz.b tradeVelocity
    lda.w #$0000
FinishSecondLoss:
    bra CommitSecondRoll
RaiseOnSecondRoll:
    jsr.w TradeCue197E
    clc
    lda.b $8C
    adc.b tradeGauge
    bcc CommitSecondRoll
    inc.b tradeResult
    stz.b tradeDrive
    stz.b tradeVelocity
    lda.w #$FFFF
CommitSecondRoll:
    sta.b tradeGauge
    lda.w #TradeBlockRoll
    trb.w wTradeEffects
    lda.b tacticMessage
    rts
RollTradeGaugeSecondEnd:
.ENDS

; Apply positive variable movement. Carry finishes at FFFF.
.BANK 4 SLOT 0
.ORG $2E70
.SECTION "RaiseTradeGauge" FORCE
RaiseTradeGauge:
    lda.w #$0002
    tsb.b tacticUpdate
    jsr.w TradeCue197A
    ldx.b tacticOffset
    lda.l romTradeTactics+$4,x
    and.w #$00FF
    tax
    ldy.w #$0080
    jsr.w VaryTradeAmount
    clc
    lda.b marketWork
    xba
    adc.b tradeGauge
    bcc RaiseTradeGaugeAt29
    inc.b tradeResult
    stz.b tradeDrive
    stz.b tradeVelocity
    lda.w #$FFFF
RaiseTradeGaugeAt29:
    sta.b tradeGauge
    lda.b tacticMessage
    rts
RaiseTradeGaugeEnd:
.ENDS

; Add a negated variable movement. Borrow finishes at zero.
.BANK 4 SLOT 0
.ORG $2E9E
.SECTION "LowerTradeGauge" FORCE
LowerTradeGauge:
    lda.w #$0002
    tsb.b tacticUpdate
    jsr.w TradeCue197A
    ldx.b tacticOffset
    lda.l romTradeTactics+$4,x
    and.w #$00FF
    tax
    ldy.w #$0080
    jsr.w VaryTradeAmount
    lda.b marketWork
    xba
    eor.w #$FFFF
    inc a
    clc
    adc.b tradeGauge
    bcs LowerTradeGaugeAt2D
    dec.b tradeResult
    stz.b tradeDrive
    stz.b tradeVelocity
    lda.w #$0000
LowerTradeGaugeAt2D:
    sta.b tradeGauge
    lda.b tacticMessage
    rts
LowerTradeGaugeEnd:
.ENDS

; Add byte parameter and saturate.
.BANK 4 SLOT 0
.ORG $2ED0
.SECTION "BoostTradePowerTwo" FORCE
BoostTradePowerTwo:
    lda.w #$0002
    tsb.b tacticUpdate
    jsr.w TradeCue1981
    sep #$20
    ldx.b tacticOffset
    lda.l romTradeTactics+$4,x
    clc
    adc.w wTradePowerTwo
    bcc BoostTradePowerTwoAt18
    lda.b #$FF
BoostTradePowerTwoAt18:
    sta.w wTradePowerTwo
    rep #$30
    lda.b tacticMessage
    rts
BoostTradePowerTwoEnd:
.ENDS

; Subtract with a minimum of one.
.BANK 4 SLOT 0
.ORG $2EF0
.SECTION "CutTradePowerTwo" FORCE
CutTradePowerTwo:
    lda.w #$0002
    tsb.b tacticUpdate
    jsr.w TradeCue197E
    sep #$20
    ldx.b tacticOffset
    lda.w wTradePowerTwo
    sec
    sbc.l romTradeTactics+$4,x
    bcs CutTradePowerTwoAt18
CutTradePowerTwoLoop16:
    lda.b #$01
CutTradePowerTwoAt18:
    beq CutTradePowerTwoLoop16
    sta.w wTradePowerTwo
    rep #$30
    lda.b tacticMessage
    rts
CutTradePowerTwoEnd:
.ENDS

; Add byte parameter and saturate.
.BANK 4 SLOT 0
.ORG $2F12
.SECTION "BoostTradePowerOne" FORCE
BoostTradePowerOne:
    lda.w #$0002
    tsb.b tacticUpdate
    jsr.w TradeCue1981
    sep #$20
    ldx.b tacticOffset
    lda.l romTradeTactics+$4,x
    clc
    adc.w wTradePowerOne
    bcc BoostTradePowerOneAt18
    lda.b #$FF
BoostTradePowerOneAt18:
    sta.w wTradePowerOne
    rep #$30
    lda.b tacticMessage
    rts
BoostTradePowerOneEnd:
.ENDS

; Subtract with a minimum of one.
.BANK 4 SLOT 0
.ORG $2F32
.SECTION "CutTradePowerOne" FORCE
CutTradePowerOne:
    lda.w #$0002
    tsb.b tacticUpdate
    jsr.w TradeCue197E
    sep #$20
    ldx.b tacticOffset
    lda.w wTradePowerOne
    sec
    sbc.l romTradeTactics+$4,x
    bcs CutTradePowerOneAt18
CutTradePowerOneLoop16:
    lda.b #$01
CutTradePowerOneAt18:
    beq CutTradePowerOneLoop16
    sta.w wTradePowerOne
    rep #$30
    lda.b tacticMessage
    rts
CutTradePowerOneEnd:
.ENDS

; Double the second side byte, canceling a previous halving if present.
.BANK 4 SLOT 0
.ORG $2F54
.SECTION "DoubleTradeTimerTwo" FORCE
DoubleTradeTimerTwo:
    lda.w wTradeEffects
    bit.w #$0001
    bne DoubleTradeTimerTwoAt2C
    jsr.w TradeCue197E
    sep #$30
    asl.w wTradeSideTwo
    rep #$30
    lda.w wTradeEffects
    bit.w #$0002
    beq DoubleTradeTimerTwoAt23
    and.w #$FFFD
    sta.w wTradeEffects
    lda.b tacticMessage
    rts
DoubleTradeTimerTwoAt23:
    ora.w #$0001
    sta.w wTradeEffects
    lda.b tacticMessage
    rts
DoubleTradeTimerTwoAt2C:
    jsr.w TradeCue197C
    lda.w #$001A
    rts
DoubleTradeTimerTwoEnd:
.ENDS

; Undo an active halving only.
.BANK 4 SLOT 0
.ORG $2F87
.SECTION "RestoreTradeTimerTwo" FORCE
RestoreTradeTimerTwo:
    jsr.w TradeCue197A
    lda.w wTradeEffects
    bit.w #$0002
    beq RestoreTradeTimerTwoAt18
    sep #$30
    asl.w wTradeSideTwo
    rep #$30
    and.w #$FFFD
    sta.w wTradeEffects
RestoreTradeTimerTwoAt18:
    lda.b tacticMessage
    rts
RestoreTradeTimerTwoEnd:
.ENDS

; Reject duplicate effect with message 1A. Cancel doubling if present.
.BANK 4 SLOT 0
.ORG $2FA2
.SECTION "HalveTradeTimerTwo" FORCE
HalveTradeTimerTwo:
    lda.w wTradeEffects
    bit.w #$0002
    bne HalveTradeTimerTwoAt2C
    jsr.w TradeCue197F
    sep #$30
    lsr.w wTradeSideTwo
    rep #$30
    lda.w wTradeEffects
    bit.w #$0001
    beq HalveTradeTimerTwoAt23
    and.w #$FFFE
    sta.w wTradeEffects
    lda.b tacticMessage
    rts
HalveTradeTimerTwoAt23:
    ora.w #$0002
    sta.w wTradeEffects
    lda.b tacticMessage
    rts
HalveTradeTimerTwoAt2C:
    jsr.w TradeCue197C
    lda.w #$001A
    rts
HalveTradeTimerTwoEnd:
.ENDS

; Double the first side byte with effect bits 2 and 3.
.BANK 4 SLOT 0
.ORG $2FD5
.SECTION "DoubleTradeTimerOne" FORCE
DoubleTradeTimerOne:
    lda.w wTradeEffects
    bit.w #$0004
    bne DoubleTradeTimerOneAt2C
    jsr.w TradeCue197E
    sep #$30
    asl.w wTradeSideOne
    rep #$30
    lda.w wTradeEffects
    bit.w #$0008
    beq DoubleTradeTimerOneAt23
    and.w #$FFF7
    sta.w wTradeEffects
    lda.b tacticMessage
    rts
DoubleTradeTimerOneAt23:
    ora.w #$0004
    sta.w wTradeEffects
    lda.b tacticMessage
    rts
DoubleTradeTimerOneAt2C:
    jsr.w TradeCue197C
    lda.w #$001A
    rts
DoubleTradeTimerOneEnd:
.ENDS

; Undo an active halving only.
.BANK 4 SLOT 0
.ORG $3008
.SECTION "RestoreTradeTimerOne" FORCE
RestoreTradeTimerOne:
    jsr.w TradeCue197A
    lda.w wTradeEffects
    bit.w #$0008
    beq RestoreTradeTimerOneAt18
    sep #$30
    asl.w wTradeSideOne
    rep #$30
    and.w #$FFF7
    sta.w wTradeEffects
RestoreTradeTimerOneAt18:
    lda.b tacticMessage
    rts
RestoreTradeTimerOneEnd:
.ENDS

; Reject duplicate effect or cancel doubling.
.BANK 4 SLOT 0
.ORG $3023
.SECTION "HalveTradeTimerOne" FORCE
HalveTradeTimerOne:
    lda.w wTradeEffects
    bit.w #$0008
    bne HalveTradeTimerOneAt2C
    jsr.w TradeCue197F
    sep #$30
    lsr.w wTradeSideOne
    rep #$30
    lda.w wTradeEffects
    bit.w #$0004
    beq HalveTradeTimerOneAt23
    and.w #$FFFB
    sta.w wTradeEffects
    lda.b tacticMessage
    rts
HalveTradeTimerOneAt23:
    ora.w #$0008
    sta.w wTradeEffects
    lda.b tacticMessage
    rts
HalveTradeTimerOneAt2C:
    jsr.w TradeCue197C
    lda.w #$001A
    rts
HalveTradeTimerOneEnd:
.ENDS

; Double three words with saturation.
.BANK 4 SLOT 0
.ORG $3056
.SECTION "DoubleTradeTarget" FORCE
DoubleTradeTarget:
    lda.w #$0002
    tsb.b tacticUpdate
    jsr.w TradeCue1983
    asl.w wTradeTargetValue
    rol.w wTradeTargetMid
    rol.w wTradeTargetHigh
    bcc DoubleTradeTargetAt1F
    lda.w #$FFFF
    sta.w wTradeTargetValue
    sta.w wTradeTargetMid
    sta.w wTradeTargetHigh
DoubleTradeTargetAt1F:
    lda.b tacticMessage
    rts
DoubleTradeTargetEnd:
.ENDS

; Shift through all three words, forcing a minimum of one.
.BANK 4 SLOT 0
.ORG $3078
.SECTION "HalveTradeTarget" FORCE
HalveTradeTarget:
    lda.w #$0002
    tsb.b tacticUpdate
    jsr.w TradeCue197A
    lsr.w wTradeTargetHigh
    ror.w wTradeTargetMid
    ror.w wTradeTargetValue
    lda.w wTradeTargetValue
    ora.w wTradeTargetMid
    ora.w wTradeTargetHigh
    bne HalveTradeTargetAt22
    lda.w #$0001
    sta.w wTradeTargetValue
HalveTradeTargetAt22:
    lda.b tacticMessage
    rts
HalveTradeTargetEnd:
.ENDS

; Add signed parameter with overflow handling.
.BANK 4 SLOT 0
.ORG $309D
.SECTION "RaiseTradeVelocity" FORCE
RaiseTradeVelocity:
    jsr.w TradeCue197D
    ldx.b tacticOffset
    clc
    lda.b tradeVelocity
    adc.l romTradeTactics+$4,x
    bvc RaiseTradeVelocityAt11
    lda.w #$7FFF
RaiseTradeVelocityAt11:
    sta.b tradeVelocity
    lda.b tacticMessage
    rts
RaiseTradeVelocityEnd:
.ENDS

; Subtract signed parameter and clamp on overflow.
.BANK 4 SLOT 0
.ORG $30B3
.SECTION "LowerTradeVelocity" FORCE
LowerTradeVelocity:
    jsr.w TradeCue197D
    ldx.b tacticOffset
    sec
    lda.b tradeVelocity
    sbc.l romTradeTactics+$4,x
    bvc LowerTradeVelocityAt11
    lda.w #$8000
LowerTradeVelocityAt11:
    sta.b tradeVelocity
    lda.b tacticMessage
    rts
LowerTradeVelocityEnd:
.ENDS

; Increase every nonnegative held-firm byte, capped at 7F.
.BANK 4 SLOT 0
.ORG $30C9
.SECTION "RaiseHeldFirmFlags" FORCE
RaiseHeldFirmFlags:
    jsr.w TradeCue197E
    sep #$20
    ldx.b tacticOffset
    ldy.w #$00FF
RaiseHeldFirmFlagsLoop0A:
    dey
    phy
    lda.w wTradeOwners,y
    bpl RaiseHeldFirmFlagsAt25
    lda.w wTradeFirmFlags,y
    bmi RaiseHeldFirmFlagsAt25
    clc
    lda.w wTradeFirmFlags,y
    adc.l romTradeTactics+$4,x
    bpl RaiseHeldFirmFlagsAt22
    lda.b #$7F
RaiseHeldFirmFlagsAt22:
    sta.w wTradeFirmFlags,y
RaiseHeldFirmFlagsAt25:
    ply
    bne RaiseHeldFirmFlagsLoop0A
    rep #$30
    lda.b tacticMessage
    rts
RaiseHeldFirmFlagsEnd:
.ENDS

; Halve every nonnegative held-firm byte.
.BANK 4 SLOT 0
.ORG $30F6
.SECTION "HalveHeldFirmFlags" FORCE
HalveHeldFirmFlags:
    jsr.w TradeCue1980
    sep #$20
    ldx.b tacticOffset
    ldy.w #$00FF
HalveHeldFirmFlagsLoop0A:
    dey
    phy
    lda.w wTradeOwners,y
    bpl HalveHeldFirmFlagsAt1A
    lda.w wTradeFirmFlags,y
    bmi HalveHeldFirmFlagsAt1A
    lsr a
    sta.w wTradeFirmFlags,y
HalveHeldFirmFlagsAt1A:
    ply
    bne HalveHeldFirmFlagsLoop0A
    rep #$30
    lda.b tacticMessage
    rts
HalveHeldFirmFlagsEnd:
.ENDS

; Increase entries for the exact rival ID, skipping flagged entries.
.BANK 4 SLOT 0
.ORG $3118
.SECTION "RaiseRivalFirmFlags" FORCE
RaiseRivalFirmFlags:
    jsr.w TradeCue197E
    sep #$20
    ldx.b tacticOffset
    ldy.w #$00FF
RaiseRivalFirmFlagsLoop0A:
    dey
    phy
    lda.w wTradeOwners,y
    cmp.w wTradeRival
    bne RaiseRivalFirmFlagsAt28
    lda.w wTradeFirmFlags,y
    bmi RaiseRivalFirmFlagsAt28
    clc
    lda.w wTradeFirmFlags,y
    adc.l romTradeTactics+$4,x
    bpl RaiseRivalFirmFlagsAt25
    lda.b #$7F
RaiseRivalFirmFlagsAt25:
    sta.w wTradeFirmFlags,y
RaiseRivalFirmFlagsAt28:
    ply
    bne RaiseRivalFirmFlagsLoop0A
    rep #$30
    lda.b tacticMessage
    rts
RaiseRivalFirmFlagsEnd:
.ENDS

; Halve entries for the exact rival ID, skipping flagged entries.
.BANK 4 SLOT 0
.ORG $3148
.SECTION "HalveRivalFirmFlags" FORCE
HalveRivalFirmFlags:
    jsr.w TradeCue1980
    sep #$20
    ldx.b tacticOffset
    ldy.w #$00FF
HalveRivalFirmFlagsLoop0A:
    dey
    phy
    lda.w wTradeOwners,y
    cmp.w wTradeRival
    bne HalveRivalFirmFlagsAt1D
    lda.w wTradeFirmFlags,y
    bmi HalveRivalFirmFlagsAt1D
    lsr a
    sta.w wTradeFirmFlags,y
HalveRivalFirmFlagsAt1D:
    ply
    bne HalveRivalFirmFlagsLoop0A
    rep #$30
    lda.b tacticMessage
    rts
HalveRivalFirmFlagsEnd:
.ENDS

; Return the caller's current message word.
.BANK 4 SLOT 0
.ORG $316D
.SECTION "KeepTradeMessage" FORCE
KeepTradeMessage:
    lda.b tacticMessage
    rts
KeepTradeMessageEnd:
.ENDS

; Index 24 effect addresses by low byte.
.BANK 4 SLOT 0
.ORG $3170
.SECTION "RunTacticEffect" FORCE
RunTacticEffect:
    and.w #$00FF
    asl a
    tax
    jsr (TradeTacticEffects,x)
    rts
RunTacticEffectEnd:
.ENDS

; Check two blocking masks. IDs 4 and 5 retain a pending block bit
; instead of returning messages 16 or 18. Dispatch on descriptor bits 1..2.
.BANK 4 SLOT 0
.ORG $31A9
.SECTION "CheckTradeTactic" FORCE
CheckTradeTactic:
    and.w #$00FF
    sta.b tacticID
    lda.w #$A100
    sta.b tradeReadBits
    ldy.b tacticID
    jsr.w TradeTestBit16
    beq CheckTradeTacticAt24
    lda.b tacticID
    cmp.w #$0004
    beq CheckTradeTacticAt43
    cmp.w #$0005
    beq CheckTradeTacticAt43
    jsr.w TradeCue197C
    lda.w #$0016
    rts
CheckTradeTacticAt24:
    lda.w #$A108
    sta.b tradeReadBits
    ldy.b tacticID
    jsr.w TradeTestBit16
    beq CheckTradeTacticAt49
    lda.b tacticID
    cmp.w #$0004
    beq CheckTradeTacticAt43
    cmp.w #$0005
    beq CheckTradeTacticAt43
    jsr.w TradeCue197C
    lda.w #$0018
    rts
CheckTradeTacticAt43:
    lda.w #$0010
    tsb.w wTradeEffects
CheckTradeTacticAt49:
    lda.b tacticID
    asl a
    asl a
    asl a
    sta.b tacticOffset
    tax
    lda.l romTradeTactics+$7,x
    and.w #$0006
    tax
    jsr (TradeTacticModes,x)
    rts
CheckTradeTacticEnd:
.ENDS

; Fetch effect ID from descriptor byte three.
.BANK 4 SLOT 0
.ORG $320E
.SECTION "ExecuteTradeTactic" FORCE
ExecuteTradeTactic:
    ldx.b tacticOffset
    lda.l romTradeTactics+$3,x
    jsr.w RunTacticEffect
    rts
ExecuteTradeTacticEnd:
.ENDS

; Test and set a one-use bit. Return FFFF on success, message 1A on repeat.
.BANK 4 SLOT 0
.ORG $3218
.SECTION "ReserveTradeTactic" FORCE
ReserveTradeTactic:
    lda.w #$A110
    sta.b tradeReadBits
    sta.b tradeWriteBits
    ldy.b tacticID
    jsr.w TradeTestBit16
    bne ReserveTradeTacticAt17
    ldy.b tacticID
    jsr.w TradeSetBit16
    lda.w #$FFFF
    rts
ReserveTradeTacticAt17:
    jsr.w TradeCue197C
    lda.w #$001A
    rts
ReserveTradeTacticEnd:
.ENDS
