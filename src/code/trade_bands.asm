; Copy 18 sprite records. Hide the pairs and initialize the loss mask to FFFF.
.BANK 4 SLOT 0
.ORG $5757
.SECTION "InitTradeLossMarkers" FORCE
InitTradeLossMarkers:
    lda.w #$0047
    ldx.w #LossSprites
    ldy.w #$1840
    mvn $C4,$7E
    lda.w #$FFFF
    sta.w $1A04
    sta.w $1A06
    lda.w #$555F
    sta.w $1A08
    lda.w #$FFFF
    sta.w wTradeLossMask
    rts
InitTradeLossMarkersEnd:
.ENDS

; Clear two high X bits per marked selection unless the mask is negative.
.BANK 4 SLOT 0
.ORG $5779
.SECTION "ShowTradeLossMarkers" FORCE
ShowTradeLossMarkers:
    lda.w wTradeLossMask
    bmi ShowTradeLossMarkersAt2E
    lda.w #$A120
    sta.b tradeReadBits
    lda.w #$1A04
    sta.b tradeWriteBits
    ldy.w #$0000
ShowTradeLossMarkersLoop12:
    phy
    jsr.w TradeTestBit16
    beq ShowTradeLossMarkersAt27
    pla
    pha
    asl a
    asl a
    pha
    tay
    jsr.w TradeClearBit16
    ply
    iny
    iny
    jsr.w TradeClearBit16
ShowTradeLossMarkersAt27:
    ply
    iny
    cpy.w #$0009
    bne ShowTradeLossMarkersLoop12
ShowTradeLossMarkersAt2E:
    rts
ShowTradeLossMarkersEnd:
.ENDS

; Y bytes at pointer 00. Store one word per line and advance the 16.16
; accumulator by X:A each time.
.BANK 4 SLOT 0
.ORG $57A8
.SECTION "WriteTradeBand" FORCE
WriteTradeBand:
    sta.b bandDelta
    stx.b bandDeltaHigh
    tya
    beq WriteTradeBandAt26
    ldx.b bandPointer
    clc
    adc.b bandPointer
    sta.b bandPointer
    lda.b bandValue
WriteTradeBandLoop10:
    sta.w $0000,x
    clc
    lda.b bandDelta
    adc.b bandFraction
    sta.b bandFraction
    lda.b bandDeltaHigh
    adc.b bandValue
    sta.b bandValue
    inx
    inx
    cpx.b bandPointer
    bne WriteTradeBandLoop10
WriteTradeBandAt26:
    rts
WriteTradeBandEnd:
.ENDS

; Clear the line buffers and save two alternate pairs of 128-byte runs.
.BANK 4 SLOT 0
.ORG $57CF
.SECTION "PrepareTradeBands" FORCE
PrepareTradeBands:
    lda.w #$0380
    ldx.w #$C738
    ldy.w #$A2C1
    jsr.w FillTradeRam
    jsr.w SetTradeBandsA
    lda.w #$007F
    ldx.w #$A3DF
    ldy.w #$A641
    mvn $7E,$7E
    lda.w #$007F
    ldx.w #$A59F
    ldy.w #$A6C1
    mvn $7E,$7E
    jsr.w SetTradeBandsB
    lda.w #$007F
    ldx.w #$A3DF
    ldy.w #$A741
    mvn $7E,$7E
    lda.w #$007F
    ldx.w #$A59F
    ldy.w #$A7C1
    mvn $7E,$7E
    lda.w #$007F
    ldx.w #$A641
    ldy.w #$A3DF
    mvn $7E,$7E
    lda.w #$007F
    ldx.w #$A6C1
    ldy.w #$A59F
    mvn $7E,$7E
    rts
PrepareTradeBandsEnd:
.ENDS

; Populate the first set of signed offsets and fixed bands.
.BANK 4 SLOT 0
.ORG $582A
.SECTION "SetTradeBandsA" FORCE
SetTradeBandsA:
    lda.w #$A2DF
    sta.b bandPointer
    lda.w #$0030
    sta.b bandValue
    lda.w #$0000
    tax
    ldy.w #$0030
    jsr.w WriteTradeBand
    lda.w #$A41F
    sta.b bandPointer
    lda.w #$FF50
    sta.b bandValue
    lda.w #$0000
    tax
    ldy.w #$0020
    jsr.w WriteTradeBand
    lda.w #$FF70
    sta.b bandValue
    lda.w #$0000
    tax
    ldy.w #$0020
    jsr.w WriteTradeBand
    lda.w #$A49F
    sta.b bandPointer
    lda.w #$004C
    sta.b bandValue
    lda.w #$0000
    tax
    ldy.w #$0030
    jsr.w WriteTradeBand
    lda.w #$A5DF
    sta.b bandPointer
    lda.w #$FF50
    sta.b bandValue
    lda.w #$0000
    tax
    ldy.w #$0040
    jsr.w WriteTradeBand
    rts
SetTradeBandsAEnd:
.ENDS

