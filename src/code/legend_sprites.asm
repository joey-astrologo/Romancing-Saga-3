; Start at OAM offset zero and upload resource 012C.
.BANK 63 SLOT 0
.ORG $3B50
.SECTION "ShowFirstLegendGroup" FORCE
ShowFirstLegendGroup:
    stz.b dpLegendGroup
    stz.b $AC
    stz.b dpLegendTiles
    stz.b $A6
    stz.b dpLegendTileBase
    stz.b $A9
    lda.b #$00
    sta.b dpLegendSpriteX
    lda.b #$40
    sta.b dpLegendSpriteY
    lda.b #$00
    sta.b dpLegendSide
    ldx.w #$012C
    jsr.w LoadLegendGroup
    jsr.w BuildLeftLegendGroup
    jsr.w LoadLegendSide
    jsr.w DarkenLegendSide
    rts
ShowFirstLegendGroupEnd:
.ENDS

; Use the second OAM half and mirror resource 012F.
.BANK 63 SLOT 0
.ORG $3B78
.SECTION "ShowSecondLegendGroup" FORCE
ShowSecondLegendGroup:
    rep #$20
    lda.w #$0100
    sta.b dpLegendGroup
    sep #$20
    lda.b #$A0
    sta.b dpLegendSpriteX
    lda.b #$40
    sta.b dpLegendSpriteY
    lda.b #$02
    sta.b dpLegendSide
    ldx.w #$012F
    jsr.w LoadLegendGroup
    jsr.w BuildRightLegendGroup
    jsr.w LoadLegendSide
    jsr.w DarkenLegendSide
    rts
ShowSecondLegendGroupEnd:
.ENDS

; Reuse the first half for resource 012E.
.BANK 63 SLOT 0
.ORG $3B9D
.SECTION "ShowThirdLegendGroup" FORCE
ShowThirdLegendGroup:
    stz.b dpLegendGroup
    stz.b $AC
    stz.b dpLegendTiles
    stz.b $A6
    stz.b dpLegendTileBase
    stz.b $A9
    lda.b #$10
    sta.b dpLegendSpriteX
    lda.b #$50
    sta.b dpLegendSpriteY
    lda.b #$00
    sta.b dpLegendSide
    ldx.w #$012E
    jsr.w LoadLegendGroup
    jsr.w BuildLeftLegendGroup
    jsr.w LoadLegendSide
    jsr.w DarkenLegendSide
    rts
ShowThirdLegendGroupEnd:
.ENDS

; Replace the second half with mirrored 012D.
.BANK 63 SLOT 0
.ORG $3BC5
.SECTION "ShowFourthLegendGroup" FORCE
ShowFourthLegendGroup:
    rep #$20
    lda.w #$0100
    sta.b dpLegendGroup
    sep #$20
    lda.b #$90
    sta.b dpLegendSpriteX
    lda.b #$40
    sta.b dpLegendSpriteY
    lda.b #$02
    sta.b dpLegendSide
    ldx.w #$012D
    jsr.w LoadLegendGroup
    jsr.w BuildRightLegendGroup
    jsr.w LoadLegendSide
    jsr.w DarkenLegendSide
    rts
ShowFourthLegendGroupEnd:
.ENDS

; Each cell uses four 16-pixel objects. Consume two
; palette bits per object and record group start and count.
.BANK 63 SLOT 0
.ORG $3BEA
.SECTION "BuildLeftLegendGroup" FORCE
BuildLeftLegendGroup:
    lda.b dpLegendSide
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.b dpLegendGroup
    sta.w wLegendSpriteStart,x
    lda.w #$2002
    sta.b dpLegendDescriptor
    sep #$20
    ldx.b dpLegendGroup
    stz.b dpLegendSpriteCount
    lda.w wLegendImageHeight
    sta.b dpLegendHeight
    lda.b dpLegendSpriteY
    sta.b dpLegendOriginY
LeftLegendRow:
    lda.w wLegendImageWidth
    sta.b dpLegendWidth
    lda.b dpLegendSpriteX
    sta.b dpLegendOriginX
LeftLegendCell:
    lda.b dpLegendOriginY
    sta.b $8E
    lda.b #$02
    sta.b $9F
LeftLegendPair:
    lda.b dpLegendOriginX
    sta.b $8D
    lda.b #$02
    sta.b $8F
LeftLegendObject:
    lda.b $8D
    sta.w wOamShadow,x
    inx
    lda.b $8E
    sta.w wOamShadow,x
    inx
    lda (dpLegendDescriptor)
    stz.b $9B
    asl a
    rol.b $9B
    asl a
    rol.b $9B
    sta (dpLegendDescriptor)
    lda.b $9B
    clc
    adc.b dpLegendSide
    asl a
    xba
    lda.b #$00
    rep #$20
    ora.b dpLegendTiles
    sta.w wOamShadow,x
    inx
    inx
    lda.b dpLegendTiles
    inc a
    inc a
    sta.b dpLegendTiles
    sep #$20
    inc.b dpLegendSpriteCount
    lda.b $8D
    clc
    adc.b #$10
    sta.b $8D
    dec.b $8F
    bne LeftLegendObject
    rep #$20
    lda.b dpLegendTiles
    clc
    adc.w #$001C
    sta.b dpLegendTiles
    sep #$20
    lda.b $8E
    clc
    adc.b #$10
    sta.b $8E
    dec.b $9F
    bne LeftLegendPair
    rep #$20
    inc.b dpLegendDescriptor
    lda.b dpLegendTiles
    sec
    sbc.w #$003C
    sta.b dpLegendTiles
    and.w #$001F
    bit.w #$0010
    beq AdvanceLeftLegendCell
    lda.b dpLegendTiles
    clc
    adc.w #$0030
    sta.b dpLegendTiles
