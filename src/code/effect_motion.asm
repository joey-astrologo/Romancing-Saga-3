; 8C. Apply signed steps to the party actor, then optionally adjust the arc.
.BANK 1 SLOT 0
.ORG $42EB
.SECTION "FxMovePartyActor" FORCE
FxMovePartyActor:
    lda.w wC1TrackActor,y
FxMovePartyActorEnd:
.ENDS

; A supplies the party index for the shared target path.
.BANK 1 SLOT 0
.ORG $42EE
.SECTION "MovePartyById" FORCE
MovePartyById:
    jsr.w StepPartyPosition
    lda.w wC1Param1
    dec a
    bne MovePartyByIdAt0C
    jmp.w RaisePartyArc
MovePartyByIdAt0C:
    dec a
    bne MovePartyByIdAt12
    jmp.w LowerPartyArc
MovePartyByIdAt12:
    rts
MovePartyByIdEnd:
.ENDS

; Use separate sign bits to update the two three-byte fixed-point positions.
.BANK 1 SLOT 0
.ORG $4301
.SECTION "StepPartyPosition" FORCE
StepPartyPosition:
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1TrackSigns,y
    pha
    bit.b #$01
    bne StepPartyPositionAt13
    jsr.w AdvancePartyX
    bra StepPartyPositionAt16
StepPartyPositionAt13:
    jsr.w RetreatPartyX
StepPartyPositionAt16:
    pla
    bit.b #$02
    beq AdvancePartyY
    bra RetreatPartyY
StepPartyPositionEnd:
.ENDS

; Carry through the fractional and integer bytes.
.BANK 1 SLOT 0
.ORG $431E
.SECTION "AdvancePartyX" FORCE
AdvancePartyX:
    rep #$20
    lda.w wC1PartyFracX,x
    clc
    adc.w wC1TrackStepX,y
    sta.w wC1PartyFracX,x
    sep #$20
    lda.w wC1PartyXHigh,x
    adc.b #$00
    sta.w wC1PartyXHigh,x
    rts
AdvancePartyXEnd:
.ENDS

; Propagate borrow through the high byte.
.BANK 1 SLOT 0
.ORG $4335
.SECTION "RetreatPartyX" FORCE
RetreatPartyX:
    rep #$20
    lda.w wC1PartyFracX,x
    sec
    sbc.w wC1TrackStepX,y
    sta.w wC1PartyFracX,x
    sep #$20
    lda.w wC1PartyXHigh,x
    sbc.b #$00
    sta.w wC1PartyXHigh,x
    rts
RetreatPartyXEnd:
.ENDS

; Add the vertical step to the party record.
.BANK 1 SLOT 0
.ORG $434C
.SECTION "AdvancePartyY" FORCE
AdvancePartyY:
    rep #$20
    lda.w wC1PartyFracY,x
    clc
    adc.w wC1TrackStepY,y
    sta.w wC1PartyFracY,x
    sep #$20
    lda.w wC1PartyYHigh,x
    adc.b #$00
    sta.w wC1PartyYHigh,x
    rts
AdvancePartyYEnd:
.ENDS

; Subtract the vertical step from the party record.
.BANK 1 SLOT 0
.ORG $4363
.SECTION "RetreatPartyY" FORCE
RetreatPartyY:
    rep #$20
    lda.w wC1PartyFracY,x
    sec
    sbc.w wC1TrackStepY,y
    sta.w wC1PartyFracY,x
    sep #$20
    lda.w wC1PartyYHigh,x
    sbc.b #$00
    sta.w wC1PartyYHigh,x
    rts
RetreatPartyYEnd:
.ENDS

; Remove the old height, advance the phase and subtract the new height.
.BANK 1 SLOT 0
.ORG $437A
.SECTION "RaisePartyArc" FORCE
RaisePartyArc:
    phx
    jsr.w MeasureArc
    plx
    rep #$20
    lda.w wC1PartyY,x
    clc
    adc.w $0D64
    sta.w wC1PartyY,x
    lda.w wC1TrackPivotX,y
    clc
    adc.w wC1TrackPivotY,y
    sta.w wC1TrackPivotX,y
    sep #$20
    phx
    jsr.w MeasureArc
    plx
    rep #$20
    lda.w wC1PartyY,x
    sec
    sbc.w $0D64
    sta.w wC1PartyY,x
    sep #$20
    rts
