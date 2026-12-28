; Mask eleven flag bytes via FE:D37A. Fill the command and
; initiative region with FF through 164A.
.BANK 62 SLOT 0
.ORG $D352
.SECTION "ResetBattleRound" FORCE
ResetBattleRound:
    stz.b $55
    stz.w $1427
    ldx.w #$0000
ResetBattleRoundLoop08:
    lda.b battleFlags,x
    and.l BattleRoundMasks,x
    sta.b battleFlags,x
    inx
    cpx.w #$000B
    bne ResetBattleRoundLoop08
    lda.b #$FF
    sta.b $54
    ldx.w #$0000
    ldy.w #$010E
ResetBattleRoundLoop20:
    sta.w wBattleCommands,x
    inx
    dey
    bne ResetBattleRoundLoop20
    rtl
ResetBattleRoundEnd:
.ENDS

; Mask 08 of actor +06 disallows command IDs 0D and above.
.BANK 62 SLOT 0
.ORG $D385
.SECTION "TestCommandRestriction" FORCE
TestCommandRestriction:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$08
    beq TestCommandRestrictionAt16
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$0D
    bcc TestCommandRestrictionAt16
    lda.b #$FF
    bra TestCommandRestrictionAt18
TestCommandRestrictionAt16:
    lda.b #$00
TestCommandRestrictionAt18:
    rtl
TestCommandRestrictionEnd:
.ENDS

; For command FB return the lead status or low four bits at +06.
.BANK 62 SLOT 0
.ORG $D39E
.SECTION "CheckLeadStatusCommand" FORCE
CheckLeadStatusCommand:
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$FB
    bne CheckLeadStatusCommandAt15
    lda.w $2285
    bne CheckLeadStatusCommandAt17
    lda.w $2286
    bit.b #$0F
    bra CheckLeadStatusCommandAt17
CheckLeadStatusCommandAt15:
    lda.b #$00
CheckLeadStatusCommandAt17:
    rtl
CheckLeadStatusCommandEnd:
.ENDS

; Test +07 mask 84 first, otherwise return actor +05.
.BANK 62 SLOT 0
.ORG $D3B6
.SECTION "TestBattleActorState" FORCE
TestBattleActorState:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne TestBattleActorStateAt0E
    ldy.w #$0005
    lda (battleActor),y
TestBattleActorStateAt0E:
    rtl
TestBattleActorStateEnd:
.ENDS

; Test encounter bit 0040 and round one.
.BANK 62 SLOT 0
.ORG $D3C5
.SECTION "CheckFirstRoundFlag" FORCE
CheckFirstRoundFlag:
    rep #$20
    lda.b battleEncounterFlags
    bit.w #$0040
    sep #$20
    beq CheckFirstRoundFlagAt15
    lda.b battleRound
    cmp.b #$01
    bne CheckFirstRoundFlagAt15
    lda.b #$FF
    bra CheckFirstRoundFlagAt17
CheckFirstRoundFlagAt15:
    lda.b #$00
CheckFirstRoundFlagAt17:
    rtl
CheckFirstRoundFlagEnd:
.ENDS

; Write the two cursor bytes for input index 28.
.BANK 62 SLOT 0
.ORG $D3DD
.SECTION "SaveBattleCursorPair" FORCE
SaveBattleCursorPair:
    lda.b battleInputIndex
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.b $29
    sta.w wBattleInputHistory,x
    lda.b $2A
    sta.w $140F,x
    rtl
SaveBattleCursorPairEnd:
.ENDS

; Six by six combinations via FE:947B. Select the stronger
; participant for each school and score the possible pairs.
.BANK 62 SLOT 0
.ORG $D3F3
.SECTION "GatherCombinedArts" FORCE
GatherCombinedArts:
    ldx.b battleCommand
    phx
    ldx.w #$947B
    stx.b battleData
    lda.b #$FE
    sta.b battleDataBank
    ldx.w #$0000
    lda.b #$FF
GatherCombinedArtsLoop11:
    sta.w wBattlePairScores,x
    inx
    cpx.w #$000E
    bne GatherCombinedArtsLoop11
    stz.w wBattlePairCount
    ldy.w #$002A
    sty.b $A4
