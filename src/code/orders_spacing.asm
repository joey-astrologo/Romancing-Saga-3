; Orders 09, 1E.
; Use the current first group center and all saved offsets.
; Flip right-moving troops to face the destination.
.BANK 3 SLOT 0
.ORG $9031
.SECTION "RestorePartySpacing" FORCE
RestorePartySpacing:
    jsr.w ResetPartyOrder
    jsr.w LoadPartyModifiers
    stz.b $2F
    ldy.w #$0000
    lda.w wArmyPartyGroups
    sta.b $2C
RestorePartySpacingLoop10:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
    lda.b $2F
    bne RestorePartySpacingAt1D
    jsr.w PartyGroupCenter
RestorePartySpacingAt1D:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq RestorePartySpacingAt6A
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
RestorePartySpacingLoop33:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne RestorePartySpacingAt64
    dec.b $30
    bit.b #$60
    bne RestorePartySpacingAt64
    jsr.w SetPartyReturnDelta
    lda.w wArmyPartyMoveLeft,x
    bne RestorePartySpacingAt64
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
RestorePartySpacingAt64:
    ply
    iny
    lda.b $30
    bne RestorePartySpacingLoop33
RestorePartySpacingAt6A:
    ply
    iny
    dec.b $2E
    bne RestorePartySpacingAt1D
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne RestorePartySpacingLoop10
    jsr.w AnnouncePartyOrder
    rts
RestorePartySpacingEnd:
.ENDS

; Combine signed group and troop offsets. Compute the vertical
; direction and remaining distance from the stored home row.
.BANK 3 SLOT 0
.ORG $90AF
.SECTION "SetPartyReturnDelta" FORCE
SetPartyReturnDelta:
    rep #$20
    stz.b $32
    lda.w wArmyPartyTroopX,x
    sec
    sbc.b armyMeanX
    bcs SetPartyReturnDeltaAt14
    inc.b $32
    lda.b armyMeanX
    sec
    sbc.w wArmyPartyTroopX,x
SetPartyReturnDeltaAt14:
    sta.b $34
    sep #$20
    lda.b #$00
    xba
    lda.b $2F
    asl a
    tay
    lda.w wArmyPartyGroupDelta,y
    cmp.b $32
    beq SetPartyReturnDeltaAt34
    sta.w wArmyPartyMoveLeft,x
    lda.w $6EE4,y
    clc
    adc.b $34
    sta.w wArmyPartyMoveX,x
    bra SetPartyReturnDeltaAt5A
SetPartyReturnDeltaAt34:
    lda.w $6EE4,y
    sec
    sbc.b $34
    bcs SetPartyReturnDeltaAt51
    lda.b $34
    sec
    sbc.w $6EE4,y
    sta.w wArmyPartyMoveX,x
    stz.w wArmyPartyMoveLeft,x
    lda.b $32
    bne SetPartyReturnDeltaAt5A
    inc.w wArmyPartyMoveLeft,x
    bra SetPartyReturnDeltaAt5A
SetPartyReturnDeltaAt51:
    sta.w wArmyPartyMoveX,x
    lda.w wArmyPartyGroupDelta,y
    sta.w wArmyPartyMoveLeft,x
SetPartyReturnDeltaAt5A:
    lda.w wArmyPartyMoveLeft,x
    cmp.w wArmyPartyXSign,x
    bne SetPartyReturnDeltaAt6E
    lda.w wArmyPartyMoveX,x
    clc
    adc.w wArmyPartyXDistance,x
    sta.w wArmyPartyMoveX,x
    bra SetPartyReturnDeltaAt92
SetPartyReturnDeltaAt6E:
    lda.w wArmyPartyMoveX,x
    cmp.w wArmyPartyXDistance,x
    bcs SetPartyReturnDeltaAt88
    lda.w wArmyPartyXDistance,x
    sec
    sbc.w wArmyPartyMoveX,x
    sta.w wArmyPartyMoveX,x
    lda.w wArmyPartyXSign,x
    sta.w wArmyPartyMoveLeft,x
    bra SetPartyReturnDeltaAt92
