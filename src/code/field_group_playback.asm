; Mode four only. Other values leave window DMA alone.
.BANK 63 SLOT 0
.ORG $9120
.SECTION "TestFieldWindow" FORCE
TestFieldWindow:
    lda.w wMapMode
    cmp.b #$04
    bne TestFieldWindowAt0A
    jsr.w ShapeFieldWindow
TestFieldWindowAt0A:
    rtl
TestFieldWindowEnd:
.ENDS

; Start at line 152 with the left-edge samples at 91B0.
; Repeat FF through row 223 and enable WH0 and WH1 on HDMA 0.
.BANK 63 SLOT 0
.ORG $912B
.SECTION "ShapeFieldWindow" FORCE
ShapeFieldWindow:
    lda.b #$E4
    sta.w wWordLineTable
    lda.b #$25
    sta.w $C826
    lda.b #$C4
    sta.w $C827
    lda.b #$FC
    sta.w $C828
    lda.b #$ED
    sta.w $C829
    lda.b #$C4
    sta.w $C82A
    stz.w $C82B
    rep #$20
    ldx.w #$C425
    ldy.w #$C427
    lda.w #$FF00
    sta.w wWordScanlines
    lda.w #$01BD
    phb
    mvn $7E,$7E
    plb
    sep #$20
    ldx.w #$0000
    ldy.w #$0130
ShapeFieldWindowLoop3F:
    lda.l $FF91B0,x
    sta.w wWordScanlines,y
    cmp.b #$FF
    beq ShapeFieldWindowAt4F
    inx
    iny
    iny
    bra ShapeFieldWindowLoop3F
ShapeFieldWindowAt4F:
    lda.b #$FF
    sta.w wWordScanlines,y
    iny
    iny
    cpy.w #$01C0
    bne ShapeFieldWindowAt4F
    lda.b #$01
    trb.b dpPendingHdma
    lda.b #$41
    sta.l DMAP0
    lda.b #$26
    sta.l BBAD0
    rep #$20
    lda.w #$C825
    sta.l A1TL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    sta.l DASB0
    lda.b #$01
    tsb.b dpPendingHdma
    rts
ShapeFieldWindowEnd:
.ENDS

; Section bit 3 gates playback.
.BANK 63 SLOT 0
.ORG $91C9
.SECTION "TickMapGroups" FORCE
TickMapGroups:
    lda.w wMapGroups
    beq ReturnMapGroup
    jsr.w DispatchMapGroup
TickMapGroupsEnd:
.ENDS

; Mode one is a no-op.
.BANK 63 SLOT 0
.ORG $91D1
.SECTION "ReturnMapGroup" FORCE
ReturnMapGroup:
    rtl
ReturnMapGroupEnd:
.ENDS

; Mode zero toggles the selected tile palettes.
.BANK 63 SLOT 0
.ORG $91D2
.SECTION "DispatchMapGroup" FORCE
DispatchMapGroup:
    lda.w wMapGroupMode
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jmp (MapGroupModes,x)
DispatchMapGroupEnd:
.ENDS

; Each nonempty group occupies sixteen bytes of cells.
; Bit 7 is the palette phase, low bits count down to a
; randomized reload. Stop at the first zero count.
.BANK 63 SLOT 0
.ORG $91E5
.SECTION "ToggleMapGroups" FORCE
ToggleMapGroups:
    ldx.w #$0000
    ldy.w #$0000
ToggleMapGroupsLoop06:
    lda.w wMapGroupCounts,x
    sta.b $8E
    beq ToggleMapGroupsAt49
    phy
    lda.w wMapGroupTimers,x
    and.b #$80
    sta.b $8D
    lda.w wMapGroupTimers,x
    and.b #$7F
    bne ToggleMapGroupsAt36
    lda.b $8D
    eor.b #$80
    sta.b $8D
    jsr.w ApplyMapGroup
    lda.b #$10
    sta.b $0D
    stz.b $0C
    jsl.l RandomRangeLong
    ora.b $8D
    sta.w wMapGroupTimers,x
    bra ToggleMapGroupsAt3C
ToggleMapGroupsAt36:
    dec a
    ora.b $8D
    sta.w wMapGroupTimers,x
ToggleMapGroupsAt3C:
    rep #$20
    pla
    clc
    adc.w #$0010
    tay
    sep #$20
    inx
    bra ToggleMapGroupsLoop06
ToggleMapGroupsAt49:
    rts
ToggleMapGroupsEnd:
.ENDS

