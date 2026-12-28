; 68. Subtract an unsigned byte from Y.
.BANK 1 SLOT 0
.ORG $4D61
.SECTION "FxUp" FORCE
FxUp:
    lda.w wC1Param1
    sta.w $0D64
    stz.w $0D65
    rep #$20
    lda.w wC1TrackY,y
    sec
    sbc.w $0D64
    sta.w wC1TrackY,y
    sep #$20
    rts
FxUpEnd:
.ENDS

; 69. Add an unsigned byte to Y.
.BANK 1 SLOT 0
.ORG $4D79
.SECTION "FxDown" FORCE
FxDown:
    lda.w wC1Param1
    sta.w $0D64
    stz.w $0D65
    rep #$20
    lda.w wC1TrackY,y
    clc
    adc.w $0D64
    sta.w wC1TrackY,y
    sep #$20
    rts
FxDownEnd:
.ENDS

; 6C. Move up then add the second byte to X.
.BANK 1 SLOT 0
.ORG $4D91
.SECTION "FxUpRight" FORCE
FxUpRight:
    jsr.w FxUp
    lda.w wC1Param2
    bra FxRightAt03
FxUpRightEnd:
.ENDS

; 6D. Move up then subtract the second byte from X.
.BANK 1 SLOT 0
.ORG $4D99
.SECTION "FxUpLeft" FORCE
FxUpLeft:
    jsr.w FxUp
    lda.w wC1Param2
    bra FxLeftAt03
FxUpLeftEnd:
.ENDS

; 6E. Move down then right.
.BANK 1 SLOT 0
.ORG $4DA1
.SECTION "FxDownRight" FORCE
FxDownRight:
    jsr.w FxDown
    lda.w wC1Param2
    bra FxRightAt03
FxDownRightEnd:
.ENDS

; 6F. Move down then left.
.BANK 1 SLOT 0
.ORG $4DA9
.SECTION "FxDownLeft" FORCE
FxDownLeft:
    jsr.w FxDown
    lda.w wC1Param2
    bra FxLeftAt03
FxDownLeftEnd:
.ENDS

; 6A. Add an unsigned byte to X.
.BANK 1 SLOT 0
.ORG $4DB1
.SECTION "FxRight" FORCE
FxRight:
    lda.w wC1Param1
FxRightAt03:
    sta.w $0D64
    stz.w $0D65
    rep #$20
    lda.w wC1TrackX,y
    clc
    adc.w $0D64
    sta.w wC1TrackX,y
    sep #$20
    rts
FxRightEnd:
.ENDS

; 6B. Subtract an unsigned byte from X.
.BANK 1 SLOT 0
.ORG $4DC9
.SECTION "FxLeft" FORCE
FxLeft:
    lda.w wC1Param1
FxLeftAt03:
    sta.w $0D64
    stz.w $0D65
    rep #$20
    lda.w wC1TrackX,y
    sec
    sbc.w $0D64
    sta.w wC1TrackX,y
    sep #$20
    rts
FxLeftEnd:
.ENDS

; 0E. Move right for ordinary enemy targets, otherwise left.
.BANK 1 SLOT 0
.ORG $4DE1
.SECTION "FxForward" FORCE
FxForward:
    jsr.w ClassifyFacingTarget
    bit.b #$80
    bne FxForwardAt0C
    lda.w wC1Param1
    bra FxLeftAt03
FxForwardAt0C:
    lda.w wC1Param1
    bra FxRightAt03
FxForwardEnd:
.ENDS

; 0F. Reverse the forward displacement.
.BANK 1 SLOT 0
.ORG $4DF2
.SECTION "FxBackward" FORCE
FxBackward:
    jsr.w ClassifyFacingTarget
    bit.b #$80
    bne FxBackwardAt0C
    lda.w wC1Param1
    bra FxRightAt03
FxBackwardAt0C:
    lda.w wC1Param1
    bra FxLeftAt03
FxBackwardEnd:
.ENDS

; 10. Move up then choose X sign from the target.
.BANK 1 SLOT 0
.ORG $4E03
.SECTION "FxUpForward" FORCE
FxUpForward:
    jsr.w FxUp
