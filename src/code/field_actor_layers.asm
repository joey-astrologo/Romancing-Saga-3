; Load the selected actor palette at color zero, clear VRAM
; at 2800 and upload the current pose as background tiles.
.BANK 63 SLOT 0
.ORG $2D2D
.SECTION "DrawActorOnMap" FORCE
DrawActorOnMap:
    jsl.l WaitForVBlank
    lda.w wMainLayers
    and.b #$FB
    sta.w wMainLayers
    sta.l TM
    lda.w wObjectKind,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    phx
    tax
    sep #$20
    lda.l romFieldActors+$3,x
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
    lda.b #$40
    sta.b $00,x
    lda.b #$00
    sta.b $01,x
    lda.b #$20
    sta.b $06,x
    stz.b $07,x
    lda.b #$88
    sta.b $08,x
    stz.b $10,x
    lda.b #$7E
    sta.b $0D,x
    rep #$20
    stz.w $BB25
    lda.w #$2800
    sta.b $09,x
    lda.w #$BB25
    sta.b $0B,x
    lda.w #$0800
    sta.b $0E,x
    txa
    clc
    adc.w #$0010
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    rep #$20
    plx
    lda.w #$2800
    sta.b dpFieldTileSlot
    lda.w wObjectGraphics,x
    sta.b dpFieldGraphics
    lda.w wObjectPattern,x
    sta.b dpPoseSource
    sep #$20
    lda.w wObjectPatternBank,x
    sta.b dpPoseSourceBank
    lda.b #$E1
    sta.b dpFieldGraphicsBank
    lda.w wObjectFacing,x
    sta.b dpFieldPose
    lda.w wObjectAnim,x
    sta.b dpFieldAnimation
    phx
    jsl.l QueueSpritePose
    plx
DrawActorOnMapEnd:
.ENDS

; Translate the actor to a wrapped 64 by 32 tile position
; using the primary scroll and two-column, three-row bias.
.BANK 63 SLOT 0
.ORG $2DCC
.SECTION "LocateActorMapTiles" FORCE
LocateActorMapTiles:
    rep #$20
    lda.w #$0000
    sta.b dpCastOffset
    lda.w wObjectX,x
    sec
    sbc.w wWindowAnchorX
    clc
    adc.w wScrollPositions
    lsr a
    lsr a
    lsr a
    sep #$20
    inc a
    inc a
    and.b #$3F
    sta.b dpCastColumn
    rep #$20
    lda.w wObjectFrameList,x
    sta.b dpFieldPieces
    lda.w wObjectY,x
    sec
    sbc.w wWindowAnchorY
    clc
    adc.w wScrollPrimaryY
    lsr a
    lsr a
    lsr a
    sep #$20
    inc a
    inc a
    inc a
    and.b #$1F
    sta.b dpCastRow
    sep #$20
    lda.b #$E1
    sta.b dpFieldPieceBank
    lda [dpFieldPieces]
    sta.b dpFieldPieceCount
    rep #$20
    inc.b dpFieldPieces
    sep #$20
    ldx.b dpQueue1900Cursor
    lda.b dpCastScreen
    sta.b dpCastInitial
LocateActorMapTilesEnd:
.ENDS

; Read a six-byte piece. For a small piece retain both
; flip bits and add tile 0280. Queue to the 5000 map.
.BANK 63 SLOT 0
.ORG $2E1D
.SECTION "EmitActorMapTile" FORCE
EmitActorMapTile:
    lda.b dpCastInitial
    sta.b dpCastScreen
    rep #$20
    lda [dpFieldPieces]
    lsr a
    lsr a
    lsr a
    sep #$20
    clc
    adc.b dpCastColumn
    and.b #$3F
    sta.b dpFieldPieceX
    rep #$20
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    lda [dpFieldPieces]
    lsr a
    lsr a
    lsr a
    sep #$20
    clc
    adc.b dpCastRow
    and.b #$1F
    sta.b dpFieldPieceY
    rep #$20
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    lda [dpFieldPieces]
    sta.b dpFieldAttribute
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    bit.w #$0100
    bne ExpandActorMapQuad
    and.w #$C0FF
    clc
    adc.w #$0280
    sta.b dpFieldAttribute
    sep #$20
    lda.b dpFieldPieceX
    and.b #$3F
    sta.b dpCastTileX
    bit.b #$20
    beq EmitActorMapTileAt5A
    and.b #$1F
    sta.b dpCastTileX
    lda.b dpCastScreen
    eor.b #$04
    sta.b dpCastScreen
