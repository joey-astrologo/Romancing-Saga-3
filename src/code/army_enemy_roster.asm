; Clear enemy modifiers and fetch the EF:8291 leader row.
; Roll against 60 to choose primary or alternate with FF fallback.
.BANK 3 SLOT 0
.ORG $7AB2
.SECTION "LoadEnemyArmyLeader" FORCE
LoadEnemyArmyLeader:
    stz.w wArmyEnemyAttackMod
    stz.w wArmyEnemyDefenseMod
    stz.w wArmyEnemySpeedMod
    stz.w wArmyEnemyResolveMod
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bne LoadEnemyArmyLeaderAt17
    stz.b armyFactor
    bra LoadEnemyArmyLeaderAt1A
LoadEnemyArmyLeaderAt17:
    inc a
    sta.b armyFactor
LoadEnemyArmyLeaderAt1A:
    lda.b #$0C
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    lda.l $EF8291,x
    sta.w wArmyEnemyAttackScale
    lda.l $EF8292,x
    sta.w wArmyEnemyDefenseScale
    lda.l $EF8293,x
    sta.w $7C60
    lda.l $EF8294,x
    sta.w $7C61
    lda.l $EF8295,x
    sta.w $7C62
    rep #$20
    lda.l $EF8296,x
    sta.w $7C63
    lda.l $EF8298,x
    sta.w $7C65
    lda.l $EF829A,x
    sta.w $7C67
    sep #$20
    lda.b #$64
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b armyScale
    cmp.b #$3C
    bcs LoadEnemyArmyLeaderAt71
    lda.w $7C63
    bra SetEnemyArmyPreset
LoadEnemyArmyLeaderAt71:
    lda.w $7C64
    cmp.b #$FF
    bne SetEnemyArmyPreset
    lda.w $7C63
    sta.w $7C64
LoadEnemyArmyLeaderEnd:
.ENDS

; Read the formation ID, script offset and eight orders.
; Apply an optional scenario graphic override.
.BANK 3 SLOT 0
.ORG $7B30
.SECTION "SetEnemyArmyPreset" FORCE
SetEnemyArmyPreset:
    sta.b armyFactor
    lda.b #$0B
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    lda.l $EF8E90,x
    sta.w wArmyEnemyFormation
    rep #$20
    lda.l $EF8E91,x
    sta.w $7C6A
    sep #$20
    ldy.w #$0000
    lda.b #$08
    sta.b $2E
SetEnemyArmyPresetLoop24:
    lda.b #$00
    xba
    lda.l $EF8E93,x
    sta.w wArmyEnemyOrders,y
    jsr.w GetArmyOrderUses
    sta.w $7C74,y
    inx
    iny
    dec.b $2E
    bne SetEnemyArmyPresetLoop24
    ldx.b armyScenario
    lda.l $EFC06D,x
    bit.b #$80
    beq SetEnemyArmyPresetAt4B
    lda.l $EFC06E,x
    sta.w $7C62
SetEnemyArmyPresetAt4B:
    rts
SetEnemyArmyPresetEnd:
.ENDS

; Expand squad masks and reset the displacement counters.
.BANK 3 SLOT 0
.ORG $7B7C
.SECTION "BuildEnemyArmyGroups" FORCE
BuildEnemyArmyGroups:
    jsr.w LoadEnemyArmyLeader
    lda.b #$00
    xba
    lda.w wArmyEnemyFormation
    rep #$20
    asl a
    tax
    lda.l $EFC792,x
    tax
    lda.l romSquads,x
    sta.w $7C7C
    lda.l romSquads+$2,x
    sta.w $7C7E
    lda.l romSquads+$4,x
    sta.w $7C80
    sep #$20
    lda.l $EF9198,x
    sta.w $7C5A
    lda.l $EF9199,x
    sta.w wArmyEnemyGroups
    sta.b $2E
    rep #$20
    txa
    clc
    adc.w #$0008
    tax
    ldy.w #$0000
BuildEnemyArmyGroupsLoop44:
    phy
    rep #$20
    stz.b $30
    stz.b $32
    lda.l romSquads,x
    sta.b $34
BuildEnemyArmyGroupsLoop51:
    lsr.b $34
    bcc BuildEnemyArmyGroupsAt61
    sep #$20
    lda.b $32
    sta.w wArmyEnemySquadIDs,y
    iny
    inc.b $30
    rep #$20
BuildEnemyArmyGroupsAt61:
    inc.b $32
    lda.b $34
    bne BuildEnemyArmyGroupsLoop51
    ply
    sep #$20
    lda.b $30
    sta.w wArmyEnemyGroupSize,y
    lda.b #$00
    sta.w $7C88,y
    sta.w $7C89,y
    jsr.w NextArmyGroup
    inx
    inx
    dec.b $2E
    bne BuildEnemyArmyGroupsLoop44
    ldy.w #$0000
    sty.w $7C52
    sty.w $7C54
    sty.w $7C56
    lda.l romSquads,x
    sta.w wArmyEnemySquadCount
    sta.b $2E
    inx
