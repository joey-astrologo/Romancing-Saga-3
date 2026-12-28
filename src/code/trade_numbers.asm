; Read six packed bytes from Y, X and A, high byte first.
; Reserve twelve positions, skipping up to eleven leading zeros.
.BANK 4 SLOT 0
.ORG $3BB7
.SECTION "DrawTradeFixedDigits" FORCE
DrawTradeFixedDigits:
    sta.b $1C
    stx.b $1E
    sty.b glyphRemaining
    ldy.b tradeTextStyle
    tya
    and.w #$00E0
    asl a
    sta.b glyphDelta
    stz.b glyphDeltaHigh
    tya
    and.w #$0001
    beq DrawTradeFixedDigitsAt21
    lda.w #$FFFF
    sta.b glyphDeltaHigh
    eor.b glyphDelta
    inc a
    sta.b glyphDelta
DrawTradeFixedDigitsAt21:
    sep #$30
    sty.b glyphStyle
    lda.b #$23
    sta.b glyphPrefix
    lda.b #$0B
    sta.b glyphLeading
    lda.b glyphGroupMode
    jsr.w DrawTradeDigitPair
    lda.b glyphRemaining
    jsr.w DrawTradeDigitPair
    lda.b $1F
    jsr.w DrawTradeDigitPair
    lda.b $1E
    jsr.w DrawTradeDigitPair
    lda.b $1D
    jsr.w DrawTradeDigitPair
    lda.b $1C
    jsr.w DrawTradeDigitPair
    rep #$30
    rts
DrawTradeFixedDigitsEnd:
.ENDS

; Render high nibble first.
.BANK 4 SLOT 0
.ORG $3C05
.SECTION "DrawTradeDigitPair" FORCE
DrawTradeDigitPair:
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    jsr.w DrawTradeFixedDigit
    pla
    and.b #$0F
    jsr.w DrawTradeFixedDigit
    rts
DrawTradeDigitPairEnd:
.ENDS

; Prefix digits with 23 and advance twelve pixels even when suppressed.
.BANK 4 SLOT 0
.ORG $3C14
.SECTION "DrawTradeFixedDigit" FORCE
DrawTradeFixedDigit:
    bne DrawTradeFixedDigitAt06
    lda.b glyphLeading
    bne DrawTradeFixedDigitAt0F
DrawTradeFixedDigitAt06:
    xba
    lda.b #$23
    xba
    jsr.w SelectTradeGlyph
    lda.b #$01
DrawTradeFixedDigitAt0F:
    dec a
    sta.b glyphLeading
    clc
    lda.b #$0C
    adc.b tradeTextX
    sta.b tradeTextX
    lda.b #$00
    adc.b $C0
    sta.b $C0
    rts
DrawTradeFixedDigitEnd:
.ENDS

; A low is packed byte count at X. Bits 9 and 10 request alternative
; normalization passes before stacking digits. Bit 8 controls zero suppression
; after unit captions between groups of four digits.
.BANK 4 SLOT 0
.ORG $3C34
.SECTION "DrawTradeAmount" FORCE
DrawTradeAmount:
    bit.w #$0200
    beq DrawTradeAmountAt31
    pha
    phx
    and.w #$00FF
    asl a
    asl a
    asl a
    tay
    txa
    ldx.w #$0008
    jsr.w NormalizeTradeValue
    lda.b $8F
    and.w #$00FF
    sta.b marketWork
    stz.b marketWorkMid
    stz.b marketWorkHigh
    stz.b marketWorkTop
    lda.b $90
    xba
    ora.w #$0008
    ldx.w #$0A00
    txy
    jsr.w ShiftTradeBytes
    plx
    pla
DrawTradeAmountAt31:
    bit.w #$0400
    beq DrawTradeAmountAt66
    pha
    phx
    and.w #$00FF
    asl a
    asl a
    asl a
    tay
    txa
    ldx.w #$000D
    jsr.w NormalizeTradeValue
    lda.b $8E
    sta.b marketWork
    stz.b marketWorkMid
    stz.b marketWorkHigh
    stz.b marketWorkTop
    lda.b $90
    sec
    sbc.w #$0003
    and.w #$00FF
    xba
    ora.w #$0008
    ldx.w #$0A00
    txy
    jsr.w ShiftTradeBytes
    plx
    pla
DrawTradeAmountAt66:
    sta.b $8C
    and.w #$00FF
    tay
    sep #$20
DrawTradeAmountLoop6E:
    lda.w $0000,x
    pha
    inx
    dey
    bne DrawTradeAmountLoop6E
    rep #$20
    lda.b $8C
    and.w #$01FF
    sta.b glyphRemaining
    ldy.b tradeTextStyle
    tya
    and.w #$00E0
    asl a
    sta.b glyphDelta
    stz.b glyphDeltaHigh
    tya
    and.w #$0001
    beq DrawTradeAmountAt9A
    lda.w #$FFFF
    sta.b glyphDeltaHigh
    eor.b glyphDelta
    inc a
    sta.b glyphDelta
