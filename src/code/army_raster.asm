; Preserve D, switch scratch to 0400 and read EC planes.
; The first glyph clears both staging rows and their spill area.
.BANK 3 SLOT 0
.ORG $0F25
.SECTION "RasterArmyGlyph" FORCE
RasterArmyGlyph:
    phd
    rep #$20
    lda.w #$0400
    tcd
    sep #$20
    lda.l wArmyTextLine
    bne RasterArmyGlyphAt49
    ldx.w #$0000
RasterArmyGlyphLoop12:
    stz.w $00BE,x
    stz.w $00BF,x
    stz.w $00FE,x
    stz.w $00FF,x
    stz.w $013E,x
    stz.w $013F,x
    stz.w $017E,x
    stz.w $017F,x
    stz.w $02DE,x
    stz.w $02DF,x
    stz.w $031E,x
    stz.w $031F,x
    stz.w $035E,x
    stz.w $035F,x
    stz.w $039E,x
    stz.w $039F,x
    inx
    inx
    cpx.w #$0040
    bcc RasterArmyGlyphLoop12
RasterArmyGlyphAt49:
    ldx.w #$0000
RasterArmyGlyphLoop4C:
    stz.b $1E,x
    stz.b $1F,x
    stz.b $2E,x
    stz.b $2F,x
    stz.b $3E,x
    stz.b $3F,x
    stz.b $4E,x
    stz.b $4F,x
    inx
    inx
    cpx.w #$0010
    bcc RasterArmyGlyphLoop4C
    lda.b #$EC
    sta.b $09
    rep #$20
    lda.w #$0000
    sta.b $07
    lda.w $0085
    and.w #$0007
    asl a
    sta.b $0E
    lda.w $0085
    and.w #$03F8
    asl a
    asl a
    clc
    adc.b $0E
    asl a
    asl a
    asl a
    tay
    sty.b $0C
    sep #$20
    lda.b #$06
    sta.b $0A
    ldx.w #$0002
    stx.b $0E
RasterArmyGlyphEnd:
.ENDS

; OR each row and its horizontal neighbors into three scanlines.
; Keep undilated ink in the other plane.
.BANK 3 SLOT 0
.ORG $0FB8
.SECTION "RasterArmyTop" FORCE
RasterArmyTop:
    lda [$07],y
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    xba
    lda [$07],y
    dey
    dey
    dey
    dey
    dey
    dey
    dey
    rep #$20
    sta.b $10
    sta.b $12
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    ora.b $2D,x
    sta.b $2D,x
    lda.b $10
    ora.b $2F,x
    sta.b $2F,x
    lda.b $10
    ora.b $31,x
    sta.b $31,x
    lda.b $11
    ora.b $1D,x
    sta.b $1D,x
    lda.b $11
    ora.b $1F,x
    sta.b $1F,x
    lda.b $11
    ora.b $21,x
    sta.b $21,x
    lda.b $12
    ora.b $2E,x
    sta.b $2E,x
    lda.b $13
    ora.b $1E,x
    sta.b $1E,x
    inx
    inx
    dec.b $0A
    beq RasterArmySeam
    jmp.w RasterArmyTop
RasterArmyTopEnd:
.ENDS

