; Decrement tile ID, mask to ten bits and write sixteen copies with priority.
.BANK 4 SLOT 0
.ORG $720E
.SECTION "FillBidBar" FORCE
FillBidBar:
    dec a
    and.w #$03FF
    ora.w #$2000
    ldx.w #$0010
FillBidBarLoop0A:
    sta.w VMDATAL
    dex
    bne FillBidBarLoop0A
    rts
FillBidBarEnd:
.ENDS

; VBlank with DB=00. On every fourth frame with both CB and CC zero,
; rotate two ten-color ranges and DMA 64 bytes from 1480 to color index 64.
.BANK 4 SLOT 0
.ORG $721F
.SECTION "RotateTradeColors" FORCE
RotateTradeColors:
    rep #$30
    lda.b tradeFrame
    and.w #$0003
    bne RotateTradeColorsAt61
    lda.b tradeUpdate
    bne RotateTradeColorsAt61
    lda.w $1482
    pha
    lda.w $14A2
    pha
    lda.w #$0011
    ldx.w #$1484
    ldy.w #$1482
    mvn $00,$00
    lda.w #$0011
    ldx.w #$14A4
    ldy.w #$14A2
    mvn $00,$00
    pla
    sta.w $14B4
    pla
    sta.w $1494
    sep #$10
    ldx.b #$40
    stx.w CGADD
    lda.w #$4300
    tcd
    ldx.b #$02
    stx.b $70
    ldx.b #$22
    stx.b $71
    lda.w #$1480
    sta.b $72
    ldx.b #$7E
    stx.b $74
    lda.w #$0040
    sta.b $75
    ldx.b #$80
    stx.w MDMAEN
    lda.w #$0A00
    tcd
    sep #$30
RotateTradeColorsAt61:
    rts
RotateTradeColorsEnd:
.ENDS

; X selects side. Update animation then transfer the lesser of step and
; pending offer in packed decimal, retiring the remainder on equality.
.BANK 4 SLOT 0
.ORG $7281
.SECTION "StepTradeOffer" FORCE
StepTradeOffer:
    phx
    jsr.w UpdateTradeCoins
    plx
    sed
    sec
    lda.w $000C,x
    sbc.w $0014,x
    sta.b marketWork
    lda.w $000E,x
    sbc.w $0016,x
    sta.b marketWorkMid
    lda.w $0010,x
    sbc.w $0018,x
    sta.b marketWorkHigh
    lda.w $0012,x
    sbc.w $001A,x
    sta.b marketWorkTop
    bcs StepTradeOfferAt5D
StepTradeOfferLoop29:
    clc
    lda.w $000C,x
    adc.w $0004,x
    sta.w $0004,x
    lda.w $000E,x
    adc.w $0006,x
    sta.w $0006,x
    lda.w $0010,x
    adc.w $0008,x
    sta.w $0008,x
    lda.w $0012,x
    adc.w $000A,x
    sta.w $000A,x
    stz.w $000C,x
    stz.w $000E,x
    stz.w $0010,x
    stz.w $0012,x
    cld
    bra ClampTradeBid
StepTradeOfferAt5D:
    lda.b marketWork
    ora.b marketWorkMid
    ora.b marketWorkHigh
    ora.b marketWorkTop
    beq StepTradeOfferLoop29
    lda.b marketWork
    sta.w $000C,x
    lda.b marketWorkMid
    sta.w $000E,x
    lda.b marketWorkHigh
    sta.w $0010,x
    lda.b marketWorkTop
    sta.w $0012,x
    clc
    lda.w $0014,x
    adc.w $0004,x
    sta.w $0004,x
    lda.w $0016,x
    adc.w $0006,x
    sta.w $0006,x
    lda.w $0018,x
    adc.w $0008,x
    sta.w $0008,x
    lda.w $001A,x
    adc.w $000A,x
    sta.w $000A,x
StepTradeOfferEnd:
.ENDS

; A nonzero top byte saturates to fourteen nines and clears pending offer.
; Defer digit redraw when another plane update is active.
.BANK 4 SLOT 0
.ORG $7321
.SECTION "ClampTradeBid" FORCE
ClampTradeBid:
    lda.w $000A,x
    and.w #$FF00
    beq ClampTradeBidAt26
    lda.w #$9999
    sta.w $0004,x
    sta.w $0006,x
    sta.w $0008,x
    lda.w #$0099
    sta.w $000A,x
    stz.w $000C,x
    stz.w $000E,x
    stz.w $0010,x
    stz.w $0012,x
ClampTradeBidAt26:
    cld
    lda.b tradeUpdate
    and.w #$00FF
    beq RefreshTradeDigits
    brl RefreshTradeDigitsAtA0
ClampTradeBidEnd:
.ENDS

; Select one of five templates by magnitude. Replace eleven map words,
; clear the corresponding strip and format twelve digits at the chosen scale.
.BANK 4 SLOT 0
.ORG $7352
.SECTION "RefreshTradeDigits" FORCE
RefreshTradeDigits:
    ldy.w #$0004
    lda.w $000A,x
    bne RefreshTradeDigitsAt1E
    dey
    lda.w $0008,x
    and.w #$FF00
    bne RefreshTradeDigitsAt1E
    dey
    lda.w $0008,x
    bne RefreshTradeDigitsAt1E
    dey
    lda.w $0006,x
    bne RefreshTradeDigitsAt1E
    dey
RefreshTradeDigitsAt1E:
    phx
    lda.w #$00FF
    tsb.b glyphFirst
    lda.w #$0060
    sta.b tradeTextY
    tya
    asl a
    asl a
    asl a
    asl a
    asl a
    ldy.w #$0000
    cpx.w #$AA9E
    beq RefreshTradeDigitsAt59
    tax
RefreshTradeDigitsLoop38:
    lda.l $ED56C1,x
    inx
    inx
    sta.w wTradeDigitsOne,y
    iny
    iny
    cpy.w #$0016
    bne RefreshTradeDigitsLoop38
    ldx.w #$0100
RefreshTradeDigitsLoop4B:
    dex
    dex
    stz.w $3800,x
    bne RefreshTradeDigitsLoop4B
    lda.w #$FFF0
    sta.b tradeTextX
    bra RefreshTradeDigitsAt79
RefreshTradeDigitsAt59:
    tax
RefreshTradeDigitsLoop5A:
    lda.l $ED5761,x
    inx
    inx
    sta.w wTradeDigitsTwo,y
    iny
    iny
    cpy.w #$0016
    bne RefreshTradeDigitsLoop5A
    ldx.w #$0100
RefreshTradeDigitsLoop6D:
    dex
    dex
    stz.w $3900,x
    bne RefreshTradeDigitsLoop6D
    lda.w #$0070
    sta.b tradeTextX
RefreshTradeDigitsAt79:
    plx
    lda.w $0008,x
    and.w #$FF00
    ora.w $000A,x
    beq RefreshTradeDigitsAt87
    inx
    inx
RefreshTradeDigitsAt87:
    lda.w $0008,x
    tay
    lda.w $0006,x
    pha
    lda.w $0004,x
    plx
    jsr.w DrawTradeFixedDigits
    lda.w #$00FF
    trb.b tradePlaneOffset
    lda.w #$0001
    tsb.b tradeUpdate
RefreshTradeDigitsAtA0:
    rts
RefreshTradeDigitsEnd:
.ENDS
