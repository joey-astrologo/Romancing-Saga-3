; Methods for AA 00. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $6645
.SECTION "FxDisableLineEffectsMethods" FORCE
FxDisableLineEffectsMethods:
    .DW FxDisableLineEffects, FxSetTwinScroll, FxMarkPartyImage
FxDisableLineEffectsMethodsEnd:
.ENDS

; Methods for AA 01. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $66E3
.SECTION "FxSetLeftWindowsMethods" FORCE
FxSetLeftWindowsMethods:
    .DW FxSetLeftWindows, FxSetActorWindows
FxSetLeftWindowsMethodsEnd:
.ENDS

; Methods for AA 02. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $6759
.SECTION "FxSetTargetMapRowMethods" FORCE
FxSetTargetMapRowMethods:
    .DW FxSetTargetMapRow
FxSetTargetMapRowMethodsEnd:
.ENDS

; Methods for AA 03. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $67A5
.SECTION "FxSeedWindowPhasesMethods" FORCE
FxSeedWindowPhasesMethods:
    .DW FxSeedWindowPhases, FxRotateWindowPhases
FxSeedWindowPhasesMethodsEnd:
.ENDS

; Methods for AA 04. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $683C
.SECTION "FxStartRowCountMethods" FORCE
FxStartRowCountMethods:
    .DW FxStartRowCount, FxSetFullRowCount, FxCountRowsDown, FxCountRowsUp
FxStartRowCountMethodsEnd:
.ENDS

; Methods for AA 05. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $6881
.SECTION "FxRestoreEffectModeMethods" FORCE
FxRestoreEffectModeMethods:
    .DW FxRestoreEffectMode, FxWaveTargetColumns, FxUploadWaveColumns, FxAlternateColumnBands
FxRestoreEffectModeMethodsEnd:
.ENDS

; Methods for AA 06. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $69EF
.SECTION "FxSetNearMode7CenterMethods" FORCE
FxSetNearMode7CenterMethods:
    .DW FxSetNearMode7Center
FxSetNearMode7CenterMethodsEnd:
.ENDS

; Methods for AA 07. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $6A0D
.SECTION "FxSetFarMode7CenterMethods" FORCE
FxSetFarMode7CenterMethods:
    .DW FxSetFarMode7Center
FxSetFarMode7CenterMethodsEnd:
.ENDS

; Methods for AA 08. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $6A25
.SECTION "FxResetAngleIndexMethods" FORCE
FxResetAngleIndexMethods:
    .DW FxResetAngleIndex, FxNextResultAngle
FxResetAngleIndexMethodsEnd:
.ENDS

; Methods for AA 09. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $6AA2
.SECTION "FxWindowAtParticipantsMethods" FORCE
FxWindowAtParticipantsMethods:
    .DW FxWindowAtParticipants, FxWindowAtOffsetActor, FxAdvanceWindowPoints, FxWindowAtTarget
FxWindowAtParticipantsMethodsEnd:
.ENDS

; Methods for AA 0A. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $6D8C
.SECTION "FxToggleResultFlipMethods" FORCE
FxToggleResultFlipMethods:
    .DW FxToggleResultFlip, FxRecolorFollowers
FxToggleResultFlipMethodsEnd:
.ENDS

; Methods for AA 0B. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $6DB7
.SECTION "FxFillSplitScrollMethods" FORCE
FxFillSplitScrollMethods:
    .DW FxFillSplitScroll, FxExpandSplitScroll, FxShapeSplitScroll
FxFillSplitScrollMethodsEnd:
.ENDS

; Methods for AA 0C. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $6E55
.SECTION "FxResetWindowRadiiMethods" FORCE
FxResetWindowRadiiMethods:
    .DW FxResetWindowRadii, FxGrowWindowRadii, FxShrinkWindowRadii, FxCycleWindowRadii
FxResetWindowRadiiMethodsEnd:
.ENDS

; Methods for AA 0D. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $6F03
.SECTION "FxOrbitBg2Methods" FORCE
FxOrbitBg2Methods:
    .DW FxOrbitBg2
FxOrbitBg2MethodsEnd:
.ENDS

; Methods for AA 0E. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7097
.SECTION "FxLineUpActorMethods" FORCE
FxLineUpActorMethods:
    .DW FxLineUpActor, FxCenterLineActor
FxLineUpActorMethodsEnd:
.ENDS

; Methods for AA 0F. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $6F44
.SECTION "FxLowerMapPriorityMethods" FORCE
FxLowerMapPriorityMethods:
    .DW FxLowerMapPriority, FxSeedWindowSweep, FxShrinkWindowSweep, FxGrowWindowSweep
FxLowerMapPriorityMethodsEnd:
.ENDS

; Methods for AA 10. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7021
.SECTION "FxSetBandScrollMethods" FORCE
FxSetBandScrollMethods:
    .DW FxSetBandScroll, FxScrollOppositeBands
FxSetBandScrollMethodsEnd:
.ENDS

; Methods for AA 11. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $70D6
.SECTION "FxSetVerticalBandsMethods" FORCE
FxSetVerticalBandsMethods:
    .DW FxSetVerticalBands, FxScaleVerticalBands, FxSlopeAboveTarget
FxSetVerticalBandsMethodsEnd:
.ENDS

; Methods for AA 12. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $71C1
.SECTION "FxPlaceHighRowMethods" FORCE
FxPlaceHighRowMethods:
    .DW FxPlaceHighRow, FxPlaceMiddleRow, FxPlaceLowRow, FxUseFifthPoint
FxPlaceHighRowMethodsEnd:
.ENDS

