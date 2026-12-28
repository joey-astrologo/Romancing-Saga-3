; Initialize the party tiles, select member zero and
; run the purchase interface. Finish with a mosaic fade.
.BANK 5 SLOT 0
.ORG $497D
.SECTION "EnterSpellService" FORCE
EnterSpellService:
    sep #$20
    stz.b $A7
    stz.b $A8
    jsr.w WaitMenuVBlank
    jsr.w QueuePartyPortraits
    jsr.w WaitMenuVBlank
    lda.b #$03
    sta.b menuResult
    lda.b #$01
    sta.b $0A
    jsr.w LoadMenuGraphic
    lda.b #$02
    sta.b menuCommand
    stz.b menuMember
    jsr.w RunSpellCounter
EnterSpellServiceLoop23:
    jsr.w WaitMenuVBlank
    lda.b #$0F
    sec
    sbc.b menuVideoShadow
    asl a
    asl a
    asl a
    asl a
    ora.b #$03
    sta.b $8C
    dec.b menuVideoShadow
    bne EnterSpellServiceLoop23
    inc.b menuVideoShadow
    rts
EnterSpellServiceEnd:
.ENDS

; Command two. Display the active schools and compacted
; spells. Allow member selection even for an empty list.
.BANK 5 SLOT 0
.ORG $49B7
.SECTION "OpenSpellMenu" FORCE
OpenSpellMenu:
    php
    sep #$20
    lda.b #$04
    sta.w wMenuLayer
    stz.b menuSchoolRow
    lda.b #$01
    sta.b $A7
    sta.b $A8
    jsr.w ClearSpellChoices
OpenSpellMenuLoop13:
    jsr.w HideMenuSprites
    jsr.w ShowGearMember
    jsr.w PackSpellSlots
    jsr.w RefreshSpellBook
    rep #$20
    lda.w #$3A50
    sta.w wMenuTransferB
    lda.w #$0080
    sta.w $2B26
    lda.w #$0000
    sta.b $0A
    sep #$20
    jsr.w DrawArtSeparator
    lda.b #$4C
    sta.b $8D
    lda.b #$27
    sta.b $8E
    jsr.w WaitMenuVBlank
    lda.b #$13
    sta.b $A7
    sta.b $A8
    stz.w wMenuRedraw
    stz.w wArtRow
    stz.w wArtOther
    stz.w wArtBlink
    lda.w wMagicCount
    clc
    adc.w wMagicLabels
    beq OpenSpellMenuAt68
OpenSpellMenuLoop5D:
    stz.b $24
    jsr.w ReorderSpells
    lda.b $25
    beq OpenSpellMenuLoop5D
    bra OpenSpellMenuAt82
OpenSpellMenuAt68:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuShoulders
    lda.b menuResult
    sta.b $25
    bne OpenSpellMenuAt82
    stz.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne OpenSpellMenuAt68
OpenSpellMenuAt82:
    lda.b $25
    cmp.b #$01
    bne OpenSpellMenuAt9D
    dec.b menuMember
    lda.b menuMember
    cmp.b #$FF
    bne OpenSpellMenuAt97
    lda.l wPartyCountLong
    dec a
    sta.b menuMember
OpenSpellMenuAt97:
    jsr.w WaitMenuVBlank
    brl OpenSpellMenuLoop13
OpenSpellMenuAt9D:
    lda.b $25
    cmp.b #$02
    bne CloseSpellMenu
    inc.b menuMember
    lda.b menuMember
    cmp.l wPartyCountLong
    bne OpenSpellMenuAtB1
    lda.b #$00
    sta.b menuMember
OpenSpellMenuAtB1:
    jsr.w WaitMenuVBlank
    brl OpenSpellMenuLoop13
OpenSpellMenuEnd:
.ENDS

; Clear the help and header regions and restore the
; first portrait before returning result two.
.BANK 5 SLOT 0
.ORG $4A6E
.SECTION "CloseSpellMenu" FORCE
CloseSpellMenu:
    ldy.w #$4C00
    sty.b $0A
    ldx.w #$0000
    stx.b $0E
    stx.b menuTileCursor
    lda.b #$02
    sta.b menuResult
    lda.b #$16
    sta.b $08
    lda.b #$0E
    sta.b $0C
    jsr.w QueueMenuText
    lda.b #$18
    sta.b $08
    lda.b #$0E
    sta.b $0C
    jsr.w QueueMenuText
    lda.b #$05
    sta.b $08
    lda.b #$0E
    sta.b $0C
    jsr.w QueueMenuText
    lda.b #$01
    sta.b $A7
    sta.b $A8
    jsr.w WaitMenuVBlank
    jsr.w ResetGearMember
    lda.b #$02
    plp
    rts
