; Copy the next field member and options to the end of the active party.
.BANK 2 SLOT 0
.ORG $F84B
.SECTION "AddInterceptMember" FORCE
AddInterceptMember:
    ldx.b battleActor
    phx
    ldx.b battleTarget
    phx
    ldx.b battleResult
    phx
    ldx.b battleCommand
    phx
    lda.b #$00
    xba
    lda.w wPartyCount
    tax
    sta.w wBattlePlacement,x
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex128
    clc
    adc.w #$F000
    sta.b battleTarget
    sep #$20
    lda.b battlePartySize
    sta.w wBattleAddedSlot
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex128
    clc
    adc.w #wBattleParty
    sta.b battleActor
    sep #$20
    jsl.l CopyBattleActor
    lda.w wPartyCount
    sta.b battleCommand
    stz.b $9F
    lda.b battlePartySize
    sta.b battleResult
    stz.b $A1
    jsl.l UnpackSingleBattleOption
    jsr.w InitializeAddedMember
    plx
    stx.b battleCommand
    plx
    stx.b battleResult
    plx
    stx.b battleTarget
    plx
    stx.b battleActor
    rts
AddInterceptMemberEnd:
.ENDS

; Place the incoming sprite three columns before the original target.
.BANK 2 SLOT 0
.ORG $F8AB
.SECTION "ShowInterceptMember" FORCE
ShowInterceptMember:
    ldx.b battleActor
    phx
    ldx.b battleResult
    phx
    ldx.b battleSlot
    phx
    jsl.l SaveBattlePacket
    ldx.w #$0F42
    stx.b battleResult
    lda.b #$01
    sta.w wBattlePartySprites
    ldy.w #$0005
    lda (battleCommand),y
    sta.b battleBoundSlot
    jsr.w LocateActorWork
    ldx.b battleBoundPtr
    stx.b battleSlot
    lda.w wBattleAddedSlot
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    ldy.w #$0001
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    ldy.w #$0000
    sta (battleResult),y
    ldy.w #$0004
    lda.w #$0000
    sta (battleResult),y
    sep #$20
    ldy.w #$0003
    lda (battleSlot),y
    ldy.w #$0002
    sta (battleResult),y
    ldy.w #$0004
    lda (battleSlot),y
    sec
    sbc.b #$03
    ldy.w #$0003
    sta (battleResult),y
    ldy.w #$0004
    lda.b battlePartySize
    rep #$20
    and.w #$00FF
    dec a
    sta (battleResult),y
    sep #$20
    lda.b #$0B
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l RestoreBattlePacket
    plx
    stx.b battleSlot
    plx
    stx.b battleResult
    plx
    stx.b battleActor
    rts
ShowInterceptMemberEnd:
.ENDS

; Redirect the result to the new member and choose action 0F or A8 by weapon.
.BANK 2 SLOT 0
.ORG $F92E
.SECTION "PrepareInterceptCounter" FORCE
PrepareInterceptCounter:
    ldy.w #$0005
    lda.b battlePartySize
    dec a
    sta (battleCommand),y
    sta.b battleCommandSide
    ldy.w #$0000
    sta (battleResult),y
    jsr.w LocateTargetCommand
    jsr.w LocateCommandTarget
    ldy.w #$0000
    lda.b battlePartySize
    dec a
    sta (battleSlot),y
    ldy.w #$0005
    lda.b #$8B
    sta (battleSlot),y
    ldy.w #$0006
    lda.b #$FF
    sta (battleSlot),y
    ldy.w #$0007
    lda.b #$00
    sta (battleSlot),y
    ldy.w #$0047
    lda (battleTarget),y
    ldy.w #$000A
    sta (battleSlot),y
    cmp.b #$FF
    beq PrepareInterceptCounterAt63
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.b #$00
    xba
    lda.l $FE0000,x
    and.b #$F8
    cmp.b #$00
    beq PrepareInterceptCounterAt5F
    cmp.b #$08
    beq PrepareInterceptCounterAt5F
    cmp.b #$18
    bne PrepareInterceptCounterAt63
PrepareInterceptCounterAt5F:
    lda.b #$0F
    bra PrepareInterceptCounterAt65
PrepareInterceptCounterAt63:
    lda.b #$A8
PrepareInterceptCounterAt65:
    ldy.w #$0008
    sta (battleSlot),y
    rts
PrepareInterceptCounterEnd:
.ENDS

; Consume the intercept flag and rebuild the party sprite packet.
.BANK 2 SLOT 0
.ORG $F999
.SECTION "RefreshInterceptParty" FORCE
RefreshInterceptParty:
    lda.b battleWindowFlags
    bit.b #$01
    beq RefreshInterceptPartyAt38
    and.b #$FE
    sta.b battleWindowFlags
    rep #$20
    lda.w $0903
    and.w #$FFBF
    sta.w $0903
    sep #$20
    jsl.l ChooseDefaultBattleFormation
    ldx.b battleCommand
    phx
    jsr.w ClearPartyBounds
    jsr.w BuildBattlePartyBounds
    jsl.l PublishPartySpriteList
    jsl.l UpdateBattleFrontLine
    lda.b #$0A
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    plx
    stx.b battleCommand
