; Return X = 6 times the override or party command byte nine.
; An unavailable entry returns FF in A.
.BANK 2 SLOT 0
.ORG $04EA
.SECTION "IndexBattleSixByteEntry" FORCE
IndexBattleSixByteEntry:
    ldy.w #$0008
    lda [battleData],y
    bit.b #$80
    beq IndexBattleSixByteEntryAt12
    ldy.w #$0003
    lda [battleData],y
    cmp.b #$FF
    bne IndexBattleSixByteEntryAt24
IndexBattleSixByteEntryAt12:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne IndexBattleSixByteEntryAt35
    ldy.w #$0009
    lda (battleCommand),y
    cmp.b #$FF
    beq IndexBattleSixByteEntryAt35
IndexBattleSixByteEntryAt24:
    sta.b battleRandomLow
    lda.b #$06
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    lda.b #$00
    bra IndexBattleSixByteEntryAt37
IndexBattleSixByteEntryAt35:
    lda.b #$FF
IndexBattleSixByteEntryAt37:
    rts
IndexBattleSixByteEntryEnd:
.ENDS

; Resolve the 48-byte FE:0600 record, substituting ID 2F
; for member 10 if the property check succeeds.
.BANK 2 SLOT 0
.ORG $0522
.SECTION "LocateBattleTemplate" FORCE
LocateBattleTemplate:
    ldy.w #$0000
    lda (battleActor),y
    cmp.b #$10
    bne LocateBattleTemplateAt1E
    lda.b #$00
    sta.w wBattleBonusMode
    ldx.w #$0001
    stx.w wBattleBonusMask
    jsl.l TestBattleEquipment
    bne LocateBattleTemplateAt1E
    lda.b #$2F
    bra LocateBattleTemplateAt23
LocateBattleTemplateAt1E:
    ldy.w #$0000
    lda (battleActor),y
LocateBattleTemplateAt23:
    sta.b battleRandomLow
    lda.b #$30
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$0600
    sta.b battleNamePtr
    sep #$20
    lda.b #$FE
    sta.b feTextBank
    rts
LocateBattleTemplateEnd:
.ENDS

; Mask the two flag bits and bit thirteen before indexing 25-byte records.
.BANK 2 SLOT 0
.ORG $055F
.SECTION "LocateEnemyTemplate" FORCE
LocateEnemyTemplate:
    rep #$20
    ldy.w #$0000
    lda (battleActor),y
    and.w #$1FFF
    sta.b battleDividend
    lda.w #$0019
    sta.b battleDivisor
    jsr.w MultiplyBattleWords
    lda.b battleQuotient
    clc
    adc.w #$3F8B
    sta.b battleNamePtr
    sep #$20
    lda.b #$FE
    sta.b feTextBank
    rts
LocateEnemyTemplateEnd:
.ENDS

; The lead ID uses editable WRAM text. Other names occupy eight FD bytes.
.BANK 2 SLOT 0
.ORG $0582
.SECTION "LocateBattleMemberName" FORCE
LocateBattleMemberName:
    ldy.w #$0000
    lda (battleActor),y
    cmp.w $F000
    bne LocateBattleMemberNameAt11
    ldx.w #$F300
    lda.b #$7E
    bra LocateBattleMemberNameAt22
LocateBattleMemberNameAt11:
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex8
    clc
    adc.w #$1480
    tax
    sep #$20
    lda.b #$FD
LocateBattleMemberNameAt22:
    stx.b battleNamePtr
    sta.b feTextBank
    lda.b #$08
    sta.b feTextLimit
    rts
LocateBattleMemberNameEnd:
.ENDS

; Use the 13-bit enemy ID to select an eight-byte label.
.BANK 2 SLOT 0
.ORG $05AD
.SECTION "LocateBattleEnemyName" FORCE
LocateBattleEnemyName:
    rep #$20
    ldy.w #$0000
    lda (battleActor),y
    and.w #$1FFF
    jsr.w ScaleBattleIndex8
    clc
    adc.w #$0A80
    sta.b battleNamePtr
    sep #$20
    lda.b #$FD
    sta.b feTextBank
    lda.b #$08
    sta.b feTextLimit
    rts
