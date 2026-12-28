; Level at actor +29. Column seven in the stride-sixteen table.
.BANK 62 SLOT 0
.ORG $E150
.SECTION "SetBattleUnarmedLevel" FORCE
SetBattleUnarmedLevel:
    ldy.w #$0029
    lda (battleActor),y
    sta.b battleProficiency
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b battleWorkWord
    sep #$20
    lda.b #$07
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    tax
    sep #$20
    lda.l $FE2E40,x
    sta.b battleMultiplier
    rtl
SetBattleUnarmedLevelEnd:
.ENDS

; Select command weapon at +0A plus F8. D7:E4D4 supplies
; level index and the multiplier column as two nibbles.
.BANK 62 SLOT 0
.ORG $E178
.SECTION "SetBattleWeaponLevel" FORCE
SetBattleWeaponLevel:
    lda.b #$00
    xba
    lda.b $F8
    clc
    adc.b #$0A
    tay
    lda (battleCommand),y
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
    lda.l $D7E4D4,x
    pha
    rep #$20
    and.w #$000F
    clc
    adc.w #$0025
    tay
    sep #$20
    lda (battleActor),y
    sta.b battleProficiency
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b battleWorkWord
    sep #$20
    pla
    and.b #$F0
    rep #$20
    and.w #$00FF
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.b battleWorkWord
    tax
    sep #$20
    lda.l $FE2E40,x
    sta.b battleMultiplier
    rtl
SetBattleWeaponLevelEnd:
.ENDS

; For the first two slots select level indices nine and ten.
; Otherwise find the leading school bit and use its level.
; Emit the corresponding high-bit school ID into the packet.
.BANK 62 SLOT 0
.ORG $E1D5
.SECTION "SetBattleSchoolLevel" FORCE
SetBattleSchoolLevel:
    lda.b $F8
    cmp.b #$00
    bne SetBattleSchoolLevelAt0A
    lda.b #$09
    bra SetBattleSchoolLevelAt22
SetBattleSchoolLevelAt0A:
    cmp.b #$01
    bne SetBattleSchoolLevelAt12
    lda.b #$0A
    bra SetBattleSchoolLevelAt22
SetBattleSchoolLevelAt12:
    ldy.w #$0058
    lda (battleActor),y
    sta.b battleWorkA
    lda.b #$05
SetBattleSchoolLevelLoop1B:
    asl.b battleWorkA
    bcs SetBattleSchoolLevelAt22
    inc a
    bra SetBattleSchoolLevelLoop1B
SetBattleSchoolLevelAt22:
    sta.b battleWorkA
    pha
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0025
    tay
    sep #$20
    pla
    clc
    adc.b #$03
    pha
    lda (battleActor),y
    sta.b battleProficiency
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b battleWorkWord
    sep #$20
    pla
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    tax
    sep #$20
    lda.l $FE2E40,x
    sta.b battleMultiplier
    lda.b #$00
    xba
    lda.b $F8
    tax
    lda.b battleWorkA
    sec
    sbc.b #$05
    clc
    adc.b #$80
    sta.w wBattlePacketEquipment,x
    rtl
SetBattleSchoolLevelEnd:
.ENDS

; Look up a six-byte rule by command +08. First user takes
; the fixed level index. Later users choose the highest of four.
.BANK 62 SLOT 0
.ORG $E240
.SECTION "SetCombinedBattleLevel" FORCE
SetCombinedBattleLevel:
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    ldx.w #$E4F4
    stx.b battleData
    lda.b #$D7
    sta.b battleDataBank
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleWorkA
    ldy.w #$0000
SetCombinedBattleLevelLoop19:
    lda [battleData],y
    cmp.b battleWorkA
    beq SetCombinedBattleLevelAt2D
    rep #$20
    lda.b battleData
    clc
    adc.w #$0006
    sta.b battleData
    sep #$20
    bra SetCombinedBattleLevelLoop19
SetCombinedBattleLevelAt2D:
    lda.b $F8
    cmp.b #$00
    bne SetCombinedBattleLevelAt3A
    ldy.w #$0001
    lda [battleData],y
    bra SetCombinedBattleLevelAt6B
SetCombinedBattleLevelAt3A:
    stz.b battleWorkA
    ldy.w #$0002
