; AA 20.0. Copy party tiles, clear a shrinking number of bottom rows and request VRAM 4000.
.BANK 1 SLOT 0
.ORG $7B0C
.SECTION "FxRevealTarget" FORCE
FxRevealTarget:
    lda.w wC1TrackTarget,y
    jsr.w CopyPoseToEffectBuffer
    lda.w wC1EffectScratch
    ldx.w #$9600
    jsr.w ClearPoseRows
    dec.w wC1EffectScratch
    rep #$20
    lda.w #$9600
    sta.w wC1DmaSource
    lda.w #$4000
    sta.w wC1DmaVram
    lda.w #$0800
    sta.w wC1DmaBytes
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    lda.b #$80
    tsb.w wC1Transfer
    rts
FxRevealTargetEnd:
.ENDS

; AA 20.1. Reveal the actor image at VRAM 0200.
.BANK 1 SLOT 0
.ORG $7B3F
.SECTION "FxRevealActor" FORCE
FxRevealActor:
    lda.w wC1TrackActor,y
    jsr.w CopyPoseToEffectBuffer
    lda.w wC1EffectScratch
    ldx.w #$9600
    jsr.w ClearPoseRows
    dec.w wC1EffectScratch
    rep #$20
    lda.w #$9600
    sta.w wC1DmaSource
    lda.w #$0200
    sta.w wC1DmaVram
    lda.w #$0800
    sta.w wC1DmaBytes
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    lda.b #$80
    tsb.w wC1Transfer
    rts
FxRevealActorEnd:
.ENDS

; AA 20.2. Increase the erased row count for VRAM 0200.
.BANK 1 SLOT 0
.ORG $7B72
.SECTION "FxConcealActor" FORCE
FxConcealActor:
    lda.w wC1TrackActor,y
    jsr.w CopyPoseToEffectBuffer
    lda.w wC1EffectScratch
    ldx.w #$9600
    jsr.w ClearPoseRows
    inc.w wC1EffectScratch
    rep #$20
    lda.w #$9600
    sta.w wC1DmaSource
    lda.w #$0200
    sta.w wC1DmaVram
    lda.w #$0800
    sta.w wC1DmaBytes
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    lda.b #$80
    tsb.w wC1Transfer
    rts
FxConcealActorEnd:
.ENDS

; Copy four rows of four tiles, keeping 0200-byte strides.
.BANK 1 SLOT 0
.ORG $7BA5
.SECTION "CopyPoseToEffectBuffer" FORCE
CopyPoseToEffectBuffer:
    phy
    rep #$20
    pha
    and.w #$0004
    xba
    asl a
    sta.w $0D64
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
    adc.w $0D64
    tax
    sep #$20
    ldy.w #$0000
    lda.b #$04
CopyPoseToEffectBufferLoop23:
    pha
    rep #$20
    lda.w #$0040
CopyPoseToEffectBufferLoop29:
    pha
    lda.w wC1PartyTiles,x
    sta.w wC1EffectBuffer,y
    inx
    inx
    iny
    iny
    pla
    dec a
    bne CopyPoseToEffectBufferLoop29
    txa
    clc
    adc.w #$0180
    tax
    tya
    clc
    adc.w #$0180
    tay
    sep #$20
    pla
    dec a
    bne CopyPoseToEffectBufferLoop23
    ply
    rts
CopyPoseToEffectBufferEnd:
.ENDS

; Start at row 31 and clear both plane pairs across four tiles per row.
.BANK 1 SLOT 0
.ORG $7BF1
.SECTION "ClearPoseRows" FORCE
ClearPoseRows:
    phy
    sta.w $0D6F
    lda.b #$1F
    sta.w $0D64
    stz.w $0D65
ClearPoseRowsLoop0C:
    phx
    rep #$20
    lda.w $0D64
    pha
    and.w #$0018
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D66
    pla
    and.w #$0007
    asl a
    clc
    adc.w $0D66
    sta.w $0D66
    txa
    clc
    adc.w $0D66
    tax
    stz.w $0000,x
    stz.w $0010,x
    stz.w $0020,x
    stz.w $0030,x
    stz.w $0040,x
    stz.w $0050,x
    stz.w $0060,x
    stz.w $0070,x
    sep #$20
    plx
    dec.w $0D64
    dec.w $0D6F
    bne ClearPoseRowsLoop0C
    ply
    rts