CloseSpellMenuEnd:
.ENDS

; Layer 29. Draw the member and the school and price
; panels with BG scrolling enabled, then fade in.
.BANK 5 SLOT 0
.ORG $4AAF
.SECTION "RunSpellCounter" FORCE
RunSpellCounter:
    php
    sep #$20
RunSpellCounterLoop03:
    lda.b #$29
    sta.w wMenuLayer
    jsr.w HideMenuSprites
    lda.b #$01
    sta.b $A7
    sta.b $A8
    ldy.w #$0100
    sty.b $91
    jsr.w ClearSpellChoices
RunSpellCounterLoop19:
    stz.b menuSchoolRow
    jsr.w ShowGearMember
    jsr.w CountSpellSlots
    jsr.w PackSpellSlots
    jsr.w RefreshSpellCounterList
    jsr.w DrawSpellWallet
    jsr.w ListAvailableSchools
    rep #$20
    lda.w #$3A50
    sta.w wMenuTransferC
    lda.w #$0080
    sta.w $372A
    lda.w #$0C04
    sta.b $0A
    sep #$20
    jsr.w DrawArtSeparator
    lda.b #$39
    jsr.w SelectMenuString
    rep #$20
    lda.w #$21F0
    sta.w wMenuTransferB
    lda.w #$0300
    sta.w $2B26
    stz.b $0A
    sep #$20
    lda.b #$0C
    sta.b menuResult
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.b #$43
    jsr.w SelectMenuString
    rep #$20
    lda.w #$3750
    sta.w wMenuTransferB
    lda.w #$0480
    sta.w $2B26
    stz.b $0A
    sep #$20
    lda.b #$12
    sta.b menuResult
    jsr.w RenderMenuString
    ldy.w #$0100
    sty.b $91
    lda.b #$4C
    sta.b $8D
    lda.b #$27
    sta.b $8E
    jsr.w WaitMenuVBlank
    lda.b #$13
    sta.b $A7
    sta.b $A8
    stz.w wMenuRedraw
    stz.w wArtRow
    stz.w wArtOther
    stz.w wArtBlink
RunSpellCounterLoopA6:
    jsr.w WaitMenuVBlank
    lda.b menuVideoShadow
    cmp.b #$0F
    beq PollSpellCounter
    inc.b menuVideoShadow
    bra RunSpellCounterLoopA6
RunSpellCounterEnd:
.ENDS

; Bit 6 enters member selection. Move between schools
; or enter the active list before testing A and B.
.BANK 5 SLOT 0
.ORG $4B62
.SECTION "PollSpellCounter" FORCE
PollSpellCounter:
    lda.b menuPadHeld
    and.b #$40
    beq PollSpellCounterAt24
    jsr.w WaitMenuVBlank
    jsr.w ResetGearMember
    ldy.w #$0000
    sty.b $91
    lda.b #$10
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    jsr.w ChooseMenuMember
    jsr.w WaitMenuVBlank
    brl RunSpellCounterLoop03
PollSpellCounterAt24:
    lda.b #$E0
    sta.w $2001
    lda.w wMagicRows
    beq PollSpellCounterAt62
    ldy.w #$1880
    sty.b menuResult
    lda.b menuSchoolRow
    jsr.w PositionMenuCursor
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne PollSpellCounterAt51
    dec.b menuSchoolRow
    lda.b menuSchoolRow
    cmp.b #$FF
    bne PollSpellCounterAt4F
    lda.w wMagicRows
    dec a
    sta.b menuSchoolRow
PollSpellCounterAt4F:
    bra PollSpellCounterAt62
PollSpellCounterAt51:
    lda.b menuResult
    cmp.b #$02
    bne PollSpellCounterAt62
    inc.b menuSchoolRow
    lda.b menuSchoolRow
    cmp.w wMagicRows
    bne PollSpellCounterAt62
    stz.b menuSchoolRow
