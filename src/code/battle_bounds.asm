; Write a nine-byte record through 9E. Ordinary actors use
; three columns and four rows, the guest can use E6:E400 dimensions.
; Compute top and left from the inclusive lower corner at AA.
.BANK 62 SLOT 0
.ORG $CDCE
.SECTION "BuildPartyBounds" FORCE
BuildPartyBounds:
    lda.b battleWorkA
    cmp.b battlePartySize
    bcc BuildPartyBoundsAt22
    cmp.b #$05
    bne BuildPartyBoundsAt7B
    lda.w wBattleRequest
    bit.b #$0C
    beq BuildPartyBoundsAt19
    lda.b battleFlags
    bit.b #$40
    beq BuildPartyBoundsAt22
    bra BuildPartyBoundsAt7B
BuildPartyBoundsAt19:
    lda.w wBattleFormation
    cmp.b #$00
    beq BuildPartyBoundsAt62
    bra BuildPartyBoundsAt7B
BuildPartyBoundsAt22:
    ldy.w #$0000
    lda.b #$01
    sta (battleCommand),y
    rep #$20
    lda.w $0903
    bit.w #$0030
    sep #$20
    beq BuildPartyBoundsAt62
    lda.b battleWorkA
    cmp.w wBattleGuestSlot
    bne BuildPartyBoundsAt62
    rep #$20
    ldy.w #$0000
    lda (battleActor),y
    and.w #$1FFF
    ldy.w #$0001
    sta (battleCommand),y
    tax
    sep #$20
    lda.l romEnemyDimensions,x
    pha
    and.b #$0F
    asl a
    asl a
    sta.b battleWorkB
    pla
    and.b #$F0
    lsr a
    lsr a
    sta.b battleWorkC
    bra BuildPartyBoundsAt7B
BuildPartyBoundsAt62:
    ldy.w #$0001
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    ldy.w #$0001
    sta (battleCommand),y
    sep #$20
    lda.b #$03
    sta.b battleWorkB
    lda.b #$04
    sta.b battleWorkC
BuildPartyBoundsAt7B:
    ldy.w #$0007
    lda.b battleWorkB
    sta (battleCommand),y
    ldy.w #$0001
    lda [battleNamePtr],y
    ldy.w #$0006
    sta (battleCommand),y
    ldx.b battleActor
    cpx.w #$2500
    beq BuildPartyBoundsAtA4
    lda.w wBattleRequest
    bit.b #$0C
    beq BuildPartyBoundsAtA4
    ldy.w #$0006
    lda (battleCommand),y
    sec
    sbc.b #$08
    sta (battleCommand),y
BuildPartyBoundsAtA4:
    ldy.w #$0006
    lda (battleCommand),y
    sec
    sbc.b battleWorkB
    inc a
    ldy.w #$0004
    sta (battleCommand),y
    ldy.w #$0008
    lda.b battleWorkC
    sta (battleCommand),y
    ldy.w #$0000
    lda [battleNamePtr],y
    ldy.w #$0005
    sta (battleCommand),y
    sec
    sbc.b battleWorkC
    inc a
    ldy.w #$0003
    sta (battleCommand),y
    rtl
BuildPartyBoundsEnd:
.ENDS

; Convert 164B bounds to six-byte C1 entries starting at 0F42.
; Redirect the last entry to 2500 and 1678 for a reserve.
.BANK 62 SLOT 0
.ORG $CE9B
.SECTION "PublishPartySpriteList" FORCE
PublishPartySpriteList:
    ldx.w #$164B
    stx.b battleCommand
    ldx.w #$0F42
    stx.b battleResult
    ldx.w #$2280
    stx.b battleActor
    lda.w wPartyCount
    sta.w wBattlePartySprites
PublishPartySpriteListLoop15:
    pha
    rep #$20
    ldy.w #$0001
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    sep #$20
    ldy.w #$0003
    lda (battleCommand),y
    ldy.w #$0002
    sta (battleResult),y
    ldy.w #$0004
    lda (battleCommand),y
    ldy.w #$0003
    sta (battleResult),y
    jsr.w SetBattleSpriteState
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$0009
    sta.b battleCommand
    lda.b battleResult
    clc
    adc.w #$0006
    sta.b battleResult
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    beq PublishPartySpriteListAt73
    cmp.b #$01
    bne PublishPartySpriteListLoop15
    pha
    lda.b battleFlags
    bit.b #$40
    bne PublishPartySpriteListAt70
    ldx.w #$2500
    stx.b battleActor
    ldx.w #$1678
    stx.b battleCommand