ClearPoseRowsEnd:
.ENDS

; AA 21.0. Save target top and bottom and derive a split column from X.
.BANK 1 SLOT 0
.ORG $7C4D
.SECTION "FxMarkVerticalSpan" FORCE
FxMarkVerticalSpan:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    lda.w $0D64
    lsr a
    lsr a
    lsr a
    sta.w $0D8B
    stz.w $0D98
    rep #$20
    lda.w $0D66
    sec
    sbc.w $0D68
    sta.w wC1SpanStartY
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w wC1SpanEndY
    lda.w $0D64
    sta.w wC1SpanStartX
    sta.w wC1SpanEndX
    lda.w #$0000
    ldx.w #$0000
FxMarkVerticalSpanLoop37:
    sta.w wC1ColumnX,x
    inx
    inx
    cpx.w #$0040
    bne FxMarkVerticalSpanLoop37
    sep #$20
    rts
FxMarkVerticalSpanEnd:
.ENDS

; AA 21.1. Increase displacement by four.
.BANK 1 SLOT 0
.ORG $7C91
.SECTION "FxExpandColumnSplit" FORCE
FxExpandColumnSplit:
    inc.w $0D98
    inc.w $0D98
    inc.w $0D98
    inc.w $0D98
    bra ApplyColumnSplit
FxExpandColumnSplitEnd:
.ENDS

; AA 21.2. Reduce displacement by two.
.BANK 1 SLOT 0
.ORG $7C9F
.SECTION "FxShrinkColumnSplit" FORCE
FxShrinkColumnSplit:
    dec.w $0D98
    dec.w $0D98
FxShrinkColumnSplitEnd:
.ENDS

; Apply opposing offsets on either side of the target. Upload to 1800.
.BANK 1 SLOT 0
.ORG $7CA5
.SECTION "ApplyColumnSplit" FORCE
ApplyColumnSplit:
    lda.w $0D8B
    dec a
    sta.w $0D6F
    lda.w $0D98
    sta.w wC1Bg2Y
    stz.w $1018
    ldx.w #$0000
ApplyColumnSplitLoop13:
    lda.w $0D98
    sta.w wC1ColumnY,x
    lda.b #$40
    sta.w $AD5C,x
    inx
    inx
    dec.w $0D6F
    bne ApplyColumnSplitLoop13
    lda.b #$00
    sec
    sbc.w $0D98
    sta.w $0D64
ApplyColumnSplitLoop2E:
    lda.w $0D64
    sta.w wC1ColumnY,x
    lda.b #$43
    sta.w $AD5C,x
    inx
    inx
    cpx.w #$0040
    bne ApplyColumnSplitLoop2E
    jmp.w UploadColumnOffsets
ApplyColumnSplitEnd:
.ENDS

; AA 22.0. Rotate 228 pairs, add with incoming carry and swap the result before decrementing.
.BANK 1 SLOT 0
.ORG $7CEA
.SECTION "FxIntegrateRotatedRows" FORCE
FxIntegrateRotatedRows:
    phy
    rep #$20
    lda.w wC1ScrollValue
    sta.w $A792
    lda.w wC1ScrollStep
    sta.w $A794
    ldx.w #$0000
    ldy.w #$0000
FxIntegrateRotatedRowsLoop15:
    lda.w $A408,x
    sta.w wC1ScrollStep,x
    adc.w $A406,x
    sta.w wC1ScrollValue,x
    xba
    dec a
    sta.w wC1ScrollLines,y
    inx
    inx
    inx
    inx
    iny
    iny
    cpy.w #$01C8
    bne FxIntegrateRotatedRowsLoop15
    sep #$20
    ply
    rts
FxIntegrateRotatedRowsEnd:
.ENDS