BuildEnemyArmyGroupsEnd:
.ENDS

; Expand each coordinate nibble into a pixel offset.
.BANK 3 SLOT 0
.ORG $7C12
.SECTION "SetEnemySquadEndpoints" FORCE
SetEnemySquadEndpoints:
    lda.l romSquads,x
    and.b #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    asl a
    asl a
    asl a
    sta.w wArmyEnemyStartX,y
    lda.l romSquads,x
    and.b #$0F
    asl a
    asl a
    asl a
    sta.w wArmyEnemyStartY,y
    lda.l romSquads+$1,x
    and.b #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    asl a
    asl a
    asl a
    sta.w wArmyEnemyEndX,y
    lda.l romSquads+$1,x
    and.b #$0F
    asl a
    asl a
    asl a
    sta.w wArmyEnemyEndY,y
    inx
    inx
    rep #$20
    tya
    clc
    adc.w #$0008
    tay
    sep #$20
    dec.b $2E
    bne SetEnemySquadEndpoints
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs DivideEnemySquads
    ldy.w wArmyEnemyUnit
    lda.w $7C5A
    and.b #$0F
    sta.w $0007,y
SetEnemySquadEndpointsEnd:
.ENDS

; Use opposing troop count and the same fixed-point
; allocation rule as the party.
.BANK 3 SLOT 0
.ORG $7C6C
.SECTION "DivideEnemySquads" FORCE
DivideEnemySquads:
    phx
    lda.w wArmyEnemySquadCount
    sta.b $2E
    stz.b $30
    stz.b $31
DivideEnemySquadsLoop0A:
    lda.l romSquads,x
    clc
    adc.b $30
    sta.b $30
    inx
    dec.b $2E
    bne DivideEnemySquadsLoop0A
    lda.b #$00
    xba
    lda.w wArmyEnemyCount
    sta.b $71
    stz.b armyDividend
    lda.b $30
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    sta.b armyDivisor
    lda.b $75
    sta.b $73
    lda.w wArmyEnemySquadCount
    sta.b $2E
    ldy.w #$0000
    sty.b $30
    sty.b $32
    sty.b $34
    plx
DivideEnemySquadsLoop40:
    lda.l romSquads,x
    sta.b armyFactor
    cmp.b $34
    bcc DivideEnemySquadsAt4E
    sta.b $34
    sty.b $32
DivideEnemySquadsAt4E:
    jsr.w MultiplyArmyWordByte
    lda.b $75
    bne DivideEnemySquadsAt57
    lda.b #$01
DivideEnemySquadsAt57:
    sta.w wArmyEnemyListCount,y
    clc
    adc.b $30
    sta.b $30
    cmp.w wArmyEnemyCount
    beq DivideEnemySquadsAt73
    bcc DivideEnemySquadsAt73
    lda.b $30
    sec
    sbc.w wArmyEnemyListCount,y
    sta.b $30
    lda.b #$00
    sta.w wArmyEnemyListCount,y
DivideEnemySquadsAt73:
    inx
    rep #$20
    tya
    clc
    adc.w #$0008
    tay
    sep #$20
    dec.b $2E
    bne DivideEnemySquadsLoop40
    lda.w wArmyEnemyCount
    cmp.b $30
    beq AssignEnemySquads
    bcc AssignEnemySquads
    sec
    sbc.b $30
    ldy.b $32
    clc
    adc.w wArmyEnemyListCount,y
    sta.w wArmyEnemyListCount,y
DivideEnemySquadsEnd:
.ENDS

; Reserve leader space, rank ordinary members and use the
; shared leader insertion routines.
.BANK 3 SLOT 0
.ORG $7D03
.SECTION "AssignEnemySquads" FORCE
AssignEnemySquads:
    phx
    stz.w wArmyEnemyListStart
    stz.w $7DB9
    lda.w wArmyEnemySquadCount
    sta.b $2E
    lda.w $7C5A
    and.b #$0F
    sta.b $2F
    ldy.w #$0000
    sty.b $2C
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs AssignEnemySquadsAt2F
    lda.b $2F
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    bne AssignEnemySquadsAt2F
    inc.w wArmyEnemyListCount,x
    dec.w wArmyEnemyListCount
AssignEnemySquadsAt2F:
    plx
AssignEnemySquadsLoop30:
    phx
    phy
    lda.w wArmyEnemyListCount,y
    beq AssignEnemySquadsAt54
    sta.b $30
    lda.b $2F
    bne AssignEnemySquadsAt48
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs AssignEnemySquadsAt48
    dec.b $30
    beq AssignEnemySquadsAt54