SetCombinedBattleLevelLoop3F:
    phy
    lda [battleData],y
    cmp.b #$FF
    beq SetCombinedBattleLevelAt62
    sta.b battleWorkC
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0025
    tay
    sep #$20
    lda (battleActor),y
    cmp.b battleWorkA
    beq SetCombinedBattleLevelAt62
    bcc SetCombinedBattleLevelAt62
    sta.b battleWorkA
    lda.b battleWorkC
    sta.b battleWorkB
SetCombinedBattleLevelAt62:
    ply
    iny
    cpy.w #$0006
    bne SetCombinedBattleLevelLoop3F
    lda.b battleWorkB
SetCombinedBattleLevelAt6B:
    sta.b battleWorkA
    pha
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0025
    tay
    sep #$20
    pla
    clc
    adc.b #$03
    pha
    lda (battleActor),y
    sta.b battleProficiency
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b battleWorkWord
    sep #$20
    pla
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    tax
    sep #$20
    lda.l $FE2E40,x
    sta.b battleMultiplier
    lda.b #$00
    xba
    lda.b $F8
    tax
    lda.b battleWorkA
    sec
    sbc.b #$05
    clc
    adc.b #$80
    sta.w wBattlePacketEquipment,x
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    rtl
SetCombinedBattleLevelEnd:
.ENDS

; Iterate known bits, retaining only strict increases.
; Save the best level, multiplier and packet school ID.
.BANK 62 SLOT 0
.ORG $E2FA
.SECTION "SetStrongestBattleSchool" FORCE
SetStrongestBattleSchool:
    ldy.w #$0058
    lda (battleActor),y
    sta.b battleWorkA
    ldy.w #$002A
    stz.b battleProficiency
    stz.b battleMultiplier
SetStrongestBattleSchoolLoop0E:
    phy
    asl.b battleWorkA
    bcc SetStrongestBattleSchoolAt4C
    lda (battleActor),y
    cmp.b battleProficiency
    beq SetStrongestBattleSchoolAt4C
    bcc SetStrongestBattleSchoolAt4C
    sta.b battleProficiency
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b battleWorkWord
    tya
    sec
    sbc.w #$002A
    sta.b battleTerm
    clc
    adc.w #$0008
    adc.b battleWorkWord
    tax
    sep #$20
    lda.l $FE2E40,x
    sta.b battleMultiplier
    lda.b #$00
    xba
    lda.b $F8
    tax
    lda.b battleTerm
    clc
    adc.b #$80
    sta.w wBattlePacketEquipment,x
SetStrongestBattleSchoolAt4C:
    ply
    iny
    cpy.w #$0030
    bne SetStrongestBattleSchoolLoop0E
    rtl
SetStrongestBattleSchoolEnd:
.ENDS

; Clear the full 0F00..0FFF packet, leaving A0 at 0F01.
.BANK 62 SLOT 0
.ORG $E34E
.SECTION "ClearBattlePacket" FORCE
ClearBattlePacket:
    rep #$20
    lda.w #$0000
    tax
    ldy.w #$0010
ClearBattlePacketLoop09:
    sta.w wBattleMessage,x
    sta.w $0F20,x
    sta.w $0F40,x
    sta.w $0F60,x
    sta.w $0F80,x
    sta.w $0FA0,x
    sta.w $0FC0,x
    sta.w $0FE0,x
    inx
    inx
    dey
    bne ClearBattlePacketLoop09
    sep #$20
    ldx.w #$0F01
    stx.b battleResult
    rtl
ClearBattlePacketEnd:
.ENDS

; Special-case command 02 effect 3D with weapon 4C. Resolve FE
; through side-specific D7 lists of action IDs and threshold pairs.
.BANK 62 SLOT 0
.ORG $E37C
.SECTION "ChooseBattleAnimation" FORCE
ChooseBattleAnimation:
    lda.b battleProficiency
    pha
    lda.w wBattleMessage
    cmp.b #$02
    bne ChooseBattleAnimationAt21
    lda.w wBattleAnimation
    cmp.b #$3D
    bne ChooseBattleAnimationAt21
    ldy.w #$000A
    lda (battleCommand),y
    cmp.b #$4C
    bne ChooseBattleAnimationAt21
    lda.b #$57
    sta.w wBattleAnimation
    bra ChooseBattleAnimationAt95