; Split the last two upper rows across the tile boundary.
.BANK 3 SLOT 0
.ORG $1016
.SECTION "RasterArmySeam" FORCE
RasterArmySeam:
    stx.b $1A
    lda [$07],y
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    xba
    lda [$07],y
    dey
    dey
    dey
    dey
    dey
    dey
    dey
    rep #$20
    sta.b $10
    sta.b $12
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    ora.b $2D,x
    sta.b $2D,x
    lda.b $10
    ora.b $2F,x
    sta.b $2F,x
    ldx.b $0E
    lda.b $10
    ora.b $4D,x
    sta.b $4D,x
    ldx.b $1A
    lda.b $11
    ora.b $1D,x
    sta.b $1D,x
    lda.b $11
    ora.b $1F,x
    sta.b $1F,x
    ldx.b $0E
    lda.b $11
    ora.b $3D,x
    sta.b $3D,x
    ldx.b $1A
    lda.b $12
    ora.b $2E,x
    sta.b $2E,x
    lda.b $13
    ora.b $1E,x
    sta.b $1E,x
    inx
    inx
    stx.b $1A
    lda [$07],y
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    xba
    lda [$07],y
    dey
    dey
    dey
    dey
    dey
    dey
    dey
    rep #$20
    sta.b $10
    sta.b $12
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    ora.b $2D,x
    sta.b $2D,x
    ldx.b $0E
    lda.b $10
    ora.b $4D,x
    sta.b $4D,x
    lda.b $10
    ora.b $4F,x
    sta.b $4F,x
    ldx.b $1A
    lda.b $11
    ora.b $1D,x
    sta.b $1D,x
    ldx.b $0E
    lda.b $11
    ora.b $3D,x
    sta.b $3D,x
    lda.b $11
    ora.b $3F,x
    sta.b $3F,x
    lda.b $12
    ora.b $4C,x
    sta.b $4C,x
    lda.b $13
    ora.b $3C,x
    sta.b $3C,x
RasterArmySeamEnd:
.ENDS

; Skip 120 bytes to the lower source and expand six rows.
.BANK 3 SLOT 0
.ORG $10D4
.SECTION "RasterArmyBottom" FORCE
RasterArmyBottom:
    rep #$20
    tya
    clc
    adc.w #$0078
    tay
    ldx.w #$0002
    stx.b $0E
    sep #$20
    lda.b #$06
    sta.b $0A
RasterArmyBottomLoop13:
    lda [$07],y
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    xba
    lda [$07],y
    dey
    dey
    dey
    dey
    dey
    dey
    dey
    rep #$20
    sta.b $10
    sta.b $12
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $10
    ora.b $4D,x
    sta.b $4D,x
    lda.b $10
    ora.b $4F,x
    sta.b $4F,x
    lda.b $10
    ora.b $51,x
    sta.b $51,x
    lda.b $11
    ora.b $3D,x
    sta.b $3D,x
    lda.b $11
    ora.b $3F,x
    sta.b $3F,x
    lda.b $11
    ora.b $41,x
    sta.b $41,x
    lda.b $12
    ora.b $4E,x
    sta.b $4E,x
    lda.b $13
    ora.b $3E,x
    sta.b $3E,x
    inx
    inx
    dec.b $0A
    bne RasterArmyBottomLoop13
RasterArmyBottomEnd:
.ENDS

; Alternate the two fill masks at 0087 and 0088. Clear
; outline bits from the fill before combining with the ink.
.BANK 3 SLOT 0
.ORG $1144
.SECTION "MaskArmyGlyph" FORCE
MaskArmyGlyph:
    ldx.w #$0000
    lda.w $0087
    sta.b $0A
    lda.w $0088
    sta.b $0C
MaskArmyGlyphLoop0D:
    lda.b $0A
    sta.b $0E
    lda.b $1F,x
    trb.b $0E
    lda.b $1E,x
    ora.b $0E
    sta.b $1E,x
    lda.b $0A
    sta.b $0E
    lda.b $2F,x
    trb.b $0E
    lda.b $2E,x
    ora.b $0E
    sta.b $2E,x
    lda.b $0A
    sta.b $0E
    lda.b $3F,x
    trb.b $0E
    lda.b $3E,x
    ora.b $0E
    sta.b $3E,x
    lda.b $0A
    sta.b $0E
    lda.b $4F,x
    trb.b $0E
    lda.b $4E,x
    ora.b $0E
    sta.b $4E,x
    inx
    inx
    lda.b $0C
    sta.b $0E
    lda.b $1F,x
    trb.b $0E
    lda.b $1E,x
    ora.b $0E
    sta.b $1E,x
    lda.b $0C
    sta.b $0E
    lda.b $2F,x
    trb.b $0E
    lda.b $2E,x
    ora.b $0E
    sta.b $2E,x
    lda.b $0C
    sta.b $0E
    lda.b $3F,x
    trb.b $0E
    lda.b $3E,x
    ora.b $0E
    sta.b $3E,x
    lda.b $0C
    sta.b $0E
    lda.b $4F,x
    trb.b $0E
    lda.b $4E,x
    ora.b $0E
    sta.b $4E,x
    inx
    inx
    cpx.w #$0010
    bcc MaskArmyGlyphLoop0D
