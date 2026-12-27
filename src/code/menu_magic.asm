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

; FF service argument chooses one of four special IDs.
; Otherwise filter six three-byte offers per school
; against all eight equipped slots.
.BANK 5 SLOT 0
.ORG $5094
.SECTION "ListSchoolOffers" FORCE
ListSchoolOffers:
    php
    rep #$20
    lda.w wMagicSelected
    jsr.w ResolveSchoolRow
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
    lda.b #$05
    sta.b $38
    ldx.w #$002C
    lda.b #$E0
ListSchoolOffersLoop39:
    sta.w $2129,x
    inx
    inx
    inx
    inx
    dec.b $38
    bne ListSchoolOffersLoop39
    lda.w wMagicSelected
    jsr.w ResolveSchoolRow
    clc
    adc.b #$05
    sta.b menuResult
    lda.b #$0A
    sta.b $07
    lda.b #$8E
    sta.b $08
    lda.b #$18
    sta.b $09
    jsr.w PositionPanelSprite
    ldx.w #$0000
    lda.b #$FF
ListSchoolOffersLoop63:
    sta.w wArtList,x
    inx
    cpx.w #$0008
    bne ListSchoolOffersLoop63
    lda.b menuArgument
    cmp.b #$FF
    bne ListSchoolOffersAtA8
    stz.w wMagicOffers
    lda.w wMagicSelected
    rep #$20
    and.w #$000F
    tax
    sep #$20
    lda.l $C55090,x
    sta.b $40
    lda.b #$08
    sta.b $3D
    ldx.b menuGearOffset
ListSchoolOffersLoop8C:
    lda.w wMemberSpells,x
    cmp.b $40
    beq ListSchoolOffersAtA0
    inx
    dec.b $3D
    bne ListSchoolOffersLoop8C
    lda.b $40
    sta.w wArtList
    inc.w wMagicOffers
ListSchoolOffersAtA0:
    lda.b #$01
    sta.w wMagicOfferPage
    brl ListSchoolOffersAtFC
ListSchoolOffersAtA8:
    lda.w wMagicSelected
    rep #$20
    and.w #$000F
    asl a
    sta.b $38
    asl a
    asl a
    asl a
    clc
    adc.b $38
    tax
    sep #$20
    lda.b #$06
    sta.b $3C
    stz.w wMagicOffers
    ldy.w #$0000
ListSchoolOffersLoopC6:
    lda.l $FE9CA6,x
    sta.b $40
    cmp.b #$FF
    beq ListSchoolOffersAtF0
    phx
    lda.b #$08
    sta.b $3D
    ldx.b menuGearOffset
ListSchoolOffersLoopD7:
    lda.w wMemberSpells,x
    cmp.b $40
    bne ListSchoolOffersAtE1
    plx
    bra ListSchoolOffersAtF0
ListSchoolOffersAtE1:
    inx
    dec.b $3D
    bne ListSchoolOffersLoopD7
    plx
    inc.w wMagicOffers
    lda.b $40
    sta.w wArtList,y
    iny
ListSchoolOffersAtF0:
    inx
    inx
    inx
    dec.b $3C
    bne ListSchoolOffersLoopC6
    lda.b #$01
    sta.w wMagicOfferPage
ListSchoolOffersAtFC:
    jsr.w WaitMenuVBlank
    ldx.w #$4C00
    stx.b menuResult
    lda.b #$01
    sta.b $0A
    jsr.w RenderArtList
    jsr.w WaitMenuVBlank
    plp
    rts
ListSchoolOffersEnd:
.ENDS

; Convert eight row IDs to six school indices.
.BANK 5 SLOT 0
.ORG $51B4
.SECTION "ResolveSchoolRow" FORCE
ResolveSchoolRow:
    php
    sep #$20
    phx
    xba
    lda.b #$00
    xba
    tax
    lda.l $C551A4,x
    plx
    plp
    rts
ResolveSchoolRowEnd:
.ENDS