PollSpellCounterAt62:
    jsr.w ReadMenuHorizontal
    lda.b menuResult
    cmp.b #$01
    bne PollSpellCounterAt84
    lda.b menuPadHeld
    and.b #$30
    bne PollSpellCounterAt84
    stz.w wArtRow
    lda.b #$01
    sta.b $24
    jsr.w ReorderSpells
    jsr.w WaitMenuVBlank
    jsr.w DrawSpellWallet
    brl RunSpellCounterLoopA6
PollSpellCounterAt84:
    jsr.w ReadMenuShoulders
    lda.b menuResult
    cmp.b #$01
    bne PollSpellCounterAtA2
    dec.b menuMember
    lda.b menuMember
    cmp.b #$FF
    bne PollSpellCounterAt9C
    lda.l wPartyCountLong
    dec a
    sta.b menuMember
PollSpellCounterAt9C:
    jsr.w WaitMenuVBlank
    brl RunSpellCounterLoop19
PollSpellCounterAtA2:
    lda.b menuResult
    cmp.b #$02
    bne PollSpellCounterAtBC
    inc.b menuMember
    lda.b menuMember
    cmp.l wPartyCountLong
    bne PollSpellCounterAtB6
    lda.b #$00
    sta.b menuMember
PollSpellCounterAtB6:
    jsr.w WaitMenuVBlank
    brl RunSpellCounterLoop19
PollSpellCounterAtBC:
    stz.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuButtons
    lda.b menuResult
    bne PollSpellCounterAtCB
    brl RunSpellCounterLoopA6
PollSpellCounterAtCB:
    cmp.b #$02
    bne PollSpellCounterAtD2
PollSpellCounterLoopCF:
    brl ExitSpellCounter
PollSpellCounterAtD2:
    lda.w wMagicRows
    beq PollSpellCounterLoopCF
    lda.b menuSchoolRow
    rep #$20
    and.w #$000F
    tax
    sep #$20
    lda.w wMagicSchools,x
    sta.w wMagicSelected
    cmp.b #$0A
    beq ForgetSpell
    brl BrowseSpellOffers
PollSpellCounterEnd:
.ENDS

; Reject an empty book. Confirm the chosen slot, erase
; its byte and rebuild the school and spell rows.
.BANK 5 SLOT 0
.ORG $4C50
.SECTION "ForgetSpell" FORCE
ForgetSpell:
    lda.w wMagicCount
    bne ForgetSpellAt12
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    brl RunSpellCounterLoopA6
ForgetSpellAt12:
    jsr.w WaitMenuVBlank
    lda.b $39
    sta.b $24
    stz.w wArtRow
    jsr.w DescribeFirstSpell
ForgetSpellLoop1F:
    jsr.w WaitMenuVBlank
    jsr.w MoveSpellRow
    ldy.w #$187E
    sty.b menuResult
    lda.b menuSchoolRow
    jsr.w PositionMenuCursor
    lda.w wArtBlink
    inc a
    and.b #$01
    sta.w wArtBlink
    beq ForgetSpellAt3F
    lda.b #$E0
    sta.w $2001
ForgetSpellAt3F:
    ldy.w #$3102
    sty.b menuResult
    lda.w wArtRow
    jsr.w PositionSecondCursor
    stz.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne ForgetSpellAt68
    lda.b #$E0
    sta.w wMenuSecondCursorY
    lda.b #$FF
    jsr.w DrawArtHelp
    jsr.w WaitMenuVBlank
    brl RunSpellCounterLoopA6
ForgetSpellAt68:
    cmp.b #$01
    bne ForgetSpellAtA5
    lda.w wArtRow
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.b #$FF
    sta.w wMemberSpells,x
    jsr.w PackSpellSlots
    lda.b #$05
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    jsr.w RefreshSpellCounterList
    jsr.w CountSpellSlots
    jsr.w ListAvailableSchools
    lda.b #$E0
    sta.w wMenuSecondCursorY
    lda.b #$FF
    jsr.w DrawArtHelp
    jsr.w WaitMenuVBlank
    brl RunSpellCounterLoopA6
ForgetSpellAtA5:
    brl ForgetSpellLoop1F
ForgetSpellEnd:
.ENDS

