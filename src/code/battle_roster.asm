; Adjust the sprite count for a hidden reserve, post message 00, 01 or 1A
; and acknowledge the NMI latch before enabling automatic pad reads.
.BANK 2 SLOT 0
.ORG $0C35
.SECTION "SendEncounterOpening" FORCE
SendEncounterOpening:
    rep #$20
    lda.b battleEncounterFlags
    bit.w #$0001
    sep #$20
    beq SendEncounterOpeningAt18
    lda.b battleFlags
    bit.b #$40
    bne SendEncounterOpeningAt14
    dec.w wBattlePartySprites
SendEncounterOpeningAt14:
    lda.b #$1A
    bra SendEncounterOpeningAt40
SendEncounterOpeningAt18:
    lda.w wBattleFormation
    cmp.b #$00
    bne SendEncounterOpeningAt35
    lda.w wBattleMode
    cmp.b #$12
    bne SendEncounterOpeningAt31
    lda.b $24
    bit.b #$02
    beq SendEncounterOpeningAt31
    dec.w wBattlePartySprites
    bra SendEncounterOpeningAt3E
SendEncounterOpeningAt31:
    lda.b #$01
    bra SendEncounterOpeningAt40
SendEncounterOpeningAt35:
    lda.b battleFlags
    bit.b #$40
    bne SendEncounterOpeningAt3E
    dec.w wBattlePartySprites
SendEncounterOpeningAt3E:
    lda.b #$00
SendEncounterOpeningAt40:
    sta.w wBattleMessage
    jsl.l PresentBattle
    lda.l RDNMI
    lda.b #$81
    sta.l NMITIMEN
    lda.b #$0F
    sta.b feDisplay
    rts
SendEncounterOpeningEnd:
.ENDS

; Pick 80..87 inclusive.
.BANK 2 SLOT 0
.ORG $0C8B
.SECTION "TagRandomBattleLayout" FORCE
TagRandomBattleLayout:
    stz.b battleRandomLow
    lda.b #$07
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    ora.b #$80
    sta.w wBattleLayoutChoice
    rts
TagRandomBattleLayoutEnd:
.ENDS

; Recalculate the field records and select a mode-specific copy path.
; Process the last member at 2500 if the reserve is active.
.BANK 2 SLOT 0
.ORG $0C9C
.SECTION "AssembleBattleParty" FORCE
AssembleBattleParty:
    jsr.w RestoreFieldCombatStats
    lda.w wBattleRequest
    bit.b #$0C
    bne AssembleBattlePartyAt31
    lda.w wBattleMode
    cmp.b #$0B
    bne AssembleBattlePartyAt16
    jsr.w AssembleBattlePair
    bra RebuildPartyCombatStats
AssembleBattlePartyAt16:
    cmp.b #$0C
    bne AssembleBattlePartyAt1F
    jsr.w SelectThreeBattleMembers
    bra RebuildPartyCombatStats
AssembleBattlePartyAt1F:
    cmp.b #$0D
    bne AssembleBattlePartyAt28
    jsr.w SelectDuelMember
    bra RebuildPartyCombatStats
AssembleBattlePartyAt28:
    cmp.b #$10
    bne AssembleBattlePartyAt31
    jsr.w AddEncounterMember
    bra AssembleBattlePartyAt96
AssembleBattlePartyAt31:
    jsl.l CopyPartyToBattle
    jsl.l UnpackBattleOptions
RebuildPartyCombatStats:
    jsl.l CountStandingParty
    ldx.w #$2280
    stx.b battleActor
    stz.b battlePartyTotal
    lda.w wPartyCount
AssembleBattlePartyLoop47:
    pha
    jsl.l ResetBattleActor
    jsr.w ApplyEncounterHpCut
    jsl.l ComputeBattleWeaponMask
    jsl.l ComputeBattleSchoolMask
    jsr.w ApplyBattleArmor
    jsl.l FindBattleGuard
    jsl.l SnapshotBattleValues
    ldy.w #$0024
    lda (battleActor),y
    clc
    adc.b battlePartyTotal
    sta.b battlePartyTotal
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    beq AssembleBattlePartyAt8F
    cmp.b #$01
    bne AssembleBattlePartyLoop47
    pha
    lda.b battleFlags
    bit.b #$40
    bne AssembleBattlePartyAt8C
    ldx.w #$2500
    stx.b battleActor
