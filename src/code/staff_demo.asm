; Build five six-byte actors from demo bytes 4..8.
; Set flag 8. Offset formation coordinates by -3 and -2.
.BANK 43 SLOT 0
.ORG $EA00
.SECTION "PlaceStaffParty" FORCE
PlaceStaffParty:
    ldx.w #$0F42
    stx.b staffSpritePtr
    lda.b #$05
    sta.w wStaffActorCount
    ldy.w #$0004
PlaceDemoActor:
    phy
    lda [staffDemoPtr],y
    rep #$20
    and.w #$00FF
    ldy.w #$0000
    sta (staffSpritePtr),y
    ldy.w #$0004
    lda (staffSpritePtr),y
    ora.w #$0008
    sta (staffSpritePtr),y
    sep #$20
    ldy.w #$0000
    lda [staffSource],y
    sec
    sbc.b #$04
    inc a
    ldy.w #$0002
    sta (staffSpritePtr),y
    ldy.w #$0001
    lda [staffSource],y
    sec
    sbc.b #$03
    inc a
    ldy.w #$0003
    sta (staffSpritePtr),y
    rep #$20
    lda.b staffSpritePtr
    clc
    adc.w #$0006
    sta.b staffSpritePtr
    inc.b staffSource
    inc.b staffSource
    sep #$20
    ply
    iny
    cpy.w #$0009
    bne PlaceDemoActor
    rtl
PlaceStaffPartyEnd:
.ENDS

; Five possible words at demo +0A, FFFF terminates.
; Advance placement by nine and fighter by 80 per enemy.
.BANK 43 SLOT 0
.ORG $EA5A
.SECTION "PlaceStaffEnemies" FORCE
PlaceStaffEnemies:
    ldx.w #$1681
    stx.b staffEnemyPtr
    ldx.w #$2000
    stx.b staffFighter
    stz.b battleEnemyCount
    ldy.w #$000A
ReadDemoEnemy:
    phy
    rep #$20
    lda [staffDemoPtr],y
    cmp.w #$FFFF
    bne AddDemoEnemy
    ply
    bra FinishDemoEnemies
AddDemoEnemy:
    ldy.w #$0000
    sta (staffFighter),y
    sep #$20
    jsl.l BuildEnemyBounds
    inc.b battleEnemyCount
    rep #$20
    lda.b staffEnemyPtr
    clc
    adc.w #$0009
    sta.b staffEnemyPtr
    lda.b staffFighter
    clc
    adc.w #$0080
    sta.b staffFighter
    inc.b staffEnemyData
    inc.b staffEnemyData
    sep #$20
    ply
    iny
    iny
    cpy.w #$0014
    bne ReadDemoEnemy
FinishDemoEnemies:
    sep #$20
    jsl.l CenterSingleEnemy
    jsl.l PublishEnemySpriteList
    rtl
PlaceStaffEnemiesEnd:
.ENDS

; Read the parallel fourteen-byte packet, selecting two
; for command 05 and one otherwise in all five slots.
.BANK 43 SLOT 0
.ORG $EAAE
.SECTION "PlayStaffAction" FORCE
PlayStaffAction:
    jsl.l ClearBattlePacket
    ldx.w wStaffActionCursor
    stx.b staffSource
    lda.b #$D7
    sta.b staffSourceBank
    ldy.w #$0000
    lda [staffSource],y
    sta.w wBattleMessage
    ldx.w #$0000
    ldy.w #$0001
CopyDemoFirstFive:
    lda [staffSource],y
    sta.w $0F01,x
    inx
    iny
    cpy.w #$0006
    bne CopyDemoFirstFive
    ldy.w #$0006
    lda [staffSource],y
    sta.w $0F06
    ldy.w #$0007
    lda [staffSource],y
    sta.w $0F1B
    ldx.w #$0000
    ldy.w #$0008