EmitActorMapTileAt5A:
    lda.b dpFieldPieceY
    and.b #$1F
    sta.b dpCastTileY
    lda.b dpCastTileY
    sta.l WRMPYA
    lda.b #$20
    sta.l WRMPYB
    rep #$20
    lda.b dpCastTileX
    and.w #$00FF
    clc
    adc.l RDMPYL
    clc
    adc.b dpCastOffset
    clc
    adc.w #$5000
    sta.b $00,x
    lda.b dpFieldAttribute
    sta.b $02,x
    inx
    inx
    inx
    inx
    sep #$20
    jmp.w AdvanceActorMapPiece
EmitActorMapTileEnd:
.ENDS

; For large pieces emit four rows of four words with a
; source stride of sixteen. Toggle page on X bit 5.
.BANK 63 SLOT 0
.ORG $2EAB
.SECTION "ExpandActorMapQuad" FORCE
ExpandActorMapQuad:
    bit.w #$4000
    beq ExpandActorMapQuadAt08
    jmp.w MirrorActorMapQuad
ExpandActorMapQuadAt08:
    lda.b dpFieldAttribute
    and.w #$00FF
    clc
    adc.w #$0280
    sta.b dpFieldAttribute
    sep #$20
    stz.b dpCastY
ExpandActorMapQuadLoop17:
    stz.b dpCastX
ExpandActorMapQuadLoop19:
    lda.b dpFieldPieceX
    clc
    adc.b dpCastX
    and.b #$3F
    sta.b dpCastTileX
    bit.b #$20
    beq ExpandActorMapQuadAt30
    and.b #$1F
    sta.b dpCastTileX
    lda.b dpCastScreen
    eor.b #$04
    sta.b dpCastScreen
ExpandActorMapQuadAt30:
    lda.b dpFieldPieceY
    clc
    adc.b dpCastY
    and.b #$1F
    sta.b dpCastTileY
    lda.b dpCastTileY
    sta.l WRMPYA
    lda.b #$20
    sta.l WRMPYB
    rep #$20
    lda.b dpCastTileX
    and.w #$00FF
    clc
    adc.l RDMPYL
    clc
    adc.b dpCastOffset
    clc
    adc.w #$5000
    sta.b $00,x
    lda.b dpFieldAttribute
    sta.b $02,x
    inx
    inx
    inx
    inx
    inc.b dpFieldAttribute
    sep #$20
    lda.b dpCastInitial
    sta.b dpCastScreen
    lda.b dpCastX
    inc a
    sta.b dpCastX
    cmp.b #$04
    bne ExpandActorMapQuadLoop19
    rep #$20
    lda.b dpFieldAttribute
    clc
    adc.w #$000C
    sta.b dpFieldAttribute
    sep #$20
    lda.b dpCastY
    inc a
    sta.b dpCastY
    cmp.b #$04
    bne ExpandActorMapQuadLoop17
    jmp.w AdvanceActorMapPiece
ExpandActorMapQuadEnd:
.ENDS

; Start three tiles to the right, step backward within
; each row and use horizontal flip 4000.
.BANK 63 SLOT 0
.ORG $2F36
.SECTION "MirrorActorMapQuad" FORCE
MirrorActorMapQuad:
    lda.b dpFieldAttribute
    and.w #$00FF
    clc
    adc.w #$0003
    clc
    adc.w #$4280
    sta.b dpFieldAttribute
    sep #$20
    stz.b dpCastY
MirrorActorMapQuadLoop13:
    stz.b dpCastX
MirrorActorMapQuadLoop15:
    lda.b dpFieldPieceX
    clc
    adc.b dpCastX
    and.b #$3F
    sta.b dpCastTileX
    bit.b #$20
    beq MirrorActorMapQuadAt2C
    and.b #$1F
    sta.b dpCastTileX
    lda.b dpCastScreen
    eor.b #$04
    sta.b dpCastScreen
