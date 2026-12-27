; Convert pixels to tile coordinates. Copy both words of
; the cell result into the lead object.
.BANK 0 SLOT 0
.ORG $A39F
.SECTION "LoadLeadTerrain" FORCE
LoadLeadTerrain:
    rep #$20
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    sta.b dpTileX
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileY
    jsr.w ReadTerrainCell
    rep #$20
    lda.w $D8FC
    sta.w wObjectTerrain
    lda.w $D8FE
    sta.w wObjectSlope
    sep #$20
    rts
LoadLeadTerrainEnd:
.ENDS

; Use FF for reserved sprites or mode 1. BG2SC is 58 for
; 8, 3 and 2, otherwise 59. Clear both halves of each scroll
; latch, set BG1SC and BG3SC and load enabled planes.
.BANK 0 SLOT 0
.ORG $A3C7
.SECTION "DrawInitialField" FORCE
DrawInitialField:
    lda.w wReservedSpriteMode
    beq DrawInitialFieldAt0A
    jsl.l DrawReservedField
    rts
DrawInitialFieldAt0A:
    lda.w wMapMode
    cmp.b #$01
    bne DrawInitialFieldAt16
    jsl.l DrawFieldModeOne
    rts
DrawInitialFieldAt16:
    lda.w wMapMode
    cmp.b #$08
    beq DrawInitialFieldAt25
    cmp.b #$03
    beq DrawInitialFieldAt25
    cmp.b #$02
    bne DrawInitialFieldAt39
DrawInitialFieldAt25:
    stz.b $09
    stz.b $08
    lda.b dpAlternateVramClear
    beq DrawInitialFieldAt31
    jsl.l WaitForVBlank
DrawInitialFieldAt31:
    lda.b #$58
    sta.l BG2SC
    bra DrawInitialFieldAt4B
DrawInitialFieldAt39:
    stz.b $09
    stz.b $08
    lda.b dpAlternateVramClear
    beq DrawInitialFieldAt45
    jsl.l WaitForVBlank
DrawInitialFieldAt45:
    lda.b #$59
    sta.l BG2SC
DrawInitialFieldAt4B:
    lda.b #$00
    sta.l MDMAEN
    sta.l HDMAEN
    sta.l BG1HOFS
    sta.l BG1HOFS
    sta.l BG1VOFS
    sta.l BG1VOFS
    sta.l BG2HOFS
    sta.l BG2HOFS
    sta.l BG2VOFS
    sta.l BG2VOFS
    sta.l BG3HOFS
    sta.l BG3HOFS
    sta.l BG3VOFS
    sta.l BG3VOFS
    lda.b #$51
    sta.l BG1SC
    lda.b #$29
    sta.l BG3SC
    lda.w wLayerTop
    sta.b dpUploadY
    lda.w wLayerLeft
    sta.b dpUploadX
    lda.w wMapWidth
    sta.b dpUploadWidth
    lda.w wMapHeight
    sta.b dpUploadHeight
    rep #$20
    lda.w wMapLayerOne
    sta.b dpUploadPlane
    lda.w wLayerNW
    sta.b dpUploadVram
    sep #$20
    lda.b #$7F
    sta.b dpUploadBank
    jsr.w UploadFieldPlane
    lda.w wMapLayout
    bit.b #$40
    beq DrawInitialThird
    lda.w wLayerTop2
    sta.b dpUploadY
    lda.w wLayerLeft2
    sta.b dpUploadX
    lda.w wMapPlaneWidth
    sta.b dpUploadWidth
    lda.w wMapPlaneHeight
    sta.b dpUploadHeight
    rep #$20
    lda.w wMapLayerTwo
    sta.b dpUploadPlane
    lda.w wLayerNW2
    sta.b dpUploadVram
    sep #$20
    lda.b #$7F
    sta.b dpUploadBank
    jsr.w UploadFieldPlane
DrawInitialFieldEnd:
.ENDS

