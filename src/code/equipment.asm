; Status 05. Hide the main layers during setup and clear the page.
.BANK 5 SLOT 0
.ORG $579F
.SECTION "OpenEquipment" FORCE
OpenEquipment:
    php
    sep #$20
    lda.b #$05
    sta.w wMenuLayer
    lda.b #$01
    sta.b menuVideoShadow+$1D
    sta.b menuVideoShadow+$1E
OpenEquipmentEnd:
.ENDS

; Fetch FE template restrictions +2B/+2C, queue both lists and
; transfer the eight sign tiles. 22 is the member byte offset.
.BANK 5 SLOT 0
.ORG $57AD
.SECTION "LoadEquipmentPage" FORCE
LoadEquipmentPage:
    jsr.w HideMenuSprites
    jsr.w ShowGearMember
    lda.b menuMember
    sta.b menuResult
    jsr.w QueueMemberName
    ldx.b menuGearOffset
    lda.w wPartyMembers,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b menuScratch
    asl a
    clc
    adc.b menuScratch
    tax
    sep #$20
    lda.l MemberTemplates+43,x
    sta.w wGearWeaponClass
    lda.l MemberTemplates+44,x
    sta.w wGearArmorClass
    ldx.w #$0200
    stx.b menuResult+$4
    jsr.w QueueWeaponList
    ldx.w #$24D0
    stx.w wMenuTransferB
    ldx.w #$0A00
    stx.w wMenuTransferB+$2
    jsr.w WaitMenuVBlank
    ldx.w #$0000
    stx.b menuResult+$4
    jsr.w QueueArmorList
    jsr.w WaitMenuVBlank
    ldx.w #$0000
CopyGearSigns:
    lda.l $EDBFC0,x
    sta.w wMenuTransferB+$4,x
    inx
    cpx.w #$0080
    bne CopyGearSigns
LoadEquipmentPageEnd:
.ENDS

; For each slot, bit 7 in weapon byte one or armor byte five
; locks changes. Armor lookup also increments the slot reader Y
; a second time. Preserve that extra increment.
.BANK 5 SLOT 0
.ORG $5811
.SECTION "MarkLockedEquipment" FORCE
MarkLockedEquipment:
    ldx.w #$3C20
    stx.w wMenuTransferB
    ldx.w #$0080
    stx.w wMenuTransferB+$2
    jsr.w WaitMenuVBlank
    ldy.b menuGearOffset
    lda.b #$08
    sta.b $44
    lda.b #$06
    sta.b $45
    ldx.w #$5400
    stx.b menuResult+$4
    ldx.w #$00BA
    stx.b menuResult+$8
    ldx.w #$0000
    stx.b menuTileCursor
    ldx.w #$0000
MarkNextGearSlot:
    lda.b #$07
    sta.b menuResult
    lda.b $45
    sta.b menuResult+$2
    lda.b #$08
    sta.b menuResult+$6
    lda.w wEquipment,y
    iny
    cmp.b #$FF
    beq DrawFreeGear
    cmp.b #$08
    bcc DrawFreeGear
    cmp.b #$60
    bcs ReadArmorLock
    phx
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    stz.b $46
    lda.l $FE0001,x
    plx
    and.b #$80
    beq FinishWeaponLock
    inc.b $46
FinishWeaponLock:
    bra TestGearLock
ReadArmorLock:
    phx
    sec
    sbc.b #$60
    iny
    rep #$20
    and.w #$00FF
    sta.b menuScratch
    asl a
    asl a
    asl a
    clc
    adc.b menuScratch
    tax
    sep #$20
    stz.b $46
    lda.l romArmor+$5,x
    plx
    and.b #$80
    beq TestGearLock
    inc.b $46
TestGearLock:
    lda.b $46
    beq DrawFreeGear
    lda.b #$01
    sta.w wGearLocked,x
    jsr.w QueueMenuAlternate
    bra AdvanceGearLock
DrawFreeGear:
    stz.w wGearLocked,x
    jsr.w QueueMenuText
AdvanceGearLock:
    inx
    inc.b $45
    inc.b $45
    dec.b $44
    bne MarkNextGearSlot
MarkLockedEquipmentEnd:
.ENDS