AssembleBattlePartyAt8C:
    pla
    bra AssembleBattlePartyLoop47
AssembleBattlePartyAt8F:
    jsr.w BuildBattlePartyBounds
    jsl.l PublishPartySpriteList
AssembleBattlePartyAt96:
    jsr.w SelectBattleRoles
    jsl.l CombineBattleSchools
    jsl.l CountStandingParty
    jsr.w RefreshBattleFormation
    rts
AssembleBattlePartyEnd:
.ENDS

; Copy the first field member and spawn a guest in the next slot.
.BANK 2 SLOT 0
.ORG $0D41
.SECTION "AssembleBattlePair" FORCE
AssembleBattlePair:
    jsl.l ForceBattlePair
    ldx.w #$F000
    stx.b battleTarget
    ldx.w #$2280
    stx.b battleActor
    jsl.l CopyBattleActor
    jsr.w CreatePairedGuest
    stz.b battleRangeStart
    stz.b $9F
    stz.b battleRangeEnd
    stz.b $A1
    jsl.l UnpackSingleBattleOption
    rts
AssembleBattlePairEnd:
.ENDS

; Use the enemy template at encounter offset four and override both
; current and maximum points with bytes six and seven.
.BANK 2 SLOT 0
.ORG $0D63
.SECTION "CreatePairedGuest" FORCE
CreatePairedGuest:
    ldx.w wBattleModeData
    stx.b battleData
    lda.b #$FE
    sta.b battleDataBank
    ldx.w #$2300
    stx.b battleActor
    stx.w wGrowthExcluded
    rep #$20
    ldy.w #$0004
    lda [battleData],y
    ora.w #$8000
    ldy.w #$0000
    sta (battleActor),y
    sep #$20
    ldy.w #$0006
    lda [battleData],y
    pha
    ldy.w #$0007
    lda [battleData],y
    pha
    jsr.w LocateEnemyTemplate
    jsr.w ExpandEnemyTemplate
    jsl.l ComputeBattleWeaponMask
    jsl.l ComputeBattleSchoolMask
    jsr.w ApplyBattleArmor
    jsl.l FindBattleGuard
    jsl.l SnapshotBattleValues
    pla
    ldy.w #$001D
    sta (battleActor),y
    ldy.w #$001C
    sta (battleActor),y
    pla
    ldy.w #$001B
    sta (battleActor),y
    ldy.w #$001A
    sta (battleActor),y
    lda.w wBattleRequest
    bit.b #$02
    beq CreatePairedGuestAt6B
    ldy.w #$000B
    lda.b #$0B
    sta (battleActor),y
CreatePairedGuestAt6B:
    rts
CreatePairedGuestEnd:
.ENDS

; Scan six placements for each destination zero through two.
; Only occupied field positions advance the packed member index.
.BANK 2 SLOT 0
.ORG $0DCF
.SECTION "SelectThreeBattleMembers" FORCE
SelectThreeBattleMembers:
    jsl.l AppendBattleGuest
    stz.w wBattlePlacementFilter
SelectThreeBattleMembersLoop07:
    stz.b battleWorkA
    ldx.w #$0000
SelectThreeBattleMembersLoop0C:
    phx
    lda.w wBattlePlacement,x
    cmp.b #$FF
    beq SelectThreeBattleMembersAt19
    cmp.w wBattlePlacementFilter
    beq SelectThreeBattleMembersAt30
SelectThreeBattleMembersAt19:
    inc.b battleWorkA
    plx
    inx
    cpx.w #$0006
    bne SelectThreeBattleMembersLoop0C
SelectThreeBattleMembersLoop22:
    inc.w wBattlePlacementFilter
    lda.w wBattlePlacementFilter
    cmp.b #$03
    bne SelectThreeBattleMembersLoop07
    jsr.w AppendEncounterGuest
    rts
