; Check overrides and exclusion list before normal action selection.
; AA..D3 switch to command bank 1. Target FF still needs selection.
.BANK 2 SLOT 0
.ORG $56D9
.SECTION "ChooseEnemyAction" FORCE
ChooseEnemyAction:
    jsr.w CheckEnemyOverride
    bne CheckEnemyActionBank
    jsr.w CheckEnemyExclusion
    bne DoneEnemyAction
    jsr.w ChooseEnemyActionPage
    jsr.w ChooseEnemyActionSlot
CheckEnemyActionBank:
    jsr.w ValidateEnemyAction
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$AA
    bcc UseEnemyBankZero
    cmp.b #$D4
    bcs UseEnemyBankZero
    ldy.w #$0007
    lda.b #$01
    sta (battleCommand),y
    jsr.w EncodeSpellSchool
    bra CheckEnemyTarget
UseEnemyBankZero:
    ldy.w #$0007
    lda.b #$00
    sta (battleCommand),y
CheckEnemyTarget:
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$0D
    beq DoneEnemyAction
    jsr.w SetImplicitEnemyTarget
    beq DoneEnemyAction
    jsr.w TryEnemyTargetRules
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$FF
    bne DoneEnemyAction
    jsl.l SetEnemyCommandSide
    jsr.w RetargetCommand
DoneEnemyAction:
    rts
ChooseEnemyActionEnd:
.ENDS

; Flag 04 enables a five-entry skip list. Match sets target 0D.
.BANK 2 SLOT 0
.ORG $572E
.SECTION "CheckEnemyExclusion" FORCE
CheckEnemyExclusion:
    lda.b $1F
    bit.b #$04
    beq EndEnemyExclusion
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battleWorkA
    ldx.w #$0000
NextExcludedActor:
    lda.w $163C,x
    cmp.b #$FF
    beq AdvanceExclusion
    cmp.b battleWorkA
    beq ExcludeEnemyTurn
AdvanceExclusion:
    inx
    cpx.w #$0005
    bne NextExcludedActor
    lda.b #$00
    bra EndEnemyExclusion
ExcludeEnemyTurn:
    ldy.w #$0005
    lda.b #$0D
    sta (battleCommand),y
    lda.b #$FF
EndEnemyExclusion:
    rts
CheckEnemyExclusionEnd:
.ENDS

; Try the high five bits of data byte 9 from left to right.
; Each candidate rule has a fresh five-byte FF workspace.
; Stop on the first non-FF target.
.BANK 2 SLOT 0
.ORG $575D
.SECTION "TryEnemyTargetRules" FORCE
TryEnemyTargetRules:
    ldx.b battleActor
    phx
    jsr.w LocateBattleAction
    jsr.w CheckTargetRuleRoll
    beq EndTargetRules
    ldy.w #$0009
    lda [battleData],y
    beq EndTargetRules
    sta.b battleWorkA
    ldx.w #$0000
ShiftTargetRule:
    asl.b battleWorkA
    bcs ApplyTargetRule
AdvanceTargetRule:
    inx
    inx
    cpx.w #$000A
    bne ShiftTargetRule
    bra EndTargetRules
ApplyTargetRule:
    lda.b #$FF
    sta.w $1534
    sta.w $1535
    sta.w $1536
    sta.w $1537
    sta.w $1538
    lda.b battleWorkA
    pha
    phx
    jsr (EnemyTargetRules,x)
    plx
    pla
    sta.b battleWorkA
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$FF
    beq AdvanceTargetRule
EndTargetRules:
    plx
    stx.b battleActor
    rts
TryEnemyTargetRulesEnd:
.ENDS

; Data flag 02 means same side. Return the actor base and count
; with bit 7 set for the enemy list.
.BANK 2 SLOT 0
.ORG $59A8
.SECTION "SelectTargetSide" FORCE
SelectTargetSide:
    ldy.w #$0005
    lda [battleData],y
    bit.b #$02
    beq SelectOpposingSide
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    beq UsePartyTargets
    bra UseEnemyTargets
SelectOpposingSide:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    beq UseEnemyTargets
    bra UsePartyTargets
UsePartyTargets:
    ldx.w #$2280
    lda.b battlePartySize
    ora.b #$00
    bra StoreTargetCount
UseEnemyTargets:
    ldx.w #$2000
    lda.b battleEnemyCount
    ora.b #$80
