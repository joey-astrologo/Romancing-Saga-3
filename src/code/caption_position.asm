; 6C. Increment the high nibble of 0004 up to F.
.BANK 3 SLOT 0
.ORG $DCE3
.SECTION "IncreaseCaptionMosaic" FORCE
IncreaseCaptionMosaic:
    lda.w $0004
    and.b #$F0
    cmp.b #$F0
    bcs IncreaseCaptionMosaicAt12
    lda.w $0004
    clc
    adc.b #$10
    sta.w $0004
IncreaseCaptionMosaicAt12:
    rts
IncreaseCaptionMosaicEnd:
.ENDS

; 6D. Lower it until the high nibble clears.
.BANK 3 SLOT 0
.ORG $DCF6
.SECTION "DecreaseCaptionMosaic" FORCE
DecreaseCaptionMosaic:
    lda.w $0004
    and.b #$F0
    beq DecreaseCaptionMosaicAt10
    lda.w $0004
    sec
    sbc.b #$10
    sta.w $0004
DecreaseCaptionMosaicAt10:
    rts
DecreaseCaptionMosaicEnd:
.ENDS

; 6E. Each group specifies a repeat count, a tile word
; and one destination offset per copy.
.BANK 3 SLOT 0
.ORG $DD07
.SECTION "PatchCaptionCells" FORCE
PatchCaptionCells:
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
    sep #$20
    ldx.w wCaptionParameters,y
    lda.l CaptionBank,x
    sta.b armyTemp
    inx
PatchCaptionCellsLoop24:
    lda.l CaptionBank,x
    sta.b armyCounter
    stz.b $2F
    rep #$20
    lda.l CaptionBank+1,x
    sta.b $30
PatchCaptionCellsLoop34:
    lda.l CaptionBank+3,x
    tay
    lda.b $30
    sta [captionSource],y
    inx
    inx
    dec.b armyCounter
    bne PatchCaptionCellsLoop34
    sep #$20
    inx
    inx
    inx
    dec.b armyTemp
    bne PatchCaptionCellsLoop24
    rts
PatchCaptionCellsEnd:
.ENDS

; 70. Save both pose and facing in the motion fields.
.BANK 3 SLOT 0
.ORG $DD54
.SECTION "SaveCaptionPose" FORCE
SaveCaptionPose:
    lda.w wCaptionFacing,y
    sta.w wCaptionStoredFacing,y
    rep #$20
    lda.w wCaptionPose,y
    sta.w wCaptionStoredPose,y
    sep #$20
    rts
SaveCaptionPoseEnd:
.ENDS

; 71. Recover the saved pose and facing.
.BANK 3 SLOT 0
.ORG $DD65
.SECTION "RestoreCaptionPose" FORCE
RestoreCaptionPose:
    lda.w wCaptionStoredFacing,y
    sta.w wCaptionFacing,y
    rep #$20
    lda.w wCaptionStoredPose,y
    sta.w wCaptionPose,y
    sep #$20
    rts
RestoreCaptionPoseEnd:
.ENDS

; 72. Remember the previous value. FF selects the stop path.
.BANK 3 SLOT 0
.ORG $DD76
.SECTION "UpdateCaptionSound" FORCE
UpdateCaptionSound:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    cmp.w wCaptionSound
    beq UpdateCaptionSoundAt22
    pha
    lda.w wCaptionSound
    sta.w $8220
    pla
    sta.w wCaptionSound
    cmp.b #$FF
    bne UpdateCaptionSoundAt1F
    jsr.w StopArmyEffect
    bra UpdateCaptionSoundAt22
UpdateCaptionSoundAt1F:
    jsr.w UploadArmyEffect
UpdateCaptionSoundAt22:
    rts
UpdateCaptionSoundEnd:
.ENDS

; 73. Keep a 512-byte snapshot at 37FD.
.BANK 3 SLOT 0
.ORG $DD99
.SECTION "SaveCaptionColors" FORCE
SaveCaptionColors:
    ldx.w #$0000