; Display the current school and its filtered offers.
; Keep polling for cancellation even when empty.
.BANK 5 SLOT 0
.ORG $4CF8
.SECTION "BrowseSpellOffers" FORCE
BrowseSpellOffers:
    lda.b #$E0
    sta.w $2001
    jsr.w WaitMenuVBlank
    stz.w wArtOther
    jsr.w ListSchoolOffers
    lda.w wMagicOffers
    bne BrowseSpellOffersAt29
BrowseSpellOffersLoop13:
    jsr.w WaitMenuVBlank
    lda.b #$01
    sta.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne BrowseSpellOffersLoop13
    brl FinishSpellChoice
BrowseSpellOffersAt29:
    stz.w wArtRow
    jsr.w DescribeSpellOffer
BrowseSpellOffersLoop2F:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne BrowseSpellOffersAt51
    dec.w wArtRow
    lda.w wArtRow
    cmp.b #$FF
    bne BrowseSpellOffersAt4C
    lda.w wMagicOffers
    dec a
    sta.w wArtRow
BrowseSpellOffersAt4C:
    jsr.w DescribeSpellOffer
    bra BrowseSpellOffersAt68
BrowseSpellOffersAt51:
    lda.b menuResult
    cmp.b #$02
    bne BrowseSpellOffersAt68
    inc.w wArtRow
    lda.w wArtRow
    cmp.w wMagicOffers
    bne BrowseSpellOffersAt65
    stz.w wArtRow
BrowseSpellOffersAt65:
    jsr.w DescribeSpellOffer
BrowseSpellOffersAt68:
    ldy.w #$2880
    sty.b menuResult
    lda.w wArtRow
    jsr.w PositionMenuCursor
    lda.b #$01
    sta.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne BrowseSpellOffersAt86
    brl FinishSpellChoice
BrowseSpellOffersAt86:
    cmp.b #$01
    beq CheckSpellPrice
    brl BrowseSpellOffersLoop2F
BrowseSpellOffersEnd:
.ENDS

; Compare the 16-bit wallet with the returned price.
; Determine whether the school conflicts with an active one.
.BANK 5 SLOT 0
.ORG $4D85
.SECTION "CheckSpellPrice" FORCE
CheckSpellPrice:
    lda.w wArtRow
    rep #$20
    and.w #$00FF
    tay
    sep #$20
    lda.w wArtList,y
    sta.b $48
    jsr.w SpellPrice
    sta.b $38
    lda.w wMenuWallet
    cmp.b $38
    bcs CheckSpellPriceAt2B
    sep #$20
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    brl BrowseSpellOffersLoop2F
CheckSpellPriceAt2B:
    sep #$20
    lda.b $48
    jsr.w FindArtClass
    lda.b $08
    sta.b $4A
    lda.b menuResult
    sec
    sbc.b #$09
    sta.b $49
    cmp.b #$04
    bcs CheckSpellPriceAt51
    cmp.w wMagicFirst
    beq CheckSpellPriceAt61
    lda.w wMagicFirst
    cmp.b #$FF
    beq CheckSpellPriceAt61
    sta.b $49
    bra ConfirmSchoolReplacement
CheckSpellPriceAt51:
    cmp.w wMagicSecond
    beq CheckSpellPriceAt61
    lda.w wMagicSecond
    cmp.b #$FF
    beq CheckSpellPriceAt61
    sta.b $49
    bra ConfirmSchoolReplacement
CheckSpellPriceAt61:
    brl InstallSpell
CheckSpellPriceEnd:
.ENDS