RefreshInterceptPartyAt38:
    rts
RefreshInterceptPartyEnd:
.ENDS

; In mode 0C collect non-guest party results with high flags E000
; and ordinary maximum LP. Send message 14 for a nonempty list.
.BANK 2 SLOT 0
.ORG $F9D2
.SECTION "ShowGuestModeResults" FORCE
ShowGuestModeResults:
    ldx.b battleResult
    phx
    ldx.b battleActor
    phx
    lda.w wBattleMode
    cmp.b #$0C
    bne ShowGuestModeResultsAt81
    jsl.l SaveBattlePacket
    ldx.w #$0F1D
    stx.b battleResult
    stz.w wBattlePacketCount
    lda.w wBattlePacketResults
    beq ShowGuestModeResultsAt81
ShowGuestModeResultsLoop1E:
    pha
    ldy.w #$0000
    lda (battleResult),y
    bit.b #$80
    bne ShowGuestModeResultsAt5A
    cmp.w wBattleGuestSlot
    beq ShowGuestModeResultsAt5A
    sta.b battleWorkA
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    ldy.w #$0019
    lda (battleActor),y
    bit.b #$80
    bne ShowGuestModeResultsAt5A
    rep #$20
    ldy.w #$0003
    lda (battleResult),y
    bit.w #$E000
    sep #$20
    beq ShowGuestModeResultsAt5A
    lda.b #$00
    xba
    lda.w wBattlePacketCount
    tax
    lda.b battleWorkA
    sta.w wBattlePacketActor,x
    inc.w wBattlePacketCount
ShowGuestModeResultsAt5A:
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    pla
    dec a
    bne ShowGuestModeResultsLoop1E
    lda.w wBattlePacketCount
    beq ShowGuestModeResultsAt81
    lda.b #$00
    sta.w wBattleAnimation
    lda.b #$14
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l RestoreBattlePacket
ShowGuestModeResultsAt81:
    plx
    stx.b battleActor
    plx
    stx.b battleResult
    rts
ShowGuestModeResultsEnd:
.ENDS

; In mode 0C compare guest and enemy HP to switch between formations 0C and 0D.
.BANK 2 SLOT 0
.ORG $FA5A
.SECTION "CheckGuestFormation" FORCE
CheckGuestFormation:
    lda.w wBattleMode
    cmp.b #$0C
    bne CheckGuestFormationAt3E
    lda.b battleFormation
    and.b #$7F
    sta.b battleWorkA
    ldx.w wGrowthExcluded
    stx.b battleActor
    rep #$20
    ldy.w #$0014
    lda (battleActor),y
    cmp.w wBattleFirstEnemyHP
    sep #$20
    bcs CheckGuestFormationAt24
    lda.b #$0C
    bra CheckGuestFormationAt26
CheckGuestFormationAt24:
    lda.b #$0D
CheckGuestFormationAt26:
    cmp.b battleWorkA
    beq CheckGuestFormationAt3E
    sta.b battleWorkA
    sta.w wBattleSetupFormation
    lda.b battleFormation
    and.b #$80
    ora.b battleWorkA
    sta.b battleFormation
    jsr.w RefreshGuestPositions
    jsl.l SetFormationEnemyLevels
CheckGuestFormationAt3E:
    rts
CheckGuestFormationEnd:
.ENDS

; Build the party list without the guest and emit the guest as enemy zero.
.BANK 2 SLOT 0
.ORG $FA99
.SECTION "RefreshGuestPositions" FORCE
RefreshGuestPositions:
    jsr.w ClearPartyBounds
    jsr.w BuildBattlePartyBounds
    jsl.l ClearBattlePacket
    ldx.w #$164B
    stx.b battleCommand
    ldx.w #$0F42
    stx.b battleResult
    lda.b battlePartySize
    dec a
RefreshGuestPositionsLoop17:
    pha
    rep #$20
    ldy.w #$0001
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    sep #$20
    ldy.w #$0003
    lda (battleCommand),y
    ldy.w #$0002
    sta (battleResult),y
    ldy.w #$0004
    lda (battleCommand),y
    ldy.w #$0003
    sta (battleResult),y
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$0009
    sta.b battleCommand
    lda.b battleResult
    clc
    adc.w #$0006
    sta.b battleResult
    sep #$20
    pla
    dec a
    bne RefreshGuestPositionsLoop17
    lda.b battleEnemyCount
    pha
    stz.b battleEnemyCount
    jsr.w MoveLastSpriteToEnemies
    pla
    sta.b battleEnemyCount
    lda.b battlePartySize
    dec a
    sta.w wBattlePartySprites
    lda.b #$01
    sta.w wBattlePacketActor
    lda.b #$15
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    rts
RefreshGuestPositionsEnd:
.ENDS

