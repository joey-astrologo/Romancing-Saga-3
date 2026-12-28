; Action flags 34 allow a response. Party targets in formation zero
; use the commander branch, otherwise check the individual order.
.BANK 2 SLOT 0
.ORG $AC3B
.SECTION "TryCommandCounter" FORCE
TryCommandCounter:
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$20
    bne TryCommandCounterAt2C
    ldy.w #$0006
    lda [battleData],y
    bit.b #$34
    beq TryCommandCounterAt2C
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne TryCommandCounterAt27
    lda.w wBattleFormation
    cmp.b #$00
    bne TryCommandCounterAt27
    jsr.w CheckCommanderCounter
    bra TryCommandCounterAt2E
TryCommandCounterAt27:
    jsr.w CheckPersonalCounter
    bra TryCommandCounterAt2E
TryCommandCounterAt2C:
    lda.b #$00
TryCommandCounterAt2E:
    rts
TryCommandCounterEnd:
.ENDS

; Require opposing sides and exclude ID 51. A prepared reaction
; checks the side cost against subject WP.
.BANK 2 SLOT 0
.ORG $AC6A
.SECTION "CheckCommanderCounter" FORCE
CheckCommanderCounter:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    beq CheckCommanderCounterAt63
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne CheckCommanderCounterAt63
    sta.b battleCommandSide
    jsr.w LocateSideCommand
    ldy.w #$0008
    lda (battleSlot),y
    cmp.b #$51
    beq CheckCommanderCounterAt63
    ldy.w #$0005
    lda (battleSlot),y
    and.b #$7F
    cmp.b #$0B
    beq CheckCommanderCounterAt30
    jsr.w TryNewCommanderCounter
    bra CheckCommanderCounterAt65
CheckCommanderCounterAt30:
    ldy.w #$0006
    lda [battleData],y
    sta.w wBattleCounterMask
    ldx.b battleCommand
    phx
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    jsr.w ReadBasePointCost
    ldy.w #$0001
    lda [battleData],y
    sta.w wBattleCounterType
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    plx
    stx.b battleCommand
    ldy.w #$001A
    lda (battleSubject),y
    cmp.b battlePointCost
    bcc CheckCommanderCounterAt63
    jsr.w ExecuteCommanderCounter
    bra CheckCommanderCounterAt65
CheckCommanderCounterAt63:
    lda.b #$00
CheckCommanderCounterAt65:
    rts
CheckCommanderCounterEnd:
.ENDS

; Skip items and demo requests before looking for an upgrade.
.BANK 2 SLOT 0
.ORG $ACD0
.SECTION "TryNewCommanderCounter" FORCE
TryNewCommanderCounter:
    ldy.w #$0007
    lda (battleSlot),y
    cmp.b #$02
    beq TryNewCommanderCounterAt15
    lda.w wBattleRequest
    bit.b #$02
    bne TryNewCommanderCounterAt15
    jsr.w SearchCommanderCounters
    bra TryNewCommanderCounterAt17
TryNewCommanderCounterAt15:
    lda.b #$00
TryNewCommanderCounterAt17:
    rts
TryNewCommanderCounterEnd:
.ENDS

; Walk FE:3F0B, checking learned bits, roster, level and reaction type.
; The pointer save pushes B0 twice and pops the byte into B2.
.BANK 2 SLOT 0
.ORG $ACE8
.SECTION "SearchCommanderCounters" FORCE
SearchCommanderCounters:
    ldx.w #$3F0B
    stx.b battleNamePtr
    lda.b #$FE
    sta.b feTextBank
    ldy.w #$0008
    lda (battleSlot),y
    sta.b battleWorkA
SearchCommanderCountersLoop10:
    ldy.w #$0000
    lda [battleNamePtr],y
    cmp.b #$FF
    bne SearchCommanderCountersAt1C
    jmp.w SearchCommanderCountersAtC6
SearchCommanderCountersAt1C:
    cmp.b battleWorkA
    beq SearchCommanderCountersAt37
    ldy.w #$0001
    lda [battleNamePtr],y
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.w #$0002
    adc.b battleNamePtr
    sta.b battleNamePtr
    sep #$20
    bra SearchCommanderCountersLoop10
SearchCommanderCountersAt37:
    ldy.w #$0001
    lda [battleNamePtr],y
    ldx.b battleNamePtr
    inx
    inx
    stx.b battleNamePtr
