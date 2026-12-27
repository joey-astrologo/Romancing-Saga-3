; Shared immediate return for actors with flag 08.
.BANK 0 SLOT 0
.ORG $5584
.SECTION "IgnoreActorLanding" FORCE
IgnoreActorLanding:
    rts
IgnoreActorLandingEnd:
.ENDS

; On arrival an NPC can restore pace from its stored low nibble.
; The leader checks cell changes and object contact first.
.BANK 0 SLOT 0
.ORG $5585
.SECTION "FinishActorStep" FORCE
FinishActorStep:
    lda.w wFieldObjects,y
    and.b #$08
    bne IgnoreActorLanding
    cpy.w #$0000
    beq CheckLeadCell
    lda.w wObjectSpeeds,y
    and.b #$0F
    cmp.w wObjectPace,y
    beq TestNpcFloor
    jsr.w SetObjectPace
    lda.w wObjectStepWidth,y
    sta.w wObjectRepeat,y
TestNpcFloor:
    jmp.w ContinueFloorMotion
FinishActorStepEnd:
.ENDS

; Multiply row by width using the SNES multiplier. Suppress
; retriggering on the last processed cell.
.BANK 0 SLOT 0
.ORG $55A7
.SECTION "CheckLeadCell" FORCE
CheckLeadCell:
    phy
    lda.w wMapWidth
    sta.l WRMPYA
    rep #$20
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.l WRMPYB
    rep #$20
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    and.w #$00FF
    clc
    adc.l RDMPYL
    tay
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    cmp.w wTriggerLastX
    bne TestNewTrigger
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    cmp.w wTriggerLastY
    bne TestNewTrigger
    bra CheckLeadLayer
CheckLeadCellEnd:
.ENDS

; Cell bit 3 runs the trigger handler, remembers both coordinates
; and skips the layer/contact test this time.
.BANK 0 SLOT 0
.ORG $55E6
.SECTION "TestNewTrigger" FORCE
TestNewTrigger:
    sep #$20
    lda [dpMapCells],y
    and.b #$08
    beq UpdateTriggerPosition
    phy
    jsr.w TestFieldTrigger
    ply
    rep #$20
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    sta.w wTriggerLastX
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sta.w wTriggerLastY
    sep #$20
    bra RestoreLandingActor
TestNewTriggerEnd:
.ENDS

; Compare bits 4..5 with the saved layer and issue a layer
; change only when the gate is set.
.BANK 0 SLOT 0
.ORG $560B
.SECTION "UpdateTriggerPosition" FORCE
UpdateTriggerPosition:
    rep #$20
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    sta.w wTriggerLastX
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sta.w wTriggerLastY
CheckLeadLayer:
    sep #$20
    lda.w wMapLayerGate
    beq CheckPendingContact
    lda [dpMapCells],y
    and.b #$30
    cmp.w wMapLayerBits
    beq CheckPendingContact
    sta.w wMapLayerBits
    jsr.w RefreshMovingOverlay
UpdateTriggerPositionEnd:
.ENDS

; Zero is idle. FF clears the latch. Otherwise turn the requested
; actor, dispatch its interaction and set FF. Restore the caller's Y.
.BANK 0 SLOT 0
.ORG $5635
.SECTION "CheckPendingContact" FORCE
CheckPendingContact:
    lda.w wObjectLock
    beq RestoreLandingActor
    cmp.b #$FF
    bne TurnContactActor
    stz.w wObjectLock
    bra RestoreLandingActor
TurnContactActor:
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tay
    sep #$20
    lda.w wContactFacing
    sta.w wObjectFacing,y
    lda.b #$00
    jsr.w RequestActorAction
    lda.b #$FF
    sta.w wObjectLock
RestoreLandingActor:
    ply
CheckPendingContactEnd:
.ENDS