FxUpForwardLoop03:
    jsr.w ClassifyFacingTarget
    bit.b #$80
    bne FxUpForwardAt0F
    lda.w wC1Param2
    bra FxLeftAt03
FxUpForwardAt0F:
    lda.w wC1Param2
    bra FxRightAt03
FxUpForwardEnd:
.ENDS

; 11. Move up and reverse the X sign.
.BANK 1 SLOT 0
.ORG $4E17
.SECTION "FxUpBackward" FORCE
FxUpBackward:
    jsr.w FxUp
FxUpBackwardLoop03:
    jsr.w ClassifyFacingTarget
    bit.b #$80
    bne FxUpBackwardAt0F
    lda.w wC1Param2
    bra FxRightAt03
FxUpBackwardAt0F:
    lda.w wC1Param2
    bra FxLeftAt03
FxUpBackwardEnd:
.ENDS

; 12. Move down then use the forward branch.
.BANK 1 SLOT 0
.ORG $4E2B
.SECTION "FxDownForward" FORCE
FxDownForward:
    jsr.w FxDown
    bra FxUpForwardLoop03
FxDownForwardEnd:
.ENDS

; 13. Move down then use the reverse branch.
.BANK 1 SLOT 0
.ORG $4E30
.SECTION "FxDownBackward" FORCE
FxDownBackward:
    jsr.w FxDown
    bra FxUpBackwardLoop03
FxDownBackwardEnd:
.ENDS

; 0D. Toggle horizontal flip unless targeting an ordinary enemy.
.BANK 1 SLOT 0
.ORG $4E35
.SECTION "FxFaceTarget" FORCE
FxFaceTarget:
    jsr.w ClassifyFacingTarget
    bit.b #$80
    beq FxFaceTargetAt08
    rts
FxFaceTargetAt08:
    lda.w wC1TrackAttrs,y
    eor.b #$40
    sta.w wC1TrackAttrs,y
    rts
FxFaceTargetEnd:
.ENDS

; Return a negative value only for enemies without special layout bits.
.BANK 1 SLOT 0
.ORG $4E46
.SECTION "ClassifyFacingTarget" FORCE
ClassifyFacingTarget:
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne ClassifyFacingTargetAt08
    rts
ClassifyFacingTargetAt08:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyLayout,x
    bit.b #$30
    bne ClassifyFacingTargetAt18
    lda.b #$81
    rts
ClassifyFacingTargetAt18:
    lda.b #$00
    rts
ClassifyFacingTargetEnd:
.ENDS

; 97. Save PC+3 in the track's sole return word before replacing PC.
.BANK 1 SLOT 0
.ORG $4E61
.SECTION "FxCall" FORCE
FxCall:
    rep #$20
    lda.w wC1TrackPc,y
    inc a
    inc a
    inc a
    sta.w wC1TrackReturn,y
    lda.w wC1Param1
    sta.w wC1TrackPc,y
    sep #$20
    rts
FxCallEnd:
.ENDS

; 99. Copy three parameters to the C6 command area subject to the request mask.
.BANK 1 SLOT 0
.ORG $4E75
.SECTION "FxSendCommand" FORCE
FxSendCommand:
    lda.w wBattleRequest
    bit.b #$22
    beq FxSendCommandAt08
    rts
FxSendCommandAt08:
    lda.w wC1Param1
    sta.w wSoundCommand
    lda.w wC1Param2
    sta.w wSoundArgument
    lda.w wC1Param3
    sta.w wC1CommandPan
    jsl.l ProcessSoundCommand
    rts
FxSendCommandEnd:
.ENDS

; 9B. Jump to parameters 2..3 if the weapon class matches.
.BANK 1 SLOT 0
.ORG $4E94
.SECTION "FxBranchOnWeapon" FORCE
FxBranchOnWeapon:
    lda.w wC1TrackWeapon,y
    cmp.w wC1Param1
    beq FxBranchOnWeaponAt09
    rts
FxBranchOnWeaponAt09:
    stz.w wC1CommandLength
    rep #$20
    lda.w wC1Param2
    sta.w wC1TrackPc,y
    sep #$20
    rts
FxBranchOnWeaponEnd:
.ENDS

