; Set high bits on active party bounds. For enemies, start
; clear and mark those with no further overlapping enemy.
.BANK 62 SLOT 0
.ORG $E558
.SECTION "UpdateBattleFrontLine" FORCE
UpdateBattleFrontLine:
    ldx.b battleCommand
    phx
    ldx.w #$164B
    stx.b battleCommand
    lda.b battlePartySize
UpdateBattleFrontLineLoop0A:
    pha
    ldy.w #$0000
    lda (battleCommand),y
    cmp.b #$FF
    beq UpdateBattleFrontLineAt1D
    ldy.w #$0000
    lda (battleCommand),y
    ora.b #$80
    sta (battleCommand),y
UpdateBattleFrontLineAt1D:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$0009
    sta.b battleCommand
    sep #$20
    pla
    dec a
    bne UpdateBattleFrontLineLoop0A
    ldx.w #$1681
    stx.b battleCommand
    lda.b battleEnemyCount
UpdateBattleFrontLineLoop34:
    pha
    ldy.w #$0000
    lda (battleCommand),y
    cmp.b #$FF
    beq UpdateBattleFrontLineAt55
    and.b #$7F
    sta (battleCommand),y
    jsr.w TestForcedEnemyReach
    beq UpdateBattleFrontLineAt55
    jsr.w TestEnemyCover
    bne UpdateBattleFrontLineAt55
    ldy.w #$0000
    lda (battleCommand),y
    ora.b #$80
    sta (battleCommand),y
UpdateBattleFrontLineAt55:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$0009
    sta.b battleCommand
    sep #$20
    pla
    dec a
    bne UpdateBattleFrontLineLoop34
    plx
    stx.b battleCommand
    rtl
UpdateBattleFrontLineEnd:
.ENDS

; Mode 0C can set the bit directly and bypass comparison
; for formation 0D or the second enemy.
.BANK 62 SLOT 0
.ORG $E5C1
.SECTION "TestForcedEnemyReach" FORCE
TestForcedEnemyReach:
    lda.w wBattleMode
    cmp.b #$0C
    bne TestForcedEnemyReachAt21
    lda.b battleFormation
    and.b #$7F
    cmp.b #$0D
    beq TestForcedEnemyReachAt16
    ldx.b battleCommand
    cpx.w #$168A
    beq TestForcedEnemyReachAt1F
TestForcedEnemyReachAt16:
    ldy.w #$0000
    lda (battleCommand),y
    ora.b #$80
    sta (battleCommand),y
TestForcedEnemyReachAt1F:
    lda.b #$00
TestForcedEnemyReachAt21:
    rts
TestForcedEnemyReachEnd:
.ENDS

; Compare against other valid records whose right edge lies
; farther right. Return FF if the vertical intervals overlap.
.BANK 62 SLOT 0
.ORG $E5E3
.SECTION "TestEnemyCover" FORCE
TestEnemyCover:
    lda.b battleWorkA
    pha
    ldx.b battleResult
    phx
    ldx.w #$1681
    stx.b battleResult
    lda.b battleEnemyCount
TestEnemyCoverLoop0D:
    pha
    ldx.b battleCommand
    cpx.b battleResult
    beq TestEnemyCoverAt41
    ldy.w #$0000
    lda (battleResult),y
    cmp.b #$FF
    beq TestEnemyCoverAt41
    ldy.w #$0006
    lda (battleCommand),y
    sta.b battleWorkA
    lda (battleResult),y
    cmp.b battleWorkA
    beq TestEnemyCoverAt41
    bcc TestEnemyCoverAt41
    ldy.w #$0003
    jsl.l CheckCoverTop
    beq TestEnemyCoverAt5B
    jsl.l CheckCoverBottom
    beq TestEnemyCoverAt5B
    jsl.l CheckCoverEnclosure
    beq TestEnemyCoverAt5B
TestEnemyCoverAt41:
    rep #$20
    lda.b battleResult
    clc
    adc.w #$0009
    sta.b battleResult
    sep #$20
    pla
    dec a
    bne TestEnemyCoverLoop0D
    plx
    stx.b battleResult
    pla
    sta.b battleWorkA
    lda.b #$00
    bra TestEnemyCoverAt64
TestEnemyCoverAt5B:
    pla
    plx
    stx.b battleResult
    pla
    sta.b battleWorkA
    lda.b #$FF
TestEnemyCoverAt64:
    rts
TestEnemyCoverEnd:
.ENDS

; Test whether the other top is inside this interval.
.BANK 62 SLOT 0
.ORG $E648
.SECTION "CheckCoverTop" FORCE
CheckCoverTop:
    phy
    lda (battleCommand),y
    sta.b battleWorkA
    lda (battleResult),y
    cmp.b battleWorkA
    bcs CheckCoverTopAt0D
    bra CheckCoverTopAt1F
