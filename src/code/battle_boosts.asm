; If 21 bit 20 is set and action +05 bit 80 is clear,
; add EF to damage and set 21 bit 40.
.BANK 62 SLOT 0
.ORG $DBA7
.SECTION "ApplyBattlePowerReserve" FORCE
ApplyBattlePowerReserve:
    lda.b $21
    bit.b #$20
    beq ApplyBattlePowerReserveAt20
    ldy.w #$0005
    lda [battleData],y
    bit.b #$80
    bne ApplyBattlePowerReserveAt20
    rep #$20
    lda.b battleDamage
    clc
    adc.b $EF
    sta.b battleDamage
    sep #$20
    lda.b $21
    ora.b #$40
    sta.b $21
ApplyBattlePowerReserveAt20:
    rtl
ApplyBattlePowerReserveEnd:
.ENDS

; Party attacks only. Test three groups of action +04 against
; actor +0A bits 20,10,08. A match adds a quarter.
.BANK 62 SLOT 0
.ORG $DBC8
.SECTION "ApplyBattleTypeBonus" FORCE
ApplyBattleTypeBonus:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne ApplyBattleTypeBonusAt4A
    ldy.w #$0004
    lda [battleData],y
    beq ApplyBattleTypeBonusAt4A
    sta.b battleWorkA
    bit.b #$E0
    beq ApplyBattleTypeBonusAt1F
    ldy.w #$000A
    lda (battleActor),y
    bit.b #$20
    bne ApplyBattleTypeBonusAt3D
ApplyBattleTypeBonusAt1F:
    lda.b battleWorkA
    bit.b #$10
    beq ApplyBattleTypeBonusAt2E
    ldy.w #$000A
    lda (battleActor),y
    bit.b #$10
    bne ApplyBattleTypeBonusAt3D
ApplyBattleTypeBonusAt2E:
    lda.b battleWorkA
    bit.b #$0F
    beq ApplyBattleTypeBonusAt4A
    ldy.w #$000A
    lda (battleActor),y
    bit.b #$08
    beq ApplyBattleTypeBonusAt4A
ApplyBattleTypeBonusAt3D:
    rep #$20
    lda.b battleDamage
    lsr a
    lsr a
    clc
    adc.b battleDamage
    sta.b battleDamage
    sep #$20
ApplyBattleTypeBonusAt4A:
    rtl
ApplyBattleTypeBonusEnd:
.ENDS

; For bank one and category at least five, compare the code from
; FE:DC56 with the corresponding environment field. Add a quarter.
.BANK 62 SLOT 0
.ORG $DC13
.SECTION "ApplyBattleFieldBonus" FORCE
ApplyBattleFieldBonus:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$01
    bne ApplyBattleFieldBonusAt42
    lda.b #$00
    xba
    ldy.w #$000C
    lda [battleData],y
    and.b #$0F
    cmp.b #$05
    bcc ApplyBattleFieldBonusAt42
    sec
    sbc.b #$05
    pha
    tax
    lda.l BattleFieldBonuses,x
    sta.b battleWorkA
    pla
    cmp.b #$09
    bcs ApplyBattleFieldBonusAt2D
    lda.b battleEnvironment
    and.b #$38
    bra ApplyBattleFieldBonusAt31
ApplyBattleFieldBonusAt2D:
    lda.b battleEnvironment
    and.b #$07
ApplyBattleFieldBonusAt31:
    cmp.b battleWorkA
    bne ApplyBattleFieldBonusAt42
    rep #$20
    lda.b battleDamage
    lsr a
    lsr a
    clc
    adc.b battleDamage
    sta.b battleDamage
    sep #$20
ApplyBattleFieldBonusAt42:
    rtl
ApplyBattleFieldBonusEnd:
.ENDS

; Bank one also checks the equipped class mask. A hit adds a quarter.
.BANK 62 SLOT 0
.ORG $DC5C
.SECTION "ApplyBattleEquipmentBonus" FORCE
ApplyBattleEquipmentBonus:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$01
    bne ApplyBattleEquipmentBonusAt1C
    jsl.l TestBattleEquipmentClass
    bne ApplyBattleEquipmentBonusAt1C
    rep #$20
    lda.b battleDamage
    lsr a
    lsr a
    clc
    adc.b battleDamage
    sta.b battleDamage
    sep #$20
