; For IDs FD..FF clear the graphic source, set flags and
; choose shape 0F82 for FF or 0F8C otherwise.
.BANK 0 SLOT 0
.ORG $7B01
.SECTION "SetSpecialActorShape" FORCE
SetSpecialActorShape:
    pha
    lda.w wFieldObjects,y
    ora.b #$20
    sta.w wFieldObjects,y
    lda.w wObjectFlags,y
    ora.b #$0C
    sta.w wObjectFlags,y
    lda.b #$00
    sta.w wObjectPatternBank,y
    rep #$20
    lda.w #$0000
    sta.w wObjectGraphics,y
    sta.w wObjectPattern,y
    sep #$20
    pla
    cmp.b #$FF
    beq SetSpecialActorShapeAt33
    rep #$20
    lda.w #$0F8C
    sta.w wShapeDirectory,y
    sep #$20
    rts
SetSpecialActorShapeAt33:
    rep #$20
    lda.w #$0F82
    sta.w wShapeDirectory,y
    sep #$20
    rts
SetSpecialActorShapeEnd:
.ENDS

; Directory F9:A000 supplies the graphic ID, packed address
; and palette ID. E1 supplies the frame and footprint offsets.
.BANK 0 SLOT 0
.ORG $7B3F
.SECTION "LoadActorGraphics" FORCE
LoadActorGraphics:
    cmp.b #$FD
    bcs SetSpecialActorShape
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l romFieldActors+$1,x
    and.b #$1F
    clc
    adc.b #$DA
    sta.w wObjectPatternBank,y
    lda.l romFieldActors,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    phx
    tax
    lda.l romFieldLayouts,x
    sta.w wObjectGraphics,y
    lda.l romFieldLayouts+$2,x
    sta.w wShapeDirectory,y
    plx
    lda.l romFieldActors+$1,x
    and.w #$FFE0
    sta.w wObjectPattern,y
    sep #$20
    lda.w wObjectLayer,y
    and.b #$F1
    sta.w wObjectLayer,y
    phy
    ldy.w #$0000
LoadActorGraphicsEnd:
.ENDS

; Search eight cache slots for a match or an unused entry.
; A full list replaces slot zero.
.BANK 0 SLOT 0
.ORG $7B8D
.SECTION "FindActorPalette" FORCE
FindActorPalette:
    lda.w wObjectPalettes,y
    cmp.l romFieldActors+$3,x
    beq FindActorPaletteAt2C
    cmp.b #$FF
    beq FindActorPaletteAt18
    iny
    cpy.w #$0008
    beq FindActorPaletteAt15
    bra FindActorPalette
FindActorPaletteAt15:
    ldy.w #$0000
FindActorPaletteAt18:
    tya
    inc a
    cmp.w wObjectPaletteCount
    bcc FindActorPaletteAt22
    sta.w wObjectPaletteCount
FindActorPaletteAt22:
    lda.l romFieldActors+$3,x
    sta.w wObjectPalettes,y
    jsr.w QueueActorPalette
FindActorPaletteAt2C:
    tya
    asl a
    and.b #$0E
    ply
    ora.w wObjectLayer,y
    sta.w wObjectLayer,y
    rts
FindActorPaletteEnd:
.ENDS

; Ignore special IDs. Clear the indexed palette marker.
.BANK 0 SLOT 0
.ORG $7BC5
.SECTION "ReleaseActorPalette" FORCE
ReleaseActorPalette:
    lda.w wObjectKind,y
    cmp.b #$FD
    bcs ReleaseActorPaletteAt1A
    phx
    lda.w wObjectLayer,y
    lsr a
    rep #$20
    and.w #$0007
    tax
    sep #$20
    lda.b #$FF
    sta.w wObjectPalettes,x
    plx
ReleaseActorPaletteAt1A:
    rts
ReleaseActorPaletteEnd:
.ENDS

; Queue the selected row at CGRAM 80 plus sixteen times Y.
; Palette BC uses RAM E2B6. Bit 40 of D2F3 duplicates the transfer.
.BANK 0 SLOT 0
.ORG $7BE0
.SECTION "QueueActorPalette" FORCE
QueueActorPalette:
    phx
    phy
    cmp.b #$BC
    bne QueueActorPaletteAt17
    ldx.b dpQueue0100Cursor
    rep #$20
    lda.w #$E2B6
    sta.b $03,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    bra QueueActorPaletteAt2E
QueueActorPaletteAt17:
    ldx.b dpQueue0100Cursor
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc.w #$8000
    sta.b $03,x
    sep #$20
    lda.b #$EC
    sta.b $05,x
