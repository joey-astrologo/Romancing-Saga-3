; Multiply actor ID by 64. Reuse the previous frame unless
; the slot is missing or dirty. Reserve special patterns at slot 0E.
.BANK 0 SLOT 0
.ORG $7294
.SECTION "ComposeFieldSprite" FORCE
ComposeFieldSprite:
    sta.b dpFieldTileSlot
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tax
    sep #$20
    lda.w wObjectSprite,x
    cmp.b #$FF
    beq ComposeFieldSpriteAt1B
    lda.w wObjectAttr,x
    bit.b #$80
    beq ComposeFieldSpriteAt22
ComposeFieldSpriteAt1B:
    lda.w wFieldTileCount
    cmp.b #$20
    bcc ComposeFieldSpriteAt25
ComposeFieldSpriteAt22:
    jmp.w ProjectFieldSprite
ComposeFieldSpriteAt25:
    lda.w wObjectSprite,x
    cmp.b #$FF
    bne ClaimFieldSpriteSlotAt0C
    rep #$20
    lda.w wObjectGraphics,x
    cmp.l $E10068
    beq ComposeFieldSpriteAt3D
    cmp.l $E1006C
    bne ComposeFieldSpriteAt46
ComposeFieldSpriteAt3D:
    sep #$20
    lda.b #$0E
    sta.w wObjectSprite,x
    bra ClaimFieldSpriteSlotAt0C
ComposeFieldSpriteAt46:
    sep #$20
    ldy.w #$0000
ComposeFieldSpriteLoop4B:
    lda.w wSpriteSlots,y
    cmp.b #$FF
    beq ClaimFieldSpriteSlot
    iny
    cpy.w #$0010
    bne ComposeFieldSpriteLoop4B
    jmp.w ProjectFieldSprite
ComposeFieldSpriteEnd:
.ENDS

; Mark the first free slot and compute the destination tile.
; Slot offsets are words from FF:65A3.
.BANK 0 SLOT 0
.ORG $72EF
.SECTION "ClaimFieldSpriteSlot" FORCE
ClaimFieldSpriteSlot:
    lda.b dpFieldTileSlot
    sta.w wSpriteSlots,y
    inc.w wSpriteSlotCount
    tya
    sta.w wObjectSprite,x
ClaimFieldSpriteSlotAt0C:
    rep #$20
    and.w #$00FF
    asl a
    phx
    tax
    lda.l SpriteSlotOffsets,x
    plx
    pha
    clc
    adc.w #$6000
    sta.b dpFieldTileSlot
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w wObjectTileBase,x
    lda.w wObjectGraphics,x
    sta.b dpFieldGraphics
    lda.w wObjectPattern,x
    sta.b dpFieldOtherAttribute
    sep #$20
    lda.w wObjectPatternBank,x
    sta.b dpPoseSourceBank
    lda.b #$E1
    sta.b dpFieldGraphicsBank
    lda.w wObjectFacing,x
    sta.b dpFieldPose
    lda.w wObjectAnim,x
    sta.b dpFieldAnimation
    lda.w wObjectTask,x
    cmp.b #$3F
    bne AdjustFieldPose
    lda.b #$0B
    sta.b dpFieldPose
ClaimFieldSpriteSlotEnd:
.ENDS

; Special E1 directories, running, and task 3D can override
; the pose and pattern. Load the frame list through FF:2AEC.
.BANK 0 SLOT 0
.ORG $7341
.SECTION "AdjustFieldPose" FORCE
AdjustFieldPose:
    lda.w wObjectAttr,x
    and.b #$40
    beq AdjustFieldPoseAt2F
    rep #$20
    lda.w wObjectGraphics,x
    cmp.l romFieldLayouts
    bne AdjustFieldPoseAt2F
    sep #$20
    lda.w wObjectKind,x
    cmp.b #$02
    bne AdjustFieldPoseAt26
    lda.b dpFieldPose
    and.b #$01
    clc
    adc.b #$09
    sta.b dpFieldPose
    bra AdjustFieldPoseAt2F
AdjustFieldPoseAt26:
    lda.b dpFieldPose
    and.b #$01
    clc
    adc.b #$07
    sta.b dpFieldPose
AdjustFieldPoseAt2F:
    rep #$20
    lda.w wObjectGraphics,x
    cmp.l $E10014
    bne AdjustFieldPoseAt53
    sep #$20
    lda.w wSpecialActorPose
    bne AdjustFieldPoseAt46
    lda.w wReservedSpriteMode
    bne AdjustFieldPoseAt53
