; Y = actor offset. Exempt bit 20. Use X/8 and Y/8 with a five-cell
; leading margin and four-cell trailing margin. The view can wrap.
.BANK 0 SLOT 0
.ORG $5210
.SECTION "CullActor" FORCE
CullActor:
    lda.w wFieldObjects,y
    bit.b #$20
    beq CullActorColumn
    rts
CullActorColumn:
    rep #$20
    lda.w wObjectX,y
    lsr a
    lsr a
    lsr a
    sta.b dpActorScratch
    lda.w wObjectY,y
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b $8E
    lda.w wLayerLeft
    cmp.w wLayerRight
    bcs CullWrappedColumn
    lda.b dpActorScratch
    clc
    adc.b #$05
    cmp.w wLayerLeft
    bcc ReleaseActorSprite
    sec
    sbc.b #$09
    bcc CullActorRow
    cmp.w wLayerRight
    bcs ReleaseActorSprite
    bra CullActorRow
CullWrappedColumn:
    lda.b dpActorScratch
    clc
    adc.b #$05
    cmp.w wLayerLeft
    bcs CullActorRow
    sec
    sbc.b #$09
    bcc CullActorRow
    cmp.w wLayerRight
    bcc CullActorRow
CullActorEnd:
.ENDS

; Offscreen. Free an allocated sprite exactly once and mark both
; sides of the association FF.
.BANK 0 SLOT 0
.ORG $525E
.SECTION "ReleaseActorSprite" FORCE
ReleaseActorSprite:
    lda.w wObjectSprite,y
    cmp.b #$FF
    beq EndSpriteRelease
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.b #$FF
    sta.w wSpriteSlots,x
    dec.w wSpriteSlotCount
    lda.b #$FF
    sta.w wObjectSprite,y
EndSpriteRelease:
    rts
ReleaseActorSpriteEnd:
.ENDS

; Compare Y against the vertical viewport with the same wrap rule.
.BANK 0 SLOT 0
.ORG $527B
.SECTION "CullActorRow" FORCE
CullActorRow:
    lda.w wLayerTop
    cmp.w wLayerBottom
    bcs CullWrappedRow
    lda.b $8E
    clc
    adc.b #$05
    cmp.w wLayerTop
    bcc ReleaseActorSprite
    sec
    sbc.b #$09
    bcc SortVisibleActor
    cmp.w wLayerBottom
    bcs ReleaseActorSprite
    bra SortVisibleActor
CullWrappedRow:
    lda.b $8E
    clc
    adc.b #$05
    cmp.w wLayerTop
    bcs SortVisibleActor
    sec
    sbc.b #$09
    bcc SortVisibleActor
    cmp.w wLayerBottom
    bcc SortVisibleActor
    bra ReleaseActorSprite
CullActorRowEnd:
.ENDS

; Start with dpObjectKey, usually world Y. Bias a south-facing
; leader by -1. Layer flags can force bit 12. Insert in descending
; order, ahead of equal keys. The last byte is the actor ID or FF.
.BANK 0 SLOT 0
.ORG $52AF
.SECTION "SortVisibleActor" FORCE
SortVisibleActor:
    rep #$20
    lda.b dpObjectKey
    sta.b dpActorScratch
    sep #$20
    cpy.w #$0000
    bne CheckActorPriority
    lda.w wObjectFacing
    dec a
    bne CheckActorPriority
    rep #$20
    dec.b dpActorScratch
    sep #$20
CheckActorPriority:
    lda.w wObjectFlags,y
    bit.b #$80
    bne RaiseActorKey
    and.b #$30
    cmp.b #$10
    bne FindDrawPosition
RaiseActorKey:
    lda.b $8E
    ora.b #$10
    sta.b $8E
FindDrawPosition:
    ldx.w #$0000
NextDrawPosition:
    lda.w wSpriteList,x
    cmp.b #$FF
    beq InsertDrawEntry
    rep #$20
    lda.w wDrawKey,x
    cmp.b dpActorScratch
    sep #$20
    bcc MakeDrawListSpace
    inx
    inx
    inx
    inx
    bra NextDrawPosition
SortVisibleActorEnd:
.ENDS

; Shift four-byte records toward higher addresses one word at a
; time, starting at the last occupied word.
.BANK 0 SLOT 0
.ORG $52F6
.SECTION "MakeDrawListSpace" FORCE
MakeDrawListSpace:
    rep #$20
    stx.b $90
    ldx.w wDrawBytes
    dex
    dex
ShiftDrawWords:
    lda.w wDrawEntries,x
    sta.w $E220,x
    cpx.b $90
    beq RestoreDrawPosition
    dex
    dex
    bra ShiftDrawWords
RestoreDrawPosition:
    ldx.b $90
MakeDrawListSpaceEnd:
.ENDS

; Increment byte count by four, clear first byte, store key and ID.
.BANK 0 SLOT 0
.ORG $530F
.SECTION "InsertDrawEntry" FORCE
InsertDrawEntry:
    rep #$20
    inc.w wDrawBytes
    inc.w wDrawBytes
    inc.w wDrawBytes
    inc.w wDrawBytes
    lda.b dpActorScratch
    sta.w wDrawKey,x
    sep #$20
    stz.w wDrawEntries,x
    lda.b dpLoopIndex
    sta.w wSpriteList,x
    rts
