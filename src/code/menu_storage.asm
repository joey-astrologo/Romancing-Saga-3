; Prepare the eight-row bag and warehouse views together.
; Highlight one of the two transfer directions.
.BANK 5 SLOT 0
.ORG $9DE8
.SECTION "OpenWarehouse" FORCE
OpenWarehouse:
    php
    sep #$20
    jsr.w HideMenuSprites
    lda.b #$27
    sta.b $8E
    lda.b #$58
    sta.b $8D
    lda.b #$00
    sta.b $A7
    sta.b $A8
    jsr.w WaitMenuVBlank
    stz.b menuListRow
    stz.w wBagPage
    jsr.w CompactBagForMenu
    jsr.w GatherVaultRows
    lda.b #$01
    sta.b menuResult
    stz.b menuTextBase
    lda.b #$FF
    sta.w $3D87
    jsr.w DrawInventoryPage
    jsr.w WaitMenuVBlank
    stz.b menuResult
    jsr.w StageBagNames
    jsr.w WaitMenuVBlank
    lda.b #$01
    sta.b menuResult
    stz.b menuTextBase
    jsr.w DrawVaultRows
    jsr.w WaitMenuVBlank
    stz.b menuResult
    jsr.w DrawVaultNames
    jsr.w WaitMenuVBlank
    lda.b #$3C
    jsr.w SelectMenuString
    rep #$20
    lda.w #$3CE0
    sta.w wMenuTransferB
    lda.w #$0600
    sta.w $2B26
    stz.b menuTextBase
    lda.w #$0018
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.b #$3F
    jsr.w SelectMenuString
    rep #$20
    lda.w #$21F0
    sta.w wMenuTransferB
    lda.w #$0340
    sta.w $2B26
    stz.b menuTextBase
    lda.w #$000D
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    lda.b #$12
    sta.b menuResult
    lda.b #$01
    sta.b menuTextLine
    ldy.w #$5800
    sty.b menuTextBase
    lda.b #$03
    sta.b menuTextWidth
    ldy.w #$0046
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$0C
    sta.b menuResult
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$003E
    sty.b menuTextValue
    jsr.w QueueMenuText
    jsr.w WaitMenuVBlank
    lda.b #$02
    sta.b menuResult
    stz.b $07
    lda.b #$0C
    sta.b menuTextLine
    lda.b #$01
    sta.b $09
    jsr.w DrawLateMenuBar
    lda.b #$03
    sta.b menuResult
    lda.b #$0E
    sta.b $07
    lda.b #$12
    sta.b menuTextLine
    lda.b #$01
    sta.b $09
    jsr.w DrawLateMenuBar
    lda.b #$13
    sta.b $A7
    sta.b $A8
    stz.w wVaultPage
    stz.w wVaultSide
    stz.w wVaultRow
OpenWarehouseLoopF4:
    jsr.w WaitMenuVBlank
    lda.b #$05
    sta.b menuResult
    lda.b #$14
    sta.b menuTextLine
    ldy.w #$5800
    sty.b menuTextBase
    lda.b #$03
    sta.b menuTextWidth
    ldy.w #$0062
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    lda.w wVaultSide
    beq OpenWarehouseAt11C
    jsr.w QueueMenuText
    bra OpenWarehouseAt11F
OpenWarehouseAt11C:
    jsr.w QueueMenuHighlight
OpenWarehouseAt11F:
    lda.b #$16
    sta.b menuTextLine
    lda.b #$04
    sta.b menuTextWidth
    ldy.w #$0052
    sty.b menuTextValue
    lda.w wVaultSide
    bne OpenWarehouseAt136
    jsr.w QueueMenuText
    bra OpenWarehouseAt139
OpenWarehouseAt136:
    jsr.w QueueMenuHighlight
OpenWarehouseAt139:
    lda.b menuVideoShadow
    cmp.b #$0F
    beq OpenWarehouseAt143
    inc.b menuVideoShadow
    bra OpenWarehouseLoopF4
OpenWarehouseAt143:
    ldy.w #$A018
    sty.b menuResult
    lda.w wVaultSide
    jsr.w PositionMenuCursor
    jsr.w ReadMenuVertical
    lda.b menuResult
    beq OpenWarehouseAt15E
    lda.w wVaultSide
    inc a
    and.b #$01
    sta.w wVaultSide
