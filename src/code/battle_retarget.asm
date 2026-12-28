; Handle self, side and status overrides before checking the old target.
; The comparison with 24 after masking by 20 cannot succeed.
.BANK 2 SLOT 0
.ORG $BA11
.SECTION "RefreshCommandTarget" FORCE
RefreshCommandTarget:
    ldy.w #$0005
    lda [battleData],y
    and.b #$3E
    cmp.b #$00
    bne RefreshCommandTargetAt1A
    ldy.w #$0000
    lda (battleCommand),y
    ldy.w #$0005
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    bra RefreshCommandTargetAt74
RefreshCommandTargetAt1A:
    cmp.b #$26
    beq RefreshCommandTargetAt22
    cmp.b #$22
    bne RefreshCommandTargetAt33
RefreshCommandTargetAt22:
    ldy.w #$0000
    lda (battleCommand),y
    and.b #$80
    ldy.w #$0005
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    bra RefreshCommandTargetAt74
RefreshCommandTargetAt33:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$04
    beq RefreshCommandTargetAt41
    jsr.w RedirectConfusedActor
    bra RefreshCommandTargetAt74
RefreshCommandTargetAt41:
    bit.b #$02
    beq RefreshCommandTargetAt4A
    jsr.w RedirectRandomSide
    bra RefreshCommandTargetAt74
RefreshCommandTargetAt4A:
    ldy.w #$0005
    lda [battleData],y
    and.b #$20
    cmp.b #$24
    beq RefreshCommandTargetAt74
    jsr.w LocateCommandTarget
    jsr.w TestRemovedTarget
    beq RefreshCommandTargetAt74
    ldy.w #$0005
    lda [battleData],y
    and.b #$26
    cmp.b #$02
    bne RefreshCommandTargetAt71
    ldy.w #$0005
    lda.b #$0C
    sta (battleCommand),y
    bra RefreshCommandTargetAt74
RefreshCommandTargetAt71:
    jsr.w RetargetCommand
RefreshCommandTargetAt74:
    rts
RefreshCommandTargetEnd:
.ENDS

; Apply the same overrides but try the enemy rules for an individual target.
.BANK 2 SLOT 0
.ORG $BA86
.SECTION "ChooseEmbeddedTarget" FORCE
ChooseEmbeddedTarget:
    ldy.w #$0005
    lda [battleData],y
    and.b #$3E
    cmp.b #$00
    bne ChooseEmbeddedTargetAt1A
    ldy.w #$0000
    lda (battleCommand),y
    ldy.w #$0005
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    bra ChooseEmbeddedTargetAt69
ChooseEmbeddedTargetAt1A:
    cmp.b #$26
    beq ChooseEmbeddedTargetAt22
    cmp.b #$22
    bne ChooseEmbeddedTargetAt33
ChooseEmbeddedTargetAt22:
    ldy.w #$0000
    lda (battleCommand),y
    and.b #$80
    ldy.w #$0005
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    bra ChooseEmbeddedTargetAt69
ChooseEmbeddedTargetAt33:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$04
    beq ChooseEmbeddedTargetAt41
    jsr.w RedirectConfusedActor
    bra ChooseEmbeddedTargetAt69
ChooseEmbeddedTargetAt41:
    bit.b #$02
    beq ChooseEmbeddedTargetAt4A
    jsr.w RedirectRandomSide
    bra ChooseEmbeddedTargetAt69
ChooseEmbeddedTargetAt4A:
    ldy.w #$0005
    lda.b #$FF
    sta (battleCommand),y
    jsr.w TryEnemyTargetRules
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$FF
    beq ChooseEmbeddedTargetAt62
    jsr.w LocateCommandTarget
    bra ChooseEmbeddedTargetAt69
ChooseEmbeddedTargetAt62:
    jsl.l SetEnemyCommandSide
    jsr.w RetargetCommand
ChooseEmbeddedTargetAt69:
    rts
ChooseEmbeddedTargetEnd:
.ENDS

; Group effects use FE directly. Otherwise retry up to twenty times
; before falling back to target 0C.
.BANK 2 SLOT 0
.ORG $BAF0
.SECTION "RedirectConfusedActor" FORCE
RedirectConfusedActor:
    ldy.w #$0005
    lda.b #$FF
    sta (battleCommand),y
    ldy.w #$0005
    lda [battleData],y
    and.b #$20
    cmp.b #$20
    bne RedirectConfusedActorAt18
    jsl.l SelectBattleActionSide
    bra RedirectConfusedActorAt59
