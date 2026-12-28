; C1. Over twenty actors, move by distance divided by twenty
; times the excess over 25, truncated at each step.
.BANK 3 SLOT 0
.ORG $ECE9
.SECTION "AdjustPartyCaptionX" FORCE
AdjustPartyCaptionX:
    lda.b #$00
    jsr.w PartyGroupCenter
    rep #$20
    lda.b $98
    clc
    adc.w #$0100
    sta.b $98
    stz.b armyCounter
    sep #$20
    lda.b captionPartyCount
    cmp.b #$15
    bcc AdjustPartyCaptionXAt61
    rep #$20
    lda.b $98
    sec
    sbc.w wCaptionX,y
    bcs AdjustPartyCaptionXAt2B
    inc.b armyCounter
    lda.w wCaptionX,y
    sec
    sbc.b $98
AdjustPartyCaptionXAt2B:
    sta.b $70
    sep #$20
    lda.b #$14
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b $74
    sta.b armyFactor
    lda.b captionPartyCount
    sec
    sbc.b #$19
    bcs AdjustPartyCaptionXAt43
    lda.b #$00
AdjustPartyCaptionXAt43:
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    rep #$20
    lda.b armyCounter
    bne AdjustPartyCaptionXAt56
    lda.w wCaptionX,y
    clc
    adc.b armyProduct
    bra AdjustPartyCaptionXAt5C
AdjustPartyCaptionXAt56:
    lda.w wCaptionX,y
    sec
    sbc.b armyProduct
AdjustPartyCaptionXAt5C:
    sta.w wCaptionX,y
    sep #$20
AdjustPartyCaptionXAt61:
    rts
AdjustPartyCaptionXEnd:
.ENDS

; C1. Apply the same rule for enemy actors.
.BANK 3 SLOT 0
.ORG $ED4B
.SECTION "AdjustEnemyCaptionX" FORCE
AdjustEnemyCaptionX:
    lda.b #$00
    jsr.w EnemyGroupCenter
    rep #$20
    lda.b $98
    clc
    adc.w #$0100
    sta.b $98
    stz.b armyCounter
    sep #$20
    lda.b captionEnemyCount
    cmp.b #$15
    bcc AdjustEnemyCaptionXAt61
    rep #$20
    lda.b $98
    sec
    sbc.w wCaptionX,y
    bcs AdjustEnemyCaptionXAt2B
    inc.b armyCounter
    lda.w wCaptionX,y
    sec
    sbc.b $98
AdjustEnemyCaptionXAt2B:
    sta.b $70
    sep #$20
    lda.b #$14
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b $74
    sta.b armyFactor
    lda.b captionEnemyCount
    sec
    sbc.b #$19
    bcs AdjustEnemyCaptionXAt43
    lda.b #$00
AdjustEnemyCaptionXAt43:
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    rep #$20
    lda.b armyCounter
    bne AdjustEnemyCaptionXAt56
    lda.w wCaptionX,y
    clc
    adc.b armyProduct
    bra AdjustEnemyCaptionXAt5C
AdjustEnemyCaptionXAt56:
    lda.w wCaptionX,y
    sec
    sbc.b armyProduct
AdjustEnemyCaptionXAt5C:
    sta.w wCaptionX,y
    sep #$20
AdjustEnemyCaptionXAt61:
    rts
AdjustEnemyCaptionXEnd:
.ENDS

; C2. Halve byte 16 hex of the linked troop, minimum one.
.BANK 3 SLOT 0
.ORG $EDAD
.SECTION "HalvePartyTroopValue" FORCE
HalvePartyTroopValue:
    ldx.w wCaptionTroop,y
    lda.w $6F47,x
    lsr a
    bne HalvePartyTroopValueAt0B
    lda.b #$01
HalvePartyTroopValueAt0B:
    sta.w $6F47,x
    rts
HalvePartyTroopValueEnd:
.ENDS

; C2. Same rule for the opposite side.
.BANK 3 SLOT 0
.ORG $EDBC
.SECTION "HalveEnemyTroopValue" FORCE
HalveEnemyTroopValue:
    ldx.w wCaptionTroop,y
    lda.w $75D7,x
    lsr a
    bne HalveEnemyTroopValueAt0B
    lda.b #$01
HalveEnemyTroopValueAt0B:
    sta.w $75D7,x
    rts
HalveEnemyTroopValueEnd:
.ENDS

