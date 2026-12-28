; Recover the run lock, clear slot zero branch and reset
; the palette cache. Expand 32 records at FB00, incrementing
; X by 18 hex and Y by 40 hex even for inactive entries.
.BANK 0 SLOT 0
.ORG $EAD9
.SECTION "RestoreActorSnapshot" FORCE
RestoreActorSnapshot:
    lda.w wSnapshotBranch
    sta.b dpRunLock
    stz.w wSnapshotBranch
    stz.w wObjectPaletteCount
    ldy.w #$0000
    lda.b #$FF
RestoreActorSnapshotLoop10:
    sta.w wObjectPalettes,y
    iny
    cpy.w #$0008
    bne RestoreActorSnapshotLoop10
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$20
    sta.b dpSnapshotSlots
RestoreActorSnapshotLoop23:
    lda.w wSnapshotFlags,x
    sta.w wFieldObjects,y
    bne RestoreActorMovement
    jmp.w RestoreActorPositionAt5A
RestoreActorSnapshotEnd:
.ENDS

; Unpack facing and pose. Recalculate pace and select the
; resumption path by task.
.BANK 0 SLOT 0
.ORG $EB07
.SECTION "RestoreActorMovement" FORCE
RestoreActorMovement:
    lda.w wSnapshotFrames,x
    sta.w wObjectFrames,y
    lda.w wSnapshotPose,x
    and.b #$07
    sta.w wObjectFacing,y
    lda.w wSnapshotPose,x
    lsr a
    lsr a
    lsr a
    sta.w wObjectAnim,y
    lda.w wSnapshotTerrain,x
    sta.w wObjectFlags,y
    lda.w wSnapshotInput,x
    sta.w wObjectInput,y
    lda.w wSnapshotHeading,x
    sta.w wObjectHeading,y
    lda.w wSnapshotPace,x
    sta.w wObjectSpeeds,y
    lda.w wSnapshotGraphic,x
    sta.w wObjectKind,y
    lda.w wSnapshotLink,x
    sta.w wObjectLink,y
    lda.w wSnapshotRadius,x
    sta.w wObjectRadius,y
    lda.w wSnapshotBranch,x
    sta.w wObjectBranch,y
    lda.w wObjectSpeeds,y
    and.b #$0F
    phx
    jsr.w SetObjectPace
    plx
    lda.w wObjectStepWidth,y
    sta.w wObjectRepeat,y
    lda.w wObjectSpeeds,y
    and.b #$F0
    ora.w wObjectPace,y
    sta.w wObjectSpeeds,y
    lda.b #$01
    sta.w wObjectMode,y
    lda.w wSnapshotTask,x
    sta.w wObjectTask,y
    cmp.b #$00
    beq RestoreActorMode
    cmp.b #$35
    beq RestoreTask35
    cmp.b #$2D
    bne RestoreActorPosition
    bra RestoreActorModeAt05
RestoreActorMovementEnd:
.ENDS

; Use saved pace bit 7 for mode. When resuming a step,
; decrement input and recover the heading deltas and phase.
.BANK 0 SLOT 0
.ORG $EB82
.SECTION "RestoreTask35" FORCE
RestoreTask35:
    lda.w wSnapshotPace,x
    rep #$20
    and.w #$0080
    asl a
    xba
    sep #$20
    sta.w wObjectMode,y
    bne RestoreActorPosition
    lda.w wObjectInput,y
    beq RestoreTask35At1C
    dec a
    sta.w wObjectInput,y
    bne RestoreTask35At23
RestoreTask35At1C:
    lda.b #$01
    sta.w wObjectMode,y
    bra RestoreActorPosition
RestoreTask35At23:
    lda.w wObjectSpeeds,y
    and.b #$0F
    sta.w wObjectPace,y
    phx
    jsr.w $62F8
    plx
    lda.w wObjectStepTicks,y
    sta.w wObjectPhase,y
    bra RestoreActorPosition
RestoreTask35End:
.ENDS

; Task zero with nonzero input and task 2D both resume
; in update mode.
.BANK 0 SLOT 0
.ORG $EBBA
.SECTION "RestoreActorMode" FORCE
RestoreActorMode:
    lda.w wObjectInput,y
    beq RestoreActorPosition
RestoreActorModeAt05:
    lda.b #$00
    sta.w wObjectMode,y
RestoreActorModeEnd:
.ENDS

