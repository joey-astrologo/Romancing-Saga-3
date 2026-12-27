; Service 0A. Set up the two lists and commander's name
; and portrait. On an editable team choose the largest
; of seven counters for the initial help heading.
.BANK 5 SLOT 0
.ORG $B264
.SECTION "OpenBattlePrep" FORCE
OpenBattlePrep:
    php
    sep #$20
    jsr.w HideMenuSprites
    lda.b #$27
    sta.b $8E
    lda.b #$44
    sta.b $8D
    ldy.w #$FFFE
    sty.b $91
    lda.b #$00
    sta.b $A7
    sta.b $A8
    lda.b #$02
    sta.b menuResult
    stz.b menuTextBase
    jsr.w LoadMenuGraphic
    ldy.w #$2B28
    ldx.w #$C040
    lda.b #$7E
    xba
    lda.b #$ED
    jsl.l TradeServiceTwo
    jsr.w WaitMenuVBlank
    ldy.w #$6300
    sty.w wMenuTransferB
    ldy.w #$0400
    sty.w $2B26
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    lda.b #$00
OpenBattlePrepLoop48:
    sta.w $2B28,y
    iny
    sta.w $2B28,y
    iny
    cpy.w #$0400
    bne OpenBattlePrepLoop48
    jsr.w SelectPrepLeader
    jsr.w EnableHelpWindow
    ldx.w #$4400
    stx.b $1A
    jsr.w DrawActiveOrders
    ldx.w #$4C00
    stx.b $1A
    jsr.w DrawActiveOrders
    lda.b prepPortrait
    sta.b menuResult
    lda.b #$80
    sta.b menuTextBase
    ldx.w #$0000
    stx.b menuTextValue
    jsr.w QueuePortraitPalette
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b #$15
    sta.b menuResult
    lda.b #$0A
    sta.b menuTextLine
    ldy.w #$4400
    sty.b menuTextBase
    lda.b #$06
    sta.b menuTextWidth
    ldy.w #$00EA
    sty.b menuTextValue
    jsr.w QueueMenuAlternate
    ldy.w #$4C00
    sty.b menuTextBase
    lda.b #$06
    sta.b menuTextWidth
    ldy.w #$00EA
    sty.b menuTextValue
    jsr.w QueueMenuAlternate
    jsr.w WaitMenuVBlank
    lda.b #$41
    jsr.w SelectMenuString
    rep #$20
    lda.w #$3C20
    sta.w wMenuTransferB
    lda.w #$02C0
    sta.w $2B26
    stz.b menuTextBase
    lda.w #$000B
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.b prepEditable
    bne OpenBattlePrepAtDA
    lda.b #$40
    bra OpenBattlePrepAtFD
OpenBattlePrepAtDA:
    ldx.w #$0007
    stz.b $38
    stz.b $3C
OpenBattlePrepLoopE1:
    lda.w $FAF7,x
    cmp.b $38
    bcc OpenBattlePrepAtED
    sta.b $38
    txa
    sta.b $3C
OpenBattlePrepAtED:
    dex
    bne OpenBattlePrepLoopE1
    lda.b $38
    bne OpenBattlePrepAtF8
    lda.b #$40
    bra OpenBattlePrepAtFD
OpenBattlePrepAtF8:
    lda.b $3C
    clc
    adc.b #$40
OpenBattlePrepAtFD:
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FDB000,x
    clc
    adc.w #$B094
    sta.b menuWorkPtr
    lda.w #$3CC0
    sta.w wMenuTransferB
    lda.w #$00C0
    sta.w $2B26
    stz.b menuTextBase
    lda.w #$0003
    sta.b menuResult
    sep #$20
    lda.b #$FD
    sta.b $77
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.b #$00
    sta.b $38
    lda.b prepEditable
    beq OpenBattlePrepAt139
    lda.b #$01
    sta.b $38
OpenBattlePrepAt139:
    ldx.w #$4400
    lda.b $38
    jsr.w DrawPrepHelp
    lda.w wPrepFormations
    jsr.w DrawFormationDiagram
    lda.b #$13
    sta.b $A7
    sta.b $A8
    stz.b prepTab
    stz.w $3D8F
    stz.w $3D92
    stz.w $3D93
