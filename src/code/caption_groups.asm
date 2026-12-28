; 03. Walk the 19-byte party groups and resolve their troop lists.
; An empty side still permits the leader mode. Divide the
; accumulated Y by BC when finished.
.BANK 3 SLOT 0
.ORG $C350
.SECTION "SpawnPartyCaptions" FORCE
SpawnPartyCaptions:
    lda.b #$00
    jsr.w PartyGroupCenter
    rep #$20
    lda.b $98
    clc
    adc.w #$0100
    sta.w wCaptionPivotX
    stz.w wCaptionPivotY
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    tax
    sta.b captionPrototype
    ldy.w #$0000
    sep #$20
    lda.w wArmyPartyGroups
    sta.b armyTemp
    lda.l romCaptionGroups,x
    sta.b armyParam
    bit.b #$60
    beq SpawnPartyCaptionsAt4B
    bit.b #$80
    bne SpawnPartyCaptionsAt4B
    bit.b #$20
    beq SpawnPartyCaptionsAt47
    lda.w wArmyPartyGroups
    dec a
    sta.b armyFactor
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
SpawnPartyCaptionsAt47:
    lda.b #$01
    sta.b armyTemp
SpawnPartyCaptionsAt4B:
    lda.l $D9B304,x
    sta.b armyParam
    lda.l $D9B303,x
    sta.b captionSpawnMode
    stz.b $35
    cmp.b #$0A
    bne SpawnPartyCaptionsAt67
    phx
    ldx.b captionProgram
    lda.l $EFC903,x
    sta.b armyParam
    plx
SpawnPartyCaptionsAt67:
    lda.w wArmyPartyGroups
    bne VisitPartyGroup
    lda.b captionSpawnMode
    cmp.b #$02
    beq SpawnPartyCaptionsAt73
    rts
SpawnPartyCaptionsAt73:
    ldx.b captionSpawnMode
    jsr (PartySpawnHandlers,x)
    bra SpawnPartyCaptionsAtCB
VisitPartyGroup:
    phy
    lda.w $6CFA,y
    sta.b armyCounter
    beq SpawnPartyCaptionsAtB2
VisitPartySquad:
    phy
    lda.w $6CFD,y
    jsr.w IndexArmySquad
    lda.w $6E2D,x
    sta.b captionUnitCount
    beq SpawnPartyCaptionsAtAC
    rep #$20
    lda.w $6E2B,x
    tax
    sep #$20
VisitPartyTroop:
    phx
    lda.w $6EAB,x
    jsr.w IndexArmyTroop
    stx.b captionTroop
    ldx.b captionSpawnMode
    jsr (PartySpawnHandlers,x)
    plx
    inx
    lda.b captionUnitCount
    bne VisitPartyTroop
SpawnPartyCaptionsAtAC:
    ply
    iny
    dec.b armyCounter
    bne VisitPartySquad
SpawnPartyCaptionsAtB2:
    ply
    jsr.w NextArmyGroup
    dec.b armyTemp
    bne VisitPartyGroup
    ldx.w wCaptionPivotY
    stx.b $70
    lda.b captionPartyCount
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    ldx.b $74
    stx.w wCaptionPivotY
SpawnPartyCaptionsAtCB:
    rts
SpawnPartyCaptionsEnd:
.ENDS

; 03. Use the second group list and BE. The X pivot adds
; the word at 0100 here, in contrast with C350's immediate.
.BANK 3 SLOT 0
.ORG $C41C
.SECTION "SpawnEnemyCaptions" FORCE
SpawnEnemyCaptions:
    lda.b #$00
    jsr.w EnemyGroupCenter
    rep #$20
    lda.b $98
    clc
    adc.w $0100
    sta.w wCaptionPivotX
    stz.w wCaptionPivotY
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    tax
    sta.b captionPrototype
    ldy.w #$0000
    sep #$20
    lda.w wArmyEnemyGroups
    sta.b armyTemp
    lda.l romCaptionGroups,x
    sta.b armyParam
    bit.b #$60
    beq SpawnEnemyCaptionsAt4B
    bit.b #$80
    bne SpawnEnemyCaptionsAt4B
    bit.b #$20
    beq SpawnEnemyCaptionsAt47
    lda.w wArmyEnemyGroups
    dec a
    sta.b armyFactor
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
SpawnEnemyCaptionsAt47:
    lda.b #$01
    sta.b armyTemp