AdvanceLeftLegendCell:
    sep #$20
    lda.b dpLegendOriginX
    clc
    adc.b #$20
    sta.b dpLegendOriginX
    dec.b dpLegendWidth
    bne LeftLegendColumn
    lda.b dpLegendOriginY
    clc
    adc.b #$20
    sta.b dpLegendOriginY
    dec.b dpLegendHeight
    beq FinishLeftLegend
    jmp.w LeftLegendRow
LeftLegendColumn:
    jmp.w LeftLegendCell
FinishLeftLegend:
    stx.b dpLegendGroup
    lda.b dpLegendSide
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.b dpLegendSpriteCount
    and.w #$00FF
    sta.w wLegendSpriteGroups,x
    sep #$20
    rts
BuildLeftLegendGroupEnd:
.ENDS

; Start at the right edge, subtract X steps and set
; horizontal flip on every object in the grid.
.BANK 63 SLOT 0
.ORG $3CCB
.SECTION "BuildRightLegendGroup" FORCE
BuildRightLegendGroup:
    lda.b dpLegendSide
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.b dpLegendGroup
    sta.w wLegendSpriteStart,x
    lda.w #$2002
    sta.b dpLegendDescriptor
    sep #$20
    ldx.b dpLegendGroup
    stz.b dpLegendSpriteCount
    lda.w wLegendImageHeight
    sta.b dpLegendHeight
    lda.b dpLegendSpriteY
    sta.b dpLegendOriginY
RightLegendRow:
    lda.w wLegendImageWidth
    sta.b dpLegendWidth
    asl a
    asl a
    asl a
    asl a
    asl a
    sec
    sbc.b #$10
    clc
    adc.b dpLegendSpriteX
    sta.b dpLegendOriginX
RightLegendCell:
    lda.b dpLegendOriginY
    sta.b $8E
    lda.b #$02
    sta.b $9F
RightLegendPair:
    lda.b dpLegendOriginX
    sta.b $8D
    lda.b #$02
    sta.b $8F
RightLegendObject:
    lda.b $8D
    sta.w wOamShadow,x
    inx
    lda.b $8E
    sta.w wOamShadow,x
    inx
    lda (dpLegendDescriptor)
    stz.b $9B
    asl a
    rol.b $9B
    asl a
    rol.b $9B
    sta (dpLegendDescriptor)
    lda.b $9B
    clc
    adc.b dpLegendSide
    asl a
    xba
    lda.b #$00
    rep #$20
    ora.b dpLegendTiles
    ora.w #$4000
    sta.w wOamShadow,x
    inx
    inx
    lda.b dpLegendTiles
    inc a
    inc a
    sta.b dpLegendTiles
    sep #$20
    inc.b dpLegendSpriteCount
    lda.b $8D
    sec
    sbc.b #$10
    sta.b $8D
    dec.b $8F
    bne RightLegendObject
    rep #$20
    lda.b dpLegendTiles
    clc
    adc.w #$001C
    sta.b dpLegendTiles
    sep #$20
    lda.b $8E
    clc
    adc.b #$10
    sta.b $8E
    dec.b $9F
    bne RightLegendPair
    rep #$20
    inc.b dpLegendDescriptor
    lda.b dpLegendTiles
    sec
    sbc.w #$003C
    sta.b dpLegendTiles
    and.w #$001F
    bit.w #$0010
    beq AdvanceRightLegendCell
    lda.b dpLegendTiles
    clc
    adc.w #$0030
    sta.b dpLegendTiles
AdvanceRightLegendCell:
    sep #$20
    lda.b dpLegendOriginX
    sec
    sbc.b #$20
    sta.b dpLegendOriginX
    dec.b dpLegendWidth
    bne RightLegendColumn
    lda.b dpLegendOriginY
    clc
    adc.b #$20
    sta.b dpLegendOriginY
    dec.b dpLegendHeight
    beq FinishRightLegend
    jmp.w RightLegendRow
RightLegendColumn:
    jmp.w RightLegendCell
FinishRightLegend:
    stx.b dpLegendGroup
    lda.b dpLegendSide
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.b dpLegendSpriteCount
    and.w #$00FF
    sta.w wLegendSpriteGroups,x
    sep #$20
    rts
BuildRightLegendGroupEnd:
.ENDS

