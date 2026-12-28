; B4. Clear both low mode bits.
.BANK 1 SLOT 0
.ORG $478B
.SECTION "FxClearEffectLayer" FORCE
FxClearEffectLayer:
    lda.b #$03
    trb.w wC1EffectMode
    rts
FxClearEffectLayerEnd:
.ENDS

; B5. Set the low pair to one.
.BANK 1 SLOT 0
.ORG $4791
.SECTION "FxUseEffectLayerOne" FORCE
FxUseEffectLayerOne:
    lda.w wC1EffectMode
    and.b #$FC
    ora.b #$01
    sta.w wC1EffectMode
    rts
FxUseEffectLayerOneEnd:
.ENDS

; B6. Set the low pair to two.
.BANK 1 SLOT 0
.ORG $479C
.SECTION "FxUseEffectLayerTwo" FORCE
FxUseEffectLayerTwo:
    lda.w wC1EffectMode
    and.b #$FC
    ora.b #$02
    sta.w wC1EffectMode
    rts
FxUseEffectLayerTwoEnd:
.ENDS

; C9. Disable channel 5 or fill a 256-byte source for two F4 runs targeting COLDATA.
.BANK 1 SLOT 0
.ORG $47A7
.SECTION "FxSetLineColorHdma" FORCE
FxSetLineColorHdma:
    lda.b #$E0
    sta.w $1010
    lda.w wC1Param2
    dec a
    beq FxSetLineColorHdmaAt11
    lda.b #$20
    trb.w wC1HdmaMask
    rts
FxSetLineColorHdmaAt11:
    lda.w wC1Param1
    ldx.w #$0000
FxSetLineColorHdmaLoop17:
    sta.w wC1LineColor,x
    inx
    cpx.w #$0100
    bne FxSetLineColorHdmaLoop17
    lda.b #$F4
    sta.w $0C9A
    sta.w $0C9D
    ldx.w #$AB12
    stx.w $0C9B
    ldx.w #$AB86
    stx.w $0C9E
    stz.w $0CA0
    lda.b #$40
    sta.l DMAP5
    lda.b #$32
    sta.l BBAD5
    lda.b #$7E
    sta.l A1B5
    sta.l DASB5
    rep #$20
    lda.w #$0C9A
    sta.l A1TL5
    sep #$20
    lda.b #$20
    tsb.w wC1HdmaMask
    rts
FxSetLineColorHdmaEnd:
.ENDS

; CA. Repeat each E6 sample by the count in the second header byte.
.BANK 1 SLOT 0
.ORG $4805
.SECTION "FxLoadLineTargets" FORCE
FxLoadLineTargets:
    phy
    ldy.w #$0000
    ldx.w wC1Param1
    rep #$20
    lda.l $E60000,x
    sta.w $0D64
    sep #$20
FxLoadLineTargetsLoop12:
    lda.w $0D65
FxLoadLineTargetsLoop15:
    pha
    lda.l $E60002,x
    sta.w wC1LineTarget,y
    iny
    pla
    dec a
    bne FxLoadLineTargetsLoop15
    inx
    dec.w $0D64
    bne FxLoadLineTargetsLoop12
    ply
    rts
FxLoadLineTargetsEnd:
.ENDS

; D5. Expand the same format into the active payload.
.BANK 1 SLOT 0
.ORG $482F
.SECTION "FxLoadLineColors" FORCE
FxLoadLineColors:
    phy
    ldy.w #$0000
    ldx.w wC1Param1
    rep #$20
    lda.l $E60000,x
    sta.w $0D64
    sep #$20
FxLoadLineColorsLoop12:
    lda.w $0D65
FxLoadLineColorsLoop15:
    pha
    lda.l $E60002,x
    sta.w wC1LineColor,y
    iny
    pla
    dec a
    bne FxLoadLineColorsLoop15
    inx
    dec.w $0D64
    bne FxLoadLineColorsLoop12
    ply
    rts
FxLoadLineColorsEnd:
.ENDS