; Force the sequence high bit. Convert tile bytes to pixel
; words, restore script state, phase the timer by remaining
; slot count and clear layer bits 1..3. The timer loop expects a
; nonzero interval from SetObjectPace. It returns 1..interval.
.BANK 0 SLOT 0
.ORG $EBC4
.SECTION "RestoreActorPosition" FORCE
RestoreActorPosition:
    rep #$20
    lda.w wSnapshotSequence,x
    ora.w #$8000
    sta.w wObjectSequence,y
    lda.w wSnapshotX,x
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wObjectX,y
    lda.w wSnapshotY,x
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wObjectY,y
    lda.w wSnapshotEvent,x
    sta.w wObjectEvent,y
    lda.w wSnapshotOam,x
    sta.w wObjectOamFlags,y
    lda.w wSnapshotScript,x
    sta.w wObjectScript,y
    lda.w wSnapshotCursor,x
    sta.w wObjectCursor,y
    sep #$20
    lda.w wObjectInterval,y
    clc
    adc.b dpSnapshotSlots
RestoreActorPositionLoop43:
    sec
    sbc.w wObjectInterval,y
    beq RestoreActorPositionAt4B
    bcs RestoreActorPositionLoop43
RestoreActorPositionAt4B:
    clc
    adc.w wObjectInterval,y
    sta.w wObjectTimer,y
    lda.w wObjectLayer,y
    and.b #$F1
    sta.w wObjectLayer,y
RestoreActorPositionAt5A:
    rep #$20
    tya
    clc
    adc.w #$0040
    tay
    txa
    clc
    adc.w #$0018
    tax
    sep #$20
    dec.b dpSnapshotSlots
    beq RestoreActorPositionAt71
    jmp.w RestoreActorSnapshotLoop23
RestoreActorPositionAt71:
    rts
RestoreActorPositionEnd:
.ENDS

; Return carry set on lead task 0F or 02 or any other
; active actor running task 1A or 30.
.BANK 0 SLOT 0
.ORG $EC36
.SECTION "CheckActorMenuBusy" FORCE
CheckActorMenuBusy:
    lda.w wObjectTask
    cmp.b #$0F
    beq CheckActorMenuBusyAt32
    cmp.b #$02
    beq CheckActorMenuBusyAt32
    ldy.w #$0040
    lda.b #$1F
    sta.b dpSnapshotSlots
CheckActorMenuBusyLoop12:
    lda.w wFieldObjects,y
    beq CheckActorMenuBusyAt22
    lda.w wObjectTask,y
    cmp.b #$1A
    beq CheckActorMenuBusyAt32
    cmp.b #$30
    beq CheckActorMenuBusyAt32
CheckActorMenuBusyAt22:
    rep #$20
    tya
    clc
    adc.w #$0040
    tay
    sep #$20
    dec.b dpSnapshotSlots
    bne CheckActorMenuBusyLoop12
    clc
    rts
CheckActorMenuBusyAt32:
    sec
    rts
CheckActorMenuBusyEnd:
.ENDS

; Save the return descriptor, place and map. Mode 6 rounds
; lead Y down to a multiple of eight. Pack active objects
; to FB00. Link FE makes an otherwise full record inactive.
.BANK 0 SLOT 0
.ORG $EC6A
.SECTION "SaveActorSnapshot" FORCE
SaveActorSnapshot:
    lda.w wPreviousTileX
    sta.w wSnapshotReturnX
    lda.w wPreviousTileY
    sta.w wSnapshotReturnY
    rep #$20
    lda.w wPreviousMap
    sta.w wSnapshotReturnMap
    lda.w wFieldMap
    sta.w wSavedFieldMap
    sep #$20
    lda.w wCurrentPlace
    sta.w wStoryDefaults
    lda.w wMapMode
    cmp.b #$06
    bne SaveActorSnapshotAt31
    lda.w wObjectY
    and.b #$F8
    sta.w wObjectY
SaveActorSnapshotAt31:
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$20
    sta.b dpSnapshotSlots
SaveActorSnapshotLoop3B:
    lda.w wFieldObjects,y
    sta.w wSnapshotFlags,x
    bne PackActorMotion
    jmp.w PackActorScriptAt1A
SaveActorSnapshotEnd:
.ENDS

; Store facing and pose in one byte. Combine speed and mode
; in another. Task 3B takes coordinates from the preceding
; packed slot at an offset of minus 18 hex. Slot zero therefore reads
; FAED..FAEE outside the array. An FE link clears the marker but the
; packer still fills that row. See tools/review/snapshots.py.
.BANK 0 SLOT 0
.ORG $ECB0
.SECTION "PackActorMotion" FORCE
PackActorMotion:
    lda.w wObjectLink,y
    cmp.b #$FE
    bne PackActorMotionAt0A
    stz.w wSnapshotFlags,x
