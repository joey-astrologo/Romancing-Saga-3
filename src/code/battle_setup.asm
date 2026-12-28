; Request bit 02 searches 21-byte records by encounter ID.
; Replace formation, party size, six placements, actor +01 and +0B.
; Seed six school levels for each field record.
.BANK 62 SLOT 0
.ORG $C3C6
.SECTION "ApplyDemoRoster" FORCE
ApplyDemoRoster:
    lda.w wBattleRequest
    bit.b #$02
    bne ApplyDemoRosterAt0A
    jmp.w NoDemoRoster
ApplyDemoRosterAt0A:
    ldx.w #$0000
ApplyDemoRosterLoop0D:
    lda.l BattleDemoRoster,x
    cmp.w wBattleEncounter
    beq ApplyDemoRosterAt22
    rep #$20
    txa
    clc
    adc.w #$0015
    tax
    sep #$20
    bra ApplyDemoRosterLoop0D
ApplyDemoRosterAt22:
    lda.l BattleDemoRoster+1,x
    sta.w wBattleSetupFormation
    lda.l BattleDemoRoster+2,x
    sta.w wPartyCount
    lda.l BattleDemoRoster+3,x
    sta.w wBattlePlacement
    lda.l BattleDemoRoster+4,x
    sta.w $F324
    lda.l BattleDemoRoster+5,x
    sta.w $F325
    lda.l BattleDemoRoster+6,x
    sta.w $F326
    lda.l BattleDemoRoster+7,x
    sta.w $F327
    lda.l BattleDemoRoster+8,x
    sta.w $F328
    ldy.w #$F000
    sty.b battleActor
    lda.b #$06
ApplyDemoRosterLoop61:
    pha
    lda.l BattleDemoRoster+9,x
    ldy.w #$0001
    sta (battleActor),y
    lda.l BattleDemoRoster+15,x
    ldy.w #$000B
    sta (battleActor),y
    lda.b #$01
    ldy.w #$002A
    sta (battleActor),y
    ldy.w #$002B
    sta (battleActor),y
    ldy.w #$002C
    sta (battleActor),y
    ldy.w #$002D
    sta (battleActor),y
    ldy.w #$002E
    sta (battleActor),y
    ldy.w #$002F
    sta (battleActor),y
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inx
    pla
    dec a
    bne ApplyDemoRosterLoop61
ApplyDemoRosterEnd:
.ENDS

; Also the common return after all six demo members.
.BANK 62 SLOT 0
.ORG $C46B
.SECTION "NoDemoRoster" FORCE
NoDemoRoster:
    rtl
NoDemoRosterEnd:
.ENDS

; Limit seventeen values starting at F532 against FE:9C05.
.BANK 62 SLOT 0
.ORG $C46C
.SECTION "ClampBattleProgress" FORCE
ClampBattleProgress:
    ldx.w #$0000
ClampBattleProgressLoop03:
    lda.l $FE9C05,x
    cmp.w wGrowthProgress,x
    bcs ClampBattleProgressAt0F
    sta.w wGrowthProgress,x
ClampBattleProgressAt0F:
    inx
    cpx.w #$0011
    bne ClampBattleProgressLoop03
    rtl
ClampBattleProgressEnd:
.ENDS

; For each 128-byte field record cap max HP at 999, resource maxima
; at 250 and twelve consecutive levels at 50.
.BANK 62 SLOT 0
.ORG $C482
.SECTION "ClampBattleMembers" FORCE
ClampBattleMembers:
    ldx.w #$F000
    stx.b battleActor
    lda.w wPartyCount
ClampBattleMembersLoop08:
    pha
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    cmp.w #$03E7
    bcc ClampBattleMembersAt1A
    lda.w #$03E7
    sta (battleActor),y
ClampBattleMembersAt1A:
    sep #$20
    ldy.w #$001B
    lda (battleActor),y
    cmp.b #$FA
    bcc ClampBattleMembersAt29
    lda.b #$FA
    sta (battleActor),y
ClampBattleMembersAt29:
    ldy.w #$001D
    lda (battleActor),y
    cmp.b #$FA
    bcc ClampBattleMembersAt36
    lda.b #$FA
    sta (battleActor),y