SpawnEnemyCaptionsAt4B:
    lda.l $D9B304,x
    sta.b armyParam
    lda.l $D9B303,x
    sta.b captionSpawnMode
    stz.b $35
    cmp.b #$0A
    bne SpawnEnemyCaptionsAt67
    phx
    ldx.b captionProgram
    lda.l $EFC903,x
    sta.b armyParam
    plx
SpawnEnemyCaptionsAt67:
    lda.w wArmyEnemyGroups
    bne VisitEnemyGroup
    lda.b captionSpawnMode
    cmp.b #$02
    beq SpawnEnemyCaptionsAt73
    rts
SpawnEnemyCaptionsAt73:
    ldx.b captionSpawnMode
    jsr (EnemySpawnHandlers,x)
    bra SpawnEnemyCaptionsAtCB
VisitEnemyGroup:
    phy
    lda.w $7C87,y
    sta.b armyCounter
    beq SpawnEnemyCaptionsAtB2
VisitEnemySquad:
    phy
    lda.w $7C8A,y
    jsr.w IndexArmySquad
    lda.w $7DBA,x
    sta.b captionUnitCount
    beq SpawnEnemyCaptionsAtAC
    rep #$20
    lda.w $7DB8,x
    tax
    sep #$20
VisitEnemyTroop:
    phx
    lda.w $7E38,x
    jsr.w IndexArmyTroop
    stx.b captionTroop
    ldx.b captionSpawnMode
    jsr (EnemySpawnHandlers,x)
    plx
    inx
    lda.b captionUnitCount
    bne VisitEnemyTroop
SpawnEnemyCaptionsAtAC:
    ply
    iny
    dec.b armyCounter
    bne VisitEnemySquad
SpawnEnemyCaptionsAtB2:
    ply
    jsr.w NextArmyGroup
    dec.b armyTemp
    bne VisitEnemyGroup
    ldx.w wCaptionPivotY
    stx.b $70
    lda.b captionEnemyCount
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    ldx.b $74
    stx.w wCaptionPivotY
SpawnEnemyCaptionsAtCB:
    rts
SpawnEnemyCaptionsEnd:
.ENDS

; Initialize one 54-byte record. Derive pose, graphic index,
; facing and coordinates from the troop in X. Sum Y for the pivot.
.BANK 3 SLOT 0
.ORG $C514
.SECTION "AppendPartyCaption" FORCE
AppendPartyCaption:
    lda.b captionActors
    sta.b armyFactor
    lda.b #$36
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
    phx
    ldx.b captionPrototype
    jsr.w InitializeCaptionActor
    plx
    lda.b captionUnitCount
    and.b #$07
    asl a
    asl a
    sta.w wCaptionCounter,y
    lda.b #$00
    xba
    lda.w $6F3A,x
    rep #$20
    asl a
    asl a
    sta.w wCaptionGraphic,y
    phx
    tax
    lda.w $3E27,x
    sta.w wCaptionPose,y
    pla
    sta.w wCaptionTroop,y
    tax
    lda.w wArmyPartyTroopX,x
    clc
    adc.w #$0100
    sta.w wCaptionX,y
    sep #$20
    lda.b #$00
    xba
    lda.w wArmyPartyTroopY,x
    rep #$20
    clc
    adc.w #$0100
    sta.w wCaptionY,y
    clc
    adc.w wCaptionPivotY
    sta.w wCaptionPivotY
    sep #$20
    lda.b #$00
    sta.w wCaptionFacing,y
    lda.w $6F39,x
    cmp.b #$1E
    bcc AppendPartyCaptionAt6C
    lda.b #$02
    sta.w wCaptionFacing,y
AppendPartyCaptionAt6C:
    inc.b captionActors
    rts