PackActorMotionAt0A:
    lda.w wObjectFrames,y
    sta.w wSnapshotFrames,x
    lda.w wObjectFacing,y
    and.b #$07
    sta.w wSnapshotPose,x
    lda.w wObjectAnim,y
    and.b #$1F
    asl a
    asl a
    asl a
    ora.w wSnapshotPose,x
    sta.w wSnapshotPose,x
    lda.w wObjectFlags,y
    sta.w wSnapshotTerrain,x
    lda.w wObjectInput,y
    sta.w wSnapshotInput,x
    lda.w wObjectHeading,y
    sta.w wSnapshotHeading,x
    lda.w wObjectSpeeds,y
    and.b #$7F
    sta.w wSnapshotPace,x
    lda.w wObjectMode,y
    rep #$20
    and.w #$00FF
    xba
    lsr a
    sep #$20
    ora.w wSnapshotPace,x
    sta.w wSnapshotPace,x
    lda.w wObjectKind,y
    sta.w wSnapshotGraphic,x
    lda.w wObjectLink,y
    sta.w wSnapshotLink,x
    lda.w wObjectRadius,y
    sta.w wSnapshotRadius,x
    lda.w wObjectBranch,y
    sta.w wSnapshotBranch,x
    lda.w wObjectTask,y
    sta.w wSnapshotTask,x
    rep #$20
    lda.w wObjectSequence,y
    sta.w wSnapshotSequence,x
    sep #$20
    lda.w wObjectTask,y
    cmp.b #$3B
    bne PackActorPosition
    lda.w $FAED,x
    sta.w wSnapshotX,x
    lda.w $FAEE,x
    sta.w wSnapshotY,x
    bra PackActorScript
PackActorMotionEnd:
.ENDS

; Step X to alignment using its delta. For six special
; tasks include the FF:67A0 phase displacement before
; stepping Y. Guard both loops against a return to origin.
.BANK 0 SLOT 0
.ORG $ED3F
.SECTION "PackActorPosition" FORCE
PackActorPosition:
    rep #$20
    lda.w wObjectX,y
PackActorPositionLoop05:
    bit.w #$0007
    beq PackActorPositionAt15
    clc
    adc.w wObjectDeltaX,y
    cmp.w wObjectX,y
    beq PackActorPositionAt15
    bra PackActorPositionLoop05
PackActorPositionAt15:
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wSnapshotX,x
    lda.w wObjectTask,y
    cmp.b #$0F
    beq PackActorPositionAt41
    cmp.b #$11
    beq PackActorPositionAt41
    cmp.b #$12
    beq PackActorPositionAt41
    cmp.b #$1D
    beq PackActorPositionAt41
    cmp.b #$1E
    beq PackActorPositionAt41
    cmp.b #$2E
    beq PackActorPositionAt41
    rep #$20
    lda.w wObjectY,y
    sta.b $8D
    bra PackActorPositionAt57
PackActorPositionAt41:
    lda.w wObjectPhase,y
    rep #$20
    and.w #$00FF
    asl a
    phx
    tax
    lda.l ArcHeight,x
    plx
    clc
    adc.w wObjectY,y
    sta.b $8D
PackActorPositionAt57:
    bit.w #$0007
    beq PackActorPositionAt66
    clc
    adc.w wObjectDeltaY,y
    cmp.b $8D
    beq PackActorPositionAt66
    bra PackActorPositionAt57
PackActorPositionAt66:
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wSnapshotY,x
PackActorPositionEnd:
.ENDS

; Write event, OAM and script pairs. After the last slot
; overwrite the first branch byte with the run lock.
.BANK 0 SLOT 0
.ORG $EDAD
.SECTION "PackActorScript" FORCE
PackActorScript:
    rep #$20
    lda.w wObjectEvent,y
    sta.w wSnapshotEvent,x
    lda.w wObjectOamFlags,y
    sta.w wSnapshotOam,x
    lda.w wObjectScript,y
    sta.w wSnapshotScript,x
    lda.w wObjectCursor,y
    sta.w wSnapshotCursor,x
PackActorScriptAt1A:
    rep #$20
    tya
    clc
    adc.w #$0040
    tay
    txa
    clc
    adc.w #$0018
    tax
    sep #$20
    dec.b dpSnapshotSlots
    beq PackActorScriptAt31
    jmp.w SaveActorSnapshotLoop3B
PackActorScriptAt31:
    lda.b dpRunLock
    sta.w wSnapshotBranch
    rts
PackActorScriptEnd:
.ENDS
