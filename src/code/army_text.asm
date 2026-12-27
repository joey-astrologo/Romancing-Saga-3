; Decode to a glyph or control stop. Advance the cursor by Y
; and wait one update per glyph. Style bits 04 and 08 bound length.
.BANK 3 SLOT 0
.ORG $062C
.SECTION "PrintArmyText" FORCE
PrintArmyText:
    jsr.w DecodeArmyText
    lda.b $2C
    bne PrintArmyTextAt4A
    rep #$20
    tya
    clc
    adc.b armyTextPtr
    sta.b armyTextPtr
    sep #$20
    ldx.b $2E
    phx
    jsr.w RasterArmyGlyph
    plx
    stx.b $2E
    jsr.w QueueArmyGlyph
    jsr.w AdvanceArmyGlyph
    inc.b armyTextIndex
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    lda.b armyTextStyle
    bit.b #$08
    beq PrintArmyTextAt3A
    dec.b armyTextRemaining
    beq PrintArmyTextAt4A
    ldx.b armyTextPtr
    cpx.b armyTextEnd
    bcc PrintArmyText
    bra PrintArmyTextAt4A
PrintArmyTextAt3A:
    bit.b #$04
    beq PrintArmyTextAt44
    dec.b armyTextRemaining
    bne PrintArmyText
    bra PrintArmyTextAt4A
PrintArmyTextAt44:
    ldx.b armyTextPtr
    cpx.b armyTextEnd
    bcc PrintArmyText
PrintArmyTextAt4A:
    rts
PrintArmyTextEnd:
.ENDS

; For the region view, clamp the row and shift left to fit.
; Mode 20 pads to length with the FA:B1EA space.
.BANK 3 SLOT 0
.ORG $0677
.SECTION "DrawArmyText" FORCE
DrawArmyText:
    lda.l wStrategyMode
    bit.b #$80
    bne DrawArmyGlyphs
    lda.b #$17
    cmp.b armyTextY
    bcs DrawArmyTextAt12
    sta.b armyTextY
    sta.b armyTextRow
DrawArmyTextAt12:
    jsr.w MeasureArmyLabel
    asl a
    clc
    adc.b armyTextX
    cmp.b #$1E
    bcc DrawArmyGlyphs
    sec
    sbc.b #$1E
    sta.b $2C
    lda.b armyTextX
    sec
    sbc.b $2C
    sta.b armyTextX
    sta.b armyTextColumn
DrawArmyTextEnd:
.ENDS

; Advance without a frame wait. Reuse the raster and DMA path.
.BANK 3 SLOT 0
.ORG $06A2
.SECTION "DrawArmyGlyphs" FORCE
DrawArmyGlyphs:
    jsr.w DecodeArmyText
    lda.b $2C
    bne DrawArmyGlyphsAt62
    rep #$20
    tya
    clc
    adc.b armyTextPtr
    sta.b armyTextPtr
    sep #$20
    ldx.b $2E
    phx
    jsr.w RasterArmyGlyph
    plx
    stx.b $2E
    jsr.w QueueArmyGlyph
    jsr.w AdvanceArmyGlyph
    inc.b armyTextIndex
    lda.b armyTextIndex
    lda.b armyTextStyle
    bit.b #$20
    beq DrawArmyGlyphsAt42
    dec.b armyTextRemaining
    beq DrawArmyGlyphsAt62
    ldx.b armyTextPtr
    cpx.b armyTextEnd
    bcc DrawArmyGlyphs
    ldx.w #$B1EA
    stx.b armyTextPtr
    inx
    stx.b armyTextEnd
    lda.b #$FA
    sta.b armyTextBank
    bra DrawArmyGlyphs
DrawArmyGlyphsAt42:
    bit.b #$08
    beq DrawArmyGlyphsAt52
    dec.b armyTextRemaining
    beq DrawArmyGlyphsAt62
    ldx.b armyTextPtr
    cpx.b armyTextEnd
    bcc DrawArmyGlyphs
    bra DrawArmyGlyphsAt62