RaisePartyArcEnd:
.ENDS

; Apply the opposite height correction.
.BANK 1 SLOT 0
.ORG $43AB
.SECTION "LowerPartyArc" FORCE
LowerPartyArc:
    phx
    jsr.w MeasureArc
    plx
    rep #$20
    lda.w wC1PartyY,x
    sec
    sbc.w $0D64
    sta.w wC1PartyY,x
    lda.w wC1TrackPivotX,y
    clc
    adc.w wC1TrackPivotY,y
    sta.w wC1TrackPivotX,y
    sep #$20
    phx
    jsr.w MeasureArc
    plx
    rep #$20
    lda.w wC1PartyY,x
    clc
    adc.w $0D64
    sta.w wC1PartyY,x
    sep #$20
    rts
LowerPartyArcEnd:
.ENDS

; 8D. Step the enemy selected by the track actor.
.BANK 1 SLOT 0
.ORG $43DC
.SECTION "FxMoveEnemyActor" FORCE
FxMoveEnemyActor:
    lda.w wC1TrackActor,y
    bra MoveEnemyById
FxMoveEnemyActorEnd:
.ENDS

; 90. Dispatch by target side, reusing the party path.
.BANK 1 SLOT 0
.ORG $43E1
.SECTION "FxMoveTarget" FORCE
FxMoveTarget:
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne MoveEnemyById
    jmp.w MovePartyById
FxMoveTargetEnd:
.ENDS

; A supplies the enemy ID with bit 7 set.
.BANK 1 SLOT 0
.ORG $43EB
.SECTION "MoveEnemyById" FORCE
MoveEnemyById:
    jsr.w StepEnemyPosition
    lda.w wC1Param1
    dec a
    bne MoveEnemyByIdAt0C
    jmp.w RaiseEnemyArc
MoveEnemyByIdAt0C:
    dec a
    bne MoveEnemyByIdAt12
    jmp.w LowerEnemyArc
MoveEnemyByIdAt12:
    rts
MoveEnemyByIdEnd:
.ENDS

; Update enemy fractional coordinates using two direction bits.
.BANK 1 SLOT 0
.ORG $43FE
.SECTION "StepEnemyPosition" FORCE
StepEnemyPosition:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1TrackSigns,y
    pha
    bit.b #$01
    bne StepEnemyPositionAt13
    jsr.w AdvanceEnemyX
    bra StepEnemyPositionAt16
StepEnemyPositionAt13:
    jsr.w RetreatEnemyX
StepEnemyPositionAt16:
    pla
    bit.b #$02
    beq AdvanceEnemyY
    bra RetreatEnemyY
StepEnemyPositionEnd:
.ENDS

; Add the horizontal step and propagate carry.
.BANK 1 SLOT 0
.ORG $441B
.SECTION "AdvanceEnemyX" FORCE
AdvanceEnemyX:
    rep #$20
    lda.w wC1EnemyFracX,x
    clc
    adc.w wC1TrackStepX,y
    sta.w wC1EnemyFracX,x
    sep #$20
    lda.w wC1EnemyXHigh,x
    adc.b #$00
    sta.w wC1EnemyXHigh,x
    rts
AdvanceEnemyXEnd:
.ENDS

; Subtract the horizontal step and propagate borrow.
.BANK 1 SLOT 0
.ORG $4432
.SECTION "RetreatEnemyX" FORCE
RetreatEnemyX:
    rep #$20
    lda.w wC1EnemyFracX,x
    sec
    sbc.w wC1TrackStepX,y
    sta.w wC1EnemyFracX,x
    sep #$20
    lda.w wC1EnemyXHigh,x
    sbc.b #$00
    sta.w wC1EnemyXHigh,x
    rts
RetreatEnemyXEnd:
.ENDS