; Methods for AA 13. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7200
.SECTION "FxUseFirstPointMethods" FORCE
FxUseFirstPointMethods:
    .DW FxUseFirstPoint, FxUseSecondPoint, FxUseThirdPoint, FxUseFourthPoint
FxUseFirstPointMethodsEnd:
.ENDS

; Methods for AA 14. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7285
.SECTION "FxResetResultCursorsMethods" FORCE
FxResetResultCursorsMethods:
    .DW FxResetResultCursors, FxMapNextResult, FxPositionNextResult
FxResetResultCursorsMethodsEnd:
.ENDS

; Methods for AA 15. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $734D
.SECTION "FxSplitTargetRowsMethods" FORCE
FxSplitTargetRowsMethods:
    .DW FxSplitTargetRows, FxUnsplitTargetRows
FxSplitTargetRowsMethodsEnd:
.ENDS

; Methods for AA 16. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $73DE
.SECTION "FxOrbitTwoLayersMethods" FORCE
FxOrbitTwoLayersMethods:
    .DW FxOrbitTwoLayers, FxClearHorizontalOrbit
FxOrbitTwoLayersMethodsEnd:
.ENDS

; Methods for AA 17. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $743E
.SECTION "FxSetNineStepBandMethods" FORCE
FxSetNineStepBandMethods:
    .DW FxSetNineStepBand, FxSetEightStepBand, FxAddBandSteps, FxRemoveBandSteps
FxSetNineStepBandMethodsEnd:
.ENDS

; Methods for AA 18. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7505
.SECTION "FxCopyEnemyColorsMethods" FORCE
FxCopyEnemyColorsMethods:
    .DW FxCopyEnemyColors, FxInvertAccent
FxCopyEnemyColorsMethodsEnd:
.ENDS

; Methods for AA 19. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $754A
.SECTION "FxMarkActorOriginMethods" FORCE
FxMarkActorOriginMethods:
    .DW FxMarkActorOrigin, FxSpanToActor, FxSpanToTrack, FxMarkTrackOrigin
FxMarkActorOriginMethodsEnd:
.ENDS

; Methods for AA 1A. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $75D6
.SECTION "FxReverseTargetStepMethods" FORCE
FxReverseTargetStepMethods:
    .DW FxReverseTargetStep, FxReverseTrackStep
FxReverseTargetStepMethodsEnd:
.ENDS

; Methods for AA 1B. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7641
.SECTION "FxDriftTwoLayersMethods" FORCE
FxDriftTwoLayersMethods:
    .DW FxDriftTwoLayers
FxDriftTwoLayersMethodsEnd:
.ENDS

; Methods for AA 1C. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7666
.SECTION "FxSetPerspectiveBandsMethods" FORCE
FxSetPerspectiveBandsMethods:
    .DW FxSetPerspectiveBands
FxSetPerspectiveBandsMethodsEnd:
.ENDS

; Methods for AA 1D. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $77C9
.SECTION "FxSetFourteenBandsMethods" FORCE
FxSetFourteenBandsMethods:
    .DW FxSetFourteenBands, FxAdvanceFourteenBands
FxSetFourteenBandsMethodsEnd:
.ENDS

; Methods for AA 1E. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $785F
.SECTION "FxResetWindowDistortionMethods" FORCE
FxResetWindowDistortionMethods:
    .DW FxResetWindowDistortion, FxDistortWindowRows, FxSetSplitPerspective, FxMovePerspectiveHalves
FxResetWindowDistortionMethodsEnd:
.ENDS

; Methods for AA 1F. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7A63
.SECTION "FxBlendExceptTargetMethods" FORCE
FxBlendExceptTargetMethods:
    .DW FxBlendExceptTarget, FxBlendSavedColors, FxIsolatePartyTarget, FxShowBothSides
FxBlendExceptTargetMethodsEnd:
.ENDS

; Methods for AA 20. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7B06
.SECTION "FxRevealTargetMethods" FORCE
FxRevealTargetMethods:
    .DW FxRevealTarget, FxRevealActor, FxConcealActor
FxRevealTargetMethodsEnd:
.ENDS

; Methods for AA 21. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7C47
.SECTION "FxMarkVerticalSpanMethods" FORCE
FxMarkVerticalSpanMethods:
    .DW FxMarkVerticalSpan, FxExpandColumnSplit, FxShrinkColumnSplit
FxMarkVerticalSpanMethodsEnd:
.ENDS

; Methods for AA 22. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7CE8
.SECTION "FxIntegrateRotatedRowsMethods" FORCE
FxIntegrateRotatedRowsMethods:
    .DW FxIntegrateRotatedRows
FxIntegrateRotatedRowsMethodsEnd:
.ENDS

; Methods for AA 23. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7D1F
.SECTION "FxMapCurrentEnemyMethods" FORCE
FxMapCurrentEnemyMethods:
    .DW FxMapCurrentEnemy, FxMapSecondEnemy, FxMapThirdEnemy
FxMapCurrentEnemyMethodsEnd:
.ENDS

; Methods for AA 24. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7D6B
.SECTION "FxAlignToTargetHeightMethods" FORCE
FxAlignToTargetHeightMethods:
    .DW FxAlignToTargetHeight
FxAlignToTargetHeightMethodsEnd:
.ENDS

; Methods for AA 25. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7D88
.SECTION "FxShortenLoopMethods" FORCE
FxShortenLoopMethods:
    .DW FxShortenLoop
FxShortenLoopMethodsEnd:
.ENDS

; Methods for AA 26. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7D99
.SECTION "FxClearActorFootprintMethods" FORCE
FxClearActorFootprintMethods:
    .DW FxClearActorFootprint
FxClearActorFootprintMethodsEnd:
.ENDS

