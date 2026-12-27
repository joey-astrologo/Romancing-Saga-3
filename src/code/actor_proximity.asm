; For wrapping maps fold the horizontal distance around the seam
; and compare in eight-pixel cells. Equality counts as outside.
.BANK 0 SLOT 0
.ORG $5BFD
.SECTION "TestWrapRadiusX" FORCE
TestWrapRadiusX:
    rep #$20
    lda.w wObjectX
    sec
    sbc.w wObjectX,y
    bmi NegatePursuitX
    lsr a
    lsr a
    cmp.w wMapColumns
    bcs FoldPositiveX
    lsr a
CheckFoldedX:
    sta.b $90
    lda.w wObjectRadius,y
    and.w #$007F
    cmp.b $90
    bcc BranchOutsideRadius
    beq BranchOutsideRadius
    bra TestWrapRadiusY
FoldPositiveX:
    lsr a
    eor.w #$FFFF
    inc a
    clc
    adc.w wMapColumns
    bra CheckFoldedX
NegatePursuitX:
    eor.w #$FFFF
    inc a
    lsr a
    lsr a
    cmp.w wMapColumns
    bcs FoldNegativeX
    lsr a
    bra CheckFoldedX
FoldNegativeX:
    lsr a
    eor.w #$FFFF
    inc a
    clc
    adc.w wMapColumns
    bra CheckFoldedX
TestWrapRadiusXEnd:
.ENDS

; Fold vertical distance using the row count.
.BANK 0 SLOT 0
.ORG $5C44
.SECTION "TestWrapRadiusY" FORCE
TestWrapRadiusY:
    rep #$20
    lda.w wObjectY
    sec
    sbc.w wObjectY,y
    bmi NegatePursuitY
    lsr a
    lsr a
    cmp.w wMapRows
    bcs FoldPositiveY
    lsr a
CheckFoldedY:
    sta.b $90
    lda.w wObjectRadius,y
    and.w #$007F
    cmp.b $90
    bcc BranchOutsideRadius
    beq BranchOutsideRadius
    jmp.w InsideActorRadius
FoldPositiveY:
    lsr a
    eor.w #$FFFF
    inc a
    clc
    adc.w wMapRows
    bra CheckFoldedY
NegatePursuitY:
    eor.w #$FFFF
    inc a
    lsr a
    lsr a
    cmp.w wMapRows
    bcs FoldNegativeY
    lsr a
    bra CheckFoldedY
FoldNegativeY:
    lsr a
    eor.w #$FFFF
    inc a
    clc
    adc.w wMapRows
    bra CheckFoldedY
BranchOutsideRadius:
    jmp.w OutsideActorRadius
TestWrapRadiusYEnd:
.ENDS

; Return carry clear without testing.
.BANK 0 SLOT 0
.ORG $5C8F
.SECTION "NoRadiusBranch" FORCE
NoRadiusBranch:
    clc
    rts
NoRadiusBranchEnd:
.ENDS

; If armed, compare actor and leader coordinates with radius * 8.
; The positive leader-side bounds include a one-pixel adjustment.
.BANK 0 SLOT 0
.ORG $5C91
.SECTION "TestActorRadius" FORCE
TestActorRadius:
    lda.w wObjectRadius,y
    beq NoRadiusBranch
    lda.w wWrapEdges
    beq TestPlainRadius
    jmp.w TestWrapRadiusX
TestPlainRadius:
    lda.w wObjectRadius,y
    rep #$20
    and.w #$007F
    asl a
    asl a
    asl a
    sta.b $90
    lda.w wObjectX,y
    clc
    adc.b $90
    cmp.w wObjectX
    bcc OutsideActorRadius
    lda.w wObjectX
    inc a
    clc
    adc.b $90
    cmp.w wObjectX,y
    bcc OutsideActorRadius
    lda.w wObjectY,y
    clc
    adc.b $90
    cmp.w wObjectY
    bcc OutsideActorRadius
    lda.w wObjectY
    inc a
    clc
    adc.b $90
    cmp.w wObjectY,y
    bcc OutsideActorRadius
TestActorRadiusEnd:
.ENDS

; Bit 7 inverts the branch. On a match replace the script cursor,
; disarm the trigger, request a new task and set carry.
.BANK 0 SLOT 0
.ORG $5CD9
.SECTION "InsideActorRadius" FORCE
InsideActorRadius:
    sep #$20
    lda.w wObjectRadius,y
    and.b #$80
    bne ContinueProximityTask
    lda.w wObjectBranch,y
    rep #$20
    and.w #$00FF
    sta.w wObjectCursor,y
    sep #$20
    lda.b #$00
    sta.w wObjectRadius,y
    inc a
    sta.w wObjectMode,y
    sec
    rts
ContinueProximityTask:
    clc
    rts
InsideActorRadiusEnd:
.ENDS

