; Index the six-byte EF:8110 row. Leader strength is FF.
; Duplicate other values into the adjacent base fields.
.BANK 3 SLOT 0
.ORG $754A
.SECTION "SetArmyLeaderStats" FORCE
SetArmyLeaderStats:
    sta.b armyFactor
    lda.b #$06
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    lda.l $EF8110,x
    sta.w $0004,y
    lda.b #$FF
    sta.w $0016,y
    sta.w $0017,y
    lda.l $EF8112,x
    sta.w $0018,y
    sta.w $0019,y
    lda.l $EF8113,x
    sta.w $001A,y
    sta.w $001B,y
    lda.l $EF8114,x
    sta.w $001C,y
    sta.w $001D,y
    lda.l $EF8115,x
    sta.w $001E,y
    sta.w $001F,y
    rts
SetArmyLeaderStatsEnd:
.ENDS

; Iterate type/count pairs. Zero counts skip a whole row.
; Bit 40 substitutes type zero when the matching flag is clear.
.BANK 3 SLOT 0
.ORG $758D
.SECTION "PopulateArmyRoster" FORCE
PopulateArmyRoster:
    lda.b #$7F
    sta.b captionSourceBank
    stz.b $2C
    stz.b $2F
    stz.b $31
PopulateArmyRosterLoop0A:
    phx
    jsr.w GetArmyTypeCount
    sta.b $36
    clc
    adc.b $2C
    sta.b $2C
    lda.b $36
    bne PopulateArmyRosterAt1C
    jmp.w CreateArmyTroopsAt73
PopulateArmyRosterAt1C:
    inc.b $31
    lda.l $EFC072,x
    bit.b #$40
    beq PopulateArmyRosterAt53
    phy
    ldy.b $2C
    phy
    ldy.b $2E
    phy
    phx
    lda.l $EFC071,x
    jsr.w FindArmyByteBit
    ldx.b $2E
    lda.b $2C
    sta.b $38
    lda.l wArmyFlags,x
    sta.b $39
    plx
    ply
    sty.b $2E
    ply
    sty.b $2C
    ply
    lda.b $38
    bit.b $39
    bne PopulateArmyRosterAt53
    lda.b #$00
    bra PopulateArmyRosterAt57
PopulateArmyRosterAt53:
    lda.l $EFC071,x
PopulateArmyRosterAt57:
    sta.b armyFactor
    lda.b #$06
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
PopulateArmyRosterEnd:
.ENDS

; Initialize one 42-byte record per member of this type.
; Graphic IDs from 1E up select the larger object size.
.BANK 3 SLOT 0
.ORG $75EF
.SECTION "CreateArmyTroops" FORCE
CreateArmyTroops:
    lda.b #$00
    sta.w $0000,y
    lda.b $2F
    sta.w $0005,y
    lda.b armyFactor
    sta.w $0006,y
    lda.l $EF8110,x
    sta.w $0004,y
    lda.b armyOamIndex
    sta.w $0009,y
    lda.b #$00
    sta.w $000A,y
    lda.l $EF8111,x
    sta.w $0008,y
    cmp.b #$1E
    bcc CreateArmyTroopsAt30
    lda.b #$02
    sta.w $000A,y
CreateArmyTroopsAt30:
    lda.b #$80
    sta.w $0016,y
    sta.w $0017,y
    lda.l $EF8112,x
    sta.w $0018,y
    sta.w $0019,y
    lda.l $EF8113,x
    sta.w $001A,y
    sta.w $001B,y
    lda.l $EF8114,x
    sta.w $001C,y
    sta.w $001D,y
    lda.l $EF8115,x
    sta.w $001E,y
    sta.w $001F,y
    inc.b armyOamIndex
    rep #$20
    tya
    clc
    adc.w #$002A
    tay
    sep #$20
    dec.b $36
    beq CreateArmyTroopsAt73
    jmp.w CreateArmyTroops
CreateArmyTroopsAt73:
    plx
    inx
    inx
    inc.b $2F
    dec.b $30
    beq CreateArmyTroopsAt7F
    jmp.w PopulateArmyRosterLoop0A
CreateArmyTroopsAt7F:
    rts
CreateArmyTroopsEnd:
.ENDS

