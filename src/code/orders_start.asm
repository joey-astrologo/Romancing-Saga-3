; Orders 00, 07, 08.
; Skip the announcement during forced blank.
.BANK 3 SLOT 0
.ORG $8BB6
.SECTION "InitializePartyOrder" FORCE
InitializePartyOrder:
    lda.w $0000
    bit.b #$80
    bne ResetPartyOrder
    jsr.w ResetPartyOrder
    jsr.w AnnouncePartyOrder
    rts
InitializePartyOrderEnd:
.ENDS

; Clear modifiers and behavior. Restore normal facing except
; for an independent leader. Install the new order and clear progress.
.BANK 3 SLOT 0
.ORG $8BC4
.SECTION "ResetPartyOrder" FORCE
ResetPartyOrder:
    ldx.w #$FFFF
    stx.b armyLeaderOffset
    lda.w wArmyPartyReady
    bit.b #$80
    beq ResetPartyOrderAt20
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs ResetPartyOrderAt20
    rep #$20
    lda.w wArmyPartyUnit
    sec
    sbc.w #$6F31
    sta.b armyLeaderOffset
    sep #$20
ResetPartyOrderAt20:
    stz.w wArmyPartyAttackMod
    stz.w wArmyPartyDefenseMod
    stz.w wArmyPartySpeedMod
    stz.w wArmyPartyResolveMod
    ldx.w #$0000
    lda.w wArmyPartyCount
    sta.b $2C
ResetPartyOrderLoop34:
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne ResetPartyOrderAt62
    dec.b $2C
    bit.b #$60
    bne ResetPartyOrderAt62
    stz.w wArmyPartyBehavior,x
    cpx.b armyLeaderOffset
    beq ResetPartyOrderAt62
    lda.b #$00
    xba
    lda.w wArmyPartySprite,x
    rep #$20
    asl a
    asl a
    tay
    lda.w $3E27,y
    and.w #$BFFF
    sta.w $3E27,y
    lda.w $6CC9
    sta.w $6F41,x
ResetPartyOrderAt62:
    jsr.w NextArmyTroop
    sep #$20
    lda.b $2C
    bne ResetPartyOrderLoop34
    lda.w wArmyOrder
    sta.w wArmyPartyOrder
    lda.b #$01
    trb.w wArmyPartyReady
    stz.w wArmyPartyStep
    stz.w $6CE4
    rts
ResetPartyOrderEnd:
.ENDS

; Select the party caption from EF:D56C unless suppressed.
.BANK 3 SLOT 0
.ORG $8C41
.SECTION "AnnouncePartyOrder" FORCE
AnnouncePartyOrder:
    lda.b armyMessageMode
    bit.b #$80
    bne AnnouncePartyOrderAt1B
    lda.b #$01
    trb.b armyMessageMode
    lda.b #$00
    xba
    lda.w wArmyPartyOrder
    tax
    lda.l $EFD56C,x
    jsr.w PlayArmyProgramEntry
    jsr.w WaitStrategyFrame
AnnouncePartyOrderAt1B:
    rts
AnnouncePartyOrderEnd:
.ENDS

; Skip four IDs and silent requests. Select the effect with
; the low nibble of the EF:D471 order field.
.BANK 3 SLOT 0
.ORG $8C5D
.SECTION "PlayPartyOrderEffect" FORCE
PlayPartyOrderEffect:
    lda.b #$80
    bit.b armyMessageMode
    bne PlayPartyOrderEffectAt2F
    lda.b #$00
    xba
    lda.w wArmyPartyOrder
    beq PlayPartyOrderEffectAt2F
    cmp.b #$05
    beq PlayPartyOrderEffectAt2F
    cmp.b #$06
    beq PlayPartyOrderEffectAt2F
    cmp.b #$21
    beq PlayPartyOrderEffectAt2F
    rep #$20
    asl a
    asl a
    tax
    sep #$20
    lda.l $EFD471,x
    and.b #$0F
    tax
    lda.l $C38C8D,x
    jsr.w UploadArmyEffect