; Mark the stage bit and subtract 500 from saved HP above 500,
; with a minimum of 1500 on that subtraction path.
.BANK 2 SLOT 0
.ORG $FB0B
.SECTION "MarkStageCleared" FORCE
MarkStageCleared:
    lda.b #$00
    xba
    lda.w wBattlePattern
    sec
    sbc.b #$06
    tax
    lda.l StageCompletionBits,x
    ora.w wBattleStageFlags
    sta.w wBattleStageFlags
    rep #$20
    lda.w wBattleStageHP
    cmp.w #$01F4
    beq MarkStageClearedAt29
    bcc MarkStageClearedAt29
    sec
    sbc.w #$01F4
    cmp.w #$05DC
    bcs MarkStageClearedAt2C
MarkStageClearedAt29:
    lda.w #$05DC
MarkStageClearedAt2C:
    sta.w wBattleStageHP
    sep #$20
    lda.b battleOrderFlags
    ora.b #$10
    sta.b battleOrderFlags
    rts
MarkStageClearedEnd:
.ENDS

; Handle the pending transition. Either run combination 56
; or restore saved HP, recalculate the stage and play the return sequence.
.BANK 2 SLOT 0
.ORG $FB47
.SECTION "ResumeBattleStage" FORCE
ResumeBattleStage:
    lda.b battleOrderFlags
    bit.b #$10
    bne ResumeBattleStageAt09
    jmp.w ResumeBattleStageAtFA
ResumeBattleStageAt09:
    and.b #$EF
    sta.b battleOrderFlags
    lda.w wBattlePattern
    cmp.b #$05
    bne ResumeBattleStageAt17
    jmp.w ResumeBattleStageAtFA
ResumeBattleStageAt17:
    ldx.b battleCommand
    phx
    ldx.b battleResult
    phx
    ldx.b battleTarget
    phx
    ldx.b battleActor
    phx
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    jsl.l SaveBattlePacket
    jsl.l ClearBattlePacket
    lda.w wBattlePattern
    cmp.b #$06
    bcs ResumeBattleStageAt99
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    ldx.w #$15F1
    stx.b battleCommand
    ldx.w #$0F1D
    stx.b battleResult
    ldy.w #$0000
    lda.b #$05
    sta (battleCommand),y
    ldy.w #$0005
    lda.b #$80
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$05
    sta (battleCommand),y
    lda.b #$56
    sta.b battleActionID
    jsr.w LocateSideCommandName
    jsr.w DrawFixedBattleLabel
    jsl.l ShowBattleHeader
    jsr.w ResolveScenarioCombination
    lda.b #$05
    sta.w wBattlePacketActor
    lda.b #$01
    sta.w wBattlePacketCount
    lda.w wBattleAnimation
    cmp.b #$08
    beq ResumeBattleStageAt83
    lda.b #$06
ResumeBattleStageAt83:
    sta.w wBattleAnimation
    jsr.w FinalizeCommandActors
    jsr.w FillTargetFlags
    lda.b #$05
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    lda.b #$07
    bra ResumeBattleStageAtD1
ResumeBattleStageAt99:
    ldx.w wBattleStageHP
    stx.w wBattleFirstEnemyHP
    ldx.w wBattleStageMax
    stx.w $2016
    lda.w wBattleStageLow
    and.b #$0F
    lsr a
    lsr a
    sta.w wBattlePattern
    jsr.w RebuildStageEnemy
    lda.b #$03
    sta.w wBattleAnimation
    lda.b #$11
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    lda.b #$80
    sta.w wBattlePacketActor
    lda.b #$01
    sta.w wBattlePacketCount
    lda.b #$DA
    sta.w wBattleAnimation
    lda.b #$03
ResumeBattleStageAtD1:
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l ResetBattleMarkers
    jsl.l RestoreBattlePacket
    lda.b #$0D
    sta.w $159C
    sta.w $15AB
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    plx
    stx.b battleActor
    plx
    stx.b battleTarget
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
ResumeBattleStageAtFA:
    rts
ResumeBattleStageEnd:
.ENDS

; Assign the stage-specific ID, preserving HP unless the stage flag
; requests a fresh calculation. A special stage five starts at 4000.
.BANK 2 SLOT 0
.ORG $FC42
.SECTION "RebuildStageEnemy" FORCE
RebuildStageEnemy:
    lda.w wBattlePattern
    cmp.b #$04
    beq RebuildStageEnemyAt0B
    cmp.b #$05
    bne RebuildStageEnemyAt27