AppendPartyCaptionEnd:
.ENDS

; Same conversion for an enemy troop at 75C1 + X.
.BANK 3 SLOT 0
.ORG $C583
.SECTION "AppendEnemyCaption" FORCE
AppendEnemyCaption:
    lda.b captionActors
    sta.b armyFactor
    lda.b #$36
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
    phx
    ldx.b captionPrototype
    jsr.w InitializeCaptionActor
    plx
    lda.b captionUnitCount
    and.b #$07
    asl a
    asl a
    sta.w wCaptionCounter,y
    lda.b #$00
    xba
    lda.w $75CA,x
    rep #$20
    asl a
    asl a
    sta.w wCaptionGraphic,y
    phx
    tax
    lda.w $3E27,x
    sta.w wCaptionPose,y
    pla
    sta.w wCaptionTroop,y
    tax
    lda.w wArmyEnemyTroopX,x
    clc
    adc.w #$0100
    sta.w wCaptionX,y
    sep #$20
    lda.b #$00
    xba
    lda.w wArmyEnemyTroopY,x
    rep #$20
    clc
    adc.w #$0100
    sta.w wCaptionY,y
    clc
    adc.w wCaptionPivotY
    sta.w wCaptionPivotY
    sep #$20
    lda.b #$00
    sta.w wCaptionFacing,y
    lda.w $75C9,x
    cmp.b #$1E
    bcc AppendEnemyCaptionAt6C
    lda.b #$02
    sta.w wCaptionFacing,y
AppendEnemyCaptionAt6C:
    inc.b captionActors
    rts
AppendEnemyCaptionEnd:
.ENDS

; Skip troops with the top three bits set. Decrement the
; quota only for an accepted record.
.BANK 3 SLOT 0
.ORG $C5F2
.SECTION "TakePartyCaption" FORCE
TakePartyCaption:
    ldx.b captionTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne TakePartyCaptionAt20
    dec.b captionUnitCount
    bit.b #$60
    bne TakePartyCaptionAt20
    inc.b captionPartyCount
    jsr.w AppendPartyCaption
    dec.b armyParam
    bne TakePartyCaptionAt20
    stz.b captionUnitCount
    lda.b #$01
    sta.b armyCounter
    sta.b armyTemp
TakePartyCaptionAt20:
    rts
TakePartyCaptionEnd:
.ENDS

; Test the upper bits in the enemy list.
.BANK 3 SLOT 0
.ORG $C613
.SECTION "TakeEnemyCaption" FORCE
TakeEnemyCaption:
    ldx.b captionTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne TakeEnemyCaptionAt20
    dec.b captionUnitCount
    bit.b #$60
    bne TakeEnemyCaptionAt20
    inc.b captionEnemyCount
    jsr.w AppendEnemyCaption
    dec.b armyParam
    bne TakeEnemyCaptionAt20
    stz.b captionUnitCount
    lda.b #$01
    sta.b armyCounter
    sta.b armyTemp
TakeEnemyCaptionAt20:
    rts
TakeEnemyCaptionEnd:
.ENDS

; Use troop zero. Replace X with C0 for an unavailable
; leader. End both group loops.
.BANK 3 SLOT 0
.ORG $C634
.SECTION "ForcePartyLeader" FORCE
ForcePartyLeader:
    ldx.w #$0000
    inc.b captionPartyCount
    jsr.w AppendPartyCaption
    lda.w wArmyPartyTroop
    bit.b #$E0
    rep #$20
    beq ForcePartyLeaderAt17
    lda.w #$00C0
    sta.w wCaptionX,y
ForcePartyLeaderAt17:
    lda.w $6F3C
    sta.w wCaptionPose,y
    sep #$20
    stz.b captionUnitCount
    lda.b #$01
    sta.b armyCounter
    sta.b armyTemp
    rts
ForcePartyLeaderEnd:
.ENDS

