; Increment 96 instead of clearing it. Nonzero retains fields
; already chosen in the new game setup. Caller must avoid FF.
.BANK 63 SLOT 0
.ORG $6A33
.SECTION "InitializeSelectedLeader" FORCE
InitializeSelectedLeader:
    inc.b dpPreserveLead
    bra SelectTemplateOffset
InitializeSelectedLeaderEnd:
.ENDS

; A = template ID, X = party byte offset. D=0 DBR=7E. Full
; initialization clears 96. Y = ID * 48 relative to FE:0600.
; Store the ID, then copy template byte zero unless preserving.
.BANK 63 SLOT 0
.ORG $6A37
.SECTION "InitializeMember" FORCE
InitializeMember:
    stz.b dpPreserveLead
SelectTemplateOffset:
    pha
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b $90
    asl a
    clc
    adc.b $90
    tay
    lda.w #$0600
    sta.b dpMemberTemplate
    sep #$20
    pla
    sta.w wPartyMembers,x
    lda.b #$FE
    sta.b dpMemberTemplate+2
    lda.b dpPreserveLead
    bne InitializeMemberVitals
    lda [dpMemberTemplate],y
    sta.w wMemberType,x
InitializeMemberEnd:
.ENDS

; +01 and +02 supply title and flags. The low ten bits of the
; word at +03 give HP. Bit 15 adds 15 per eight progress units.
; +05 supplies LP. Initialize both current and maximum values.
.BANK 63 SLOT 0
.ORG $6A62
.SECTION "InitializeMemberVitals" FORCE
InitializeMemberVitals:
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberTitle,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberFlags,x
    iny
    lda.b dpPreserveLead
    bne AdvancePastHP
    rep #$20
    lda [dpMemberTemplate],y
    bit.w #$8000
    bne ScaleInitialHP
    and.w #$03FF
    sta.w wMemberHP,x
    bra StoreMaxHP
ScaleInitialHP:
    and.w #$03FF
    sta.w wMemberHP,x
    lda.w wGrowthProgress
    and.w #$00F8
    sta.b $90
    lsr a
    lsr a
    lsr a
    sta.b $93
    lda.b $90
    asl a
    sec
    sbc.b $93
    clc
    adc.w wMemberHP,x
    sta.w wMemberHP,x
StoreMaxHP:
    lda.w wMemberHP,x
    sta.w wMemberMaxHP,x
    sep #$20
AdvancePastHP:
    iny
    iny
    lda.b dpPreserveLead
    bne AdvancePastLP
    lda [dpMemberTemplate],y
    sta.w wMemberLP,x
    sta.w wMemberMaxLP,x
AdvancePastLP:
    iny
    lda.b dpPreserveLead
    beq InitializeMemberStats
    jmp.w SkipSelectedStats
InitializeMemberVitalsEnd:
.ENDS

; Copy seven base stats. Scale five weapon levels independently.
; Bits 5..6 of the first school byte select one of four fields.
.BANK 63 SLOT 0
.ORG $6AC2
.SECTION "InitializeMemberStats" FORCE
InitializeMemberStats:
    lda [dpMemberTemplate],y
    sta.w wMemberStats,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberStats+$1,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberStats+$2,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberStats+$3,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberStats+$4,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberStats+$5,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberStats+$6,x
    iny
    lda [dpMemberTemplate],y
    jsr.w ScaleInitialLevel
    sta.w wWeaponLevels,x
    iny
    lda [dpMemberTemplate],y
    jsr.w ScaleInitialLevel
    sta.w wWeaponLevels+$1,x
    iny
    lda [dpMemberTemplate],y
    jsr.w ScaleInitialLevel
    sta.w wWeaponLevels+$2,x
    iny
    lda [dpMemberTemplate],y
    jsr.w ScaleInitialLevel
    sta.w wWeaponLevels+$3,x
    iny
    lda [dpMemberTemplate],y
    jsr.w ScaleInitialLevel
    sta.w wWeaponLevels+$4,x
    iny
    stz.w wSchoolLevels,x
    stz.w wSchoolLevels+$1,x
    stz.w wSchoolLevels+$2,x
    stz.w wSchoolLevels+$3,x
    lda [dpMemberTemplate],y
    sta.b $94
    jsr.w ScaleInitialLevel
    sta.b $93
    lda.b $94
    and.b #$60
    beq SetFirstSchool
    cmp.b #$20
    beq SetSecondSchool
    cmp.b #$40
    beq SetThirdSchool
    lda.b $93
    sta.w wSchoolLevels+$3,x
    bra SetOpposedSchool
