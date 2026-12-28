; If the actor has byte six bit 80 replace action 83 with 91.
.BANK 2 SLOT 0
.ORG $A6E7
.SECTION "SubstituteConditionAction" FORCE
SubstituteConditionAction:
    jsr.w IsSideCommand
    beq SubstituteConditionActionAt27
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne SubstituteConditionActionAt27
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$80
    beq SubstituteConditionActionAt27
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$83
    bne SubstituteConditionActionAt27
    lda.b #$91
    sta (battleCommand),y
    jsr.w LocateBattleAction
SubstituteConditionActionAt27:
    rts
SubstituteConditionActionEnd:
.ENDS

; Check eligibility before searching for a new technique.
.BANK 2 SLOT 0
.ORG $A70F
.SECTION "TryTechniqueSpark" FORCE
TryTechniqueSpark:
    jsr.w CanSparkTechnique
    bne TryTechniqueSparkAt08
    jsr.w SearchTechniqueSparks
TryTechniqueSparkAt08:
    rts
TryTechniqueSparkEnd:
.ENDS

; Require a party actor outside the guest slot, eligible action flags
; and a suitable target and command state.
.BANK 2 SLOT 0
.ORG $A718
.SECTION "CanSparkTechnique" FORCE
CanSparkTechnique:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne CanSparkTechniqueAt3F
    cmp.w wBattleGuestSlot
    beq CanSparkTechniqueAt3F
    ldy.w #$0006
    lda [battleData],y
    bit.b #$80
    beq CanSparkTechniqueAt3F
    jsr.w IsSideCommand
    beq CanSparkTechniqueAt41
    lda.b battleActionBits
    bit.b #$11
    bne CanSparkTechniqueAt3F
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$0F
    bne CanSparkTechniqueAt3F
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    beq CanSparkTechniqueAt3F
    lda.w wBattleRequest
    bit.b #$02
    bne CanSparkTechniqueAt3F
    lda.b #$00
    bra CanSparkTechniqueAt41
CanSparkTechniqueAt3F:
    lda.b #$FF
CanSparkTechniqueAt41:
    rts
CanSparkTechniqueEnd:
.ENDS

; Search FE:3A4B by current action. Check learning bits, weapon,
; aptitude, difficulty and room before replacing the action.
.BANK 2 SLOT 0
.ORG $A75A
.SECTION "SearchTechniqueSparks" FORCE
SearchTechniqueSparks:
    ldx.w #$3A4B
    stx.b battleAlternate
    lda.b #$FE
    sta.b battleAlternateBank
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleWorkA
SearchTechniqueSparksLoop10:
    ldy.w #$0000
    lda [battleAlternate],y
    cmp.b battleWorkA
    beq SearchTechniqueSparksAt30
    ldy.w #$0001
    lda [battleAlternate],y
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.w #$0002
    adc.b battleAlternate
    sta.b battleAlternate
    sep #$20
    bra SearchTechniqueSparksLoop10
SearchTechniqueSparksAt30:
    ldy.w #$0001
    lda [battleAlternate],y
    ldx.b battleAlternate
    inx
    inx
    stx.b battleAlternate
SearchTechniqueSparksLoop3B:
    pha
    ldy.w #$0000
    lda [battleAlternate],y
    sta.b battleActionID
    sta.b battleRandomLow
    jsl.l HasBattleTechnique
    bne SearchTechniqueSparksAtB7
    ldx.w #$F50A
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w TestBattleBit
    bne SearchTechniqueSparksAtB7
    jsr.w CheckSparkWeapon
    bne SearchTechniqueSparksAtB7
    ldy.w #$0001
    lda [battleAlternate],y
    sta.b battleDifficulty
    ldy.w #$0033
    lda (battleTarget),y
    sta.b battleEnemyLevel
    jsr.w CheckTechniqueAptitude
    bne SearchTechniqueSparksAt7A
    stz.b battlePointBias
    jsr.w RollRareSpark
    beq SearchTechniqueSparksAt8B
    bra SearchTechniqueSparksAtB7
