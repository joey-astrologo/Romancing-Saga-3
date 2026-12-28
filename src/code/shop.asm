.DEFINE BagStackSlots $20
.DEFINE BagStackLimit $63
.DEFINE BagEmptyID $FF

; Input ID at 06. Prefer an existing nonempty stack. Return A=1 for
; 99, A=2 for no space, A=0 for a successful increment or FF.
.BANK 5 SLOT 0
.ORG $6060
.SECTION "AddOneBagItem" FORCE
AddOneBagItem:
    php
    phx
    sep #$20
    lda.b menuResult
    cmp.b #BagEmptyID
    beq BagItemAdded
    ldx.w #$0000
    lda.b #BagStackSlots
    sta.b shopStep
AddFindLive:
    lda.w wBagItem,x
    cmp.b menuResult
    bne AddNextLive
    lda.w wBagCount,x
    bne AddStackFound
AddNextLive:
    inx
    inx
    dec.b shopStep
    bne AddFindLive
    ldx.w #$0000
    lda.b #BagStackSlots
    sta.b shopStep
AddFindEmpty:
    lda.w wBagCount,x
    beq AddStackFound
    inx
    inx
    dec.b shopStep
    bne AddFindEmpty
    lda.b #$02
    bra BagInsertDone
AddStackFound:
    lda.b menuResult
    sta.w wBagItem,x
    lda.w wBagCount,x
    cmp.b #BagStackLimit
    bcs BagStackAtCap
    inc.w wBagCount,x
BagItemAdded:
    lda.b #$00
    bra BagInsertDone
BagStackAtCap:
    lda.b #$01
BagInsertDone:
    plx
    plp
    rts
AddOneBagItemEnd:
.ENDS

; FF is a no-op. Otherwise the caller must ensure a live stack
; exists. There is no search bound. Mark the last copy FF/00.
.BANK 5 SLOT 0
.ORG $60B1
.SECTION "RemoveOneBagItem" FORCE
RemoveOneBagItem:
    php
    phx
    sep #$20
    lda.b menuResult
    cmp.b #BagEmptyID
    beq BagRemovalDone
    ldx.w #$0000
RemoveFindLive:
    lda.w wBagItem,x            ; X advances before the count check.
    inx
    inx
    cmp.b menuResult
    bne RemoveFindLive
    lda.w wBagPreviousCount,x
    beq RemoveFindLive
    dec.w wBagPreviousCount,x
    bne BagRemovalDone
    lda.b #BagEmptyID
    sta.w wBagPreviousID,x
BagRemovalDone:
    plx
    plp
    rts
RemoveOneBagItemEnd:
.ENDS

; Shared fade tail. Clear service ID and restore flags for the caller.
.BANK 5 SLOT 0
.ORG $9818
.SECTION "FadeMenuAndReturn" FORCE
FadeMenuAndReturn:
    jsr.w WaitMenuVBlank
    lda.b #$0F
    sec
    sbc.b menuVideoShadow
    asl a
    asl a
    asl a
    asl a
    ora.b #$03
    sta.b menuVideoShadow+$2
    dec.b menuVideoShadow
    bne FadeMenuAndReturn
    inc.b menuVideoShadow
    stz.b menuService
    plp
    rts
FadeMenuAndReturnEnd:
.ENDS

; Service 08. Prepare the three maps for the shop, sale and purchase.
.BANK 5 SLOT 0
.ORG $A643
.SECTION "RunShop" FORCE
RunShop:
    php
    sep #$20
    jsr.w HideMenuSprites
    lda.b #$27
    sta.b menuVideoShadow+$4
    lda.b #$50
    sta.b menuVideoShadow+$3
    lda.b #$00
    sta.b menuVideoShadow+$1D
    sta.b menuVideoShadow+$1E
    lda.b #$03
    sta.b menuResult
    stz.b menuResult+$4
    jsr.w LoadMenuGraphic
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
    jsr.w WaitMenuVBlank
    lda.b #$19
    jsr.w SelectMenuString
    rep #$20
    lda.w #$2FD0
    sta.w wMenuTransferB
    lda.w #$0200
    sta.w wMenuTransferB+$2
    stz.b menuResult+$4
    lda.w #$0008
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.b #$40
    jsr.w SelectMenuString
    rep #$20
    lda.w #$30D0
    sta.w wMenuTransferB
    lda.w #$0540
    sta.w wMenuTransferB+$2
    stz.b menuResult+$4
    lda.w #$0015
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
RunShopEnd:
.ENDS

; 10 item IDs per selector. For selectors 20 and above test the
; unlock bit for each recipe and compact the enabled results.
.BANK 5 SLOT 0
.ORG $A6C6
.SECTION "LoadShopOffers" FORCE
LoadShopOffers:
    lda.b menuArgument
    rep #$20
    and.w #$00FF
    asl a
    sta.b menuScratch
    asl a
    asl a
    clc
    adc.b menuScratch
    sta.b shopStockOffset
    stz.b $4A
    sep #$20
    stz.w wShopFiltered
    lda.b menuArgument
    cmp.b #$20
    bcc InitOfferArray
    sec
    sbc.b #$1F
    sta.w wShopFiltered
InitOfferArray:
    ldx.w #$0000
    lda.b #$FF
ClearOfferID:
    sta.w wShopOffers,x
    inx
    cpx.w #$000A
    bne ClearOfferID
    lda.b #$0A
    sta.b $68
    stz.b $69
    ldx.b shopStockOffset
    ldy.w #$0000
CopyOfferID:
    lda.l ShopStock,x
    sta.w wShopOffers,y
    iny
    lda.w wShopFiltered
    beq NextOfferID
    phx
    lda.l ShopStock,x
    jsr.w FindShopRecipe
    lda.b menuScratch
    lsr a
    lsr a
    lsr a
    rep #$20
    and.w #$000F
    tax
    sep #$20
    lda.b #$80
    sta.b shopStep
    lda.b menuScratch
    and.b #$07
    beq CheckRecipeBit
ShiftRecipeBit:
    lsr.b shopStep
    dec a
    bne ShiftRecipeBit
CheckRecipeBit:
    lda.w wShopUnlockBits,x
    plx
    and.b shopStep
    bne NextOfferID
    dey
    lda.b #$FF
    sta.w wShopOffers,y