; Combine shop availability with character restrictions.
; Use the two active school IDs for color and add the
; forget entry unless the mask is 3F.
.BANK 5 SLOT 0
.ORG $51C4
.SECTION "ListAvailableSchools" FORCE
ListAvailableSchools:
    php
    sep #$20
    ldy.w #$4C00
    sty.b $0A
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b menuArgument
    xba
    lda.b #$00
    xba
    tax
    lda.l $FE9D36,x
    sta.b $1A
    lda.b menuArgument
    cmp.b #$FF
    bne ListAvailableSchoolsAt25
    lda.w $0730
    sta.b $1A
ListAvailableSchoolsAt25:
    ldy.w #$0000
    lda.b #$E0
ListAvailableSchoolsLoop2A:
    sta.w $2151,y
    iny
    iny
    iny
    iny
    cpy.w #$0018
    bne ListAvailableSchoolsLoop2A
    stz.w wMagicRows
    stz.b $64
    lda.b #$08
    sta.b $65
    lda.b #$03
    sta.b $66
    lda.b #$80
    sta.b $67
    ldx.w #$0000
    ldy.w #$0000
ListAvailableSchoolsLoop4D:
    lda.b $67
    and.b $1A
    beq ListAvailableSchoolsAtD0
    lda.l $C551AC,x
    and.w wMagicBanned
    bne ListAvailableSchoolsAtD0
    stz.b $3C
    lda.b $64
    jsr.w ResolveSchoolRow
    cmp.w wMagicFirst
    beq ListAvailableSchoolsAt6D
    cmp.w wMagicSecond
    bne ListAvailableSchoolsAt6F
ListAvailableSchoolsAt6D:
    inc.b $3C
ListAvailableSchoolsAt6F:
    lda.l $C551A4,x
    clc
    adc.b #$05
    sta.b menuResult
    tya
    clc
    adc.b #$0A
    sta.b $07
    lda.b #$8E
    sta.b $08
    lda.b $66
    asl a
    asl a
    asl a
    sta.b $09
    jsr.w PositionPanelSprite
    lda.b #$14
    sta.b menuResult
    lda.l $C551A4,x
    asl a
    asl a
    asl a
    clc
    adc.b #$3E
    sta.b $0E
    stz.b $0F
    lda.b $66
    sta.b $08
    inc.b $66
    inc.b $66
    lda.b #$02
    sta.b $0C
    phx
    phy
    lda.b $3C
    bne ListAvailableSchoolsAtB5
    jsr.w QueueMenuText
    bra ListAvailableSchoolsAtB8
ListAvailableSchoolsAtB5:
    jsr.w QueueMenuHighlight
ListAvailableSchoolsAtB8:
    lda.b #$02
    sta.b $0C
    inc.b menuResult
    inc.b menuResult
    stz.b $0E
    jsr.w QueueMenuText
    ply
    plx
    inc.w wMagicRows
    lda.b $64
    sta.w wMagicSchools,y
    iny
ListAvailableSchoolsAtD0:
    lsr.b $67
    inx
    inc.b $64
    dec.b $65
    beq ListAvailableSchoolsAtDC
    brl ListAvailableSchoolsLoop4D
ListAvailableSchoolsAtDC:
    lda.w wMagicBanned
    cmp.b #$3F
    beq ListAvailableSchoolsAt10D
    inc.w wMagicRows
    lda.b #$0A
    sta.w wMagicSchools,y
    lda.b #$76
    sta.b $0E
    stz.b $0F
    lda.b #$14
    sta.b menuResult
    lda.b $66
    sta.b $08
    lda.b #$04
    sta.b $0C
    jsr.w QueueMenuHighlight
    inc.b $66
    inc.b $66
    lda.b menuSchoolRow
    cmp.w wMagicRows
    bcc ListAvailableSchoolsAt10D
    stz.b menuSchoolRow
ListAvailableSchoolsAt10D:
    lda.w wMagicRows
    sta.b $64