MirrorActorMapQuadAt2C:
    lda.b dpFieldPieceY
    clc
    adc.b dpCastY
    and.b #$1F
    sta.b dpCastTileY
    lda.b dpCastTileY
    sta.l WRMPYA
    lda.b #$20
    sta.l WRMPYB
    rep #$20
    lda.b dpCastTileX
    and.w #$00FF
    clc
    adc.l RDMPYL
    clc
    adc.b dpCastOffset
    clc
    adc.w #$5000
    sta.b $00,x
    lda.b dpFieldAttribute
    sta.b $02,x
    inx
    inx
    inx
    inx
    dec.b dpFieldAttribute
    sep #$20
    lda.b dpCastInitial
    sta.b dpCastScreen
    lda.b dpCastX
    inc a
    sta.b dpCastX
    cmp.b #$04
    bne MirrorActorMapQuadLoop15
    rep #$20
    lda.b dpFieldAttribute
    clc
    adc.w #$0014
    sta.b dpFieldAttribute
    sep #$20
    lda.b dpCastY
    inc a
    sta.b dpCastY
    cmp.b #$04
    bne MirrorActorMapQuadLoop13
MirrorActorMapQuadEnd:
.ENDS

; End the 1900 queue after the last piece.
.BANK 63 SLOT 0
.ORG $2FBA
.SECTION "AdvanceActorMapPiece" FORCE
AdvanceActorMapPiece:
    dec.b dpFieldPieceCount
    beq AdvanceActorMapPieceAt07
    jmp.w EmitActorMapTile
AdvanceActorMapPieceAt07:
    rep #$20
    lda.w #$0000
    sta.b $00,x
    sep #$20
    stx.b dpQueue1900Cursor
    rtl
AdvanceActorMapPieceEnd:
.ENDS

; Disable BG3 and set its palette and scroll. Render
; graphics at 3000, read them back, convert and resubmit
; the reduced tiles before removing the field object.
.BANK 63 SLOT 0
.ORG $2FCD
.SECTION "AnimateActorLayer" FORCE
AnimateActorLayer:
    phx
    jsl.l GrayActorPalette
    jsl.l RunTransferFrame
    plx
    lda.w wMainLayers
    and.b #$13
    sta.l TM
    lda.b #$29
    sta.l BG3SC
    inc.w wBg3ScrollPending
    lda.b #$01
    sta.l CGADD
    lda.b #$08
    sta.l CGDATA
    lda.b #$21
    sta.l CGDATA
    lda.b #$BD
    sta.l CGDATA
    lda.b #$77
    sta.l CGDATA
    lda.b #$10
    sta.l CGDATA
    lda.b #$42
    sta.l CGDATA
    rep #$20
    lda.w wScrollPositions
    sta.w wScrollThirdX
    lda.w wScrollPrimaryY
    sta.w wScrollThirdY
    sep #$20
    phx
    ldx.b dpQueue0100Cursor
    lda.b #$88
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    stz.w $BB25
    lda.w #$3000
    sta.b $01,x
    lda.w #$BB25
    sta.b $03,x
    lda.w #$0800
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l RunTransferFrame
    rep #$20
    plx
    lda.w #$3000
    sta.b dpFieldTileSlot
    lda.w wObjectGraphics,x
    sta.b dpFieldGraphics
    lda.w wObjectPattern,x
    sta.b dpPoseSource
    sep #$20
    lda.w wObjectPatternBank,x
    sta.b dpPoseSourceBank
    lda.b #$E1
    sta.b dpFieldGraphicsBank
    lda.w wObjectFacing,x
    sta.b dpFieldPose
    lda.w wObjectAnim,x
    sta.b dpFieldAnimation
    phx
    jsl.l QueueSpritePose
    jsl.l RunTransferFrame
    ldx.b dpQueue0100Cursor
    lda.b #$90
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.w #$3000
    sta.b $01,x
    lda.w #$BB25
    sta.b $03,x
    lda.w #$0800
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l RunTransferFrame
    jsr.w ReduceActorPlanes
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.w #$3000
    sta.b $01,x
    lda.w #$BB25
    sta.b $03,x
    lda.w #$0400
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l RunTransferFrame
    plx
    jsr.w LocateActorTextTiles
    ldx.w wCastObject
    stz.w wFieldObjects,x
    jsl.l UpdateFieldObjectsLong
    jsl.l HideFieldSpritesLong
    jsl.l RefreshSpriteShadowLong
    jsl.l RunTransferFrame
    lda.w wMainLayers
    ora.b #$04
    sta.l TM
    lda.b #$E4
    sta.w $BB25
    lda.b #$FC
    sta.w $BB28
    lda.b #$00
    sta.w $BB2B
    rep #$20
    lda.w #$BB35
    sta.w $BB26
    lda.w #$BBFD
    sta.w $BB29
    sep #$20
    jsr.w SeedFoldRows
    stz.w wCastInterval
    bra TickActorStretch
