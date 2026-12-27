; Command 3. Save the member, compact the bag, draw the first page
; and set up the description. Return to the command menu on B.
.BANK 5 SLOT 0
.ORG $7206
.SECTION "RunInventory" FORCE
RunInventory:
    php
    sep #$20
    lda.b #$06
    sta.w wMenuLayer
    lda.b #$E0
    sta.w wMenuOam+$1
    stz.b menuListRow
    lda.b #$58
    sta.b menuVideoShadow+$3
    lda.b #$FF
    sta.b menuVideoShadow+$1A
    lda.b #$03
    sta.b menuResult
    stz.b menuResult+1
    lda.b #$12
    sta.b menuResult+$2
    lda.b #$01
    sta.b menuResult+$3
    jsr.w DrawLateMenuBar
    jsr.w WaitMenuVBlank
    stz.w wBagPage
    jsr.w CompactBagForMenu
    lda.b #$01
    sta.b menuResult
    stz.b menuResult+$4
    lda.b #$FF
    sta.w wBagListMode
    jsr.w DrawInventoryPage
    jsr.w WaitMenuVBlank
    stz.b menuResult
    jsr.w StageBagNames
    jsr.w WaitMenuVBlank
    jsr.w DescribeBagCursor
    jsr.w WaitMenuVBlank
    lda.b #$3C
    jsr.w SelectMenuString
    rep #$20
    lda.w #$1CE0
    sta.w wMenuTransferB
    lda.w #$0600
    sta.w wMenuTransferB+$2
    stz.b menuResult+$4
    lda.w #$0018
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    stz.b menuVideoShadow+$1A
    lda.b menuMember
    sta.w wBagSavedMember
RunInventoryEnd:
.ENDS

; Empty bags wait for B with no cursor. Otherwise read the first
; selection with no extra row for storage.
.BANK 5 SLOT 0
.ORG $727F
.SECTION "TestInventoryContents" FORCE
TestInventoryContents:
    lda.w wBagSize
    bne BagSourceFrame
EmptyBagFrame:
    lda.b #$E0
    sta.w wMenuOam+$1
    jsr.w WaitMenuVBlank
    lda.b #$07
    sta.b menuMember
    jsr.w DrawMenuParty
    jsr.w StepPortraitAnimation
    jsr.w ReadMenuVertical
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne EmptyBagFrame
    brl CloseInventory
BagSourceFrame:
    jsr.w WaitMenuVBlank
    stz.w wBagExtraRow
    jsr.w NavigateBagPage
    ldy.w #$1880
    sty.b menuResult
    lda.b menuListRow
    jsr.w PositionMenuCursor
    lda.b #$07
    sta.b menuMember
    jsr.w DrawMenuParty
    jsr.w StepPortraitAnimation
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq BagSourceFrame
    cmp.b #$01
    beq BeginBagOperation
    brl CloseInventory
TestInventoryContentsEnd:
.ENDS

; Save the source row and page. Allow storage as destination row 8.
.BANK 5 SLOT 0
.ORG $72D0
.SECTION "BeginBagOperation" FORCE
BeginBagOperation:
    lda.b menuListRow
    sta.w wBagStartRow
    lda.w wBagPage
    sta.w wBagStartPage
    jsr.w WaitMenuVBlank
    lda.b #$01
    sta.b menuResult
    lda.w wBagPage
    sta.b menuResult+$4
    stz.w wBagListMode
    jsr.w DrawInventoryPage
BagDestinationFrame:
    jsr.w WaitMenuVBlank
    lda.b #$08
    sta.w wBagExtraRow
    jsr.w DrawBagSelections
    lda.b #$07
    sta.b menuMember
    jsr.w DrawMenuParty
    jsr.w StepPortraitAnimation
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq BagDestinationFrame
    cmp.b #$01
    beq CommitBagOperation
BeginBagOperationEnd:
.ENDS

; After cancel or commit, compact and clamp the cursor and page.
; The final list mode suppresses the storage row.
.BANK 5 SLOT 0
.ORG $730D
.SECTION "RebuildBagPage" FORCE
RebuildBagPage:
    jsr.w CompactBagForMenu
    lda.b #$E0
    sta.w wMenuSecondCursorY
    lda.w wBagStartRow
    sta.b menuListRow
    cmp.w wBagPageRows
    bcc RecoverBagPage
    lda.w wBagPageRows
    dec a
    sta.b menuListRow