SaveCaptionColorsLoop03:
    lda.w wCaptionPalette,x
    sta.w wCaptionSavedColors,x
    lda.w $36FD,x
    sta.w $38FD,x
    inx
    cpx.w #$0100
    bcc SaveCaptionColorsLoop03
    rts
SaveCaptionColorsEnd:
.ENDS

; 74. Remove the 0100 bias and write back party X and low Y.
.BANK 3 SLOT 0
.ORG $DDAF
.SECTION "StorePartyCaptionPosition" FORCE
StorePartyCaptionPosition:
    ldx.w wCaptionTroop,y
    lda.w wCaptionY,y
    sta.w $6F40,x
    rep #$20
    lda.w wCaptionX,y
    sec
    sbc.w #$0100
    sta.w $6F3E,x
    sep #$20
    rts
StorePartyCaptionPositionEnd:
.ENDS

; 74. Update the enemy troop instead.
.BANK 3 SLOT 0
.ORG $DDC7
.SECTION "StoreEnemyCaptionPosition" FORCE
StoreEnemyCaptionPosition:
    ldx.w wCaptionTroop,y
    lda.w wCaptionY,y
    sta.w $75D0,x
    rep #$20
    lda.w wCaptionX,y
    sec
    sbc.w #$0100
    sta.w $75CE,x
    sep #$20
    rts
StoreEnemyCaptionPositionEnd:
.ENDS

; 75. Assign both 16-bit coordinates.
.BANK 3 SLOT 0
.ORG $DDDF
.SECTION "SetCaptionPosition" FORCE
SetCaptionPosition:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.w wCaptionX,y
    lda.l CaptionBank+3,x
    sta.w wCaptionY,y
    sep #$20
    rts
SetCaptionPositionEnd:
.ENDS

; 76. Set selected AB bits.
.BANK 3 SLOT 0
.ORG $DDF4
.SECTION "EnableCaptionOptions" FORCE
EnableCaptionOptions:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    tsb.b $AB
    rts
EnableCaptionOptionsEnd:
.ENDS

; 77. Clear selected AB bits.
.BANK 3 SLOT 0
.ORG $DDFD
.SECTION "DisableCaptionOptions" FORCE
DisableCaptionOptions:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    trb.b $AB
    rts
DisableCaptionOptionsEnd:
.ENDS

; 78. Set selected AC bits.
.BANK 3 SLOT 0
.ORG $DE06
.SECTION "LockCaptionOrders" FORCE
LockCaptionOrders:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    tsb.b $AC
    rts
LockCaptionOrdersEnd:
.ENDS

; 79. Clear selected AC bits.
.BANK 3 SLOT 0
.ORG $DE0F
.SECTION "UnlockCaptionOrders" FORCE
UnlockCaptionOrders:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    trb.b $AC
    rts
UnlockCaptionOrdersEnd:
.ENDS

; 7A. Count a transition to active relative to the saved offset.
.BANK 3 SLOT 0
.ORG $DE18
.SECTION "ActivateAnchoredCaption" FORCE
ActivateAnchoredCaption:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    clc
    adc.w wCaptionOriginActor
    tay
    sep #$20
    lda.w wCaptionFlags,y
    bit.b #$01
    bne ActivateAnchoredCaptionAt1D
    ora.b #$01
    sta.w wCaptionFlags,y
    inc.b captionActors
ActivateAnchoredCaptionAt1D:
    rts
ActivateAnchoredCaptionEnd:
.ENDS

; 7B. Clear active and decrement the live count.
.BANK 3 SLOT 0
.ORG $DE36
.SECTION "DisableAnchoredCaption" FORCE
DisableAnchoredCaption:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    clc
    adc.w wCaptionOriginActor
    tay
    sep #$20
    lda.w wCaptionFlags,y
    bit.b #$01
    beq DisableAnchoredCaptionAt1D
    and.b #$FE
    sta.w wCaptionFlags,y
    dec.b captionActors
