; Index = FA script byte. Two same-bank targets, step in bytes,
; bit 0 yields, bit 1 stores the cursor, and a reserved word.
; Raw target addresses retain unresolved destinations.
.DEFINE CaptionYield 1
.DEFINE CaptionAdvance 2
.BANK 3 SLOT 0
.ORG $BC41
.SECTION "CaptionCommands" FORCE
CaptionCommands:
    .DW EmptyCaptionCommand, EmptyCaptionCommand  ; 00
    .DB 1, CaptionAdvance+CaptionYield
    .DW 0
    .DW ActivateCaptionActor, ActivateCaptionActor  ; 01
    .DB 3, 0
    .DW 0
    .DW DeactivateCaptionActor, DeactivateCaptionActor  ; 02
    .DB 3, CaptionAdvance
    .DW 0
    .DW SpawnPartyCaptions, SpawnEnemyCaptions  ; 03
    .DB 3, CaptionAdvance
    .DW 0
    .DW SetCaptionCounter, SetCaptionCounter  ; 04
    .DB 3, CaptionAdvance
    .DW 0
    .DW SetCaptionOrdinal, SetCaptionOrdinal  ; 05
    .DB 1, CaptionAdvance
    .DW 0
    .DW LoopCaptionCounter, LoopCaptionCounter  ; 06
    .DB 3, CaptionAdvance+CaptionYield
    .DW 0
    .DW RaiseCaption, RaiseCaption  ; 07
    .DB 2, 0
    .DW 0
    .DW LowerCaption, LowerCaption  ; 08
    .DB 2, 0
    .DW 0
    .DW MoveCaptionLeft, MoveCaptionRight  ; 09
    .DB 2, 0
    .DW 0
    .DW MoveCaptionRight, MoveCaptionLeft  ; 0A
    .DB 2, 0
    .DW 0
    .DW PlaceCaptionSprite, PlaceCaptionSprite  ; 0B
    .DB 1, CaptionAdvance+CaptionYield
    .DW 0
    .DW SetCaptionLoop, SetCaptionLoop  ; 0C
    .DB 3, CaptionAdvance
    .DW 0
    .DW RepeatCaptionLoop, RepeatCaptionLoop  ; 0D
    .DB 3, CaptionAdvance
    .DW 0
    .DW AimPartyCaption, AimEnemyCaption  ; 0E
    .DB 2, CaptionAdvance
    .DW 0
    .DW MovePartyCaption, MoveEnemyCaption  ; 0F
    .DB 1, CaptionYield
    .DW 0
    .DW ActivateAbsoluteCaption, ActivateAbsoluteCaption  ; 10
    .DB 3, 0
    .DW 0
    .DW StopAbsoluteCaption, StopAbsoluteCaption  ; 11
    .DB 3, CaptionAdvance
    .DW 0
    .DW AwaitPartyCaptions, AwaitEnemyCaptions  ; 12
    .DB 3, CaptionAdvance+CaptionYield
    .DW 0
    .DW AnchorPartyCaption, AnchorEnemyCaption  ; 13
    .DB 2, 0
    .DW 0
    .DW BeginCaptionOrbit, BeginCaptionOrbit  ; 14
    .DB 11, 0
    .DW 0
    .DW MoveCaptionOrbit, ReverseCaptionOrbit  ; 15
    .DB 11, 0
    .DW 0
    .DW SetCaptionColors, SetCaptionColors  ; 16
    .DB 4, 0
    .DW 0
    .DW SetCaptionPair20, SetCaptionPair20  ; 17
    .DB 3, 0
    .DW 0
    .DW SetCaptionPair22, SetCaptionPair22  ; 18
    .DB 3, 0
    .DW 0
    .DW SetCaptionPair24, SetCaptionPair24  ; 19
    .DB 3, 0
    .DW 0
    .DW SetCaptionPair26, SetCaptionPair26  ; 1A
    .DB 3, 0
    .DW 0
    .DW SetCaptionByte28, SetCaptionByte28  ; 1B
    .DB 2, 0
    .DW 0
    .DW SetCaptionPaletteWord, SetCaptionPaletteWord  ; 1C
    .DB 5, 0
    .DW 0
    .DW PrepareCaptionHdma, PrepareCaptionHdma  ; 1D
    .DB 3, 0
    .DW 0
    .DW StartCaptionEffectA, StartCaptionEffectA  ; 1E
    .DB 1, 0
    .DW 0
    .DW StartCaptionEffectB, StartCaptionEffectB  ; 1F
    .DB 1, 0
    .DW 0
    .DW StartCaptionEffectC, StartCaptionEffectC  ; 20
    .DB 1, 0
    .DW 0
    .DW StartCaptionEffectD, StartCaptionEffectD  ; 21
    .DB 1, 0
    .DW 0
    .DW StartCaptionEffectE, StartCaptionEffectE  ; 22
    .DB 1, 0
    .DW 0
    .DW StartCaptionEffectF, StartCaptionEffectF  ; 23
    .DB 1, 0
    .DW 0
    .DW EnableCaptionLayers, EnableCaptionLayers  ; 24
    .DB 3, 0
    .DW 0
    .DW IgnoreCaptionSwap, SwapCaptionSides  ; 25
    .DB 1, 0
    .DW 0
    .DW SelectOrbitMode, SelectOrbitMode  ; 26
    .DB 4, 0
    .DW 0
    .DW JumpCaption, JumpCaption  ; 27
    .DB 3, CaptionAdvance
    .DW 0
    .DW BeginActorOrbit, BeginReverseOrbit  ; 28
    .DB 10, 0
    .DW 0
    .DW SetActorProjection, SetActorProjection  ; 29
    .DB 2, 0
    .DW 0
    .DW AdvanceActorAngle, RetreatActorAngle  ; 2A
    .DB 3, 0
    .DW 0
    .DW ChangeActorRadius, ChangeActorRadius  ; 2B
    .DB 3, 0
    .DW 0
    .DW ShiftActorCenterX, ReverseActorCenterX  ; 2C
    .DB 3, 0
    .DW 0
    .DW ShiftActorCenterY, ShiftActorCenterY  ; 2D
    .DB 3, 0
    .DW 0
    .DW ProjectActorOrbit, ProjectActorOrbit  ; 2E
    .DB 1, 0
    .DW 0
    .DW SetCaptionRepeat, SetCaptionRepeat  ; 2F
    .DB 3, CaptionAdvance
    .DW 0
    .DW RepeatCaptionBlock, RepeatCaptionBlock  ; 30
    .DB 3, CaptionAdvance
    .DW 0
    .DW CallCaptionProgram, CallCaptionProgram  ; 31
    .DB 3, CaptionAdvance
    .DW 0
    .DW ReturnCaptionProgram, ReturnCaptionProgram  ; 32
    .DB 1, CaptionAdvance
    .DW 0
    .DW SetCaptionPort, SetCaptionPort  ; 33
    .DB 3, 0
    .DW 0
    .DW SetCaptionScrollX, SetCaptionScrollX  ; 34
    .DB 4, 0
    .DW 0
    .DW SetCaptionScrollY, SetCaptionScrollY  ; 35
    .DB 4, 0
    .DW 0
    .DW ScrollCaptionX, ReverseCaptionScrollX  ; 36
    .DB 4, 0
    .DW 0
    .DW ScrollCaptionY, ScrollCaptionY  ; 37
    .DB 4, 0
    .DW 0
    .DW CountPartyArrival, CountEnemyArrival  ; 38
    .DB 1, 0
    .DW 0
    .DW UseEnemyCommands, UsePartyCommands  ; 39
    .DB 1, 0
    .DW 0
    .DW FlipCaptionX, FlipCaptionX  ; 3A
    .DB 1, 0
    .DW 0
    .DW FlipCaptionY, FlipCaptionY  ; 3B
    .DB 1, 0
    .DW 0
    .DW StampCaptionMap, MirrorCaptionMap  ; 3C
    .DB 2, 0
    .DW 0
    .DW ClearCaptionMap, ClearCaptionMap  ; 3D
    .DB 2, 0
    .DW 0
    .DW QueueCaptionMap, QueueCaptionMap  ; 3E
    .DB 2, 0
    .DW 0
    .DW CopyCaptionColors, CopyCaptionColors  ; 3F
    .DB 3, 0
    .DW 0
    .DW SetCaptionModeShadow, SetCaptionModeShadow  ; 40
    .DB 2, 0
    .DW 0
    .DW RotateCaptionColorsLeft, RotateCaptionColorsLeft  ; 41
    .DB 4, 0
    .DW 0
    .DW SelectPartyObjectBase, SelectEnemyObjectBase  ; 42
    .DB 1, 0
    .DW 0
    .DW SetCaptionObjectShadow, SetCaptionObjectShadow  ; 43
    .DB 2, 0
    .DW 0
    .DW SetCaptionLocalA, SetCaptionLocalA  ; 44
    .DB 3, 0
    .DW 0
    .DW SetCaptionLocalB, SetCaptionLocalB  ; 45
    .DB 3, 0
    .DW 0
    .DW SetupCaptionWave, SetupCaptionWave  ; 46
    .DB 10, 0
    .DW 0
    .DW CycleCaptionWave, CycleCaptionWave  ; 47
    .DB 7, 0
    .DW 0
    .DW ProjectCaptionSpanA, ProjectCaptionSpanA  ; 48
    .DB 1, 0
    .DW 0
    .DW ProjectCaptionSpanB, ProjectCaptionSpanB  ; 49
    .DB 1, 0
    .DW 0
    .DW DisableCaptionLayers, DisableCaptionLayers  ; 4A
    .DB 3, 0
    .DW 0
    .DW ReadCaptionOffsets, ReadCaptionOffsets  ; 4B
    .DB 5, 0
    .DW 0
    .DW AmplifyCaptionOffsets, AmplifyCaptionOffsets  ; 4C
    .DB 3, 0
    .DW 0
    .DW ReduceCaptionOffsets, ReduceCaptionOffsets  ; 4D
    .DB 3, 0
    .DW 0
    .DW ShiftCaptionEdges, ShiftCaptionEdges  ; 4E
    .DB 1, 0
    .DW 0
    .DW ShiftOtherCaptionEdges, ShiftOtherCaptionEdges  ; 4F
    .DB 1, 0
    .DW 0
    .DW CommitCaptionEdges, CommitCaptionEdges  ; 50
    .DB 1, 0
    .DW 0
    .DW IgnoreCaptionParameter, IgnoreCaptionParameter  ; 51
    .DB 2, 0
    .DW 0
    .DW SetCaptionFlags, SetCaptionFlags  ; 52
    .DB 2, 0
    .DW 0
    .DW ClearCaptionFlags, ClearCaptionFlags  ; 53
    .DB 2, 0
    .DW 0
    .DW BranchOnMissingCaptionFlags, BranchOnMissingCaptionFlags  ; 54
    .DB 4, CaptionAdvance
    .DW 0
    .DW BranchOnMissingActorBits, BranchOnMissingActorBits  ; 55
    .DB 4, CaptionAdvance
    .DW 0
    .DW SetPartyArrivals, SetEnemyArrivals  ; 56
    .DB 2, 0
    .DW 0
    .DW ShiftCaptionCountRight, ShiftCaptionCountRight  ; 57
    .DB 2, CaptionAdvance
    .DW 0
    .DW ShiftCaptionCountLeft, ShiftCaptionCountLeft  ; 58
    .DB 2, CaptionAdvance
    .DW 0
    .DW BranchOnActorBits, BranchOnActorBits  ; 59
    .DB 4, CaptionAdvance
    .DW 0
    .DW PointCaptionParameters, PointCaptionParameters  ; 5A
    .DB 3, 0
    .DW 0
    .DW RotateCaptionColorsRight, RotateCaptionColorsRight  ; 5B
    .DB 4, 0
    .DW 0
    .DW SetCaptionLight, SetCaptionLight  ; 5C
    .DB 2, 0
    .DW 0
    .DW IncreaseCaptionLight, IncreaseCaptionLight  ; 5D
    .DB 1, 0
    .DW 0
    .DW DecreaseCaptionLight, DecreaseCaptionLight  ; 5E
    .DB 1, 0
    .DW 0
    .DW LightenCaptionRange, LightenCaptionRange  ; 5F
    .DB 4, 0
    .DW 0
    .DW DarkenCaptionRange, DarkenCaptionRange  ; 60
    .DB 4, 0
    .DW 0
    .DW QueueCaptionPattern, QueueCaptionPattern  ; 61
    .DB 9, 0
    .DW 0
    .DW SetCaptionFacing, SetCaptionFacing  ; 62
    .DB 2, 0
    .DW 0
    .DW SetCaptionPose, SetCaptionPose  ; 63
    .DB 3, 0
    .DW 0
    .DW ChangeCaptionBackdrop, ChangeCaptionBackdrop  ; 64
    .DB 3, CaptionAdvance+CaptionYield
    .DW 0
    .DW ChangeCaptionSound, ChangeCaptionSound  ; 65
    .DB 2, 0
    .DW 0
    .DW SetPartySpawnCount, SetEnemySpawnCount  ; 66
    .DB 2, 0
    .DW 0
    .DW SetCaptionPattern, SetCaptionPattern  ; 67
    .DB 3, 0
    .DW 0
    .DW SetCaptionBrightness, SetCaptionBrightness  ; 68
    .DB 2, 0
    .DW 0
    .DW BrightenCaption, BrightenCaption  ; 69
    .DB 1, 0
    .DW 0
    .DW DimCaption, DimCaption  ; 6A
    .DB 1, 0
    .DW 0
    .DW QueueAlternateCaptionMap, QueueAlternateCaptionMap  ; 6B
    .DB 2, 0
    .DW 0
    .DW IncreaseCaptionMosaic, IncreaseCaptionMosaic  ; 6C
    .DB 1, 0
    .DW 0
    .DW DecreaseCaptionMosaic, DecreaseCaptionMosaic  ; 6D
    .DB 1, 0
    .DW 0
    .DW PatchCaptionCells, PatchCaptionCells  ; 6E
    .DB 2, 0
    .DW 0
    .DW QueueCaptionMap, QueueCaptionMap  ; 6F
    .DB 2, 0
    .DW 0
    .DW SaveCaptionPose, SaveCaptionPose  ; 70
    .DB 1, 0
    .DW 0
    .DW RestoreCaptionPose, RestoreCaptionPose  ; 71
    .DB 1, 0
    .DW 0
    .DW UpdateCaptionSound, UpdateCaptionSound  ; 72
    .DB 2, 0
    .DW 0
    .DW SaveCaptionColors, SaveCaptionColors  ; 73
    .DB 1, 0
    .DW 0
    .DW StorePartyCaptionPosition, StoreEnemyCaptionPosition  ; 74
    .DB 1, 0
    .DW 0
    .DW SetCaptionPosition, SetCaptionPosition  ; 75
    .DB 5, 0
    .DW 0
    .DW EnableCaptionOptions, EnableCaptionOptions  ; 76
    .DB 2, 0
    .DW 0
    .DW DisableCaptionOptions, DisableCaptionOptions  ; 77
    .DB 2, 0
    .DW 0
    .DW LockCaptionOrders, LockCaptionOrders  ; 78
    .DB 2, 0
    .DW 0
    .DW UnlockCaptionOrders, UnlockCaptionOrders  ; 79
    .DB 2, 0
    .DW 0
    .DW ActivateAnchoredCaption, ActivateAnchoredCaption  ; 7A
    .DB 3, 0
    .DW 0
    .DW DisableAnchoredCaption, DisableAnchoredCaption  ; 7B
    .DB 3, 0
    .DW 0
    .DW SaveCaptionAnchor, SaveCaptionAnchor  ; 7C
    .DB 1, 0
    .DW 0
    .DW SetCaptionPriority, SetCaptionPriority  ; 7D
    .DB 2, 0
    .DW 0
    .DW ResumeArmyUpdate, ResumeArmyUpdate  ; 7E
    .DB 1, CaptionAdvance+CaptionYield
    .DW 0
    .DW SetCaptionMode, SetCaptionMode  ; 7F
    .DB 2, 0
    .DW 0
    .DW ClearCaptionMode, ClearCaptionMode  ; 80
    .DB 2, 0
    .DW 0
    .DW PlayCaptionStages, PlayCaptionStages  ; 81
    .DB 1, CaptionAdvance+CaptionYield
    .DW 0
    .DW AttachCaptionSprite, AttachCaptionSprite  ; 82
    .DB 11, 0
    .DW 0
    .DW MoveToCaptionCorner, MoveToCaptionCorner  ; 83
    .DB 1, 0
    .DW 0
    .DW BranchOnFieldBits, BranchOnFieldBits  ; 84
    .DB 6, CaptionAdvance
    .DW 0
    .DW SendCaptionCommand81, SendCaptionCommand81  ; 85
    .DB 3, 0
    .DW 0
    .DW FaceAlternateCaption, FaceAlternateCaption  ; 86
    .DB 1, 0
    .DW 0
    .DW MirrorAlternateCenter, MirrorAlternateCenter  ; 87
    .DB 1, 0
    .DW 0
    .DW SaveCaptionPosition, SaveCaptionPosition  ; 88
    .DB 1, 0
    .DW 0
    .DW RestoreCaptionPosition, RestoreCaptionPosition  ; 89
    .DB 1, 0
    .DW 0
    .DW UseFirstCaptionCenter, UseFirstCaptionCenter  ; 8A
    .DB 1, 0
    .DW 0
    .DW CenterCaptionX, CenterCaptionX  ; 8B
    .DB 1, 0
    .DW 0
    .DW CenterCaptionY, CenterCaptionY  ; 8C
    .DB 1, 0
    .DW 0
    .DW SnapCaptionX, SnapCaptionX  ; 8D
    .DB 1, 0
    .DW 0
    .DW SnapCaptionY, SnapCaptionY  ; 8E
    .DB 1, 0
    .DW 0
    .DW StartCaptionArc, StartCaptionArc  ; 8F
    .DB 3, 0
    .DW 0
    .DW StepCaptionArc, StepCaptionArc  ; 90
    .DB 1, 0
    .DW 0
    .DW ReadCaptionOrdinal, ReadCaptionOrdinal  ; 91
    .DB 1, CaptionAdvance
    .DW 0
    .DW IncreaseCaptionFixed, IncreaseCaptionFixed  ; 92
    .DB 1, 0
    .DW 0
    .DW ReduceCaptionFixed, ReduceCaptionFixed  ; 93
    .DB 1, 0
    .DW 0
    .DW AlignCaptionLayer, AlignReverseLayer  ; 94
    .DB 6, 0
    .DW 0
    .DW SaveCaptionCenter, SaveCaptionCenter  ; 95
    .DB 1, 0
    .DW 0
    .DW RestoreCaptionCenter, RestoreCaptionCenter  ; 96
    .DB 1, 0
    .DW 0
    .DW OffsetCaptionCenter, OffsetCaptionCenter  ; 97
    .DB 1, 0
    .DW 0
    .DW BuildCaptionLines, BuildCaptionLines  ; 98
    .DB 9, 0
    .DW 0
    .DW TickCaptionLines, TickCaptionLines  ; 99
    .DB 5, 0
    .DW 0
    .DW TickAlternateLines, TickAlternateLines  ; 9A
    .DB 5, 0
    .DW 0
    .DW UsePartyFacing, UseEnemyFacing  ; 9B
    .DB 1, 0
    .DW 0
    .DW MoveToCaptionCenter, MoveToCaptionCenter  ; 9C
    .DB 1, 0
    .DW 0
    .DW RestoreCaptionCenterY, RestoreCaptionCenterY  ; 9D
    .DB 1, 0
    .DW 0
    .DW SetCaptionViewFlags, SetCaptionViewFlags  ; 9E
    .DB 2, 0
    .DW 0
    .DW ClearCaptionViewFlags, ClearCaptionViewFlags  ; 9F
    .DB 2, 0
    .DW 0
    .DW CenterOnArmyPoint, CenterOnArmyPoint  ; A0
    .DB 1, 0
    .DW 0
    .DW SetCaptionTransform, SetCaptionTransform  ; A1
    .DB 5, 0
    .DW 0
    .DW AddCaptionTransform, AddCaptionTransform  ; A2
    .DB 5, 0
    .DW 0
    .DW LoadCaptionPlane, LoadCaptionPlane  ; A3
    .DB 1, 0
    .DW 0
    .DW WindowCaptionLayers, WindowCaptionLayers  ; A4
    .DB 1, 0
    .DW 0
    .DW SetCaptionXFlip, SetCaptionXFlip  ; A5
    .DB 2, 0
    .DW 0
    .DW CloneCaptionPosition, CloneCaptionPosition  ; A6
    .DB 3, 0
    .DW 0
    .DW BeginCaptionGraphics, BeginCaptionGraphics  ; A7
    .DB 3, 0
    .DW 0
    .DW AssignCaptionGraphic, AssignCaptionGraphic  ; A8
    .DB 1, 0
    .DW 0
    .DW BranchAlternateCaption, BranchAlternateCaption  ; A9
    .DB 3, CaptionAdvance
    .DW 0
    .DW ToggleCaptionSound, ToggleCaptionSound  ; AA
    .DB 2, 0
    .DW 0
    .DW ToggleCaptionSoundFD, ToggleCaptionSoundFD  ; AB
    .DB 2, 0
    .DW 0
    .DW ToggleCaptionSound02, ToggleCaptionSound02  ; AC
    .DB 2, 0
    .DW 0
    .DW UseFirstPartyDigits, UseFirstEnemyDigits  ; AD
    .DB 1, 0
    .DW 0
    .DW UseSecondPartyDigits, UseSecondEnemyDigits  ; AE
    .DB 1, 0
    .DW 0
    .DW FillCaptionMapRun, FillCaptionMapRun  ; AF
    .DB 5, 0
    .DW 0
    .DW LoadArmyCaptionStage, LoadArmyCaptionStage  ; B0
    .DB 1, 0
    .DW 0
    .DW SnapshotCaptionStage, SnapshotCaptionStage  ; B1
    .DB 1, 0
    .DW 0
    .DW RestoreCaptionStage, RestoreCaptionStage  ; B2
    .DB 1, 0
    .DW 0
    .DW HideCaptionDigits, HideCaptionDigits  ; B3
    .DB 1, 0
    .DW 0
    .DW RevealCaptionDigits, RevealCaptionDigits  ; B4
    .DB 1, 0
    .DW 0
    .DW ApplyArmyPalettes, ApplyArmyPalettes  ; B5
    .DB 1, 0
    .DW 0
    .DW LightenSavedCaption, LightenSavedCaption  ; B6
    .DB 4, 0
    .DW 0
    .DW DarkenSavedCaption, DarkenSavedCaption  ; B7
    .DB 4, 0
    .DW 0
    .DW SplitCaptionScroll, SplitCaptionScroll  ; B8
    .DB 2, 0
    .DW 0
    .DW OffsetCaptionBands, OffsetCaptionBands  ; B9
    .DB 5, 0
    .DW 0
    .DW SetArmyCaptionRegister, SetArmyCaptionRegister  ; BA
    .DB 3, 0
    .DW 0
    .DW AddArmyCaptionRegister, AddArmyCaptionRegister  ; BB
    .DB 3, 0
    .DW 0
    .DW MoveCaptionLeft, MoveCaptionLeft  ; BC
    .DB 2, 0
    .DW 0
    .DW MoveCaptionRight, MoveCaptionRight  ; BD
    .DB 2, 0
    .DW 0
    .DW ClearCaptionChannel, ClearCaptionChannel  ; BE
    .DB 7, 0
    .DW 0
    .DW StartCaptionChannel, StartCaptionChannel  ; BF
    .DB 5, 0
    .DW 0
    .DW StepCaptionChannel, StepCaptionChannel  ; C0
    .DB 5, 0
    .DW 0
    .DW AdjustPartyCaptionX, AdjustEnemyCaptionX  ; C1
    .DB 1, 0
    .DW 0
    .DW HalvePartyTroopValue, HalveEnemyTroopValue  ; C2
    .DB 1, 0
    .DW 0
    .DW SetPartyTroopFlags, SetEnemyTroopFlags  ; C3
    .DB 2, 0
    .DW 0
    .DW MaskPartyTroopFlags, MaskEnemyTroopFlags  ; C4
    .DB 2, 0
    .DW 0
    .DW SendCaptionEffect, SendCaptionEffect  ; C5
    .DB 2, 0
    .DW 0
    .DW SendArmyEffect, SendArmyEffect  ; C6
    .DB 2, 0
    .DW 0
    .DW CloneCaptionCenter, CloneCaptionCenter  ; C7
    .DB 3, 0
    .DW 0
    .DW AssignCaptionCenter, AssignCaptionCenter  ; C8
    .DB 5, 0
    .DW 0
    .DW LimitPartyCenter, LimitEnemyCenter  ; C9
    .DB 1, 0
    .DW 0
    .DW BranchCaptionCondition, BranchCaptionCondition  ; CA
    .DB 3, 0
    .DW 0
    .DW TryCaptionSound, TryCaptionSound  ; CB
    .DB 2, 0
    .DW 0
    .DW LoadFirstCaptionOverlay, LoadFirstCaptionOverlay  ; CC
    .DB 1, 0
    .DW 0
    .DW LoadSecondCaptionOverlay, LoadSecondCaptionOverlay  ; CD
    .DB 1, 0
    .DW 0
    .DW ApplyFirstCaptionOverlay, ApplySecondCaptionOverlay  ; CE
    .DB 1, 0
    .DW 0
    .DW ApplySecondCaptionOverlay, ApplyFirstCaptionOverlay  ; CF
    .DB 1, 0
    .DW 0
    .DW ScrollCaptionOrbit, ScrollCaptionOrbit  ; D0
    .DB 2, 0
    .DW 0
    .DW RefreshCaptionView, RefreshCaptionView  ; D1
    .DB 1, 0
    .DW 0
    .DW FinishCaptionOverlay, FinishCaptionOverlay  ; D2
    .DB 1, 0
    .DW 0
    .DW TurnCaptionHalf, TurnCaptionHalf  ; D3
    .DB 2, 0
    .DW 0
    .DW TurnCaptionLeft, TurnCaptionLeft  ; D4
    .DB 2, 0
    .DW 0
    .DW TurnCaptionRight, TurnCaptionRight  ; D5
    .DB 2, 0
    .DW 0
    .DW CallCaptionAlternate, CallCaptionAlternate  ; D6
    .DB 3, CaptionAdvance
    .DW 0
    .DW ReturnCaptionAlternate, ReturnCaptionAlternate  ; D7
    .DB 1, CaptionAdvance
    .DW 0
    .DW FixCaptionX, FixCaptionX  ; D8
    .DB 1, 0
    .DW 0
CaptionCommandsEnd:
.ENDS