InsertDrawEntryEnd:
.ENDS

; Validate terrain and occupancy. Retain the contact result,
; synchronize the camera for headings below 18, then start movement.
.BANK 0 SLOT 0
.ORG $532D
.SECTION "AttemptScriptedLeadStep" FORCE
AttemptScriptedLeadStep:
    ldy.w #$0000
    jsr.w TestLeadTerrain
    bne EndBlockedLeadTask
    jsr.w ProbeObjectStep
    bcs EndBlockedLeadTask
    rep #$20
    lda.b dpContactAfter
    sta.w wNextContact
    sep #$20
    lda.w wObjectHeading
    cmp.b #$18
    bcs LaunchScriptedStep
    jsr.w AlignCameraForStep
    jsr.w SelectCameraMotion
LaunchScriptedStep:
    jmp.w BeginLeadStep
AttemptScriptedLeadStepEnd:
.ENDS

; Set mode one to fetch a fresh task on the next pass.
.BANK 0 SLOT 0
.ORG $5353
.SECTION "EndBlockedLeadTask" FORCE
EndBlockedLeadTask:
    lda.b #$01
    sta.w wObjectMode,y
    rts
EndBlockedLeadTaskEnd:
.ENDS

; D=0 DBR=7E. Mode zero resumes a task through its tick vector.
; Nonzero mode reads from the F8 script at base plus cursor.
.BANK 0 SLOT 0
.ORG $5359
.SECTION "UpdateActorTask" FORCE
UpdateActorTask:
    lda.w wObjectMode,y
    bne FetchActorTask
    lda.w wObjectTask,y
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jmp (ActorTickHandlers,x)
UpdateActorTaskEnd:
.ENDS

; FF rewinds an NPC script. Slot zero instead restores sequence 0.
; No length check or invalid opcode fallback.
.BANK 0 SLOT 0
.ORG $536D
.SECTION "FetchActorTask" FORCE
FetchActorTask:
    rep #$20
    lda.w wObjectScript,y
    clc
    adc.w wObjectCursor,y
    sta.b dpActorInstruction
    sep #$20
    lda.b #$F8
    sta.b $8F
    lda [dpActorInstruction]
    cmp.b #$FF
    bne StartActorTask
    cpy.w #$0000
    beq RestoreLeadSequence
    rep #$20
    lda.w #$0000
    sta.w wObjectCursor,y
    sep #$20
    bra FetchActorTask
FetchActorTaskEnd:
.ENDS

; Select the first F8 script, rewind, clear the leader's script bit.
.BANK 0 SLOT 0
.ORG $5395
.SECTION "RestoreLeadSequence" FORCE
RestoreLeadSequence:
    rep #$20
    lda.w #$8000
    sta.w wObjectSequence
    and.w #$0FFF
    asl a
    phx
    tax
    lda.l $F80000,x
    plx
    sta.w wObjectScript
    stz.w wObjectCursor
    sep #$20
    lda.w wFieldObjects
    and.b #$7F
    sta.w wFieldObjects
    bra FetchActorTask
RestoreLeadSequenceEnd:
.ENDS

; Latch task ID, select mode zero and tail-dispatch by ID * 2.
.BANK 0 SLOT 0
.ORG $53BA
.SECTION "StartActorTask" FORCE
StartActorTask:
    sta.w wObjectTask,y
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.b #$00
    sta.w wObjectMode,y
    jmp (ActorStartHandlers,x)
StartActorTaskEnd:
.ENDS

; Long-call wrapper resets the leader's cursor.
.BANK 0 SLOT 0
.ORG $53CE
.SECTION "StartExternalLeadTask" FORCE
StartExternalLeadTask:
    jsr.w DispatchLeadTask
    stz.w wObjectCursor
    rtl
StartExternalLeadTaskEnd:
.ENDS

; Caller unknown. Preserve both sampled terrain words in actor offsets 3B..3E.
.BANK 0 SLOT 0
.ORG $5402
.SECTION "CopyTerrainWords" FORCE
CopyTerrainWords:
    rep #$20
    lda.w wTerrain
    sta.w wObjectTerrain,y
    lda.w wTerrainFlags
    sta.w wObjectSlope,y
    sep #$20
    rts
CopyTerrainWordsEnd:
.ENDS

; Check fractional cell position and scroll patterns. Preserve Y
; across each camera update until the vertical scroll aligns.
.BANK 0 SLOT 0
.ORG $7D7D
.SECTION "AlignCameraForStep" FORCE
AlignCameraForStep:
    lda.w wScrollPositions
    bit.b #$07
    bne TestAlignmentMode
    lda.w wScrollPositions+$2
    bit.b #$07
    bne TestAlignmentMode
EndCameraAlignment:
    rts
TestAlignmentMode:
    lda.w wScrollCycle
    beq AlignVerticalCamera
    lda.w wScrollPatternX
    bne EndCameraAlignment
    lda.w wScrollPatternY
    bne EndCameraAlignment
AlignVerticalCamera:
    phy
    jsr.w BeginScrollUpdate
    ply
    lda.w wScrollPositions+$2
    bit.b #$07
    bne AlignVerticalCamera
    bra EndCameraAlignment
AlignCameraForStepEnd:
.ENDS