; Ask C1 for the selected resource. Round dimensions if
; both require it. Multiply cell count by 512 bytes.
.BANK 63 SLOT 0
.ORG $3DB8
.SECTION "LoadLegendGroup" FORCE
LoadLegendGroup:
    rep #$20
    stx.w $0F00
    lda.w #$2000
    sta.w $0F02
    sep #$20
    jsl.l LoadEnemyPicture
    jsr.w TickLegendPanel
    lda.w wLegendImageHeight
    bit.b #$03
    beq MeasureLegendArea
    lda.w wLegendImageWidth
    bit.b #$03
    beq MeasureLegendArea
    bit.b #$01
    beq RoundLegendHeight
    inc.w wLegendImageWidth
RoundLegendHeight:
    lda.w wLegendImageHeight
    bit.b #$01
    beq MeasureLegendArea
    inc.w wLegendImageHeight
MeasureLegendArea:
    lda.w wLegendImageWidth
    sta.l WRMPYA
    lda.w wLegendImageHeight
    sta.l WRMPYB
    rep #$20
    nop
    nop
    nop
    lda.l RDMPYL
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $8D
    sta.b dpLegendFontOffset
    lda.b dpLegendTileBase
    clc
    adc.w #$6000
    sta.b $93
    lda.w #$2076
    sta.b $96
    lda.b dpLegendFontOffset
    lsr a
    clc
    adc.b dpLegendTileBase
    sta.b dpLegendTileBase
    sep #$20
LoadLegendGroupEnd:
.ENDS

; Submit at most 1000 bytes each frame. Install a black
; palette before the group's fade.
.BANK 63 SLOT 0
.ORG $3E26
.SECTION "TransferLegendGroup" FORCE
TransferLegendGroup:
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.b $93
    sta.b $01,x
    lda.b $96
    sta.b $03,x
    lda.b $8D
    cmp.w #$1001
    bcc SendLastLegendBlock
    lda.w #$1000
    sta.b $06,x
    lda.b $96
    clc
    adc.w #$1000
    sta.b $96
    lda.b $8D
    sec
    sbc.w #$1000
    sta.b $8D
    lda.b $93
    clc
    adc.w #$0800
    sta.b $93
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w TickLegendPanel
    bra TransferLegendGroup
SendLastLegendBlock:
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w TickLegendPanel
    ldx.w #$0000
ClearLegendColors:
    stz.w wLegendPaletteBlank,x
    inx
    cpx.w #$0100
    bne ClearLegendColors
    ldx.b dpQueue0100Cursor
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    lda.b dpLegendSide
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b #$80
    sta.b $01,x
    rep #$20
    lda.w #$BE25
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w TickLegendPanel
    rts
TransferLegendGroupEnd:
.ENDS

; Increase palette 10 over 31 double frames and show BG1.
.BANK 63 SLOT 0
.ORG $3EB8
.SECTION "BrightenLegendBackdrop" FORCE
BrightenLegendBackdrop:
    lda.b #$1F
RaiseLegendBackdrop:
    pha
    jsr.w RaiseLegendBackground
    jsr.w TickLegendPanel
    jsr.w TickLegendPanel
    pla
    dec a
    bne RaiseLegendBackdrop
    lda.b #$03
    sta.l TM
    lda.b #$63
    sta.l OBSEL
    rts
BrightenLegendBackdropEnd:
.ENDS

; Reverse the palette ramp.
.BANK 63 SLOT 0
.ORG $3ED5
.SECTION "DarkenLegendBackdrop" FORCE
DarkenLegendBackdrop:
    lda.b #$1F
LowerLegendBackdrop:
    pha
    jsr.w LowerLegendBackground
    jsr.w TickLegendPanel
    jsr.w TickLegendPanel
    pla
    dec a
    bne LowerLegendBackdrop
    rts
DarkenLegendBackdropEnd:
.ENDS

; Replace map at VRAM 5000 with EB:A394. Prepare color math.
.BANK 63 SLOT 0
.ORG $3EE6
.SECTION "ChangeLegendBackdrop" FORCE
ChangeLegendBackdrop:
    jsr.w TickLegendPanel
    lda.b #$02
    sta.l TM
    lda.b #$50
    sta.l BG1SC
    rep #$20
    lda.w #$FFF4
    sta.w wScrollPositions
    lda.w #$FFF4
    sta.w wTitleBG1Y
    sep #$20
    rep #$20
    lda.w #$A394
    sta.b $96
    sep #$20
    lda.b #$EB
    sta.b $98
    phy
    jsr.w UnpackFourPlanes
    ply
    jsr.w TickLegendPanel
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7F
    sta.b $05,x
    rep #$20
    lda.w #$5000
    sta.b $01,x
    lda.w #$0000
    sta.b $03,x
    lda.w #$0800
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w DarkenLegendTiles
    jsr.w RaiseLegendBackground
    jsr.w TickLegendPanel
    lda.b #$02
    sta.l TM
    lda.b #$01
    sta.l TS
    lda.b #$02
    sta.l CGWSEL
    lda.b #$02
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    rts
ChangeLegendBackdropEnd:
.ENDS