; Methods for AA 27. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7E29
.SECTION "FxBorrowEnemyPaletteMethods" FORCE
FxBorrowEnemyPaletteMethods:
    .DW FxBorrowEnemyPalette, FxReturnEnemyPalette, FxExtendResultTimer
FxBorrowEnemyPaletteMethodsEnd:
.ENDS

; Methods for AA 28. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7E8B
.SECTION "FxUseLeadActorMethods" FORCE
FxUseLeadActorMethods:
    .DW FxUseLeadActor, FxClearBackdropWave, FxUploadBackdropCopy
FxUseLeadActorMethodsEnd:
.ENDS

; Methods for AA 29. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7EBA
.SECTION "FxSetChildTilesAMethods" FORCE
FxSetChildTilesAMethods:
    .DW FxSetChildTilesA, FxSetChildTilesB
FxSetChildTilesAMethodsEnd:
.ENDS

; Methods for AA 2A. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7F3A
.SECTION "FxBlendOutsidePairMethods" FORCE
FxBlendOutsidePairMethods:
    .DW FxBlendOutsidePair, FxHideAllEnemies, FxShowOtherEnemies
FxBlendOutsidePairMethodsEnd:
.ENDS

; Methods for AA 2B. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $7FC3
.SECTION "FxSeedColumnWaveMethods" FORCE
FxSeedColumnWaveMethods:
    .DW FxSeedColumnWave, FxRotateColumnWave
FxSeedColumnWaveMethodsEnd:
.ENDS

; Methods for AA 2C. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $8074
.SECTION "FxMarkSecondOriginMethods" FORCE
FxMarkSecondOriginMethods:
    .DW FxMarkSecondOrigin, FxSpanFromSecond
FxMarkSecondOriginMethodsEnd:
.ENDS

; Methods for AA 2D. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $80CE
.SECTION "FxMarkActorAMethods" FORCE
FxMarkActorAMethods:
    .DW FxMarkActorA, FxMarkActorB, FxMarkActorC
FxMarkActorAMethodsEnd:
.ENDS

; Methods for AA 2E. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $8119
.SECTION "FxSpanActorAMethods" FORCE
FxSpanActorAMethods:
    .DW FxSpanActorA, FxSpanActorB, FxSpanActorC
FxSpanActorAMethodsEnd:
.ENDS

; Methods for AA 2F. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $8188
.SECTION "FxMarkTrackAMethods" FORCE
FxMarkTrackAMethods:
    .DW FxMarkTrackA, FxMarkTrackB, FxMarkTrackC
FxMarkTrackAMethodsEnd:
.ENDS

; Methods for AA 30. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $81C1
.SECTION "FxSpanTrackAMethods" FORCE
FxSpanTrackAMethods:
    .DW FxSpanTrackA, FxSpanTrackB, FxSpanTrackC
FxSpanTrackAMethodsEnd:
.ENDS

; Methods for AA 31. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $821E
.SECTION "FxPlaceBesideResultMethods" FORCE
FxPlaceBesideResultMethods:
    .DW FxPlaceBesideResult, FxPlaceAboveResult, FxPlaceRightOfResult
FxPlaceBesideResultMethodsEnd:
.ENDS

; Methods for AA 32. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $82C1
.SECTION "FxStampAboveTargetMethods" FORCE
FxStampAboveTargetMethods:
    .DW FxStampAboveTarget
FxStampAboveTargetMethodsEnd:
.ENDS

; Methods for AA 33. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $82FA
.SECTION "FxClearActorStatusMethods" FORCE
FxClearActorStatusMethods:
    .DW FxClearActorStatus
FxClearActorStatusMethodsEnd:
.ENDS

; Methods for AA 34. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $830E
.SECTION "FxRetireTargetMethods" FORCE
FxRetireTargetMethods:
    .DW FxRetireTarget
FxRetireTargetMethodsEnd:
.ENDS

; Methods for AA 35. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $832B
.SECTION "FxSelectBg2PageZeroMethods" FORCE
FxSelectBg2PageZeroMethods:
    .DW FxSelectBg2PageZero, FxSelectBg2PageOne, FxSelectBg2PageTwo, FxClearSecondaryPage
FxSelectBg2PageZeroMethodsEnd:
.ENDS

; Methods for AA 36. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $835A
.SECTION "FxContractOrbitMethods" FORCE
FxContractOrbitMethods:
    .DW FxContractOrbit
FxContractOrbitMethodsEnd:
.ENDS

; Methods for AA 37. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $8377
.SECTION "FxDimLinesMethods" FORCE
FxDimLinesMethods:
    .DW FxDimLines
FxDimLinesMethodsEnd:
.ENDS

; Methods for AA 38. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $83A5
.SECTION "FxBlendActorMethods" FORCE
FxBlendActorMethods:
    .DW FxBlendActor, FxLoadActorBlendTarget
FxBlendActorMethodsEnd:
.ENDS

; Methods for AA 39. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $83EB
.SECTION "FxStartMode7SequenceMethods" FORCE
FxStartMode7SequenceMethods:
    .DW FxStartMode7Sequence, FxLoadMode7Step, FxOrbitMode7Center
FxStartMode7SequenceMethodsEnd:
.ENDS

; Methods for AA 3A. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $8545
.SECTION "FxInitializeChildOrbitsMethods" FORCE
FxInitializeChildOrbitsMethods:
    .DW FxInitializeChildOrbits, FxAddChildRadii, FxAddChildPhases
FxInitializeChildOrbitsMethodsEnd:
.ENDS

; Methods for AA 3B. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $85FC
.SECTION "FxStepHorizontalLinesMethods" FORCE
FxStepHorizontalLinesMethods:
    .DW FxStepHorizontalLines
