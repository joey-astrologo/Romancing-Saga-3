; Clear sprite work and initialize both arrays of 24 lane heights.
; Start at lane 3 on each side.
.BANK 4 SLOT 0
.ORG $4D54
.SECTION "InitTradeCoins" FORCE
InitTradeCoins:
    lda.w #$FFFF
    sta.w $1A10
    lda.w #$000E
    ldx.w #$1A10
    ldy.w #$1A11
    mvn $7E,$7E
    stz.w wTradeCoinFraction
    lda.w #$00FF
    ldx.w #$A000
    ldy.w #$A001
    mvn $7E,$7E
    lda.w #$0017
    ldx.w #$C776
    ldy.w #$AA77
    mvn $C4,$7E
    lda.w #$0017
    ldx.w #$C776
    ldy.w #$AAD2
    mvn $C4,$7E
    sep #$30
    lda.b #$03
    sta.w $AA90
    sta.w $AAEB
    rep #$30
    ldx.w #$AA43
    jsr.w SetTradeCoinGoal
    ldx.w #$AA9E
    jsr.w SetTradeCoinGoal
    rts
InitTradeCoinsEnd:
.ENDS

; Add current and pending packed amounts for side X. Convert the combined
; bid to a target animation count in side word 52.
.BANK 4 SLOT 0
.ORG $4DA6
.SECTION "SetTradeCoinGoal" FORCE
SetTradeCoinGoal:
    stz.b tradeCoinSound
    stz.b $EB
    sed
    clc
    lda.w $0004,x
    adc.w $000C,x
    sta.b marketWork
    lda.w $0006,x
    adc.w $000E,x
    sta.b marketWorkMid
    lda.w $0008,x
    adc.w $0010,x
    sta.b marketWorkHigh
    lda.w $000A,x
    adc.w $0012,x
    sta.b marketWorkTop
    cld
    phx
    ldx.w #$0A00
    ldy.w #$0004
    jsr.w ParseTradeAmount
    lda.b marketWork
    ldx.b marketWorkMid
    ldy.b marketWorkHigh
    jsr.w ScaleTradeCoinCount
    plx
    lda.b marketWork
    sta.w $0052,x
    rts
SetTradeCoinGoalEnd:
.ENDS

; On reaching the target copy the pending bid into the displayed words.
; An empty amount can restart the side timer. Otherwise spawn a special coin.
.BANK 4 SLOT 0
.ORG $4DE7
.SECTION "UpdateTradeCoins" FORCE
UpdateTradeCoins:
    ldy.b tradeSide
    sec
    lda.w $0052,y
    sbc.w $0054,y
    bne AdvanceTradeCoins
    lda.w $000C,y
    sta.w $0014,y
    lda.w $000E,y
    sta.w $0016,y
    lda.w $0010,y
    sta.w $0018,y
    lda.w $0012,y
    sta.w $001A,y
    lda.w $000C,y
    ora.w $000E,y
    ora.w $0010,y
    ora.w $0012,y
    bne UpdateTradeCoinsAt4C
    lda.w $0056,y
    cmp.w $0052,y
    bcc UpdateTradeCoinsAt4B
    sep #$20
    lda.b #$00
    sta.w $0002,y
    lda.w $0000,y
    sta.w $0001,y
    rep #$30
    jsr.w CalculateBidDrive
UpdateTradeCoinsAt4B:
    rts
UpdateTradeCoinsAt4C:
    lda.w $0056,y
    dec a
    sta.w $0056,y
    sep #$20
    lda.w $004F,y
    pha
    jsr.w SpawnSmallTradeCoin
    ldy.b $0C
    lda.b #$01
    sta.w wTradeCoinState,y
    ldy.b tradeSide
    pla
    sta.w $004F,y
    lda.b #$18
    ldx.w #$0078
    ldy.w wTradeCommandY
    jsr.w SendTradeCommand
    rep #$30
    rts
UpdateTradeCoinsEnd:
.ENDS

; Estimate remaining count per interval. Emit groups of five if possible,
; up to four groups per update. Preserve the unconditional sound timer reset.
.BANK 4 SLOT 0
.ORG $4E5E
.SECTION "AdvanceTradeCoins" FORCE
AdvanceTradeCoins:
    tax
    lda.w $0050,y
    ora.w #$0001
    tay
    lda.w #$0000
    jsr.w DivideTradeAmount
    ldy.b tradeSide
    lda.w $0050,y
    beq AdvanceTradeCoinsAt19
    dec a
    sta.w $0050,y
