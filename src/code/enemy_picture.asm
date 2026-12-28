; Cache ID and destination before clearing the output. Image 012B overrides
; dimensions with 53. The standalone header precedes tile data at offset 76.
.BANK 1 SLOT 0
.ORG $1D94
.SECTION "BuildEnemyPicture" FORCE
BuildEnemyPicture:
    rep #$20
    lda.w $0F02
    sta.w wC1PortraitDest
    lda.w $0F00
    sta.w wC1PortraitId
    sep #$20
DecodePreparedPicture:
    jsr.w ClearEnemyPicture
    ldy.w wC1PortraitDest
    ldx.w wC1PortraitId
    lda.l romEnemyDimensions,x
    cpx.w #$012B
    bne BuildEnemyPictureAt24
    lda.b #$53
BuildEnemyPictureAt24:
    pha
    and.b #$0F
    sta.w $0000,y
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w $0001,y
    rep #$20
    lda.w wC1PortraitId
    asl a
    tax
    lda.l romEnemyCompositionIndex,x
    tax
    sep #$20
    jsr.w SetPicturePalettes
    jsr.w CopyPictureColors
    jsr.w LoadPictureBase
    jsr.w LoadPictureOverlays
    jmp.w ClearPictureHoles
BuildEnemyPictureEnd:
.ENDS

; Follow the image header to the primary layer.
.BANK 1 SLOT 0
.ORG $1DE3
.SECTION "LoadPictureBase" FORCE
LoadPictureBase:
    phx
    lda.l romEnemyComposition,x
    sta.l WRMPYA
    lda.b #$03
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    tax
    lda.l $E6FA01,x
    sta.w wC1Source
    sep #$20
    lda.l $E6FA00,x
    sta.w $1049
    plx
    rep #$20
    lda.l romEnemyComposition+$1,x
    sta.w $0D7E
    sep #$20
    lda.l romEnemyComposition+$3,x
    sta.w $0D6C
    jmp.w ExpandPictureLayer
LoadPictureBaseEnd:
.ENDS

; Composite secondary layers from E7.
.BANK 1 SLOT 0
.ORG $1E22
.SECTION "LoadPictureOverlays" FORCE
LoadPictureOverlays:
    lda.l romEnemyComposition+$4,x
    cmp.b #$00
    bne LoadPictureOverlaysAt09
    rts
LoadPictureOverlaysAt09:
    phx
LoadPictureOverlaysLoop0A:
    pha
    phx
    lda.l romEnemyComposition+$6,x
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $E6FD00,x
    sta.w wC1Source
    sep #$20
    lda.b #$E7
    sta.w $1049
    plx
    rep #$20
    lda.l romEnemyComposition+$7,x
    sta.w $0D7E
    sep #$20
    stz.w $0D6C
    jsr.w ExpandPictureLayer
    inx
    inx
    inx
    pla
    dec a
    bne LoadPictureOverlaysLoop0A
    plx
    rts
LoadPictureOverlaysEnd:
.ENDS

; Clear specified cells after the last overlay.
.BANK 1 SLOT 0
.ORG $1E62
.SECTION "ClearPictureHoles" FORCE
ClearPictureHoles:
    lda.l romEnemyComposition+$5,x
    cmp.b #$00
    bne ClearPictureHolesAt09
    rts
ClearPictureHolesAt09:
    phx
    sty.w $0D66
    stz.w $0D79
    stz.w $0D7A
    pha
    lda.l romEnemyComposition+$4,x
    sta.l WRMPYA
    lda.b #$03
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    txa
    clc
    adc.l RDMPYL
    tax
    sep #$20
    pla
ClearPictureHolesLoop31:
    pha
    rep #$20
    lda.l romEnemyComposition+$6,x
    sta.w $0D7E
    sep #$20
    jsr.w BlankPictureTile
    inx
    inx
    pla
    dec a
    bne ClearPictureHolesLoop31
    plx
    rts
ClearPictureHolesEnd:
.ENDS

