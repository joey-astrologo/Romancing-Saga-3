; Long entry from C2. A8 X16, 0F00 selects packet layout.
.BANK 1 SLOT 0
.ORG $0000
.SECTION "PresentBattle" FORCE
PresentBattle:
    jmp.w SelectPresentation
PresentBattleEnd:
.ENDS

; Long entry from FE. Prepare the frame and run the display update.
.BANK 1 SLOT 0
.ORG $0003
.SECTION "RefreshBattlePicture" FORCE
RefreshBattlePicture:
    jmp.w UpdatePictureFrame
RefreshBattlePictureEnd:
.ENDS

; Long entry for EA and FF callers. Word ID and destination at 0F00/02.
.BANK 1 SLOT 0
.ORG $0006
.SECTION "LoadEnemyPicture" FORCE
LoadEnemyPicture:
    jmp.w PreservePictureContext
LoadEnemyPictureEnd:
.ENDS

; Preserve P, indices, DB, D and full A. Decode with DB=7E and D=0.
.BANK 1 SLOT 0
.ORG $0009
.SECTION "PreservePictureContext" FORCE
PreservePictureContext:
    php
    phx
    phy
    phb
    phd
    rep #$20
    pha
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w BuildEnemyPicture
    rep #$20
    pla
    pld
    plb
    ply
    plx
    plp
    rtl
PreservePictureContextEnd:
.ENDS

; Use the caller's C1 work area without swapping interrupt handlers.
.BANK 1 SLOT 0
.ORG $002A
.SECTION "UpdatePictureFrame" FORCE
UpdatePictureFrame:
    jsr.w DrawBattleStatus
    jsr.w AnimateBattleScene
    rtl
UpdatePictureFrameEnd:
.ENDS

; Initialize video first on 00, 01, 19 and 1A. Message 1B tail-enters setup.
.BANK 1 SLOT 0
.ORG $0031
.SECTION "SelectPresentation" FORCE
SelectPresentation:
    lda.w wBattleMessage
    cmp.b #$00
    bne SelectPresentationAt0A
    jsr.w InitializeBattleVideo
SelectPresentationAt0A:
    cmp.b #$01
    bne SelectPresentationAt11
    jsr.w InitializeBattleVideo
SelectPresentationAt11:
    cmp.b #$19
    bne SelectPresentationAt18
    jsr.w InitializeBattleVideo
SelectPresentationAt18:
    cmp.b #$1A
    bne SelectPresentationAt1F
    jsr.w InitializeBattleVideo
SelectPresentationAt1F:
    cmp.b #$1B
    bne EnterPresentation
    jmp.w InitializeBattleVideo
SelectPresentationEnd:
.ENDS

; Disable NMI before changing DB, D and the vector. Install the C1 owner.
; The decrement cascade skips 12. An unhandled packet takes the full restore path.
.BANK 1 SLOT 0
.ORG $0057
.SECTION "EnterPresentation" FORCE
EnterPresentation:
    lda.b #$00
    sta.l NMITIMEN
    phd
    phb
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    stz.w $103B
    stz.w wC1Transfer
    jsr.w InstallC1VideoHandler
    lda.b #$81
    sta.l NMITIMEN
    lda.w wBattleMessage
    cmp.b #$00
    bne EnterPresentationAt2A
    jmp.w PresentBattleEntry
EnterPresentationAt2A:
    dec a
    bne EnterPresentationAt30
    jmp.w PresentShortPartyEntry
EnterPresentationAt30:
    dec a
    bne EnterPresentationAt36
    jmp.w PresentBattleAction
EnterPresentationAt36:
    dec a
    bne EnterPresentationAt3C
    jmp.w PresentBattleAction
EnterPresentationAt3C:
    dec a
    bne EnterPresentationAt42
    jmp.w PresentCombination
EnterPresentationAt42:
    dec a
    bne EnterPresentationAt48
    jmp.w PresentBattleAction