SearchCommanderCountersLoop42:
    pha
    ldy.w #$0000
    lda [battleNamePtr],y
    sta.b battleActionID
    jsr.w IsCombinationLearned
    bne SearchCommanderCountersAt92
    jsr.w TryCombinationRoster
    bne SearchCommanderCountersAt92
    jsr.w IsCounterParticipant
    beq SearchCommanderCountersAt92
    ldy.w #$0001
    lda [battleNamePtr],y
    sta.b battleDifficulty
    ldy.w #$0033
    lda (battleActor),y
    sta.b battleEnemyLevel
    stz.b battlePointBias
    jsr.w RollTechniqueDifficulty
    bne SearchCommanderCountersAt92
    ldy.w #$0006
    lda [battleData],y
    sta.w wBattleCounterMask
    ldx.b battleData
    phx
    lda.b battleData
    pha
    jsr.w LocateOrdinaryAction
    ldy.w #$0001
    lda [battleData],y
    sta.w wBattleCounterType
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    jsr.w TestCommanderCounterMask
    bne SearchCommanderCountersAt9E
SearchCommanderCountersAt92:
    ldx.b battleNamePtr
    inx
    inx
    stx.b battleNamePtr
    pla
    dec a
    bne SearchCommanderCountersLoop42
    bra SearchCommanderCountersAtC6
SearchCommanderCountersAt9E:
    pla
    jsr.w LearnCombination
    ldy.w #$0006
    lda.b #$80
    sta (battleSlot),y
    ldy.w #$0008
    lda.b battleActionID
    sta (battleSlot),y
    jsr.w RebuildCommanderCounter
    jsr.w LeadCounterWithTarget
    jsr.w ReorderCounterWeapons
    lda.b battleEffectFlags
    ora.b #$80
    sta.b battleEffectFlags
    jsr.w ResolvePhysicalCounter
    lda.b #$FF
    bra SearchCommanderCountersAtC8
SearchCommanderCountersAtC6:
    lda.b #$00
SearchCommanderCountersAtC8:
    rts
SearchCommanderCountersEnd:
.ENDS

; Verify reaction mask and membership before trying the learned
; substitution or rebuilding the current combination.
.BANK 2 SLOT 0
.ORG $ADB1
.SECTION "ExecuteCommanderCounter" FORCE
ExecuteCommanderCounter:
    jsr.w TestCommanderCounterMask
    beq ExecuteCommanderCounterAt22
    jsr.w IsCounterParticipant
    beq ExecuteCommanderCounterAt22
    jsr.w SearchCommanderCounters
    bne ExecuteCommanderCounterAt22
    lda.b #$00
    sta.b battleCommandSide
    jsr.w LocateSideCommand
    jsr.w RebuildCommanderCounter
    jsr.w LeadCounterWithTarget
    jsr.w ReorderCounterWeapons
    jsr.w RollCombinationCounter
ExecuteCommanderCounterAt22:
    rts
ExecuteCommanderCounterEnd:
.ENDS

; Type two requires 20, type five requires 04, otherwise test 10.
.BANK 2 SLOT 0
.ORG $ADD4
.SECTION "TestCommanderCounterMask" FORCE
TestCommanderCounterMask:
    lda.w wBattleCounterType
    cmp.b #$02
    bne TestCommanderCounterMaskAt0B
    lda.b #$20
    bra TestCommanderCounterMaskAt15
TestCommanderCounterMaskAt0B:
    cmp.b #$05
    bne TestCommanderCounterMaskAt13
    lda.b #$04
    bra TestCommanderCounterMaskAt15
TestCommanderCounterMaskAt13:
    lda.b #$10
TestCommanderCounterMaskAt15:
    bit.w wBattleCounterMask
    rts
TestCommanderCounterMaskEnd:
.ENDS

; Verify actor eligibility and membership of the targeted slot.
.BANK 2 SLOT 0
.ORG $ADED
.SECTION "IsCounterParticipant" FORCE
IsCounterParticipant:
    ldy.w #$0007
    lda (battleTarget),y
    bit.b #$84
    bne IsCounterParticipantAt34
    ldy.w #$0005
    lda (battleTarget),y
    bne IsCounterParticipantAt34
    ldy.w #$0006
    lda (battleTarget),y
    bit.b #$0F
    bne IsCounterParticipantAt34
    ldy.w #$0005
    lda (battleCommand),y
    sta.b battleWorkA
    ldx.w #$0000