; CB/CC. Move each of 256 active bytes toward its target by one.
.BANK 1 SLOT 0
.ORG $4859
.SECTION "FxApproachLineColors" FORCE
FxApproachLineColors:
    ldx.w #$0000
FxApproachLineColorsLoop03:
    lda.w wC1LineColor,x
    cmp.w wC1LineTarget,x
    beq FxApproachLineColorsAt15
    bcs FxApproachLineColorsAt12
    inc.w wC1LineColor,x
    bra FxApproachLineColorsAt15
FxApproachLineColorsAt12:
    dec.w wC1LineColor,x
FxApproachLineColorsAt15:
    inx
    cpx.w #$0100
    bne FxApproachLineColorsLoop03
    rts
FxApproachLineColorsEnd:
.ENDS

; CD. Save both first entries beyond the end, then shift both arrays left.
.BANK 1 SLOT 0
.ORG $4875
.SECTION "FxRotateLineColors" FORCE
FxRotateLineColors:
    lda.w wC1LineColor
    sta.w $AC12
    lda.w wC1LineTarget
    sta.w $AD1A
    ldx.w #$0000
FxRotateLineColorsLoop0F:
    lda.w $AB13,x
    sta.w wC1LineColor,x
    lda.w $AC1B,x
    sta.w wC1LineTarget,x
    inx
    cpx.w #$0100
    bne FxRotateLineColorsLoop0F
    rts
FxRotateLineColorsEnd:
.ENDS

; D2. Tail-enter the transform at AD0C.
.BANK 1 SLOT 0
.ORG $4897
.SECTION "FxStartLineTransform" FORCE
FxStartLineTransform:
    jmp.w BuildEffectMatrices
FxStartLineTransformEnd:
.ENDS

; D3. Add two signed bytes and a word to the transform accumulators.
.BANK 1 SLOT 0
.ORG $489A
.SECTION "FxOffsetLineTransform" FORCE
FxOffsetLineTransform:
    rep #$20
    lda.w wC1Param1
    and.w #$00FF
    bit.w #$0080
    beq FxOffsetLineTransformAt10
    ora.w #$FF00
FxOffsetLineTransformAt10:
    clc
    adc.w $0D62
    sta.w $0D62
    lda.w wC1Param2
    and.w #$00FF
    bit.w #$0080
    beq FxOffsetLineTransformAt25
    ora.w #$FF00
FxOffsetLineTransformAt25:
    clc
    adc.w $0D5C
    sta.w $0D5C
    lda.w wC1Param3
    clc
    adc.w $0D60
    sta.w $0D60
    sep #$20
    rts
FxOffsetLineTransformEnd:
.ENDS

; 5A. Pass the first parameter to C646.
.BANK 1 SLOT 0
.ORG $48D3
.SECTION "FxSetLayerParameter" FORCE
FxSetLayerParameter:
    lda.w wC1Param1
    jmp.w SetBattlePriorities
FxSetLayerParameterEnd:
.ENDS

; 5B. Bit 0 selects target instead of actor. Merge the remaining bits into priority.
.BANK 1 SLOT 0
.ORG $48D9
.SECTION "FxSetActorPriority" FORCE
FxSetActorPriority:
    tyx
    lda.w wC1Param1
    bit.b #$01
    beq FxSetActorPriorityAt09
    inx
FxSetActorPriorityAt09:
    and.b #$FE
    sta.w wC1Param1
    lda.w wC1TrackActor,x
    bit.b #$80
    bne FxSetActorPriorityAt27
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1PartyAttrs,x
    and.b #$CF
    ora.w wC1Param1
    sta.w wC1PartyAttrs,x
    rts
FxSetActorPriorityAt27:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyAttrs,x
    and.b #$CF
    ora.w wC1Param1
    sta.w wC1EnemyAttrs,x
    rts
FxSetActorPriorityEnd:
.ENDS

; 96. Replace PC with a word. The descriptor length is zero.
.BANK 1 SLOT 0
.ORG $4912
.SECTION "FxJump" FORCE
FxJump:
    rep #$20
    lda.w wC1Param1
    sta.w wC1TrackPc,y
    sep #$20
    rts