EnterPresentationAt48:
    dec a
    bne EnterPresentationAt4E
    jmp.w PresentBattleResult
EnterPresentationAt4E:
    dec a
    bne EnterPresentationAt54
    jmp.w PresentBattleResult
EnterPresentationAt54:
    dec a
    bne EnterPresentationAt5A
    jmp.w PresentRetainedCue
EnterPresentationAt5A:
    dec a
    bne EnterPresentationAt60
    jmp.w PresentClearedCue
EnterPresentationAt60:
    dec a
    bne EnterPresentationAt66
    jmp.w PresentPlacement
EnterPresentationAt66:
    dec a
    bne EnterPresentationAt6C
    jmp.w PresentAddedMember
EnterPresentationAt6C:
    dec a
    bne EnterPresentationAt72
    jmp.w PresentAddedEnemy
EnterPresentationAt72:
    dec a
    bne EnterPresentationAt78
    jmp.w PresentActorCue
EnterPresentationAt78:
    dec a
    bne EnterPresentationAt7E
    jmp.w PresentStatusCueA
EnterPresentationAt7E:
    dec a
    bne EnterPresentationAt84
    jmp.w PresentStatusCueB
EnterPresentationAt84:
    dec a
    bne EnterPresentationAt8A
    jmp.w PresentStandaloneResult
EnterPresentationAt8A:
    dec a
    bne EnterPresentationAt90
    jmp.w PresentSpecialPicture
EnterPresentationAt90:
    dec a
    dec a
    bne EnterPresentationAt97
    jmp.w PresentGroupCue
EnterPresentationAt97:
    dec a
    bne EnterPresentationAt9D
    jmp.w PresentCue14
EnterPresentationAt9D:
    dec a
    bne EnterPresentationAtA3
    jmp.w PresentCue15
EnterPresentationAtA3:
    dec a
    bne EnterPresentationAtA9
    jmp.w StartBattleEnvironment
EnterPresentationAtA9:
    dec a
    bne EnterPresentationAtAF
    jmp.w StopBattleEnvironment
EnterPresentationAtAF:
    dec a
    bne EnterPresentationAtB5
    jmp.w PresentRefresh
EnterPresentationAtB5:
    dec a
    bne EnterPresentationAtBB
    jmp.w PresentAlignedEntry
EnterPresentationAtBB:
    dec a
    bne EnterPresentationAtC1
    jmp.w PresentCenteredEntry
EnterPresentationAtC1:
    jmp.w ClearPresentationLayer
EnterPresentationEnd:
.ENDS

; 00. Run the optional first script group before the common entry group.
.BANK 1 SLOT 0
.ORG $011B
.SECTION "PresentBattleEntry" FORCE
PresentBattleEntry:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w ResetPresentationScroll
    stz.w $100A
    jsr.w QueueEntryBackdrop
    jsr.w PresentOptionalIntro
    jsr.w QueuePartyEntry
    lda.w wC1EntryFlags
    bit.b #$08
    beq PresentBattleEntryAt1E
    jsr.w RunBattleTracks
PresentBattleEntryAt1E:
    jsr.w QueueEnemyEntry
    jsr.w RunBattleTracks
    jsr.w RefreshAllPartyPoses
    jmp.w ClearPresentationLayer
PresentBattleEntryEnd:
.ENDS

; 01. Retire the last party record using (count-1)*19, then reload enemy colors.
.BANK 1 SLOT 0
.ORG $0145
.SECTION "PresentShortPartyEntry" FORCE
PresentShortPartyEntry:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w ResetPresentationScroll
    stz.w $100A
    jsr.w QueueEntryBackdrop
    jsr.w PresentOptionalIntro
    jsr.w QueueShortPartyEntry
    jsr.w RunBattleTracks
    lda.w wBattlePartySprites
    dec a
    sta.l WRMPYA
    lda.b #$13
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    tax
    sep #$20
    stz.w wC1PartyFlags,x
    jsr.w LoadEnemyPalettes
    jsr.w CopyEnemyOverlayColors
    lda.b #$08
    trb.w wC1SceneMode
    jsr.w QueueEnemyEntry
    jsr.w RunBattleTracks
    jsr.w RefreshAllPartyPoses
    jmp.w ClearPresentationLayer