; Add the vertical step and propagate carry.
.BANK 1 SLOT 0
.ORG $4449
.SECTION "AdvanceEnemyY" FORCE
AdvanceEnemyY:
    rep #$20
    lda.w wC1EnemyFracY,x
    clc
    adc.w wC1TrackStepY,y
    sta.w wC1EnemyFracY,x
    sep #$20
    lda.w wC1EnemyYHigh,x
    adc.b #$00
    sta.w wC1EnemyYHigh,x
    rts
AdvanceEnemyYEnd:
.ENDS

; Subtract the vertical step and propagate borrow.
.BANK 1 SLOT 0
.ORG $4460
.SECTION "RetreatEnemyY" FORCE
RetreatEnemyY:
    rep #$20
    lda.w wC1EnemyFracY,x
    sec
    sbc.w wC1TrackStepY,y
    sta.w wC1EnemyFracY,x
    sep #$20
    lda.w wC1EnemyYHigh,x
    sbc.b #$00
    sta.w wC1EnemyYHigh,x
    rts
RetreatEnemyYEnd:
.ENDS

; Subtract the change in wave height from enemy Y.
.BANK 1 SLOT 0
.ORG $4477
.SECTION "RaiseEnemyArc" FORCE
RaiseEnemyArc:
    phx
    jsr.w MeasureArc
    plx
    rep #$20
    lda.w wC1EnemyY,x
    clc
    adc.w $0D64
    sta.w wC1EnemyY,x
    lda.w wC1TrackPivotX,y
    clc
    adc.w wC1TrackPivotY,y
    sta.w wC1TrackPivotX,y
    sep #$20
    phx
    jsr.w MeasureArc
    plx
    rep #$20
    lda.w wC1EnemyY,x
    sec
    sbc.w $0D64
    sta.w wC1EnemyY,x
    sep #$20
    rts
RaiseEnemyArcEnd:
.ENDS

; Add the change in wave height to enemy Y.
.BANK 1 SLOT 0
.ORG $44A8
.SECTION "LowerEnemyArc" FORCE
LowerEnemyArc:
    phx
    jsr.w MeasureArc
    plx
    rep #$20
    lda.w wC1EnemyY,x
    sec
    sbc.w $0D64
    sta.w wC1EnemyY,x
    lda.w wC1TrackPivotX,y
    clc
    adc.w wC1TrackPivotY,y
    sta.w wC1TrackPivotX,y
    sep #$20
    phx
    jsr.w MeasureArc
    plx
    rep #$20
    lda.w wC1EnemyY,x
    clc
    adc.w $0D64
    sta.w wC1EnemyY,x
    sep #$20
    rts
LowerEnemyArcEnd:
.ENDS

; 60. Replace the horizontal flip bit under the operand.
.BANK 1 SLOT 0
.ORG $44D9
.SECTION "FxSetTrackFacing" FORCE
FxSetTrackFacing:
    lda.w wC1TrackAttrs,y
    and.b #$BF
    ora.w wC1Param1
    sta.w wC1TrackAttrs,y
    rts
FxSetTrackFacingEnd:
.ENDS

; FD. Address the two pivot words as a coordinate pair.
.BANK 1 SLOT 0
.ORG $44E5
.SECTION "FxShiftPivot" FORCE
FxShiftPivot:
    rep #$20
    tya
    clc
    adc.w #$ADAA
    tax
    sep #$20
    bra AddSignedPair
FxShiftPivotEnd:
.ENDS

; C1. Select layer one scroll words.
.BANK 1 SLOT 0
.ORG $44F1
.SECTION "FxShiftBg1" FORCE
FxShiftBg1:
    ldx.w #$1011
    bra AddSignedPair
FxShiftBg1End:
.ENDS

; C2. Select layer two scroll words.
.BANK 1 SLOT 0
.ORG $44F6
.SECTION "FxShiftBg2" FORCE
FxShiftBg2:
    ldx.w #$1015
    bra AddSignedPair
FxShiftBg2End:
.ENDS