NextOfferID:
    inx
    inc.b $69
    dec.b $68
    bne CopyOfferID
LoadShopOffersEnd:
.ENDS

; Queue names, list rows, labels and wallet for all three views.
.BANK 5 SLOT 0
.ORG $A749
.SECTION "DrawShopPanels" FORCE
DrawShopPanels:
    jsr.w QueueShopNames
    ldy.w #$5800
    sty.b menuResult+$4
    jsr.w DrawOfferRows
    ldy.w #$5000
    sty.b menuResult+$4
    jsr.w DrawOfferRows
    lda.b #$05
    sta.b menuResult
    lda.b #$02
    sta.b menuResult+$2
    ldy.w #$5000
    sty.b menuResult+$4
    lda.b #$04
    sta.b menuResult+$6
    ldy.w #$01FA
    sty.b menuResult+$8
    ldy.w #$0000
    sty.b menuResult+$A
    jsr.w QueueMenuText
    lda.b #$05
    sta.b menuResult
    lda.b #$02
    sta.b menuResult+$2
    ldy.w #$5400
    sty.b menuResult+$4
    lda.b #$04
    sta.b menuResult+$6
    ldy.w #$01FA
    sty.b menuResult+$8
    jsr.w QueueMenuText
    lda.b #$10
    sta.b menuResult
    lda.b #$01
    sta.b menuResult+$2
    lda.b #$03
    sta.b menuResult+$6
    ldy.w #$020E
    sty.b menuResult+$8
    jsr.w QueueMenuText
    ldy.w #$FFFF
    sty.b menuResult+$8
    ldy.w #$A60E
    sty.b menuWorkPtr
    lda.b #$C5
    sta.b menuWorkPtr+$2
    jsr.w QueueMenuText
    lda.b #$05
    sta.b menuResult
    lda.b #$02
    sta.b menuResult+$2
    ldy.w #$5800
    sty.b menuResult+$4
    lda.b #$04
    sta.b menuResult+$6
    ldy.w #$01FA
    sty.b menuResult+$8
    jsr.w QueueMenuText
    ldy.w #$FFFF
    sty.b menuResult+$8
    ldy.w #$A616
    sty.b menuWorkPtr
    lda.b #$C5
    sta.b menuWorkPtr+$2
    jsr.w QueueMenuText
    jsr.w PrepareShopOverlay
    jsr.w WaitMenuVBlank
    jsr.w DrawShopFunds
    stz.b menuVideoShadow+$1A
    lda.b #$13
    sta.b menuVideoShadow+$1D
    sta.b menuVideoShadow+$1E
    stz.w wShopSide
DrawShopPanelsEnd:
.ENDS

; Flip the buy or sell selector on either vertical step. B leaves.
.BANK 5 SLOT 0
.ORG $A7F6
.SECTION "ChooseShopSide" FORCE
ChooseShopSide:
    jsr.w WaitMenuVBlank
    ldy.w #$5000
    sty.b menuResult+$4
    ldy.w #$FFFF
    sty.b menuResult+$8
    ldy.w #$A62C
    sty.b menuWorkPtr
    lda.b #$C5
    sta.b menuWorkPtr+$2
    ldy.w #$0000
    sty.b menuResult+$A
    lda.w wShopSide
    beq DrawSelectedBuy
    jsr.w QueueMenuText
    bra DrawSellLabel
DrawSelectedBuy:
    jsr.w QueueMenuHighlight
DrawSellLabel:
    ldy.w #$FFFF
    sty.b menuResult+$8
    ldy.w #$A61E
    sty.b menuWorkPtr
    lda.w wShopSide
    bne DrawSelectedSell
    jsr.w QueueMenuText
    bra FadeShopIn
DrawSelectedSell:
    jsr.w QueueMenuHighlight
FadeShopIn:
    lda.b menuVideoShadow
    cmp.b #$0F
    beq PositionShopPointer
    inc.b menuVideoShadow
    bra ChooseShopSide
PositionShopPointer:
    ldy.w #$300A
    sty.b menuResult
    lda.w wShopSide
    jsr.w PositionMenuCursor
    jsr.w ReadMenuVertical
    lda.b menuResult
    beq ReadShopDecision
    lda.w wShopSide
    inc a
    and.b #$01
    sta.w wShopSide
ReadShopDecision:
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq ChooseShopSide
    cmp.b #$01
    beq DispatchShopSide
    brl CloseShop
DispatchShopSide:
    lda.w wShopSide
    beq EnterBuyList
    brl EnterSellList
ChooseShopSideEnd:
.ENDS

; The first FF means no stock. Show the empty message until B.
.BANK 5 SLOT 0
.ORG $A870
.SECTION "EnterBuyList" FORCE
EnterBuyList:
    jsr.w WaitMenuVBlank
    lda.b #$02
    sta.b menuResult
    stz.b menuResult+1
    lda.b #$03
    sta.b menuResult+$2
    lda.b #$06
    sta.b menuResult+$3
    jsr.w DrawLateMenuBar
    lda.w wShopOffers
    cmp.b #$FF
    bne BrowseShopOffers
NoShopStock:
    lda.b #$E0
    sta.w wMenuOam+$1
    jsr.w WaitMenuVBlank
    lda.b #$44
    jsr.w SelectMenuString
    rep #$20
    lda.w #$35E0
    sta.w wMenuTransferB
    lda.w #$0240
    sta.w wMenuTransferB+$2
    stz.b menuResult+$4
    lda.w #$0009
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    lda.b #$58
    sta.b menuVideoShadow+$3
    jsr.w WaitMenuVBlank
    lda.b #$15
    sta.b menuResult
    lda.b #$08
    sta.b menuResult+$2
    lda.b #$04
    sta.b menuResult+$6
    ldy.w #$02BC
    sty.b menuResult+$8
    ldy.w #$0000
    sty.b menuResult+$A
    lda.b menuVideoShadow+$3
    sta.b menuResult+$5
    stz.b menuResult+$4
    jsr.w QueueMenuText
    inc.b menuResult+$2
    inc.b menuResult+$2
    lda.b #$05
    sta.b menuResult+$6
    jsr.w QueueMenuText
EmptyShopFrame:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuVertical
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne EmptyShopFrame
    brl CloseBuyList
EnterBuyListEnd:
.ENDS

