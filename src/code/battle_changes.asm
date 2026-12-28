; Search FE:670B for the full flagged ID in five-byte rows.
; Effect FE takes the special stage return instead of replacing the ID.
.BANK 2 SLOT 0
.ORG $F1F9
.SECTION "TryEnemyTransformation" FORCE
TryEnemyTransformation:
    lda.b battleRound
    sta.w wBattleTransformRound
    rep #$20
    ldy.w #$0000
    lda (battleTarget),y
    sta.b battleWorkWord
    ldx.w #$0000
TryEnemyTransformationLoop11:
    lda.l $FE670B,x
    cmp.w #$FFFF
    beq TryEnemyTransformationAt26
    cmp.b battleWorkWord
    beq TryEnemyTransformationAt2C
    txa
    clc
    adc.w #$0005
    tax
    bra TryEnemyTransformationLoop11
TryEnemyTransformationAt26:
    sep #$20
    lda.b #$00
    bra TryEnemyTransformationAt4D
TryEnemyTransformationAt2C:
    sep #$20
    lda.l $FE670F,x
    cmp.b #$FE
    bne TryEnemyTransformationAt3B
    jsr.w MarkStageCleared
    bra TryEnemyTransformationAt4B
TryEnemyTransformationAt3B:
    sta.w wBattleStageEffect
    rep #$20
    lda.l $FE670D,x
    sta (battleTarget),y
    sep #$20
    jsr.w ExpandTransformedEnemy
TryEnemyTransformationAt4B:
    lda.b #$FF
TryEnemyTransformationAt4D:
    rts
TryEnemyTransformationEnd:
.ENDS

; Rebuild stats and equipment, update encounter unlocks and set the notice flag.
.BANK 2 SLOT 0
.ORG $F247
.SECTION "ExpandTransformedEnemy" FORCE
ExpandTransformedEnemy:
    ldx.b battleCommand
    phx
    ldx.b battleResult
    phx
    ldx.b battleTarget
    phx
    ldx.b battleActor
    phx
    ldx.w #$1681
    stx.b battleCommand
    ldx.b battleTarget
    stx.b battleActor
    jsr.w LocateEnemyTemplate
    jsr.w ExpandEnemyTemplate
    jsl.l ComputeBattleWeaponMask
    jsl.l ComputeBattleSchoolMask
    jsr.w ApplyBattleArmor
    jsl.l FindBattleGuard
    jsl.l SnapshotBattleValues
    jsl.l SetSingleEnemyFlag
    jsr.w CheckSingleEnemyUnlock
    lda.b feRowFlags
    ora.b #$04
    sta.b feRowFlags
    rep #$20
    lda.b battleEncounterFlags
    bit.w #$0004
    sep #$20
    beq ExpandTransformedEnemyAt49
    jsr.w SetTransformedSprite
ExpandTransformedEnemyAt49:
    plx
    stx.b battleActor
    plx
    stx.b battleTarget
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
    rts
ExpandTransformedEnemyEnd:
.ENDS

; Preserve the full ID for the scene and copy the low thirteen bits to bounds.
.BANK 2 SLOT 0
.ORG $F29D
.SECTION "SetTransformedSprite" FORCE
SetTransformedSprite:
    rep #$20
    ldy.w #$0000
    lda (battleTarget),y
    sta.w wBattleTransformId
    and.w #$1FFF
    sta.w $1682
    sep #$20
    lda.w wBattleStageEffect
    cmp.b #$FF
    beq SetTransformedSpriteAt1F
    lda.b feRowFlags
    ora.b #$01
    sta.b feRowFlags
SetTransformedSpriteAt1F:
    rts
SetTransformedSpriteEnd:
.ENDS

; Consume the pending effect and present message 11.
.BANK 2 SLOT 0
.ORG $F2BD
.SECTION "ShowTransformationCue" FORCE
ShowTransformationCue:
    lda.b feRowFlags
    bit.b #$01
    beq ShowTransformationCueAt1C
    and.b #$FE
    sta.b feRowFlags
    inc.w wBattleSceneCount
    lda.w wBattleStageEffect
    sta.w wBattleAnimation
    lda.b #$11
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
ShowTransformationCueAt1C:
    rts
ShowTransformationCueEnd:
.ENDS

