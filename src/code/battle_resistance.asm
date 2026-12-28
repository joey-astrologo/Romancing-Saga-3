; Choose the lowest defense among selected channels 5B..62.
; Add the physical or magical modifier and cap the result at 128.
.BANK 2 SLOT 0
.ORG $B3ED
.SECTION "ResolveBattleDefense" FORCE
ResolveBattleDefense:
    lda.b battleOrderFlags
    bit.b #$40
    bne ResolveBattleDefenseAt64
    jsr.w MatchFormAttribute
    bne ResolveBattleDefenseAt58
    jsr.w TestDefenseBypass
    beq ResolveBattleDefenseAt5C
    jsr.w MarkScenarioDefense
    ldy.w #$0004
    lda [battleData],y
    beq ResolveBattleDefenseAt64
    sta.b battleWorkA
    lda.b #$FF
    sta.b battleWorkWord
    stz.b $8B
    ldy.w #$005B
ResolveBattleDefenseLoop25:
    asl.b battleWorkA
    bcc ResolveBattleDefenseAt32
    lda (battleTarget),y
    cmp.b battleWorkWord
    bcs ResolveBattleDefenseAt32
    sta.b battleWorkWord
    tyx
ResolveBattleDefenseAt32:
    iny
    cpy.w #$0063
    bne ResolveBattleDefenseLoop25
    cpx.w #$005F
    bcs ResolveBattleDefenseAt42
    ldy.w #$0013
    bra ResolveBattleDefenseAt45
ResolveBattleDefenseAt42:
    ldy.w #$0012
ResolveBattleDefenseAt45:
    lda (battleTarget),y
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    cmp.w #$0080
    sep #$20
    beq ResolveBattleDefenseAt66
    bcc ResolveBattleDefenseAt66
ResolveBattleDefenseAt58:
    lda.b #$80
    bra ResolveBattleDefenseAt66
ResolveBattleDefenseAt5C:
    lda.w wBattlePacketEffect
    ora.b #$80
    sta.w wBattlePacketEffect
ResolveBattleDefenseAt64:
    lda.b #$00
ResolveBattleDefenseAt66:
    sta.b battleDefense
    rts
ResolveBattleDefenseEnd:
.ENDS

; Compare the low form pair with action attribute bits 08 and 04.
.BANK 2 SLOT 0
.ORG $B456
.SECTION "MatchFormAttribute" FORCE
MatchFormAttribute:
    ldy.w #$0008
    lda (battleTarget),y
    bit.b #$3F
    bne MatchFormAttributeAt0D
    jsl.l ApplyTargetProtection
MatchFormAttributeAt0D:
    ldy.w #$0008
    lda (battleTarget),y
    bit.b #$02
    beq MatchFormAttributeAt1F
    ldy.w #$0004
    lda [battleData],y
    bit.b #$08
    bra MatchFormAttributeAt2A
MatchFormAttributeAt1F:
    bit.b #$01
    beq MatchFormAttributeAt2A
    ldy.w #$0004
    lda [battleData],y
    bit.b #$04
MatchFormAttributeAt2A:
    rts
MatchFormAttributeEnd:
.ENDS

; Use the combination flag or either individual rule to skip defense.
.BANK 2 SLOT 0
.ORG $B481
.SECTION "TestDefenseBypass" FORCE
TestDefenseBypass:
    jsr.w IsSideCommand
    bne TestDefenseBypassAt0D
    lda.b battleOrderFlags
    bit.b #$01
    bne TestDefenseBypassAt17
    bra TestDefenseBypassAt1B
TestDefenseBypassAt0D:
    jsr.w TestArmorBypass
    beq TestDefenseBypassAt17
    jsr.w TestClassBypass
    bne TestDefenseBypassAt1B
TestDefenseBypassAt17:
    lda.b #$00
    bra TestDefenseBypassAt1D
TestDefenseBypassAt1B:
    lda.b #$FF
TestDefenseBypassAt1D:
    rts
TestDefenseBypassEnd:
.ENDS

; Check action byte seven bit 40 against actor byte four bit 80.
.BANK 2 SLOT 0
.ORG $B49F
.SECTION "TestArmorBypass" FORCE
TestArmorBypass:
    ldy.w #$0007
    lda [battleData],y
    sta.b battleWorkA
    ldy.w #$0004
    lda (battleTarget),y
    sta.b battleWorkB
    lda.b battleWorkA
    bit.b #$40
    beq TestArmorBypassAt1E
    lda.b battleWorkB
    bit.b #$80
    beq TestArmorBypassAt1E
    lda.b #$00
    bra TestArmorBypassAt20