RecoverBagPage:
    lda.w wBagStartPage
    sta.w wBagPage
    beq RefreshBagList
    cmp.w wBagPages
    bne RefreshBagList
    dec.w wBagPage
RefreshBagList:
    jsr.w CompactBagForMenu
    lda.w wBagPage
    sta.b menuResult+$4
    lda.b #$01
    sta.b menuResult
    lda.b #$FF
    sta.w wBagListMode
    jsr.w DrawInventoryPage
    jsr.w WaitMenuVBlank
    lda.b #$03
    sta.b menuResult
    stz.b menuResult+1
    lda.b #$12
    sta.b menuResult+$2
    lda.b #$01
    sta.b menuResult+$3
    jsr.w DrawLateMenuBar
    lda.b #$58
    sta.b menuVideoShadow+$3
    lda.w wBagPage
    sta.b menuResult
    jsr.w StageBagNames
    jsr.w WaitMenuVBlank
    jsr.w DescribeBagCursor
    stz.b menuVideoShadow+$1A
    jsr.w WaitMenuVBlank
    brl TestInventoryContents
RebuildBagPageEnd:
.ENDS

; Row 8 moves the whole stack to storage. Otherwise a different
; destination swaps pairs. Selecting the same slot tries item use.
.BANK 5 SLOT 0
.ORG $7377
.SECTION "CommitBagOperation" FORCE
CommitBagOperation:
    lda.b menuListRow
    cmp.b #$08
    bne TestBagDestination
    lda.b #$05
    sta.b menuResult
    jsr.w RequestMenuSound
    lda.w wBagStartPage
    asl a
    asl a
    asl a
    clc
    adc.w wBagStartRow
    asl a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wBagItem,x
    sta.b menuResult
    lda.w wBagCount,x
    sta.b menuResult+$2
    jsr.w AddStackToStorage
    stz.w wBagCount,x
    jsr.w WaitMenuVBlank
    brl RebuildBagPage
TestBagDestination:
    lda.b menuListRow
    cmp.w wBagStartRow
    bne MoveBagStack
    lda.w wBagPage
    cmp.w wBagStartPage
    beq TestBagConsumable
MoveBagStack:
    brl SwapSelectedStacks
CommitBagOperationEnd:
.ENDS

; X returns the byte offset of an enabled effect record on success.
.BANK 5 SLOT 0
.ORG $73BF
.SECTION "TestBagConsumable" FORCE
TestBagConsumable:
    lda.w wBagPage
    asl a
    asl a
    asl a
    clc
    adc.b menuListRow
    asl a
    rep #$20
    and.w #$00FF
    sta.b menuPairOffset
    tay
    sep #$20
    lda.w wBagView,y
    jsr.w FindBagEffect
    cmp.b #$00
    bne DecodeBagEffect
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    brl RebuildBagPage
TestBagConsumableEnd:
.ENDS

; Decode up to three field offsets and a bounded amount. Bit 7 of
; the amount byte requests full recovery, represented internally by FF.
.BANK 5 SLOT 0
.ORG $73EA
.SECTION "DecodeBagEffect" FORCE
DecodeBagEffect:
    stz.w wItemFieldCount       ; The low-byte accumulators start at zero.
    stz.w wItemCarry
    stz.w $3DAB
    stz.w $3DAC
    ldy.w #$0000
    lda.l FieldItemEffects,x
    sta.w wItemFlags
    sta.b menuScratch
    and.b #$08
    beq TestBagField1C
    lda.b #$1A
    sta.w wItemFields,y
    iny
    inc.w wItemFieldCount
TestBagField1C:
    lda.b menuScratch
    and.b #$10
    beq TestBagField18
    lda.b #$1C
    sta.w wItemFields,y
    iny
    inc.w wItemFieldCount
TestBagField18:
    lda.b menuScratch
    and.b #$20
    beq ReadBagAmount
    lda.b #$18
    sta.w wItemFields,y
    iny
    inc.w wItemFieldCount
ReadBagAmount:
    lda.l FieldItemEffects+1,x
    pha
    and.b #$7F
    sta.w wItemAmount
    pla
    and.b #$80
    beq ChooseBagEffectScope
    lda.b #$FF
    sta.w wItemAmount
