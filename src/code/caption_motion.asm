; 04. Store the immediate word.
.BANK 3 SLOT 0
.ORG $C8A2
.SECTION "SetCaptionCounter" FORCE
SetCaptionCounter:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.w wCaptionCounter,y
    sep #$20
    rts
SetCaptionCounterEnd:
.ENDS

; 05. Use the low four bits of the actor ordinal.
.BANK 3 SLOT 0
.ORG $C8B0
.SECTION "SetCaptionOrdinal" FORCE
SetCaptionOrdinal:
    lda.b captionActors
    sec
    sbc.b captionRemaining
    and.b #$0F
    sta.w wCaptionCounter,y
    lda.b #$00
    sta.w $824C,y
    rts
SetCaptionOrdinalEnd:
.ENDS

; 06. A zero count is already done. Jump relative to FA
; when the decremented counter is nonzero.
.BANK 3 SLOT 0
.ORG $C8C0
.SECTION "LoopCaptionCounter" FORCE
LoopCaptionCounter:
    lda.l CaptionCommands+4,x
    sta.b armyTemp
    stz.b armyParam
    rep #$20
    lda.w wCaptionCounter,y
    beq LoopCaptionCounterAt20
    dec a
    sta.w wCaptionCounter,y
    beq LoopCaptionCounterAt20
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sec
    sbc.b armyTemp
    sta.b captionCursor
LoopCaptionCounterAt20:
    sep #$20
    rts
LoopCaptionCounterEnd:
.ENDS

; 07. Subtract an unsigned byte from Y.
.BANK 3 SLOT 0
.ORG $C8E3
.SECTION "RaiseCaption" FORCE
RaiseCaption:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b armyTemp
    stz.b armyParam
    rep #$20
    ldx.b captionCursor
    lda.w wCaptionY,y
    sec
    sbc.b armyTemp
    sta.w wCaptionY,y
    sep #$20
    rts
RaiseCaptionEnd:
.ENDS

; 08. Add an unsigned byte to Y.
.BANK 3 SLOT 0
.ORG $C8FD
.SECTION "LowerCaption" FORCE
LowerCaption:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b armyTemp
    stz.b armyParam
    rep #$20
    ldx.b captionCursor
    lda.w wCaptionY,y
    clc
    adc.b armyTemp
    sta.w wCaptionY,y
    sep #$20
    rts
LowerCaptionEnd:
.ENDS

; 09, 0A, BC. Subtract an unsigned byte from X.
.BANK 3 SLOT 0
.ORG $C917
.SECTION "MoveCaptionLeft" FORCE
MoveCaptionLeft:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b armyTemp
    stz.b armyParam
    rep #$20
    ldx.b captionCursor
    lda.w wCaptionX,y
    sec
    sbc.b armyTemp
    sta.w wCaptionX,y
    sep #$20
    rts
MoveCaptionLeftEnd:
.ENDS

; 09, 0A, BD. Add an unsigned byte to X.
.BANK 3 SLOT 0
.ORG $C931
.SECTION "MoveCaptionRight" FORCE
MoveCaptionRight:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b armyTemp
    stz.b armyParam
    rep #$20
    ldx.b captionCursor
    lda.w wCaptionX,y
    clc
    adc.b armyTemp
    sta.w wCaptionX,y
    sep #$20
    rts
MoveCaptionRightEnd:
.ENDS

; 0B. Copy low screen bytes and pose. Send the X high bit
; and facing to 2088. Hide an out-of-page Y at E0.
.BANK 3 SLOT 0
.ORG $C94B
.SECTION "PlaceCaptionSprite" FORCE
PlaceCaptionSprite:
    ldx.w wCaptionGraphic,y
    lda.w wCaptionY,y
    xba
    lda.w wCaptionX,y
    rep #$20
    sta.w $3E25,x
    lda.w wCaptionPose,y
    sta.w $3E27,x
    txa
    lsr a
    lsr a
    sep #$20
    sta.b $7C
    lda.w $8235,y
    sec
    sbc.b #$01
    and.b #$01
    ora.w wCaptionFacing,y
    sta.b $7D
    lda.w $8238,y
    sec
    sbc.b #$01
    and.b #$01
    beq PlaceCaptionSpriteAt38
    lda.b #$E0
    sta.w $3E26,x
