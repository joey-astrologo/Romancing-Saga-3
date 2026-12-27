; Alternate contact detection and resolution. Apply terrain before
; and after movement, refresh sprites and regroup before leader checks.
.BANK 3 SLOT 0
.ORG $4C73
.SECTION "StepPartyArmy" FORCE
StepPartyArmy:
    jsr.w MeasurePartyResolve
    lda.b #$08
    bit.b armyState
    beq StepPartyArmyAt5F
    lda.b #$02
    trb.b armyOptions
    lda.b #$05
    tsb.b armyOptions
    lda.w wArmyPartyCount
    sta.b $2C
    ldy.w #$6F31
    jsr.w ApplyArmyTerrain
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    jsr.w AdvancePartyOrder
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    lda.b #$04
    trb.b armyOptions
    lda.w wArmyPartyCount
    sta.b $2C
    ldy.w #$6F31
    jsr.w ApplyArmyTerrain
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    lda.w wArmyPartyCount
    sta.b $2C
    ldx.w #$6F31
    jsr.w UpdateArmyObjects
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    jsr.w CompactPartyArmyGroups
    jsr.w CheckPartyRegroup
    bne StepPartyArmyAt62
    lda.b #$01
    tsb.b armyState
    bra StepPartyArmyAt62
StepPartyArmyAt5F:
    jsr.w ScanPartyContact
StepPartyArmyAt62:
    rts
StepPartyArmyEnd:
.ENDS

; Mirror the party sequence. After both halves, resume the
; enemy script and reset side and phase bits.
.BANK 3 SLOT 0
.ORG $4CD6
.SECTION "StepEnemyArmy" FORCE
StepEnemyArmy:
    jsr.w MeasureEnemyResolve
    lda.b #$08
    bit.b armyState
    beq StepEnemyArmyAt6C
    lda.b #$01
    trb.b armyOptions
    lda.b #$06
    tsb.b armyOptions
    lda.w wArmyEnemyCount
    sta.b $2C
    ldy.w #$75C1
    jsr.w ApplyArmyTerrain
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    jsr.w AdvanceEnemyOrder
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    lda.b #$04
    trb.b armyOptions
    lda.w wArmyEnemyCount
    sta.b $2C
    ldy.w #$75C1
    jsr.w ApplyArmyTerrain
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    lda.w wArmyEnemyCount
    sta.b $2C
    ldx.w #$75C1
    jsr.w UpdateArmyObjects
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    jsr.w CompactEnemyArmyGroups
    jsr.w CheckEnemyRegroup
    bne StepEnemyArmyAt6F
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    jsr.w StartArmyScript
    lda.b #$08
    trb.b armyState
    lda.b #$01
    trb.b armyState
    bra StepEnemyArmyAt6F
StepEnemyArmyAt6C:
    jsr.w ScanEnemyContact
StepEnemyArmyAt6F:
    rts
StepEnemyArmyEnd:
.ENDS

; Process up to eight occupied slots per call. Remember the
; next byte offset and number of occupied troops processed.
.BANK 3 SLOT 0
.ORG $4D46
.SECTION "ScanPartyContact" FORCE
ScanPartyContact:
    lda.b #$04
    bit.b armyState
    bne ScanPartyContactAt17
    tsb.b armyState
    stz.w wArmyProcessed
    stz.w $6CF2
    ldx.w #$0000
    stx.w wArmyScanOffset
    stx.w $6CF3
ScanPartyContactAt17:
    stz.b $2C
    ldx.w #$FFFF
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs ScanPartyContactAt26
    ldx.w wArmyEnemyUnit
ScanPartyContactAt26:
    stx.b $4A
    ldx.w #$0010
    stx.b $4C
    ldx.w #$0010
    stx.b $4E
    ldx.w wArmyScanOffset
ScanPartyContactLoop35:
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne ScanPartyContactAt63
    inc.b $2C
    inc.w wArmyProcessed
    bit.b #$60
    bne ScanPartyContactAt63
    stz.w wArmyPartyInflicted,x
    stz.w $6F5A,x
    jsr.w FindPartyContact
    lda.b $3C
    bne ScanPartyContactAt60
    lda.w wArmyPartyOrder
    xba
    lda.b #$03
    jsr.w ArmyContactCost
    jsr.w SpendPartyResolve
    bra ScanPartyContactAt63