; Check the third plane flag and start from its NW address.
.BANK 0 SLOT 0
.ORG $A4B1
.SECTION "DrawInitialThird" FORCE
DrawInitialThird:
    lda.w wBg3ScrollPending
    beq DrawInitialThirdAt2E
    lda.w wLayerTop3
    sta.b dpUploadY
    lda.w wLayerLeft3
    sta.b dpUploadX
    rep #$20
    lda.w wLayerNW3
    sta.b dpUploadVram
    lda.w wMapLayerThree
    sta.b dpUploadPlane
    sep #$20
    lda.w wMapThirdWidth
    sta.b dpUploadWidth
    lda.w wMapThirdHeight
    sta.b dpUploadHeight
    lda.b #$7F
    sta.b dpUploadBank
    jsr.w UploadFieldPlane
DrawInitialThirdAt2E:
    rts
DrawInitialThirdEnd:
.ENDS

; In direct mode write 31 rows of 32 words at increment one.
; Handle source wrap independently on each axis.
.BANK 0 SLOT 0
.ORG $A4E0
.SECTION "UploadFieldPlane" FORCE
UploadFieldPlane:
    lda.b dpAlternateVramClear
    beq UploadFieldPlaneAt08
    jsr.w StageFieldPlane
    rts
UploadFieldPlaneAt08:
    lda.b #$80
    sta.l VMAIN
    lda.b dpUploadY
    sta.b dpUploadStartY
    sta.l WRMPYA
    lda.b dpUploadWidth
    sta.l WRMPYB
    rep #$20
    lda.b dpUploadVram
    sta.l VMADDL
    lda.b dpUploadX
    and.w #$00FF
    clc
    adc.l RDMPYL
    asl a
    tay
    lda.l RDMPYL
    asl a
    sta.b dpUploadRow
    lda.b dpUploadWidth
    and.w #$00FF
    asl a
    sta.b dpUploadStride
    sep #$20
    lda.b #$1F
    sta.b dpUploadDown
UploadFieldPlaneLoop45:
    lda.b #$20
    sta.b dpUploadAcross
    lda.b dpUploadX
    sta.b dpUploadColumn
UploadFieldPlaneLoop4D:
    rep #$20
    lda [dpUploadPlane],y
    sta.l VMDATAL
    iny
    iny
    sep #$20
    inc.b dpUploadColumn
    lda.b dpUploadColumn
    cmp.b dpUploadWidth
    bne UploadFieldPlaneAt65
    stz.b dpUploadColumn
    ldy.b dpUploadRow
UploadFieldPlaneAt65:
    dec.b dpUploadAcross
    bne UploadFieldPlaneLoop4D
    rep #$20
    lda.b dpUploadStride
    clc
    adc.b dpUploadRow
    sta.b dpUploadRow
    sep #$20
    inc.b dpUploadY
    lda.b dpUploadY
    cmp.b dpUploadHeight
    bne UploadFieldPlaneAt82
    rep #$20
    stz.b dpUploadRow
    sep #$20
UploadFieldPlaneAt82:
    rep #$20
    lda.b dpUploadX
    and.w #$00FF
    asl a
    clc
    adc.b dpUploadRow
    tay
    sep #$20
    dec.b dpUploadDown
    bne UploadFieldPlaneLoop45
UploadFieldPlaneEnd:
.ENDS

; Move 32 columns ahead in the source. Mode 3 at 5800 or
; above writes just one column. Otherwise select screen two
; and write three words per row.
.BANK 0 SLOT 0
.ORG $A574
.SECTION "UploadFieldMargin" FORCE
UploadFieldMargin:
    lda.b #$80
    sta.l VMAIN
    lda.b dpUploadStartY
    sta.b dpUploadY
    sta.l WRMPYA
    lda.b dpUploadWidth
    sta.l WRMPYB
    lda.b dpUploadX
    clc
    adc.b #$20
    cmp.b dpUploadWidth
    bcc UploadFieldMarginAt20
    sec
    sbc.b dpUploadWidth