SearchTechniqueSparksAt7A:
    jsr.w IsWeaponSpecialist
    beq SearchTechniqueSparksAt84
    ldy.w #$001D
    lda (battleActor),y
SearchTechniqueSparksAt84:
    sta.b battlePointBias
    jsr.w RollFavoredSpark
    bne SearchTechniqueSparksAtB7
SearchTechniqueSparksAt8B:
    ldx.b battleSlot
    phx
    ldx.b battleAlternate
    phx
    lda.b battleAlternateBank
    pha
    ldx.b battleCommand
    stx.b battleSlot
    jsr.w LocateAlternateAction
    ldy.w #$0008
    lda [battleAlternate],y
    sta.b battleWorkA
    pla
    sta.b battleAlternateBank
    plx
    stx.b battleAlternate
    plx
    stx.b battleSlot
    lda.b battleWorkA
    bit.b #$20
    bne SearchTechniqueSparksAtC4
    jsl.l CheckBattleTechniqueSpace
    beq SearchTechniqueSparksAtC4
SearchTechniqueSparksAtB7:
    ldx.b battleAlternate
    inx
    inx
    stx.b battleAlternate
    pla
    dec a
    beq SearchTechniqueSparksAt100
    jmp.w SearchTechniqueSparksLoop3B
SearchTechniqueSparksAtC4:
    pla
    ldy.w #$0006
    lda.b #$80
    sta (battleCommand),y
    ldy.w #$0008
    lda.b battleActionID
    sta (battleCommand),y
    ldy.w #$0005
    lda [battleData],y
    sta.w wBattleOldTargetFlags
    jsr.w LocateBattleAction
    ldy.w #$0008
    lda [battleData],y
    bit.b #$20
    beq SearchTechniqueSparksAtF9
    lda.b battleActionID
    sta.b battleRandomLow
    ldx.w #$F50A
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w SetBattleBit
    bra SearchTechniqueSparksAtFD
SearchTechniqueSparksAtF9:
    jsl.l LearnBattleTechnique
SearchTechniqueSparksAtFD:
    jsr.w RefreshSparkTarget
SearchTechniqueSparksAt100:
    rts
SearchTechniqueSparksEnd:
.ENDS

; Test the bit from actor byte 36 in the FE:353F aptitude word.
.BANK 2 SLOT 0
.ORG $A85B
.SECTION "CheckTechniqueAptitude" FORCE
CheckTechniqueAptitude:
    ldx.w #$0001
    stx.b battleWorkWord
    ldy.w #$0036
    lda (battleActor),y
    beq CheckTechniqueAptitudeAt15
CheckTechniqueAptitudeLoop0C:
    rep #$20
    asl.b battleWorkWord
    sep #$20
    dec a
    bne CheckTechniqueAptitudeLoop0C
CheckTechniqueAptitudeAt15:
    lda.b battleActionID
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FE353F,x
    bit.b battleWorkWord
    sep #$20
    rts
CheckTechniqueAptitudeEnd:
.ENDS

; For weapon-specific actions require a matching ID and weapon pair
; in the terminated list at FE:394B.
.BANK 2 SLOT 0
.ORG $A882
.SECTION "CheckSparkWeapon" FORCE
CheckSparkWeapon:
    ldx.b battleAlternate
    phx
    lda.b battleAlternateBank
    pha
    ldx.b battleCommand
    stx.b battleSlot
    jsr.w LocateAlternateAction
    ldy.w #$0008
    lda [battleAlternate],y
    bit.b #$20
    beq CheckSparkWeaponAt3B
    ldx.w #$0000
CheckSparkWeaponLoop19:
    lda.l $FE394B,x
    cmp.b #$FF
    beq CheckSparkWeaponAt31
    cmp.b battleActionID
    bne CheckSparkWeaponAt2D
    lda.l $FE394C,x
    cmp.b battleWeapon
    beq CheckSparkWeaponAt3B
