; Prepare 128 colors, then process two half-palettes while
; updating the orbit three times per step.
.BANK 63 SLOT 0
.ORG $5449
.SECTION "StartLegendOrbit" FORCE
StartLegendOrbit:
    jsr.w LoadOrbitColors
    jsl.l BiasObjectPalettes
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$80
    jsr.w DimOrbitHalf
    jsr.w PollPresentationFrame
    ldx.w #$0140
    ldy.w #$0080
    lda.b #$C0
    jsr.w DimOrbitHalf
    jsr.w PollPresentationFrame
    lda.b #$17
    sta.l TM
    lda.b #$00
    sta.l TS
    lda.b #$20
StartLegendOrbitLoop31:
    pha
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$80
    jsr.w DimOrbitHalf
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    ldx.w #$0140
    ldy.w #$0080
    lda.b #$C0
    jsr.w DimOrbitHalf
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    pla
    dec a
    bne StartLegendOrbitLoop31
    rts
StartLegendOrbitEnd:
.ENDS

; Decrement four groups of sixteen split colors, clamping
; each to a packed BGR555 word before transfer.
.BANK 63 SLOT 0
.ORG $54A8
.SECTION "DimOrbitHalf" FORCE
DimOrbitHalf:
    sta.b $93
    lda.b #$04
    sta.b $8F
DimOrbitHalfLoop06:
    lda.b #$10
    sta.b dpLegendColorCount
DimOrbitHalfLoop0A:
    dec.w wTitlePaletteParts,x
    inx
    rep #$20
    lda.w wTitlePaletteParts,x
    sec
    sbc.w #$0020
    sta.w wTitlePaletteParts,x
    inx
    inx
    lda.w wTitlePaletteParts,x
    sec
    sbc.w #$0004
    sta.w wTitlePaletteParts,x
    inx
    inx
    sep #$20
    jsr.w ClampLegendColor
    dec.b dpLegendColorCount
    bne DimOrbitHalfLoop0A
    dec.b $8F
    bne DimOrbitHalfLoop06
    jsr.w QueueOrbitHalf
    rts
DimOrbitHalfEnd:
.ENDS

; Use destination 80 or C0 to select the corresponding
; 128-byte half of the packed buffer.
.BANK 63 SLOT 0
.ORG $54E1
.SECTION "QueueOrbitHalf" FORCE
QueueOrbitHalf:
    phx
    ldx.b dpQueue0100Cursor
    lda.b #$7E
    sta.b $05,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b $93
    sta.b $01,x
    sec
    sbc.b #$80
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.w #$C125
    sta.b $03,x
    lda.w #$0080
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    plx
    rts
QueueOrbitHalfEnd:
.ENDS

; Decrement and repack sixteen colors from offset X.
.BANK 63 SLOT 0
.ORG $5511
.SECTION "DimOverlayColors" FORCE
DimOverlayColors:
    lda.b #$10
    sta.b dpLegendColorCount
DimOverlayColorsLoop04:
    dec.w wTitlePaletteParts,x
    inx
    rep #$20
    lda.w wTitlePaletteParts,x
    sec
    sbc.w #$0020
    sta.w wTitlePaletteParts,x
    inx
    inx
    lda.w wTitlePaletteParts,x
    sec
    sbc.w #$0004
    sta.w wTitlePaletteParts,x
    inx
    inx
    sep #$20
    jsr.w ClampLegendColor
    dec.b dpLegendColorCount
    bne DimOverlayColorsLoop04
    jsr.w QueueOverlayColors
    rts
DimOverlayColorsEnd:
.ENDS

; Send C145..C164 to the first OBJ palette.
.BANK 63 SLOT 0
.ORG $5540
.SECTION "QueueOverlayColors" FORCE
QueueOverlayColors:
    phx
    ldx.b dpQueue0100Cursor
    lda.b #$7E
    sta.b $05,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$80
    sta.b $01,x
    rep #$20
    lda.w #$C145
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    plx
    rts