IsCounterParticipantLoop23:
    lda.w wCommanderParticipants,x
    cmp.b #$FF
    beq IsCounterParticipantAt34
    cmp.b battleWorkA
    beq IsCounterParticipantAt38
    inx
    cpx.w #$0005
    bne IsCounterParticipantLoop23
IsCounterParticipantAt34:
    lda.b #$00
    bra IsCounterParticipantAt3A
IsCounterParticipantAt38:
    lda.b #$FF
IsCounterParticipantAt3A:
    rts
IsCounterParticipantEnd:
.ENDS

; Reconstruct individual choices and assign physical partners
; while preserving all current command pointers.
.BANK 2 SLOT 0
.ORG $AE28
.SECTION "RebuildCommanderCounter" FORCE
RebuildCommanderCounter:
    ldx.b battleCommand
    phx
    ldx.b battleResult
    phx
    ldx.b battleSlot
    phx
    ldx.b battleTarget
    phx
    ldx.b battleActor
    phx
    lda.b battleDefense
    pha
    ldx.b battleSlot
    stx.b battleCommand
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleActionID
    jsr.w LocateBattleCombination
    jsr.w FillCombinationWeapons
    jsr.w IssuePartyOrders
    jsr.w AssignPhysicalPartners
    lda.b battleStrategy
    cmp.b #$01
    bne RebuildCommanderCounterAt51
    ldx.w #$153D
    stx.b battleCommand
    lda.b #$00
    sta.b battleCommandSide
    jsr.w LocateSideCommand
    lda.b battlePartySize
RebuildCommanderCounterLoop3D:
    pha
    jsr.w DefendOutsideCombination
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    sep #$20
    pla
    dec a
    bne RebuildCommanderCounterLoop3D
RebuildCommanderCounterAt51:
    pla
    sta.b battleDefense
    plx
    stx.b battleActor
    plx
    stx.b battleTarget
    plx
    stx.b battleSlot
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
    rts
RebuildCommanderCounterEnd:
.ENDS

; Put the target first, then append the other participating indices.
.BANK 2 SLOT 0
.ORG $AE8C
.SECTION "LeadCounterWithTarget" FORCE
LeadCounterWithTarget:
    ldy.w #$0005
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleSlot),y
    sta.b battleWorkA
    lda.b #$00
    sta.b battleWorkB
    ldy.w #$0001
LeadCounterWithTargetLoop13:
    ldx.w #$0000
LeadCounterWithTargetLoop16:
    lda.w wCommanderParticipants,x
    cmp.b #$FF
    beq LeadCounterWithTargetAt2B
    cmp.b battleWorkA
    beq LeadCounterWithTargetAt2B
    cmp.b battleWorkB
    beq LeadCounterWithTargetAt34
    inx
    cpx.w #$0005
    bne LeadCounterWithTargetLoop16
LeadCounterWithTargetAt2B:
    inc.b battleWorkB
    lda.b battleWorkB
    cmp.b #$05
    bne LeadCounterWithTargetLoop13
    rts
LeadCounterWithTargetAt34:
    sta (battleSlot),y
    iny
    bra LeadCounterWithTargetAt2B
LeadCounterWithTargetEnd:
.ENDS

; Move the target weapon to the front of the five equipment bytes.
.BANK 2 SLOT 0
.ORG $AEC5
.SECTION "ReorderCounterWeapons" FORCE
ReorderCounterWeapons:
    ldy.w #$0005
    lda (battleCommand),y
    sta.b battleWorkA
    stz.b battleWorkB
    ldx.w #$0000
ReorderCounterWeaponsLoop0C:
    lda.w wCommanderParticipants,x
    cmp.b battleWorkA
    beq ReorderCounterWeaponsAt18
    inc.b battleWorkB
    inx
    bra ReorderCounterWeaponsLoop0C
ReorderCounterWeaponsAt18:
    rep #$20
    txa
    clc
    adc.w #$000A
    tay
    sep #$20
    lda (battleSlot),y
    sta.w wBattleReturnWeapons
    stz.b battleWorkC
    ldx.w #$0001
    ldy.w #$000A
