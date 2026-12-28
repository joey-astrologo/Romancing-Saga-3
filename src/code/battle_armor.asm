; X selects a nine-byte record. Add base to +59 and its four
; masked or adjusted contributions to +5B..5E with saturation.
.BANK 62 SLOT 0
.ORG $CA50
.SECTION "AddBattlePhysicalDefense" FORCE
AddBattlePhysicalDefense:
    phx
    lda.l romArmor,x
    sta.b battleWorkA
    ldy.w #$0059
    lda (battleActor),y
    clc
    adc.b battleWorkA
    sta (battleActor),y
    lda.l romArmor+$1,x
    and.b #$07
    sta.b battleWorkB
    lda.l romArmor+$1,x
    and.b #$F0
    sta.b battleWorkC
    ldy.w #$005B
AddBattlePhysicalDefenseLoop24:
    lda.b battleWorkA
    sta.b battleWorkWord
    stz.b $8B
    asl.b battleWorkC
    bcc AddBattlePhysicalDefenseAt31
    jsr.w ScaleBattleDefense
AddBattlePhysicalDefenseAt31:
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    cmp.w #$00FF
    sep #$20
    beq AddBattlePhysicalDefenseAt46
    bcc AddBattlePhysicalDefenseAt46
    lda.b #$FF
AddBattlePhysicalDefenseAt46:
    sta (battleActor),y
    iny
    cpy.w #$005F
    bne AddBattlePhysicalDefenseLoop24
    plx
    rtl
AddBattlePhysicalDefenseEnd:
.ENDS

; Add the second pair of armor fields to +5A and +5F..62.
.BANK 62 SLOT 0
.ORG $CAA0
.SECTION "AddBattleMagicDefense" FORCE
AddBattleMagicDefense:
    phx
    lda.l romArmor+$2,x
    sta.b battleWorkA
    ldy.w #$005A
    lda (battleActor),y
    clc
    adc.b battleWorkA
    sta (battleActor),y
    lda.l romArmor+$3,x
    and.b #$07
    sta.b battleWorkB
    lda.l romArmor+$3,x
    and.b #$F0
    sta.b battleWorkC
    ldy.w #$005F
AddBattleMagicDefenseLoop24:
    lda.b battleWorkA
    sta.b battleWorkWord
    stz.b $8B
    asl.b battleWorkC
    bcc AddBattleMagicDefenseAt31
    jsr.w ScaleBattleDefense
AddBattleMagicDefenseAt31:
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    cmp.w #$00FF
    sep #$20
    beq AddBattleMagicDefenseAt46
    bcc AddBattleMagicDefenseAt46
    lda.b #$FF
AddBattleMagicDefenseAt46:
    sta (battleActor),y
    iny
    cpy.w #$0063
    bne AddBattleMagicDefenseLoop24
    plx
    rtl
AddBattleMagicDefenseEnd:
.ENDS

; Masked channels use the low three bits for a scaling rule.
.BANK 62 SLOT 0
.ORG $CAF0
.SECTION "ScaleBattleDefense" FORCE
ScaleBattleDefense:
    lda.b battleWorkB
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jmp (BattleDefenseScales,x)
ScaleBattleDefenseEnd:
.ENDS

; Selectors zero and six return without modification.
.BANK 62 SLOT 0
.ORG $CAFE
.SECTION "KeepBattleDefense" FORCE
KeepBattleDefense:
    rts
KeepBattleDefenseEnd:
.ENDS

; Replace with zero.
.BANK 62 SLOT 0
.ORG $CB0F
.SECTION "ZeroBattleDefense" FORCE
ZeroBattleDefense:
    stz.b battleWorkWord
    rts
ZeroBattleDefenseEnd:
.ENDS

; Discard the low bit.
.BANK 62 SLOT 0
.ORG $CB12
.SECTION "HalveBattleDefense" FORCE
HalveBattleDefense:
    lsr.b battleWorkWord
    rts
HalveBattleDefenseEnd:
.ENDS

; Add half, rounding the increment down.
.BANK 62 SLOT 0
.ORG $CB15
.SECTION "IncreaseBattleDefense" FORCE
IncreaseBattleDefense:
    rep #$20
    lda.b battleWorkWord
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    rts
IncreaseBattleDefenseEnd:
.ENDS