; Only branch on leaving for a negative radius byte.
.BANK 0 SLOT 0
.ORG $5CFC
.SECTION "OutsideActorRadius" FORCE
OutsideActorRadius:
    sep #$20
    lda.w wObjectRadius,y
    and.b #$80
    beq ContinueProximityTask
    lda.w wObjectBranch,y
    rep #$20
    and.w #$00FF
    sta.w wObjectCursor,y
    sep #$20
    lda.b #$00
    sta.w wObjectRadius,y
    inc a
    sta.w wObjectMode,y
    sep #$20
    sec
    rts
OutsideActorRadiusEnd:
.ENDS

; Copy leader target into 93/96. If coincident return a random
; cardinal direction.
.BANK 0 SLOT 0
.ORG $5D1F
.SECTION "AimTowardLeader" FORCE
AimTowardLeader:
    rep #$20
    lda.w wObjectX
    sta.b $93
    lda.w wObjectY
    sta.b dpMapDestination
    rep #$20
    lda.w wObjectX,y
    cmp.b $93
    bne ChoosePursuitAxis
    lda.w wObjectY,y
    cmp.b dpMapDestination
    bne ChoosePursuitAxis
    sep #$20
RandomCardinal:
    lda.b #$03
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    rts
AimTowardLeaderEnd:
.ENDS

; Roll 0..16. Eight or a zero distance on the chosen axis
; uses a random direction. Otherwise move along that axis.
.BANK 0 SLOT 0
.ORG $5D47
.SECTION "ChoosePursuitAxis" FORCE
ChoosePursuitAxis:
    sep #$20
    lda.b #$10
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    cmp.b #$08
    beq RandomCardinal
    bcc PursueVertical
    rep #$20
    lda.w wObjectX,y
    sec
    sbc.b $93
    sta.b $90
    sep #$20
    beq RandomCardinal
    bcc PursueEast
    lda.b #$02
    bra AdjustPursuitHorizontal
PursueEast:
    lda.b #$03
    bra AdjustPursuitHorizontal
PursueVertical:
    rep #$20
    lda.w wObjectY,y
    sec
    sbc.b dpMapDestination
    sta.b $90
    sep #$20
    beq RandomCardinal
    bcc PursueSouth
    lda.b #$00
    bra AdjustPursuitVertical
PursueSouth:
    lda.b #$01
ChoosePursuitAxisEnd:
.ENDS

; Reverse when wrapping shortens vertical distance. Negative
; differences are complemented without adding one.
.BANK 0 SLOT 0
.ORG $5D86
.SECTION "AdjustPursuitVertical" FORCE
AdjustPursuitVertical:
    pha
    lda.w wWrapEdges
    beq RestorePursuit
    rep #$20
    lda.b $90
    bpl CompareHalfHeight
    eor.w #$FFFF
    sta.b $90
CompareHalfHeight:
    lda.w wMapRows
    asl a
    asl a
    cmp.b $90
    sep #$20
    bcs RestorePursuit
    pla
    eor.b #$01
    rts
AdjustPursuitVerticalEnd:
.ENDS

; Apply the corresponding half-width check. Restore stacked A.
.BANK 0 SLOT 0
.ORG $5DA6
.SECTION "AdjustPursuitHorizontal" FORCE
AdjustPursuitHorizontal:
    pha
    lda.w wWrapEdges
    beq RestorePursuit
    rep #$20
    lda.b $90
    bpl CompareHalfWidth
    eor.w #$FFFF
    sta.b $90
CompareHalfWidth:
    lda.w wMapColumns
    asl a
    asl a
    cmp.b $90
    sep #$20
    bcs RestorePursuit
    pla
    eor.b #$01
    rts
RestorePursuit:
    pla
    rts
AdjustPursuitHorizontalEnd:
.ENDS

; Prefer X until columns agree, then Y. Mark completion on arrival.
.BANK 0 SLOT 0
.ORG $5DC8
.SECTION "AimAtPoint" FORCE
AimAtPoint:
    rep #$20
    lda.w wObjectX,y
    cmp.b $93
    bne ChooseTargetColumn
    lda.w wObjectY,y
    cmp.b dpMapDestination
    bne ChooseTargetRow
    sep #$20
    lda.b #$01
    sta.w wObjectMode,y
    rts
ChooseTargetColumn:
    rep #$20
    lda.w wObjectX,y
    sec
    sbc.b $93
    sta.b $90
    sep #$20
    bcc TargetEast
    lda.b #$02
    bra AdjustPursuitHorizontal
TargetEast:
    lda.b #$03
    bra AdjustPursuitHorizontal
ChooseTargetRow:
    rep #$20
    lda.w wObjectY,y
    sec
    sbc.b dpMapDestination
    sta.b $90
    sep #$20
    bcc TargetSouth
    lda.b #$00
    jmp.w AdjustPursuitVertical
TargetSouth:
    lda.b #$01
    jmp.w AdjustPursuitVertical
AimAtPointEnd:
.ENDS

; Caller unknown. Select one of the axis checks by a random draw.
.BANK 0 SLOT 0
.ORG $5E0E
.SECTION "ChooseTargetAxis" FORCE
ChooseTargetAxis:
    sep #$20
    lda.b #$10
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    cmp.b #$08
    bcc ChooseTargetRow
    bra ChooseTargetColumn
ChooseTargetAxisEnd:
.ENDS
