; Process 255 firms. Each has a signed six-byte total from four product slots.
; Add held firms to CDD8. Advance all cursors even when the owner is zero.
.BANK 4 SLOT 0
.ORG $2048
.SECTION "BuildFirmValues" FORCE
BuildFirmValues:
    rep #$30
    stz.w wTradeFirmValues
    lda.w #$05FE
    ldx.w #$C200
    ldy.w #$C201
    mvn $7E,$7E
    stz.w wTradeHeldValue
    stz.w wTradeHeldValueMid
    stz.w wTradeHeldValueHigh
    stz.b valueOffset
    stz.b valueOutputOffset
    stz.b valueProductOffset
    ldy.w #$0000
BuildFirmValuesLoop23:
    sty.b valueFirm
    lda.w wTradeOwners,y
    and.w #$00FF
    beq BuildFirmValuesAt8F
    tya
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$2,x
    and.w #$00FF
    sta.b valueArea
    stz.b valueLow
    stz.b valueMid
    stz.b valueHigh
    jsr.w AccumulateFirmProducts
    ldy.b valueOffset
    lda.b valueLow
    sta.w wTradeFirmValues,y
    lda.b valueMid
    sta.w wTradeFirmValuesMid,y
    lda.b valueHigh
    sta.w wTradeFirmValuesHigh,y
    ldy.b valueFirm
    lda.w wTradeOwners,y
    bit.w #$0080
    beq BuildFirmValuesAt78
    clc
    lda.w wTradeHeldValue
    adc.b valueLow
    sta.w wTradeHeldValue
    lda.w wTradeHeldValueMid
    adc.b valueMid
    sta.w wTradeHeldValueMid
    lda.w wTradeHeldValueHigh
    adc.b valueHigh
    sta.w wTradeHeldValueHigh
BuildFirmValuesAt78:
    clc
    lda.b valueOffset
    adc.w #$0006
    sta.b valueOffset
    ldy.b valueFirm
    iny
    cpy.w #$00FF
    bne BuildFirmValuesLoop23
    sep #$30
    jsl.l TradeReturnLong
    rts
BuildFirmValuesAt8F:
    clc
    lda.b valueOutputOffset
    adc.w #$0008
    sta.b valueOutputOffset
    clc
    lda.b valueProductOffset
    adc.w #$0008
    sta.b valueProductOffset
    bra BuildFirmValuesAt78
BuildFirmValuesEnd:
.ENDS

; Decode direct or conditional product IDs. Bit 5 of the product
; descriptor selects valued slots.
.BANK 4 SLOT 0
.ORG $20E9
.SECTION "AccumulateFirmProducts" FORCE
AccumulateFirmProducts:
    ldy.w #$0004
AccumulateFirmProductsLoop03:
    phy
    ldx.b valueProductOffset
    lda.l $EF3C80,x
    and.w #$00FF
    beq AccumulateFirmProductsAt31
    bit.w #$0080
    beq AccumulateFirmProductsAt1F
    and.w #$007F
    tax
    lda.l $EF4880,x
    and.w #$00FF
AccumulateFirmProductsAt1F:
    sta.b valueProduct
    asl a
    asl a
    asl a
    tax
    lda.l $EF3080,x
    bit.w #$0020
    beq AccumulateFirmProductsAt31
    jsr.w AddFirmProduct
AccumulateFirmProductsAt31:
    inc.b valueOutputOffset
    inc.b valueOutputOffset
    inc.b valueProductOffset
    inc.b valueProductOffset
    ply
    dey
    bne AccumulateFirmProductsLoop03
    rts
AccumulateFirmProductsEnd:
.ENDS

; Bit 6 set uses area price with low bit forced on, multiplied by output.
; Otherwise subtract one eighth of base times output, sign extended to three words.
.BANK 4 SLOT 0
.ORG $2127
.SECTION "AddFirmProduct" FORCE
AddFirmProduct:
    pha
    ldy.b valueOutputOffset
    lda.w wTradeOutput,y
    sta.b $8C
    lda.b valueProduct
    asl a
    asl a
    tay
    lda.w wPriceBases,y
    sta.b $8E
    lda.w wPriceBasesHigh,y
    sta.b $90
    pla
    bit.w #$0040
    bne AddFirmProductAt5D
    lda.b $8E
    ldx.b $90
    ldy.b $8C
    jsr.w MultiplyTradeAmount
    lsr.b marketWorkMid
    ror.b marketWork
    lsr.b marketWorkMid
    ror.b marketWork
    lsr.b marketWorkMid
    ror.b marketWork
    lda.b marketWork
    eor.w #$FFFF
    sta.b $8C
    lda.b marketWorkMid
    eor.w #$FFFF
    sta.b $8E
    lda.w #$FFFF
    sta.b $90
    clc
    lda.b $8C
    adc.w #$0001
    sta.b $8C
    lda.b $8E
    adc.w #$0000
    sta.b $8E
    lda.b $90
    adc.w #$0000
    sta.b $90
    bra AddFirmProductAt95
AddFirmProductAt5D:
    lda.b valueProduct
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.b valueArea
    asl a
    tay
    lda.w wTradeSeries,y
    tay
    lda.b $8E
    ldx.b $90
    jsr.w MultiplyTradeAmount
    lda.b marketWork
    xba
    asl a
    lda.b $01
    rol a
    pha
    lda.b $03
    and.w #$00FF
    rol a
    tax
    pla
    ora.w #$0001
    ldy.b $8C
    jsr.w MultiplyTradeAmount
    lda.b marketWork
    sta.b $8C
    lda.b marketWorkMid
    sta.b $8E
    stz.b $90
AddFirmProductAt95:
    clc
    lda.b valueLow
    adc.b $8C
    sta.b valueLow
    lda.b valueMid
    adc.b $8E
    sta.b valueMid
    lda.b valueHigh
    adc.b $90
    sta.b valueHigh
    rts
AddFirmProductEnd:
.ENDS