; Read column, row and tile. In the alternate phase replace
; the original palette with seven. Always select layer one.
.BANK 63 SLOT 0
.ORG $922F
.SECTION "ApplyMapGroup" FORCE
ApplyMapGroup:
    lda.w wMapGroupData,y
    sta.b $90
    lda.w wMapGroupY,y
    sta.b $91
    lda.b $8D
    beq ApplyMapGroupAt1F
    rep #$20
    lda.w wMapGroupWord,y
    and.w #$E3FF
    ora.w #$1C00
    sta.b $96
    sep #$20
    bra ApplyMapGroupAt28
ApplyMapGroupAt1F:
    rep #$20
    lda.w wMapGroupWord,y
    sta.b $96
    sep #$20
ApplyMapGroupAt28:
    lda.b #$01
    sta.b $99
    jsr.w WriteGroupTile
    iny
    iny
    iny
    iny
    dec.b $8E
    bne ApplyMapGroup
    rts
ApplyMapGroupEnd:
.ENDS

; Update the plane in 7F unconditionally. Check both
; wrapped intervals before queuing a visible word. Toggle
; the screen bit when crossing the horizontal midpoint.
.BANK 63 SLOT 0
.ORG $926B
.SECTION "WriteGroupTile" FORCE
WriteGroupTile:
    phx
    phy
    lda.b $91
    sta.l WRMPYA
    lda.w wMapWidth
    sta.l WRMPYB
    stz.b $9A
    rep #$20
    lda.b $99
    asl a
    tay
    lda.w wLayerNW,y
    and.w #$FC00
    sta.b $93
    lda.b $90
    and.w #$00FF
    clc
    adc.l RDMPYL
    asl a
    clc
    adc.w wMapLayerOne,y
    tax
    lda.b $96
    sta.l $7F0000,x
    lda.b $99
    tay
    sep #$20
    lda.w wLayerLeft,y
    cmp.w wLayerRight,y
    bcs WriteGroupTileAt54
    lda.b $90
    cmp.w wLayerLeft,y
    bcc WriteGroupTileAt51
    dec a
    cmp.w wLayerRight,y
    bcs WriteGroupTileAt51
    bra WriteGroupTileAt69
WriteGroupTileAt51:
    ply
    plx
    rts
WriteGroupTileAt54:
    lda.b $90
    cmp.w wLayerLeft,y
    bcs WriteGroupTileAt69
    inc a
    cmp.w wLayerRight,y
    bcs WriteGroupTileAt51
    lda.b $90
    clc
    adc.w wMapColumns
    sta.b $90
WriteGroupTileAt69:
    lda.w wLayerTop,y
    cmp.w wLayerBottom,y
    bcs WriteGroupTileAt80
    lda.b $91
    cmp.w wLayerTop,y
    bcc WriteGroupTileAt51
    dec a
    cmp.w wLayerBottom,y
    bcs WriteGroupTileAt51
    bra WriteGroupTileAt95
WriteGroupTileAt80:
    lda.b $91
    cmp.w wLayerTop,y
    bcs WriteGroupTileAt95
    inc a
    cmp.w wLayerBottom,y
    bcs WriteGroupTileAt51
    lda.b $91
    clc
    adc.w wMapRows
    sta.b $91
WriteGroupTileAt95:
    lda.b $90
    sec
    sbc.w wLayerLeft,y
    clc
    adc.w wLayerRingLeft,y
    cmp.b #$20
    bcc WriteGroupTileAtAF
    cmp.b #$40
    bcs WriteGroupTileAtAF
    pha
    lda.b $94
    eor.b #$04
    sta.b $94
    pla
WriteGroupTileAtAF:
    and.b #$1F
    sta.b $93
    lda.b $91
    sec
    sbc.w wLayerTop,y
    clc
    adc.w wLayerRingTop,y
    rep #$20
    and.w #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.b $93
    ldx.b dpQueue1900Cursor
    sta.b $00,x
    lda.b $96
    sta.b $02,x
    inx
    inx
    inx
    inx
    lda.w #$0000
    sta.b $00,x
    stx.b dpQueue1900Cursor
    sep #$20
    ply
    plx
    rts
WriteGroupTileEnd:
.ENDS

; Isolated long wrapper for the vertical blank wait.
.BANK 63 SLOT 0
.ORG $934C
.SECTION "WaitMapGroupFrame" FORCE
WaitMapGroupFrame:
    jsl.l WaitForVBlank
    rtl
WaitMapGroupFrameEnd:
.ENDS