SelectThreeBattleMembersAt30:
    plx
    lda.b #$00
    xba
    lda.b battleWorkA
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex128
    clc
    adc.w #$F000
    sta.b battleTarget
    sep #$20
    lda.w wBattlePlacementFilter
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex128
    clc
    adc.w #wBattleParty
    sta.b battleActor
    sep #$20
    jsl.l CopyBattleActor
    lda.b battleWorkA
    sta.b battleRangeStart
    stz.b $9F
    lda.w wBattlePlacementFilter
    asl a
    sta.b battleRangeEnd
    stz.b $A1
    jsl.l UnpackSingleBattleOption
    bra SelectThreeBattleMembersLoop22
SelectThreeBattleMembersEnd:
.ENDS

; Read the word after a list of four-byte entries. Exclude the guest from growth.
.BANK 2 SLOT 0
.ORG $0E40
.SECTION "AppendEncounterGuest" FORCE
AppendEncounterGuest:
    ldx.w wBattleModeData
    stx.b battleData
    lda.b #$FE
    sta.b battleDataBank
    lda.b battlePartySize
    rep #$20
    and.w #$00FF
    dec a
    jsr.w ScaleBattleIndex128
    clc
    adc.w #wBattleParty
    sta.b battleActor
    sta.w wGrowthExcluded
    sep #$20
    ldy.w #$0000
    lda [battleData],y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    inc a
    tay
    lda [battleData],y
    ora.w #$8000
    ldy.w #$0000
    sta (battleActor),y
    sep #$20
    jsr.w LocateEnemyTemplate
    jsr.w ExpandEnemyTemplate
    jsl.l ComputeBattleWeaponMask
    jsl.l ComputeBattleSchoolMask
    jsr.w ApplyBattleArmor
    jsl.l FindBattleGuard
    jsl.l SnapshotBattleValues
    rts
AppendEncounterGuestEnd:
.ENDS

; Advance past members with bit seven of actor byte seven set.
; Return FF if no participant is available.
.BANK 2 SLOT 0
.ORG $0E93
.SECTION "SelectDuelMember" FORCE
SelectDuelMember:
    lda.b feVideoFlags
    bit.b #$02
    bne SelectDuelMemberAt0A
    jsl.l ForceSingleBattle
SelectDuelMemberAt0A:
    lda.b feVideoFlags
    ora.b #$02
    sta.b feVideoFlags
    stz.b battleWorkA
    ldx.w #$0000
SelectDuelMemberLoop15:
    lda.w wBattlePlacement,x
    cmp.b #$FF
    beq SelectDuelMemberAt50
    cmp.w wBattlePlacementFilter
    beq SelectDuelMemberAt2B
    inc.b battleWorkA
    inx
    cpx.w #$0006
    bne SelectDuelMemberLoop15
    bra SelectDuelMemberAt50
SelectDuelMemberAt2B:
    lda.b battleWorkA
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex128
    clc
    adc.w #$F000
    sta.b battleTarget
    sep #$20
    ldy.w #$0007
    lda (battleTarget),y
    bit.b #$80
    beq SelectDuelMemberAt54
    inc.w wBattlePlacementFilter
    lda.w wBattlePlacementFilter
    cmp.b #$05
    bne SelectDuelMemberAt0A
SelectDuelMemberAt50:
    lda.b #$FF
    bra SelectDuelMemberAt74
SelectDuelMemberAt54:
    ldx.w #$2280
    stx.b battleActor
    jsl.l CopyBattleActor
    lda.b battleWorkA
    sta.b battleRangeStart
    stz.b $9F
    stz.b battleRangeEnd
    stz.b $A1
    jsl.l UnpackSingleBattleOption
    stz.w $1452
    jsl.l ClearBattlePacket
    lda.b #$00
SelectDuelMemberAt74:
    rts
SelectDuelMemberEnd:
.ENDS

; On the first round initialize incremental placement. Copy only
; the requested slot and send one sprite to C1.
.BANK 2 SLOT 0
.ORG $0F08
.SECTION "AddEncounterMember" FORCE
AddEncounterMember:
    lda.b battleRound
    bne AddEncounterMemberAt08
    jsl.l ClearBattlePartySize