ReorderCounterWeaponsLoop2F:
    lda.b battleWorkB
    cmp.b battleWorkC
    beq ReorderCounterWeaponsAt3B
    lda (battleSlot),y
    sta.w wBattleReturnWeapons,x
    inx
ReorderCounterWeaponsAt3B:
    inc.b battleWorkC
    iny
    cpy.w #$000F
    bne ReorderCounterWeaponsLoop2F
    ldy.w #$000A
    lda.w wBattleReturnWeapons
    sta (battleSlot),y
    ldx.w #$0001
    ldy.w #$000B
ReorderCounterWeaponsLoop51:
    lda.w wBattleReturnWeapons,x
    sta (battleSlot),y
    inx
    iny
    cpy.w #$000F
    bne ReorderCounterWeaponsLoop51
    rts
ReorderCounterWeaponsEnd:
.ENDS

; Require different sides. A prepared response needs sufficient WP
; and a compatible counter type.
.BANK 2 SLOT 0
.ORG $AF23
.SECTION "CheckPersonalCounter" FORCE
CheckPersonalCounter:
    ldy.w #$0005
    lda (battleTarget),y
    bne CheckPersonalCounterAt60
    jsr.w LocateTargetCommand
    ldy.w #$0000
    lda (battleCommand),y
    and.b #$80
    sta.b battleWorkA
    lda (battleSlot),y
    and.b #$80
    cmp.b battleWorkA
    beq CheckPersonalCounterAt60
    ldy.w #$0007
    lda (battleTarget),y
    bit.b #$40
    bne CheckPersonalCounterAt29
    jsr.w TryNewPersonalCounter
    bra CheckPersonalCounterAt62
CheckPersonalCounterAt29:
    ldy.w #$0006
    lda [battleData],y
    sta.w wBattleCounterMask
    ldx.b battleCommand
    phx
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    ldx.b battleSlot
    stx.b battleCommand
    jsr.w ComputeActionCost
    ldy.w #$0001
    lda [battleData],y
    sta.w wBattleCounterType
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    plx
    stx.b battleCommand
    ldy.w #$001A
    lda (battleTarget),y
    cmp.b battlePointCost
    bcc CheckPersonalCounterAt60
    jsr.w ExecutePersonalCounter
    bra CheckPersonalCounterAt62
CheckPersonalCounterAt60:
    lda.b #$00
CheckPersonalCounterAt62:
    rts
CheckPersonalCounterEnd:
.ENDS

; Test target and destination capacity before the learning search.
.BANK 2 SLOT 0
.ORG $AF86
.SECTION "TryNewPersonalCounter" FORCE
TryNewPersonalCounter:
    jsr.w CanLearnCounter
    bne TryNewPersonalCounterAt10
    jsl.l CheckTargetTechniqueSpace
    bne TryNewPersonalCounterAt10
    jsr.w SearchPersonalCounters
    bra TryNewPersonalCounterAt12
TryNewPersonalCounterAt10:
    lda.b #$00
TryNewPersonalCounterAt12:
    rts
TryNewPersonalCounterEnd:
.ENDS

; Exclude enemy, guest, disabled, defending, spent and demo commands.
.BANK 2 SLOT 0
.ORG $AF99
.SECTION "CanLearnCounter" FORCE
CanLearnCounter:
    ldy.w #$0000
    lda (battleSlot),y
    bit.b #$80
    bne CanLearnCounterAt34
    cmp.w wBattleGuestSlot
    beq CanLearnCounterAt34
    ldy.w #$0006
    lda (battleTarget),y
    bit.b #$0F
    bne CanLearnCounterAt34
    ldy.w #$0005
    lda (battleSlot),y
    cmp.b #$0C
    beq CanLearnCounterAt34
    ldy.w #$0006
    lda (battleSlot),y
    cmp.b #$00
    beq CanLearnCounterAt34
    lda.w wBattleRequest
    bit.b #$02
    bne CanLearnCounterAt34
    lda.b #$00
    bra CanLearnCounterAt36
CanLearnCounterAt34:
    lda.b #$FF
CanLearnCounterAt36:
    rts
CanLearnCounterEnd:
.ENDS

