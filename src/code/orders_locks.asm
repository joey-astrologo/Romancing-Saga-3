; Orders 23.
; Lock enemy input, alter behavior and apply the forced order.
.BANK 3 SLOT 0
.ORG $965C
.SECTION "ForceEnemyGuard" FORCE
ForceEnemyGuard:
    lda.b #$01
    sta.w wArmyPendingOrder
    jsr.w ResetPartyOrder
    lda.w wArmyPartyGroups
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
    lda.b armyMessageMode
    bit.b #$80
    bne ForceEnemyGuardAt52
    jsr.w TestEnemyResistance
    bne ForceEnemyGuardAt52
    jsr.w PartyOrderParameterOne
    sta.b armyFactor
    lda.b #$1E
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    stx.w wArmyEnemyLock
    lda.b #$20
    tsb.b armyOrderLock
    jsr.w PartyOrderParameterTwo
    cmp.w wArmyEnemyGroups
    bcc ForceEnemyGuardAt42
    lda.w wArmyEnemyGroups
ForceEnemyGuardAt42:
    sta.b $2C
    lda.w wArmyPendingOrder
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
    jmp.w TryEnemyOverrideAt35
ForceEnemyGuardAt52:
    rts
ForceEnemyGuardEnd:
.ENDS

; Orders 24.
; Lock the opposing side and set behavior two on selected groups.
.BANK 3 SLOT 0
.ORG $96AF
.SECTION "ForceEnemyRetreat" FORCE
ForceEnemyRetreat:
    lda.b #$02
    sta.w wArmyPendingOrder
    jsr.w ResetPartyOrder
    lda.w wArmyPartyGroups
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
    lda.b armyMessageMode
    bit.b #$80
    bne ForceEnemyRetreatAt4F
    jsr.w TestEnemyResistance
    bne ForceEnemyRetreatAt4F
    jsr.w PartyOrderParameterOne
    sta.b armyFactor
    lda.b #$1E
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    stx.w wArmyEnemyLock
    lda.b #$20
    tsb.b armyOrderLock
    jsr.w PartyOrderParameterTwo
    cmp.w wArmyEnemyGroups
    bcc ForceEnemyRetreatAt42
    lda.w wArmyEnemyGroups
ForceEnemyRetreatAt42:
    sta.b $2C
    lda.w wArmyPendingOrder
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
ForceEnemyRetreatAt4F:
    rts
ForceEnemyRetreatEnd:
.ENDS

; Compare parameter three to the target type ratio. Present
; success or failure and remember the message for lock expiration.
.BANK 3 SLOT 0
.ORG $96FF
.SECTION "TestEnemyResistance" FORCE
TestEnemyResistance:
    jsr.w AnnouncePartyTest
    jsr.w AnnouncePartyOrder
    jsr.w PartyOrderParameterTwo
    cmp.w wArmyEnemyGroups
    bcc TestEnemyResistanceAt11
    lda.w wArmyEnemyGroups
TestEnemyResistanceAt11:
    sta.b $2C
    ldy.w #$0000
    jsr.w EnemySpecialRatio
    stz.w $0093
    lda.b #$9F
    sta.w $0028
    lda.b #$03
    sta.w $0092
    lda.b #$01
    trb.b armyOrderLock
    jsr.w PartyOrderParameterThree
    cmp.b $2E
    bcs TestEnemyResistanceAt44
    lda.w wArmyPartyOrder
    xba
    lda.b #$00
    jsr.w SetArmyLockMessage
    ldx.w #$B273
    jsr.w RunArmyPanel
    lda.b #$01
    bra TestEnemyResistanceAt64
TestEnemyResistanceAt44:
    lda.w wArmyPartyOrder
    xba
    lda.b #$02
    jsr.w SetArmyLockMessage
    ldx.w #$B273
    jsr.w RunArmyPanel
    lda.w wArmyPartyOrder
    xba
    lda.b #$04
    jsr.w SetArmyLockMessage
    ldx.w $0080
    stx.w wArmyEnemyUnlockText
    lda.b #$00
