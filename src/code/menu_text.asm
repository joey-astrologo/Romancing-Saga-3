; Append a decimal number to the tile queue. Suppress leading
; zeros but emit the units position. Preserve the map base and X.
.BANK 5 SLOT 0
.ORG $CBA8
.SECTION "QueueMenuNumber" FORCE
QueueMenuNumber:
    php
    phx
    sep #$20
    lda.b #$7E
    sta.b $80
    rep #$20
    lda.w #$3FDE
    sta.b menuNumberQueue
    ldy.b menuTileCursor
    lda.b menuTextColumn
    and.w #$00FF
    sta.b menuTextColumn
    lda.b menuTextLine
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b menuTextColumn
    adc.b menuTextBase
    sta [menuNumberQueue],y
    iny
    iny
    lda.b menuTextWidth
    sta [menuNumberQueue],y
    iny
    lda.b menuTextBase
    pha
    lda.b menuTextWidth
    and.w #$001F
    sta.b menuTextIndex
    dec a
    sta.b menuScratch
    beq EmitMenuUnits
    asl a
    tax
ReadMenuDivisor:
    lda.l MenuDecimalPowers,x
    dex
    dex
    sta.b menuTextBase
    lda.b menuTextValue
    sta.b menuTextColumn
    jsr.w DivideMenuWord
    lda.b menuTextBase
    sta.b menuTextValue
    lda.b menuTextColumn
    beq CheckMenuLeadingZero
EmitMenuDigit:
    stz.b menuTextIndex
    asl a
    asl a
    clc
    adc.w #$0002
    ora.w #$2000
    sta [menuNumberQueue],y
    iny
    iny
    inc a
    inc a
    sta [menuNumberQueue],y
    iny
    iny
    bra NextMenuDigit
CheckMenuLeadingZero:
    lda.b menuTextIndex
    beq EmitMenuDigit
    lda.w #$2000
    sta [menuNumberQueue],y
    iny
    iny
    sta [menuNumberQueue],y
    iny
    iny
NextMenuDigit:
    dec.b menuScratch
    bne ReadMenuDivisor
EmitMenuUnits:
    lda.b menuTextValue
    asl a
    asl a
    clc
    adc.w #$0002
    ora.w #$2000
    sta [menuNumberQueue],y
    iny
    iny
    inc a
    inc a
    sta [menuNumberQueue],y
    iny
    iny
    lda.w #$00FF
    sta [menuNumberQueue],y
    sty.b menuTileCursor
    rep #$20
    pla
    sta.b menuTextBase
    plx
    plp
    rts
QueueMenuNumberEnd:
.ENDS

; Multiply the word at 06 by the byte at 0A using two hardware
; products. Return 24 bits at 06..08.
.BANK 5 SLOT 0
.ORG $F70C
.SECTION "MultiplyMenuPrice" FORCE
MultiplyMenuPrice:
    php
    sep #$20
    lda.b menuFactor
    sta.l WRMPYA
    lda.b menuProduct
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l RDMPYL
    sta.b menuProduct
    lda.l $004217
    sta.b menuScratchHigh
    lda.b menuProduct+1
    sta.l WRMPYB
    lda.b menuScratchHigh
    sta.b menuProduct+1
    stz.b menuProduct+2
    rep #$20
    clc
    lda.l RDMPYL
    adc.b menuProduct+1
    sta.b menuProduct+1
    plp
    rts
MultiplyMenuPriceEnd:
.ENDS

; Unsigned shift and subtract, two bits per pass for eight passes.
; Replace 06 with quotient and 0A with remainder.
.BANK 5 SLOT 0
.ORG $F744
.SECTION "DivideMenuWord" FORCE
DivideMenuWord:
    php
    phx
    rep #$20
    lda.w #$0000
    sta.b menuQuotient
    ldx.w #$0008
DivideMenuPair:
    asl.b menuQuotient
    asl.b menuDividend
    rol a
    cmp.b menuDivisor
    bcc DivideMenuSecondBit
    sbc.b menuDivisor
    inc.b menuQuotient