RebuildStageEnemyAt0B:
    lda.w wBattleStageOptions
    bit.b #$0F
    bne RebuildStageEnemyAt27
    ldx.w #$813F
    stx.w wBattleEnemies
    lda.w wBattlePattern
    cmp.b #$05
    bne RebuildStageEnemyAt3D
    ldx.w #$0FA0
    stx.w wBattleFirstEnemyHP
    bra RebuildStageEnemyAt3D
RebuildStageEnemyAt27:
    lda.w wBattlePattern
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FE9F82,x
    ora.w #$8000
    sta.w wBattleEnemies
    sep #$20
RebuildStageEnemyAt3D:
    ldx.w #$2000
    stx.b battleActor
    jsr.w LocateEnemyTemplate
    lda.b battleOrderFlags
    bit.b #$08
    beq RebuildStageEnemyAt4E
    jsr.w ScaleEnemyHP
RebuildStageEnemyAt4E:
    jsr.w ExpandEnemyAttributes
    jsl.l ComputeBattleWeaponMask
    jsl.l ComputeBattleSchoolMask
    jsr.w ApplyBattleArmor
    jsl.l FindBattleGuard
    jsl.l SnapshotBattleValues
    jsl.l SetSingleEnemyFlag
    rts
RebuildStageEnemyEnd:
.ENDS

; Update the mode 12 party poses and conditionally preserve the final action.
.BANK 2 SLOT 0
.ORG $FCAB
.SECTION "CaptureStageState" FORCE
CaptureStageState:
    lda.w wBattleMode
    cmp.b #$12
    bne CaptureStageStateAt0D
    jsr.w CaptureStagePoses
    jsr.w SaveFinishingPacket
CaptureStageStateAt0D:
    rts
CaptureStageStateEnd:
.ENDS

; Clear five words and fill each active pose unless combat has ended.
.BANK 2 SLOT 0
.ORG $FCB9
.SECTION "CaptureStagePoses" FORCE
CaptureStagePoses:
    ldx.b battleCommand
    phx
    ldx.b battleResult
    phx
    ldx.b battleSlot
    phx
    ldx.b battleActor
    phx
    lda.b battleFlags
    bit.b #$01
    bne CaptureStagePosesAt54
    ldx.w #$0000
    txa
CaptureStagePosesLoop16:
    sta.w wBattlePoseFlags,x
    inx
    cpx.w #$000A
    bne CaptureStagePosesLoop16
    ldx.w #$153D
    stx.b battleCommand
    ldx.w #$1B04
    stx.b battleResult
    stz.b battleSlot
    stz.b $A3
    ldx.w #$2280
    stx.b battleActor
    lda.b battlePartySize
CaptureStagePosesLoop34:
    pha
    jsr.w ComputeActorFlags
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    inc.b battleResult
    inc.b battleResult
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne CaptureStagePosesLoop34
CaptureStagePosesAt54:
    plx
    stx.b battleActor
    plx
    stx.b battleSlot
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
    rts
CaptureStagePosesEnd:
.ENDS

; For the matching exit and outcome keep command byte six, stage and 113 bytes.
.BANK 2 SLOT 0
.ORG $FD1A
.SECTION "SaveFinishingPacket" FORCE
SaveFinishingPacket:
    lda.b battleFlags
    bit.b #$01
    beq SaveFinishingPacketAt2F
    lda.b battleOutcome
    cmp.b #$00
    bne SaveFinishingPacketAt2F
    lda.b battleOutcomeSide
    cmp.b #$02
    bne SaveFinishingPacketAt2F
    ldy.w #$0006
    lda (battleCommand),y
    sta.w wBattleLastCommand
    lda.w wBattlePattern
    sta.w wBattleLastStage
    ldx.w #$0000
SaveFinishingPacketLoop23:
    lda.w wBattleMessage,x
    sta.w wBattleLastPacket,x
    inx
    cpx.w #$0071
    bne SaveFinishingPacketLoop23
SaveFinishingPacketAt2F:
    rts
SaveFinishingPacketEnd:
.ENDS

; Save the same fields for a mode 12 nested action without checking outcome.
.BANK 2 SLOT 0
.ORG $FD4A
.SECTION "SaveNestedPacket" FORCE
SaveNestedPacket:
    lda.w wBattleMode
    cmp.b #$12
    bne SaveNestedPacketAt24
    ldy.w #$0006
    lda (battleCommand),y
    sta.w wBattleLastCommand
    lda.w wBattlePattern
    sta.w wBattleLastStage
    ldx.w #$0000
SaveNestedPacketLoop18:
    lda.w wBattleMessage,x
    sta.w wBattleLastPacket,x
    inx
    cpx.w #$0071
    bne SaveNestedPacketLoop18
SaveNestedPacketAt24:
    rts
SaveNestedPacketEnd:
.ENDS