MaskArmyGlyphEnd:
.ENDS

; Fixed pitch uses 32 bytes per character in each staging row.
.BANK 3 SLOT 0
.ORG $11CA
.SECTION "StoreArmyGridGlyph" FORCE
StoreArmyGridGlyph:
    lda.l wArmyTextGrid
    beq StorePackedArmyGlyph
    lda.b #$00
    xba
    lda.l wArmyTextLine
    rep #$20
    asl a
    asl a
    asl a
    sta.l wArmyTextLayout
    asl a
    asl a
    tay
    ldx.w #$0000
    sep #$20
StoreArmyGridGlyphLoop1E:
    lda.b $1E,x
    sta.w $00BE,y
    lda.b $2E,x
    sta.w $00CE,y
    lda.b $3E,x
    sta.w $02DE,y
    lda.b $4E,x
    sta.w $02EE,y
    inx
    iny
    cpx.w #$0010
    bcc StoreArmyGridGlyphLoop1E
    jmp.w StorePackedArmyGlyphAtBA
StoreArmyGridGlyphEnd:
.ENDS

; Split one glyph across a 16-bit boundary. Merge the current
; part into the old cell and write the spill to the next pair.
.BANK 3 SLOT 0
.ORG $1206
.SECTION "StorePackedArmyGlyph" FORCE
StorePackedArmyGlyph:
    lda.b #$00
    xba
    lda.l wArmyTextLine
    rep #$20
    asl a
    asl a
    asl a
    sta.l wArmyTextLayout
    tax
    lda.l ArmyPackedLayout,x
    tay
    lda.l ArmyPackedLayout+2,x
    sta.b $0A
    sep #$20
    lda.l ArmyPackedLayout+4,x
    sta.b $0C
    stz.b $0D
    lda.l ArmyPackedLayout+5,x
    sta.b $0E
    stz.b $0F
    lda.b #$10
    sta.b $10
    ldx.w #$0000
StorePackedArmyGlyphLoop35:
    lda.w $00CE,y
    sta.b $12
    lda.w $00BE,y
    sta.b $13
    lda.b $2E,x
    sta.b $14
    lda.b $1E,x
    sta.b $15
    lda.w $02EE,y
    sta.b $16
    lda.w $02DE,y
    sta.b $17
    lda.b $4E,x
    sta.b $18
    lda.b $3E,x
    sta.b $19
    rep #$20
    lda.b $14
    and.b $0A
    sta.b $1A
    lda.b $18
    and.b $0A
    sta.b $1C
    lda.b $0C
    beq StorePackedArmyGlyphAt72
StorePackedArmyGlyphLoop6B:
    lsr.b $1A
    lsr.b $1C
    dec a
    bne StorePackedArmyGlyphLoop6B
StorePackedArmyGlyphAt72:
    lda.b $1A
    ora.b $12
    sta.b $12
    lda.b $1C
    ora.b $16
    sta.b $16
    lda.b $0E
StorePackedArmyGlyphLoop80:
    asl.b $14
    asl.b $18
    dec a
    bne StorePackedArmyGlyphLoop80
    sep #$20
    lda.b $12
    sta.w $00CE,y
    lda.b $13
    sta.w $00BE,y
    lda.b $16
    sta.w $02EE,y
    lda.b $17
    sta.w $02DE,y
    lda.b $14
    sta.w $00EE,y
    lda.b $15
    sta.w $00DE,y
    lda.b $18
    sta.w $030E,y
    lda.b $19
    sta.w $02FE,y
    inx
    iny
    dec.b $10
    beq StorePackedArmyGlyphAtBA
    jmp.w StorePackedArmyGlyphLoop35
StorePackedArmyGlyphAtBA:
    pld
    rts
StorePackedArmyGlyphEnd:
.ENDS