PresentShortPartyEntryEnd:
.ENDS

; Scene bit 3 enables the extra sequence. Rebuild slot six only at count six.
.BANK 1 SLOT 0
.ORG $0190
.SECTION "PresentOptionalIntro" FORCE
PresentOptionalIntro:
    lda.w wC1SceneFlags
    bit.b #$08
    bne PresentOptionalIntroAt08
    rts
PresentOptionalIntroAt08:
    jsr.w PrepareGuestImage
    jsr.w QueueGuestEntry
    jsr.w RunBattleTracks
    jsr.w ClearBattleTracks
    jsr.w LoadEnemyPalettes
    jsr.w CopyEnemyOverlayColors
    stz.w $119D
    lda.w wBattlePartySprites
    cmp.b #$06
    bne PresentOptionalIntroAt27
    jmp.w RestoreSixthImage
PresentOptionalIntroAt27:
    rts
PresentOptionalIntroEnd:
.ENDS

; 04. Schedule the combination tracks at high priority and process their aftermath.
.BANK 1 SLOT 0
.ORG $01B8
.SECTION "PresentCombination" FORCE
PresentCombination:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w RaiseActorPriority
    jsr.w ResetPresentationScroll
    jsr.w QueueCombinationTracks
    jsr.w RunBattleTracks
    jsr.w FlashMarkedEffects
    jsr.w RebuildBattleDisplay
    jmp.w ClearPresentationLayer
PresentCombinationEnd:
.ENDS

; 02, 03 and 05 share the single action scheduler.
.BANK 1 SLOT 0
.ORG $01D2
.SECTION "PresentBattleAction" FORCE
PresentBattleAction:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w RaiseActorPriority
    jsr.w ResetPresentationScroll
    jsr.w QueueActionTracks
    jsr.w RunBattleTracks
    jsr.w RepeatMarkedAction
    jsr.w FlashMarkedEffects
    jsr.w RebuildBattleDisplay
    jmp.w ClearPresentationLayer
PresentBattleActionEnd:
.ENDS

; Bit 6 of the effect byte brackets one more execution with two cue groups.
.BANK 1 SLOT 0
.ORG $01EF
.SECTION "RepeatMarkedAction" FORCE
RepeatMarkedAction:
    lda.w wBattlePacketEffect
    bit.b #$40
    bne RepeatMarkedActionAt08
    rts
RepeatMarkedActionAt08:
    jsr.w RaiseActorPriority
    jsr.w ResetPresentationScroll
    jsr.w QueueBeforeRepeat
    jsr.w RunBattleTracks
    jsr.w RaiseActorPriority
    jsr.w ResetPresentationScroll
    jsr.w QueueActionTracks
    jsr.w RunBattleTracks
    jsr.w RaiseActorPriority
    jsr.w ResetPresentationScroll
    jsr.w QueueAfterRepeat
    jmp.w RunBattleTracks
RepeatMarkedActionEnd:
.ENDS

; 06 and 07. Process result slots, enemy removals and the final refresh.
.BANK 1 SLOT 0
.ORG $021B
.SECTION "PresentBattleResult" FORCE
PresentBattleResult:
    lda.b #$80
    tsb.w wC1EffectMode
    jsr.w ResetPresentationScroll
    jsr.w RunResultPasses
    jsr.w PresentEnemyRemovals
    jsr.w ApplyPresentationResult
    jmp.w ClearPresentationLayer
PresentBattleResultEnd:
.ENDS