; Resolve a variable-length FE:3F1B list by the defender action.
; Successful candidates select weapon, recovery or ordinary counters.
.BANK 2 SLOT 0
.ORG $AFD0
.SECTION "SearchPersonalCounters" FORCE
SearchPersonalCounters:
    ldx.w #$3F1B
    stx.b battleNamePtr
    lda.b #$FE
    sta.b feTextBank
    ldy.w #$0008
    lda (battleSlot),y
    sta.b battleWorkA
SearchPersonalCountersLoop10:
    ldy.w #$0000
    lda [battleNamePtr],y
    cmp.b #$FF
    bne SearchPersonalCountersAt1C
    jmp.w SearchPersonalCountersAt105
SearchPersonalCountersAt1C:
    cmp.b battleWorkA
    beq SearchPersonalCountersAt37
    ldy.w #$0001
    lda [battleNamePtr],y
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.w #$0002
    adc.b battleNamePtr
    sta.b battleNamePtr
    sep #$20
    bra SearchPersonalCountersLoop10
SearchPersonalCountersAt37:
    ldy.w #$0001
    lda [battleNamePtr],y
    ldx.b battleNamePtr
    inx
    inx
    stx.b battleNamePtr
SearchPersonalCountersLoop42:
    pha
    ldy.w #$0000
    lda [battleNamePtr],y
    sta.b battleActionID
    sta.b battleRandomLow
    jsl.l HasTargetTechnique
    bne SearchPersonalCountersAtC2
    ldx.w #$F50A
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w TestBattleBit
    bne SearchPersonalCountersAtC2
    ldy.w #$0001
    lda [battleNamePtr],y
    sta.b battleDifficulty
    ldy.w #$0033
    lda (battleActor),y
    sta.b battleEnemyLevel
    ldx.b battleActor
    phx
    ldx.b battleTarget
    stx.b battleActor
    jsr.w CheckTechniqueAptitude
    bne SearchPersonalCountersAt86
    plx
    stx.b battleActor
    stz.b battlePointBias
    jsr.w RollRareSpark
    beq SearchPersonalCountersAtA4
    bra SearchPersonalCountersAtC2
SearchPersonalCountersAt86:
    plx
    stx.b battleActor
    ldx.b battleActor
    phx
    ldx.b battleTarget
    stx.b battleActor
    jsr.w IsWeaponSpecialist
    beq SearchPersonalCountersAt9A
    ldy.w #$001D
    lda (battleTarget),y
SearchPersonalCountersAt9A:
    sta.b battlePointBias
    plx
    stx.b battleActor
    jsr.w RollFavoredSpark
    bne SearchPersonalCountersAtC2
SearchPersonalCountersAtA4:
    ldy.w #$0006
    lda [battleData],y
    sta.w wBattleCounterMask
    jsr.w LocateAlternateAction
    ldy.w #$0001
    lda [battleAlternate],y
    sta.w wBattleCounterType
    lda.b battleActionID
    cmp.b #$98
    beq SearchPersonalCountersAtCF
    jsr.w TestPersonalCounterMask
    bne SearchPersonalCountersAtCF
SearchPersonalCountersAtC2:
    ldx.b battleNamePtr
    inx
    inx
    stx.b battleNamePtr
    pla
    dec a
    beq SearchPersonalCountersAt105
    jmp.w SearchPersonalCountersLoop42
SearchPersonalCountersAtCF:
    pla
    ldx.b battleActor
    phx
    ldx.b battleTarget
    stx.b battleActor
    jsl.l LearnBattleTechnique
    plx
    stx.b battleActor
    ldy.w #$0006
    lda.b #$80
    sta (battleSlot),y
    ldy.w #$0008
    lda.b battleActionID
    sta (battleSlot),y
    cmp.b #$30
    bne SearchPersonalCountersAtF5
    jsr.w ResolveWeaponCounter
    bra SearchPersonalCountersAt101
SearchPersonalCountersAtF5:
    cmp.b #$98
    bne SearchPersonalCountersAtFE
    jsr.w ResolveReturnRecovery
    bra SearchPersonalCountersAt101
SearchPersonalCountersAtFE:
    jsr.w ResolvePhysicalCounter
SearchPersonalCountersAt101:
    lda.b #$FF
    bra SearchPersonalCountersAt107
SearchPersonalCountersAt105:
    lda.b #$00
SearchPersonalCountersAt107:
    rts
SearchPersonalCountersEnd:
.ENDS

