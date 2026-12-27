; Walk groups, squads and troop indices. Count eligible slots
; at 34 and accumulate the requested property at 36.
.BANK 3 SLOT 0
.ORG $633D
.SECTION "SumPartyTroopMetric" FORCE
SumPartyTroopMetric:
    stz.b $34
    stz.b $36
    stz.b $37
SumPartyTroopMetricLoop06:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
SumPartyTroopMetricLoop0C:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w $6E2D,x
    sta.b $30
    beq SumPartyTroopMetricAt64
    rep #$20
    lda.w $6E2B,x
    tay
    sep #$20
SumPartyTroopMetricLoop22:
    phy
    lda.w $6EAB,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne SumPartyTroopMetricAt5E
    dec.b $30
    bit.b #$60
    bne SumPartyTroopMetricAt5E
    inc.b $34
    stx.b $38
    lda.b #$00
    xba
    lda.b $32
    beq SumPartyTroopMetricAt5E
    cmp.b #$18
    bcs SumPartyTroopMetricAt4E
    sec
    sbc.b #$0D
    tax
    jsr (ArmyPartyMetrics+8,x)
    bra SumPartyTroopMetricAt55
SumPartyTroopMetricAt4E:
    sec
    sbc.b #$18
    tax
    jsr (ArmyPartyMetrics,x)
SumPartyTroopMetricAt55:
    rep #$20
    clc
    adc.b $36
    sta.b $36
    sep #$20
SumPartyTroopMetricAt5E:
    ply
    iny
    lda.b $30
    bne SumPartyTroopMetricLoop22
SumPartyTroopMetricAt64:
    ply
    iny
    dec.b $2E
    bne SumPartyTroopMetricLoop0C
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne SumPartyTroopMetricLoop06
    rts
SumPartyTroopMetricEnd:
.ENDS

; Adjust attack and add the leader factor times resolve / 32.
.BANK 3 SLOT 0
.ORG $63BA
.SECTION "PartyAttackMetric" FORCE
PartyAttackMetric:
    ldx.b $38
    lda.w wArmyPartyResolve,x
    jsr.w AdjustPartyResolve
    sta.b armyDividend
    stz.b $71
    lda.b #$20
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    sta.b armyFactor
    lda.w wArmyPartyAttackScale
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.b #$00
    xba
    lda.w wArmyPartyAttack,x
    jsr.w ModifyPartyAttack
    rep #$20
    clc
    adc.b armyProduct
    rts
    sep #$20
PartyAttackMetricEnd:
.ENDS

; Apply the defense modifier. Behavior bit zero in the low
; position adds the resolve bonus.
.BANK 3 SLOT 0
.ORG $63EA
.SECTION "PartyDefenseMetric" FORCE
PartyDefenseMetric:
    ldx.b $38
    lda.w wArmyPartyDefense,x
    jsr.w ModifyPartyDefense
    sta.b $38
    stz.b $39
    lda.w wArmyPartyBehavior,x
    bit.b #$01
    beq PartyDefenseMetricAt39
    lda.w wArmyPartyResolve,x
    jsr.w AdjustPartyResolve
    sta.b armyDividend
    stz.b $71
    lda.b #$20
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    sta.b armyFactor
    lda.w wArmyPartyDefenseScale
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    rep #$20
    lda.b $38
    clc
    adc.b armyProduct
    sta.b $38
PartyDefenseMetricAt39:
    rep #$20
    lda.b $38
    rts
    sep #$20
PartyDefenseMetricEnd:
.ENDS

; Read and adjust troop byte 1C.
.BANK 3 SLOT 0
.ORG $642A
.SECTION "PartySpeedMetric" FORCE
PartySpeedMetric:
    ldx.b $38
    lda.b #$00
    xba
    lda.w wArmyPartySpeed,x
    jsr.w ModifyPartySpeed
    rts
PartySpeedMetricEnd:
.ENDS

; Apply both global adjustments to troop byte 1E.
.BANK 3 SLOT 0
.ORG $6436
.SECTION "PartyResolveMetric" FORCE
PartyResolveMetric:
    ldx.b $38
    lda.w wArmyPartyResolve,x
    jsr.w AdjustPartyResolve
    rts
PartyResolveMetricEnd:
.ENDS

; Clamp a negative X position to zero.
.BANK 3 SLOT 0
.ORG $643F
.SECTION "PartyPositionMetric" FORCE
PartyPositionMetric:
    ldx.b $38
    rep #$20
    lda.w wArmyPartyTroopX,x
    bit.w #$8000
    beq PartyPositionMetricAt0F
    lda.w #$0000
PartyPositionMetricAt0F:
    rts
PartyPositionMetricEnd:
.ENDS

; Enemy rows use their own membership and selector tables.
.BANK 3 SLOT 0
.ORG $6451
.SECTION "SumEnemyTroopMetric" FORCE
SumEnemyTroopMetric:
    stz.b $34
    stz.b $36
    stz.b $37