GatherCombinedArtsLoop22:
    phy
    jsr.w OrderBattlePartners
    beq GatherCombinedArtsAt2B
    jsr.w ScoreCombinedArts
GatherCombinedArtsAt2B:
    rep #$20
    lda.b battleData
    clc
    adc.w #$000C
    sta.b battleData
    sep #$20
    ply
    iny
    sty.b $A4
    cpy.w #$0030
    bne GatherCombinedArtsLoop22
    lda.w wBattlePairCount
    beq GatherCombinedArtsAt58
    lda.b #$5C
    sta.w wBattlePairLimit
    jsr.w ChooseCombinedArt
    lda.b #$60
    sta.w wBattlePairLimit
    jsr.w ChooseCombinedArt
    jsr.w AppendCombinedArts
GatherCombinedArtsAt58:
    plx
    stx.b battleCommand
    rtl
GatherCombinedArtsEnd:
.ENDS

; Append up to two nonempty choices to the counted list at A2.
.BANK 62 SLOT 0
.ORG $D44F
.SECTION "AppendCombinedArts" FORCE
AppendCombinedArts:
    ldx.w #$0000
AppendCombinedArtsLoop03:
    lda.w wBattlePairPicks,x
    cmp.b #$FF
    beq AppendCombinedArtsAt23
    lda.b #$00
    xba
    ldy.w #$0000
    lda (battleSlot),y
    clc
    adc.b #$01
    tay
    lda.w wBattlePairPicks,x
    sta (battleSlot),y
    ldy.w #$0000
    lda (battleSlot),y
    inc a
    sta (battleSlot),y
AppendCombinedArtsAt23:
    inx
    cpx.w #$0002
    bne AppendCombinedArtsLoop03
    rts
AppendCombinedArtsEnd:
.ENDS

; For IDs below 5C or in 5C..5F, retain the first highest
; strictly positive score.
.BANK 62 SLOT 0
.ORG $D479
.SECTION "ChooseCombinedArt" FORCE
ChooseCombinedArt:
    stz.b battleWorkA
    ldx.w #$0000
ChooseCombinedArtLoop05:
    lda.w wBattlePairScores,x
    cmp.b #$FF
    beq ChooseCombinedArtAt41
    cmp.w wBattlePairLimit
    bcs ChooseCombinedArtAt41
    sta.b battleWorkB
    lda.w wBattlePairLimit
    cmp.b #$60
    bne ChooseCombinedArtAt20
    lda.b battleWorkB
    cmp.b #$5C
    bcc ChooseCombinedArtAt41
ChooseCombinedArtAt20:
    lda.w $0A03,x
    cmp.b battleWorkA
    beq ChooseCombinedArtAt41
    bcc ChooseCombinedArtAt41
    sta.b battleWorkA
    phx
    lda.w wBattlePairLimit
    cmp.b #$5C
    bne ChooseCombinedArtAt38
    ldx.w #$0000
    bra ChooseCombinedArtAt3B
ChooseCombinedArtAt38:
    ldx.w #$0001
ChooseCombinedArtAt3B:
    lda.b battleWorkB
    sta.w wBattlePairPicks,x
    plx
ChooseCombinedArtAt41:
    inx
    inx
    cpx.w #$000C
    bne ChooseCombinedArtLoop05
    rts
ChooseCombinedArtEnd:
.ENDS

; Each pair gives a partner level offset and an ID. Add the
; other member's level only for IDs below 5C.
.BANK 62 SLOT 0
.ORG $D4C2
.SECTION "ScoreCombinedArts" FORCE
ScoreCombinedArts:
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    ldy.b $A4
    lda (battleCommand),y
    sta.b battleWorkA
    lda.b #$06
ScoreCombinedArtsLoop0E:
    pha
    lda.b #$00
    xba
    ldy.w #$0000
    lda [battleData],y
    cmp.b #$FF
    beq ScoreCombinedArtsAt48
    tay
    lda (battleResult),y
    beq ScoreCombinedArtsAt48
    pha
    lda.w wBattlePairCount
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    ldy.w #$0001
    lda [battleData],y
    sta.w wBattlePairScores,x
    cmp.b #$5C
    bcs ScoreCombinedArtsAt3F
    pla
    clc
    adc.b battleWorkA
    bra ScoreCombinedArtsAt42