FxJumpEnd:
.ENDS

; 50. Build two sets of three pages from selector+40 and send to VRAM 4000 and 4600.
.BANK 1 SLOT 0
.ORG $491D
.SECTION "FxUploadSixPages" FORCE
FxUploadSixPages:
    rep #$20
    lda.w #$9600
    sta.w wC1DmaSource
    lda.w #$4000
    sta.w wC1DmaVram
    lda.w #$0C00
    sta.w wC1DmaBytes
    stz.w $0D64
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    lda.w wC1Param1
    clc
    adc.b #$40
    sta.w $0D66
    jsr.w ExpandThreePlanePage
    jsr.w ExpandThreePlanePage
    jsr.w ExpandThreePlanePage
    jsr.w TransferBattleFrame
    rep #$20
    lda.w #$4600
    sta.w wC1DmaVram
    stz.w $0D64
    sep #$20
    jsr.w ExpandThreePlanePage
    jsr.w ExpandThreePlanePage
    jsr.w ExpandThreePlanePage
    jmp.w TransferBattleFrame
FxUploadSixPagesEnd:
.ENDS

; 58. Bias the source by C0 before the upper-page transfer.
.BANK 1 SLOT 0
.ORG $4969
.SECTION "FxUploadUpperC0" FORCE
FxUploadUpperC0:
    lda.w wC1Param2
    clc
    adc.b #$C0
    bra FxUploadUpper40At06
FxUploadUpperC0End:
.ENDS

; 51. Bias by 40. Destination is VRAM 4000 plus page times 0200.
.BANK 1 SLOT 0
.ORG $4971
.SECTION "FxUploadUpper40" FORCE
FxUploadUpper40:
    lda.w wC1Param2
    clc
    adc.b #$40
FxUploadUpper40At06:
    sta.w $0D66
    lda.w wC1Param1
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$4000
    sta.w wC1DmaVram
    lda.w #$9600
    sta.w wC1DmaSource
    lda.w #$0400
    sta.w wC1DmaBytes
    stz.w $0D64
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    jsr.w ExpandThreePlanePage
    jmp.w TransferBattleFrame
FxUploadUpper40End:
.ENDS

; 57. Bias by 40 for the lower page range.
.BANK 1 SLOT 0
.ORG $49AE
.SECTION "FxUploadLower40" FORCE
FxUploadLower40:
    lda.w wC1Param2
    clc
    adc.b #$40
    bra FxUploadLowerC0At06
FxUploadLower40End:
.ENDS

; 52. Bias by C0. Destination is VRAM 0200 plus page times 0200.
.BANK 1 SLOT 0
.ORG $49B6
.SECTION "FxUploadLowerC0" FORCE
FxUploadLowerC0:
    lda.w wC1Param2
    clc
    adc.b #$C0
FxUploadLowerC0At06:
    sta.w $0D66
    lda.w wC1Param1
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0200
    sta.w wC1DmaVram
    lda.w #$9600
    sta.w wC1DmaSource
    lda.w #$0400
    sta.w wC1DmaBytes
    stz.w $0D64
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    jsr.w ExpandThreePlanePage
    jmp.w TransferBattleFrame
FxUploadLowerC0End:
.ENDS

; 56. Use the A9F4 decoder for a lower page.
.BANK 1 SLOT 0
.ORG $49F3
.SECTION "FxUploadLowerRaw" FORCE
FxUploadLowerRaw:
    lda.w wC1Param1
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0200
    sta.w wC1DmaVram
FxUploadLowerRawLoop18:
    lda.w #$9600
    sta.w wC1DmaSource
    lda.w #$0400
    sta.w wC1DmaBytes
    stz.w $0D64
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    lda.w wC1Param2
    clc
    adc.b #$00
    sta.w $0D66
    jsr.w ExpandPaddedPage
    jmp.w TransferBattleFrame
FxUploadLowerRawEnd:
.ENDS