ClampBattleMembersAt36:
    ldy.w #$0025
ClampBattleMembersLoop39:
    lda (battleActor),y
    cmp.b #$32
    beq ClampBattleMembersAt45
    bcc ClampBattleMembersAt45
    lda.b #$32
    sta (battleActor),y
ClampBattleMembersAt45:
    iny
    cpy.w #$0031
    bne ClampBattleMembersLoop39
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne ClampBattleMembersLoop08
    rtl
ClampBattleMembersEnd:
.ENDS

; Clear shared flags and invalidate selection slots. Initialize
; the random index to sixteen times the saved frame byte.
; The backdrop selects the initial environment from FE:9C16.
.BANK 62 SLOT 0
.ORG $C4DE
.SECTION "ResetBattleState" FORCE
ResetBattleState:
    lda.b #$00
    sta.b feDmaMask
    sta.b feHdmaMask
    sta.b battleFlags
    sta.b battleEffectFlags
    sta.b feTextFlags
    sta.b battleNoticeFlags
    sta.b $1F
    sta.b $20
    sta.b feRowFlags
    sta.b battleGrowthFlags
    sta.b battleWindowFlags
    sta.b $24
    sta.b feVideoFlags
    sta.b battleRound
    sta.b $3A
    sta.b $4A
    sta.b $47
    sta.b $29
    sta.b $2A
    sta.b battleLockTurns
    stz.b battleEncounterFlags
    stz.b $04
    sta.b $5D
    sta.w wFeLayerThreeX
    sta.w $191C
    sta.w wFeLayerThreeY
    sta.w $191E
    sta.w $141C
    sta.w $141D
    sta.w $1435
    sta.w $144F
    sta.w $1450
    sta.w $1467
    sta.w $1468
    sta.w $143C
    sta.w $1453
    sta.w $1429
    sta.w $1428
    sta.w $1487
    sta.w $1488
    lda.b #$FF
    sta.b battleOutcome
    sta.b battleOutcomeSide
    sta.w $1476
    sta.w wBattleMode
    sta.w $141E
    sta.w $143A
    sta.w $1420
    sta.w $1421
    sta.w $1456
    sta.w $1457
    sta.w wBattleGuestSlot
    sta.w $1454
    sta.w $1455
    sta.w $142D
    sta.w wBattlePriorityTest
    lda.b #$01
    sta.b $53
    sta.w $141F
    sta.w $1422
    sta.w $1423
    ldx.w #$FFFF
    stx.w $1438
    stx.w $153A
    stx.w $145D
    stx.w $145F
    stx.w $1461
    stx.w $1463
    stx.w $1465
    stx.w $1469
    stx.w $143E
    lda.b #$05
    sta.w $143B
    lda.w wBattleSetupFormation
    sta.b battleFormation
    lda.b #$1A
    sta.w wFeLayerThreeMap
    ; Each play-clock tick advances the initial table index by 16.
    ; Matching map and roster alone cannot reproduce a forest battle.
    lda.w wPlayFrames
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b battleRandomIndex
    sep #$20
    ldx.w #$FC20
    stx.w wFePaletteOffset
    lda.b #$00
    xba
    lda.w wBattleBackdrop
    tax
    lda.l $FE9C16,x
    sta.b battleEnvironment
    lda.b #$FF
    ldx.w #$0000
    ldy.w #$00A5
ResetBattleStateLoopF5:
    sta.w wBattlePartyBounds,x
    inx
    dey
    bne ResetBattleStateLoopF5
    rtl
ResetBattleStateEnd:
.ENDS

; Apply the common actor reset to each active field member.
.BANK 62 SLOT 0
.ORG $C5DB
.SECTION "ResetPartyForBattle" FORCE
ResetPartyForBattle:
    ldx.w #$F000
    stx.b battleActor
    lda.w wPartyCount
ResetPartyForBattleLoop08:
    pha
    jsl.l ResetBattleActor
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne ResetPartyForBattleLoop08
    rtl
ResetPartyForBattleEnd:
.ENDS