UploadFieldMarginAt20:
    sta.b dpUploadX
    rep #$20
    and.w #$00FF
    clc
    adc.l RDMPYL
    asl a
    tay
    lda.l RDMPYL
    asl a
    sta.b dpUploadRow
    sep #$20
    lda.b dpUploadPage
    cmp.b #$58
    bcc UploadFieldMarginAt44
    lda.w wMapMode
    cmp.b #$03
    beq UploadFieldMarginAt53
UploadFieldMarginAt44:
    lda.b #$03
    sta.b dpUploadExtra
    rep #$20
    lda.b dpUploadVram
    ora.w #$0400
    sta.b dpUploadVram
    bra UploadFieldMarginAt59
UploadFieldMarginAt53:
    lda.b #$01                  ; Branch from the mode comparison arrives here in A8.
    sta.b dpUploadExtra
    rep #$20
UploadFieldMarginAt59:
    lda.b dpUploadWidth
    and.w #$00FF
    asl a
    sta.b dpUploadStride
    sep #$20
    lda.b #$1F
    sta.b dpUploadDown
UploadFieldMarginLoop67:
    rep #$20
    lda.b dpUploadVram
    sta.l VMADDL
    sep #$20
    lda.b dpUploadExtra
    sta.b dpUploadAcross
    lda.b dpUploadX
    sta.b dpUploadColumn
UploadFieldMarginLoop79:
    rep #$20
    lda [dpUploadPlane],y
    sta.l VMDATAL
    iny
    iny
    sep #$20
    inc.b dpUploadColumn
    lda.b dpUploadColumn
    cmp.b dpUploadWidth
    bne UploadFieldMarginAt91
    stz.b dpUploadColumn
    ldy.b dpUploadRow
UploadFieldMarginAt91:
    dec.b dpUploadAcross
    bne UploadFieldMarginLoop79
    rep #$20
    lda.b dpUploadStride
    clc
    adc.b dpUploadRow
    sta.b dpUploadRow
    sep #$20
    inc.b dpUploadY
    lda.b dpUploadY
    cmp.b dpUploadHeight
    bne UploadFieldMarginAtAE
    rep #$20
    stz.b dpUploadRow
    sep #$20
UploadFieldMarginAtAE:
    rep #$20
    lda.b dpUploadX
    and.w #$00FF
    asl a
    clc
    adc.b dpUploadRow
    tay
    lda.b dpUploadVram
    clc
    adc.w #$0020
    sta.b dpUploadVram
    sep #$20
    dec.b dpUploadDown
    bne UploadFieldMarginLoop67
    rts
UploadFieldMarginEnd:
.ENDS

; In queued mode copy 32 by 32 words to BB25. Wait for
; the 0800-byte transfer before reusing the scratch block.
.BANK 0 SLOT 0
.ORG $A63D
.SECTION "StageFieldPlane" FORCE
StageFieldPlane:
    lda.b dpUploadY
    sta.b dpUploadStartY
    sta.l WRMPYA
    lda.b dpUploadWidth
    sta.l WRMPYB
    rep #$20
    lda.b dpUploadX
    and.w #$00FF
    clc
    adc.l RDMPYL
    asl a
    tay
    lda.l RDMPYL
    asl a
    sta.b dpUploadRow
    lda.b dpUploadWidth
    and.w #$00FF
    asl a
    sta.b dpUploadStride
    sep #$20
    lda.b #$20
    sta.b dpUploadDown
    ldx.w #$0000
StageFieldPlaneLoop34:
    lda.b #$20
    sta.b dpUploadAcross
    lda.b dpUploadX
    sta.b dpUploadColumn
StageFieldPlaneLoop3C:
    rep #$20
    lda [dpUploadPlane],y
    sta.w $BB25,x
    inx
    inx
    iny
    iny
    sep #$20
    inc.b dpUploadColumn
    lda.b dpUploadColumn
    cmp.b dpUploadWidth
    bne StageFieldPlaneAt55
    stz.b dpUploadColumn
    ldy.b dpUploadRow
