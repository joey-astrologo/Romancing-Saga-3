; Return from trait selection skips the default name copy.
.BANK 5 SLOT 0
.ORG $8AD2
.SECTION "OpenHeroKeyboard" FORCE
OpenHeroKeyboard:
    stz.w wHeroKeyboard
    jsr.w HideMenuSprites
    lda.b #$01
    sta.b heroLayerMain
    sta.b heroLayerSub
    jsr.w WaitMenuVBlank
    lda.b #$08
    sta.b menuTextColumn
    stz.b $07
    lda.b #$07
    sta.b menuTextLine
    lda.b #$03
    sta.b $09
    jsr.w DrawLateMenuBar
    lda.b #$25
    jsr.w SelectMenuString
    rep #$20
    lda.w #$2D30
    sta.w wMenuTransferB
    lda.w #$0480
    sta.w wHeroTransferLength
    lda.w #$0012
    sta.b menuTextColumn
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    lda.b #$02
    sta.b menuTextColumn
    lda.b #$14
    sta.b menuTextLine
    ldy.w #$4C00
    sty.b menuTextBase
    lda.b #$0A
    sta.b menuTextWidth
    ldy.w #$01C6
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    jsr.w WaitMenuVBlank
    lda.b heroResume
    beq CopyHeroName
    brl SetupHeroKeys
OpenHeroKeyboardEnd:
.ENDS

; Copy eight bytes indexed by member ID from FD:1480.
; Count non-50 bytes and position the final cursor.
.BANK 5 SLOT 0
.ORG $8B39
.SECTION "CopyHeroName" FORCE
CopyHeroName:
    lda.w wHeroMember
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    lda.w #$F300
    sta.b menuWorkPtr
    sep #$20
    lda.b #$7E
    sta.b heroTextBank
    ldy.w #$0000
    stz.b $40
    lda.b #$08
    sta.b $41
CopyHeroNameLoop20:
    lda.l $FD1480,x
    sta [menuWorkPtr],y
    cmp.b #$50
    beq CopyHeroNameAt2C
    inc.b $40
CopyHeroNameAt2C:
    inx
    iny
    dec.b $41
    bne CopyHeroNameLoop20
    lda.b $40
    sta.w wHeroNameLength
    ldy.w #$4C00
    sty.b menuTextBase
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b #$08
    sta.b $68
    lda.b #$07
    sta.b menuTextColumn
    lda.b #$03
    sta.b menuTextLine
    ldy.w #$03DE
    sty.b $44
CopyHeroNameLoop52:
    ldy.w #$01F2
    sty.b menuTextValue
    lda.b $40
    beq CopyHeroNameAt6B
    dec.b $40
    rep #$20
    lda.b $44
    sta.b menuTextValue
    clc
    adc.w #$0004
    sta.b $44
    sep #$20
CopyHeroNameAt6B:
    lda.b #$01
    sta.b menuTextWidth
    jsr.w QueueMenuText
    inc.b menuTextColumn
    dec.b $68
    bne CopyHeroNameLoop52
    lda.b #$FD
    sta.b heroTextBank
    rep #$20
    lda.w #$3EF0
    sta.w wMenuTransferB
    lda.w #$0200
    sta.w wHeroTransferLength
    lda.w wHeroMember
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.w #$1480
    sta.b menuWorkPtr
    stz.b menuTextBase
    sep #$20
    lda.b #$08
    sta.b menuTextColumn
    jsr.w RenderMenuField
    jsr.w WaitMenuVBlank
CopyHeroNameEnd:
.ENDS