; Set 23 bit 7 for F4AA upper nibble below six.
.BANK 62 SLOT 0
.ORG $C5F9
.SECTION "CheckBattleWindowOption" FORCE
CheckBattleWindowOption:
    lda.w $F4AA
    lsr a
    lsr a
    lsr a
    lsr a
    cmp.b #$06
    bcs CheckBattleWindowOptionAt11
    lda.b battleWindowFlags
    ora.b #$80
    sta.b battleWindowFlags
CheckBattleWindowOptionAt11:
    rtl
CheckBattleWindowOptionEnd:
.ENDS

; Scenario 19 forces 4. Otherwise resolve contact from relative
; facings, pace and 130C. The fallback uses a size-based formation
; without overwriting the party's saved formation.
.BANK 62 SLOT 0
.ORG $C60B
.SECTION "ResolveBattleAdvantage" FORCE
ResolveBattleAdvantage:
    lda.w wBattleScenario
    cmp.b #$19
    bne ResolveBattleAdvantageAt0B
    lda.b #$04
    bra ResolveBattleAdvantageAt4A
ResolveBattleAdvantageAt0B:
    lda.w wBattlePaceChanged
    beq ResolveBattleAdvantageAt12
    bra ResolveBattleAdvantageAt36
ResolveBattleAdvantageAt12:
    jsr.w OppositeBattleHeadings
    bne ResolveBattleAdvantageAt1B
    lda.b #$04
    bra ResolveBattleAdvantageAt4A
ResolveBattleAdvantageAt1B:
    jsr.w CrossAxisContactOne
    bne ResolveBattleAdvantageAt24
    lda.b #$00
    bra ResolveBattleAdvantageAt4A
ResolveBattleAdvantageAt24:
    jsr.w ParallelContactOne
    bne ResolveBattleAdvantageAt2D
    lda.b #$01
    bra ResolveBattleAdvantageAt4A
ResolveBattleAdvantageAt2D:
    jsr.w CrossAxisContactZero
    bne ResolveBattleAdvantageAt36
    lda.b #$02
    bra ResolveBattleAdvantageAt4A
ResolveBattleAdvantageAt36:
    lda.w wBattleSetupFormation
    pha
    jsl.l ChooseDefaultBattleFormation
    pla
    sta.w wBattleSetupFormation
    lda.b battleFlags
    ora.b #$80
    sta.b battleFlags
    lda.b #$02
ResolveBattleAdvantageAt4A:
    sta.b battleAdvantage
    rtl
ResolveBattleAdvantageEnd:
.ENDS

; Return Z if contact faces the opposite way from the leader.
.BANK 62 SLOT 0
.ORG $C658
.SECTION "OppositeBattleHeadings" FORCE
OppositeBattleHeadings:
    lda.b #$00
    xba
    lda.w wBattleLeadFacing
    tax
    lda.l BattleOppositeFacings,x
    cmp.w wBattleContactFacing
    rts
OppositeBattleHeadingsEnd:
.ENDS

; Require headings on different axes and event byte one.
.BANK 62 SLOT 0
.ORG $C66B
.SECTION "CrossAxisContactOne" FORCE
CrossAxisContactOne:
    lda.w wBattleLeadFacing
    cmp.b #$02
    bcs CrossAxisContactOneAt10
    lda.w wBattleContactFacing
    cmp.b #$02
    bcc CrossAxisContactOneAt1E
    bra CrossAxisContactOneAt17
CrossAxisContactOneAt10:
    lda.w wBattleContactFacing
    cmp.b #$02
    bcs CrossAxisContactOneAt1E
CrossAxisContactOneAt17:
    lda.w wBattleEventByte
    cmp.b #$01
    bra CrossAxisContactOneAt20
CrossAxisContactOneAt1E:
    lda.b #$FF
CrossAxisContactOneAt20:
    rts
CrossAxisContactOneEnd:
.ENDS

; Require equal headings and event byte one.
.BANK 62 SLOT 0
.ORG $C68C
.SECTION "ParallelContactOne" FORCE
ParallelContactOne:
    lda.w wBattleLeadFacing
    cmp.w wBattleContactFacing
    beq ParallelContactOneAt0C
    lda.b #$FF
    bra ParallelContactOneAt11