PlayPartyOrderEffectAt2F:
    rts
PlayPartyOrderEffectEnd:
.ENDS

; Orders 00, 07, 08, 17, 23, 26, 27, 28, 2D.
; Skip extra operations during forced blank.
.BANK 3 SLOT 0
.ORG $8C90
.SECTION "InitializeEnemyOrder" FORCE
InitializeEnemyOrder:
    lda.w $0000
    bit.b #$80
    bne ResetEnemyOrder
    jsr.w ResetEnemyOrder
    jsr.w EnemyOrderHook
    jsr.w AnnounceEnemyOrder
    rts
InitializeEnemyOrderEnd:
.ENDS

; Clear opposing modifiers, restore flipped graphics, set the
; target and install the current order.
.BANK 3 SLOT 0
.ORG $8CA1
.SECTION "ResetEnemyOrder" FORCE
ResetEnemyOrder:
    ldx.w #$FFFF
    stx.b armyLeaderOffset
    lda.w wArmyEnemyReady
    bit.b #$80
    beq ResetEnemyOrderAt20
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs ResetEnemyOrderAt20
    rep #$20
    lda.w wArmyEnemyUnit
    sec
    sbc.w #$75C1
    sta.b armyLeaderOffset
    sep #$20
ResetEnemyOrderAt20:
    stz.w wArmyEnemyAttackMod
    stz.w wArmyEnemyDefenseMod
    stz.w wArmyEnemySpeedMod
    stz.w wArmyEnemyResolveMod
    ldx.w #$0000
    lda.w wArmyEnemyCount
    sta.b $2C
ResetEnemyOrderLoop34:
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne ResetEnemyOrderAt62
    dec.b $2C
    bit.b #$60
    bne ResetEnemyOrderAt62
    stz.w wArmyEnemyBehavior,x
    cpx.b armyLeaderOffset
    beq ResetEnemyOrderAt62
    lda.b #$00
    xba
    lda.w wArmyEnemySprite,x
    rep #$20
    asl a
    asl a
    tay
    lda.w $3E27,y
    ora.w #$4000
    sta.w $3E27,y
    lda.w $6CCF
    sta.w $75D1,x
ResetEnemyOrderAt62:
    jsr.w NextArmyTroop
    sep #$20
    lda.b $2C
    bne ResetEnemyOrderLoop34
    lda.w wArmyOrder
    sta.w wArmyEnemyOrder
    lda.b #$01
    trb.w wArmyEnemyReady
    stz.w wArmyEnemyStep
    stz.w $6CE8
    rts
ResetEnemyOrderEnd:
.ENDS

; Use the opposing side of the caption table.
.BANK 3 SLOT 0
.ORG $8D1E
.SECTION "AnnounceEnemyOrder" FORCE
AnnounceEnemyOrder:
    lda.b armyMessageMode
    bit.b #$80
    bne AnnounceEnemyOrderAt1B
    lda.b #$01
    tsb.b armyMessageMode
    lda.b #$00
    xba
    lda.w wArmyEnemyOrder
    tax
    lda.l $EFD56C,x
    jsr.w PlayArmyProgramEntry
    jsr.w WaitStrategyFrame
AnnounceEnemyOrderAt1B:
    rts
AnnounceEnemyOrderEnd:
.ENDS

; Empty completion hook.
.BANK 3 SLOT 0
.ORG $8D3A
.SECTION "EnemyOrderHook" FORCE
EnemyOrderHook:
    rts
EnemyOrderHookEnd:
.ENDS

; Orders 14, 20.
; Apply the order modifiers before setting behavior two.
.BANK 3 SLOT 0
.ORG $8D3B
.SECTION "ModifyPartyRear" FORCE
ModifyPartyRear:
    jsr.w ResetPartyOrder
    jsr.w LoadPartyModifiers
    bra SetPartyRearAt03