FxStepHorizontalLinesMethodsEnd:
.ENDS

; Methods for AA 3C. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $862A
.SECTION "FxPreparePicture13BMethods" FORCE
FxPreparePicture13BMethods:
    .DW FxPreparePicture13B, FxResetPictureBatch, FxScrollPictureBatch, FxNextThreeColorMask
FxPreparePicture13BMethodsEnd:
.ENDS

; Methods for AA 3D. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $869C
.SECTION "FxPreparePicture136Methods" FORCE
FxPreparePicture136Methods:
    .DW FxPreparePicture136, FxDropPictureOverlay, FxFinishPicture, FxNextOneColorMask
FxPreparePicture136MethodsEnd:
.ENDS

; Methods for AB 00. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $86DE
.SECTION "FxSetPivotLowMethods" FORCE
FxSetPivotLowMethods:
    .DW FxSetPivotLow, FxSetPivotHigh
FxSetPivotLowMethodsEnd:
.ENDS

; Methods for AB 01. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $86F0
.SECTION "FxPrepareSplitScrollMethods" FORCE
FxPrepareSplitScrollMethods:
    .DW FxPrepareSplitScroll, FxShapeSplitBands, FxCoverSplitBands
FxPrepareSplitScrollMethodsEnd:
.ENDS

; Methods for AB 02. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $8802
.SECTION "FxShiftSceneYMethods" FORCE
FxShiftSceneYMethods:
    .DW FxShiftSceneY
FxShiftSceneYMethodsEnd:
.ENDS

; Methods for AB 03. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $88A9
.SECTION "FxSwitchBackdropMethods" FORCE
FxSwitchBackdropMethods:
    .DW FxSwitchBackdrop
FxSwitchBackdropMethodsEnd:
.ENDS

; Methods for AB 04. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $88C1
.SECTION "FxOverrideBg2MapMethods" FORCE
FxOverrideBg2MapMethods:
    .DW FxOverrideBg2Map, FxOverrideBg1Map
FxOverrideBg2MapMethodsEnd:
.ENDS

; Methods for AB 05. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $88ED
.SECTION "FxLoadE6BlendTargetMethods" FORCE
FxLoadE6BlendTargetMethods:
    .DW FxLoadE6BlendTarget
FxLoadE6BlendTargetMethodsEnd:
.ENDS

; Methods for AB 06. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $8915
.SECTION "FxSuspendBackdropHdmaMethods" FORCE
FxSuspendBackdropHdmaMethods:
    .DW FxSuspendBackdropHdma, FxRestoreBackdropHdma
FxSuspendBackdropHdmaMethodsEnd:
.ENDS

; Methods for AB 07. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $892E
.SECTION "FxSelectQuadrantModeMethods" FORCE
FxSelectQuadrantModeMethods:
    .DW FxSelectQuadrantMode
FxSelectQuadrantModeMethodsEnd:
.ENDS

; Methods for AB 08. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $8952
.SECTION "FxReplaceActorMethods" FORCE
FxReplaceActorMethods:
    .DW FxReplaceActor, FxShareVelocity
FxReplaceActorMethodsEnd:
.ENDS

; Methods for AB 09. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $8986
.SECTION "FxSetEnemyDisplayModeMethods" FORCE
FxSetEnemyDisplayModeMethods:
    .DW FxSetEnemyDisplayMode
FxSetEnemyDisplayModeMethodsEnd:
.ENDS

; Methods for AB 0A. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $89A2
.SECTION "FxSplitWindowRowsMethods" FORCE
FxSplitWindowRowsMethods:
    .DW FxSplitWindowRows
FxSplitWindowRowsMethodsEnd:
.ENDS

; Methods for AB 0B. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $89D0
.SECTION "FxResetScrollDivisorMethods" FORCE
FxResetScrollDivisorMethods:
    .DW FxResetScrollDivisor, FxStretchVerticalScroll
FxResetScrollDivisorMethodsEnd:
.ENDS

; Methods for AB 0C. Only the declared selectors have reviewed slots.
.BANK 1 SLOT 0
.ORG $8A42
.SECTION "FxResetColorSweepMethods" FORCE
FxResetColorSweepMethods:
    .DW FxResetColorSweep, FxBrightenCenter
FxResetColorSweepMethodsEnd:
.ENDS