; Keep a word until accumulation checks saturation.
.BANK 62 SLOT 0
.ORG $CB22
.SECTION "DoubleBattleDefense" FORCE
DoubleBattleDefense:
    rep #$20
    asl.b battleWorkWord
    sep #$20
    rts
DoubleBattleDefenseEnd:
.ENDS

; Add the original to twice the value.
.BANK 62 SLOT 0
.ORG $CB29
.SECTION "TripleBattleDefense" FORCE
TripleBattleDefense:
    rep #$20
    lda.b battleWorkWord
    asl a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    rts
TripleBattleDefenseEnd:
.ENDS

; Replace with 128.
.BANK 62 SLOT 0
.ORG $CB36
.SECTION "FixedBattleDefense" FORCE
FixedBattleDefense:
    lda.b #$80
    sta.b battleWorkWord
    rts
FixedBattleDefenseEnd:
.ENDS

; MSB-first flags cover +1E..24. Add one or two according to bit zero.
.BANK 62 SLOT 0
.ORG $CB3B
.SECTION "AddArmorStatBonus" FORCE
AddArmorStatBonus:
    lda.l romArmor+$7,x
    bit.b #$FE
    beq AddArmorStatBonusAt2E
    pha
    and.b #$FE
    sta.b battleWorkB
    pla
    bit.b #$01
    beq AddArmorStatBonusAt16
    lda.b #$02
    bra AddArmorStatBonusAt18
AddArmorStatBonusAt16:
    lda.b #$01
AddArmorStatBonusAt18:
    sta.b battleWorkC
    ldy.w #$001E
AddArmorStatBonusLoop1D:
    asl.b battleWorkB
    bcc AddArmorStatBonusAt28
    lda (battleActor),y
    clc
    adc.b battleWorkC
    sta (battleActor),y
AddArmorStatBonusAt28:
    iny
    cpy.w #$0025
    bne AddArmorStatBonusLoop1D
AddArmorStatBonusAt2E:
    rtl
AddArmorStatBonusEnd:
.ENDS

; Search four equipment slots for groups 60,70 or 78.
; Copy the last two record bytes and an optional seven-bit parameter.
.BANK 62 SLOT 0
.ORG $CB6A
.SECTION "FindBattleGuard" FORCE
FindBattleGuard:
    ldy.w #$0047
FindBattleGuardLoop03:
    lda (battleActor),y
    cmp.b #$FF
    beq FindBattleGuardAt25
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$F8
    cmp.b #$60
    beq FindBattleGuardAt2C
    cmp.b #$70
    beq FindBattleGuardAt2C
    cmp.b #$78
    beq FindBattleGuardAt2C
FindBattleGuardAt25:
    iny
    cpy.w #$004B
    bne FindBattleGuardLoop03
FindBattleGuardLoop2B:
    rtl
FindBattleGuardAt2C:
    ldy.w #$0064
    lda.l $FE0002,x
    sta (battleActor),y
    ldy.w #$0065
    lda.l $FE0003,x
    sta (battleActor),y
    ldy.w #$0064
    lda (battleActor),y
    bit.b #$80
    beq FindBattleGuardLoop2B
    ldy.w #$0066
    lda.l $FE0001,x
    and.b #$7F
    sta (battleActor),y
    bra FindBattleGuardLoop2B
FindBattleGuardEnd:
.ENDS

; Zero actor +59..66 before accumulating equipment.
.BANK 62 SLOT 0
.ORG $CBBE
.SECTION "ClearBattleDefenses" FORCE
ClearBattleDefenses:
    lda.b #$00
    ldy.w #$0059
ClearBattleDefensesLoop05:
    sta (battleActor),y
    iny
    cpy.w #$0067
    bne ClearBattleDefensesLoop05
    rtl
ClearBattleDefensesEnd:
.ENDS

; Map up to four weapon classes to bits via FE:392B.
.BANK 62 SLOT 0
.ORG $CBCC
.SECTION "ComputeBattleWeaponMask" FORCE
ComputeBattleWeaponMask:
    ldy.w #$0057
    lda.b #$00
    sta (battleActor),y
    ldy.w #$0047