PlaceCaptionSpriteAt38:
    jsr.w SetArmyObjectBits
    rts
PlaceCaptionSpriteEnd:
.ENDS

; 0C. Set the second 16-bit counter.
.BANK 3 SLOT 0
.ORG $C987
.SECTION "SetCaptionLoop" FORCE
SetCaptionLoop:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.w wCaptionLoop,y
    sep #$20
    rts
SetCaptionLoopEnd:
.ENDS

; 0D. Predecrement even for zero, then branch if nonzero.
.BANK 3 SLOT 0
.ORG $C995
.SECTION "RepeatCaptionLoop" FORCE
RepeatCaptionLoop:
    lda.l CaptionCommands+4,x
    sta.b armyTemp
    stz.b armyParam
    rep #$20
    lda.w wCaptionLoop,y
    dec a
    sta.w wCaptionLoop,y
    beq RepeatCaptionLoopAt1E
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sec
    sbc.b armyTemp
    sta.b captionCursor
RepeatCaptionLoopAt1E:
    sep #$20
    rts
RepeatCaptionLoopEnd:
.ENDS

; 0E. Compute separate direction and magnitude bytes from
; the group pivot, formation offsets and selected troop goal.
.BANK 3 SLOT 0
.ORG $C9B6
.SECTION "AimPartyCaption" FORCE
AimPartyCaption:
    ldx.b captionCursor
    stz.b armyTemp
    lda.l CaptionBank+1,x
    bit.b #$20
    beq AimPartyCaptionAt12
    lda.w wArmyPartyGroups
    dec a
    sta.b armyTemp
AimPartyCaptionAt12:
    ldx.w wCaptionPivotX
    stx.b $98
    rep #$20
    stz.b armyMetric
    lda.w wCaptionX,y
    sec
    sbc.b $98
    bcs AimPartyCaptionAt2B
    inc.b armyMetric
    lda.b $98
    sec
    sbc.w wCaptionX,y
AimPartyCaptionAt2B:
    sta.b captionStride
    sep #$20
    lda.b #$00
    xba
    lda.b armyTemp
    asl a
    tax
    lda.w $6EE3,x
    cmp.b armyMetric
    beq AimPartyCaptionAt4B
    sta.w wCaptionLeft,y
    lda.w $6EE4,x
    clc
    adc.b captionStride
    sta.w wCaptionHorizontal,y
    bra AimPartyCaptionAt75
AimPartyCaptionAt4B:
    lda.w $6EE4,x
    sec
    sbc.b captionStride
    bcs AimPartyCaptionAt6C
    lda.b captionStride
    sec
    sbc.w $6EE4,x
    sta.w wCaptionHorizontal,y
    lda.b #$00
    sta.w wCaptionLeft,y
    lda.b armyMetric
    bne AimPartyCaptionAt75
    lda.b #$01
    sta.w wCaptionLeft,y
    bra AimPartyCaptionAt75
AimPartyCaptionAt6C:
    sta.w wCaptionHorizontal,y
    lda.w $6EE3,x
    sta.w wCaptionLeft,y
AimPartyCaptionAt75:
    ldx.w wCaptionTroop,y
    lda.w wCaptionLeft,y
    cmp.w $6F44,x
    bne AimPartyCaptionAt8C
    lda.w wCaptionHorizontal,y
    clc
    adc.w $6F45,x
    sta.w wCaptionHorizontal,y
    bra AimPartyCaptionAtB0
AimPartyCaptionAt8C:
    lda.w wCaptionHorizontal,y
    cmp.w $6F45,x
    bcs AimPartyCaptionAtA6
    lda.w $6F45,x
    sec
    sbc.w wCaptionHorizontal,y
    sta.w wCaptionHorizontal,y
    lda.w $6F44,x
    sta.w wCaptionLeft,y
    bra AimPartyCaptionAtB0
AimPartyCaptionAtA6:
    lda.w wCaptionHorizontal,y
    sec
    sbc.w $6F45,x
    sta.w wCaptionHorizontal,y