; C3. Select layer three scroll words.
.BANK 1 SLOT 0
.ORG $44FB
.SECTION "FxShiftBg3" FORCE
FxShiftBg3:
    ldx.w #$1019
FxShiftBg3End:
.ENDS

; Sign extend the two parameter bytes separately and add to adjacent words at X.
.BANK 1 SLOT 0
.ORG $44FE
.SECTION "AddSignedPair" FORCE
AddSignedPair:
    lda.w wC1Param1
    bit.b #$80
    bne AddSignedPairAt0F
    sta.w $0D64
    stz.w $0D65
    bra AddSignedPairAt17
AddSignedPairAt0F:
    sta.w $0D64
    lda.b #$FF
    sta.w $0D65
AddSignedPairAt17:
    rep #$20
    lda.w $0000,x
    clc
    adc.w $0D64
    sta.w $0000,x
    sep #$20
    lda.w wC1Param2
    bit.b #$80
    bne AddSignedPairAt34
    sta.w $0D64
    stz.w $0D65
    bra AddSignedPairAt3C
AddSignedPairAt34:
    sta.w $0D64
    lda.b #$FF
    sta.w $0D65
AddSignedPairAt3C:
    rep #$20
    lda.w $0002,x
    clc
    adc.w $0D64
    sta.w $0002,x
    sep #$20
    rts
AddSignedPairEnd:
.ENDS

; C0. Clear both scroll words of the selected layer.
.BANK 1 SLOT 0
.ORG $4549
.SECTION "FxClearScroll" FORCE
FxClearScroll:
    lda.w wC1Param1
    ldx.w #$1011
    dec a
    beq FxClearScrollAt12
    ldx.w #$1015
    dec a
    beq FxClearScrollAt12
    ldx.w #$1019
FxClearScrollAt12:
    rep #$20
    stz.w $0000,x
    stz.w $0002,x
    sep #$20
    rts
FxClearScrollEnd:
.ENDS

; 5E. Select actor or target by bit 7 and toggle record flag 10 on either side.
.BANK 1 SLOT 0
.ORG $4566
.SECTION "FxToggleActorDisplay" FORCE
FxToggleActorDisplay:
    tyx
    lda.w wC1Param1
    bit.b #$80
    beq FxToggleActorDisplayAt09
    inx
FxToggleActorDisplayAt09:
    lda.w wC1TrackActor,x
    bit.b #$80
    bne FxToggleActorDisplayAt1F
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1PartyFlags,x
    eor.b #$10
    sta.w wC1PartyFlags,x
    rts
FxToggleActorDisplayAt1F:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyFlags,x
    eor.b #$10
    sta.w wC1EnemyFlags,x
    rts
FxToggleActorDisplayEnd:
.ENDS

; 5D. Upload party tiles and prepare a target map unless status bit 1000 is set.
.BANK 1 SLOT 0
.ORG $4594
.SECTION "FxMapPartyTarget" FORCE
FxMapPartyTarget:
    ldx.w #$6600
    stx.w wC1DmaSource
    ldx.w #$0400
    stx.w wC1DmaVram
    ldx.w #$1000
    stx.w wC1DmaBytes
    lda.b #$7E
    sta.w wC1DmaBank
    jsr.w TransferBattleFrame
    jsr.w CopyTargetColors
    jsr.w ClearEnemyMap
    lda.w wC1TrackTarget,y
    and.b #$7F
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w $1140,x
    bit.b #$10
    beq FxMapPartyTargetAt33
    rts
FxMapPartyTargetAt33:
    jsr.w StampPartyTiles
    jsr.w AlignMappedParty
    jmp.w TransferCurrentEnemyMap
FxMapPartyTargetEnd:
.ENDS

; Negate target position into BG2 scroll with a further vertical decrement.
.BANK 1 SLOT 0
.ORG $45D0
.SECTION "AlignMappedParty" FORCE
AlignMappedParty:
    rep #$20
    lda.w #$0000
    sec
    sbc.w wC1PartyX,x
    sta.w wC1Bg2X
    lda.w #$0000
    sec
    sbc.w wC1PartyY,x
    dec a
    sta.w wC1Bg2Y
    sep #$20
    rts