; Show the score and rebuild the opponent list. The fifth change
; also uses a local packed message.
.BANK 2 SLOT 0
.ORG $F2DA
.SECTION "AdvanceDuelEnemy" FORCE
AdvanceDuelEnemy:
    lda.b feRowFlags
    bit.b #$08
    beq AdvanceDuelEnemyAt6A
    and.b #$F7
    sta.b feRowFlags
    ldx.b battleCommand
    phx
    ldx.b battleResult
    phx
    ldx.b battleTarget
    phx
    ldx.b battleActor
    phx
    lda.b battleFlags
    and.b #$FE
    sta.b battleFlags
    jsl.l SaveBattlePacket
    jsr.w ShowDuelResult
    jsl.l ClearBattlePacket
    stz.b battleRound
    jsr.w AssembleEnemyGroup
    lda.b #$80
    sta.b battleCommandSide
    jsr.w ShowDuelSlot
    ldx.w #$0000
    stx.w wBattlePacketCount
    lda.b #$0C
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l RestoreBattlePacket
    plx
    stx.b battleActor
    plx
    stx.b battleTarget
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
    lda.w wBattleDuelIndex
    cmp.b #$05
    bne AdvanceDuelEnemyAt6A
    ldx.w #$F345
    stx.b battleData
    lda.b #$C2
    sta.b battleDataBank
    jsr.w ShowPackedBattleMessage
    lda.b #$01
    sta.w wBattleSceneCount
AdvanceDuelEnemyAt6A:
    rts
AdvanceDuelEnemyEnd:
.ENDS

; Display the first packed message unless the list pointer is FFFF.
.BANK 2 SLOT 0
.ORG $F346
.SECTION "ShowEncounterIntroduction" FORCE
ShowEncounterIntroduction:
    ldx.w wBattleMessageList
    cpx.w #$FFFF
    beq ShowEncounterIntroductionAt14
    lda.b #$FE
    sta.b battleDataBank
    ldx.w wBattleMessageList
    stx.b battleData
    jsr.w ShowPackedBattleMessage
ShowEncounterIntroductionAt14:
    rts
ShowEncounterIntroductionEnd:
.ENDS

; The first enemy selects offsets one and two on rounds two and three.
.BANK 2 SLOT 0
.ORG $F35B
.SECTION "ShowEncounterRoundText" FORCE
ShowEncounterRoundText:
    ldx.w wBattleMessageList
    cpx.w #$FFFF
    beq ShowEncounterRoundTextAt30
    ldy.w #$0000
    lda (battleCommand),y
    cmp.b #$80
    bne ShowEncounterRoundTextAt30
    lda.b battleRound
    cmp.b #$02
    bcc ShowEncounterRoundTextAt30
    cmp.b #$04
    bcs ShowEncounterRoundTextAt30
    rep #$20
    and.w #$00FF
    dec a
    clc
    adc.w wBattleMessageList
    sta.b battleData
    sep #$20
    lda.b #$FE
    sta.b battleDataBank
    jsr.w ShowPackedBattleMessage
ShowEncounterRoundTextAt30:
    rts
ShowEncounterRoundTextEnd:
.ENDS

; Byte three applies when the first enemy is removed.
.BANK 2 SLOT 0
.ORG $F38C
.SECTION "ShowFirstEnemyExitText" FORCE
ShowFirstEnemyExitText:
    ldx.w wBattleMessageList
    cpx.w #$FFFF
    beq ShowFirstEnemyExitTextAt23
    lda.w $2007
    bit.b #$80
    beq ShowFirstEnemyExitTextAt23
    rep #$20
    lda.w wBattleMessageList
    clc
    adc.w #$0003
    sta.b battleData
    sep #$20
    lda.b #$FE
    sta.b battleDataBank
    jsr.w ShowPackedBattleMessage
ShowFirstEnemyExitTextAt23:
    rts
ShowFirstEnemyExitTextEnd:
.ENDS

; Consume the changed flag and use up to five entries starting at byte four.
.BANK 2 SLOT 0
.ORG $F3B0
.SECTION "ShowTransformationText" FORCE
ShowTransformationText:
    ldx.w wBattleMessageList
    cpx.w #$FFFF
    beq ShowTransformationTextAt30
    lda.b feRowFlags
    bit.b #$04
    beq ShowTransformationTextAt30
    and.b #$FB
    sta.b feRowFlags
    lda.w wBattleSceneCount
    cmp.b #$05
    bcs ShowTransformationTextAt30
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0004
    adc.w wBattleMessageList
    sta.b battleData
    sep #$20
    lda.b #$FE
    sta.b battleDataBank
    jsr.w ShowPackedBattleMessage