AimPartyCaptionAtB0:
    lda.b #$00
    sta.w wCaptionDown,y
    lda.w $6F46,x
    sec
    sbc.w wCaptionY,y
    bcs AimPartyCaptionAtCA
    lda.w wCaptionY,y
    sec
    sbc.w $6F46,x
    sta.w wCaptionVertical,y
    bra AimPartyCaptionAtD2
AimPartyCaptionAtCA:
    sta.w wCaptionVertical,y
    lda.b #$01
    sta.w wCaptionDown,y
AimPartyCaptionAtD2:
    rts
AimPartyCaptionEnd:
.ENDS

; 0E. Use the last enemy group. The early test reads the
; party count into 2C, then ignores it.
.BANK 3 SLOT 0
.ORG $CA89
.SECTION "AimEnemyCaption" FORCE
AimEnemyCaption:
    ldx.b captionCursor
    stz.b armyTemp
    lda.l CaptionBank+1,x
    bit.b #$20
    beq AimEnemyCaptionAt12
    lda.w wArmyPartyGroups
    dec a
    sta.b armyTemp
AimEnemyCaptionAt12:
    ldx.w wCaptionPivotX
    stx.b $98
    rep #$20
    stz.b armyMetric
    lda.w wCaptionX,y
    sec
    sbc.b $98
    bcs AimEnemyCaptionAt2B
    inc.b armyMetric
    lda.b $98
    sec
    sbc.w wCaptionX,y
AimEnemyCaptionAt2B:
    sta.b captionStride
    sep #$20
    lda.b #$00
    xba
    lda.w wArmyEnemyGroups
    dec a
    asl a
    tax
    lda.w $7E70,x
    cmp.b armyMetric
    beq AimEnemyCaptionAt4D
    sta.w wCaptionLeft,y
    lda.w $7E71,x
    clc
    adc.b captionStride
    sta.w wCaptionHorizontal,y
    bra AimEnemyCaptionAt77
AimEnemyCaptionAt4D:
    lda.w $7E71,x
    sec
    sbc.b captionStride
    bcs AimEnemyCaptionAt6E
    lda.b captionStride
    sec
    sbc.w $7E71,x
    sta.w wCaptionHorizontal,y
    lda.b #$00
    sta.w wCaptionLeft,y
    lda.b armyMetric
    bne AimEnemyCaptionAt77
    lda.b #$01
    sta.w wCaptionLeft,y
    bra AimEnemyCaptionAt77
AimEnemyCaptionAt6E:
    sta.w wCaptionHorizontal,y
    lda.w $7E70,x
    sta.w wCaptionLeft,y
AimEnemyCaptionAt77:
    ldx.w wCaptionTroop,y
    lda.w wCaptionLeft,y
    cmp.w $75D4,x
    bne AimEnemyCaptionAt8E
    lda.w wCaptionHorizontal,y
    clc
    adc.w $75D5,x
    sta.w wCaptionHorizontal,y
    bra AimEnemyCaptionAtB2
AimEnemyCaptionAt8E:
    lda.w wCaptionHorizontal,y
    cmp.w $75D5,x
    bcs AimEnemyCaptionAtA8
    lda.w $75D5,x
    sec
    sbc.w wCaptionHorizontal,y
    sta.w wCaptionHorizontal,y
    lda.w $75D4,x
    sta.w wCaptionLeft,y
    bra AimEnemyCaptionAtB2
AimEnemyCaptionAtA8:
    lda.w wCaptionHorizontal,y
    sec
    sbc.w $75D5,x
    sta.w wCaptionHorizontal,y
AimEnemyCaptionAtB2:
    lda.b #$00
    sta.w wCaptionDown,y
    lda.w $75D6,x
    sec
    sbc.w wCaptionY,y
    bcs AimEnemyCaptionAtCC
    lda.w wCaptionY,y
    sec
    sbc.w $75D6,x
    sta.w wCaptionVertical,y
    bra AimEnemyCaptionAtD4
AimEnemyCaptionAtCC:
    sta.w wCaptionVertical,y
    lda.b #$01
    sta.w wCaptionDown,y
AimEnemyCaptionAtD4:
    rts
AimEnemyCaptionEnd:
.ENDS