; 08. Set mode bit 7 and retain status fields.
.BANK 1 SLOT 0
.ORG $022F
.SECTION "PresentRetainedCue" FORCE
PresentRetainedCue:
    lda.b #$80
    tsb.w wC1EffectMode
    jsr.w ResetPresentationObjects
    jsr.w QueueActorEffects
    jsr.w RunBattleTracks
    jmp.w LeavePresentation
PresentRetainedCueEnd:
.ENDS

; 09. Clear the party transient bits before the same cue.
.BANK 1 SLOT 0
.ORG $0240
.SECTION "PresentClearedCue" FORCE
PresentClearedCue:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w ResetPresentationObjects
    jsr.w ClearPartyVisualStatus
    jsr.w QueueActorEffects
    jsr.w RunBattleTracks
    jmp.w LeavePresentation
PresentClearedCueEnd:
.ENDS

; 0A. Update placement before the trailing frame.
.BANK 1 SLOT 0
.ORG $0254
.SECTION "PresentPlacement" FORCE
PresentPlacement:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w ResetPresentationObjects
    jsr.w QueuePlacementChanges
    jsr.w RunBattleTracks
    jsr.w RefreshAllPartyPoses
    jmp.w LeavePresentation
PresentPlacementEnd:
.ENDS

; 0B. Prepare the incoming party sprite before its script.
.BANK 1 SLOT 0
.ORG $0268
.SECTION "PresentAddedMember" FORCE
PresentAddedMember:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w AddPartyImages
    jsr.w ResetPresentationObjects
    jsr.w QueueAddedMembers
    jsr.w RunBattleTracks
    jsr.w RebuildBattleDisplay
    jmp.w LeavePresentation
PresentAddedMemberEnd:
.ENDS

; 0C. Decode only incoming enemies and queue their graphics.
.BANK 1 SLOT 0
.ORG $027F
.SECTION "PresentAddedEnemy" FORCE
PresentAddedEnemy:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w AddEnemyImages
    jsr.w ResetPresentationScroll
    jsr.w QueueEnemyArrival
    jsr.w RunBattleTracks
    jsr.w RebuildBattleDisplay
    jmp.w ClearPresentationLayer
PresentAddedEnemyEnd:
.ENDS

; 0D. Use the shorter reset path.
.BANK 1 SLOT 0
.ORG $0296
.SECTION "PresentActorCue" FORCE
PresentActorCue:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w ResetPresentationObjects
    jsr.w QueueActorCue
    jsr.w RunBattleTracks
    jmp.w LeavePresentation
PresentActorCueEnd:
.ENDS

; 0E. Clear transient status in both record arrays.
.BANK 1 SLOT 0
.ORG $02A7
.SECTION "PresentStatusCueA" FORCE
PresentStatusCueA:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w ResetPresentationScroll
    jsr.w ClearPartyVisualStatus
    jsr.w ClearEnemyVisualStatus
    jsr.w QueueStatusCueA
    jsr.w RunBattleTracks
    jmp.w ClearPresentationLayer
PresentStatusCueAEnd:
.ENDS

; 0F. Same reset, alternate track builder.
.BANK 1 SLOT 0
.ORG $02BE
.SECTION "PresentStatusCueB" FORCE
PresentStatusCueB:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w ResetPresentationScroll
    jsr.w ClearPartyVisualStatus
    jsr.w ClearEnemyVisualStatus
    jsr.w QueueStatusCueB
    jsr.w RunBattleTracks
    jmp.w ClearPresentationLayer
PresentStatusCueBEnd:
.ENDS

; 10. Process results without the removal pass.
.BANK 1 SLOT 0
.ORG $02D5
.SECTION "PresentStandaloneResult" FORCE
PresentStandaloneResult:
    lda.b #$80
    tsb.w wC1EffectMode
    jsr.w ResetPresentationScroll
    jsr.w PresentResultValues
    jsr.w ApplyPresentationResult
    jmp.w ClearPresentationLayer
PresentStandaloneResultEnd:
.ENDS

