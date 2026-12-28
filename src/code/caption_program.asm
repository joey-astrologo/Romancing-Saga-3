; 26. Store at BF65 plus the operand word.
.BANK 3 SLOT 0
.ORG $D033
.SECTION "SelectOrbitMode" FORCE
SelectOrbitMode:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    tay
    sep #$20
    lda.l CaptionBank+3,x
    sta.w $BF65,y
    rts
SelectOrbitModeEnd:
.ENDS

; 27. Set both the saved and working PC to target minus length.
.BANK 3 SLOT 0
.ORG $D046
.SECTION "JumpCaption" FORCE
JumpCaption:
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
    rts
JumpCaptionEnd:
.ENDS

; 28. Copy angle, radius and projection. Coordinates of zero
; retain the current X or Y. Clear both fractions.
.BANK 3 SLOT 0
.ORG $D061
.SECTION "BeginActorOrbit" FORCE
BeginActorOrbit:
    ldx.b captionCursor
    lda.l CaptionBank+9,x
    sta.w wCaptionProjection,y
    lda.b #$00
    sta.w $8240,y
    sta.w $8243,y
    rep #$20
    lda.l CaptionBank+1,x
    sta.w wCaptionActorAngle,y
    lda.l CaptionBank+3,x
    sta.w wCaptionActorRadius,y
    lda.w wCaptionX,y
    sta.w wCaptionCenterX,y
    lda.w wCaptionY,y
    sta.w wCaptionCenterY,y
    lda.l CaptionBank+5,x
    beq BeginActorOrbitAt36
    sta.w wCaptionCenterX,y
BeginActorOrbitAt36:
    lda.l CaptionBank+7,x
    beq BeginActorOrbitAt3F
    sta.w wCaptionCenterY,y
BeginActorOrbitAt3F:
    sep #$20
    rts
BeginActorOrbitEnd:
.ENDS

; 28. Negate the starting angle and reflect the X center.
.BANK 3 SLOT 0
.ORG $D0A3
.SECTION "BeginReverseOrbit" FORCE
BeginReverseOrbit:
    jsr.w BeginActorOrbit
    rep #$20
    lda.w #$0000
    sec
    sbc.w wCaptionActorAngle,y
    sta.w wCaptionActorAngle,y
ReflectCaptionCenter:
    lda.w #$0100
    sec
    sbc.w wCaptionCenterX,y
    bcs BeginReverseOrbitAt1C
    clc
    adc.w #$0200
BeginReverseOrbitAt1C:
    sta.w wCaptionCenterX,y
    sep #$20
    rts
BeginReverseOrbitEnd:
.ENDS

; 29. Set the actor's projection byte.
.BANK 3 SLOT 0
.ORG $D0C5
.SECTION "SetActorProjection" FORCE
SetActorProjection:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.w wCaptionProjection,y
    rts
SetActorProjectionEnd:
.ENDS

; 2A. Reduce by one revolution after adding a signed step.
.BANK 3 SLOT 0
.ORG $D0CF
.SECTION "AdvanceActorAngle" FORCE
AdvanceActorAngle:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
AddActorAngle:
    clc
    adc.w wCaptionActorAngle,y
    cmp.w #$0200
    bcc AdvanceActorAngleAt20
    bit.w #$8000
    beq AdvanceActorAngleAt1C
    clc
    adc.w #$0200
    bra AdvanceActorAngleAt20
AdvanceActorAngleAt1C:
    sec
    sbc.w #$0200
AdvanceActorAngleAt20:
    sta.w wCaptionActorAngle,y
    sep #$20
    rts
AdvanceActorAngleEnd:
.ENDS

; 2A. Negate the operand before the shared addition.
.BANK 3 SLOT 0
.ORG $D0F5
.SECTION "RetreatActorAngle" FORCE
RetreatActorAngle:
    ldx.b captionCursor
    rep #$20
    lda.w #$0000
    sec
    sbc.l CaptionBank+1,x
    bra AddActorAngle
RetreatActorAngleEnd:
.ENDS

; 2B. Add the signed word to the current radius.
.BANK 3 SLOT 0
.ORG $D105
.SECTION "ChangeActorRadius" FORCE
ChangeActorRadius:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    clc
    adc.w wCaptionActorRadius,y
    sta.w wCaptionActorRadius,y
    sep #$20
    rts