ListAvailableSchoolsLoop112:
    lda.b #$14
    sta.b menuResult
    stz.b $0E
    stz.b $0F
    lda.b $66
    sta.b $08
    inc.b $66
    inc.b $66
    lda.b #$04
    sta.b $0C
    jsr.w QueueMenuText
    inc.b $64
    lda.b $64
    cmp.b #$08
    bne ListAvailableSchoolsLoop112
    lda.b #$12
    sta.b menuResult
    lda.b #$13
    sta.b $08
    lda.b #$0C
    sta.b $0C
    ldy.w #$0302
    sty.b $0E
    jsr.w QueueMenuText
    jsr.w WaitMenuVBlank
    plp
    rts
ListAvailableSchoolsEnd:
.ENDS

; Skip FF slots in the active school pair. Return the
; corresponding art ID for the label.
.BANK 5 SLOT 0
.ORG $5314
.SECTION "GetSchoolLabel" FORCE
GetSchoolLabel:
    php
    phx
    sep #$20
    xba
    lda.b #$00
    xba
    tax
GetSchoolLabelLoop09:
    lda.w wMagicFirst,x
    cmp.b #$FF
    bne GetSchoolLabelAt13
    inx
    bra GetSchoolLabelLoop09
GetSchoolLabelAt13:
    tax
    clc
    adc.b #$05
    sta.b menuResult
    lda.l $C5530E,x
    plx
    plp
    rts
GetSchoolLabelEnd:
.ENDS

; Blank the unused positions above the regular spell list.
.BANK 5 SLOT 0
.ORG $5334
.SECTION "ClearUnusedSchoolRows" FORCE
ClearUnusedSchoolRows:
    php
    sep #$20
    ldx.w #$0000
    stx.b menuTileCursor
    stx.b $1E
    lda.b #$03
    sta.b $21
    lda.b #$02
    sec
    sbc.w wMagicLabels
    beq ClearUnusedSchoolRowsAt3D
    sta.b $62
    lda.b #$18
    sta.b $63
    ldy.w #$4C00
    sty.b $0A
    ldx.w #$0000
    stx.b $0E
ClearUnusedSchoolRowsLoop26:
    lda.b $21
    sta.b menuResult
    lda.b $63
    sta.b $08
    dec.b $63
    dec.b $63
    lda.b #$0C
    sta.b $0C
    jsr.w QueueMenuText
    dec.b $62
    bne ClearUnusedSchoolRowsLoop26
ClearUnusedSchoolRowsAt3D:
    lda.w wMagicLabels
    bne DrawLearnedSchools
    jsr.w WaitMenuVBlank
    plp
    rts
ClearUnusedSchoolRowsEnd:
.ENDS

; Render the one or two special labels and their icons.
.BANK 5 SLOT 0
.ORG $537B
.SECTION "DrawLearnedSchools" FORCE
DrawLearnedSchools:
    ldx.w #$2FD0
    stx.w wMenuTransferB
    ldx.w #$01FA
    stx.b $0E
    lda.b #$30
    sta.b $63
    stz.b $62
    ldx.w #$0000