AddEncounterMemberAt08:
    stz.b battleWorkA
    ldx.w #$0000
AddEncounterMemberLoop0D:
    lda.w wBattlePlacement,x
    cmp.b #$FF
    beq AddEncounterMemberAt21
    cmp.w wBattlePlacementFilter
    beq AddEncounterMemberAt25
    inc.b battleWorkA
    inx
    cpx.w #$0006
    bne AddEncounterMemberLoop0D
AddEncounterMemberAt21:
    lda.b #$FF
    bra AddEncounterMemberAt6F
AddEncounterMemberAt25:
    lda.b #$00
    xba
    lda.b battleWorkA
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex128
    clc
    adc.w #$F000
    sta.b battleTarget
    sep #$20
    lda.w wBattlePlacementFilter
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex128
    clc
    adc.w #wBattleParty
    sta.b battleActor
    sep #$20
    jsl.l CopyBattleActor
    lda.b battleWorkA
    sta.b battleRangeStart
    stz.b $9F
    lda.w wBattlePlacementFilter
    asl a
    sta.b battleRangeEnd
    stz.b $A1
    jsl.l UnpackSingleBattleOption
    jsr.w InitializeAddedMember
    jsl.l ClearBattlePacket
    jsr.w PublishAddedMember
    lda.b #$00
AddEncounterMemberAt6F:
    rts
AddEncounterMemberEnd:
.ENDS

; Increase both party counts and initialize one actor and its bounds.
.BANK 2 SLOT 0
.ORG $0F78
.SECTION "InitializeAddedMember" FORCE
InitializeAddedMember:
    inc.w wPartyCount
    inc.b battlePartySize
    jsl.l CountStandingParty
    jsl.l ResetBattleActor
    jsr.w ApplyEncounterHpCut
    jsl.l ComputeBattleWeaponMask
    jsl.l ComputeBattleSchoolMask
    jsr.w ApplyBattleArmor
    jsl.l FindBattleGuard
    jsl.l SnapshotBattleValues
    ldy.w #$0024
    lda (battleActor),y
    clc
    adc.b battlePartyTotal
    sta.b battlePartyTotal
    lda.b battlePartySize
    dec a
    sta.b battleBoundSlot
    jsr.w LocateActorWork
    ldx.w wBattleBoundPtr
    stx.b battleRangeStart
    jsr.w BuildAddedMemberBounds
    rts
InitializeAddedMemberEnd:
.ENDS

; Choose three indices and three actor addresses by party size minus one.
.BANK 2 SLOT 0
.ORG $0FB6
.SECTION "SelectBattleRoles" FORCE
SelectBattleRoles:
    lda.b battlePartySize
    dec a
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    lda.l CombinationRoles,x
    sta.w wBattleRoleOne
    lda.l CombinationRoles+$1,x
    sta.w wBattleRoleTwo
    lda.l CombinationRoles+$2,x
    sta.w wBattleRoleThree
    rep #$20
    lda.l CombinationRoles+$3,x
    sta.w wBattleGroupFirst
    lda.l CombinationRoles+$5,x
    sta.w wBattleGroupSecond
    lda.l CombinationRoles+$7,x
    sta.w wBattleGroupThird
    sep #$20
    rts
SelectBattleRolesEnd:
.ENDS

; Load template bytes 06..0C without their tag bits. Outside phase seven
; flag 8000 repeats byte 0B for all seven destinations.
.BANK 2 SLOT 0
.ORG $1022
.SECTION "RestoreFieldCombatStats" FORCE
RestoreFieldCombatStats:
    ldx.w #$F000
    stx.b battleActor
    lda.w wPartyCount
RestoreFieldCombatStatsLoop08:
    pha
    jsr.w LocateBattleTemplate
    lda.b battlePhase
    cmp.b #$07
    beq RestoreFieldCombatStatsAt37
    rep #$20
    lda.b battleEncounterFlags
    bit.w #$8000
    sep #$20
    beq RestoreFieldCombatStatsAt37
    ldy.w #$001E
    sty.b battleRangeEnd