; Prepare page labels, glyphs, portrait and input cursor.
.BANK 5 SLOT 0
.ORG $8BE0
.SECTION "SetupHeroKeys" FORCE
SetupHeroKeys:
    lda.b #$2C
    jsr.w SelectMenuString
    rep #$20
    lda.w #$2430
    sta.w wMenuTransferB
    lda.w #$01C0
    sta.w wHeroTransferLength
    lda.w #$0007
    sta.b menuTextColumn
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    jsr.w HighlightHeroPage
    lda.b #$19
    sta.b menuTextColumn
    lda.b #$17
    sta.b menuTextLine
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$01FE
    sty.b menuTextValue
    jsr.w QueueMenuText
    jsr.w WaitMenuVBlank
    jsr.w DrawHeroKeys
    stz.b menuTextColumn
    stz.b menuTextBase
    ldx.w #$6000
    stx.b menuTextValue
    ldx.w #$0000
    stx.b menuTileCursor
    lda.w wHeroType
    jsr.w LoadPortraitByType
    lda.w wHeroType
    sta.b menuTextColumn
    lda.b #$80
    sta.b menuTextBase
    ldx.w #$0000
    stx.b menuTextValue
    jsr.w QueuePortraitPalette
    lda.b #$4C
    sta.b heroMap
    lda.b #$13
    sta.b heroLayerMain
    sta.b heroLayerSub
    stz.w wHeroAnimation
    stz.w wHeroColumn
    stz.w wHeroKeyRow
SetupHeroKeysEnd:
.ENDS

; Row zero switches pages. B returns to protagonist choice.
; Up wraps to the confirmation row, down skips inactive cells.
.BANK 5 SLOT 0
.ORG $8C54
.SECTION "PollHeroKeyboard" FORCE
PollHeroKeyboard:
    jsr.w WaitMenuVBlank
    lda.b #$50
    sta.w $2002
    lda.b #$3C
    sta.w $2003
    lda.w wHeroKeyRow
    beq PollHeroKeyboardAt15
    brl MoveHeroKeyHorizontal
PollHeroKeyboardAt15:
    lda.b #$02
    sta.b menuTextColumn
    lda.b #$10
    sta.b menuTextLine
    ldy.w #$4C00
    sty.b menuTextBase
    lda.b #$07
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$14
    sta.w $2001
    lda.b #$89
    sta.w $2000
    lda.w wHeroKeyboard
    beq PollHeroKeyboardAt47
    lda.b #$B9
    sta.w $2000
PollHeroKeyboardAt47:
    jsr.w ReadMenuButtons
    lda.b menuTextColumn
    cmp.b #$02
    bne PollHeroKeyboardAt53
    brl CancelHeroName
PollHeroKeyboardAt53:
    jsr.w ReadMenuHorizontal
    lda.b menuTextColumn
    cmp.b #$01
    bne PollHeroKeyboardAt6F
    dec.w wHeroKeyboard
    lda.w wHeroKeyboard
    and.b #$01
    sta.w wHeroKeyboard
    jsr.w DrawHeroKeys
    jsr.w HighlightHeroPage
    bra PollHeroKeyboardAt84
PollHeroKeyboardAt6F:
    cmp.b #$02
    bne PollHeroKeyboardAt84
    inc.w wHeroKeyboard
    lda.w wHeroKeyboard
    and.b #$01
    sta.w wHeroKeyboard
    jsr.w DrawHeroKeys
    jsr.w HighlightHeroPage
PollHeroKeyboardAt84:
    jsr.w ReadMenuVertical
    lda.b menuTextColumn
    cmp.b #$01
    bne PollHeroKeyboardAt94
    lda.b #$0A
    sta.w wHeroKeyRow
    bra PollHeroKeyboardAtAA
PollHeroKeyboardAt94:
    cmp.b #$02
    bne PollHeroKeyboardAtAA
SearchFirstHeroKey:
    inc.w wHeroKeyRow
    jsr.w ReadHeroKey
    cmp.b #$FF
    beq SearchFirstHeroKey
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w HighlightHeroGlyph
PollHeroKeyboardAtAA:
    brl TickNamePreview
PollHeroKeyboardEnd:
.ENDS