TestArmorBypassAt1E:
    lda.b #$FF
TestArmorBypassAt20:
    rts
TestArmorBypassEnd:
.ENDS

; Compare the FE:2D00 class selector against the target high and low bits.
.BANK 2 SLOT 0
.ORG $B4C0
.SECTION "TestClassBypass" FORCE
TestClassBypass:
    jsr.w IndexBattleSixByteEntry
    bne TestClassBypassAt33
    lda.l $FE2D00,x
    cmp.b #$FF
    beq TestClassBypassAt31
    sta.b battleWorkA
    ldy.w #$0003
    lda (battleTarget),y
    and.b #$E0
    bit.b battleWorkA
    bne TestClassBypassAt2D
    lda.b battleWorkA
    and.b #$1F
    beq TestClassBypassAt31
    sta.b battleWorkA
    ldy.w #$0003
    lda (battleTarget),y
    and.b #$1F
    cmp.b battleWorkA
    bne TestClassBypassAt31
TestClassBypassAt2D:
    lda.b #$00
    bra TestClassBypassAt33
TestClassBypassAt31:
    lda.b #$FF
TestClassBypassAt33:
    rts
TestClassBypassEnd:
.ENDS

; In mode 0A mark the packet effect when the target is 81.
.BANK 2 SLOT 0
.ORG $B4F4
.SECTION "MarkScenarioDefense" FORCE
MarkScenarioDefense:
    lda.w wBattleMode
    cmp.b #$0A
    bne MarkScenarioDefenseAt18
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$81
    bne MarkScenarioDefenseAt18
    lda.w wBattlePacketEffect
    ora.b #$80
    sta.w wBattlePacketEffect
MarkScenarioDefenseAt18:
    rts
MarkScenarioDefenseEnd:
.ENDS

; For player combinations enable the bypass on a matching roster or roll.
.BANK 2 SLOT 0
.ORG $B50D
.SECTION "RollCombinationBypass" FORCE
RollCombinationBypass:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne RollCombinationBypassAt1F
    lda.b battleOrderFlags
    and.b #$FE
    sta.b battleOrderFlags
    jsr.w MatchCombinationRoles
    beq RollCombinationBypassAt19
    jsr.w RollCombinationChance
    bne RollCombinationBypassAt1F
RollCombinationBypassAt19:
    lda.b battleOrderFlags
    ora.b #$01
    sta.b battleOrderFlags
RollCombinationBypassAt1F:
    rts
RollCombinationBypassEnd:
.ENDS

; The first parameter chooses a roster test. FF indicates no test.
.BANK 2 SLOT 0
.ORG $B52D
.SECTION "MatchCombinationRoles" FORCE
MatchCombinationRoles:
    lda.w wBattleComboParamA
    cmp.b #$FF
    beq MatchCombinationRolesAt17
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jsr (PartnerClassHandlers,x)
    bne MatchCombinationRolesAt17
    bra MatchCombinationRolesAt19
MatchCombinationRolesAt17:
    lda.b #$FF
MatchCombinationRolesAt19:
    rts
MatchCombinationRolesEnd:
.ENDS

; Match each listed member to the high class mask and low type.
.BANK 2 SLOT 0
.ORG $B54D
.SECTION "RequirePartnerClass" FORCE
RequirePartnerClass:
    ldx.b battleActor
    phx
    lda.w wBattleComboParamB
    and.b #$E0
    sta.b battleWorkA
    lda.w wBattleComboParamB
    and.b #$1F
    sta.b battleWorkB
    ldy.w #$0000
RequirePartnerClassLoop14:
    phy
    lda (battleCommand),y
    cmp.b #$FF
    bne RequirePartnerClassAt1E
    ply
    bra RequirePartnerClassAt47
RequirePartnerClassAt1E:
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    ldy.w #$0003
    lda (battleActor),y
    and.b #$E0
    bit.b battleWorkA
    beq RequirePartnerClassAt3F
    lda (battleActor),y
    and.b #$1F
    cmp.b battleWorkB
    bne RequirePartnerClassAt3F
    ply
    iny
    cpy.w #$0005
    bne RequirePartnerClassLoop14
    bra RequirePartnerClassAt47