AdjustFieldPoseAt46:
    lda.b dpFieldPose
    cmp.b #$04
    beq AdjustFieldPoseAt53
    and.b #$01
    clc
    adc.b #$05
    sta.b dpFieldPose
AdjustFieldPoseAt53:
    sep #$20
    lda.w wObjectTask,x
    cmp.b #$3D
    beq AdjustFieldPoseAt84
    cpx.w #$0000
    beq AdjustFieldPoseAt80
    lda.b dpRunActive
    beq AdjustFieldPoseAt95
    lda.w wObjectAttr,x
    and.b #$30
    beq AdjustFieldPoseAt95
    rep #$20
    lda.w #$C2AB
    sta.b dpFieldOtherAttribute
    lda.w #$51DF
    sta.b dpFieldGraphics
    sep #$20
    lda.b #$FF
    sta.b dpPoseSourceBank
    bra AdjustFieldPoseAt95
AdjustFieldPoseAt80:
    lda.b dpRunActive
    beq AdjustFieldPoseAt95
AdjustFieldPoseAt84:
    lda.b dpFieldPose
    cmp.b #$02
    beq AdjustFieldPoseAt8E
    cmp.b #$03
    bne AdjustFieldPoseAt95
AdjustFieldPoseAt8E:
    clc
    adc.b #$03
    sta.b dpFieldPose
    sep #$20
AdjustFieldPoseAt95:
    phx
    jsl.l QueueSpritePose
    plx
    rep #$20
    lda.b dpPosePieces
    sta.w wObjectFrameList,x
    sep #$20
    lda.b dpFieldAttribute
    sta.w wObjectFrames,x
    lda.w wObjectAttr,x
    and.b #$7F
    sta.w wObjectAttr,x
AdjustFieldPoseEnd:
.ENDS

; Apply camera and layer offsets and wrap within map bounds.
; The edge-enabled path accepts the negative 32-pixel margin.
.BANK 0 SLOT 0
.ORG $73F2
.SECTION "ProjectFieldSprite" FORCE
ProjectFieldSprite:
    lda.w wWrapEdges
    beq ProjectBandSprite
    rep #$20
    lda.w wObjectX,x
    clc
    adc.w #$0020
    cmp.w wWindowAnchorX
    bcs ProjectFieldSpriteAt17
    clc
    adc.w wMapWidthPx
ProjectFieldSpriteAt17:
    sec
    sbc.w #$0020
    sec
    sbc.w wWindowAnchorX
    sec
    sbc.w wObjectScreenX
    sta.b dpFieldScreenX
    bmi ProjectFieldSpriteAt31
    sec
    sbc.w wMapWidthPx
    bcc ProjectFieldSpriteAt3C
    sta.b dpFieldScreenX
    bra ProjectFieldSpriteAt3C
ProjectFieldSpriteAt31:
    cmp.w #$FFE0
    bcs ProjectFieldSpriteAt3C
    clc
    adc.w wMapWidthPx
    sta.b dpFieldScreenX
ProjectFieldSpriteAt3C:
    lda.w wObjectY,x
    cmp.w wWindowAnchorY
    bcs ProjectFieldSpriteAt48
    clc
    adc.w wMapHeightPx
ProjectFieldSpriteAt48:
    sec
    sbc.w wWindowAnchorY
    sec
    sbc.w wObjectScreenY
    sta.b dpFieldScreenY
    bmi ProjectFieldSpriteAt5E
    sec
    sbc.w wMapHeightPx
    bcc SelectFieldSpritePieces
    sta.b dpFieldScreenY
    bra SelectFieldSpritePieces
ProjectFieldSpriteAt5E:
    cmp.w #$FFE0
    bcs SelectFieldSpritePieces
    clc
    adc.w wMapHeightPx
    bcs SelectFieldSpritePieces
    sta.b dpFieldScreenY
    bra SelectFieldSpritePieces
ProjectFieldSpriteEnd:
.ENDS

; Apply the band offset before projecting the actor and
; account for the vertical layer split.
.BANK 0 SLOT 0
.ORG $745F
.SECTION "ProjectBandSprite" FORCE
ProjectBandSprite:
    sep #$20
    jsr.w SelectSpriteBandOffset
    rep #$20
    lda.w wObjectX,x
    sec
    sbc.w wWindowAnchorX
    sec
    sbc.w wObjectScreenX
    sta.b dpFieldScreenX
    bmi ProjectBandSpriteAt20
    sec
    sbc.w wMapWidthPx
    bcc ProjectBandSpriteAt28
    sta.b dpFieldScreenX
    bra ProjectBandSpriteAt28