; Index one of two nine-row tables, eleven entries per row.
.BANK 5 SLOT 0
.ORG $8D01
.SECTION "ReadHeroKey" FORCE
ReadHeroKey:
    lda.w wHeroKeyRow
    dec a
    sta.b $38
    asl a
    sta.b $39
    asl a
    asl a
    clc
    adc.b $38
    adc.b $39
    adc.w wHeroColumn
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wHeroKeyboard
    bne ReadHeroKeyAt27
    lda.l HeroFirstKeys,x
    sta.b heroKeyboardSlot
    rts
ReadHeroKeyAt27:
    lda.l HeroSecondKeys,x
    sta.b heroKeyboardSlot
    rts
ReadHeroKeyEnd:
.ENDS

; Wrap and skip FF cells. Row ten is the end button.
.BANK 5 SLOT 0
.ORG $8D2F
.SECTION "MoveHeroKeyHorizontal" FORCE
MoveHeroKeyHorizontal:
    cmp.b #$0A
    bne MoveHeroKeyHorizontalAt07
    brl PollEndNameButton
MoveHeroKeyHorizontalAt07:
    lda.b #$02
    sta.b menuTextColumn
    lda.b #$10
    sta.b menuTextLine
    ldy.w #$4C00
    sty.b menuTextBase
    lda.b #$07
    sta.b menuTextWidth
    ldy.w #$0086
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.w wHeroColumn
    asl a
    asl a
    asl a
    clc
    adc.b #$81
    sta.w $2000
    lda.w wHeroKeyRow
    dec a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b #$2C
    sta.w $2001
    jsr.w ReadMenuHorizontal
    lda.b menuTextColumn
    bne MoveHeroKeyHorizontalAt49
    brl MoveHeroKeyVertical
MoveHeroKeyHorizontalAt49:
    cmp.b #$01
    bne MoveHeroKeyHorizontalAt6B
    jsr.w RestoreHeroKey
PreviousHeroKey:
    dec.w wHeroColumn
    lda.w wHeroColumn
    cmp.b #$FF
    bne MoveHeroKeyHorizontalAt5F
    lda.b #$0A
    sta.w wHeroColumn
MoveHeroKeyHorizontalAt5F:
    jsr.w ReadHeroKey
    cmp.b #$FF
    beq PreviousHeroKey
    jsr.w HighlightHeroGlyph
    bra MoveHeroKeyHorizontalAt8B
MoveHeroKeyHorizontalAt6B:
    cmp.b #$02
    bne MoveHeroKeyHorizontalAt8B
    jsr.w RestoreHeroKey
NextHeroKey:
    inc.w wHeroColumn
    lda.w wHeroColumn
    cmp.b #$0B
    bne MoveHeroKeyHorizontalAt81
    lda.b #$00
    sta.w wHeroColumn
MoveHeroKeyHorizontalAt81:
    jsr.w ReadHeroKey
    cmp.b #$FF
    beq NextHeroKey
    jsr.w HighlightHeroGlyph
MoveHeroKeyHorizontalAt8B:
    brl TickNamePreview
MoveHeroKeyHorizontalEnd:
.ENDS

; Skip unavailable cells and clear the next preview
; when returning to the page selector.
.BANK 5 SLOT 0
.ORG $8DBD
.SECTION "MoveHeroKeyVertical" FORCE
MoveHeroKeyVertical:
    jsr.w ReadMenuVertical
    lda.b menuTextColumn
    bne MoveHeroKeyVerticalAt0A
    brl AppendHeroGlyph
MoveHeroKeyVerticalAt0A:
    cmp.b #$01
    bne MoveHeroKeyVerticalAt45
    jsr.w RestoreHeroKey
PreviousHeroKeyRow:
    dec.w wHeroKeyRow
    lda.w wHeroKeyRow
    cmp.b #$00
    bne MoveHeroKeyVerticalAt39
    lda.w wHeroNameLength
    cmp.b #$08
    beq MoveHeroKeyVerticalAt37
    clc
    adc.b #$07
    sta.b menuTextColumn
    lda.b #$03
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$01F2
    sty.b menuTextValue
    jsr.w QueueMenuText