DrawLearnedSchoolsLoop14:
    lda.b $21
    sta.b menuResult
    lda.b $63
    lsr a
    lsr a
    lsr a
    sta.b $08
    ldy.w #$4C00
    sty.b $0A
    lda.b #$0A
    sta.b $0C
    jsr.w QueueMenuHighlight
    lda.b menuResult
    clc
    adc.b #$0B
    sta.b menuResult
    lda.b #$01
    sta.b $0C
    ldx.b $0E
    phx
    ldx.w #$0006
    stx.b $0E
    jsr.w QueueMenuHighlight
    dec.b menuResult
    lda.b #$01
    sta.b $0C
    ldx.w #$0000
    stx.b $0E
    jsr.w QueueMenuText
    lda.b $62
    jsr.w GetSchoolLabel
    sta.b $20
    lda.b $62
    clc
    adc.b #$08
    sta.b $07
    lda.b #$08
    sta.b $08
    lda.b $63
    sta.b $09
    jsr.w PositionPanelSprite
    lda.b $63
    clc
    adc.b #$10
    sta.b $63
    lda.b $20
    sta.b menuResult
    ldx.b $1E
    stx.b $0A
    jsr.w RenderMenuTenByteName
    rep #$20
    lda.w #$0280
    clc
    adc.b $1E
    sta.b $1E
    sep #$20
    plx
    stx.b $0E
    lda.b $62
    inc a
    sta.b $62
    cmp.w wMagicLabels
    bne DrawLearnedSchoolsLoop14
    ldx.b $1E
    stx.w $2B26
    jsr.w WaitMenuVBlank
    plp
    rts
DrawLearnedSchoolsEnd:
.ENDS

; Recount, then render without separate school labels.
.BANK 5 SLOT 0
.ORG $5418
.SECTION "RefreshSpellCounterList" FORCE
RefreshSpellCounterList:
    jsr.w CountSpellSlots
    bra RefreshSpellBookAt06
RefreshSpellCounterListEnd:
.ENDS

; Recount and render both labels and spell names.
.BANK 5 SLOT 0
.ORG $541D
.SECTION "RefreshSpellBook" FORCE
RefreshSpellBook:
    jsr.w CountSpellSlots
    jsr.w ClearUnusedSchoolRows
RefreshSpellBookAt06:
    ldx.w #$4C00
    stx.b menuResult
    lda.b #$02
    sta.b $0A
    lda.w wMagicLabels
    sta.b $0B
    jsr.w RenderArtList
    rts
RefreshSpellBookEnd:
.ENDS

; Blank twelve lines in two batches of six.
.BANK 5 SLOT 0
.ORG $5435
.SECTION "ClearSpellChoices" FORCE
ClearSpellChoices:
    sep #$20
    lda.b #$12
    sta.b menuResult
    lda.b #$01
    sta.b $08
    ldy.w #$4C00
    sty.b $0A
    ldy.w #$0000
    sty.b $0E
    sty.b menuTileCursor
    lda.b #$0C
    sta.b $40
ClearSpellChoicesLoop1A:
    lda.b #$0D
    sta.b $0C
    jsr.w QueueMenuText
    inc.b $08
    inc.b $08
    lda.b $40
    cmp.b #$06
    bne ClearSpellChoicesAt33
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b menuTileCursor
ClearSpellChoicesAt33:
    dec.b $40
    bne ClearSpellChoicesLoop1A
    jsr.w WaitMenuVBlank
    rts
ClearSpellChoicesEnd:
.ENDS

; Treat labels and spells as one circular list.
.BANK 5 SLOT 0
.ORG $5470
.SECTION "MoveSpellRow" FORCE
MoveSpellRow:
    php
    sep #$20
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne MoveSpellRowAt26
    dec.w wArtRow
    lda.w wArtRow
    cmp.b #$FF
    bne MoveSpellRowAt21
    lda.w wMagicCount
    clc
    adc.w wMagicLabels
    dec a
    sta.w wArtRow
MoveSpellRowAt21:
    jsr.w DescribeFirstSpell
    bra MoveSpellRowAt43
MoveSpellRowAt26:
    lda.b menuResult
    cmp.b #$02
    bne MoveSpellRowAt43
    inc.w wArtRow
    lda.w wMagicCount
    clc
    adc.w wMagicLabels
    cmp.w wArtRow
    bne MoveSpellRowAt40
    lda.b #$00
    sta.w wArtRow
MoveSpellRowAt40:
    jsr.w DescribeFirstSpell
MoveSpellRowAt43:
    plp
    rts
MoveSpellRowEnd:
.ENDS