PublishPartySpriteListAt70:
    pla
    bra PublishPartySpriteListLoop15
PublishPartySpriteListAt73:
    rtl
PublishPartySpriteListEnd:
.ENDS

; Encode status into the final word. Prioritize removed or
; incapacitated actors over secondary flags. Set idle bit one
; only when the F98E test is clear.
.BANK 62 SLOT 0
.ORG $CF0F
.SECTION "SetBattleSpriteState" FORCE
SetBattleSpriteState:
    rep #$20
    ldy.w #$0004
    lda.w #$0000
    sta (battleResult),y
    sep #$20
    lda.w wBattleRequest
    bit.b #$0C
    beq SetBattleSpriteStateAt16
    jmp.w SetBattleSpriteStateAt174
SetBattleSpriteStateAt16:
    bit.b #$02
    beq SetBattleSpriteStateAt2B
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$0008
    sta (battleResult),y
    sep #$20
    jmp.w SetBattleSpriteStateAt174
SetBattleSpriteStateAt2B:
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$40
    beq SetBattleSpriteStateAt4C
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$4000
    sta (battleResult),y
    sep #$20
    ldx.b battleActor
    cpx.w #$2280
    bcc SetBattleSpriteStateAt5C
    jmp.w SetBattleSpriteStateAt185
SetBattleSpriteStateAt4C:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    beq SetBattleSpriteStateAt6D
    ldx.b battleActor
    cpx.w #$2280
    bcs SetBattleSpriteStateAt76
SetBattleSpriteStateAt5C:
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$8000
    sta (battleResult),y
    sep #$20
    jmp.w SetBattleSpriteStateAt185
SetBattleSpriteStateAt6D:
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$80
    beq SetBattleSpriteStateAt87
SetBattleSpriteStateAt76:
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$2000
    sta (battleResult),y
    sep #$20
    jmp.w SetBattleSpriteStateAt185
SetBattleSpriteStateAt87:
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$20
    beq SetBattleSpriteStateAtA1
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$1000
    sta (battleResult),y
    sep #$20
    jmp.w SetBattleSpriteStateAt185
SetBattleSpriteStateAtA1:
    jsl.l TestBattleCritical
    beq SetBattleSpriteStateAtB5
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$0800
    sta (battleResult),y
    sep #$20
SetBattleSpriteStateAtB5:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$40
    beq SetBattleSpriteStateAtCC
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$0400
    sta (battleResult),y
    sep #$20
SetBattleSpriteStateAtCC:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$80
    beq SetBattleSpriteStateAtE3
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$0200
    sta (battleResult),y
    sep #$20
SetBattleSpriteStateAtE3:
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$20
    beq SetBattleSpriteStateAtFA
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$0900
    sta (battleResult),y
    sep #$20
SetBattleSpriteStateAtFA:
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$18
    beq SetBattleSpriteStateAt111
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$0880
    sta (battleResult),y
    sep #$20
SetBattleSpriteStateAt111:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$08
    beq SetBattleSpriteStateAt128
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$0040
    sta (battleResult),y
    sep #$20
SetBattleSpriteStateAt128:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$04
    beq SetBattleSpriteStateAt13F
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$0020
    sta (battleResult),y
    sep #$20
SetBattleSpriteStateAt13F:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$03
    beq SetBattleSpriteStateAt156
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$0010
    sta (battleResult),y
    sep #$20
SetBattleSpriteStateAt156:
    ldy.w #$0005
    lda (battleActor),y
    bne SetBattleSpriteStateAt174
    ldy.w #$000A
    lda (battleActor),y
    bit.b #$80
    beq SetBattleSpriteStateAt174
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$0002
    sta (battleResult),y
    sep #$20
SetBattleSpriteStateAt174:
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    bit.w #$F98E
    bne SetBattleSpriteStateAt185
    ora.w #$0001
    sta (battleResult),y
SetBattleSpriteStateAt185:
    sep #$20
    rts
SetBattleSpriteStateEnd:
.ENDS

; Take the larger of scratch words 8A and 8C and saturate at 255.
.BANK 62 SLOT 0
.ORG $D097
.SECTION "SetBattleGroupRank" FORCE
SetBattleGroupRank:
    rep #$20
    lda.b battleWorkWord
    cmp.b battleTerm
    bcs SetBattleGroupRankAt0A
    lda.b battleTerm