SetPartyReturnDeltaAt88:
    lda.w wArmyPartyMoveX,x
    sec
    sbc.w wArmyPartyXDistance,x
    sta.w wArmyPartyMoveX,x
SetPartyReturnDeltaAt92:
    stz.w wArmyPartyMoveDown,x
    lda.w wArmyPartyHomeY,x
    sec
    sbc.w wArmyPartyTroopY,x
    bcs SetPartyReturnDeltaAtA7
    lda.w wArmyPartyTroopY,x
    sec
    sbc.w wArmyPartyHomeY,x
    bra SetPartyReturnDeltaAtAA
SetPartyReturnDeltaAtA7:
    inc.w wArmyPartyMoveDown,x
SetPartyReturnDeltaAtAA:
    sta.w wArmyPartyMoveY,x
    rts
SetPartyReturnDeltaEnd:
.ENDS

; Orders 09, 1E.
; Use the opposing front group as the new anchor.
.BANK 3 SLOT 0
.ORG $915D
.SECTION "RestoreEnemySpacing" FORCE
RestoreEnemySpacing:
    jsr.w ResetEnemyOrder
    jsr.w LoadEnemyModifiers
    stz.b $2F
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $2C
RestoreEnemySpacingLoop10:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
    lda.b $2F
    bne RestoreEnemySpacingAt1D
    jsr.w EnemyGroupCenter
RestoreEnemySpacingAt1D:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq RestoreEnemySpacingAt6A
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
RestoreEnemySpacingLoop33:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne RestoreEnemySpacingAt64
    dec.b $30
    bit.b #$60
    bne RestoreEnemySpacingAt64
    jsr.w SetEnemyReturnDelta
    lda.w wArmyEnemyMoveLeft,x
    beq RestoreEnemySpacingAt64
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
RestoreEnemySpacingAt64:
    ply
    iny
    lda.b $30
    bne RestoreEnemySpacingLoop33
RestoreEnemySpacingAt6A:
    ply
    iny
    dec.b $2E
    bne RestoreEnemySpacingAt1D
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne RestoreEnemySpacingLoop10
    jsr.w AnnounceEnemyOrder
    rts
RestoreEnemySpacingEnd:
.ENDS

; Combine opposing group and troop displacement with the
; current X and Y and save both movement directions.
.BANK 3 SLOT 0
.ORG $91DB
.SECTION "SetEnemyReturnDelta" FORCE
SetEnemyReturnDelta:
    rep #$20
    stz.b $32
    lda.w wArmyEnemyTroopX,x
    sec
    sbc.b armyMeanX
    bcs SetEnemyReturnDeltaAt14
    inc.b $32
    lda.b armyMeanX
    sec
    sbc.w wArmyEnemyTroopX,x
SetEnemyReturnDeltaAt14:
    sta.b $34
    sep #$20
    lda.b #$00
    xba
    lda.b $2F
    asl a
    tay
    lda.w wArmyEnemyGroupDelta,y
    cmp.b $32
    beq SetEnemyReturnDeltaAt34
    sta.w wArmyEnemyMoveLeft,x
    lda.w $7E71,y
    clc
    adc.b $34
    sta.w wArmyEnemyMoveX,x
    bra SetEnemyReturnDeltaAt5A
SetEnemyReturnDeltaAt34:
    lda.w $7E71,y
    sec
    sbc.b $34
    bcs SetEnemyReturnDeltaAt51
    lda.b $34
    sec
    sbc.w $7E71,y
    sta.w wArmyEnemyMoveX,x
    stz.w wArmyEnemyMoveLeft,x
    lda.b $32
    bne SetEnemyReturnDeltaAt5A
    inc.w wArmyEnemyMoveLeft,x
    bra SetEnemyReturnDeltaAt5A