; 0F. Step up to four pixels. When both axes have finished,
; write back troop coordinates, advance the script and count arrival.
.BANK 3 SLOT 0
.ORG $CB5E
.SECTION "MovePartyCaption" FORCE
MovePartyCaption:
    lda.l CaptionCommands+4,x
    sta.b armyTemp
    stz.b armyParam
    lda.b #$01
    sta.b captionArrived
    lda.b #$04
    sta.b captionStride
    stz.b $35
    jsr.w StepCaptionY
    jsr.w StepPartyCaptionX
    lda.b captionArrived
    cmp.b #$02
    bcc MovePartyCaptionAt47
    ldx.w wCaptionTroop,y
    rep #$20
    lda.w wCaptionX,y
    sec
    sbc.w #$0100
    sta.w wArmyPartyTroopX,x
    lda.w wCaptionY,y
    sec
    sbc.w #$0100
    sep #$20
    sta.w wArmyPartyTroopY,x
    rep #$20
    lda.b captionCursor
    clc
    adc.b armyTemp
    sta.w wCaptionScript,y
    sep #$20
    inc.b captionPartyDone
MovePartyCaptionAt47:
    jsr.w PlaceCaptionSprite
    rts
MovePartyCaptionEnd:
.ENDS

; 0F. Same movement with the enemy X limit and return count.
.BANK 3 SLOT 0
.ORG $CBA9
.SECTION "MoveEnemyCaption" FORCE
MoveEnemyCaption:
    lda.l CaptionCommands+4,x
    sta.b armyTemp
    stz.b armyParam
    lda.b #$01
    sta.b captionArrived
    lda.b #$04
    sta.b captionStride
    stz.b $35
    jsr.w StepCaptionY
    jsr.w StepEnemyCaptionX
    lda.b captionArrived
    cmp.b #$02
    bcc MoveEnemyCaptionAt47
    ldx.w wCaptionTroop,y
    rep #$20
    lda.w wCaptionX,y
    sec
    sbc.w #$0100
    sta.w wArmyEnemyTroopX,x
    lda.w wCaptionY,y
    sec
    sbc.w #$0100
    sep #$20
    sta.w wArmyEnemyTroopY,x
    rep #$20
    lda.b captionCursor
    clc
    adc.b armyTemp
    sta.w wCaptionScript,y
    sep #$20
    inc.b captionEnemyDone
MoveEnemyCaptionAt47:
    jsr.w PlaceCaptionSprite
    rts
MoveEnemyCaptionEnd:
.ENDS

; Shorten this tick's shared stride if less Y remains.
; A pending vertical step decrements the arrival counter.
.BANK 3 SLOT 0
.ORG $CBF4
.SECTION "StepCaptionY" FORCE
StepCaptionY:
    lda.w wCaptionVertical,y
    beq StepCaptionYAt2C
    dec.b captionArrived
    sec
    sbc.b captionStride
    bcs StepCaptionYAt13
    lda.w wCaptionVertical,y
    sta.b captionStride
    lda.b #$00
StepCaptionYAt13:
    sta.w wCaptionVertical,y
    lda.w wCaptionDown,y
    bne StepCaptionYAt23
    lda.w wCaptionY,y
    sec
    sbc.b captionStride
    bra StepCaptionYAt29
StepCaptionYAt23:
    lda.w wCaptionY,y
    clc
    adc.b captionStride
StepCaptionYAt29:
    sta.w wCaptionY,y
StepCaptionYAt2C:
    rts
StepCaptionYEnd:
.ENDS

; Clamp the rightward position at 01E8.
.BANK 3 SLOT 0
.ORG $CC21
.SECTION "StepPartyCaptionX" FORCE
StepPartyCaptionX:
    inc.b captionArrived
    lda.w wCaptionHorizontal,y
    beq StepPartyCaptionXAt40
    dec.b captionArrived
    sec
    sbc.b captionStride
    bcs StepPartyCaptionXAt15
    lda.w wCaptionHorizontal,y
    sta.b captionStride
    lda.b #$00
StepPartyCaptionXAt15:
    sta.w wCaptionHorizontal,y
    lda.w wCaptionLeft,y
    bne StepPartyCaptionXAt35
    rep #$20
    lda.w wCaptionX,y
    clc
    adc.b captionStride
    sta.w wCaptionX,y
    cmp.w #$01E8
    bcc StepPartyCaptionXAt40
    lda.w #$01E8
    sta.w wCaptionX,y
    bra StepPartyCaptionXAt40