SumEnemyTroopMetricLoop06:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
SumEnemyTroopMetricLoop0C:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w $7DBA,x
    sta.b $30
    beq SumEnemyTroopMetricAt64
    rep #$20
    lda.w $7DB8,x
    tay
    sep #$20
SumEnemyTroopMetricLoop22:
    phy
    lda.w $7E38,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne SumEnemyTroopMetricAt5E
    dec.b $30
    bit.b #$60
    bne SumEnemyTroopMetricAt5E
    inc.b $34
    stx.b $38
    lda.b #$00
    xba
    lda.b $32
    beq SumEnemyTroopMetricAt5E
    cmp.b #$18
    bcs SumEnemyTroopMetricAt4E
    sec
    sbc.b #$0D
    tax
    jsr (ArmyEnemyMetrics+8,x)
    bra SumEnemyTroopMetricAt55
SumEnemyTroopMetricAt4E:
    sec
    sbc.b #$18
    tax
    jsr (ArmyEnemyMetrics,x)
SumEnemyTroopMetricAt55:
    rep #$20
    clc
    adc.b $36
    sta.b $36
    sep #$20
SumEnemyTroopMetricAt5E:
    ply
    iny
    lda.b $30
    bne SumEnemyTroopMetricLoop22
SumEnemyTroopMetricAt64:
    ply
    iny
    dec.b $2E
    bne SumEnemyTroopMetricLoop0C
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne SumEnemyTroopMetricLoop06
    rts
SumEnemyTroopMetricEnd:
.ENDS

; Apply enemy attack and resolve bonuses.
.BANK 3 SLOT 0
.ORG $64CE
.SECTION "EnemyAttackMetric" FORCE
EnemyAttackMetric:
    ldx.b $38
    lda.w wArmyEnemyResolve,x
    jsr.w AdjustEnemyResolve
    sta.b armyDividend
    stz.b $71
    lda.b #$20
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    sta.b armyFactor
    lda.w wArmyEnemyAttackScale
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.b #$00
    xba
    lda.w wArmyEnemyAttack,x
    jsr.w ModifyEnemyAttack
    rep #$20
    clc
    adc.b armyProduct
    rts
    sep #$20
EnemyAttackMetricEnd:
.ENDS

; The base adjustment calls the party defense helper at 6B80.
; The bonus still uses the enemy scale.
.BANK 3 SLOT 0
.ORG $64FE
.SECTION "EnemyDefenseMetric" FORCE
EnemyDefenseMetric:
    ldx.b $38
    lda.w wArmyEnemyDefense,x
    jsr.w ModifyPartyDefense
    sta.b $38
    stz.b $39
    lda.w wArmyEnemyBehavior,x
    bit.b #$01
    beq EnemyDefenseMetricAt39
    lda.w wArmyEnemyResolve,x
    jsr.w AdjustEnemyResolve
    sta.b armyDividend
    stz.b $71
    lda.b #$20
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    sta.b armyFactor
    lda.w wArmyEnemyDefenseScale
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    rep #$20
    lda.b $38
    clc
    adc.b armyProduct
    sta.b $38
EnemyDefenseMetricAt39:
    rep #$20
    lda.b $38
    rts
    sep #$20
EnemyDefenseMetricEnd:
.ENDS

; Read and adjust enemy troop byte 1C.
.BANK 3 SLOT 0
.ORG $653E
.SECTION "EnemySpeedMetric" FORCE
EnemySpeedMetric:
    ldx.b $38
    lda.b #$00
    xba
    lda.w wArmyEnemySpeed,x
    jsr.w ModifyEnemySpeed
    rts
EnemySpeedMetricEnd:
.ENDS

; Return the adjusted opposing field 1E.
.BANK 3 SLOT 0
.ORG $654A
.SECTION "EnemyResolveMetric" FORCE
EnemyResolveMetric:
    ldx.b $38
    lda.w wArmyEnemyResolve,x
    jsr.w AdjustEnemyResolve
    rts
EnemyResolveMetricEnd:
.ENDS

; Clamp negative enemy X to zero.
.BANK 3 SLOT 0
.ORG $6553
.SECTION "EnemyPositionMetric" FORCE
EnemyPositionMetric:
    ldx.b $38
    rep #$20
    lda.w wArmyEnemyTroopX,x
    bit.w #$8000
    beq EnemyPositionMetricAt0F
    lda.w #$0000
EnemyPositionMetricAt0F:
    rts
EnemyPositionMetricEnd:
.ENDS

; Search eight order IDs at X+14 and return the slot or FF in 2E.
.BANK 3 SLOT 0
.ORG $6565
.SECTION "FindArmyOrder" FORCE
FindArmyOrder:
    lda.b #$08
    sta.b $30
    stz.b $31
FindArmyOrderLoop06:
    lda.w $0014,x
    cmp.b $2E
    beq FindArmyOrderAt18
    inx
    inc.b $31
    dec.b $30
    bne FindArmyOrderLoop06
    lda.b #$FF
    bra FindArmyOrderAt1A