MoveHeroKeyVerticalAt37:
    bra MoveHeroKeyVerticalAt62
MoveHeroKeyVerticalAt39:
    jsr.w ReadHeroKey
    cmp.b #$FF
    beq PreviousHeroKeyRow
    jsr.w HighlightHeroGlyph
    bra MoveHeroKeyVerticalAt62
MoveHeroKeyVerticalAt45:
    cmp.b #$02
    bne MoveHeroKeyVerticalAt62
    jsr.w RestoreHeroKey
NextHeroKeyRow:
    inc.w wHeroKeyRow
    lda.w wHeroKeyRow
    cmp.b #$0A
    bne MoveHeroKeyVerticalAt58
    bra MoveHeroKeyVerticalAt62
MoveHeroKeyVerticalAt58:
    jsr.w ReadHeroKey
    cmp.b #$FF
    beq NextHeroKeyRow
    jsr.w HighlightHeroGlyph
MoveHeroKeyVerticalAt62:
    brl TickNamePreview
MoveHeroKeyVerticalEnd:
.ENDS

; Refuse a ninth character. Load one glyph through the
; selected page and append its byte to the live name.
.BANK 5 SLOT 0
.ORG $8E22
.SECTION "AppendHeroGlyph" FORCE
AppendHeroGlyph:
    jsr.w ReadMenuButtons
    lda.b menuTextColumn
    cmp.b #$01
    beq AppendHeroGlyphAt0C
    brl EraseHeroGlyph
AppendHeroGlyphAt0C:
    lda.w wHeroNameLength
    cmp.b #$08
    bne AppendHeroGlyphAt1D
    lda.b #$01
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    brl TickNamePreview
AppendHeroGlyphAt1D:
    clc
    adc.b #$07
    sta.b menuTextColumn
    lda.b #$03
    sta.b menuTextLine
    ldy.w #$4C00
    sty.b menuTextBase
    lda.b #$01
    sta.b menuTextWidth
    rep #$20
    lda.w wHeroNameLength
    and.w #$00FF
    asl a
    asl a
    clc
    adc.w #$03DE
    sta.b menuTextValue
    asl a
    asl a
    asl a
    clc
    adc.w #$2000
    sta.w wMenuTransferB
    stz.b menuTileCursor
    sep #$20
    jsr.w QueueMenuText
    lda.b #$1F
    sta.b $38
    lda.w wHeroKeyboard
    beq AppendHeroGlyphAt5D
    lda.b #$22
    sta.b $38
AppendHeroGlyphAt5D:
    lda.b $38
    jsr.w SelectMenuString
    jsr.w ReadHeroKey
    rep #$20
    and.w #$00FF
    clc
    adc.b menuWorkPtr
    sta.b menuWorkPtr
    lda.w #$0040
    sta.w wHeroTransferLength
    lda.w #$0001
    sta.b menuTextColumn
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    lda.w wHeroNameLength
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda [menuWorkPtr]
    sta.l wHeroNameLong,x
    inc.w wHeroNameLength
    jsr.w HighlightHeroGlyph
    jsr.w WaitMenuVBlank
    lda.b #$06
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    brl TickNamePreview
AppendHeroGlyphEnd:
.ENDS

; B removes one character and restores the 50 pad byte.
; An empty name produces the refusal cue.
.BANK 5 SLOT 0
.ORG $8EC7
.SECTION "EraseHeroGlyph" FORCE
EraseHeroGlyph:
    cmp.b #$02
    beq EraseHeroGlyphAt07
    brl TickNamePreview
EraseHeroGlyphAt07:
    ldy.w #$4C00
    sty.b menuTextBase
    ldy.w #$0000
    sty.b menuTileCursor
    lda.w wHeroNameLength
    beq EraseHeroGlyphAt53
    cmp.b #$08
    beq EraseHeroGlyphAt2F
    clc
    adc.b #$07
    sta.b menuTextColumn
    lda.b #$03
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$01F2
    sty.b menuTextValue
    jsr.w QueueMenuText