; High six selector bits choose a method table. AA indices 62 and 63 would read the beginning of B.
.BANK 1 SLOT 0
.ORG $65AF
.SECTION "EffectDirectoryA" FORCE
EffectDirectoryA:
    .DW FxDisableLineEffectsMethods  ; 00
    .DW FxSetLeftWindowsMethods  ; 01
    .DW FxSetTargetMapRowMethods  ; 02
    .DW FxSeedWindowPhasesMethods  ; 03
    .DW FxStartRowCountMethods  ; 04
    .DW FxRestoreEffectModeMethods  ; 05
    .DW FxSetNearMode7CenterMethods  ; 06
    .DW FxSetFarMode7CenterMethods  ; 07
    .DW FxResetAngleIndexMethods  ; 08
    .DW FxWindowAtParticipantsMethods  ; 09
    .DW FxToggleResultFlipMethods  ; 0A
    .DW FxFillSplitScrollMethods  ; 0B
    .DW FxResetWindowRadiiMethods  ; 0C
    .DW FxOrbitBg2Methods  ; 0D
    .DW FxLineUpActorMethods  ; 0E
    .DW FxLowerMapPriorityMethods  ; 0F
    .DW FxSetBandScrollMethods  ; 10
    .DW FxSetVerticalBandsMethods  ; 11
    .DW FxPlaceHighRowMethods  ; 12
    .DW FxUseFirstPointMethods  ; 13
    .DW FxResetResultCursorsMethods  ; 14
    .DW FxSplitTargetRowsMethods  ; 15
    .DW FxOrbitTwoLayersMethods  ; 16
    .DW FxSetNineStepBandMethods  ; 17
    .DW FxCopyEnemyColorsMethods  ; 18
    .DW FxMarkActorOriginMethods  ; 19
    .DW FxReverseTargetStepMethods  ; 1A
    .DW FxDriftTwoLayersMethods  ; 1B
    .DW FxSetPerspectiveBandsMethods  ; 1C
    .DW FxSetFourteenBandsMethods  ; 1D
    .DW FxResetWindowDistortionMethods  ; 1E
    .DW FxBlendExceptTargetMethods  ; 1F
    .DW FxRevealTargetMethods  ; 20
    .DW FxMarkVerticalSpanMethods  ; 21
    .DW FxIntegrateRotatedRowsMethods  ; 22
    .DW FxMapCurrentEnemyMethods  ; 23
    .DW FxAlignToTargetHeightMethods  ; 24
    .DW FxShortenLoopMethods  ; 25
    .DW FxClearActorFootprintMethods  ; 26
    .DW FxBorrowEnemyPaletteMethods  ; 27
    .DW FxUseLeadActorMethods  ; 28
    .DW FxSetChildTilesAMethods  ; 29
    .DW FxBlendOutsidePairMethods  ; 2A
    .DW FxSeedColumnWaveMethods  ; 2B
    .DW FxMarkSecondOriginMethods  ; 2C
    .DW FxMarkActorAMethods  ; 2D
    .DW FxSpanActorAMethods  ; 2E
    .DW FxMarkTrackAMethods  ; 2F
    .DW FxSpanTrackAMethods  ; 30
    .DW FxPlaceBesideResultMethods  ; 31
    .DW FxStampAboveTargetMethods  ; 32
    .DW FxClearActorStatusMethods  ; 33
    .DW FxRetireTargetMethods  ; 34
    .DW FxSelectBg2PageZeroMethods  ; 35
    .DW FxContractOrbitMethods  ; 36
    .DW FxDimLinesMethods  ; 37
    .DW FxBlendActorMethods  ; 38
    .DW FxStartMode7SequenceMethods  ; 39
    .DW FxInitializeChildOrbitsMethods  ; 3A
    .DW FxStepHorizontalLinesMethods  ; 3B
    .DW FxPreparePicture13BMethods  ; 3C
    .DW FxPreparePicture136Methods  ; 3D
EffectDirectoryAEnd:
.ENDS

; High six selector bits choose a method table. AA indices 62 and 63 would read the beginning of B.
.BANK 1 SLOT 0
.ORG $662B
.SECTION "EffectDirectoryB" FORCE
EffectDirectoryB:
    .DW FxSetPivotLowMethods  ; 00
    .DW FxPrepareSplitScrollMethods  ; 01
    .DW FxShiftSceneYMethods  ; 02
    .DW FxSwitchBackdropMethods  ; 03
    .DW FxOverrideBg2MapMethods  ; 04
    .DW FxLoadE6BlendTargetMethods  ; 05
    .DW FxSuspendBackdropHdmaMethods  ; 06
    .DW FxSelectQuadrantModeMethods  ; 07
    .DW FxReplaceActorMethods  ; 08
    .DW FxSetEnemyDisplayModeMethods  ; 09
    .DW FxSplitWindowRowsMethods  ; 0A
    .DW FxResetScrollDivisorMethods  ; 0B
    .DW FxResetColorSweepMethods  ; 0C
EffectDirectoryBEnd:
.ENDS