DivideMenuSecondBit:
    asl.b menuQuotient
    asl.b menuDividend
    rol a
    cmp.b menuDivisor
    bcc NextMenuPair
    sbc.b menuDivisor
    inc.b menuQuotient
NextMenuPair:
    dex
    bne DivideMenuPair
    sta.b menuDivisor
    lda.b menuQuotient
    sta.b menuDividend
    plx
    plp
    rts
DivideMenuWordEnd:
.ENDS

; Use attributes 2400. Other entry points select 2800 or 2000.
.BANK 5 SLOT 0
.ORG $D836
.SECTION "QueueMenuHighlight" FORCE
QueueMenuHighlight:
    php
    phy
    phx
    sep #$20
    ldy.w #$2400
    sty.b menuTextPalette
    bra BeginMenuTextPacket
QueueMenuHighlightEnd:
.ENDS

; Alternate palette for the same row packet format.
.BANK 5 SLOT 0
.ORG $D842
.SECTION "QueueMenuAlternate" FORCE
QueueMenuAlternate:
    php
    phy
    phx
    sep #$20
    ldy.w #$2800
    sty.b menuTextPalette
    bra BeginMenuTextPacket
QueueMenuAlternateEnd:
.ENDS

; Normal palette. Preserve X, Y and flags on all three paths.
; Offset 10 points to the free position in the tile queue.
.BANK 5 SLOT 0
.ORG $D84E
.SECTION "QueueMenuText" FORCE
QueueMenuText:
    php
    phy
    phx
    sep #$20
    ldy.w #$2000
    sty.b menuTextPalette
    bra BeginMenuTextPacket
QueueMenuTextEnd:
.ENDS

; Read column, row and width from [75] using the byte cursor
; at 3E. FF as column ends the stream.
.BANK 5 SLOT 0
.ORG $D85A
.SECTION "ReadMenuTextHeader" FORCE
ReadMenuTextHeader:
    sep #$20
    ldy.b menuTextIndex
    lda [menuWorkPtr],y
    iny
    cmp.b #$FF
    bne ReadMenuTextBounds
    rep #$20
    brl EndMenuTextPacket
ReadMenuTextBounds:
    sta.b menuTextColumn
    lda [menuWorkPtr],y
    iny
    sta.b menuTextLine
    lda [menuWorkPtr],y
    iny
    sta.b menuTextWidth
    sty.b menuTextIndex
    rep #$20
    bra WriteMenuTextHeader
ReadMenuTextHeaderEnd:
.ENDS

; FFFF at 0E selects the stream form. Otherwise draw a single span.
.BANK 5 SLOT 0
.ORG $D87C
.SECTION "BeginMenuTextPacket" FORCE
BeginMenuTextPacket:
    ldy.w #$0000
    sty.b menuTextIndex
    ldx.b menuTileCursor
NextMenuTextPacket:
    rep #$20
    lda.b menuTextValue
    cmp.w #$FFFF
    bne WriteMenuTextHeader
    bra ReadMenuTextHeader
BeginMenuTextPacketEnd:
.ENDS

; Destination is base + 32 * row + column. Emit address and count.
; In stream mode each input word supplies a tile pair, separated by two.
.BANK 5 SLOT 0
.ORG $D88E
.SECTION "WriteMenuTextHeader" FORCE
WriteMenuTextHeader:
    lda.b menuTextColumn
    and.w #$00FF
    sta.b menuTextColumn
    lda.b menuTextLine
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b menuTextColumn
    adc.b menuTextBase
    sta.w wMenuTiles,x
    inx
    inx
    lda.b menuTextWidth
    sta.w wMenuTiles,x
    inx
    lda.b menuTextValue
    sta.b menuScratch
    cmp.w #$FFFF
    bne QueueMenuTextSpan
    lda.b menuTextWidth
    and.w #$00FF
    sta.b $3A
    ldy.b menuTextIndex
CopyMenuTextPair:
    lda [menuWorkPtr],y
    iny
    iny
    ora.b menuTextPalette
    sta.w wMenuTiles,x
    inx
    inx
    inc a
    inc a
    sta.w wMenuTiles,x
    inx
    inx
    dec.b $3A
    bne CopyMenuTextPair
    sty.b menuTextIndex
    brl NextMenuTextPacket