CopyDemoLastFive:
    lda [staffSource],y
    sta.w $0F0C,x
    inx
    iny
    cpy.w #$000D
    bne CopyDemoLastFive
    ldy.w #$000D
    lda [staffSource],y
    sta.w wStaffAllTargets
    lda.w wBattleMessage
    cmp.b #$05
    bne SingleStaffSlot
    lda.b #$02
    bra FillStaffSlots
SingleStaffSlot:
    lda.b #$01
FillStaffSlots:
    sta.w $0F07
    sta.w $0F08
    sta.w $0F09
    sta.w $0F0A
    sta.w $0F0B
    jsr.w AnimateStaffAction
    rtl
PlayStaffActionEnd:
.ENDS

; Issue command 08 with slots zeroed, wait 20 frames,
; then restore slots and perform the requested command.
.BANK 43 SLOT 0
.ORG $EB1F
.SECTION "AnimateStaffAction" FORCE
AnimateStaffAction:
    lda.w wBattleMessage
    pha
    jsr.w BuildStaffTargets
    lda.w $0F07
    pha
    lda.w $0F08
    pha
    lda.w $0F09
    pha
    lda.w $0F0A
    pha
    lda.w $0F0B
    pha
    lda.b #$00
    sta.w $0F07
    sta.w $0F08
    sta.w $0F09
    sta.w $0F0A
    sta.w $0F0B
    lda.b #$08
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    lda.b #$14
    sta.b staffWait
    jsl.l WaitBattleFrames
    pla
    sta.w $0F0B
    pla
    sta.w $0F0A
    pla
    sta.w $0F09
    pla
    sta.w $0F08
    pla
    sta.w $0F07
    lda.b #$08
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    pla
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    rts
AnimateStaffActionEnd:
.ENDS

; Set one or all targets to consecutive enemy IDs
; starting at 80. Target records have stride 0E.
.BANK 43 SLOT 0
.ORG $EB82
.SECTION "BuildStaffTargets" FORCE
BuildStaffTargets:
    ldx.w #$0F1D
    stx.b staffSpritePtr
    lda.b #$80
    sta.b staffTargetId
    lda.w wStaffAllTargets
    cmp.b #$00
    bne AllDemoTargets
    lda.b #$01
    bra SetDemoCount
AllDemoTargets:
    lda.b battleEnemyCount
SetDemoCount:
    sta.w $0F1C
NextDemoTarget:
    pha
    ldy.w #$0000
    lda.b staffTargetId
    sta (staffSpritePtr),y
    inc.b staffTargetId
    rep #$20
    lda.b staffSpritePtr
    clc
    adc.w #$000E
    sta.b staffSpritePtr
    sep #$20
    pla
    dec a
    bne NextDemoTarget
    rts
BuildStaffTargetsEnd:
.ENDS

; Select backdrop and monster from 1B0F. Wait 120 frames.
; Restore 71 bytes of the final command and dispatch if active.
.BANK 43 SLOT 0
.ORG $EBB6
.SECTION "ReplayFinalStaffScene" FORCE
ReplayFinalStaffScene:
    jsl.l BlankBattleDisplay
    stz.w $0901
    stz.w $0900
    ldx.w #$0800
    stx.b staffSceneMode
    jsl.l ClearBattlePacket
    jsr.w PlaceFinalStaffParty
    jsr.w RestoreStaffActorFlags
    lda.b #$01
    sta.b battleEnemyCount
    sta.w $0F01
    lda.w wStaffFinalBackdrop
    cmp.b #$05
    bne OtherFinalBackdrop
    lda.b #$32
    ldx.w #$013B
    bra ChooseFinalBackdrop
OtherFinalBackdrop:
    lda.b #$33
    ldx.w #$0136
ChooseFinalBackdrop:
    sta.w wBattleBackdrop
    stx.w $0F02
    lda.b #$05
    sta.w $0F04
    lda.b #$01
    sta.w $0F05
    lda.b #$19
    sta.w wBattleMessage
    jsl.l PresentBattle
    lda.l RDNMI
    lda.b #$81
    sta.l NMITIMEN
    lda.b #$0F
    sta.b staffLight
    lda.b #$78
    sta.b staffWait
    jsl.l WaitBattleFrames
    jsr.w PrepareFinalStaffAction
    ldx.w #$0000