AnimateActorLayerEnd:
.ENDS

; Increase interval by eight from 10 onward. After 50
; restore field text and the normal display mask.
.BANK 63 SLOT 0
.ORG $3122
.SECTION "AdvanceActorStretch" FORCE
AdvanceActorStretch:
    lda.w wCastInterval
    clc
    adc.b #$07
    sta.w wCastInterval
TickActorStretch:
    inc.w wCastInterval
    jsr.w StretchActorLines
    jsl.l RunTransferFrame
    lda.w wCastInterval
    cmp.b #$10
    bcc TickActorStretch
    cmp.b #$50
    bcc AdvanceActorStretch
    jsl.l RunTransferFrame
    lda.w wMainLayers
    and.b #$13
    sta.l TM
    stz.w wBg3ScrollPending
    inc.b dpAlternateVramClear
    jsl.l ClearFieldTextLong
    jsl.l RestoreFieldTextLong
    stz.b dpAlternateVramClear
    jsl.l RunTransferFrame
    lda.w wMainLayers
    sta.l TM
    rtl
AdvanceActorStretchEnd:
.ENDS

; Save the actor offset and vertical position and project
; pieces onto the 2800 map. Set priority bit 2000.
.BANK 63 SLOT 0
.ORG $3168
.SECTION "LocateActorTextTiles" FORCE
LocateActorTextTiles:
    rep #$20
    lda.w #$0000
    sta.b dpCastOffset
    lda.w wObjectX,x
    sec
    sbc.w wWindowAnchorX
    clc
    adc.w wScrollPositions
    lsr a
    lsr a
    lsr a
    sep #$20
    inc a
    inc a
    and.b #$3F
    sta.b dpCastColumn
    rep #$20
    lda.w wObjectFrameList,x
    sta.b dpFieldPieces
    stx.w wCastObject
    lda.w wObjectY,x
    sta.w wCastY
    sec
    sbc.w wWindowAnchorY
    clc
    adc.w wScrollPrimaryY
    lsr a
    lsr a
    lsr a
    sep #$20
    inc a
    inc a
    inc a
    and.b #$1F
    sta.b dpCastRow
    sep #$20
    lda.b #$E1
    sta.b dpFieldPieceBank
    lda [dpFieldPieces]
    sta.b dpFieldPieceCount
    rep #$20
    inc.b dpFieldPieces
    sep #$20
    ldx.b dpQueue1900Cursor
    lda.b dpCastScreen
    sta.b dpCastInitial
LocateActorTextTilesLoop57:
    lda.b dpCastInitial
    sta.b dpCastScreen
    rep #$20
    lda [dpFieldPieces]
    lsr a
    lsr a
    lsr a
    sep #$20
    clc
    adc.b dpCastColumn
    and.b #$3F
    sta.b dpFieldPieceX
    rep #$20
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    lda [dpFieldPieces]
    lsr a
    lsr a
    lsr a
    sep #$20
    clc
    adc.b dpCastRow
    and.b #$1F
    sta.b dpFieldPieceY
    rep #$20
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    lda [dpFieldPieces]
    sta.b dpFieldAttribute
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    bit.w #$0100
    bne ExpandActorTextQuad
    and.w #$C0FF
    ora.w #$2000
    clc
    adc.w #$0000
    sta.b dpFieldAttribute
    sep #$20
    lda.b dpFieldPieceX
    and.b #$3F
    sta.b dpCastTileX
    bit.b #$20
    beq LocateActorTextTilesAtB4
    and.b #$1F
    sta.b dpCastTileX
    lda.b dpCastScreen
    eor.b #$04
    sta.b dpCastScreen