; Discard bit 40. If bit seven is set read the variable count
; from the array at direct pointer 5B using type ordinal 2F.
.BANK 3 SLOT 0
.ORG $766F
.SECTION "GetArmyTypeCount" FORCE
GetArmyTypeCount:
    phy
    lda.b #$00
    xba
    lda.b $2F
    tay
    lda.l $EFC072,x
    and.b #$BF
    bit.b #$80
    beq GetArmyTypeCountAt13
    lda [captionSource],y
GetArmyTypeCountAt13:
    ply
    rts
GetArmyTypeCountEnd:
.ENDS

; Use the twelve-byte leader directory and its FF fallback.
; Prefer the saved formations and eight orders for the protagonist.
.BANK 3 SLOT 0
.ORG $7684
.SECTION "LoadPartyArmyLeader" FORCE
LoadPartyArmyLeader:
    stz.w wArmyPartyAttackMod
    stz.w wArmyPartyDefenseMod
    stz.w wArmyPartySpeedMod
    stz.w wArmyPartyResolveMod
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bne LoadPartyArmyLeaderAt17
    stz.b armyFactor
    bra LoadPartyArmyLeaderAt1A
LoadPartyArmyLeaderAt17:
    inc a
    sta.b armyFactor
LoadPartyArmyLeaderAt1A:
    lda.b #$0C
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    lda.l $EF8291,x
    sta.w wArmyPartyAttackScale
    lda.l $EF8292,x
    sta.w wArmyPartyDefenseScale
    lda.l $EF8293,x
    sta.w $6F0B
    lda.l $EF8294,x
    sta.w $6F0C
    lda.l $EF8295,x
    sta.w $6F0D
    rep #$20
    lda.l $EF8296,x
    sta.w $6F0E
    lda.l $EF8298,x
    sta.w $6F10
    lda.l $EF829A,x
    sta.w $6F12
    sep #$20
    ldx.w #$0000
    lda.l $7EF000,x
    cmp.w wArmyPartyLeader
    bne SelectPartyArmyPreset
    lda.b $2C
    beq LoadPartyArmyLeaderAt75
    lda.l $7EFAEF
    bra LoadPartyArmyLeaderAt79
LoadPartyArmyLeaderAt75:
    lda.l $7EFAEE
LoadPartyArmyLeaderAt79:
    sta.w wArmyPartyFormation
    ldx.w #$0000
    txy
    lda.b #$08
    sta.b $2E
LoadPartyArmyLeaderLoop84:
    lda.b #$00
    xba
    lda.l $7EFAF0,x
    jsr.w AppendPartyArmyOrder
    dec.b $2E
    bne LoadPartyArmyLeaderLoop84
    bra SelectPartyArmyPresetAt4E
LoadPartyArmyLeaderEnd:
.ENDS

; For other leaders use the army preset. If the alternate
; choice is FF reuse the primary record.
.BANK 3 SLOT 0
.ORG $7718
.SECTION "SelectPartyArmyPreset" FORCE
SelectPartyArmyPreset:
    ldx.b armyScenario
    lda.b $2C
    bne SelectPartyArmyPresetAt0D
    lda.w $6F0E
    sta.b $4C
    bra SelectPartyArmyPresetAt1C
SelectPartyArmyPresetAt0D:
    lda.w $6F0F
    sta.b $4D
    cmp.b #$FF
    bne SelectPartyArmyPresetAt1C
    lda.w $6F0E
    sta.w $6F0F
SelectPartyArmyPresetAt1C:
    sta.b armyFactor
    lda.b #$0B
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    lda.l $EF8E90,x
    sta.w wArmyPartyFormation
    rep #$20
    lda.l $EF8E91,x
    sta.w $6F15
    sep #$20
    ldy.w #$0000
    lda.b #$08
    sta.b $2E
SelectPartyArmyPresetLoop40:
    lda.b #$00
    xba
    lda.l $EF8E93,x
    jsr.w AppendPartyArmyOrder
    dec.b $2E
    bne SelectPartyArmyPresetLoop40
SelectPartyArmyPresetAt4E:
    ldx.b armyScenario
    lda.l $EFC06D,x
    bit.b #$80
    beq SelectPartyArmyPresetAt5F
    lda.l $EFC06E,x
    sta.w $6F0D
SelectPartyArmyPresetAt5F:
    rts
SelectPartyArmyPresetEnd:
.ENDS