WriteMenuTextHeaderEnd:
.ENDS

; Advance tile numbers by two per half. Bit 15 reverses each pair.
.BANK 5 SLOT 0
.ORG $D8DC
.SECTION "QueueMenuTextSpan" FORCE
QueueMenuTextSpan:
    lda.b menuTextValue
    beq QueueMenuBlanks
    lda.b menuTextWidth
    and.w #$00FF
    sta.b $3A
EmitMenuTilePair:
    lda.b menuScratch
    inc.b menuScratch
    inc.b menuScratch
    bit.w #$8000
    bne ReverseMenuPair
    ora.b menuTextPalette
    sta.w wMenuTiles,x
    lda.b menuScratch
    inc.b menuScratch
    inc.b menuScratch
    ora.b menuTextPalette
    sta.w $3FE0,x
    inx
    inx
    inx
    inx
    bra TestMenuSpanLength
ReverseMenuPair:
    ora.b menuTextPalette
    sta.w $3FE0,x
    lda.b menuScratch
    inc.b menuScratch
    inc.b menuScratch
    ora.b menuTextPalette
    sta.w wMenuTiles,x
    inx
    inx
    inx
    inx
TestMenuSpanLength:
    dec.b $3A
    bne EmitMenuTilePair
    bra EndMenuTextPacket
QueueMenuTextSpanEnd:
.ENDS

; A zero starting tile clears the requested width.
.BANK 5 SLOT 0
.ORG $D922
.SECTION "QueueMenuBlanks" FORCE
QueueMenuBlanks:
    lda.b menuTextWidth
    and.w #$00FF
    sta.b $3A
    lda.w #$2000
EmitMenuBlank:
    sta.w wMenuTiles,x
    inx
    inx
    sta.w wMenuTiles,x
    inx
    inx
    dec.b $3A
    bne EmitMenuBlank
QueueMenuBlanksEnd:
.ENDS

; Terminate the queue, remember the next tile number, unwind.
.BANK 5 SLOT 0
.ORG $D93A
.SECTION "EndMenuTextPacket" FORCE
EndMenuTextPacket:
    lda.w #$00FF
    sta.w wMenuTiles,x
    stx.b menuTileCursor
    lda.b menuScratch
    sta.b menuTextValue
    plx
    ply
    plp
    rts
EndMenuTextPacketEnd:
.ENDS

; Use A as a word index into FD:F976. Offsets are relative to FA08.
.BANK 5 SLOT 0
.ORG $DD03
.SECTION "SelectMenuString" FORCE
SelectMenuString:
    php
    phx
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FDF976,x
    clc
    adc.w #$FA08
    sta.b menuWorkPtr
    sep #$20
    lda.b #$FD
    sta.b menuWorkPtr+$2
    plx
    plp
    rts
SelectMenuStringEnd:
.ENDS

; Draw the requested number of cells from [75], advancing by
; 64 bytes per cell in transfer buffer B.
.BANK 5 SLOT 0
.ORG $DE03
.SECTION "RenderMenuString" FORCE
RenderMenuString:
    php
    phx
    phy
    rep #$20
    ldy.w #$0000
    lda.b menuGlyphOffset
    and.w #$00FF
    sta.b menuFontCount
    lda.b menuTextBase
    sta.b menuGlyphOffset
RenderUnboundedCell:
    lda [menuWorkPtr],y
    jsr.w RenderMenuGlyph
    rep #$20
    lda.b menuGlyphOffset
    clc
    adc.w #$0040
    sta.b menuGlyphOffset
    dec.b menuFontCount
    bne RenderUnboundedCell
    ply
    plx
    plp
    rts
RenderMenuStringEnd:
.ENDS

; Bound the start of each glyph by the byte count. Pad remaining
; cells with code 50. The final pair can read across the field end.
.BANK 5 SLOT 0
.ORG $DE2D
.SECTION "RenderMenuField" FORCE
RenderMenuField:
    php
    phx
    phy
    rep #$20
    ldy.w #$0000
    lda.b menuGlyphOffset
    and.w #$00FF
    sta.b menuFontCount
    sta.b menuByteLimit
    lda.b menuTextBase
    sta.b menuGlyphOffset