; AA 23.0. Select the track target.
.BANK 1 SLOT 0
.ORG $7D25
.SECTION "FxMapCurrentEnemy" FORCE
FxMapCurrentEnemy:
    lda.w wC1TrackTarget,y
    bra MapOrdinaryEnemy
FxMapCurrentEnemyEnd:
.ENDS

; AA 23.1. Select target two.
.BANK 1 SLOT 0
.ORG $7D2A
.SECTION "FxMapSecondEnemy" FORCE
FxMapSecondEnemy:
    lda.w $0F2B
    bra MapOrdinaryEnemy
FxMapSecondEnemyEnd:
.ENDS

; AA 23.2. Select target three.
.BANK 1 SLOT 0
.ORG $7D2F
.SECTION "FxMapThirdEnemy" FORCE
FxMapThirdEnemy:
    lda.w $0F39
FxMapThirdEnemyEnd:
.ENDS

; Skip party and special layouts. Request the map at 7C00.
.BANK 1 SLOT 0
.ORG $7D32
.SECTION "MapOrdinaryEnemy" FORCE
MapOrdinaryEnemy:
    bit.b #$80
    bne MapOrdinaryEnemyAt05
    rts
MapOrdinaryEnemyAt05:
    phy
    jsr.w LocateEnemyImage
    ldy.w $0D64
    lda.w wC1EnemyLayout,y
    bit.b #$30
    bne MapOrdinaryEnemyAt37
    lda.b #$24
    sta.w $0D67
    jsr.w MapEnemyBlocks
    ldx.w #$3A00
    stx.w wC1DmaSource
    ldx.w #$7C00
    stx.w wC1DmaVram
    ldx.w #$0400
    stx.w wC1DmaBytes
    lda.b #$7E
    sta.w wC1DmaBank
    lda.b #$80
    tsb.w wC1Transfer
MapOrdinaryEnemyAt37:
    ply
    rts
MapOrdinaryEnemyEnd:
.ENDS

; AA 24.0. Set X=120 and Y to the target center.
.BANK 1 SLOT 0
.ORG $7D6D
.SECTION "FxAlignToTargetHeight" FORCE
FxAlignToTargetHeight:
    rep #$20
    lda.w #$0078
    sta.w wC1TrackX,y
    sep #$20
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D66
    sta.w wC1TrackY,y
    sep #$20
    rts
FxAlignToTargetHeightEnd:
.ENDS

; AA 25.0. Saturate loop count minus 32 at zero, then increment.
.BANK 1 SLOT 0
.ORG $7D8A
.SECTION "FxShortenLoop" FORCE
FxShortenLoop:
    lda.w wC1TrackLoopCount,y
    sec
    sbc.b #$20
    bcs FxShortenLoopAt0A
    lda.b #$00
FxShortenLoopAt0A:
    inc a
    sta.w wC1TrackLoopCount,y
    rts
FxShortenLoopEnd:
.ENDS

; AA 26.0. Fill the actor's map rectangle with word 0020. Party uses a 2 by 2 area.
.BANK 1 SLOT 0
.ORG $7D9B
.SECTION "FxClearActorFootprint" FORCE
FxClearActorFootprint:
    lda.w wC1TrackActor,y
    bit.b #$80
    beq FxClearActorFootprintAt60
    jsr.w LocateEnemyImage
    ldx.w $0D64
    rep #$20
    lda.w wC1EnemyWidth,x
    asl a
    sta.w $0D7C
    sta.w $0D79
    lda.w wC1EnemyRow,x
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D64
    lda.w wC1EnemyCol,x
    and.w #$00FF
    asl a
    clc
    adc.w $0D64
    tax
    sep #$20
FxClearActorFootprintLoop36:
    lda.w $0D7C
    sta.w $0D79
    phx
FxClearActorFootprintLoop3D:
    rep #$20
    lda.w #$0020
    sta.l wC1MapLong,x
    sep #$20
    inx
    inx
    dec.w $0D79
    bne FxClearActorFootprintLoop3D
    plx
    rep #$20
    txa
    clc
    adc.w #$0040
    tax
    sep #$20
    dec.w $0D7A
    bne FxClearActorFootprintLoop36
    rts