ScanPartyContactAt60:
    jsr.w ResolvePartyContact
ScanPartyContactAt63:
    jsr.w NextArmyTroop
    sep #$20
    lda.w wArmyProcessed
    cmp.w wArmyPartyCount
    bcc ScanPartyContactAt7A
    lda.b #$04
    trb.b armyState
    lda.b #$01
    tsb.b armyState
    bra ScanPartyContactAt83
ScanPartyContactAt7A:
    lda.b $2C
    cmp.b #$08
    bcs ScanPartyContactAt83
    jmp.w ScanPartyContactLoop35
ScanPartyContactAt83:
    stx.w wArmyScanOffset
    rts
ScanPartyContactEnd:
.ENDS

; Scan the other direction. Set state 08 for the resolution
; pass on reaching the enemy count.
.BANK 3 SLOT 0
.ORG $4DCD
.SECTION "ScanEnemyContact" FORCE
ScanEnemyContact:
    lda.b #$04
    bit.b armyState
    bne ScanEnemyContactAt17
    tsb.b armyState
    stz.w wArmyProcessed
    stz.w $7C51
    ldx.w #$0000
    stx.w wArmyScanOffset
    stx.w $7C52
ScanEnemyContactAt17:
    stz.b $2C
    ldx.w #$FFFF
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs ScanEnemyContactAt26
    ldx.w wArmyPartyUnit
ScanEnemyContactAt26:
    stx.b $4A
    ldx.w #$0000
    stx.b $4C
    ldx.w #$0010
    stx.b $4E
    ldx.w wArmyScanOffset
ScanEnemyContactLoop35:
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne ScanEnemyContactAt63
    inc.b $2C
    inc.w wArmyProcessed
    bit.b #$60
    bne ScanEnemyContactAt63
    stz.w wArmyEnemyInflicted,x
    stz.w $75EA,x
    jsr.w FindEnemyContact
    lda.b $3C
    bne ScanEnemyContactAt60
    lda.w wArmyEnemyOrder
    xba
    lda.b #$03
    jsr.w ArmyContactCost
    jsr.w SpendEnemyResolve
    bra ScanEnemyContactAt63
ScanEnemyContactAt60:
    jsr.w ResolveEnemyContact
ScanEnemyContactAt63:
    jsr.w NextArmyTroop
    sep #$20
    lda.w wArmyProcessed
    cmp.w wArmyEnemyCount
    bcc ScanEnemyContactAt7E
    lda.b #$04
    trb.b armyState
    lda.b #$01
    trb.b armyState
    lda.b #$08
    tsb.b armyState
    bra ScanEnemyContactAt87
ScanEnemyContactAt7E:
    lda.b $2C
    cmp.b #$08
    bcs ScanEnemyContactAt87
    jmp.w ScanEnemyContactLoop35
ScanEnemyContactAt87:
    stx.w wArmyScanOffset
    rts
ScanEnemyContactEnd:
.ENDS

; Prepare an enemy scan from the party position. Large units
; raise the tested Y by sixteen.
.BANK 3 SLOT 0
.ORG $4E58
.SECTION "FindPartyContact" FORCE
FindPartyContact:
    lda.w $6F3F,x
    sta.b $33
    lda.w wArmyPartyTroopX,x
    sta.b $32
    lda.w wArmyPartyTroopY,x
    sta.b $36
    stz.b $37
    lda.w wArmyEnemyCount
    sta.b $38
    ldy.w #$75C1
    lda.w wArmyPartySize,x
    cmp.b #$00
    beq FindPartyContactAt2F
    rep #$20
    lda.b $36
    clc
    adc.w #$0010
    sta.b $36
    lda.w #$0000
    bra FindPartyContactAt32
FindPartyContactAt2F:
    lda.w wArmyPartySize,x
FindPartyContactAt32:
    sep #$20
    jsr.w IntersectArmyTroops
    rts
FindPartyContactEnd:
.ENDS

; Prepare a party scan. For a nonzero size add sixteen on
; both axes.
.BANK 3 SLOT 0
.ORG $4E90
.SECTION "FindEnemyContact" FORCE
FindEnemyContact:
    lda.w $75CF,x
    sta.b $33
    lda.w wArmyEnemyTroopX,x
    sta.b $32
    lda.w wArmyEnemyTroopY,x
    sta.b $36
    stz.b $37
    lda.w wArmyPartyCount
    sta.b $38
    ldy.w #$6F31
    lda.w wArmyEnemySize,x
    cmp.b #$00
    beq FindEnemyContactAt37
    rep #$20
    lda.b $32
    clc
    adc.w #$0010
    sta.b $32
    lda.b $36
    clc
    adc.w #$0010
    sta.b $36
    lda.w #$0000
    bra FindEnemyContactAt3A