; Display the affected school, candidate name and cost.
; Only a confirmed first option proceeds.
.BANK 5 SLOT 0
.ORG $4DE9
.SECTION "ConfirmSchoolReplacement" FORCE
ConfirmSchoolReplacement:
    jsr.w WaitMenuVBlank
    jsr.w ClearSpellChoices
    lda.b #$FF
    sta.b menuResult
    jsr.w DrawArtHelp
    jsr.w WaitMenuVBlank
    lda.w wMagicSelected
    jsr.w ResolveSchoolRow
    rep #$20
    and.w #$000F
    asl a
    asl a
    asl a
    clc
    adc.w #$003E
    sta.b $0E
    sep #$20
    lda.b #$14
    sta.b menuResult
    lda.b #$03
    sta.b $08
    ldy.w #$4C00
    sty.b $0A
    lda.b #$02
    sta.b $0C
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$12
    sta.b menuResult
    lda.b #$05
    sta.b $08
    lda.b #$0A
    sta.b $0C
    ldy.w #$01FA
    sty.b $0E
    jsr.w QueueMenuText
    lda.b #$1C
    sta.b menuResult
    lda.b #$02
    sta.b $0C
    lda.b $4A
    sta.b $0E
    stz.b $0F
    jsr.w QueueMenuNumber
    lda.b $48
    sta.b menuResult
    ldx.w #$0000
    stx.b $0A
    jsr.w RenderMenuTenByteName
    ldx.w #$2FD0
    stx.w wMenuTransferB
    ldx.w #$0280
    stx.w $2B26
    jsr.w WaitMenuVBlank
    lda.b #$3A
    jsr.w SelectMenuString
    rep #$20
    lda.w #$3110
    sta.w wMenuTransferB
    lda.w #$0780
    sta.w $2B26
    stz.b $0A
    lda.w #$001E
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.b #$12
    sta.b menuResult
    lda.b #$08
    sta.b $08
    ldy.w #$4C00
    sty.b $0A
    lda.b #$0D
    sta.b $0C
    ldy.w #$0222
    sty.b $0E
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$1A
    sta.b menuResult
    lda.b #$02
    sta.b $0C
    lda.b $49
    rep #$20
    and.w #$000F
    asl a
    asl a
    asl a
    clc
    adc.w #$003E
    sta.b $0E
    sep #$20
    jsr.w QueueMenuHighlight
    lda.b #$12
    sta.b menuResult
    lda.b #$0A
    sta.b $08
    lda.b #$06
    sta.b $0C
    ldy.w #$0256
    sty.b $0E
    jsr.w QueueMenuText
    lda.b #$12
    sta.b menuResult
    lda.b #$0C
    sta.b $08
    lda.b #$06
    sta.b $0C
    jsr.w QueueMenuText
    stz.b $48
ConfirmSchoolReplacementLoop101:
    jsr.w WaitMenuVBlank
    stz.b menuResult
    jsr.w AnimateGearPortrait
    lda.b #$14
    sta.b menuResult
    lda.b #$0F
    sta.b $08
    ldy.w #$4C00
    sty.b $0A
    ldy.w #$0286
    sty.b $0E
    jsr.w PollHeroConfirmation
    cmp.b #$02
    beq ConfirmSchoolReplacementAt12F
    cmp.b #$01
    beq ConfirmSchoolReplacementAt129
    brl ConfirmSchoolReplacementLoop101
ConfirmSchoolReplacementAt129:
    lda.b $48
    bne ConfirmSchoolReplacementAt12F
    bra ClearOpposingSchool
ConfirmSchoolReplacementAt12F:
    jsr.w WaitMenuVBlank
    brl FinishSpellChoice
ConfirmSchoolReplacementEnd:
.ENDS

; Remove conflicting entries in the selected group, reset
; either four or two levels and initialize the selected one.
.BANK 5 SLOT 0
.ORG $4F1E
.SECTION "ClearOpposingSchool" FORCE
ClearOpposingSchool:
    lda.b #$08
    sta.b $40
    ldx.b menuGearOffset
ClearOpposingSchoolLoop06:
    lda.w wMemberSpells,x
    cmp.b #$FF
    beq ClearOpposingSchoolAt42
    phx
    jsr.w FindArtClass
    plx
    lda.b menuResult
    sec
    sbc.b #$09
    sta.b menuResult
    lda.w wMagicSelected
    jsr.w ResolveSchoolRow
    cmp.b #$04
    bcs ClearOpposingSchoolAt2B
    lda.b menuResult
    cmp.b #$04
    bcs ClearOpposingSchoolAt42
    bra ClearOpposingSchoolAt31
ClearOpposingSchoolAt2B:
    lda.b menuResult
    cmp.b #$04
    bcc ClearOpposingSchoolAt42
ClearOpposingSchoolAt31:
    sta.b $3A
    lda.w wMagicSelected
    jsr.w ResolveSchoolRow
    cmp.b $3A
    beq ClearOpposingSchoolAt42
    lda.b #$FF
    sta.w wMemberSpells,x
ClearOpposingSchoolAt42:
    inx
    dec.b $40
    bne ClearOpposingSchoolLoop06
    ldx.b menuGearOffset
    lda.w wMagicSelected
    jsr.w ResolveSchoolRow
    cmp.b #$04
    bcs ClearOpposingSchoolAt5F
    rep #$20
    stz.w wSchoolLevels,x
    stz.w $F02C,x
    sep #$20
    bra ClearOpposingSchoolAt65
