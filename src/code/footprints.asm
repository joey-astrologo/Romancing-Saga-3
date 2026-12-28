; Immediate return. The object's skip flag does not itself clear C.
.BANK 0 SLOT 0
.ORG $7730
.SECTION "SkipFootprint" FORCE
SkipFootprint:
    rts
SkipFootprintEnd:
.ENDS

; Erase the old footprint, add the movement vector in pixels and
; test the proposed shape. Cache its parameters on success.
.BANK 0 SLOT 0
.ORG $7731
.SECTION "ProbeObjectStep" FORCE
ProbeObjectStep:
    lda.w wFieldObjects,y
    bit.b #$10
    bne SkipFootprint
    jsr.w EraseFootprint
    lda.w wObjectHeading,y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.w wObjectX,y
    clc
    adc.l FacingDeltas,x
    sta.b dpProposedX
    lda.w wObjectY,y
    clc
    adc.l FacingDeltas+2,x
    sta.b dpProposedY
    sep #$20
    jsr.w TestProposedFootprint
    bcs RefuseObjectStep
    lda.b dpMaskShift
    sta.w wShapeShift,y
    lda.b dpNewColumns
    sta.w wShapeColumns,y
    lda.b dpNewRows
    sta.w wShapeRows,y
    rep #$20
    lda.b dpNewShape
    sta.w wShapeOffset,y
    lda.b dpNewPlaneIndex
    sta.w wShapePlaneIndex,y
    sep #$20
    lda.w $D8FD
    bit.b #$80
    bne KeepFootprintLayer
    lda.w wTerrain
    jsr.w StampFootprint
    clc
    rts
ProbeObjectStepEnd:
.ENDS

; Maintain the actor layer when the terrain requests it.
.BANK 0 SLOT 0
.ORG $778D
.SECTION "KeepFootprintLayer" FORCE
KeepFootprintLayer:
    lda.w wObjectFlags,y
    eor.b #$C0
    jsr.w StampFootprint
    clc
    rts
KeepFootprintLayerEnd:
.ENDS

; Restore the old bits. Carry signals overlap. For non-leader slots
; test both layers and align the leader mask to the hit byte.
.BANK 0 SLOT 0
.ORG $7797
.SECTION "RefuseObjectStep" FORCE
RefuseObjectStep:
    lda.w wObjectFlags,y
    eor.b #$C0
    jsr.w StampFootprint
    cpy.w #$0000
    beq ReturnObjectBlocked
CompareContactLayer:
    lda.w wObjectFlags,y
    and.b #$C0
    beq AlignLeadContact
    sta.b dpContactLayer
    lda.w wObjectFlags
    and.b #$C0
    beq AlignLeadContact
    cmp.b dpContactLayer
    bne SignalObjectBlocked
AlignLeadContact:
    rep #$20
    lda.w wShapePlaneIndex
    cmp.b dpContactIndex
    beq CompareSameContactByte
    inc a
    cmp.b dpContactIndex
    beq CompareNextContactByte
    dec a
    dec a
    cmp.b dpContactIndex
    bne ReturnObjectBlocked
    sep #$20
    lda.b $C7
    and.w wNextContact
    bne QueueObjectContact
    bra SignalObjectBlocked
CompareNextContactByte:
    sep #$20
    lda.b dpContactMask
    and.w $D8EF
    bne QueueObjectContact
    bra SignalObjectBlocked
CompareSameContactByte:
    lda.w wNextContact
    and.b dpContactMask
    bne QueueObjectContact
ReturnObjectBlocked:
    sep #$20
SignalObjectBlocked:
    sec
    rts
RefuseObjectStepEnd:
.ENDS

; Only type one can set the pending slot at D6B6. Preserve a
; previous request. Return carry set in either case.
.BANK 0 SLOT 0
.ORG $77ED
.SECTION "QueueObjectContact" FORCE
QueueObjectContact:
    sep #$20
    lda.w wObjectFlags,y
    and.b #$03
    cmp.b #$01
    bne SignalObjectBlocked
    lda.w wObjectLock
    bne FinishContactRequest
    lda.w wObjectFacing,y
    sta.w $D6B7
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    lda.b dpLoopIndex
    sta.w wObjectLock
FinishContactRequest:
    sec
    rts
QueueObjectContactEnd:
.ENDS