RestoreFieldCombatStatsLoop22:
    ldy.w #$000B
    lda [battleNamePtr],y
    and.b #$7F
    ldy.b battleRangeEnd
    sta (battleActor),y
    iny
    sty.b battleRangeEnd
    cpy.w #$0025
    bne RestoreFieldCombatStatsLoop22
    bra RestoreFieldCombatStatsAt56
RestoreFieldCombatStatsAt37:
    ldy.w #$0006
    sty.b battleRangeStart
    ldy.w #$001E
    sty.b battleRangeEnd
RestoreFieldCombatStatsLoop41:
    ldy.b battleRangeStart
    lda [battleNamePtr],y
    and.b #$7F
    iny
    sty.b battleRangeStart
    ldy.b battleRangeEnd
    sta (battleActor),y
    iny
    sty.b battleRangeEnd
    cpy.w #$0025
    bne RestoreFieldCombatStatsLoop41
RestoreFieldCombatStatsAt56:
    ldy.w #$002E
    lda [battleNamePtr],y
    ldy.w #$007B
    sta (battleActor),y
    ldy.w #$0004
    lda.b #$00
    sta (battleActor),y
    jsl.l AddBattleStarStats
    jsl.l AddBattleSpecialtyStats
    jsr.w LearnMemberFormation
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne RestoreFieldCombatStatsLoop08
    rts
RestoreFieldCombatStatsEnd:
.ENDS

; Mark formation IDs below eleven and always set bit seven of F320.
.BANK 2 SLOT 0
.ORG $10A5
.SECTION "LearnMemberFormation" FORCE
LearnMemberFormation:
    ldy.w #$0050
    lda (battleActor),y
    cmp.b #$FF
    beq LearnMemberFormationAt1B
    cmp.b #$0B
    bcs LearnMemberFormationAt1B
    sta.b battleRandomLow
    ldx.w #$F320
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w SetBattleBit
LearnMemberFormationAt1B:
    lda.w $F320
    ora.b #$80
    sta.w $F320
    rts
LearnMemberFormationEnd:
.ENDS

; Use paired FE coordinates and the six-byte D7 navigation table.
; Initialize six bounds records with nine bytes each.
.BANK 2 SLOT 0
.ORG $10C9
.SECTION "BuildBattlePartyBounds" FORCE
BuildBattlePartyBounds:
    ldx.w #$164B
    stx.b battleRangeStart
    ldx.w #$2280
    stx.b battleActor
    lda.b battleFormation
    and.b #$7F
    sta.b battleRandomLow
    lda.b #$0C
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$73EB
    sta.b battleNamePtr
    sep #$20
    lda.b #$FE
    sta.b feTextBank
    lda.b #$06
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$E000
    sta.w wBattleKeyList
    sep #$20
    stz.b battleWorkA
BuildBattlePartyBoundsLoop3D:
    jsl.l BuildPartyBounds
    rep #$20
    lda.b battleRangeStart
    clc
    adc.w #$0009
    sta.b battleRangeStart
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    inc.b battleNamePtr
    inc.b battleNamePtr
    sep #$20
    inc.b battleWorkA
    lda.b battleWorkA
    cmp.b #$06
    bne BuildBattlePartyBoundsLoop3D
    jsr.w PlaceEncounterGuest
    rts
BuildBattlePartyBoundsEnd:
.ENDS