FxClearActorFootprintAt60:
    jsr.w LocatePartyImage
    ldx.w $0D64
    rep #$20
    lda.w #$0202
    sta.w $0D7C
    sta.w $0D79
    lda.w wC1PartyY,x
    and.w #$00FF
    asl a
    asl a
    sta.w $0D64
    lda.w wC1PartyX,x
    and.w #$00FF
    lsr a
    lsr a
    lsr a
    clc
    adc.w $0D64
    tax
    sep #$20
    bra FxClearActorFootprintLoop36
FxClearActorFootprintEnd:
.ENDS

; AA 27.0. Copy palette 6 into 3 and redirect enemies one and three for special scenes.
.BANK 1 SLOT 0
.ORG $7E2F
.SECTION "FxBorrowEnemyPalette" FORCE
FxBorrowEnemyPalette:
    lda.w wC1SceneFlags
    bit.b #$30
    bne FxBorrowEnemyPaletteAt08
    rts
FxBorrowEnemyPaletteAt08:
    rep #$20
    ldx.w #$0000
FxBorrowEnemyPaletteLoop0D:
    lda.w $CBC0,x
    sta.w $CB60,x
    inx
    inx
    cpx.w #$0020
    bne FxBorrowEnemyPaletteLoop0D
    sep #$20
    lda.b #$03
    sta.w $10A0
    sta.w $10E8
    rts
FxBorrowEnemyPaletteEnd:
.ENDS

; AA 27.1. Reverse the copy and select palette 6.
.BANK 1 SLOT 0
.ORG $7E54
.SECTION "FxReturnEnemyPalette" FORCE
FxReturnEnemyPalette:
    lda.w wC1SceneFlags
    bit.b #$30
    bne FxReturnEnemyPaletteAt08
    rts
FxReturnEnemyPaletteAt08:
    rep #$20
    ldx.w #$0000
FxReturnEnemyPaletteLoop0D:
    lda.w $CB60,x
    sta.w $CBC0,x
    inx
    inx
    cpx.w #$0020
    bne FxReturnEnemyPaletteLoop0D
    sep #$20
    lda.b #$06
    sta.w $10A0
    sta.w $10E8
    rts
FxReturnEnemyPaletteEnd:
.ENDS

; AA 27.2. Add 64 to the first counter only for message 10.
.BANK 1 SLOT 0
.ORG $7E79
.SECTION "FxExtendResultTimer" FORCE
FxExtendResultTimer:
    lda.w wBattleMessage
    cmp.b #$10
    beq FxExtendResultTimerAt08
    rts
FxExtendResultTimerAt08:
    lda.w wC1TrackCounter,y
    clc
    adc.b #$40
    sta.w wC1TrackCounter,y
    rts
FxExtendResultTimerEnd:
.ENDS

; AA 28.0. Set the current actor ID to zero.
.BANK 1 SLOT 0
.ORG $7E91
.SECTION "FxUseLeadActor" FORCE
FxUseLeadActor:
    lda.b #$00
    sta.w wC1TrackActor,y
    rts
FxUseLeadActorEnd:
.ENDS

; AA 28.1. Clear bits 4..6 of the backdrop mode.
.BANK 1 SLOT 0
.ORG $7E97
.SECTION "FxClearBackdropWave" FORCE
FxClearBackdropWave:
    lda.b #$70
    trb.w wC1BackdropMode
    rts
FxClearBackdropWaveEnd:
.ENDS

; AA 28.2. Request 0800 bytes from 3200 to VRAM 7C00.
.BANK 1 SLOT 0
.ORG $7E9D
.SECTION "FxUploadBackdropCopy" FORCE
FxUploadBackdropCopy:
    ldx.w #$3200
    stx.w wC1DmaSource
    ldx.w #$7C00
    stx.w wC1DmaVram
    ldx.w #$0800
    stx.w wC1DmaBytes
    lda.b #$7E
    sta.w wC1DmaBank
    lda.b #$80
    tsb.w wC1Transfer
    rts