DrawArmyGlyphsAt52:
    bit.b #$04
    beq DrawArmyGlyphsAt5C
    dec.b armyTextRemaining
    bne DrawArmyGlyphs
    bra DrawArmyGlyphsAt62
DrawArmyGlyphsAt5C:
    ldx.b armyTextPtr
    cpx.b armyTextEnd
    bcc DrawArmyGlyphs
DrawArmyGlyphsAt62:
    rts
DrawArmyGlyphsEnd:
.ENDS

; Lock bit 80 around construction of six nine-byte transfers.
; Update two map rows, then four tile chunks at VRAM 6800.
.BANK 3 SLOT 0
.ORG $0705
.SECTION "QueueArmyGlyph" FORCE
QueueArmyGlyph:
    lda.b #$80
    tsb.b armyTextStyle
    lda.b armyTextGrid
    rep #$20
    beq QueueArmyGlyphAt1A
    ldx.b armyTextLayout
    lda.l ArmyGridLayout,x
    sta.b $32
    lda.l ArmyGridLayout+6,x
    sta.b $34
    bra QueueArmyGlyphAt28
QueueArmyGlyphAt1A:
    ldx.b armyTextLayout
    lda.l ArmyPackedLayout,x
    sta.b $32
    lda.l ArmyPackedLayout+6,x
    sta.b $34
QueueArmyGlyphAt28:
    sep #$20
    stz.b $30
    lda.w $0007
    sta.b $31
    lda.b armyTextY
    sta.b $2D
    lda.b armyTextX
    sta.b $2C
    jsr.w IndexArmyCell
    sep #$20
    lda.w wArmyTextCount
    sta.b armyFactor
    lda.b #$36
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
    lda.b $34
    rep #$20
    bne QueueArmyGlyphAt68
    lda.b armyTextTile
    ora.b $2E
    sta.w $0000,x
    inc a
    sta.w $0002,x
    clc
    adc.w #$0010
    sta.w $0042,x
    dec a
    sta.w $0040,x
QueueArmyGlyphAt68:
    txa
    sta.w wArmyTextSource,y
    clc
    adc.w #$0040
    sta.w $0517,y
    lda.b $2C
    lsr a
    clc
    adc.b $30
    sta.w wArmyTextAddress,y
    clc
    adc.w #$0020
    sta.w $0513,y
    lda.w #$0004
    sta.w wArmyTextLength,y
    sta.w $051A,y
    lda.w #$0020
    sta.w $0523,y
    sta.w $052C,y
    sta.w $0535,y
    sta.w $053E,y
    lda.b armyTextPriorTile
    asl a
    asl a
    asl a
    clc
    adc.w #$6800
    sta.w $051C,y
    clc
    adc.w #$0080
    sta.w $0525,y
    lda.b armyTextTile
    asl a
    asl a
    asl a
    clc
    adc.w #$6800
    sta.w $052E,y
    clc
    adc.w #$0080
    sta.w $0537,y
    lda.b $32
    clc
    adc.w #$00BE
    sta.w $0520,y
    clc
    adc.w #$0020
    sta.w $0532,y
    lda.b $32
    clc
    adc.w #$02DE
    sta.w $0529,y
    clc
    adc.w #$0020
    sta.w $053B,y
    sep #$20
    lda.b $35
    beq QueueArmyGlyphAt10C
    rep #$20
    lda.w #$0001
    sta.w $0523,y
    sta.w $052C,y
    lda.w $052E,y
    sta.w $051C,y
    lda.w $0537,y
    sta.w $0525,y
    lda.w $0520,y
    sta.w $0532,y
    lda.w $0529,y
    sta.w $053B,y
    sep #$20