; 4F. Use the same decoder with a 4000 base.
.BANK 1 SLOT 0
.ORG $4A30
.SECTION "FxUploadUpperRaw" FORCE
FxUploadUpperRaw:
    lda.w wC1Param1
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$4000
    sta.w wC1DmaVram
    bra FxUploadLowerRawLoop18
FxUploadUpperRawEnd:
.ENDS

; 53. Form a 0200-byte transfer to VRAM 2100 plus page times 0100.
.BANK 1 SLOT 0
.ORG $4A4A
.SECTION "FxUploadHalfPage" FORCE
FxUploadHalfPage:
    lda.w wC1Param1
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$2100
    sta.w wC1DmaVram
    lda.w #$9600
    sta.w wC1DmaSource
    lda.w #$0200
    sta.w wC1DmaBytes
    stz.w $0D64
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    lda.w wC1Param2
    clc
    adc.b #$00
    sta.w $0D66
    jsr.w ExpandCompactPage
    jmp.w TransferBattleFrame
FxUploadHalfPageEnd:
.ENDS

; 4E. Run AAFE before the high-byte transfer.
.BANK 1 SLOT 0
.ORG $4A86
.SECTION "FxUploadPlaneA" FORCE
FxUploadPlaneA:
    jsr.w PrepareEffectPlane
    jsr.w ExpandBiasedPage
    bra CommitEffectPlane
FxUploadPlaneAEnd:
.ENDS

; 54. Run AAC3 before the high-byte transfer.
.BANK 1 SLOT 0
.ORG $4A8E
.SECTION "FxUploadPlaneB" FORCE
FxUploadPlaneB:
    jsr.w PrepareEffectPlane
    jsr.w ExpandChunkyPage
    bra CommitEffectPlane
FxUploadPlaneBEnd:
.ENDS

; 59. Run AB5B before the high-byte transfer.
.BANK 1 SLOT 0
.ORG $4A96
.SECTION "FxUploadPlaneC" FORCE
FxUploadPlaneC:
    jsr.w PrepareEffectPlane
    jsr.w ExpandReversedHalves
    bra CommitEffectPlane
FxUploadPlaneCEnd:
.ENDS

; 4D. Run AB54 before the high-byte transfer.
.BANK 1 SLOT 0
.ORG $4A9E
.SECTION "FxUploadPlaneD" FORCE
FxUploadPlaneD:
    jsr.w PrepareEffectPlane
    jsr.w ExpandBiasedPairs
    bra CommitEffectPlane
FxUploadPlaneDEnd:
.ENDS

; 55. Run AB05 before the high-byte transfer.
.BANK 1 SLOT 0
.ORG $4AA6
.SECTION "FxUploadPlaneE" FORCE
FxUploadPlaneE:
    jsr.w PrepareEffectPlane
    jsr.w ExpandMirroredPairs
FxUploadPlaneEEnd:
.ENDS

; Wait for transfer and restore paired writes starting at VMDATAL.
.BANK 1 SLOT 0
.ORG $4AAC
.SECTION "CommitEffectPlane" FORCE
CommitEffectPlane:
    jsr.w TransferBattleFrame
    lda.b #$18
    sta.w wC1TransferPort
    lda.b #$01
    sta.w wC1TransferMode
    rts
CommitEffectPlaneEnd:
.ENDS

; Configure 0800 bytes through VMDATAH from 9600, biasing the source by C0.
.BANK 1 SLOT 0
.ORG $4ABA
.SECTION "PrepareEffectPlane" FORCE
PrepareEffectPlane:
    lda.w wC1Param1
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0040
    sta.w wC1DmaVram
    lda.w #$9600
    sta.w wC1DmaSource
    lda.w #$0800
    sta.w wC1DmaBytes
    stz.w $0D64
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    lda.b #$19
    sta.w wC1TransferPort
    stz.w wC1TransferMode
    lda.w wC1Param2
    clc
    adc.b #$C0
    sta.w $0D66
    rts
PrepareEffectPlaneEnd:
.ENDS

