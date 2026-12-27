.BANK 3 SLOT 0
.ORG $5792
.SECTION "ArmyScriptHandlers" FORCE
ArmyScriptHandlers:
    .DW ArmyIssueEnemySlot               ; 00
    .DW ArmyIfGroupEqual                 ; 01
    .DW ArmyIfGroupMask                  ; 02
    .DW ArmyIfProductBelow               ; 03
    .DW ArmyGoTo                         ; 04
    .DW ArmyIfProductsEqual              ; 05
    .DW ArmyArmTimer                     ; 06
    .DW ArmyIfTimerElapsed               ; 07
    .DW ArmyIfPartyAverageBelow          ; 08
    .DW ArmyIfPartyAverageAtLeast        ; 09
    .DW ArmyIfEnemyAverageBelow          ; 0A
    .DW ArmyIfEnemyAverageAtLeast        ; 0B
    .DW ArmyIfPartyLeaderCode            ; 0C
    .DW ArmyIfEnemyLeaderCode            ; 0D
    .DW ArmyBranchPartyDirection         ; 0E
    .DW ArmyBranchEnemyDirection         ; 0F
    .DW ArmySetRegisterBits              ; 10
    .DW ArmyClearRegisterBits            ; 11
    .DW ArmyIfRegisterEquals             ; 12
    .DW ArmyIfRegisterContains           ; 13
    .DW ArmyIfRollBelow                  ; 14
    .DW ArmyIfPartyOrder                 ; 15
    .DW ArmyIfEnemyOrder                 ; 16
    .DW ArmyIfPartyOrderFlag             ; 17
    .DW ArmyIfEnemyOrderFlag             ; 18
    .DW ArmyIfPartyHasOrder              ; 19
    .DW ArmyIfEnemyHasOrder              ; 1A
    .DW ArmyWriteRegister                ; 1B
    .DW ArmyIfPartyMappedOrder           ; 1C
    .DW ArmyIfEnemyMappedOrder           ; 1D
    .DW ArmyIfMetricBelow                ; 1E
    .DW ArmyIfMetricAtLeast              ; 1F
    .DW ArmyIfMetricEqual                ; 20
    .DW ArmyReadLeaderField              ; 21
    .DW ArmyCall                         ; 22
    .DW ArmyReadProperty                 ; 23
    .DW ArmySetMessagePair               ; 24
    .DW ArmyRefreshMessage               ; 25
    .DW ArmyIfOrderChanged               ; 26
    .DW ArmyIfPartyLeaderAtLeast         ; 27
    .DW ArmyIfEnemyLeaderAtLeast         ; 28
    .DW ArmyIfNoPartyLeader              ; 29
    .DW ArmyIfEnemyUnitFlag              ; 2A
    .DW ArmyTestEnemyEmpty               ; 2B
    .DW ArmyTestPartyEmpty               ; 2C
    .DW ArmyTestEnemyGroups              ; 2D
    .DW ArmyTestPartyGroups              ; 2E
    .DW ArmyTestEnemyOrderFive           ; 2F
    .DW ArmyTestPartyOrderFive           ; 30
    .DW ArmyCompareStrength              ; 31
    .DW ArmyIfNoEnemyLeader              ; 32
    .DW ArmySaveEnemyCounter             ; 33
    .DW ArmySavePartyCounter             ; 34
    .DW ArmyIfEnemyTypeAtMost            ; 35
    .DW ArmyIfPartyTypeAtMost            ; 36
    .DW ArmyIfConditions                 ; 37
    .DW ArmyReturnBits                   ; 38
    .DW ArmyIfUndecided                  ; 39
    .DW ArmySetPendingByte               ; 3A
    .DW ArmyIfLeaderID                   ; 3B
    .DW ArmyIfMemberID                   ; 3C
    .DW ArmyLearnOrder                   ; 3D
    .DW ArmyMessageClear                 ; 3E
    .DW ArmyMessageSet                   ; 3F
    .DW ArmyRunLeaderService             ; 40
    .DW ArmyIncrementRegister            ; 41
    .DW ArmyIfEnemyLocked                ; 42
    .DW ArmyNestedEncounter              ; 43
    .DW ArmyClearPersistentBit           ; 44
    .DW ArmySetPersistentBit             ; 45
    .DW ArmyIfResultBits                 ; 46
    .DW ArmyIssuePartySlot               ; 47
    .DW ArmyIfWordCE                     ; 48
    .DW ArmySetParameter68               ; 49
    .DW ArmyWaitAndMessage               ; 4A
    .DW ArmySetParameter66               ; 4B
    .DW ArmySetParameter64               ; 4C
    .DW ArmyCompareLiteral               ; 4D
    .DW ArmyCompareBelow                 ; 4E
    .DW ArmyIssueEnemyOrder              ; 4F
    .DW ArmyIssuePartyOrder              ; 50
    .DW ArmySetEnemyLeader               ; 51
    .DW ArmyRepeatMessage                ; 52
    .DW ArmySetState                     ; 53
    .DW ArmyIfPersistentBit              ; 54
    .DW ArmyIfEnemySlot                  ; 55
    .DW ArmyIfTimerWord                  ; 56
    .DW ArmyStartCountdown               ; 57
    .DW ArmyDisplayAndWait               ; 58
    .DW ArmyDisplay32B3                  ; 59
    .DW ArmyDisplay325C                  ; 5A
    .DW ArmyRefresh3287                  ; 5B
    .DW ArmyRecount                      ; 5C
    .DW ArmyReplaceTimer                 ; 5D
    .DW ArmyMoveEnemyMarker              ; 5E
    .DW ArmyClosingMessage               ; 5F