ModifyPartyRearEnd:
.ENDS

; Orders 0C, 16, 2F.
; Set behavior two on all groups behind the first.
.BANK 3 SLOT 0
.ORG $8D43
.SECTION "SetPartyRear" FORCE
SetPartyRear:
    jsr.w ResetPartyOrder
SetPartyRearAt03:
    lda.w wArmyPartyGroups
    dec a
    sta.b $2C
    beq SetPartyRearAt15
    lda.b #$02
    sta.b $2D
    ldy.w #$0013
    jsr.w AssignPartyBehavior
SetPartyRearAt15:
    jsr.w AnnouncePartyOrder
    rts
SetPartyRearEnd:
.ENDS

; Orders 14, 20.
; Modify the enemy rear before setting behavior two.
.BANK 3 SLOT 0
.ORG $8D5C
.SECTION "ModifyEnemyRear" FORCE
ModifyEnemyRear:
    jsr.w ResetEnemyOrder
    jsr.w LoadEnemyModifiers
    bra SetEnemyRearAt03
ModifyEnemyRearEnd:
.ENDS

; Orders 0C, 16, 2F.
; Set behavior two on opposing groups behind the first.
.BANK 3 SLOT 0
.ORG $8D64
.SECTION "SetEnemyRear" FORCE
SetEnemyRear:
    jsr.w ResetEnemyOrder
SetEnemyRearAt03:
    lda.w wArmyEnemyGroups
    dec a
    sta.b $2C
    beq SetEnemyRearAt15
    lda.b #$02
    sta.b $2D
    ldy.w #$0013
    jsr.w AssignEnemyBehavior
SetEnemyRearAt15:
    jsr.w AnnounceEnemyOrder
    rts
SetEnemyRearEnd:
.ENDS

; Orders 11, 17, 18, 30.
; Temporarily replace the party order for the announcement.
.BANK 3 SLOT 0
.ORG $8D7D
.SECTION "AnnounceTemporaryPartyOrder" FORCE
AnnounceTemporaryPartyOrder:
    lda.w wArmyPartyOrder
    pha
    lda.w wArmyOrder
    sta.w wArmyPartyOrder
    jsr.w AnnouncePartyOrder
    pla
    sta.w wArmyPartyOrder
    rts
AnnounceTemporaryPartyOrderEnd:
.ENDS

; Orders 11, 18, 30.
; Restore the enemy order after the announcement.
.BANK 3 SLOT 0
.ORG $8D8F
.SECTION "AnnounceTemporaryEnemyOrder" FORCE
AnnounceTemporaryEnemyOrder:
    lda.w wArmyEnemyOrder
    pha
    lda.w wArmyOrder
    sta.w wArmyEnemyOrder
    jsr.w AnnounceEnemyOrder
    pla
    sta.w wArmyEnemyOrder
    rts
AnnounceTemporaryEnemyOrderEnd:
.ENDS

; Orders 01.
; Set one on the first group and two on the others.
.BANK 3 SLOT 0
.ORG $8DA1
.SECTION "SplitPartyBehavior" FORCE
SplitPartyBehavior:
    jsr.w ResetPartyOrder
    jsr.w LoadPartyModifiers
    lda.b #$01
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
    lda.w wArmyPartyGroups
    dec a
    sta.b $2C
    beq GuardPartyAt15
    lda.b #$02
    sta.b $2D
    ldy.w #$0013
    jsr.w AssignPartyBehavior
    bra GuardPartyAt15
SplitPartyBehaviorEnd:
.ENDS

; Orders 15.
; Set the flag at 7F60, then guard with the entire party.
.BANK 3 SLOT 0
.ORG $8DC9
.SECTION "FlagPartyGuard" FORCE
FlagPartyGuard:
    lda.b #$01
    sta.w $7F60
FlagPartyGuardEnd:
.ENDS