TestEnemyResistanceAt64:
    rts
TestEnemyResistanceEnd:
.ENDS

; Use B minus 22 as row index. A selects one of three words
; at offsets zero, two and four.
.BANK 3 SLOT 0
.ORG $9764
.SECTION "SetArmyLockMessage" FORCE
SetArmyLockMessage:
    sta.b $2C
    stz.b $2D
    lda.b #$00
    xba
    sec
    sbc.b #$22
    rep #$20
    asl a
    asl a
    asl a
    clc
    adc.b $2C
    tax
    lda.l ArmyLockMessages,x
    sta.w $0080
    sta.w $0082
    sep #$20
    rts
SetArmyLockMessageEnd:
.ENDS

; Orders 24.
; Lock the party and set behavior two on selected groups.
.BANK 3 SLOT 0
.ORG $97C4
.SECTION "ForcePartyRetreat" FORCE
ForcePartyRetreat:
    lda.b #$02
    sta.w wArmyPendingOrder
    jsr.w ResetEnemyOrder
    lda.w wArmyEnemyGroups
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
    lda.b armyMessageMode
    bit.b #$80
    bne ForcePartyRetreatAt4F
    jsr.w TestPartyResistance
    bne ForcePartyRetreatAt4F
    jsr.w EnemyOrderParameterOne
    sta.b armyFactor
    lda.b #$1E
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    stx.w wArmyPartyLock
    lda.b #$10
    tsb.b armyOrderLock
    jsr.w EnemyOrderParameterTwo
    cmp.w wArmyPartyGroups
    bcc ForcePartyRetreatAt42
    lda.w wArmyPartyGroups
ForcePartyRetreatAt42:
    sta.b $2C
    lda.w wArmyPendingOrder
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
ForcePartyRetreatAt4F:
    rts
ForcePartyRetreatEnd:
.ENDS

; Present the enemy request and compare the party ratio.
.BANK 3 SLOT 0
.ORG $9814
.SECTION "TestPartyResistance" FORCE
TestPartyResistance:
    jsr.w AnnounceEnemyTest
    jsr.w AnnounceEnemyOrder
    jsr.w EnemyOrderParameterTwo
    cmp.w wArmyPartyGroups
    bcc TestPartyResistanceAt11
    lda.w wArmyPartyGroups
TestPartyResistanceAt11:
    sta.b $2C
    ldy.w #$0000
    jsr.w PartySpecialRatio
    stz.w $0093
    lda.b #$30
    sta.w $0028
    lda.b #$03
    sta.w $0092
    lda.b #$01
    tsb.b armyOrderLock
    jsr.w EnemyOrderParameterThree
    cmp.b $2E
    bcs TestPartyResistanceAt44
    lda.w wArmyEnemyOrder
    xba
    lda.b #$00
    jsr.w SetArmyLockMessage
    ldx.w #$B273
    jsr.w RunArmyPanel
    lda.b #$01
    bra TestPartyResistanceAt64
TestPartyResistanceAt44:
    lda.w wArmyEnemyOrder
    xba
    lda.b #$02
    jsr.w SetArmyLockMessage
    ldx.w #$B273
    jsr.w RunArmyPanel
    lda.w wArmyEnemyOrder
    xba
    lda.b #$04
    jsr.w SetArmyLockMessage
    ldx.w $0080
    stx.w wArmyPartyUnlockText
    lda.b #$00
TestPartyResistanceAt64:
    rts
TestPartyResistanceEnd:
.ENDS

; Orders 25.
; Run caption 15 and the enemy mark handler, then lock
; for thirty times the first parameter.
.BANK 3 SLOT 0
.ORG $9879
.SECTION "MarkAndLockEnemy" FORCE
MarkAndLockEnemy:
    jsr.w ResetPartyOrder
    lda.w wArmyPartyGroups
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
    lda.b armyMessageMode
    bit.b #$80
    bne MarkAndLockEnemyAt3E
    jsr.w TestEnemyResistance
    bne MarkAndLockEnemyAt3E
    lda.b #$01
    tsb.b armyMessageMode
    lda.b #$15
    jsr.w PlayPrimaryCaption
    jsr.w VisitMarkedEnemies
    jsr.w PartyOrderParameterOne
    sta.b armyFactor
    lda.b #$1E
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    stx.w wArmyEnemyLock
    lda.b #$20
    tsb.b armyOrderLock