OpenWarehouseAt15E:
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq OpenWarehouseLoopF4
    cmp.b #$01
    beq BrowseDeposits
    brl LeaveWarehouse
OpenWarehouseEnd:
.ENDS

; Reject the empty bag. A second selection on a different
; pair reorders the bag instead of transferring.
.BANK 5 SLOT 0
.ORG $9F54
.SECTION "BrowseDeposits" FORCE
BrowseDeposits:
    lda.w wVaultSide
    beq BrowseDepositsAt08
    brl BrowseWithdrawals
BrowseDepositsAt08:
    lda.w wBagSize
    bne BrowseDepositsAt1A
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    brl OpenWarehouseLoopF4
BrowseDepositsAt1A:
    jsr.w WaitMenuVBlank
    jsr.w DescribeBagCursor
BrowseDepositsLoop20:
    jsr.w WaitMenuVBlank
    lda.w wBagSize
    bne BrowseDepositsAt2B
    brl OpenWarehouseLoopF4
BrowseDepositsAt2B:
    stz.w $3D8C
    jsr.w NavigateBagPage
    ldy.w #$1882
    sty.b menuResult
    lda.b menuListRow
    jsr.w PositionMenuCursor
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq BrowseDepositsLoop20
    cmp.b #$01
    beq BrowseDepositsAt51
    jsr.w WaitMenuVBlank
    lda.b #$FF
    jsr.w DescribeInventoryItem
    brl OpenWarehouseLoopF4
BrowseDepositsAt51:
    lda.b menuListRow
    sta.w wBagStartRow
    lda.w wBagPage
    sta.w wBagStartPage
BrowseDepositsLoop5C:
    jsr.w WaitMenuVBlank
    stz.w $3D8C
    jsr.w DrawBagSelections
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq BrowseDepositsLoop5C
    cmp.b #$01
    beq BrowseDepositsAtC7
BrowseDepositsLoop70:
    jsr.w CompactBagForMenu
    lda.b #$E0
    sta.w wMenuSecondCursorY
    lda.w wBagStartRow
    sta.b menuListRow
    cmp.w wBagPageRows
    bcc BrowseDepositsAt88
    lda.w wBagPageRows
    dec a
    sta.b menuListRow
BrowseDepositsAt88:
    lda.w wBagStartPage
    sta.w wBagPage
    beq BrowseDepositsAt98
    cmp.w wBagPages
    bne BrowseDepositsAt98
    dec.w wBagPage
BrowseDepositsAt98:
    jsr.w CompactBagForMenu
    lda.w wBagPage
    sta.b menuTextBase
    lda.b #$01
    sta.b menuResult
    lda.b #$FF
    sta.w $3D87
    jsr.w DrawInventoryPage
    jsr.w WaitMenuVBlank
    lda.b #$58
    sta.b $8D
    lda.w wBagPage
    sta.b menuResult
    jsr.w StageBagNames
    jsr.w WaitMenuVBlank
    jsr.w DescribeBagCursor
    jsr.w WaitMenuVBlank
    brl BrowseDepositsLoop20
BrowseDepositsAtC7:
    lda.b menuListRow
    cmp.w wBagStartRow
    bne BrowseDepositsAtD6
    lda.w wBagPage
    cmp.w wBagStartPage
    beq DepositOne
BrowseDepositsAtD6:
    jsr.w SwapBagStacks
    jsr.w WaitMenuVBlank
    bra BrowseDepositsLoop70
BrowseDepositsEnd:
.ENDS

; Convert the displayed row and page to a pair offset.
; Increment the stored quantity unless at capacity, then
; decrement the bag. Repeat on held A.
.BANK 5 SLOT 0
.ORG $A032
.SECTION "DepositOne" FORCE
DepositOne:
    stz.w wVaultHold
    lda.b #$E0
    sta.w wMenuSecondCursorY