ClearOpposingSchoolAt5F:
    stz.w $F02E,x
    stz.w $F02F,x
ClearOpposingSchoolAt65:
    rep #$20
    lda.w wMagicSelected
    jsr.w ResolveSchoolRow
    and.w #$000F
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    inc.w wSchoolLevels,x
ClearOpposingSchoolEnd:
.ENDS

; Give five maximum JP if currently zero. Reject a full
; book. Initialize the group when needed and append the
; new ID to the first FF slot before subtracting its price.
.BANK 5 SLOT 0
.ORG $4F97
.SECTION "InstallSpell" FORCE
InstallSpell:
    jsr.w PackSpellSlots
    jsr.w CountSpellSlots
    ldx.b menuGearOffset
    lda.w wMemberMaxJP,x
    bne InstallSpellAt12
    lda.b #$05
    sta.w wMemberMaxJP,x
InstallSpellAt12:
    lda.w wMagicCount
    cmp.b #$08
    bne InstallSpellAt26
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    brl BrowseSpellOffersLoop2F
InstallSpellAt26:
    ldx.b menuGearOffset
    lda.w wMagicSelected
    jsr.w ResolveSchoolRow
    cmp.b #$04
    bcs InstallSpellAt45
    lda.w wMagicFirst
    cmp.b #$FF
    bne InstallSpellAt66
    rep #$20
    stz.w wSchoolLevels,x
    stz.w $F02C,x
    sep #$20
    bra InstallSpellAt52
InstallSpellAt45:
    lda.w wMagicSecond
    cmp.b #$FF
    bne InstallSpellAt66
    stz.w $F02E,x
    stz.w $F02F,x
InstallSpellAt52:
    rep #$20
    lda.w wMagicSelected
    jsr.w ResolveSchoolRow
    and.w #$000F
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    inc.w wSchoolLevels,x
InstallSpellAt66:
    ldx.b menuGearOffset
InstallSpellLoop68:
    lda.w wMemberSpells,x
    inx
    cmp.b #$FF
    bne InstallSpellLoop68
    dex
    lda.w wArtRow
    rep #$20
    and.w #$00FF
    tay
    sep #$20
    lda.w wArtList,y
    sta.w wMemberSpells,x
    jsr.w SpellPrice
    sta.b $38
    lda.w wMenuWallet
    sec
    sbc.b $38
    sta.w wMenuWallet
    sep #$20
    lda.b #$04
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    jsr.w DrawSpellWallet
    jsr.w RefreshSpellCounterList
InstallSpellEnd:
.ENDS

; Reset the selection and redisplay both sides.
.BANK 5 SLOT 0
.ORG $5039
.SECTION "FinishSpellChoice" FORCE
FinishSpellChoice:
    lda.b #$E0
    sta.w $2001
    jsr.w WaitMenuVBlank
    lda.b #$FF
    jsr.w DrawArtHelp
    jsr.w WaitMenuVBlank
    jsr.w CountSpellSlots
    jsr.w ClearSpellChoices
    jsr.w ListAvailableSchools
    brl RunSpellCounterLoopA6
FinishSpellChoiceEnd:
.ENDS

; Return result two to the entry service.
.BANK 5 SLOT 0
.ORG $5055
.SECTION "ExitSpellCounter" FORCE
ExitSpellCounter:
    lda.b #$02
    plp
    rts
ExitSpellCounterEnd:
.ENDS

; Show the party wallet in a five-digit field.
.BANK 5 SLOT 0
.ORG $5059
.SECTION "DrawSpellWallet" FORCE
DrawSpellWallet:
    php
    sep #$20
    lda.b #$4C
    sta.b $0B
    stz.b $0A
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b #$09
    sta.b menuResult
    lda.b #$17
    sta.b $08
    lda.b #$01
    sta.b $0C
    ldy.w #$02EA
    sty.b $0E
    jsr.w QueueMenuText
    ldx.w wMenuWallet
    stx.b $0E
    lda.b #$04
    sta.b menuResult
    lda.b #$05
    sta.b $0C
    jsr.w QueueMenuNumber
    jsr.w WaitMenuVBlank
    plp
    rts
DrawSpellWalletEnd:
.ENDS
