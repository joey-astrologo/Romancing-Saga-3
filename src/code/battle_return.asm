; Reverse the placement mapping. Copy one battle record back
; to each corresponding field member unless placement is FF.
.BANK 62 SLOT 0
.ORG $EC2F
.SECTION "RestoreBattleMembers" FORCE
RestoreBattleMembers:
    ldx.w #$F000
    stx.b battleActor
    lda.w wPartyCount
    ldx.w #$0000
RestoreBattleMembersLoop0B:
    pha
    phx
    lda.w wBattlePlacement,x
    cmp.b #$FF
    beq RestoreBattleMembersAt2C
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
    sta.b battleTarget
    sep #$20
    jsl.l CopyBattleActor
RestoreBattleMembersAt2C:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    plx
    inx
    pla
    dec a
    bne RestoreBattleMembersLoop0B
    rtl
RestoreBattleMembersEnd:
.ENDS

; Skip requests masked by 0C. Formation mode zero writes the
; global pair. Otherwise pack each placed member low nibble first.
.BANK 62 SLOT 0
.ORG $EC6E
.SECTION "StoreBattleOptions" FORCE
StoreBattleOptions:
    lda.w wBattleRequest
    bit.b #$0C
    bne StoreBattleOptionsAt64
    lda.w wBattleFormation
    cmp.b #$00
    bne StoreBattleOptionsAt26
    lda.w wBattleOptionLo
    sta.b battleWorkA
    lda.w wBattleOptionHi
    asl a
    asl a
    asl a
    asl a
    ora.b battleWorkA
    sta.w $F553
    lda.b $3A
    sta.w $F55A
    bra StoreBattleOptionsAt64
StoreBattleOptionsAt26:
    ldx.w #$F554
    stx.b battleResult
    ldx.w #$0000
StoreBattleOptionsLoop2E:
    phx
    lda.w wBattlePlacement,x
    cmp.b #$FF
    beq StoreBattleOptionsAt58
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.w #$1402
    sta.b battleCommand
    sep #$20
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battleWorkA
    ldy.w #$0001
    lda (battleCommand),y
    asl a
    asl a
    asl a
    asl a
    ora.b battleWorkA
    sta (battleResult)
StoreBattleOptionsAt58:
    ldx.b battleResult
    inx
    stx.b battleResult
    plx
    inx
    cpx.w #$0006
    bne StoreBattleOptionsLoop2E
StoreBattleOptionsAt64:
    rtl
StoreBattleOptionsEnd:
.ENDS

; The global write stores only the shifted high half. The indexed
; member write combines both nibbles before restoring scratch 82.
.BANK 62 SLOT 0
.ORG $ECD3
.SECTION "StoreOneBattleOption" FORCE
StoreOneBattleOption:
    lda.b battleWorkA
    pha
    lda.w wBattleOptionLo
    sta.b battleWorkA
    lda.w wBattleOptionHi
    asl a
    asl a
    asl a
    asl a
    sta.w $F553
    ldx.b battleCommand
    lda.w wBattleActorOptions,x
    sta.b battleWorkA
    lda.w $1403,x
    asl a
    asl a
    asl a
    asl a
    ora.b battleWorkA
    ldx.b battleResult
    sta.w $F554,x
    pla
    sta.b battleWorkA
    rtl
StoreOneBattleOptionEnd:
.ENDS

; Undo the request 04 override from 1901.
.BANK 62 SLOT 0
.ORG $ECFE
.SECTION "RestoreBattleFormation" FORCE
RestoreBattleFormation:
    lda.w wBattleRequest
    bit.b #$04
    beq RestoreBattleFormationAt0D
    lda.w wBattleFormerFormation
    sta.w wBattleSetupFormation
RestoreBattleFormationAt0D:
    rtl
RestoreBattleFormationEnd:
.ENDS

; Check four saved equipment slots starting at actor +6E.
; Copy only listed IDs back to +47.
.BANK 62 SLOT 0
.ORG $ED0C
.SECTION "RestoreBattleWeapons" FORCE
RestoreBattleWeapons:
    ldx.w #$2280
    stx.b battleActor
    lda.b battlePartySize
RestoreBattleWeaponsLoop07:
    pha
    lda.b #$00
    xba
    ldy.w #$006E
RestoreBattleWeaponsLoop0E:
    lda (battleActor),y
    cmp.b #$FF
    beq RestoreBattleWeaponsAt2F
    sta.b $46
    jsr.w TestRestoredWeapon
    bne RestoreBattleWeaponsAt2F
    phy
    rep #$20
    tya
    sec
    sbc.w #$006E
    clc
    adc.w #$0047
    tay
    sep #$20
    lda.b $46
    sta (battleActor),y
    ply