; Mode 0C moves the last actor to the sixth pair of coordinates
; without changing its dimensions.
.BANK 2 SLOT 0
.ORG $112E
.SECTION "PlaceEncounterGuest" FORCE
PlaceEncounterGuest:
    lda.w wBattleMode
    cmp.b #$0C
    bne PlaceEncounterGuestAt53
    ldx.b battleNamePtr
    dex
    dex
    stx.b battleNamePtr
    lda.b battlePartySize
    dec a
    sta.b battleBoundSlot
    jsr.w LocateActorWork
    ldx.w wBattleBoundPtr
    stx.b battleRangeStart
    ldy.w #$0007
    lda (battleRangeStart),y
    sta.b battleWorkA
    ldy.w #$0001
    lda [battleNamePtr],y
    ldy.w #$0006
    sta (battleRangeStart),y
    ldy.w #$0006
    lda (battleRangeStart),y
    sec
    sbc.b battleWorkA
    inc a
    ldy.w #$0004
    sta (battleRangeStart),y
    ldy.w #$0008
    lda (battleRangeStart),y
    sta.b battleWorkA
    ldy.w #$0000
    lda [battleNamePtr],y
    ldy.w #$0005
    sta (battleRangeStart),y
    sec
    sbc.b battleWorkA
    inc a
    ldy.w #$0003
    sta (battleRangeStart),y
PlaceEncounterGuestAt53:
    rts
PlaceEncounterGuestEnd:
.ENDS

; Reset defense and merge four equipped slots. Deduct half the total
; weight from actor byte 20 with a floor of zero.
.BANK 2 SLOT 0
.ORG $1182
.SECTION "ApplyBattleArmor" FORCE
ApplyBattleArmor:
    ldx.b battleRangeStart
    phx
    jsl.l ClearBattleDefenses
    jsr.w ChooseBattleArmorClass
    stz.b battleWorkA
    ldy.w #$004B
ApplyBattleArmorLoop0F:
    phy
    lda (battleActor),y
    cmp.b #$FF
    beq ApplyBattleArmorAt19
    jsr.w MergeBattleArmorPiece
ApplyBattleArmorAt19:
    ply
    iny
    cpy.w #$004F
    bne ApplyBattleArmorLoop0F
    lsr.b battleWorkA
    ldy.w #$0020
    lda (battleActor),y
    cmp.b battleWorkA
    bcs ApplyBattleArmorAt2F
    lda.b #$00
    bra ApplyBattleArmorAt32
ApplyBattleArmorAt2F:
    sec
    sbc.b battleWorkA
ApplyBattleArmorAt32:
    sta (battleActor),y
    plx
    stx.b battleRangeStart
    rts
ApplyBattleArmorEnd:
.ENDS

; Scan the six masks in priority order, breaking on the first equipped
; item with matching flags and nonzero low bits.
.BANK 2 SLOT 0
.ORG $11BA
.SECTION "ChooseBattleArmorClass" FORCE
ChooseBattleArmorClass:
    ldx.w #$0000
ChooseBattleArmorClassLoop03:
    phx
    lda.l ArmorClassPriority,x
    sta.b battleWorkA
    ldy.w #$004B
ChooseBattleArmorClassLoop0D:
    phy
    lda (battleActor),y
    cmp.b #$FF
    beq ChooseBattleArmorClassAt45
    sec
    sbc.b #$60
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    lda.l romArmor+$6,x
    and.b #$07
    beq ChooseBattleArmorClassAt45
    sta.b battleWorkB
    lda.l romArmor+$5,x
    bit.b battleWorkA
    beq ChooseBattleArmorClassAt45
    ldy.w #$0004
    lda (battleActor),y
    and.b #$F8
    ora.b battleWorkB
    sta (battleActor),y
    ply
    plx
    bra ChooseBattleArmorClassAt53
ChooseBattleArmorClassAt45:
    ply
    iny
    cpy.w #$004F
    bne ChooseBattleArmorClassLoop0D
    plx
    inx
    cpx.w #$0006
    bne ChooseBattleArmorClassLoop03
ChooseBattleArmorClassAt53:
    rts
ChooseBattleArmorClassEnd:
.ENDS

; Nine bytes per ID starting at 60. Merge status flags, accumulate
; the low six bits of weight and add stat and defense contributions.
.BANK 2 SLOT 0
.ORG $1214
.SECTION "MergeBattleArmorPiece" FORCE
MergeBattleArmorPiece:
    sec
    sbc.b #$60
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    lda.l romArmor+$6,x
    and.b #$F8
    sta.b battleWorkB
    ldy.w #$0004
    lda (battleActor),y
    ora.b battleWorkB
    sta (battleActor),y
    lda.l romArmor+$4,x
    sta.b battleWorkB
    ldy.w #$0063
    lda (battleActor),y
    ora.b battleWorkB
    sta (battleActor),y
    lda.l romArmor+$8,x
    bit.b #$40
    beq MergeBattleArmorPieceAt41
    ldy.w #$0007
    lda (battleActor),y
    ora.b #$10
    sta (battleActor),y