; Store one order ID and its initial number of uses.
.BANK 3 SLOT 0
.ORG $7778
.SECTION "AppendPartyArmyOrder" FORCE
AppendPartyArmyOrder:
    sta.w wArmyPartyOrders,y
    jsr.w GetArmyOrderUses
    sta.w wArmyPartyUses,y
    inx
    iny
    rts
AppendPartyArmyOrderEnd:
.ENDS

; Read the upper nibble at EF:D471 + four times ID.
; A nibble of ten or more means unlimited uses.
.BANK 3 SLOT 0
.ORG $7784
.SECTION "GetArmyOrderUses" FORCE
GetArmyOrderUses:
    phx
    rep #$20
    asl a
    asl a
    tax
    sep #$20
    lda.l $EFD471,x
    and.b #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    cmp.b #$0A
    bcc GetArmyOrderUsesAt18
    lda.b #$FF
GetArmyOrderUsesAt18:
    plx
    rts
GetArmyOrderUsesEnd:
.ENDS

; Read EF:C792 offsets into EF:9192. Unpack each 16-bit
; membership mask into squad IDs in a 19-byte group.
.BANK 3 SLOT 0
.ORG $779E
.SECTION "BuildPartyArmyGroups" FORCE
BuildPartyArmyGroups:
    jsr.w LoadPartyArmyLeader
    lda.b #$00
    xba
    lda.w wArmyPartyFormation
    rep #$20
    asl a
    tax
    lda.l $EFC792,x
    tax
    lda.l romSquads,x
    sta.w $6F27
    lda.l romSquads+$2,x
    sta.w $6F29
    lda.l romSquads+$4,x
    sta.w $6F2B
    sep #$20
    lda.l $EF9198,x
    sta.w $6F05
    lda.l $EF9199,x
    sta.w wArmyPartyGroups
    sta.b $2E
    rep #$20
    txa
    clc
    adc.w #$0008
    tax
    ldy.w #$0000
BuildPartyArmyGroupsLoop44:
    phy
    rep #$20
    stz.b $30
    stz.b $32
    lda.l romSquads,x
    sta.b $34
BuildPartyArmyGroupsLoop51:
    lsr.b $34
    bcc BuildPartyArmyGroupsAt61
    sep #$20
    lda.b $32
    sta.w wArmyPartySquadIDs,y
    iny
    inc.b $30
    rep #$20
BuildPartyArmyGroupsAt61:
    inc.b $32
    lda.b $34
    bne BuildPartyArmyGroupsLoop51
    ply
    sep #$20
    lda.b $30
    sta.w wArmyPartyGroupSize,y
    lda.b #$00
    sta.w $6CFB,y
    sta.w $6CFC,y
    jsr.w NextArmyGroup
    inx
    inx
    dec.b $2E
    bne BuildPartyArmyGroupsLoop44
    ldy.w #$0000
    sty.w $6CF3
    sty.w $6CF5
    sty.w $6CF7
    lda.l romSquads,x
    sta.w wArmyPartySquadCount
    sta.b $2E
    inx
BuildPartyArmyGroupsEnd:
.ENDS

; Unpack endpoint nibbles in steps of eight pixels.
.BANK 3 SLOT 0
.ORG $7834
.SECTION "SetPartySquadEndpoints" FORCE
SetPartySquadEndpoints:
    lda.l romSquads,x
    and.b #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    asl a
    asl a
    asl a
    sta.w wArmyPartyStartX,y
    lda.l romSquads,x
    and.b #$0F
    asl a
    asl a
    asl a
    sta.w wArmyPartyStartY,y
    lda.l romSquads+$1,x
    and.b #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    asl a
    asl a
    asl a
    sta.w wArmyPartyEndX,y
    lda.l romSquads+$1,x
    and.b #$0F
    asl a
    asl a
    asl a
    sta.w wArmyPartyEndY,y
    inx
    inx
    rep #$20
    tya
    clc
    adc.w #$0008
    tay
    sep #$20
    dec.b $2E
    bne SetPartySquadEndpoints
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs DividePartySquads
    ldy.w wArmyPartyUnit
    lda.w $6F05
    and.b #$0F
    sta.w $0007,y
SetPartySquadEndpointsEnd:
.ENDS

; Use count divided by total weight with eight fraction bits.
; Give leftovers to the last greatest weight.
.BANK 3 SLOT 0
.ORG $788E
.SECTION "DividePartySquads" FORCE
DividePartySquads:
    phx
    lda.w wArmyPartySquadCount
    sta.b $2E
    stz.b $30
    stz.b $31