RedirectConfusedActorAt18:
    ldy.w #$0005
    lda [battleData],y
    bit.b #$02
    beq RedirectConfusedActorAt2C
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne RedirectConfusedActorAt35
    bra RedirectConfusedActorAt3A
RedirectConfusedActorAt2C:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne RedirectConfusedActorAt3A
RedirectConfusedActorAt35:
    ldx.w #$2280
    bra RedirectConfusedActorAt3D
RedirectConfusedActorAt3A:
    ldx.w #$2000
RedirectConfusedActorAt3D:
    stx.b battleTarget
    lda.b #$14
RedirectConfusedActorLoop41:
    pha
    jsr.w RedirectOppositeSide
    jsl.l CheckBattleSelfTarget
    bne RedirectConfusedActorAt4E
    pla
    bra RedirectConfusedActorAt59
RedirectConfusedActorAt4E:
    pla
    dec a
    bne RedirectConfusedActorLoop41
    ldy.w #$0005
    lda.b #$0C
    sta (battleCommand),y
RedirectConfusedActorAt59:
    jsr.w LocateCommandTarget
    rts
RedirectConfusedActorEnd:
.ENDS

; Derive a side from the command actor and friendly-target flags.
.BANK 2 SLOT 0
.ORG $BB4D
.SECTION "RedirectOppositeSide" FORCE
RedirectOppositeSide:
    ldy.w #$0005
    lda [battleData],y
    and.b #$06
    cmp.b #$02
    bne RedirectOppositeSideAt16
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne RedirectOppositeSideAt1F
    bra RedirectOppositeSideAt23
RedirectOppositeSideAt16:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne RedirectOppositeSideAt23
RedirectOppositeSideAt1F:
    lda.b #$00
    bra RedirectOppositeSideAt25
RedirectOppositeSideAt23:
    lda.b #$80
RedirectOppositeSideAt25:
    ldy.w #$0005
    sta (battleCommand),y
    jsr.w RetargetCommand
    rts
RedirectOppositeSideEnd:
.ENDS

; Choose a party or enemy tag, then resolve a member unless group-wide.
.BANK 2 SLOT 0
.ORG $BB7B
.SECTION "RedirectRandomSide" FORCE
RedirectRandomSide:
    jsr.w RollBattleBit
    bne RedirectRandomSideAt09
    lda.b #$00
    bra RedirectRandomSideAt0B
RedirectRandomSideAt09:
    lda.b #$80
RedirectRandomSideAt0B:
    ldy.w #$0005
    sta (battleCommand),y
    ldy.w #$0005
    lda [battleData],y
    and.b #$20
    cmp.b #$20
    bne RedirectRandomSideAt20
    jsr.w LocateCommandTarget
    bra RedirectRandomSideAt23
RedirectRandomSideAt20:
    jsr.w RetargetCommand
RedirectRandomSideAt23:
    rts
RedirectRandomSideEnd:
.ENDS

; With condition bit eight reduce physical actions to the weapon default
; and suppress unavailable or spell commands.
.BANK 2 SLOT 0
.ORG $BD9F
.SECTION "RestrictImpairedCommand" FORCE
RestrictImpairedCommand:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$08
    beq RestrictImpairedCommandAt59
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$00
    bne RestrictImpairedCommandAt45
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$00
    beq RestrictImpairedCommandAt59
    bcc RestrictImpairedCommandAt59
    jsr.w DeriveWeaponCommand
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battleBoundSlot
    jsr.w LocateActorWork
    ldx.b battleBoundPtr
    stx.b battleResult
    jsr.w TestActionReach
    beq RestrictImpairedCommandAt59
    ldy.w #$0005
    lda.b #$0D
    sta (battleCommand),y
    ldy.w #$0005
    lda (battleActor),y
    ora.b #$01
    sta (battleActor),y
    bra RestrictImpairedCommandAt59
RestrictImpairedCommandAt45:
    cmp.b #$01
    bne RestrictImpairedCommandAt59
    ldy.w #$0005
    lda.b #$0D
    sta (battleCommand),y
    ldy.w #$0005
    lda (battleActor),y
    ora.b #$01
    sta (battleActor),y
RestrictImpairedCommandAt59:
    rts
RestrictImpairedCommandEnd:
.ENDS