CheckSparkWeaponAt2D:
    inx
    inx
    bra CheckSparkWeaponLoop19
CheckSparkWeaponAt31:
    pla
    sta.b battleAlternateBank
    plx
    stx.b battleAlternate
    lda.b #$FF
    bra CheckSparkWeaponAt43
CheckSparkWeaponAt3B:
    pla
    sta.b battleAlternateBank
    plx
    stx.b battleAlternate
    lda.b #$00
CheckSparkWeaponAt43:
    rts
CheckSparkWeaponEnd:
.ENDS

; When the ID is listed, set its pending bit and save the command
; pointer. A duplicate pending action returns FF.
.BANK 2 SLOT 0
.ORG $A8C6
.SECTION "QueueLearnedEffect" FORCE
QueueLearnedEffect:
    lda.b #$80
    sta.b battleWorkA
    ldx.w #$0000
QueueLearnedEffectLoop07:
    lda.l DeferredActions,x
    cmp.b #$FF
    beq QueueLearnedEffectAt37
    cmp.b battleActionID
    beq QueueLearnedEffectAt18
    lsr.b battleWorkA
    inx
    bra QueueLearnedEffectLoop07
QueueLearnedEffectAt18:
    lda.b battleDeferredMask
    bit.b battleWorkA
    bne QueueLearnedEffectAt3B
    ora.b battleWorkA
    sta.b battleDeferredMask
    rep #$20
    txa
    asl a
    tax
    lda.b battleCommand
    sta.w wBattleDeferred,x
    sep #$20
    jsr.w ShowSparkCue
    lda.b battleActionBits
    ora.b #$20
    sta.b battleActionBits
QueueLearnedEffectAt37:
    lda.b #$00
    bra QueueLearnedEffectAt3D
QueueLearnedEffectAt3B:
    lda.b #$FF
QueueLearnedEffectAt3D:
    rts
QueueLearnedEffectEnd:
.ENDS

; Resolve self, side or new individual targeting after a spark.
.BANK 2 SLOT 0
.ORG $A906
.SECTION "RefreshSparkTarget" FORCE
RefreshSparkTarget:
    ldy.w #$0005
    lda [battleData],y
    and.b #$3E
    cmp.b #$00
    bne RefreshSparkTargetAt1A
    ldy.w #$0000
    lda (battleCommand),y
    ldy.w #$0005
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    bra RefreshSparkTargetAt41
RefreshSparkTargetAt1A:
    cmp.b #$26
    beq RefreshSparkTargetAt22
    cmp.b #$22
    bne RefreshSparkTargetAt31
RefreshSparkTargetAt22:
    ldy.w #$0000
    lda (battleCommand),y
    and.b #$80
    ldy.w #$0005
    sta (battleCommand),y
    jsr.w LocateCommandTarget
RefreshSparkTargetAt31:
    cmp.b #$24
    beq RefreshSparkTargetAt41
    lda.w wBattleOldTargetFlags
    and.b #$3E
    cmp.b #$24
    bne RefreshSparkTargetAt41
    jsr.w RetargetCommand
RefreshSparkTargetAt41:
    rts
RefreshSparkTargetEnd:
.ENDS

; Test scenario, avoidance, form and counter reactions.
; An interception clears packet effect bit seven and returns FF.
.BANK 2 SLOT 0
.ORG $A96F
.SECTION "CheckBattleInterception" FORCE
CheckBattleInterception:
    lda.b battleOrderFlags
    bit.b #$40
    bne CheckBattleInterceptionAt43
    jsr.w InterceptScenarioAttack
    bne CheckBattleInterceptionAt37
    jsl.l TestActionImmunity
    bne CheckBattleInterceptionAt37
    jsl.l TestTargetSideLock
    bne CheckBattleInterceptionAt43
    lda.b battleEffectFlags
    bit.b #$30
    bne CheckBattleInterceptionAt43
    jsr.w TryBattleEvasion
    bne CheckBattleInterceptionAt37
    lda.b battleEffectFlags
    bit.b #$70
    bne CheckBattleInterceptionAt43
    jsr.w TestProtectiveForm
    bne CheckBattleInterceptionAt37
    jsr.w TryCommandCounter
    bne CheckBattleInterceptionAt37
    jsr.w TestSpecialCombinationCounter
    beq CheckBattleInterceptionAt43