DividePartySquadsLoop0A:
    lda.l romSquads,x
    clc
    adc.b $30
    sta.b $30
    inx
    dec.b $2E
    bne DividePartySquadsLoop0A
    lda.b #$00
    xba
    lda.w wArmyPartyCount
    sta.b $71
    stz.b armyDividend
    lda.b $30
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    sta.b armyDivisor
    lda.b $75
    sta.b $73
    lda.w wArmyPartySquadCount
    sta.b $2E
    ldy.w #$0000
    sty.b $30
    sty.b $32
    sty.b $34
    plx
DividePartySquadsLoop40:
    lda.l romSquads,x
    sta.b armyFactor
    cmp.b $34
    bcc DividePartySquadsAt4E
    sta.b $34
    sty.b $32
DividePartySquadsAt4E:
    jsr.w MultiplyArmyWordByte
    lda.b $75
    bne DividePartySquadsAt57
    lda.b #$01
DividePartySquadsAt57:
    sta.w wArmyPartyListCount,y
    clc
    adc.b $30
    sta.b $30
    cmp.w wArmyPartyCount
    beq DividePartySquadsAt73
    bcc DividePartySquadsAt73
    lda.b $30
    sec
    sbc.w wArmyPartyListCount,y
    sta.b $30
    lda.b #$00
    sta.w wArmyPartyListCount,y
DividePartySquadsAt73:
    inx
    rep #$20
    tya
    clc
    adc.w #$0008
    tay
    sep #$20
    dec.b $2E
    bne DividePartySquadsLoop40
    lda.w wArmyPartyCount
    cmp.b $30
    beq AssignPartySquads
    bcc AssignPartySquads
    sec
    sbc.b $30
    ldy.b $32
    clc
    adc.w wArmyPartyListCount,y
    sta.w wArmyPartyListCount,y
DividePartySquadsEnd:
.ENDS

; Reserve a slot for the leader. Assign ordinary troops by
; rank, then insert the leader according to the high nibble.
.BANK 3 SLOT 0
.ORG $7925
.SECTION "AssignPartySquads" FORCE
AssignPartySquads:
    phx
    stz.w wArmyPartyListStart
    stz.w $6E2C
    lda.w wArmyPartySquadCount
    sta.b $2E
    lda.w $6F05
    and.b #$0F
    sta.b $2F
    ldy.w #$0000
    sty.b $2C
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs AssignPartySquadsAt2F
    lda.b $2F
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    bne AssignPartySquadsAt2F
    inc.w wArmyPartyListCount,x
    dec.w wArmyPartyListCount
AssignPartySquadsAt2F:
    plx
AssignPartySquadsLoop30:
    phx
    phy
    lda.w wArmyPartyListCount,y
    beq AssignPartySquadsAt54
    sta.b $30
    lda.b $2F
    bne AssignPartySquadsAt48
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs AssignPartySquadsAt48
    dec.b $30
    beq AssignPartySquadsAt54
AssignPartySquadsAt48:
    lda.b #$00
    xba
    lda.l romSquads,x
    asl a
    tax
    jsr (ArmyPartyRanks,x)
AssignPartySquadsAt54:
    ply
    plx
    inx
    lda.b #$00
    xba
    lda.w wArmyPartyListCount,y
    bne AssignPartySquadsAt60
    inc a
AssignPartySquadsAt60:
    rep #$20
    clc
    adc.w wArmyPartyListStart,y
    sta.w $6E33,y
    tya
    clc
    adc.w #$0008
    tay
    sep #$20
    inc.b $2C
    dec.b $2F
    dec.b $2E
    bne AssignPartySquadsLoop30
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs AssignPartySquadsAtBA
    lda.b #$00
    xba
    lda.w $6F05
    and.b #$0F
    sta.b armyFactor
    lda.b #$08
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
    rep #$20
    lda.w wArmyPartyListStart,y
    clc
    adc.w #$6EAB
    tax
    sep #$20
    lda.w wArmyPartyListCount,y
    dec a
    sta.b $2E
    txy
    lda.w $6F06
    sta.b $30
    lda.b #$00
    xba
    lda.w $6F05
    lsr a
    lsr a
    lsr a
    lsr a
    asl a
    tax
    jsr (ArmyLeaderPlacements,x)