; Temporarily move the member offset from F037 to F03F.
.BANK 5 SLOT 0
.ORG $54B5
.SECTION "PackSpellSlots" FORCE
PackSpellSlots:
    php
    rep #$20
    lda.b menuGearOffset
    clc
    adc.w #$0008
    sta.b menuGearOffset
    jsr.w PackTechniqueSlots
    lda.b menuGearOffset
    sec
    sbc.w #$0008
    sta.b menuGearOffset
    plp
    rts
PackSpellSlotsEnd:
.ENDS

; Count eight spell slots, scan six school levels, and
; load the template restriction mask. Only layer four
; uses separate label rows.
.BANK 5 SLOT 0
.ORG $54CD
.SECTION "CountSpellSlots" FORCE
CountSpellSlots:
    php
    sep #$20
    lda.b #$08
    sta.b $40
    stz.w wMagicCount
    ldx.b menuGearOffset
CountSpellSlotsLoop0C:
    lda.w wMemberSpells,x
    inx
    cmp.b #$FF
    beq CountSpellSlotsAt17
    inc.w wMagicCount
CountSpellSlotsAt17:
    dec.b $40
    bne CountSpellSlotsLoop0C
    lda.b #$FF
    sta.w wMagicFirst
    sta.w wMagicSecond
    lda.b #$06
    sta.b $40
    stz.b $41
    ldx.b menuGearOffset
CountSpellSlotsLoop2B:
    lda.w wSchoolLevels,x
    cmp.b #$00
    beq CountSpellSlotsAt40
    lda.b $41
    cmp.b #$04
    bcs CountSpellSlotsAt3D
    sta.w wMagicFirst
    bra CountSpellSlotsAt40
CountSpellSlotsAt3D:
    sta.w wMagicSecond
CountSpellSlotsAt40:
    inx
    inc.b $41
    dec.b $40
    bne CountSpellSlotsLoop2B
    stz.w wMagicLabels
    lda.w wMenuLayer
    cmp.b #$04
    bne CountSpellSlotsAt65
    lda.w wMagicFirst
    cmp.b #$FF
    beq CountSpellSlotsAt5B
    inc.w wMagicLabels
CountSpellSlotsAt5B:
    lda.w wMagicSecond
    cmp.b #$FF
    beq CountSpellSlotsAt65
    inc.w wMagicLabels
CountSpellSlotsAt65:
    ldx.b menuGearOffset
    lda.w wPartyMembers,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    tax
    sep #$20
    lda.l $FE062D,x
    sta.w wMagicBanned
    cmp.b #$FF
    bne CountSpellSlotsAt8A
    stz.w wMagicBanned
CountSpellSlotsAt8A:
    plp
    rts
CountSpellSlotsEnd:
.ENDS

; The second selection already excludes the label count.
.BANK 5 SLOT 0
.ORG $5559
.SECTION "DescribeSecondSpell" FORCE
DescribeSecondSpell:
    php
    sep #$20
    lda.w wArtOther
    bra DescribeSpellByIndex
DescribeSecondSpellEnd:
.ENDS

; Resolve labels separately, subtracting their count
; before reading a spell.
.BANK 5 SLOT 0
.ORG $5561
.SECTION "DescribeFirstSpell" FORCE
DescribeFirstSpell:
    php
    sep #$20
    lda.w wArtRow
    sec
    sbc.w wMagicLabels
    bcs DescribeSpellByIndex
    lda.w wArtRow
    jsr.w GetSchoolLabel
    bra DescribeFirstSpellAt22
DescribeSpellByIndex:
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wMemberSpells,x
DescribeFirstSpellAt22:
    jsr.w DrawArtHelp
    plp
    rts
DescribeFirstSpellEnd:
.ENDS

; Display the price unless the service argument is FF.
; The successful price lookup returns A16.
.BANK 5 SLOT 0
.ORG $5588
.SECTION "DescribeSpellOffer" FORCE
DescribeSpellOffer:
    php
    sep #$20
    lda.w wArtRow
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wArtList,x
    pha
    jsr.w SpellPrice