CheckBattleInterceptionAt37:
    lda.w wBattlePacketEffect
    and.b #$7F
    sta.w wBattlePacketEffect
    lda.b #$FF
    bra CheckBattleInterceptionAt45
CheckBattleInterceptionAt43:
    lda.b #$00
CheckBattleInterceptionAt45:
    rts
CheckBattleInterceptionEnd:
.ENDS

; Scenario 19 can trigger a physical counter after three local checks.
.BANK 2 SLOT 0
.ORG $A9B5
.SECTION "InterceptScenarioAttack" FORCE
InterceptScenarioAttack:
    lda.w wBattleScenario
    cmp.b #$19
    bne InterceptScenarioAttackAt23
    jsl.l TestBattleLeaderTarget
    beq InterceptScenarioAttackAt23
    jsr.w AddInterceptMember
    jsr.w ShowInterceptMember
    jsr.w PrepareInterceptCounter
    jsr.w ResolvePhysicalCounter
    lda.b battleWindowFlags
    ora.b #$01
    sta.b battleWindowFlags
    lda.b #$FF
    bra InterceptScenarioAttackAt25
InterceptScenarioAttackAt23:
    lda.b #$00
InterceptScenarioAttackAt25:
    rts
InterceptScenarioAttackEnd:
.ENDS

; When the special combination flag is set, inspect an enemy attack
; against the party side command for the reaction mask.
.BANK 2 SLOT 0
.ORG $A9DB
.SECTION "TestSpecialCombinationCounter" FORCE
TestSpecialCombinationCounter:
    lda.b battleActionBits
    bit.b #$04
    beq TestSpecialCombinationCounterAt38
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    beq TestSpecialCombinationCounterAt36
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne TestSpecialCombinationCounterAt36
    sta.b battleCommandSide
    jsr.w LocateSideCommand
    ldy.w #$0005
    lda (battleSlot),y
    and.b #$7F
    cmp.b #$0B
    bne TestSpecialCombinationCounterAt36
    ldy.w #$0006
    lda [battleData],y
    bit.b #$04
    beq TestSpecialCombinationCounterAt38
    jsr.w RollCombinationCounter
    bra TestSpecialCombinationCounterAt38
TestSpecialCombinationCounterAt36:
    lda.b #$00
TestSpecialCombinationCounterAt38:
    rts
TestSpecialCombinationCounterEnd:
.ENDS

; Require a hostile action with a linked evasion ID at offset 0E.
; A successful avoidance marks result bit 0400.
.BANK 2 SLOT 0
.ORG $AA14
.SECTION "TryBattleEvasion" FORCE
TryBattleEvasion:
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne TryBattleEvasionAt7B
    cmp.w wBattleGuestSlot
    beq TryBattleEvasionAt7B
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    beq TryBattleEvasionAt7B
    ldy.w #$0006
    lda [battleData],y
    bit.b #$08
    beq TryBattleEvasionAt7B
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$F8
    bne TryBattleEvasionAt7B
    ldy.w #$000E
    lda [battleData],y
    cmp.b #$FF
    beq TryBattleEvasionAt7B
    sta.b battleActionID
    jsl.l HasTargetTechnique
    bne TryBattleEvasionAt3F
    jsr.w CanLearnEvasion
    beq TryBattleEvasionAt7B
