; D6. Copy four bytes into the 1021 and 1023 shadow words.
.BANK 1 SLOT 0
.ORG $3B03
.SECTION "FxSetShadowPair" FORCE
FxSetShadowPair:
    rep #$20
    lda.w wC1Param1
    sta.w $1021
    lda.w wC1Param3
    sta.w $1023
    sep #$20
    rts
FxSetShadowPairEnd:
.ENDS

; 9A. Load the counter, advancing by three when result bit 0 is set.
.BANK 1 SLOT 0
.ORG $3B14
.SECTION "FxSetResultTimer" FORCE
FxSetResultTimer:
    lda.w wC1Param1
    sta.w wC1TrackCounter,y
    lda.w wC1TrackFlip,y
    bit.b #$01
    bne FxSetResultTimerAt0E
    rts
FxSetResultTimerAt0E:
    lda.b #$03
    sta.w wC1CommandLength
    rts
FxSetResultTimerEnd:
.ENDS

; E5. Repeat party attribute bit 6 in both upper track attribute bits.
.BANK 1 SLOT 0
.ORG $3B28
.SECTION "FxCopyPartyFacing" FORCE
FxCopyPartyFacing:
    lda.w wC1TrackActor,y
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1PartyAttrs,x
    and.b #$40
    sta.w $0D64
    lda.w wC1TrackAttrs,y
    and.b #$3F
    ora.w $0D64
    asl.w $0D64
    ora.w $0D64
    sta.w wC1TrackAttrs,y
    rts
FxCopyPartyFacingEnd:
.ENDS

; 95. Set mode bit 2 for condition selector 2.
.BANK 1 SLOT 0
.ORG $3B4B
.SECTION "FxLatchCondition" FORCE
FxLatchCondition:
    lda.b #$04
    tsb.w wC1EffectMode
    rts
FxLatchConditionEnd:
.ENDS

; 9C. Test result count, scene, target, environment or backdrop according to selector.
.BANK 1 SLOT 0
.ORG $3B51
.SECTION "FxBranchOnScene" FORCE
FxBranchOnScene:
    lda.w wC1Param1
    cmp.b #$00
    beq FxBranchOnSceneAt23
    dec a
    beq FxBranchOnSceneAt2B
    dec a
    beq FxBranchOnSceneAt33
    dec a
    beq FxBranchOnSceneAt3B
    dec a
    beq FxBranchOnSceneAt43
    dec a
    beq FxBranchOnSceneAt4B
    dec a
    beq FxBranchOnSceneAt5B
    dec a
    beq FxBranchOnSceneAt65
    dec a
    beq FxBranchOnSceneAt6F
    dec a
    beq FxBranchOnSceneAt79
    rts
FxBranchOnSceneAt23:
    lda.w wC1Results
    cmp.b #$02
    beq TakeSceneBranch
    rts
FxBranchOnSceneAt2B:
    lda.w wC1Results
    cmp.b #$03
    beq TakeSceneBranch
    rts
FxBranchOnSceneAt33:
    lda.w wC1EffectMode
    bit.b #$04
    bne TakeSceneBranch
    rts
FxBranchOnSceneAt3B:
    lda.w wC1SceneFlags
    bit.b #$30
    bne TakeSceneBranch
    rts
FxBranchOnSceneAt43:
    lda.w wC1Bg1X
    cmp.b #$00
    beq TakeSceneBranch
    rts
FxBranchOnSceneAt4B:
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne FxBranchOnSceneAt53
    rts
FxBranchOnSceneAt53:
    lda.w wC1EntryFlags
    bit.b #$40
    bne TakeSceneBranch
    rts
FxBranchOnSceneAt5B:
    lda.w wC1Environment
    and.b #$38
    cmp.b #$20
    beq TakeSceneBranch
    rts
FxBranchOnSceneAt65:
    lda.w wC1Environment
    and.b #$38
    cmp.b #$08
    beq TakeSceneBranch
    rts
FxBranchOnSceneAt6F:
    lda.w wC1Environment
    and.b #$38
    cmp.b #$10
    beq TakeSceneBranch
    rts
FxBranchOnSceneAt79:
    lda.w wC1BackdropId
    cmp.b #$32
    beq TakeSceneBranch
    rts
FxBranchOnSceneEnd:
.ENDS

; Suppress normal advance and replace the script pointer with parameters 2..3.
.BANK 1 SLOT 0
.ORG $3BD2
.SECTION "TakeSceneBranch" FORCE
TakeSceneBranch:
    stz.w wC1CommandLength
    rep #$20
    lda.w wC1Param2
    sta.w wC1TrackPc,y
    sep #$20
    rts
TakeSceneBranchEnd:
.ENDS