ChangeActorRadiusEnd:
.ENDS

; 2C. Apply a signed horizontal displacement.
.BANK 3 SLOT 0
.ORG $D117
.SECTION "ShiftActorCenterX" FORCE
ShiftActorCenterX:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
AddActorCenterX:
    clc
    adc.w wCaptionCenterX,y
    sta.w wCaptionCenterX,y
    sep #$20
    rts
ShiftActorCenterXEnd:
.ENDS

; 2C. Negate the displacement for the enemy column.
.BANK 3 SLOT 0
.ORG $D129
.SECTION "ReverseActorCenterX" FORCE
ReverseActorCenterX:
    ldx.b captionCursor
    rep #$20
    lda.w #$0000
    sec
    sbc.l CaptionBank+1,x
    bra AddActorCenterX
ReverseActorCenterXEnd:
.ENDS

; 2D. Apply a signed vertical displacement.
.BANK 3 SLOT 0
.ORG $D139
.SECTION "ShiftActorCenterY" FORCE
ShiftActorCenterY:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    clc
    adc.w wCaptionCenterY,y
    sta.w wCaptionCenterY,y
    sep #$20
    rts
ShiftActorCenterYEnd:
.ENDS

; 2E. Pass center, radius and angle to 269E. Copy projected
; coordinates from 9C and 9E.
.BANK 3 SLOT 0
.ORG $D14B
.SECTION "ProjectActorOrbit" FORCE
ProjectActorOrbit:
    lda.w wCaptionProjection,y
    sta.b $80
    rep #$20
    lda.w wCaptionActorAngle,y
    sta.b $96
    lda.w wCaptionActorRadius,y
    sta.b $90
    lda.w wCaptionCenterX,y
    sta.b $8A
    lda.w wCaptionCenterY,y
    sta.b $84
    sep #$20
    jsr.w ProjectArmyPoint
    rep #$20
    lda.b $9C
    sta.w wCaptionX,y
    lda.b $9E
    sta.w wCaptionY,y
    sep #$20
    rts
ProjectActorOrbitEnd:
.ENDS

; 2F. Set a third 16-bit iteration counter.
.BANK 3 SLOT 0
.ORG $D17A
.SECTION "SetCaptionRepeat" FORCE
SetCaptionRepeat:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.w wCaptionRepeat,y
    sep #$20
    rts
SetCaptionRepeatEnd:
.ENDS

; 30. Predecrement. Keep jumping until zero.
.BANK 3 SLOT 0
.ORG $D188
.SECTION "RepeatCaptionBlock" FORCE
RepeatCaptionBlock:
    lda.l CaptionCommands+4,x
    sta.b armyTemp
    stz.b armyParam
    rep #$20
    lda.w wCaptionRepeat,y
    dec a
    sta.w wCaptionRepeat,y
    beq RepeatCaptionBlockAt1E
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sec
    sbc.b armyTemp
    sta.b captionCursor
RepeatCaptionBlockAt1E:
    sep #$20
    rts
RepeatCaptionBlockEnd:
.ENDS

; 31. Save next PC at 824D. This is one return slot per actor.
.BANK 3 SLOT 0
.ORG $D1A9
.SECTION "CallCaptionProgram" FORCE
CallCaptionProgram:
    lda.b #$00
    xba
    lda.l CaptionCommands+4,x
    rep #$20
    sta.b armyTemp
    clc
    adc.b captionCursor
    sta.w wCaptionReturn,y
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sec
    sbc.b armyTemp
    sta.b captionCursor
    sep #$20
    rts
CallCaptionProgramEnd:
.ENDS

; 32. Subtract the current instruction length before resuming.
.BANK 3 SLOT 0
.ORG $D1C8
.SECTION "ReturnCaptionProgram" FORCE
ReturnCaptionProgram:
    lda.b #$00
    xba
    lda.l CaptionCommands+4,x
    rep #$20
    sta.b armyTemp
    lda.w wCaptionReturn,y
    sec
    sbc.b armyTemp
    sta.b captionCursor
    sep #$20
    rts
ReturnCaptionProgramEnd:
.ENDS