; Layout bit 6 adds twenty per-block selectors at offset 02.
.BANK 1 SLOT 0
.ORG $1EAA
.SECTION "SetPicturePalettes" FORCE
SetPicturePalettes:
    lda.l romEnemyComposition+$3,x
    bit.b #$40
    bne SetPicturePalettesAt09
    rts
SetPicturePalettesAt09:
    phx
    lda.l romEnemyComposition+$4,x
    sta.l WRMPYA
    lda.b #$03
    sta.l WRMPYB
    lda.l romEnemyComposition+$5,x
    rep #$20
    and.w #$00FF
    asl a
    sta.w $0D64
    txa
    clc
    adc.w $0D64
    clc
    adc.l RDMPYL
    tax
    sep #$20
    lda.l romEnemyComposition+$7,x
    sta.w wC1OverlayPalette
    lda.l romEnemyComposition+$6,x
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $E6FF00,x
    tax
    sep #$20
    lda.b #$14
    sta.w $0D6F
    ldy.w wC1PortraitDest
SetPicturePalettesLoop53:
    lda.l $E6E802,x
    sta.w $0002,y
    inx
    iny
    dec.w $0D6F
    bne SetPicturePalettesLoop53
    plx
    rts
SetPicturePalettesEnd:
.ENDS

; Write the primary palette at 16 and optional paired palettes at 36.
.BANK 1 SLOT 0
.ORG $1F0D
.SECTION "CopyPictureColors" FORCE
CopyPictureColors:
    phx
    rep #$20
    lda.w wC1PortraitId
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.b #$20
    sta.w $0D6F
    ldy.w wC1PortraitDest
CopyPictureColorsLoop16:
    lda.l $C1D400,x
    sta.w $0016,y
    inx
    iny
    dec.w $0D6F
    bne CopyPictureColorsLoop16
    plx
    lda.l romEnemyComposition+$3,x
    bit.b #$40
    bne CopyPictureColorsAt2E
    rts
CopyPictureColorsAt2E:
    phx
    lda.w wC1OverlayPalette
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.b #$40
    sta.w $0D6F
    ldy.w wC1PortraitDest
CopyPictureColorsLoop48:
    lda.l $C1FC00,x
    sta.w $0036,y
    inx
    iny
    dec.w $0D6F
    bne CopyPictureColorsLoop48
    plx
    rts
CopyPictureColorsEnd:
.ENDS

; Decode the standalone layer using D=1000.
.BANK 1 SLOT 0
.ORG $1F65
.SECTION "ExpandPictureLayer" FORCE
ExpandPictureLayer:
    phx
    ldx.w #$1000
    phx
    pld
    ldy.w #$0000
    lda [c1Source],y
    sta.w $0D7C
    iny
    lda [c1Source],y
    sta.w $0D7D
    iny
    stz.w $0D7A
ExpandPictureLayerLoop18:
    stz.w $0D79
ExpandPictureLayerLoop1B:
    jsr.w DecodePictureTile
    inc.w $0D79
    lda.w $0D79
    cmp.w $0D7C
    bne ExpandPictureLayerLoop1B
    inc.w $0D7A
    lda.w $0D7A
    cmp.w $0D7D
    bne ExpandPictureLayerLoop18
    ldx.w #$0000
    phx
    pld
    plx
    rts
ExpandPictureLayerEnd:
.ENDS

; Skip 2000, otherwise reuse the enemy plane decoder and interleaver.
.BANK 1 SLOT 0
.ORG $1FA0
.SECTION "DecodePictureTile" FORCE
DecodePictureTile:
    rep #$20
    lda [c1Source],y
    tax
    sep #$20
    iny
    iny
    cpx.w #$2000
    bne DecodePictureTileAt0F
    rts
DecodePictureTileAt0F:
    dey
    dey
    jsr.w UnpackEnemyTile
    jsr.w InterleaveEnemyPlanes
    jmp.w WritePictureTile
DecodePictureTileEnd:
.ENDS