CheckMenuFieldLimit:
    cpy.b menuByteLimit
    bcc ReadMenuFieldCode
    lda.w #$0050
    bra RenderMenuFieldCell
ReadMenuFieldCode:
    lda [menuWorkPtr],y
RenderMenuFieldCell:
    jsr.w RenderMenuGlyph
    rep #$20
    lda.b menuGlyphOffset
    clc
    adc.w #$0040
    sta.b menuGlyphOffset
    dec.b menuFontCount
    bne CheckMenuFieldLimit
    ply
    plx
    plp
    rts
RenderMenuFieldEnd:
.ENDS

; Codes 30..3F select ED:C240 strips. Copy 64 alternating bytes.
.BANK 5 SLOT 0
.ORG $DE62
.SECTION "RenderMenuGlyph" FORCE
RenderMenuGlyph:
    sep #$20
    cmp.b #$30
    bcc DecodeMenuGlyph
    cmp.b #$40
    bcs DecodeMenuGlyph
    iny
    phy
    phx
    ldy.b menuGlyphOffset
    sec
    sbc.b #$30
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tax
    sep #$20
    lda.b #$40
    sta.b menuScratch
CopyMenuStrip:
    lda.l $EDC240,x
    inx
    inx
    sta.w wMenuFontBuffer,y
    iny
    iny
    dec.b menuScratch
    bne CopyMenuStrip
    plx
    ply
    rts
RenderMenuGlyphEnd:
.ENDS

; Codes 50 and up use one byte. For lower codes swap the pair
; and use its low twelve bits to address an EC glyph.
.BANK 5 SLOT 0
.ORG $DE95
.SECTION "DecodeMenuGlyph" FORCE
DecodeMenuGlyph:
    cmp.b #$50
    bcc SelectLongMenuGlyph
    rep #$20
    and.w #$00FF
    iny
    brl SelectShortMenuGlyph
SelectLongMenuGlyph:
    rep #$20
    xba
    iny
    iny
    rep #$20
    sta.b menuScratch
    and.w #$0FFF
    lsr a
    lsr a
    lsr a
    sta.b $3A
    lda.b menuScratch
    and.w #$0007
    asl a
    asl a
    asl a
    asl a
    sta.b menuGlyphSource
    sep #$20
    lda.b #$EC
    sta.b menuGlyphSource+2
    lda.b $3A
    clc
    adc.b menuGlyphSource+1
    sta.b menuGlyphSource+1
    bra ExpandMenuGlyph
DecodeMenuGlyphEnd:
.ENDS

; Subtract 50 and split the glyph index into row and column.
.BANK 5 SLOT 0
.ORG $DECD
.SECTION "SelectShortMenuGlyph" FORCE
SelectShortMenuGlyph:
    rep #$20
    and.w #$00FF
    sec
    sbc.w #$0050
    sta.b menuScratch
    lsr a
    lsr a
    lsr a
    sta.b $3A
    lda.b menuScratch
    and.w #$0007
    asl a
    asl a
    asl a
    asl a
    sta.b menuGlyphSource
    sep #$20
    lda.b #$EC
    sta.b menuGlyphSource+2
    lda.b $3A
    clc
    adc.b menuGlyphSource+1
    sta.b menuGlyphSource+1
SelectShortMenuGlyphEnd:
.ENDS

; Copy two adjacent groups of eight lines from the top of the
; glyph and two from offset 80. X advances through the staging buffer.
.BANK 5 SLOT 0
.ORG $DEF5
.SECTION "ExpandMenuGlyph" FORCE
ExpandMenuGlyph:
    phy
    phx
    ldx.b menuGlyphOffset
    ldy.w #$0000
    jsr.w CopyMenuGlyphLines
    jsr.w CopyMenuGlyphLines
    ldy.w #$0080
    jsr.w CopyMenuGlyphLines
    jsr.w CopyMenuGlyphLines
    plx
    ply
    rts
ExpandMenuGlyphEnd:
.ENDS