AdvanceTradeCoinsAt19:
    lda.b marketWorkMid
    beq AdvanceSingleTradeCoin
    clc
    adc.w #$0005
    cmp.w #$0014
    bcc AdvanceTradeCoinsAt26
AdvanceTradeCoinsAt26:
    tax
    ldy.b tradeSide
    sec
    lda.w $0052,y
    sbc.w $0054,y
    cmp.w #$0005
    bcc AdvanceSingleTradeCoin
    txa
    cmp.w #$0014
    bcc AdvanceTradeCoinsAt3E
    lda.w #$0014
AdvanceTradeCoinsAt3E:
    pha
    ldy.b tradeSide
    clc
    lda.w $0054,y
    adc.w #$0005
    cmp.w $0052,y
    beq AdvanceTradeCoinsAt52
    bcc AdvanceTradeCoinsAt52
    pla
    bra AdvanceTradeCoinsAt61
AdvanceTradeCoinsAt52:
    sta.w $0054,y
    jsr.w SpawnLargeTradeCoin
    pla
    sec
    sbc.w #$0005
    beq AdvanceTradeCoinsAt61
    bcs AdvanceTradeCoinsAt3E
AdvanceTradeCoinsAt61:
    lda.b tradeCoinSound
    bne AdvanceTradeCoinsAt73
    lda.w #$0018
    ldx.w #$0078
    ldy.w wTradeCommandY
    jsr.w SendTradeCommand
    lda.b tradeCoinSound
AdvanceTradeCoinsAt73:
    inc a
    cmp.w #$0005
    lda.w #$0000
    sta.b tradeCoinSound
    rts
AdvanceTradeCoinsEnd:
.ENDS

; Adjust one stack by two pixels until the fifth unit. Wrap through 24 lanes.
.BANK 4 SLOT 0
.ORG $4EDB
.SECTION "AdvanceSingleTradeCoin" FORCE
AdvanceSingleTradeCoin:
    lda.w $0054,y
    inc a
    sta.w $0054,y
    sep #$20
    jsr.w SpawnSmallTradeCoin
    ldy.b tradeSide
    lda.w $004E,y
    cmp.b #$04
    beq AdvanceSingleTradeCoinAt1B
    dec.w $0034,x
    dec.w $0034,x
AdvanceSingleTradeCoinAt1B:
    lda.w $004E,y
    inc a
    cmp.b #$05
    bcc AdvanceSingleTradeCoinAt3F
    lda.w $004C,y
    inc a
    cmp.b #$18
    bcc AdvanceSingleTradeCoinAt2D
    lda.b #$00
AdvanceSingleTradeCoinAt2D:
    sta.w $004C,y
    phy
    lda.b #$18
    ldx.w #$0078
    ldy.w wTradeCommandY
    jsr.w SendTradeCommand
    ply
    lda.b #$00
AdvanceSingleTradeCoinAt3F:
    sta.w $004E,y
    rep #$30
    rts
AdvanceSingleTradeCoinEnd:
.ENDS

; Align a fresh group to a multiple of five. Decrement sprite ring index
; with wrap at 30. Resolve side-specific coordinates and tile 86.
.BANK 4 SLOT 0
.ORG $4F20
.SECTION "SpawnSmallTradeCoin" FORCE
SpawnSmallTradeCoin:
    lda.w $004E,y
    bne SpawnSmallTradeCoinAt2A
    rep #$30
    lda.w $004F,y
    and.w #$00FF
    ldx.w #$0000
    ldy.w #$0005
    jsr.w DivideTradeAmount
    lda.b marketWork
    ldx.w #$0000
    ldy.w #$0005
    jsr.w MultiplyTradeAmount
    sep #$20
    ldy.b tradeSide
    lda.b marketWork
    sta.w $004F,y
SpawnSmallTradeCoinAt2A:
    lda.w $004F,y
    bne SpawnSmallTradeCoinAt31
    lda.b #$1E
SpawnSmallTradeCoinAt31:
    dec a
    sta.w $004F,y
    rep #$30
    ldx.w #$C7A6
    cpy.w #$AA9E
    bne SpawnSmallTradeCoinAt42
    ldx.w #$C7AA