InitializeMemberStatsEnd:
.ENDS

; Store one of the first four school levels, leaving others zero.
.BANK 63 SLOT 0
.ORG $6B43
.SECTION "SetFirstSchool" FORCE
SetFirstSchool:
    lda.b $93
    sta.w wSchoolLevels,x
    bra SetOpposedSchool
SetSecondSchool:
    lda.b $93
    sta.w wSchoolLevels+$1,x
    bra SetOpposedSchool
SetThirdSchool:
    lda.b $93
    sta.w wSchoolLevels+$2,x
SetFirstSchoolEnd:
.ENDS

; Zero the opposed pair and select the second for any nonzero
; bits 5..6. Scale the low five bits using the same rule.
.BANK 63 SLOT 0
.ORG $6B56
.SECTION "SetOpposedSchool" FORCE
SetOpposedSchool:
    iny
    stz.w wOpposedLevels+$1,x
    stz.w wOpposedLevels,x
    lda [dpMemberTemplate],y
    sta.b $94
    jsr.w ScaleInitialLevel
    sta.b $93
    lda.b $94
    and.b #$60
    beq SetFirstOpposedSchool
    lda.b $93
    sta.w wOpposedLevels+$1,x
    bra AdvancePastSchools
SetFirstOpposedSchool:
    lda.b $93
    sta.w wOpposedLevels,x
AdvancePastSchools:
    bra InitializeMemberTraits
SetOpposedSchoolEnd:
.ENDS

; Advance past customized stats and weapon and school levels.
.BANK 63 SLOT 0
.ORG $6B7A
.SECTION "SkipSelectedStats" FORCE
SkipSelectedStats:
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
SkipSelectedStatsEnd:
.ENDS

; Read template offsets 14..16 hex. The first is a scaled level.
; SkipSelectedStats also falls through here. Even a customized leader
; loses the off-row specialty increment at +30 before the loadout.
.BANK 63 SLOT 0
.ORG $6B87
.SECTION "InitializeMemberTraits" FORCE
InitializeMemberTraits:
    iny
    lda [dpMemberTemplate],y
    jsr.w ScaleInitialLevel
    sta.w wMemberLevel30,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberField32,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberField36,x
    lda.b dpPreserveLead
    beq CalculateStartingWP
    jmp.w InitializeMemberLoadout
InitializeMemberTraitsEnd:
.ENDS

; Sum all five weapon levels plus twice the largest. Cap the
; result at 250, also saturating on any intermediate carry.
.BANK 63 SLOT 0
.ORG $6BA3
.SECTION "CalculateStartingWP" FORCE
CalculateStartingWP:
    lda.w wWeaponLevels,x
    cmp.w wWeaponLevels+$1,x
    bcs CompareWeaponThree
    lda.w wWeaponLevels+$1,x
CompareWeaponThree:
    cmp.w wWeaponLevels+$2,x
    bcs CompareWeaponFour
    lda.w wWeaponLevels+$2,x
CompareWeaponFour:
    cmp.w wWeaponLevels+$3,x
    bcs CompareWeaponFive
    lda.w wWeaponLevels+$3,x
CompareWeaponFive:
    cmp.w wWeaponLevels+$4,x
    bcs DoubleBestWeapon
    lda.w wWeaponLevels+$4,x