; 9D. For parameter zero, enemy target and scene bit 1, clear active.
.BANK 1 SLOT 0
.ORG $3BE0
.SECTION "FxStopOnEnemyScene" FORCE
FxStopOnEnemyScene:
    lda.w wC1Param1
    cmp.b #$00
    beq FxStopOnEnemySceneAt08
    rts
FxStopOnEnemySceneAt08:
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne FxStopOnEnemySceneAt10
    rts
FxStopOnEnemySceneAt10:
    lda.w wC1SceneFlags
    bit.b #$02
    bne FxStopOnEnemySceneAt18
    rts
FxStopOnEnemySceneAt18:
    lda.w wC1TrackControl,y
    and.b #$7F
    sta.w wC1TrackControl,y
    rts
FxStopOnEnemySceneEnd:
.ENDS

; 92. Clear the target enemy record flags.
.BANK 1 SLOT 0
.ORG $3C01
.SECTION "FxDisableEnemy" FORCE
FxDisableEnemy:
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne FxDisableEnemyAt08
    rts
FxDisableEnemyAt08:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    stz.w wC1EnemyFlags,x
    rts
FxDisableEnemyEnd:
.ENDS

; AC. XOR scene flags with the operand.
.BANK 1 SLOT 0
.ORG $3C13
.SECTION "FxToggleSceneMode" FORCE
FxToggleSceneMode:
    lda.w wC1SceneMode
    eor.w wC1Param1
    sta.w wC1SceneMode
    rts
FxToggleSceneModeEnd:
.ENDS

; 93. Activate the target's reserved slot, with enemy indices biased by five.
.BANK 1 SLOT 0
.ORG $3C1D
.SECTION "FxActivateReaction" FORCE
FxActivateReaction:
    lda.w wC1TrackTarget,y
    bit.b #$80
    beq FxActivateReactionAt0C
    and.b #$7F
    clc
    adc.b #$05
FxActivateReactionAt0C:
    sta.l WRMPYA
    lda.b #$1F
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    rep #$20
    lda.l RDMPYL
    tax
    sep #$20
    lda.w wC1TrackControl,x
    ora.b #$80
    sta.w wC1TrackControl,x
    bra TestReactionStatus
FxActivateReactionEnd:
.ENDS

; 94. Activate ten reserved slots.
.BANK 1 SLOT 0
.ORG $3C4A
.SECTION "FxActivateAllReactions" FORCE
FxActivateAllReactions:
    ldx.w #$0000
FxActivateAllReactionsLoop03:
    lda.w wC1TrackControl,x
    ora.b #$80
    sta.w wC1TrackControl,x
    rep #$20
    txa
    clc
    adc.w #$001F
    tax
    sep #$20
    cpx.w #$0136
    bne FxActivateAllReactionsLoop03
FxActivateAllReactionsEnd:
.ENDS

; Scan 14-byte results for status mask 1840 and latch mode bit 3.
.BANK 1 SLOT 0
.ORG $3C64
.SECTION "TestReactionStatus" FORCE
TestReactionStatus:
    lda.w wC1Results
    cmp.b #$00
    bne TestReactionStatusAt08
    rts
TestReactionStatusAt08:
    sta.w $0D6F
    ldx.w #$0000
TestReactionStatusLoop0E:
    lda.w wC1ResultStatus,x
    bit.b #$40
    bne TestReactionStatusAt2C
    lda.w wC1ResultStatusHi,x
    bit.b #$18
    bne TestReactionStatusAt2C
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    dec.w $0D6F
    bne TestReactionStatusLoop0E
    rts
TestReactionStatusAt2C:
    lda.b #$08
    tsb.w wC1EffectMode
    rts
TestReactionStatusEnd:
.ENDS

; 62. Swap the word at F30C and mix with the local seed and 3567.
; Use the hardware remainder plus a bias for the byte at track+param1.
.BANK 1 SLOT 0
.ORG $3C96
.SECTION "FxWriteRandomByte" FORCE
FxWriteRandomByte:
    lda.w wC1Param1
    rep #$20
    and.w #$00FF
    sta.w $0D64
    tya
    clc
    adc.w $0D64
    tax
    lda.w $F30C
    xba
    clc
    adc.w wC1VisualRandom
    adc.w #$3567
    sta.w wC1VisualRandom
    sta.l WRDIVL
    sep #$20
    lda.w wC1Param2
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    lda.l RDMPYL
    clc
    adc.w wC1Param3
    sta.w wC1TrackPc,x
    rts
FxWriteRandomByteEnd:
.ENDS