DecodeBagEffectEnd:
.ENDS

; Bit 0 selects one target. For a group at least one party member
; must have a field below its cap before applying the effect.
.BANK 5 SLOT 0
.ORG $7441
.SECTION "ChooseBagEffectScope" FORCE
ChooseBagEffectScope:
    lda.b menuScratch
    and.b #$01
    beq RequestGroupUse
    jsr.w ChooseItemTarget
    cmp.b #$02
    beq LeaveItemTarget
    jsr.w MemberNeedsItem
    cmp.b #$00
    bne UseOnMember
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
LeaveItemTarget:
    brl RedrawAfterUse
UseOnMember:
    jsr.w RestoreOneMember
    brl FinishBagEffect
RequestGroupUse:
    ldy.w #$1880
    sty.b menuResult
    lda.w wBagStartRow
    jsr.w PositionSecondCursor
    jsr.w ConfirmPartyItem
    cmp.b #$02
    beq CancelPartyItem
    ldy.w #$0000
    sty.b menuTargetOffset
    lda.w wPartyCount
    sta.b menuRowsLeft
CheckPartyNeeds:
    jsr.w MemberNeedsItem
    cmp.b #$00
    bne UseOnParty
    rep #$20
    lda.b menuTargetOffset
    clc
    adc.w #$0080
    sta.b menuTargetOffset
    sep #$20
    dec.b menuRowsLeft
    bne CheckPartyNeeds
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
CancelPartyItem:
    jsr.w WaitMenuVBlank
    brl RebuildBagPage
UseOnParty:
    lda.b #$E0
    sta.w wMenuSecondCursorY
    jsr.w RestorePartyMembers
ChooseBagEffectScopeEnd:
.ENDS

; Consume one copy only if bit 6 is set. Rebuild the visible page
; after use or after leaving the single-target panel.
.BANK 5 SLOT 0
.ORG $74AD
.SECTION "FinishBagEffect" FORCE
FinishBagEffect:
    ldy.b menuPairOffset
    lda.w wBagItem,y
    lda.w wItemFlags
    and.b #$40
    beq RedrawAfterUse
    lda.w wBagCount,y
    dec a
    sta.w wBagCount,y
RedrawAfterUse:
    jsr.w HideMenuOverlay
    lda.b #$FF
    sta.b menuVideoShadow+$1A
    lda.b menuListRow
    sta.w wBagStartRow
    lda.w wBagPage
    sta.w wBagStartPage
    jsr.w WaitMenuVBlank
    brl RebuildBagPage
SwapSelectedStacks:
    jsr.w SwapBagStacks
    jsr.w WaitMenuVBlank
    brl RebuildBagPage
FinishBagEffectEnd:
.ENDS

; Restore member and invalidate the menu uploads. Return A=2.
.BANK 5 SLOT 0
.ORG $74E1
.SECTION "CloseInventory" FORCE
CloseInventory:
    jsr.w ResetMemberSprites
    lda.w wBagSavedMember
    sta.b menuMember
    jsr.w CloseItemWindow
    jsr.w HideMenuSprites
    lda.b #$FF
    sta.w wMenuTransferB
    sta.w wMenuTransferA
    sta.w wMenuTiles
    sta.w wMenuColors
    lda.b #$02
    plp
    rts
CloseInventoryEnd:
.ENDS

; Exchange both ID and count using 16-bit loads in the live bag.
.BANK 5 SLOT 0
.ORG $7501
.SECTION "SwapBagStacks" FORCE
SwapBagStacks:
    sep #$20
    lda.b #$06
    sta.b menuResult
    jsr.w RequestMenuSound
    lda.w wBagPage
    asl a
    asl a
    asl a
    clc
    adc.b menuListRow
    asl a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wBagStartPage
    asl a
    asl a
    asl a
    clc
    adc.w wBagStartRow
    asl a
    rep #$20
    and.w #$00FF
    tay
    lda.w wBagItem,x
    sta.b menuScratch
    lda.w wBagItem,y
    sta.w wBagItem,x
    lda.b menuScratch
    sta.w wBagItem,y
    sep #$20
    rts
SwapBagStacksEnd:
.ENDS

