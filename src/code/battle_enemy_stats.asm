; Walk parallel arrays of actor records, nine-byte bounds and XY pairs.
; FE snapshots the result after equipment and stat processing.
.BANK 2 SLOT 0
.ORG $1976
.SECTION "InitializeEnemyActors" FORCE
InitializeEnemyActors:
    ldx.w #$1681
    stx.b battleRangeStart
    ldx.w #$2000
    stx.b battleActor
    lda.b battleEnemyCount
InitializeEnemyActorsLoop0C:
    pha
    jsr.w LocateEnemyTemplate
    jsr.w ExpandEnemyTemplate
    jsl.l ComputeBattleWeaponMask
    jsl.l ComputeBattleSchoolMask
    jsr.w ApplyBattleArmor
    jsl.l FindBattleGuard
    jsl.l SnapshotBattleValues
    jsl.l BuildEnemyBounds
    rep #$20
    lda.b battleRangeStart
    clc
    adc.w #$0009
    sta.b battleRangeStart
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    inc.b battleData
    inc.b battleData
    sep #$20
    pla
    dec a
    bne InitializeEnemyActorsLoop0C
    rts
InitializeEnemyActorsEnd:
.ENDS

; Expand the 25-byte record into battle attributes, levels, gear,
; resistances and starting resources. Clear temporary status fields.
.BANK 2 SLOT 0
.ORG $19BD
.SECTION "ExpandEnemyTemplate" FORCE
ExpandEnemyTemplate:
    jsr.w ScaleEnemyHP
ExpandEnemyAttributes:
    lda.b #$01
    ldy.w #$0019
    sta (battleActor),y
    ldy.w #$0018
    sta (battleActor),y
    ldy.w #$0000
    lda [battleNamePtr],y
    ldy.w #$0003
    sta (battleActor),y
    ldy.w #$0001
    lda [battleNamePtr],y
    ldy.w #$0004
    sta (battleActor),y
    ldy.w #$0006
    lda [battleNamePtr],y
    ldy.w #$001E
    sta (battleActor),y
    ldy.w #$000A
    lda [battleNamePtr],y
    ldy.w #$0022
    sta (battleActor),y
    ldy.w #$000C
    lda [battleNamePtr],y
    ldy.w #$0024
    sta (battleActor),y
    ldy.w #$0009
    lda [battleNamePtr],y
    ldy.w #$0021
    sta (battleActor),y
    ldy.w #$000B
    lda [battleNamePtr],y
    ldy.w #$0023
    sta (battleActor),y
    ldy.w #$0007
    lda [battleNamePtr],y
    ldy.w #$001F
    sta (battleActor),y
    ldy.w #$0008
    lda [battleNamePtr],y
    ldy.w #$0020
    sta (battleActor),y
    ldy.w #$000D
    lda [battleNamePtr],y
    ldy.w #$0025
    sta (battleActor),y
    ldy.w #$0026
    sta (battleActor),y
    ldy.w #$0027
    sta (battleActor),y
    ldy.w #$0028
    sta (battleActor),y
    ldy.w #$0029
    sta (battleActor),y
    ldy.w #$0030
    sta (battleActor),y
    ldy.w #$000E
    lda [battleNamePtr],y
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
    ldy.w #$0018
    lda [battleNamePtr],y
    ldy.w #$004F
    sta (battleActor),y
    ldy.w #$0013
    lda [battleNamePtr],y
    ldy.w #$0047
    sta (battleActor),y
    ldy.w #$0014
    lda [battleNamePtr],y
    ldy.w #$0048
    sta (battleActor),y
    ldy.w #$0015
    lda [battleNamePtr],y
    ldy.w #$0049
    sta (battleActor),y
    ldy.w #$0016
    lda [battleNamePtr],y
    ldy.w #$004B
    sta (battleActor),y
    ldy.w #$0017
    lda [battleNamePtr],y
    ldy.w #$004C
    sta (battleActor),y
    lda.b #$FF
    ldy.w #$004A
    sta (battleActor),y
    ldy.w #$004D
    sta (battleActor),y
    ldy.w #$004E
    sta (battleActor),y
    ldy.w #$000F
    lda [battleNamePtr],y
    ldy.w #$0032
    sta (battleActor),y
    ldy.w #$0010
    lda [battleNamePtr],y
    ldy.w #$0033
    sta (battleActor),y
    lda.b #$00
    ldy.w #$0005
    sta (battleActor),y
    ldy.w #$0006
    sta (battleActor),y
    ldy.w #$0008
    sta (battleActor),y
    ldy.w #$0009
    sta (battleActor),y
    ldy.w #$000A
    sta (battleActor),y
    ldy.w #$0002
    lda [battleNamePtr],y
    ldy.w #$0007
    sta (battleActor),y
    ldy.w #$0003
    lda [battleNamePtr],y
    ldy.w #$000B
    sta (battleActor),y
    lda.w wBattleRequest
    bit.b #$02
    beq ExpandEnemyTemplateAt14A
    lda.b #$1F
    sta (battleActor),y