MarkAndLockEnemyAt3E:
    rts
MarkAndLockEnemyEnd:
.ENDS

; Orders 25.
; Mirror the effect and set the party countdown.
.BANK 3 SLOT 0
.ORG $98B8
.SECTION "MarkAndLockParty" FORCE
MarkAndLockParty:
    jsr.w ResetEnemyOrder
    lda.w wArmyEnemyGroups
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
    lda.b armyMessageMode
    bit.b #$80
    bne MarkAndLockPartyAt3E
    jsr.w TestPartyResistance
    bne MarkAndLockPartyAt3E
    lda.b #$01
    trb.b armyMessageMode
    lda.b #$15
    jsr.w PlayPrimaryCaption
    jsr.w VisitMarkedParty
    jsr.w EnemyOrderParameterOne
    sta.b armyFactor
    lda.b #$1E
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    stx.w wArmyPartyLock
    lda.b #$10
    tsb.b armyOrderLock
MarkAndLockPartyAt3E:
    rts
MarkAndLockPartyEnd:
.ENDS

; Orders 28.
; Choose order 04 for the opponent.
.BANK 3 SLOT 0
.ORG $98F7
.SECTION "ForceEnemyOrderFour" FORCE
ForceEnemyOrderFour:
    lda.b #$04
    bra TryEnemyOverride
ForceEnemyOrderFourEnd:
.ENDS

; Orders 22.
; Choose order 0C for the opponent.
.BANK 3 SLOT 0
.ORG $98FB
.SECTION "ForceEnemyOrderTwelve" FORCE
ForceEnemyOrderTwelve:
    lda.b #$0C
    bra TryEnemyOverride
ForceEnemyOrderTwelveEnd:
.ENDS

; Orders 26.
; Choose order 13 and fall through to the common lock test.
.BANK 3 SLOT 0
.ORG $98FF
.SECTION "ForceEnemyOrderNineteen" FORCE
ForceEnemyOrderNineteen:
    lda.b #$13
ForceEnemyOrderNineteenEnd:
.ENDS

; Save the chosen order and guard. If accepted, load a
; temporary enemy order and restore the selection context.
.BANK 3 SLOT 0
.ORG $9901
.SECTION "TryEnemyOverride" FORCE
TryEnemyOverride:
    sta.w wArmyPendingOrder
    jsr.w ResetPartyOrder
    lda.w wArmyPartyGroups
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
    lda.b armyMessageMode
    bit.b #$80
    bne TryEnemyOverrideAt5E
    jsr.w TestEnemyResistance
    bne TryEnemyOverrideAt5E
    jsr.w PartyOrderParameterOne
    sta.b armyFactor
    lda.b #$1E
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    stx.w wArmyEnemyLock
    lda.b #$20
    tsb.b armyOrderLock
TryEnemyOverrideAt35:
    ldx.w wArmyOrderOffset
    phx
    lda.w wArmyOrder
    pha
    lda.b #$00
    xba
    lda.w wArmyPendingOrder
    sta.w wArmyOrder
    rep #$20
    stz.w wArmyOrderOffset
    asl a
    asl a
    tax
    sep #$20
    jsr (ArmyOrderStarts+2,x)
    jsr.w WaitStrategyFrame
    pla
    sta.w wArmyOrder
    plx
    stx.w wArmyOrderOffset
TryEnemyOverrideAt5E:
    rts
TryEnemyOverrideEnd:
.ENDS

