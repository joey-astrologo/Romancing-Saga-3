; Assemble four plane bits per pixel. Add the FA:B30F offset
; selected by tile and write 64 bytes per tile in 7F:B959.
.BANK 47 SLOT 0
.ORG $D800
.SECTION "ConvertOverlayTiles" FORCE
ConvertOverlayTiles:
    ldx.w #$0100
    stx.b $30
    ldx.b $2C
    stx.b $36
    ldx.w #$9959
    stx.b captionSource
    stx.b $38
    lda.b #$7F
    sta.b captionSourceBank
    ldx.w #$0000
ConvertOverlayTilesLoop17:
    lda.b #$08
    sta.b $34
ConvertOverlayTilesLoop1B:
    ldy.w #$0000
    lda [captionSource],y
    sta.b overlayPlanes
    ldy.w #$0001
    lda [captionSource],y
    sta.b $9D
    ldy.w #$0010
    lda [captionSource],y
    sta.b $9E
    ldy.w #$0011
    lda [captionSource],y
    sta.b $9F
    lda.b #$08
    sta.b $35
ConvertOverlayTilesLoop3B:
    lda.b #$00
    asl.b $9F
    rol a
    asl.b $9E
    rol a
    asl.b $9D
    rol a
    asl.b overlayPlanes
    rol a
    phx
    ldx.b $2E
    adc.l $FAB30F,x
    plx
    sta.w wOverlayPixels,x
    inx
    dec.b $35
    bne ConvertOverlayTilesLoop3B
    ldy.b captionSource
    iny
    iny
    sty.b captionSource
    dec.b $34
    bne ConvertOverlayTilesLoop1B
    rep #$20
    inc.b $2E
    lda.b captionSource
    clc
    adc.w #$0010
    sta.b captionSource
    sep #$20
    dec.b $36
    bne ConvertOverlayTilesLoop17
    rep #$20
    lda.b $38
    clc
    adc.w #$0200
    sta.b $38
    sta.b captionSource
    sep #$20
    lda.b $2C
    sta.b $36
    dec.b $37
    bne ConvertOverlayTilesLoop17
    rtl
ConvertOverlayTilesEnd:
.ENDS

; Send 4000 bytes to the high VRAM port with DMA channel zero.
.BANK 47 SLOT 0
.ORG $D88C
.SECTION "UploadOverlayTiles" FORCE
UploadOverlayTiles:
    lda.b #$00
    sta.l DMAP0
    lda.b #$19
    sta.l BBAD0
    lda.b #$7F
    sta.l A1B0
    rep #$20
    lda.w #$B959
    sta.l A1TL0
    lda.w #$4000
    sta.l DASL0
    lda.w #$0000
    sta.l VMADDL
    sep #$20
    lda.b #$01
    sta.l MDMAEN
    rtl
UploadOverlayTilesEnd:
.ENDS

; Load the selected 128 colors, then the fixed second half.
; Use color 81 as the backdrop and schedule CGRAM.
.BANK 47 SLOT 0
.ORG $D8BE
.SECTION "SetOverlayColors" FORCE
SetOverlayColors:
    rep #$20
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w #$0080
    sta.b $2C
    ldy.w #$0000
    sep #$20
SetOverlayColorsLoop15:
    lda.l $FABA00,x
    sta.w wCaptionPalette,y
    inx
    iny
    lda.l $FABA00,x
    sta.w wCaptionPalette,y
    inx
    iny
    dec.b $2C
    bne SetOverlayColorsLoop15
    lda.b #$80
    sta.b $2C
    ldx.w #$0100
SetOverlayColorsLoop32:
    lda.l $FABA00,x
    sta.w wCaptionPalette,y
    inx
    iny
    lda.l $FABA00,x
    sta.w wCaptionPalette,y
    inx
    iny
    dec.b $2C
    bne SetOverlayColorsLoop32
    ldx.w $36FF
    stx.w wCaptionPalette
    inc.b captionPaletteDirty
    rtl
SetOverlayColorsEnd:
.ENDS

; Count zero terminates. Bit seven selects literals, otherwise
; repeat the next byte. Both use the masked count plus one.
.BANK 47 SLOT 0
.ORG $D90F
.SECTION "ExpandOverlayMap" FORCE
ExpandOverlayMap:
    stx.b $30
    ldy.w #$0000
ExpandOverlayMapLoop05:
    lda [captionSource],y
    beq UploadOverlayMap
    iny
    sta.b $32
    lda.b #$80
    trb.b $32
    bne ExpandOverlayMapAt21
    inc.b $32
    lda [captionSource],y
    iny