; Orders 02.
; Apply the three order modifiers and behavior one.
.BANK 3 SLOT 0
.ORG $8DCE
.SECTION "GuardParty" FORCE
GuardParty:
    jsr.w ResetPartyOrder
    jsr.w LoadPartyModifiers
    lda.w wArmyPartyGroups
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
GuardPartyAt15:
    jsr.w AnnouncePartyOrder
    rts
GuardPartyEnd:
.ENDS

; Orders 01.
; Set one on the opposing first group, two on the others.
.BANK 3 SLOT 0
.ORG $8DE7
.SECTION "SplitEnemyBehavior" FORCE
SplitEnemyBehavior:
    jsr.w ResetEnemyOrder
    jsr.w LoadEnemyModifiers
    lda.b #$01
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
    lda.w wArmyEnemyGroups
    dec a
    sta.b $2C
    beq GuardEnemyAt15
    lda.b #$02
    sta.b $2D
    ldy.w #$0013
    jsr.w AssignEnemyBehavior
    bra GuardEnemyAt15
SplitEnemyBehaviorEnd:
.ENDS

; Orders 02, 15.
; Apply all three modifiers and behavior one to every group.
.BANK 3 SLOT 0
.ORG $8E0F
.SECTION "GuardEnemy" FORCE
GuardEnemy:
    jsr.w ResetEnemyOrder
    jsr.w LoadEnemyModifiers
    lda.w wArmyEnemyGroups
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
GuardEnemyAt15:
    jsr.w AnnounceEnemyOrder
    rts
GuardEnemyEnd:
.ENDS

; Orders 1F.
; Apply modifiers before the exchange.
.BANK 3 SLOT 0
.ORG $8E28
.SECTION "ModifyPartyExchange" FORCE
ModifyPartyExchange:
    jsr.w ResetPartyOrder
    jsr.w LoadPartyModifiers
    bra ExchangePartyGroupsAt03
ModifyPartyExchangeEnd:
.ENDS

; Orders 03.
; Target the last group from the first and the previous
; group from each later one.
.BANK 3 SLOT 0
.ORG $8E30
.SECTION "ExchangePartyGroups" FORCE
ExchangePartyGroups:
    jsr.w ResetPartyOrder
ExchangePartyGroupsAt03:
    lda.b #$01
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
    stz.b $2F
    ldy.w #$0000
    lda.w wArmyPartyGroups
    sta.b $2C
ExchangePartyGroupsLoop1B:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
    lda.b $2F
    bne ExchangePartyGroupsAt28
    lda.w wArmyPartyGroups
ExchangePartyGroupsAt28:
    dec a
    jsr.w SetPartyGroupDelta
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne ExchangePartyGroupsLoop1B
    jsr.w AnnouncePartyOrder
    rts
ExchangePartyGroupsEnd:
.ENDS

; Compute the signed distance between group means.
; Store the same displacement for every eligible member.
.BANK 3 SLOT 0
.ORG $8E68
.SECTION "SetPartyGroupDelta" FORCE
SetPartyGroupDelta:
    jsr.w PartyGroupCenter
    ldx.b armyMeanX
    stx.b $36
    lda.b $2F
    jsr.w PartyGroupCenter
    rep #$20
    stz.b $32
    lda.b $36
    sec
    sbc.b armyMeanX
    bcs SetPartyGroupDeltaAt1E
    inc.b $32
    lda.b armyMeanX
    sec
    sbc.b $36
SetPartyGroupDeltaAt1E:
    sta.b $34
    sep #$20
SetPartyGroupDeltaLoop22:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq SetPartyGroupDeltaAt5C
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
SetPartyGroupDeltaLoop38:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne SetPartyGroupDeltaAt56
    dec.b $30
    bit.b #$60
    bne SetPartyGroupDeltaAt56
    lda.b $34
    sta.w wArmyPartyMoveX,x
    lda.b $32
    sta.w wArmyPartyMoveLeft,x
