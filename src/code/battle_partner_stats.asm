; Combination flags choose the appropriate FE proficiency routine
; for physical, unarmed or school-based contributions.
.BANK 2 SLOT 0
.ORG $B7F6
.SECTION "ReadPartnerProficiency" FORCE
ReadPartnerProficiency:
    jsr.w LocateSideData
    ldy.w #$0007
    lda [battleAlternate],y
    bit.b #$01
    bne ReadPartnerProficiencyAt2F
    bit.b #$02
    bne ReadPartnerProficiencyAt35
    bit.b #$FC
    bne ReadPartnerProficiencyAt29
    ldy.w #$000A
    lda (battleCommand),y
    cmp.b #$FF
    bne ReadPartnerProficiencyAt23
    jsl.l SetBattleUnarmedLevel
    bra ReadPartnerProficiencyAt39
ReadPartnerProficiencyAt23:
    jsl.l SetBattleWeaponLevel
    bra ReadPartnerProficiencyAt39
ReadPartnerProficiencyAt29:
    jsl.l SetBattleSchoolLevel
    bra ReadPartnerProficiencyAt39
ReadPartnerProficiencyAt2F:
    jsl.l SetCombinedBattleLevel
    bra ReadPartnerProficiencyAt39
ReadPartnerProficiencyAt35:
    jsl.l SetStrongestBattleSchool
ReadPartnerProficiencyAt39:
    rts
ReadPartnerProficiencyEnd:
.ENDS

; Sum proficiency and multiplier separately across available partners
; and divide each by the contributor count.
.BANK 2 SLOT 0
.ORG $B830
.SECTION "AveragePartnerLevels" FORCE
AveragePartnerLevels:
    ldx.b battleActor
    phx
    stz.b battlePartnerIndex
    stz.w wBattleContributors
    stz.w wBattleProficiencySum
    stz.w $0A14
    stz.w wBattleMultiplierSum
    stz.w $0A16
    ldy.w #$0000
AveragePartnerLevelsLoop17:
    phy
    lda (battleCommand),y
    cmp.b #$FF
    beq AveragePartnerLevelsAt4E
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    jsr.w TestParticipantAvailability
    bne AveragePartnerLevelsAt4E
    jsr.w ReadPartnerProficiency
    lda.b battleProficiency
    rep #$20
    and.w #$00FF
    clc
    adc.w wBattleProficiencySum
    sta.w wBattleProficiencySum
    sep #$20
    lda.b battleMultiplier
    rep #$20
    and.w #$00FF
    clc
    adc.w wBattleMultiplierSum
    sta.w wBattleMultiplierSum
    sep #$20
    inc.w wBattleContributors
AveragePartnerLevelsAt4E:
    inc.b battlePartnerIndex
    ply
    iny
    cpy.w #$0005
    bne AveragePartnerLevelsLoop17
    ldx.w wBattleProficiencySum
    stx.b battleDividend
    lda.w wBattleContributors
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    lda.b battleDivisor
    sta.b battleProficiency
    ldx.w wBattleMultiplierSum
    stx.b battleDividend
    lda.w wBattleContributors
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    lda.b battleDivisor
    sta.b battleMultiplier
    plx
    stx.b battleActor
    rts
AveragePartnerLevelsEnd:
.ENDS

; For each contributor sum the selected actor byte and optional
; modifier before computing the mean at 147B.
.BANK 2 SLOT 0
.ORG $B8AD
.SECTION "AveragePartnerStat" FORCE
AveragePartnerStat:
    ldx.b battleActor
    phx
    stz.b battleWorkA
    stz.b battleWorkWord
    stz.b $8B
    ldy.w #$0000