CheckCoverTopAt0D:
    sta.b battleWorkA
    rep #$20
    tya
    clc
    adc.w #$0002
    tay
    sep #$20
    lda (battleCommand),y
    cmp.b battleWorkA
    bcs CheckCoverTopAt24
CheckCoverTopAt1F:
    ply
    lda.b #$FF
    bra CheckCoverTopAt27
CheckCoverTopAt24:
    ply
    lda.b #$00
CheckCoverTopAt27:
    rtl
CheckCoverTopEnd:
.ENDS

; Test whether the other bottom is inside this interval.
.BANK 62 SLOT 0
.ORG $E670
.SECTION "CheckCoverBottom" FORCE
CheckCoverBottom:
    phy
    lda (battleCommand),y
    sta.b battleWorkA
    rep #$20
    tya
    clc
    adc.w #$0002
    tay
    sep #$20
    lda (battleResult),y
    cmp.b battleWorkA
    bcc CheckCoverBottomAt1D
    sta.b battleWorkA
    lda (battleCommand),y
    cmp.b battleWorkA
    bcs CheckCoverBottomAt22
CheckCoverBottomAt1D:
    ply
    lda.b #$FF
    bra CheckCoverBottomAt25
CheckCoverBottomAt22:
    ply
    lda.b #$00
CheckCoverBottomAt25:
    rtl
CheckCoverBottomEnd:
.ENDS

; Test for another interval spanning both endpoints.
.BANK 62 SLOT 0
.ORG $E696
.SECTION "CheckCoverEnclosure" FORCE
CheckCoverEnclosure:
    phy
    lda (battleCommand),y
    sta.b battleWorkA
    lda (battleResult),y
    cmp.b battleWorkA
    bcs CheckCoverEnclosureAt1F
    rep #$20
    tya
    clc
    adc.w #$0002
    tay
    sep #$20
    lda (battleResult),y
    sta.b battleWorkA
    lda (battleCommand),y
    cmp.b battleWorkA
    bcc CheckCoverEnclosureAt24
CheckCoverEnclosureAt1F:
    ply
    lda.b #$FF
    bra CheckCoverEnclosureAt27
CheckCoverEnclosureAt24:
    ply
    lda.b #$00
CheckCoverEnclosureAt27:
    rtl
CheckCoverEnclosureEnd:
.ENDS

; Only party commands. Use the high nibble at action +0C
; as MSB-first bit index into FE:373F by member. Decrement cost on hit.
.BANK 62 SLOT 0
.ORG $E6BE
.SECTION "ApplyMemberDiscount" FORCE
ApplyMemberDiscount:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne ApplyMemberDiscountAt45
    ldx.w #$8000
    stx.b battleWorkWord
    ldy.w #$000C
    lda [battleData],y
    and.b #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    beq ApplyMemberDiscountAt27
    rep #$20
    and.w #$00FF
ApplyMemberDiscountLoop20:
    lsr.b battleWorkWord
    dec a
    bne ApplyMemberDiscountLoop20
    sep #$20
ApplyMemberDiscountAt27:
    ldy.w #$0000
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FE373F,x
    bit.b battleWorkWord
    sep #$20
    beq ApplyMemberDiscountAt43
    dec.b battlePointCost
    lda.b #$00
    bra ApplyMemberDiscountAt45
ApplyMemberDiscountAt43:
    lda.b #$FF
ApplyMemberDiscountAt45:
    rtl
ApplyMemberDiscountEnd:
.ENDS

; Scenario 19 modes 0A..0C map special IDs in the packet.
.BANK 62 SLOT 0
.ORG $E704
.SECTION "RemapBattleOrigin" FORCE
RemapBattleOrigin:
    lda.w wBattleScenario
    cmp.b #$19
    bne RemapBattleOriginAt40
    lda.w wBattleMode
    cmp.b #$0A
    bne RemapBattleOriginAt1C
    lda.w wBattlePacketActor
    bit.b #$80
    beq RemapBattleOriginAt40
    lda.b #$80
    sta.w wBattlePacketActor
    bra RemapBattleOriginAt40
RemapBattleOriginAt1C:
    cmp.b #$0B
    bne RemapBattleOriginAt2F
    lda.w wBattlePacketActor
    cmp.w wBattleGuestSlot
    bne RemapBattleOriginAt40
    lda.b #$81
    sta.w wBattlePacketActor
    bra RemapBattleOriginAt40
RemapBattleOriginAt2F:
    cmp.b #$0C
    bne RemapBattleOriginAt40
    lda.w wBattlePacketActor
    cmp.w wBattleGuestSlot
    bne RemapBattleOriginAt40
    lda.b #$83
    sta.w wBattlePacketActor
RemapBattleOriginAt40:
    rtl
RemapBattleOriginEnd:
.ENDS