DescribeSpellOfferEnd:
.ENDS

; Word return. Restore narrow mode before formatting.
.BANK 5 SLOT 0
.ORG $559D
.SECTION "ShowSpellPrice" FORCE
ShowSpellPrice:
    sta.b $0E
    lda.w #$4C00
    sta.b $0A
    stz.b menuTileCursor
    sep #$20
    lda.b #$12
    sta.b menuResult
    lda.b #$12
    sta.b $08
    lda.b #$05
    sta.b $0C
    jsr.w QueueMenuNumber
    lda.b #$17
    sta.b menuResult
    lda.b #$12
    sta.b $08
    lda.b #$06
    sta.b $0C
    ldy.w #$02EA
    sty.b $0E
    jsr.w QueueMenuText
    lda.b menuArgument
    cmp.b #$FF
    bne ShowSpellPriceAt37
    sta.w wMenuTiles
ShowSpellPriceAt37:
    jsr.w WaitMenuVBlank
    pla
    jsr.w DrawArtHelp
    plp
    rts
ShowSpellPriceEnd:
.ENDS

; Zero for FF or a free service. On a hit return A16.
; The miss exit at 5607 leaves A8. Callers rely on hits.
.BANK 5 SLOT 0
.ORG $55DD
.SECTION "SpellPrice" FORCE
SpellPrice:
    sep #$20
    sta.b $39
    cmp.b #$FF
    beq SpellPriceAt0E
    lda.b menuArgument
    cmp.b #$FF
    bne SpellPriceAt14
SpellPriceAt0E:
    rep #$20
    lda.w #$0000
    rts
SpellPriceAt14:
    ldx.w #$0000
    lda.b #$30
    sta.b $38
SpellPriceLoop1B:
    lda.l $FE9CA6,x
    cmp.b $39
    beq SpellPriceAt2B
    inx
    inx
    inx
    dec.b $38
    bne SpellPriceLoop1B
    rts
SpellPriceAt2B:
    rep #$20
    lda.l $FE9CA7,x
    rts
SpellPriceEnd:
.ENDS

; Reject an empty selection. Nonzero 24 is the counter
; view, where horizontal movement can return early.
.BANK 5 SLOT 0
.ORG $560F
.SECTION "ReorderSpells" FORCE
ReorderSpells:
    php
    sep #$20
    stz.b $25
    lda.w wMagicCount
    clc
    adc.w wMagicLabels
    bne PickFirstSpell
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    plp
    rts
ReorderSpellsEnd:
.ENDS

; Do not allow swaps with either label or with only one
; equipped spell. Return member-direction changes via 25.
.BANK 5 SLOT 0
.ORG $5629
.SECTION "PickFirstSpell" FORCE
PickFirstSpell:
    jsr.w WaitMenuVBlank
PickFirstSpellLoop03:
    jsr.w DescribeFirstSpell
PickFirstSpellLoop06:
    jsr.w WaitMenuVBlank
    jsr.w MoveSpellRow
    lda.b $24
    bne PickFirstSpellAt1F
    jsr.w ReadMenuShoulders
    lda.b menuResult
    beq PickFirstSpellAt1F
    sta.b $25
    jsr.w WaitMenuVBlank
    brl ExchangeSpellsAt48
PickFirstSpellAt1F:
    ldy.w #$3102
    sty.b menuResult
    lda.w wArtRow
    jsr.w PositionMenuCursor
    stz.b menuResult
    jsr.w AnimateGearPortrait
    lda.b $24
    beq PickFirstSpellAt42
    jsr.w ReadMenuHorizontal
    lda.b menuResult
    cmp.b #$02
    bne PickFirstSpellAt42
    jsr.w WaitMenuVBlank
    brl ExchangeSpellsAt48
PickFirstSpellAt42:
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne PickFirstSpellAt55
    lda.b #$03
    sta.b $25
    jsr.w WaitMenuVBlank
    brl ExchangeSpellsAt48