; Position both cursors. Hide the source on other pages, or blink
; by alternating the second cursor Y with E0 on the source page.
.BANK 5 SLOT 0
.ORG $7540
.SECTION "DrawBagSelections" FORCE
DrawBagSelections:
    sep #$20
    jsr.w NavigateBagPage
    ldy.w #$1880
    sty.b menuResult
    lda.b menuListRow
    jsr.w PositionMenuCursor
    ldy.w #$1883
    sty.b menuResult
    lda.w wBagStartRow
    jsr.w PositionSecondCursor
    lda.w wBagPage
    cmp.w wBagStartPage
    bne HideBagOrigin
    lda.w wBagBlink
    inc a
    and.b #$01
    sta.w wBagBlink
    beq BagPointersDone
HideBagOrigin:
    lda.b #$E0
    sta.w wMenuSecondCursorY
BagPointersDone:
    rts
DrawBagSelectionsEnd:
.ENDS

; Move vertically with wrap. Left and Right clamp at the first and
; last pages. Row 8 survives a page change during destination choice.
.BANK 5 SLOT 0
.ORG $7573
.SECTION "NavigateBagPage" FORCE
NavigateBagPage:
    sep #$20
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne BagTryDown
    lda.b menuListRow
    cmp.b #$08
    beq WrapToLastItem
    dec.b menuListRow
    lda.b menuListRow
    cmp.b #$FF
    bne DescribePreviousItem
    lda.w wBagExtraRow
    bne WrapToStorage
WrapToLastItem:
    lda.w wBagPageRows
    dec a
    sta.b menuListRow
    bra DescribePreviousItem
WrapToStorage:
    sta.b menuListRow
DescribePreviousItem:
    jsr.w DescribeBagCursor
    bra TestBagPageKey
BagTryDown:
    lda.b menuResult
    cmp.b #$02
    bne TestBagPageKey
    inc.b menuListRow
    lda.b menuListRow
    cmp.w wBagPageRows
    bne CheckStorageWrap
    lda.w wBagExtraRow
    sta.b menuListRow
CheckStorageWrap:
    cmp.b #$09
    bne DescribeNextItem
    stz.b menuListRow
DescribeNextItem:
    jsr.w DescribeBagCursor
TestBagPageKey:
    jsr.w ReadMenuHorizontal
    lda.b menuResult
    cmp.b #$01
    bne BagTryRight
    dec.w wBagPage
    lda.w wBagPage
    cmp.b #$FF
    bne ClampBagRow
    stz.w wBagPage
ClampBagRow:
    bra ResizeBagPage
BagTryRight:
    lda.b menuResult
    cmp.b #$02
    bne BagNavigationDone
    inc.w wBagPage
    lda.w wBagPage
    cmp.w wBagPages
    bne ResizeBagPage
    lda.w wBagPages
    dec a
    sta.w wBagPage
ResizeBagPage:
    jsr.w CountBagPageRows
    lda.b menuListRow
    cmp.b #$08
    beq RedrawBagPage
    cmp.w wBagPageRows
    bcc RedrawBagPage
    lda.w wBagPageRows
    dec a
    sta.b menuListRow
RedrawBagPage:
    lda.w wBagPage
    sta.b menuResult+$4
    lda.b #$01
    sta.b menuResult
    stz.w wBagListMode
    lda.w wBagExtraRow
    bne DrawChangedBag
    dec.w wBagListMode
DrawChangedBag:
    jsr.w DrawInventoryPage
    jsr.w WaitMenuVBlank
    lda.w wBagPage
    sta.b menuResult
    jsr.w StageBagNames
    jsr.w WaitMenuVBlank
    jsr.w DescribeBagCursor
BagNavigationDone:
    rts
NavigateBagPageEnd:
.ENDS

; Compute the increments once, bracketing the animation with pauses.
.BANK 5 SLOT 0
.ORG $762A
.SECTION "RestoreOneMember" FORCE
RestoreOneMember:
    sep #$20
    lda.b #$3D
    sta.w wMenuLayer
    jsr.w ComputeItemIncrements
    jsr.w PauseItemCursor
    jsr.w AnimateItemEffect
    jsr.w PauseItemCursor
    lda.b #$06
    sta.w wMenuLayer
    rts
RestoreOneMemberEnd:
.ENDS