; Build the two total rows and three bars. Set up selection
; state and enable the visible layers.
.BANK 5 SLOT 0
.ORG $58B1
.SECTION "DrawEquipmentPage" FORCE
DrawEquipmentPage:
    ldx.b menuGearOffset
    jsr.w GatherEquipmentMasks
    jsr.w WaitMenuVBlank
    lda.b #$03
    sta.b menuResult
    lda.b #$16
    sta.b menuResult+$2
    ldx.w #$5400
    stx.b menuResult+$4
    lda.b #$02
    sta.b menuResult+$6
    ldx.w #$03E4
    stx.b menuResult+$8
    ldx.w #$0000
    stx.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$05
    sta.b menuResult
    lda.b #$02
    sta.b menuResult+$6
    ldx.w #$03C8
    stx.b menuResult+$8
    jsr.w QueueMenuText
    lda.b #$03
    jsr.w AppendHelpSeparator
    lda.b #$03
    sta.b menuResult
    lda.b #$18
    sta.b menuResult+$2
    ldx.w #$5400
    stx.b menuResult+$4
    lda.b #$02
    sta.b menuResult+$6
    ldx.w #$03EC
    stx.b menuResult+$8
    jsr.w QueueMenuText
    lda.b #$05
    sta.b menuResult
    lda.b #$02
    sta.b menuResult+$6
    ldx.w #$03C8
    stx.b menuResult+$8
    jsr.w QueueMenuText
    lda.b #$03
    jsr.w AppendHelpSeparator
    jsr.w UpdateGearSummary
    lda.b #$04
    jsr.w SelectMenuString
    rep #$20
    lda.w #$3CE0
    sta.w wMenuTransferB
    lda.w #$0600
    sta.w wMenuTransferB+$2
    stz.b menuResult+$4
    lda.w #$0018
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    lda.b #$54
    sta.b menuVideoShadow+$3
    lda.b #$27
    sta.b menuVideoShadow+$4
    jsr.w WaitMenuVBlank
    jsr.w DrawEquipmentBars
    jsr.w ShowGearAtCursor
    lda.b #$13
    sta.b menuVideoShadow+$1D
    sta.b menuVideoShadow+$1E
    stz.w wGearBlink
    stz.w wGearRow
    stz.w wGearPage
    stz.w wGearFlash
DrawEquipmentPageEnd:
.ENDS

; Up and down wrap among eight slots. Refresh the detail pane.
.BANK 5 SLOT 0
.ORG $595F
.SECTION "NavigateEquipment" FORCE
NavigateEquipment:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne TestNextGear
    dec.b gearSlot
    lda.b gearSlot
    cmp.b #$FF
    bne ShowPreviousGear
    lda.b #$07
    sta.b gearSlot
ShowPreviousGear:
    jsr.w ShowGearAtCursor
    bra CycleEquipmentMember
TestNextGear:
    lda.b menuResult
    cmp.b #$02
    bne CycleEquipmentMember
    inc.b gearSlot
    lda.b gearSlot
    cmp.b #$08
    bne ShowNextGear
    lda.b #$00
    sta.b gearSlot
ShowNextGear:
    jsr.w ShowGearAtCursor
NavigateEquipmentEnd:
.ENDS

; Exclude the selected slot when gathering constraints. Shoulder
; inputs reload a different member and wrap at party size.
.BANK 5 SLOT 0
.ORG $5991
.SECTION "CycleEquipmentMember" FORCE
CycleEquipmentMember:
    ldx.b menuGearOffset
    jsr.w GatherEquipmentMasks
    jsr.w ListGearCandidates
    jsr.w ReadMenuShoulders
    lda.b menuResult
    cmp.b #$01
    bne TestNextGearMember
    dec.b menuMember
    lda.b menuMember
    cmp.b #$FF
    bne LoadPreviousMember
    lda.l wPartyCountLong
    dec a
    sta.b menuMember
LoadPreviousMember:
    jsr.w WaitMenuVBlank
    brl LoadEquipmentPage
TestNextGearMember:
    lda.b menuResult
    cmp.b #$02
    bne ConfirmEquipmentSlot
    inc.b menuMember
    lda.b menuMember
    cmp.l wPartyCountLong
    bne LoadNextGearMember
    lda.b #$00
    sta.b menuMember
LoadNextGearMember:
    jsr.w WaitMenuVBlank
    brl LoadEquipmentPage
CycleEquipmentMemberEnd:
.ENDS

; Wait for a menu result. B exits. A on a locked slot plays
; the refusal sound without opening the replacement list.
.BANK 5 SLOT 0
.ORG $59D1
.SECTION "ConfirmEquipmentSlot" FORCE
ConfirmEquipmentSlot:
    ldy.w #$3020
    sty.b menuResult
    lda.b gearSlot
    jsr.w PositionMenuCursor
    stz.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuButtons
    lda.b menuResult
    bne CheckEquipmentCancel
    brl NavigateEquipment