ScoreCombinedArtsAt3F:
    pla
    lda.b battleWorkA
ScoreCombinedArtsAt42:
    sta.w $0A03,x
    inc.w wBattlePairCount
ScoreCombinedArtsAt48:
    ldx.b battleData
    inx
    inx
    stx.b battleData
    pla
    dec a
    bne ScoreCombinedArtsLoop0E
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    rts
ScoreCombinedArtsEnd:
.ENDS

; Load the two pointers from 1447 and 1449. Put the higher
; level at offset A4 first and return that level.
.BANK 62 SLOT 0
.ORG $D51B
.SECTION "OrderBattlePartners" FORCE
OrderBattlePartners:
    ldx.w wBattleGroupSecond
    stx.b battleCommand
    ldx.w wBattleGroupThird
    stx.b battleResult
    ldy.b $A4
    lda (battleCommand),y
    sta.b battleWorkA
    lda (battleResult),y
    cmp.b battleWorkA
    beq OrderBattlePartnersAt2A
    bcc OrderBattlePartnersAt2A
    ldx.b battleCommand
    phx
    ldx.b battleResult
    phx
    plx
    stx.b battleCommand
    plx
    stx.b battleResult
    ldy.b $A4
    lda (battleCommand),y
    sta.b battleWorkA
OrderBattlePartnersAt2A:
    lda.b battleWorkA
    rts
OrderBattlePartnersEnd:
.ENDS

; Append FE after the count at A2.
.BANK 62 SLOT 0
.ORG $D548
.SECTION "AppendBattleFallback" FORCE
AppendBattleFallback:
    lda.b #$00
    xba
    ldy.w #$0000
    lda (battleSlot),y
    clc
    adc.b #$01
    tay
    lda.b #$FE
    sta (battleSlot),y
    ldy.w #$0000
    lda (battleSlot),y
    inc a
    sta (battleSlot),y
    rtl
AppendBattleFallbackEnd:
.ENDS

; Collect nonempty bag pairs with ID below eight in 14F8.
.BANK 62 SLOT 0
.ORG $D561
.SECTION "GatherBattleItems" FORCE
GatherBattleItems:
    ldx.w #$14F8
    stx.b battleSlot
    stz.b battleWorkA
    ldx.w #$0000
GatherBattleItemsLoop0A:
    lda.b #$00
    xba
    lda.w wBagCount,x
    beq GatherBattleItemsAt2C
    lda.w wBagItem,x
    cmp.b #$08
    bcs GatherBattleItemsAt2C
    pha
    lda.b battleWorkA
    asl a
    clc
    adc.b #$01
    tay
    pla
    sta (battleSlot),y
    iny
    lda.w wBagCount,x
    sta (battleSlot),y
    inc.b battleWorkA
GatherBattleItemsAt2C:
    inx
    inx
    cpx.w #$0040
    bne GatherBattleItemsLoop0A
    ldy.w #$0000
    lda.b battleWorkA
    sta (battleSlot),y
    rtl
GatherBattleItemsEnd:
.ENDS

; Copy FE:3173 entries starting at actor +37, preserving gaps.
.BANK 62 SLOT 0
.ORG $D59C
.SECTION "ListBattleTechniques" FORCE
ListBattleTechniques:
    ldx.b battleResult
    phx
    ldx.w #$14D5
    stx.b battleSlot
    stz.b battleWorkA
    lda.l $FE3173
    clc
    adc.b #$37
    sta.b battleResult
    stz.b $A1
    ldy.w #$0037
ListBattleTechniquesLoop18:
    phy
    lda (battleActor),y
    sta.b battleWorkB
    lda.b #$00
    xba
    lda.b battleWorkA
    clc
    adc.b #$01
    tay
    lda.b battleWorkB
    sta (battleSlot),y
    inc.b battleWorkA
    ply
    iny
    cpy.b battleResult
    bne ListBattleTechniquesLoop18
    ldy.w #$0000
    lda.b battleWorkA
    sta (battleSlot),y
    plx
    stx.b battleResult
    rtl
ListBattleTechniquesEnd:
.ENDS