; Replace two regions with the alternate FF70 offset.
.BANK 4 SLOT 0
.ORG $588A
.SECTION "SetTradeBandsB" FORCE
SetTradeBandsB:
    lda.w #$A3DF
    sta.b bandPointer
    lda.w #$FF70
    sta.b bandValue
    lda.w #$0000
    tax
    ldy.w #$0080
    jsr.w WriteTradeBand
    lda.w #$A59F
    sta.b bandPointer
    lda.w #$FF70
    sta.b bandValue
    lda.w #$0000
    tax
    ldy.w #$0080
    jsr.w WriteTradeBand
    rts
SetTradeBandsBEnd:
.ENDS

; VBlank task swaps the two runs and adjusts both boundary pairs.
.BANK 4 SLOT 0
.ORG $58B3
.SECTION "ToggleTradeBands" FORCE
ToggleTradeBands:
    phb
    lda.b #$7E
    pha
    plb
    ldy.w $A850
    cpy.b #$30
    rep #$30
    beq ToggleTradeBandsAt2E
    lda.w #$007F
    ldx.w #$A641
    ldy.w #$A3DF
    mvn $7E,$7E
    lda.w #$007F
    ldx.w #$A6C1
    ldy.w #$A59F
    mvn $7E,$7E
    ldy.w #$0030
    ldx.w #$0020
    bra ToggleTradeBandsAt4C
ToggleTradeBandsAt2E:
    lda.w #$007F
    ldx.w #$A741
    ldy.w #$A3DF
    mvn $7E,$7E
    lda.w #$007F
    ldx.w #$A7C1
    ldy.w #$A59F
    mvn $7E,$7E
    ldy.w #$0010
    ldx.w #$0040
ToggleTradeBandsAt4C:
    sep #$30
    sty.w $A850
    sty.w $A869
    stx.w $A855
    stx.w $A86C
    lda.b #$02
    trb.b c4PendingTasks
    plb
    rts
ToggleTradeBandsEnd:
.ENDS

; Copy 448 bytes from A873 to VRAM word 7C00 using DMA7.
.BANK 4 SLOT 0
.ORG $5913
.SECTION "UploadTradeGrid" FORCE
UploadTradeGrid:
    phb
    lda.b #$7E
    pha
    plb
    rep #$30
    lda.w #$01C0
    ldx.w #$A873
    ldy.w #$7C00
    jsr.w CopyTradeVram
    sep #$30
    plb
    rts
UploadTradeGridEnd:
.ENDS

; Move modulo 64, stopping on a multiple of 16. Split the 92-byte band
; around the wrap and update the two runs.
.BANK 4 SLOT 0
.ORG $592A
.SECTION "RollTradeBands" FORCE
RollTradeBands:
    phb
    lda.b #$7E
    pha
    plb
    lda.b gridStep
    beq RollTradeBandsAt69
    clc
    adc.b gridPhase
    and.b #$3F
    sta.b gridPhase
    and.b #$0F
    bne RollTradeBandsAt16
    stz.b gridStep
RollTradeBandsAt16:
    sec
    lda.b #$B0
    sbc.b gridPhase
    sta.b gridFirstValue
    sec
    sbc.b #$40
    sta.b gridSecondValue
    lda.b gridPhase
    asl a
    cmp.b #$60
    bcc RollTradeBandsAt2F
    lda.b gridFirstValue
    sta.b gridSecondValue
    lda.b #$00
RollTradeBandsAt2F:
    cmp.b #$02
    bcc RollTradeBandsAt35
    sbc.b #$02
RollTradeBandsAt35:
    sta.b gridFirstBytes
    sec
    lda.b #$5C
    sbc.b gridFirstBytes
    cmp.b #$02
    bcc RollTradeBandsAt42
    sbc.b #$02
RollTradeBandsAt42:
    sta.b gridSecondBytes
    rep #$30
    ldx.w #$A5C3
    lda.b gridFirstValue
    ldy.b gridFirstBytes
    beq RollTradeBandsAt58
RollTradeBandsLoop4F:
    sta.w $0000,x
    inx
    inx
    dey
    dey
    bne RollTradeBandsLoop4F
RollTradeBandsAt58:
    lda.b gridSecondValue
    ldy.b gridSecondBytes
    beq RollTradeBandsAt67
RollTradeBandsLoop5E:
    sta.w $0000,x
    inx
    inx
    dey
    dey
    bne RollTradeBandsLoop5E
RollTradeBandsAt67:
    sep #$30
RollTradeBandsAt69:
    plb
    rts
RollTradeBandsEnd:
.ENDS

; Add the active menu offset to the requested operation and call the slot.
.BANK 4 SLOT 0
.ORG $5995
.SECTION "DispatchTradeGrid" FORCE
DispatchTradeGrid:
    clc
    adc.b gridMenu
    tax
    jsr (TradeGridHandlers,x)
    rts
DispatchTradeGridEnd:
.ENDS