FindEnemyContactAt37:
    lda.w wArmyEnemySize,x
FindEnemyContactAt3A:
    sep #$20
    jsr.w IntersectArmyTroops
    rts
FindEnemyContactEnd:
.ENDS

; Scan until first inclusive overlap or opposing count exhausted.
; Ignore flags E0. The extra offsets clear after the first slot.
.BANK 3 SLOT 0
.ORG $4ED0
.SECTION "IntersectArmyTroops" FORCE
IntersectArmyTroops:
    stz.b $3C
    stz.b $3D
    bit.b #$02
    bne IntersectArmyTroopsAt2C
    rep #$20
    lda.b $32
    sec
    sbc.w #$0000
    sta.b $30
    lda.b $32
    clc
    adc.w #$0010
    sta.b $32
    lda.b $36
    sec
    sbc.w #$0000
    sta.b $34
    lda.b $36
    clc
    adc.w #$0010
    sta.b $36
    bra IntersectArmyTroopsAt4E
IntersectArmyTroopsAt2C:
    rep #$20
    lda.b $32
    sec
    sbc.w #$0000
    sta.b $30
    lda.b $32
    clc
    adc.w #$0020
    sta.b $32
    lda.b $36
    sec
    sbc.w #$0000
    sta.b $34
    lda.b $36
    clc
    adc.w #$0020
    sta.b $36
IntersectArmyTroopsAt4E:
    sep #$20
IntersectArmyTroopsLoop50:
    lda.w $0000,y
    bit.b #$80
    bne IntersectArmyTroopsAtBD
    dec.b $38
    bit.b #$60
    bne IntersectArmyTroopsAtBD
    lda.b #$10
    sta.b $3A
    stz.b $3B
    lda.w $000A,y
    beq IntersectArmyTroopsAt87
    lda.w $000F,y
    clc
    adc.b $4E
    cmp.b $36
    beq IntersectArmyTroopsAt7B
    bcs IntersectArmyTroopsAtBD
    clc
    adc.b $3A
    cmp.b $34
    bcc IntersectArmyTroopsAtBD
IntersectArmyTroopsAt7B:
    rep #$20
    lda.w $000D,y
    clc
    adc.b $4C
    bra IntersectArmyTroopsAt9C
    sep #$20
IntersectArmyTroopsAt87:
    lda.w $000F,y
    cmp.b $36
    beq IntersectArmyTroopsAt97
    bcs IntersectArmyTroopsAtBD
    clc
    adc.b $3A
    cmp.b $34
    bcc IntersectArmyTroopsAtBD
IntersectArmyTroopsAt97:
    rep #$20
    lda.w $000D,y
IntersectArmyTroopsAt9C:
    bit.w #$8000
    bne IntersectArmyTroopsAtA8
    sec
    sbc.b $32
    beq IntersectArmyTroopsAtA8
    bcs IntersectArmyTroopsAtBD
IntersectArmyTroopsAtA8:
    lda.b $30
    bit.w #$8000
    bne IntersectArmyTroopsAtB9
    lda.w $000D,y
    clc
    adc.b $3A
    cmp.b $30
    bcc IntersectArmyTroopsAtBD
IntersectArmyTroopsAtB9:
    inc.b $3C
    bra IntersectArmyTroopsAtD2
IntersectArmyTroopsAtBD:
    rep #$20
    tya
    clc
    adc.w #$002A
    tay
    stz.b $4C
    stz.b $4E
    sep #$20
    lda.b $38
    beq IntersectArmyTroopsAtD2
    jmp.w IntersectArmyTroopsLoop50
IntersectArmyTroopsAtD2:
    sep #$20
    rts
IntersectArmyTroopsEnd:
.ENDS