ApplyBattleEquipmentBonusAt1C:
    rtl
ApplyBattleEquipmentBonusEnd:
.ENDS

; IDs 00 and 99 double with the 0200 equipment property.
.BANK 62 SLOT 0
.ORG $DC79
.SECTION "DoubleBasicDamage" FORCE
DoubleBasicDamage:
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$00
    beq DoubleBasicDamageAt0D
    cmp.b #$99
    bne DoubleBasicDamageAt1C
DoubleBasicDamageAt0D:
    jsl.l HasBasicDamageProperty
    bne DoubleBasicDamageAt1C
    rep #$20
    lda.b battleDamage
    asl a
    sta.b battleDamage
    sep #$20
DoubleBasicDamageAt1C:
    rtl
DoubleBasicDamageEnd:
.ENDS

; Double when the acting character has bit 40 at +09.
.BANK 62 SLOT 0
.ORG $DC96
.SECTION "DoubleMarkedDamage" FORCE
DoubleMarkedDamage:
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$40
    beq DoubleMarkedDamageAt0F
    rep #$20
    asl.b battleDamage
    sep #$20
DoubleMarkedDamageAt0F:
    rtl
DoubleMarkedDamageEnd:
.ENDS

; Effect 29 selects 9999 if matching high bits of +03 and D9
; or equality of their low five bits.
.BANK 62 SLOT 0
.ORG $DCA6
.SECTION "CheckBattleMaximum" FORCE
CheckBattleMaximum:
    ldy.w #$000A
    lda [battleData],y
    cmp.b #$29
    bne CheckBattleMaximumAt2A
    ldy.w #$0003
    lda (battleTarget),y
    and.b #$E0
    bit.b battleAccuracy
    bne CheckBattleMaximumAt25
    lda.b battleAccuracy
    and.b #$1F
    sta.b battleWorkA
    ldy.w #$0003
    lda (battleTarget),y
    and.b #$1F
    cmp.b battleWorkA
    bne CheckBattleMaximumAt2A
CheckBattleMaximumAt25:
    ldx.w #$270F
    stx.b battleDamage
CheckBattleMaximumAt2A:
    rtl
CheckBattleMaximumEnd:
.ENDS

; For a matching attack class, set result bit 2000, consume
; target +09 bit 40 and return FF.
.BANK 62 SLOT 0
.ORG $DCD1
.SECTION "ConsumeTargetBarrier" FORCE
ConsumeTargetBarrier:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$40
    beq ConsumeTargetBarrierAt2B
    ldy.w #$0004
    lda [battleData],y
    bit.b #$F0
    beq ConsumeTargetBarrierAt2B
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$2000
    sta (battleResult),y
    sep #$20
    ldy.w #$0009
    lda (battleTarget),y
    and.b #$BF
    sta (battleTarget),y
    lda.b #$FF
ConsumeTargetBarrierAt2B:
    rtl
ConsumeTargetBarrierEnd:
.ENDS

; Copy target +09 bits 10 and 20 to result bits 0001 and 4000.
.BANK 62 SLOT 0
.ORG $DCFD
.SECTION "CopyTargetDamageFlags" FORCE
CopyTargetDamageFlags:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$10
    beq CopyTargetDamageFlagsAt17
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
CopyTargetDamageFlagsAt17:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$20
    beq CopyTargetDamageFlagsAt2E
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$4000
    sta (battleResult),y
    sep #$20
CopyTargetDamageFlagsAt2E:
    rtl
CopyTargetDamageFlagsEnd:
.ENDS

; Copy target +05 bit 80 into the high bit of the result.
.BANK 62 SLOT 0
.ORG $DD2C
.SECTION "CopyTargetIncapacity" FORCE
CopyTargetIncapacity:
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$80
    beq CopyTargetIncapacityAt17
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$8000
    sta (battleResult),y
    sep #$20
CopyTargetIncapacityAt17:
    rtl