QueueOverlayColorsEnd:
.ENDS

; Copy seven words per record from FF:5393 to 2000 with
; a working stride of sixteen bytes. Leave the last word alone.
.BANK 63 SLOT 0
.ORG $5568
.SECTION "InitializeOrbit" FORCE
InitializeOrbit:
    rep #$20
    ldx.w #$0000
    ldy.w #$0000
InitializeOrbitLoop08:
    phy
    lda.w #$0007
InitializeOrbitLoop0C:
    pha
    lda.l LegendOrbit,x
    sta.w wOrbitX,y
    iny
    iny
    inx
    inx
    pla
    dec a
    bne InitializeOrbitLoop0C
    pla
    clc
    adc.w #$0010
    tay
    cpy.w #$00D0
    bne InitializeOrbitLoop08
    sep #$20
    rts
InitializeOrbitEnd:
.ENDS

; Increase each of thirteen angles by one degree. Use a
; 96-pixel radius with signed vertical projection divided
; by four. Center the ellipse at (128,96).
.BANK 63 SLOT 0
.ORG $5592
.SECTION "RotateOrbitObjects" FORCE
RotateOrbitObjects:
    ldx.w #$0000
RotateOrbitObjectsLoop03:
    rep #$20
    lda.w wOrbitAngle,x
    inc a
    cmp.w #$0168
    bcc RotateOrbitObjectsAt12
    sec
    sbc.w #$0168
RotateOrbitObjectsAt12:
    sta.w wOrbitAngle,x
    sta.b dpPolyAngle
    sep #$20
    lda.b #$60
    sta.b dpPolyRadius
    phx
    jsl.l FieldCosineLong
    plx
    clc
    adc.b #$80
    sta.w wOrbitX,x
    phx
    jsl.l FieldSineLong
    plx
    pha
    and.b #$80
    sta.b dpPolyAngle
    pla
    lsr a
    ora.b dpPolyAngle
    lsr a
    ora.b dpPolyAngle
    clc
    adc.b #$60
    sta.w wOrbitY,x
    rep #$20
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    cpx.w #$00D0
    bne RotateOrbitObjectsLoop03
RotateOrbitObjectsEnd:
.ENDS

; Insert Y and object ID into descending order at 2100.
.BANK 63 SLOT 0
.ORG $55E2
.SECTION "SortOrbitObjects" FORCE
SortOrbitObjects:
    lda.w wOrbitY
    sta.w wOrbitOrder
    lda.b #$00
    sta.w $2101
    stz.w $2102
    stz.w $2103
    ldx.w #$0010
SortOrbitObjectsLoop14:
    ldy.w #$0000
SortOrbitObjectsLoop17:
    lda.w wOrbitY,x
    cmp.w wOrbitOrder,y
    bcs SortOrbitObjectsAt23
    iny
    iny
    bra SortOrbitObjectsLoop17
SortOrbitObjectsAt23:
    lda.w wOrbitY,x
    sta.b $90
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b $91
SortOrbitObjectsLoop2F:
    rep #$20
    lda.w wOrbitOrder,y
    sta.b $8D
    lda.b $90
    sta.w wOrbitOrder,y
    beq SortOrbitObjectsAt4F
    iny
    iny
    lda.w wOrbitOrder,y
    sta.b $90
    lda.b $8D
    sta.w wOrbitOrder,y
    beq SortOrbitObjectsAt4F
    iny
    iny
    bra SortOrbitObjectsLoop2F
SortOrbitObjectsAt4F:
    rep #$20
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    cpx.w #$00D0
    bne SortOrbitObjectsLoop14
SortOrbitObjectsEnd:
.ENDS

; Read sorted entries until the zero word. Apply pivot
; offsets and raise priority for the lower half of the orbit.
.BANK 63 SLOT 0
.ORG $5640
.SECTION "DrawOrbitObjects" FORCE
DrawOrbitObjects:
    jsr.w ClearLegendObjects
    lda.b #$02
    sta.b $99
    rep #$20
    lda.w #$AF00
    sta.b $9C
    sep #$20
    ldy.w #$0000