SetEnemyReturnDeltaAt51:
    sta.w wArmyEnemyMoveX,x
    lda.w wArmyEnemyGroupDelta,y
    sta.w wArmyEnemyMoveLeft,x
SetEnemyReturnDeltaAt5A:
    lda.w wArmyEnemyMoveLeft,x
    cmp.w wArmyEnemyXSign,x
    bne SetEnemyReturnDeltaAt6E
    lda.w wArmyEnemyMoveX,x
    clc
    adc.w wArmyEnemyXDistance,x
    sta.w wArmyEnemyMoveX,x
    bra SetEnemyReturnDeltaAt92
SetEnemyReturnDeltaAt6E:
    lda.w wArmyEnemyMoveX,x
    cmp.w wArmyEnemyXDistance,x
    bcs SetEnemyReturnDeltaAt88
    lda.w wArmyEnemyXDistance,x
    sec
    sbc.w wArmyEnemyMoveX,x
    sta.w wArmyEnemyMoveX,x
    lda.w wArmyEnemyXSign,x
    sta.w wArmyEnemyMoveLeft,x
    bra SetEnemyReturnDeltaAt92
SetEnemyReturnDeltaAt88:
    lda.w wArmyEnemyMoveX,x
    sec
    sbc.w wArmyEnemyXDistance,x
    sta.w wArmyEnemyMoveX,x
SetEnemyReturnDeltaAt92:
    stz.w wArmyEnemyMoveDown,x
    lda.w wArmyEnemyHomeY,x
    sec
    sbc.w wArmyEnemyTroopY,x
    bcs SetEnemyReturnDeltaAtAA
    lda.w wArmyEnemyTroopY,x
    sec
    sbc.w wArmyEnemyHomeY,x
    sta.w wArmyEnemyMoveY,x
    bra SetEnemyReturnDeltaAtB0
SetEnemyReturnDeltaAtAA:
    sta.w wArmyEnemyMoveY,x
    inc.w wArmyEnemyMoveDown,x
SetEnemyReturnDeltaAtB0:
    rts
SetEnemyReturnDeltaEnd:
.ENDS

; Orders 0A.
; Turn the party leader away and allow independent movement.
.BANK 3 SLOT 0
.ORG $928C
.SECTION "ReleasePartyLeader" FORCE
ReleasePartyLeader:
    ldx.w wArmyPartyUnit
    lda.w $0000,x
    bit.b #$E0
    bne ReleasePartyLeaderAt24
    lda.b #$00
    xba
    lda.w $0009,x
    rep #$20
    asl a
    asl a
    tay
    sep #$20
    lda.w $3E28,y
    ora.b #$40
    sta.w $3E28,y
    lda.b #$80
    tsb.w wArmyPartyReady
ReleasePartyLeaderAt24:
    rts
ReleasePartyLeaderEnd:
.ENDS

; Orders 0A.
; Clear horizontal flip and set independent movement.
.BANK 3 SLOT 0
.ORG $92B1
.SECTION "ReleaseEnemyLeader" FORCE
ReleaseEnemyLeader:
    ldx.w wArmyEnemyUnit
    lda.w $0000,x
    bit.b #$E0
    bne ReleaseEnemyLeaderAt24
    lda.b #$00
    xba
    lda.w $0009,x
    rep #$20
    asl a
    asl a
    tay
    sep #$20
    lda.w $3E28,y
    and.b #$BF
    sta.w $3E28,y
    lda.b #$80
    tsb.w wArmyEnemyReady
ReleaseEnemyLeaderAt24:
    rts
ReleaseEnemyLeaderEnd:
.ENDS

; Orders 0B.
; Exchange only the first two groups when both exist.
.BANK 3 SLOT 0
.ORG $92D6
.SECTION "SwapFirstPartyGroups" FORCE
SwapFirstPartyGroups:
    jsr.w ResetPartyOrder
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
SwapFirstPartyGroupsLoop1B:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
    lda.b $2F
    bne SwapFirstPartyGroupsAt30
    lda.w wArmyPartyGroups
    cmp.b #$02
    bcc SwapFirstPartyGroupsAt30
    lda.b #$01
    bra SwapFirstPartyGroupsAt34