; 08. Replace bits 3..5 of the track's final byte.
.BANK 1 SLOT 0
.ORG $4AFC
.SECTION "FxSetResultField" FORCE
FxSetResultField:
    lda.w wC1TrackFlip,y
    and.b #$C7
    ora.w wC1Param1
    sta.w wC1TrackFlip,y
    rts
FxSetResultFieldEnd:
.ENDS

; 07. Add the operand word to the current OBJ tile.
.BANK 1 SLOT 0
.ORG $4B08
.SECTION "FxAddTrackTile" FORCE
FxAddTrackTile:
    rep #$20
    lda.w wC1Param1
    clc
    adc.w wC1TrackTile,y
    sta.w wC1TrackTile,y
    sep #$20
    rts
FxAddTrackTileEnd:
.ENDS

; 01. Replace the OBJ tile word.
.BANK 1 SLOT 0
.ORG $4B17
.SECTION "FxSetTrackTile" FORCE
FxSetTrackTile:
    rep #$20
    lda.w wC1Param1
    sta.w wC1TrackTile,y
    sep #$20
    rts
FxSetTrackTileEnd:
.ENDS

; 46. Use the actor ID for positioning at the track center.
.BANK 1 SLOT 0
.ORG $4B22
.SECTION "FxPositionActor" FORCE
FxPositionActor:
    lda.w wC1TrackActor,y
    bra PlaceAtTrackCenter
FxPositionActorEnd:
.ENDS

; 47. Use the target ID for positioning at the track center.
.BANK 1 SLOT 0
.ORG $4B27
.SECTION "FxPositionTarget" FORCE
FxPositionTarget:
    lda.w wC1TrackTarget,y
FxPositionTargetEnd:
.ENDS

; Subtract (12,16) for party or the scaled extents for enemies.
.BANK 1 SLOT 0
.ORG $4B2A
.SECTION "PlaceAtTrackCenter" FORCE
PlaceAtTrackCenter:
    bit.b #$80
    bne PlaceAtTrackCenterAt23
    jsr.w LocatePartyImage
    ldx.w $0D64
    rep #$20
    lda.w wC1TrackX,y
    sec
    sbc.w #$000C
    sta.w wC1PartyX,x
    lda.w wC1TrackY,y
    sec
    sbc.w #$0010
    sta.w wC1PartyY,x
    sep #$20
    rts
PlaceAtTrackCenterAt23:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyWidth,x
    asl a
    asl a
    asl a
    asl a
    rep #$20
    and.w #$00FF
    sta.w $0D68
    lda.w wC1TrackX,y
    sec
    sbc.w $0D68
    sta.w wC1EnemyX,x
    sep #$20
    lda.w wC1EnemyHeight,x
    asl a
    asl a
    asl a
    asl a
    rep #$20
    and.w #$00FF
    sta.w $0D68
    lda.w wC1TrackY,y
    sec
    sbc.w $0D68
    sta.w wC1EnemyY,x
    sep #$20
    rts
PlaceAtTrackCenterEnd:
.ENDS

; 1B/8B. Reflect X when requested. Control bit 2 selects previous track coordinates.
.BANK 1 SLOT 0
.ORG $4B8A
.SECTION "FxOffsetFromActor" FORCE
FxOffsetFromActor:
    lda.w wC1TrackAttrs,y
    bit.b #$80
    beq FxOffsetFromActorAt10
    lda.b #$00
    sec
    sbc.w wC1Param1
    sta.w wC1Param1
FxOffsetFromActorAt10:
    lda.w wC1TrackControl,y
    bit.b #$04
    bne FxOffsetFromActorAt1F
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    bra PositionRelativeTrack
FxOffsetFromActorAt1F:
    rep #$20
    lda.w $AD86,y
    sta.w $0D64
    lda.w $AD89,y
    sta.w $0D66
    sep #$20
    bra PositionRelativeTrack
FxOffsetFromActorEnd:
.ENDS

; 1C. Use the target's center as reference.
.BANK 1 SLOT 0
.ORG $4BBB
.SECTION "FxOffsetFromTarget" FORCE
FxOffsetFromTarget:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
FxOffsetFromTargetEnd:
.ENDS