RestoreBattleWeaponsAt2F:
    iny
    cpy.w #$0072
    bne RestoreBattleWeaponsLoop0E
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne RestoreBattleWeaponsLoop07
    rtl
RestoreBattleWeaponsEnd:
.ENDS

; Match against the FF-terminated FE:9FB2 list. Zero means found.
.BANK 62 SLOT 0
.ORG $ED52
.SECTION "TestRestoredWeapon" FORCE
TestRestoredWeapon:
    ldx.w #$0000
TestRestoredWeaponLoop03:
    lda.l $FE9FB2,x
    cmp.b #$FF
    beq TestRestoredWeaponAt16
    cmp.b $46
    beq TestRestoredWeaponAt12
    inx
    bra TestRestoredWeaponLoop03
TestRestoredWeaponAt12:
    lda.b #$00
    bra TestRestoredWeaponAt18
TestRestoredWeaponAt16:
    lda.b #$FF
TestRestoredWeaponAt18:
    rts
TestRestoredWeaponEnd:
.ENDS

; Outcome three clears byte 7A of all field actors unless
; request mask 0C bypasses the cleanup.
.BANK 62 SLOT 0
.ORG $ED6B
.SECTION "ClearEscapeState" FORCE
ClearEscapeState:
    lda.w wBattleRequest
    bit.b #$0C
    bne ClearEscapeStateAt2D
    lda.b battleOutcome
    cmp.b #$03
    bne ClearEscapeStateAt2D
    ldx.w #$F000
    stx.b battleActor
    lda.w wPartyCount
ClearEscapeStateLoop15:
    pha
    ldy.w #$007A
    lda.b #$00
    sta (battleActor),y
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne ClearEscapeStateLoop15
ClearEscapeStateAt2D:
    rtl
ClearEscapeStateEnd:
.ENDS

; Scenario 19. Compare encounter flags and actor against
; three-byte records. A FFFF mask ends the search.
.BANK 62 SLOT 0
.ORG $ED99
.SECTION "CheckBattleResultException" FORCE
CheckBattleResultException:
    lda.w wBattleScenario
    cmp.b #$19
    bne CheckBattleResultExceptionAt34
    rep #$20
    ldx.w #$0000
CheckBattleResultExceptionLoop0C:
    lda.l BattleResultExceptions,x
    cmp.w #$FFFF
    beq CheckBattleResultExceptionAt34
    bit.b battleEncounterFlags
    beq CheckBattleResultExceptionAt2A
    sep #$20
    ldy.w #$0000
    lda (battleCommand),y
    cmp.l BattleResultExceptions+2,x
    bne CheckBattleResultExceptionAt2A
    lda.b #$FF
    bra CheckBattleResultExceptionAt38
CheckBattleResultExceptionAt2A:
    rep #$20
    txa
    clc
    adc.w #$0003
    tax
    bra CheckBattleResultExceptionLoop0C
CheckBattleResultExceptionAt34:
    sep #$20
    lda.b #$00
CheckBattleResultExceptionAt38:
    rtl
CheckBattleResultExceptionEnd:
.ENDS

; Require scenario 19 and the exit flag. Each four-byte record
; matches encounter bits and result, then issues command 13.
.BANK 62 SLOT 0
.ORG $EDE6
.SECTION "PlayScriptedBattleEnd" FORCE
PlayScriptedBattleEnd:
    lda.w wBattleScenario
    cmp.b #$19
    bne PlayScriptedBattleEndAt47
    lda.b battleFlags
    bit.b #$01
    beq PlayScriptedBattleEndAt47
    rep #$20
    ldx.w #$0000
PlayScriptedBattleEndLoop12:
    lda.l BattleEndEffects,x
    cmp.w #$FFFF
    beq PlayScriptedBattleEndAt47
    bit.b battleEncounterFlags
    beq PlayScriptedBattleEndAt3D
    sep #$20
    lda.l BattleEndEffects+2,x
    cmp.b battleOutcome
    bne PlayScriptedBattleEndAt3D
    lda.l BattleEndEffects+3,x
    sta.w wBattleAnimation
    lda.b #$13
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    lda.b #$00
    bra PlayScriptedBattleEndAt4B
PlayScriptedBattleEndAt3D:
    rep #$20
    txa
    clc
    adc.w #$0004
    tax
    bra PlayScriptedBattleEndLoop12
PlayScriptedBattleEndAt47:
    sep #$20
    lda.b #$FF
PlayScriptedBattleEndAt4B:
    rtl
PlayScriptedBattleEndEnd:
.ENDS