SetBattleGroupRankAt0A:
    cmp.w #$00FF
    sep #$20
    beq SetBattleGroupRankAt15
    bcc SetBattleGroupRankAt15
    lda.b #$FF
SetBattleGroupRankAt15:
    sta.b battleGroupRank
    rtl
SetBattleGroupRankEnd:
.ENDS

; Combine excess growth in units of sixteen with half the low
; rank nibble. Subtract enemy count with a floor of zero.
.BANK 62 SLOT 0
.ORG $D0AF
.SECTION "ComputeBattleBudget" FORCE
ComputeBattleBudget:
    stz.b battleWorkA
    lda.w wGrowthProgress
    cmp.b battleGroupRank
    beq ComputeBattleBudgetAt14
    bcc ComputeBattleBudgetAt14
    sec
    sbc.b battleGroupRank
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b battleWorkA
ComputeBattleBudgetAt14:
    lda.b battleGroupRank
    and.b #$0F
    lsr a
    clc
    adc.b battleWorkA
    cmp.b battleEnemyCount
    bcs ComputeBattleBudgetAt24
    lda.b #$00
    bra ComputeBattleBudgetAt27
ComputeBattleBudgetAt24:
    sec
    sbc.b battleEnemyCount
ComputeBattleBudgetAt27:
    sta.b battleGroupBudget
    rtl
ComputeBattleBudgetEnd:
.ENDS

; Corresponding upper bound with the extra FE:317A term.
.BANK 62 SLOT 0
.ORG $D0D9
.SECTION "ComputeBattleGroupLimit" FORCE
ComputeBattleGroupLimit:
    stz.b battleWorkA
    lda.w wGrowthProgress
    cmp.b battleGroupRank
    beq ComputeBattleGroupLimitAt14
    bcc ComputeBattleGroupLimitAt14
    sec
    sbc.b battleGroupRank
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b battleWorkA
ComputeBattleGroupLimitAt14:
    lda.b battleGroupRank
    and.b #$0F
    lsr a
    clc
    adc.l $FE317A
    adc.b battleWorkA
    cmp.b battleEnemyCount
    bcs ComputeBattleGroupLimitAt28
    lda.b #$00
    bra ComputeBattleGroupLimitAt2B
ComputeBattleGroupLimitAt28:
    sec
    sbc.b battleEnemyCount
ComputeBattleGroupLimitAt2B:
    sta.b battleGroupLimit
    rtl
ComputeBattleGroupLimitEnd:
.ENDS

; Reject if either four-unit dimension exceeds the available limit.
.BANK 62 SLOT 0
.ORG $D107
.SECTION "CheckBattleSpriteSize" FORCE
CheckBattleSpriteSize:
    rep #$20
    ldy.w #$0000
    lda (battleActor),y
    and.w #$1FFF
    tax
    sep #$20
    lda.l romEnemyDimensions,x
    and.b #$0F
    asl a
    asl a
    cmp.b battleMaxWidth
    beq CheckBattleSpriteSizeAt1D
    bcc CheckBattleSpriteSizeAt1D
    bra CheckBattleSpriteSizeAt2B
CheckBattleSpriteSizeAt1D:
    lda.l romEnemyDimensions,x
    and.b #$F0
    lsr a
    lsr a
    cmp.b battleMaxHeight
    beq CheckBattleSpriteSizeAt2F
    bcc CheckBattleSpriteSizeAt2F
CheckBattleSpriteSizeAt2B:
    lda.b #$FF
    bra CheckBattleSpriteSizeAt31
CheckBattleSpriteSizeAt2F:
    lda.b #$00
CheckBattleSpriteSizeAt31:
    rtl
CheckBattleSpriteSizeEnd:
.ENDS

; Admit an existing or new 13-bit ID into three word slots.
; Return FF on overflow.
.BANK 62 SLOT 0
.ORG $D139
.SECTION "RegisterBattleSprite" FORCE
RegisterBattleSprite:
    rep #$20
    lda.b battleWorkWord
    pha
    ldy.w #$0000
    lda (battleActor),y
    and.w #$1FFF
    sta.b battleWorkWord
    ldx.w #$0000