; Choose a plane from bits 7..6 of A. Load the cached shape, shift
; each byte into a word and OR it into the plane at the cached index.
.BANK 0 SLOT 0
.ORG $7812
.SECTION "StampFootprint" FORCE
StampFootprint:
    and.b #$C0
    cmp.b #$40
    beq StampOnPlaneB
    rep #$20
    lda.b dpPlaneA
    sta.b dpMaskPlane
    sep #$20
    lda.b $21
    sta.b $27
    bra BeginStamp
StampOnPlaneB:
    rep #$20
    lda.b dpPlaneB
    sta.b dpMaskPlane
    sep #$20
    lda.b $24
    sta.b $27
BeginStamp:
    phy
    ldx.w wShapeOffset,y
    lda.w wShapeColumns,y
    sta.b dpMaskColumns
    lda.w wShapeRows,y
    sta.b dpMaskRowsLeft
    lda.w wShapeShift,y
    sta.b dpMaskShift
    rep #$20
    lda.w wShapePlaneIndex,y
    tay
    sep #$20
StampRow:
    phy
    lda.b dpMaskColumns
    sta.b dpMaskColumnsLeft
StampColumn:
    lda.b dpMaskShift
    sta.b dpMaskBitsLeft
    bne ShiftStamp
    lda.l romFieldLayouts+$6,x
    xba
    lda.b #$00
    xba
    inx
    bra MergeStamp
ShiftStamp:
    lda.l romFieldLayouts+$6,x
    xba
    lda.b #$00
    xba
    inx
ShiftStampBit:
    rep #$20
    asl a
    sep #$20
    dec.b dpMaskBitsLeft
    bne ShiftStampBit
MergeStamp:
    rep #$20
    ora [dpMaskPlane],y
    sta [dpMaskPlane],y
    sep #$20
    iny
    dec.b dpMaskColumnsLeft
    bne StampColumn
    rep #$20
    pla
    clc
    adc.w wPlaneStride
    tay
    sep #$20
    dec.b dpMaskRowsLeft
    bne StampRow
    ply
    rts
StampFootprintEnd:
.ENDS

; Choose a plane using the destination terrain or current layer.
; Resolve the facing-specific shape and add its origin offsets.
.BANK 0 SLOT 0
.ORG $7892
.SECTION "TestProposedFootprint" FORCE
TestProposedFootprint:
    phy
    lda.w $D8FD
    and.b #$80
    beq UseDestinationLayer
    lda.w wObjectFlags,y
    and.b #$C0
    eor.b #$C0
    bra ChooseProbePlane
UseDestinationLayer:
    lda.w wTerrain
    and.b #$C0
ChooseProbePlane:
    cmp.b #$40
    beq ProbePlaneB
    rep #$20
    lda.b dpPlaneA
    sta.b dpMaskPlane
    sep #$20
    lda.b $21
    sta.b $27
    bra ReadProposedShape
ProbePlaneB:
    rep #$20
    lda.b dpPlaneB
    sta.b dpMaskPlane
    sep #$20
    lda.b $24
    sta.b $27
ReadProposedShape:
    lda.w wObjectFacing,y
    rep #$20
    and.w #$0003
    asl a
    clc
    adc.w wShapeDirectory,y
    tax
    lda.l romFieldLayouts,x
    tax
    lda.l romFieldLayouts,x
    clc
    adc.b dpProposedX
    sta.b dpMaskX
    lda.l romFieldLayouts+$2,x
    clc
    adc.b dpProposedY
    sta.b dpMaskY
TestProposedFootprintEnd:
.ENDS

; Convert coordinates to a plane index and bit shift. Save descriptor
; fields for the successful move. Test the first overlapping word
; with AND, including bits spilling into the adjacent byte.
.BANK 0 SLOT 0
.ORG $78EB
.SECTION "ProbeFootprintCells" FORCE
ProbeFootprintCells:
    sep #$20
    jsr.w LocateFootprint
    lda.l romFieldLayouts+$4,x
    sta.b dpMaskColumns
    sta.b dpNewColumns
    lda.l romFieldLayouts+$5,x
    sta.b dpMaskRowsLeft
    sta.b dpNewRows
    stx.b dpNewShape
    sty.b dpNewPlaneIndex
ProbeMaskRow:
    phy
    lda.b dpMaskColumns
    sta.b dpMaskColumnsLeft