DoubleBestWeapon:
    asl a
    bcs SaturateWP
    clc
    adc.w wWeaponLevels,x
    bcs SaturateWP
    clc
    adc.w wWeaponLevels+$1,x
    bcs SaturateWP
    clc
    adc.w wWeaponLevels+$2,x
    bcs SaturateWP
    clc
    adc.w wWeaponLevels+$3,x
    bcs SaturateWP
    clc
    adc.w wWeaponLevels+$4,x
    bcs SaturateWP
    cmp.b #$FA
    bcc SetStartingWP
SaturateWP:
    lda.b #$FA
SetStartingWP:
    sta.w wMemberWP,x
    sta.w wMemberMaxWP,x
CalculateStartingWPEnd:
.ENDS

; Same rule for all six school fields. Initialize current and max.
.BANK 63 SLOT 0
.ORG $6BF3
.SECTION "CalculateStartingJP" FORCE
CalculateStartingJP:
    lda.w wSchoolLevels,x
    cmp.w wSchoolLevels+$1,x
    bcs CompareSchoolThree
    lda.w wSchoolLevels+$1,x
CompareSchoolThree:
    cmp.w wSchoolLevels+$2,x
    bcs CompareSchoolFour
    lda.w wSchoolLevels+$2,x
CompareSchoolFour:
    cmp.w wSchoolLevels+$3,x
    bcs CompareSchoolFive
    lda.w wSchoolLevels+$3,x
CompareSchoolFive:
    cmp.w wOpposedLevels,x
    bcs CompareSchoolSix
    lda.w wOpposedLevels,x
CompareSchoolSix:
    cmp.w wOpposedLevels+$1,x
    bcs DoubleBestSchool
    lda.w wOpposedLevels+$1,x
DoubleBestSchool:
    asl a
    bcs SaturateJP
    clc
    adc.w wSchoolLevels,x
    bcs SaturateJP
    clc
    adc.w wSchoolLevels+$1,x
    bcs SaturateJP
    clc
    adc.w wSchoolLevels+$2,x
    bcs SaturateJP
    clc
    adc.w wSchoolLevels+$3,x
    bcs SaturateJP
    clc
    adc.w wOpposedLevels,x
    bcs SaturateJP
    clc
    adc.w wOpposedLevels+$1,x
    bcs SaturateJP
    cmp.b #$FA
    bcc SetStartingJP
SaturateJP:
    lda.b #$FA
SetStartingJP:
    sta.w wMemberJP,x
    sta.w wMemberMaxJP,x
CalculateStartingJPEnd:
.ENDS

; Read four techniques and four spells then eight equipment IDs
; and seven trait bytes. In preserve mode skip equipment slot one
; and trait indices one and three.
.BANK 63 SLOT 0
.ORG $6C51
.SECTION "InitializeMemberLoadout" FORCE
InitializeMemberLoadout:
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberTechs,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberTechs+$1,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberTechs+$2,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberTechs+$3,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberSpells,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberSpells+$1,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberSpells+$2,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberSpells+$3,x
    iny
    lda [dpMemberTemplate],y
    sta.w wEquipment,x
    iny
    lda.b dpPreserveLead
    bne SkipChosenEquipment
    lda [dpMemberTemplate],y
    sta.w wEquipment+$1,x
SkipChosenEquipment:
    iny
    lda [dpMemberTemplate],y
    sta.w wEquipment+$2,x
    iny
    lda [dpMemberTemplate],y
    sta.w wEquipment+$3,x
    iny
    lda [dpMemberTemplate],y
    sta.w wEquipment+$4,x
    iny
    lda [dpMemberTemplate],y
    sta.w wEquipment+$5,x
    iny
    lda [dpMemberTemplate],y
    sta.w wEquipment+$6,x
    iny
    lda [dpMemberTemplate],y
    sta.w wEquipment+$7,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberTraits,x
    iny
    lda.b dpPreserveLead
    bne SkipFirstTrait
    lda [dpMemberTemplate],y
    sta.w wMemberTraits+$1,x
SkipFirstTrait:
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberTraits+$2,x
    iny
    lda.b dpPreserveLead
    bne SkipSecondTrait
    lda [dpMemberTemplate],y
    sta.w wMemberTraits+$3,x