QueueArmyGlyphAt10C:
    lda.b #$7F
    sta.w wArmyTextBank,y
    sta.w $0519,y
    lda.b #$7F
    sta.w $0522,y
    sta.w $052B,y
    sta.w $0534,y
    sta.w $053D,y
    lda.b #$01
    sta.w wArmyTextMode,y
    sta.w $0515,y
    sta.w $051E,y
    sta.w $0527,y
    sta.w $0530,y
    sta.w $0539,y
    lda.b #$18
    sta.w wArmyTextPort,y
    sta.w $0516,y
    sta.w $051F,y
    sta.w $0528,y
    sta.w $0531,y
    sta.w $053A,y
    inc.w wArmyTextCount
    lda.b #$80
    trb.b armyTextStyle
    rts
QueueArmyGlyphEnd:
.ENDS

; Preserve the prior pair. At column 14 advance a tile row too.
; Wrap at tile 180. Suppress the step for shared cells.
.BANK 3 SLOT 0
.ORG $0857
.SECTION "AdvanceArmyGlyph" FORCE
AdvanceArmyGlyph:
    ldx.b armyTextTile
    stx.b armyTextPriorTile
    ldx.b armyTextLayout
    lda.b armyTextGrid
    beq AdvanceArmyGlyphAt12
    lda.l ArmyGridLayout+6,x
    bne AdvanceArmyGlyphAt42
    bra AdvanceArmyGlyphAt18
AdvanceArmyGlyphAt12:
    lda.l ArmyPackedLayout+6,x
    bne AdvanceArmyGlyphAt42
AdvanceArmyGlyphAt18:
    rep #$20
    lda.b armyTextTile
    and.w #$000F
    cmp.w #$000E
    bne AdvanceArmyGlyphAt2C
    lda.b armyTextTile
    clc
    adc.w #$0012
    bra AdvanceArmyGlyphAt30
AdvanceArmyGlyphAt2C:
    lda.b armyTextTile
    inc a
    inc a
AdvanceArmyGlyphAt30:
    sta.b armyTextTile
    cmp.w #$0180
    bne AdvanceArmyGlyphAt3C
    lda.w #$0000
    sta.b armyTextTile
AdvanceArmyGlyphAt3C:
    sep #$20
    inc.b armyTextX
    inc.b armyTextX
AdvanceArmyGlyphAt42:
    rts
AdvanceArmyGlyphEnd:
.ENDS

; Read a big-endian ten-bit glyph below 24 or a single byte
; from 50 up. Only 24..46 have proved control vectors.
.BANK 3 SLOT 0
.ORG $089A
.SECTION "DecodeArmyText" FORCE
DecodeArmyText:
    ldy.w #$0000
ReadPanelCode:
    lda.b #$00
    xba
    lda [armyTextPtr],y
    cmp.b #$24
    bcc DecodeArmyTextAt33
    cmp.b #$50
    bcs DecodeArmyTextAt18
    sec
    sbc.b #$24
    asl a
    tax
    jmp (ArmyTextControls,x)
DecodeArmyTextAt18:
    sec
    sbc.b #$50
    sta.w $0085
    bne DecodeArmyTextAt2A
    lda.b armyTextStyle
    bit.b #$10
    beq DecodeArmyTextAt2A
    inc.b $2C
    bra ReturnPanelCode
DecodeArmyTextAt2A:
    stz.w $0086
    stz.w $0084
    iny
    bra DecodeArmyTextAt47
DecodeArmyTextAt33:
    rep #$20
    lda [armyTextPtr],y
    xba
    and.w #$03FF
    sta.w $0085
    sep #$20
    lda.b #$01
    sta.w $0084
    iny
    iny
DecodeArmyTextAt47:
    stz.b $2C
ReturnPanelCode:
    rts
DecodeArmyTextEnd:
.ENDS

; 24. Return to the left and move down two tile rows.
.BANK 3 SLOT 0
.ORG $092E
.SECTION "NewArmyTextRow" FORCE
NewArmyTextRow:
    stz.b armyTextIndex
    lda.b armyTextColumn
    sta.b armyTextX
    inc.b armyTextY
    inc.b armyTextY
    iny
    jmp.w ReadPanelCode