; 11. Run the separate picture loader.
.BANK 1 SLOT 0
.ORG $02E6
.SECTION "PresentSpecialPicture" FORCE
PresentSpecialPicture:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w ResetPresentationScroll
    jsr.w PresentPictureTransition
    jmp.w ClearPresentationLayer
PresentSpecialPictureEnd:
.ENDS

; 13. Reset all frame state before the track group.
.BANK 1 SLOT 0
.ORG $02F4
.SECTION "PresentGroupCue" FORCE
PresentGroupCue:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w ResetPresentationScroll
    jsr.w QueueChoreography
    jsr.w RunBattleTracks
    jmp.w ClearPresentationLayer
PresentGroupCueEnd:
.ENDS

; 14. Run the group rooted at 37F4.
.BANK 1 SLOT 0
.ORG $0305
.SECTION "PresentCue14" FORCE
PresentCue14:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w ResetPresentationScroll
    jsr.w QueueParticipants
    jsr.w RunBattleTracks
    jmp.w ClearPresentationLayer
PresentCue14End:
.ENDS

; 15. Run the group rooted at 382E.
.BANK 1 SLOT 0
.ORG $0316
.SECTION "PresentCue15" FORCE
PresentCue15:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w ResetPresentationScroll
    jsr.w QueueThreePartyScene
    jsr.w RunBattleTracks
    jmp.w ClearPresentationLayer
PresentCue15End:
.ENDS

; 16. Enable mode bit 6 only for a specified environment.
.BANK 1 SLOT 0
.ORG $0327
.SECTION "StartBattleEnvironment" FORCE
StartBattleEnvironment:
    lda.w wC1Environment
    and.b #$3C
    bne StartBattleEnvironmentAt0A
    jmp.w LeavePresentation
StartBattleEnvironmentAt0A:
    lda.b #$80
    trb.w wC1EffectMode
    lda.b #$40
    tsb.w wC1EffectMode
    jsr.w PrepareEnvironmentWave
    jsr.w ResetPresentationObjects
    jsr.w QueueEnvironmentStart
    jsr.w RunBattleTracks
    jsr.w RebuildBattleDisplay
    jmp.w LeavePresentation
StartBattleEnvironmentEnd:
.ENDS

; 17. Always clear mode bit 6 and channel 3, even without a script.
.BANK 1 SLOT 0
.ORG $034D
.SECTION "StopBattleEnvironment" FORCE
StopBattleEnvironment:
    lda.w wC1Environment
    and.b #$3C
    bne StopBattleEnvironmentAt14
    lda.b #$40
    trb.w wC1EffectMode
    lda.b #$08
    trb.w wC1HdmaMask
    jmp.w LeavePresentation
StopBattleEnvironmentAt14:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w ResetPresentationObjects
    jsr.w QueueEnvironmentStop
    jsr.w RunBattleTracks
    lda.b #$40
    trb.w wC1EffectMode
    lda.b #$08
    trb.w wC1HdmaMask
    jsr.w RebuildBattleDisplay
    jmp.w ClearPresentationLayer
StopBattleEnvironmentEnd:
.ENDS

; 18. Partial reset and refresh under mode bit 7.
.BANK 1 SLOT 0
.ORG $037F
.SECTION "PresentRefresh" FORCE
PresentRefresh:
    lda.b #$80
    tsb.w wC1EffectMode
    jsr.w ResetPresentationObjects
    jsr.w ApplyPresentationResult
    jmp.w LeavePresentation
PresentRefreshEnd:
.ENDS

; 19. Clear party X and enemy X/Y high bytes for five pairs.
.BANK 1 SLOT 0
.ORG $038D
.SECTION "PresentAlignedEntry" FORCE
PresentAlignedEntry:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w ResetPresentationScroll
    stz.w $100A
    lda.b #$00
    ldx.w #$0000
    ldy.w #$0000