; Floor flag 40 can immediately schedule a unit step. A successful
; chain discards a near return with PLX to bypass the old task.
.BANK 0 SLOT 0
.ORG $565F
.SECTION "ContinueFloorMotion" FORCE
ContinueFloorMotion:
    lda.w wObjectFloorFlags,y
    bit.b #$40
    beq ApplySlopeFlags
    cpy.w #$0000
    beq ContinueLeadMotion
    lda.w wObjectHeading,y
    jsr.w StartDirectedWalk
    lda.w wObjectPhase,y
    beq ApplySlopeFlags
    lda.b #$01
    sta.w wObjectInput,y
    lda.b #$10
    sta.w wObjectTask,y
    plx
    rts
ContinueFloorMotionEnd:
.ENDS

; Convert heading to controller bits with bit 4 set, then reuse
; the lead input path. Keep the chained task only if moving.
.BANK 0 SLOT 0
.ORG $5682
.SECTION "ContinueLeadMotion" FORCE
ContinueLeadMotion:
    lda.b #$10
    sta.b $90
    lda.w wObjectHeading
    and.b #$03
    inc a
ShiftLeadDirection:
    lsr.b $90
    dec a
    bne ShiftLeadDirection
    lda.b $90
    ora.b #$10
    sta.w wMoveKeys
    phy
    jsr.w TestMovementRetry
    ply
    lda.w wObjectPhase
    beq ApplySlopeFlags
    lda.b #$01
    sta.w wObjectInput
    lda.b #$10
    sta.w wObjectTask
    plx
    rts
ContinueLeadMotionEnd:
.ENDS

; Latch flag 40. Bit 7 supplies pace and heading for a forced
; step except task 0F and actors with flag 10.
.BANK 0 SLOT 0
.ORG $56AE
.SECTION "ApplySlopeFlags" FORCE
ApplySlopeFlags:
    lda.w wObjectSlope,y
    bit.b #$40
    beq TestSlopeMotion
    lda.w wFieldObjects,y
    ora.b #$40
    sta.w wFieldObjects,y
TestSlopeMotion:
    lda.w wObjectSlope,y
    bit.b #$80
    bne TestSlopeTask
    jmp.w RestoreSlopePace
TestSlopeTask:
    lda.w wObjectTask,y
    cmp.b #$0F
    beq EndForcedMotion
    lda.w wObjectFlags,y
    bit.b #$10
    bne EndForcedMotion
    lda.w wObjectSlope,y
    lsr a
    and.b #$03
    inc a
    jsr.w SetObjectPace
    cpy.w #$0000
    beq StartLeadSlope
    lda.w wObjectSlope,y
    lsr a
    lsr a
    lsr a
    and.b #$03
    jsr.w StartDirectedWalk
    lda.w wObjectPhase,y
    beq EndForcedMotion
    lda.b #$01
    sta.w wObjectInput,y
    lda.b #$10
    sta.w wObjectTask,y
    plx
    rts
ApplySlopeFlagsEnd:
.ENDS

; Slope bits 3..4 select a simulated controller direction.
.BANK 0 SLOT 0
.ORG $5700
.SECTION "StartLeadSlope" FORCE
StartLeadSlope:
    lda.b #$10
    sta.b $90
    lda.w wObjectSlope
    lsr a
    lsr a
    lsr a
    and.b #$03
    inc a
ShiftSlopeDirection:
    lsr.b $90
    dec a
    bne ShiftSlopeDirection
    lda.b $90
    ora.b #$10
    sta.w wMoveKeys
    phy
    jsr.w TestMovementRetry
    ply
    lda.w wObjectPhase
    beq EndForcedMotion
    lda.b #$01
    sta.w wObjectInput
    lda.b #$10
    sta.w wObjectTask
    plx
EndForcedMotion:
    rts
StartLeadSlopeEnd:
.ENDS

; Bit 4 reduces nonzero pace by one.
.BANK 0 SLOT 0
.ORG $572F
.SECTION "RestoreSlopePace" FORCE
RestoreSlopePace:
    lda.w wObjectSlope,y
    bit.b #$10
    beq EndSlopePace
    lda.w wObjectPace,y
    beq EndSlopePace
    dec a
    jsr.w SetObjectPace
EndSlopePace:
    rts
RestoreSlopePaceEnd:
.ENDS