NewArmyTextRowEnd:
.ENDS

; 25. Use the next byte as a timeout.
.BANK 3 SLOT 0
.ORG $093C
.SECTION "DelayArmyText" FORCE
DelayArmyText:
    iny
    lda [armyTextPtr],y
    phy
    jsr.w WaitForArmyText
    ply
    iny
    jmp.w ReadPanelCode
DelayArmyTextEnd:
.ENDS

; Allow A to shorten the delay.
.BANK 3 SLOT 0
.ORG $0948
.SECTION "WaitForArmyText" FORCE
WaitForArmyText:
    sta.w wArmyTextWait
WaitForArmyTextLoop03:
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    lda.b #$80
    bit.b armyKeys
    bne WaitForArmyTextAt14
    dec.w wArmyTextWait
    bne WaitForArmyTextLoop03
WaitForArmyTextAt14:
    rts
WaitForArmyTextEnd:
.ENDS

; 26. Select the speaker and color, open three rows.
.BANK 3 SLOT 0
.ORG $095D
.SECTION "OpenArmySpeech" FORCE
OpenArmySpeech:
    iny
    lda [armyTextPtr],y
    asl a
    tax
    lda.l ArmyPanelStyles,x
    sta.w $0093
    lda.l ArmyPanelStyles+1,x
    sta.w $0028
    lda.b #$03
    sta.w $0092
    phy
    jsr.w OpenArmyPanel
    ply
    iny
    jmp.w ReadPanelCode
OpenArmySpeechEnd:
.ENDS

; 3E. Eight rows with negative BG3 offset.
.BANK 3 SLOT 0
.ORG $097E
.SECTION "OpenTallArmySpeech" FORCE
OpenTallArmySpeech:
    iny
    lda [armyTextPtr],y
    asl a
    tax
    lda.l ArmyPanelStyles,x
    sta.w $0093
    lda.l ArmyPanelStyles+1,x
    sta.w $0028
    lda.b #$08
    sta.w $0092
    phy
    jsr.w OpenTallArmyPanel
    ply
    iny
    jmp.w ReadPanelCode
OpenTallArmySpeechEnd:
.ENDS

; 40. Fifteen glyphs wide at the bottom.
.BANK 3 SLOT 0
.ORG $099F
.SECTION "OpenWideArmySpeech" FORCE
OpenWideArmySpeech:
    iny
    lda [armyTextPtr],y
    asl a
    tax
    lda.l ArmyPanelStyles,x
    sta.w $0093
    lda.l ArmyPanelStyles+1,x
    sta.w $0028
    lda.b #$03
    sta.w $0092
    phy
    jsr.w OpenBottomArmyPanel
    ply
    iny
    jmp.w ReadPanelCode
OpenWideArmySpeechEnd:
.ENDS

; Save the outer cursor, limit, style, count and attributes.
.BANK 3 SLOT 0
.ORG $09CA
.SECTION "SaveArmyText" FORCE
SaveArmyText:
    lda.b armyTextBank
    sta.w wArmyTextSave
    ldx.b armyTextPtr
    stx.w $C95B
    ldx.b armyTextEnd
    stx.w $C95D
    ldx.b armyTextStyle
    stx.w $C95F
    ldx.b $2E
    stx.w $C961
    rts
SaveArmyTextEnd:
.ENDS

; Resume the outer string after an insertion.
.BANK 3 SLOT 0
.ORG $09E4
.SECTION "RestoreArmyText" FORCE
RestoreArmyText:
    lda.w wArmyTextSave
    sta.b armyTextBank
    ldx.w $C95B
    stx.b armyTextPtr
    ldx.w $C95D
    stx.b armyTextEnd
    ldx.w $C95F
    stx.b armyTextStyle
    ldx.w $C961
    stx.b $2E
    rts
RestoreArmyTextEnd:
.ENDS