; Start at the enemy base and stop after one actor.
.BANK 3 SLOT 0
.ORG $C65C
.SECTION "ForceEnemyLeader" FORCE
ForceEnemyLeader:
    ldx.w #$0000
    inc.b captionEnemyCount
    jsr.w AppendEnemyCaption
    lda.w wArmyEnemyTroop
    bit.b #$E0
    rep #$20
    beq ForceEnemyLeaderAt17
    lda.w #$00C0
    sta.w wCaptionX,y
ForceEnemyLeaderAt17:
    lda.w $75CC
    sta.w wCaptionPose,y
    sep #$20
    stz.b captionUnitCount
    lda.b #$01
    sta.b armyCounter
    sta.b armyTemp
    rts
ForceEnemyLeaderEnd:
.ENDS

; Exclude the leader. Test the saved roll against 70
; and set marks 04 or 08 for modes 6 and 12.
.BANK 3 SLOT 0
.ORG $C684
.SECTION "RollPartyCaption" FORCE
RollPartyCaption:
    ldx.b captionTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne RollPartyCaptionAt4A
    dec.b captionUnitCount
    bit.b #$60
    bne RollPartyCaptionAt4A
    cpx.w #$0000
    beq RollPartyCaptionAt4A
    lda.b $61
    pha
    jsr.w StepArmyRandom
    pla
    cmp.b #$46
    bcc RollPartyCaptionAt4A
    inc.b captionPartyCount
    jsr.w AppendPartyCaption
    lda.b captionSpawnMode
    cmp.b #$0C
    bne RollPartyCaptionAt2E
    lda.b #$08
    bra RollPartyCaptionAt34
RollPartyCaptionAt2E:
    cmp.b #$06
    bne RollPartyCaptionAt3A
    lda.b #$04
RollPartyCaptionAt34:
    ora.w wArmyPartyMarks,x
    sta.w wArmyPartyMarks,x
RollPartyCaptionAt3A:
    lda.b #$04
    tsb.b armyMessageMode
    dec.b armyParam
    bne RollPartyCaptionAt4A
    stz.b captionUnitCount
    lda.b #$01
    sta.b armyCounter
    sta.b armyTemp
RollPartyCaptionAt4A:
    rts
RollPartyCaptionEnd:
.ENDS

; Apply the same threshold and mark policy on the right.
.BANK 3 SLOT 0
.ORG $C6CF
.SECTION "RollEnemyCaption" FORCE
RollEnemyCaption:
    ldx.b captionTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne RollEnemyCaptionAt4A
    dec.b captionUnitCount
    bit.b #$60
    bne RollEnemyCaptionAt4A
    cpx.w #$0000
    beq RollEnemyCaptionAt4A
    lda.b $61
    pha
    jsr.w StepArmyRandom
    pla
    cmp.b #$46
    bcc RollEnemyCaptionAt4A
    inc.b captionEnemyCount
    jsr.w AppendEnemyCaption
    lda.b captionSpawnMode
    cmp.b #$0C
    bne RollEnemyCaptionAt2E
    lda.b #$08
    bra RollEnemyCaptionAt34
RollEnemyCaptionAt2E:
    cmp.b #$06
    bne RollEnemyCaptionAt3A
    lda.b #$04
RollEnemyCaptionAt34:
    ora.w wArmyEnemyMarks,x
    sta.w wArmyEnemyMarks,x
RollEnemyCaptionAt3A:
    lda.b #$04
    tsb.b armyMessageMode
    dec.b armyParam
    bne RollEnemyCaptionAt4A
    stz.b captionUnitCount
    lda.b #$01
    sta.b armyCounter
    sta.b armyTemp
RollEnemyCaptionAt4A:
    rts
RollEnemyCaptionEnd:
.ENDS

; Require bit three.
.BANK 3 SLOT 0
.ORG $C71A
.SECTION "CheckPartyMarkEight" FORCE
CheckPartyMarkEight:
    lda.b #$08
    bra FilterPartyMarks
CheckPartyMarkEightEnd:
.ENDS

; Require bit two on direct entry. Filter the party by
; the selected mask and request message mode bit two.
.BANK 3 SLOT 0
.ORG $C71E
.SECTION "TakeMarkedPartyCaption" FORCE
TakeMarkedPartyCaption:
    lda.b #$04
