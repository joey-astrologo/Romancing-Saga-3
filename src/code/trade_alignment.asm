; X points to a local callback word. Render once.
.BANK 4 SLOT 0
.ORG $3DCD
.SECTION "RunTradePrinter" FORCE
RunTradePrinter:
    jsr ($0000,x)
    rts
RunTradePrinterEnd:
.ENDS

; Measure using style zero, subtract half width from BF and draw again.
; Keep the same X callback word across both passes.
.BANK 4 SLOT 0
.ORG $3DD1
.SECTION "CenterTradeText" FORCE
CenterTradeText:
    ldy.b tradeTextStyle
    phx
    phy
    lda.b tradeTextX
    pha
    stz.b tradeTextX
    lda.w #$00FF
    trb.b tradeTextStyle
    lda.w #$00FF
    trb.b glyphFirst
    lda.w #$0001
    tsb.b glyphFirst
    jsr ($0000,x)
    lsr.b tradeTextX
    pla
    sec
    sbc.b tradeTextX
    sta.b tradeTextX
    ply
    sty.b tradeTextStyle
    lda.w #$0001
    tsb.b glyphFirst
    plx
    jsr ($0000,x)
    rts
CenterTradeTextEnd:
.ENDS

; Preserve A and Y for both passes. Subtract the full measured width.
.BANK 4 SLOT 0
.ORG $3E01
.SECTION "RightAlignTradeText" FORCE
RightAlignTradeText:
    sta.b $8C
    sty.b $8E
    ldy.b tradeTextStyle
    phx
    phy
    lda.b tradeTextX
    pha
    stz.b tradeTextX
    lda.w #$00FF
    trb.b tradeTextStyle
    lda.w #$00FF
    trb.b glyphFirst
    lda.w #$0001
    tsb.b glyphFirst
    lda.b $8C
    pha
    ldy.b $8E
    phy
    jsr ($0000,x)
    ply
    sty.b $8E
    pla
    sta.b $8C
    pla
    sec
    sbc.b tradeTextX
    sta.b tradeTextX
    ply
    sty.b tradeTextStyle
    lda.w #$0001
    tsb.b glyphFirst
    lda.b $8C
    plx
    ldy.b $8E
    jsr ($0000,x)
    rts
RightAlignTradeTextEnd:
.ENDS

; Task with DB=00. Zero duration restarts the sequence. Apply X and Y
; bias, set the OAM high X bit from inverted carry, then copy tile and flags.
.BANK 4 SLOT 0
.ORG $3E43
.SECTION "AnimateTradePointer" FORCE
AnimateTradePointer:
    lda.b tradeWriteBits
    pha
    lda.b $AB
    pha
    lda.b #$00
    sta.b tradeWriteBits
    lda.b #$1A
    sta.b $AB
    lda.b tradeSpriteTime
    bne AnimateTradePointerAt51
    ldy.b tradeSpriteIndex
    lda [tradeSpritePtr],y
    bne AnimateTradePointerAt1C
    ldy.b #$00
    sty.b tradeSpriteIndex
AnimateTradePointerAt1C:
    lda [tradeSpritePtr],y
    sta.b tradeSpriteTime
    iny
    phy
    lda [tradeSpritePtr],y
    clc
    adc.b tradeSpriteX
    sta.w wTradeOam
    bcs AnimateTradePointerAt33
    ldy.b #$00
    jsr.w TradeSetBit8
    bra AnimateTradePointerAt38
AnimateTradePointerAt33:
    ldy.b #$00
    jsr.w TradeClearBit8
AnimateTradePointerAt38:
    ply
    iny
    lda [tradeSpritePtr],y
    clc
    adc.b tradeSpriteY
    sta.w wTradeOamY
    iny
    lda [tradeSpritePtr],y
    sta.w wTradeOamTile
    iny
    lda [tradeSpritePtr],y
    sta.w wTradeOamFlags
    iny
    sty.b tradeSpriteIndex
AnimateTradePointerAt51:
    dec.b tradeSpriteTime
    pla
    sta.b $AB
    pla
    sta.b tradeWriteBits
    rts
AnimateTradePointerEnd:
.ENDS