CheckEquipmentCancel:
    cmp.b #$02
    bne CheckGearLock
    brl ExitEquipment
CheckGearLock:
    lda.b gearSlot
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wGearLocked,x
    beq OpenEquipmentPicker
    jsr.w WaitMenuVBlank
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    brl NavigateEquipment
ConfirmEquipmentSlotEnd:
.ENDS

; Retain equipped item, render the first page, reset row and
; page to zero and calculate the initial preview.
.BANK 5 SLOT 0
.ORG $5A0D
.SECTION "OpenEquipmentPicker" FORCE
OpenEquipmentPicker:
    lda.b #$FF
    sta.b menuVideoShadow+$1A
    jsr.w WaitMenuVBlank
    lda.b gearSlot
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wEquipment,x
    sta.w wGearOldID
    lda.b #$00
    sta.b menuResult
    jsr.w StageBagNames
    jsr.w WaitMenuVBlank
    lda.b #$01
    sta.b menuResult
    lda.b #$00
    sta.b menuResult+$4
    jsr.w DrawSecondaryBagPage
    jsr.w WaitMenuVBlank
    stz.b menuVideoShadow+$1A
    stz.w wGearRow
    stz.w wGearPage
    jsr.w PreviewEquipment
    stz.w wGearFlash
OpenEquipmentPickerEnd:
.ENDS

; Blink the equipment cursor. Wrap among eligible rows and
; the special removal row.
.BANK 5 SLOT 0
.ORG $5A4D
.SECTION "NavigateEquipmentPicker" FORCE
NavigateEquipmentPicker:
    jsr.w WaitMenuVBlank
    ldy.w #$301E
    sty.b menuResult
    lda.b gearSlot
    jsr.w PositionMenuCursor
    inc.w wGearFlash
    lda.w wGearFlash
    and.b #$01
    sta.w wGearFlash
    beq ReadGearRowInput
    lda.b #$E0
    sta.w wMenuOam+$1
ReadGearRowInput:
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne TestNextGearRow
    dec.w wGearRow
    lda.w wGearRow
    cmp.b #$FF
    bne PreviewPreviousGear
    lda.w wGearRows
    dec a
    sta.w wGearRow
PreviewPreviousGear:
    jsr.w PreviewEquipment
    brl PollEquipmentPicker
TestNextGearRow:
    lda.b menuResult
    cmp.b #$02
    bne PageEquipmentPicker
    inc.w wGearRow
    lda.w wGearRow
    cmp.w wGearRows
    bne PreviewNextGear
    lda.b #$00
    sta.w wGearRow
PreviewNextGear:
    jsr.w PreviewEquipment
    brl PollEquipmentPicker
NavigateEquipmentPickerEnd:
.ENDS

; Left on the first page enters swap mode. Clamp page-right
; at ceil(count/8) minus one.
.BANK 5 SLOT 0
.ORG $5AA8
.SECTION "PageEquipmentPicker" FORCE
PageEquipmentPicker:
    jsr.w ReadMenuHorizontal
    lda.w wBagSize
    bne TestPreviousGearPage
    lda.b menuResult
    cmp.b #$01
    beq EnterGearSwap
    brl PollEquipmentPicker
TestPreviousGearPage:
    lda.b menuResult
    cmp.b #$01
    bne TestNextGearPage
    dec.w wGearPage
    lda.w wGearPage
    cmp.b #$FF
    bne JumpGearRefresh
    lda.b #$00
    sta.w wGearPage
EnterGearSwap:
    jsr.w WaitMenuVBlank
    ldx.w #$0000
    stx.b menuTileCursor
    jsr.w UpdateGearSummary
    jsr.w WaitMenuVBlank
    brl StartEquipmentSwap
JumpGearRefresh:
    bra RefreshEquipmentPicker
TestNextGearPage:
    lda.b menuResult
    cmp.b #$02
    bne PollEquipmentPicker
    lda.w wBagSize
    dec a
    lsr a
    lsr a
    lsr a
    inc a
    sta.b menuScratch
    inc.w wGearPage
    lda.w wGearPage
    cmp.b menuScratch
    bne RefreshEquipmentPicker
    lda.b menuScratch
    dec a
    sta.w wGearPage