StageFieldPlaneAt55:
    dec.b dpUploadAcross
    bne StageFieldPlaneLoop3C
    rep #$20
    lda.b dpUploadStride
    clc
    adc.b dpUploadRow
    sta.b dpUploadRow
    sep #$20
    inc.b dpUploadY
    lda.b dpUploadY
    cmp.b dpUploadHeight
    bne StageFieldPlaneAt72
    rep #$20
    stz.b dpUploadRow
    sep #$20
StageFieldPlaneAt72:
    rep #$20
    lda.b dpUploadX
    and.w #$00FF
    asl a
    clc
    adc.b dpUploadRow
    tay
    sep #$20
    dec.b dpUploadDown
    bne StageFieldPlaneLoop34
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.w #$BB25
    sta.b $03,x
    lda.b dpUploadVram
    sta.b $01,x
    lda.w #$0800
    sta.b $06,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    lda.b dpUploadStartY
    sta.b dpUploadY
    sta.l WRMPYA
    lda.b dpUploadWidth
    sta.l WRMPYB
    lda.b dpUploadX
    clc
    adc.b #$20
    cmp.b dpUploadWidth
    bcc StageFieldPlaneAtCB
    sec
    sbc.b dpUploadWidth
StageFieldPlaneAtCB:
    sta.b dpUploadX
    rep #$20
    and.w #$00FF
    clc
    adc.l RDMPYL
    asl a
    tay
    lda.l RDMPYL
    asl a
    sta.b dpUploadRow
    sta.b dpUploadOrigin
    lda.b dpUploadVram
    ora.w #$0400
    sta.b dpUploadVram
    lda.b dpUploadWidth
    and.w #$00FF
    asl a
    sta.b dpUploadStride
    sep #$20
    lda.b #$03
    sta.b dpUploadAcross
StageFieldPlaneEnd:
.ENDS

; Fill 32 words per column, transfer 31 with increment 32
; and wait before preparing each of three columns.
.BANK 0 SLOT 0
.ORG $A734
.SECTION "StageFieldMargin" FORCE
StageFieldMargin:
    lda.b dpUploadStartY
    sta.b dpUploadY
    lda.b #$20
    sta.b dpUploadDown
    ldx.w #$0000
StageFieldMarginLoop0B:
    rep #$20
    lda [dpUploadPlane],y
    sta.w $BB25,x
    inx
    inx
    lda.b dpUploadStride
    clc
    adc.b dpUploadRow
    sta.b dpUploadRow
    sep #$20
    inc.b dpUploadY
    lda.b dpUploadY
    cmp.b dpUploadHeight
    bne StageFieldMarginAt2B
    rep #$20
    stz.b dpUploadRow
    sep #$20
StageFieldMarginAt2B:
    rep #$20
    lda.b dpUploadX
    and.w #$00FF
    asl a
    clc
    adc.b dpUploadRow
    tay
    sep #$20
    dec.b dpUploadDown
    bne StageFieldMarginLoop0B
    ldx.b dpQueue0100Cursor
    lda.b #$81
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.w #$BB25
    sta.b $03,x
    lda.b dpUploadVram
    sta.b $01,x
    lda.w #$003E
    sta.b $06,x
    inc.b dpUploadVram
    sep #$20
    lda.b #$7E
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    inc.b dpUploadX
    lda.b dpUploadX
    cmp.b dpUploadWidth
    bne StageFieldMarginAt76
    stz.b dpUploadX
StageFieldMarginAt76:
    lda.b dpUploadX
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.b dpUploadOrigin
    tay
    lda.b dpUploadOrigin
    sta.b dpUploadRow
    sep #$20
    dec.b dpUploadAcross
    beq StageFieldMarginAt8F
    jmp.w StageFieldMargin
StageFieldMarginAt8F:
    rts
StageFieldMarginEnd:
.ENDS