; Flag contact and choose the order cost by behavior bits.
; Otherwise scale the target defense and attacker strength separately.
.BANK 3 SLOT 0
.ORG $4FA5
.SECTION "ResolvePartyContact" FORCE
ResolvePartyContact:
    phx
    lda.w wArmyPartyTroop,x
    ora.b #$01
    sta.w wArmyPartyTroop,x
    lda.w wArmyPartyBehavior,x
    bit.b #$01
    beq ResolvePartyContactAt1F
    lda.w wArmyPartyOrder
    xba
    lda.b #$01
    jsr.w ArmyContactCost
    jsr.w SpendPartyResolve
    jmp.w RecordPartyDamageAt17
ResolvePartyContactAt1F:
    bit.b #$02
    beq ResolvePartyContactAt36
    lda.w wArmyPartyOrder
    xba
    lda.b #$02
    jsr.w ArmyContactCost
    jsr.w SpendPartyResolve
    rep #$20
    jmp.w RollPartyAttackAt61
    sep #$20
ResolvePartyContactAt36:
    lda.w $001A,y
    jsr.w ModifyEnemyDefense
    sta.b $2E
    stz.b $2F
    lda.w $0001,y
    bit.b #$01
    beq ResolvePartyContactAt71
    lda.w $001E,y
    jsr.w AdjustEnemyResolve
    sta.b armyDividend
    stz.b $71
    lda.b #$20
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    pha
    lda.w wArmyEnemyDefenseScale
    sta.b armyMultiplier
    pla
    sta.b armyFactor
    jsr.w MultiplyArmyFactors
    rep #$20
    lda.b $2E
    clc
    adc.b armyProduct
    sta.b $2E
    sep #$20
ResolvePartyContactAt71:
    lda.b $2E
    sta.b $71
    stz.b armyDividend
    lda.b #$64
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    pha
    lda.b $75
    pha
    lda.w $7C7E
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b armyScale
    clc
    adc.w $7C7F
    sta.b armyFactor
    pla
    sta.b $73
    pla
    sta.b armyDivisor
    jsr.w MultiplyArmyWordByte
    lda.b $75
    sta.b $2E
    lda.b armyRemainder
    sta.b $2F
    lda.w wArmyPartyOrder
    xba
    lda.b #$00
    jsr.w ArmyContactCost
    jsr.w SpendPartyResolve
ResolvePartyContactEnd:
.ENDS

; Combine adjusted attack, resolve and leader multiplier.
; A negative difference generates pushback and zero damage.
.BANK 3 SLOT 0
.ORG $5056
.SECTION "RollPartyAttack" FORCE
RollPartyAttack:
    jsr.w AdjustPartyResolve
    sta.b armyDividend
    stz.b $71
    lda.b #$20
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    pha
    lda.w wArmyPartyAttackScale
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b armyScale
    sta.b armyMultiplier
    pla
    sta.b armyFactor
    jsr.w MultiplyArmyFactors
    lda.w wArmyPartyAttack,x
    jsr.w ModifyPartyAttack
    clc
    adc.b armyProduct
    sta.b $71
    stz.b armyDividend
    lda.b #$64
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    pha
    lda.b $75
    pha
    lda.w $6F27
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b armyScale
    clc
    adc.w $6F28
    sta.b armyFactor
    pla
    sta.b $73
    pla
    sta.b armyDivisor
    jsr.w MultiplyArmyWordByte
    rep #$20
    lda.b $75
    sec
    sbc.b $2E
    sta.b $2E
    bcs RecordPartyDamage
RollPartyAttackAt61:
    stz.b $2E
    jsr.w QueuePartyPush
RollPartyAttackEnd:
.ENDS

; Save the dealt amount and accumulate both opposing fields
; for pushback and damage. Return with the troop index restored.
.BANK 3 SLOT 0
.ORG $50BC
.SECTION "RecordPartyDamage" FORCE
RecordPartyDamage:
    lda.b $2E
    sta.w wArmyPartyInflicted,x
    clc
    adc.w $0022,y
    sta.w $0022,y
    lda.w $0020,y
    clc
    adc.b $2E
    sta.w $0020,y
    sep #$20
RecordPartyDamageAt17:
    plx
    rts
RecordPartyDamageEnd:
.ENDS

; Opposite-side calculation using the party defense modifier.
.BANK 3 SLOT 0
.ORG $50D5
.SECTION "ResolveEnemyContact" FORCE
ResolveEnemyContact:
    phx
    lda.w wArmyEnemyTroop,x
    ora.b #$01
    sta.w wArmyEnemyTroop,x
    lda.w wArmyEnemyBehavior,x
    bit.b #$01
    beq ResolveEnemyContactAt1F
    lda.w wArmyEnemyOrder
    xba
    lda.b #$01
    jsr.w ArmyContactCost
    jsr.w SpendEnemyResolve
    jmp.w RecordEnemyDamageAt17