ShowTransformationTextAt30:
    rts
ShowTransformationTextEnd:
.ENDS

; Enemy removal can use the same indexed range without clearing the flag.
.BANK 2 SLOT 0
.ORG $F3E1
.SECTION "ShowEnemyStageText" FORCE
ShowEnemyStageText:
    ldx.w wBattleMessageList
    cpx.w #$FFFF
    beq ShowEnemyStageTextAt2D
    lda.w $2007
    bit.b #$80
    beq ShowEnemyStageTextAt2D
    lda.w wBattleSceneCount
    cmp.b #$05
    bcs ShowEnemyStageTextAt2D
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0004
    adc.w wBattleMessageList
    sta.b battleData
    sep #$20
    lda.b #$FE
    sta.b battleDataBank
    jsr.w ShowPackedBattleMessage
ShowEnemyStageTextAt2D:
    rts
ShowEnemyStageTextEnd:
.ENDS

; Read the packed message four bytes past the counted word payload base.
.BANK 2 SLOT 0
.ORG $F40F
.SECTION "ShowEncounterExitText" FORCE
ShowEncounterExitText:
    ldx.w wBattleModeData
    stx.b battleData
    lda.b #$FE
    sta.b battleDataBank
    ldy.w #$0000
    lda [battleData],y
    rep #$20
    and.w #$00FF
    asl a
    clc
    inc a
    adc.b battleData
    adc.w #$0003
    sta.b battleData
    sep #$20
    lda [battleData]
    cmp.b #$FF
    beq ShowEncounterExitTextAt42
    lda.b battleGrowthFlags
    ora.b #$80
    sta.b battleGrowthFlags
    jsr.w ShowPackedBattleMessage
    lda.b battleGrowthFlags
    and.b #$7F
    sta.b battleGrowthFlags
    jsl.l AwaitBattlePress
    lda.b battleOutcome
    cmp.b #$04
    beq ShowEncounterExitTextAt42
    jsl.l ResetBattleLayer
ShowEncounterExitTextAt42:
    rts
ShowEncounterExitTextEnd:
.ENDS

; Temporarily replace the actor count, equipment and animation in the packet.
.BANK 2 SLOT 0
.ORG $F452
.SECTION "PlaySecondWeaponCue" FORCE
PlaySecondWeaponCue:
    lda.b feRowFlags
    bit.b #$40
    beq PlaySecondWeaponCueAt2E
    jsl.l SaveBattlePacket
    lda.b #$01
    sta.w wBattlePacketCount
    lda.w wBattleOtherWeapon
    sta.w wBattlePacketEquipment
    lda.b #$00
    xba
    lda.w wBattleOtherAction
    tax
    lda.l $D7E1E6,x
    sta.w wBattleAnimation
    stz.w wBattlePacketEffect
    jsl.l RunBattleAnimation
    jsl.l RestoreBattlePacket
PlaySecondWeaponCueAt2E:
    lda.b feRowFlags
    and.b #$9F
    sta.b feRowFlags
    rts
PlaySecondWeaponCueEnd:
.ENDS

; Use the slot at 1600 for a nested action from the selected fallen member.
.BANK 2 SLOT 0
.ORG $F487
.SECTION "ExecuteSwapAttack" FORCE
ExecuteSwapAttack:
    lda.b battleOrderFlags
    bit.b #$40
    bne ExecuteSwapAttackAt08
    bra ExecuteSwapAttackAt77
ExecuteSwapAttackAt08:
    ldx.b battleCommand
    phx
    ldx.b battleResult
    phx
    ldx.b battleTarget
    phx
    ldx.b battleActor
    phx
    ldx.b battleData
    phx
    lda.b battleDataBank
    pha
    lda.b battleModeBits
    ora.b #$02
    sta.b battleModeBits
    lda.b battleActionBits
    ora.b #$10
    sta.b battleActionBits
    ldx.w #$1600
    stx.b battleCommand
    ldy.w #$0000
    lda.w wBattleSwapSlot
    sta (battleCommand),y
    ldy.w #$0005
    lda.w wBattleSwapPartner
    sta (battleCommand),y
    jsr.w LocateCommandActor
    jsr.w LocateCommandTarget
    jsr.w SetSwapWeapon
    jsr.w LocateBattleAction
    jsr.w PrepareActionEffect
    jsr.w FinalizeCommandActors
    jsr.w FillTargetFlags
    jsr.w PresentCommandResult
    lda.b battleModeBits
    and.b #$FD
    sta.b battleModeBits
    lda.b battleActionBits
    and.b #$EF
    sta.b battleActionBits
    lda.b battleOrderFlags
    and.b #$BF
    sta.b battleOrderFlags
    pla
    sta.b battleDataBank
    plx
    stx.b battleData
    plx
    stx.b battleActor
    plx
    stx.b battleTarget
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
ExecuteSwapAttackAt77:
    rts