; B9. Jump when the track's final byte intersects the operand mask.
.BANK 1 SLOT 0
.ORG $3CD4
.SECTION "FxBranchOnResult" FORCE
FxBranchOnResult:
    lda.w wC1TrackFlip,y
    bit.w wC1Param1
    beq FxBranchOnResultAt15
    stz.w wC1CommandLength
    rep #$20
    lda.w wC1Param2
    sta.w wC1TrackPc,y
    sep #$20
FxBranchOnResultAt15:
    rts
FxBranchOnResultEnd:
.ENDS

; BA. On a match replace the control byte with the low seven result bits.
.BANK 1 SLOT 0
.ORG $3CEA
.SECTION "FxStopOnResult" FORCE
FxStopOnResult:
    lda.w wC1TrackFlip,y
    bit.w wC1Param1
    beq FxStopOnResultAt0D
    and.b #$7F
    sta.w wC1TrackControl,y
FxStopOnResultAt0D:
    rts
FxStopOnResultEnd:
.ENDS

; BC. Compare actor or target side. Save PC+4 and jump, or advance four on mismatch.
.BANK 1 SLOT 0
.ORG $3CF8
.SECTION "FxCallOnSide" FORCE
FxCallOnSide:
    lda.w wC1Param1
    pha
    bit.b #$01
    bne FxCallOnSideAt0D
    lda.w wC1TrackActor,y
    bra FxCallOnSideAt10
FxCallOnSideAt0D:
    lda.w wC1TrackTarget,y
FxCallOnSideAt10:
    and.b #$80
    sta.w $0D64
    pla
    and.b #$80
    cmp.w $0D64
    beq FxCallOnSideAt23
    lda.b #$04
    sta.w wC1CommandLength
    rts
FxCallOnSideAt23:
    rep #$20
    lda.w wC1TrackPc,y
    inc a
    inc a
    inc a
    inc a
    sta.w wC1TrackReturn,y
    lda.w wC1Param2
    sta.w wC1TrackPc,y
    sep #$20
    rts
FxCallOnSideEnd:
.ENDS

; BB. Compare the selected actor or target side against bit 7.
.BANK 1 SLOT 0
.ORG $3D30
.SECTION "FxBranchOnSide" FORCE
FxBranchOnSide:
    lda.w wC1Param1
    pha
    bit.b #$01
    bne FxBranchOnSideAt0D
    lda.w wC1TrackActor,y
    bra FxBranchOnSideAt10
FxBranchOnSideAt0D:
    lda.w wC1TrackTarget,y
FxBranchOnSideAt10:
    and.b #$80
    sta.w $0D64
    pla
    and.b #$80
    cmp.w $0D64
    beq FxBranchOnSideAt1E
    rts
FxBranchOnSideAt1E:
    stz.w wC1CommandLength
    rep #$20
    lda.w wC1Param2
    sta.w wC1TrackPc,y
    sep #$20
    rts
FxBranchOnSideEnd:
.ENDS

; BD. Branch on bit 1 of the final track byte.
.BANK 1 SLOT 0
.ORG $3D5C
.SECTION "FxBranchOnSecondResult" FORCE
FxBranchOnSecondResult:
    lda.w wC1TrackFlip,y
    bit.b #$02
    beq FxBranchOnSecondResultAt14
    stz.w wC1CommandLength
    rep #$20
    lda.w wC1Param1
    sta.w wC1TrackPc,y
    sep #$20
FxBranchOnSecondResultAt14:
    rts
FxBranchOnSecondResultEnd:
.ENDS

; A4. Select results or participants with bit 1. Set or clear corresponding
; party bits with bit 0. A large enemy can select bit 6.
.BANK 1 SLOT 0
.ORG $3D71
.SECTION "FxUpdateActorMask" FORCE
FxUpdateActorMask:
    lda.w wC1Param1
    bit.b #$02
    bne FxUpdateActorMaskAt72
    lda.w wC1Results
    cmp.b #$00
    bne FxUpdateActorMaskAt0F
    rts
FxUpdateActorMaskAt0F:
    ldx.w #$0000
FxUpdateActorMaskLoop12:
    pha
    lda.w wC1ResultStatus,x
    bit.b #$01
    bne FxUpdateActorMaskAt50
    lda.w wC1ResultStatusHi,x
    bit.b #$04
    bne FxUpdateActorMaskAt50
    lda.w wC1ResultSpecial,x
    bit.b #$80
    bne FxUpdateActorMaskAt50
    lda.w wC1ResultTarget,x
    bit.b #$80
    bne FxUpdateActorMaskAt5F
    inc a
    sta.w $0D6F
    lda.b #$01
FxUpdateActorMaskLoop35:
    clc
    rol a
    dec.w $0D6F
    bne FxUpdateActorMaskLoop35
    clc
    ror a