SwapFirstPartyGroupsAt30:
    dec a
    beq SwapFirstPartyGroupsAt34
    inc a
SwapFirstPartyGroupsAt34:
    jsr.w SetPartyGroupDelta
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne SwapFirstPartyGroupsLoop1B
    jsr.w AnnouncePartyOrder
    rts
SwapFirstPartyGroupsEnd:
.ENDS

; Orders 0B.
; Exchange the enemy front pair.
.BANK 3 SLOT 0
.ORG $9319
.SECTION "SwapFirstEnemyGroups" FORCE
SwapFirstEnemyGroups:
    jsr.w ResetEnemyOrder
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
SwapFirstEnemyGroupsLoop1B:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
    lda.b $2F
    bne SwapFirstEnemyGroupsAt30
    lda.w wArmyEnemyGroups
    cmp.b #$02
    bcc SwapFirstEnemyGroupsAt30
    lda.b #$01
    bra SwapFirstEnemyGroupsAt34
SwapFirstEnemyGroupsAt30:
    dec a
    beq SwapFirstEnemyGroupsAt34
    inc a
SwapFirstEnemyGroupsAt34:
    jsr.w SetEnemyGroupDelta
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne SwapFirstEnemyGroupsLoop1B
    jsr.w AnnounceEnemyOrder
    rts
SwapFirstEnemyGroupsEnd:
.ENDS

; Orders 0D, 2A.
; Assign behavior one through the penultimate group.
.BANK 3 SLOT 0
.ORG $935C
.SECTION "GuardPartyExceptLast" FORCE
GuardPartyExceptLast:
    jsr.w ResetPartyOrder
    jsr.w LoadPartyModifiers
    lda.w wArmyPartyGroups
    dec a
    sta.b $2C
    beq GuardPartyExceptLastAt18
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
GuardPartyExceptLastAt18:
    jsr.w AnnouncePartyOrder
    rts
GuardPartyExceptLastEnd:
.ENDS

; Orders 0D, 2A.
; Guard up to the last group and stop the effect.
.BANK 3 SLOT 0
.ORG $9378
.SECTION "GuardEnemyExceptLast" FORCE
GuardEnemyExceptLast:
    jsr.w ResetEnemyOrder
    jsr.w LoadEnemyModifiers
    lda.w wArmyEnemyGroups
    dec a
    sta.b $2C
    beq GuardEnemyExceptLastAt18
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
GuardEnemyExceptLastAt18:
    jsr.w AnnounceEnemyOrder
    jsr.w StopArmyEffect
    rts
GuardEnemyExceptLastEnd:
.ENDS

; Orders 0E, 2B.
; Apply behavior one to all but the first group.
.BANK 3 SLOT 0
.ORG $9397
.SECTION "GuardPartyExceptFirst" FORCE
GuardPartyExceptFirst:
    jsr.w ResetPartyOrder
    jsr.w LoadPartyModifiers
    lda.w wArmyPartyGroups
    dec a
    sta.b $2C
    beq GuardPartyExceptFirstAt18
    lda.b #$01
    sta.b $2D
    ldy.w #$0013
    jsr.w AssignPartyBehavior
GuardPartyExceptFirstAt18:
    jsr.w AnnouncePartyOrder
    rts
GuardPartyExceptFirstEnd:
.ENDS

; Orders 0E, 2B.
; Guard the enemy rear and stop the effect.
.BANK 3 SLOT 0
.ORG $93B3
.SECTION "GuardEnemyExceptFirst" FORCE
GuardEnemyExceptFirst:
    jsr.w ResetEnemyOrder
    jsr.w LoadEnemyModifiers
    lda.w wArmyEnemyGroups
    dec a
    sta.b $2C
    beq GuardEnemyExceptFirstAt18
    lda.b #$01
    sta.b $2D
    ldy.w #$0013
    jsr.w AssignEnemyBehavior