; Visit each slot at stride 80. A full member takes the short
; failure-sound path without receiving an increment.
.BANK 5 SLOT 0
.ORG $7643
.SECTION "RestorePartyMembers" FORCE
RestorePartyMembers:
    sep #$20
    jsr.w CloseItemWindow
    jsr.w HideMenuOverlay
    lda.b #$3D
    sta.w wMenuLayer
    ldy.w #$0000
    sty.b menuTargetOffset
    stz.b menuMember
    jsr.w WaitMenuVBlank
RestorePartySlot:
    ldy.w #$1803
    sty.b menuResult
    lda.b menuMember
    jsr.w PositionMemberCursor
    lda.b menuMember
    asl a
    asl a
    asl a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.b #$0A
    sta.w $3D48,x
    phx
    lda.b #$06
    sta.b $45
WaitPartyItem:
    jsr.w StepPortraitAnimation
    jsr.w WaitMenuVBlank
    dec.b $45
    bne WaitPartyItem
    plx
    stz.w $3D48,x
    lda.b menuMember
    sta.b menuResult
    lda.b #$FF
    sta.b menuVideoShadow+$1A
    jsr.w LoadMemberPanel
    stz.b menuVideoShadow+$1A
    lda.b #$48
    sta.b menuVideoShadow+$3
    jsr.w WaitMenuVBlank
    jsr.w ComputeItemIncrements
    jsr.w MemberNeedsItem
    cmp.b #$00
    beq FullPartySlot
    jsr.w AnimateItemEffect
    lda.b #$04
    bra SetPartyItemDelay
FullPartySlot:
    lda.b #$06
    sta.b menuResult
    jsr.w RequestMenuSound
    lda.b #$0E
SetPartyItemDelay:
    sta.b $48
WaitAfterPartySlot:
    jsr.w WaitMenuVBlank
    dec.b $48
    bne WaitAfterPartySlot
    rep #$20
    lda.b menuTargetOffset
    clc
    adc.w #$0080
    sta.b menuTargetOffset
    sep #$20
    inc.b menuMember
    lda.b menuMember
    cmp.w wPartyCount
    bne RestorePartySlot
    lda.b #$06
    sta.w wMenuLayer
    rts
RestorePartyMembersEnd:
.ENDS

; A=1 on the first unequal current and maximum byte, else zero.
.BANK 5 SLOT 0
.ORG $76DB
.SECTION "MemberNeedsItem" FORCE
MemberNeedsItem:
    sep #$20
    ldy.w #$0000
    lda.w wItemFieldCount
    sta.b menuScratch
CheckItemField:
    lda.w wItemFields,y
    rep #$20
    and.w #$00FF
    clc
    adc.b menuTargetOffset
    tax
    sep #$20
    lda.w wPartyMembers,x
    cmp.w $F001,x
    bne NeedItem
    iny
    dec.b menuScratch
    bne CheckItemField
    lda.b #$00
    rts
NeedItem:
    lda.b #$01
    rts
MemberNeedsItemEnd:
.ENDS

; Hold the selected member cursor for 19 VBlank waits.
.BANK 5 SLOT 0
.ORG $7706
.SECTION "PauseItemCursor" FORCE
PauseItemCursor:
    sep #$20
    lda.b #$13
    sta.w wItemTicks
HoldItemHighlight:
    jsr.w WaitMenuVBlank
    ldy.w #$1803
    sty.b menuResult
    lda.b menuMember
    jsr.w PositionMemberCursor
    jsr.w DrawMenuParty
    jsr.w StepPortraitAnimation
    dec.w wItemTicks
    bne HoldItemHighlight
    rts
PauseItemCursorEnd:
.ENDS

; Apply 32 fixed-point increments. Carry from the fractional byte
; feeds the whole byte. Refresh alternating views and finish all pages.
.BANK 5 SLOT 0
.ORG $7726
.SECTION "AnimateItemEffect" FORCE
AnimateItemEffect:
    sep #$20
    lda.b #$20
    sta.w wItemTicks
ItemEffectStep:
    jsr.w WaitMenuVBlank
    lda.w wItemTicks
    and.b #$07
    bne BeginItemFields
    lda.b #$6D
    sta.b menuResult
    jsr.w RequestMenuSound