FxUpdateActorMaskLoop3E:
    pha
    lda.w wC1Param1
    bit.b #$01
    bne FxUpdateActorMaskAt4C
    pla
    trb.w wC1ActorMask
    bra FxUpdateActorMaskAt50
FxUpdateActorMaskAt4C:
    pla
    tsb.w wC1ActorMask
FxUpdateActorMaskAt50:
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    pla
    dec a
    bne FxUpdateActorMaskLoop12
    rts
FxUpdateActorMaskAt5F:
    jsr.w LocateEnemyImage
    phy
    ldy.w $0D64
    lda.w wC1EnemyLayout,y
    ply
    bit.b #$20
    beq FxUpdateActorMaskAt50
    lda.b #$40
    bra FxUpdateActorMaskLoop3E
FxUpdateActorMaskAt72:
    lda.w wBattlePacketCount
    cmp.b #$00
    bne FxUpdateActorMaskAt7A
    rts
FxUpdateActorMaskAt7A:
    ldx.w #$0000
FxUpdateActorMaskLoop7D:
    pha
    lda.w wBattlePacketActor,x
    bit.b #$80
    bne FxUpdateActorMaskAtA6
    inc a
    sta.w $0D6F
    lda.b #$01
FxUpdateActorMaskLoop8B:
    clc
    rol a
    dec.w $0D6F
    bne FxUpdateActorMaskLoop8B
    clc
    ror a
    pha
    lda.w wC1Param1
    bit.b #$01
    bne FxUpdateActorMaskAtA2
    pla
    trb.w wC1ActorMask
    bra FxUpdateActorMaskAtA6
FxUpdateActorMaskAtA2:
    pla
    tsb.w wC1ActorMask
FxUpdateActorMaskAtA6:
    inx
    pla
    dec a
    bne FxUpdateActorMaskLoop7D
    rts
FxUpdateActorMaskEnd:
.ENDS

; A3. Copy twelve colors per eligible party target or a full special enemy palette.
.BANK 1 SLOT 0
.ORG $3E1D
.SECTION "FxRecolorResults" FORCE
FxRecolorResults:
    lda.w wC1Param1
    cmp.b #$FF
    bne FxRecolorResultsAt0A
    jmp.w RecolorParticipants
FxRecolorResultsAt0A:
    lda.w wC1Results
    cmp.b #$00
    bne FxRecolorResultsAt12
    rts
FxRecolorResultsAt12:
    ldx.w #$0000
RecolorRemainingResults:
    phy
FxRecolorResultsLoop16:
    pha
    lda.w wC1ResultStatus,x
    bit.b #$01
    bne FxRecolorResultsAt6D
    lda.w wC1ResultStatusHi,x
    bit.b #$04
    bne FxRecolorResultsAt6D
    lda.w wC1ResultSpecial,x
    bit.b #$80
    bne FxRecolorResultsAt6D
    lda.w wC1ResultTarget,x
    bit.b #$80
    bne FxRecolorResultsAt7D
    phx
    lda.b #$0C
    sta.w $0D6F
    stz.w $0D70
    lda.w wC1ResultTarget,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tay
    lda.w wC1Param1
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$7B00
    tax
FxRecolorResultsLoop5A:
    lda.l $E20004,x
    sta.w $CB08,y
    inx
    inx
    iny
    iny
    dec.w $0D6F
    bne FxRecolorResultsLoop5A
    sep #$20
    plx
FxRecolorResultsAt6D:
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    pla
    dec a
    bne FxRecolorResultsLoop16
    ply
    rts
FxRecolorResultsAt7D:
    jsr.w LocateEnemyImage
    ldy.w $0D64
    lda.w wC1EnemyLayout,y
    bit.b #$30
    beq FxRecolorResultsAt6D
    phx
    rep #$20
    lda.w wC1Param1
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$7B00
    tax
    ldy.w #$0000
FxRecolorResultsLoopA0:
    lda.l $E20000,x
    sta.w $CBC0,y
    inx
    inx
    iny
    iny
    cpy.w #$0020
    bne FxRecolorResultsLoopA0
    sep #$20
    plx
    bra FxRecolorResultsAt6D
FxRecolorResultsEnd:
.ENDS

; FF selects palette processing for participating party actors instead.
.BANK 1 SLOT 0
.ORG $3ED2
.SECTION "RecolorParticipants" FORCE
RecolorParticipants:
    lda.w wBattlePacketCount
    cmp.b #$00
    bne RecolorParticipantsAt08
    rts
RecolorParticipantsAt08:
    ldx.w #$0000
RecolorParticipantsLoop0B:
    pha
    lda.w wBattlePacketActor,x
    bit.b #$80
    bne RecolorParticipantsAt29
    clc
    adc.b #$08
    sta.w wC1Param1
    lda.w wBattlePacketEquipment,x
    and.b #$7F
    clc
    adc.b #$08
    sta.w wC1Param2
    phx
    jsr.w FxLoadSixteenColors
    plx