GuardEnemyExceptFirstAt18:
    jsr.w AnnounceEnemyOrder
    jsr.w StopArmyEffect
    rts
GuardEnemyExceptFirstEnd:
.ENDS

; Orders 0F, 10.
; Mark half of the front squads according to order 0F or 10.
; Guard all groups behind them.
.BANK 3 SLOT 0
.ORG $93D2
.SECTION "GuardPartyHalf" FORCE
GuardPartyHalf:
    jsr.w ResetPartyOrder
    jsr.w LoadPartyModifiers
    ldy.w #$0000
    phy
    lda.w wArmyPartyGroupSize,y
    lsr a
    sta.b $2E
    lda.w wArmyPartyOrder
    cmp.b #$0F
    beq GuardPartyHalfAt21
    lda.w wArmyPartyGroupSize,y
    sec
    sbc.b $2E
    sta.b $2E
    bra GuardPartyHalfAt38
GuardPartyHalfAt21:
    lda.w wArmyPartyGroupSize,y
    sec
    sbc.b $2E
    sta.b $30
    stz.b $31
    rep #$20
    tya
    clc
    adc.b $30
    tay
    sep #$20
    lda.b $2E
    beq GuardPartyHalfAt76
GuardPartyHalfAt38:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq GuardPartyHalfAt70
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
GuardPartyHalfLoop4E:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne GuardPartyHalfAt6A
    dec.b $30
    bit.b #$60
    bne GuardPartyHalfAt6A
    lda.w wArmyPartyBehavior,x
    ora.b #$01
    sta.w wArmyPartyBehavior,x
GuardPartyHalfAt6A:
    ply
    iny
    lda.b $30
    bne GuardPartyHalfLoop4E
GuardPartyHalfAt70:
    ply
    iny
    dec.b $2E
    bne GuardPartyHalfAt38
GuardPartyHalfAt76:
    ply
    jsr.w NextArmyGroup
    lda.w wArmyPartyGroups
    dec a
    sta.b $2C
    beq GuardPartyHalfAt8C
    lda.b #$01
    sta.b $2D
    ldy.w #$0013
    jsr.w AssignPartyBehavior
GuardPartyHalfAt8C:
    jsr.w AnnouncePartyOrder
    rts
GuardPartyHalfEnd:
.ENDS

; Orders 0F, 10.
; Mark the corresponding enemy half and guard the rear.
.BANK 3 SLOT 0
.ORG $9462
.SECTION "GuardEnemyHalf" FORCE
GuardEnemyHalf:
    jsr.w ResetEnemyOrder
    jsr.w LoadEnemyModifiers
    ldy.w #$0000
    phy
    lda.w wArmyEnemyGroupSize,y
    lsr a
    sta.b $2E
    lda.w wArmyEnemyOrder
    cmp.b #$0F
    beq GuardEnemyHalfAt21
    lda.w wArmyEnemyGroupSize,y
    sec
    sbc.b $2E
    sta.b $2E
    bra GuardEnemyHalfAt38
GuardEnemyHalfAt21:
    lda.w wArmyEnemyGroupSize,y
    sec
    sbc.b $2E
    sta.b $30
    stz.b $31
    rep #$20
    tya
    clc
    adc.b $30
    tay
    sep #$20
    lda.b $2E
    beq GuardEnemyHalfAt76
GuardEnemyHalfAt38:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq GuardEnemyHalfAt70
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
GuardEnemyHalfLoop4E:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne GuardEnemyHalfAt6A
    dec.b $30
    bit.b #$60
    bne GuardEnemyHalfAt6A
    lda.w wArmyEnemyBehavior,x
    ora.b #$01
    sta.w wArmyEnemyBehavior,x