RegisterBattleSpriteLoop12:
    lda.w wBattleSpriteIds,x
    cmp.w #$FFFF
    beq RegisterBattleSpriteAt2D
    cmp.b battleWorkWord
    beq RegisterBattleSpriteAt32
    inx
    inx
    cpx.w #$0006
    bne RegisterBattleSpriteLoop12
    pla
    sta.b battleWorkWord
    lda.w #$FFFF
    bra RegisterBattleSpriteAt38
RegisterBattleSpriteAt2D:
    lda.b battleWorkWord
    sta.w wBattleSpriteIds,x
RegisterBattleSpriteAt32:
    pla
    sta.b battleWorkWord
    lda.w #$0000
RegisterBattleSpriteAt38:
    sep #$20
    rtl
RegisterBattleSpriteEnd:
.ENDS

; Static search by encounter in five-byte D7 records.
; Install both following pointers. No terminator check.
.BANK 62 SLOT 0
.ORG $D174
.SECTION "LocateEncounterRows" FORCE
LocateEncounterRows:
    ldx.w #$0000
LocateEncounterRowsLoop03:
    lda.l $D7E1B0,x
    cmp.w wBattleEncounter
    beq LocateEncounterRowsAt13
    inx
    inx
    inx
    inx
    inx
    bra LocateEncounterRowsLoop03
LocateEncounterRowsAt13:
    inx
    rep #$20
    lda.l $D7E1B0,x
    sta.w wBattleRowList
    inx
    inx
    lda.l $D7E1B0,x
    sta.w $1470
    sep #$20
    rtl
LocateEncounterRowsEnd:
.ENDS

; Copy eight bytes from FE:5ECB indexed by 82 to actor offset 9E.
.BANK 62 SLOT 0
.ORG $D19D
.SECTION "CopyBattleProfile" FORCE
CopyBattleProfile:
    lda.b battleWorkA
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    ldy.b battleCommand
    lda.w #$0004
CopyBattleProfileLoop10:
    pha
    lda.l $FE5ECB,x
    sta (battleActor),y
    inx
    inx
    iny
    iny
    pla
    dec a
    bne CopyBattleProfileLoop10
    sep #$20
    rtl
CopyBattleProfileEnd:
.ENDS

; Test one enemy against the FFFF-terminated FE:66CB list.
; Publish membership in bit 08 of 22.
.BANK 62 SLOT 0
.ORG $D1BF
.SECTION "SetSingleEnemyFlag" FORCE
SetSingleEnemyFlag:
    lda.b battleGrowthFlags
    and.b #$F7
    sta.b battleGrowthFlags
    lda.b battleEnemyCount
    cmp.b #$01
    bne SetSingleEnemyFlagAt32
    rep #$20
    lda.w wBattleEnemies
    and.w #$1FFF
    sta.b battleWorkWord
    ldx.w #$0000
SetSingleEnemyFlagLoop19:
    lda.l $FE66CB,x
    cmp.w #$FFFF
    beq SetSingleEnemyFlagAt32
    cmp.b battleWorkWord
    beq SetSingleEnemyFlagAt2A
    inx
    inx
    bra SetSingleEnemyFlagLoop19
SetSingleEnemyFlagAt2A:
    sep #$20
    lda.b battleGrowthFlags
    ora.b #$08
    sta.b battleGrowthFlags
SetSingleEnemyFlagAt32:
    sep #$20
    rtl
SetSingleEnemyFlagEnd:
.ENDS

; E6:E400 nibbles times four give the dimensions. Compute
; inclusive bounds from the B0 coordinate pair.
.BANK 62 SLOT 0
.ORG $D1F4
.SECTION "BuildEnemyBounds" FORCE
BuildEnemyBounds:
    ldy.w #$0000
    lda.b #$01
    sta (battleCommand),y
    rep #$20
    ldy.w #$0000
    lda (battleActor),y
    and.w #$1FFF
    ldy.w #$0001
    sta (battleCommand),y
    tax
    sep #$20
    lda.l romEnemyDimensions,x
    pha
    and.b #$0F
    asl a
    asl a
    ldy.w #$0007
    sta (battleCommand),y
    dec a
    sta.b battleWorkA
    ldy.w #$0001
    lda [battleData],y
    ldy.w #$0006
    sta (battleCommand),y
    sec
    sbc.b battleWorkA
    ldy.w #$0004
    sta (battleCommand),y
    pla
    and.b #$F0
    lsr a
    lsr a
    ldy.w #$0008
    sta (battleCommand),y
    dec a
    sta.b battleWorkA
    ldy.w #$0000
    lda [battleData],y
    ldy.w #$0005
    sta (battleCommand),y
    sec
    sbc.b battleWorkA
    ldy.w #$0003
    sta (battleCommand),y
    rtl