BeginItemFields:
    lda.b #$FF
    sta.w wMenuTransferB
    ldy.w #$0000
    lda.w wItemFieldCount
    sta.b $3C
AddItemIncrement:
    lda.w wItemFields,y
    rep #$20
    and.w #$00FF
    clc
    adc.b menuTargetOffset
    tax
    sep #$20
    lda.w wItemFraction,y
    clc
    adc.w wItemCarry,y
    sta.w wItemCarry,y
    lda.w wItemWhole,y
    adc.w wPartyMembers,x
    sta.w wPartyMembers,x
    iny
    dec.b $3C
    bne AddItemIncrement
    lda.b menuMember
    sta.b menuResult
    lda.w wItemTicks
    and.b #$01
    beq DrawItemValues
    jsr.w LoadMemberPanel
    bra AdvanceItemStep
DrawItemValues:
    ldy.w #$4800
    sty.b menuResult+$4
    jsr.w QueueMemberVitals
AdvanceItemStep:
    dec.w wItemTicks
    bne ItemEffectStep
    jsr.w WaitMenuVBlank
    lda.b menuMember
    sta.b menuResult
    ldy.w #$4800
    sty.b menuResult+$4
    jsr.w QueueMemberVitals
    jsr.w WaitMenuVBlank
    lda.b menuMember
    sta.b menuResult
    ldy.w #$4400
    sty.b menuResult+$4
    jsr.w QueueMemberVitals
    jsr.w WaitMenuVBlank
    lda.b menuMember
    sta.b menuResult
    ldy.w #$5800
    sty.b menuResult+$4
    jsr.w QueueMemberVitals
    jsr.w WaitMenuVBlank
    rts
AnimateItemEffectEnd:
.ENDS

; Per field, clamp gain to the missing amount then form gain * 256 / 32.
; Store fraction and whole in parallel arrays indexed by field.
.BANK 5 SLOT 0
.ORG $77BF
.SECTION "ComputeItemIncrements" FORCE
ComputeItemIncrements:
    sep #$20
    ldy.w #$0000
    lda.w wItemFieldCount
    sta.b $39
ComputeFieldGain:
    lda.w wItemFields,y
    rep #$20
    and.w #$00FF
    clc
    adc.b menuTargetOffset
    tax
    sep #$20
    lda.w wItemAmount
    sta.b menuScratch
    lda.w wPartyMembers,x
    clc
    adc.b menuScratch
    bcs LimitItemGain
    cmp.w $F001,x
    bcc DivideFieldGain
LimitItemGain:
    lda.w $F001,x
    sec
    sbc.w wPartyMembers,x
    sta.b menuScratch
DivideFieldGain:
    lda.b menuScratch           ; XBA followed by five shifts divides the 8.8 value by 32.
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wItemFraction,y
    xba
    sta.w wItemWhole,y
    iny
    dec.b $39
    bne ComputeFieldGain
    rts
ComputeItemIncrementsEnd:
.ENDS

; IDs below E0 are ineligible. For E0 through FF multiply the relative
; ID by two and test the enable bit of the flags byte.
.BANK 5 SLOT 0
.ORG $780E
.SECTION "FindBagEffect" FORCE
FindBagEffect:
    sep #$20
    sta.b menuScratch
    stz.b $3A
    lda.b menuScratch
    cmp.b #$E0
    bcc BagEffectFound
    sec
    sbc.b #$E0
    asl a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l FieldItemEffects,x
    and.b #$80
    beq BagEffectFound
    inc.b $3A
BagEffectFound:
    lda.b $3A                   ; A is a boolean, X is defined only for IDs at or above E0.
    rts
FindBagEffectEnd:
.ENDS

; Start at party slot zero and wrap in both directions. Return A=1
; or 2 and the selected record offset at direct page 2C.
.BANK 5 SLOT 0
.ORG $7833
.SECTION "ChooseItemTarget" FORCE
ChooseItemTarget:
    sep #$20
    jsr.w CloseItemWindow
    jsr.w HideMenuOverlay
    lda.b #$FF
    sta.b menuVideoShadow+$1A
    jsr.w WaitMenuVBlank
    stz.b menuResult
    jsr.w LoadMemberPanel
    stz.b menuVideoShadow+$1A
    lda.b #$48
    sta.b menuVideoShadow+$3
    lda.b #$E0
    sta.w wMenuSecondCursorY
    stz.b menuMember