CopyTargetIncapacityEnd:
.ENDS

; Limit E9 to 9999 unsigned.
.BANK 62 SLOT 0
.ORG $DD44
.SECTION "CapBattleDamage" FORCE
CapBattleDamage:
    rep #$20
    lda.w #$270F
    cmp.b battleDamage
    bcs CapBattleDamageAt0B
    sta.b battleDamage
CapBattleDamageAt0B:
    sep #$20
    rtl
CapBattleDamageEnd:
.ENDS

; Check target in party range against the lead ID. Removal or a
; lone incapacitated lead outside mode 0D sets result 1,0.
.BANK 62 SLOT 0
.ORG $DD52
.SECTION "CheckLeaderLoss" FORCE
CheckLeaderLoss:
    ldx.b battleTarget
    cpx.w #$2280
    bcc CheckLeaderLossAt41
    cpx.w #$2501
    bcs CheckLeaderLossAt41
    ldy.w #$0000
    lda (battleTarget),y
    cmp.w wPartyMembers
    bne CheckLeaderLossAt41
    ldy.w #$0007
    lda (battleTarget),y
    bit.b #$80
    bne CheckLeaderLossAt35
    lda.w wBattleMode
    cmp.b #$0D
    beq CheckLeaderLossAt41
    lda.b battlePartySize
    cmp.b #$01
    bne CheckLeaderLossAt41
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$C0
    beq CheckLeaderLossAt41
CheckLeaderLossAt35:
    lda.b #$01
    sta.b battleOutcome
    lda.b #$00
    sta.b battleOutcomeSide
    lda.b #$FF
    bra CheckLeaderLossAt43
CheckLeaderLossAt41:
    lda.b #$00
CheckLeaderLossAt43:
    rtl
CheckLeaderLossEnd:
.ENDS

; With 23 bit 80, a removed party target also sets result 1,0.
.BANK 62 SLOT 0
.ORG $DD96
.SECTION "CheckPartyRemoval" FORCE
CheckPartyRemoval:
    ldx.b battleTarget
    cpx.w #$2280
    bcc CheckPartyRemovalAt27
    cpx.w #$2501
    bcs CheckPartyRemovalAt27
    lda.b battleWindowFlags
    bit.b #$80
    beq CheckPartyRemovalAt27
    ldy.w #$0007
    lda (battleTarget),y
    bit.b #$80
    beq CheckPartyRemovalAt27
    lda.b #$01
    sta.b battleOutcome
    lda.b #$00
    sta.b battleOutcomeSide
    lda.b #$FF
    bra CheckPartyRemovalAt29
CheckPartyRemovalAt27:
    lda.b #$00
CheckPartyRemovalAt29:
    rtl
CheckPartyRemovalEnd:
.ENDS

; For scenario 19 index a seven-word table using the position
; of the current mode in a parallel FF-terminated list.
.BANK 62 SLOT 0
.ORG $DDC0
.SECTION "ResolveScriptedBattle" FORCE
ResolveScriptedBattle:
    lda.w wBattleScenario
    cmp.b #$19
    beq ResolveScriptedBattleAt0B
    lda.b #$00
    bra ResolveScriptedBattleAt2A
ResolveScriptedBattleAt0B:
    ldx.w #$0000
ResolveScriptedBattleLoop0E:
    lda.l BattleEndModes,x
    cmp.b #$FF
    beq ResolveScriptedBattleAt2A
    cmp.w wBattleMode
    bne ResolveScriptedBattleAt27
    rep #$20
    txa
    asl a
    tax
    sep #$20
    jsr (ScriptedBattleEnds,x)
    bra ResolveScriptedBattleAt2A
ResolveScriptedBattleAt27:
    inx
    bra ResolveScriptedBattleLoop0E
ResolveScriptedBattleAt2A:
    rtl
ResolveScriptedBattleEnd:
.ENDS

; Removal of either enemy removes both. Publish 0,2.
.BANK 62 SLOT 0
.ORG $DE01
.SECTION "EndPairedEnemyBattle" FORCE
EndPairedEnemyBattle:
    lda.w $2007
    bit.b #$80
    bne EndPairedEnemyBattleAt0E
    lda.w $2087
    bit.b #$80
    beq EndPairedEnemyBattleAt20