; Vertical movement wraps among visible rows. B returns to the selector.
.BANK 5 SLOT 0
.ORG $A8F5
.SECTION "BrowseShopOffers" FORCE
BrowseShopOffers:
    lda.b #$58
    sta.b menuVideoShadow+$3
    stz.b menuListRow
    jsr.w DescribeShopOffer
BuyListFrame:
    jsr.w WaitMenuVBlank
    ldy.w #$1878
    sty.b menuResult
    lda.b menuListRow
    jsr.w PositionMenuCursor
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne BuyTryDown
    dec.b menuListRow
    lda.b menuListRow
    cmp.b #$FF
    bne BuyMoveUp
    lda.w wShopRows
    dec a
    sta.b menuListRow
BuyMoveUp:
    jsr.w DescribeShopOffer
    bra BuyListDecision
BuyTryDown:
    lda.b menuResult
    cmp.b #$02
    bne BuyListDecision
    inc.b menuListRow
    lda.b menuListRow
    cmp.w wShopRows
    bne BuyMoveDown
    lda.b #$00
    sta.b menuListRow
BuyMoveDown:
    jsr.w DescribeShopOffer
BuyListDecision:
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq BuyListFrame
    cmp.b #$01
    beq CheckShopPurchase
CloseBuyList:
    jsr.w WaitMenuVBlank
    lda.b #$E0
    sta.w wShopCursorY
    lda.b #$FF
    jsr.w DescribeInventoryItem
    jsr.w HideLateMenuSprites
    lda.b #$50
    sta.b menuVideoShadow+$3
    brl ChooseShopSide
BrowseShopOffersEnd:
.ENDS

; Read the unit price. Reject low funds, absent material or zero
; capacity. A missing ingredient ID of FF means no requirement.
.BANK 5 SLOT 0
.ORG $A95F
.SECTION "CheckShopPurchase" FORCE
CheckShopPurchase:
    jsr.w WaitMenuVBlank
    lda.b menuListRow
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wShopOffers,x
    sta.b shopItem
    jsr.w ReadShopPrice
    ldy.b menuResult
    sty.b shopPrice
    ldy.w wMenuWallet
    cpy.b menuResult
    bcc RefusePurchase
    lda.b #$64
    sta.b shopMaterialLimit
    lda.b #$FF
    sta.b shopMaterial
    lda.w wShopFiltered
    beq TestPurchaseSpace
    lda.b shopItem
    jsr.w FindShopRecipe
    cmp.b #$FF
    beq TestPurchaseSpace
    sta.b shopMaterial
    jsr.w ReserveShopStack
    lda.b menuResult
    beq RefusePurchase
    inc a
    sta.b shopMaterialLimit
TestPurchaseSpace:
    lda.b shopItem
    jsr.w ReserveShopStack
    cmp.b #$00
    bne OpenPurchaseQuote
RefusePurchase:
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    brl BuyListFrame
CheckShopPurchaseEnd:
.ENDS

; Show the current bag and equipped counts. Set the affordability
; limit to one more than the quotient, capped at 100.
.BANK 5 SLOT 0
.ORG $A9B4
.SECTION "OpenPurchaseQuote" FORCE
OpenPurchaseQuote:
    inc a
    sta.b shopSpaceLimit
    ldy.w #$6802
    sty.b menuResult
    lda.b #$00
    jsr.w PositionMenuCursor
    lda.b #$FF
    jsr.w DrawShopItemDetails
    lda.b shopItem
    jsr.w DrawShopItemDetails
    ldy.w #$0000
    sty.b menuResult+$A
    lda.b menuVideoShadow+$3
    sta.b menuResult+$5
    stz.b menuResult+$4
    lda.b shopItem
    cmp.b #$E0
    bcs CalculateAffordable
    lda.b #$0B
    sta.b menuResult
    lda.b #$0B
    sta.b menuResult+$2
    lda.b #$01
    sta.b menuResult+$6
    ldy.w #$0236
    sty.b menuResult+$8
    jsr.w QueueMenuText
    inc.b menuResult
    lda.b #$03
    sta.b menuResult+$6
    ldy.w #$0256
    sty.b menuResult+$8
    jsr.w QueueMenuText
    lda.b #$09
    sta.b menuResult
    lda.b #$02
    sta.b menuResult+$6
    lda.b shopItem
    jsr.w CountEquippedItem
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
CalculateAffordable:
    jsr.w WaitMenuVBlank
    ldy.w wMenuWallet
    sty.b menuResult
    ldy.b shopPrice
    sty.b menuResult+$4
    jsr.w DivideMenuWord
    ldy.b menuResult
    cpy.w #$0064
    bcc SetBuyLimit
    lda.b #$63
    sta.b menuResult
SetBuyLimit:
    lda.b menuResult
    inc a
    sta.b shopCashLimit
    lda.b #$01
    sta.b shopQuantity
OpenPurchaseQuoteEnd:
.ENDS

; Vertical steps of one, shoulder steps of ten. Clamp against
; available space, money and optional material. B cancels the quote.
.BANK 5 SLOT 0
.ORG $AA35
.SECTION "SelectBuyQuantity" FORCE
SelectBuyQuantity:
    lda.b shopQuantity
    sta.b menuResult+$4
    ldy.b shopPrice
    sty.b menuResult
    jsr.w MultiplyMenuPrice
    lda.b shopQuantity
    sta.b menuResult+$4
    ldy.w #$0000
    sty.b menuResult+$A
    jsr.w DrawShopTotal
    lda.b #$0A
    sta.b shopStep
    jsr.w ReadMenuVertical
    lda.b menuResult
    sta.b shopDirection
    jsr.w ReadMenuShoulders
    lda.b menuResult
    bne BuyShoulderStep
    lda.b #$01
    sta.b shopStep
    lda.b shopDirection
    sta.b menuResult
    bra ApplyBuyStep
BuyShoulderStep:
    lda.b #$03
    sec
    sbc.b menuResult
    sta.b menuResult
ApplyBuyStep:
    lda.b menuResult
    cmp.b #$02
    bne TryIncreasePurchase
    lda.b shopQuantity
    sec
    sbc.b shopStep
    sta.b shopQuantity
    beq BuyMinimumOne
    bcs CheckBuyDecision
BuyMinimumOne:
    lda.b #$01
    sta.b shopQuantity
    bra CheckBuyDecision
