; Nonzero remaining count decrements and clears both side locks.
.BANK 62 SLOT 0
.ORG $E919
.SECTION "ExpireBattleLock" FORCE
ExpireBattleLock:
    lda.b battleLockTurns
    beq ExpireBattleLockAt0D
    dec a
    sta.b battleLockTurns
    lda.b battleFlags
    and.b #$CF
    sta.b battleFlags
ExpireBattleLockAt0D:
    rtl
ExpireBattleLockEnd:
.ENDS

; Match actor +04 low three bits against one of two environment
; fields in 02. Actor codes 1..4 select high field, 5..7 low.
.BANK 62 SLOT 0
.ORG $E943
.SECTION "CompareBattleEnvironment" FORCE
CompareBattleEnvironment:
    lda.b battleEnvironment
    beq CompareBattleEnvironmentAt2B
    lda.b #$00
    xba
    ldy.w #$0004
    lda (battleActor),y
    and.b #$07
    cmp.b #$00
    beq CompareBattleEnvironmentAt2B
    tax
    cmp.b #$05
    bcs CompareBattleEnvironmentAt1D
    lda.b battleEnvironment
    and.b #$38
    bra CompareBattleEnvironmentAt21
CompareBattleEnvironmentAt1D:
    lda.b battleEnvironment
    and.b #$07
CompareBattleEnvironmentAt21:
    sta.b battleWorkA
    lda.l BattleActorFields,x
    cmp.b battleWorkA
    bra CompareBattleEnvironmentAt2D
CompareBattleEnvironmentAt2B:
    lda.b #$FF
CompareBattleEnvironmentAt2D:
    rtl
CompareBattleEnvironmentEnd:
.ENDS

; Prefer nonzero low field, otherwise dispatch on the upper
; three bits. The second reader starts three words into the first.
.BANK 62 SLOT 0
.ORG $E979
.SECTION "ChangeBattleEnvironment" FORCE
ChangeBattleEnvironment:
    lda.b #$00
    xba
    lda.b battleWorkA
    bit.b #$07
    beq ChangeBattleEnvironmentAt13
    and.b #$07
    dec a
    asl a
    tax
    jsr (BattleEnvironmentChanges,x)
    bra ChangeBattleEnvironmentAt27
ChangeBattleEnvironmentAt13:
    lda.b #$00
    xba
    lda.b battleWorkA
    bit.b #$38
    beq ChangeBattleEnvironmentAt27
    and.b #$38
    lsr a
    lsr a
    lsr a
    dec a
    asl a
    tax
    jsr (BattleEnvironmentChanges+6,x)
ChangeBattleEnvironmentAt27:
    rtl
ChangeBattleEnvironmentEnd:
.ENDS

; Leave one unchanged. Four sets 24 bit 10. Otherwise install
; one on zero or clear the existing value.
.BANK 62 SLOT 0
.ORG $E9AF
.SECTION "SetBattleEnvironmentOne" FORCE
SetBattleEnvironmentOne:
    lda.b battleEnvironment
    and.b #$07
    cmp.b #$01
    beq SetBattleEnvironmentOneAt22
    cmp.b #$04
    bne SetBattleEnvironmentOneAt14
    lda.b $24
    ora.b #$10
    sta.b $24
    bra SetBattleEnvironmentOneAt22
SetBattleEnvironmentOneAt14:
    lda.b battleEnvironment
    bit.b #$07
    bne SetBattleEnvironmentOneAt1E
    ora.b #$01
    bra SetBattleEnvironmentOneAt20
SetBattleEnvironmentOneAt1E:
    and.b #$F8
SetBattleEnvironmentOneAt20:
    sta.b battleEnvironment
SetBattleEnvironmentOneAt22:
    rts
SetBattleEnvironmentOneEnd:
.ENDS

; Same low-field rule for value two.
.BANK 62 SLOT 0
.ORG $E9D2
.SECTION "SetBattleEnvironmentTwo" FORCE
SetBattleEnvironmentTwo:
    lda.b battleEnvironment
    and.b #$07
    cmp.b #$02
    beq SetBattleEnvironmentTwoAt22
    cmp.b #$04
    bne SetBattleEnvironmentTwoAt14
    lda.b $24
    ora.b #$10
    sta.b $24
    bra SetBattleEnvironmentTwoAt22