; C3. Set bits in troop byte one.
.BANK 3 SLOT 0
.ORG $EDCB
.SECTION "SetPartyTroopFlags" FORCE
SetPartyTroopFlags:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    ldx.w wCaptionTroop,y
    ora.w $6F32,x
    sta.w $6F32,x
    rts
SetPartyTroopFlagsEnd:
.ENDS

; C3. Set bits in enemy byte one.
.BANK 3 SLOT 0
.ORG $EDDB
.SECTION "SetEnemyTroopFlags" FORCE
SetEnemyTroopFlags:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    ldx.w wCaptionTroop,y
    ora.w $75C2,x
    sta.w $75C2,x
    rts
SetEnemyTroopFlagsEnd:
.ENDS

; C4. AND the current flags with the supplied mask.
.BANK 3 SLOT 0
.ORG $EDEB
.SECTION "MaskPartyTroopFlags" FORCE
MaskPartyTroopFlags:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    ldx.w wCaptionTroop,y
    and.w $6F32,x
    sta.w $6F32,x
    rts
MaskPartyTroopFlagsEnd:
.ENDS

; C4. Apply the same mask on the enemy side.
.BANK 3 SLOT 0
.ORG $EDFB
.SECTION "MaskEnemyTroopFlags" FORCE
MaskEnemyTroopFlags:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    ldx.w wCaptionTroop,y
    and.w $75C2,x
    sta.w $75C2,x
    rts
MaskEnemyTroopFlagsEnd:
.ENDS

; C5. Pass one byte into the B6E9 service.
.BANK 3 SLOT 0
.ORG $EE0B
.SECTION "SendCaptionEffect" FORCE
SendCaptionEffect:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    jsr.w PlaySecondaryCaption
    rts
SendCaptionEffectEnd:
.ENDS

; C6. Pass one byte into 31B8.
.BANK 3 SLOT 0
.ORG $EE15
.SECTION "SendArmyEffect" FORCE
SendArmyEffect:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    jsr.w RequestArmySet
    rts
SendArmyEffectEnd:
.ENDS

; C7. Copy both three-byte centers into a relative slot.
.BANK 3 SLOT 0
.ORG $EE1F
.SECTION "CloneCaptionCenter" FORCE
CloneCaptionCenter:
    sty.b armyTemp
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    clc
    adc.b armyTemp
    tax
    lda.w wCaptionCenterX,y
    sta.w wCaptionCenterX,x
    lda.w wCaptionCenterY,y
    sta.w wCaptionCenterY,x
    sep #$20
    lda.w wCaptionStepX,y
    sta.w wCaptionStepX,x
    lda.w wCaptionStepY,y
    sta.w wCaptionStepY,x
    rts
CloneCaptionCenterEnd:
.ENDS

; C8. Set X and Y center words.
.BANK 3 SLOT 0
.ORG $EE48
.SECTION "AssignCaptionCenter" FORCE
AssignCaptionCenter:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.w wCaptionCenterX,y
    lda.l CaptionBank+3,x
    sta.w wCaptionCenterY,y
    sep #$20
    rts
AssignCaptionCenterEnd:
.ENDS

; C9. Upper bound X by 0100 plus 6CC7.
.BANK 3 SLOT 0
.ORG $EE5D
.SECTION "LimitPartyCenter" FORCE
LimitPartyCenter:
    rep #$20
    lda.w $6CC7
    clc
    adc.w #$0100
    cmp.w wCaptionCenterX,y
    bcs LimitPartyCenterAt11
    sta.w wCaptionCenterX,y
LimitPartyCenterAt11:
    sep #$20
    rts
LimitPartyCenterEnd:
.ENDS

; C9. Lower bound X by 0100 plus 6CCD.
.BANK 3 SLOT 0
.ORG $EE71
.SECTION "LimitEnemyCenter" FORCE
LimitEnemyCenter:
    rep #$20
    lda.w $6CCD
    clc
    adc.w #$0100
    cmp.w wCaptionCenterX,y
    bcc LimitEnemyCenterAt11
    sta.w wCaptionCenterX,y
LimitEnemyCenterAt11:
    sep #$20
    rts
LimitEnemyCenterEnd:
.ENDS

; CA. Jump when bit zero of 7F5B is clear.
.BANK 3 SLOT 0
.ORG $EE85
.SECTION "BranchCaptionCondition" FORCE
BranchCaptionCondition:
    lda.w $7F5B
    bit.b #$01
    bne BranchCaptionConditionAt21
    lda.l CaptionCommands+4,x
    sta.b armyTemp
    stz.b armyParam
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sec
    sbc.b armyTemp
    sta.b captionCursor
    sta.w wCaptionScript,y
    sep #$20