TryIncreasePurchase:
    lda.b menuResult
    cmp.b #$01
    bne CheckBuyDecision
    lda.b shopQuantity
    clc
    adc.b shopStep
    sta.b shopQuantity
    cmp.b shopSpaceLimit
    bcc ClampBuyCash
    lda.b shopSpaceLimit
    dec a
    sta.b shopQuantity
ClampBuyCash:
    lda.b shopQuantity
    cmp.b shopCashLimit
    bcc ClampBuyMaterial
    lda.b shopCashLimit
    dec a
    sta.b shopQuantity
ClampBuyMaterial:
    lda.b shopQuantity
    cmp.b shopMaterialLimit
    bcc CheckBuyDecision
    lda.b shopMaterialLimit
    dec a
    sta.b shopQuantity
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
CheckBuyDecision:
    jsr.w ReadMenuButtons
    lda.b menuResult
    bne ResolveBuyQuote
    brl SelectBuyQuantity
SelectBuyQuantityEnd:
.ENDS

; Return to the offer description on cancellation or after purchase.
.BANK 5 SLOT 0
.ORG $AAC3
.SECTION "ResolveBuyQuote" FORCE
ResolveBuyQuote:
    cmp.b #$02
    bne CommitShopPurchase
ClosePurchaseQuote:
    lda.b #$FF
    jsr.w DrawShopItemDetails
    jsr.w WaitMenuVBlank
    jsr.w DescribeShopOffer
    brl BuyListFrame
ResolveBuyQuoteEnd:
.ENDS

; Add one, remove one optional material and debit the price per unit.
; The former space limit now counts updates for the feedback sound.
.BANK 5 SLOT 0
.ORG $AAD5
.SECTION "CommitShopPurchase" FORCE
CommitShopPurchase:
    stz.b shopPurchaseTick
BuyNextUnit:
    lda.b shopItem
    sta.b menuResult
    jsr.w AddOneBagItem
    lda.b shopMaterial
    sta.b menuResult
    jsr.w RemoveOneBagItem
    rep #$20
    lda.w wMenuWallet
    sec
    sbc.b shopPrice
    sta.w wMenuWallet
    sep #$20
    dec.b shopQuantity
    lda.b shopQuantity
    sta.b menuResult+$4
    ldy.b shopPrice
    sty.b menuResult
    jsr.w MultiplyMenuPrice
    lda.b shopQuantity
    sta.b menuResult+$4
    ldy.w #$0000
    sty.b menuResult+$A
    jsr.w DrawShopTotal
    jsr.w DrawShopFunds
    lda.b shopPurchaseTick
    inc.b shopPurchaseTick
    and.b #$03
    bne TestPurchaseRemainder
    lda.b #$04
    sta.b menuResult
    jsr.w RequestMenuSound
TestPurchaseRemainder:
    lda.b shopQuantity
    bne BuyNextUnit
    brl ClosePurchaseQuote
CommitShopPurchaseEnd:
.ENDS

; Compact the bag and select the first page. An empty bag waits for B.
.BANK 5 SLOT 0
.ORG $AB24
.SECTION "EnterSellList" FORCE
EnterSellList:
    jsr.w WaitMenuVBlank
    stz.b menuListRow
    stz.w wBagPage
    jsr.w CompactBagForMenu
RebuildSaleList:
    lda.b #$01
    sta.b menuResult
    lda.w wBagPage
    sta.b menuResult+$4
    lda.b #$FF
    sta.w wBagListMode
    jsr.w DrawSalePage
    jsr.w WaitMenuVBlank
    jsr.w HideMenuSprites
    jsr.w PrepareShopOverlay
    lda.b #$02
    sta.b menuResult
    stz.b menuResult+1
    lda.b #$03
    sta.b menuResult+$2
    lda.b #$06
    sta.b menuResult+$3
    jsr.w DrawLateMenuBar
    lda.b #$03
    sta.b menuResult
    lda.b #$0E
    sta.b menuResult+1
    lda.b #$10
    sta.b menuResult+$2
    lda.b #$01
    sta.b menuResult+$3
    jsr.w DrawLateMenuBar
    lda.w wBagPage
    sta.b menuResult
    jsr.w StageSaleNames
    jsr.w WaitMenuVBlank
    jsr.w DescribeSaleStack
    lda.b #$54
    sta.b menuVideoShadow+$3
    jsr.w WaitMenuVBlank
    lda.w wBagSize
    bne BrowseSaleStacks
EmptySaleFrame:
    lda.b #$E0
    sta.w wMenuOam+$1
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuVertical
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne EmptySaleFrame
    brl CloseSaleList
EnterSellListEnd:
.ENDS

; Wrap rows and clamp pages. A selects a displayed stack.
.BANK 5 SLOT 0
.ORG $AB9E
.SECTION "BrowseSaleStacks" FORCE
BrowseSaleStacks:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne SellTryDown
    dec.b menuListRow
    lda.b menuListRow
    cmp.b #$FF
    bne SellMoveUp
    lda.w wBagPageRows
    dec a
    sta.b menuListRow
SellMoveUp:
    jsr.w DescribeSaleStack
    bra CheckSellPage
SellTryDown:
    lda.b menuResult
    cmp.b #$02
    bne CheckSellPage
    inc.b menuListRow
    lda.b menuListRow
    cmp.w wBagPageRows
    bne SellMoveDown
    stz.b menuListRow
SellMoveDown:
    jsr.w DescribeSaleStack
CheckSellPage:
    jsr.w ReadMenuHorizontal
    lda.b menuResult
    cmp.b #$01
    bne SellTryRight
    dec.w wBagPage
    lda.w wBagPage
    cmp.b #$FF
    bne SellMovedLeft
    stz.w wBagPage
SellMovedLeft:
    bra SizeSalePage
SellTryRight:
    lda.b menuResult
    cmp.b #$02
    bne PositionSalePointer
    inc.w wBagPage
    lda.w wBagPage
    cmp.w wBagPages
    bne SizeSalePage
    lda.w wBagPages
    dec a
    sta.w wBagPage
SizeSalePage:
    jsr.w CountBagPageRows
    lda.b menuListRow
    cmp.w wBagPageRows
    bcc RedrawSalePage
    lda.w wBagPageRows
    dec a
    sta.b menuListRow