EraseHeroGlyphAt2F:
    dec.w wHeroNameLength
    lda.w wHeroNameLength
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.b #$50
    sta.l wHeroNameLong,x
    jsr.w HighlightHeroGlyph
    jsr.w WaitMenuVBlank
    lda.b #$05
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    brl TickNamePreview
EraseHeroGlyphAt53:
    lda.b #$01
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    brl TickNamePreview
EraseHeroGlyphEnd:
.ENDS

; Flag a return to the last group and redraw the roster.
.BANK 5 SLOT 0
.ORG $8F24
.SECTION "CancelHeroName" FORCE
CancelHeroName:
    lda.b #$05
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    jsr.w HideMenuSprites
    lda.b #$01
    sta.b heroLayerSub
    sta.b heroLayerMain
    jsr.w WaitMenuVBlank
    lda.b #$01
    sta.b heroResume
    brl RefreshHeroGrid
CancelHeroNameEnd:
.ENDS

; Mark the end button. Up seeks a valid key in the last
; row. Down returns to row zero.
.BANK 5 SLOT 0
.ORG $8F3E
.SECTION "PollEndNameButton" FORCE
PollEndNameButton:
    lda.b #$50
    sta.w $2002
    lda.b #$3C
    sta.w $2003
    lda.b #$B8
    sta.w $2000
    lda.b #$BC
    sta.w $2001
    lda.b #$19
    sta.b menuTextColumn
    lda.b #$17
    sta.b menuTextLine
    ldy.w #$4C00
    sty.b menuTextBase
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$01FE
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuHighlight
    lda.w wHeroNameLength
    cmp.b #$08
    beq PollEndNameButtonAt4E
    clc
    adc.b #$07
    sta.b menuTextColumn
    lda.b #$03
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$01F2
    sty.b menuTextValue
    jsr.w QueueMenuText
PollEndNameButtonAt4E:
    lda.b #$02
    sta.b menuTextColumn
    lda.b #$10
    sta.b menuTextLine
    ldy.w #$4C00
    sty.b menuTextBase
    lda.b #$07
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    jsr.w ReadMenuHorizontal
    jsr.w ReadMenuVertical
    lda.b menuTextColumn
    cmp.b #$01
    bne PollEndNameButtonAtA0
SearchBottomHeroKey:
    dec.w wHeroKeyRow
    jsr.w ReadHeroKey
    cmp.b #$FF
    beq SearchBottomHeroKey
    lda.b #$19
    sta.b menuTextColumn
    lda.b #$17
    sta.b menuTextLine
    ldy.w #$4C00
    sty.b menuTextBase
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$01FE
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    jsr.w HighlightHeroGlyph
    bra ConfirmHeroName
PollEndNameButtonAtA0:
    cmp.b #$02
    bne ConfirmHeroName
    lda.b #$19
    sta.b menuTextColumn
    lda.b #$17
    sta.b menuTextLine
    ldy.w #$4C00
    sty.b menuTextBase
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$01FE
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    stz.w wHeroKeyRow
PollEndNameButtonEnd:
.ENDS

; A requires at least one byte before the next screen.
.BANK 5 SLOT 0
.ORG $9003
.SECTION "ConfirmHeroName" FORCE
ConfirmHeroName:
    jsr.w ReadMenuButtons
    lda.b menuTextColumn
    cmp.b #$01
    bne TickNamePreview
CheckHeroLength:
    lda.w wHeroNameLength
    bne HeroNameAccepted
    lda.b #$01
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    stz.b $03
    stz.b $04
ConfirmHeroNameEnd:
.ENDS