ExecuteSwapAttackEnd:
.ENDS

; Assign the default attack for a permitted class or choose unarmed.
.BANK 2 SLOT 0
.ORG $F4FF
.SECTION "SetSwapWeapon" FORCE
SetSwapWeapon:
    ldy.w #$0047
    lda (battleActor),y
    cmp.b #$FF
    beq SetSwapWeaponAt4A
    ldy.w #$000A
    sta (battleCommand),y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$F8
    cmp.b #$48
    beq SetSwapWeaponAt4A
    cmp.b #$50
    beq SetSwapWeaponAt4A
    cmp.b #$58
    beq SetSwapWeaponAt4A
    cmp.b #$68
    beq SetSwapWeaponAt4A
    cmp.b #$C0
    beq SetSwapWeaponAt4A
    jsr.w ShiftBattleRightThree
    sta.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    lda.l romWeaponActions,x
    cmp.b #$FF
    bne SetSwapWeaponAt53
SetSwapWeaponAt4A:
    ldy.w #$000A
    lda.b #$FF
    sta (battleCommand),y
    lda.b #$00
SetSwapWeaponAt53:
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$00
    sta (battleCommand),y
    rts
SetSwapWeaponEnd:
.ENDS

; Increment victories and opponent index. Disable current commands
; when more opponents remain.
.BANK 2 SLOT 0
.ORG $F55F
.SECTION "AdvanceDuelScore" FORCE
AdvanceDuelScore:
    inc.w wBattleDuelWins
    inc.w wBattleDuelIndex
    lda.w wBattleDuelIndex
    cmp.w wBattleDuelParam
    beq AdvanceDuelScoreAt1F
    lda.b feRowFlags
    ora.b #$08
    sta.b feRowFlags
    lda.b #$0D
    sta.w $1542
    sta.w $159C
    sta.w $15AB
AdvanceDuelScoreAt1F:
    rts
AdvanceDuelScoreEnd:
.ENDS

; Mode 0E can refill vacancies up to the layout capacity.
.BANK 2 SLOT 0
.ORG $F57F
.SECTION "TryWaveRefill" FORCE
TryWaveRefill:
    lda.w wBattleMode
    cmp.b #$0E
    bne TryWaveRefillAt32
    lda.w wBattleModeByteB
    beq TryWaveRefillAt32
    lda.b battleEnemiesStanding
    cmp.w $095A
    beq TryWaveRefillAt32
    jsl.l ClearBattlePacket
    jsr.w LocateEnemyLayout
    jsr.w ReserveWaveSprites
    jsr.w ScanEmptyEnemySlots
    lda.w wBattlePacketActor
    beq TryWaveRefillAt32
    lda.b #$0C
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l CountStandingEnemies
TryWaveRefillAt32:
    rts
TryWaveRefillEnd:
.ENDS

; Reset three sprite IDs and reserve those still used by standing enemies.
.BANK 2 SLOT 0
.ORG $F5B2
.SECTION "ReserveWaveSprites" FORCE
ReserveWaveSprites:
    rep #$20
    ldx.w #$0000
    lda.w #$FFFF
ReserveWaveSpritesLoop08:
    sta.w wBattleSpriteIds,x
    inx
    inx
    cpx.w #$0006
    bne ReserveWaveSpritesLoop08
    sep #$20
    ldx.w #$2000
    stx.b battleActor
    lda.b #$05
ReserveWaveSpritesLoop1B:
    pha
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$80
    bne ReserveWaveSpritesAt29
    jsl.l RegisterBattleSprite
ReserveWaveSpritesAt29:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne ReserveWaveSpritesLoop1B
    rts