FindArmyOrderAt18:
    lda.b $31
FindArmyOrderAt1A:
    sta.b $2E
    rts
FindArmyOrderEnd:
.ENDS

; Remove the troop and start its effect with side zero.
.BANK 3 SLOT 0
.ORG $6582
.SECTION "DefeatPartyTroop" FORCE
DefeatPartyTroop:
    jsr.w RetirePartyTroop
    phx
    rep #$20
    txa
    clc
    adc.w #$6F31
    sta.b $2E
    sep #$20
    stz.b $30
    jsr.w QueueArmyReaction
    plx
    rts
DefeatPartyTroopEnd:
.ENDS

; Zero strength and marks, set absent, update squad and party
; counts and increment the first subtotal.
.BANK 3 SLOT 0
.ORG $6598
.SECTION "RetirePartyTroop" FORCE
RetirePartyTroop:
    stz.w wArmyPartyStrength,x
    stz.w wArmyPartyMarks,x
    lda.b #$01
    trb.b $2E
    lda.b #$80
    tsb.b $2E
    lda.b $2E
    sta.w wArmyPartyTroop,x
    phx
    lda.w wArmyPartySquad,x
    jsr.w IndexArmySquad
    dec.w $6E2D,x
    dec.w wArmyPartyCount
    inc.w $6CE9
    plx
    rts
RetirePartyTroopEnd:
.ENDS

; Remove the troop and start its effect with side 80.
.BANK 3 SLOT 0
.ORG $65BD
.SECTION "DefeatEnemyTroop" FORCE
DefeatEnemyTroop:
    jsr.w RetireEnemyTroop
    phx
    rep #$20
    txa
    clc
    adc.w #$75C1
    sta.b $2E
    sep #$20
    lda.b #$80
    sta.b $30
    jsr.w QueueArmyReaction
    plx
    rts
DefeatEnemyTroopEnd:
.ENDS

; Same update using the enemy counters.
.BANK 3 SLOT 0
.ORG $65D5
.SECTION "RetireEnemyTroop" FORCE
RetireEnemyTroop:
    stz.w wArmyEnemyStrength,x
    stz.w wArmyEnemyMarks,x
    lda.b #$01
    trb.b $2E
    lda.b #$80
    tsb.b $2E
    lda.b $2E
    sta.w wArmyEnemyTroop,x
    phx
    lda.w wArmyEnemySquad,x
    jsr.w IndexArmySquad
    dec.w $7DBA,x
    dec.w wArmyEnemyCount
    inc.w $6CEC
    plx
    rts
RetireEnemyTroopEnd:
.ENDS

; Enter selection mode two and update until confirmation or cancel.
.BANK 3 SLOT 0
.ORG $65FA
.SECTION "WaitArmyOrder" FORCE
WaitArmyOrder:
    ldx.w #$0002
    stx.b armyOrderListMode
    jsr.w WaitStrategyFrame
    jsr.w OpenArmyOrderMenu
WaitArmyOrderLoop0B:
    jsr.w WaitStrategyFrame
    jsr.w UpdateArmyKeys
    jsr.w DispatchArmySelection
    jsr.w TickArmyEffects
    jsr.w PulseArmyColors
    ldx.b armyOrderListMode
    cpx.w #$0000
    bne WaitArmyOrderLoop0B
    lda.b armyKeyHigh
    bit.b #$80
    beq WaitArmyOrderAt2A
    jsr.w PlayPartyOrderEffect
WaitArmyOrderAt2A:
    jsr.w WaitStrategyFrame
    rts
WaitArmyOrderEnd:
.ENDS

; Mode four. Changing a row copies an entire 08C8-byte
; formation snapshot, with the second snapshot 1000 bytes later.
.BANK 3 SLOT 0
.ORG $6628
.SECTION "WaitArmyFormation" FORCE
WaitArmyFormation:
    ldx.w #$0004
    stx.b armyOrderListMode
WaitArmyFormationLoop05:
    stz.w $0090
WaitArmyFormationLoop08:
    jsr.w WaitStrategyFrame
    jsr.w UpdateArmyKeys
    lda.w $0090
    beq WaitArmyFormationAt34
    jsr.w WaitPartyArmyReady
    ldx.w #$0000
    txy
    lda.w $0089
    beq WaitArmyFormationAt22
    ldx.w #$1000
WaitArmyFormationAt22:
    lda.w wArmyFormationOne,x
    sta.w wArmyPartyGroups,y
    inx
    iny
    cpy.w #$08C8
    bcc WaitArmyFormationAt22
    jsr.w WaitStrategyFrame
    bra WaitArmyFormationLoop05
WaitArmyFormationAt34:
    jsr.w DispatchArmySelection
    jsr.w TickArmyEffects
    jsr.w PulseArmyColors
    ldx.b armyOrderListMode
    cpx.w #$0000
    bne WaitArmyFormationLoop08
    jsr.w WaitStrategyFrame
    rts
WaitArmyFormationEnd:
.ENDS