ItemTargetFrame:
    jsr.w WaitMenuVBlank
    jsr.w DrawMenuParty
    jsr.w StepPortraitAnimation
    jsr.w ReadMemberDirection
    lda.b menuResult
    cmp.b #$01
    bne ItemTargetDown
    dec.b menuMember
    lda.b menuMember
    cmp.b #$FF
    bne MoveItemTargetUp
    lda.l wPartyCountLong
    dec a
    sta.b menuMember
MoveItemTargetUp:
    bra RefreshItemTarget
ItemTargetDown:
    cmp.b #$02
    bne DrawTargetPointer
    inc.b menuMember
    lda.b menuMember
    cmp.l wPartyCountLong
    bne RefreshItemTarget
    stz.b menuMember
RefreshItemTarget:
    jsr.w WaitMenuVBlank
    lda.b menuMember
    sta.b menuResult
    jsr.w LoadMemberPanel
DrawTargetPointer:
    ldy.w #$1803
    sty.b menuResult
    lda.b menuMember
    jsr.w PositionMemberCursor
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq ItemTargetFrame
    pha
    jsr.w WaitMenuVBlank
    lda.b menuMember
    rep #$20
    and.w #$00FF
    xba
    lsr a
    sta.b menuTargetOffset
    sep #$20
    pla
    rts
ChooseItemTargetEnd:
.ENDS

; Cycle the highlight through the whole party until A or B.
.BANK 5 SLOT 0
.ORG $78B5
.SECTION "ConfirmPartyItem" FORCE
ConfirmPartyItem:
    lda.b #$3E
    sta.w wMenuLayer
    stz.w $06D7
    sep #$20
GroupConfirmFrame:
    jsr.w WaitMenuVBlank
    ldy.w #$1803
    sty.b menuResult
    lda.b menuMember
    jsr.w PositionMemberCursor
    inc.b menuMember
    lda.b menuMember
    cmp.w wPartyCount
    bne ReadGroupDecision
    stz.b menuMember
ReadGroupDecision:
    jsr.w StepPortraitAnimation
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq GroupConfirmFrame
    pha
    lda.b #$E0
    sta.w wMenuOam+$1
    lda.b #$06
    sta.w wMenuLayer
    rep #$20
    stz.b menuTargetOffset
    sep #$20
    pla
    rts
ConfirmPartyItemEnd:
.ENDS

; Keep nonzero counts in order, pad with FF/00 and snapshot all
; 64 bytes at 4F05. Compute ceil(count / 8) before sizing this page.
.BANK 5 SLOT 0
.ORG $78F4
.SECTION "CompactBagForMenu" FORCE
CompactBagForMenu:
    php
    sep #$20
    stz.w wBagPageRows
    lda.b #$20
    sta.b menuRowsLeft
    sta.b $41
    ldx.w #$0000
    ldy.w #$0000
CompactNextStack:
    lda.w wBagCount,x
    beq AdvanceBagInput
    sta.w wBagCount,y
    lda.w wBagItem,x
    sta.w wBagItem,y
    iny
    iny
    inc.w wBagPageRows
    dec.b menuRowsLeft
AdvanceBagInput:
    inx
    inx
    dec.b $41
    bne CompactNextStack
    lda.b menuRowsLeft
    beq SnapshotBag
ClearUnusedPair:
    lda.b #$00
    sta.w wBagCount,y
    lda.b #$FF
    sta.w wBagItem,y
    iny
    iny
    dec.b menuRowsLeft
    bne ClearUnusedPair
SnapshotBag:
    lda.b #$40
    sta.b menuRowsLeft
    ldx.w #$0000
CopyBagView:
    lda.w wBagItem,x
    sta.w wBagView,x
    inx
    dec.b menuRowsLeft
    bne CopyBagView
    lda.w wBagPageRows
    sta.w wBagSize
    stz.w wBagPages
    lda.w wBagPageRows
    beq SetBagRows
    dec a
    lsr a
    lsr a
    lsr a
    inc a
    sta.w wBagPages
SetBagRows:
    jsr.w CountBagPageRows
    plp
    rts
CompactBagForMenuEnd:
.ENDS