FilterPartyMarks:
    sta.b captionTest
    ldx.b captionTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne TakeMarkedPartyCaptionAt2F
    dec.b captionUnitCount
    bit.b #$60
    bne TakeMarkedPartyCaptionAt2F
    lda.w wArmyPartyMarks,x
    bit.b captionTest
    beq TakeMarkedPartyCaptionAt2F
    inc.b captionPartyCount
    jsr.w AppendPartyCaption
    lda.b #$04
    tsb.b armyMessageMode
    dec.b armyParam
    bne TakeMarkedPartyCaptionAt2F
    stz.b captionUnitCount
    lda.b #$01
    sta.b armyCounter
    sta.b armyTemp
TakeMarkedPartyCaptionAt2F:
    rts
TakeMarkedPartyCaptionEnd:
.ENDS

; Require bit three.
.BANK 3 SLOT 0
.ORG $C74E
.SECTION "CheckEnemyMarkEight" FORCE
CheckEnemyMarkEight:
    lda.b #$08
    bra FilterEnemyMarks
CheckEnemyMarkEightEnd:
.ENDS

; Enter with bit two or share the previous bit three path.
.BANK 3 SLOT 0
.ORG $C752
.SECTION "TakeMarkedEnemyCaption" FORCE
TakeMarkedEnemyCaption:
    lda.b #$04
FilterEnemyMarks:
    sta.b captionTest
    ldx.b captionTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne TakeMarkedEnemyCaptionAt2F
    dec.b captionUnitCount
    bit.b #$60
    bne TakeMarkedEnemyCaptionAt2F
    lda.w wArmyEnemyMarks,x
    bit.b captionTest
    beq TakeMarkedEnemyCaptionAt2F
    inc.b captionEnemyCount
    jsr.w AppendEnemyCaption
    lda.b #$04
    tsb.b armyMessageMode
    dec.b armyParam
    bne TakeMarkedEnemyCaptionAt2F
    stz.b captionUnitCount
    lda.b #$01
    sta.b armyCounter
    sta.b armyTemp
TakeMarkedEnemyCaptionAt2F:
    rts
TakeMarkedEnemyCaptionEnd:
.ENDS

; Skip the leader and set mark 08 on accepted troops.
.BANK 3 SLOT 0
.ORG $C782
.SECTION "MarkPartyCaption" FORCE
MarkPartyCaption:
    ldx.b captionTroop
    beq MarkPartyCaptionAt2A
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne MarkPartyCaptionAt2A
    dec.b captionUnitCount
    bit.b #$60
    bne MarkPartyCaptionAt2A
    inc.b captionPartyCount
    jsr.w AppendPartyCaption
    lda.b #$08
    ora.w wArmyPartyMarks,x
    sta.w wArmyPartyMarks,x
    dec.b armyParam
    bne MarkPartyCaptionAt2A
    stz.b captionUnitCount
    lda.b #$01
    sta.b armyCounter
    sta.b armyTemp
MarkPartyCaptionAt2A:
    rts
MarkPartyCaptionEnd:
.ENDS

; Mirror the party mark in the enemy troop list.
.BANK 3 SLOT 0
.ORG $C7AD
.SECTION "MarkEnemyCaption" FORCE
MarkEnemyCaption:
    ldx.b captionTroop
    beq MarkEnemyCaptionAt2A
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne MarkEnemyCaptionAt2A
    dec.b captionUnitCount
    bit.b #$60
    bne MarkEnemyCaptionAt2A
    inc.b captionEnemyCount
    jsr.w AppendEnemyCaption
    lda.b #$08
    ora.w wArmyEnemyMarks,x
    sta.w wArmyEnemyMarks,x
    dec.b armyParam
    bne MarkEnemyCaptionAt2A
    stz.b captionUnitCount
    lda.b #$01
    sta.b armyCounter
    sta.b armyTemp
MarkEnemyCaptionAt2A:
    rts
MarkEnemyCaptionEnd:
.ENDS