LocateActorTextTilesAtB4:
    lda.b dpFieldPieceY
    and.b #$1F
    sta.b dpCastTileY
    lda.b dpCastTileY
    sta.l WRMPYA
    lda.b #$20
    sta.l WRMPYB
    rep #$20
    lda.b dpCastTileX
    and.w #$00FF
    clc
    adc.l RDMPYL
    clc
    adc.b dpCastOffset
    clc
    adc.w #$2800
    sta.b $00,x
    lda.b dpFieldAttribute
    sta.b $02,x
    inx
    inx
    inx
    inx
    sep #$20
    jmp.w AdvanceActorTextPiece
LocateActorTextTilesEnd:
.ENDS

; Expand four by four in source order at high priority.
.BANK 63 SLOT 0
.ORG $3250
.SECTION "ExpandActorTextQuad" FORCE
ExpandActorTextQuad:
    bit.w #$4000
    beq ExpandActorTextQuadAt08
    jmp.w MirrorActorTextQuad
ExpandActorTextQuadAt08:
    lda.b dpFieldAttribute
    and.w #$00FF
    ora.w #$2000
    clc
    adc.w #$0000
    sta.b dpFieldAttribute
    sep #$20
    stz.b dpCastY
ExpandActorTextQuadLoop1A:
    stz.b dpCastX
ExpandActorTextQuadLoop1C:
    lda.b dpFieldPieceX
    clc
    adc.b dpCastX
    and.b #$3F
    sta.b dpCastTileX
    bit.b #$20
    beq ExpandActorTextQuadAt33
    and.b #$1F
    sta.b dpCastTileX
    lda.b dpCastScreen
    eor.b #$04
    sta.b dpCastScreen
ExpandActorTextQuadAt33:
    lda.b dpFieldPieceY
    clc
    adc.b dpCastY
    and.b #$1F
    sta.b dpCastTileY
    lda.b dpCastTileY
    sta.l WRMPYA
    lda.b #$20
    sta.l WRMPYB
    rep #$20
    lda.b dpCastTileX
    and.w #$00FF
    clc
    adc.l RDMPYL
    clc
    adc.b dpCastOffset
    clc
    adc.w #$2800
    sta.b $00,x
    lda.b dpFieldAttribute
    sta.b $02,x
    inx
    inx
    inx
    inx
    inc.b dpFieldAttribute
    sep #$20
    lda.b dpCastInitial
    sta.b dpCastScreen
    lda.b dpCastX
    inc a
    sta.b dpCastX
    cmp.b #$04
    bne ExpandActorTextQuadLoop1C
    rep #$20
    lda.b dpFieldAttribute
    clc
    adc.w #$000C
    sta.b dpFieldAttribute
    sep #$20
    lda.b dpCastY
    inc a
    sta.b dpCastY
    cmp.b #$04
    bne ExpandActorTextQuadLoop1A
    jmp.w AdvanceActorTextPiece
ExpandActorTextQuadEnd:
.ENDS

; Horizontal mirror using offsets +3 through +0.
.BANK 63 SLOT 0
.ORG $32DE
.SECTION "MirrorActorTextQuad" FORCE
MirrorActorTextQuad:
    lda.b dpFieldAttribute
    and.w #$00FF
    clc
    adc.w #$0003
    ora.w #$2000
    clc
    adc.w #$4000
    sta.b dpFieldAttribute
    sep #$20
    stz.b dpCastY
MirrorActorTextQuadLoop16:
    stz.b dpCastX
MirrorActorTextQuadLoop18:
    lda.b dpFieldPieceX
    clc
    adc.b dpCastX
    and.b #$3F
    sta.b dpCastTileX
    bit.b #$20
    beq MirrorActorTextQuadAt2F
    and.b #$1F
    sta.b dpCastTileX
    lda.b dpCastScreen
    eor.b #$04
    sta.b dpCastScreen