SetPartyGroupDeltaAt56:
    ply
    iny
    lda.b $30
    bne SetPartyGroupDeltaLoop38
SetPartyGroupDeltaAt5C:
    ply
    iny
    dec.b $2E
    bne SetPartyGroupDeltaLoop22
    inc.b $2F
    rts
SetPartyGroupDeltaEnd:
.ENDS

; Orders 1F.
; Apply opposing modifiers before exchanging groups.
.BANK 3 SLOT 0
.ORG $8ECD
.SECTION "ModifyEnemyExchange" FORCE
ModifyEnemyExchange:
    jsr.w ResetEnemyOrder
    jsr.w LoadEnemyModifiers
    bra ExchangeEnemyGroupsAt03
ModifyEnemyExchangeEnd:
.ENDS

; Orders 03.
; Rotate target groups with wrap to the final group.
.BANK 3 SLOT 0
.ORG $8ED5
.SECTION "ExchangeEnemyGroups" FORCE
ExchangeEnemyGroups:
    jsr.w ResetEnemyOrder
ExchangeEnemyGroupsAt03:
    lda.b #$01
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
    stz.b $2F
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $2C
ExchangeEnemyGroupsLoop1B:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
    lda.b $2F
    bne ExchangeEnemyGroupsAt28
    lda.w wArmyEnemyGroups
ExchangeEnemyGroupsAt28:
    dec a
    jsr.w SetEnemyGroupDelta
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne ExchangeEnemyGroupsLoop1B
    jsr.w AnnounceEnemyOrder
    rts
ExchangeEnemyGroupsEnd:
.ENDS

; Apply the signed difference between two enemy group means.
.BANK 3 SLOT 0
.ORG $8F0D
.SECTION "SetEnemyGroupDelta" FORCE
SetEnemyGroupDelta:
    jsr.w EnemyGroupCenter
    ldx.b armyMeanX
    stx.b $36
    lda.b $2F
    jsr.w EnemyGroupCenter
    rep #$20
    stz.b $32
    lda.b $36
    sec
    sbc.b armyMeanX
    bcs SetEnemyGroupDeltaAt1E
    inc.b $32
    lda.b armyMeanX
    sec
    sbc.b $36
SetEnemyGroupDeltaAt1E:
    sta.b $34
    sep #$20
SetEnemyGroupDeltaLoop22:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq SetEnemyGroupDeltaAt5C
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
SetEnemyGroupDeltaLoop38:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne SetEnemyGroupDeltaAt56
    dec.b $30
    bit.b #$60
    bne SetEnemyGroupDeltaAt56
    lda.b $34
    sta.w wArmyEnemyMoveX,x
    lda.b $32
    sta.w wArmyEnemyMoveLeft,x
SetEnemyGroupDeltaAt56:
    ply
    iny
    lda.b $30
    bne SetEnemyGroupDeltaLoop38
SetEnemyGroupDeltaAt5C:
    ply
    iny
    dec.b $2E
    bne SetEnemyGroupDeltaLoop22
    inc.b $2F
    rts
SetEnemyGroupDeltaEnd:
.ENDS

; Orders 04.
; Reset and announce without adding modifiers.
.BANK 3 SLOT 0
.ORG $8F72
.SECTION "HoldPartyPosition" FORCE
HoldPartyPosition:
    jsr.w ResetPartyOrder
    jsr.w AnnouncePartyOrder
    rts
HoldPartyPositionEnd:
.ENDS

; Orders 04.
; Announce and stop the effect.
.BANK 3 SLOT 0
.ORG $8F79
.SECTION "HoldEnemyPosition" FORCE
HoldEnemyPosition:
    jsr.w ResetEnemyOrder
    jsr.w AnnounceEnemyOrder
    jsr.w StopArmyEffect
    rts
HoldEnemyPositionEnd:
.ENDS

