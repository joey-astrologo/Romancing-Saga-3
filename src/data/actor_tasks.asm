; Actor task byte * 2. No range check. Repeated entries share code.
.BANK 0 SLOT 0
.ORG $7022
.SECTION "ActorTickHandlers" FORCE
ActorTickHandlers:
    .DW TickActorWait  ; 00
    .DW TickWander  ; 01
    .DW TickActorWalk  ; 02
    .DW TickTimedTurn  ; 03
    .DW IgnoreActorTick  ; 04
    .DW IgnoreActorTick  ; 05
    .DW TickPursuit  ; 06
    .DW TickEvasion  ; 07
    .DW IgnoreActorTick  ; 08
    .DW IgnoreActorTick  ; 09
    .DW IgnoreActorTick  ; 0A
    .DW TickAnimatedWait  ; 0B
    .DW TickActorWalk  ; 0C
    .DW TickActorWalk  ; 0D
    .DW TickActorWalk  ; 0E
    .DW TickActorArc  ; 0F
    .DW TickWalkResetTimer  ; 10
    .DW TickActorArc  ; 11
    .DW TickActorArc  ; 12
    .DW TickActorWalk  ; 13
    .DW TickActorWalk  ; 14
    .DW IgnoreActorTick  ; 15
    .DW IgnoreActorTick  ; 16
    .DW TickVerticalPursuit  ; 17
    .DW TickHorizontalPursuit  ; 18
    .DW IgnoreActorTick  ; 19
    .DW TickWalkToCell  ; 1A
    .DW TickCameraTask  ; 1B
    .DW TickRandomPose  ; 1C
    .DW TickActorArc  ; 1D
    .DW TickActorArc  ; 1E
    .DW IgnoreActorTick  ; 1F
    .DW IgnoreActorTick  ; 20
    .DW IgnoreActorTick  ; 21
    .DW IgnoreActorTick  ; 22
    .DW IgnoreActorTick  ; 23
    .DW IgnoreActorTick  ; 24
    .DW IgnoreActorTick  ; 25
    .DW TickActorSplit  ; 26
    .DW TickSpecialPose  ; 27
    .DW IgnoreActorTick  ; 28
    .DW IgnoreActorTick  ; 29
    .DW IgnoreActorTick  ; 2A
    .DW TickAcceleratedWalk  ; 2B
    .DW TickLongWander  ; 2C
    .DW TickActorDependency  ; 2D
    .DW TickActorArc  ; 2E
    .DW IgnoreActorTick  ; 2F
    .DW TickWalkToCell  ; 30
    .DW TickTurningWalk  ; 31
    .DW IgnoreActorTick  ; 32
    .DW IgnoreActorTick  ; 33
    .DW IgnoreActorTick  ; 34
    .DW TickRetryWalk  ; 35
    .DW IgnoreActorTick  ; 36
    .DW TickWalkResetTimer  ; 37
    .DW TickWalkResetTimer  ; 38
    .DW TickWalkResetTimer  ; 39
    .DW IgnoreActorTick  ; 3A
    .DW TickFollowPrevious  ; 3B
    .DW TickRedirectableWander  ; 3C
    .DW TickActorWalk  ; 3D
    .DW TickAnimatedWait  ; 3E
    .DW TickActorWalk  ; 3F
    .DW TickLinkedAnimation  ; 40
    .DW IgnoreActorTick  ; 41
    .DW IgnoreActorTick  ; 42
    .DW IgnoreActorTick  ; 43
ActorTickHandlersEnd:
.ENDS

; Actor task byte * 2. No range check. Repeated entries share code.
.BANK 0 SLOT 0
.ORG $70AA
.SECTION "ActorStartHandlers" FORCE
ActorStartHandlers:
    .DW StartActorWait  ; 00
    .DW StartWander  ; 01
    .DW StartPackedWalk  ; 02
    .DW StartTimedTurn  ; 03
    .DW SetActorRadius  ; 04
    .DW SetActorBranch  ; 05
    .DW PursueLeader  ; 06
    .DW EvadeLeader  ; 07
    .DW SeekActorScript  ; 08
    .DW EnqueueActorAction  ; 09
    .DW SetScriptPace  ; 0A
    .DW StartActorWait  ; 0B
    .DW WalkHeadingGroupFour  ; 0C
    .DW WalkHeadingGroupEight  ; 0D
    .DW WalkHeadingGroupTwelve  ; 0E
    .DW StartDirectedArc  ; 0F
    .DW WalkFacingFixed  ; 10
    .DW StartDirectedShortArc  ; 11
    .DW StartStationaryArc  ; 12
    .DW WalkCurrentFacing  ; 13
    .DW WalkFacingFixed  ; 14
    .DW SetActorPose  ; 15
    .DW SwitchActorScript  ; 16
    .DW StartVerticalPursuit  ; 17
    .DW StartHorizontalPursuit  ; 18
    .DW ChangeActorKind  ; 19
    .DW WalkToCell  ; 1A
    .DW StartCameraTask  ; 1B
    .DW StartRandomPose  ; 1C
    .DW StartFacingArc  ; 1D
    .DW StartShortFacingArc  ; 1E
    .DW DisableActorCollision  ; 1F
    .DW ToggleArrivalPhase  ; 20
    .DW PlaceTaskActor  ; 21
    .DW FaceLeader  ; 22
    .DW FaceCell  ; 23
    .DW TurnActorRight  ; 24
    .DW TurnActorLeft  ; 25
    .DW StartActorSplit  ; 26
    .DW StartSpecialPose  ; 27
    .DW HideTaskActor  ; 28
    .DW ShowTaskActor  ; 29
    .DW EnableActorCollision  ; 2A
    .DW StartSpecialWalk  ; 2B
    .DW StartLongWander  ; 2C
    .DW StartActorWait  ; 2D
    .DW StartLayerArc  ; 2E
    .DW MarkActorRefresh  ; 2F
    .DW MergeWithLeader  ; 30
    .DW WalkCurrentFacing  ; 31
    .DW IncreaseActorPace  ; 32
    .DW DecreaseActorPace  ; 33
    .DW SetActorLayerBits  ; 34
    .DW StartRetryWalk  ; 35
    .DW FaceActor  ; 36
    .DW StrafeGroupFour  ; 37
    .DW StrafeGroupEight  ; 38
    .DW StrafeGroupTwelve  ; 39
    .DW RemoveTaskActor  ; 3A
    .DW IgnoreActorTask  ; 3B
    .DW StartWander  ; 3C
    .DW StartPackedWalk  ; 3D
    .DW StartRandomWait  ; 3E
    .DW StartPackedWalk  ; 3F
    .DW IgnoreActorTick  ; 40
    .DW BindActorEvent  ; 41
    .DW RaiseActorLayer  ; 42
    .DW LowerActorLayer  ; 43
ActorStartHandlersEnd:
.ENDS

; Input direction order north, south, west, east. The two
; permutations are inverses. The result is a facing, not an angle.
.BANK 0 SLOT 0
.ORG $6500
.SECTION "ActorTurns" FORCE
ActorTurns:
ActorTurnsLeft:
    .DB 2, 3, 1, 0
ActorTurnsRight:
    .DB 3, 2, 0, 1
ActorTurnsEnd:
.ENDS