AssignPartySquadsAtBA:
    rts
AssignPartySquadsEnd:
.ENDS

; Choose the unassigned troop with greatest attack.
.BANK 3 SLOT 0
.ORG $79EE
.SECTION "RankPartyAttack" FORCE
RankPartyAttack:
    lda.b #$18
    sta.b $36
    stz.b $37
    bra RankPartyResolveAt06
RankPartyAttackEnd:
.ENDS

; Choose by defense.
.BANK 3 SLOT 0
.ORG $79F6
.SECTION "RankPartyDefense" FORCE
RankPartyDefense:
    lda.b #$1A
    sta.b $36
    stz.b $37
    bra RankPartyResolveAt06
RankPartyDefenseEnd:
.ENDS

; Choose by speed.
.BANK 3 SLOT 0
.ORG $79FE
.SECTION "RankPartySpeed" FORCE
RankPartySpeed:
    lda.b #$1C
    sta.b $36
    stz.b $37
    bra RankPartyResolveAt06
RankPartySpeedEnd:
.ENDS

; Choose by resolve. Last equal value wins.
.BANK 3 SLOT 0
.ORG $7A06
.SECTION "RankPartyResolve" FORCE
RankPartyResolve:
    lda.b #$1E
    sta.b $36
    stz.b $37
RankPartyResolveAt06:
    ldx.w wArmyPartyListStart,y
RankPartyResolveLoop09:
    lda.w wArmyPartyCount
    sta.b $32
    stz.b $34
    ldy.w #$0000
    sty.b $3A
RankPartyResolveLoop15:
    lda.w wArmyPartySquad,y
    cmp.b #$FF
    bne RankPartyResolveAt39
    phy
    rep #$20
    tya
    clc
    adc.b $36
    tay
    sep #$20
    lda.w wArmyPartyTroop,y
    cmp.b $3A
    bcc RankPartyResolveAt38
    sta.b $3A
    ply
    sty.b $3C
    lda.b $34
    sta.b $35
    bra RankPartyResolveAt39
RankPartyResolveAt38:
    ply
RankPartyResolveAt39:
    rep #$20
    tya
    clc
    adc.w #$002A
    tay
    sep #$20
    inc.b $34
    dec.b $32
    bne RankPartyResolveLoop15
    ldy.b $3C
    lda.b $2C
    sta.w wArmyPartySquad,y
    lda.b $35
    sta.w wArmyPartyRoster,x
    inx
    dec.b $30
    bne RankPartyResolveLoop09
    rts
RankPartyResolveEnd:
.ENDS

; Move past half the other entries and shift the remainder.
.BANK 3 SLOT 0
.ORG $7A61
.SECTION "InsertLeaderMiddle" FORCE
InsertLeaderMiddle:
    lda.b $2E
    lsr a
    sta.b $32
    stz.b $33
    rep #$20
    tya
    clc
    adc.b $32
    tay
    sep #$20
    lda.b $2E
    sec
    sbc.b $32
    sta.b $32
    bra InsertLeaderLastAt11
InsertLeaderMiddleEnd:
.ENDS

; Shift all other entries by one.
.BANK 3 SLOT 0
.ORG $7A7A
.SECTION "InsertLeaderFirst" FORCE
InsertLeaderFirst:
    lda.b $2E
    sta.b $32
    bra InsertLeaderLastAt11
InsertLeaderFirstEnd:
.ENDS

; Skip the existing entries and insert without shifting.
.BANK 3 SLOT 0
.ORG $7A80
.SECTION "InsertLeaderLast" FORCE
InsertLeaderLast:
    lda.b $2E
    sta.b $32
    stz.b $33
    rep #$20
    tya
    clc
    adc.b $32
    tay
    sep #$20
    stz.b $32
InsertLeaderLastAt11:
    lda.w $0000,y
    sta.b $34
    lda.b $30
    sta.w $0000,y
    iny
    lda.b $32
    beq InsertLeaderLastAt31
InsertLeaderLastLoop20:
    lda.w $0000,y
    pha
    lda.b $34
    sta.w $0000,y
    pla
    sta.b $34
    iny
    dec.b $32
    bne InsertLeaderLastLoop20
InsertLeaderLastAt31:
    rts
InsertLeaderLastEnd:
.ENDS