AlignMappedPartyEnd:
.ENDS

; Write the target's four map entries at the upper left.
.BANK 1 SLOT 0
.ORG $45EA
.SECTION "StampPartyTiles" FORCE
StampPartyTiles:
    lda.w wC1PartyTile,x
    sec
    sbc.b #$40
    sta.w wC1EnemyMap
    inc a
    inc a
    sta.w $3A02
    clc
    adc.b #$1E
    sta.w $3A40
    inc a
    inc a
    sta.w $3A42
    lda.b #$24
    sta.w $3A01
    sta.w $3A03
    sta.w $3A41
    sta.w $3A43
    rts
StampPartyTilesEnd:
.ENDS

; Copy the selected OBJ palette to background palette 1.
.BANK 1 SLOT 0
.ORG $4612
.SECTION "CopyTargetColors" FORCE
CopyTargetColors:
    lda.w wC1TrackTarget,y
    phy
    rep #$20
    and.w #$007F
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0100
    tay
    sep #$20
    ldx.w #$0000
CopyTargetColorsLoop18:
    lda.w wC1Palette,y
    sta.w $CA20,x
    iny
    inx
    cpx.w #$0020
    bne CopyTargetColorsLoop18
    ply
    rts
CopyTargetColorsEnd:
.ENDS

; 5C. Replace priority bits 4..5 of the track attributes.
.BANK 1 SLOT 0
.ORG $4639
.SECTION "FxSetPriority" FORCE
FxSetPriority:
    lda.w wC1TrackAttrs,y
    and.b #$CF
    ora.w wC1Param1
    sta.w wC1TrackAttrs,y
    rts
FxSetPriorityEnd:
.ENDS

; C4. Tail-enter the first trajectory builder.
.BANK 1 SLOT 0
.ORG $4645
.SECTION "FxStartTrajectory" FORCE
FxStartTrajectory:
    jmp.w StartTimedTrajectory
FxStartTrajectoryEnd:
.ENDS

; E6. Tail-enter the second trajectory builder.
.BANK 1 SLOT 0
.ORG $4648
.SECTION "FxStartOtherTrajectory" FORCE
FxStartOtherTrajectory:
    jmp.w StartScaledTrajectory
FxStartOtherTrajectoryEnd:
.ENDS

; C5/C6. Apply independent signed displacements to the track's fractional X and Y.
.BANK 1 SLOT 0
.ORG $464B
.SECTION "FxStepTrack" FORCE
FxStepTrack:
    lda.w wC1TrackSigns,y
    pha
    bit.b #$01
    bne FxStepTrackAt0D
    jsr.w AdvanceTrackX
    bra FxStepTrackAt10
FxStepTrackAt0D:
    jsr.w RetreatTrackX
FxStepTrackAt10:
    pla
    bit.b #$02
    beq AdvanceTrackY
    bra RetreatTrackY
FxStepTrackEnd:
.ENDS

; Add X step and propagate carry through the overlapping high word.
.BANK 1 SLOT 0
.ORG $4662
.SECTION "AdvanceTrackX" FORCE
AdvanceTrackX:
    rep #$20
    lda.w wC1TrackFracX,y
    clc
    adc.w wC1TrackStepX,y
    sta.w wC1TrackFracX,y
    lda.w wC1TrackXHigh,y
    adc.w #$0000
    sta.w wC1TrackXHigh,y
    sep #$20
    rts
AdvanceTrackXEnd:
.ENDS

; Subtract X step and propagate borrow.
.BANK 1 SLOT 0
.ORG $467A
.SECTION "RetreatTrackX" FORCE
RetreatTrackX:
    rep #$20
    lda.w wC1TrackFracX,y
    sec
    sbc.w wC1TrackStepX,y
    sta.w wC1TrackFracX,y
    lda.w wC1TrackXHigh,y
    sbc.w #$0000
    sta.w wC1TrackXHigh,y
    sep #$20
    rts
RetreatTrackXEnd:
.ENDS

