; Select event by ID at 8D, then bypass normal VM stepping.
; Clear the first pattern and BG3 map. Begin at VRAM 3000.
.BANK 63 SLOT 0
.ORG $38E5
.SECTION "LoadLegendText" FORCE
LoadLegendText:
    jsl.l SelectEventLong
    stz.w $0076
    rep #$20
    ldx.w #$0000
ClearLegendUpper:
    stz.w wLegendTop,x
    inx
    inx
    cpx.w #$0020
    bne ClearLegendUpper
    ldx.w #$0000
ClearLegendLower:
    stz.w wLegendBottom,x
    inx
    inx
    cpx.w #$0020
    bne ClearLegendLower
    ldx.w #$0000
ClearLegendMap:
    stz.w wLegendMap,x
    inx
    inx
    cpx.w #$0400
    bne ClearLegendMap
    lda.w #$2002
    sta.w wLegendTileWord
    stz.w wLegendMapOffset
    sep #$20
    jsr.w CycleLegendPalette
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    rep #$20
    lda.w #$3000
    sta.b dpLegendVram
    sep #$20
    ldy.w #$0020
LoadLegendTextEnd:
.ENDS

; Compose the text and queue the last tile block, then
; map 0400 bytes at VRAM 2800.
.BANK 63 SLOT 0
.ORG $3935
.SECTION "UploadLegendPanel" FORCE
UploadLegendPanel:
    jsr.w ComposeLegendText
    jsr.w FlushLegendPatterns
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.w #$2800
    sta.b $01,x
    lda.w #$4000
    sta.b $03,x
    lda.w #$0400
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w CycleLegendPalette
    jsr.w PollPresentationFrame
    lda.b #$28
    sta.l BG3SC
    jsr.w ApplyLegendWave
    rts
UploadLegendPanelEnd:
.ENDS

; Stop at the exclusive script limit. Codes 20..23 prefix
; a second byte, 50+ encode one byte. Other codes advance a row.
.BANK 63 SLOT 0
.ORG $3971
.SECTION "ComposeLegendText" FORCE
ComposeLegendText:
    rep #$20
    lda.b dpEventCursor
    cmp.w $007B
    bcc ReadLegendCode
    sep #$20
    rts
ReadLegendCode:
    sep #$20
    lda [dpEventCursor]
    cmp.b #$20
    bcc BreakLegendLine
    cmp.b #$50
    bcs SingleLegendGlyph
    cmp.b #$24
    bcs BreakLegendLine
    bra PairLegendGlyph
SingleLegendGlyph:
    rep #$20
    lda [dpEventCursor]
    and.w #$00FF
    sta.b dpLegendCode
    inc.b dpEventCursor
    sep #$20
    bra EmitLegendGlyph
PairLegendGlyph:
    rep #$20
    lda [dpEventCursor]
    xba
    sta.b dpLegendCode
    inc.b dpEventCursor
    inc.b dpEventCursor
    sep #$20
EmitLegendGlyph:
    jsr.w BuildLegendCharacter
    rep #$20
    lda.w wLegendTileWord
    ldx.w wLegendMapOffset
    sta.w wLegendMap,x
    lda.w wLegendTileWord
    inc a
    inc a
    bit.w #$0010
    beq SetNextLegendTile
    clc
    adc.w #$0010
SetNextLegendTile:
    sta.w wLegendTileWord
    inc.w wLegendMapOffset
    inc.w wLegendMapOffset
    sep #$20
    bra ComposeLegendText
BreakLegendLine:
    rep #$20
    lda.w wLegendMapOffset
    and.w #$FFC0
    clc
    adc.w #$0040
    sta.w wLegendMapOffset
    inc.b dpEventCursor
    sep #$20
    bra ComposeLegendText
ComposeLegendTextEnd:
.ENDS

; Convert glyph index into a font strip. Split four
; quadrants and shift selected rows to adjust placement.
; Filling the block falls through to upload.
.BANK 63 SLOT 0
.ORG $39E9
.SECTION "BuildLegendCharacter" FORCE
BuildLegendCharacter:
    phy
    rep #$20
    ldx.b dpLegendCode
    txa
    cmp.w #$2000
    bcs IndexLegendGlyph
    sec
    sbc.w #$0050
    clc
    adc.w #$2000
IndexLegendGlyph:
    sec
    sbc.w #$2000
    sta.b dpLegendCode
    and.w #$0007
    asl a
    asl a
    asl a
    asl a
    sta.b dpLegendFontOffset
    lda.b dpLegendCode
    and.w #$03F8
    asl a
    asl a
    asl a
    asl a
    asl a
    and.w #$7F00
    clc
    adc.b dpLegendFontOffset
    sta.b dpLegendFontOffset
    sep #$20
    jsr.w BuildGlyphPlanes
    ply
    phy
    rep #$20
    ldx.w #$0000