MergeBattleArmorPieceAt41:
    lda.l romArmor+$8,x
    and.b #$3F
    clc
    adc.b battleWorkA
    pha
    jsl.l AddArmorStatBonus
    jsl.l AddBattlePhysicalDefense
    jsl.l AddBattleMagicDefense
    pla
    sta.b battleWorkA
    rts
MergeBattleArmorPieceEnd:
.ENDS

; Except at 2500, subtract the given percentage of maximum HP.
; Division uses only the low word of the product.
.BANK 2 SLOT 0
.ORG $126F
.SECTION "ApplyEncounterHpCut" FORCE
ApplyEncounterHpCut:
    lda.w wBattleHpCut
    beq ApplyEncounterHpCutAt3A
    ldx.b battleActor
    cpx.w #$2500
    beq ApplyEncounterHpCutAt3A
    sta.b battleDividend
    stz.b $C5
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    sta.b battleDividend
    sep #$20
    lda.b #$64
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    sec
    sbc.b battleDivisor
    ldy.w #$0014
    sta (battleActor),y
    sep #$20
ApplyEncounterHpCutAt3A:
    rts
ApplyEncounterHpCutEnd:
.ENDS

; Compute the selected position directly for a three by four sprite.
.BANK 2 SLOT 0
.ORG $12AA
.SECTION "BuildAddedMemberBounds" FORCE
BuildAddedMemberBounds:
    lda.b battleFormation
    and.b #$7F
    sta.b battleRandomLow
    lda.b #$06
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$E000
    sta.w wBattleKeyList
    sep #$20
    lda.b battleFormation
    and.b #$7F
    sta.b battleRandomLow
    lda.b #$0C
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    lda.w wBattlePlacementFilter
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.b battleDividend
    adc.w #$73EB
    sta.b battleNamePtr
    sep #$20
    lda.b #$FE
    sta.b feTextBank
    ldy.w #$0000
    lda.b #$01
    sta (battleRangeStart),y
    ldy.w #$0001
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    ldy.w #$0001
    sta (battleRangeStart),y
    sep #$20
    ldy.w #$0007
    lda.b #$03
    sta (battleRangeStart),y
    ldy.w #$0001
    lda [battleNamePtr],y
    ldy.w #$0006
    sta (battleRangeStart),y
    sec
    sbc.b #$03
    inc a
    ldy.w #$0004
    sta (battleRangeStart),y
    ldy.w #$0008
    lda.b #$04
    sta (battleRangeStart),y
    ldy.w #$0000
    lda [battleNamePtr],y
    ldy.w #$0005
    sta (battleRangeStart),y
    sec
    sbc.b #$04
    inc a
    ldy.w #$0003
    sta (battleRangeStart),y
    rts
BuildAddedMemberBoundsEnd:
.ENDS

; Write ID, top, left and placement in the first six-byte packet.
.BANK 2 SLOT 0
.ORG $1335
.SECTION "PublishAddedMember" FORCE
PublishAddedMember:
    ldx.w #$0F42
    stx.b battleRangeEnd
    lda.b #$01
    sta.w wBattlePartySprites
    rep #$20
    ldy.w #$0001
    lda (battleRangeStart),y
    ldy.w #$0000
    sta (battleRangeEnd),y
    sep #$20
    ldy.w #$0003
    lda (battleRangeStart),y
    ldy.w #$0002
    sta (battleRangeEnd),y
    ldy.w #$0004
    lda (battleRangeStart),y
    ldy.w #$0003
    sta (battleRangeEnd),y
    ldy.w #$0004
    lda.w wBattlePlacementFilter
    rep #$20
    and.w #$00FF
    sta (battleRangeEnd),y
    sep #$20
    rts
PublishAddedMemberEnd:
.ENDS