PresentAlignedEntryLoop13:
    stz.w wC1PartyXHigh,x
    sta.w wC1EnemyYHigh,y
    sta.w wC1EnemyXHigh,y
    rep #$20
    txa
    clc
    adc.w #$0013
    tax
    sep #$20
    rep #$20
    tya
    clc
    adc.w #$0024
    tay
    sep #$20
    cpy.w #$00B4
    bne PresentAlignedEntryLoop13
    jsr.w RefreshAllPartyPoses
    jsr.w QueueEntryBackdrop
    jsr.w RunBattleTracks
    jmp.w ClearPresentationLayer
PresentAlignedEntryEnd:
.ENDS

; 1A. Put the first enemy at X=128 Y=96 with five party X high bytes cleared.
.BANK 1 SLOT 0
.ORG $03CE
.SECTION "PresentCenteredEntry" FORCE
PresentCenteredEntry:
    lda.b #$80
    trb.w wC1EffectMode
    jsr.w ResetPresentationScroll
    jsr.w QueueEntryBackdrop
    ldx.w #$0000
PresentCenteredEntryLoop0E:
    stz.w wC1PartyXHigh,x
    rep #$20
    txa
    clc
    adc.w #$0013
    tax
    sep #$20
    cpx.w #$005F
    bne PresentCenteredEntryLoop0E
    rep #$20
    lda.w #$0060
    sta.w wC1EnemyY
    sep #$20
    lda.b #$80
    sta.w wC1EnemyX
    jsr.w QueueCenteredEntry
    jsr.w RunBattleTracks
    jmp.w ClearPresentationLayer
PresentCenteredEntryEnd:
.ENDS

; Zero three additional shadow words before restoring the common state.
.BANK 1 SLOT 0
.ORG $0406
.SECTION "ClearPresentationLayer" FORCE
ClearPresentationLayer:
    rep #$20
    stz.w $100E
    stz.w $1015
    stz.w $1017
    sep #$20
ClearPresentationLayerEnd:
.ENDS

; Reset display shadows and positions. Synchronize, mask NMI while restoring
; the previous handler and restore DB and D before returning with NMI enabled.
.BANK 1 SLOT 0
.ORG $0413
.SECTION "LeavePresentation" FORCE
LeavePresentation:
    rep #$20
    stz.w $1019
    stz.w $101B
    stz.w $1005
    stz.w $1008
    stz.w $100C
    sep #$20
    lda.b #$17
    sta.w $100A
    lda.b #$11
    sta.w $100B
    stz.w $1007
    stz.w $1010
    lda.b #$29
    sta.w $1001
    lda.b #$0F
    trb.w wC1EffectMode
    jsr.w RestoreActorPriority
    jsr.w WaitPresentationFrame
    lda.b #$00
    sta.l NMITIMEN
    jsr.w RestoreC1VideoHandler
    plb
    pld
    lda.b #$81
    sta.l NMITIMEN
    rtl
LeavePresentationEnd:
.ENDS

; Reset frame counters, scroll offsets and both buffer heads before partial reset.
.BANK 1 SLOT 0
.ORG $0458
.SECTION "ResetPresentationScroll" FORCE
ResetPresentationScroll:
    stz.w $104F
    rep #$20
    stz.w $104D
    stz.w $0DA4
    stz.w $1015
    stz.w $1017
    stz.w $1019
    stz.w $101B
    stz.w $1027
    stz.w $1029
    stz.w $102B
    stz.w $102D
    stz.w $102F
    stz.w $1031
    stz.w wC1SwapA
    stz.w wC1SwapB
    stz.w $1033
    stz.w $1005
    stz.w $1008
    stz.w $100C
    stz.w $100E
    sep #$20
    stz.w $1025
    stz.w $1007
    stz.w $100B
    lda.b #$E0
    sta.w $1010
ResetPresentationScrollEnd:
.ENDS