CopyLegendTopLeft:
    lda.w wGlyphLeft,x
    sta.w wLegendTop,y
    iny
    iny
    inx
    inx
    cpx.w #$0010
    bne CopyLegendTopLeft
    ply
    phy
CopyLegendBottomLeft:
    lda.w wGlyphLeft,x
    sta.w wLegendBottom,y
    iny
    iny
    inx
    inx
    cpx.w #$0020
    bne CopyLegendBottomLeft
    ply
    phy
CopyLegendTopRight:
    lda.w wGlyphLeft,x
    sta.w wLegendTopRight,y
    iny
    iny
    inx
    inx
    cpx.w #$0030
    bne CopyLegendTopRight
    ply
    phy
CopyLegendBottomRight:
    lda.w wGlyphLeft,x
    sta.w wLegendBottomRight,y
    iny
    iny
    inx
    inx
    cpx.w #$0040
    bne CopyLegendBottomRight
    ply
    phy
    sep #$20
    tyx
    ldy.w #$0000
ShiftLegendUpperTwice:
    lsr.w wLegendTop,x
    ror.w wLegendTopRight,x
    lsr.w wLegendTop,x
    ror.w wLegendTopRight,x
    inx
    iny
    cpy.w #$000C
    bne ShiftLegendUpperTwice
ShiftLegendUpper:
    lsr.w wLegendTop,x
    ror.w wLegendTopRight,x
    inx
    iny
    cpy.w #$0010
    bne ShiftLegendUpper
    ply
    phy
    tyx
    ldy.w #$0000
ShiftLegendLower:
    lsr.w wLegendBottom,x
    ror.w wLegendBottomRight,x
    inx
    iny
    cpy.w #$0008
    bne ShiftLegendLower
    rep #$20
    pla
    clc
    adc.w #$0020
    bit.w #$0100
    beq CheckLegendBlock
    clc
    adc.w #$0100
CheckLegendBlock:
    cmp.w #$0200
    beq FlushLegendPatterns
    tay
    sep #$20
    rts
BuildLegendCharacterEnd:
.ENDS

; Queue 0200 bytes to consecutive VRAM blocks. Poll input
; and reset Y before the next batch.
.BANK 63 SLOT 0
.ORG $3ABF
.SECTION "FlushLegendPatterns" FORCE
FlushLegendPatterns:
    sep #$20
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.b dpLegendVram
    sta.b $01,x
    lda.w #$2000
    sta.b $03,x
    lda.w #$0200
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w CycleLegendPalette
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    rep #$20
    lda.b dpLegendVram
    clc
    adc.w #$0100
    sta.b dpLegendVram
    sep #$20
    ldy.w #$0000
    rts
FlushLegendPatternsEnd:
.ENDS

; Hold for A frames while updating both effects.
.BANK 63 SLOT 0
.ORG $3AFF
.SECTION "HoldLegendPanel" FORCE
HoldLegendPanel:
    pha
    jsr.w TickLegendPanel
    pla
    dec a
    bne HoldLegendPanel
    rts
HoldLegendPanelEnd:
.ENDS

; Queue color, wait or skip, then schedule HDMA.
.BANK 63 SLOT 0
.ORG $3B08
.SECTION "TickLegendPanel" FORCE
TickLegendPanel:
    jsr.w CycleLegendPalette
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    rts
TickLegendPanelEnd:
.ENDS

; Raise the current sprite group colors over 32 frames.
.BANK 63 SLOT 0
.ORG $3B12
.SECTION "FadeInLegendGroup" FORCE
FadeInLegendGroup:
    lda.b #$20
RaiseLegendSpriteColor:
    pha
    jsr.w RaiseLegendGroup
    jsr.w TickLegendPanel
    pla
    dec a
    bne RaiseLegendSpriteColor
    rts
FadeInLegendGroupEnd:
.ENDS

; Lower colors over 32 frames then hide the group
; by moving its sprites to Y=F0.
.BANK 63 SLOT 0
.ORG $3B20
.SECTION "FadeOutLegendGroup" FORCE
FadeOutLegendGroup:
    lda.b #$20
LowerLegendSpriteColor:
    pha
    jsr.w LowerLegendGroup
    jsr.w TickLegendPanel
    pla
    dec a
    bne LowerLegendSpriteColor
    lda.b dpLegendSide
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.w wLegendSpriteGroups,x
    sta.b dpLegendCode
    lda.w wLegendSpriteStart,x
    tax
HideLegendSprite:
    lda.w #$F000
    sta.w wOamShadow,x
    inx
    inx
    inx
    inx
    dec.b dpLegendCode
    bne HideLegendSprite
    sep #$20
    rts
FadeOutLegendGroupEnd:
.ENDS