RequirePartnerClassAt3F:
    ply
    plx
    stx.b battleActor
    lda.b #$FF
    bra RequirePartnerClassAt4C
RequirePartnerClassAt47:
    plx
    stx.b battleActor
    lda.b #$00
RequirePartnerClassAt4C:
    rts
RequirePartnerClassEnd:
.ENDS

; Compare every participant high pair against the first one.
.BANK 2 SLOT 0
.ORG $B59A
.SECTION "RequireMatchingAffinities" FORCE
RequireMatchingAffinities:
    ldx.b battleActor
    phx
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    ldy.w #$0003
    lda (battleActor),y
    and.b #$C0
    sta.b battleWorkA
    ldy.w #$0001
RequireMatchingAffinitiesLoop19:
    phy
    lda (battleCommand),y
    cmp.b #$FF
    bne RequireMatchingAffinitiesAt23
    ply
    bra RequireMatchingAffinitiesAt44
RequireMatchingAffinitiesAt23:
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    ldy.w #$0003
    lda (battleActor),y
    and.b #$C0
    cmp.b battleWorkA
    bne RequireMatchingAffinitiesAt3C
    ply
    iny
    cpy.w #$0005
    bne RequireMatchingAffinitiesLoop19
    bra RequireMatchingAffinitiesAt44
RequireMatchingAffinitiesAt3C:
    ply
    plx
    stx.b battleActor
    lda.b #$FF
    bra RequireMatchingAffinitiesAt49
RequireMatchingAffinitiesAt44:
    plx
    stx.b battleActor
    lda.b #$00
RequireMatchingAffinitiesAt49:
    rts
RequireMatchingAffinitiesEnd:
.ENDS

; Compare the first two low class fields with parameters two and three.
.BANK 2 SLOT 0
.ORG $B5E4
.SECTION "RequireOrderedTypes" FORCE
RequireOrderedTypes:
    ldx.b battleActor
    phx
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    ldy.w #$0003
    lda (battleActor),y
    and.b #$1F
    cmp.w wBattleComboParamB
    bne RequireOrderedTypesAt36
    ldy.w #$0001
    lda (battleCommand),y
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    ldy.w #$0003
    lda (battleActor),y
    and.b #$1F
    cmp.w wBattleComboParamC
    bne RequireOrderedTypesAt36
    plx
    stx.b battleActor
    lda.b #$00
    bra RequireOrderedTypesAt3B
RequireOrderedTypesAt36:
    plx
    stx.b battleActor
    lda.b #$FF
RequireOrderedTypesAt3B:
    rts
RequireOrderedTypesEnd:
.ENDS

; Zero fails. Otherwise compare a 1..255 roll with the last parameter.
.BANK 2 SLOT 0
.ORG $B620
.SECTION "RollCombinationChance" FORCE
RollCombinationChance:
    lda.w wBattleComboParamD
    beq RollCombinationChanceAt19
    lda.b #$01
    sta.b battleRandomLow
    lda.b #$FF
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    cmp.w wBattleComboParamD
    beq RollCombinationChanceAt1D
    bcc RollCombinationChanceAt1D
RollCombinationChanceAt19:
    lda.b #$FF
    bra RollCombinationChanceAt1F
RollCombinationChanceAt1D:
    lda.b #$00
RollCombinationChanceAt1F:
    rts
RollCombinationChanceEnd:
.ENDS

; Use saved player history or find the matching enemy equipment,
; then replace the item in the actor and current command.
.BANK 2 SLOT 0
.ORG $B640
.SECTION "ReplaceCommandWeapon" FORCE
ReplaceCommandWeapon:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne ReplaceCommandWeaponAt23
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
    bra ReplaceCommandWeaponAt2F
ReplaceCommandWeaponAt23:
    ldy.w #$0047
ReplaceCommandWeaponLoop26:
    lda (battleActor),y
    cmp.b battleWeapon
    beq ReplaceCommandWeaponAt2F
    iny
    bra ReplaceCommandWeaponLoop26
ReplaceCommandWeaponAt2F:
    lda.b battleAccuracy
    sta (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    rts
ReplaceCommandWeaponEnd:
.ENDS