SetBattleEnvironmentTwoAt14:
    lda.b battleEnvironment
    bit.b #$07
    bne SetBattleEnvironmentTwoAt1E
    ora.b #$02
    bra SetBattleEnvironmentTwoAt20
SetBattleEnvironmentTwoAt1E:
    and.b #$F8
SetBattleEnvironmentTwoAt20:
    sta.b battleEnvironment
SetBattleEnvironmentTwoAt22:
    rts
SetBattleEnvironmentTwoEnd:
.ENDS

; Retain three and four. Set three on zero, clear other values.
.BANK 62 SLOT 0
.ORG $E9F5
.SECTION "SetBattleEnvironmentThree" FORCE
SetBattleEnvironmentThree:
    lda.b battleEnvironment
    and.b #$07
    cmp.b #$04
    beq SetBattleEnvironmentThreeAt1A
    cmp.b #$03
    beq SetBattleEnvironmentThreeAt1A
    lda.b battleEnvironment
    bit.b #$07
    bne SetBattleEnvironmentThreeAt16
    ora.b #$03
    bra SetBattleEnvironmentThreeAt18
SetBattleEnvironmentThreeAt16:
    and.b #$F8
SetBattleEnvironmentThreeAt18:
    sta.b battleEnvironment
SetBattleEnvironmentThreeAt1A:
    rts
SetBattleEnvironmentThreeEnd:
.ENDS

; Keep eight, set it on zero and clear other upper fields.
.BANK 62 SLOT 0
.ORG $EA10
.SECTION "SetBattleEnvironmentEight" FORCE
SetBattleEnvironmentEight:
    lda.b battleEnvironment
    and.b #$38
    cmp.b #$08
    beq SetBattleEnvironmentEightAt16
    lda.b battleEnvironment
    bit.b #$38
    bne SetBattleEnvironmentEightAt12
    ora.b #$08
    bra SetBattleEnvironmentEightAt14
SetBattleEnvironmentEightAt12:
    and.b #$C7
SetBattleEnvironmentEightAt14:
    sta.b battleEnvironment
SetBattleEnvironmentEightAt16:
    rts
SetBattleEnvironmentEightEnd:
.ENDS

; Same upper-field rule for 10 hex.
.BANK 62 SLOT 0
.ORG $EA27
.SECTION "SetBattleEnvironmentSixteen" FORCE
SetBattleEnvironmentSixteen:
    lda.b battleEnvironment
    and.b #$38
    cmp.b #$10
    beq SetBattleEnvironmentSixteenAt16
    lda.b battleEnvironment
    bit.b #$38
    bne SetBattleEnvironmentSixteenAt12
    ora.b #$10
    bra SetBattleEnvironmentSixteenAt14
SetBattleEnvironmentSixteenAt12:
    and.b #$C7
SetBattleEnvironmentSixteenAt14:
    sta.b battleEnvironment
SetBattleEnvironmentSixteenAt16:
    rts
SetBattleEnvironmentSixteenEnd:
.ENDS

; Same upper-field rule for 18 hex.
.BANK 62 SLOT 0
.ORG $EA3E
.SECTION "SetBattleEnvironmentTwentyFour" FORCE
SetBattleEnvironmentTwentyFour:
    lda.b battleEnvironment
    and.b #$38
    cmp.b #$18
    beq SetBattleEnvironmentTwentyFourAt16
    lda.b battleEnvironment
    bit.b #$38
    bne SetBattleEnvironmentTwentyFourAt12
    ora.b #$18
    bra SetBattleEnvironmentTwentyFourAt14
SetBattleEnvironmentTwentyFourAt12:
    and.b #$C7
SetBattleEnvironmentTwentyFourAt14:
    sta.b battleEnvironment
SetBattleEnvironmentTwentyFourAt16:
    rts
SetBattleEnvironmentTwentyFourEnd:
.ENDS

; Same upper-field rule for 20 hex.
.BANK 62 SLOT 0
.ORG $EA55
.SECTION "SetBattleEnvironmentThirtyTwo" FORCE
SetBattleEnvironmentThirtyTwo:
    lda.b battleEnvironment
    and.b #$38
    cmp.b #$20
    beq SetBattleEnvironmentThirtyTwoAt16
    lda.b battleEnvironment
    bit.b #$38
    bne SetBattleEnvironmentThirtyTwoAt12
    ora.b #$20
    bra SetBattleEnvironmentThirtyTwoAt14