QueueActorPaletteAt2E:
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    tya
    asl a
    asl a
    asl a
    asl a
    ora.b #$80
    sta.b $01,x
    lda.b #$20
    sta.b $06,x
    stz.b $07,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sec
    sbc.w #$0100
    tay
    sep #$20
    lda.w $D2F3
    and.b #$40
    beq QueueActorPaletteAt8F
    rep #$20
    lda.b $03,x
    sta.w $0103,y
    sep #$20
    lda.b $05,x
    sta.w $0105,y
    lda.b #$40
    sta.w $0100,y
    lda.b #$00
    sta.w $0108,y
    lda.b $01,x
    clc
    adc.b #$40
    sta.w $0101,y
    rep #$20
    lda.w #$0020
    sta.w $0106,y
    tya
    clc
    adc.w #$0008
    clc
    adc.w #$0100
    sta.b dpQueue0100Cursor
    sep #$20
QueueActorPaletteAt8F:
    ply
    plx
    rts
QueueActorPaletteEnd:
.ENDS

; Discard the stacked cell index before restoring Y.
.BANK 0 SLOT 0
.ORG $7C72
.SECTION "AbortFieldCellPop" FORCE
AbortFieldCellPop:
    plx
    ply
    rts
AbortFieldCellPopEnd:
.ENDS

; Multiply Y by map width and add X. Test and update the
; two-bit cell mask, then add the tile delta in bank 7F.
.BANK 0 SLOT 0
.ORG $7C75
.SECTION "ChangeFieldLayerCell" FORCE
ChangeFieldLayerCell:
    phy
    lda.b $91
    sta.l WRMPYA
    lda.w wMapWidth
    sta.l WRMPYB
    rep #$20
    lda.w $D8D9
    asl a
    tay
    lda.w $D924,y
    and.w #$FC00
    sta.b $93
    lda.b $90
    and.w #$00FF
    clc
    adc.l RDMPYL
    pha
    clc
    adc.w $0019
    tax
    sep #$20
    lda.l $7F0000,x
    and.b #$03
    cmp.b #$03
    beq ChangeFieldLayerCellAt47
    bit.b $98
    bne AbortFieldCellPop
    lda.l $7F0000,x
    ora.b $98
    sta.l $7F0000,x
ChangeFieldLayerCellAt47:
    rep #$20
    pla
    asl a
    clc
    adc.w $D2D9,y
    tax
    lda.l $7F0000,x
    clc
    adc.b $96
    sta.l $7F0000,x
    sta.b $8D
    lda.w $D8D9
    tay
    sep #$20
    lda.w wLayerLeft,y
    cmp.w wLayerRight,y
    bcs ChangeFieldLayerCellAt7C
    lda.b $90
    cmp.w wLayerLeft,y
    bcc ChangeFieldLayerCellAt7A
    dec a
    cmp.w wLayerRight,y
    bcs ChangeFieldLayerCellAt7A
    bra ChangeFieldLayerCellAt91
ChangeFieldLayerCellAt7A:
    ply
    rts
ChangeFieldLayerCellAt7C:
    lda.b $90
    cmp.w wLayerLeft,y
    bcs ChangeFieldLayerCellAt91
    inc a
    cmp.w wLayerRight,y
    bcs ChangeFieldLayerCellAt7A
    lda.b $90
    clc
    adc.w $D0C4
    sta.b $90
ChangeFieldLayerCellAt91:
    lda.w wLayerTop,y
    cmp.w wLayerBottom,y
    bcs ChangeFieldLayerCellAtA8
    lda.b $91
    cmp.w wLayerTop,y
    bcc ChangeFieldLayerCellAt7A
    dec a
    cmp.w wLayerBottom,y
    bcs ChangeFieldLayerCellAt7A
    bra QueueVisibleFieldCell
ChangeFieldLayerCellAtA8:
    lda.b $91
    cmp.w wLayerTop,y
    bcs QueueVisibleFieldCell
    inc a
    cmp.w wLayerBottom,y
    bcs ChangeFieldLayerCellAt7A
    lda.b $91
    clc
    adc.w $D0C3
    sta.b $91
ChangeFieldLayerCellEnd:
.ENDS

; Translate into layer coordinates and toggle page at column 32.
; Append a destination and tile word to the 1900 queue.
.BANK 0 SLOT 0
.ORG $7D32
.SECTION "QueueVisibleFieldCell" FORCE
QueueVisibleFieldCell:
    lda.b $90
    sec
    sbc.w wLayerLeft,y
    clc
    adc.w $D912,y
    cmp.b #$20
    bcc QueueVisibleFieldCellAt1A
    cmp.b #$40
    bcs QueueVisibleFieldCellAt1A
    pha
    lda.b $94
    eor.b #$04
    sta.b $94
    pla
QueueVisibleFieldCellAt1A:
    and.b #$1F
    sta.b $93
    lda.b $91
    sec
    sbc.w wLayerTop,y
    clc
    adc.w $D91B,y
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
    lda.b $8D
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
    rts
QueueVisibleFieldCellEnd:
.ENDS