DepositOneLoop08:
    lda.w wBagPage
    asl a
    asl a
    asl a
    clc
    adc.b menuListRow
    asl a
    rep #$20
    and.w #$00FF
    sta.b vaultPair
    tax
    sep #$20
    lda.w wBagView,x
    sta.b vaultItem
    sta.b menuResult
    lda.b #$01
    sta.b menuTextLine
    jsr.w AddStackToStorage
    cmp.b #$00
    beq DepositOneAt3B
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    brl BrowseDepositsLoop70
DepositOneAt3B:
    jsr.w GatherVaultRows
    lda.b vaultItem
    jsr.w FindVaultPage
    lda.b #$06
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    lda.w wVaultTarget
    sta.b menuResult
    jsr.w DrawVaultNames
    lda.b #$01
    sta.b menuResult
    stz.w wVaultRow
    lda.w wVaultTarget
    sta.w wVaultPage
    sta.b menuTextBase
    jsr.w DrawVaultRows
    jsr.w WaitMenuVBlank
    ldx.b vaultPair
    dec.w wBagCount,x
    dec.w wBagViewCount,x
    bne DepositOneAt77
    brl BrowseDepositsLoop70
DepositOneAt77:
    lda.b #$01
    sta.b menuResult
    lda.w wBagPage
    sta.b menuTextBase
    lda.b #$FF
    sta.w $3D87
    jsr.w DrawInventoryPage
DepositOneLoop88:
    inc.w wVaultHold
    lda.b menuPadHeld
    and.b #$80
    beq DepositOneAtA5
    lda.w wVaultHold
    cmp.b #$0B
    bcs DepositOneAt9D
    jsr.w WaitMenuVBlank
    bra DepositOneLoop88
DepositOneAt9D:
    lda.b #$0E
    sta.w wVaultHold
    brl DepositOneLoop08
DepositOneAtA5:
    jsr.w WaitMenuVBlank
    brl BrowseDepositsLoop70
DepositOneEnd:
.ENDS

; Reject an empty warehouse. Wrap the first cursor
; and flash the second until confirmation or cancel.
.BANK 5 SLOT 0
.ORG $A0DD
.SECTION "BrowseWithdrawals" FORCE
BrowseWithdrawals:
    lda.w wVaultCount
    bne BrowseWithdrawalsAt12
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    brl OpenWarehouseLoopF4
BrowseWithdrawalsAt12:
    jsr.w WaitMenuVBlank
    jsr.w ShowVaultHelp
BrowseWithdrawalsLoop18:
    jsr.w WaitMenuVBlank
    lda.w wVaultCount
    bne BrowseWithdrawalsAt23
    brl OpenWarehouseLoopF4
BrowseWithdrawalsAt23:
    jsr.w MoveVaultCursor
    ldy.w #$180A
    sty.b menuResult
    lda.w wVaultRow
    jsr.w PositionMenuCursor
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq BrowseWithdrawalsLoop18
    cmp.b #$01
    beq BrowseWithdrawalsAt47
    jsr.w WaitMenuVBlank
    lda.b #$FF
    jsr.w DescribeInventoryItem
    brl OpenWarehouseLoopF4
BrowseWithdrawalsAt47:
    jsr.w WaitMenuVBlank
    ldy.w #$1808
    sty.b menuResult
    lda.w wVaultRow
    jsr.w PositionMenuCursor
    ldy.w #$180A
    sty.b menuResult
    lda.w wVaultRow
    jsr.w PositionSecondCursor
    lda.w wBagBlink
    inc a
    and.b #$01
    sta.w wBagBlink
    beq BrowseWithdrawalsAt70
    lda.b #$E0
    sta.w wMenuSecondCursorY
BrowseWithdrawalsAt70:
    jsr.w ReadMenuHorizontal
    jsr.w ReadMenuVertical
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq BrowseWithdrawalsAt47
    lda.b #$E0
    sta.w wMenuSecondCursorY
    lda.b menuResult
    cmp.b #$02
    beq BrowseWithdrawalsLoop18
    stz.w wVaultHold
BrowseWithdrawalsEnd:
.ENDS