RestoreFinalPacket:
    lda.w wStaffFinalPacket,x
    sta.w wBattleMessage,x
    inx
    cpx.w #$0071
    bne RestoreFinalPacket
    lda.w $0F1C
    beq SkipFinalAction
    jsl.l RunBattleAnimation
SkipFinalAction:
    rtl
ReplayFinalStaffSceneEnd:
.ENDS

; Cap the live count at five. Copy actor IDs from
; fighter records and positions from formation pairs.
.BANK 43 SLOT 0
.ORG $EC34
.SECTION "PlaceFinalStaffParty" FORCE
PlaceFinalStaffParty:
    jsl.l CopyPartyToBattle
    ldx.w #$0F42
    stx.b staffSpritePtr
    ldx.w #$2280
    stx.b staffFighter
    lda.w wPartyCount
    cmp.b #$05
    bcc CapStaffActors
    lda.b #$05
CapStaffActors:
    sta.w wStaffActorCount
CopyFinalActor:
    pha
    ldy.w #$0001
    lda (staffFighter),y
    rep #$20
    and.w #$00FF
    ldy.w #$0000
    sta (staffSpritePtr),y
    ldy.w #$0004
    lda (staffSpritePtr),y
    ora.w #$0008
    sta (staffSpritePtr),y
    sep #$20
    ldy.w #$0000
    lda [staffSource],y
    sec
    sbc.b #$04
    inc a
    ldy.w #$0002
    sta (staffSpritePtr),y
    ldy.w #$0001
    lda [staffSource],y
    sec
    sbc.b #$03
    inc a
    ldy.w #$0003
    sta (staffSpritePtr),y
    rep #$20
    lda.b staffSpritePtr
    clc
    adc.w #$0006
    sta.b staffSpritePtr
    lda.b staffFighter
    clc
    adc.w #$0080
    sta.b staffFighter
    inc.b staffSource
    inc.b staffSource
    sep #$20
    pla
    dec a
    bne CopyFinalActor
    rts
PlaceFinalStaffPartyEnd:
.ENDS

; Copy attribute words to actor offset four.
.BANK 43 SLOT 0
.ORG $ECA3
.SECTION "RestoreStaffActorFlags" FORCE
RestoreStaffActorFlags:
    ldx.w #$0F42
    stx.b staffSpritePtr
    ldx.w #$0000
    lda.b $2D
NextStaffFlag:
    pha
    rep #$20
    lda.w wStaffFinalFlags,x
    ldy.w #$0004
    sta (staffSpritePtr),y
    inx
    inx
    lda.b staffSpritePtr
    clc
    adc.w #$0006
    sta.b staffSpritePtr
    sep #$20
    pla
    dec a
    bne NextStaffFlag
    rts
RestoreStaffActorFlagsEnd:
.ENDS

; For marker 80 issue a setup with slot type 09.
; Command 04 and argument 0A or 13 take only the first slot.
.BANK 43 SLOT 0
.ORG $ECC9
.SECTION "PrepareFinalStaffAction" FORCE
PrepareFinalStaffAction:
    lda.w wStaffFinalMarker
    cmp.b #$80
    bne NoFinalSetup
    stz.w $0F1C
    stz.w $0F06
    ldx.w #$0000
NextFinalSlot:
    lda.w $1B11,x
    sta.w $0F01,x
    lda.b #$09
    sta.w $0F07,x
    inc.w $0F06
    inx
    cpx.w #$0001
    bne TestFinalSlotCount
    lda.w wStaffFinalPacket
    cmp.b #$04
    bne TestFinalSlotCount
    lda.w $1B2B
    cmp.b #$0A
    beq SendFinalSetup
    cmp.b #$13
    beq SendFinalSetup
TestFinalSlotCount:
    cpx.w #$0005
    bne NextFinalSlot
SendFinalSetup:
    lda.b #$08
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
NoFinalSetup:
    rts
PrepareFinalStaffActionEnd:
.ENDS