; Insert eight source bytes into alternate bitplane bytes.
.BANK 5 SLOT 0
.ORG $DF0E
.SECTION "CopyMenuGlyphLines" FORCE
CopyMenuGlyphLines:
    lda [menuGlyphSource],y
    sta.w wMenuFontBuffer,x
    iny
    lda [menuGlyphSource],y
    sta.w wMenuFontBuffer+2,x
    iny
    lda [menuGlyphSource],y
    sta.w wMenuFontBuffer+4,x
    iny
    lda [menuGlyphSource],y
    sta.w wMenuFontBuffer+6,x
    iny
    lda [menuGlyphSource],y
    sta.w wMenuFontBuffer+8,x
    iny
    lda [menuGlyphSource],y
    sta.w wMenuFontBuffer+10,x
    iny
    lda [menuGlyphSource],y
    sta.w wMenuFontBuffer+12,x
    iny
    lda [menuGlyphSource],y
    sta.w wMenuFontBuffer+14,x
    iny
    rep #$20
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    rts
CopyMenuGlyphLinesEnd:
.ENDS

; Select the packed EA source, call the C4 reader, and queue
; 380 bytes. Clear the unused alternating bytes after transfer.
.BANK 5 SLOT 0
.ORG $DF49
.SECTION "LoadMenuGraphic" FORCE
LoadMenuGraphic:
    php
    sep #$20
    jsr.w WaitMenuVBlank
    stz.b menuResult+1
    stz.b menuResult+$5
    rep #$20
    lda.b menuTextColumn
    asl a
    tax
    lda.l $EA0000,x
    clc
    adc.w #$0080
    tax
    sep #$20
    ldy.w #$2B28
    lda.b #$7E
    xba
    lda.b #$EA
    jsl.l TradeServiceTwo
    jsr.w WaitMenuVBlank
    rep #$20
    lda.b menuTextBase
    xba
    asl a
    clc
    adc.w #$4000
    sta.w wMenuTransferB
    lda.w #$0380
    sta.w wMenuTransferB+$2
    sep #$20
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    lda.b #$00
ClearMenuOddPlane:
    iny
    sta.w wMenuFontBuffer,y
    iny
    cpy.w #$0380
    bne ClearMenuOddPlane
    plp
    rts
LoadMenuGraphicEnd:
.ENDS

; Hide the last 54 sprites starting at OAM offset 128.
.BANK 5 SLOT 0
.ORG $DF9C
.SECTION "HideMenuOverlay" FORCE
HideMenuOverlay:
    php
    sep #$20
    ldx.w #$0128
    lda.b #$1B
    sta.b menuScratch
    bra SetMenuHiddenY
HideMenuOverlayEnd:
.ENDS

; Hide all 128 sprites by putting E2 in their Y bytes.
.BANK 5 SLOT 0
.ORG $DFA8
.SECTION "HideMenuSprites" FORCE
HideMenuSprites:
    php
    sep #$20
    ldx.w #$0000
    lda.b #$40
    sta.b menuScratch
SetMenuHiddenY:
    lda.b #$E2
HideMenuSpritePair:
    sta.w wMenuOam+$1,x
    inx
    inx
    inx
    inx
    sta.w wMenuOam+$1,x
    inx
    inx
    inx
    inx
    dec.b menuScratch
    bne HideMenuSpritePair
    plp
    rts
HideMenuSpritesEnd:
.ENDS

; Clear the 50-byte workspace and seed six records at stride eight.
.BANK 5 SLOT 0
.ORG $DFC8
.SECTION "ResetMemberSprites" FORCE
ResetMemberSprites:
    sep #$20
    ldx.w #$0000
    lda.b #$32
    sta.b menuScratch
    lda.b #$00
ClearMemberSprite:
    sta.w wMenuMemberSprites,x
    inx
    dec.b menuScratch
    bne ClearMemberSprite
    ldx.w #$0002
    lda.b #$06
    sta.b menuScratch
    clc
    lda.b #$03
SeedMemberSprite:
    sta.w wMenuMemberSprites,x
    adc.b #$03
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    dec.b menuScratch
    bne SeedMemberSprite
    rts
ResetMemberSpritesEnd:
.ENDS