; Try to add one item to the bag. Only success decrements
; the stored amount. On zero compact the list and clamp
; the page and row. A can repeat after the initial delay.
.BANK 5 SLOT 0
.ORG $A168
.SECTION "WithdrawOne" FORCE
WithdrawOne:
    lda.w wVaultPage
    asl a
    asl a
    asl a
    clc
    adc.w wVaultRow
    rep #$20
    and.w #$00FF
    asl a
    sta.b vaultPair
    tax
    sep #$20
    lda.w wVaultIds,x
    sta.b vaultItem
    sta.b menuResult
    jsr.w AddOneBagItem
    cmp.b #$00
    beq WithdrawOneAt2D
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    brl BrowseWithdrawalsLoop18
WithdrawOneAt2D:
    lda.b vaultItem
    jsr.w FindDepositPage
    lda.w wVaultTarget
    sta.w wBagPage
    stz.b menuListRow
    jsr.w CompactBagForMenu
    lda.b #$06
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    lda.w wVaultTarget
    sta.b menuResult
    jsr.w StageBagNames
    jsr.w WaitMenuVBlank
    lda.b #$01
    sta.b menuResult
    lda.w wVaultTarget
    sta.b menuTextBase
    lda.b #$FF
    sta.w $3D87
    jsr.w DrawInventoryPage
    jsr.w WaitMenuVBlank
    ldx.b vaultPair
    dec.w wVaultAmounts,x
    lda.b vaultItem
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    dec.w wStorage,x
    bne WithdrawOneAtC3
WithdrawOneLoop7A:
    jsr.w GatherVaultRows
    lda.w wVaultCount
    beq WithdrawOneAt91
    lda.w wVaultPage
    cmp.w wVaultPages
    bcc WithdrawOneAt91
    lda.w wVaultPages
    dec a
    sta.w wVaultPage
WithdrawOneAt91:
    lda.b #$01
    sta.b menuResult
    lda.w wVaultPage
    sta.b menuTextBase
    jsr.w DrawVaultRows
    lda.w wVaultRow
    cmp.w wVaultRows
    bcc WithdrawOneAtAC
    lda.w wVaultRows
    dec a
    sta.w wVaultRow
WithdrawOneAtAC:
    jsr.w WaitMenuVBlank
    lda.w wVaultPage
    sta.b menuResult
    jsr.w DrawVaultNames
    jsr.w WaitMenuVBlank
    jsr.w ShowVaultHelp
    jsr.w WaitMenuVBlank
    brl BrowseWithdrawalsLoop18
WithdrawOneAtC3:
    lda.b #$01
    sta.b menuResult
    lda.w wVaultPage
    sta.b menuTextBase
    jsr.w DrawVaultRows
WithdrawOneLoopCF:
    inc.w wVaultHold
    lda.b menuPadHeld
    and.b #$80
    beq WithdrawOneAtEC
    lda.w wVaultHold
    cmp.b #$0B
    bcs WithdrawOneAtE4
    jsr.w WaitMenuVBlank
    bra WithdrawOneLoopCF
WithdrawOneAtE4:
    lda.b #$0E
    sta.w wVaultHold
    brl WithdrawOne
WithdrawOneAtEC:
    jsr.w WaitMenuVBlank
    brl WithdrawOneLoop7A
WithdrawOneEnd:
.ENDS

; Reuse the standard menu fade and restore.
.BANK 5 SLOT 0
.ORG $A25A
.SECTION "LeaveWarehouse" FORCE
LeaveWarehouse:
    brl FadeMenuAndReturn
LeaveWarehouseEnd:
.ENDS

; Wrap rows and clamp pages. Recompute valid row count
; and refresh the selected item help after page changes.
.BANK 5 SLOT 0
.ORG $A25D
.SECTION "MoveVaultCursor" FORCE
MoveVaultCursor:
    sep #$20
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne MoveVaultCursorAt20
    dec.w wVaultRow
    lda.w wVaultRow
    cmp.b #$FF
    bne MoveVaultCursorAt1E
    lda.w wVaultRows
    dec a
    sta.w wVaultRow
    bra MoveVaultCursorAt1E
MoveVaultCursorAt1E:
    bra MoveVaultCursorAt34
MoveVaultCursorAt20:
    lda.b menuResult
    cmp.b #$02
    bne MoveVaultCursorAt37
    inc.w wVaultRow
    lda.w wVaultRow
    cmp.w wVaultRows
    bne MoveVaultCursorAt34
    stz.w wVaultRow
MoveVaultCursorAt34:
    jsr.w ShowVaultHelp
MoveVaultCursorAt37:
    jsr.w ReadMenuHorizontal
    lda.b menuResult
    cmp.b #$01
    bne MoveVaultCursorAt4F
    dec.w wVaultPage
    lda.w wVaultPage
    cmp.b #$FF
    bne MoveVaultCursorAt4D
    stz.w wVaultPage