SpawnSmallTradeCoinAt42:
    lda.w $004F,y
    and.w #$00FF
    asl a
    asl a
    adc.l $C40000,x
    sta.b $0C
    clc
    lda.w $004C,y
    and.w #$00FF
    adc.l $C40002,x
    sta.b $0E
    clc
    lda.w $004C,y
    and.w #$00FF
    adc.b tradeSide
    sta.b $10
    lda.w #$1A10
    sta.b tradeWriteBits
    lda.b $0C
    lsr a
    tay
    jsr.w TradeClearBit16
    sep #$20
    ldx.b $0E
    ldy.b $0C
    lda.l $C40000,x
    sta.w wTradeCoinX,y
    sta.w wTradeCommandY
    lda.b #$F0
    sta.w wTradeCoinY,y
    lda.b #$86
    sta.w wTradeCoinTile,y
    lda.b #$12
    cpy.w #$0080
    bcs SpawnSmallTradeCoinAt97
    lda.b #$52
SpawnSmallTradeCoinAt97:
    sta.w wTradeCoinFlags,y
    ldx.b $10
    lda.w $0034,x
    sta.w wTradeCoinEnd,y
    lda.b #$00
    sta.w wTradeCoinState,y
    lda.b #$00
    sta.w wTradeCoinFraction,y
    lda.b #$12
    sta.w wTradeCoinSpeed,y
    rts
SpawnSmallTradeCoinEnd:
.ENDS

; Spawn tile 6E. Reverse any partial small group, update landing height
; and select the next lane.
.BANK 4 SLOT 0
.ORG $4FD2
.SECTION "SpawnLargeTradeCoin" FORCE
SpawnLargeTradeCoin:
    ldy.b tradeSide
    sep #$20
    lda.w $004F,y
    bne SpawnLargeTradeCoinAt0B
    lda.b #$1E
SpawnLargeTradeCoinAt0B:
    dec a
    sta.w $004F,y
    rep #$30
    ldx.w #$C7A6
    ldy.b tradeSide
    cpy.w #$AA9E
    bne SpawnLargeTradeCoinAt1E
    ldx.w #$C7AA
SpawnLargeTradeCoinAt1E:
    lda.w $004F,y
    and.w #$00FF
    asl a
    asl a
    adc.l $C40000,x
    sta.b $0C
    clc
    lda.w $004C,y
    and.w #$00FF
    adc.l $C40002,x
    sta.b $0E
    clc
    lda.w $004C,y
    and.w #$00FF
    adc.b tradeSide
    sta.b $10
    lda.w #$1A10
    sta.b tradeWriteBits
    lda.b $0C
    lsr a
    tay
    jsr.w TradeClearBit16
    sep #$20
    ldx.b $0E
    ldy.b $0C
    lda.l $C40000,x
    sta.w wTradeCoinX,y
    sta.w wTradeCommandY
    lda.b #$F0
    sta.w wTradeCoinY,y
    lda.b #$6E
    sta.w wTradeCoinTile,y
    lda.b #$12
    cpy.w #$0080
    bcs SpawnLargeTradeCoinAt73
    lda.b #$52
SpawnLargeTradeCoinAt73:
    sta.w wTradeCoinFlags,y
    ldx.b tradeSide
    lda.w $004E,x
    beq SpawnLargeTradeCoinAtAF
    pha
    stz.w $004E,x
    eor.b #$FF
    inc a
    pha
    clc
    adc.w $0054,x
    sta.w $0054,x
    lda.b #$FF
    adc.w $0055,x
    sta.w $0055,x
    pla
    clc
    adc.w $0056,x
    sta.w $0056,x
    lda.b #$FF
    adc.w $0057,x
    sta.w $0057,x
    pla
    asl a
    ldx.b $10
    clc
    adc.w $0034,x
    sta.w $0034,x
SpawnLargeTradeCoinAtAF:
    ldx.b $10
    lda.w $0034,x
    sta.w wTradeCoinEnd,y
    lda.b #$00
    sta.w wTradeCoinState,y
    lda.b #$00
    sta.w wTradeCoinFraction,y
    lda.b #$14
    sta.w wTradeCoinSpeed,y
    ldy.b tradeSide
    sec
    lda.w $0034,x
    sbc.b #$08
    sta.w $0034,x
    lda.w $004C,y
    inc a
    cmp.b #$18
    bcc SpawnLargeTradeCoinAtDB
    lda.b #$00
SpawnLargeTradeCoinAtDB:
    sta.w $004C,y
    rep #$30
    rts
SpawnLargeTradeCoinEnd:
.ENDS