OpenBattlePrepLoop158:
    jsr.w WaitMenuVBlank
    stz.b menuResult
    jsr.w AnimatePrepLeader
    lda.b menuVideoShadow
    cmp.b #$0F
    beq ChoosePrepTab
    inc.b menuVideoShadow
    lda.b #$0F
    sec
    sbc.b menuVideoShadow
    asl a
    asl a
    asl a
    asl a
    ora.b #$01
    sta.b $8C
    bra OpenBattlePrepLoop158
OpenBattlePrepEnd:
.ENDS

; Only the protagonist can change selections. Select
; one of two pages or exit via the common fade.
.BANK 5 SLOT 0
.ORG $B3DB
.SECTION "ChoosePrepTab" FORCE
ChoosePrepTab:
    lda.b prepEditable
    beq ChoosePrepTabAt49
    lda.b #$50
    sec
    sbc.b #$FC
    sta.w $2001
    lda.b #$10
    sta.w wMenuOam
    lda.b prepTab
    beq ChoosePrepTabAt1A
    lda.b #$78
    sta.w wMenuOam
ChoosePrepTabAt1A:
    lda.b #$50
    sta.w $2002
    lda.b #$3C
    sta.w $2003
    jsr.w ReadMenuHorizontal
    lda.b menuResult
    cmp.b #$01
    bne ChoosePrepTabAt39
    stz.b prepTab
    ldx.w #$4400
    lda.b #$01
    jsr.w DrawPrepHelp
    bra ChoosePrepTabAt49
ChoosePrepTabAt39:
    cmp.b #$02
    bne ChoosePrepTabAt49
    lda.b #$01
    sta.b prepTab
    ldx.w #$4400
    lda.b #$02
    jsr.w DrawPrepHelp
ChoosePrepTabAt49:
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq OpenBattlePrepLoop158
    cmp.b #$01
    beq ChoosePrepTabAt57
    brl EndBattlePrep
ChoosePrepTabAt57:
    lda.b prepEditable
    beq OpenBattlePrepLoop158
    lda.b prepTab
    beq ChooseFormationSlot
    brl ChooseOrderSlot
ChoosePrepTabEnd:
.ENDS

; Toggle between the two active formation slots.
; Reject when no alternatives are known.
.BANK 5 SLOT 0
.ORG $B43D
.SECTION "ChooseFormationSlot" FORCE
ChooseFormationSlot:
    jsr.w WaitMenuVBlank
    stz.w wPrepPage
    jsr.w GatherPrepFormations
    lda.b #$48
    sta.b $8D
    stz.b prepRow
    stz.b prepSlot
    jsr.w DescribeFormationSlot
ChooseFormationSlotLoop14:
    jsr.w WaitMenuVBlank
    stz.b menuResult
    jsr.w AnimatePrepLeader
    jsr.w ReadMenuVertical
    lda.b menuResult
    beq ChooseFormationSlotAt2D
    lda.b prepSlot
    inc a
    and.b #$01
    sta.b prepSlot
    jsr.w DescribeFormationSlot
ChooseFormationSlotAt2D:
    ldy.w #$5030
    sty.b menuResult
    lda.b prepSlot
    jsr.w PositionMenuCursor
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq ChooseFormationSlotLoop14
    cmp.b #$02
    bne ChooseFormationSlotAt57
    jsr.w WaitMenuVBlank
    lda.b #$44
    sta.b $8D
    ldx.w #$4400
    lda.b #$01
    jsr.w DrawPrepHelp
    jsr.w WaitMenuVBlank
    brl OpenBattlePrepLoop158
ChooseFormationSlotAt57:
    lda.w wPrepCount
    bne BrowseFormationRows
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    bra ChooseFormationSlotLoop14
ChooseFormationSlotEnd:
.ENDS

; Wrap the row and clamp the page to the available
; alternatives. Cancel returns to slot selection.
.BANK 5 SLOT 0
.ORG $B4A2
.SECTION "BrowseFormationRows" FORCE
BrowseFormationRows:
    jsr.w DescribeFormationChoice