RedrawSalePage:
    lda.w wBagPage
    sta.b menuResult+$4
    lda.b #$01
    sta.b menuResult
    lda.b #$FF
    sta.w wBagListMode
    jsr.w DrawSalePage
    jsr.w WaitMenuVBlank
    lda.w wBagPage
    sta.b menuResult
    jsr.w StageSaleNames
    jsr.w WaitMenuVBlank
    jsr.w DescribeSaleStack
PositionSalePointer:
    ldy.w #$1878
    sty.b menuResult
    lda.b menuListRow
    jsr.w PositionMenuCursor
    jsr.w ReadMenuButtons
    lda.b menuResult
    bne ReadSaleButton
    brl BrowseSaleStacks
ReadSaleButton:
    cmp.b #$01
    beq QuoteSaleStack
    brl CloseSaleList
BrowseSaleStacksEnd:
.ENDS

; Remember count plus one. Reject zero list price before halving
; the unsigned price with truncation.
.BANK 5 SLOT 0
.ORG $AC4E
.SECTION "QuoteSaleStack" FORCE
QuoteSaleStack:
    lda.b menuListRow
    sta.b $3A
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
    sta.b shopItem
    lda.w $4F06,x
    inc a
    sta.b shopSellLimit
    lda.b shopItem
    jsr.w ReadShopPrice
    ldy.b menuResult
    bne SetHalfPrice
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    brl BrowseSaleStacks
SetHalfPrice:
    rep #$20
    tya
    lsr a
    sta.b shopPrice
    sep #$20
    ldy.w #$6802
    sty.b menuResult
    lda.b #$00
    jsr.w PositionMenuCursor
    lda.b shopItem
    jsr.w DrawShopItemDetails
    lda.b #$01
    sta.b shopQuantity
QuoteSaleStackEnd:
.ENDS

; Limit quantity to the available copies. B returns to the bag.
.BANK 5 SLOT 0
.ORG $ACA4
.SECTION "SelectSaleQuantity" FORCE
SelectSaleQuantity:
    lda.b shopQuantity
    sta.b menuResult+$4
    ldy.b shopPrice
    sty.b menuResult
    jsr.w MultiplyMenuPrice
    lda.b shopQuantity
    sta.b menuResult+$4
    ldy.w #$0000
    sty.b menuResult+$A
    jsr.w DrawShopTotal
    lda.b #$0A
    sta.b shopStep
    jsr.w ReadMenuVertical
    lda.b menuResult
    sta.b shopDirection
    jsr.w ReadMenuShoulders
    lda.b menuResult
    bne SellShoulderStep
    lda.b #$01
    sta.b shopStep
    lda.b shopDirection
    sta.b menuResult
    bra ApplySaleStep
SellShoulderStep:
    lda.b #$03
    sec
    sbc.b menuResult
    sta.b menuResult
ApplySaleStep:
    lda.b menuResult
    cmp.b #$02
    bne TryIncreaseSale
    lda.b shopQuantity
    sec
    sbc.b shopStep
    sta.b shopQuantity
    beq SellMinimumOne
    bcs TryIncreaseSale
SellMinimumOne:
    lda.b #$01
    sta.b shopQuantity
TryIncreaseSale:
    lda.b menuResult
    cmp.b #$01
    bne CheckSaleDecision
    lda.b shopQuantity
    clc
    adc.b shopStep
    sta.b shopQuantity
    cmp.b shopSellLimit
    bcc CheckSaleDecision
    lda.b shopSellLimit
    dec a
    sta.b shopQuantity
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
CheckSaleDecision:
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq SelectSaleQuantity
    cmp.b #$02
    bne CommitShopSale
    lda.b #$FF
    jsr.w DrawShopItemDetails
    jsr.w WaitMenuVBlank
    brl BrowseSaleStacks
SelectSaleQuantityEnd:
.ENDS

; Debit the stack per unit, keep up to 10000 on hand, add excess
; to the 32-bit reserve and saturate on carry out of its high word.
.BANK 5 SLOT 0
.ORG $AD26
.SECTION "CommitShopSale" FORCE
CommitShopSale:
    dec.b shopSellLimit
    stz.b shopSaleTick
SellNextUnit:
    lda.b shopItem
    sta.b menuResult
    jsr.w RemoveOneBagItem
    rep #$20
    lda.w wMenuWallet
    clc
    adc.b shopPrice
    cmp.w #$2711
    bcs CreditSaleReserve
    sta.w wMenuWallet
    bra DrawSaleBalance
CreditSaleReserve:
    sec                         ; Subtract the wallet ceiling, leaving only the excess.
    sbc.w #$2710
    sta.b menuScratch
    lda.w #$2710
    sta.w wMenuWallet
    lda.w wLocalReserve
    clc
    adc.b menuScratch
    sta.w wLocalReserve
    lda.w wLocalReserve+2
    adc.w #$0000
    sta.w wLocalReserve+2
    bcc DrawSaleBalance
    lda.w #$FFFF
    sta.w wLocalReserve
    sta.w wLocalReserve+2
CommitShopSaleEnd:
.ENDS

; Display remaining copies, remaining total and wallet for each unit.
.BANK 5 SLOT 0
.ORG $AD6C
.SECTION "DrawSaleBalance" FORCE
DrawSaleBalance:
    sep #$20
    dec.b shopSellLimit
    lda.b #$0D
    sta.b menuResult
    lda.b #$09
    sta.b menuResult+$2
    ldy.w #$5400
    sty.b menuResult+$4
    lda.b #$02
    sta.b menuResult+$6
    lda.b shopSellLimit
    sta.b menuResult+$8
    stz.b menuResult+$9
    ldy.w #$0000
    sty.b menuResult+$A
    jsr.w QueueMenuNumber
    dec.b shopQuantity
    lda.b shopQuantity
    sta.b menuResult+$4
    ldy.b shopPrice
    sty.b menuResult
    jsr.w MultiplyMenuPrice
    lda.b shopQuantity
    sta.b menuResult+$4
    jsr.w DrawShopTotal
    jsr.w DrawShopFunds
    lda.b shopSaleTick
    inc.b shopSaleTick
    and.b #$03
    bne TestSaleRemainder
    lda.b #$04
    sta.b menuResult
    jsr.w RequestMenuSound