; Apply the same aliases to a result. Mode 0A can suppress
; a duplicate. Mode 0C can insert command E4.
.BANK 62 SLOT 0
.ORG $E745
.SECTION "RemapBattleResult" FORCE
RemapBattleResult:
    lda.w wBattleScenario
    cmp.b #$19
    bne RemapBattleResultAt80
    lda.w wBattleMode
    cmp.b #$0A
    bne RemapBattleResultAt2E
    ldy.w #$0000
    lda (battleResult),y
    bit.b #$80
    beq RemapBattleResultAt80
    lda.b #$80
    sta (battleResult),y
    lda.w wBattlePacketResults
    cmp.b #$01
    beq RemapBattleResultAt80
    lda.w $0F2B
    bit.b #$80
    beq RemapBattleResultAt80
    dec.w wBattlePacketResults
    bra RemapBattleResultAt80
RemapBattleResultAt2E:
    cmp.b #$0B
    bne RemapBattleResultAt42
    ldy.w #$0000
    lda (battleResult),y
    cmp.w wBattleGuestSlot
    bne RemapBattleResultAt80
    lda.b #$81
    sta (battleResult),y
    bra RemapBattleResultAt80
RemapBattleResultAt42:
    cmp.b #$0C
    bne RemapBattleResultAt80
    ldy.w #$0000
    lda (battleResult),y
    cmp.w wBattleGuestSlot
    bne RemapBattleResultAt56
    lda.b #$83
    sta (battleResult),y
    bra RemapBattleResultAt80
RemapBattleResultAt56:
    cmp.b #$81
    bne RemapBattleResultAt80
    lda.w $2087
    bit.b #$80
    bne RemapBattleResultAt80
    lda.b battleFormation
    and.b #$7F
    cmp.b #$0D
    bne RemapBattleResultAt80
    lda.w $15AC
    cmp.b #$00
    beq RemapBattleResultAt80
    lda.w $15A6
    sta.w $15AB
    lda.b #$00
    sta.w $15AD
    lda.b #$E4
    sta.w $15AE
RemapBattleResultAt80:
    rtl
RemapBattleResultEnd:
.ENDS

; Encounter flags 0030 replace guest IDs in fourteen-byte results
; by enemy count with high bit set.
.BANK 62 SLOT 0
.ORG $E7C6
.SECTION "RemapGuestResults" FORCE
RemapGuestResults:
    rep #$20
    lda.w $0903
    bit.w #$0030
    sep #$20
    beq RemapGuestResultsAt35
    ldx.w #$0F1D
    stx.b battleResult
    lda.w wBattlePacketResults
RemapGuestResultsLoop14:
    pha
    ldy.w #$0000
    lda (battleResult),y
    cmp.w wBattleGuestSlot
    bne RemapGuestResultsAt25
    lda.b battleEnemyCount
    ora.b #$80
    sta (battleResult),y
RemapGuestResultsAt25:
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    pla
    dec a
    bne RemapGuestResultsLoop14
RemapGuestResultsAt35:
    rtl
RemapGuestResultsEnd:
.ENDS

; Request 02 clears 1318 and enters the short FE exit.
.BANK 62 SLOT 0
.ORG $E7FC
.SECTION "EndBattleDemo" FORCE
EndBattleDemo:
    lda.w wBattleRequest
    bit.b #$02
    beq EndBattleDemoAt10
    lda.b #$00
    sta.w wOpeningAdvance
    jml.l InstallFeHandlers
EndBattleDemoAt10:
    rtl
EndBattleDemoEnd:
.ENDS

; Write ID 42 to the first empty slot in +37..3E. Full does nothing.
.BANK 62 SLOT 0
.ORG $E80D
.SECTION "LearnBattleTechnique" FORCE
LearnBattleTechnique:
    ldy.w #$0037
LearnBattleTechniqueLoop03:
    lda (battleActor),y
    cmp.b #$FF
    beq LearnBattleTechniqueAt11
    iny
    cpy.w #$003F
    bne LearnBattleTechniqueLoop03
    bra LearnBattleTechniqueAt15
LearnBattleTechniqueAt11:
    lda.b battleActionID
    sta (battleActor),y
LearnBattleTechniqueAt15:
    rtl
LearnBattleTechniqueEnd:
.ENDS

; Return zero for any FF technique slot.
.BANK 62 SLOT 0
.ORG $E823
.SECTION "CheckBattleTechniqueSpace" FORCE
CheckBattleTechniqueSpace:
    ldy.w #$0037
CheckBattleTechniqueSpaceLoop03:
    lda (battleActor),y
    cmp.b #$FF
    beq CheckBattleTechniqueSpaceAt13
    iny
    cpy.w #$003F
    bne CheckBattleTechniqueSpaceLoop03
    lda.b #$FF
    bra CheckBattleTechniqueSpaceAt15