AssignEnemySquadsAt48:
    lda.b #$00
    xba
    lda.l romSquads,x
    asl a
    tax
    jsr (ArmyEnemyRanks,x)
AssignEnemySquadsAt54:
    ply
    plx
    inx
    lda.b #$00
    xba
    lda.w wArmyEnemyListCount,y
    bne AssignEnemySquadsAt60
    inc a
AssignEnemySquadsAt60:
    rep #$20
    clc
    adc.w wArmyEnemyListStart,y
    sta.w $7DC0,y
    tya
    clc
    adc.w #$0008
    tay
    sep #$20
    inc.b $2C
    dec.b $2F
    dec.b $2E
    bne AssignEnemySquadsLoop30
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs StartEnemyArmyOrder
    lda.b #$00
    xba
    lda.w $7C5A
    and.b #$0F
    sta.b armyFactor
    lda.b #$08
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
    rep #$20
    lda.w wArmyEnemyListStart,y
    clc
    adc.w #$7E38
    tax
    sep #$20
    lda.w wArmyEnemyListCount,y
    dec a
    sta.b $2E
    txy
    lda.w $7C5B
    sta.b $30
    lda.b #$00
    xba
    lda.w $7C5A
    lsr a
    lsr a
    lsr a
    lsr a
    asl a
    tax
    jsr (ArmyLeaderPlacements,x)
AssignEnemySquadsEnd:
.ENDS

; Initialize from the first enemy order with bit 80 set.
.BANK 3 SLOT 0
.ORG $7DBD
.SECTION "StartEnemyArmyOrder" FORCE
StartEnemyArmyOrder:
    lda.b #$00
    xba
    lda.w wArmyEnemyOrders
    sta.w wArmyOrder
    rep #$20
    stz.w wArmyOrderOffset
    asl a
    asl a
    tax
    sep #$20
    lda.b #$80
    tsb.b armyMessageMode
    jsr (ArmyOrderStarts+2,x)
    lda.b #$80
    trb.b armyMessageMode
    rts
StartEnemyArmyOrderEnd:
.ENDS

; Use field 18 as the ranking key.
.BANK 3 SLOT 0
.ORG $7DE4
.SECTION "RankEnemyAttack" FORCE
RankEnemyAttack:
    lda.b #$18
    sta.b $36
    stz.b $37
    bra RankEnemyResolveAt06
RankEnemyAttackEnd:
.ENDS

; Use field 1A.
.BANK 3 SLOT 0
.ORG $7DEC
.SECTION "RankEnemyDefense" FORCE
RankEnemyDefense:
    lda.b #$1A
    sta.b $36
    stz.b $37
    bra RankEnemyResolveAt06
RankEnemyDefenseEnd:
.ENDS

; Use field 1C.
.BANK 3 SLOT 0
.ORG $7DF4
.SECTION "RankEnemySpeed" FORCE
RankEnemySpeed:
    lda.b #$1C
    sta.b $36
    stz.b $37
    bra RankEnemyResolveAt06
RankEnemySpeedEnd:
.ENDS

; Use field 1E. Choose the last tied troop, assign squad
; ID and append the roster index.
.BANK 3 SLOT 0
.ORG $7DFC
.SECTION "RankEnemyResolve" FORCE
RankEnemyResolve:
    lda.b #$1E
    sta.b $36
    stz.b $37
RankEnemyResolveAt06:
    ldx.w wArmyEnemyListStart,y
RankEnemyResolveLoop09:
    lda.w wArmyEnemyCount
    sta.b $32
    stz.b $34
    ldy.w #$0000
    sty.b $3A
RankEnemyResolveLoop15:
    lda.w wArmyEnemySquad,y
    cmp.b #$FF
    bne RankEnemyResolveAt39
    phy
    rep #$20
    tya
    clc
    adc.b $36
    tay
    sep #$20
    lda.w wArmyEnemyTroop,y
    cmp.b $3A
    bcc RankEnemyResolveAt38
    sta.b $3A
    ply
    sty.b $3C
    lda.b $34
    sta.b $35
    bra RankEnemyResolveAt39
RankEnemyResolveAt38:
    ply
RankEnemyResolveAt39:
    rep #$20
    tya
    clc
    adc.w #$002A
    tay
    sep #$20
    inc.b $34
    dec.b $32
    bne RankEnemyResolveLoop15
    ldy.b $3C
    lda.b $2C
    sta.w wArmyEnemySquad,y
    lda.b $35
    sta.w wArmyEnemyRoster,x
    inx
    dec.b $30
    bne RankEnemyResolveLoop09
    rts
RankEnemyResolveEnd:
.ENDS