MirrorActorTextQuadAt2F:
    lda.b dpFieldPieceY
    clc
    adc.b dpCastY
    and.b #$1F
    sta.b dpCastTileY
    lda.b dpCastTileY
    sta.l WRMPYA
    lda.b #$20
    sta.l WRMPYB
    rep #$20
    lda.b dpCastTileX
    and.w #$00FF
    clc
    adc.l RDMPYL
    clc
    adc.b dpCastOffset
    clc
    adc.w #$2800
    sta.b $00,x
    lda.b dpFieldAttribute
    sta.b $02,x
    inx
    inx
    inx
    inx
    dec.b dpFieldAttribute
    sep #$20
    lda.b dpCastInitial
    sta.b dpCastScreen
    lda.b dpCastX
    inc a
    sta.b dpCastX
    cmp.b #$04
    bne MirrorActorTextQuadLoop18
    rep #$20
    lda.b dpFieldAttribute
    clc
    adc.w #$0014
    sta.b dpFieldAttribute
    sep #$20
    lda.b dpCastY
    inc a
    sta.b dpCastY
    cmp.b #$04
    bne MirrorActorTextQuadLoop16
MirrorActorTextQuadEnd:
.ENDS

; Terminate the queue or read the next six-byte piece.
.BANK 63 SLOT 0
.ORG $3365
.SECTION "AdvanceActorTextPiece" FORCE
AdvanceActorTextPiece:
    dec.b dpFieldPieceCount
    beq AdvanceActorTextPieceAt07
    jmp.w LocateActorTextTilesLoop57
AdvanceActorTextPieceAt07:
    rep #$20
    lda.w #$0000
    sta.b $00,x
    sep #$20
    stx.b dpQueue1900Cursor
    rts
AdvanceActorTextPieceEnd:
.ENDS

; Fill upward from the actor Y position. Raise the scroll
; word once per interval plus one scanlines and enable
; indirect mode 2 on channel 0 at BG3VOFS.
.BANK 63 SLOT 0
.ORG $3378
.SECTION "StretchActorLines" FORCE
StretchActorLines:
    ldy.w wCastObject
    rep #$20
    lda.w wCastY
    sec
    sbc.w wWindowAnchorY
    clc
    adc.w #$0010
    and.w #$00FF
    asl a
    tax
    lda.w wScrollPrimaryY,y
    clc
    adc.w #$000C
    sta.b $8D
    sep #$20
    lda.w wCastInterval
    inc a
    sta.b $8F
StretchActorLinesLoop26:
    rep #$20
    lda.b $8D
    sta.w wCastLines,x
    sep #$20
    dex
    dex
    dec.b $8F
    beq StretchActorLinesAt3D
    rep #$20
    inc.b $8D
    sep #$20
    bra StretchActorLinesAt43
StretchActorLinesAt3D:
    lda.w wCastInterval
    inc a
    sta.b $8F
StretchActorLinesAt43:
    cpx.w #$FFFE
    bne StretchActorLinesLoop26
    sep #$20
    lda.b #$01
    trb.b dpPendingHdma
    lda.b #$42
    sta.l DMAP0
    lda.b #$12
    sta.l BBAD0
    rep #$20
    lda.w #$BB25
    sta.l A1TL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    sta.l DASB0
    lda.b #$01
    tsb.b dpPendingHdma
    rts
StretchActorLinesEnd:
.ENDS

; For 64 tiles OR each pair of bitplanes into one byte,
; reducing 32 bytes per tile to 16.
.BANK 63 SLOT 0
.ORG $33EC
.SECTION "ReduceActorPlanes" FORCE
ReduceActorPlanes:
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$40
    sta.b $8E
ReduceActorPlanesLoop0A:
    lda.b #$08
    sta.b $8D
ReduceActorPlanesLoop0E:
    lda.w $BB25,x
    ora.w $BB26,x
    sta.w $BB25,y
    lda.w wCastLines,x
    ora.w $BB36,x
    sta.w $BB26,y
    iny
    iny
    inx
    inx
    dec.b $8D
    bne ReduceActorPlanesLoop0E
    rep #$20
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    dec.b $8E
    bne ReduceActorPlanesLoop0A
    rts
ReduceActorPlanesEnd:
.ENDS