; 98. Restore the saved track PC without automatic advance.
.BANK 1 SLOT 0
.ORG $4EAB
.SECTION "FxResume" FORCE
FxResume:
    rep #$20
    lda.w wC1TrackReturn,y
    sta.w wC1TrackPc,y
    sep #$20
    rts
FxResumeEnd:
.ENDS

; 17. Load the first countdown byte.
.BANK 1 SLOT 0
.ORG $4EB6
.SECTION "FxSetTimer" FORCE
FxSetTimer:
    lda.w wC1Param1
    sta.w wC1TrackCounter,y
    rts
FxSetTimerEnd:
.ENDS

; 16. Search the result list for the target index, using zero if absent.
.BANK 1 SLOT 0
.ORG $4EBD
.SECTION "FxDelayByResult" FORCE
FxDelayByResult:
    stz.w $0D64
    lda.w wC1Results
    cmp.b #$00
    beq SetScaledDelay
    sta.w $0D6F
    ldx.w #$0000
FxDelayByResultLoop10:
    lda.w wC1TrackTarget,y
    cmp.w wC1ResultTarget,x
    beq SetScaledDelay
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    inc.w $0D64
    dec.w $0D6F
    bne FxDelayByResultLoop10
    stz.w $0D64
FxDelayByResultEnd:
.ENDS

; Set counter to the low byte of index times parameter plus one.
.BANK 1 SLOT 0
.ORG $4EEA
.SECTION "SetScaledDelay" FORCE
SetScaledDelay:
    lda.w $0D64
    sta.l WRMPYA
    lda.w wC1Param1
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    lda.l RDMPYL
    inc a
    sta.w wC1TrackCounter,y
    rts
SetScaledDelayEnd:
.ENDS

; 32. Use the participant list index, falling back to zero.
.BANK 1 SLOT 0
.ORG $4F04
.SECTION "FxDelayByActor" FORCE
FxDelayByActor:
    stz.w $0D64
    lda.w wBattlePacketCount
    cmp.b #$00
    beq SetScaledDelay
    sta.w $0D6F
    ldx.w #$0000
FxDelayByActorLoop10:
    lda.w wC1TrackActor,y
    cmp.w wBattlePacketActor,x
    beq SetScaledDelay
    inx
    inc.w $0D64
    dec.w $0D6F
    bne FxDelayByActorLoop10
    stz.w $0D64
    bra SetScaledDelay
FxDelayByActorEnd:
.ENDS

; 14. Use the low target nibble for the scaled delay.
.BANK 1 SLOT 0
.ORG $4F2A
.SECTION "FxDelayBySlot" FORCE
FxDelayBySlot:
    lda.w wC1TrackTarget,y
    and.b #$0F
    sta.w $0D64
    bra SetScaledDelay
FxDelayBySlotEnd:
.ENDS

; 15. Initialize the second counter from the result count.
.BANK 1 SLOT 0
.ORG $4F34
.SECTION "FxLoopResults" FORCE
FxLoopResults:
    lda.w wC1Results
    sta.w wC1TrackLoopCount,y
    rts
FxLoopResultsEnd:
.ENDS

; 18. Initialize the second counter directly.
.BANK 1 SLOT 0
.ORG $4F3B
.SECTION "FxSetLoopCount" FORCE
FxSetLoopCount:
    lda.w wC1Param1
    sta.w wC1TrackLoopCount,y
    rts
FxSetLoopCountEnd:
.ENDS

; 19. Decrement the timer. Hold PC until it reaches zero, then advance one.
.BANK 1 SLOT 0
.ORG $4F42
.SECTION "FxWait" FORCE
FxWait:
    tyx
    dec.w wC1TrackCounter,x
    beq FxWaitAt07
    rts
FxWaitAt07:
    lda.b #$01
    sta.w wC1CommandLength
    rts
FxWaitEnd:
.ENDS

; 1A. Decrement the second counter and jump while nonzero.
.BANK 1 SLOT 0
.ORG $4F4F
.SECTION "FxLoop" FORCE
FxLoop:
    tyx
    dec.w wC1TrackLoopCount,x
    beq FxLoopAt13
    stz.w wC1CommandLength
    rep #$20
    lda.w wC1Param1
    sta.w wC1TrackPc,y
    sep #$20