MoveVaultCursorAt4D:
    bra MoveVaultCursorAt67
MoveVaultCursorAt4F:
    lda.b menuResult
    cmp.b #$02
    bne MoveVaultCursorAt93
    inc.w wVaultPage
    lda.w wVaultPage
    cmp.w wVaultPages
    bne MoveVaultCursorAt67
    lda.w wVaultPages
    dec a
    sta.w wVaultPage
MoveVaultCursorAt67:
    lda.w wVaultPage
    sta.b menuTextBase
    lda.b #$01
    sta.b menuResult
    jsr.w DrawVaultRows
    lda.w wVaultRow
    cmp.w wVaultRows
    bcc MoveVaultCursorAt82
    lda.w wVaultRows
    dec a
    sta.w wVaultRow
MoveVaultCursorAt82:
    jsr.w WaitMenuVBlank
    lda.w wVaultPage
    sta.b menuResult
    jsr.w DrawVaultNames
    jsr.w WaitMenuVBlank
    jsr.w ShowVaultHelp
MoveVaultCursorAt93:
    rts
MoveVaultCursorEnd:
.ENDS

; Count nonzero stored IDs preceding the selected type.
; Shift down by three to find its destination page.
.BANK 5 SLOT 0
.ORG $A2F1
.SECTION "FindVaultPage" FORCE
FindVaultPage:
    sep #$20
    sta.b menuResult
    ldx.w #$0000
    stz.b $3C
    stz.b $38
    lda.b #$FF
    sta.b $3D
FindVaultPageLoop0F:
    lda.w wStorage,x
    beq FindVaultPageAt21
    inc.b $38
    lda.b $3C
    cmp.b menuResult
    bne FindVaultPageAt21
    lda.b $38
    dec a
    sta.b $40
FindVaultPageAt21:
    inc.b $3C
    inx
    dec.b $3D
    bne FindVaultPageLoop0F
    lda.b $40
    lsr a
    lsr a
    lsr a
    sta.w wVaultTarget
    rts
FindVaultPageEnd:
.ENDS

; Locate the corresponding bag page after withdrawal
; by scanning 32 item and count pairs.
.BANK 5 SLOT 0
.ORG $A322
.SECTION "FindDepositPage" FORCE
FindDepositPage:
    sep #$20
    sta.b menuResult
    ldx.w #$0000
    stz.b $38
    lda.b #$20
    sta.b $3D
FindDepositPageLoop0D:
    lda.w wBagCount,x
    beq FindDepositPageAt20
    inc.b $38
    lda.w wBagItem,x
    cmp.b menuResult
    bne FindDepositPageAt20
    lda.b $38
    dec a
    sta.b $40
FindDepositPageAt20:
    inx
    inx
    dec.b $3D
    bne FindDepositPageLoop0D
    lda.b $40
    lsr a
    lsr a
    lsr a
    sta.w wVaultTarget
    rts
FindDepositPageEnd:
.ENDS

; Scan 255 counts, compact nonzero ID and amount pairs,
; append eight blank entries and round up to whole pages.
.BANK 5 SLOT 0
.ORG $A351
.SECTION "GatherVaultRows" FORCE
GatherVaultRows:
    sep #$20
    ldx.w #$0000
    ldy.w #$0000
    stz.b $38
    stz.b $3C
    lda.b #$FF
    sta.b $3D
GatherVaultRowsLoop10:
    lda.w wStorage,x
    beq GatherVaultRowsAt24
    inc.b $38
    lda.b $3C
    sta.w wVaultIds,y
    lda.w wStorage,x
    sta.w wVaultAmounts,y
    iny
    iny
GatherVaultRowsAt24:
    inc.b $3C
    inx
    dec.b $3D
    bne GatherVaultRowsLoop10
    tyx
    lda.b #$08
    sta.b $39
    lda.b #$FF
GatherVaultRowsLoop32:
    sta.w wVaultIds,x
    stz.w wVaultAmounts,x
    inx
    inx
    dec.b $39
    bne GatherVaultRowsLoop32
    lda.b $38
    sta.w wVaultCount
    stz.w wVaultPages
    lda.b $38
    beq GatherVaultRowsAt52
    dec a
    lsr a
    lsr a
    lsr a
    inc a
    sta.w wVaultPages