; After the optional upgrade choose weapon, unarmed or normal response.
.BANK 2 SLOT 0
.ORG $B0D8
.SECTION "ExecutePersonalCounter" FORCE
ExecutePersonalCounter:
    jsr.w TestPersonalCounterMask
    beq ExecutePersonalCounterAt26
    jsl.l CheckTargetTechniqueSpace
    bne ExecutePersonalCounterAt0E
    jsr.w TryCounterUpgrade
ExecutePersonalCounterAt0E:
    lda.w wBattleCounterType
    cmp.b #$03
    bne ExecutePersonalCounterAt1A
    jsr.w RollWeaponCounter
    bra ExecutePersonalCounterAt26
ExecutePersonalCounterAt1A:
    cmp.b #$01
    bne ExecutePersonalCounterAt23
    jsr.w RollUnarmedCounter
    bra ExecutePersonalCounterAt26
ExecutePersonalCounterAt23:
    jsr.w RollPhysicalCounter
ExecutePersonalCounterAt26:
    rts
ExecutePersonalCounterEnd:
.ENDS

; Attempt to replace 2E with 30 and reload the final counter type.
.BANK 2 SLOT 0
.ORG $B0FF
.SECTION "TryCounterUpgrade" FORCE
TryCounterUpgrade:
    ldy.w #$0008
    lda (battleSlot),y
    cmp.b #$2E
    beq TryCounterUpgradeAt0C
    jmp.w TryCounterUpgradeAtA1
TryCounterUpgradeAt0C:
    lda.b #$30
    sta.b battleRandomLow
    sta.b battleActionID
    jsl.l HasTargetTechnique
    beq TryCounterUpgradeAt1B
    jmp.w TryCounterUpgradeAtA1
TryCounterUpgradeAt1B:
    ldx.w #$F50A
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w TestBattleBit
    bne TryCounterUpgradeAtA1
    ldx.w #$3F1B
    stx.b battleNamePtr
    lda.b #$FE
    sta.b feTextBank
TryCounterUpgradeLoop32:
    ldy.w #$0000
    lda [battleNamePtr],y
    cmp.b #$FF
    beq TryCounterUpgradeAtA1
    cmp.b #$2E
    beq TryCounterUpgradeAt56
    ldy.w #$0001
    lda [battleNamePtr],y
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.w #$0002
    adc.b battleNamePtr
    sta.b battleNamePtr
    sep #$20
    bra TryCounterUpgradeLoop32
TryCounterUpgradeAt56:
    ldx.b battleNamePtr
    inx
    inx
    stx.b battleNamePtr
    ldy.w #$0001
    lda [battleNamePtr],y
    sta.b battleDifficulty
    ldy.w #$0033
    lda (battleActor),y
    sta.b battleEnemyLevel
    ldx.b battleActor
    phx
    ldx.b battleTarget
    stx.b battleActor
    jsr.w IsWeaponSpecialist
    beq TryCounterUpgradeAt7B
    ldy.w #$001D
    lda (battleTarget),y
TryCounterUpgradeAt7B:
    sta.b battlePointBias
    plx
    stx.b battleActor
    jsr.w RollTechniqueDifficulty
    bne TryCounterUpgradeAtA1
    ldx.b battleActor
    phx
    ldx.b battleTarget
    stx.b battleActor
    jsl.l LearnBattleTechnique
    plx
    stx.b battleActor
    ldy.w #$0006
    lda.b #$80
    sta (battleSlot),y
    ldy.w #$0008
    lda.b battleActionID
    sta (battleSlot),y
TryCounterUpgradeAtA1:
    ldy.w #$0008
    lda (battleSlot),y
    sta.b battleActionID
    jsr.w LocateAlternateAction
    ldy.w #$0001
    lda [battleAlternate],y
    sta.w wBattleCounterType
    rts
TryCounterUpgradeEnd:
.ENDS

; Type two requires mask 20, all other types test 10.
.BANK 2 SLOT 0
.ORG $B1B3
.SECTION "TestPersonalCounterMask" FORCE
TestPersonalCounterMask:
    lda.w wBattleCounterType
    cmp.b #$02
    bne TestPersonalCounterMaskAt0B
    lda.b #$20
    bra TestPersonalCounterMaskAt0D
TestPersonalCounterMaskAt0B:
    lda.b #$10
