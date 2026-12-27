; Isolated display sequence. Start OAM at E0, upload 0200
; bytes from FD:E900 and prepare a two-row grid of eight
; sprites per row. Set sixteen central scanline limits.
.BANK 0 SLOT 0
.ORG $EF5B
.SECTION "PrepareInsetSprites" FORCE
PrepareInsetSprites:
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    lda.b #$E0
    sta.l OAMADDL
    lda.b #$80
    sta.l OAMADDH
    lda.b #$02
    sta.l W34SEL
    lda.b #$17
    sta.l TMW
    jsr.w FinishFieldFrame
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    lda.w #$7F00
    sta.b $01,x
    lda.w #$E900
    sta.b $03,x
    lda.w #$0200
    sta.b $06,x
    sep #$20
    lda.b #$FD
    sta.b $05,x
    lda.b #$60
    sta.b $D8
    lda.b #$68
    sta.b $D9
    rep #$20
    lda.w wObjectOamFlags
    and.w #$0E00
    ora.w #$31F0
    sta.b dpTileX
    ldy.w #$01C0
PrepareInsetSpritesLoop60:
    rep #$20
    lda.b $D8
    sta.w wOamShadow,y
    iny
    iny
    lda.b dpTileX
    sta.w wOamShadow,y
    iny
    iny
    inc.b dpTileX
    sep #$20
    lda.b $D8
    clc
    adc.b #$08
    sta.b $D8
    cmp.b #$A0
    bne PrepareInsetSpritesLoop60
    lda.b #$60
    sta.b $D8
    lda.b $D9
    clc
    adc.b #$08
    sta.b $D9
    cmp.b #$78
    bne PrepareInsetSpritesLoop60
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
    phy
    ldy.w #$C427
    lda.w #$00FF
    sta.w wWordScanlines
    lda.w #$01BD
    phb
    mvn $7E,$7E
    plb
    ply
    sep #$20
    lda.b #$10
    sta.b dpTileX
    ldx.w #$0000
PrepareInsetSpritesLoopD0:
    rep #$20
    lda.l $FF6FB8,x
    sta.w $C4F5,x
    inx
    inx
    sep #$20
    dec.b dpTileX
    bne PrepareInsetSpritesLoopD0
    rts
PrepareInsetSpritesEnd:
.ENDS

; Set indirect channel 1 to write the first window pair.
.BANK 0 SLOT 0
.ORG $F03D
.SECTION "EnableInsetWindow" FORCE
EnableInsetWindow:
    lda.b #$02
    trb.b dpPendingHdma
    lda.b #$41
    sta.l $004310
    lda.b #$26
    sta.l $004311
    rep #$20
    lda.w #$C825
    sta.l $004312
    sep #$20
    lda.b #$7E
    sta.l $004314
    sta.l $004317
    lda.b #$02
    tsb.b dpPendingHdma
    rts
EnableInsetWindowEnd:
.ENDS

; Restore OAM start and disable the window. Reload digits
; if the coordinate display was enabled.
.BANK 0 SLOT 0
.ORG $F067
.SECTION "RemoveInsetSprites" FORCE
RemoveInsetSprites:
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    lda.b #$00
    sta.l OAMADDL
    lda.b #$80
    sta.l OAMADDH
    lda.b #$00
    sta.l W34SEL
    jsr.w FinishFieldFrame
    lda.w wCoordinateDisplay
    beq RemoveInsetSpritesAt24
    jsr.w LoadDiagnosticDigits
RemoveInsetSpritesAt24:
    rts
RemoveInsetSpritesEnd:
.ENDS

; Queue the FF:C32B tiles at VRAM 7F00.
.BANK 0 SLOT 0
.ORG $F08C
.SECTION "LoadDiagnosticDigits" FORCE
LoadDiagnosticDigits:
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    lda.w #$7F00
    sta.b $01,x
    lda.w #$C32B
    sta.b $03,x
    lda.w #$0200
    sta.b $06,x
    sep #$20
    lda.b #$FF
    sta.b $05,x
    rts
LoadDiagnosticDigitsEnd:
.ENDS

; Early exit with the display disabled.
.BANK 0 SLOT 0
.ORG $F0B3
.SECTION "ReturnFromCoordinates" FORCE
ReturnFromCoordinates:
    rts
ReturnFromCoordinatesEnd:
.ENDS

; Use OAM from byte 01B8. Draw tile X/Y, the cell result,
; map number and four terrain bytes on line C0.
.BANK 0 SLOT 0
.ORG $F0B4
.SECTION "ShowFieldCoordinates" FORCE
ShowFieldCoordinates:
    lda.w wCoordinateDisplay
    beq ReturnFromCoordinates
    ldy.w #$01B8
    lda.b #$18
    sta.b $D8
    rep #$20
    lda.w wObjectOamFlags
    and.w #$0E00
    ora.w #$3000
    sta.b $D9
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileX
    jsr.w DrawDiagnosticByte
    lda.b $D8
    clc
    adc.b #$08
    sta.b $D8
    rep #$20
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileY
    jsr.w DrawDiagnosticByte
    lda.b $D8
    clc
    adc.b #$10
    sta.b $D8
    jsr.w ReadTerrainCell
    jsr.w DrawDiagnosticByte
    lda.b $D8
    clc
    adc.b #$10
    sta.b $D8
    lda.w $D0A8
    sta.b dpTileY
    jsr.w DrawDiagnosticByte
    lda.w wFieldMap
    sta.b dpTileY
    jsr.w DrawDiagnosticByte
    lda.b $D8
    clc
    adc.b #$10
    sta.b $D8
    lda.w wTerrain
    sta.b dpTileY
    jsr.w DrawDiagnosticByte
    lda.b $D8
    clc
    adc.b #$08
    sta.b $D8
    lda.w $D8FD
    sta.b dpTileY
    jsr.w DrawDiagnosticByte
    lda.b $D8
    clc
    adc.b #$08
    sta.b $D8
    lda.w wTerrainFlags
    sta.b dpTileY
    jsr.w DrawDiagnosticByte
    lda.b $D8
    clc
    adc.b #$08
    sta.b $D8
    lda.w $D8FF
    sta.b dpTileY
    jsr.w DrawDiagnosticByte
    rts
ShowFieldCoordinatesEnd:
.ENDS

; Draw both nibbles high first. Base tile 1F0 with lead
; palette and priority. Advance X by 16 and Y by eight bytes.
.BANK 0 SLOT 0
.ORG $F151
.SECTION "DrawDiagnosticByte" FORCE
DrawDiagnosticByte:
    pha
    lda.b $D8
    sta.w wOamShadow,y
    clc
    adc.b #$08
    sta.b $D8
    iny
    lda.b #$C0
    sta.w wOamShadow,y
    iny
    pla
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    rep #$20
    and.w #$000F
    clc
    adc.w #$01F0
    ora.b $D9
    sta.w wOamShadow,y
    sep #$20
    iny
    iny
    lda.b $D8
    sta.w wOamShadow,y
    clc
    adc.b #$08
    sta.b $D8
    iny
    lda.b #$C0
    sta.w wOamShadow,y
    iny
    pla
    rep #$20
    and.w #$000F
    clc
    adc.w #$01F0
    ora.b $D9
    sta.w wOamShadow,y
    sep #$20
    iny
    iny
    rts
DrawDiagnosticByteEnd:
.ENDS