ComputeBattleWeaponMaskLoop0A:
    phy
    lda (battleActor),y
    cmp.b #$FF
    beq ComputeBattleWeaponMaskAt37
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.b #$00
    xba
    lda.l $FE0000,x
    and.b #$F8
    lsr a
    lsr a
    lsr a
    tax
    lda.l $FE392B,x
    sta.b battleWorkB
    ldy.w #$0057
    lda (battleActor),y
    ora.b battleWorkB
    sta (battleActor),y
ComputeBattleWeaponMaskAt37:
    ply
    iny
    cpy.w #$004B
    bne ComputeBattleWeaponMaskLoop0A
    rtl
ComputeBattleWeaponMaskEnd:
.ENDS

; Six nonzero school levels set successive high bits of actor +58.
.BANK 62 SLOT 0
.ORG $CC0B
.SECTION "ComputeBattleSchoolMask" FORCE
ComputeBattleSchoolMask:
    ldy.w #$0058
    lda.b #$00
    sta (battleActor),y
    lda.b #$80
    sta.b battleWorkA
    ldy.w #$002A
ComputeBattleSchoolMaskLoop0E:
    phy
    lda (battleActor),y
    beq ComputeBattleSchoolMaskAt1C
    ldy.w #$0058
    lda (battleActor),y
    ora.b battleWorkA
    sta (battleActor),y
ComputeBattleSchoolMaskAt1C:
    lsr.b battleWorkA
    ply
    iny
    cpy.w #$0030
    bne ComputeBattleSchoolMaskLoop0E
    rtl
ComputeBattleSchoolMaskEnd:
.ENDS

; Clear transient fields. The mask at +07 reads back the just-cleared
; byte. Restore HP from maximum, clear +34 and set +4F to C0.
.BANK 62 SLOT 0
.ORG $CC31
.SECTION "ResetBattleActor" FORCE
ResetBattleActor:
    lda.b #$00
    ldy.w #$0004
    sta (battleActor),y
    ldy.w #$0005
    sta (battleActor),y
    ldy.w #$0006
    sta (battleActor),y
    ldy.w #$0008
    sta (battleActor),y
    ldy.w #$0009
    sta (battleActor),y
    ldy.w #$0007
    sta (battleActor),y
    ldy.w #$0007
    lda (battleActor),y
    and.b #$80
    sta (battleActor),y
    lda.b #$00
    ldy.w #$000E
    sta (battleActor),y
    ldy.w #$000F
    sta (battleActor),y
    ldy.w #$0010
    sta (battleActor),y
    ldy.w #$0011
    sta (battleActor),y
    ldy.w #$0012
    sta (battleActor),y
    ldy.w #$0013
    sta (battleActor),y
    ldy.w #$000C
    sta (battleActor),y
    ldy.w #$000D
    sta (battleActor),y
    ldy.w #$0033
    sta (battleActor),y
    ldy.w #$004F
    lda.b #$C0
    sta (battleActor),y
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    ldy.w #$0014
    sta (battleActor),y
    ldy.w #$0034
    lda.w #$0000
    sta (battleActor),y
    sep #$20
    rtl
ResetBattleActorEnd:
.ENDS

; Save the indexed stats, equipment and defenses starting at +67.
; Stop on the first FF in FE:CD0A.
.BANK 62 SLOT 0
.ORG $CCE3
.SECTION "SnapshotBattleValues" FORCE
SnapshotBattleValues:
    ldx.b battleCommand
    phx
    ldx.w #$0067
    stx.b battleCommand
    lda.b #$00
    xba
    ldx.w #$0000
SnapshotBattleValuesLoop0E:
    lda.l BattleSavedFields,x
    cmp.b #$FF
    beq SnapshotBattleValuesAt23
    tay
    lda (battleActor),y
    ldy.b battleCommand
    sta (battleActor),y
    iny
    sty.b battleCommand
    inx
    bra SnapshotBattleValuesLoop0E
SnapshotBattleValuesAt23:
    plx
    stx.b battleCommand
    rtl
SnapshotBattleValuesEnd:
.ENDS