DisableAnchoredCaptionAt1D:
    rts
DisableAnchoredCaptionEnd:
.ENDS

; 7C. Store Y as the base for relative references.
.BANK 3 SLOT 0
.ORG $DE54
.SECTION "SaveCaptionAnchor" FORCE
SaveCaptionAnchor:
    sty.w wCaptionOriginActor
    rts
SaveCaptionAnchorEnd:
.ENDS

; 7D. Clear the two priority bits, then OR the operand.
.BANK 3 SLOT 0
.ORG $DE58
.SECTION "SetCaptionPriority" FORCE
SetCaptionPriority:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b armyTemp
    lda.w $8231,y
    and.b #$CF
    ora.b armyTemp
    sta.w $8231,y
    rts
SetCaptionPriorityEnd:
.ENDS

; 7E. Run the service after the order timer.
.BANK 3 SLOT 0
.ORG $DE6B
.SECTION "ResumeArmyUpdate" FORCE
ResumeArmyUpdate:
    jsr.w AwardArmyOrder
    rts
ResumeArmyUpdateEnd:
.ENDS

; 7F. Set the requested message mode bits.
.BANK 3 SLOT 0
.ORG $DE6F
.SECTION "SetCaptionMode" FORCE
SetCaptionMode:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    tsb.b armyMessageMode
    rts
SetCaptionModeEnd:
.ENDS

; 80. Clear the requested message mode bits.
.BANK 3 SLOT 0
.ORG $DE78
.SECTION "ClearCaptionMode" FORCE
ClearCaptionMode:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    trb.b armyMessageMode
    rts
ClearCaptionModeEnd:
.ENDS

; 81. Up to three IDs at 7F64..69. Skip FFFF and wait
; after each stage. Preserve AC during the third.
.BANK 3 SLOT 0
.ORG $DE81
.SECTION "PlayCaptionStages" FORCE
PlayCaptionStages:
    ldx.w $7F64
    stx.w $0080
    cpx.w #$FFFF
    beq PlayCaptionStagesAt14
    ldx.w #$B278
    jsr.w RunArmyPanel
    jsr.w WaitStrategyFrame
PlayCaptionStagesAt14:
    ldx.w $7F66
    stx.w $0080
    cpx.w #$FFFF
    beq PlayCaptionStagesAt28
    ldx.w #$B278
    jsr.w RunArmyPanel
    jsr.w WaitStrategyFrame
PlayCaptionStagesAt28:
    ldx.w $7F68
    stx.w $0080
    stx.w $0082
    cpx.w #$FFFF
    beq PlayCaptionStagesAt4D
    lda.b $AC
    pha
    lda.b #$02
    tsb.b $AC
    ldx.w #$B27C
    jsr.w RunArmyPanel
    jsr.w WaitStrategyFrame
    pla
    sta.b $AC
    lda.b #$02
    trb.b $AB
PlayCaptionStagesAt4D:
    rts
PlayCaptionStagesEnd:
.ENDS

; 82. Place another sprite relative to the center. Account
; for both actor sizes and pass the high X bit to 2088.
.BANK 3 SLOT 0
.ORG $DECF
.SECTION "AttachCaptionSprite" FORCE
AttachCaptionSprite:
    ldx.b captionCursor
    lda.l CaptionBank+3,x
    sta.b $7C
    lda.b #$08
    sta.b $32
    stz.b $33
    sta.b $34
    stz.b $35
    lda.w wCaptionFacing,y
    bit.b #$02
    beq AttachCaptionSpriteAt1D
    lda.b #$10
    sta.b $32
AttachCaptionSpriteAt1D:
    lda.l CaptionBank+10,x
    sta.b $7D
    bit.b #$02
    beq AttachCaptionSpriteAt2B
    lda.b #$10
    sta.b $34