; Add signed parameters to reference X and Y and set control bit 6.
.BANK 1 SLOT 0
.ORG $4BC1
.SECTION "PositionRelativeTrack" FORCE
PositionRelativeTrack:
    rep #$20
    lda.w wC1Param1
    and.w #$00FF
    bit.w #$0080
    beq PositionRelativeTrackAt10
    ora.w #$FF00
PositionRelativeTrackAt10:
    clc
    adc.w $0D64
    sta.w wC1TrackX,y
    lda.w wC1Param2
    and.w #$00FF
    bit.w #$0080
    beq PositionRelativeTrackAt25
    ora.w #$FF00
PositionRelativeTrackAt25:
    clc
    adc.w $0D66
    sta.w wC1TrackY,y
    sep #$20
    lda.w wC1TrackControl,y
    ora.b #$40
    sta.w wC1TrackControl,y
    rts
PositionRelativeTrackEnd:
.ENDS

; 1D. Offset from the lower edge of the target.
.BANK 1 SLOT 0
.ORG $4BF8
.SECTION "FxOffsetFromTargetBase" FORCE
FxOffsetFromTargetBase:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w $0D66
    sep #$20
    bra PositionRelativeTrack
FxOffsetFromTargetBaseEnd:
.ENDS

; B7. Restore flag 10 for five enemies, update frame and clear the map.
.BANK 1 SLOT 0
.ORG $4C0E
.SECTION "FxUseEnemySprites" FORCE
FxUseEnemySprites:
    lda.b #$05
    sta.w $0D7B
    ldx.w #$0000
FxUseEnemySpritesLoop08:
    lda.w wC1EnemyFlags,x
    and.b #$CF
    ora.b #$10
    sta.w wC1EnemyFlags,x
    rep #$20
    txa
    clc
    adc.w #$0024
    tax
    sep #$20
    dec.w $0D7B
    bne FxUseEnemySpritesLoop08
    jsr.w SaveEnemyColors
    jsr.w UploadEnemySpritePage
    phy
    jsr.w ShowEffectFrame
    ply
    jsr.w ClearEnemyMap
    lda.b #$80
    trb.w wC1SceneMode
    jmp.w TransferCurrentEnemyMap
FxUseEnemySpritesEnd:
.ENDS

; B8. Select flag 20 for active ordinary enemies, map their tiles and update the frame.
.BANK 1 SLOT 0
.ORG $4C45
.SECTION "FxUseEnemyMap" FORCE
FxUseEnemyMap:
    lda.b #$80
    tsb.w wC1SceneMode
    jsr.w ClearEnemyMap
    lda.b #$05
    sta.w $11BA
    lda.b #$07
    sta.w $11BB
    phy
    lda.b #$05
    sta.w $0D7B
    ldy.w #$0000
FxUseEnemyMapLoop1B:
    lda.w wC1EnemyLayout,y
    bit.b #$30
    bne FxUseEnemyMapAt36
    lda.w wC1EnemyFlags,y
    bit.b #$80
    beq FxUseEnemyMapAt36
    and.b #$CF
    ora.b #$20
    sta.w wC1EnemyFlags,y
    jsr.w MapEnemyImage
    jsr.w RecordEnemyPalette
FxUseEnemyMapAt36:
    rep #$20
    tya
    clc
    adc.w #$0024
    tay
    sep #$20
    dec.w $0D7B
    bne FxUseEnemyMapLoop1B
    jsr.w UploadMappedEnemies
    jsr.w TransferCurrentEnemyMap
    jsr.w ShowEffectFrame
    ply
    rts
FxUseEnemyMapEnd:
.ENDS

; AD. Rebuild only entries already marked active and mapped.
.BANK 1 SLOT 0
.ORG $4C95
.SECTION "FxRefreshEnemyMap" FORCE
FxRefreshEnemyMap:
    lda.b #$80
    tsb.w wC1SceneMode
    jsr.w ClearEnemyMap
    phy
    lda.b #$05
    sta.w $0D7B
    ldy.w #$0000