RecolorParticipantsAt29:
    inx
    pla
    dec a
    bne RecolorParticipantsLoop0B
    rts
RecolorParticipantsEnd:
.ENDS

; A5. Save 512 working palette bytes at 0A60.
.BANK 1 SLOT 0
.ORG $3F01
.SECTION "FxSaveColors" FORCE
FxSaveColors:
    rep #$20
    ldx.w #$0000
FxSaveColorsLoop05:
    lda.w wC1Palette,x
    sta.w wC1SavedColors,x
    inx
    inx
    cpx.w #$0200
    bne FxSaveColorsLoop05
    sep #$20
    rts
FxSaveColorsEnd:
.ENDS

; A6. Restore the saved working colors.
.BANK 1 SLOT 0
.ORG $3F16
.SECTION "FxRestoreColors" FORCE
FxRestoreColors:
    rep #$20
    ldx.w #$0000
FxRestoreColorsLoop05:
    lda.w wC1SavedColors,x
    sta.w wC1Palette,x
    inx
    inx
    cpx.w #$0200
    bne FxRestoreColorsLoop05
    sep #$20
    rts
FxRestoreColorsEnd:
.ENDS

; 67. Require a single result with bit 0 and select command DC18.
.BANK 1 SLOT 0
.ORG $3F2B
.SECTION "FxCueSingleResult" FORCE
FxCueSingleResult:
    lda.w wC1TrackFlip,y
    bit.b #$01
    bne FxCueSingleResultAt08
    rts
FxCueSingleResultAt08:
    lda.w wC1Results
    cmp.b #$01
    beq FxCueSingleResultAt10
    rts
FxCueSingleResultAt10:
    rep #$20
    lda.w #$DC18
    sta.w wC1Param1
    sep #$20
FxCueSingleResultEnd:
.ENDS

; 65. Suppress the actor cue when mode bit 3 is set.
.BANK 1 SLOT 0
.ORG $3F45
.SECTION "FxCueActor" FORCE
FxCueActor:
    lda.w wC1EffectMode
    bit.b #$08
    beq FxSendActorCue
    rts
FxCueActorEnd:
.ENDS

; B3. Use actor center X for the third command byte unless request bits 22 suppress it.
.BANK 1 SLOT 0
.ORG $3F4D
.SECTION "FxSendActorCue" FORCE
FxSendActorCue:
    lda.w wBattleRequest
    bit.b #$22
    beq FxSendActorCueAt08
    rts
FxSendActorCueAt08:
    rep #$20
    lda.w wC1Param1
    sta.w wSoundCommand
    sep #$20
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    lda.w $0D64
    sta.w wC1CommandPan
    jsl.l ProcessSoundCommand
    rts
FxSendActorCueEnd:
.ENDS

; 66. Use target center X with both suppression gates.
.BANK 1 SLOT 0
.ORG $3F70
.SECTION "FxCueTarget" FORCE
FxCueTarget:
    lda.w wC1EffectMode
    bit.b #$08
    beq FxCueTargetAt08
    rts
FxCueTargetAt08:
    lda.w wBattleRequest
    bit.b #$22
    beq FxCueTargetAt10
    rts
FxCueTargetAt10:
    rep #$20
    lda.w wC1Param1
    sta.w wSoundCommand
    sep #$20
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    lda.w $0D64
    sta.w wC1CommandPan
    jsl.l ProcessSoundCommand
    rts
FxCueTargetEnd:
.ENDS

; 63. Use fixed center 80 with both suppression gates.
.BANK 1 SLOT 0
.ORG $3F9B
.SECTION "FxCueCenter" FORCE
FxCueCenter:
    lda.w wC1EffectMode
    bit.b #$08
    beq FxCueCenterAt08
    rts
FxCueCenterAt08:
    lda.w wBattleRequest
    bit.b #$22
    beq FxCueCenterAt10
    rts
FxCueCenterAt10:
    rep #$20
    lda.w wC1Param1
    sta.w wSoundCommand
    sep #$20
    lda.b #$80
    sta.w wC1CommandPan
    jsl.l ProcessSoundCommand
    rts
FxCueCenterEnd:
.ENDS

; 64. Issue command F2 with a one-byte argument unless suppressed.
.BANK 1 SLOT 0
.ORG $3FBF
.SECTION "FxSendF2" FORCE
FxSendF2:
    lda.w wBattleRequest
    bit.b #$22
    beq FxSendF2At08
    rts