BranchCaptionConditionAt21:
    rts
BranchCaptionConditionEnd:
.ENDS

; CB. Check port two before command 18. Cancel if AD bit seven is set.
.BANK 3 SLOT 0
.ORG $EEA7
.SECTION "TryCaptionSound" FORCE
TryCaptionSound:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.w wCaptionSound
    sta.l cpuMailboxArg
    lda.l APUIO2
    bit.b #$C0
    bne TryCaptionSoundAt3D
    jsr.w WaitArmyMailbox
    lda.b #$18
    sta.l cpuMailbox
    lda.b #$FF
    sta.b $63
    jsr.w RollArmyScale
    lda.b $63
    sta.l cpuMailboxParam
    lda.b #$80
    bit.b $AD
    beq TryCaptionSoundAt39
    lda.b #$00
    sta.l cpuMailbox
    bra TryCaptionSoundAt3D
TryCaptionSoundAt39:
    jsl.l ProcessSoundCommand
TryCaptionSoundAt3D:
    rts
TryCaptionSoundEnd:
.ENDS

; CC. Invoke EF:DB1A and refresh the layer through FDC8.
.BANK 3 SLOT 0
.ORG $EEE5
.SECTION "LoadFirstCaptionOverlay" FORCE
LoadFirstCaptionOverlay:
    jsl.l IncreaseOverlayZoom
    jsr.w PositionCaption
    rts
LoadFirstCaptionOverlayEnd:
.ENDS

; CD. Use EF:DB2B and share the layer refresh.
.BANK 3 SLOT 0
.ORG $EEED
.SECTION "LoadSecondCaptionOverlay" FORCE
LoadSecondCaptionOverlay:
    jsl.l DecreaseOverlayZoom
    jsr.w PositionCaption
    rts
LoadSecondCaptionOverlayEnd:
.ENDS

; CE, CF. Call EF:DB3C.
.BANK 3 SLOT 0
.ORG $EEF5
.SECTION "ApplyFirstCaptionOverlay" FORCE
ApplyFirstCaptionOverlay:
    jsl.l AdvanceOverlayAngle
    rts
ApplyFirstCaptionOverlayEnd:
.ENDS

; CE, CF. Call EF:DB65.
.BANK 3 SLOT 0
.ORG $EEFA
.SECTION "ApplySecondCaptionOverlay" FORCE
ApplySecondCaptionOverlay:
    jsl.l ReverseOverlayAngle
    rts
ApplySecondCaptionOverlayEnd:
.ENDS

; D0. Project a displacement at angle 96 around the current
; scroll words. Wrap the results into the scroll shadows.
.BANK 3 SLOT 0
.ORG $EEFF
.SECTION "ScrollCaptionOrbit" FORCE
ScrollCaptionOrbit:
    stz.b $80
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b $90
    stz.b $91
    rep #$20
    lda.w $0008
    sta.b $8A
    lda.w $0010
    sta.b $84
    sep #$20
    jsr.w ProjectArmyScroll
    rep #$20
    lda.b $9C
    jsr.w WrapCaptionScrollX
    lda.b $9E
    jsr.w WrapCaptionScrollY
    sep #$20
    rts
ScrollCaptionOrbitEnd:
.ENDS

; Correct one 0400 crossing and set the center to X plus 128.
.BANK 3 SLOT 0
.ORG $EF2D
.SECTION "WrapCaptionScrollX" FORCE
WrapCaptionScrollX:
    cmp.w #$0400
    bcc WrapCaptionScrollXAt14
    bit.w #$F000
    beq WrapCaptionScrollXAt10
    sec
    sbc.w #$FC00
    bra WrapCaptionScrollXAt14
WrapCaptionScrollXAt10:
    sec
    sbc.w #$0400
WrapCaptionScrollXAt14:
    sta.w $0008
    clc
    adc.w #$0080
    sta.w $0032
    rts
WrapCaptionScrollXEnd:
.ENDS

; Set the vertical center to Y plus 112.
.BANK 3 SLOT 0
.ORG $EF4C
.SECTION "WrapCaptionScrollY" FORCE
WrapCaptionScrollY:
    cmp.w #$0400
    bcc WrapCaptionScrollYAt14
    bit.w #$F000
    beq WrapCaptionScrollYAt10
    sec
    sbc.w #$FC00
    bra WrapCaptionScrollYAt14