LocateBattleEnemyNameEnd:
.ENDS

; Select ten bytes in FD:0000 by direct-page index 71.
.BANK 2 SLOT 0
.ORG $05CB
.SECTION "LocateBattleLabel" FORCE
LocateBattleLabel:
    lda.b battleLabelId
    sta.b battleRandomLow
    lda.b #$0A
    sta.b battleRandomHigh
    sta.b feTextLimit
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$0000
    sta.b battleNamePtr
    sep #$20
    lda.b #$FD
    sta.b feTextBank
    rts
LocateBattleLabelEnd:
.ENDS

; Select a ten-byte player command name at FD:27C0.
.BANK 2 SLOT 0
.ORG $05E9
.SECTION "LocatePlayerActionName" FORCE
LocatePlayerActionName:
    lda.b battleActionID
    sta.b battleRandomLow
    lda.b #$0A
    sta.b battleRandomHigh
    sta.b feTextLimit
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$27C0
    sta.b battleNamePtr
    sep #$20
    lda.b #$FD
    sta.b feTextBank
    rts
LocatePlayerActionNameEnd:
.ENDS

; Resolve the side, equipment override and player or enemy list.
; ID zero uses a control message in place of a fixed field.
.BANK 2 SLOT 0
.ORG $0607
.SECTION "LocateBattleCommandName" FORCE
LocateBattleCommandName:
    jsr.w IsSideCommand
    bne LocateBattleCommandNameAt16
    ldy.w #$0008
    lda (battleCommand),y
    sec
    sbc.b #$20
    sta.b battleRandomLow
    ldx.w #$3BC0
    lda.b #$0A
    bra LocateBattleCommandNameAt75
LocateBattleCommandNameAt16:
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$00
    bne LocateBattleCommandNameAt32
    jsl.l HasBasicDamageProperty
    bne LocateBattleCommandNameAt29
    lda.b #$26
    bra LocateBattleCommandNameAt2B
LocateBattleCommandNameAt29:
    lda.b #$02
LocateBattleCommandNameAt2B:
    sta.b battleTextID
    jsr.w LocateBattleMessage
    bra LocateBattleCommandNameAt8D
LocateBattleCommandNameAt32:
    cmp.b #$0D
    bcs LocateBattleCommandNameAt5B
    jsr.w CheckSpecialActionSet
    bne LocateBattleCommandNameAt42
    ldy.w #$0008
    lda (battleCommand),y
    bra LocateBattleCommandNameAt5B
LocateBattleCommandNameAt42:
    ldy.w #$000A
    lda (battleCommand),y
    sta.b battleRandomLow
    sta.b battleItemId
    jsr.w CheckBattleLabelWeapon
    bne LocateBattleCommandNameAt54
    lda.b #$FF
    sta.b battleRandomLow
LocateBattleCommandNameAt54:
    ldx.w #$0280
    lda.b #$08
    bra LocateBattleCommandNameAt75
LocateBattleCommandNameAt5B:
    sta.b battleRandomLow
    jsr.w CheckSpecialActionSet
    beq LocateBattleCommandNameAt70
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne LocateBattleCommandNameAt70
    ldx.w #$27C0
    bra LocateBattleCommandNameAt73
LocateBattleCommandNameAt70:
    ldx.w #$31C0
LocateBattleCommandNameAt73:
    lda.b #$0A
LocateBattleCommandNameAt75:
    sta.b battleRandomHigh
    sta.b feTextLimit
    stx.b battleNamePtr
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.b battleNamePtr
    sta.b battleNamePtr
    sep #$20
    lda.b #$FD
    sta.b feTextBank
LocateBattleCommandNameAt8D:
    rts
LocateBattleCommandNameEnd:
.ENDS

; Test masked class 08 for the enemy area or member ID four.
.BANK 2 SLOT 0
.ORG $0695
.SECTION "CheckBattleLabelWeapon" FORCE
CheckBattleLabelWeapon:
    ldx.b battleActor
    cpx.w #$2280
    bcc CheckBattleLabelWeaponAt14
    ldy.w #$0000
    lda (battleActor),y
    cmp.b #$04
    beq CheckBattleLabelWeaponAt14
    lda.b #$FF
    bra CheckBattleLabelWeaponAt28