DrawTradeAmountAt9A:
    sep #$30
    sty.b glyphStyle
    lda.b #$23
    sta.b glyphPrefix
    lda.b #$01
    sta.b glyphLeading
    stz.b glyphNonzero
DrawTradeAmountLoopA8:
    pla
    jsr.w DrawTradeAmountPair
    lda.b glyphRemaining
    dec a
    sta.b glyphRemaining
    beq DrawTradeAmountAtD3
    ldx.b glyphLeading
    bne DrawTradeAmountLoopA8
    lsr a
    bcs DrawTradeAmountLoopA8
    rep #$30
    inc.b tradeTextX
    inc.b tradeTextX
    and.w #$0003
    adc.w #$0000
    jsr.w DrawTradeCaption
    inc.b tradeTextX
    sep #$30
    lda.b glyphGroupMode
    sta.b glyphLeading
    bra DrawTradeAmountLoopA8
DrawTradeAmountAtD3:
    rep #$30
    rts
DrawTradeAmountEnd:
.ENDS

; Accumulate nonzero digits so a zero amount still prints its last zero.
.BANK 4 SLOT 0
.ORG $3D0A
.SECTION "DrawTradeAmountPair" FORCE
DrawTradeAmountPair:
    pha
    ora.b glyphNonzero
    sta.b glyphNonzero
    pla
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    jsr.w DrawTradeDigit
    lda.b glyphRemaining
    dec a
    bne DrawTradeAmountPairAt19
    lda.b glyphNonzero
    bne DrawTradeAmountPairAt19
    stz.b glyphLeading
DrawTradeAmountPairAt19:
    pla
    and.b #$0F
    jsr.w DrawTradeDigit
    rts
DrawTradeAmountPairEnd:
.ENDS

; Omit leading zeros completely and advance twelve pixels per emitted digit.
.BANK 4 SLOT 0
.ORG $3D2A
.SECTION "DrawTradeDigit" FORCE
DrawTradeDigit:
    bne DrawTradeDigitAt06
    lda.b glyphLeading
    bne DrawTradeDigitAt1C
DrawTradeDigitAt06:
    stz.b glyphLeading
    xba
    lda.b #$23
    xba
    jsr.w SelectTradeGlyph
    clc
    lda.b #$0C
    adc.b tradeTextX
    sta.b tradeTextX
    lda.b #$00
    adc.b $C0
    sta.b $C0
DrawTradeDigitAt1C:
    rts
DrawTradeDigitEnd:
.ENDS

; Y:X:A signed. Negative values get caption 31 before magnitude conversion.
.BANK 4 SLOT 0
.ORG $3D47
.SECTION "DrawTradeSignedValue" FORCE
DrawTradeSignedValue:
    phy
    ply
    bpl DrawTradeSignedValueAt33
    pha
    phx
    phy
    lda.w #$0031
    jsr.w DrawTradeCaption
    pla
    eor.w #$FFFF
    sta.b marketWorkHigh
    pla
    eor.w #$FFFF
    sta.b marketWorkMid
    pla
    eor.w #$FFFF
    sta.b marketWork
    clc
    lda.b marketWork
    adc.w #$0001
    pha
    lda.b marketWorkMid
    adc.w #$0000
    tax
    lda.b marketWorkHigh
    adc.w #$0000
    tay
    pla
DrawTradeSignedValueAt33:
    jsr.w FormatTradeAmount
    lda.b tradeTextStyle
    and.w #$FF00
    ora.w #$0008
    ldx.w #$0A00
    jsr.w DrawTradeAmount
    rts
DrawTradeSignedValueEnd:
.ENDS

; Preserve the four packed scratch words for a second pass.
.BANK 4 SLOT 0
.ORG $3D8E
.SECTION "DrawSavedTradeAmount" FORCE
DrawSavedTradeAmount:
    lda.b marketWork
    pha
    lda.b marketWorkMid
    pha
    lda.b marketWorkHigh
    pha
    lda.b marketWorkTop
    pha
    lda.b tradeTextStyle
    and.w #$FF00
    ora.w #$0008
    ldx.w #$0A00
    jsr.w DrawTradeAmount
    pla
    sta.b marketWorkTop
    pla
    sta.b marketWorkHigh
    pla
    sta.b marketWorkMid
    pla
    sta.b marketWork
    rts
DrawSavedTradeAmountEnd:
.ENDS

; Preserve the three binary words while rendering with sign.
.BANK 4 SLOT 0
.ORG $3DB7
.SECTION "DrawSavedTradeValue" FORCE
DrawSavedTradeValue:
    lda.b marketWork
    pha
    ldx.b marketWorkMid
    phx
    ldy.b marketWorkHigh
    phy
    jsr.w DrawTradeSignedValue
    pla
    sta.b marketWorkHigh
    pla
    sta.b marketWorkMid
    pla
    sta.b marketWork
    rts
DrawSavedTradeValueEnd:
.ENDS