ChooseBattleAnimationAt21:
    lda.w wBattleAnimation
    cmp.b #$FE
    bne ChooseBattleAnimationAt95
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne ChooseBattleAnimationAt38
    ldx.w #$E426
    lda.b #$D7
    bra ChooseBattleAnimationAt3D
ChooseBattleAnimationAt38:
    ldx.w #$E49D
    lda.b #$D7
ChooseBattleAnimationAt3D:
    stx.b battleNamePtr
    sta.b $AC
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleWorkA
    cmp.b #$08
    bne ChooseBattleAnimationAt53
    ldy.w #$000A
    lda (battleCommand),y
    sta.b battleProficiency
ChooseBattleAnimationAt53:
    ldy.w #$0000
    lda [battleNamePtr],y
    cmp.b #$FF
    beq ChooseBattleAnimationAt95
    cmp.b battleWorkA
    beq ChooseBattleAnimationAt76
    ldy.w #$0001
    lda [battleNamePtr],y
    rep #$20
    and.w #$00FF
    asl a
    inc a
    inc a
    clc
    adc.b battleNamePtr
    sta.b battleNamePtr
    sep #$20
    bra ChooseBattleAnimationAt53
ChooseBattleAnimationAt76:
    ldx.b battleNamePtr
    inx
    inx
    stx.b battleNamePtr
ChooseBattleAnimationLoop7C:
    ldy.w #$0000
    lda [battleNamePtr],y
    cmp.b battleProficiency
    bcs ChooseBattleAnimationAt8D
    ldx.b battleNamePtr
    inx
    inx
    stx.b battleNamePtr
    bra ChooseBattleAnimationLoop7C
ChooseBattleAnimationAt8D:
    ldy.w #$0001
    lda [battleNamePtr],y
    sta.w wBattleAnimation
ChooseBattleAnimationAt95:
    pla
    sta.b battleProficiency
    rtl
ChooseBattleAnimationEnd:
.ENDS

; Copy five command IDs to 0F0C and E4. Action bit 80 at +0D
; also removes each nonempty item from the actor.
.BANK 62 SLOT 0
.ORG $E415
.SECTION "LoadBattleWeapons" FORCE
LoadBattleWeapons:
    ldx.w #$0000
    ldy.w #$000A
LoadBattleWeaponsLoop06:
    phx
    phy
    lda (battleCommand),y
    sta.w wBattlePacketEquipment,x
    sta.b battleWeapon,x
    cmp.b #$FF
    beq LoadBattleWeaponsAt1F
    ldy.w #$000D
    lda [battleData],y
    bit.b #$80
    beq LoadBattleWeaponsAt1F
    jsr.w RemoveUsedBattleWeapon
LoadBattleWeaponsAt1F:
    ply
    plx
    inx
    iny
    cpy.w #$000F
    bne LoadBattleWeaponsLoop06
    rtl
LoadBattleWeaponsEnd:
.ENDS

; Party uses remembered slot at 140E, enemies search from +47.
; Store FF and set 1C bit two.
.BANK 62 SLOT 0
.ORG $E43E
.SECTION "RemoveUsedBattleWeapon" FORCE
RemoveUsedBattleWeapon:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne RemoveUsedBattleWeaponAt25
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.w wBattleInputHistory,x
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0047
    tay
    sep #$20
    lda.b #$FF
    bra RemoveUsedBattleWeaponAt33
RemoveUsedBattleWeaponAt25:
    ldy.w #$0047
RemoveUsedBattleWeaponLoop28:
    lda (battleActor),y
    cmp.b battleWeapon
    beq RemoveUsedBattleWeaponAt31
    iny
    bra RemoveUsedBattleWeaponLoop28
RemoveUsedBattleWeaponAt31:
    lda.b #$FF
RemoveUsedBattleWeaponAt33:
    sta (battleActor),y
    lda.b battleEffectFlags
    ora.b #$02
    sta.b battleEffectFlags
    rts
RemoveUsedBattleWeaponEnd:
.ENDS