CheckBattleLabelWeaponAt14:
    lda.b battleItemId
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$F8
    cmp.b #$08
CheckBattleLabelWeaponAt28:
    rts
CheckBattleLabelWeaponEnd:
.ENDS

; FE selects message 1C. Other side IDs are relative to 20.
.BANK 2 SLOT 0
.ORG $06BE
.SECTION "LocateSideCommandName" FORCE
LocateSideCommandName:
    lda.b battleActionID
    cmp.b #$FE
    bne LocateSideCommandNameAt0F
    lda.b #$1C
    sta.b battleTextID
    jsr.w LocateBattleMessage
    bra LocateSideCommandNameAt2D
LocateSideCommandNameAt0F:
    sec
    sbc.b #$20
    sta.b battleRandomLow
    lda.b #$0A
    sta.b battleRandomHigh
    sta.b feTextLimit
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$3BC0
    sta.b battleNamePtr
    sep #$20
    lda.b #$FD
    sta.b feTextBank
LocateSideCommandNameAt2D:
    rts
LocateSideCommandNameEnd:
.ENDS

; Select the eight-byte item field at FD:0280.
.BANK 2 SLOT 0
.ORG $06EC
.SECTION "LocateBattleItemName" FORCE
LocateBattleItemName:
    lda.b battleItemId
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex8
    clc
    adc.w #$0280
    sta.b battleNamePtr
    sep #$20
    lda.b #$FD
    sta.b feTextBank
    lda.b #$08
    sta.b feTextLimit
    rts
LocateBattleItemNameEnd:
.ENDS

; Read a relative word at FD:9800 and mark the stream for control codes.
.BANK 2 SLOT 0
.ORG $0707
.SECTION "LocateBattleMessage" FORCE
LocateBattleMessage:
    lda.b battleTextID
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    clc
    adc.w #$9A00
    sta.b battleNamePtr
    sep #$20
    lda.b #$FD
    sta.b feTextBank
    lda.b battleNoticeFlags
    ora.b #$10
    sta.b battleNoticeFlags
    rts
LocateBattleMessageEnd:
.ENDS

; Select a twelve-byte record in FE:6A2B through AD.
.BANK 2 SLOT 0
.ORG $073E
.SECTION "LocateBattleCombination" FORCE
LocateBattleCombination:
    lda.b battleActionID
    sta.b battleRandomLow
    lda.b #$0C
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$6A2B
    sta.b battleAlternate
    sep #$20
    lda.b #$FE
    sta.b battleAlternateBank
    rts
LocateBattleCombinationEnd:
.ENDS

; Select a twelve-byte party layout in FE:73EB.
.BANK 2 SLOT 0
.ORG $075A
.SECTION "LocateBattleFormation" FORCE
LocateBattleFormation:
    lda.b battleFormation
    sta.b battleRandomLow
    lda.b #$0C
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$73EB
    sta.b battleNamePtr
    sep #$20
    lda.b #$FE
    sta.b feTextBank
    rts
LocateBattleFormationEnd:
.ENDS

; Strip the high marker before selecting twelve bytes in FE:763B.
.BANK 2 SLOT 0
.ORG $0776
.SECTION "LocateBattleFormationBonus" FORCE
LocateBattleFormationBonus:
    lda.b battleFormation
    and.b #$7F
    sta.b battleRandomLow
    lda.b #$0C
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$763B
    sta.b battleNamePtr
    sep #$20
    lda.b #$FE
    sta.b feTextBank
    rts
LocateBattleFormationBonusEnd:
.ENDS

; Resolve the masked formation through FE:9C66 to FD:6000 offsets.
.BANK 2 SLOT 0
.ORG $0794
.SECTION "LocateFormationHelp" FORCE
LocateFormationHelp:
    lda.b #$00
    xba
    lda.b battleFormation
    and.b #$7F
    tax
    lda.l $FE9C66,x
    sta.b battleTextID
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l romDescriptionsIndex,x
    clc
    adc.w #$6200
    sta.b battleNamePtr
    sep #$20
    lda.b #$FD
    sta.b feTextBank
    lda.b battleNoticeFlags
    ora.b #$10
    sta.b battleNoticeFlags
    rts