ExpandEnemyTemplateAt14A:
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
    ldy.w #$0036
    sta (battleActor),y
    rep #$20
    lda.w #$0000
    ldy.w #$0034
    sta (battleActor),y
    sep #$20
    ldy.w #$0057
    sta (battleActor),y
    ldy.w #$0058
    sta (battleActor),y
    lda.b battleWorkA
    pha
    ldx.b battleRangeStart
    phx
    ldx.b battleRangeEnd
    phx
    ldy.w #$0011
    lda [battleNamePtr],y
    sta.b battleWorkA
    ldy.w #$0037
    sty.b battleRangeStart
    jsl.l CopyBattleProfile
    ldy.w #$0012
    lda [battleNamePtr],y
    sta.b battleWorkA
    ldy.w #$003F
    sty.b battleRangeStart
    jsl.l CopyBattleProfile
    ldy.w #$0025
    sty.b battleRangeStart
    ldy.w #$002A
    sty.b battleRangeEnd
    jsl.l CalculateLevelCapacity
    ldy.w #$001B
    sta (battleActor),y
    ldy.w #$001A
    sta (battleActor),y
    ldy.w #$002A
    sty.b battleRangeStart
    ldy.w #$0030
    sty.b battleRangeEnd
    jsl.l CalculateLevelCapacity
    ldy.w #$001D
    sta (battleActor),y
    ldy.w #$001C
    sta (battleActor),y
    plx
    stx.b battleRangeEnd
    plx
    stx.b battleRangeStart
    pla
    sta.b battleWorkA
    rts
ExpandEnemyTemplateEnd:
.ENDS

; Flag 0100 adds a progress term before multiplying by either the lead
; or companion scale. Overflow saturates current and maximum HP at FFFF.
.BANK 2 SLOT 0
.ORG $1BAF
.SECTION "ScaleEnemyHP" FORCE
ScaleEnemyHP:
    rep #$20
    ldy.w #$0004
    lda [battleNamePtr],y
    ldy.w #$0016
    sta (battleActor),y
    lda.b battleEncounterFlags
    bit.w #$0100
    beq ScaleEnemyHPAt3E
    ldy.w #$0016
    lda (battleActor),y
    jsr.w ShiftBattleRightFive
    sta.b battleDividend
    sep #$20
    lda.w wGrowthProgress
    jsr.w ShiftBattleRightThree
    sta.b battleDivisor
    stz.b $C7
    jsr.w MultiplyBattleWords
    rep #$20
    lda.b battleRemainder
    bne ScaleEnemyHPAt67
    ldy.w #$0016
    lda (battleActor),y
    clc
    adc.b battleQuotient
    bcs ScaleEnemyHPAt67
    sta (battleActor),y
ScaleEnemyHPAt3E:
    sep #$20
    ldx.b battleActor
    cpx.w #$2000
    bne ScaleEnemyHPAt4C
    lda.w wBattleLeadScale
    bra ScaleEnemyHPAt4F
ScaleEnemyHPAt4C:
    lda.w wBattleOtherScale