FxSendF2At08:
    lda.b #$F2
    sta.w wSoundCommand
    lda.w wC1Param1
    sta.w wSoundArgument
    jsl.l ProcessSoundCommand
    rts
FxSendF2End:
.ENDS

; 3C. Store the operand word at 1033.
.BANK 1 SLOT 0
.ORG $3FD7
.SECTION "FxSetFrameWord" FORCE
FxSetFrameWord:
    rep #$20
    lda.w wC1Param1
    sta.w $1033
    sep #$20
    rts
FxSetFrameWordEnd:
.ENDS

; A2. Select results or the full enemy list by bit 7. Mirror bit 0 into effect flag 1.
.BANK 1 SLOT 0
.ORG $3FE2
.SECTION "FxMapEnemies" FORCE
FxMapEnemies:
    lda.w wC1Param1
    pha
    bit.b #$80
    beq FxMapEnemiesAt0D
    jsr.w MapResultEnemies
    bra FxMapEnemiesAt10
FxMapEnemiesAt0D:
    jsr.w MapActiveEnemies
FxMapEnemiesAt10:
    pla
    bit.b #$01
    beq FxMapEnemiesAt1B
    lda.b #$02
    tsb.w wC1EffectFlags
    rts
FxMapEnemiesAt1B:
    lda.b #$02
    trb.w wC1EffectFlags
    rts
FxMapEnemiesEnd:
.ENDS

; Filter rejected, special-layout and non-enemy targets before drawing.
.BANK 1 SLOT 0
.ORG $4003
.SECTION "MapResultEnemies" FORCE
MapResultEnemies:
    lda.w wC1Results
    cmp.b #$00
    bne MapResultEnemiesAt08
    rts
MapResultEnemiesAt08:
    sta.w $0D7B
    ldx.w #$0000
    phy
MapResultEnemiesLoop0F:
    lda.w wC1ResultStatus,x
    bit.b #$01
    bne MapResultEnemiesAt3B
    lda.w wC1ResultSpecial,x
    bit.b #$80
    bne MapResultEnemiesAt3B
    lda.w wC1ResultTarget,x
    bit.b #$80
    beq MapResultEnemiesAt3B
    jsr.w LocateEnemyImage
    ldy.w $0D64
    lda.w wC1EnemyLayout,y
    bit.b #$30
    bne MapResultEnemiesAt3B
    phx
    lda.b #$24
    sta.w $0D67
    jsr.w MapEnemyBlocks
    plx
MapResultEnemiesAt3B:
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    dec.w $0D7B
    bne MapResultEnemiesLoop0F
    ply
    bra RequestEnemyMap
MapResultEnemiesEnd:
.ENDS

; Draw active ordinary enemies from all five slots.
.BANK 1 SLOT 0
.ORG $4050
.SECTION "MapActiveEnemies" FORCE
MapActiveEnemies:
    phy
    lda.b #$05
    sta.w $0D7B
    ldy.w #$0000
MapActiveEnemiesLoop09:
    lda.w wC1EnemyLayout,y
    bit.b #$30
    bne MapActiveEnemiesAt1A
    lda.w wC1EnemyFlags,y
    bit.b #$80
    beq MapActiveEnemiesAt1A
    jsr.w MapEnemyImage
MapActiveEnemiesAt1A:
    rep #$20
    tya
    clc
    adc.w #$0024
    tay
    sep #$20
    dec.w $0D7B
    bne MapActiveEnemiesLoop09
    ply
MapActiveEnemiesEnd:
.ENDS

; Queue a 0400-byte transfer to 7C00 by setting the busy bit.
.BANK 1 SLOT 0
.ORG $407A
.SECTION "RequestEnemyMap" FORCE
RequestEnemyMap:
    ldx.w #$3A00
    stx.w wC1DmaSource
    ldx.w #$7C00
    stx.w wC1DmaVram
    ldx.w #$0400
    stx.w wC1DmaBytes
    lda.b #$7E
    sta.w wC1DmaBank
    lda.b #$80
    tsb.w wC1Transfer
    rts
RequestEnemyMapEnd:
.ENDS

; A8. Select actor or target and reset both integer positions from their cells.
.BANK 1 SLOT 0
.ORG $4097
.SECTION "FxRebaseActor" FORCE
FxRebaseActor:
    lda.w wC1Param1
    cmp.b #$01
    beq FxRebaseActorAt0C
    lda.w wC1TrackActor,y
    bra FxRebaseActorAt0F
FxRebaseActorAt0C:
    lda.w wC1TrackTarget,y
FxRebaseActorAt0F:
    pha
    jsr.w LoadActorHome
    pla
    bit.b #$80
    bne FxRebaseActorAt2D
    lda.w $0D64
    sta.w wC1PartyX,x
    lda.w $0D66
    sta.w wC1PartyY,x
    lda.b #$00
    sta.w wC1PartyXHigh,x
    sta.w wC1PartyYHigh,x
    rts