LocateFormationHelpEnd:
.ENDS

; Use direct-page byte 2C to index ten-byte fields at FD:58C0.
.BANK 2 SLOT 0
.ORG $07C0
.SECTION "LocateBattleModeLabel" FORCE
LocateBattleModeLabel:
    lda.b $2C
    sta.b battleRandomLow
    lda.b #$0A
    sta.b battleRandomHigh
    sta.b feTextLimit
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$58C0
    sta.b battleNamePtr
    sep #$20
    lda.b #$FD
    sta.b feTextBank
    rts
LocateBattleModeLabelEnd:
.ENDS

; Widen BF, preserving it across the word conversion.
.BANK 2 SLOT 0
.ORG $07DE
.SECTION "SplitBattleByte" FORCE
SplitBattleByte:
    lda.b battleRandomLow
    pha
    lda.b battleRandomLow
    sta.b battleDividend
    stz.b $C5
    jsr.w SplitBattleWord
    pla
    sta.b battleRandomLow
    rts
SplitBattleByteEnd:
.ENDS

; Write five unpacked decimal digits to D4..D8, restoring C4.
.BANK 2 SLOT 0
.ORG $07EE
.SECTION "SplitBattleWord" FORCE
SplitBattleWord:
    ldx.b battleDividend
    phx
    ldx.w #$2710
    stx.b battleDivisor
    jsr.w DivideBattleWords
    sep #$20
    lda.b battleQuotient
    sta.b battleDigit10000
    ldx.b battleRemainder
    stx.b battleDividend
    ldx.w #$03E8
    stx.b battleDivisor
    jsr.w DivideBattleWords
    sep #$20
    lda.b battleQuotient
    sta.b battleDigit1000
    ldx.b battleRemainder
    stx.b battleDividend
    lda.b #$64
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    lda.b battleDivisor
    sta.b battleDigit100
    ldx.b battleQuotient
    stx.b battleDividend
    lda.b #$0A
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    lda.b battleDivisor
    sta.b battleDigit10
    lda.b battleQuotient
    sta.b battleDigit1
    plx
    stx.b battleDividend
    rts
SplitBattleWordEnd:
.ENDS

; FE sets 0A3C to zero, one or two before this long call.
.BANK 2 SLOT 0
.ORG $0943
.SECTION "ResolveBattleSubstitution" FORCE
ResolveBattleSubstitution:
    lda.w wFeSubstitution
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jsr (BattleSubstitutions,x)
    rtl
ResolveBattleSubstitutionEnd:
.ENDS

; Fetch the current command label and text limit.
.BANK 2 SLOT 0
.ORG $095B
.SECTION "SubstituteBattleCommand" FORCE
SubstituteBattleCommand:
    jsr.w LocateBattleCommandName
    rts
SubstituteBattleCommandEnd:
.ENDS

; The party arena starts at 2280. Lower addresses use enemy names.
.BANK 2 SLOT 0
.ORG $095F
.SECTION "SubstituteBattleActor" FORCE
SubstituteBattleActor:
    ldx.b battleActor
    cpx.w #$2280
    bcc SubstituteBattleActorAt0C
    jsr.w LocateBattleMemberName
    bra SubstituteBattleActorAt0F
SubstituteBattleActorAt0C:
    jsr.w LocateBattleEnemyName
SubstituteBattleActorAt0F:
    rts
SubstituteBattleActorEnd:
.ENDS

; Replace the actor pointer with slot zero before selecting the label.
.BANK 2 SLOT 0
.ORG $096F
.SECTION "SubstituteFirstEnemy" FORCE
SubstituteFirstEnemy:
    ldx.w #$2000
    stx.b battleActor
    jsr.w LocateBattleEnemyName
    rts
SubstituteFirstEnemyEnd:
.ENDS