; Require bit five at troop offset four. Set mark 08.
.BANK 3 SLOT 0
.ORG $C7D8
.SECTION "CheckPartyTrait" FORCE
CheckPartyTrait:
    ldx.b captionTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne CheckPartyTraitAt2F
    dec.b captionUnitCount
    bit.b #$60
    bne CheckPartyTraitAt2F
    lda.w $6F35,x
    bit.b #$20
    beq CheckPartyTraitAt2F
    lda.w wArmyPartyMarks,x
    ora.b #$08
    sta.w wArmyPartyMarks,x
    inc.b captionPartyCount
    jsr.w AppendPartyCaption
    dec.b armyParam
    bne CheckPartyTraitAt2F
    stz.b captionUnitCount
    lda.b #$01
    sta.b armyCounter
    sta.b armyTemp
CheckPartyTraitAt2F:
    rts
CheckPartyTraitEnd:
.ENDS

; No action in the enemy column.
.BANK 3 SLOT 0
.ORG $C808
.SECTION "SkipEnemyTrait" FORCE
SkipEnemyTrait:
    rts
SkipEnemyTraitEnd:
.ENDS

; Cap the count at twenty and pick offsets from FA:8FF3.
.BANK 3 SLOT 0
.ORG $C809
.SECTION "ScatterPartyCaptions" FORCE
ScatterPartyCaptions:
    ldx.w #$0000
    stx.b captionTest
    stx.b $3A
    lda.w $7F58
    beq ScatterPartyCaptionsAt53
    lda.w $7F59
    sta.b armyParam
    beq ScatterPartyCaptionsAt53
    cmp.b #$14
    bcc ScatterPartyCaptionsAt1B
    lda.b #$14
    sta.b armyParam
ScatterPartyCaptionsAt1B:
    inc.b captionPartyCount
    lda.b captionActors
    sta.b armyFactor
    lda.b #$36
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
    ldx.b captionPrototype
    jsr.w InitializeCaptionActor
    inc.b captionActors
    lda.b #$14
    sta.b armyScale
    jsr.w RollArmyScale
    rep #$20
    lda.b armyScale
    asl a
    asl a
    tax
    lda.l $FA8FF3,x
    sta.w $8241,y
    lda.l $FA8FF5,x
    sta.w $8244,y
    sep #$20
    dec.b armyParam
    bne ScatterPartyCaptionsAt1B
ScatterPartyCaptionsAt53:
    stz.b captionUnitCount
    lda.b #$01
    sta.b armyCounter
    sta.b armyTemp
    rts
ScatterPartyCaptionsEnd:
.ENDS

; No enemy scatter.
.BANK 3 SLOT 0
.ORG $C865
.SECTION "SkipEnemyScatter" FORCE
SkipEnemyScatter:
    rts
SkipEnemyScatterEnd:
.ENDS

; Test the saved roll against 90 before accepting trait 20.
.BANK 3 SLOT 0
.ORG $C866
.SECTION "RollPartyTrait" FORCE
RollPartyTrait:
    ldx.b captionTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne RollPartyTraitAt3A
    dec.b captionUnitCount
    bit.b #$60
    bne RollPartyTraitAt3A
    lda.w $6F35,x
    bit.b #$20
    beq RollPartyTraitAt3A
    lda.b $61
    pha
    jsr.w StepArmyRandom
    pla
    cmp.b #$5A
    bcc RollPartyTraitAt3A
    lda.w wArmyPartyMarks,x
    ora.b #$08
    sta.w wArmyPartyMarks,x
    inc.b captionPartyCount
    jsr.w AppendPartyCaption
    dec.b armyParam
    bne RollPartyTraitAt3A
    stz.b captionUnitCount
    lda.b #$01
    sta.b armyCounter
    sta.b armyTemp
RollPartyTraitAt3A:
    rts
RollPartyTraitEnd:
.ENDS

; No enemy trait test.
.BANK 3 SLOT 0
.ORG $C8A1
.SECTION "SkipEnemyTraitRoll" FORCE
SkipEnemyTraitRoll:
    rts
SkipEnemyTraitRollEnd:
.ENDS