; 33. Index absolute 0005 with the first parameter.
.BANK 3 SLOT 0
.ORG $D1DE
.SECTION "SetCaptionPort" FORCE
SetCaptionPort:
    ldx.b captionCursor
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    tay
    lda.l CaptionBank+2,x
    sta.w $0005,y
    rts
SetCaptionPortEnd:
.ENDS

; 34. Write the word at 0008 + twice the layer.
.BANK 3 SLOT 0
.ORG $D1F0
.SECTION "SetCaptionScrollX" FORCE
SetCaptionScrollX:
    ldx.b captionCursor
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    rep #$20
    asl a
    tay
    lda.l CaptionBank+2,x
    sta.w $0008,y
    sep #$20
    rts
SetCaptionScrollXEnd:
.ENDS

; 35. Write the word at 0010 + twice the layer.
.BANK 3 SLOT 0
.ORG $D207
.SECTION "SetCaptionScrollY" FORCE
SetCaptionScrollY:
    ldx.b captionCursor
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    rep #$20
    asl a
    tay
    lda.l CaptionBank+2,x
    sta.w $0010,y
    sep #$20
    rts
SetCaptionScrollYEnd:
.ENDS

; 36. For index one, subtract the low byte from fourteen
; sprite X values to compensate.
.BANK 3 SLOT 0
.ORG $D21E
.SECTION "ScrollCaptionX" FORCE
ScrollCaptionX:
    ldx.b captionCursor
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    sta.b armyCounter
    rep #$20
    asl a
    tay
    lda.l CaptionBank+2,x
AddCaptionScrollX:
    sta.b armyTemp
    clc
    adc.w $0008,y
    sta.w $0008,y
    sep #$20
    lda.b armyCounter
    cmp.b #$01
    bne ScrollCaptionXAt44
    lda.b #$00
    sec
    sbc.b armyTemp
    sta.b armyTemp
    ldx.w #$000E
    stx.b $30
    ldx.w #$0004
ScrollCaptionXLoop33:
    lda.w $3E25,x
    clc
    adc.b armyTemp
    sta.w $3E25,x
    inx
    inx
    inx
    inx
    dec.b $30
    bne ScrollCaptionXLoop33
ScrollCaptionXAt44:
    rts
ScrollCaptionXEnd:
.ENDS

; 36. Subtract the X delta by negating the word.
.BANK 3 SLOT 0
.ORG $D263
.SECTION "ReverseCaptionScrollX" FORCE
ReverseCaptionScrollX:
    ldx.b captionCursor
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    sta.b armyCounter
    rep #$20
    asl a
    tay
    lda.w #$0000
    sec
    sbc.l CaptionBank+2,x
    bra AddCaptionScrollX
ReverseCaptionScrollXEnd:
.ENDS

; 37. Apply the Y delta and compensate the same sprite group.
.BANK 3 SLOT 0
.ORG $D27E
.SECTION "ScrollCaptionY" FORCE
ScrollCaptionY:
    ldx.b captionCursor
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    sta.b armyCounter
    rep #$20
    asl a
    tay
    lda.l CaptionBank+2,x
    sta.b armyTemp
    clc
    adc.w $0010,y
    sta.w $0010,y
    sep #$20
    lda.b armyCounter
    cmp.b #$01
    bne ScrollCaptionYAt44
    lda.b #$00
    sec
    sbc.b armyTemp
    sta.b armyTemp
    ldx.w #$000E
    stx.b $30
    ldx.w #$0004
ScrollCaptionYLoop33:
    lda.w $3E26,x
    clc
    adc.b armyTemp
    sta.w $3E26,x
    inx
    inx
    inx
    inx
    dec.b $30
    bne ScrollCaptionYLoop33
ScrollCaptionYAt44:
    rts
ScrollCaptionYEnd:
.ENDS

; 38. Increment party completion count.
.BANK 3 SLOT 0
.ORG $D2C3
.SECTION "CountPartyArrival" FORCE
CountPartyArrival:
    inc.b captionPartyDone
    rts
CountPartyArrivalEnd:
.ENDS

; 38. Increment enemy completion count.
.BANK 3 SLOT 0
.ORG $D2C6
.SECTION "CountEnemyArrival" FORCE
CountEnemyArrival:
    inc.b captionEnemyDone
    rts