AveragePartnerStatLoop0C:
    phy
    lda (battleCommand),y
    cmp.b #$FF
    beq AveragePartnerStatAt5D
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    jsr.w TestParticipantAvailability
    bne AveragePartnerStatAt5D
    lda.b #$00
    xba
    lda.b battleStatOffset
    tay
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    ldx.w #$0000
AveragePartnerStatLoop34:
    lda.l PartnerStatModifiers,x
    cmp.b #$FF
    beq AveragePartnerStatAt5B
    cmp.b battleStatOffset
    beq AveragePartnerStatAt44
    inx
    inx
    bra AveragePartnerStatLoop34
AveragePartnerStatAt44:
    inx
    lda.b #$00
    xba
    lda.l PartnerStatModifiers,x
    tay
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
AveragePartnerStatAt5B:
    inc.b battleWorkA
AveragePartnerStatAt5D:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    ply
    iny
    cpy.w #$0005
    bne AveragePartnerStatLoop0C
    ldx.b battleWorkWord
    stx.b battleDividend
    lda.b battleWorkA
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    lda.b battleDivisor
    sta.w wBattleSideSpeed
    plx
    stx.b battleActor
    rts
AveragePartnerStatEnd:
.ENDS

; Copy five actor slots. Outside message eight resolve the animation
; and position the result pointer at the first target.
.BANK 2 SLOT 0
.ORG $B93A
.SECTION "StartActionPacket" FORCE
StartActionPacket:
    ldx.w #$0F01
    stx.b battleResult
    lda.b #$01
    sta.w wBattlePacketResults
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$05
StartActionPacketLoop12:
    pha
    lda (battleCommand),y
    sta.w wBattlePacketActor,x
    inx
    iny
    pla
    dec a
    bne StartActionPacketLoop12
    lda.w wBattleMessage
    cmp.b #$08
    beq StartActionPacketAt3B
    jsr.w MarkBoostedAction
    jsr.w SelectBattleAnimation
    jsl.l ChooseBattleAnimation
    rep #$20
    lda.b battleResult
    clc
    adc.w #$001C
    sta.b battleResult
    sep #$20
StartActionPacketAt3B:
    rts
StartActionPacketEnd:
.ENDS

; Actor byte nine bit 40 sets the corresponding packet bit.
.BANK 2 SLOT 0
.ORG $B976
.SECTION "MarkBoostedAction" FORCE
MarkBoostedAction:
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$40
    beq MarkBoostedActionAt11
    lda.w wBattlePacketEffect
    ora.b #$40
    sta.w wBattlePacketEffect
MarkBoostedActionAt11:
    rts
MarkBoostedActionEnd:
.ENDS

; Choose the player, enemy, combination or school animation list
; and assign message two through five.
.BANK 2 SLOT 0
.ORG $B988
.SECTION "SelectBattleAnimation" FORCE
SelectBattleAnimation:
    jsr.w IsSideCommand
    bne SelectBattleAnimationAt44
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    beq SelectBattleAnimationAt44
    ldy.w #$0008
    lda (battleCommand),y
    rep #$20
    and.w #$00FF
    sec
    sbc.w #$0020
    tax
    sep #$20
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$03
    bne SelectBattleAnimationAt31
    lda.l $D7E3E6,x
    pha
    lda.b #$04
    bra SelectBattleAnimationAt6B
SelectBattleAnimationAt31:
    rep #$20
    txa
    sec
    sbc.w #$0030
    tax
    sep #$20
    lda.l $D7E416,x
    pha
    lda.b #$05
    bra SelectBattleAnimationAt6B
SelectBattleAnimationAt44:
    lda.b #$00
    xba
    ldy.w #$0008
    lda (battleCommand),y
    tax
    jsr.w CheckSpecialActionSet
    beq SelectBattleAnimationAt64
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne SelectBattleAnimationAt64
    lda.l $D7E1E6,x
    pha
    lda.b #$02
    bra SelectBattleAnimationAt6B
SelectBattleAnimationAt64:
    lda.l $D7E2E6,x
    pha
    lda.b #$03
SelectBattleAnimationAt6B:
    sta.w wBattleMessage
    pla
    sta.w wBattleAnimation
    rts
SelectBattleAnimationEnd:
.ENDS