; Orders 22.
; Try the same override with party order 0C.
.BANK 3 SLOT 0
.ORG $9960
.SECTION "TryPartyOverride" FORCE
TryPartyOverride:
    lda.b #$0C
    sta.w wArmyPendingOrder
    jsr.w ResetEnemyOrder
    lda.w wArmyEnemyGroups
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
    lda.b armyMessageMode
    bit.b #$80
    bne TryPartyOverrideAt60
    jsr.w TestPartyResistance
    bne TryPartyOverrideAt60
    jsr.w EnemyOrderParameterOne
    sta.b armyFactor
    lda.b #$1E
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    stx.w wArmyPartyLock
    lda.b #$10
    tsb.b armyOrderLock
    ldx.w wArmyOrderOffset
    phx
    lda.w wArmyOrder
    pha
    lda.b #$00
    xba
    lda.w wArmyPendingOrder
    sta.w wArmyOrder
    rep #$20
    stz.w wArmyOrderOffset
    asl a
    asl a
    tax
    sep #$20
    jsr (ArmyOrderStarts,x)
    jsr.w WaitStrategyFrame
    pla
    sta.w wArmyOrder
    plx
    stx.w wArmyOrderOffset
TryPartyOverrideAt60:
    rts
TryPartyOverrideEnd:
.ENDS

; Orders 27.
; Set up enemy order 19. Derive lock duration from half the
; last group mean X and the leader speed. Load two modifiers.
.BANK 3 SLOT 0
.ORG $99C1
.SECTION "ForceEnemyOrderTwentyFive" FORCE
ForceEnemyOrderTwentyFive:
    jsr.w ResetPartyOrder
    lda.w wArmyPartyGroups
    dec a
    sta.b $2C
    beq ForceEnemyOrderTwentyFiveAt1B
    lda.b #$02
    sta.b $2D
    ldy.w #$0013
    jsr.w AssignPartyBehavior
    lda.b armyMessageMode
    bit.b #$80
    bne ForceEnemyOrderTwentyFiveAt90
ForceEnemyOrderTwentyFiveAt1B:
    ldx.w wArmyOrderOffset
    phx
    lda.w wArmyOrder
    pha
    lda.b #$00
    xba
    lda.b #$19
    sta.w wArmyOrder
    rep #$20
    stz.w wArmyOrderOffset
    asl a
    asl a
    tax
    sep #$20
    jsr (ArmyOrderStarts+2,x)
    jsr.w WaitStrategyFrame
    pla
    sta.w wArmyOrder
    plx
    stx.w wArmyOrderOffset
    lda.w wArmyEnemyGroups
    dec a
    jsr.w EnemyGroupCenter
    rep #$20
    lda.b armyMeanX
    lsr a
    sta.b armyDividend
    sep #$20
    ldx.w wArmyEnemyUnit
    lda.w $001C,x
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    sta.b armyFactor
    lda.b #$04
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    stx.w wArmyEnemyLock
    lda.b #$20
    tsb.b armyOrderLock
    jsr.w PartyOrderParameterTwo
    sta.w wArmyEnemyDefenseMod
    jsr.w PartyOrderParameterThree
    sta.w wArmyEnemySpeedMod
    lda.w wArmyPartyOrder
    xba
    lda.b #$04
    jsr.w SetArmyLockMessage
    ldx.w $0080
    stx.w wArmyEnemyUnlockText
    jsr.w AnnouncePartyOrder
ForceEnemyOrderTwentyFiveAt90:
    rts
ForceEnemyOrderTwentyFiveEnd:
.ENDS

; Orders 29.
; Test resistance before applying group operation 0C.
.BANK 3 SLOT 0
.ORG $9A52
.SECTION "ReduceEnemyAttack" FORCE
ReduceEnemyAttack:
    jsr.w ResetPartyOrder
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs ReduceEnemyAttackAt31
    lda.w wArmyPartyGroups
    sta.b $2C
    lda.b #$02
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
    jsr.w TestEnemyResistance
    bne ReduceEnemyAttackAt31
    jsr.w PartyOrderParameterOne
    sta.b $32
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $2C
    ldx.w #$000C
    jsr.w ApplyEnemyOperation
ReduceEnemyAttackAt31:
    rts