SetBattleEnvironmentThirtyTwoAt12:
    and.b #$C7
SetBattleEnvironmentThirtyTwoAt14:
    sta.b battleEnvironment
SetBattleEnvironmentThirtyTwoAt16:
    rts
SetBattleEnvironmentThirtyTwoEnd:
.ENDS

; Normally add one through nine. Mode 12 derives the increment
; from a positive low-nibble difference rounded up by eight.
.BANK 62 SLOT 0
.ORG $EA6C
.SECTION "AdvanceBattleCounter" FORCE
AdvanceBattleCounter:
    lda.w wBattleMode
    cmp.b #$12
    bne AdvanceBattleCounterAt2A
    lda.w $1428
    and.b #$0F
    sta.b battleWorkA
    lda.w $1429
    and.b #$0F
    sta.b battleWorkB
    lda.b battleWorkA
    cmp.b battleWorkB
    bcs AdvanceBattleCounterAt1F
    lda.b #$00
    bra AdvanceBattleCounterAt22
AdvanceBattleCounterAt1F:
    sec
    sbc.b battleWorkB
AdvanceBattleCounterAt22:
    clc
    adc.b #$07
    lsr a
    lsr a
    lsr a
    bra AdvanceBattleCounterAt2C
AdvanceBattleCounterAt2A:
    lda.b #$01
AdvanceBattleCounterAt2C:
    sta.b battleWorkA
    lda.b $53
    clc
    adc.b battleWorkA
    cmp.b #$09
    beq AdvanceBattleCounterAt3B
    bcc AdvanceBattleCounterAt3B
    lda.b #$09
AdvanceBattleCounterAt3B:
    sta.b $53
    rtl
AdvanceBattleCounterEnd:
.ENDS

; Equipped word bits 0040 and 0080 independently restore one
; WP or JP when below maximum. The comparison skips equality.
.BANK 62 SLOT 0
.ORG $EAAA
.SECTION "RecoverBattleResources" FORCE
RecoverBattleResources:
    ldx.w #$2280
    stx.b battleActor
    lda.b #$00
    sta.w wBattleBonusMode
    lda.b battlePartySize
RecoverBattleResourcesLoop0C:
    pha
    ldx.w #$0040
    stx.w wBattleBonusMask
    jsl.l TestBattleEquipment
    bne RecoverBattleResourcesAt2C
    ldy.w #$001B
    lda (battleActor),y
    sta.b battleWorkA
    ldy.w #$001A
    lda (battleActor),y
    cmp.b battleWorkA
    beq RecoverBattleResourcesAt2C
    inc a
    sta (battleActor),y
RecoverBattleResourcesAt2C:
    ldx.w #$0080
    stx.w wBattleBonusMask
    jsl.l TestBattleEquipment
    bne RecoverBattleResourcesAt4B
    ldy.w #$001D
    lda (battleActor),y
    sta.b battleWorkA
    ldy.w #$001C
    lda (battleActor),y
    cmp.b battleWorkA
    beq RecoverBattleResourcesAt4B
    inc a
    sta (battleActor),y
RecoverBattleResourcesAt4B:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne RecoverBattleResourcesLoop0C
    rtl
RecoverBattleResourcesEnd:
.ENDS

; Select one of two triples by formation 0C and replace the
; low five bits in successive enemy byte 0B fields.
.BANK 62 SLOT 0
.ORG $EB06
.SECTION "SetFormationEnemyLevels" FORCE
SetFormationEnemyLevels:
    ldx.w #$2000
    stx.b battleActor
    lda.b battleFormation
    and.b #$7F
    cmp.b #$0C
    bne SetFormationEnemyLevelsAt12
    ldx.w #$0000
    bra SetFormationEnemyLevelsAt15
SetFormationEnemyLevelsAt12:
    ldx.w #$0003
SetFormationEnemyLevelsAt15:
    lda.b battleEnemyCount
SetFormationEnemyLevelsLoop17:
    pha
    lda.l BattleEnemyLevels,x
    sta.b battleWorkA
    ldy.w #$000B
    lda (battleActor),y
    and.b #$E0
    ora.b battleWorkA
    sta (battleActor),y
    inx
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne SetFormationEnemyLevelsLoop17
    rtl