StepPartyCaptionXAt35:
    rep #$20
    lda.w wCaptionX,y
    sec
    sbc.b captionStride
    sta.w wCaptionX,y
StepPartyCaptionXAt40:
    sep #$20
    rts
StepPartyCaptionXEnd:
.ENDS

; Bound the leftward position by 0100 plus 6CCB.
.BANK 3 SLOT 0
.ORG $CC64
.SECTION "StepEnemyCaptionX" FORCE
StepEnemyCaptionX:
    inc.b captionArrived
    lda.w wCaptionHorizontal,y
    beq StepEnemyCaptionXAt4C
    dec.b captionArrived
    sec
    sbc.b captionStride
    bcs StepEnemyCaptionXAt15
    lda.w wCaptionHorizontal,y
    sta.b captionStride
    lda.b #$00
StepEnemyCaptionXAt15:
    sta.w wCaptionHorizontal,y
    lda.w wCaptionLeft,y
    bne StepEnemyCaptionXAt2A
    rep #$20
    lda.w wCaptionX,y
    clc
    adc.b captionStride
    sta.w wCaptionX,y
    bra StepEnemyCaptionXAt4C
StepEnemyCaptionXAt2A:
    rep #$20
    lda.w $6CCB
    clc
    adc.w #$0100
    sta.b armyTotal
    lda.w wCaptionX,y
    sec
    sbc.b captionStride
    sta.w wCaptionX,y
    bit.w #$8000
    bne StepEnemyCaptionXAt47
    cmp.b armyTotal
    bcs StepEnemyCaptionXAt4C
StepEnemyCaptionXAt47:
    lda.b armyTotal
    sta.w wCaptionX,y
StepEnemyCaptionXAt4C:
    sep #$20
    rts
StepEnemyCaptionXEnd:
.ENDS

; 10. Use an absolute record offset. Count the new activation.
.BANK 3 SLOT 0
.ORG $CCB3
.SECTION "ActivateAbsoluteCaption" FORCE
ActivateAbsoluteCaption:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    tay
    sep #$20
    lda.w wCaptionFlags,y
    bit.b #$01
    bne ActivateAbsoluteCaptionAt19
    ora.b #$01
    sta.w wCaptionFlags,y
    inc.b captionActors
ActivateAbsoluteCaptionAt19:
    rts
ActivateAbsoluteCaptionEnd:
.ENDS

; 11. Clear bit zero. Limit remaining actors to the active count.
.BANK 3 SLOT 0
.ORG $CCCD
.SECTION "StopAbsoluteCaption" FORCE
StopAbsoluteCaption:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    tay
    sep #$20
    lda.w wCaptionFlags,y
    bit.b #$01
    beq StopAbsoluteCaptionAt21
    and.b #$FE
    sta.w wCaptionFlags,y
    dec.b captionActors
    lda.b captionActors
    cmp.b captionRemaining
    bcs StopAbsoluteCaptionAt21
    dec.b captionRemaining
StopAbsoluteCaptionAt21:
    rts
StopAbsoluteCaptionEnd:
.ENDS

; 12. Jump to the operand while BD is below BC.
.BANK 3 SLOT 0
.ORG $CCEF
.SECTION "AwaitPartyCaptions" FORCE
AwaitPartyCaptions:
    lda.b captionPartyDone
    cmp.b captionPartyCount
    bcs AwaitPartyCaptionsAt1D
BranchToCaptionTarget:
    lda.l CaptionCommands+4,x
    sta.b armyTemp
    stz.b armyParam
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sec
    sbc.b armyTemp
    sta.b captionCursor
    sep #$20
AwaitPartyCaptionsAt1D:
    rts
AwaitPartyCaptionsEnd:
.ENDS

; 12. Check BF against BE before sharing the jump.
.BANK 3 SLOT 0
.ORG $CD0D
.SECTION "AwaitEnemyCaptions" FORCE
AwaitEnemyCaptions:
    lda.b captionEnemyDone
    cmp.b captionEnemyCount
    bcc BranchToCaptionTarget
    rts
AwaitEnemyCaptionsEnd:
.ENDS