TestSaleRemainder:
    lda.b shopQuantity
    beq RefreshAfterSale
    brl SellNextUnit
DrawSaleBalanceEnd:
.ENDS

; Compact, clamp page and row, and rebuild. On B restore buy/sell UI.
.BANK 5 SLOT 0
.ORG $ADBC
.SECTION "RefreshAfterSale" FORCE
RefreshAfterSale:
    lda.b #$FF
    jsr.w DrawShopItemDetails
    jsr.w WaitMenuVBlank
    jsr.w CompactBagForMenu
    lda.w wBagPage
    cmp.w wBagPages
    bne CheckSaleRow
    dec.w wBagPage
    lda.w wBagPage
    cmp.b #$FF
    bne CheckSaleRow
    stz.w wBagPage
CheckSaleRow:
    lda.b menuListRow
    cmp.w wBagPageRows
    bcc ReturnToSale
    dec.b menuListRow
ReturnToSale:
    brl RebuildSaleList
CloseSaleList:
    jsr.w HideLateMenuSprites
    jsr.w WaitMenuVBlank
    jsr.w HideMenuSprites
    jsr.w PrepareShopOverlay
    lda.b #$FF
    jsr.w DescribeInventoryItem
    lda.b #$50
    sta.b menuVideoShadow+$3
    jsr.w QueueShopNames
    jsr.w WaitMenuVBlank
    brl ChooseShopSide
CloseShop:
    brl FadeMenuAndReturn
RefreshAfterSaleEnd:
.ENDS

; Supply the shared layout parameters for the shop panel.
.BANK 5 SLOT 0
.ORG $AE09
.SECTION "PrepareShopOverlay" FORCE
PrepareShopOverlay:
    sep #$20
    lda.b #$03
    sta.b menuResult
    stz.b menuResult+1
    lda.b #$05
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$3
    jsr.w DrawEarlyMenuBar
    rts
PrepareShopOverlayEnd:
.ENDS

; Stop after ten entries or the first FF. Only the 5800 map gets
; price figures. Split the upload after the fifth entry.
.BANK 5 SLOT 0
.ORG $AE1D
.SECTION "DrawOfferRows" FORCE
DrawOfferRows:
    sep #$20
    lda.b #$0A
    sta.b $68
    stz.w wShopRows
    lda.b #$03
    sta.b $48
    ldy.w #$00BA
    sty.b menuResult+$8
    ldy.w #$0000
    sty.b menuResult+$A
    sty.b $4A
NextOfferRow:
    ldx.b $4A
    lda.w wShopOffers,x
    inx
    stx.b $4A
    sta.b $49
    cmp.b #$FF
    beq FinishOfferBatch
    inc.w wShopRows
    lda.b #$12
    sta.b menuResult
    lda.b $48
    sta.b menuResult+$2
    lda.b #$08
    sta.b menuResult+$6
    lda.w wShopFiltered,x
    jsr.w TestBagHighlight
    cmp.b #$00
    beq DrawOfferNormal
    jsr.w QueueMenuHighlight
    bra CheckPriceLayer
DrawOfferNormal:
    jsr.w QueueMenuText
CheckPriceLayer:
    lda.b menuResult+$5
    cmp.b #$58
    bne CheckOfferBatch
    ldy.b menuResult+$8
    phy
    lda.b #$1E
    sta.b menuResult
    lda.b #$01
    sta.b menuResult+$6
    ldx.w #$023A
    stx.b menuResult+$8
    jsr.w QueueMenuText
    lda.b $49
    jsr.w ReadShopPrice
    ldx.b menuResult
    stx.b menuResult+$8
    lda.b #$1A
    sta.b menuResult
    lda.b $48
    sta.b menuResult+$2
    lda.b #$04
    sta.b menuResult+$6
    jsr.w QueueMenuNumber
    ply
    sty.b menuResult+$8
CheckOfferBatch:
    lda.b $68
    cmp.b #$06
    bne AdvanceOfferRow
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b menuResult+$A
AdvanceOfferRow:
    inc.b $48
    inc.b $48
    dec.b $68
    bne NextOfferRow
FinishOfferBatch:
    jsr.w WaitMenuVBlank        ; Wait even when the first item is empty.
    rts
DrawOfferRowsEnd:
.ENDS

; Search up to 48 records by product ID. Return index at 38 and
; ingredient ID in A. A miss returns index 48 and the first encounter
; unlock candidate at FE:9E90. In filtered lists, 25 non-FF stock slots
; therefore share F4E2 bit 7 instead of individual recipe bits.
.BANK 5 SLOT 0
.ORG $AEB3
.SECTION "FindShopRecipe" FORCE
FindShopRecipe:
    phx
    sep #$20
    sta.b menuScratch
    stz.b $34
    ldx.w #$0000
CompareRecipe:
    lda.l $FE9DCE,x
    cmp.b menuScratch
    beq RecipeResult
    inx
    inx
    inx
    inx
    inc.b $34
    cpx.w #$00C0
    bne CompareRecipe
RecipeResult:
    lda.b $34
    sta.b menuScratch
    lda.l $FE9DD0,x
    plx
    rts
FindShopRecipeEnd:
.ENDS

; Find a live stack or reserve the first empty pair by writing its
; ID. Return current count at 06 and space in A. FF has no space.
.BANK 5 SLOT 0
.ORG $AEDA
.SECTION "ReserveShopStack" FORCE
ReserveShopStack:
    php
    phx
    sep #$20
    sta.b shopLookup
    cmp.b #$FF
    beq NoOfferSpace
    ldx.w #$0000
    lda.b #$20
    sta.b shopSearchLeft
FindOfferStack:
    lda.w wBagItem,x
    cmp.b shopLookup
    bne AdvanceOfferStack
    lda.w wBagCount,x
    bne SetOfferStack
AdvanceOfferStack:
    inx
    inx
    dec.b shopSearchLeft
    bne FindOfferStack
    ldx.w #$0000
    lda.b #$20
    sta.b shopSearchLeft
FindOfferSpace:
    lda.w wBagCount,x
    beq SetOfferStack
    inx
    inx
    dec.b shopSearchLeft
    bne FindOfferSpace
NoOfferSpace:
    lda.b #$00
    sta.b menuResult
    bra ReturnOfferSpace