TryBattleEvasionAt3F:
    jsr.w LocateTargetCommand
    jsr.w LocateAlternateAction
    ldy.w #$000D
    lda [battleAlternate],y
    sta.b battleRandomLow
    lda.l $FE3177
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    lsr a
    lsr a
    sep #$20
    sta.b battleAvoidCost
    ldy.w #$0000
    lda (battleSlot),y
    sta.b battleAvoidActor
    jsr.w QueueTechniqueMastery
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0400
    sta (battleResult),y
    sep #$20
    lda.b #$FF
    bra TryBattleEvasionAt7D
TryBattleEvasionAt7B:
    lda.b #$00
TryBattleEvasionAt7D:
    rts
TryBattleEvasionEnd:
.ENDS

; Check the target condition, room and the learned bit before rolling.
.BANK 2 SLOT 0
.ORG $AA92
.SECTION "CanLearnEvasion" FORCE
CanLearnEvasion:
    ldy.w #$0006
    lda (battleTarget),y
    bit.b #$0F
    bne CanLearnEvasionAt26
    jsl.l CheckTargetTechniqueSpace
    bne CanLearnEvasionAt26
    lda.b battleActionID
    sta.b battleRandomLow
    ldx.w #$F50A
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w TestBattleBit
    bne CanLearnEvasionAt26
    jsr.w LearnBattleEvasion
    bra CanLearnEvasionAt28
CanLearnEvasionAt26:
    lda.b #$00
CanLearnEvasionAt28:
    rts
CanLearnEvasionEnd:
.ENDS

; Compare FE:3D4B difficulty and attacker level, then install
; the evasion on the target while preserving the actor pointer.
.BANK 2 SLOT 0
.ORG $AABB
.SECTION "LearnBattleEvasion" FORCE
LearnBattleEvasion:
    lda.b #$00
    xba
    ldy.w #$0008
    lda (battleCommand),y
    tax
    lda.l $FE3D4B,x
    sta.b battleDifficulty
    ldy.w #$0033
    lda (battleActor),y
    sta.b battleEnemyLevel
    stz.b battlePointBias
    jsr.w RollTechniqueDifficulty
    bne LearnBattleEvasionAt3F
    ldx.b battleCommand
    phx
    jsr.w LocateTargetCommand
    ldx.b battleSlot
    stx.b battleCommand
    jsr.w ShowSparkCue
    plx
    stx.b battleCommand
    ldx.b battleActor
    phx
    ldx.b battleTarget
    stx.b battleActor
    jsl.l LearnBattleTechnique
    plx
    stx.b battleActor
    lda.b #$FF
    bra LearnBattleEvasionAt41
LearnBattleEvasionAt3F:
    lda.b #$00
LearnBattleEvasionAt41:
    rts
LearnBattleEvasionEnd:
.ENDS

; Resolve temporary form bits and action compatibility.
; Two forms additionally require matching environment bits.
.BANK 2 SLOT 0
.ORG $AAFD
.SECTION "TestProtectiveForm" FORCE
TestProtectiveForm:
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$80
    bne TestProtectiveFormAt16
    ldy.w #$0008
    lda (battleTarget),y
    bit.b #$3F
    bne TestProtectiveFormAt16
    jsl.l ApplyTargetProtection
TestProtectiveFormAt16:
    ldy.w #$0008
    lda (battleTarget),y
    bit.b #$3F
    beq TestProtectiveFormAt94
    ldy.w #$0006
    lda [battleData],y
    bit.b #$40
    beq TestProtectiveFormAt94
    jsr.w RollFormReaction
    beq TestProtectiveFormAt94
    ldy.w #$0008
    lda (battleTarget),y
    bit.b #$10
    beq TestProtectiveFormAt4E
    lda.b battleEnvironment
    and.b #$38
    cmp.b #$08
    bne TestProtectiveFormAt94
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0100
    sta (battleResult),y
    sep #$20
    bra TestProtectiveFormAt90