; A full page has eight rows. The last has count minus eight times
; the page number. The empty-bag path checks the total independently.
.BANK 5 SLOT 0
.ORG $7962
.SECTION "CountBagPageRows" FORCE
CountBagPageRows:
    sep #$20
    lda.w wBagPage
    asl a
    asl a
    asl a
    sta.b menuScratch
    lda.w wBagSize
    sec
    sbc.b menuScratch
    sta.w wBagPageRows
    lda.w wBagPage
    inc a
    cmp.w wBagPages
    beq BagRowsReady
    lda.b #$08
    sta.w wBagPageRows
BagRowsReady:
    rts
CountBagPageRowsEnd:
.ENDS

; A supplies an explicit row. Join the shared description reader.
.BANK 5 SLOT 0
.ORG $7984
.SECTION "DescribeBagRow" FORCE
DescribeBagRow:
    sep #$20
    sta.b $3A
    bra ReadBagDescription
DescribeBagRowEnd:
.ENDS

; Convert page and row into a pair offset. Use FF for storage or empty.
.BANK 5 SLOT 0
.ORG $798A
.SECTION "DescribeBagCursor" FORCE
DescribeBagCursor:
    sep #$20
    lda.b menuListRow
    sta.b $3A
ReadBagDescription:
    cmp.b #$08
    beq NoBagDescription
    lda.w wBagPage
    asl a
    asl a
    asl a
    asl a
    sta.b menuScratch
    lda.b $3A
    asl a
    clc
    adc.b menuScratch
    sta.b menuScratch
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wBagView,x
    sta.b $3C
    lda.w wBagSize
    bne RenderBagDescription
NoBagDescription:
    lda.b #$FF
    sta.b $3C
RenderBagDescription:
    lda.b $3C
    ldx.w #$0000
    stz.b menuResult+$A
    jsr.w DescribeInventoryItem
    rts
DescribeBagCursorEnd:
.ENDS

; Saturate the entire 256-byte store. IDs 00..07 and E0..EF
; allow 99 copies, all other slots allow nine.
.BANK 5 SLOT 0
.ORG $79C6
.SECTION "ClampStorageCounts" FORCE
ClampStorageCounts:
    sep #$20
    ldx.w #$0000
    stz.b menuScratch
ClampStorageSlot:
    lda.b menuScratch
    cmp.b #$08
    bcc ClampStorageLarge
    cmp.b #$E0
    bcc ClampStorageNine
    cmp.b #$F0
    bcc ClampStorageLarge
ClampStorageNine:
    lda.w wStorage,x
    cmp.b #$0A
    bcc NextStorageSlot
    lda.b #$09
    sta.w wStorage,x
    bra NextStorageSlot
ClampStorageLarge:
    lda.w wStorage,x
    cmp.b #$64
    bcc NextStorageSlot
    lda.b #$63
    sta.w wStorage,x
NextStorageSlot:
    inc.b menuScratch
    inx
    cpx.w #$0100
    bne ClampStorageSlot
    rts
ClampStorageCountsEnd:
.ENDS

; Input ID and count at offsets 06 and 08. Preserve X. Return the
; overflow indicator in A, including on byte carry.
.BANK 5 SLOT 0
.ORG $79FE
.SECTION "AddStackToStorage" FORCE
AddStackToStorage:
    php
    phx
    rep #$20
    stz.b menuScratch
    lda.b menuResult
    and.w #$00FF
    tax
    sep #$20
    cmp.b #$08
    bcc AddLargeStack
    cmp.b #$E0
    bcc AddSmallStack
    cmp.b #$F0
    bcc AddLargeStack
AddSmallStack:
    lda.w wStorage,x
    clc
    adc.b menuResult+$2
    bcs LimitSmallStack
    cmp.b #$0A
    bcc SaveStorageCount
LimitSmallStack:
    inc.b menuScratch
    lda.b #$09
    bra SaveStorageCount
AddLargeStack:
    lda.w wStorage,x
    clc
    adc.b menuResult+$2
    bcs LimitLargeStack
    cmp.b #$64
    bcc SaveStorageCount
LimitLargeStack:
    inc.b menuScratch
    lda.b #$63
SaveStorageCount:
    sta.w wStorage,x
    lda.b menuScratch
    plx
    plp
    rts
AddStackToStorageEnd:
.ENDS