TestPersonalCounterMaskAt0D:
    bit.w wBattleCounterMask
    rts
TestPersonalCounterMaskEnd:
.ENDS

; Check weapon protection, success and a free slot. Update both
; current and saved equipment before clearing the opposing slot.
.BANK 2 SLOT 0
.ORG $B1C4
.SECTION "TransferCounterWeapon" FORCE
TransferCounterWeapon:
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    beq TransferCounterWeaponAt88
    lda.w wBattleCounterWeapon
    cmp.b #$FF
    beq TransferCounterWeaponAt88
    ldy.w #$0047
    lda (battleTarget),y
    cmp.w wBattleCounterWeapon
    bne TransferCounterWeaponAt1E
    lda.b #$80
    bra TransferCounterWeaponAt20
TransferCounterWeaponAt1E:
    lda.b #$40
TransferCounterWeaponAt20:
    sta.b battleWorkA
    ldy.w #$004F
    lda (battleTarget),y
    bit.b battleWorkA
    bne TransferCounterWeaponAt88
    jsr.w TestWeaponTransfer
    bne TransferCounterWeaponAt88
    ldy.w #$0047
    lda (battleActor),y
    cmp.b #$FF
    bne TransferCounterWeaponAt4A
    jsr.w LocateBattleTemplate
    ldy.w #$002B
    lda [battleNamePtr],y
    cmp.b #$FF
    bne TransferCounterWeaponAt4A
    ldy.w #$0047
    bra TransferCounterWeaponAt5B
TransferCounterWeaponAt4A:
    ldy.w #$0048
TransferCounterWeaponLoop4D:
    lda (battleActor),y
    cmp.b #$FF
    beq TransferCounterWeaponAt5B
    iny
    cpy.w #$004B
    bne TransferCounterWeaponLoop4D
    bra TransferCounterWeaponAt88
TransferCounterWeaponAt5B:
    lda.w wBattleCounterWeapon
    sta (battleActor),y
    rep #$20
    tya
    sec
    sbc.w #$0047
    clc
    adc.w #$006E
    tay
    sep #$20
    lda.w wBattleCounterWeapon
    sta (battleActor),y
    ldy.w #$0047
TransferCounterWeaponLoop76:
    lda (battleTarget),y
    cmp.w wBattleCounterWeapon
    beq TransferCounterWeaponAt80
    iny
    bra TransferCounterWeaponLoop76
TransferCounterWeaponAt80:
    lda.b #$FF
    sta (battleTarget),y
    lda.b #$00
    bra TransferCounterWeaponAt8A
TransferCounterWeaponAt88:
    lda.b #$FF
TransferCounterWeaponAt8A:
    rts
TransferCounterWeaponEnd:
.ENDS

; Resolve a default form if necessary and test the other low bit.
.BANK 2 SLOT 0
.ORG $B24F
.SECTION "CheckOppositeForm" FORCE
CheckOppositeForm:
    ldy.w #$0008
    lda (battleTarget),y
    bit.b #$3F
    bne CheckOppositeFormAt0D
    jsl.l ApplyTargetProtection
CheckOppositeFormAt0D:
    ldy.w #$0008
    lda (battleActor),y
    bit.b #$01
    beq CheckOppositeFormAt1C
    lda (battleTarget),y
    bit.b #$01
    bra CheckOppositeFormAt20
CheckOppositeFormAt1C:
    lda (battleTarget),y
    bit.b #$02
CheckOppositeFormAt20:
    rts
CheckOppositeFormEnd:
.ENDS

; Change the pending target to F1 only for a live redirectable command.
.BANK 2 SLOT 0
.ORG $B270
.SECTION "RedirectActiveCommand" FORCE
RedirectActiveCommand:
    ldx.b battleCommand
    phx
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    ldy.w #$0005
    lda (battleTarget),y
    bne RedirectActiveCommandAt51
    jsr.w LocateTargetCommand
    ldy.w #$0006
    lda (battleSlot),y
    cmp.b #$00
    beq RedirectActiveCommandAt51
    ldy.w #$0005
    lda (battleSlot),y
    and.b #$7F
    cmp.b #$0B
    bcs RedirectActiveCommandAt51
    ldx.b battleSlot
    stx.b battleCommand
    jsr.w LocateBattleAction
    ldy.w #$0005
    lda [battleData],y
    and.b #$06
    cmp.b #$00
    beq RedirectActiveCommandAt51
    ldy.w #$0005
    lda [battleData],y
    and.b #$26
    cmp.b #$22
    beq RedirectActiveCommandAt51
    cmp.b #$26
    beq RedirectActiveCommandAt51
    ldy.w #$0005
    lda.b battlePrimaryTarget
    sta (battleSlot),y
    bra RedirectActiveCommandAt5F