TestProtectiveFormAt4E:
    bit.b #$04
    beq TestProtectiveFormAt6A
    lda.b battleEnvironment
    and.b #$38
    cmp.b #$20
    bne TestProtectiveFormAt94
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0200
    sta (battleResult),y
    sep #$20
    bra TestProtectiveFormAt90
TestProtectiveFormAt6A:
    bit.b #$08
    beq TestProtectiveFormAt7E
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0080
    sta (battleResult),y
    sep #$20
    bra TestProtectiveFormAt90
TestProtectiveFormAt7E:
    bit.b #$20
    beq TestProtectiveFormAt94
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0040
    sta (battleResult),y
    sep #$20
TestProtectiveFormAt90:
    lda.b #$FF
    bra TestProtectiveFormAt96
TestProtectiveFormAt94:
    lda.b #$00
TestProtectiveFormAt96:
    rts
TestProtectiveFormEnd:
.ENDS

; Check the remaining two form bits after the attack. Nested or
; multi-stage effects suppress this reaction.
.BANK 2 SLOT 0
.ORG $AB94
.SECTION "TryFormCounter" FORCE
TryFormCounter:
    lda.b battleEffectFlags
    bit.b #$70
    bne TryFormCounterAt48
    ldy.w #$0008
    lda (battleTarget),y
    bit.b #$3F
    bne TryFormCounterAt13
    jsl.l ApplyTargetProtection
TryFormCounterAt13:
    ldy.w #$0008
    lda (battleTarget),y
    bit.b #$03
    beq TryFormCounterAt48
    ldy.w #$0006
    lda [battleData],y
    bit.b #$10
    beq TryFormCounterAt48
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$C0
    bne TryFormCounterAt48
    ldy.w #$0007
    lda (battleTarget),y
    bit.b #$84
    bne TryFormCounterAt48
    ldy.w #$000B
    lda (battleResult),y
    bit.b #$80
    bne TryFormCounterAt48
    jsr.w RollFormReaction
    beq TryFormCounterAt48
    jsr.w ResolveFormCounter
TryFormCounterAt48:
    rts
TryFormCounterEnd:
.ENDS

; Require all incoming attribute bits covered by the form mask.
; Thresholds at least 100 always succeed.
.BANK 2 SLOT 0
.ORG $ABDD
.SECTION "RollFormReaction" FORCE
RollFormReaction:
    jsr.w LocateTargetCommand
    jsr.w LocateFormReaction
    ldy.w #$0003
    lda [battleAlternate],y
    sta.b battleWorkA
    ldy.w #$0004
    lda [battleData],y
    bit.b battleWorkA
    beq RollFormReactionAt34
    sta.b battleWorkB
    lda.b battleWorkA
    eor.b #$FF
    and.b battleWorkB
    bne RollFormReactionAt34
    ldy.w #$0000
    lda [battleAlternate],y
    cmp.b #$64
    bcs RollFormReactionAt38
    sta.b battleWorkA
    jsr.w RollBattlePercent
    cmp.b battleWorkA
    beq RollFormReactionAt38
    bcc RollFormReactionAt38
RollFormReactionAt34:
    lda.b #$00
    bra RollFormReactionAt3A
RollFormReactionAt38:
    lda.b #$FF
RollFormReactionAt3A:
    rts
RollFormReactionEnd:
.ENDS

; Find the lowest active form bit and resolve its corresponding action.
.BANK 2 SLOT 0
.ORG $AC18
.SECTION "LocateFormReaction" FORCE
LocateFormReaction:
    ldy.w #$0008
    lda (battleTarget),y
    and.b #$3F
    sta.b battleWorkA
    ldx.w #$0000
LocateFormReactionLoop0C:
    lsr.b battleWorkA
    bcs LocateFormReactionAt13
    inx
    bra LocateFormReactionLoop0C
LocateFormReactionAt13:
    lda.l FormReactions,x
    sta.b battleActionID
    jsr.w LocateAlternateAction
    rts
LocateFormReactionEnd:
.ENDS