FxLoopAt13:
    rts
FxLoopEnd:
.ENDS

; AE. Set the selected track's active bit.
.BANK 1 SLOT 0
.ORG $4F63
.SECTION "FxActivateTrack" FORCE
FxActivateTrack:
    jsr.w LocateRelativeTrack
    lda.w wC1TrackControl,x
    ora.b #$80
    sta.w wC1TrackControl,x
    rts
FxActivateTrackEnd:
.ENDS

; AF. Clear the selected track's active bit.
.BANK 1 SLOT 0
.ORG $4F6F
.SECTION "FxDeactivateTrack" FORCE
FxDeactivateTrack:
    jsr.w LocateRelativeTrack
    lda.w wC1TrackControl,x
    and.b #$7F
    sta.w wC1TrackControl,x
    rts
FxDeactivateTrackEnd:
.ENDS

; 1E. Invert the track attribute high bit.
.BANK 1 SLOT 0
.ORG $4F7B
.SECTION "FxToggleVerticalFlip" FORCE
FxToggleVerticalFlip:
    lda.w wC1TrackAttrs,y
    eor.b #$80
    sta.w wC1TrackAttrs,y
    rts
FxToggleVerticalFlipEnd:
.ENDS

; 20. Invert track bit 6.
.BANK 1 SLOT 0
.ORG $4F84
.SECTION "FxToggleHorizontalFlip" FORCE
FxToggleHorizontalFlip:
    lda.w wC1TrackAttrs,y
    eor.b #$40
    sta.w wC1TrackAttrs,y
    rts
FxToggleHorizontalFlipEnd:
.ENDS

; 1F. XOR the target record attributes on either side.
.BANK 1 SLOT 0
.ORG $4F8D
.SECTION "FxToggleTargetAttributes" FORCE
FxToggleTargetAttributes:
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne FxToggleTargetAttributesAt17
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1PartyAttrs,x
    eor.w wC1Param1
    sta.w wC1PartyAttrs,x
    rts
FxToggleTargetAttributesAt17:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyAttrs,x
    eor.w wC1Param1
    sta.w wC1EnemyAttrs,x
    rts
FxToggleTargetAttributesEnd:
.ENDS

; F1. Copy actor center to the pivot.
.BANK 1 SLOT 0
.ORG $4FB4
.SECTION "FxPivotOnActor" FORCE
FxPivotOnActor:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w wC1TrackPivotX,y
    lda.w $0D66
    sta.w wC1TrackPivotY,y
    sep #$20
    rts
FxPivotOnActorEnd:
.ENDS

; F2. Copy target center to the pivot.
.BANK 1 SLOT 0
.ORG $4FCB
.SECTION "FxPivotOnTarget" FORCE
FxPivotOnTarget:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w wC1TrackPivotX,y
    lda.w $0D66
    sta.w wC1TrackPivotY,y
    sep #$20
    rts
FxPivotOnTargetEnd:
.ENDS

; F3. Store an unsigned radius in the amplitude byte.
.BANK 1 SLOT 0
.ORG $4FE2
.SECTION "FxSetRadius" FORCE
FxSetRadius:
    lda.w wC1Param1
    sta.w wC1TrackAmplitude,y
    rts
FxSetRadiusEnd:
.ENDS

; F4. Write the angle into the two bytes shared with direction flags.
.BANK 1 SLOT 0
.ORG $4FE9
.SECTION "FxSetAngle" FORCE
FxSetAngle:
    rep #$20
    lda.w wC1Param1
    sta.w wC1TrackSigns,y
    sep #$20
    rts
FxSetAngleEnd:
.ENDS

; F6. Add the operand to the radius byte.
.BANK 1 SLOT 0
.ORG $4FF4
.SECTION "FxAddRadius" FORCE
FxAddRadius:
    lda.w wC1TrackAmplitude,y
    clc
    adc.w wC1Param1
    sta.w wC1TrackAmplitude,y
    rts
FxAddRadiusEnd:
.ENDS