ExpandOverlayMapLoop17:
    sta.w $0000,x
    inx
    dec.b $32
    bne ExpandOverlayMapLoop17
    bra ExpandOverlayMapLoop05
ExpandOverlayMapAt21:
    inc.b $32
ExpandOverlayMapLoop23:
    lda [captionSource],y
    sta.w $0000,x
    iny
    inx
    dec.b $32
    bne ExpandOverlayMapLoop23
    bra ExpandOverlayMapLoop05
ExpandOverlayMapEnd:
.ENDS

; Replicate the four 32-square blocks into a 128-square map.
; Transfer 4000 bytes through the low port and restore VMAIN.
.BANK 47 SLOT 0
.ORG $D93F
.SECTION "UploadOverlayMap" FORCE
UploadOverlayMap:
    rep #$20
    txa
    sec
    sbc.b $30
    sta.b $2E
    sep #$20
    lda.b #$20
    sta.b $2C
    sta.b $2E
    ldx.w #$0000
    txy
UploadOverlayMapLoop14:
    lda.w wOverlayPlanar,x
    sta.w wOverlayPixels,y
    sta.w $B999,y
    sta.w $D959,y
    sta.w $D999,y
    lda.w $9D59,x
    sta.w $B979,y
    sta.w $B9B9,y
    sta.w $D979,y
    sta.w $D9B9,y
    lda.w $A159,x
    sta.w $C959,y
    sta.w $C999,y
    sta.w $E959,y
    sta.w $E999,y
    lda.w $A559,x
    sta.w $C979,y
    sta.w $C9B9,y
    sta.w $E979,y
    sta.w $E9B9,y
    inx
    iny
    dec.b $2C
    bne UploadOverlayMapLoop14
    rep #$20
    tya
    clc
    adc.w #$0060
    tay
    sep #$20
    lda.b #$20
    sta.b $2C
    dec.b $2E
    bne UploadOverlayMapLoop14
    lda.b #$00
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$7F
    sta.l A1B0
    rep #$20
    lda.w #$B959
    sta.l A1TL0
    lda.w #$4000
    sta.l DASL0
    lda.w #$0000
    sta.l VMADDL
    sep #$20
    lda.b #$00
    sta.l VMAIN
    lda.b #$01
    sta.l MDMAEN
    lda.b #$80
    sta.l VMAIN
    rtl
UploadOverlayMapEnd:
.ENDS

; Channel three changes BGMODE from 09 to 07 at line 40.
; Four indirect spans cover 224 lines.
.BANK 47 SLOT 0
.ORG $D9E5
.SECTION "SetOverlayModes" FORCE
SetOverlayModes:
    lda.b #$40
    sta.l DMAP3
    lda.b #$05
    sta.l BBAD3
    rep #$20
    lda.w #$12A2
    sta.l A1TL3
    sep #$20
    lda.b #$7F
    sta.l A1B3
    sta.l DASB3
    lda.b #$28
    sta.w wOverlayModes
    lda.b #$48
    sta.w $12A5
    lda.b #$38
    sta.w $12A8
    sta.w $12AB
    stz.w $12AE
    ldx.w #$12F7
    stx.w $12A3
    ldx.w #$12F8
    stx.w $12A6
    stx.w $12A9
    stx.w $12AC
    lda.b #$09
    sta.w wOverlayModeValue
    lda.b #$07
    sta.w $12F8
SetOverlayModesEnd:
.ENDS

; Channel four updates TM and TS. Channels five and six each
; supply 112 pairs of matrix words held for two lines.
.BANK 47 SLOT 0
.ORG $DA37
.SECTION "SetOverlayLayers" FORCE
SetOverlayLayers:
    lda.b #$41
    sta.l $004340
    lda.b #$2C
    sta.l $004341
    rep #$20
    lda.w #$14B7
    sta.l $004342
    sep #$20
    lda.b #$7F
    sta.l $004344
    sta.l $004347
    lda.b #$28
    sta.w wOverlayLayers
    lda.b #$48
    sta.w $14BA
    lda.b #$38
    sta.w $14BD
    sta.w $14C0
    stz.w $14C3
    ldx.w #$150C
    stx.w $14B8
    ldx.w #$150E
    stx.w $14BB
    stx.w $14BE
    stx.w $14C1
    lda.b #$16
    sta.w wOverlayLayerValue
    lda.b #$12
    sta.w $150D
    lda.b #$11
    sta.w $150E
    lda.b #$10
    sta.w $150F
    lda.b #$43
    sta.l DMAP5
    lda.b #$1B
    sta.l BBAD5
    rep #$20
    lda.w #$201B
    sta.l A1TL5
    sep #$20
    lda.b #$7F
    sta.l A1B5
    sta.l DASB5
    ldx.w #$0000
    ldy.w #$216C