; Orders 21.
; Apply modifiers and turn the troops away.
.BANK 3 SLOT 0
.ORG $8F83
.SECTION "ModifyPartyRetreat" FORCE
ModifyPartyRetreat:
    jsr.w ResetPartyOrder
    jsr.w LoadPartyModifiers
    bra TurnPartyAwayAt03
ModifyPartyRetreatEnd:
.ENDS

; Orders 05.
; Latch the party retreat bit before resetting movement.
.BANK 3 SLOT 0
.ORG $8F8B
.SECTION "LockPartyRetreat" FORCE
LockPartyRetreat:
    lda.b #$04
    tsb.b armyOrderLock
LockPartyRetreatEnd:
.ENDS

; Orders 06.
; Select behavior two and flip every eligible party object.
.BANK 3 SLOT 0
.ORG $8F8F
.SECTION "TurnPartyAway" FORCE
TurnPartyAway:
    jsr.w ResetPartyOrder
TurnPartyAwayAt03:
    lda.w wArmyPartyGroups
    sta.b $2C
    lda.b #$02
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
    ldx.w #$0000
    lda.w wArmyPartyCount
    sta.b $2C
    beq TurnPartyAwayAt47
TurnPartyAwayLoop1C:
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne TurnPartyAwayAt3E
    dec.b $2C
    bit.b #$60
    bne TurnPartyAwayAt3E
    lda.b #$00
    xba
    lda.w wArmyPartySprite,x
    rep #$20
    asl a
    asl a
    tay
    sep #$20
    lda.w $3E28,y
    ora.b #$40
    sta.w $3E28,y
TurnPartyAwayAt3E:
    jsr.w NextArmyTroop
    sep #$20
    lda.b $2C
    bne TurnPartyAwayLoop1C
TurnPartyAwayAt47:
    jsr.w AnnouncePartyOrder
    rts
TurnPartyAwayEnd:
.ENDS

; Orders 21.
; Apply opposing modifiers and turn the troops away.
.BANK 3 SLOT 0
.ORG $8FDA
.SECTION "ModifyEnemyRetreat" FORCE
ModifyEnemyRetreat:
    jsr.w ResetEnemyOrder
    jsr.w LoadEnemyModifiers
    bra TurnEnemyAwayAt03
ModifyEnemyRetreatEnd:
.ENDS

; Orders 05.
; Latch the opposing retreat bit.
.BANK 3 SLOT 0
.ORG $8FE2
.SECTION "LockEnemyRetreat" FORCE
LockEnemyRetreat:
    lda.b #$08
    tsb.b armyOrderLock
LockEnemyRetreatEnd:
.ENDS

; Orders 06.
; Select behavior two and clear the horizontal flip bit.
.BANK 3 SLOT 0
.ORG $8FE6
.SECTION "TurnEnemyAway" FORCE
TurnEnemyAway:
    jsr.w ResetEnemyOrder
TurnEnemyAwayAt03:
    lda.w wArmyEnemyGroups
    sta.b $2C
    lda.b #$02
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
    ldx.w #$0000
    lda.w wArmyEnemyCount
    sta.b $2C
    beq TurnEnemyAwayAt47
TurnEnemyAwayLoop1C:
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne TurnEnemyAwayAt3E
    dec.b $2C
    bit.b #$60
    bne TurnEnemyAwayAt3E
    lda.b #$00
    xba
    lda.w wArmyEnemySprite,x
    rep #$20
    asl a
    asl a
    tay
    sep #$20
    lda.w $3E28,y
    and.b #$BF
    sta.w $3E28,y
TurnEnemyAwayAt3E:
    jsr.w NextArmyTroop
    sep #$20
    lda.b $2C
    bne TurnEnemyAwayLoop1C
TurnEnemyAwayAt47:
    jsr.w AnnounceEnemyOrder
    rts
TurnEnemyAwayEnd:
.ENDS