ProbeMaskColumn:
    lda.b dpMaskShift
    sta.b dpMaskBitsLeft
    bne ShiftProbeByte
    lda.l romFieldLayouts+$6,x
    xba
    lda.b #$00
    xba
    inx
    bra TestMaskIntersection
ShiftProbeByte:
    lda.l romFieldLayouts+$6,x
    xba
    lda.b #$00
    xba
    inx
ShiftProbeBit:
    rep #$20
    asl a
    sep #$20
    dec.b dpMaskBitsLeft
    bne ShiftProbeBit
TestMaskIntersection:
    rep #$20
    sta.b dpContactMask
    and [dpMaskPlane],y
    sep #$20
    bne FoundFootprintOverlap
    iny
    dec.b dpMaskColumnsLeft
    bne ProbeMaskColumn
    rep #$20
    pla
    clc
    adc.w wPlaneStride
    tay
    sep #$20
    dec.b dpMaskRowsLeft
    bne ProbeMaskRow
    ply
    clc
    rts
ProbeFootprintCellsEnd:
.ENDS

; Save Y at C3 for the contact search. Drop the saved row index,
; restore the actor offset and signal carry.
.BANK 0 SLOT 0
.ORG $794C
.SECTION "FoundFootprintOverlap" FORCE
FoundFootprintOverlap:
    sty.b dpContactIndex
    ply
    ply
    sec
    rts
FoundFootprintOverlapEnd:
.ENDS

; Select the actor's current plane. Apply the complement of each
; shifted shape byte with AND so unrelated bits survive.
.BANK 0 SLOT 0
.ORG $7956
.SECTION "EraseFootprint" FORCE
EraseFootprint:
    phy
    lda.w wObjectFlags,y
    and.b #$C0
    cmp.b #$80
    beq EraseFromPlaneB
    rep #$20
    lda.b dpPlaneA
    sta.b dpMaskPlane
    sep #$20
    lda.b $21
    sta.b $27
    bra BeginErase
EraseFromPlaneB:
    rep #$20
    lda.b dpPlaneB
    sta.b dpMaskPlane
    sep #$20
    lda.b $24
    sta.b $27
BeginErase:
    ldx.w wShapeOffset,y
    lda.w wShapeColumns,y
    sta.b dpMaskColumns
    lda.w wShapeRows,y
    sta.b dpMaskRowsLeft
    lda.w wShapeShift,y
    sta.b dpMaskShift
    rep #$20
    lda.w wShapePlaneIndex,y
    tay
    sep #$20
EraseRow:
    phy
    lda.b dpMaskColumns
    sta.b dpMaskColumnsLeft
EraseColumn:
    lda.b dpMaskShift
    sta.b dpMaskBitsLeft
    bne ShiftEraseByte
    lda.l romFieldLayouts+$6,x
    xba
    lda.b #$00
    xba
    inx
    bra ClearShapeBits
ShiftEraseByte:
    lda.l romFieldLayouts+$6,x
    xba
    lda.b #$00
    xba
    inx
ShiftEraseBit:
    rep #$20
    asl a
    sep #$20
    dec.b dpMaskBitsLeft
    bne ShiftEraseBit
ClearShapeBits:
    rep #$20
    eor.w #$FFFF
    and [dpMaskPlane],y
    sta [dpMaskPlane],y
    sep #$20
    iny
    dec.b dpMaskColumnsLeft
    bne EraseColumn
    rep #$20
    pla
    clc
    adc.w wPlaneStride
    tay
    sep #$20
    dec.b dpMaskRowsLeft
    bne EraseRow
    ply
    rts
EraseFootprintEnd:
.ENDS

; Wrap pixel coordinates by one map dimension. Y receives
; floor(y / 8) * stride + floor(x / 32). Shift is (x / 4) mod 8.
.BANK 0 SLOT 0
.ORG $79DC
.SECTION "LocateFootprint" FORCE
LocateFootprint:
    rep #$20
    lda.b dpMaskY
    bmi WrapNegativeY
    sec
    sbc.w wMapHeightPx
    bcc WrapFootprintX
    sta.b dpMaskY
    bra WrapFootprintX
WrapNegativeY:
    clc
    adc.w wMapHeightPx
    bcc WrapFootprintX
    sta.b dpMaskY
WrapFootprintX:
    lda.b dpMaskX
    bmi WrapNegativeX
    sec
    sbc.w wMapWidthPx
    bcc ComputePlaneOffset
    sta.b dpMaskX
    bra ComputePlaneOffset