; Reset object work and transfer state. Select the presentation layer mask.
.BANK 1 SLOT 0
.ORG $04A6
.SECTION "ResetPresentationObjects" FORCE
ResetPresentationObjects:
    lda.b #$1C
    trb.w wC1SceneMode
    jsr.w ClearEffectScratch
    jsr.w RefreshBattleActors
    ldx.w #$1800
    jsr.w ClearBattleMap
    jsr.w ClearBattleFontPage
    jsr.w FxClearEffectMaps
    jsr.w FxPrimeActorColors
    lda.b #$69
    sta.w $1001
    lda.b #$17
    sta.w $100A
    rts
ResetPresentationObjectsEnd:
.ENDS

; Clear 26 bytes at 0D80 by words.
.BANK 1 SLOT 0
.ORG $04CB
.SECTION "ClearEffectScratch" FORCE
ClearEffectScratch:
    rep #$20
    ldx.w #$0000
ClearEffectScratchLoop05:
    stz.w wC1EffectScratch,x
    inx
    inx
    cpx.w #$001A
    bne ClearEffectScratchLoop05
    sep #$20
    rts
ClearEffectScratchEnd:
.ENDS

; Rebase both arrays with attribute priority 3.
.BANK 1 SLOT 0
.ORG $04DD
.SECTION "RaiseActorPriority" FORCE
RaiseActorPriority:
    lda.b #$30
    sta.w $0D64
    bra RebaseBattleActors
RaiseActorPriorityEnd:
.ENDS

; Rebase both arrays with attribute priority 2.
.BANK 1 SLOT 0
.ORG $04E4
.SECTION "RestoreActorPriority" FORCE
RestoreActorPriority:
    lda.b #$20
    sta.w $0D64
RestoreActorPriorityEnd:
.ENDS

; X advances by 19 and Y by 36. Recompute five pairs from party cells
; in units of eight and enemy cells in units of sixteen.
.BANK 1 SLOT 0
.ORG $04E9
.SECTION "RebaseBattleActors" FORCE
RebaseBattleActors:
    ldx.w #$0000
    ldy.w #$0000
RebaseBattleActorsLoop06:
    lda.w wC1PartyFlags,x
    and.b #$FC
    sta.w wC1PartyFlags,x
    lda.w wC1PartyAttrs,x
    and.b #$CF
    ora.w $0D64
    sta.w wC1PartyAttrs,x
    stz.w wC1PartyXHigh,x
    stz.w wC1PartyYHigh,x
    lda.w wC1PartyCol,x
    asl a
    asl a
    asl a
    sta.w wC1PartyX,x
    lda.w wC1PartyRow,x
    asl a
    asl a
    asl a
    sta.w wC1PartyY,x
    lda.w wC1EnemyFlags,y
    and.b #$8C
    ora.b #$10
    sta.w wC1EnemyFlags,y
    lda.w wC1EnemyAttrs,y
    and.b #$CF
    ora.w $0D64
    sta.w wC1EnemyAttrs,y
    lda.b #$00
    sta.w wC1EnemyXHigh,y
    sta.w wC1EnemyYHigh,y
    lda.w wC1EnemyCol,y
    asl a
    asl a
    asl a
    asl a
    sta.w wC1EnemyX,y
    lda.w wC1EnemyRow,y
    asl a
    asl a
    asl a
    asl a
    sta.w wC1EnemyY,y
    rep #$20
    txa
    clc
    adc.w #$0013
    tax
    sep #$20
    rep #$20
    tya
    clc
    adc.w #$0024
    tay
    sep #$20
    cpx.w #$005F
    bne RebaseBattleActorsLoop06
    rts
RebaseBattleActorsEnd:
.ENDS

; Clear mask 07F0 on all six party status words.
.BANK 1 SLOT 0
.ORG $0565
.SECTION "ClearPartyVisualStatus" FORCE
ClearPartyVisualStatus:
    rep #$20
    lda.w #$07F0
    trb.w wC1PartyStatus
    trb.w $1152
    trb.w $1165
    trb.w $1178
    trb.w $118B
    trb.w $119E
    sep #$20
    rts