FxRefreshEnemyMapLoop11:
    lda.w wC1EnemyLayout,y
    bit.b #$30
    bne FxRefreshEnemyMapAt24
    lda.w wC1EnemyFlags,y
    and.b #$A0
    cmp.b #$A0
    bne FxRefreshEnemyMapAt24
    jsr.w MapEnemyImage
FxRefreshEnemyMapAt24:
    rep #$20
    tya
    clc
    adc.w #$0024
    tay
    sep #$20
    dec.w $0D7B
    bne FxRefreshEnemyMapLoop11
    ply
    jsr.w UploadMappedEnemies
    jsr.w TransferCurrentEnemyMap
    phy
    jsr.w ShowEffectFrame
    ply
    rts
FxRefreshEnemyMapEnd:
.ENDS

; 5F. XOR target flags for ordinary enemies. Force mode 10 for special layouts.
.BANK 1 SLOT 0
.ORG $4CD5
.SECTION "FxToggleEnemyMode" FORCE
FxToggleEnemyMode:
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne FxToggleEnemyModeAt08
    rts
FxToggleEnemyModeAt08:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyLayout,x
    bit.b #$30
    bne FxToggleEnemyModeAt1F
    lda.w wC1EnemyFlags,x
    eor.w wC1Param1
    sta.w wC1EnemyFlags,x
    rts
FxToggleEnemyModeAt1F:
    lda.w wC1EnemyFlags,x
    and.b #$CF
    ora.b #$10
    sta.w wC1EnemyFlags,x
    rts
FxToggleEnemyModeEnd:
.ENDS

; CE. Bit 0 diverts to B1BE. Otherwise reset layers, maps, scroll and HDMA bits.
.BANK 1 SLOT 0
.ORG $4CFF
.SECTION "FxResetLayerState" FORCE
FxResetLayerState:
    lda.w wC1Param1
    bit.b #$01
    bne FxResetLayerStateAt3E
    lda.b #$10
    sta.w wC1MainLayers
    jsr.w ClearBattleTilePage
    jsr.w ClearBattleFontPage
    ldx.w #$1800
    jsr.w ClearBattleMap
    jsr.w UploadFullEnemyPage
    jsr.w ClearEnemyMap
    jsr.w TransferCurrentEnemyMap
    jsr.w SaveEnemyColors
    rep #$20
    stz.w wC1Bg1X
    stz.w wC1Bg1Y
    sep #$20
    lda.b #$69
    sta.w wC1BgMode
    lda.b #$17
    sta.w wC1MainLayers
    lda.b #$0A
    trb.w wC1HdmaMask
    rts
FxResetLayerStateAt3E:
    jmp.w InstallMatrixHdma
FxResetLayerStateEnd:
.ENDS

; 22. Write the BGMODE shadow. The adjacent no-op supplies the return.
.BANK 1 SLOT 0
.ORG $4D40
.SECTION "FxSetBgMode" FORCE
FxSetBgMode:
    lda.w wC1Param1
    sta.w wC1BgMode
FxSetBgModeEnd:
.ENDS

; 00/23/EE. No register changes. Return to the track walker.
.BANK 1 SLOT 0
.ORG $4D46
.SECTION "FxReturn" FORCE
FxReturn:
    rts
FxReturnEnd:
.ENDS

; B1. Stop this track unless the party record is active.
.BANK 1 SLOT 0
.ORG $4D47
.SECTION "FxCheckActorActive" FORCE
FxCheckActorActive:
    lda.w wC1TrackActor,y
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1PartyFlags,x
    bit.b #$80
    beq FxStop
    rts
FxCheckActorActiveEnd:
.ENDS

; 24. Clear active. With a zero descriptor length PC remains on the stop command.
.BANK 1 SLOT 0
.ORG $4D58
.SECTION "FxStop" FORCE
FxStop:
    lda.w wC1TrackControl,y
    and.b #$7F
    sta.w wC1TrackControl,y
    rts
FxStopEnd:
.ENDS