SetOverlayLayersLoop83:
    lda.b #$02
    sta.w wOverlayMatrixAB,x
    rep #$20
    tya
    sta.w $201C,x
    sep #$20
    iny
    iny
    iny
    iny
    inx
    inx
    inx
    cpx.w #$0150
    bcc SetOverlayLayersLoop83
    stz.w wOverlayMatrixAB,x
    lda.b #$43
    sta.l DMAP6
    lda.b #$1D
    sta.l BBAD6
    rep #$20
    lda.w #$24EC
    sta.l A1TL6
    sep #$20
    lda.b #$7F
    sta.l A1B6
    sta.l DASB6
    ldx.w #$0000
    ldy.w #$263D
SetOverlayLayersLoopC6:
    lda.b #$02
    sta.w wOverlayMatrixCD,x
    rep #$20
    tya
    sta.w $24ED,x
    sep #$20
    iny
    iny
    iny
    iny
    inx
    inx
    inx
    cpx.w #$0150
    bcc SetOverlayLayersLoopC6
    stz.w wOverlayMatrixCD,x
    rtl
SetOverlayLayersEnd:
.ENDS

; Advance by four single steps up to 0201.
.BANK 47 SLOT 0
.ORG $DB1A
.SECTION "IncreaseOverlayZoom" FORCE
IncreaseOverlayZoom:
    ldy.w #$0004
    ldx.b armyZoom
IncreaseOverlayZoomLoop05:
    cpx.w #$0201
    bcs IncreaseOverlayZoomAt0E
    inx
    dey
    bne IncreaseOverlayZoomLoop05
IncreaseOverlayZoomAt0E:
    stx.b armyZoom
    rtl
IncreaseOverlayZoomEnd:
.ENDS

; Apply at most four decrements while X is nonzero.
.BANK 47 SLOT 0
.ORG $DB2B
.SECTION "DecreaseOverlayZoom" FORCE
DecreaseOverlayZoom:
    ldy.w #$0004
    ldx.b armyZoom
DecreaseOverlayZoomLoop05:
    cpx.w #$0001
    bcc DecreaseOverlayZoomAt0E
    dex
    dey
    bne DecreaseOverlayZoomLoop05
DecreaseOverlayZoomAt0E:
    stx.b armyZoom
    rtl
DecreaseOverlayZoomEnd:
.ENDS

; Advance two steps with a 512-unit wrap. Option bit zero
; suppresses the accompanying BG2 and BG3 scroll.
.BANK 47 SLOT 0
.ORG $DB3C
.SECTION "AdvanceOverlayAngle" FORCE
AdvanceOverlayAngle:
    lda.b armyOptions
    bit.b #$01
    bne AdvanceOverlayAngleAt0D
    ldx.w $000A
    inx
    stx.w $000A
AdvanceOverlayAngleAt0D:
    ldx.w $000C
    inx
    inx
    stx.w $000C
    ldy.w #$0002
    ldx.b armyAngle
AdvanceOverlayAngleLoop1A:
    inx
    cpx.w #$0200
    bne AdvanceOverlayAngleAt23
    ldx.w #$0000
AdvanceOverlayAngleAt23:
    dey
    bne AdvanceOverlayAngleLoop1A
    stx.b armyAngle
    rtl
AdvanceOverlayAngleEnd:
.ENDS

; Scroll backward and decrement the angle up to twice.
; The pre-decrement zero test can end the loop early.
.BANK 47 SLOT 0
.ORG $DB65
.SECTION "ReverseOverlayAngle" FORCE
ReverseOverlayAngle:
    lda.b armyOptions
    bit.b #$01
    bne ReverseOverlayAngleAt0D
    ldx.w $000A
    dex
    stx.w $000A
ReverseOverlayAngleAt0D:
    ldx.w $000C
    dex
    dex
    stx.w $000C
    ldy.w #$0002
    ldx.b armyAngle
    beq ReverseOverlayAngleAt22
ReverseOverlayAngleLoop1C:
    dex
    cpx.w #$FFFF
    bne ReverseOverlayAngleAt25
ReverseOverlayAngleAt22:
    ldx.w #$01FF
ReverseOverlayAngleAt25:
    dey
    bne ReverseOverlayAngleLoop1C
    stx.b armyAngle
    rtl
ReverseOverlayAngleEnd:
.ENDS