ScaleEnemyHPAt4F:
    sta.b battleDividend
    stz.b $C5
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleRemainder
    bne ScaleEnemyHPAt67
    lda.b battleQuotient
    bra ScaleEnemyHPAt6A
ScaleEnemyHPAt67:
    lda.w #$FFFF
ScaleEnemyHPAt6A:
    ldy.w #$0016
    sta (battleActor),y
    ldy.w #$0014
    sta (battleActor),y
    sep #$20
    rts
ScaleEnemyHPEnd:
.ENDS

; Start with the low map nibble. Active subjects can reduce it
; by two random terms derived from attributes and level.
.BANK 2 SLOT 0
.ORG $1C26
.SECTION "ComputeBattleMapPenalty" FORCE
ComputeBattleMapPenalty:
    lda.w wBattleMapFlags
    and.b #$0F
    sta.b battleWorkB
    lda.b battleFlags
    bit.b #$40
    bne ComputeBattleMapPenaltyAt16
    ldy.w #$0007
    lda (battleSubject),y
    bit.b #$80
    beq ComputeBattleMapPenaltyAt1A
ComputeBattleMapPenaltyAt16:
    lda.b battleWorkB
    bra ComputeBattleMapPenaltyAt59
ComputeBattleMapPenaltyAt1A:
    lda.b #$01
    sta.b battleRandomLow
    ldy.w #$0023
    lda (battleSubject),y
    sta.b battleRandomHigh
    ldy.w #$0024
    lda (battleSubject),y
    asl a
    clc
    adc.b battleRandomHigh
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    jsr.w ShiftBattleRightFour
    sta.b battleWorkA
    ldy.w #$0030
    lda (battleSubject),y
    lsr a
    sta.b battleRandomLow
    jsr.w BattleSqrtByte
    lda.b battleRandomLow
    clc
    adc.b battleWorkA
    sta.b battleWorkA
    lda.b battleWorkB
    cmp.b battleWorkA
    bcs ComputeBattleMapPenaltyAt56
    lda.b #$00
    bra ComputeBattleMapPenaltyAt59
ComputeBattleMapPenaltyAt56:
    sec
    sbc.b battleWorkA
ComputeBattleMapPenaltyAt59:
    sta.b battleMapPenalty
    rts
ComputeBattleMapPenaltyEnd:
.ENDS

; Offset FF disables the initial OR mask. Offset five selects timer 0C
; and other offsets select timer 0D.
.BANK 2 SLOT 0
.ORG $1C82
.SECTION "SetOpeningEnemyCondition" FORCE
SetOpeningEnemyCondition:
    lda.b #$00
    xba
    lda.w wBattleConditionOffset
    cmp.b #$FF
    beq SetOpeningEnemyConditionAt2D
    tax
    lda.w wBattleEnemies,x
    ora.w wBattleConditionBits
    sta.w wBattleEnemies,x
    cpx.w #$0005
    bne SetOpeningEnemyConditionAt1E
    ldy.w #$000C
    bra SetOpeningEnemyConditionAt21
SetOpeningEnemyConditionAt1E:
    ldy.w #$000D
SetOpeningEnemyConditionAt21:
    sty.b battleSlot
    ldx.w #$2000
    stx.b battleTarget
    stz.b battleProficiency
    jsr.w ExtendConditionTimer
SetOpeningEnemyConditionAt2D:
    rts
SetOpeningEnemyConditionEnd:
.ENDS

; Modify bounds or the C1 lists in modes 0A, 0B, 0C and 0E.
.BANK 2 SLOT 0
.ORG $1CB0
.SECTION "AdjustScenarioSprites" FORCE
AdjustScenarioSprites:
    lda.w wBattleMode
    cmp.b #$0A
    bne AdjustScenarioSpritesAt0C
    jsr.w InstallExtraEnemyBounds
    bra AdjustScenarioSpritesAt25
AdjustScenarioSpritesAt0C:
    cmp.b #$0B
    bne AdjustScenarioSpritesAt15
    jsr.w ShowGuestAsEnemy
    bra AdjustScenarioSpritesAt25