ResolveEnemyContactAt1F:
    bit.b #$02
    beq ResolveEnemyContactAt36
    lda.w wArmyEnemyOrder
    xba
    lda.b #$02
    jsr.w ArmyContactCost
    jsr.w SpendEnemyResolve
    rep #$20
    jmp.w RollEnemyAttackAt61
    sep #$20
ResolveEnemyContactAt36:
    lda.w $001A,y
    jsr.w ModifyPartyDefense
    sta.b $2E
    stz.b $2F
    lda.w $0001,y
    bit.b #$01
    beq ResolveEnemyContactAt71
    lda.w $001E,y
    jsr.w AdjustPartyResolve
    sta.b armyDividend
    stz.b $71
    lda.b #$20
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    pha
    lda.w wArmyPartyDefenseScale
    sta.b armyMultiplier
    pla
    sta.b armyFactor
    jsr.w MultiplyArmyFactors
    rep #$20
    lda.b $2E
    clc
    adc.b armyProduct
    sta.b $2E
    sep #$20
ResolveEnemyContactAt71:
    lda.b $2E
    sta.b $71
    stz.b armyDividend
    lda.b #$64
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    pha
    lda.b $75
    pha
    lda.w $6F29
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b armyScale
    clc
    adc.w $6F2A
    sta.b armyFactor
    pla
    sta.b $73
    pla
    sta.b armyDivisor
    jsr.w MultiplyArmyWordByte
    lda.b $75
    sta.b $2E
    lda.b armyRemainder
    sta.b $2F
    lda.w wArmyEnemyOrder
    xba
    lda.b #$00
    jsr.w ArmyContactCost
    jsr.w SpendEnemyResolve
ResolveEnemyContactEnd:
.ENDS

; Roll enemy strength and subtract the party defense result.
.BANK 3 SLOT 0
.ORG $5186
.SECTION "RollEnemyAttack" FORCE
RollEnemyAttack:
    jsr.w AdjustEnemyResolve
    sta.b armyDividend
    stz.b $71
    lda.b #$20
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    pha
    lda.w wArmyEnemyAttackScale
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b armyScale
    sta.b armyMultiplier
    pla
    sta.b armyFactor
    jsr.w MultiplyArmyFactors
    lda.w wArmyEnemyAttack,x
    jsr.w ModifyEnemyAttack
    clc
    adc.b armyProduct
    sta.b $71
    stz.b armyDividend
    lda.b #$64
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    pha
    lda.b $75
    pha
    lda.w $7C7C
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b armyScale
    clc
    adc.w $7C7D
    sta.b armyFactor
    pla
    sta.b $73
    pla
    sta.b armyDivisor
    jsr.w MultiplyArmyWordByte
    rep #$20
    lda.b $75
    sec
    sbc.b $2E
    sta.b $2E
    bcs RecordEnemyDamage
RollEnemyAttackAt61:
    stz.b $2E
    jsr.w QueueEnemyPush
RollEnemyAttackEnd:
.ENDS

; Update opposing pushback and damage accumulators.
.BANK 3 SLOT 0
.ORG $51EC
.SECTION "RecordEnemyDamage" FORCE
RecordEnemyDamage:
    lda.b $2E
    sta.w wArmyEnemyInflicted,x
    clc
    adc.w $0022,y
    sta.w $0022,y
    lda.w $0020,y
    clc
    adc.b $2E
    sta.w $0020,y
    sep #$20
RecordEnemyDamageAt17:
    plx
    rts
RecordEnemyDamageEnd:
.ENDS

; B is the order, A the contact class. Read one of four
; costs from EF:C7D2 and preserve the troop index.
.BANK 3 SLOT 0
.ORG $5205
.SECTION "ArmyContactCost" FORCE
ArmyContactCost:
    phx
    sta.b $3A
    stz.b $3B
    lda.b #$00
    xba
    rep #$20
    asl a
    asl a
    clc
    adc.b $3A
    tax
    sep #$20
    lda.l $EFC7D2,x
    sta.b $3A
    plx
    lda.b $3A
    rts
ArmyContactCostEnd:
.ENDS