BrowseFormationRowsLoop03:
    jsr.w WaitMenuVBlank
    lda.b #$01
    sta.b menuResult
    jsr.w AnimatePrepLeader
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne BrowseFormationRowsAt26
    dec.b prepRow
    lda.b prepRow
    cmp.b #$FF
    bne BrowseFormationRowsAt24
    lda.w wPrepRows
    dec a
    sta.b prepRow
BrowseFormationRowsAt24:
    bra BrowseFormationRowsAt35
BrowseFormationRowsAt26:
    cmp.b #$02
    bne BrowseFormationRowsAt38
    inc.b prepRow
    lda.b prepRow
    cmp.w wPrepRows
    bne BrowseFormationRowsAt35
    stz.b prepRow
BrowseFormationRowsAt35:
    jsr.w DescribeFormationChoice
BrowseFormationRowsAt38:
    jsr.w ReadMenuHorizontal
    lda.b menuResult
    cmp.b #$01
    bne BrowseFormationRowsAt50
    dec.w wPrepPage
    lda.w wPrepPage
    cmp.b #$FF
    bne BrowseFormationRowsAt4E
    stz.w wPrepPage
BrowseFormationRowsAt4E:
    bra BrowseFormationRowsAt66
BrowseFormationRowsAt50:
    cmp.b #$02
    bne BrowseFormationRowsAt6F
    inc.w wPrepPage
    lda.w wPrepPage
    cmp.w wPrepPages
    bne BrowseFormationRowsAt66
    lda.w wPrepPages
    dec a
    sta.w wPrepPage
BrowseFormationRowsAt66:
    jsr.w DescribeFormationChoice
    jsr.w GatherPrepFormations
    jsr.w ClampPrepRow
BrowseFormationRowsAt6F:
    ldy.w #$50B0
    sty.b menuResult
    lda.b prepRow
    jsr.w PositionMenuCursor
    ldy.w #$5030
    sty.b menuResult
    lda.b prepSlot
    jsr.w PositionSecondCursor
    lda.w wPrepBlink
    inc a
    and.b #$01
    sta.w wPrepBlink
    beq BrowseFormationRowsAt93
    lda.b #$E0
    sta.w wMenuSecondCursorY
BrowseFormationRowsAt93:
    jsr.w ReadMenuButtons
    lda.b menuResult
    bne BrowseFormationRowsAt9D
    brl BrowseFormationRowsLoop03
BrowseFormationRowsAt9D:
    cmp.b #$02
    bne ReplaceFormation
    lda.b #$E0
    sta.w wMenuSecondCursorY
    jsr.w DescribeFormationSlot
    brl ChooseFormationSlotLoop14
BrowseFormationRowsEnd:
.ENDS

; Write the selected formation into FAEE or FAEF
; and rebuild the filtered list and diagram.
.BANK 5 SLOT 0
.ORG $B54E
.SECTION "ReplaceFormation" FORCE
ReplaceFormation:
    lda.b prepSlot
    rep #$20
    and.w #$000F
    tay
    lda.w wPrepPage
    and.w #$000F
    asl a
    asl a
    asl a
    clc
    adc.b prepRow
    and.w #$00FF
    tax
    sep #$20
    lda.w wPrepList,x
    sta.w wPrepFormations,y
    lda.b #$06
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    ldy.w #$4800
    sty.b $1A
    jsr.w DrawActiveOrders
    jsr.w GatherPrepFormations
    jsr.w ClampPrepRow
    lda.b #$E0
    sta.w wMenuSecondCursorY
    jsr.w DescribeFormationSlot
    brl ChooseFormationSlotLoop14
ReplaceFormationEnd:
.ENDS

; Cycle through six active orders. Slot zero is fixed.
.BANK 5 SLOT 0
.ORG $B591
.SECTION "ChooseOrderSlot" FORCE
ChooseOrderSlot:
    jsr.w WaitMenuVBlank
    jsr.w HideFormationDiagram
    stz.w wPrepPage
    jsr.w GatherPrepOrders
    lda.b #$4C
    sta.b $8D
    stz.b prepRow
    stz.b prepSlot
    jsr.w DescribeOrderSlot