ReserveWaveSpritesEnd:
.ENDS

; Visit each missing enemy until the requested refill count is reached.
.BANK 2 SLOT 0
.ORG $F5EC
.SECTION "ScanEmptyEnemySlots" FORCE
ScanEmptyEnemySlots:
    ldx.w #$1681
    stx.b battleCommand
    ldx.w #$0F02
    stx.b battleResult
    ldx.w #$2000
    stx.b battleActor
    stz.w wBattleWaveIndex
ScanEmptyEnemySlotsLoop12:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$80
    beq ScanEmptyEnemySlotsAt1E
    jsr.w RollWaveReplacement
ScanEmptyEnemySlotsAt1E:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$0009
    sta.b battleCommand
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    inc.b battleData
    inc.b battleData
    sep #$20
    inc.w wBattleWaveIndex
    lda.w wBattleWaveIndex
    cmp.w $095A
    beq ScanEmptyEnemySlotsAt49
    lda.w wBattlePacketActor
    cmp.w wBattleModeByteA
    bne ScanEmptyEnemySlotsLoop12
ScanEmptyEnemySlotsAt49:
    rts
ScanEmptyEnemySlotsEnd:
.ENDS

; After a probability gate, try at most three picks from five enemy words.
.BANK 2 SLOT 0
.ORG $F636
.SECTION "RollWaveReplacement" FORCE
RollWaveReplacement:
    jsr.w RollBattlePercent
    cmp.w wBattleModeByteB
    beq RollWaveReplacementAt0C
    bcc RollWaveReplacementAt0C
    bra RollWaveReplacementAt43
RollWaveReplacementAt0C:
    lda.b #$03
RollWaveReplacementLoop0E:
    pha
    stz.b battleRandomLow
    lda.b #$04
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    asl a
    tax
    ldy.w #$0000
    lda.w wBattleModeWords,x
    ora.w #$8000
    sta (battleActor),y
    sep #$20
    jsl.l RegisterBattleSprite
    bne RollWaveReplacementAt3F
    jsr.w InitializeReplacementEnemy
    jsr.w AppendEnemySprite
    pla
    lda.b #$00
    bra RollWaveReplacementAt45
RollWaveReplacementAt3F:
    pla
    dec a
    bne RollWaveReplacementLoop0E
RollWaveReplacementAt43:
    lda.b #$FF
RollWaveReplacementAt45:
    rts
RollWaveReplacementEnd:
.ENDS

; Consume the request flag and create five actors. Send the final four
; in the new sprite packet.
.BANK 2 SLOT 0
.ORG $F67C
.SECTION "InstallScriptedWave" FORCE
InstallScriptedWave:
    lda.b feVideoFlags
    bit.b #$04
    bne InstallScriptedWaveAt09
    jmp.w InstallScriptedWaveAtC6
InstallScriptedWaveAt09:
    and.b #$FB
    sta.b feVideoFlags
    lda.b #$08
    sta.w wBattleAnimation
    lda.b #$11
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l ClearBattlePacket
    ldx.w wBattleModeData
    stx.b battleData
    lda.b #$FE
    sta.b battleAlternateBank
    sta.b battleDataBank
    rep #$20
    lda.b battleData
    clc
    adc.w #$0007
    sta.b battleAlternate
    sep #$20
    ldy.w #$0006
    lda [battleData],y
    sta.b battleLayout
    jsr.w LocateEnemyLayout
    ldx.w #$1681
    stx.b battleCommand
    ldx.w #$2000
    stx.b battleActor
    rep #$20
    lda [battleAlternate]
    ldy.w #$0000
    sta (battleActor),y
    sep #$20
    jsr.w InitializeReplacementEnemy
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$0009
    sta.b battleCommand
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    inc.b battleAlternate
    inc.b battleAlternate
    inc.b battleData
    inc.b battleData
    sep #$20
    ldx.w #$0F02
    stx.b battleResult
    lda.b #$01
    sta.w wBattleWaveIndex
InstallScriptedWaveLoop7E:
    rep #$20
    lda [battleAlternate]
    ldy.w #$0000
    sta (battleActor),y
    sep #$20
    jsr.w InitializeReplacementEnemy
    jsr.w AppendEnemySprite
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$0009
    sta.b battleCommand
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    inc.b battleAlternate
    inc.b battleAlternate
    inc.b battleData
    inc.b battleData
    sep #$20
    inc.w wBattleWaveIndex
    lda.w wBattleWaveIndex
    cmp.b #$05
    bne InstallScriptedWaveLoop7E
    lda.b #$0C
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    lda.b #$05
    sta.b battleEnemyCount
    jsl.l CountStandingEnemies