PageEquipmentPickerEnd:
.ENDS

; Refresh icons and preview on a page change. Poll the picker
; until cancelled or confirmed.
.BANK 5 SLOT 0
.ORG $5B01
.SECTION "RefreshEquipmentPicker" FORCE
RefreshEquipmentPicker:
    lda.w wGearPage
    sta.b menuResult
    jsr.w StageBagNames
    jsr.w WaitMenuVBlank
    lda.b #$01
    sta.b menuResult
    lda.w wGearPage
    sta.b menuResult+$4
    jsr.w DrawSecondaryBagPage
    jsr.w WaitMenuVBlank
    jsr.w PreviewEquipment
PollEquipmentPicker:
    ldy.w #$1880
    sty.b menuResult
    lda.w wGearRow
    jsr.w PositionSecondCursor
    lda.b #$01
    sta.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuButtons
    lda.b menuResult
    bne TestPickerCancel
    brl NavigateEquipmentPicker
TestPickerCancel:
    cmp.b #$02
    bne ConfirmEquipmentChange
RefreshEquipmentPickerEnd:
.ENDS

; Remove the picker and redraw current equipment totals.
.BANK 5 SLOT 0
.ORG $5B3E
.SECTION "CloseEquipmentPicker" FORCE
CloseEquipmentPicker:
    jsr.w WaitMenuVBlank
    lda.b #$E0
    sta.w $2125
    jsr.w HideBagSprites
    lda.b #$00
    sta.b menuResult
    jsr.w DrawSecondaryBagPage
    jsr.w WaitMenuVBlank
    ldx.w #$0000
    stx.b menuTileCursor
    jsr.w UpdateGearSummary
    jsr.w WaitMenuVBlank
    jsr.w ShowGearAtCursor
    brl NavigateEquipment
CloseEquipmentPickerEnd:
.ENDS

; Resolve the target item then return the old one to the bag.
; A failed selection or a full bag returns to the picker before
; the equipment or chosen stack changes.
.BANK 5 SLOT 0
.ORG $5B64
.SECTION "ConfirmEquipmentChange" FORCE
ConfirmEquipmentChange:
    lda.b gearSlot
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wEquipment,x
    sta.b menuResult
    lda.w wGearPage
    sta.b menuResult+$4
    lda.w wGearRow
    sta.b menuResult+$5
    jsr.w ResolveEquipmentChoice
    cmp.b #$00
    beq ReturnOldEquipment
    jsr.w WaitMenuVBlank
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    brl NavigateEquipmentPicker
ReturnOldEquipment:
    lda.b menuResult
    sta.b gearSelection
    lda.w wEquipment,x
    sta.b menuResult
    jsr.w AddOneBagItem
    cmp.b #$00
    beq InstallEquipment
    jsr.w WaitMenuVBlank
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    brl NavigateEquipmentPicker
ConfirmEquipmentChangeEnd:
.ENDS

; Play 05 for removal or 06 for replacement. Write slot before
; debiting the selected stack. Rebuild lists, totals and bars.
.BANK 5 SLOT 0
.ORG $5BB1
.SECTION "InstallEquipment" FORCE
InstallEquipment:
    lda.b gearSelection
    cmp.b #$FF
    bne SoundWearGear
    lda.b #$05
    sta.b menuResult
    jsr.w RequestMenuSound
    bra StoreEquipmentID
SoundWearGear:
    lda.b #$06
    sta.b menuResult
    jsr.w RequestMenuSound
StoreEquipmentID:
    lda.b gearSelection
    sta.w wEquipment,x
    sta.b menuResult
    jsr.w RemoveOneBagItem
    jsr.w WaitMenuVBlank
RedrawAfterEquipment:
    ldx.w #$0000
    stx.b menuResult+$4
    jsr.w QueueWeaponList
    ldx.w #$25D0
    stx.w wMenuTransferB
    ldx.w #$0800
    stx.w wMenuTransferB+$2
    jsr.w WaitMenuVBlank
    ldx.w #$0000
    stx.b menuTileCursor
    jsr.w UpdateGearSummary
    jsr.w WaitMenuVBlank
    jsr.w DrawEquipmentBars
    ldx.w #$0000
    stx.b menuResult+$4
    jsr.w QueueArmorList
    ldx.w #$29D0
    stx.w wMenuTransferB
    ldx.w #$0800
    stx.w wMenuTransferB+$2
    brl CloseEquipmentPicker
InstallEquipmentEnd:
.ENDS