StoreTargetCount:
    sta.b $F4
    stx.b battleActor
    rts
SelectTargetSideEnd:
.ENDS

; Compare status low pair against 0..3. Pair 3 skips the draw.
.BANK 2 SLOT 0
.ORG $59DC
.SECTION "CheckTargetRuleRoll" FORCE
CheckTargetRuleRoll:
    ldy.w #$0007
    lda (battleActor),y
    and.b #$03
    cmp.b #$03
    beq AllowTargetRule
    sta.b battleWorkA
    stz.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    cmp.b battleWorkA
    bcc AllowTargetRule
    lda.b #$00
    bra EndTargetRuleRoll
AllowTargetRule:
    lda.b #$FF
EndTargetRuleRoll:
    rts
CheckTargetRuleRollEnd:
.ENDS

; Select page 0 or 8. Compare the 1..8 roll against the weight
; indexed by the low five bits of enemy byte 0B.
.BANK 2 SLOT 0
.ORG $59FF
.SECTION "ChooseEnemyActionPage" FORCE
ChooseEnemyActionPage:
    ldy.w #$0000
    lda (battleResult),y
    bit.b #$80
    bne RollEnemyPage
    jsr.w RollBattleBit
    bne RollEnemyPage
    lda.b #$08
    bra SaveEnemyPage
RollEnemyPage:
    lda.b #$01
    sta.b battleRandomLow
    lda.b #$08
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    ldy.w #$000B
    lda (battleActor),y
    and.b #$1F
    tax
    lda.l EnemyPageThresholds,x
    cmp.b battleRandomLow
    bcs UseFirstEnemyPage
    lda.b #$08
    bra SaveEnemyPage
UseFirstEnemyPage:
    lda.b #$00
SaveEnemyPage:
    sta.b battleWorkA
    rts
ChooseEnemyActionPageEnd:
.ENDS

; Preserve the selected page while deriving the inclusive bound.
.BANK 2 SLOT 0
.ORG $5A3C
.SECTION "ChooseEnemyActionSlot" FORCE
ChooseEnemyActionSlot:
    jsr.w CalculateEnemyActionLimit
    jsr.w ReadEnemyActionSlot
    rts
ChooseEnemyActionSlotEnd:
.ENDS

; Combine rank difference, top three bits of actor byte 0B and
; a roll scaled by encounter and round. Cap at slot seven.
.BANK 2 SLOT 0
.ORG $5A43
.SECTION "CalculateEnemyActionLimit" FORCE
CalculateEnemyActionLimit:
    lda.b battleWorkA
    pha
    rep #$20
    ldy.w #$0000
    lda (battleActor),y
    and.w #$1FFF
    cmp.w #$0100
    bcs DefaultEnemyRank
    and.w #$00F0
    jsr.w ShiftBattleRightFour
    inc a
    bra ReadEnemyRank
DefaultEnemyRank:
    lda.w #$0000
ReadEnemyRank:
    tax
    sep #$20
    lda.w wGrowthProgress,x
    sta.b battleWorkA
    lda.w wGrowthProgress
    cmp.b battleWorkA
    bcs SubtractEnemyRank
    lda.b #$00
    bra AddActionBias
SubtractEnemyRank:
    sec
    sbc.b battleWorkA
    jsr.w ShiftBattleRightFive
AddActionBias:
    sta.b battleWorkWord
    stz.b battleWorkWord+$1
    ldy.w #$000B
    lda (battleActor),y
    rep #$20
    and.w #$00E0
    jsr.w ShiftBattleRightFive
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.l $FE3178
    sta.b battleRandomLow
    lda.w $1308
    and.b #$0F
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    stx.b battleTerm
    lda.l $FE3179
    sta.b battleRandomLow
    lda.b battleRound
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.b battleTerm
    jsr.w ShiftBattleRightFour
    sep #$20
    sta.b battleRandomHigh
    lda.b #$01
    sta.b battleRandomLow
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    cmp.w #$0007
    beq FinishActionLimit
    bcc FinishActionLimit
    lda.w #$0007
FinishActionLimit:
    sep #$20
    sta.b battleWorkB
    pla
    sta.b battleWorkA
    rts
CalculateEnemyActionLimitEnd:
.ENDS