InstallScriptedWaveAtC6:
    rts
InstallScriptedWaveEnd:
.ENDS

; Use the full template and equipment pipeline for the selected slot.
.BANK 2 SLOT 0
.ORG $F743
.SECTION "InitializeReplacementEnemy" FORCE
InitializeReplacementEnemy:
    jsr.w LocateEnemyTemplate
    jsr.w ExpandEnemyTemplate
    jsl.l ComputeBattleWeaponMask
    jsl.l ComputeBattleSchoolMask
    jsr.w ApplyBattleArmor
    jsl.l FindBattleGuard
    jsl.l SnapshotBattleValues
    jsl.l BuildEnemyBounds
    jsl.l SetSingleEnemyFlag
    jsr.w CheckSingleEnemyUnlock
    rts
InitializeReplacementEnemyEnd:
.ENDS

; Append the ID, top, left and wave index to the six-byte list.
.BANK 2 SLOT 0
.ORG $F768
.SECTION "AppendEnemySprite" FORCE
AppendEnemySprite:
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
    ldy.w #$0004
    lda.w wBattleWaveIndex
    rep #$20
    and.w #$00FF
    sta (battleResult),y
    sep #$20
    inc.w wBattlePacketActor
    rep #$20
    lda.b battleResult
    clc
    adc.w #$0006
    sta.b battleResult
    sep #$20
    rts
AppendEnemySpriteEnd:
.ENDS

; Mode 10 uses a fixed round or a periodic interval for reinforcements.
; After the last eligible slot request the scripted wave.
.BANK 2 SLOT 0
.ORG $F7A9
.SECTION "CheckMemberArrival" FORCE
CheckMemberArrival:
    lda.w wBattleMode
    cmp.b #$10
    beq CheckMemberArrivalAt0A
    jmp.w CheckMemberArrivalAtA1
CheckMemberArrivalAt0A:
    inc.w wBattleArrivalTurns
    lda.w wBattleModePair
    cmp.b #$FF
    beq CheckMemberArrivalAt22
    cmp.b battleRound
    beq CheckMemberArrivalAt1B
    jmp.w CheckMemberArrivalAtA1
CheckMemberArrivalAt1B:
    lda.b #$FF
    sta.w wBattleModePair
    bra CheckMemberArrivalAt2A
CheckMemberArrivalAt22:
    lda.w wBattleArrivalTurns
    cmp.w wBattleModePairHi
    bne CheckMemberArrivalAtA1
CheckMemberArrivalAt2A:
    stz.w wBattleArrivalTurns
    inc.w wBattlePlacementFilter
    lda.w wBattlePlacementFilter
    cmp.w wBattleFormerCount
    beq CheckMemberArrivalAtA1
    cmp.b #$05
    beq CheckMemberArrivalAtA1
    jsl.l ClearBattlePacket
    jsr.w AddEncounterMember
    bne CheckMemberArrivalAtA1
    lda.b #$0F
    sta.w $0F44
    lda.b #$1C
    sta.w $0F45
    lda.w wBattlePlacementFilter
    rep #$20
    and.w #$00FF
    sta.w $0F46
    sep #$20
    lda.b #$0B
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l ChooseDefaultBattleFormation
    jsr.w ClearPartyBounds
    jsr.w BuildBattlePartyBounds
    jsl.l PublishPartySpriteList
    jsl.l UpdateBattleFrontLine
    lda.b #$0A
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    ldx.w #$0000
CheckMemberArrivalLoop83:
    lda.w wBattlePlacement,x
    cmp.b #$FF
    beq CheckMemberArrivalAt95
    cmp.b #$05
    beq CheckMemberArrivalAt95
    cmp.w wBattlePlacementFilter
    beq CheckMemberArrivalAt95
    bcs CheckMemberArrivalAtA1
CheckMemberArrivalAt95:
    inx
    cpx.w #$0006
    bne CheckMemberArrivalLoop83
    lda.b feVideoFlags
    ora.b #$04
    sta.b feVideoFlags
CheckMemberArrivalAtA1:
    rts
CheckMemberArrivalEnd:
.ENDS