CountEnemyArrivalEnd:
.ENDS

; 39. Clear mode bit zero and actor bit seven.
.BANK 3 SLOT 0
.ORG $D2C9
.SECTION "UsePartyCommands" FORCE
UsePartyCommands:
    lda.b #$01
    trb.b armyMessageMode
    lda.w wCaptionFlags,y
    and.b #$7F
    sta.w wCaptionFlags,y
    rts
UsePartyCommandsEnd:
.ENDS

; 39. Set mode bit zero and actor bit seven.
.BANK 3 SLOT 0
.ORG $D2D6
.SECTION "UseEnemyCommands" FORCE
UseEnemyCommands:
    lda.b #$01
    tsb.b armyMessageMode
    lda.w wCaptionFlags,y
    ora.b #$80
    sta.w wCaptionFlags,y
    rts
UseEnemyCommandsEnd:
.ENDS

; 3A. Toggle pose bit 14.
.BANK 3 SLOT 0
.ORG $D2E3
.SECTION "FlipCaptionX" FORCE
FlipCaptionX:
    lda.w $8231,y
    sta.b armyTemp
    lda.b #$40
ToggleCaptionPose:
    bit.b armyTemp
    bne FlipCaptionXAt0F
    tsb.b armyTemp
    bra FlipCaptionXAt11
FlipCaptionXAt0F:
    trb.b armyTemp
FlipCaptionXAt11:
    lda.b armyTemp
    sta.w $8231,y
    rts
FlipCaptionXEnd:
.ENDS

; 3B. Toggle pose bit 15 through the common mask handler.
.BANK 3 SLOT 0
.ORG $D2FA
.SECTION "FlipCaptionY" FORCE
FlipCaptionY:
    lda.w $8231,y
    sta.b armyTemp
    lda.b #$80
    bra ToggleCaptionPose
FlipCaptionYEnd:
.ENDS

; 3C. Repeat FA rows horizontally and vertically at a 64-byte
; pitch. The first offset in the parameter block selects the origin.
.BANK 3 SLOT 0
.ORG $D303
.SECTION "StampCaptionMap" FORCE
StampCaptionMap:
    ldx.b captionCursor
    lda.b #$7F
    sta.b captionSourceBank
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    rep #$20
    asl a
    asl a
    tax
    lda.l CaptionMapTargets,x
    sta.b captionSource
    ldx.w wCaptionParameters,y
    lda.l CaptionBank,x
    clc
    adc.b captionSource
    sta.b captionSource
    lda.l CaptionBank+4,x
    sta.b armyTemp
    lda.l CaptionBank+6,x
    sta.b armyCounter
    sta.b $34
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    stx.b $30
    stx.b $36
    sep #$20
    lda.b armyCounter
    asl a
    sta.b $38
    stz.b $39
NextCaptionMapRow:
    lda.b armyTemp
    sta.b $32
    ldx.b $36
    ldy.w #$0000
StampCaptionTile:
    lda.l CaptionBank,x
    sta [captionSource],y
    inx
    iny
    lda.l CaptionBank,x
    sta [captionSource],y
    inx
    iny
    dec.b $34
    bne StampCaptionMapAt6A
    lda.b armyCounter
    sta.b $34
    ldx.b $36
StampCaptionMapAt6A:
    dec.b $32
    bne StampCaptionTile
    ldx.b $30
    dec.b $35
    beq StampCaptionMapAt80
    rep #$20
    lda.b $36
    clc
    adc.b $38
    tax
    bra StampCaptionMapAt84
    sep #$20
StampCaptionMapAt80:
    lda.b $2F
    sta.b $35
StampCaptionMapAt84:
    stx.b $36
    rep #$20
    lda.b captionSource
    clc
    adc.w #$0040
    sta.b captionSource
    sep #$20
    dec.b armyParam
    bne NextCaptionMapRow
    rts
StampCaptionMapEnd:
.ENDS