GatherVaultRowsAt52:
    rts
GatherVaultRowsEnd:
.ENDS

; Show the page indicator only above eight entries.
; Use the item flag at FE:9738 for the alternate palette.
.BANK 5 SLOT 0
.ORG $A3B4
.SECTION "DrawVaultRows" FORCE
DrawVaultRows:
    php
    sep #$20
    ldx.w #$5800
    stx.b $1C
    lda.b menuResult
    sta.b $1B
    lda.b menuTextBase
    sta.b $1A
    lda.b menuResult
    beq DrawVaultRowsAt1F
    lda.w wVaultCount
    beq DrawVaultRowsAt1F
    dec a
    lsr a
    lsr a
    lsr a
    bne DrawVaultRowsAt3E
DrawVaultRowsAt1F:
    lda.b #$02
    sta.b menuResult
    lda.b #$01
    sta.b menuTextLine
    ldx.b $1C
    stx.b menuTextBase
    lda.b #$08
    sta.b menuTextWidth
    ldx.w #$0000
    stx.b menuTextValue
    ldx.w #$0000
    stx.b menuTileCursor
    jsr.w QueueMenuText
    bra DrawVaultRowsAt84
DrawVaultRowsAt3E:
    ldy.b $1C
    sty.b menuTextBase
    ldy.w #$0000
    sty.b menuTileCursor
    ldy.w #$FFFF
    sty.b menuTextValue
    ldy.w #$A3A4
    sty.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    jsr.w QueueMenuText
    lda.b #$05
    sta.b menuResult
    lda.b #$01
    sta.b menuTextLine
    lda.b #$02
    sta.b menuTextWidth
    lda.b $1A
    inc a
    sta.b menuTextValue
    stz.b $0F
    jsr.w QueueMenuNumber
    lda.b #$08
    sta.b menuResult
    lda.b #$01
    sta.b menuTextLine
    lda.b #$02
    sta.b menuTextWidth
    lda.w wVaultPages
    sta.b menuTextValue
    stz.b $0F
    jsr.w QueueMenuNumber
DrawVaultRowsAt84:
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b $1B
    bne DrawVaultRowsAtBB
    lda.b #$08
    sta.b $44
    lda.b #$03
    sta.b $45
    ldx.b $1C
    stx.b menuTextBase
    ldx.w #$0000
    stx.b menuTextValue
DrawVaultRowsLoopA1:
    lda.b #$05
    sta.b menuResult
    lda.b $45
    sta.b menuTextLine
    lda.b #$0B
    sta.b menuTextWidth
    jsr.w QueueMenuText
    inc.b $45
    inc.b $45
    dec.b $44
    bne DrawVaultRowsLoopA1
    brl DrawVaultRowsAt180
DrawVaultRowsAtBB:
    lda.b $1A
    asl a
    asl a
    asl a
    sta.b $1A
    lda.w wVaultCount
    sec
    sbc.b $1A
    cmp.b #$09
    bcc DrawVaultRowsAtCE
    lda.b #$08
DrawVaultRowsAtCE:
    sta.w wVaultRows
    sta.b $44
    lda.b #$03
    sta.b $45
    lda.b #$08
    sta.b $46
    ldx.b $1C
    stx.b menuTextBase
    ldx.w #$00BA
    stx.b menuTextValue
    lda.b $44
    beq DrawVaultRowsAt150
    lda.b $1A
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
DrawVaultRowsLoopF3:
    lda.b #$05
    sta.b menuResult
    lda.b $45
    sta.b menuTextLine
    lda.b #$08
    sta.b menuTextWidth
    lda.w wVaultIds,x
    cmp.b #$E0
    bcc DrawVaultRowsAt121
    phx
    sec
    sbc.b #$E0
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.l $FE9738,x
    plx
    and.b #$80
    beq DrawVaultRowsAt121
    jsr.w QueueMenuHighlight
    bra DrawVaultRowsAt124
DrawVaultRowsAt121:
    jsr.w QueueMenuText