DrawOrbitObjectsLoop13:
    rep #$20
    lda.w wOrbitOrder,y
    beq DrawOrbitObjectsAt58
    xba
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    phy
    tay
    lda.w wOrbitX,y
    clc
    adc.w wOrbitPivotX,y
    sta.b dpLegendObjectX
    lda.w wOrbitY,y
    clc
    adc.w wOrbitPivotY,y
    sta.b dpLegendObjectY
    lda.w wOrbitY,y
    cmp.w #$0060
    bcs DrawOrbitObjectsAt43
    lda.w wOrbitFlags,y
    bra DrawOrbitObjectsAt49
DrawOrbitObjectsAt43:
    lda.w wOrbitFlags,y
    ora.w #$3000
DrawOrbitObjectsAt49:
    sta.b dpLegendObjectFlags
    sep #$20
    lda.w wOrbitLayout,y
    jsr.w BuildLegendObjects
    ply
    iny
    iny
    bra DrawOrbitObjectsLoop13
DrawOrbitObjectsAt58:
    sep #$20
    rts
DrawOrbitObjectsEnd:
.ENDS

; Set up the map, object tiles and palettes in forced blank.
; Then lower fixed color while moving the secondary Y.
.BANK 63 SLOT 0
.ORG $569B
.SECTION "LoadOrbitBackdrop" FORCE
LoadOrbitBackdrop:
    jsr.w PollPresentationFrame
    lda.b #$80
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$03
    sta.l OBSEL
    lda.b #$50
    sta.l BG1SC
    lda.b #$5A
    sta.l BG2SC
    lda.b #$12
    sta.l TM
    rep #$20
    lda.w #$561F
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b $98
    jsr.w UnpackFourPlanes
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.w #$0000
    sta.l VMADDL
    ldx.w #$0000
LoadOrbitBackdropLoop4B:
    lda.l $7F0000,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$3000
    bne LoadOrbitBackdropLoop4B
    lda.w #$A5B0
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b $98
    jsr.w UnpackFourPlanes
    rep #$20
    lda.w #$5800
    sta.l VMADDL
    ldx.w #$0000
LoadOrbitBackdropLoop74:
    lda.l $7F0000,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0800
    bne LoadOrbitBackdropLoop74
    ldx.w #$0000
    lda.w #$0000
LoadOrbitBackdropLoop89:
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0800
    bne LoadOrbitBackdropLoop89
    lda.w #$A7EF
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b $98
    jsr.w UnpackFourPlanes
    rep #$20
    lda.w #$5000
    sta.l VMADDL
    ldx.w #$0000
LoadOrbitBackdropLoopAE:
    lda.l $7F0000,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0800
    bne LoadOrbitBackdropLoopAE
    sep #$20
    lda.b #$00
    sta.l CGADD
    ldx.w #$0000
LoadOrbitBackdropLoopC8:
    lda.l $EB0400,x
    sta.l CGDATA
    inx
    cpx.w #$0100
    bne LoadOrbitBackdropLoopC8
    rep #$20
    lda.w #$8311
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b $98
    jsr.w UnpackFourPlanes
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.w #$6000
    sta.l VMADDL
    ldx.w #$0000
LoadOrbitBackdropLoopF8:
    lda.l $7F0000,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$2600
    bne LoadOrbitBackdropLoopF8
    sep #$20
    lda.b #$80
    sta.l CGADD
    ldx.w #$0000
LoadOrbitBackdropLoop112:
    lda.l $EB0500,x
    sta.l CGDATA
    inx
    cpx.w #$0100
    bne LoadOrbitBackdropLoop112
    rep #$20
    lda.w #$FFE4
    sta.w wScrollLowerX
    lda.w #$0094
    sta.w wTitleBG3Y
    lda.w #$FFF4
    sta.w wScrollPositions
    sta.w wTitleBG1Y
    sep #$20
    jsr.w PrepareOrbitBackdrop
    jsr.w SendLegendLayerColors
    jsl.l EnableVBlankLong
    jsr.w PollPresentationFrame
    lda.b #$0F
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$00
    sta.l CGWSEL
    lda.b #$A3
    sta.l CGADSUB
    lda.b #$FF
    sta.l COLDATA
    lda.b #$1F