; Choose from the two eight-byte lists at actor +37 and +3F.
; Copy the matching weapon from +47 or +48.
.BANK 2 SLOT 0
.ORG $5AE6
.SECTION "ReadEnemyActionSlot" FORCE
ReadEnemyActionSlot:
    stz.b battleRandomLow
    lda.b battleWorkB
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleWorkA
    clc
    adc.b #$37
    adc.b battleRandomLow
    tay
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    lda.b battleWorkA
    cmp.b #$00
    bne SecondEnemyWeapon
    ldy.w #$0047
    bra CopyEnemyWeapon
SecondEnemyWeapon:
    ldy.w #$0048
CopyEnemyWeapon:
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    rts
ReadEnemyActionSlotEnd:
.ENDS

; Values four and higher take the alternate command builder.
.BANK 2 SLOT 0
.ORG $5B17
.SECTION "CheckEnemyOverride" FORCE
CheckEnemyOverride:
    ldy.w #$000B
    lda (battleActor),y
    and.b #$1F
    cmp.b #$04
    bcc NormalEnemyChoice
    jsr.w DispatchActorPattern
    lda.b #$FF
    bra EndOverrideCheck
NormalEnemyChoice:
    lda.b #$00
EndOverrideCheck:
    rts
CheckEnemyOverrideEnd:
.ENDS

; Actions outside AA..D3 with no weapon require a bitmap check.
; A second failure disables the turn.
.BANK 2 SLOT 0
.ORG $5B2C
.SECTION "ValidateEnemyAction" FORCE
ValidateEnemyAction:
    jsr.w ValidateMemberChoice
    bne RetryEnemyCommand
    jsr.w TestActionReach
    bne RetryEnemyCommand
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$AA
    bcc ValidateEnemyWeapon
    cmp.b #$D4
    bcs ValidateEnemyWeapon
    bra EndEnemyValidation
ValidateEnemyWeapon:
    lda.b #$00
    xba
    ldy.w #$000A
    lda (battleCommand),y
    cmp.b #$FF
    bne EndEnemyValidation
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleRandomLow
    ldx.w #$9B5D
    stx.b $B3
    lda.b #$FE
    sta.b $B5
    jsr.w TestBattleBit
    bne EndEnemyValidation
RetryEnemyCommand:
    jsr.w DeriveWeaponCommand
    jsr.w TestActionReach
    beq EndEnemyValidation
    ldy.w #$0005
    lda.b #$0D
    sta (battleCommand),y
    ldy.w #$0005
    lda (battleActor),y
    ora.b #$01
    sta (battleActor),y
EndEnemyValidation:
    rts
ValidateEnemyActionEnd:
.ENDS

; Assign self, group or special targets from the action flags.
; Return FF when a further target search is needed.
.BANK 2 SLOT 0
.ORG $5BD4
.SECTION "SetImplicitEnemyTarget" FORCE
SetImplicitEnemyTarget:
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$FF
    bne ImplicitTargetReady
    jsr.w LocateBattleAction
    ldy.w #$0005
    lda [battleData],y
    and.b #$20
    cmp.b #$20
    bne CheckEnemySelf
    ldy.w #$0005
    lda [battleData],y
    and.b #$06
    cmp.b #$02
    bne CheckEnemyGroupZero
    lda.b #$80
    bra StoreImplicitTarget
CheckEnemyGroupZero:
    cmp.b #$04
    bne CheckEnemyGroupTen
    lda.b #$00
    bra StoreImplicitTarget
CheckEnemyGroupTen:
    cmp.b #$06
    bne NeedEnemyTarget
    lda.b #$0A
    bra StoreImplicitTarget
CheckEnemySelf:
    ldy.w #$0005
    lda [battleData],y
    and.b #$06
    cmp.b #$00
    bne CheckEnemySpecial
    ldy.w #$0000
    lda (battleCommand),y
    ora.b #$80
    bra StoreImplicitTarget
CheckEnemySpecial:
    ldy.w #$0008
    lda [battleData],y
    bit.b #$02
    beq NeedEnemyTarget
    ldy.w #$0007
    lda (battleActor),y
    ora.b #$40
    sta (battleActor),y
    lda.b #$0B
StoreImplicitTarget:
    ldy.w #$0005
    sta (battleCommand),y
ImplicitTargetReady:
    lda.b #$00
    bra EndImplicitTarget
NeedEnemyTarget:
    lda.b #$FF
EndImplicitTarget:
    rts
SetImplicitEnemyTargetEnd:
.ENDS