EndPairedEnemyBattleAt0E:
    lda.b #$80
    sta.w $2007
    sta.w $2087
    lda.b #$00
    sta.b battleOutcome
    lda.b #$02
    sta.b battleOutcomeSide
    lda.b #$FF
EndPairedEnemyBattleAt20:
    rts
EndPairedEnemyBattleEnd:
.ENDS

; Check the second member for removal or the first for C0.
; Publish 2,0 if either condition is met.
.BANK 62 SLOT 0
.ORG $DE22
.SECTION "EndBattleOnAllyLoss" FORCE
EndBattleOnAllyLoss:
    lda.w $2307
    bit.b #$80
    bne EndBattleOnAllyLossAt0E
    lda.w $2285
    bit.b #$C0
    beq EndBattleOnAllyLossAt18
EndBattleOnAllyLossAt0E:
    lda.b #$02
    sta.b battleOutcome
    lda.b #$00
    sta.b battleOutcomeSide
    lda.b #$FF
EndBattleOnAllyLossAt18:
    rts
EndBattleOnAllyLossEnd:
.ENDS

; Check actor at 143E and the ordinary participants. Otherwise
; defeating the first enemy also removes the next two.
.BANK 62 SLOT 0
.ORG $DE3B
.SECTION "ResolveProtectedActor" FORCE
ResolveProtectedActor:
    ldx.w $143E
    lda.w $0007,x
    bit.b #$80
    bne ResolveProtectedActorAt0F
    jsr.w CheckProtectedParty
    beq ResolveProtectedActorAt19
ResolveProtectedActorAt0F:
    lda.b #$02
    sta.b battleOutcome
    lda.b #$00
    sta.b battleOutcomeSide
    bra ResolveProtectedActorAt30
ResolveProtectedActorAt19:
    lda.w $2007
    bit.b #$80
    beq ResolveProtectedActorAt32
    lda.b #$80
    sta.w $2087
    sta.w $2107
    lda.b #$00
    sta.b battleOutcome
    lda.b #$02
    sta.b battleOutcomeSide
ResolveProtectedActorAt30:
    lda.b #$FF
ResolveProtectedActorAt32:
    rts
ResolveProtectedActorEnd:
.ENDS

; Visit party size minus one. Return FF if none pass the 84 test.
.BANK 62 SLOT 0
.ORG $DE6E
.SECTION "CheckProtectedParty" FORCE
CheckProtectedParty:
    ldx.b battleActor
    phx
    ldx.w #$2280
    stx.b battleActor
    lda.b battlePartySize
    dec a
CheckProtectedPartyLoop0B:
    pha
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    beq CheckProtectedPartyAt2C
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne CheckProtectedPartyLoop0B
    plx
    stx.b battleActor
    lda.b #$FF
    bra CheckProtectedPartyAt32
CheckProtectedPartyAt2C:
    pla
    plx
    stx.b battleActor
    lda.b #$00
CheckProtectedPartyAt32:
    rts
CheckProtectedPartyEnd:
.ENDS

; Four modes use the first enemy removal bit for victory.
.BANK 62 SLOT 0
.ORG $DEA1
.SECTION "EndOnFirstEnemy" FORCE
EndOnFirstEnemy:
    lda.w $2007
    bit.b #$80
    beq EndOnFirstEnemyAt11
    lda.b #$00
    sta.b battleOutcome
    lda.b #$02
    sta.b battleOutcomeSide
    lda.b #$FF
EndOnFirstEnemyAt11:
    rts
EndOnFirstEnemyEnd:
.ENDS

; With encounter bit 40 require enemy origin and target index
; matching the first party placement.
.BANK 62 SLOT 0
.ORG $DEB3
.SECTION "TestBattleLeaderTarget" FORCE
TestBattleLeaderTarget:
    rep #$20
    lda.w $0903
    bit.w #$0040
    sep #$20
    beq TestBattleLeaderTargetAt27
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    beq TestBattleLeaderTargetAt27
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne TestBattleLeaderTargetAt27
    cmp.w wBattlePlacement
    bne TestBattleLeaderTargetAt27
    lda.b #$FF
    bra TestBattleLeaderTargetAt29