LoadOrbitBackdropLoop162:
    pha
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    rep #$20
    dec.w wTitleBG3Y
    sep #$20
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    rep #$20
    dec.w wTitleBG3Y
    sep #$20
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    rep #$20
    dec.w wTitleBG3Y
    sep #$20
    pla
    pha
    ora.b #$E0
    sta.l COLDATA
    pla
    dec a
    bpl LoadOrbitBackdropLoop162
    lda.b #$20
LoadOrbitBackdropLoop1A1:
    pha
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    rep #$20
    dec.w wTitleBG3Y
    sep #$20
    pla
    dec a
    bne LoadOrbitBackdropLoop1A1
    rts
LoadOrbitBackdropEnd:
.ENDS

; Raise sixteen colors in 32 steps of three frames each.
.BANK 63 SLOT 0
.ORG $5852
.SECTION "BrightenOrbitBackdrop" FORCE
BrightenOrbitBackdrop:
    jsr.w PollPresentationFrame
    lda.b #$0F
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$16
    sta.l TM
    lda.b #$01
    sta.l TS
    lda.b #$02
    sta.l CGWSEL
    lda.b #$22
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    lda.b #$20
BrightenOrbitBackdropLoop2B:
    pha
    ldx.w #$0000
    ldy.w #$0000
    stz.b $8F
    lda.b #$10
    sta.b dpLegendColorCount
    jsr.w IncreaseLegendChannels
    jsr.w SendLegendLayerColors
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    pla
    dec a
    bne BrightenOrbitBackdropLoop2B
    rts
BrightenOrbitBackdropEnd:
.ENDS

; Raise the second color set once per frame.
.BANK 63 SLOT 0
.ORG $589E
.SECTION "BrightenLegendLayer" FORCE
BrightenLegendLayer:
    lda.b #$20
BrightenLegendLayerLoop02:
    pha
    ldx.w #$0100
    ldy.w #$0100
    stz.b $8F
    lda.b #$10
    sta.b dpLegendColorCount
    jsr.w IncreaseLegendChannels
    jsr.w SendLegendSecondColors
    jsr.w PollPresentationFrame
    pla
    dec a
    bne BrightenLegendLayerLoop02
    rts
BrightenLegendLayerEnd:
.ENDS

; Isolated direct loader. Unpack EB:0800, send 4000 bytes
; and restore brightness from 1 to 15.
.BANK 63 SLOT 0
.ORG $58BB
.SECTION "AlternateLegendLoad" FORCE
AlternateLegendLoad:
    jsr.w PollPresentationFrame
    lda.b #$80
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$50
    sta.l BG1SC
    lda.b #$01
    sta.l TM
    rep #$20
    lda.w #$0800
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b $98
    jsr.w UnpackFourPlanes
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.w #$0000
    sta.l VMADDL
    ldx.w #$0000
AlternateLegendLoadLoop3F:
    lda.l $7F0000,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$4000
    bne AlternateLegendLoadLoop3F
    sep #$20
    lda.b #$00
    sta.l CGADD
    ldx.w #$0000
AlternateLegendLoadLoop59:
    lda.l $EB0100,x
    sta.l CGDATA
    inx
    cpx.w #$0100
    bne AlternateLegendLoadLoop59
    jsl.l EnableVBlankLong
    jsr.w PollPresentationFrame
    lda.b #$01
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$02
AlternateLegendLoadLoop78:
    pha
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    pla
    sta.l INIDISP
    sta.b dpDisplayControl
    inc a
    cmp.b #$10
    bne AlternateLegendLoadLoop78
    rts
AlternateLegendLoadEnd:
.ENDS