ChooseOrderSlotLoop17:
    jsr.w WaitMenuVBlank
    stz.b menuResult
    jsr.w AnimatePrepLeader
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne ChooseOrderSlotAt37
    dec.b prepSlot
    lda.b prepSlot
    cmp.b #$FF
    bne ChooseOrderSlotAt45
    lda.b #$06
    dec a
    sta.b prepSlot
    bra ChooseOrderSlotAt45
ChooseOrderSlotAt37:
    cmp.b #$02
    bne ChooseOrderSlotAt48
    inc.b prepSlot
    lda.b prepSlot
    cmp.b #$06
    bne ChooseOrderSlotAt45
    stz.b prepSlot
ChooseOrderSlotAt45:
    jsr.w DescribeOrderSlot
ChooseOrderSlotAt48:
    ldy.w #$5098
    sty.b menuResult
    lda.b prepSlot
    jsr.w PositionMenuCursor
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq ChooseOrderSlotLoop17
    cmp.b #$02
    bne ChooseOrderSlotAt80
    jsr.w WaitMenuVBlank
    ldy.w #$4400
    sty.b $1A
    jsr.w DrawActiveOrders
    lda.b #$44
    sta.b $8D
    ldx.w #$4400
    lda.b #$02
    jsr.w DrawPrepHelp
    jsr.w WaitMenuVBlank
    lda.w wPrepFormations
    jsr.w DrawFormationDiagram
    brl OpenBattlePrepLoop158
ChooseOrderSlotAt80:
    lda.b prepSlot
    bne BrowseOrderRows
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    bra ChooseOrderSlotLoop17
ChooseOrderSlotEnd:
.ENDS

; When there is no candidate, try rearranging existing
; orders. Also enter rearrangement off the first page.
.BANK 5 SLOT 0
.ORG $B61E
.SECTION "BrowseOrderRows" FORCE
BrowseOrderRows:
    lda.w wPrepCount
    bne BrowseOrderRowsAt0B
    jsr.w ReorderPrepOrders
    brl ChooseOrderSlotLoop17
BrowseOrderRowsAt0B:
    jsr.w DescribeOrderChoice
BrowseOrderRowsLoop0E:
    jsr.w WaitMenuVBlank
    lda.b #$01
    sta.b menuResult
    jsr.w AnimatePrepLeader
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne BrowseOrderRowsAt31
    dec.b prepRow
    lda.b prepRow
    cmp.b #$FF
    bne BrowseOrderRowsAt2F
    lda.w wPrepRows
    dec a
    sta.b prepRow
BrowseOrderRowsAt2F:
    bra BrowseOrderRowsAt40
BrowseOrderRowsAt31:
    cmp.b #$02
    bne BrowseOrderRowsAt43
    inc.b prepRow
    lda.b prepRow
    cmp.w wPrepRows
    bne BrowseOrderRowsAt40
    stz.b prepRow
BrowseOrderRowsAt40:
    jsr.w DescribeOrderChoice
BrowseOrderRowsAt43:
    jsr.w ReadMenuHorizontal
    lda.b menuResult
    cmp.b #$01
    bne BrowseOrderRowsAt62
    dec.w wPrepPage
    lda.w wPrepPage
    cmp.b #$FF
    bne BrowseOrderRowsAt60
    stz.w wPrepPage
    jsr.w ReorderPrepOrders
    cmp.b #$00
    beq BrowseOrderRowsAtB3
BrowseOrderRowsAt60:
    bra BrowseOrderRowsAt78
BrowseOrderRowsAt62:
    cmp.b #$02
    bne BrowseOrderRowsAt81
    inc.w wPrepPage
    lda.w wPrepPage
    cmp.w wPrepPages
    bne BrowseOrderRowsAt78
    lda.w wPrepPages
    dec a
    sta.w wPrepPage
BrowseOrderRowsAt78:
    jsr.w GatherPrepOrders
    jsr.w ClampPrepRow
    jsr.w DescribeOrderChoice
