; X high is byte limit, low is bank. A is the address. Build signed slant
; from C3 and stop at 50 or length. A byte below 50 consumes a second byte.
.BANK 4 SLOT 0
.ORG $39FB
.SECTION "DrawTradeString" FORCE
DrawTradeString:
    sta.b glyphPtr
    stx.b glyphBank
    ldy.b tradeTextStyle
    tya
    and.w #$00E0
    asl a
    sta.b glyphDelta
    stz.b glyphDeltaHigh
    tya
    and.w #$0001
    beq DrawTradeStringAt1F
    lda.w #$FFFF
    sta.b glyphDeltaHigh
    eor.b glyphDelta
    inc a
    sta.b glyphDelta
DrawTradeStringAt1F:
    sep #$30
    lda.b glyphLength
    beq DrawTradeStringAt56
    sty.b glyphStyle
    lda.b #$01
    sta.b glyphFirst
    ldy.b #$00
DrawTradeStringLoop2D:
    lda.b #$00
    xba
    lda [glyphPtr],y
    iny
    cmp.b #$50
    beq DrawTradeStringAt56
    bcs DrawTradeStringAt3D
    xba
    lda [glyphPtr],y
    iny
DrawTradeStringAt3D:
    phy
    xba
    sta.b glyphPrefix
    ldx.b #$00
    jsr.w AdvanceTradeText
    lda.b glyphPrefix
    xba
    jsr.w SelectTradeGlyph
    ldx.b #$0C
    jsr.w AdvanceTradeText
    ply
    cpy.b glyphLength
    bne DrawTradeStringLoop2D
DrawTradeStringAt56:
    rep #$30
    rts
DrawTradeStringEnd:
.ENDS

; Add X to BF. Add one more for prefixed codes after the first marker.
.BANK 4 SLOT 0
.ORG $3A54
.SECTION "AdvanceTradeText" FORCE
AdvanceTradeText:
    lda.b glyphPrefix
    beq AdvanceTradeTextAt09
    lda.b glyphFirst
    bne AdvanceTradeTextAt09
    inx
AdvanceTradeTextAt09:
    clc
    txa
    adc.b tradeTextX
    sta.b tradeTextX
    lda.b #$00
    adc.b $C0
    sta.b $C0
    rts
AdvanceTradeTextEnd:
.ENDS

; Draw the ten-byte slot at FD:1DC0 plus ID times ten.
.BANK 4 SLOT 0
.ORG $3A6A
.SECTION "DrawTradeName10" FORCE
DrawTradeName10:
    php
    sep #$30
    sta.l WRMPYA
    lda.b #$0A
    sta.l WRMPYB
    rep #$30
    ldx.w #$0AFD
    lda.w #$1DC0
    clc
    adc.l RDMPYL
    jsr.w DrawTradeString
    plp
    rts
DrawTradeName10End:
.ENDS

; Draw the fourteen-byte field at FD:3E40 plus firm ID times fourteen.
.BANK 4 SLOT 0
.ORG $3A89
.SECTION "DrawTradeFirmName" FORCE
DrawTradeFirmName:
    php
    sep #$30
    sta.l WRMPYA
    lda.b #$0E
    sta.l WRMPYB
    rep #$30
    ldx.w #$0EFD
    lda.w #$3E40
    clc
    adc.l RDMPYL
    jsr.w DrawTradeString
    plp
    rts
DrawTradeFirmNameEnd:
.ENDS

; Compute length from paired FD:7800 offsets and add FD:7D00 base.
.BANK 4 SLOT 0
.ORG $3AA8
.SECTION "DrawTradeCaption" FORCE
DrawTradeCaption:
    asl a
    tax
    sec
    lda.l $FD7802,x
    sbc.l $FD7800,x
    xba
    ora.w #$00FD
    pha
    clc
    lda.l $FD7800,x
    adc.w #$7D00
    plx
    jsr.w DrawTradeString
    rts
DrawTradeCaptionEnd:
.ENDS

; A through X exclusive. Load paired coordinates and reset first marker per label.
.BANK 4 SLOT 0
.ORG $3AC5
.SECTION "DrawTradeLabelRange" FORCE
DrawTradeLabelRange:
    stx.b glyphRemaining
    tay
    asl a
    asl a
    tax
    lda.w #$0001
    trb.b glyphFirst
DrawTradeLabelRangeLoop0B:
    phx
    phy
    lda.l TradeLabelPositions,x
    sta.b tradeTextX
    lda.l TradeLabelPositions+2,x
    sta.b tradeTextY
    lda.w #$0001
    tsb.b glyphFirst
    tya
    jsr.w DrawTradeCaption
    ply
    plx
    inx
    inx
    inx
    inx
    iny
    cpy.b glyphRemaining
    bne DrawTradeLabelRangeLoop0B
    rts
DrawTradeLabelRangeEnd:
.ENDS