SetFormationEnemyLevelsEnd:
.ENDS

; Except mode 0C request audio ID 03 and wait thirty frames.
; Issue command nine and reset the marker palette.
.BANK 62 SLOT 0
.ORG $EB47
.SECTION "PlayBattleWinPose" FORCE
PlayBattleWinPose:
    lda.w wBattleMode
    cmp.b #$0C
    beq PlayBattleWinPoseAt17
    lda.b #$03
    sta.b feAudioId
    jsl.l RestoreBattleAudio
    lda.b #$1E
    sta.b feWait
    jsl.l WaitBattleFrames
PlayBattleWinPoseAt17:
    lda.b #$07
    sta.b $52
    lda.b #$09
    sta.w wBattleMessage
    jsl.l AnimateStandingParty
    jsl.l ResetBattleMarkers
    rtl
PlayBattleWinPoseEnd:
.ENDS

; Exclude the actor at 143E and failed 05 and 07 condition tests.
; Emit IDs from 0F01 and poses from 0F07. Skip empty packets.
.BANK 62 SLOT 0
.ORG $EB70
.SECTION "AnimateStandingParty" FORCE
AnimateStandingParty:
    ldx.w #$2280
    stx.b battleActor
    lda.b #$00
    sta.b battleWorkA
    stz.w wBattlePacketCount
    ldx.w #$0000
AnimateStandingPartyLoop0F:
    ldy.b battleActor
    cpy.w $143E
    beq AnimateStandingPartyAt36
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$C0
    bne AnimateStandingPartyAt36
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne AnimateStandingPartyAt36
    lda.b battleWorkA
    sta.w wBattlePacketActor,x
    lda.b $52
    sta.w wBattlePacketEffect,x
    inc.w wBattlePacketCount
    inx
AnimateStandingPartyAt36:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleWorkA
    lda.b battleWorkA
    cmp.b battlePartySize
    bne AnimateStandingPartyLoop0F
    lda.w wBattlePacketCount
    beq AnimateStandingPartyAt53
    jsl.l RunBattleAnimation
AnimateStandingPartyAt53:
    rtl
AnimateStandingPartyEnd:
.ENDS

; Command eight for the member in command byte zero. Restore
; the interface colors after the single-actor animation.
.BANK 62 SLOT 0
.ORG $EBC4
.SECTION "PlayBattleGrowthPose" FORCE
PlayBattleGrowthPose:
    ldy.w #$0000
    lda (battleCommand),y
    sta.w wBattlePacketActor
    lda.b #$06
    sta.w wBattlePacketEffect
    lda.b #$01
    sta.w wBattlePacketCount
    lda.b #$08
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l ResetBattleMarkers
    rtl
PlayBattleGrowthPoseEnd:
.ENDS

; Look up item 0946 in the 32 bag pairs, otherwise use the first
; zero count. Return FF on full or capped stack, zero on success.
.BANK 62 SLOT 0
.ORG $EBE4
.SECTION "AddBattleItem" FORCE
AddBattleItem:
    ldx.w #$0000
AddBattleItemLoop03:
    lda.w wBagItem,x
    cmp.w $0946
    bne AddBattleItemAt21
    lda.w wBagCount,x
    cmp.b #$63
    beq AddBattleItemAt44
    bcc AddBattleItemAt1B
    lda.b #$63
    sta.w wBagCount,x
    bra AddBattleItemAt44
AddBattleItemAt1B:
    inc a
    sta.w wBagCount,x
    bra AddBattleItemAt48
AddBattleItemAt21:
    inx
    inx
    cpx.w #$0040
    bne AddBattleItemLoop03
    ldx.w #$0000
AddBattleItemLoop2B:
    lda.w wBagCount,x
    bne AddBattleItemAt3D
    lda.w $0946
    sta.w wBagItem,x
    lda.b #$01
    sta.w wBagCount,x
    bra AddBattleItemAt48
AddBattleItemAt3D:
    inx
    inx
    cpx.w #$0040
    bne AddBattleItemLoop2B
AddBattleItemAt44:
    lda.b #$FF
    bra AddBattleItemAt4A
AddBattleItemAt48:
    lda.b #$00
AddBattleItemAt4A:
    rtl
AddBattleItemEnd:
.ENDS