BuildEnemyBoundsEnd:
.ENDS

; Center the single enemy inside the 20-unit area unless bit 20
; in 1F disables the adjustment. Recompute both end coordinates.
.BANK 62 SLOT 0
.ORG $D250
.SECTION "CenterSingleEnemy" FORCE
CenterSingleEnemy:
    lda.b battleEnemyCount
    cmp.b #$01
    bne CenterSingleEnemyAt63
    lda.b $1F
    bit.b #$20
    bne CenterSingleEnemyAt63
    ldx.w #$1681
    stx.b battleCommand
    ldy.w #$0007
    lda (battleCommand),y
    sta.b battleWorkA
    lda.b #$14
    cmp.b battleWorkA
    bcc CenterSingleEnemyAt28
    beq CenterSingleEnemyAt28
    sec
    sbc.b battleWorkA
    lsr a
    cmp.b #$02
    bcs CenterSingleEnemyAt2C
CenterSingleEnemyAt28:
    lda.b #$00
    bra CenterSingleEnemyAt2F
CenterSingleEnemyAt2C:
    sec
    sbc.b #$02
CenterSingleEnemyAt2F:
    ldy.w #$0004
    sta (battleCommand),y
    clc
    adc.b battleWorkA
    dec a
    ldy.w #$0006
    sta (battleCommand),y
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleWorkA
    lda.b #$14
    cmp.b battleWorkA
    bcs CenterSingleEnemyAt4E
    lda.b #$00
    bra CenterSingleEnemyAt55
CenterSingleEnemyAt4E:
    sec
    sbc.b battleWorkA
    lsr a
    clc
    adc.b #$04
CenterSingleEnemyAt55:
    ldy.w #$0003
    sta (battleCommand),y
    clc
    adc.b battleWorkA
    dec a
    ldy.w #$0005
    sta (battleCommand),y
CenterSingleEnemyAt63:
    rtl
CenterSingleEnemyEnd:
.ENDS

; Convert 1681 bounds to C1 records at 0F02. Mode 0C marks
; all but the first with 8000 after the normal condition conversion.
.BANK 62 SLOT 0
.ORG $D2B4
.SECTION "PublishEnemySpriteList" FORCE
PublishEnemySpriteList:
    ldx.w #$1681
    stx.b battleCommand
    ldx.w #$0F02
    stx.b battleResult
    ldx.w #$2000
    stx.b battleActor
    lda.b battleEnemyCount
    sta.w wBattleEnemySprites
    lda.b battleEnemyCount
PublishEnemySpriteListLoop16:
    pha
    rep #$20
    ldy.w #$0001
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    sep #$20
    ldy.w #$0003
    lda (battleCommand),y
    ldy.w #$0002
    sta (battleResult),y
    ldy.w #$0004
    lda (battleCommand),y
    ldy.w #$0003
    sta (battleResult),y
    jsr.w SetBattleSpriteState
    lda.w wBattleMode
    cmp.b #$0C
    bne PublishEnemySpriteListAt58
    ldx.b battleActor
    cpx.w #$2000
    beq PublishEnemySpriteListAt58
    rep #$20
    ldy.w #$0004
    lda (battleResult),y
    ora.w #$8000
    sta (battleResult),y
    sep #$20
PublishEnemySpriteListAt58:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$0009
    sta.b battleCommand
    lda.b battleResult
    clc
    adc.w #$0006
    sta.b battleResult
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne PublishEnemySpriteListLoop16
    rtl
PublishEnemySpriteListEnd:
.ENDS

; Derive 5E from growth for IDs above FF or low nibble above ten.
.BANK 62 SLOT 0
.ORG $D32D
.SECTION "SetEnemyScale" FORCE
SetEnemyScale:
    rep #$20
    lda.w wBattleEnemies
    and.w #$1FFF
    cmp.w #$0100
    bcs SetEnemyScaleAt19
    and.w #$000F
    cmp.w #$000A
    sep #$20
    beq SetEnemyScaleAt22
    bcc SetEnemyScaleAt22
SetEnemyScaleAt19:
    sep #$20
    lda.w wGrowthProgress
    lsr a
    lsr a
    lsr a
    lsr a
SetEnemyScaleAt22:
    sta.b $5E
    rtl
SetEnemyScaleEnd:
.ENDS