ProjectBandSpriteAt20:
    clc
    adc.w wMapWidthPx
    bcs ProjectBandSpriteAt28
    sta.b dpFieldScreenX
ProjectBandSpriteAt28:
    lda.w wObjectY,x
    cmp.w #$0138
    bcs ProjectBandSpriteAt44
    lda.w wMapScrollMode
    and.w #$0060
    beq ProjectBandSpriteAt41
    lda.w wObjectY,x
    sec
    sbc.w wWindowAnchorY
    bra ProjectBandSpriteAt4C
ProjectBandSpriteAt41:
    lda.w wObjectY,x
ProjectBandSpriteAt44:
    sec
    sbc.w wWindowAnchorY
    sec
    sbc.w wObjectScreenY
ProjectBandSpriteAt4C:
    sta.b dpFieldScreenY
    bmi ProjectBandSpriteAt5A
    sec
    sbc.w wMapHeightPx
    bcc SelectFieldSpritePieces
    sta.b dpFieldScreenY
    bra SelectFieldSpritePieces
ProjectBandSpriteAt5A:
    clc
    adc.w wMapHeightPx
    bcs SelectFieldSpritePieces
    sta.b dpFieldScreenY
ProjectBandSpriteEnd:
.ENDS

; Read the E1 list and both attribute words. Floor bits
; 04 and 08 can shift priority. Bit 40 of speeds selects inversion.
.BANK 0 SLOT 0
.ORG $74C1
.SECTION "SelectFieldSpritePieces" FORCE
SelectFieldSpritePieces:
    sep #$20
    jsl.l DrawActorMarker
    rep #$20
    lda.w wObjectFrameList,x
    sta.b dpFieldPieces
    lda.w wObjectTileBase,x
    sta.b dpFieldBaseTile
    lda.w wObjectOamFlags,x
    sta.b dpFieldAttribute
    sta.b dpFieldOtherAttribute
    sep #$20
    lda.w wObjectFloorFlags,x
    and.b #$0C
    beq SelectFieldSpritePiecesAt50
    bit.b #$08
    bne SelectFieldSpritePiecesAt3D
    lda.b $A6
    and.b #$CF
    sta.b $9B
    lda.b $A6
    sec
    sbc.b #$10
    and.b #$30
    cmp.b #$30
    beq SelectFieldSpritePiecesAt50
    ora.b $9B
    sta.b $A6
    bra SelectFieldSpritePiecesAt50
SelectFieldSpritePiecesAt3D:
    lda.b $9A
    and.b #$CF
    sta.b $9B
    lda.b $9A
    clc
    adc.b #$10
    and.b #$30
    beq SelectFieldSpritePiecesAt50
    ora.b $9B
    sta.b $9A
SelectFieldSpritePiecesAt50:
    lda.b #$E1
    sta.b dpFieldPieceBank
    lda [dpFieldPieces]
    sta.b dpFieldPieceCount
    rep #$20
    inc.b dpFieldPieces
    sep #$20
    lda.w wObjectSpeeds,x
    bit.b #$40
    beq DrawFieldSpritePieces
    lda.b $9A
    and.b #$CF
    sta.b $9A
    sta.b $A6
    jmp.w DrawInvertedSpritePieces
SelectFieldSpritePiecesEnd:
.ENDS

; Cull each six-byte piece against the viewport. Mix the
; base tile, flip and priority, then pack X high and size bits
; four objects to a byte.
.BANK 0 SLOT 0
.ORG $7531
.SECTION "DrawFieldSpritePieces" FORCE
DrawFieldSpritePieces:
    rep #$20
    lda.b dpFieldScreenX
    clc
    adc [dpFieldPieces]
    cmp.w #$0100
    bcc DrawFieldSpritePiecesAt1E
    cmp.w #$FFE1
    bcs DrawFieldSpritePiecesAt1E
    lda.b dpFieldPieces
    clc
    adc.w #$0006
    sta.b dpFieldPieces
    sep #$20
    jmp.w DrawFieldSpritePiecesAtB0