TestBattleLeaderTargetAt27:
    lda.b #$00
TestBattleLeaderTargetAt29:
    rtl
TestBattleLeaderTargetEnd:
.ENDS

; Evaluate action +08 special cases and five paired masks at DF42.
; Set result bit one on a match and return FF.
.BANK 62 SLOT 0
.ORG $DEDD
.SECTION "TestActionImmunity" FORCE
TestActionImmunity:
    ldy.w #$0008
    lda [battleData],y
    bit.b #$40
    beq TestActionImmunityAt12
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$80
    bne TestActionImmunityAt54
TestActionImmunityAt12:
    ldy.w #$0008
    lda [battleData],y
    bit.b #$01
    beq TestActionImmunityAt26
    ldy.w #$0004
    lda (battleTarget),y
    and.b #$07
    cmp.b #$04
    beq TestActionImmunityAt54
TestActionImmunityAt26:
    ldy.w #$0007
    lda [battleData],y
    sta.b battleWorkA
    ldy.w #$0004
    lda (battleTarget),y
    and.b #$F8
    sta.b battleWorkB
    ldx.w #$0000
TestActionImmunityLoop39:
    lda.l BattleImmunityMasks,x
    bit.b battleWorkA
    beq TestActionImmunityAt49
    lda.l BattleImmunityMasks+1,x
    bit.b battleWorkB
    bne TestActionImmunityAt54
TestActionImmunityAt49:
    inx
    inx
    cpx.w #$000A
    bne TestActionImmunityLoop39
    lda.b #$00
    bra TestActionImmunityAt64
TestActionImmunityAt54:
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    lda.b #$FF
TestActionImmunityAt64:
    rtl
TestActionImmunityEnd:
.ENDS

; Select 1B bit 10 or 20 by target side.
.BANK 62 SLOT 0
.ORG $DF4C
.SECTION "TestTargetSideLock" FORCE
TestTargetSideLock:
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne TestTargetSideLockAt0D
    lda.b #$10
    bra TestTargetSideLockAt0F
TestTargetSideLockAt0D:
    lda.b #$20
TestTargetSideLockAt0F:
    bit.b battleFlags
    rtl
TestTargetSideLockEnd:
.ENDS

; Alternate bank-one property bonus of one half.
.BANK 62 SLOT 0
.ORG $DF5E
.SECTION "RaiseEquipmentDamage" FORCE
RaiseEquipmentDamage:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$01
    bne RaiseEquipmentDamageAt1B
    jsl.l TestBattleEquipmentClass
    bne RaiseEquipmentDamageAt1B
    rep #$20
    lda.b battleDamage
    lsr a
    clc
    adc.b battleDamage
    sta.b battleDamage
    sep #$20
RaiseEquipmentDamageAt1B:
    rtl
RaiseEquipmentDamageEnd:
.ENDS

; Actor field seven halves damage outside low environment 3 or 4.
.BANK 62 SLOT 0
.ORG $DF7A
.SECTION "HalveOffFieldDamage" FORCE
HalveOffFieldDamage:
    lda.b battleEnvironment
    and.b #$07
    cmp.b #$03
    beq HalveOffFieldDamageAt1D
    cmp.b #$04
    beq HalveOffFieldDamageAt1D
    ldy.w #$0004
    lda (battleActor),y
    and.b #$07
    cmp.b #$07
    bne HalveOffFieldDamageAt1D
    rep #$20
    lsr.b battleDamage
    sep #$20
HalveOffFieldDamageAt1D:
    rtl
HalveOffFieldDamageEnd:
.ENDS

; Test the target against property 0100, zero E9 on a hit.
.BANK 62 SLOT 0
.ORG $DF98
.SECTION "NegateEquipmentDamage" FORCE
NegateEquipmentDamage:
    ldx.b battleActor
    phx
    lda.b #$00
    sta.w wBattleBonusMode
    ldx.w #$0100
    stx.w wBattleBonusMask
    ldx.b battleTarget
    stx.b battleActor
    jsl.l TestBattleEquipment
    bne NegateEquipmentDamageAt1D
    ldx.w #$0000
    stx.b battleDamage