ParallelContactOneAt0C:
    lda.w wBattleEventByte
    cmp.b #$01
ParallelContactOneAt11:
    rts
ParallelContactOneEnd:
.ENDS

; Require different axes and event byte zero.
.BANK 62 SLOT 0
.ORG $C69E
.SECTION "CrossAxisContactZero" FORCE
CrossAxisContactZero:
    lda.w wBattleLeadFacing
    cmp.b #$02
    bcs CrossAxisContactZeroAt10
    lda.w wBattleContactFacing
    cmp.b #$02
    bcc CrossAxisContactZeroAt1E
    bra CrossAxisContactZeroAt17
CrossAxisContactZeroAt10:
    lda.w wBattleContactFacing
    cmp.b #$02
    bcs CrossAxisContactZeroAt1E
CrossAxisContactZeroAt17:
    lda.w wBattleEventByte
    cmp.b #$00
    bra CrossAxisContactZeroAt20
CrossAxisContactZeroAt1E:
    lda.b #$FF
CrossAxisContactZeroAt20:
    rts
CrossAxisContactZeroEnd:
.ENDS

; Initialize both side fields from F4A3. For member 02 in front,
; move placement zero to the reserve and close the slot gap.
.BANK 62 SLOT 0
.ORG $C6BF
.SECTION "PrepareBattleMode12" FORCE
PrepareBattleMode12:
    lda.w wBattleMode
    cmp.b #$12
    bne PrepareBattleMode12At7B
    lda.b #$00
    sta.w $1424
    lda.w wBattleOutcomePair
    and.b #$0F
    sta.w $1425
    sta.w $1426
    lda.b #$01
    sta.w $1429
    sta.w $1428
    stz.w $142C
    stz.w $142B
    lda.w wPartyMembers
    cmp.b #$02
    bne PrepareBattleMode12At7B
    lda.w wPartyCount
    cmp.b #$01
    bne PrepareBattleMode12At39
    jsl.l ChooseDefaultBattleFormation
    bra PrepareBattleMode12At7B
PrepareBattleMode12At39:
    lda.w wBattlePlacement
    sta.b battleWorkA
    lda.b #$05
    sta.w wBattlePlacement
    ldx.w #$0001
    lda.w wPartyCount
    dec a
PrepareBattleMode12Loop4A:
    pha
    lda.w wBattlePlacement,x
    cmp.b #$FF
    beq PrepareBattleMode12At64
    cmp.b #$05
    bne PrepareBattleMode12At5C
    lda.w wPartyCount
    dec a
    bra PrepareBattleMode12At60
PrepareBattleMode12At5C:
    cmp.b battleWorkA
    bcc PrepareBattleMode12At64
PrepareBattleMode12At60:
    dec a
    sta.w wBattlePlacement,x
PrepareBattleMode12At64:
    inx
    pla
    dec a
    bne PrepareBattleMode12Loop4A
    lda.b $24
    ora.b #$02
    sta.b $24
    jsl.l CountBattlePlacement
    jsl.l SetBattleFormationMode
    jsl.l ChooseDefaultBattleFormation
PrepareBattleMode12At7B:
    rtl
PrepareBattleMode12End:
.ENDS

; Pad through slot five with FF. Any nonreserve placement above
; the last party index rebuilds the active prefix as identity.
.BANK 62 SLOT 0
.ORG $C73B
.SECTION "NormalizeBattlePlacement" FORCE
NormalizeBattlePlacement:
    lda.b #$06
    cmp.w wPartyCount
    beq NormalizeBattlePlacementAt19
    sec
    sbc.w wPartyCount
    ldx.w #$0005
NormalizeBattlePlacementLoop0E:
    pha
    lda.b #$FF
    sta.w wBattlePlacement,x
    dex
    pla
    dec a
    bne NormalizeBattlePlacementLoop0E
NormalizeBattlePlacementAt19:
    lda.w wPartyCount
    dec a
    sta.b battleWorkA
    ldx.w #$0000