GuardEnemyHalfAt6A:
    ply
    iny
    lda.b $30
    bne GuardEnemyHalfLoop4E
GuardEnemyHalfAt70:
    ply
    iny
    dec.b $2E
    bne GuardEnemyHalfAt38
GuardEnemyHalfAt76:
    ply
    jsr.w NextArmyGroup
    lda.w wArmyEnemyGroups
    dec a
    sta.b $2C
    beq GuardEnemyHalfAt8C
    lda.b #$01
    sta.b $2D
    ldy.w #$0013
    jsr.w AssignEnemyBehavior
GuardEnemyHalfAt8C:
    jsr.w AnnounceEnemyOrder
    rts
GuardEnemyHalfEnd:
.ENDS

; Orders 12.
; Reset, apply all three modifiers and announce.
.BANK 3 SLOT 0
.ORG $94F2
.SECTION "ModifyPartyOnly" FORCE
ModifyPartyOnly:
    jsr.w ResetPartyOrder
    jsr.w LoadPartyModifiers
    jsr.w AnnouncePartyOrder
    rts
ModifyPartyOnlyEnd:
.ENDS

; Orders 12.
; Same sequence for the enemy.
.BANK 3 SLOT 0
.ORG $94FC
.SECTION "ModifyEnemyOnly" FORCE
ModifyEnemyOnly:
    jsr.w ResetEnemyOrder
    jsr.w LoadEnemyModifiers
    jsr.w AnnounceEnemyOrder
    rts
ModifyEnemyOnlyEnd:
.ENDS

; Orders 13.
; Apply behavior two without changing facing.
.BANK 3 SLOT 0
.ORG $9506
.SECTION "SetPartyBehaviorTwo" FORCE
SetPartyBehaviorTwo:
    jsr.w ResetPartyOrder
    lda.w wArmyPartyGroups
    sta.b $2C
    lda.b #$02
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
    jsr.w AnnouncePartyOrder
    rts
SetPartyBehaviorTwoEnd:
.ENDS

; Orders 13.
; Apply behavior two on the opposing side.
.BANK 3 SLOT 0
.ORG $951C
.SECTION "SetEnemyBehaviorTwo" FORCE
SetEnemyBehaviorTwo:
    jsr.w ResetEnemyOrder
    lda.w wArmyEnemyGroups
    sta.b $2C
    lda.b #$02
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
    jsr.w AnnounceEnemyOrder
    rts
SetEnemyBehaviorTwoEnd:
.ENDS

; Orders 19, 1A.
; Apply order modifiers and guard all groups.
.BANK 3 SLOT 0
.ORG $9532
.SECTION "ModifyAndGuardParty" FORCE
ModifyAndGuardParty:
    jsr.w ResetPartyOrder
    jsr.w LoadPartyModifiers
    lda.w wArmyPartyGroups
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
    jsr.w AnnouncePartyOrder
    rts
ModifyAndGuardPartyEnd:
.ENDS

; Orders 19, 1A.
; Apply opposing modifiers and guard all groups.
.BANK 3 SLOT 0
.ORG $954B
.SECTION "ModifyAndGuardEnemy" FORCE
ModifyAndGuardEnemy:
    jsr.w ResetEnemyOrder
    jsr.w LoadEnemyModifiers
    lda.w wArmyEnemyGroups
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
    jsr.w AnnounceEnemyOrder
    rts
ModifyAndGuardEnemyEnd:
.ENDS

; Orders 1B, 1C.
; Use operation 0A under the requested order and restore the
; old order ID. Restore attack and add resolve.
.BANK 3 SLOT 0
.ORG $9564
.SECTION "RefreshPartyStrength" FORCE
RefreshPartyStrength:
    lda.w wArmyPartyOrder
    pha
    lda.w wArmyOrder
    sta.w wArmyPartyOrder
    jsr.w PartyOrderParameterOne
    sta.b $32
    ldy.w #$0000
    lda.w wArmyPartyGroups
    sta.b $2C
    ldx.w #$000A
    jsr.w ApplyPartyOperation
    jsr.w AnnouncePartyOrder
    pla
    sta.w wArmyPartyOrder
    rts