BrowseOrderRowsAt81:
    ldy.w #$5030
    sty.b menuResult
    lda.b prepRow
    jsr.w PositionMenuCursor
    ldy.w #$5098
    sty.b menuResult
    lda.b prepSlot
    jsr.w PositionSecondCursor
    lda.w wPrepBlink
    inc a
    and.b #$01
    sta.w wPrepBlink
    beq BrowseOrderRowsAtA5
    lda.b #$E0
    sta.w wMenuSecondCursorY
BrowseOrderRowsAtA5:
    jsr.w ReadMenuButtons
    lda.b menuResult
    bne BrowseOrderRowsAtAF
    brl BrowseOrderRowsLoop0E
BrowseOrderRowsAtAF:
    cmp.b #$02
    bne ReplacePrepOrder
BrowseOrderRowsAtB3:
    lda.b #$E0
    sta.w wMenuSecondCursorY
    jsr.w DescribeOrderSlot
    brl ChooseOrderSlotLoop17
BrowseOrderRowsEnd:
.ENDS

; Write one selection to FAF0 plus slot. Compact by
; moving each occupied entry after a hole one place
; to the left until the whole pass makes no change.
.BANK 5 SLOT 0
.ORG $B6DC
.SECTION "ReplacePrepOrder" FORCE
ReplacePrepOrder:
    lda.b prepSlot
    rep #$20
    and.w #$000F
    tay
    lda.w wPrepPage
    and.w #$000F
    asl a
    asl a
    asl a
    clc
    adc.b prepRow
    and.w #$00FF
    tax
    sep #$20
    lda.w wPrepList,x
    sta.w wPrepOrders,y
    lda.b #$06
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    jsr.w GatherPrepOrders
    jsr.w ClampPrepRow
    lda.b #$E0
    sta.w wMenuSecondCursorY
ReplacePrepOrderLoop35:
    jsr.w WaitMenuVBlank
    ldy.w #$4C00
    sty.b $1A
    jsr.w DrawActiveOrders
    stz.b $44
    stz.b $48
    ldx.w #$0000
ReplacePrepOrderLoop47:
    lda.w wPrepOrders,x
    cmp.b #$FF
    bne ReplacePrepOrderAt52
    inc.b $48
    bra ReplacePrepOrderAt63
ReplacePrepOrderAt52:
    lda.b $48
    beq ReplacePrepOrderAt63
    inc.b $44
    lda.w wPrepOrders,x
    sta.w $FAEF,x
    lda.b #$FF
    sta.w wPrepOrders,x
ReplacePrepOrderAt63:
    inx
    cpx.w #$0006
    bne ReplacePrepOrderLoop47
    lda.b $44
    bne ReplacePrepOrderLoop35
    jsr.w DescribeOrderSlot
    brl ChooseOrderSlotLoop17
ReplacePrepOrderEnd:
.ENDS

; Narrow the window by eight on each side and restore
; the saved team for a guest commander.
.BANK 5 SLOT 0
.ORG $B74F
.SECTION "EndBattlePrep" FORCE
EndBattlePrep:
    jsr.w WaitMenuVBlank
    lda.b #$33
    sta.b $A0
    lda.b #$03
    sta.b $A2
    stz.b $A3
    lda.b #$FF
    sta.b $A4
EndBattlePrepLoop11:
    jsr.w WaitMenuVBlank
    lda.b $A3
    clc
    adc.b #$08
    sta.b $A3
    lda.b $A4
    sec
    sbc.b #$08
    sta.b $A4
    dec.b menuVideoShadow
    bne EndBattlePrepLoop11
    jsr.w RestoreGuestOrders
    plp
    rts
EndBattlePrepEnd:
.ENDS

; Count slots one through five, plus the fixed entry.
.BANK 5 SLOT 0
.ORG $B77A
.SECTION "CountPrepOrders" FORCE
CountPrepOrders:
    phx
    phy
    sep #$20
    ldx.w #$0001
    ldy.w #$0001
CountPrepOrdersLoop0A:
    lda.w wPrepOrders,x
    cmp.b #$FF
    beq CountPrepOrdersAt12
    iny
CountPrepOrdersAt12:
    inx
    cpx.w #$0006
    bne CountPrepOrdersLoop0A
    tya
    ply
    plx
    rts
CountPrepOrdersEnd:
.ENDS