; Resolve side in byte five from action +05 mask 06 and origin bit.
.BANK 62 SLOT 0
.ORG $E47A
.SECTION "SelectBattleActionSide" FORCE
SelectBattleActionSide:
    ldy.w #$0005
    lda [battleData],y
    and.b #$06
    cmp.b #$02
    bne SelectBattleActionSideAt16
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne SelectBattleActionSideAt1F
    bra SelectBattleActionSideAt23
SelectBattleActionSideAt16:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne SelectBattleActionSideAt23
SelectBattleActionSideAt1F:
    lda.b #$00
    bra SelectBattleActionSideAt25
SelectBattleActionSideAt23:
    lda.b #$80
SelectBattleActionSideAt25:
    ldy.w #$0005
    sta (battleCommand),y
    rtl
SelectBattleActionSideEnd:
.ENDS

; Count actor +09 bit 20 in the active party. Compare with 2E.
.BANK 62 SLOT 0
.ORG $E4A5
.SECTION "CompareHiddenParty" FORCE
CompareHiddenParty:
    ldx.b battleActor
    phx
    ldx.w #$2280
    stx.b battleActor
    stz.b battleHiddenCount
    lda.b battlePartySize
CompareHiddenPartyLoop0C:
    pha
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$20
    beq CompareHiddenPartyAt18
    inc.b battleHiddenCount
CompareHiddenPartyAt18:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne CompareHiddenPartyLoop0C
    plx
    stx.b battleActor
    lda.b battleHiddenCount
    cmp.b battlePartyEligible
    rtl
CompareHiddenPartyEnd:
.ENDS

; Exclude target 0C, test counts and compare the actor and target.
.BANK 62 SLOT 0
.ORG $E4D5
.SECTION "CheckBattleSelfTarget" FORCE
CheckBattleSelfTarget:
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$0C
    beq CheckBattleSelfTargetAt4A
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne CheckBattleSelfTargetAt2E
    lda.b battlePartyStanding
    cmp.b #$01
    beq CheckBattleSelfTargetAt44
    sec
    sbc.b battleHiddenCount
    sta.b battleWorkA
    lda.b battlePartySize
    sec
    sbc.b battleWorkA
    clc
    adc.b battleHiddenCount
    inc a
    cmp.b battlePartyEligible
    bcs CheckBattleSelfTargetAt44
    lda.b battlePartyEligible
    bra CheckBattleSelfTargetAt30
CheckBattleSelfTargetAt2E:
    lda.b battleEnemiesStanding
CheckBattleSelfTargetAt30:
    cmp.b #$01
    beq CheckBattleSelfTargetAt4A
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battleWorkA
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b battleWorkA
    beq CheckBattleSelfTargetAt48
CheckBattleSelfTargetAt44:
    lda.b #$00
    bra CheckBattleSelfTargetAt4A
CheckBattleSelfTargetAt48:
    lda.b #$FF
CheckBattleSelfTargetAt4A:
    rtl
CheckBattleSelfTargetEnd:
.ENDS

; Select the side flag from command byte zero.
.BANK 62 SLOT 0
.ORG $E520
.SECTION "TestBattleOriginLock" FORCE
TestBattleOriginLock:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne TestBattleOriginLockAt0D
    lda.b #$10
    bra TestBattleOriginLockAt0F
TestBattleOriginLockAt0D:
    lda.b #$20
TestBattleOriginLockAt0F:
    bit.b battleFlags
    rtl
TestBattleOriginLockEnd:
.ENDS

; Return FF for condition mask 38 or current HP strictly below
; one quarter of maximum after truncation. Zero otherwise.
.BANK 62 SLOT 0
.ORG $E532
.SECTION "TestBattleCritical" FORCE
TestBattleCritical:
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$38
    bne TestBattleCriticalAt23
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    lsr a
    lsr a
    sta.b battleWorkWord
    ldy.w #$0014
    lda (battleActor),y
    cmp.b battleWorkWord
    sep #$20
    bcc TestBattleCriticalAt23
    lda.b #$00
    bra TestBattleCriticalAt25
TestBattleCriticalAt23:
    lda.b #$FF
TestBattleCriticalAt25:
    rtl
TestBattleCriticalEnd:
.ENDS