DrawFieldSpritePiecesAt1E:
    sep #$20
    sta.b dpFieldPieceX
    xba
    and.b dpFieldPairMask
    sta.b dpFieldXHigh
    rep #$20
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    lda.b dpFieldScreenY
    clc
    adc [dpFieldPieces]
    dec a
    cmp.w #$00E0
    bcc DrawFieldSpritePiecesAt48
    cmp.w #$FFE0
    bcs DrawFieldSpritePiecesAt48
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    jmp.w DrawFieldSpritePiecesAtB0
DrawFieldSpritePiecesAt48:
    sep #$20
    sta.b dpFieldPieceY
    rep #$20
    lda.b dpFieldPieceX
    sta (dpOamCursor)
    inc.b dpOamCursor
    inc.b dpOamCursor
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    lda [dpFieldPieces]
    bit.w #$0200
    bne DrawFieldSpritePiecesAt6D
    and.w #$C0FF
    clc
    adc.b dpFieldBaseTile
    ora.b dpFieldAttribute
    sta (dpOamCursor)
    bra DrawFieldSpritePiecesAt77
DrawFieldSpritePiecesAt6D:
    and.w #$C0FF
    clc
    adc.b dpFieldBaseTile
    ora.b dpFieldOtherAttribute
    sta (dpOamCursor)
DrawFieldSpritePiecesAt77:
    inc.b dpOamCursor
    inc.b dpOamCursor
    inc.b dpFieldPieces
    sep #$20
    lda [dpFieldPieces]
    and.b #$01
    bne DrawFieldSpritePiecesAt89
    lda.b #$00
    bra DrawFieldSpritePiecesAt8C
DrawFieldSpritePiecesAt89:
    lda.b dpFieldPairMask
    asl a
DrawFieldSpritePiecesAt8C:
    ora.b dpFieldXHigh
    ora (dpOamHighCursor)
    sta (dpOamHighCursor)
    rep #$20
    inc.b dpFieldPieces
    sep #$20
    asl.b $BC
    asl.b $BC
    asl.b dpFieldPairMask
    asl.b dpFieldPairMask
    bcc DrawFieldSpritePiecesAtB2
    rep #$20
    inc.b dpOamHighCursor
    sep #$20
    lda.b #$01
    sta.b dpFieldPairMask
    lda.b #$FC
    sta.b $BC
DrawFieldSpritePiecesAtB0:
    sep #$20
DrawFieldSpritePiecesAtB2:
    dec.b dpFieldPieceCount
    beq DrawFieldSpritePiecesAtB9
    jmp.w DrawFieldSpritePieces
DrawFieldSpritePiecesAtB9:
    rts
DrawFieldSpritePiecesEnd:
.ENDS

; Reverse Y displacement and toggle vertical flip. Apply
; an extra 24-pixel correction to the larger objects.
.BANK 0 SLOT 0
.ORG $75EB
.SECTION "DrawInvertedSpritePieces" FORCE
DrawInvertedSpritePieces:
    rep #$20
    lda.b dpFieldScreenX
    clc
    adc [dpFieldPieces]
    cmp.w #$0100
    bcc DrawInvertedSpritePiecesAt1E
    cmp.w #$FFE1
    bcs DrawInvertedSpritePiecesAt1E
    lda.b dpFieldPieces
    clc
    adc.w #$0006
    sta.b dpFieldPieces
    sep #$20
    jmp.w DrawInvertedSpritePiecesAtD8
DrawInvertedSpritePiecesAt1E:
    sep #$20
    sta.b dpFieldPieceX
    xba
    and.b dpFieldPairMask
    sta.b dpFieldXHigh
    rep #$20
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    sep #$20
    phy
    ldy.w #$0003
    lda [dpFieldPieces],y
    bit.b #$01
    beq DrawInvertedSpritePiecesAt48
    ply
    rep #$20
    lda [dpFieldPieces]
    eor.w #$FFFF
    inc a
    sec
    sbc.w #$0018
    bra DrawInvertedSpritePiecesAt51
DrawInvertedSpritePiecesAt48:
    ply
    rep #$20
    lda [dpFieldPieces]
    eor.w #$FFFF
    inc a
