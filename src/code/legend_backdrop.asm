; Set the initial origin to (0139,0184), secondary scroll
; to -12 and install the maps and palette before enabling BGs.
.BANK 63 SLOT 0
.ORG $3F68
.SECTION "SetupLegendPan" FORCE
SetupLegendPan:
    jsr.w PollPresentationFrame
    lda.b #$53
    sta.l BG1SC
    lda.b #$20
    sta.l BG2SC
    rep #$20
    lda.w #$0139
    sta.w wScrollPositions
    lda.w #$0184
    sta.w wTitleBG1Y
    lda.w #$FFF4
    sta.w wScrollLowerX
    sta.w wTitleBG3Y
    lda.w #$FBDE
    sta.w wPanXMask
    lda.w #$FFFF
    sta.w wPanYMask
    sep #$20
    jsr.w LoadLegendSky
    jsr.w MirrorLegendMap
    jsr.w LoadLegendPanTiles
    jsr.w PollPresentationFrame
    lda.b #$07
    sta.l TM
    rts
SetupLegendPanEnd:
.ENDS

; Set the return origin to (24,13 hex). Reverse the
; secondary screen, then set up the first blended frame.
.BANK 63 SLOT 0
.ORG $3FAF
.SECTION "SetupLegendReturn" FORCE
SetupLegendReturn:
    jsr.w PollPresentationFrame
    lda.b #$53
    sta.l BG1SC
    lda.b #$20
    sta.l BG2SC
    rep #$20
    lda.w #$0024
    sta.w wScrollPositions
    lda.w #$0013
    sta.w wTitleBG1Y
    lda.w #$FFF4
    sta.w wScrollLowerX
    lda.w #$0013
    sta.w wTitleBG3Y
    lda.w #$FBDE
    sta.w wPanXMask
    lda.w #$FFFF
    sta.w wPanYMask
    sep #$20
    jsr.w LoadReversedSky
    jsr.w MirrorLegendMap
    jsr.w LoadLegendPanTiles
    jsr.w PrepareReturnColors
    jsr.w BlendLegendHalves
    jsr.w PollPresentationFrame
    lda.b #$05
    sta.l TM
    lda.b #$04
    sta.l TS
    lda.b #$02
    sta.l CGWSEL
    lda.b #$20
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    lda.b #$0F
    sta.l INIDISP
    sta.b dpDisplayControl
    rts
SetupLegendReturnEnd:
.ENDS

; Unpack EB:9F46 and reverse all 1024 entries while
; toggling both flip bits. Load the final 0A00 bytes of
; the EB:0800 expansion from offset 2E00.
.BANK 63 SLOT 0
.ORG $401F
.SECTION "LoadReversedSky" FORCE
LoadReversedSky:
    rep #$20
    lda.w #$9F46
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b $98
    jsr.w UnpackFourPlanes
    rep #$20
    lda.w #$2000
    sta.b $8D
    lda.w #$0400
    sta.b $90
    ldy.w #$07FE
    ldx.w #$0000
LoadReversedSkyLoop22:
    lda.l $7F0000,x
    eor.w #$C000
    sta ($8D),y
    dey
    dey
    inx
    inx
    dec.b $90
    bne LoadReversedSkyLoop22
    sep #$20
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.w #$2000
    sta.b $01,x
    lda.w #$2000
    sta.b $03,x
    lda.w #$0800
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w PollPresentationFrame
    rep #$20
    lda.w #$0800
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b $98
    phy
    jsr.w UnpackFourPlanes
    ply
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7F
    sta.b $05,x
    rep #$20
    lda.w #$6000
    sta.b $01,x
    lda.w #$2E00
    sta.b $03,x
    lda.w #$0A00
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w PollPresentationFrame
    rts
LoadReversedSkyEnd:
.ENDS

; Copy the unrotated 32 by 32 map to VRAM 2000.
.BANK 63 SLOT 0
.ORG $40B9
.SECTION "LoadLegendSky" FORCE
LoadLegendSky:
    rep #$20
    lda.w #$9F46
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b $98
    phy
    jsr.w UnpackFourPlanes
    ply
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7F
    sta.b $05,x
    rep #$20
    lda.w #$2000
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
    jsr.w PollPresentationFrame
    rts
LoadLegendSkyEnd:
.ENDS

; Apply palette five to EB:A223 words. Upload the original,
; horizontal, vertical and both-axis reflections in that order.
; For each reflection toggle the matching flip bits.
.BANK 63 SLOT 0
.ORG $40F5
.SECTION "MirrorLegendMap" FORCE
MirrorLegendMap:
    rep #$20
    lda.w #$A223
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b $98
    phy
    jsr.w UnpackFourPlanes
    ply
    rep #$20
    ldx.w #$0000