WrapNegativeX:
    clc
    adc.w wMapWidthPx
    bcc ComputePlaneOffset
    sta.b dpMaskX
ComputePlaneOffset:
    lda.b dpMaskY
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.l WRMPYA
    lda.w wPlaneStride
    sta.l WRMPYB
    rep #$20
    lda.b dpMaskX
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.l RDMPYL
    tay
    sep #$20
    lda.b dpMaskX
    lsr a
    lsr a
    and.b #$07
    sta.b dpMaskShift
    rts
LocateFootprintEnd:
.ENDS

; A mismatch in nonzero layer bits rules out contact.
.BANK 0 SLOT 0
.ORG $7A36
.SECTION "DifferentContactLayer" FORCE
DifferentContactLayer:
    clc
    rts
DifferentContactLayerEnd:
.ENDS

; Resolve the actor shape and scan for overlap at C3 or the byte
; on either side. Inputs are the hit index and saved leader mask.
.BANK 0 SLOT 0
.ORG $7A38
.SECTION "MatchActorContact" FORCE
MatchActorContact:
    lda.w wObjectFlags,y
    and.b #$C0
    beq LocateContactActor
    sta.b dpActorLayer
    lda.w wObjectFlags
    and.b #$C0
    beq LocateContactActor
    cmp.b dpActorLayer
    bne DifferentContactLayer
LocateContactActor:
    phy
    lda.w wObjectFacing,y
    rep #$20
    and.w #$0003
    asl a
    clc
    adc.w wShapeDirectory,y
    tax
    lda.l romFieldLayouts,x
    tax
    lda.l romFieldLayouts,x
    clc
    adc.w wObjectX,y
    sta.b dpMaskX
    lda.l romFieldLayouts+$2,x
    clc
    adc.w wObjectY,y
    sta.b dpMaskY
    lda.b dpContactIndex
    inc a
    sta.b dpContactAfter
    dec a
    dec a
    sta.b dpContactBefore
    sep #$20
    lda.w wShapeShift,y
    sta.b dpMaskShift
    rep #$20
    lda.w wShapePlaneIndex,y
    tay
    sep #$20
    lda.l romFieldLayouts+$4,x
    sta.b dpMaskColumns
    lda.l romFieldLayouts+$5,x
    sta.b dpMaskRowsLeft
CompareContactRow:
    phy
    lda.b dpMaskColumns
    sta.b dpMaskColumnsLeft
CompareContactColumn:
    cpy.b dpContactIndex
    beq CompareContactBits
    cpy.b dpContactAfter
    beq CompareContactBits
    cpy.b dpContactBefore
    bne NextContactColumn
MatchActorContactEnd:
.ENDS

; Intersect the aligned bytes. Carry set means the actor matches.
; Restore the actor index on both paths.
.BANK 0 SLOT 0
.ORG $7AA9
.SECTION "CompareContactBits" FORCE
CompareContactBits:
    lda.b dpMaskShift
    sta.b dpMaskBitsLeft
    bne ShiftContactByte
    lda.l romFieldLayouts+$6,x
    xba
    lda.b #$00
    xba
    inx
    bra SelectContactByte
ShiftContactByte:
    lda.b #$00
    xba
    lda.l romFieldLayouts+$6,x
    inx
ShiftContactBit:
    rep #$20
    asl a
    sep #$20
    dec.b dpMaskBitsLeft
    bne ShiftContactBit
SelectContactByte:
    cpy.b dpContactIndex
    beq ActorAtContact
    cpy.b dpContactAfter
    beq ActorAfterContact
    xba
    and.w wLastContact
    bne ActorTouchesLeader
    bra NextContactColumn
ActorAfterContact:
    and.w $D8F1
    bne ActorTouchesLeader
    bra NextContactColumn
ActorAtContact:
    and.w wLastContact
    bne ActorTouchesLeader
NextContactColumn:
    iny
    dec.b dpMaskColumnsLeft
    bne CompareContactColumn
    rep #$20
    pla
    clc
    adc.w wPlaneStride
    tay
    sep #$20
    dec.b dpMaskRowsLeft
    bne CompareContactRow
    ply
    clc
    rts
ActorTouchesLeader:
    ply
    ply
    sec
    rts
CompareContactBitsEnd:
.ENDS