DrawInvertedSpritePiecesAt51:
    clc
    adc.b dpFieldScreenY
    inc a
    cmp.w #$00E0
    bcc DrawInvertedSpritePiecesAt6A
    cmp.w #$FFE0
    bcs DrawInvertedSpritePiecesAt6A
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    jmp.w DrawInvertedSpritePiecesAtD8
DrawInvertedSpritePiecesAt6A:
    sep #$20
    sta.b dpFieldPieceY
    rep #$20
    lda.b dpFieldPieceX
    sta (dpOamCursor)
    inc.b dpOamCursor
    inc.b dpOamCursor
    inc.b dpFieldPieces
    inc.b dpFieldPieces
    lda [dpFieldPieces]
    bit.w #$0200
    bne DrawInvertedSpritePiecesAt92
    and.w #$C0FF
    clc
    adc.b dpFieldBaseTile
    ora.b dpFieldAttribute
    eor.w #$8000
    sta (dpOamCursor)
    bra DrawInvertedSpritePiecesAt9F
DrawInvertedSpritePiecesAt92:
    and.w #$C0FF
    clc
    adc.b dpFieldBaseTile
    ora.b dpFieldOtherAttribute
    eor.w #$8000
    sta (dpOamCursor)
DrawInvertedSpritePiecesAt9F:
    inc.b dpOamCursor
    inc.b dpOamCursor
    inc.b dpFieldPieces
    sep #$20
    lda [dpFieldPieces]
    and.b #$01
    bne DrawInvertedSpritePiecesAtB1
    lda.b #$00
    bra DrawInvertedSpritePiecesAtB4
DrawInvertedSpritePiecesAtB1:
    lda.b dpFieldPairMask
    asl a
DrawInvertedSpritePiecesAtB4:
    ora.b dpFieldXHigh
    ora (dpOamHighCursor)
    sta (dpOamHighCursor)
    rep #$20
    inc.b dpFieldPieces
    sep #$20
    asl.b $BC
    asl.b $BC
    asl.b dpFieldPairMask
    asl.b dpFieldPairMask
    bcc DrawInvertedSpritePiecesAtDA
    rep #$20
    inc.b dpOamHighCursor
    sep #$20
    lda.b #$01
    sta.b dpFieldPairMask
    lda.b #$FC
    sta.b $BC
DrawInvertedSpritePiecesAtD8:
    sep #$20
DrawInvertedSpritePiecesAtDA:
    dec.b dpFieldPieceCount
    beq DrawInvertedSpritePiecesAtE1
    jmp.w DrawInvertedSpritePieces
DrawInvertedSpritePiecesAtE1:
    rts
DrawInvertedSpritePiecesEnd:
.ENDS

; Mode 0B uses height thresholds and D09E to select a
; horizontal displacement through the band counters and FF:6F26.
.BANK 0 SLOT 0
.ORG $76CD
.SECTION "SelectSpriteBandOffset" FORCE
SelectSpriteBandOffset:
    lda.w $D77B
    cmp.b #$0B
    bne SelectSpriteBandOffsetAt60
    rep #$20
    lda.w $D09E
    and.w #$00FF
    beq SelectSpriteBandOffsetAt32
    dec a
    beq SelectSpriteBandOffsetAt23
    lda.w wObjectY,x
    cmp.w #$0128
    bcc SelectSpriteBandOffsetAt44
    cmp.w #$0178
    bcc SelectSpriteBandOffsetAt4E
    bra SelectSpriteBandOffsetAt3F
SelectSpriteBandOffsetAt23:
    lda.w wObjectY,x
    cmp.w #$00C0
    bcc SelectSpriteBandOffsetAt44
    cmp.w #$0168
    bcc SelectSpriteBandOffsetAt49
    bra SelectSpriteBandOffsetAt3F
SelectSpriteBandOffsetAt32:
    lda.w wObjectY,x
    cmp.w #$00E0
    bcc SelectSpriteBandOffsetAt44
    cmp.w #$0168
    bcc SelectSpriteBandOffsetAt49
SelectSpriteBandOffsetAt3F:
    lda.w $C860
    bra SelectSpriteBandOffsetAt53
SelectSpriteBandOffsetAt44:
    lda.w $C858
    bra SelectSpriteBandOffsetAt53
SelectSpriteBandOffsetAt49:
    lda.w $C85C
    bra SelectSpriteBandOffsetAt53
SelectSpriteBandOffsetAt4E:
    lda.w $C85E
    bra SelectSpriteBandOffsetAt53
SelectSpriteBandOffsetAt53:
    and.w #$00FF
    phx
    tax
    lda.l $FF6F26,x
    sta.w wObjectScreenX
    plx
SelectSpriteBandOffsetAt60:
    sep #$20
    rts
SelectSpriteBandOffsetEnd:
.ENDS