FxUploadBackdropCopyEnd:
.ENDS

; AA 29.0. Assign sixteen following track tile words from three base values.
.BANK 1 SLOT 0
.ORG $7EBE
.SECTION "FxSetChildTilesA" FORCE
FxSetChildTilesA:
    rep #$20
    lda.w #$DC63
    sta.w $ADC1,y
    sta.w $AE1E,y
    sta.w $AE3D,y
    sta.w $AE9A,y
    sta.w $AEB9,y
    sta.w $AF16,y
    sta.w $AF35,y
    sta.w $AF92,y
    lda.w #$DC69
    sta.w $ADE0,y
    sta.w $AE5C,y
    sta.w $AED8,y
    sta.w $AF54,y
    lda.w #$DC6F
    sta.w $ADFF,y
    sta.w $AE7B,y
    sta.w $AEF7,y
    sta.w $AF73,y
    sep #$20
    rts
FxSetChildTilesAEnd:
.ENDS

; AA 29.1. Same pattern shifted by three tiles.
.BANK 1 SLOT 0
.ORG $7EFC
.SECTION "FxSetChildTilesB" FORCE
FxSetChildTilesB:
    rep #$20
    lda.w #$DC66
    sta.w $ADC1,y
    sta.w $AE1E,y
    sta.w $AE3D,y
    sta.w $AE9A,y
    sta.w $AEB9,y
    sta.w $AF16,y
    sta.w $AF35,y
    sta.w $AF92,y
    lda.w #$DC6C
    sta.w $ADE0,y
    sta.w $AE5C,y
    sta.w $AED8,y
    sta.w $AF54,y
    lda.w #$DC72
    sta.w $ADFF,y
    sta.w $AE7B,y
    sta.w $AEF7,y
    sta.w $AF73,y
    sep #$20
    rts
FxSetChildTilesBEnd:
.ENDS

; AA 2A.0. Skip the two endpoints in the party palette loop.
.BANK 1 SLOT 0
.ORG $7F40
.SECTION "FxBlendOutsidePair" FORCE
FxBlendOutsidePair:
    lda.b #$02
    jsr.w ApproachPalette
    lda.b #$03
    jsr.w ApproachPalette
    lda.b #$04
    jsr.w ApproachPalette
    lda.b #$0D
    jsr.w ApproachPalette
    lda.b #$0E
    jsr.w ApproachPalette
    lda.b #$0F
    jsr.w ApproachPalette
    lda.b #$05
FxBlendOutsidePairLoop20:
    pha
    dec a
    cmp.w wC1TrackActor,y
    beq FxBlendOutsidePairAt32
    cmp.w wC1TrackTarget,y
    beq FxBlendOutsidePairAt32
    clc
    adc.b #$08
    jsr.w ApproachPalette
FxBlendOutsidePairAt32:
    pla
    dec a
    bne FxBlendOutsidePairLoop20
    rts
FxBlendOutsidePairEnd:
.ENDS

; AA 2A.1. Clear bit 4 in five records and set palette range 5..7.
.BANK 1 SLOT 0
.ORG $7F77
.SECTION "FxHideAllEnemies" FORCE
FxHideAllEnemies:
    ldx.w #$0000
FxHideAllEnemiesLoop03:
    lda.w wC1EnemyFlags,x
    and.b #$EF
    sta.w wC1EnemyFlags,x
    rep #$20
    txa
    clc
    adc.w #$0024
    tax
    sep #$20
    cpx.w #$00B4
    bne FxHideAllEnemiesLoop03
    lda.b #$05
    sta.w $11BA
    lda.b #$07
    sta.w $11BB
    rts
FxHideAllEnemiesEnd:
.ENDS

; AA 2A.2. Restore bit 4 except on the selected enemy.
.BANK 1 SLOT 0
.ORG $7F9C
.SECTION "FxShowOtherEnemies" FORCE
FxShowOtherEnemies:
    ldx.w #$0000
    lda.b #$80