; Store the interleaved tile after the 76-byte output header.
.BANK 1 SLOT 0
.ORG $1FBA
.SECTION "WritePictureTile" FORCE
WritePictureTile:
    phx
    phy
    lda.w $0D6C
    bit.b #$80
    bne WritePictureTileAt0E
    jsr.w LocatePictureTile
    bra WritePictureTileAt11
WritePictureTileAt0E:
    jsr.w LocateMirroredPictureTile
WritePictureTileAt11:
    rep #$20
    ldy.w #$0000
WritePictureTileLoop16:
    lda.w wC1InterleavedTile,y
    sta.w $0076,x
    inx
    inx
    iny
    iny
    cpy.w #$0020
    bne WritePictureTileLoop16
    sep #$20
    ply
    plx
    rts
WritePictureTileEnd:
.ENDS

; Clear the selected tile relative to the same header.
.BANK 1 SLOT 0
.ORG $1FE4
.SECTION "BlankPictureTile" FORCE
BlankPictureTile:
    phx
    jsr.w LocatePictureTile
    rep #$20
    lda.w #$0000
    ldy.w #$0010
BlankPictureTileLoop0C:
    sta.w $0076,x
    inx
    inx
    dey
    bne BlankPictureTileLoop0C
    sep #$20
    plx
    rts
BlankPictureTileEnd:
.ENDS

; Resolve block and cell offsets using the output's own width and base.
.BANK 1 SLOT 0
.ORG $1FFC
.SECTION "LocatePictureTile" FORCE
LocatePictureTile:
    lda.w $0D7F
    clc
    adc.w $0D7A
    lsr a
    lsr a
    sta.l WRMPYA
    ldx.w wC1PortraitDest
    lda.w $0000,x
    sta.l WRMPYB
    lda.w $0D7E
    clc
    adc.w $0D79
    lsr a
    lsr a
    clc
    adc.l RDMPYL
    rep #$20
    pha
    and.w #$001C
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D68
    pla
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w $0D68
    sta.w $0D68
    sep #$20
    lda.w $0D7F
    clc
    adc.w $0D7A
    rep #$20
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D6A
    sep #$20
    lda.w $0D7E
    clc
    adc.w $0D79
    rep #$20
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w $0D68
    clc
    adc.w $0D6A
    clc
    adc.w wC1PortraitDest
    tax
    sep #$20
    rts
LocatePictureTileEnd:
.ENDS

; Reflect the layer column before positioning the tile.
.BANK 1 SLOT 0
.ORG $2082
.SECTION "LocateMirroredPictureTile" FORCE
LocateMirroredPictureTile:
    lda.w $0D7F
    clc
    adc.w $0D7A
    lsr a
    lsr a
    sta.l WRMPYA
    ldx.w wC1PortraitDest
    lda.w $0000,x
    sta.l WRMPYB
    lda.w $0D7C
    sec
    sbc.w $0D79
    dec a
    clc
    adc.w $0D7E
    lsr a
    lsr a
    clc
    adc.l RDMPYL
    rep #$20
    pha
    and.w #$001C
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D68
    pla
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w $0D68
    sta.w $0D68
    sep #$20
    lda.w $0D7F
    clc
    adc.w $0D7A
    rep #$20
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D6A
    sep #$20
    lda.w $0D7C
    sec
    sbc.w $0D79
    dec a
    clc
    adc.w $0D7E
    rep #$20
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w $0D68
    clc
    adc.w $0D6A
    clc
    adc.w wC1PortraitDest
    tax
    sep #$20
    rts
LocateMirroredPictureTileEnd:
.ENDS

; Zero 143B words including header, palettes and 2800 bytes of tile storage.
.BANK 1 SLOT 0
.ORG $2112
.SECTION "ClearEnemyPicture" FORCE
ClearEnemyPicture:
    rep #$20
    ldy.w #$143B
    ldx.w wC1PortraitDest
ClearEnemyPictureLoop08:
    stz.w $0000,x
    inx
    inx
    dey
    bne ClearEnemyPictureLoop08
    sep #$20
    rts
ClearEnemyPictureEnd:
.ENDS