AttachCaptionSpriteAt2B:
    rep #$20
    lda.l CaptionBank+4,x
    clc
    adc.w wCaptionX,y
    clc
    adc.b $32
    sec
    sbc.w #$0100
    sec
    sbc.b $34
    sta.b armyTemp
    lda.l CaptionBank+6,x
    clc
    adc.w wCaptionY,y
    clc
    adc.b $32
    sec
    sbc.w #$0100
    sec
    sbc.b $34
    sta.b armyCounter
    lda.l CaptionBank+8,x
    sta.b $30
    lda.l CaptionBank+1,x
    tax
    lda.b $30
    sta.w $3E27,x
    sep #$20
    lda.b armyTemp
    sta.w $3E25,x
    lda.b armyCounter
    sta.w $3E26,x
    lda.b armyParam
    and.b #$01
    ora.b $7D
    sta.b $7D
    jsr.w SetArmyObjectBits
    rts
AttachCaptionSpriteEnd:
.ENDS

; 83. Subtract the half size (8 or 16) from X and Y.
.BANK 3 SLOT 0
.ORG $DF4C
.SECTION "MoveToCaptionCorner" FORCE
MoveToCaptionCorner:
    lda.b #$08
    sta.b armyTemp
    stz.b armyParam
    lda.w wCaptionFacing,y
    bit.b #$02
    beq MoveToCaptionCornerAt11
    lda.b #$10
    sta.b armyTemp
MoveToCaptionCornerAt11:
    rep #$20
    lda.w wCaptionX,y
    sec
    sbc.b armyTemp
    sta.w wCaptionX,y
    lda.w wCaptionY,y
    sec
    sbc.b armyTemp
    sta.w wCaptionY,y
    sep #$20
    rts
MoveToCaptionCornerEnd:
.ENDS

; 9C. Add the half size to both coordinates.
.BANK 3 SLOT 0
.ORG $DF74
.SECTION "MoveToCaptionCenter" FORCE
MoveToCaptionCenter:
    lda.b #$08
    sta.b armyTemp
    stz.b armyParam
    lda.w wCaptionFacing,y
    bit.b #$02
    beq MoveToCaptionCenterAt11
    lda.b #$10
    sta.b armyTemp
MoveToCaptionCenterAt11:
    rep #$20
    lda.w wCaptionX,y
    clc
    adc.b armyTemp
    sta.w wCaptionX,y
    lda.w wCaptionY,y
    clc
    adc.b armyTemp
    sta.w wCaptionY,y
    sep #$20
    rts
MoveToCaptionCenterEnd:
.ENDS

; 84. Jump and store the destination if the masked byte
; relative to 7E:F46A is nonzero.
.BANK 3 SLOT 0
.ORG $DF9C
.SECTION "BranchOnFieldBits" FORCE
BranchOnFieldBits:
    lda.l CaptionCommands+4,x
    sta.b armyTemp
    stz.b armyParam
    ldx.b captionCursor
    lda.l CaptionBank+3,x
    sta.b armyCounter
    rep #$20
    lda.l CaptionBank+4,x
    sta.b $30
    lda.l CaptionBank+1,x
    tax
    sep #$20
    lda.l $7EF46A,x
    bit.b armyCounter
    beq BranchOnFieldBitsAt35
    rep #$20
    lda.b $30
    sec
    sbc.b armyTemp
    sta.b captionCursor
    sta.w wCaptionScript,y
    sep #$20
BranchOnFieldBitsAt35:
    rts
BranchOnFieldBitsEnd:
.ENDS

; 85. Supply two operands to the C6 mailbox.
.BANK 3 SLOT 0
.ORG $DFD2
.SECTION "SendCaptionCommand81" FORCE
SendCaptionCommand81:
    jsr.w WaitArmyMailbox
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.l cpuMailboxArg
    lda.l CaptionBank+2,x
    sta.l cpuMailboxParam
    lda.b #$81
    sta.l cpuMailbox
    jsl.l ProcessSoundCommand
    rts