; Opcode times four. C1 destination, gate and yield bits, default PC increment.
.BANK 1 SLOT 0
.ORG $B2CB
.SECTION "PresentationCommands" FORCE
PresentationCommands:
    .DW FxReturn  ; 00
    .DB $00, 1
    .DW FxSetTrackTile  ; 01
    .DB $00, 3
    .DW FxTileNearZero  ; 02
    .DB $00, 3
    .DW FxTileNearDiagonal  ; 03
    .DB $00, 3
    .DW FxTileNearQuarter  ; 04
    .DB $00, 3
    .DW FxTileNearBackDiagonal  ; 05
    .DB $00, 3
    .DW FxTileNearHalf  ; 06
    .DB $00, 3
    .DW FxAddTrackTile  ; 07
    .DB $00, 3
    .DW FxSetResultField  ; 08
    .DB $00, 2
    .DW FxSpawnE9Results  ; 09
    .DB $00, 3
    .DW FxSpawnE9  ; 0A
    .DB $00, 3
    .DW FxSpawnEaResults  ; 0B
    .DB $00, 3
    .DW FxSpawnEa  ; 0C
    .DB $00, 3
    .DW FxFaceTarget  ; 0D
    .DB $00, 1
    .DW FxForward  ; 0E
    .DB $80, 2
    .DW FxBackward  ; 0F
    .DB $80, 2
    .DW FxUpForward  ; 10
    .DB $80, 3
    .DW FxUpBackward  ; 11
    .DB $80, 3
    .DW FxDownForward  ; 12
    .DB $80, 3
    .DW FxDownBackward  ; 13
    .DB $80, 3
    .DW FxDelayBySlot  ; 14
    .DB $00, 2
    .DW FxLoopResults  ; 15
    .DB $00, 1
    .DW FxDelayByResult  ; 16
    .DB $00, 2
    .DW FxSetTimer  ; 17
    .DB $00, 2
    .DW FxSetLoopCount  ; 18
    .DB $00, 2
    .DW FxWait  ; 19
    .DB $80, 0
    .DW FxLoop  ; 1A
    .DB $00, 3
    .DW FxOffsetFromActor  ; 1B
    .DB $80, 3
    .DW FxOffsetFromTarget  ; 1C
    .DB $80, 3
    .DW FxOffsetFromTargetBase  ; 1D
    .DB $80, 3
    .DW FxToggleVerticalFlip  ; 1E
    .DB $00, 1
    .DW FxToggleTargetAttributes  ; 1F
    .DB $00, 2
    .DW FxToggleHorizontalFlip  ; 20
    .DB $00, 1
    .DW FxToggleTrackOrder  ; 21
    .DB $00, 1
    .DW FxSetBgMode  ; 22
    .DB $00, 2
    .DW FxReturn  ; 23
    .DB $80, 1
    .DW FxStop  ; 24
    .DB $80, 0
    .DW FxSetBgWindows  ; 25
    .DB $00, 3
    .DW FxSetObjectWindow  ; 26
    .DB $00, 2
    .DW FxSetWindowLogic  ; 27
    .DB $00, 3
    .DW FxSetLayers  ; 28
    .DB $00, 3
    .DW FxSetLayerWindows  ; 29
    .DB $00, 3
    .DW FxSetColorMath  ; 2A
    .DB $00, 3
    .DW FxSetFixedColor  ; 2B
    .DB $00, 2
    .DW FxSetTrackMode  ; 2C
    .DB $00, 2
    .DW FxSetActorMode  ; 2D
    .DB $00, 2
    .DW FxSetTargetMode  ; 2E
    .DB $00, 2
    .DW FxShowTrack  ; 2F
    .DB $00, 1
    .DW FxHideTrack  ; 30
    .DB $00, 1
    .DW FxAddFixedColor  ; 31
    .DB $00, 2
    .DW FxDelayByActor  ; 32
    .DB $00, 2
    .DW FxSetTileBases  ; 33
    .DB $00, 2
    .DW FxSetBg1Map  ; 34
    .DB $00, 2
    .DW FxSetBg2Map  ; 35
    .DB $00, 2
    .DW FxSetBg3Map  ; 36
    .DB $00, 2
    .DW FxSetBrightness  ; 37
    .DB $00, 2
    .DW FxSetMosaic  ; 38
    .DB $00, 2
    .DW FxAimAtResult  ; 39
    .DB $00, 2
    .DW FxAimAtTargetBase  ; 3A
    .DB $00, 1
    .DW FxAddBrightness  ; 3B
    .DB $00, 2
    .DW FxSetFrameWord  ; 3C
    .DB $00, 3
    .DW FxBlendPalette  ; 3D
    .DB $00, 2
    .DW FxLoadFourColors  ; 3E
    .DB $00, 3
    .DW FxLoadEightColors  ; 3F
    .DB $00, 3
    .DW FxLoadSixteenColors  ; 40
    .DB $00, 3
    .DW FxSetTrackPalette  ; 41
    .DB $00, 2
    .DW FxPrimeActorColors  ; 42
    .DB $00, 1
    .DW FxCopySavedPalette  ; 43
    .DB $00, 3
    .DW FxChangeAccent  ; 44
    .DB $00, 1
    .DW FxAddMosaic  ; 45
    .DB $00, 2
    .DW FxPositionActor  ; 46
    .DB $00, 1
    .DW FxPositionTarget  ; 47
    .DB $00, 1
    .DW FxPivotOnTrack  ; 48
    .DB $00, 1
    .DW FxSwapEndpoints  ; 49
    .DB $00, 1
    .DW FxPrepareLayerA  ; 4A
    .DB $80, 3
    .DW FxUploadSelectedMap  ; 4B
    .DB $40, 2
    .DW FxClearSelectedMap  ; 4C
    .DB $00, 2
    .DW FxUploadPlaneD  ; 4D
    .DB $40, 3
    .DW FxUploadPlaneA  ; 4E
    .DB $40, 3
    .DW FxUploadUpperRaw  ; 4F
    .DB $40, 3
    .DW FxUploadSixPages  ; 50
    .DB $40, 2
    .DW FxUploadUpper40  ; 51
    .DB $40, 3
    .DW FxUploadLowerC0  ; 52
    .DB $40, 3
    .DW FxUploadHalfPage  ; 53
    .DB $40, 3
    .DW FxUploadPlaneB  ; 54
    .DB $40, 3
    .DW FxUploadPlaneE  ; 55
    .DB $40, 3
    .DW FxUploadLowerRaw  ; 56
    .DB $40, 3
    .DW FxUploadLower40  ; 57
    .DB $40, 3
    .DW FxUploadUpperC0  ; 58
    .DB $40, 3
    .DW FxUploadPlaneC  ; 59
    .DB $40, 3
    .DW FxSetLayerParameter  ; 5A
    .DB $00, 2
    .DW FxSetActorPriority  ; 5B
    .DB $00, 2
    .DW FxSetPriority  ; 5C
    .DB $00, 2
    .DW FxMapPartyTarget  ; 5D
    .DB $00, 1
    .DW FxToggleActorDisplay  ; 5E
    .DB $00, 2
    .DW FxToggleEnemyMode  ; 5F
    .DB $00, 2
    .DW FxSetTrackFacing  ; 60
    .DB $00, 2
    .DW FxSetPosition  ; 61
    .DB $00, 3
    .DW FxWriteRandomByte  ; 62
    .DB $00, 4
    .DW FxCueCenter  ; 63
    .DB $00, 3
    .DW FxSendF2  ; 64
    .DB $00, 2
    .DW FxCueActor  ; 65
    .DB $00, 3
    .DW FxCueTarget  ; 66
    .DB $00, 3
    .DW FxCueSingleResult  ; 67
    .DB $00, 1
    .DW FxUp  ; 68
    .DB $80, 2
    .DW FxDown  ; 69
    .DB $80, 2
    .DW FxRight  ; 6A
    .DB $80, 2
    .DW FxLeft  ; 6B
    .DB $80, 2
    .DW FxUpRight  ; 6C
    .DB $80, 3
    .DW FxUpLeft  ; 6D
    .DB $80, 3
    .DW FxDownRight  ; 6E
    .DB $80, 3
    .DW FxDownLeft  ; 6F
    .DB $80, 3
    .DW FxTargetUp  ; 70
    .DB $80, 2
    .DW FxTargetDown  ; 71
    .DB $80, 2
    .DW FxTargetRight  ; 72
    .DB $80, 2
    .DW FxTargetLeft  ; 73
    .DB $80, 2
    .DW FxTargetUpRight  ; 74
    .DB $80, 3
    .DW FxTargetUpLeft  ; 75
    .DB $80, 3
    .DW FxTargetDownRight  ; 76
    .DB $80, 3
    .DW FxTargetDownLeft  ; 77
    .DB $80, 3
    .DW FxActorUp  ; 78
    .DB $82, 2
    .DW FxActorDown  ; 79
    .DB $82, 2
    .DW FxActorRight  ; 7A
    .DB $82, 2
    .DW FxActorLeft  ; 7B
    .DB $82, 2
    .DW FxActorUpRight  ; 7C
    .DB $82, 3
    .DW FxActorUpLeft  ; 7D
    .DB $82, 3
    .DW FxActorDownRight  ; 7E
    .DB $82, 3
    .DW FxActorDownLeft  ; 7F
    .DB $82, 3
    .DW FxActorUp  ; 80
    .DB $81, 2
    .DW FxActorDown  ; 81
    .DB $81, 2
    .DW FxActorRight  ; 82
    .DB $81, 2
    .DW FxActorLeft  ; 83
    .DB $81, 2
    .DW FxActorUpRight  ; 84
    .DB $81, 3
    .DW FxActorUpLeft  ; 85
    .DB $81, 3
    .DW FxActorDownRight  ; 86
    .DB $81, 3
    .DW FxActorDownLeft  ; 87
    .DB $81, 3
    .DW FxMirrorParty  ; 88
    .DB $01, 1
    .DW FxInvertParty  ; 89
    .DB $01, 1
    .DW FxSetActorPose  ; 8A
    .DB $41, 2
    .DW FxOffsetFromActor  ; 8B
    .DB $81, 3
    .DW FxMovePartyActor  ; 8C
    .DB $01, 2
    .DW FxMoveEnemyActor  ; 8D
    .DB $02, 2
    .DW FxSetTargetPose  ; 8E
    .DB $40, 2
    .DW FxRotateParty  ; 8F
    .DB $01, 1
    .DW FxMoveTarget  ; 90
    .DB $00, 2
    .DW FxMirrorEnemy  ; 91
    .DB $02, 1
    .DW FxDisableEnemy  ; 92
    .DB $00, 1
    .DW FxActivateReaction  ; 93
    .DB $00, 1
    .DW FxActivateAllReactions  ; 94
    .DB $00, 1
    .DW FxLatchCondition  ; 95
    .DB $00, 1
    .DW FxJump  ; 96
    .DB $00, 0
    .DW FxCall  ; 97
    .DB $00, 0
    .DW FxResume  ; 98
    .DB $00, 0
    .DW FxSendCommand  ; 99
    .DB $00, 4
    .DW FxSetResultTimer  ; 9A
    .DB $00, 2
    .DW FxBranchOnWeapon  ; 9B
    .DB $00, 4
    .DW FxBranchOnScene  ; 9C
    .DB $00, 4
    .DW FxStopOnEnemyScene  ; 9D
    .DB $00, 2
    .DW FxFaceMovement  ; 9E
    .DB $00, 1
    .DW FxSetActorFlips  ; 9F
    .DB $00, 2
    .DW FxSetEffectFlags  ; A0
    .DB $00, 3
    .DW FxClearEffectFlags  ; A1
    .DB $00, 3
    .DW FxMapEnemies  ; A2
    .DB $40, 2
    .DW FxRecolorResults  ; A3
    .DB $00, 2
    .DW FxUpdateActorMask  ; A4
    .DB $00, 2
    .DW FxSaveColors  ; A5
    .DB $00, 1
    .DW FxRestoreColors  ; A6
    .DB $00, 1
    .DW FxSetFrameByte  ; A7
    .DB $00, 2
    .DW FxRebaseActor  ; A8
    .DB $00, 2
    .DW FxMeasureTarget  ; A9
    .DB $00, 2
    .DW SelectEffectGroupA  ; AA
    .DB $00, 2
    .DW SelectEffectGroupB  ; AB
    .DB $00, 3
    .DW FxToggleSceneMode  ; AC
    .DB $00, 2
    .DW FxRefreshEnemyMap  ; AD
    .DB $00, 1
    .DW FxActivateTrack  ; AE
    .DB $00, 2
    .DW FxDeactivateTrack  ; AF
    .DB $00, 2
    .DW FxActivateExtraSlot  ; B0
    .DB $00, 1
    .DW FxCheckActorActive  ; B1
    .DB $01, 1
    .DW FxSetWeaponPalette  ; B2
    .DB $00, 1
    .DW FxSendActorCue  ; B3
    .DB $00, 3
    .DW FxClearEffectLayer  ; B4
    .DB $00, 1
    .DW FxUseEffectLayerOne  ; B5
    .DB $00, 1
    .DW FxUseEffectLayerTwo  ; B6
    .DB $00, 1
    .DW FxUseEnemySprites  ; B7
    .DB $40, 1
    .DW FxUseEnemyMap  ; B8
    .DB $40, 1
    .DW FxBranchOnResult  ; B9
    .DB $00, 4
    .DW FxStopOnResult  ; BA
    .DB $00, 2
    .DW FxBranchOnSide  ; BB
    .DB $00, 4
    .DW FxCallOnSide  ; BC
    .DB $00, 0
    .DW FxBranchOnSecondResult  ; BD
    .DB $00, 3
    .DW FxFollowTrack  ; BE
    .DB $00, 4
    .DW FxAnchorLayer  ; BF
    .DB $00, 3
    .DW FxClearScroll  ; C0
    .DB $00, 2
    .DW FxShiftBg1  ; C1
    .DB $00, 3
    .DW FxShiftBg2  ; C2
    .DB $00, 3
    .DW FxShiftBg3  ; C3
    .DB $00, 3
    .DW FxStartTrajectory  ; C4
    .DB $00, 3
    .DW FxStepTrack  ; C5
    .DB $80, 1
    .DW FxStepTrack  ; C6
    .DB $00, 1
    .DW FxStepUpperArc  ; C7
    .DB $00, 1
    .DW FxStepLowerArc  ; C8
    .DB $00, 1
    .DW FxSetLineColorHdma  ; C9
    .DB $00, 3
    .DW FxLoadLineTargets  ; CA
    .DB $00, 3
    .DW FxApproachLineColors  ; CB
    .DB $00, 1
    .DW FxApproachLineColors  ; CC
    .DB $80, 1
    .DW FxRotateLineColors  ; CD
    .DB $00, 1
    .DW FxResetLayerState  ; CE
    .DB $00, 2
    .DW FxPrepareLayerB  ; CF
    .DB $40, 3
    .DW FxUploadLinearMap  ; D0
    .DB $00, 2
    .DW FxClearEffectMaps  ; D1
    .DB $00, 1
    .DW FxStartLineTransform  ; D2
    .DB $80, 2
    .DW FxOffsetLineTransform  ; D3
    .DB $00, 5
    .DW FxBuildScaleRows  ; D4
    .DB $80, 5
    .DW FxLoadLineColors  ; D5
    .DB $00, 3
    .DW FxSetShadowPair  ; D6
    .DB $00, 5
    .DW FxIntegrateScrollLines  ; D7
    .DB $00, 1
    .DW FxSetScrollHdma  ; D8
    .DB $00, 3
    .DW FxRepeatScrollCurve  ; D9
    .DB $00, 3
    .DW FxPrepareScrollSteps  ; DA
    .DB $00, 4
    .DW FxRotateScrollLines  ; DB
    .DB $00, 3
    .DW FxStepScrollCurve  ; DC
    .DB $00, 2
    .DW FxLoadWindowShape  ; DD
    .DB $00, 3
    .DW FxSetWindowHdma  ; DE
    .DB $00, 2
    .DW FxAnchorWindows  ; DF
    .DB $00, 2
    .DW FxPlotWindows  ; E0
    .DB $80, 2
    .DW FxPlotWindows  ; E1
    .DB $00, 2
    .DW FxAddWindowRadius  ; E2
    .DB $00, 3
    .DW FxAddWindowHeight  ; E3
    .DB $00, 3
    .DW FxPlotSelectedWindow  ; E4
    .DB $00, 2
    .DW FxCopyPartyFacing  ; E5
    .DB $01, 1
    .DW FxStartOtherTrajectory  ; E6
    .DB $00, 3
    .DW FxLoadWindowRecords  ; E7
    .DB $00, 4
    .DW FxDrawWindowRecords  ; E8
    .DB $80, 2
    .DW FxDrawWindowRecords  ; E9
    .DB $00, 2
    .DW FxOffsetWindowBytes  ; EA
    .DB $00, 3
    .DW FxOffsetWindowWords  ; EB
    .DB $00, 4
    .DW FxShiftFirstWindow  ; EC
    .DB $00, 3
    .DW FxShiftSecondWindow  ; ED
    .DB $00, 3
    .DW FxReturn  ; EE
    .DB $00, 1
    .DW FxOrbitScaled  ; EF
    .DB $80, 2
    .DW FxOrbitScaled  ; F0
    .DB $00, 2
    .DW FxPivotOnActor  ; F1
    .DB $00, 1
    .DW FxPivotOnTarget  ; F2
    .DB $00, 1
    .DW FxSetRadius  ; F3
    .DB $00, 2
    .DW FxSetAngle  ; F4
    .DB $00, 3
    .DW FxSetPhase  ; F5
    .DB $00, 3
    .DW FxAddRadius  ; F6
    .DB $00, 2
    .DW FxAddAngle  ; F7
    .DB $00, 3
    .DW FxAddPhase  ; F8
    .DB $00, 3
    .DW FxOrbit  ; F9
    .DB $80, 1
    .DW FxOrbit  ; FA
    .DB $00, 1
    .DW FxAdvanceOrbit  ; FB
    .DB $80, 4
    .DW FxOrbitTwoAngles  ; FC
    .DB $80, 2
    .DW FxShiftPivot  ; FD
    .DB $00, 3
    .DW FxSetPivot  ; FE
    .DB $00, 2
    .DW FxOrbitAlternate  ; FF
    .DB $00, 1
PresentationCommandsEnd:
.ENDS