NormalizeBattlePlacementLoop22:
    lda.w wBattlePlacement,x
    cmp.b #$FF
    beq NormalizeBattlePlacementAt43
    cmp.b #$05
    beq NormalizeBattlePlacementAt43
    cmp.b battleWorkA
    beq NormalizeBattlePlacementAt43
    bcc NormalizeBattlePlacementAt43
    ldx.w #$0000
    txa
NormalizeBattlePlacementLoop37:
    sta.w wBattlePlacement,x
    inx
    inc a
    cmp.w wPartyCount
    bne NormalizeBattlePlacementLoop37
    bra NormalizeBattlePlacementAt49
NormalizeBattlePlacementAt43:
    inx
    cpx.w #$0006
    bne NormalizeBattlePlacementLoop22
NormalizeBattlePlacementAt49:
    rtl
NormalizeBattlePlacementEnd:
.ENDS

; Find member placed in slot five. Keep its index in 33, its
; battle pointer in BA and exclude it from the active count.
.BANK 62 SLOT 0
.ORG $C785
.SECTION "CountBattlePlacement" FORCE
CountBattlePlacement:
    lda.b #$00
    sta.b battleWorkA
    ldx.w #$0000
CountBattlePlacementLoop07:
    lda.w wBattlePlacement,x
    cmp.b #$FF
    beq CountBattlePlacementAt1B
    cmp.b #$05
    beq CountBattlePlacementAt2A
    inx
    inc.b battleWorkA
    lda.b battleWorkA
    cmp.b #$06
    bne CountBattlePlacementLoop07
CountBattlePlacementAt1B:
    lda.b #$FF
    sta.b battleReserveIndex
    lda.b battleFlags
    ora.b #$40
    sta.b battleFlags
    lda.w wPartyCount
    bra CountBattlePlacementAt4C
CountBattlePlacementAt2A:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #wBattleParty
    sta.b battleSubject
    sep #$20
    lda.b battleWorkA
    sta.b battleReserveIndex
    lda.b battleFlags
    and.b #$BF
    sta.b battleFlags
    lda.w wPartyCount
    dec a
CountBattlePlacementAt4C:
    sta.b battlePartySize
    sta.b battlePartyEligible
    sta.b battlePartyInitial
    rtl
CountBattlePlacementEnd:
.ENDS

; Leading placement five with more than one member clears F329.
; For a lone member repair the placement and select mode one.
.BANK 62 SLOT 0
.ORG $C7D8
.SECTION "SetBattleFormationMode" FORCE
SetBattleFormationMode:
    lda.w wBattlePlacement
    cmp.b #$05
    bne SetBattleFormationModeAt19
    lda.w wPartyCount
    cmp.b #$01
    beq SetBattleFormationModeAt14
    bcc SetBattleFormationModeAt14
    lda.b #$00
    bra SetBattleFormationModeAt1B
SetBattleFormationModeAt14:
    lda.b #$00
    sta.w wBattlePlacement
SetBattleFormationModeAt19:
    lda.b #$01
SetBattleFormationModeAt1B:
    sta.w wBattleFormation
    rtl
SetBattleFormationModeEnd:
.ENDS

; Use active size minus one to select one of five D7 entries.
.BANK 62 SLOT 0
.ORG $C7F7
.SECTION "ChooseDefaultBattleFormation" FORCE
ChooseDefaultBattleFormation:
    lda.b #$00
    xba
    lda.b battlePartySize
    dec a
    tax
    lda.l $D7E5DE,x
    sta.b battleFormation
    sta.w wBattleSetupFormation
    rtl
ChooseDefaultBattleFormationEnd:
.ENDS

; Request bit 04 forces backdrop 45 and formation 0F.
; Save the old formation at 1901.
.BANK 62 SLOT 0
.ORG $C808
.SECTION "ApplyBackdropOverride" FORCE
ApplyBackdropOverride:
    lda.w wBattleRequest
    bit.b #$04
    beq ApplyBackdropOverrideAt1B
    lda.b #$45
    sta.w wBattleBackdrop
    lda.b #$01
    lda.w wBattleSetupFormation
    sta.w wBattleFormerFormation
    lda.b #$0F
    sta.b battleFormation
    sta.w wBattleSetupFormation
ApplyBackdropOverrideAt1B:
    rtl
ApplyBackdropOverrideEnd:
.ENDS