FxRebaseActorAt2D:
    lda.w $0D64
    sta.w wC1EnemyX,x
    lda.w $0D66
    sta.w wC1EnemyY,x
    lda.b #$00
    sta.w wC1EnemyXHigh,x
    sta.w wC1EnemyYHigh,x
    rts
FxRebaseActorEnd:
.ENDS

; A9. Divide twice the selected target extent by the low six operand bits.
; Write the quotient to amplitude or the second counter according to bit 6.
.BANK 1 SLOT 0
.ORG $40D9
.SECTION "FxMeasureTarget" FORCE
FxMeasureTarget:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    lda.w wC1Param1
    bit.b #$80
    bne FxMeasureTargetAt14
    rep #$20
    lda.w $0D6A
    bra FxMeasureTargetAt19
FxMeasureTargetAt14:
    rep #$20
    lda.w $0D68
FxMeasureTargetAt19:
    asl a
    sta.l WRDIVL
    sep #$20
    lda.w wC1Param1
    and.b #$3F
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    lda.w wC1Param1
    bit.b #$40
    bne FxMeasureTargetAt3B
    lda.l $004214
    sta.w wC1TrackLoopCount,y
    rts
FxMeasureTargetAt3B:
    lda.l $004214
    sta.w wC1TrackAmplitude,y
    rts
FxMeasureTargetEnd:
.ENDS

; FE. Choose track position, screen center, or a vertical edge of actor or target.
.BANK 1 SLOT 0
.ORG $411C
.SECTION "FxSetPivot" FORCE
FxSetPivot:
    lda.w wC1Param1
    and.b #$F0
    cmp.b #$00
    beq FxSetPivotAt33
    cmp.b #$10
    beq FxSetPivotAt38
    cmp.b #$20
    beq FxSetPivotAt22
    rep #$20
    lda.w #$0080
    sta.w wC1TrackPivotX,y
    lda.w #$0070
    sta.w wC1TrackPivotY,y
    sep #$20
    rts
FxSetPivotAt22:
    rep #$20
    lda.w wC1TrackX,y
    sta.w wC1TrackPivotX,y
    lda.w wC1TrackY,y
    sta.w wC1TrackPivotY,y
    sep #$20
    rts
FxSetPivotAt33:
    lda.w wC1TrackActor,y
    bra FxSetPivotAt3B
FxSetPivotAt38:
    lda.w wC1TrackTarget,y
FxSetPivotAt3B:
    jsr.w MeasureActorCenter
    lda.w wC1Param1
    and.b #$0F
    beq FxSetPivotAt5A
    rep #$20
    lda.w $0D64
    sta.w wC1TrackPivotX,y
    lda.w $0D66
    sec
    sbc.w $0D68
    sta.w wC1TrackPivotY,y
    sep #$20
    rts
FxSetPivotAt5A:
    rep #$20
    lda.w $0D64
    sta.w wC1TrackPivotX,y
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w wC1TrackPivotY,y
    sep #$20
    rts
FxSetPivotEnd:
.ENDS

; F5. Alias the horizontal step word for phase.
.BANK 1 SLOT 0
.ORG $418B
.SECTION "FxSetPhase" FORCE
FxSetPhase:
    rep #$20
    lda.w wC1Param1
    sta.w wC1TrackStepX,y
    sep #$20
    rts
FxSetPhaseEnd:
.ENDS

; F8. Add the operand modulo 1024.
.BANK 1 SLOT 0
.ORG $4196
.SECTION "FxAddPhase" FORCE
FxAddPhase:
    rep #$20
    lda.w wC1TrackStepX,y
    clc
    adc.w wC1Param1
    and.w #$03FF
    sta.w wC1TrackStepX,y
    sep #$20
    rts
FxAddPhaseEnd:
.ENDS

; 0A. Carry forward both endpoints and weapon using result zero.
.BANK 1 SLOT 0
.ORG $41A8
.SECTION "FxSpawnE9" FORCE
FxSpawnE9:
    lda.w wC1TrackActor,y
    sta.w $0D64
    lda.w wC1TrackTarget,y
    sta.w $0D65
    lda.w wC1TrackWeapon,y
    sta.w $0D67
    ldx.w #$0000
    jmp.w QueueE9Result
FxSpawnE9End:
.ENDS

; 0C. The EA equivalent of 0A.
.BANK 1 SLOT 0
.ORG $41C0
.SECTION "FxSpawnEa" FORCE
FxSpawnEa:
    lda.w wC1TrackActor,y
    sta.w $0D64
    lda.w wC1TrackTarget,y
    sta.w $0D65
    lda.w wC1TrackWeapon,y
    sta.w $0D67
    ldx.w #$0000
    jmp.w QueueEaResult