SkipSecondTrait:
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberTraits+$4,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberTraits+$5,x
    iny
    lda [dpMemberTemplate],y
    sta.w wMemberTraits+$6,x
InitializeMemberLoadoutEnd:
.ENDS

; Clear specific scratch ranges. Pad unused techniques and
; spells with FF. Leave byte 33 unchanged for a selected leader.
; Does not blanket-clear the entire record.
.BANK 63 SLOT 0
.ORG $6CE7
.SECTION "ClearMemberScratch" FORCE
ClearMemberScratch:
    lda.b #$00
    sta.w wMemberState,x
    sta.w wMemberState+$1,x
    sta.w wMemberState+$2,x
    sta.w wMemberState+$3,x
    sta.w wMemberState+$4,x
    sta.w wMemberState+$5,x
    sta.w wMemberState+$6,x
    sta.w wMemberState+$7,x
    sta.w wMemberState+$8,x
    sta.w wMemberState+$9,x
    sta.w wMemberState+$A,x
    sta.w wMemberState+$B,x
    sta.w wMemberState+$C,x
    sta.w wMemberState+$D,x
    sta.w wMemberState+$E,x
    sta.w wMemberState+$F,x
    sta.w wPartyMembers+$31,x
    sta.w wPartyMembers+$4F,x
    sta.w wPartyMembers+$57,x
    sta.w wPartyMembers+$58,x
    sta.w wPartyMembers+$63,x
    sta.w wPartyMembers+$64,x
    sta.w wPartyMembers+$65,x
    sta.w wPartyMembers+$66,x
    sta.w wPartyMembers+$67,x
    sta.w wPartyMembers+$68,x
    sta.w wPartyMembers+$69,x
    sta.w wPartyMembers+$6A,x
    sta.w wPartyMembers+$6B,x
    sta.w wPartyMembers+$6C,x
    sta.w wPartyMembers+$6D,x
    sta.w wPartyMembers+$6E,x
    sta.w wPartyMembers+$6F,x
    sta.w wPartyMembers+$70,x
    sta.w wPartyMembers+$71,x
    sta.w wPartyMembers+$34,x
    sta.w wPartyMembers+$35,x
    lda.b #$FF
    sta.w wMemberTechs+$4,x
    sta.w wMemberTechs+$5,x
    sta.w wMemberTechs+$6,x
    sta.w wMemberTechs+$7,x
    sta.w wMemberSpells+$4,x
    sta.w wMemberSpells+$5,x
    sta.w wMemberSpells+$6,x
    sta.w wMemberSpells+$7,x
    lda.b #$00
    sta.w wPartyMembers+$5B,x
    sta.w wPartyMembers+$5C,x
    sta.w wPartyMembers+$5D,x
    sta.w wPartyMembers+$5E,x
    sta.w wPartyMembers+$5F,x
    sta.w wPartyMembers+$60,x
    sta.w wPartyMembers+$61,x
    sta.w wPartyMembers+$62,x
    sta.w wPartyMembers+$72,x
    sta.w wPartyMembers+$73,x
    sta.w wPartyMembers+$74,x
    sta.w wPartyMembers+$75,x
    sta.w wPartyMembers+$76,x
    sta.w wPartyMembers+$77,x
    sta.w wPartyMembers+$78,x
    sta.w wPartyMembers+$79,x
    lda.b dpPreserveLead
    bne ReturnMemberInitialization
    stz.w wPartyMembers+$33,x
ReturnMemberInitialization:
    rtl
ClearMemberScratchEnd:
.ENDS

; A = raw level byte. Bit 7 adds floor(progress/16) to the low
; five bits. No level cap is applied here.
.BANK 63 SLOT 0
.ORG $6DAC
.SECTION "ScaleInitialLevel" FORCE
ScaleInitialLevel:
    bit.b #$80
    bne AddInitialGrowth
    and.b #$1F
    rts
AddInitialGrowth:
    and.b #$1F
    sta.b $90
    lda.w wGrowthProgress
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.b $90
    rts
ScaleInitialLevelEnd:
.ENDS