; Clear the screen and return menu result 2.
.BANK 5 SLOT 0
.ORG $5C10
.SECTION "ExitEquipment" FORCE
ExitEquipment:
    jsr.w CloseItemWindow
    jsr.w ResetGearMember
    lda.b #$02
    plp
    rts
ExitEquipmentEnd:
.ENDS

; Capture constraints on the source if it is a first slot.
; Search eight destinations and refuse if none is legal.
.BANK 5 SLOT 0
.ORG $5C1A
.SECTION "StartEquipmentSwap" FORCE
StartEquipmentSwap:
    sep #$20
    lda.b #$FF
    sta.b gearWeaponClass
    sta.b gearArmorClass
    lda.b gearSlot
    and.b #$03
    bne FindSwapTarget
    lda.w wGearWeaponClass
    sta.b gearWeaponClass
    lda.w wGearArmorClass
    sta.b gearArmorClass
FindSwapTarget:
    lda.b #$08
    sta.b $44
    ldx.w #$0000
    stz.w wGearPage
TestSwapTarget:
    jsr.w CheckEquipmentSwap
    cmp.b #$00
    beq NavigateEquipmentSwap
    inc.w wGearPage
    dec.b $44
    bne TestSwapTarget
    stz.w wGearPage
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    brl PollEquipmentPicker
StartEquipmentSwapEnd:
.ENDS

; Cycle through compatible destinations in either direction.
.BANK 5 SLOT 0
.ORG $5C5A
.SECTION "NavigateEquipmentSwap" FORCE
NavigateEquipmentSwap:
    jsr.w ShowGearSwapTarget
ReadSwapInput:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne TestNextSwap
PreviousSwapTarget:
    dec.w wGearPage
    lda.w wGearPage
    cmp.b #$FF
    bne ValidatePreviousSwap
    lda.b #$07
    sta.w wGearPage
ValidatePreviousSwap:
    jsr.w CheckEquipmentSwap
    cmp.b #$00
    bne PreviousSwapTarget
    jsr.w ShowGearSwapTarget
    bra ConfirmEquipmentSwap
TestNextSwap:
    lda.b menuResult
    cmp.b #$02
    bne ConfirmEquipmentSwap
NextSwapTarget:
    inc.w wGearPage
    lda.w wGearPage
    cmp.b #$08
    bne ValidateNextSwap
    stz.w wGearPage
ValidateNextSwap:
    jsr.w CheckEquipmentSwap
    cmp.b #$00
    bne NextSwapTarget
    jsr.w ShowGearSwapTarget
NavigateEquipmentSwapEnd:
.ENDS

; Animate both slots. Right or B cancels, A commits.
.BANK 5 SLOT 0
.ORG $5CA1
.SECTION "ConfirmEquipmentSwap" FORCE
ConfirmEquipmentSwap:
    ldy.w #$301E
    sty.b menuResult
    lda.w wGearPage
    jsr.w PositionMenuCursor
    ldy.w #$3020
    sty.b menuResult
    lda.b gearSlot
    jsr.w PositionSecondCursor
    lda.b gearCursorTimer
    inc a
    and.b #$01
    sta.b gearCursorTimer
    beq ReadSwapConfirm
    lda.b #$E0
    sta.w $2125
ReadSwapConfirm:
    stz.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuHorizontal
    lda.b menuResult
    cmp.b #$02
    beq CancelEquipmentSwap
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne TestSwapAccept
CancelEquipmentSwap:
    stz.w wGearPage
    lda.b #$E0
    sta.w $2125
    jsr.w WaitMenuVBlank
    jsr.w PreviewEquipment
    jsr.w WaitMenuVBlank
    brl PollEquipmentPicker
TestSwapAccept:
    cmp.b #$01
    beq ExchangeEquipment
    brl ReadSwapInput
ConfirmEquipmentSwapEnd:
.ENDS

; Exchange the two IDs in the member record without touching
; the bag. Join the ordinary equipment redraw.
.BANK 5 SLOT 0
.ORG $5CF6
.SECTION "ExchangeEquipment" FORCE
ExchangeEquipment:
    lda.b gearSlot
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wEquipment,x
    sta.b menuScratch
    phx
    lda.w wGearPage
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wEquipment,x
    sta.b $39
    lda.b menuScratch
    sta.w wEquipment,x
    plx
    lda.b $39
    sta.w wEquipment,x
    jsr.w WaitMenuVBlank
    lda.b #$06
    sta.b menuResult
    jsr.w RequestMenuSound
    brl RedrawAfterEquipment