; Always offer 2E and add 2D in formation 0D.
.BANK 62 SLOT 0
.ORG $D5D9
.SECTION "ListFormationCommands" FORCE
ListFormationCommands:
    lda.b #$01
    sta.w wBattleArts
    lda.b #$2E
    sta.w $14D6
    lda.b battleFormation
    and.b #$7F
    cmp.b #$0D
    bne ListFormationCommandsAt1A
    inc.w wBattleArts
    lda.b #$2D
    sta.w $14D7
ListFormationCommandsAt1A:
    rtl
ListFormationCommandsEnd:
.ENDS

; Match each of eight equipped slots against the FE:37FF list
; at X with count 83. Append through A2 using 82 as count.
.BANK 62 SLOT 0
.ORG $D5F4
.SECTION "FilterBattleTechniques" FORCE
FilterBattleTechniques:
    stx.b $A8
    ldy.w #$0037
FilterBattleTechniquesLoop05:
    phy
    lda (battleActor),y
    cmp.b #$FF
    beq FilterBattleTechniquesAt32
    sta.b battleWorkC
    lda.b battleWorkB
    sta.b battleWorkD
    ldx.b $A8
FilterBattleTechniquesLoop14:
    lda.l romArtCategories,x
    cmp.b battleWorkC
    bne FilterBattleTechniquesAt2D
    lda.b #$00
    xba
    lda.b battleWorkA
    clc
    adc.b #$01
    tay
    lda.b battleWorkC
    sta (battleSlot),y
    inc.b battleWorkA
    bra FilterBattleTechniquesAt32
FilterBattleTechniquesAt2D:
    inx
    dec.b battleWorkD
    bne FilterBattleTechniquesLoop14
FilterBattleTechniquesAt32:
    ply
    iny
    cpy.w #$003F
    bne FilterBattleTechniquesLoop05
    rtl
FilterBattleTechniquesEnd:
.ENDS

; Seed list with zero, append matches against FE:3801.
.BANK 62 SLOT 0
.ORG $D62E
.SECTION "ListBasicTechniques" FORCE
ListBasicTechniques:
    ldx.w #$14D5
    stx.b battleSlot
    ldy.w #$0000
    lda.b #$01
    sta (battleSlot),y
    sta.b battleWorkA
    ldy.w #$0001
    lda.b #$00
    sta (battleSlot),y
    ldy.w #$0037
ListBasicTechniquesLoop18:
    phy
    lda (battleActor),y
    cmp.b #$FF
    beq ListBasicTechniquesAt4A
    sta.b battleWorkB
    lda.l romArtCategories+$1
    sta.b battleWorkC
    ldx.w #$0000
ListBasicTechniquesLoop2A:
    lda.l $FE3801,x
    cmp.b battleWorkB
    bne ListBasicTechniquesAt43
    lda.b #$00
    xba
    lda.b battleWorkA
    clc
    adc.b #$01
    tay
    lda.b battleWorkB
    sta (battleSlot),y
    inc.b battleWorkA
    bra ListBasicTechniquesAt4A
ListBasicTechniquesAt43:
    inx
    dec.b battleWorkC
    bne ListBasicTechniquesLoop2A
    bra ListBasicTechniquesAt4A
ListBasicTechniquesAt4A:
    ply
    iny
    cpy.w #$003F
    bne ListBasicTechniquesLoop18
    ldy.w #$0000
    lda.b battleWorkA
    sta (battleSlot),y
    rtl
ListBasicTechniquesEnd:
.ENDS

; Begin with the six standard schools, then append equipped
; spells other than the six standard IDs.
.BANK 62 SLOT 0
.ORG $D687
.SECTION "ListBattleSpells" FORCE
ListBattleSpells:
    ldx.w #$14E1
    stx.b battleSlot
    stz.b battleWorkA
    jsr.w AppendBattleSchools
    ldy.w #$003F
ListBattleSpellsLoop0D:
    phy
    lda (battleActor),y
    cmp.b #$FF
    beq ListBattleSpellsAt2A
    sta.b battleWorkB
    jsr.w IsBattleSchool
    bne ListBattleSpellsAt2A
    lda.b #$00
    xba
    lda.b battleWorkA
    clc
    adc.b #$01
    tay
    lda.b battleWorkB
    sta (battleSlot),y
    inc.b battleWorkA