MirrorLegendMapLoop17:
    lda.l $7F0000,x
    and.w #$E3FF
    ora.w #$1400
    sta.l $7F0000,x
    inx
    inx
    cpx.w #$0800
    bne MirrorLegendMapLoop17
    sep #$20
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
    jsr.w PollPresentationFrame
    rep #$20
    lda.w #$2000
    sta.b $8D
    sep #$20
    lda.b #$20
    sta.b $90
    ldx.w #$0000
MirrorLegendMapLoop67:
    lda.b #$20
    sta.b $91
    ldy.w #$003E
MirrorLegendMapLoop6E:
    rep #$20
    lda.l $7F0000,x
    eor.w #$4000
    sta ($8D),y
    sep #$20
    dey
    dey
    inx
    inx
    dec.b $91
    bne MirrorLegendMapLoop6E
    rep #$20
    lda.b $8D
    clc
    adc.w #$0040
    sta.b $8D
    sep #$20
    dec.b $90
    bne MirrorLegendMapLoop67
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.w #$5400
    sta.b $01,x
    lda.w #$2000
    sta.b $03,x
    lda.w #$0800
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w PollPresentationFrame
    rep #$20
    lda.w #$2000
    clc
    adc.w #$07C0
    sta.b $8D
    sep #$20
    lda.b #$20
    sta.b $90
    ldx.w #$0000
MirrorLegendMapLoopD0:
    lda.b #$20
    sta.b $91
    ldy.w #$0000
MirrorLegendMapLoopD7:
    rep #$20
    lda.l $7F0000,x
    eor.w #$8000
    sta ($8D),y
    sep #$20
    iny
    iny
    inx
    inx
    dec.b $91
    bne MirrorLegendMapLoopD7
    rep #$20
    lda.b $8D
    sec
    sbc.w #$0040
    sta.b $8D
    sep #$20
    dec.b $90
    bne MirrorLegendMapLoopD0
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.w #$5800
    sta.b $01,x
    lda.w #$2000
    sta.b $03,x
    lda.w #$0800
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w PollPresentationFrame
    rep #$20
    lda.w #$2000
    sta.b $8D
    lda.w #$0400
    sta.b $90
    ldy.w #$07FE
    ldx.w #$0000
MirrorLegendMapLoop137:
    lda.l $7F0000,x
    eor.w #$C000
    sta ($8D),y
    dey
    dey
    inx
    inx
    dec.b $90
    bne MirrorLegendMapLoop137
    sep #$20
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.w #$5C00
    sta.b $01,x
    lda.w #$2000
    sta.b $03,x
    lda.w #$0800
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w PollPresentationFrame
    rts
MirrorLegendMapEnd:
.ENDS

; Send four 1000-byte segments of the EB:2DAF expansion.
; Then load background colors and seed the transition.
.BANK 63 SLOT 0
.ORG $4269
.SECTION "LoadLegendPanTiles" FORCE
LoadLegendPanTiles:
    rep #$20
    lda.w #$2DAF
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b $98
    phy
    jsr.w UnpackFourPlanes
    ply
    jsr.w PollPresentationFrame
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7F
    sta.b $05,x
    rep #$20
    lda.w #$0000
    sta.b $01,x
    lda.w #$0000
    sta.b $03,x
    lda.w #$1000
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w PollPresentationFrame
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7F
    sta.b $05,x
    rep #$20
    lda.w #$0800
    sta.b $01,x
    lda.w #$1000
    sta.b $03,x
    lda.w #$1000
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w PollPresentationFrame
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7F
    sta.b $05,x
    rep #$20
    lda.w #$1000
    sta.b $01,x
    lda.w #$2000
    sta.b $03,x
    lda.w #$1000
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w PollPresentationFrame
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7F
    sta.b $05,x
    rep #$20
    lda.w #$1800
    sta.b $01,x
    lda.w #$3000
    sta.b $03,x
    lda.w #$1000
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w PollPresentationFrame
    ldx.b dpQueue0100Cursor
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$EB
    sta.b $05,x
    rep #$20
    lda.w #$0000
    sta.b $01,x
    lda.w #$0100
    sta.b $03,x
    lda.w #$0100
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w PollPresentationFrame
    jsr.w PrepareLayerColors
    jsr.w SendLegendSecondColors
    jsr.w PollPresentationFrame
    rts
LoadLegendPanTilesEnd:
.ENDS