ExchangeEquipmentEnd:
.ENDS

; Require matching slot groups, distinct slots, an unlocked
; destination and distinct item IDs. FF means an empty slot.
.BANK 5 SLOT 0
.ORG $5D34
.SECTION "CheckEquipmentSwap" FORCE
CheckEquipmentSwap:
    lda.b gearSlot
    cmp.b #$04
    bcc TestWeaponGroup
    lda.w wGearPage
    cmp.b #$04
    bcc RejectSameSwap
    bra CheckSwapLock
TestWeaponGroup:
    lda.w wGearPage
    cmp.b #$04
    bcs RejectSameSwap
CheckSwapLock:
    lda.w wGearPage
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wGearLocked,x
    beq CheckSameSlot
    lda.b #$01
    rts
CheckSameSlot:
    lda.w wGearPage
    cmp.b gearSlot
    bne LoadSwapIDs
RejectSameSwap:
    lda.b #$01
    rts
LoadSwapIDs:
    lda.b gearSlot
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wEquipment,x
    sta.b $3C
    lda.w wGearPage
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wEquipment,x
    sta.b menuScratch
    cmp.b $3C
    beq RejectSameSwap
    lda.b menuScratch
    cmp.b #$FF
    bne CheckWeaponSwap
    lda.w wGearPage
    and.b #$03
    bne AllowEmptySwap
    lda.w wGearPage
    cmp.b #$04
    bcc CheckFirstWeaponDestination
    brl CheckFirstArmorDestination
AllowEmptySwap:
    lda.b #$00
    rts
CheckEquipmentSwapEnd:
.ENDS

; Check weapon class bits 3..7 in each direction when a first
; slot constrains the move.
.BANK 5 SLOT 0
.ORG $5DAA
.SECTION "CheckWeaponSwap" FORCE
CheckWeaponSwap:
    lda.w wGearPage
    cmp.b #$04
    bcs CheckArmorSwap
    lda.b menuScratch
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$F8
    sta.b $39
    lda.b gearWeaponClass
    cmp.b #$FF
    beq CheckFirstWeaponDestination
    cmp.b $39
    bne RejectSameSwap
CheckFirstWeaponDestination:
    lda.w wGearPage
    and.b #$03
    bne AllowWeaponSwap
    lda.b $3C
    sta.b menuScratch
    cmp.b #$FF
    beq AllowWeaponSwap
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$F8
    sta.b menuScratch
    lda.w wGearWeaponClass
    cmp.b #$FF
    beq AllowWeaponSwap
    lda.b menuScratch
    cmp.w wGearWeaponClass
    beq AllowWeaponSwap
    lda.b #$01
    rts
AllowWeaponSwap:
    lda.b #$00
    rts
CheckWeaponSwapEnd:
.ENDS

; Compare the low seven armor mask bits with the restrictions.
; Test both source and destination. Zero signals legal.
.BANK 5 SLOT 0
.ORG $5E04
.SECTION "CheckArmorSwap" FORCE
CheckArmorSwap:
    lda.b menuScratch
    sec
    sbc.b #$60
    rep #$20
    and.w #$00FF
    sta.b $39
    asl a
    asl a
    asl a
    clc
    adc.b $39
    tax
    sep #$20
    lda.l romArmor+$5,x
    and.b #$7F
    sta.b $39
    lda.b gearArmorClass
    cmp.b #$FF
    beq CheckFirstArmorDestination
    cmp.b $39
    beq CheckFirstArmorDestination
    lda.b #$01
    rts
CheckFirstArmorDestination:
    lda.w wGearPage
    and.b #$03
    bne AllowArmorSwap
    lda.b $3C
    sta.b menuScratch
    cmp.b #$FF
    beq AllowArmorSwap
    sec
    sbc.b #$60
    rep #$20
    and.w #$00FF
    sta.b menuScratch
    asl a
    asl a
    asl a
    clc
    adc.b menuScratch
    tax
    sep #$20
    lda.l romArmor+$5,x
    and.b #$7F
    sta.b menuScratch
    lda.w wGearArmorClass
    cmp.b #$FF
    beq AllowArmorSwap
    lda.b menuScratch
    cmp.w wGearArmorClass
    beq AllowArmorSwap
    lda.b #$01
    rts
AllowArmorSwap:
    lda.b #$00
    rts
CheckArmorSwapEnd:
.ENDS