CheckBattleTechniqueSpaceAt13:
    lda.b #$00
CheckBattleTechniqueSpaceAt15:
    rtl
CheckBattleTechniqueSpaceEnd:
.ENDS

; Apply the same capacity check to the target, preserving B8.
.BANK 62 SLOT 0
.ORG $E839
.SECTION "CheckTargetTechniqueSpace" FORCE
CheckTargetTechniqueSpace:
    ldx.b battleActor
    phx
    ldx.b battleTarget
    stx.b battleActor
    jsl.l CheckBattleTechniqueSpace
    bne CheckTargetTechniqueSpaceAt14
    plx
    stx.b battleActor
    lda.b #$00
    bra CheckTargetTechniqueSpaceAt19
CheckTargetTechniqueSpaceAt14:
    plx
    stx.b battleActor
    lda.b #$FF
CheckTargetTechniqueSpaceAt19:
    rtl
CheckTargetTechniqueSpaceEnd:
.ENDS

; Return FF for a match. An empty slot ends the search.
.BANK 62 SLOT 0
.ORG $E853
.SECTION "HasBattleTechnique" FORCE
HasBattleTechnique:
    ldy.w #$0037
HasBattleTechniqueLoop03:
    lda (battleActor),y
    cmp.b #$FF
    beq HasBattleTechniqueAt0D
    cmp.b battleActionID
    beq HasBattleTechniqueAt17
HasBattleTechniqueAt0D:
    iny
    cpy.w #$003F
    bne HasBattleTechniqueLoop03
    lda.b #$00
    bra HasBattleTechniqueAt19
HasBattleTechniqueAt17:
    lda.b #$FF
HasBattleTechniqueAt19:
    rtl
HasBattleTechniqueEnd:
.ENDS

; Apply the same search to the target.
.BANK 62 SLOT 0
.ORG $E86D
.SECTION "HasTargetTechnique" FORCE
HasTargetTechnique:
    ldx.b battleActor
    phx
    ldx.b battleTarget
    stx.b battleActor
    jsl.l HasBattleTechnique
    bne HasTargetTechniqueAt14
    plx
    stx.b battleActor
    lda.b #$00
    bra HasTargetTechniqueAt19
HasTargetTechniqueAt14:
    plx
    stx.b battleActor
    lda.b #$FF
HasTargetTechniqueAt19:
    rtl
HasTargetTechniqueEnd:
.ENDS

; Copy 256 bytes to 2740 for a nested display.
.BANK 62 SLOT 0
.ORG $E887
.SECTION "SaveBattlePacket" FORCE
SaveBattlePacket:
    ldx.w #$0000
SaveBattlePacketLoop03:
    lda.w wBattleMessage,x
    sta.w wBattlePacketCopy,x
    inx
    cpx.w #$0100
    bne SaveBattlePacketLoop03
    rtl
SaveBattlePacketEnd:
.ENDS

; Copy 256 bytes back from 2740.
.BANK 62 SLOT 0
.ORG $E897
.SECTION "RestoreBattlePacket" FORCE
RestoreBattlePacket:
    ldx.w #$0000
RestoreBattlePacketLoop03:
    lda.w wBattlePacketCopy,x
    sta.w wBattleMessage,x
    inx
    cpx.w #$0100
    bne RestoreBattlePacketLoop03
    rtl
RestoreBattlePacketEnd:
.ENDS

; Clamp 83 minus 84 to -10..10. Select one of two curves by byte 85.
.BANK 62 SLOT 0
.ORG $E8A7
.SECTION "LookupBattleChance" FORCE
LookupBattleChance:
    lda.b #$00
    xba
    lda.b battleWorkB
    cmp.b battleWorkC
    bcs LookupBattleChanceAt20
    lda.b battleWorkC
    sec
    sbc.b battleWorkB
    cmp.b #$0A
    beq LookupBattleChanceAt16
    bcc LookupBattleChanceAt16
    lda.b #$0A
LookupBattleChanceAt16:
    sta.b $86
    lda.b #$0A
    sec
    sbc.b $86
    tax
    bra LookupBattleChanceAt2F
LookupBattleChanceAt20:
    sec
    sbc.b battleWorkC
    cmp.b #$0A
    beq LookupBattleChanceAt2B
    bcc LookupBattleChanceAt2B
    lda.b #$0A
LookupBattleChanceAt2B:
    clc
    adc.b #$0A
    tax
LookupBattleChanceAt2F:
    lda.b battleWorkD
    bne LookupBattleChanceAt39
    lda.l $FE3180,x
    bra LookupBattleChanceAt3D
LookupBattleChanceAt39:
    lda.l $FE3195,x
LookupBattleChanceAt3D:
    rtl
LookupBattleChanceEnd:
.ENDS