; Copy two 448-byte tables, four bytes at a time, to the
; indirect HDMA buffers for the next frame.
.BANK 47 SLOT 0
.ORG $DB90
.SECTION "PublishOverlayMatrices" FORCE
PublishOverlayMatrices:
    ldy.w #$29BD
    sty.b captionSource
    ldy.w #$2D3D
    sty.b captionSecondPtr
    ldy.w #$216C
    sty.b $2C
    ldy.w #$263D
    sty.b $30
    lda.b #$7F
    sta.b captionSourceBank
    sta.b captionSecondBank
    sta.b $2E
    sta.b $32
    ldy.w #$0000
PublishOverlayMatricesLoop21:
    lda [captionSource],y
    sta [$2C],y
    lda [captionSecondPtr],y
    sta [$30],y
    iny
    lda [captionSource],y
    sta [$2C],y
    lda [captionSecondPtr],y
    sta [$30],y
    iny
    lda [captionSource],y
    sta [$2C],y
    lda [captionSecondPtr],y
    sta [$30],y
    iny
    lda [captionSource],y
    sta [$2C],y
    lda [captionSecondPtr],y
    sta [$30],y
    iny
    cpy.w #$01C0
    bcc PublishOverlayMatricesLoop21
    rtl
PublishOverlayMatricesEnd:
.ENDS

; Lay out two rows of sixteen objects starting at OAM slot 32
; and four more rows with a different tile base.
.BANK 47 SLOT 0
.ORG $DBDB
.SECTION "PlaceOverlaySprites" FORCE
PlaceOverlaySprites:
    ldx.w #$2020
    stx.b $30
    ldx.w #$0000
    stx.b $2E
    ldy.w #$0080
    rep #$20
    lda.w #$0002
    sta.b $2C
PlaceOverlaySpritesLoop14:
    lda.l $FAB2EF,x
    clc
    adc.b $2E
    sta.w wArmyOam,y
    lda.b $30
    sta.w $3E27,y
    iny
    iny
    iny
    iny
    inx
    inx
    cpx.w #$0020
    bcc PlaceOverlaySpritesLoop14
    lda.b $2E
    clc
    adc.w #$1000
    sta.b $2E
    inc.b $30
    inc.b $30
    ldx.w #$0000
    dec.b $2C
    bne PlaceOverlaySpritesLoop14
    lda.w #$0004
    sta.b $2C
    lda.w #$0800
    sta.b $30
PlaceOverlaySpritesLoop4B:
    lda.l $FAB2EF,x
    clc
    adc.b $2E
    sta.w wArmyOam,y
    lda.b $30
    sta.w $3E27,y
    iny
    iny
    iny
    iny
    inx
    inx
    cpx.w #$0020
    bcc PlaceOverlaySpritesLoop4B
    lda.b $2E
    clc
    adc.w #$1000
    sta.b $2E
    inc.b $30
    inc.b $30
    ldx.w #$0000
    dec.b $2C
    bne PlaceOverlaySpritesLoop4B
    sep #$20
    rtl
PlaceOverlaySpritesEnd:
.ENDS

; Apply the vertical split to the same six rows. Reset X to
; index the FA:B2F0 coordinate list on each row.
.BANK 47 SLOT 0
.ORG $DC56
.SECTION "ScrollOverlaySprites" FORCE
ScrollOverlaySprites:
    ldx.w #$0000
    ldy.w #$0080
    stz.b $74
    lda.b #$02
    sta.b $2C
    stz.b $2E
ScrollOverlaySpritesLoop0E:
    lda.l $FAB2F0,x
    clc
    adc.b $2E
    sec
    sbc.b overlaySplit
    sta.w $3E26,y
    iny
    iny
    iny
    iny
    inx
    inx
    cpx.w #$0020
    bcc ScrollOverlaySpritesLoop0E
    lda.b $2E
    clc
    adc.b #$10
    sta.b $2E
    ldx.w #$0000
    dec.b $2C
    bne ScrollOverlaySpritesLoop0E
    lda.b #$04
    sta.b $2C
ScrollOverlaySpritesLoop38:
    lda.l $FAB2F0,x
    clc
    adc.b $2E
    sec
    sbc.b overlaySplit
    sta.w $3E26,y
    iny
    iny
    iny
    iny
    inx
    inx
    cpx.w #$0020
    bcc ScrollOverlaySpritesLoop38
    lda.b $2E
    clc
    adc.b #$10
    sta.b $2E
    ldx.w #$0000
    dec.b $2C
    bne ScrollOverlaySpritesLoop38
    rtl
ScrollOverlaySpritesEnd:
.ENDS