SetOfferStack:
    lda.b shopLookup            ; The caller may still cancel after this store.
    sta.w wBagItem,x
    lda.w wBagCount,x
    sta.b menuResult
    lda.b #$63
    sec
    sbc.b menuResult
ReturnOfferSpace:
    plx
    plp
    rts
ReserveShopStackEnd:
.ENDS

; A is the ID. Count matches across eight equipment slots per member.
.BANK 5 SLOT 0
.ORG $AF27
.SECTION "CountEquippedItem" FORCE
CountEquippedItem:
    php
    phx
    sep #$20
    sta.b shopLookup
    stz.b $1B
    cmp.b #$FF
    beq ReturnEquipmentCount
    ldx.w #$0000
    stx.b $3E
    lda.w wPartyCount
    sta.b shopSearchLeft
CountMemberEquipment:
    ldx.b $3E
    lda.b #$08
    sta.b $3D
CompareEquipmentSlot:
    lda.w wEquipment,x
    cmp.b shopLookup
    bne NextEquipmentSlot
    inc.b $1B
NextEquipmentSlot:
    inx
    dec.b $3D
    bne CompareEquipmentSlot
    rep #$20
    lda.b $3E
    clc
    adc.w #$0080
    sta.b $3E
    sep #$20
    dec.b shopSearchLeft
    bne CountMemberEquipment
ReturnEquipmentCount:
    lda.b $1B
    plx
    plp
    rts
CountEquippedItemEnd:
.ENDS

; Draw the same wallet amount on maps 5000, 5400 and 5800.
.BANK 5 SLOT 0
.ORG $AF66
.SECTION "DrawShopFunds" FORCE
DrawShopFunds:
    php
    sep #$20
    lda.b #$50
    sta.b menuResult+$5
    stz.b menuResult+$4
    ldy.w #$0000
    sty.b menuResult+$A
DrawFundsLayer:
    lda.b #$08
    sta.b menuResult
    lda.b #$11
    sta.b menuResult+$2
    lda.b #$01
    sta.b menuResult+$6
    ldy.w #$023A
    sty.b menuResult+$8
    jsr.w QueueMenuText
    ldx.w wMenuWallet
    stx.b menuResult+$8
    lda.b #$03
    sta.b menuResult
    lda.b #$05
    sta.b menuResult+$6
    jsr.w QueueMenuNumber
    lda.b menuResult+$5
    clc
    adc.b #$04
    sta.b menuResult+$5
    cmp.b #$5C
    bne DrawFundsLayer
    jsr.w WaitMenuVBlank
    plp
    rts
DrawShopFundsEnd:
.ENDS

; A=FF clears the panel. Other IDs draw a name, icon and count.
; The count lookup can reserve a zero-count stack in the live bag.
.BANK 5 SLOT 0
.ORG $AFA8
.SECTION "DrawShopItemDetails" FORCE
DrawShopItemDetails:
    php
    sep #$20
    sta.b $48
    cmp.b #$FF
    bne RenderShopItem
    lda.b menuVideoShadow+$3
    sta.b menuResult+$5
    stz.b menuResult+$4
    lda.b #$04
    sta.b menuResult
    lda.b #$09
    sta.b menuResult+$2
    lda.b #$0B
    sta.b menuResult+$6
    ldy.w #$0000
    sty.b menuResult+$8
    ldy.w #$0000
    sty.b menuResult+$A
    jsr.w QueueMenuText
    lda.b #$01
    sta.b menuResult
    lda.b #$0B
    sta.b menuResult+$2
    lda.b #$0F
    sta.b menuResult+$6
    jsr.w QueueMenuText
    lda.b #$0D
    sta.b menuResult+$2
    lda.b #$0F
    sta.b menuResult+$6
    jsr.w QueueMenuText
    bra QueueShopItemIcon
RenderShopItem:
    lda.b menuVideoShadow+$3
    sta.b menuResult+$5
    stz.b menuResult+$4
    lda.b #$04
    sta.b menuResult
    lda.b #$09
    sta.b menuResult+$2
    lda.b #$08
    sta.b menuResult+$6
    ldy.w #$0320
    sty.b menuResult+$8
    ldy.w #$0000
    sty.b menuResult+$A
    lda.b $48
    jsr.w TestBagHighlight
    cmp.b #$00
    beq DrawShopNameNormal
    jsr.w QueueMenuHighlight
    bra PrepareShopIcon
DrawShopNameNormal:
    jsr.w QueueMenuText
PrepareShopIcon:
    lda.b $48
    sta.b menuResult
    rep #$20
    stz.b menuResult+$4
    lda.w #$3900
    sta.w wMenuTransferB
    lda.w #$0200
    sta.w wMenuTransferB+$2
    sep #$20
    jsr.w RenderMenuItemName
    lda.b $48
    jsr.w ReserveShopStack
    lda.b menuResult
    sta.b menuResult+$8
    stz.b menuResult+$9
    lda.b #$0D
    sta.b menuResult
    lda.b #$09
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    lda.b menuVideoShadow+$3
    sta.b menuResult+$5
    stz.b menuResult+$4
    jsr.w QueueMenuNumber
QueueShopItemIcon:
    lda.b $48
    sta.b menuResult
    lda.b #$02
    sta.b menuResult+1
    lda.b #$10
    sta.b menuResult+$2
    lda.b #$48
    sta.b menuResult+$3
    jsr.w DrawEquipmentIcon
    jsr.w WaitMenuVBlank
    plp
    rts
DrawShopItemDetailsEnd:
.ENDS

; Input product at 06 and quantity at 0A. Separate ten-thousands
; by subtracting 100000 and 10000, then draw the total and quantity.
.BANK 5 SLOT 0
.ORG $B06A
.SECTION "DrawShopTotal" FORCE
DrawShopTotal:
    php
    sep #$20
    lda.b menuResult+$4
    sta.b $4A
    stz.b $4B
    ldy.w #$0000
    sty.b $48
CheckHundredThousands:
    lda.b menuResult+$2
    beq CheckTenThousands
    cmp.b #$01
    bne SubtractHundredThousand
    ldy.b menuResult
    cpy.w #$86A0
    bcc CheckTenThousands