ClearPartyVisualStatusEnd:
.ENDS

; Clear mask 07F0 on all five enemy status words.
.BANK 1 SLOT 0
.ORG $057F
.SECTION "ClearEnemyVisualStatus" FORCE
ClearEnemyVisualStatus:
    rep #$20
    lda.w #$07F0
    trb.w wC1EnemyStatus
    trb.w $1094
    trb.w $10B8
    trb.w $10DC
    trb.w $1100
    sep #$20
    rts
ClearEnemyVisualStatusEnd:
.ENDS

; Prepare forced blank, DMA, PPU shadows, backdrop and actors.
; Message 1B has no local caller and returns long.
.BANK 1 SLOT 0
.ORG $0596
.SECTION "InitializeBattleVideo" FORCE
InitializeBattleVideo:
    phd
    phb
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$80
    sta.l INIDISP
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    lda.b #$62
    sta.l OBSEL
    lda.b #$29
    sta.l BGMODE
    lda.b #$00
    sta.l MOSAIC
    lda.b #$78
    sta.l BG1SC
    lda.b #$7C
    sta.l BG2SC
    lda.b #$19
    sta.l BG3SC
    lda.b #$06
    sta.l BG12NBA
    lda.b #$02
    sta.l BG34NBA
    lda.b #$80
    sta.l VMAIN
    lda.b #$00
    sta.l TM
    sta.l TS
    sta.l SETINI
    lda.b #$01
    sta.w $1044
    lda.b #$18
    sta.w $1045
    lda.b #$80
    sta.w $1046
    stz.w $103B
    stz.w wC1Transfer
    lda.b #$FC
    trb.w wC1HdmaMask
    lda.b #$01
    sta.w $11BF
    sta.w $11C2
    sta.w $11C5
    sta.w $11C8
    sta.w $11CB
    stz.w $104F
    rep #$20
    stz.w $104D
    stz.w $11BD
    stz.w $11C0
    stz.w $11C3
    stz.w $11C6
    stz.w $11C9
    stz.w wC1Frames
    stz.w wC1EffectMode
    stz.w $1011
    stz.w $1013
    stz.w $1015
    stz.w $1017
    stz.w $1019
    stz.w $101B
    stz.w $1027
    stz.w $1029
    stz.w $102B
    stz.w $102D
    sep #$20
    lda.b #$78
    sta.w $101F
    lda.w wC1EntryFlags
    bit.b #$08
    beq InitializeBattleVideoAtD4
    lda.b #$71
    sta.w $101F
InitializeBattleVideoAtD4:
    lda.b #$69
    sta.w $1001
    lda.b #$7C
    sta.w $1003
    lda.b #$18
    sta.w $1004
    lda.b #$06
    sta.w $1020
    lda.b #$01
    sta.w wC1VideoShadow
    stz.w $1002
    stz.w $1005
    stz.w $1006
    stz.w $1007
    stz.w $1008
    stz.w $1009
    stz.w $100A
    stz.w $100B
    stz.w $100C
    stz.w $100D
    stz.w $100E
    stz.w $100F
    stz.w $1010
    stz.w wC1DisplayOptions
    jsr.w ClearBattleVram
    jsr.w ClearBattleOam
    rep #$20
    lda.w #$0008
    sta.w wC1OamOffset
    lda.w #$0004
    sta.w wC1OamBits
    sep #$20
    lda.b #$08
    sta.w wC1SceneMode
    jsr.w SelectBattleScene
    jsr.w LoadBattleBackdrop
    jsr.w InitializeEnemyImages
    jsr.w InitializePartyImages
    lda.w wBattleMessage
    cmp.b #$1B
    beq InitializeBattleVideoAt154
    lda.b #$01
    sta.l INIDISP
    lda.b #$81
    sta.l NMITIMEN
    plb
    pld
    rts
InitializeBattleVideoAt154:
    plb
    pld
    rtl
InitializeBattleVideoEnd:
.ENDS