ReduceEnemyAttackEnd:
.ENDS

; Orders 29.
; Test party resistance and reduce attack on success.
.BANK 3 SLOT 0
.ORG $9A84
.SECTION "ReducePartyAttack" FORCE
ReducePartyAttack:
    jsr.w ResetEnemyOrder
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs ReducePartyAttackAt31
    lda.w wArmyEnemyGroups
    sta.b $2C
    lda.b #$02
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
    jsr.w TestPartyResistance
    bne ReducePartyAttackAt31
    jsr.w EnemyOrderParameterOne
    sta.b $32
    ldy.w #$0000
    lda.w wArmyPartyGroups
    sta.b $2C
    ldx.w #$000C
    jsr.w ApplyPartyOperation
ReducePartyAttackAt31:
    rts
ReducePartyAttackEnd:
.ENDS

; Orders 2D.
; Apply behavior one after clearing all modifiers.
.BANK 3 SLOT 0
.ORG $9AB6
.SECTION "GuardPartyWithoutModifiers" FORCE
GuardPartyWithoutModifiers:
    jsr.w ResetPartyOrder
    lda.w wArmyPartyGroups
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
    jsr.w AnnouncePartyOrder
    rts
GuardPartyWithoutModifiersEnd:
.ENDS

; Orders 2E.
; Match the exact type byte, set behavior bit 04 and flip.
.BANK 3 SLOT 0
.ORG $9ACC
.SECTION "TurnPartyType" FORCE
TurnPartyType:
    jsr.w ResetPartyOrder
    lda.w wArmyPartyGroups
    dec a
    sta.b $2C
    beq TurnPartyTypeAt15
    lda.b #$02
    sta.b $2D
    ldy.w #$0013
    jsr.w AssignPartyBehavior
TurnPartyTypeAt15:
    jsr.w PartyOrderParameterOne
    sta.b $2E
    ldx.w #$0000
    lda.w wArmyPartyCount
    sta.b $2C
TurnPartyTypeLoop22:
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne TurnPartyTypeAt53
    dec.b $2C
    bit.b #$60
    bne TurnPartyTypeAt53
    lda.w wArmyPartyTypeMask,x
    cmp.b $2E
    bne TurnPartyTypeAt53
    lda.w wArmyPartyBehavior,x
    ora.b #$04
    sta.w wArmyPartyBehavior,x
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
TurnPartyTypeAt53:
    jsr.w NextArmyTroop
    sep #$20
    lda.b $2C
    bne TurnPartyTypeLoop22
    jsr.w AnnouncePartyOrder
    rts
TurnPartyTypeEnd:
.ENDS

; Orders 2E.
; Set bit 04 for matching enemies and clear horizontal flip.
.BANK 3 SLOT 0
.ORG $9B2C
.SECTION "TurnEnemyType" FORCE
TurnEnemyType:
    jsr.w ResetEnemyOrder
    lda.w wArmyEnemyGroups
    dec a
    sta.b $2C
    beq TurnEnemyTypeAt15
    lda.b #$02
    sta.b $2D
    ldy.w #$0013
    jsr.w AssignEnemyBehavior
TurnEnemyTypeAt15:
    jsr.w EnemyOrderParameterOne
    sta.b $2E
    ldx.w #$0000
    lda.w wArmyEnemyCount
    sta.b $2C
TurnEnemyTypeLoop22:
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne TurnEnemyTypeAt53
    dec.b $2C
    bit.b #$60
    bne TurnEnemyTypeAt53
    lda.w wArmyEnemyTypeMask,x
    cmp.b $2E
    bne TurnEnemyTypeAt53
    lda.w wArmyEnemyBehavior,x
    ora.b #$04
    sta.w wArmyEnemyBehavior,x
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
TurnEnemyTypeAt53:
    jsr.w NextArmyTroop
    sep #$20
    lda.b $2C
    bne TurnEnemyTypeLoop22
    jsr.w AnnounceEnemyOrder
    rts
TurnEnemyTypeEnd:
.ENDS