; Combine the proficiency margin and target HP term. Cap at four
; for the five-entry animation table.
.BANK 2 SLOT 0
.ORG $BDF9
.SECTION "ComputeStrikeEffectIndex" FORCE
ComputeStrikeEffectIndex:
    ldy.w #$0021
    lda (battleTarget),y
    sta.b battleWorkWord
    stz.b $8B
    ldy.w #$0010
    lda (battleTarget),y
    clc
    adc.b battleWorkWord
    jsr.w CapCombatStat
    sta.b battleWorkWord
    lda.b battleProficiency
    cmp.b battleWorkWord
    bcs ComputeStrikeEffectIndexAt20
    lda.b #$00
    bra ComputeStrikeEffectIndexAt26
ComputeStrikeEffectIndexAt20:
    sec
    sbc.b battleWorkWord
    jsr.w ShiftBattleRightThree
ComputeStrikeEffectIndexAt26:
    sta.b battleWorkWord
    rep #$20
    ldy.w #$0014
    lda (battleTarget),y
    jsr.w ShiftBattleRightSeven
    sta.b battleDividend
    jsr.w BattleSqrtWord
    lda.w #$0002
    cmp.b battleDividend
    bcs ComputeStrikeEffectIndexAt43
    lda.w #$0000
    bra ComputeStrikeEffectIndexAt46
ComputeStrikeEffectIndexAt43:
    sec
    sbc.b battleDividend
ComputeStrikeEffectIndexAt46:
    sta.b battleTerm
    lda.b battleWorkWord
    clc
    adc.b battleTerm
    cmp.w #$0004
    beq ComputeStrikeEffectIndexAt57
    bcc ComputeStrikeEffectIndexAt57
    lda.w #$0004
ComputeStrikeEffectIndexAt57:
    sep #$20
    sta.w wBattleEffectIndex
    rts
ComputeStrikeEffectIndexEnd:
.ENDS

; Compare primary and secondary rectangles beginning at coordinate three.
.BANK 2 SLOT 0
.ORG $BE56
.SECTION "TestVerticalNeighbors" FORCE
TestVerticalNeighbors:
    lda.b battleWorkA
    pha
    ldx.b battleCommand
    phx
    ldx.b battleResult
    phx
    lda.b battlePrimaryTarget
    sta.b battleBoundSlot
    jsr.w LocateActorWork
    ldx.b battleBoundPtr
    stx.b battleCommand
    lda.b battleTargetIndex
    sta.b battleBoundSlot
    jsr.w LocateActorWork
    ldx.b battleBoundPtr
    stx.b battleResult
    ldy.w #$0003
    jsl.l CheckCoverTop
    beq TestVerticalNeighborsAt34
    jsl.l CheckCoverBottom
    beq TestVerticalNeighborsAt34
    jsl.l CheckCoverEnclosure
    bne TestVerticalNeighborsAt41
TestVerticalNeighborsAt34:
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
    pla
    sta.b battleWorkA
    lda.b #$00
    bra TestVerticalNeighborsAt4C
TestVerticalNeighborsAt41:
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
    pla
    sta.b battleWorkA
    lda.b #$FF
TestVerticalNeighborsAt4C:
    rts
TestVerticalNeighborsEnd:
.ENDS

; Compare the same two rectangles beginning at coordinate four.
.BANK 2 SLOT 0
.ORG $BEA3
.SECTION "TestHorizontalNeighbors" FORCE
TestHorizontalNeighbors:
    ldx.b battleCommand
    phx
    ldx.b battleResult
    phx
    lda.b battlePrimaryTarget
    sta.b battleBoundSlot
    jsr.w LocateActorWork
    ldx.b battleBoundPtr
    stx.b battleCommand
    lda.b battleTargetIndex
    sta.b battleBoundSlot
    jsr.w LocateActorWork
    ldx.b battleBoundPtr
    stx.b battleResult
    ldy.w #$0004
    jsl.l CheckCoverTop
    beq TestHorizontalNeighborsAt31
    jsl.l CheckCoverBottom
    beq TestHorizontalNeighborsAt31
    jsl.l CheckCoverEnclosure
    bne TestHorizontalNeighborsAt3B
TestHorizontalNeighborsAt31:
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
    lda.b #$00
    bra TestHorizontalNeighborsAt43
TestHorizontalNeighborsAt3B:
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
    lda.b #$FF
TestHorizontalNeighborsAt43:
    rts
TestHorizontalNeighborsEnd:
.ENDS