SendCaptionCommand81End:
.ENDS

; 86. Set pose bit 14 only for the alternate column.
.BANK 3 SLOT 0
.ORG $DFF2
.SECTION "FaceAlternateCaption" FORCE
FaceAlternateCaption:
    lda.w wCaptionFlags,y
    bit.b #$80
    beq FaceAlternateCaptionAt0F
    lda.b #$40
    ora.w $8231,y
    sta.w $8231,y
FaceAlternateCaptionAt0F:
    rts
FaceAlternateCaptionEnd:
.ENDS

; 87. Reflect center X only in the alternate column.
.BANK 3 SLOT 0
.ORG $E002
.SECTION "MirrorAlternateCenter" FORCE
MirrorAlternateCenter:
    lda.w wCaptionFlags,y
    bit.b #$80
    beq KeepCaptionCenter
    rep #$20
    jmp.w ReflectCaptionCenter
MirrorAlternateCenterEnd:
.ENDS

; Return immediately on the primary side.
.BANK 3 SLOT 0
.ORG $E010
.SECTION "KeepCaptionCenter" FORCE
KeepCaptionCenter:
    rts
KeepCaptionCenterEnd:
.ENDS

; 88. Store both words at actor offsets 2F and 31.
.BANK 3 SLOT 0
.ORG $E011
.SECTION "SaveCaptionPosition" FORCE
SaveCaptionPosition:
    rep #$20
    lda.w wCaptionX,y
    sta.w wCaptionSavedX,y
    lda.w wCaptionY,y
    sta.w wCaptionSavedY,y
    sep #$20
    rts
SaveCaptionPositionEnd:
.ENDS

; 89. Restore from the two saved words.
.BANK 3 SLOT 0
.ORG $E022
.SECTION "RestoreCaptionPosition" FORCE
RestoreCaptionPosition:
    rep #$20
    lda.w wCaptionSavedX,y
    sta.w wCaptionX,y
    lda.w wCaptionSavedY,y
    sta.w wCaptionY,y
    sep #$20
    rts
RestoreCaptionPositionEnd:
.ENDS

; 8A. Read actor zero's position into the current center.
.BANK 3 SLOT 0
.ORG $E033
.SECTION "UseFirstCaptionCenter" FORCE
UseFirstCaptionCenter:
    rep #$20
    lda.w wCaptionX
    sta.w wCaptionCenterX,y
    lda.w wCaptionY
    sta.w wCaptionCenterY,y
    sep #$20
    rts
UseFirstCaptionCenterEnd:
.ENDS

; 8B. Use the current X as horizontal center.
.BANK 3 SLOT 0
.ORG $E044
.SECTION "CenterCaptionX" FORCE
CenterCaptionX:
    rep #$20
    lda.w wCaptionX,y
    sta.w wCaptionCenterX,y
    sep #$20
    rts
CenterCaptionXEnd:
.ENDS

; 8C. Use the current Y as vertical center.
.BANK 3 SLOT 0
.ORG $E04F
.SECTION "CenterCaptionY" FORCE
CenterCaptionY:
    rep #$20
    lda.w wCaptionY,y
    sta.w wCaptionCenterY,y
    sep #$20
    rts
CenterCaptionYEnd:
.ENDS

; 8D. Restore X from the center.
.BANK 3 SLOT 0
.ORG $E05A
.SECTION "SnapCaptionX" FORCE
SnapCaptionX:
    rep #$20
    lda.w wCaptionCenterX,y
    sta.w wCaptionX,y
    sep #$20
    rts
SnapCaptionXEnd:
.ENDS

; 8E. Restore Y from the center.
.BANK 3 SLOT 0
.ORG $E065
.SECTION "SnapCaptionY" FORCE
SnapCaptionY:
    rep #$20
    lda.w wCaptionCenterY,y
    sta.w wCaptionY,y
    sep #$20
    rts
SnapCaptionYEnd:
.ENDS