RefreshPartyStrengthEnd:
.ENDS

; Orders 1B, 1C.
; Restore opposing attack and increase resolve.
.BANK 3 SLOT 0
.ORG $9589
.SECTION "RefreshEnemyStrength" FORCE
RefreshEnemyStrength:
    lda.w wArmyEnemyOrder
    pha
    lda.w wArmyOrder
    sta.w wArmyEnemyOrder
    jsr.w EnemyOrderParameterOne
    sta.b $32
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $2C
    ldx.w #$000A
    jsr.w ApplyEnemyOperation
    jsr.w AnnounceEnemyOrder
    pla
    sta.w wArmyEnemyOrder
    rts
RefreshEnemyStrengthEnd:
.ENDS

; Orders 1D.
; Install defense byte two and split behavior at the front.
.BANK 3 SLOT 0
.ORG $95AE
.SECTION "SplitPartyDefense" FORCE
SplitPartyDefense:
    jsr.w ResetPartyOrder
    lda.b #$02
    sta.b $2C
    ldy.w #$002B
    jsr.w SetPartyModifier
    lda.b #$01
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
    lda.w wArmyPartyGroups
    dec a
    sta.b $2C
    beq SplitPartyDefenseAt2D
    lda.b #$02
    sta.b $2D
    ldy.w #$0013
    jsr.w AssignPartyBehavior
SplitPartyDefenseAt2D:
    jsr.w AnnouncePartyOrder
    rts
SplitPartyDefenseEnd:
.ENDS

; Orders 1D.
; Install the opposing defense byte and split behavior.
.BANK 3 SLOT 0
.ORG $95DF
.SECTION "SplitEnemyDefense" FORCE
SplitEnemyDefense:
    jsr.w ResetEnemyOrder
    lda.b #$02
    sta.b $2C
    ldy.w #$002B
    jsr.w SetEnemyModifier
    lda.b #$01
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
    lda.w wArmyEnemyGroups
    dec a
    sta.b $2C
    beq SplitEnemyDefenseAt2D
    lda.b #$02
    sta.b $2D
    ldy.w #$0013
    jsr.w AssignEnemyBehavior
SplitEnemyDefenseAt2D:
    jsr.w AnnounceEnemyOrder
    rts
SplitEnemyDefenseEnd:
.ENDS

; Orders 2C.
; Guard all members except the active party leader.
.BANK 3 SLOT 0
.ORG $9610
.SECTION "ProtectPartyLeader" FORCE
ProtectPartyLeader:
    jsr.w ResetPartyOrder
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs ProtectPartyLeaderAt25
    jsr.w LoadPartyModifiers
    lda.w wArmyPartyGroups
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignPartyBehavior
    ldx.w wArmyPartyUnit
    stz.w $0001,x
    jsr.w AnnouncePartyOrder
ProtectPartyLeaderAt25:
    rts
ProtectPartyLeaderEnd:
.ENDS

; Orders 2C.
; Exempt the enemy leader from behavior one.
.BANK 3 SLOT 0
.ORG $9636
.SECTION "ProtectEnemyLeader" FORCE
ProtectEnemyLeader:
    jsr.w ResetEnemyOrder
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs ProtectEnemyLeaderAt25
    jsr.w LoadEnemyModifiers
    lda.w wArmyEnemyGroups
    sta.b $2C
    lda.b #$01
    sta.b $2D
    ldy.w #$0000
    jsr.w AssignEnemyBehavior
    ldx.w wArmyEnemyUnit
    stz.w $0001,x
    jsr.w AnnounceEnemyOrder
ProtectEnemyLeaderAt25:
    rts
ProtectEnemyLeaderEnd:
.ENDS