FxShowOtherEnemiesLoop05:
    pha
    cmp.w wC1TrackTarget,y
    beq FxShowOtherEnemiesAt13
    lda.w wC1EnemyFlags,x
    ora.b #$10
    sta.w wC1EnemyFlags,x
FxShowOtherEnemiesAt13:
    rep #$20
    txa
    clc
    adc.w #$0024
    tax
    sep #$20
    pla
    inc a
    cpx.w #$00B4
    bne FxShowOtherEnemiesLoop05
    jmp.w UploadEnemySpritePage
FxShowOtherEnemiesEnd:
.ENDS

; AA 2B.0. Initialize both offset tables and copy 24 signed-magnitude samples.
.BANK 1 SLOT 0
.ORG $7FC7
.SECTION "FxSeedColumnWave" FORCE
FxSeedColumnWave:
    jsr.w FillColumnX
    jsr.w FillColumnY
    ldx.w #$0000
FxSeedColumnWaveLoop09:
    lda.l ColumnWaveCycle,x
    sta.w wC1ScrollLines,x
    inx
    cpx.w #$0018
    bne FxSeedColumnWaveLoop09
    rts
FxSeedColumnWaveEnd:
.ENDS

; AA 2B.1. Update vertical offsets, rotate the source by two bytes and request the upload.
.BANK 1 SLOT 0
.ORG $7FDE
.SECTION "FxRotateColumnWave" FORCE
FxRotateColumnWave:
    phy
    lda.b #$2E
    sta.w $0D64
    ldy.w #$0000
    ldx.w #$0000
    jsr.w ScaleColumnSample
    lda.w wC1ColumnY
    sta.w wC1Bg2Y
    inx
FxRotateColumnWaveLoop16:
    jsr.w ScaleColumnSample
    iny
    iny
    inx
    cpx.w #$0018
    bne FxRotateColumnWaveLoop16
    rep #$20
    lda.w wC1ScrollLines
    sta.w $A218
    ldx.w #$0000
FxRotateColumnWaveLoop2C:
    lda.w $A202,x
    sta.w wC1ScrollLines,x
    inx
    cpx.w #$0018
    bne FxRotateColumnWaveLoop2C
    sep #$20
    ply
    jmp.w UploadColumnOffsets
FxRotateColumnWaveEnd:
.ENDS

; Scale the low seven bits by a falling weight. High bit complements the low byte.
.BANK 1 SLOT 0
.ORG $801C
.SECTION "ScaleColumnSample" FORCE
ScaleColumnSample:
    lda.w wC1ScrollLines,x
    and.b #$7F
    sta.l WRMPYA
    lda.w $0D64
    sta.l WRMPYB
    dec a
    dec a
    sta.w $0D64
    rep #$20
    lda.l RDMPYL
    lsr a
    lsr a
    lsr a
    lsr a
    and.w #$00FF
    ora.w #$4000
    sta.w wC1ColumnY,y
    sep #$20
    lda.w wC1ScrollLines,x
    bit.b #$80
    bne ScaleColumnSampleAt32
    rts
ScaleColumnSampleAt32:
    lda.w wC1ColumnY,y
    eor.b #$FF
    sta.w wC1ColumnY,y
    lda.b #$43
    sta.w $AD5C,y
    rts
ScaleColumnSampleEnd:
.ENDS

; AA 2C.0. Save displaced actor center in the second point pair.
.BANK 1 SLOT 0
.ORG $8078
.SECTION "FxMarkSecondOrigin" FORCE
FxMarkSecondOrigin:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$000C
    sta.w $0D84
    sta.w wC1SpanStartX
    sta.w wC1SpanEndX
    lda.w $0D66
    clc
    adc.w #$0008
    sta.w $0D86
    sta.w wC1SpanStartY
    sta.w wC1SpanEndY
    sep #$20
    rts
FxMarkSecondOriginEnd:
.ENDS