ListBattleSpellsAt2A:
    ply
    iny
    cpy.w #$0047
    bne ListBattleSpellsLoop0D
    ldy.w #$0000
    lda.b battleWorkA
    sta (battleSlot),y
    rtl
ListBattleSpellsEnd:
.ENDS

; Visit +58 MSB first and map active bits through D7:E5B2.
.BANK 62 SLOT 0
.ORG $D6C0
.SECTION "AppendBattleSchools" FORCE
AppendBattleSchools:
    ldy.w #$0058
    lda (battleActor),y
    beq AppendBattleSchoolsAt27
    sta.b battleWorkB
    ldx.w #$0000
AppendBattleSchoolsLoop0C:
    asl.b battleWorkB
    bcc AppendBattleSchoolsAt21
    lda.b #$00
    xba
    lda.b battleWorkA
    clc
    adc.b #$01
    tay
    lda.l romSpellOrders,x
    sta (battleSlot),y
    inc.b battleWorkA
AppendBattleSchoolsAt21:
    inx
    cpx.w #$0006
    bne AppendBattleSchoolsLoop0C
AppendBattleSchoolsAt27:
    rts
AppendBattleSchoolsEnd:
.ENDS

; Compare current spell with the six standard entries.
.BANK 62 SLOT 0
.ORG $D6E8
.SECTION "IsBattleSchool" FORCE
IsBattleSchool:
    ldx.w #$0000
IsBattleSchoolLoop03:
    lda.l romSpellOrders,x
    cmp.b battleWorkB
    beq IsBattleSchoolAt15
    inx
    cpx.w #$0006
    bne IsBattleSchoolLoop03
    lda.b #$00
    bra IsBattleSchoolAt17
IsBattleSchoolAt15:
    lda.b #$FF
IsBattleSchoolAt17:
    rts
IsBattleSchoolEnd:
.ENDS

; Zero 109 bytes at 14A5.
.BANK 62 SLOT 0
.ORG $D700
.SECTION "ClearBattleChoiceWork" FORCE
ClearBattleChoiceWork:
    ldy.w #$006D
    ldx.w #$0000
    txa
ClearBattleChoiceWorkLoop07:
    sta.w $14A5,x
    inx
    dey
    bne ClearBattleChoiceWorkLoop07
    rtl
ClearBattleChoiceWorkEnd:
.ENDS

; Return 00 when the counter is zero, FF otherwise.
.BANK 62 SLOT 0
.ORG $D70F
.SECTION "TestBattleLock" FORCE
TestBattleLock:
    lda.b battleLockTurns
    beq TestBattleLockAt06
    lda.b #$FF
TestBattleLockAt06:
    rtl
TestBattleLockEnd:
.ENDS

; Double A only on round one with advantage zero.
.BANK 62 SLOT 0
.ORG $D716
.SECTION "ApplyOpeningAdvantage" FORCE
ApplyOpeningAdvantage:
    sta.b battleWorkA
    lda.b battleRound
    cmp.b #$01
    bne ApplyOpeningAdvantageAt10
    lda.b battleAdvantage
    cmp.b #$00
    bne ApplyOpeningAdvantageAt10
    asl.b battleWorkA
ApplyOpeningAdvantageAt10:
    lda.b battleWorkA
    rtl
ApplyOpeningAdvantageEnd:
.ENDS

; Set bit 40 in +07 when command byte five masked to seven bits
; is 0B. Advance by fifteen command bytes and 128 actor bytes.
.BANK 62 SLOT 0
.ORG $D729
.SECTION "MarkDefendingActors" FORCE
MarkDefendingActors:
    ldx.w #$153D
    stx.b battleCommand
    ldx.w #$2280
    stx.b battleActor
    lda.b battlePartySize
MarkDefendingActorsLoop0C:
    pha
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$7F
    cmp.b #$0B
    bne MarkDefendingActorsAt21
    ldy.w #$0007
    lda (battleActor),y
    ora.b #$40
    sta (battleActor),y
MarkDefendingActorsAt21:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne MarkDefendingActorsLoop0C
    rtl
MarkDefendingActorsEnd:
.ENDS