DrawVaultRowsAt124:
    ldy.b menuTextValue
    phy
    lda.b #$0D
    sta.b menuResult
    lda.b $45
    sta.b menuTextLine
    lda.b #$02
    sta.b menuTextWidth
    lda.w wVaultAmounts,x
    sta.b menuTextValue
    stz.b $0F
    jsr.w QueueMenuNumber
    ply
    sty.b menuTextValue
    inx
    inx
    inc.b $45
    inc.b $45
    dec.b $46
    dec.b $44
    bne DrawVaultRowsLoopF3
    lda.b $46
    beq DrawVaultRowsAt180
DrawVaultRowsAt150:
    lda.b #$05
    sta.b menuResult
    lda.b $45
    sta.b menuTextLine
    lda.b #$08
    sta.b menuTextWidth
    jsr.w QueueMenuText
    ldy.b menuTextValue
    phy
    lda.b #$0D
    sta.b menuResult
    lda.b $45
    sta.b menuTextLine
    lda.b #$02
    sta.b menuTextWidth
    stz.b menuTextValue
    stz.b $0F
    jsr.w QueueMenuText
    ply
    sty.b menuTextValue
    inc.b $45
    inc.b $45
    dec.b $46
    bne DrawVaultRowsAt150
DrawVaultRowsAt180:
    plp
    rts
DrawVaultRowsEnd:
.ENDS

; Use two 0800-byte packets, four names apiece. Set up
; one equipment icon per row and hide missing entries.
.BANK 5 SLOT 0
.ORG $A536
.SECTION "DrawVaultNames" FORCE
DrawVaultNames:
    php
    rep #$20
    lda.w $068D
    and.w #$2000
    ora.w #$05D0
    sta.w wMenuTransferB
    lda.w #$0800
    sta.w $2B26
    sep #$20
    lda.b menuResult
    asl a
    asl a
    asl a
    sta.b menuResult
    lda.w wVaultCount
    sec
    sbc.b menuResult
    cmp.b #$09
    bcc DrawVaultNamesAt2A
    lda.b #$08
DrawVaultNamesAt2A:
    sta.b $63
    lda.b #$18
    sta.b $64
    lda.b #$10
    sta.b $65
    lda.b #$08
    sta.b $62
    ldx.w #$0000
    stx.b menuTextBase
    lda.b menuResult
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
DrawVaultNamesLoop48:
    lda.w wVaultIds,x
    inx
    inx
    pha
    sta.b menuResult
    lda.b $63
    beq DrawVaultNamesAt58
    dec.b $63
    bra DrawVaultNamesAt5E
DrawVaultNamesAt58:
    pla
    lda.b #$FF
    pha
    sta.b menuResult
DrawVaultNamesAt5E:
    jsr.w RenderMenuItemName
    rep #$20
    lda.w #$0200
    clc
    adc.b menuTextBase
    sta.b menuTextBase
    sep #$20
    pla
    sta.b menuResult
    lda.b $65
    sta.b $07
    lda.b #$18
    sta.b menuTextLine
    lda.b $64
    sta.b $09
    jsr.w DrawEquipmentIcon
    inc.b $65
    lda.b $64
    clc
    adc.b #$10
    sta.b $64
    lda.b $62
    cmp.b #$05
    bne DrawVaultNamesAtA9
    jsr.w WaitMenuVBlank
    rep #$20
    lda.w wMenuTransferB
    and.w #$2000
    ora.w #$09D0
    sta.w wMenuTransferB
    lda.w #$0800
    sta.w $2B26
    stz.b menuTextBase
    sep #$20
DrawVaultNamesAtA9:
    dec.b $62
    bne DrawVaultNamesLoop48
    plp
    rts
DrawVaultNamesEnd:
.ENDS

; Resolve the cursor or use FF if empty.
.BANK 5 SLOT 0
.ORG $A5E5
.SECTION "ShowVaultHelp" FORCE
ShowVaultHelp:
    sep #$20
    lda.w wVaultPage
    asl a
    asl a
    asl a
    clc
    adc.w wVaultRow
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.w wVaultIds,x
    sta.b $3C
    lda.w wVaultCount
    bne ShowVaultHelpAt23
    lda.b #$FF
    sta.b $3C
ShowVaultHelpAt23:
    lda.b $3C
    jsr.w DescribeInventoryItem
    rts
ShowVaultHelpEnd:
.ENDS