; F7. Wrap the angle modulo 1024.
.BANK 1 SLOT 0
.ORG $4FFF
.SECTION "FxAddAngle" FORCE
FxAddAngle:
    rep #$20
    lda.w wC1TrackSigns,y
    clc
    adc.w wC1Param1
    and.w #$03FF
    sta.w wC1TrackSigns,y
    sep #$20
    rts
FxAddAngleEnd:
.ENDS

; FB. Add radius and angle then evaluate the new position.
.BANK 1 SLOT 0
.ORG $5011
.SECTION "FxAdvanceOrbit" FORCE
FxAdvanceOrbit:
    lda.w wC1TrackAmplitude,y
    clc
    adc.w wC1Param1
    sta.w wC1TrackAmplitude,y
    rep #$20
    lda.w wC1TrackSigns,y
    clc
    adc.w wC1Param2
    and.w #$03FF
    sta.w wC1TrackSigns,y
FxAdvanceOrbitEnd:
.ENDS

; F9/FA. Use pivot, angle and radius to compute X and Y via 8B9D.
.BANK 1 SLOT 0
.ORG $502A
.SECTION "FxOrbit" FORCE
FxOrbit:
    rep #$20
    lda.w wC1TrackPivotX,y
    sta.w $1061
    lda.w wC1TrackPivotY,y
    sta.w $1063
    lda.w wC1TrackSigns,y
    sta.w $0D64
    sep #$20
    lda.w wC1TrackAmplitude,y
    sta.w $0D66
    jsr.w CalculateOrbit
    rep #$20
    lda.w $0D68
    sta.w wC1TrackX,y
    lda.w $0D6A
    sta.w wC1TrackY,y
    sep #$20
    rts
FxOrbitEnd:
.ENDS

; FF. Use the 8B53 transform with the same inputs.
.BANK 1 SLOT 0
.ORG $505A
.SECTION "FxOrbitAlternate" FORCE
FxOrbitAlternate:
    rep #$20
    lda.w wC1TrackPivotX,y
    sta.w $1061
    lda.w wC1TrackPivotY,y
    sta.w $1063
    lda.w wC1TrackSigns,y
    sta.w $0D64
    sep #$20
    lda.w wC1TrackAmplitude,y
    sta.w $0D66
    jsr.w OrbitAndFace
    rep #$20
    lda.w $0D68
    sta.w wC1TrackX,y
    lda.w $0D6A
    sta.w wC1TrackY,y
    sep #$20
    rts
FxOrbitAlternateEnd:
.ENDS

; EF/F0. Supply an extra parameter to 8E6E.
.BANK 1 SLOT 0
.ORG $508A
.SECTION "FxOrbitScaled" FORCE
FxOrbitScaled:
    rep #$20
    lda.w wC1TrackPivotX,y
    sta.w $1061
    lda.w wC1TrackPivotY,y
    sta.w $1063
    lda.w wC1TrackSigns,y
    sta.w $0D64
    sep #$20
    lda.w wC1TrackAmplitude,y
    sta.w $0D66
    lda.w wC1Param1
    sta.w $0D6C
    jsr.w CalculateEllipse
    rep #$20
    lda.w $0D68
    sta.w wC1TrackX,y
    lda.w $0D6A
    sta.w wC1TrackY,y
    sep #$20
    rts
FxOrbitScaledEnd:
.ENDS

; FC. Supply the phase word and extra parameter to 8CA7.
.BANK 1 SLOT 0
.ORG $50C0
.SECTION "FxOrbitTwoAngles" FORCE
FxOrbitTwoAngles:
    rep #$20
    lda.w wC1TrackPivotX,y
    sta.w $1061
    lda.w wC1TrackPivotY,y
    sta.w $1063
    lda.w wC1TrackStepX,y
    sta.w $1065
    lda.w wC1TrackSigns,y
    sta.w $0D64
    sep #$20
    lda.w wC1TrackAmplitude,y
    sta.w $0D66
    lda.w wC1Param1
    sta.w $0D6C
    jsr.w RotateEllipse
    rep #$20
    lda.w $0D68
    sta.w wC1TrackX,y
    lda.w $0D6A
    sta.w wC1TrackY,y
    sep #$20
    rts
FxOrbitTwoAnglesEnd:
.ENDS