; 13. Pick the center, leader or an outer group. An unavailable
; leader sets the Y pivot to 0170 and selects the first group.
.BANK 3 SLOT 0
.ORG $CD14
.SECTION "AnchorPartyCaption" FORCE
AnchorPartyCaption:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    bit.b #$80
    bne UsePartyMidpoint
    bit.b #$10
    bne AnchorPartyCaptionAt16
    bit.b #$20
    bne AnchorPartyCaptionAt5D
AnchorPartyCaptionLoop12:
    lda.b #$00
    bra AnchorPartyCaptionAt61
AnchorPartyCaptionAt16:
    lda.w wArmyPartyTroop
    bit.b #$E0
    beq UsePartyLeaderPosition
    ldx.w #$0170
    stx.w wCaptionPivotY
    bra AnchorPartyCaptionLoop12
UsePartyLeaderPosition:
    lda.w wArmyPartyTroopY
    sta.w wCaptionY,y
    lda.b #$01
    sta.w $8238,y
    lda.w wArmyPartyTroopX
    sta.w wCaptionX,y
    lda.w $6F3F
    clc
    adc.b #$01
    sta.w $8235,y
    bra AnchorPartyCaptionAt77
UsePartyMidpoint:
    lda.b #$00
    jsr.w PartyGroupCenter
    ldx.b $98
    stx.b armyTemp
    lda.w wArmyPartyGroups
    dec a
    jsr.w PartyGroupCenter
    rep #$20
    lda.b $98
    clc
    adc.b armyTemp
    lsr a
    bra AnchorPartyCaptionAt68
    sep #$20
AnchorPartyCaptionAt5D:
    lda.w wArmyPartyGroups
    dec a
AnchorPartyCaptionAt61:
    jsr.w PartyGroupCenter
    rep #$20
    lda.b $98
AnchorPartyCaptionAt68:
    clc
    adc.w #$0100
    sta.w wCaptionX,y
    lda.w wCaptionPivotY
    sta.w wCaptionY,y
    sep #$20
AnchorPartyCaptionAt77:
    rts
AnchorPartyCaptionEnd:
.ENDS

; 13. Use the enemy leader and group resolver.
.BANK 3 SLOT 0
.ORG $CD8C
.SECTION "AnchorEnemyCaption" FORCE
AnchorEnemyCaption:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    bit.b #$80
    bne UseEnemyMidpoint
    bit.b #$10
    bne AnchorEnemyCaptionAt16
    bit.b #$20
    bne AnchorEnemyCaptionAt5D
AnchorEnemyCaptionLoop12:
    lda.b #$00
    bra AnchorEnemyCaptionAt61
AnchorEnemyCaptionAt16:
    lda.w wArmyEnemyTroop
    bit.b #$E0
    beq UseEnemyLeaderPosition
    ldx.w #$0170
    stx.w wCaptionPivotY
    bra AnchorEnemyCaptionLoop12
UseEnemyLeaderPosition:
    lda.w wArmyEnemyTroopY
    sta.w wCaptionY,y
    lda.b #$01
    sta.w $8238,y
    lda.w wArmyEnemyTroopX
    sta.w wCaptionX,y
    lda.w $75CF
    clc
    adc.b #$01
    sta.w $8235,y
    bra AnchorEnemyCaptionAt77
UseEnemyMidpoint:
    lda.b #$00
    jsr.w EnemyGroupCenter
    ldx.b $98
    stx.b armyTemp
    lda.w wArmyEnemyGroups
    dec a
    jsr.w EnemyGroupCenter
    rep #$20
    lda.b $98
    clc
    adc.b armyTemp
    lsr a
    bra AnchorEnemyCaptionAt68
    sep #$20
AnchorEnemyCaptionAt5D:
    lda.w wArmyEnemyGroups
    dec a
AnchorEnemyCaptionAt61:
    jsr.w EnemyGroupCenter
    rep #$20
    lda.b $98
AnchorEnemyCaptionAt68:
    clc
    adc.w #$0100
    sta.w wCaptionX,y
    lda.w wCaptionPivotY
    sta.w wCaptionY,y
    sep #$20
AnchorEnemyCaptionAt77:
    rts
AnchorEnemyCaptionEnd:
.ENDS