; Require at least two variable entries. Wrap from one,
; skipping the original slot during selection.
.BANK 5 SLOT 0
.ORG $B796
.SECTION "ReorderPrepOrders" FORCE
ReorderPrepOrders:
    sep #$20
    jsr.w CountPrepOrders
    sta.b $44
    lda.b prepSlot
    cmp.b $44
    bcs ReorderPrepOrdersAt13
    lda.b $44
    cmp.b #$03
    bcs ReorderPrepOrdersAt1D
ReorderPrepOrdersAt13:
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    lda.b #$01
    rts
ReorderPrepOrdersAt1D:
    lda.b prepSlot
    sta.b prepSwap
    inc a
    sta.b prepSlot
    lda.b prepSlot
    cmp.b $44
    bne ReorderPrepOrdersAt2E
    lda.b #$01
    sta.b prepSlot
ReorderPrepOrdersAt2E:
    jsr.w WaitMenuVBlank
    jsr.w DescribeOrderSlot
ReorderPrepOrdersLoop34:
    jsr.w WaitMenuVBlank
    stz.b menuResult
    jsr.w AnimatePrepLeader
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne ReorderPrepOrdersAt57
ReorderPrepOrdersLoop45:
    dec.b prepSlot
    lda.b prepSlot
    bne ReorderPrepOrdersAt51
    jsr.w CountPrepOrders
    dec a
    sta.b prepSlot
ReorderPrepOrdersAt51:
    cmp.b prepSwap
    beq ReorderPrepOrdersLoop45
    bra ReorderPrepOrdersAt6C
ReorderPrepOrdersAt57:
    cmp.b #$02
    bne ReorderPrepOrdersAt73
ReorderPrepOrdersLoop5B:
    inc.b prepSlot
    jsr.w CountPrepOrders
    sta.b $38
    lda.b prepSlot
    cmp.b $38
    bne ReorderPrepOrdersAt6C
    lda.b #$01
    sta.b prepSlot
ReorderPrepOrdersAt6C:
    cmp.b prepSwap
    beq ReorderPrepOrdersLoop5B
    jsr.w DescribeOrderSlot
ReorderPrepOrdersAt73:
    ldy.w #$5098
    sty.b menuResult
    lda.b prepSlot
    jsr.w PositionMenuCursor
    ldy.w #$5098
    sty.b menuResult
    lda.b prepSwap
    jsr.w PositionSecondCursor
    lda.w wPrepBlink
    inc a
    and.b #$01
    sta.w wPrepBlink
    beq ReorderPrepOrdersAt97
    lda.b #$E0
    sta.w wMenuSecondCursorY
ReorderPrepOrdersAt97:
    jsr.w ReadMenuHorizontal
    lda.b menuResult
    bne ReorderPrepOrdersAtA9
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq ReorderPrepOrdersLoop34
    cmp.b #$02
    bne SwapPrepOrders
ReorderPrepOrdersAtA9:
    lda.b prepSwap
    sta.b prepSlot
    lda.b #$E0
    sta.w wMenuSecondCursorY
    jsr.w WaitMenuVBlank
    jsr.w DescribeOrderSlot
    jsr.w WaitMenuVBlank
    lda.b #$01
    rts
ReorderPrepOrdersEnd:
.ENDS

; Exchange the two bytes and redraw. Result zero means
; that the exchange took place.
.BANK 5 SLOT 0
.ORG $B854
.SECTION "SwapPrepOrders" FORCE
SwapPrepOrders:
    lda.b prepSlot
    rep #$20
    and.w #$000F
    tay
    lda.b prepSwap
    and.w #$000F
    tax
    sep #$20
    lda.w wPrepOrders,x
    sta.b $38
    lda.w wPrepOrders,y
    sta.w wPrepOrders,x
    lda.b $38
    sta.w wPrepOrders,y
    lda.b #$06
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    ldy.w #$4C00
    sty.b $1A
    jsr.w DrawActiveOrders
    lda.b prepSwap
    sta.b prepSlot
    lda.b #$E0
    sta.w wMenuSecondCursorY
    jsr.w WaitMenuVBlank
    lda.b #$00
    rts
SwapPrepOrdersEnd:
.ENDS