AdjustScenarioSpritesAt15:
    cmp.b #$0C
    bne AdjustScenarioSpritesAt1E
    jsr.w MoveLastSpriteToEnemies
    bra AdjustScenarioSpritesAt25
AdjustScenarioSpritesAt1E:
    cmp.b #$0E
    bne AdjustScenarioSpritesAt25
    jsr.w PadEnemyWave
AdjustScenarioSpritesAt25:
    rts
AdjustScenarioSpritesEnd:
.ENDS

; Back up the first rectangle and populate eight single-cell slots.
.BANK 2 SLOT 0
.ORG $1CD6
.SECTION "InstallExtraEnemyBounds" FORCE
InstallExtraEnemyBounds:
    lda.b #$01
    sta.w wBattlePacketActor
    ldx.w #$1681
    stx.b battleRangeStart
    rep #$20
    ldy.w #$16C9
    lda.w #$0008
    mvn $7E,$7E
    sep #$20
    ldx.w #$2080
    stx.b battleActor
    ldx.w #$925B
    stx.b battleData
    lda.b #$FE
    sta.b battleDataBank
    lda.b #$08
InstallExtraEnemyBoundsLoop27:
    pha
    jsl.l BuildEnemyBounds
    ldy.w #$0000
    lda.b #$81
    sta (battleRangeStart),y
    lda.b #$01
    ldy.w #$0007
    sta (battleRangeStart),y
    ldy.w #$0008
    sta (battleRangeStart),y
    rep #$20
    lda.b battleRangeStart
    clc
    adc.w #$0009
    sta.b battleRangeStart
    inc.b battleData
    inc.b battleData
    sep #$20
    pla
    dec a
    bne InstallExtraEnemyBoundsLoop27
    rts
InstallExtraEnemyBoundsEnd:
.ENDS

; The second party member appears as the second enemy sprite.
.BANK 2 SLOT 0
.ORG $1D2A
.SECTION "ShowGuestAsEnemy" FORCE
ShowGuestAsEnemy:
    lda.b #$01
    sta.w wBattlePartySprites
    lda.b #$02
    sta.w wBattlePacketActor
    ldx.w #$1654
    stx.b battleRangeStart
    ldx.w #$0F08
    stx.b battleRangeEnd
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
    rts
ShowGuestAsEnemyEnd:
.ENDS

; Decrement the party count and append the last member after the enemies.
.BANK 2 SLOT 0
.ORG $1D61
.SECTION "MoveLastSpriteToEnemies" FORCE
MoveLastSpriteToEnemies:
    dec.w wBattlePartySprites
    inc.w wBattlePacketActor
    lda.b battlePartySize
    dec a
    sta.b battleBoundSlot
    jsr.w LocateActorWork
    ldx.w wBattleBoundPtr
    stx.b battleRangeStart
    lda.b battleEnemyCount
    sta.b battleRandomLow
    lda.b #$06
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$0F02
    sta.b battleRangeEnd
    sep #$20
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
    rts
MoveLastSpriteToEnemiesEnd:
.ENDS

; Fill the remainder of five slots with bit thirteen set and byte seven = 80.
.BANK 2 SLOT 0
.ORG $1DAE
.SECTION "PadEnemyWave" FORCE
PadEnemyWave:
    lda.b battleEnemyCount
    cmp.b #$05
    beq PadEnemyWaveAt45
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex128
    clc
    adc.w #$2000
    sta.b battleActor
    sep #$20
    lda.b #$05
    sec
    sbc.b battleEnemyCount
PadEnemyWaveLoop1B:
    pha
    rep #$20
    ldy.w #$0000
    lda (battleActor),y
    ora.w #$2000
    sta (battleActor),y
    sep #$20
    ldy.w #$0007
    lda.b #$80
    sta (battleActor),y
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne PadEnemyWaveLoop1B
    lda.b #$05
    sta.b battleEnemyCount
PadEnemyWaveAt45:
    rts
PadEnemyWaveEnd:
.ENDS