SubtractHundredThousand:
    lda.b $48
    clc
    adc.b #$0A
    sta.b $48
    rep #$20
    lda.b menuResult
    sec
    sbc.w #$86A0
    sta.b menuResult
    lda.b menuResult+$2
    sbc.w #$0001
    sta.b menuResult+$2
    sep #$20
    bra CheckHundredThousands
CheckTenThousands:
    lda.b menuResult+$2
    bne SubtractTenThousand
    ldy.b menuResult
    cpy.w #$2710
    bcc DrawShopOperators
SubtractTenThousand:
    inc.b $48
    rep #$20
    lda.b menuResult
    sec
    sbc.w #$2710
    sta.b menuResult
    lda.b menuResult+$2
    sbc.w #$0000
    sta.b menuResult+$2
    sep #$20
    bra CheckTenThousands
DrawShopOperators:
    ldy.b menuResult
    sty.b $4C
    lda.b menuVideoShadow+$3
    sta.b menuResult+$5
    stz.b menuResult+$4
    lda.b #$04
    sta.b menuResult
    lda.b #$0D
    sta.b menuResult+$2
    lda.b #$01
    sta.b menuResult+$6
    ldy.w #$0236
    sty.b menuResult+$8
    jsr.w QueueMenuText
    lda.b #$0B
    sta.b menuResult
    lda.b #$01
    sta.b menuResult+$6
    jsr.w QueueMenuText
    lda.b $48
    beq WriteShopDigits
    rep #$20
    lda.b $4C
    clc
    adc.w #$2710
    sta.b $4C
    sep #$20
WriteShopDigits:
    ldy.b $4C
    sty.b menuResult+$8
    lda.b #$06
    sta.b menuResult
    lda.b #$0D
    sta.b menuResult+$2
    lda.b #$05
    sta.b menuResult+$6
    jsr.w QueueMenuNumber
    ldx.b $48
    beq WriteShopQuantity
    stx.b menuResult+$8
    lda.b #$05
    sta.b menuResult
    lda.b #$0D
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    jsr.w QueueMenuNumber
WriteShopQuantity:
    ldx.b $4A
    stx.b menuResult+$8
    lda.b #$02
    sta.b menuResult
    lda.b #$0D
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    jsr.w QueueMenuNumber
    jsr.w WaitMenuVBlank
    plp
    rts
DrawShopTotalEnd:
.ENDS

; A is an unsigned ID. Fetch the full 16-bit price at twice the ID.
.BANK 5 SLOT 0
.ORG $B13E
.SECTION "ReadShopPrice" FORCE
ReadShopPrice:
    php
    phx
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l ShopPrices,x
    sta.b menuResult
    plx
    plp
    rts
ReadShopPriceEnd:
.ENDS

; Stage ten item names in batches of four, four and two.
.BANK 5 SLOT 0
.ORG $B150
.SECTION "QueueShopNames" FORCE
QueueShopNames:
    php
    rep #$20
    lda.w $068D
    and.w #$2000
    ora.w #$05D0
    sta.w wMenuTransferB
    lda.w #$0800
    sta.w wMenuTransferB+$2
    sep #$20
    ldx.w #$0000
    ldy.w #$0000
    sty.b menuResult+$4
    lda.b #$18
    sta.b $64
    lda.b #$08
    sta.b $65
    lda.b #$0A
    sta.b $62
StageShopIcon:
    lda.w wShopOffers,x
    inx
    sta.b menuResult
    pha
    jsr.w RenderMenuItemName
    rep #$20
    lda.w #$0200
    clc
    adc.b menuResult+$4
    sta.b menuResult+$4
    sep #$20
    pla
    sta.b menuResult
    lda.b $65
    sta.b menuResult+1
    lda.b #$80
    sta.b menuResult+$2
    lda.b $64
    sta.b menuResult+$3
    jsr.w DrawEquipmentIcon
    inc.b $65
    lda.b $64
    clc
    adc.b #$10
    sta.b $64
    lda.b $62
    cmp.b #$07
    beq SendFourShopIcons
    cmp.b #$03
    bne AdvanceShopIcon
SendFourShopIcons:
    ldy.w wMenuTransferB
    jsr.w WaitMenuVBlank
    rep #$20
    tya
    clc
    adc.w #$0400
    sta.w wMenuTransferB
    lda.w #$0800
    sta.w wMenuTransferB+$2
    stz.b menuResult+$4
    sep #$20
AdvanceShopIcon:
    dec.b $62
    bne StageShopIcon
    ldx.w #$0400
    stx.w wMenuTransferB+$2
    jsr.w WaitMenuVBlank
    plp
    rts
QueueShopNamesEnd:
.ENDS

; Include the ingredient panel for filtered shops, then item help.
.BANK 5 SLOT 0
.ORG $B1DF
.SECTION "DescribeShopOffer" FORCE
DescribeShopOffer:
    sep #$20
    lda.b menuListRow
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wShopFiltered
    beq ShowOfferDescription
    phx
    lda.w wShopOffers,x
    jsr.w FindShopRecipe
    pha
    jsr.w DrawShopItemDetails
    pla
    plx
    cmp.b #$FF
    beq ShowOfferDescription
    phx
    lda.b menuVideoShadow+$3
    sta.b menuResult+$5
    stz.b menuResult+$4
    lda.b #$04
    sta.b menuResult
    lda.b #$0B
    sta.b menuResult+$2
    lda.b #$03
    sta.b menuResult+$6
    ldy.w #$0262
    sty.b menuResult+$8
    ldy.w #$0000
    sty.b menuResult+$A
    jsr.w QueueMenuText
    jsr.w WaitMenuVBlank
    plx
ShowOfferDescription:
    lda.w wShopOffers,x
    jsr.w DescribeInventoryItem
    rts
DescribeShopOfferEnd:
.ENDS

; Use the selected bag snapshot row or FF for the empty list.
.BANK 5 SLOT 0
.ORG $B22C
.SECTION "DescribeSaleStack" FORCE
DescribeSaleStack:
    sep #$20
    lda.b menuListRow
    sta.b $3A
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
    sta.b shopHelpID
    lda.w wBagSize
    bne ShowSaleDescription
    lda.b #$FF
    sta.b shopHelpID
ShowSaleDescription:
    lda.b shopHelpID
    ldx.w #$0000
    stz.b menuResult+$A
    jsr.w DescribeGearItem
    rts
DescribeSaleStackEnd:
.ENDS