; 3C. Use the second origin, move left and set tile flip 4000.
.BANK 3 SLOT 0
.ORG $D3B2
.SECTION "MirrorCaptionMap" FORCE
MirrorCaptionMap:
    ldx.b captionCursor
    lda.b #$7F
    sta.b captionSourceBank
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    rep #$20
    asl a
    asl a
    tax
    lda.l CaptionMapTargets,x
    sta.b captionSource
    ldx.w wCaptionParameters,y
    lda.l CaptionBank+2,x
    clc
    adc.b captionSource
    sta.b captionSource
    sta.b captionSecondPtr
    lda.l CaptionBank+4,x
    sta.b armyTemp
    lda.l CaptionBank+6,x
    sta.b armyCounter
    sta.b $34
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    stx.b $30
    stx.b $36
    sep #$20
    lda.b armyCounter
    asl a
    sta.b $38
    stz.b $39
NextMirroredMapRow:
    lda.b armyTemp
    sta.b $32
    ldx.b $36
    ldy.w #$0000
StampMirroredTile:
    lda.l CaptionBank,x
    sta [captionSource],y
    inx
    iny
    lda.l CaptionBank,x
    ora.b #$40
    sta [captionSource],y
    inx
    ldy.b captionSource
    dey
    dey
    sty.b captionSource
    ldy.w #$0000
    dec.b $34
    bne MirrorCaptionMapAt76
    lda.b armyCounter
    sta.b $34
    ldx.b $36
MirrorCaptionMapAt76:
    dec.b $32
    bne StampMirroredTile
    ldx.b $30
    dec.b $35
    beq MirrorCaptionMapAt8C
    rep #$20
    lda.b $36
    clc
    adc.b $38
    tax
    bra MirrorCaptionMapAt90
    sep #$20
MirrorCaptionMapAt8C:
    lda.b $2F
    sta.b $35
MirrorCaptionMapAt90:
    stx.b $36
    rep #$20
    lda.b captionSecondPtr
    clc
    adc.w #$0040
    sta.b captionSecondPtr
    sta.b captionSource
    sep #$20
    dec.b armyParam
    bne NextMirroredMapRow
    rts
MirrorCaptionMapEnd:
.ENDS

; 3D. Select a 7F buffer and fill 0400 words through 30EE.
.BANK 3 SLOT 0
.ORG $D457
.SECTION "ClearCaptionMap" FORCE
ClearCaptionMap:
    ldx.b captionCursor
    lda.b #$7F
    sta.b captionSourceBank
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    rep #$20
    asl a
    asl a
    tax
    lda.l CaptionMapTargets,x
    sta.b captionSource
    stz.b armyCounter
    lda.w #$0400
    sta.b $30
    sep #$20
    jsr.w FillArmyWords
    rts
ClearCaptionMapEnd:
.ENDS

; 3E, 6F. Request an 0800-byte VRAM transfer from the first set.
.BANK 3 SLOT 0
.ORG $D47C
.SECTION "QueueCaptionMap" FORCE
QueueCaptionMap:
    ldx.b captionCursor
    lda.b #$7F
    sta.b captionSourceBank
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
TransferCaptionMap:
    rep #$20
    asl a
    asl a
    tax
    lda.l CaptionMapTargets,x
    sta.w $04E9
    lda.b armyCounter
    lda.l CaptionMapTargets+2,x
    sta.w $04E5
    lda.w #$0800
    sta.w $04EC
    sep #$20
    lda.b #$01
    sta.w $04E7
    lda.b #$18
    sta.w $04E8
    lda.b #$7F
    sta.w $04EB
    lda.b #$01
    tsb.w $0041
    rts
QueueCaptionMapEnd:
.ENDS

; 6B. Use the three descriptors starting at D3A6.
.BANK 3 SLOT 0
.ORG $D4BB
.SECTION "QueueAlternateCaptionMap" FORCE
QueueAlternateCaptionMap:
    ldx.b captionCursor
    lda.b #$7F
    sta.b captionSourceBank
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    rep #$20
    asl a
    asl a
    tax
    lda.l CaptionMapTargets+12,x
    sta.w $04E9
    lda.b armyCounter
    lda.l CaptionMapTargets+14,x
    sta.w $04E5
    lda.w #$0800
    sta.w $04EC
    sep #$20
    lda.b #$01
    sta.w $04E7
    lda.b #$18
    sta.w $04E8
    lda.b #$7F
    sta.w $04EB
    lda.b #$01
    tsb.w $0041
    rts