NegateEquipmentDamageAt1D:
    plx
    stx.b battleActor
    rtl
NegateEquipmentDamageEnd:
.ENDS

; Use the low nibble of action +0C minus five to select one
; of six high property masks. Smaller categories return FF.
.BANK 62 SLOT 0
.ORG $DFB9
.SECTION "TestBattleEquipmentClass" FORCE
TestBattleEquipmentClass:
    lda.b #$00
    xba
    ldy.w #$000C
    lda [battleData],y
    and.b #$0F
    cmp.b #$05
    bcs TestBattleEquipmentClassAt12
    lda.b #$FF
    bra TestBattleEquipmentClassAt26
TestBattleEquipmentClassAt12:
    sec
    sbc.b #$05
    tax
    lda.l BattleClassMasks,x
    sta.w wBattleBonusClass
    lda.b #$01
    sta.w wBattleBonusMode
    jsl.l TestBattleEquipment
TestBattleEquipmentClassAt26:
    rtl
TestBattleEquipmentClassEnd:
.ENDS

; With property two return zero. Otherwise test target +07 bit 20.
.BANK 62 SLOT 0
.ORG $DFE6
.SECTION "TestTargetEvasion" FORCE
TestTargetEvasion:
    ldx.b battleActor
    phx
    lda.b #$00
    sta.w wBattleBonusMode
    ldx.w #$0002
    stx.w wBattleBonusMask
    ldx.b battleTarget
    stx.b battleActor
    jsl.l TestBattleEquipment
    bne TestTargetEvasionAt1F
    plx
    stx.b battleActor
    lda.b #$00
    bra TestTargetEvasionAt29
TestTargetEvasionAt1F:
    plx
    stx.b battleActor
    ldy.w #$0007
    lda (battleTarget),y
    bit.b #$20
TestTargetEvasionAt29:
    rtl
TestTargetEvasionEnd:
.ENDS

; Derive equipment flags. When +08 bit 20 is set, mark the result
; and its extra flag byte before returning FF.
.BANK 62 SLOT 0
.ORG $E010
.SECTION "CheckTargetProtection" FORCE
CheckTargetProtection:
    jsl.l ApplyTargetProtection
    ldy.w #$0008
    lda (battleTarget),y
    bit.b #$20
    beq CheckTargetProtectionAt26
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$80
    sta (battleResult),y
    lda.b #$FF
CheckTargetProtectionAt26:
    rtl
CheckTargetProtectionEnd:
.ENDS

; Check target availability. Test properties 4,8,10 in order
; and set only the first matching target flag. Preserve actor pointer.
.BANK 62 SLOT 0
.ORG $E037
.SECTION "ApplyTargetProtection" FORCE
ApplyTargetProtection:
    ldx.b battleActor
    phx
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$80
    bne ApplyTargetProtectionAt6B
    ldy.w #$0007
    lda (battleTarget),y
    bit.b #$84
    bne ApplyTargetProtectionAt6B
    ldx.b battleTarget
    stx.b battleActor
    lda.b #$00
    sta.w wBattleBonusMode
    ldx.w #$0004
    stx.w wBattleBonusMask
    jsl.l TestBattleEquipment
    bne ApplyTargetProtectionAt35
    ldy.w #$0008
    lda (battleTarget),y
    ora.b #$20
    sta (battleTarget),y
    bra ApplyTargetProtectionAt6B
ApplyTargetProtectionAt35:
    lda.b #$00
    sta.w wBattleBonusMode
    ldx.w #$0008
    stx.w wBattleBonusMask
    jsl.l TestBattleEquipment
    bne ApplyTargetProtectionAt51
    ldy.w #$0008
    lda (battleTarget),y
    ora.b #$02
    sta (battleTarget),y
    bra ApplyTargetProtectionAt6B