RedirectActiveCommandAt51:
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
RedirectActiveCommandAt5F:
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    plx
    stx.b battleCommand
    rts
RedirectActiveCommandEnd:
.ENDS

; Save the first enemy HP pair, then roll an unused stage from six
; through nine and mark the enemy record with bit fourteen.
.BANK 2 SLOT 0
.ORG $B2D9
.SECTION "ChooseUnusedStage" FORCE
ChooseUnusedStage:
    lda.w wBattleStageFlags
    cmp.b #$0F
    beq ChooseUnusedStageAt4F
    ldx.w wBattleFirstEnemyHP
    stx.w wBattleStageHP
    ldx.w $2016
    stx.w wBattleStageMax
ChooseUnusedStageLoop13:
    stz.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    tax
    lda.l StageSelectionBits,x
    bit.w wBattleStageFlags
    bne ChooseUnusedStageLoop13
    lda.b battleRandomLow
    clc
    adc.b #$06
    sta.w wBattlePattern
    lda.b battleOrderFlags
    ora.b #$08
    sta.b battleOrderFlags
    jsr.w RebuildStageEnemy
    lda.b battleOrderFlags
    and.b #$F7
    sta.b battleOrderFlags
    rep #$20
    lda.w wBattleEnemies
    ora.w #$4000
    sta.w wBattleEnemies
    sep #$20
ChooseUnusedStageAt4F:
    rts
ChooseUnusedStageEnd:
.ENDS

; Only scan when standing count differs. Save the first down slot at 149A.
.BANK 2 SLOT 0
.ORG $B32D
.SECTION "FindFallenMember" FORCE
FindFallenMember:
    ldx.b battleActor
    phx
    lda.b battlePartySize
    cmp.b battlePartyStanding
    beq FindFallenMemberAt37
    ldx.w #$2280
    stx.b battleActor
    lda.b #$00
FindFallenMemberLoop10:
    pha
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$80
    beq FindFallenMemberAt25
    pla
    sta.w wBattleSwapSlot
    plx
    stx.b battleActor
    lda.b #$00
    bra FindFallenMemberAt3C
FindFallenMemberAt25:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    inc a
    cmp.b battlePartySize
    bne FindFallenMemberLoop10
FindFallenMemberAt37:
    plx
    stx.b battleActor
    lda.b #$FF
FindFallenMemberAt3C:
    rts
FindFallenMemberEnd:
.ENDS

; Build the list of active members and choose an eligible replacement.
.BANK 2 SLOT 0
.ORG $B36A
.SECTION "PickSwapPartner" FORCE
PickSwapPartner:
    ldx.b battleActor
    phx
    ldx.w #$2280
    stx.b battleActor
    lda.b #$FF
    sta.w wBattleCandidates
    sta.w $1535
    sta.w $1536
    sta.w $1537
    sta.w $1538
    stz.b battleWorkA
    stz.b battleWorkB
    ldx.w #$0000
PickSwapPartnerLoop20:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne PickSwapPartnerAt3A
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$80
    bne PickSwapPartnerAt3A
    lda.b battleWorkA
    sta.w wBattleCandidates,x
    inc.b battleWorkB
    inx
PickSwapPartnerAt3A:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleWorkA
    lda.b battleWorkA
    cmp.b battlePartySize
    bne PickSwapPartnerLoop20
    lda.b battleWorkB
    cmp.b #$01
    bne PickSwapPartnerAt59
    ldx.w #$0000
    bra PickSwapPartnerAt69
PickSwapPartnerAt59:
    stz.b battleRandomLow
    lda.b battleWorkB
    dec a
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    tax
PickSwapPartnerAt69:
    lda.w wBattleCandidates,x
    sta.w wBattleSwapPartner
    plx
    stx.b battleActor
    rts
PickSwapPartnerEnd:
.ENDS