; Advance script cursor by one byte.
.BANK 0 SLOT 0
.ORG $5740
.SECTION "SkipActorOpcode" FORCE
SkipActorOpcode:
    rep #$20
    lda.w wObjectCursor,y
    inc a
    sta.w wObjectCursor,y
    sep #$20
    rts
SkipActorOpcodeEnd:
.ENDS

; Advance by two, point the temporary F8 pointer at the operand
; and return its byte. The pointer increment stays within the bank.
.BANK 0 SLOT 0
.ORG $574C
.SECTION "ReadActorParameter" FORCE
ReadActorParameter:
    rep #$20
    lda.w wObjectCursor,y
    inc a
    inc a
    sta.w wObjectCursor,y
    inc.b dpActorInstruction
    sep #$20
    lda [dpActorInstruction]
    rts
ReadActorParameterEnd:
.ENDS

; Advance by three and position the pointer at byte one.
.BANK 0 SLOT 0
.ORG $575D
.SECTION "AdvanceActorThree" FORCE
AdvanceActorThree:
    rep #$20
    lda.w wObjectCursor,y
    inc a
    inc a
    inc a
    sta.w wObjectCursor,y
    inc.b dpActorInstruction
    sep #$20
    rts
AdvanceActorThreeEnd:
.ENDS

; Advance by four and position the pointer at byte one.
.BANK 0 SLOT 0
.ORG $576D
.SECTION "AdvanceActorFour" FORCE
AdvanceActorFour:
    rep #$20
    lda.w wObjectCursor,y
    inc a
    inc a
    inc a
    inc a
    sta.w wObjectCursor,y
    inc.b dpActorInstruction
    sep #$20
    rts
AdvanceActorFourEnd:
.ENDS

; A = heading. With no override, test a direction bit in offset
; 3E. Redirect a cardinal step into one of four diagonal headings
; and limit it to one unit, or preserve the input direction.
.BANK 0 SLOT 0
.ORG $577E
.SECTION "RedirectActorHeading" FORCE
RedirectActorHeading:
    pha
    lda.w wObjectFlags,y
    and.b #$10
    bne RestoreSpecialHeading
    pla
    cmp.b #$04
    bcc TestRedirectBit
PreserveSpecialHeading:
    rts
RestoreSpecialHeading:
    pla
    rts
TestRedirectBit:
    pha
    sta.b $91
    sta.b $90
    inc.b $90
    lda.b #$80
ShiftRedirectBit:
    lsr a
    dec.b $90
    bne ShiftRedirectBit
    sta.b $90
    lda.w wObjectRedirect,y
    bit.b $90
    beq KeepActorHeading
    lda.b #$01
    sta.w wObjectInput,y
    lda.w wObjectRedirect,y
    bit.b #$80
    beq RedirectHeadingEven
    pla
    lda.b $91
    inc a
    and.b #$03
    cmp.b #$02
    bcc RedirectHeadingSeven
    lda.b #$05
    rts
RedirectHeadingSeven:
    lda.b #$07
    rts
RedirectHeadingEven:
    pla
    lda.b $91
    and.b #$01
    bne RedirectHeadingSix
    lda.b #$04
    rts
RedirectHeadingSix:
    lda.b #$06
    rts
KeepActorHeading:
    pla
    rts
RedirectActorHeadingEnd:
.ENDS

; Unless animation is frozen, count down to the next frame.
; Reload interval, wrap on frame count and set the refresh bit.
.BANK 0 SLOT 0
.ORG $57D0
.SECTION "AnimateActorStep" FORCE
AnimateActorStep:
    lda.w wObjectFlags,y
    bit.b #$04
    bne EndActorAnimation
    lda.w wObjectTimer,y
    dec a
    sta.w wObjectTimer,y
    bne EndActorAnimation
    lda.w wObjectInterval,y
    sta.w wObjectTimer,y
    lda.w wObjectAnim,y
    inc a
    cmp.w wObjectFrames,y
    beq WrapActorFrame
    bcc StoreActorFrame
WrapActorFrame:
    lda.b #$00
StoreActorFrame:
    sta.w wObjectAnim,y
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
EndActorAnimation:
    rts
AnimateActorStepEnd:
.ENDS