ApplyTargetProtectionAt51:
    lda.b #$00
    sta.w wBattleBonusMode
    ldx.w #$0010
    stx.w wBattleBonusMask
    jsl.l TestBattleEquipment
    bne ApplyTargetProtectionAt6B
    ldy.w #$0008
    lda (battleTarget),y
    ora.b #$01
    sta (battleTarget),y
ApplyTargetProtectionAt6B:
    plx
    stx.b battleActor
    rtl
ApplyTargetProtectionEnd:
.ENDS

; Double cost with equipment mask 0020.
.BANK 62 SLOT 0
.ORG $E0A6
.SECTION "DoubleBattlePointCost" FORCE
DoubleBattlePointCost:
    lda.b #$00
    sta.w wBattleBonusMode
    ldx.w #$0020
    stx.w wBattleBonusMask
    jsl.l TestBattleEquipment
    bne DoubleBattlePointCostAt13
    asl.b battlePointCost
DoubleBattlePointCostAt13:
    rtl
DoubleBattlePointCostEnd:
.ENDS

; Check property 0200 through the common scanner.
.BANK 62 SLOT 0
.ORG $E0BA
.SECTION "HasBasicDamageProperty" FORCE
HasBasicDamageProperty:
    lda.b #$00
    sta.w wBattleBonusMode
    ldx.w #$0200
    stx.w wBattleBonusMask
    jsl.l TestBattleEquipment
    rtl
HasBasicDamagePropertyEnd:
.ENDS

; For actor slots 47..4E search 32 four-byte records at FE:9D4E.
; Zero means a hit. Entry pushes B2, but the exit pops into AC.
.BANK 62 SLOT 0
.ORG $E0CA
.SECTION "TestBattleEquipment" FORCE
TestBattleEquipment:
    ldx.b battleNamePtr
    phx
    lda.b battleDataBank
    pha
    ldy.w #$0047
TestBattleEquipmentLoop09:
    lda (battleActor),y
    cmp.b #$FF
    bne TestBattleEquipmentAt1F
TestBattleEquipmentLoop0F:
    iny
    cpy.w #$004F
    bne TestBattleEquipmentLoop09
    pla
    sta.b $AC
    plx
    stx.b battleNamePtr
    lda.b #$FF
    bra TestBattleEquipmentAt6B
TestBattleEquipmentAt1F:
    phy
    sta.b battleWorkA
    ldx.w #BattleEquipmentProperties
    stx.b battleNamePtr
    lda.b #$FE
    sta.b $AC
    lda.b #$20
TestBattleEquipmentLoop2D:
    pha
    ldy.w #$0000
    lda [battleNamePtr],y
    cmp.b #$FF
    beq TestBattleEquipmentAt58
    cmp.b battleWorkA
    bne TestBattleEquipmentAt58
    lda.w wBattleBonusMode
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jsr (BattlePropertyChecks,x)
    beq TestBattleEquipmentAt58
    pla
    ply
    pla
    sta.b $AC
    plx
    stx.b battleNamePtr
    lda.b #$00
    bra TestBattleEquipmentAt6B
TestBattleEquipmentAt58:
    rep #$20
    lda.b battleNamePtr
    clc
    adc.w #$0004
    sta.b battleNamePtr
    sep #$20
    pla
    dec a
    bne TestBattleEquipmentLoop2D
    ply
    bra TestBattleEquipmentLoop0F
TestBattleEquipmentAt6B:
    rtl
TestBattleEquipmentEnd:
.ENDS

; Test property word at record +1 against 1484.
.BANK 62 SLOT 0
.ORG $E13A
.SECTION "TestBattleEquipmentWord" FORCE
TestBattleEquipmentWord:
    rep #$20
    ldy.w #$0001
    lda [battleNamePtr],y
    bit.w wBattleBonusMask
    sep #$20
    rts
TestBattleEquipmentWordEnd:
.ENDS

; Test class byte at +3 against 1486.
.BANK 62 SLOT 0
.ORG $E147
.SECTION "TestBattleEquipmentByte" FORCE
TestBattleEquipmentByte:
    ldy.w #$0003
    lda [battleNamePtr],y
    bit.w wBattleBonusClass
    rts
TestBattleEquipmentByteEnd:
.ENDS
