; C0:B05D. X is twice an action code below 20. Slots 00..0B are the
; high byte of an event ID. Preserve duplicate entries and slot order.
.BANK 0 SLOT 0
.ORG $B06B
.SECTION "FieldActionHandlers" FORCE
FieldActionHandlers:
    .DW DispatchQueuedEvent, DispatchQueuedEvent, DispatchQueuedEvent, DispatchQueuedEvent
    .DW DispatchQueuedEvent, DispatchQueuedEvent, DispatchQueuedEvent, DispatchQueuedEvent
    .DW DispatchQueuedEvent, DispatchQueuedEvent, DispatchQueuedEvent, DispatchQueuedEvent
    .DW SkipReservedFieldAction,SkipReservedFieldAction,SkipReservedFieldAction,EnterMenuSix
    .DW QueueMapExit,QueueLocationTransfer,QueueEdgeTransfer,BeginLocalTrade
    .DW EnterMapService,StartArmyScenario,ShowWorldRegions,DispatchExtendedAction
    .DW RequestBattleEighteen,RequestBattleNineteen,StartTimedSequence,EnterFieldShop
    .DW OpenTrainingOptions,ChangeFieldSound,PlayFieldCue,ChangeFieldSoundWithWait
FieldActionHandlersEnd:
.ENDS

; Action 17 subcommands 00..83. The first instruction after the
; vectors is the target of 16 reserved slots. The reader has no
; check against out-of-table indices, so keep unknown values queued.
.ORG $B0AB
.SECTION "ExtendedActionHandlers" FORCE
ExtendedActionHandlers:
    .DW ReturnOneRowDown,ReturnOneColumnLeft,ReturnOneColumnRight,ReturnOneRowUp  ; 00..03
    .DW ReturnWithFacingToggle,ReturnAtLead,SkipReservedFieldAction,SkipReservedFieldAction  ; 04..07
    .DW SkipReservedFieldAction,SkipReservedFieldAction,SkipReservedFieldAction,SkipReservedFieldAction  ; 08..0B
    .DW SkipReservedFieldAction,SkipReservedFieldAction,SkipReservedFieldAction,SkipReservedFieldAction  ; 0C..0F
    .DW EnterTradeSession,InspectFieldCell,EnterFieldMenu,EnterMenuOne  ; 10..13
    .DW EnterMenuFive,SkipReservedFieldAction,EnterMenuSeven,OpenTournamentBoard  ; 14..17
    .DW ShowAutomaticRegion,EnterSceneService,EnterStrategyCaption,EnterFinalBattleService  ; 18..1B
    .DW SkipReservedFieldAction,SkipReservedFieldAction,SkipReservedFieldAction,SetFreeActorScript  ; 1C..1F
    .DW SetLockedActorScript,SetActorGraphic,RunOpeningAction22,SetMemberAtSlot  ; 20..23
    .DW BeginTakeoverOne,BeginTakeoverTwo,RecruitMember,ReserveMemberByID  ; 24..27
    .DW ReserveMemberBySlot,DismissMemberByID,DismissMemberBySlot,ReserveCompanions  ; 28..2B
    .DW SpawnPartyActor,RemoveEncounterActor,SpawnActorGraphic,FaceActorTowardActor  ; 2C..2F
    .DW StartFieldScroll,StartHighFieldScroll,ClearFieldScroll,TransitionFromActor  ; 30..33
    .DW RedrawFieldService,OpenFieldIris,CloseFieldIris,CloseStripedWindow  ; 34..37
    .DW CloseScrolledWindow,RunFieldLineFade,RunFieldWarp,LoopFieldMosaic  ; 38..3B
    .DW FlashFieldColors,RaiseFieldScroll,LowerFieldScroll,SetTimedTriggerAction  ; 3C..3F
    .DW StartFieldLinesHigh,RestoreFieldLines,InitFieldMosaicLines,StartLeadTask5B  ; 40..43
    .DW StartLeadTaskCF,AnimateSecondActor,SelectSpecialPose,FlashPaletteFive  ; 44..47
    .DW FlashPaletteSix,HideThirdPlaneAction,ShowThirdPlane,BlankFieldForTransfer  ; 48..4B
    .DW ReloadFieldGraphic,ShowDiagramTiles,RestoreDiagramTiles,RunActorService  ; 4C..4F
    .DW StartFieldLinesLow,RunLongFieldFlash,DarkenForSequence03,RestoreCycleColors  ; 50..53
    .DW QueueLineIrq,SetLineModeEleven,BeginThirdBrighten,StartLayerDrift  ; 54..57
    .DW QueueWindowSweep,ClearFieldMode,SweepThirdPlane,OscillateThirdPlane  ; 58..5B
    .DW PulseFieldMosaic,RunModeSevenZoom,RunFixedColorEffect,RunWindowMaskEffect  ; 5C..5F
    .DW SetFieldWindowMask,BlendFieldColorSlots,ReserveDepletedMembers,RestartFromField  ; 60..63
    .DW EnterAutoMapService,SkipReservedFieldAction,LockFieldRun,UnlockFieldRun  ; 64..67
    .DW InitializePartyAction,ReplacePalette81,ClearTimedSlotCount,SetTimedSlotCount  ; 68..6B
    .DW DriftFromBlack,SpawnLinkedEffect,LoadTimedFieldSlots,ResetFieldPorts  ; 6C..6F
    .DW SendFieldCommand8D,BuildFieldLineTable,RefreshFieldLineTable,DriftFromWhite  ; 70..73
    .DW BlendFieldToRGB,RestoreFieldRGB,SkipLinePostprocess,CommitFieldColors  ; 74..77
    .DW TestActorService,BeginPalette2C,FinishPalette2C,PulseActorPalette  ; 78..7B
    .DW StartThirdWindow,StartLayerWindow,ChangeLayerWindow,AdvanceChestFlag  ; 7C..7F
    .DW ResumeThirdWindow,DarkenForSequence1E,ExposePaletteBC,SkipReservedFieldAction  ; 80..83
ExtendedActionHandlersEnd:
.ENDS