WrapCaptionScrollYAt10:
    sec
    sbc.w #$0400
WrapCaptionScrollYAt14:
    sta.w $0010
    clc
    adc.w #$0070
    sta.w $0034
    rts
WrapCaptionScrollYEnd:
.ENDS

; D3. Add 0100 to the angle. Restore angle 96 after drawing.
; The wrap subtraction uses absolute 0200.
.BANK 3 SLOT 0
.ORG $EF6D
.SECTION "TurnCaptionHalf" FORCE
TurnCaptionHalf:
    ldx.w #$0100
AddCaptionTurn:
    rep #$20
    lda.b $96
    pha
    txa
    clc
    adc.b $96
    cmp.w #$0200
    bcc TurnCaptionHalfAt15
    sec
    sbc.w $0200
TurnCaptionHalfAt15:
    sta.b $96
    sep #$20
    jsr.w ScrollCaptionOrbit
    plx
    stx.b $96
    rts
TurnCaptionHalfEnd:
.ENDS

; D4. Adjust the other two scroll words unless A8 bit zero is
; set. Advance by 0080 and use the common projection.
.BANK 3 SLOT 0
.ORG $EF8D
.SECTION "TurnCaptionLeft" FORCE
TurnCaptionLeft:
    lda.b $A8
    bit.b #$01
    bne TurnCaptionLeftAt0D
    ldx.w $000A
    dex
    stx.w $000A
TurnCaptionLeftAt0D:
    ldx.w $000C
    dex
    dex
    stx.w $000C
    ldx.w #$0080
    bra AddCaptionTurn
TurnCaptionLeftEnd:
.ENDS

; D5. Adjust the scroll words in the other direction and add 0180.
.BANK 3 SLOT 0
.ORG $EFA7
.SECTION "TurnCaptionRight" FORCE
TurnCaptionRight:
    lda.b $A8
    bit.b #$01
    bne TurnCaptionRightAt0D
    ldx.w $000A
    inx
    stx.w $000A
TurnCaptionRightAt0D:
    ldx.w $000C
    inx
    inx
    stx.w $000C
    ldx.w #$0180
    bra AddCaptionTurn
TurnCaptionRightEnd:
.ENDS

; D1. Call 25A5.
.BANK 3 SLOT 0
.ORG $EFC1
.SECTION "RefreshCaptionView" FORCE
RefreshCaptionView:
    jsr.w BuildArmyLineMatrices
    rts
RefreshCaptionViewEnd:
.ENDS

; D2. Call EF:DB90.
.BANK 3 SLOT 0
.ORG $EFC5
.SECTION "FinishCaptionOverlay" FORCE
FinishCaptionOverlay:
    jsl.l PublishOverlayMatrices
    rts
FinishCaptionOverlayEnd:
.ENDS

; D6. Save the next address in 8249 instead of 824D.
.BANK 3 SLOT 0
.ORG $EFCA
.SECTION "CallCaptionAlternate" FORCE
CallCaptionAlternate:
    lda.b #$00
    xba
    lda.l CaptionCommands+4,x
    rep #$20
    sta.b armyTemp
    clc
    adc.b captionCursor
    sta.w wCaptionRepeat,y
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sec
    sbc.b armyTemp
    sta.b captionCursor
    sep #$20
    rts
CallCaptionAlternateEnd:
.ENDS

; D7. Return through the alternate slot.
.BANK 3 SLOT 0
.ORG $EFE9
.SECTION "ReturnCaptionAlternate" FORCE
ReturnCaptionAlternate:
    lda.b #$00
    xba
    lda.l CaptionCommands+4,x
    rep #$20
    sta.b armyTemp
    lda.w wCaptionRepeat,y
    sec
    sbc.b armyTemp
    sta.b captionCursor
    sep #$20
    rts
ReturnCaptionAlternateEnd:
.ENDS

; D8. When 7F5F is nonzero assign X = 0138.
.BANK 3 SLOT 0
.ORG $EFFF
.SECTION "FixCaptionX" FORCE
FixCaptionX:
    lda.w $7F5F
    bit.b #$FF
    beq FixCaptionXAt11
    rep #$20
    lda.w #$0138
    sta.w wCaptionX,y
    sep #$20
FixCaptionXAt11:
    rts
FixCaptionXEnd:
.ENDS