ArmyScriptHandlersEnd:
.ENDS

.BANK 3 SLOT 0
.ORG $58E1
.SECTION "ArmyGroupOffsets" FORCE
ArmyGroupOffsets:
    .DW $0000                            ; 00 group offset
    .DW $0013                            ; 01 group offset
    .DW $0026                            ; 02 group offset
    .DW $0039                            ; 03 group offset
    .DW $004C                            ; 04 group offset
    .DW $005F                            ; 05 group offset
    .DW $0072                            ; 06 group offset
    .DW $0085                            ; 07 group offset
    .DW $0098                            ; 08 group offset
    .DW $00AB                            ; 09 group offset
    .DW $00BE                            ; 0A group offset
    .DW $00D1                            ; 0B group offset
    .DW $00E4                            ; 0C group offset
    .DW $00F7                            ; 0D group offset
    .DW $010A                            ; 0E group offset
    .DW $011D                            ; 0F group offset
ArmyGroupOffsetsEnd:
.ENDS

.BANK 3 SLOT 0
.ORG $5D92
.SECTION "ArmyLeaderFields" FORCE
ArmyLeaderFields:
    .DW $0600                            ; 00 party field 06
    .DW $0700                            ; 01 party field 07
    .DW $0800                            ; 02 party field 08
    .DW $0900                            ; 03 party field 09
    .DW $1100                            ; 04 party field 11
    .DW $FF00                            ; 05 party field FF
    .DW $0601                            ; 06 enemy field 06
    .DW $0701                            ; 07 enemy field 07
    .DW $0801                            ; 08 enemy field 08
    .DW $0901                            ; 09 enemy field 09
    .DW $1101                            ; 0A enemy field 11
    .DW $FF01                            ; 0B enemy field FF
ArmyLeaderFieldsEnd:
.ENDS

.BANK 3 SLOT 0
.ORG $5DDC
.SECTION "ArmyPropertyHandlers" FORCE
ArmyPropertyHandlers:
    .DW ArmyPartyGroupCount              ; 00
    .DW ArmyEnemyGroupCount              ; 01
    .DW ArmySecondEnemyAverage           ; 02
    .DW ArmyCurrentPartyOrder            ; 03
    .DW ArmyEnemyLeaderByte              ; 04
ArmyPropertyHandlersEnd:
.ENDS