; AA 2C.1. Set endpoints from the second point and current displaced center.
.BANK 1 SLOT 0
.ORG $80A3
.SECTION "FxSpanFromSecond" FORCE
FxSpanFromSecond:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$000C
    sta.w wC1SpanEndX
    lda.w $0D66
    clc
    adc.w #$0008
    sta.w wC1SpanEndY
    lda.w $0D84
    sta.w wC1SpanStartX
    lda.w $0D86
    sta.w wC1SpanStartY
    sep #$20
    rts
FxSpanFromSecondEnd:
.ENDS

; AA 2D.0. Save actor center in pair A.
.BANK 1 SLOT 0
.ORG $80D4
.SECTION "FxMarkActorA" FORCE
FxMarkActorA:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w wC1EffectScratch
    lda.w $0D66
    sta.w $0D82
    sep #$20
    rts
FxMarkActorAEnd:
.ENDS

; AA 2D.1. Save actor center in pair B.
.BANK 1 SLOT 0
.ORG $80EB
.SECTION "FxMarkActorB" FORCE
FxMarkActorB:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w $0D84
    lda.w $0D66
    sta.w $0D86
    sep #$20
    rts
FxMarkActorBEnd:
.ENDS

; AA 2D.2. Save actor center in pair C.
.BANK 1 SLOT 0
.ORG $8102
.SECTION "FxMarkActorC" FORCE
FxMarkActorC:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w $0D88
    lda.w $0D66
    sta.w $0D8A
    sep #$20
    rts
FxMarkActorCEnd:
.ENDS

; AA 2E.0. Draw from A to current actor center.
.BANK 1 SLOT 0
.ORG $811F
.SECTION "FxSpanActorA" FORCE
FxSpanActorA:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w wC1SpanEndX
    lda.w $0D66
    sta.w wC1SpanEndY
    lda.w wC1EffectScratch
    sta.w wC1SpanStartX
    lda.w $0D82
    sta.w wC1SpanStartY
    sep #$20
    rts
FxSpanActorAEnd:
.ENDS

; AA 2E.1. Draw from B to current actor center.
.BANK 1 SLOT 0
.ORG $8142
.SECTION "FxSpanActorB" FORCE
FxSpanActorB:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w wC1SpanEndX
    lda.w $0D66
    sta.w wC1SpanEndY
    lda.w $0D84
    sta.w wC1SpanStartX
    lda.w $0D86
    sta.w wC1SpanStartY
    sep #$20
    rts
FxSpanActorBEnd:
.ENDS

; AA 2E.2. Draw from C to current actor center.
.BANK 1 SLOT 0
.ORG $8165
.SECTION "FxSpanActorC" FORCE
FxSpanActorC:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w wC1SpanEndX
    lda.w $0D66
    sta.w wC1SpanEndY
    lda.w $0D88
    sta.w wC1SpanStartX
    lda.w $0D8A
    sta.w wC1SpanStartY
    sep #$20
    rts
FxSpanActorCEnd:
.ENDS

; AA 2F.0. Save track position in pair A.
.BANK 1 SLOT 0
.ORG $818E
.SECTION "FxMarkTrackA" FORCE
FxMarkTrackA:
    rep #$20
    lda.w wC1TrackX,y
    sta.w wC1EffectScratch
    lda.w wC1TrackY,y
    sta.w $0D82
    sep #$20
    rts
FxMarkTrackAEnd:
.ENDS

; AA 2F.1. Save track position in pair B.
.BANK 1 SLOT 0
.ORG $819F
.SECTION "FxMarkTrackB" FORCE
FxMarkTrackB:
    rep #$20
    lda.w wC1TrackX,y
    sta.w $0D84
    lda.w wC1TrackY,y
    sta.w $0D86
    sep #$20
    rts
FxMarkTrackBEnd:
.ENDS

; AA 2F.2. Save track position in pair C.
.BANK 1 SLOT 0
.ORG $81B0
.SECTION "FxMarkTrackC" FORCE
FxMarkTrackC:
    rep #$20
    lda.w wC1TrackX,y
    sta.w $0D88
    lda.w wC1TrackY,y
    sta.w $0D8A
    sep #$20
    rts
FxMarkTrackCEnd:
.ENDS