; Add Y step with the high word update overlapping the pivot.
.BANK 1 SLOT 0
.ORG $4692
.SECTION "AdvanceTrackY" FORCE
AdvanceTrackY:
    rep #$20
    lda.w wC1TrackFracY,y
    clc
    adc.w wC1TrackStepY,y
    sta.w wC1TrackFracY,y
    lda.w wC1TrackYHigh,y
    adc.w #$0000
    sta.w wC1TrackYHigh,y
    sep #$20
    rts
AdvanceTrackYEnd:
.ENDS

; Subtract Y step with the same overlap.
.BANK 1 SLOT 0
.ORG $46AA
.SECTION "RetreatTrackY" FORCE
RetreatTrackY:
    rep #$20
    lda.w wC1TrackFracY,y
    sec
    sbc.w wC1TrackStepY,y
    sta.w wC1TrackFracY,y
    lda.w wC1TrackYHigh,y
    sbc.w #$0000
    sta.w wC1TrackYHigh,y
    sep #$20
    rts
RetreatTrackYEnd:
.ENDS

; C7. Add old height, move, advance phase and subtract new height.
.BANK 1 SLOT 0
.ORG $46C2
.SECTION "FxStepUpperArc" FORCE
FxStepUpperArc:
    jsr.w MeasureArc
    rep #$20
    lda.w wC1TrackY,y
    clc
    adc.w $0D64
    sta.w wC1TrackY,y
    sep #$20
    jsr.w FxStepTrack
    rep #$20
    lda.w wC1TrackPivotX,y
    clc
    adc.w wC1TrackPivotY,y
    sta.w wC1TrackPivotX,y
    sep #$20
    jsr.w MeasureArc
    rep #$20
    lda.w wC1TrackY,y
    sec
    sbc.w $0D64
    sta.w wC1TrackY,y
    sep #$20
    rts
FxStepUpperArcEnd:
.ENDS

; Scale one of two E6 sample tables by amplitude and keep the product high byte.
.BANK 1 SLOT 0
.ORG $46F6
.SECTION "MeasureArc" FORCE
MeasureArc:
    rep #$20
    lda.w wC1TrackPivotX,y
    and.w #$00FF
    tax
    sep #$20
    lda.w $ADAB,y
    bit.b #$01
    bne MeasureArcAt18
    lda.l $E6BC40,x
    bra MeasureArcAt1C
MeasureArcAt18:
    lda.l $E6BD40,x
MeasureArcAt1C:
    sta.l WRMPYA
    lda.w wC1TrackAmplitude,y
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    lda.l $004217
    sta.w $0D64
    stz.w $0D65
    rts
MeasureArcEnd:
.ENDS

; C8. Move with the opposite signed change in height.
.BANK 1 SLOT 0
.ORG $472B
.SECTION "FxStepLowerArc" FORCE
FxStepLowerArc:
    jsr.w MeasureArc
    rep #$20
    lda.w wC1TrackY,y
    sec
    sbc.w $0D64
    sta.w wC1TrackY,y
    sep #$20
    jsr.w FxStepTrack
    rep #$20
    lda.w wC1TrackPivotX,y
    clc
    adc.w wC1TrackPivotY,y
    sta.w wC1TrackPivotX,y
    sep #$20
    jsr.w MeasureArc
    rep #$20
    lda.w wC1TrackY,y
    clc
    adc.w $0D64
    sta.w wC1TrackY,y
    sep #$20
    rts
FxStepLowerArcEnd:
.ENDS

; BE. Move first. Then offset the selected background by the new track position.
.BANK 1 SLOT 0
.ORG $475F
.SECTION "FxFollowTrack" FORCE
FxFollowTrack:
    jsr.w FxStepTrack
    lda.w wC1Param1
    dec a
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.w wC1Param2
    and.w #$00FF
    sec
    sbc.w wC1TrackX,y
    sta.w wC1Bg1X,x
    lda.w wC1Param3
    and.w #$00FF
    sec
    sbc.w wC1TrackY,y
    sta.w wC1Bg1Y,x
    sep #$20
    rts
FxFollowTrackEnd:
.ENDS