; Start goes directly to confirmation. Animate the portrait
; and restore the old key before leaving the page.
.BANK 5 SLOT 0
.ORG $901C
.SECTION "TickNamePreview" FORCE
TickNamePreview:
    lda.b $04
    cmp.b #$10
    beq CheckHeroLength
    lda.w wHeroAnimation
    inc a
    and.b #$1F
    sta.w wHeroAnimation
    lsr a
    lsr a
    lsr a
    sta.b menuTextBase
    sta.b $68
    ldx.w #$6000
    stx.b menuTextValue
    ldx.w #$0000
    stx.b menuTileCursor
    lda.w wHeroType
    jsr.w LoadPortraitByType
    lda.b $68
    sta.b $0B
    stz.b menuTextColumn
    stz.b menuTextBase
    lda.b #$14
    sta.b menuTextValue
    lda.b #$0C
    sta.b $0F
    stz.b $12
    jsr.w DrawFixedPortrait
    brl PollHeroKeyboard
HeroNameAccepted:
    lda.b #$06
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    lda.w wHeroKeyRow
    beq DrawHeroStarMenu
    cmp.b #$0A
    beq DrawHeroStarMenu
    jsr.w RestoreHeroKey
    jsr.w WaitMenuVBlank
TickNamePreviewEnd:
.ENDS

; Show the selected key and the next insertion preview
; unless the name already fills all eight slots.
.BANK 5 SLOT 0
.ORG $98D2
.SECTION "HighlightHeroGlyph" FORCE
HighlightHeroGlyph:
    php
    sep #$20
    ldy.w #$4C00
    sty.b menuTextBase
    lda.w wHeroNameLength
    cmp.b #$08
    beq HighlightHeroGlyphAt30
    clc
    adc.b #$07
    sta.b menuTextColumn
    lda.b #$03
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    rep #$20
    lda.b heroKeyboardSlot
    and.w #$00FF
    asl a
    asl a
    clc
    adc.w #$0258
    sta.b menuTextValue
    sep #$20
    jsr.w QueueMenuHighlight
HighlightHeroGlyphAt30:
    lda.w wHeroColumn
    clc
    adc.b #$12
    sta.b menuTextColumn
    lda.w wHeroKeyRow
    dec a
    asl a
    clc
    adc.b #$05
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    rep #$20
    lda.b heroKeyboardSlot
    and.w #$00FF
    asl a
    asl a
    clc
    adc.w #$0258
    sta.b menuTextValue
    sep #$20
    jsr.w QueueMenuHighlight
    plp
    rts
HighlightHeroGlyphEnd:
.ENDS

; Redraw one keyboard cell with normal attributes.
.BANK 5 SLOT 0
.ORG $992E
.SECTION "RestoreHeroKey" FORCE
RestoreHeroKey:
    php
    sep #$20
    lda.w wHeroColumn
    clc
    adc.b #$12
    sta.b menuTextColumn
    lda.w wHeroKeyRow
    dec a
    asl a
    clc
    adc.b #$05
    sta.b menuTextLine
    ldy.w #$4C00
    sty.b menuTextBase
    lda.b #$01
    sta.b menuTextWidth
    jsr.w ReadHeroKey
    rep #$20
    and.w #$00FF
    asl a
    asl a
    clc
    adc.w #$0258
    sta.b menuTextValue
    stz.b menuTileCursor
    sep #$20
    jsr.w QueueMenuText
    plp
    rts
RestoreHeroKeyEnd:
.ENDS

; Apply opposite highlighting to the two page labels.
.BANK 5 SLOT 0
.ORG $9965
.SECTION "HighlightHeroPage" FORCE
HighlightHeroPage:
    php
    sep #$20
    lda.b #$13
    sta.b menuTextColumn
    lda.b #$02
    sta.b menuTextLine
    ldy.w #$4C00
    sty.b menuTextBase
    lda.b #$04
    sta.b menuTextWidth
    ldy.w #$01A6
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    lda.w wHeroKeyboard
    beq HighlightHeroPageAt28
    jsr.w QueueMenuText
    bra HighlightHeroPageAt2B