; AA 30.0. Set endpoints from A to track.
.BANK 1 SLOT 0
.ORG $81C7
.SECTION "FxSpanTrackA" FORCE
FxSpanTrackA:
    rep #$20
    lda.w wC1TrackX,y
    sta.w wC1SpanEndX
    lda.w wC1TrackY,y
    sta.w wC1SpanEndY
    lda.w wC1EffectScratch
    sta.w wC1SpanStartX
    lda.w $0D82
    sta.w wC1SpanStartY
    sep #$20
    rts
FxSpanTrackAEnd:
.ENDS

; AA 30.1. Set endpoints from B to track.
.BANK 1 SLOT 0
.ORG $81E4
.SECTION "FxSpanTrackB" FORCE
FxSpanTrackB:
    rep #$20
    lda.w wC1TrackX,y
    sta.w wC1SpanEndX
    lda.w wC1TrackY,y
    sta.w wC1SpanEndY
    lda.w $0D84
    sta.w wC1SpanStartX
    lda.w $0D86
    sta.w wC1SpanStartY
    sep #$20
    rts
FxSpanTrackBEnd:
.ENDS

; AA 30.2. Set endpoints from C to track.
.BANK 1 SLOT 0
.ORG $8201
.SECTION "FxSpanTrackC" FORCE
FxSpanTrackC:
    rep #$20
    lda.w wC1TrackX,y
    sta.w wC1SpanEndX
    lda.w wC1TrackY,y
    sta.w wC1SpanEndY
    lda.w $0D88
    sta.w wC1SpanStartX
    lda.w $0D8A
    sta.w wC1SpanStartY
    sep #$20
    rts
FxSpanTrackCEnd:
.ENDS

; AA 31.0. Place the party actor left 16 and up 16 from the rightmost center point.
.BANK 1 SLOT 0
.ORG $8224
.SECTION "FxPlaceBesideResult" FORCE
FxPlaceBesideResult:
    phy
    ldx.w #$0000
    jsr.w MeasureNextTarget
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    sec
    sbc.w #$0010
    sta.w wC1PartyX,y
    lda.w $0D66
    sec
    sbc.w #$0010
    sta.w wC1PartyY,y
    sep #$20
    ply
    rts
FxPlaceBesideResultEnd:
.ENDS

; AA 31.1. Use the second cursor with a 32-pixel upward offset.
.BANK 1 SLOT 0
.ORG $8249
.SECTION "FxPlaceAboveResult" FORCE
FxPlaceAboveResult:
    phy
    ldx.w #$0001
    jsr.w MeasureNextTarget
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    sta.w wC1PartyX,y
    lda.w $0D66
    sec
    sbc.w #$0020
    sta.w wC1PartyY,y
    sep #$20
    ply
    rts
FxPlaceAboveResultEnd:
.ENDS

; AA 31.2. Use the third cursor without a vertical displacement.
.BANK 1 SLOT 0
.ORG $826A
.SECTION "FxPlaceRightOfResult" FORCE
FxPlaceRightOfResult:
    phy
    ldx.w #$0002
    jsr.w MeasureNextTarget
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    sta.w wC1PartyX,y
    lda.w $0D66
    sta.w wC1PartyY,y
    sep #$20
    ply
    rts
FxPlaceRightOfResultEnd:
.ENDS

; X selects one of three cyclic result counters. Return Y at the party record.
.BANK 1 SLOT 0
.ORG $8287
.SECTION "MeasureNextTarget" FORCE
MeasureNextTarget:
    phx
    lda.w wC1TrackActor,y
    jsr.w LocatePartyImage
    ldy.w $0D64
    lda.w wC1EffectScratch,x
    sta.l WRMPYA
    lda.b #$0E
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    tax
    sep #$20
    lda.w wC1ResultTarget,x
    jsr.w MeasureActorCenter
    plx
    inc.w wC1EffectScratch,x
    lda.w wC1EffectScratch,x
    cmp.w wC1Results
    beq MeasureNextTargetAt36
    rts
MeasureNextTargetAt36:
    stz.w wC1EffectScratch,x
    rts
MeasureNextTargetEnd:
.ENDS