FxSpawnEaEnd:
.ENDS

; 09. Repeat for each 14-byte result using its target and flags.
.BANK 1 SLOT 0
.ORG $41D8
.SECTION "FxSpawnE9Results" FORCE
FxSpawnE9Results:
    lda.w wC1TrackActor,y
    sta.w $0D64
    lda.w wC1TrackWeapon,y
    sta.w $0D67
    lda.w wC1Results
    ldx.w #$0000
FxSpawnE9ResultsLoop12:
    pha
    lda.w wC1ResultTarget,x
    sta.w $0D65
    jsr.w QueueE9Result
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    pla
    dec a
    bne FxSpawnE9ResultsLoop12
    rts
FxSpawnE9ResultsEnd:
.ENDS

; 0B. Append an EA group for each result.
.BANK 1 SLOT 0
.ORG $4203
.SECTION "FxSpawnEaResults" FORCE
FxSpawnEaResults:
    lda.w wC1TrackActor,y
    sta.w $0D64
    lda.w wC1TrackWeapon,y
    sta.w $0D67
    lda.w wC1Results
    ldx.w #$0000
FxSpawnEaResultsLoop12:
    pha
    lda.w wC1ResultTarget,x
    sta.w $0D65
    jsr.w QueueEaResult
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    pla
    dec a
    bne FxSpawnEaResultsLoop12
    rts
FxSpawnEaResultsEnd:
.ENDS

; A7. Copy one parameter to 104F.
.BANK 1 SLOT 0
.ORG $422E
.SECTION "FxSetFrameByte" FORCE
FxSetFrameByte:
    lda.w wC1Param1
    sta.w $104F
    rts
FxSetFrameByteEnd:
.ENDS

; A0. Set bits across the effect and actor mask bytes.
.BANK 1 SLOT 0
.ORG $4235
.SECTION "FxSetEffectFlags" FORCE
FxSetEffectFlags:
    rep #$20
    lda.w wC1Param1
    tsb.w wC1EffectFlags
    sep #$20
    rts
FxSetEffectFlagsEnd:
.ENDS

; A1. Clear selected bits across the same pair.
.BANK 1 SLOT 0
.ORG $4240
.SECTION "FxClearEffectFlags" FORCE
FxClearEffectFlags:
    rep #$20
    lda.w wC1Param1
    trb.w wC1EffectFlags
    sep #$20
    rts
FxClearEffectFlagsEnd:
.ENDS

; 61. Widen unsigned X and Y bytes into track coordinates.
.BANK 1 SLOT 0
.ORG $424B
.SECTION "FxSetPosition" FORCE
FxSetPosition:
    rep #$20
    lda.w wC1Param1
    and.w #$00FF
    sta.w wC1TrackX,y
    lda.w wC1Param2
    and.w #$00FF
    sta.w wC1TrackY,y
    sep #$20
    rts
FxSetPositionEnd:
.ENDS

; BF. Select a layer and reference point. Subtract that position from the aligned operands.
.BANK 1 SLOT 0
.ORG $4262
.SECTION "FxAnchorLayer" FORCE
FxAnchorLayer:
    lda.w wC1Param1
    and.b #$03
    ldx.w #$1011
    cmp.b #$00
    beq FxAnchorLayerAt16
    ldx.w #$1015
    cmp.b #$01
    beq FxAnchorLayerAt16
    ldx.w #$1019
FxAnchorLayerAt16:
    lda.w wC1Param2
    and.b #$07
    beq FxAnchorLayerAt64
    dec a
    beq FxAnchorLayerAt52
    dec a
    beq FxAnchorLayerAt4A
    dec a
    beq FxAnchorLayerAt38
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w $0D66
    bra FxAnchorLayerAt6A
FxAnchorLayerAt38:
    rep #$20
    lda.w wC1TrackX,y
    sta.w $0D64
    lda.w wC1TrackY,y
    sta.w $0D66
    sep #$20
    bra FxAnchorLayerAt6A
FxAnchorLayerAt4A:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    bra FxAnchorLayerAt6A
FxAnchorLayerAt52:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w $0D66
    bra FxAnchorLayerAt6A
FxAnchorLayerAt64:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
FxAnchorLayerAt6A:
    rep #$20
    lda.w wC1Param1
    and.w #$00F8
    sec
    sbc.w $0D64
    sta.w $0000,x
    lda.w wC1Param2
    and.w #$00F8
    sec
    sbc.w $0D66
    sta.w $0002,x
    sep #$20
    rts
FxAnchorLayerEnd:
.ENDS