HighlightHeroPageAt28:
    jsr.w QueueMenuHighlight
HighlightHeroPageAt2B:
    lda.b #$19
    sta.b menuTextColumn
    lda.b #$04
    sta.b menuTextWidth
    ldy.w #$01B6
    sty.b menuTextValue
    lda.w wHeroKeyboard
    bne HighlightHeroPageAt42
    jsr.w QueueMenuText
    bra HighlightHeroPageAt45
HighlightHeroPageAt42:
    jsr.w QueueMenuHighlight
HighlightHeroPageAt45:
    plp
    rts
HighlightHeroPageEnd:
.ENDS

; Three graphics batches per page. Blank positions differ
; on the two layouts.
.BANK 5 SLOT 0
.ORG $99AC
.SECTION "DrawHeroKeys" FORCE
DrawHeroKeys:
    php
    sep #$20
    lda.b #$1F
    sta.b $68
    lda.w wHeroKeyboard
    beq DrawHeroKeysAt10
    lda.b #$22
    sta.b $68
DrawHeroKeysAt10:
    lda.b $68
    inc.b $68
    jsr.w SelectMenuString
    rep #$20
    lda.w #$32C0
    sta.w wMenuTransferB
    lda.w #$0780
    sta.w wHeroTransferLength
    lda.w #$001E
    sta.b menuTextColumn
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.b #$1C
    sta.b menuTextColumn
    lda.b #$07
    sta.b menuTextLine
    ldy.w #$4C00
    sty.b menuTextBase
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$09
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b $68
    inc.b $68
    jsr.w SelectMenuString
    rep #$20
    lda.w #$3680
    sta.w wMenuTransferB
    lda.w #$0780
    sta.w wHeroTransferLength
    lda.w #$001E
    sta.b menuTextColumn
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.w wHeroKeyboard
    bne DrawHeroKeysAt100
    lda.b #$1C
    sta.b menuTextColumn
    lda.b #$07
    sta.b menuTextLine
    ldy.w #$4C00
    sty.b menuTextBase
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$18
    sta.b menuTextColumn
    lda.b #$09
    sta.b menuTextLine
    lda.b #$05
    sta.b menuTextWidth
    ldy.w #$031C
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$11
    sta.b menuTextLine
    lda.b #$05
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$13
    sta.b menuTextLine
    lda.b #$05
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$15
    sta.b menuTextLine
    lda.b #$05
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$11
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$036C
    sty.b menuTextValue
    jsr.w QueueMenuText
    brl DrawHeroKeysAt184
DrawHeroKeysAt100:
    lda.b #$1C
    sta.b menuTextColumn
    lda.b #$07
    sta.b menuTextLine
    ldy.w #$4C00
    sty.b menuTextBase
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$031C
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$18
    sta.b menuTextColumn
    lda.b #$09
    sta.b menuTextLine
    lda.b #$04
    sta.b menuTextWidth
    jsr.w QueueMenuText
    lda.b #$1C
    sta.b menuTextColumn
    lda.b #$09
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$18
    sta.b menuTextColumn
    lda.b #$11
    sta.b menuTextLine
    lda.b #$05
    sta.b menuTextWidth
    ldy.w #$036C
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$13
    sta.b menuTextLine
    lda.b #$05
    sta.b menuTextWidth
    jsr.w QueueMenuText
    lda.b #$1A
    sta.b menuTextColumn
    lda.b #$15
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$0394
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$18
    sta.b menuTextColumn
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$0398
    sty.b menuTextValue
    jsr.w QueueMenuText
DrawHeroKeysAt184:
    lda.b $68
    jsr.w SelectMenuString
    rep #$20
    lda.w #$3A40
    sta.w wMenuTransferB
    lda.w #$0540
    sta.w wHeroTransferLength
    lda.w #$0015
    sta.b menuTextColumn
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    plp
    rts
DrawHeroKeysEnd:
.ENDS