PickFirstSpellAt55:
    cmp.b #$01
    bne PickFirstSpellLoop06
    lda.w wArtRow
    cmp.w wMagicLabels
    bcc PickFirstSpellAt68
    lda.w wMagicCount
    cmp.b #$01
    bne PickSecondSpell
PickFirstSpellAt68:
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    bra PickFirstSpellLoop06
PickFirstSpellEnd:
.ENDS

; Skip the first selection on wrap, using actual spell
; indices underneath the school labels.
.BANK 5 SLOT 0
.ORG $569D
.SECTION "PickSecondSpell" FORCE
PickSecondSpell:
    lda.w wArtRow
    sec
    sbc.w wMagicLabels
    inc a
    sta.w wArtOther
    cmp.w wMagicCount
    bne PickSecondSpellAt13
    stz.w wArtOther
PickSecondSpellAt13:
    jsr.w DescribeSecondSpell
PickSecondSpellLoop16:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne PickSecondSpellAt44
PickSecondSpellLoop22:
    dec.w wArtOther
    lda.w wArtOther
    cmp.b #$FF
    bne PickSecondSpellAt33
    lda.w wMagicCount
    dec a
    sta.w wArtOther
PickSecondSpellAt33:
    lda.w wArtRow
    sec
    sbc.w wMagicLabels
    cmp.w wArtOther
    beq PickSecondSpellLoop22
    jsr.w DescribeSecondSpell
    bra PickSecondSpellAt69
PickSecondSpellAt44:
    lda.b menuResult
    cmp.b #$02
    bne PickSecondSpellAt69
PickSecondSpellLoop4A:
    inc.w wArtOther
    lda.w wArtOther
    cmp.w wMagicCount
    bne PickSecondSpellAt5A
    lda.b #$00
    sta.w wArtOther
PickSecondSpellAt5A:
    lda.w wArtRow
    sec
    sbc.w wMagicLabels
    cmp.w wArtOther
    beq PickSecondSpellLoop4A
    jsr.w DescribeSecondSpell
PickSecondSpellAt69:
    ldy.w #$3102
    sty.b menuResult
    lda.w wArtOther
    clc
    adc.w wMagicLabels
    jsr.w PositionMenuCursor
    ldy.w #$3100
    sty.b menuResult
    lda.w wArtRow
    jsr.w PositionSecondCursor
    lda.w wArtBlink
    inc a
    and.b #$01
    sta.w wArtBlink
    beq PickSecondSpellAt93
    lda.b #$E0
    sta.w wMenuSecondCursorY
PickSecondSpellAt93:
    stz.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne PickSecondSpellAtA9
    lda.b #$E0
    sta.w wMenuSecondCursorY
    brl PickFirstSpellLoop03
PickSecondSpellAtA9:
    cmp.b #$01
    beq ExchangeSpells
    brl PickSecondSpellLoop16
PickSecondSpellEnd:
.ENDS

; Exchange the two bytes in F03F and refresh the book.
.BANK 5 SLOT 0
.ORG $574D
.SECTION "ExchangeSpells" FORCE
ExchangeSpells:
    lda.w wArtRow
    sec
    sbc.w wMagicLabels
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wMemberSpells,x
    sta.b $38
    phx
    lda.w wArtOther
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wMemberSpells,x
    sta.b $39
    lda.b $38
    sta.w wMemberSpells,x
    plx
    lda.b $39
    sta.w wMemberSpells,x
    lda.b #$04
    sta.b menuResult
    jsr.w RequestMenuSound
    lda.b #$E0
    sta.w wMenuSecondCursorY
    jsr.w WaitMenuVBlank
    jsr.w RefreshSpellBook
ExchangeSpellsAt48:
    lda.b #$FF
    jsr.w DrawArtHelp
    jsr.w WaitMenuVBlank
    plp
    rts
ExchangeSpellsEnd:
.ENDS