QueueAlternateCaptionMapEnd:
.ENDS

; 3F. Copy one 16-color row to both palette buffers.
.BANK 3 SLOT 0
.ORG $D4FA
.SECTION "CopyCaptionColors" FORCE
CopyCaptionColors:
    ldx.b captionCursor
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    rep #$20
    asl a
    asl a
    asl a
    asl a
    asl a
    tay
    sep #$20
    lda.b #$00
    xba
    lda.l CaptionBank+2,x
LoadCaptionColorRow:
    rep #$20
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w #$0010
    sta.b armyTemp
CopyCaptionColorsLoop27:
    lda.l $F9E4C0,x
    sta.w wCaptionPalette,y
    sta.w wCaptionBaseColors,y
    inx
    inx
    iny
    iny
    dec.b armyTemp
    bne CopyCaptionColorsLoop27
    sep #$20
    inc.b captionPaletteDirty
    rts
CopyCaptionColorsEnd:
.ENDS

; 40. Store the byte at absolute 0003.
.BANK 3 SLOT 0
.ORG $D538
.SECTION "SetCaptionModeShadow" FORCE
SetCaptionModeShadow:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.w $0003
    rts
SetCaptionModeShadowEnd:
.ENDS

; 41. Rotate both buffers from high addresses toward low.
.BANK 3 SLOT 0
.ORG $D542
.SECTION "RotateCaptionColorsLeft" FORCE
RotateCaptionColorsLeft:
    ldx.b captionCursor
    lda.l CaptionBank+3,x
    dec a
    sta.b armyTemp
    stz.b armyParam
    rep #$20
    lda.l CaptionBank+1,x
    tax
    lda.w wCaptionBaseColors,x
    sta.b armyCounter
    lda.w wCaptionPalette,x
    sta.b $30
RotateCaptionColorsLeftLoop1C:
    lda.w $39FF,x
    sta.w wCaptionBaseColors,x
    lda.w $35FF,x
    sta.w wCaptionPalette,x
    inx
    inx
    dec.b armyTemp
    bne RotateCaptionColorsLeftLoop1C
    lda.b armyCounter
    sta.w wCaptionBaseColors,x
    lda.b $30
    sta.w wCaptionPalette,x
    sep #$20
    inc.b captionPaletteDirty
    rts
RotateCaptionColorsLeftEnd:
.ENDS

; 42. Store 80AA into the paired shadow.
.BANK 3 SLOT 0
.ORG $D57F
.SECTION "SelectPartyObjectBase" FORCE
SelectPartyObjectBase:
    ldx.w #$80AA
    stx.w $0001
    rts
SelectPartyObjectBaseEnd:
.ENDS

; 42. Store 805A instead.
.BANK 3 SLOT 0
.ORG $D586
.SECTION "SelectEnemyObjectBase" FORCE
SelectEnemyObjectBase:
    ldx.w #$805A
    stx.w $0001
    rts
SelectEnemyObjectBaseEnd:
.ENDS

; 43. Replace absolute 0004.
.BANK 3 SLOT 0
.ORG $D58D
.SECTION "SetCaptionObjectShadow" FORCE
SetCaptionObjectShadow:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.w $0004
    rts
SetCaptionObjectShadowEnd:
.ENDS

; 44. Write the first local word, shared with horizontal motion.
.BANK 3 SLOT 0
.ORG $D597
.SECTION "SetCaptionLocalA" FORCE
SetCaptionLocalA:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.w wCaptionLeft,y
    sep #$20
    rts
SetCaptionLocalAEnd:
.ENDS

; 45. Write the second local word, shared with vertical motion.
.BANK 3 SLOT 0
.ORG $D5A5
.SECTION "SetCaptionLocalB" FORCE
SetCaptionLocalB:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.w wCaptionDown,y
    sep #$20
    rts
SetCaptionLocalBEnd:
.ENDS

; 67. Set the transfer pattern word.
.BANK 3 SLOT 0
.ORG $D5B3
.SECTION "SetCaptionPattern" FORCE
SetCaptionPattern:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.w wCaptionPattern,y
    sep #$20
    rts
SetCaptionPatternEnd:
.ENDS
