; Service argument controls the last row. A previous E0 at D6
; returns to command five. Reset cursor and clamp the wallet, bag
; and store before enabling menu interrupts.
.BANK 5 SLOT 0
.ORG $36FE
.SECTION "InitializeMenuSelection" FORCE
InitializeMenuSelection:
    lda.b menuArgument
    sta.w wMenuHideLast
    lda.b menuCommand
    cmp.b #$E0
    bne StartFirstMenuRow
    lda.b #$05
    bra StoreInitialMenuRow
StartFirstMenuRow:
    lda.b #$00
StoreInitialMenuRow:
    sta.b menuCommand
    stz.b menuMember
    jsr.w ConfigureMenuRepeat
    ldy.w wMenuWallet
    cpy.w #$2710
    bcc InitializeMenuFlags
    ldy.w #$2710
    sty.w wMenuWallet
InitializeMenuFlags:
    lda.b #$3F
    sta.w $F51F
    lda.b #$FF
    sta.w $F520
    sta.w $F521
    sta.w $F521
    sta.w $F522
    sta.w $F523
    lda.b #$F0
    sta.w $F524
    lda.b #$01
    sta.w wMenuLayer
    jsr.w ResetMemberSprites
    jsr.w RefreshPartyTraits
    jsr.w ConsolidateBag
    jsr.w ClampStorageCounts
InitializeMenuSelectionEnd:
.ENDS

; Option 1 selects a 9 tick delay and 6 tick reload. Other values
; use 12 and 8. The R shoulder has an independent fixed threshold.
.BANK 5 SLOT 0
.ORG $389C
.SECTION "ConfigureMenuRepeat" FORCE
ConfigureMenuRepeat:
    sep #$20
    lda.b #$0C
    sta.w wMenuRepeatDelay
    lda.b #$08
    sta.w wMenuRepeatReload
    lda.w wMenuRepeatOption
    cmp.b #$01
    bne MenuRepeatReady
    lda.b #$09
    sta.w wMenuRepeatDelay
    lda.b #$06
    sta.w wMenuRepeatReload
MenuRepeatReady:
    rts
ConfigureMenuRepeatEnd:
.ENDS

; Merge duplicate IDs into the first live stack, cap counts at 99,
; compact live pairs and fill the tail with FF/00. The addition is
; eight-bit and assumes valid source counts.
.BANK 5 SLOT 0
.ORG $60D9
.SECTION "ConsolidateBag" FORCE
ConsolidateBag:
    sep #$20
    ldx.w #$0000
    lda.b #$20
    sta.b menuRowsLeft
SelectMergeStack:
    lda.w wBagItem,x
    cmp.b #$FF
    beq NextMergeStack
    lda.w wBagCount,x
    beq NextMergeStack
    lda.w wBagItem,x
    sta.b $3C
    ldy.w #$0000
    lda.b #$20
    sta.b $41
SearchMergePair:
    lda.b $41
    cmp.b menuRowsLeft
    beq NextMergePair
    lda.w wBagItem,y
    cmp.b $3C
    bne NextMergePair
    lda.b #$FF
    sta.w wBagItem,y
    lda.w wBagCount,y
    clc
    adc.w wBagCount,x
    cmp.b #$64
    bcc StoreMergedCount
    lda.b #$63
StoreMergedCount:
    sta.w wBagCount,x
    lda.b #$00
    sta.w wBagCount,y
NextMergePair:
    iny
    iny
    dec.b $41
    bne SearchMergePair
NextMergeStack:
    inx
    inx
    dec.b menuRowsLeft
    bne SelectMergeStack
    lda.b #$20
    sta.b menuRowsLeft
    sta.b $41
    ldx.w #$0000
    ldy.w #$0000
CopyNormalizedPair:
    lda.w wBagItem,x
    cmp.b #$FF
    beq NextNormalizedPair
    lda.w wBagCount,x
    beq NextNormalizedPair
    cmp.b #$64
    bcc SaveClampedCount
    lda.b #$63
SaveClampedCount:
    sta.w wBagCount,y
    lda.w wBagItem,x
    sta.w wBagItem,y
    iny
    iny
    dec.b menuRowsLeft
NextNormalizedPair:
    inx
    inx
    dec.b $41
    bne CopyNormalizedPair
    lda.b menuRowsLeft
    beq BagNormalized
ClearNormalizedTail:
    lda.b #$00
    sta.w wBagCount,y
    lda.b #$FF
    sta.w wBagItem,y
    iny
    iny
    dec.b menuRowsLeft
    bne ClearNormalizedTail
BagNormalized:
    rts
ConsolidateBagEnd:
.ENDS

; Map 5400, column 18. Draw the half-price line instead of a count.
.BANK 5 SLOT 0
.ORG $6173
.SECTION "DrawSalePage" FORCE
DrawSalePage:
    php
    sep #$20
    ldx.w #$5400
    stx.b menuBagMap
    lda.b #$12
    sta.w wBagColumn
    bra DrawBagPageHeader
DrawSalePageEnd:
.ENDS

; Map 5800, column 20. Include a count on every live row.
.BANK 5 SLOT 0
.ORG $6182
.SECTION "DrawInventoryPage" FORCE
DrawInventoryPage:
    php
    sep #$20
    ldx.w #$5800
    stx.b menuBagMap
    lda.b #$14
    sta.w wBagColumn
    bra DrawBagPageHeader
DrawInventoryPageEnd:
.ENDS

; Map 5400, column 20. Use the normal count presentation.
.BANK 5 SLOT 0
.ORG $6191
.SECTION "DrawSecondaryBagPage" FORCE
DrawSecondaryBagPage:
    php
    sep #$20
    ldx.w #$5400
    stx.b menuBagMap
    lda.b #$14
    sta.w wBagColumn
DrawSecondaryBagPageEnd:
.ENDS

; Inputs 06 active, 0A zero-based page. Blank the counter on a
; single page. Otherwise insert both page digits into the queue.
.BANK 5 SLOT 0
.ORG $619E
.SECTION "DrawBagPageHeader" FORCE
DrawBagPageHeader:
    lda.b menuResult
    sta.b menuBagActive
    lda.b menuResult+$4
    sta.b menuBagIndex
    lda.b menuResult
    beq BlankBagPageCounter
    lda.w wBagSize
    beq BlankBagPageCounter
    dec a
    lsr a
    lsr a
    lsr a
    bne DrawBagPageCounter
BlankBagPageCounter:
    lda.b #$17
    sta.b menuResult
    lda.b #$01
    sta.b menuResult+$2
    ldx.b menuBagMap
    stx.b menuResult+$4
    lda.b #$07
    sta.b menuResult+$6
    ldx.w #$0000
    stx.b menuResult+$8
    ldx.w #$0000
    stx.b menuTileCursor
    jsr.w QueueMenuText
    bra DrawBagPageMarkers
DrawBagPageCounter:
    lda.b #$17
    sta.b menuResult
    lda.b #$01
    sta.b menuResult+$2
    ldx.b menuBagMap
    stx.b menuResult+$4
    lda.b #$06
    sta.b menuResult+$6
    ldx.w #$0032
    stx.b menuResult+$8
    ldx.w #$0000
    stx.b menuTileCursor
    jsr.w QueueMenuText
    ldx.w #$202E
    stx.w $3FF1
    ldx.w #$2030
    stx.w $3FF3
    lda.b menuBagIndex
    asl a
    asl a
    clc
    adc.b #$06
    sta.w $3FED
    inc a
    inc a
    sta.w $3FEF
    lda.b #$20
    sta.w $3FEE
    sta.w $3FF0
    lda.w wBagSize
    dec a
    lsr a
    lsr a
    lsr a
    asl a
    asl a
    clc
    adc.b #$06
    sta.w $3FF5
    inc a
    inc a
    sta.w $3FF7
    lda.b #$20
    sta.w $3FF6
    sta.w $3FF8
DrawBagPageHeaderEnd:
.ENDS

; Optional ninth destination and full-bag marker. The latter
; requires all 32 live ID/count pairs and an active list.
.BANK 5 SLOT 0
.ORG $6230
.SECTION "DrawBagPageMarkers" FORCE
DrawBagPageMarkers:
    lda.b #$08
    sta.w wBagDrawRows
    ldx.w #$0000
    stx.b menuResult+$8
    lda.b menuBagActive
    beq QueueStorageLabel
    lda.w wBagSize
    beq QueueStorageLabel
    lda.w wBagListMode
    cmp.b #$FF
    beq QueueStorageLabel
    ldx.w #$03A4
    stx.b menuResult+$8
    lda.b #$09
    sta.w wBagDrawRows
QueueStorageLabel:
    lda.w wBagColumn
    sta.b menuResult
    lda.b #$13
    sta.b menuResult+$2
    lda.b #$03
    sta.b menuResult+$6
    jsr.w QueueMenuHighlight
    ldx.w #$0000
    lda.b #$20
    sta.b $3C
CheckFullBagPair:
    lda.w wBagItem,x
    cmp.b #$FF
    beq HideBagFullMarker
    lda.w wBagCount,x
    beq HideBagFullMarker
    inx
    inx
    dec.b $3C
    bne CheckFullBagPair
    lda.b menuBagActive
    beq HideBagFullMarker
    lda.b #$1D
    sta.b menuResult
    lda.b #$01
    sta.b menuResult+$2
    ldx.b menuBagMap
    stx.b menuResult+$4
    lda.b #$01
    sta.b menuResult+$6
    ldx.w #$03FC
    stx.b menuResult+$8
    jsr.w QueueMenuAlternate
    lda.b #$47
    jsr.w SelectMenuString
    rep #$20
    lda.w $068D
    and.w #$2000
    ora.w #$1FE0
    sta.w wMenuTransferB
    lda.w #$0040
    sta.w wMenuTransferB+$2
    stz.b menuResult+$4
    sep #$20
    lda.b #$01
    sta.b menuResult
    jsr.w RenderMenuString
    bra FinishBagHeader
HideBagFullMarker:
    lda.b #$1D
    sta.b menuResult
    lda.b #$01
    sta.b menuResult+$2
    ldx.b menuBagMap
    stx.b menuResult+$4
    lda.b #$01
    sta.b menuResult+$6
    ldx.w #$0000
    stx.b menuResult+$8
    jsr.w QueueMenuText
FinishBagHeader:
    jsr.w WaitMenuVBlank
    ldx.w #$0000
    stx.b menuTileCursor
    lda.b menuBagActive
    bne DrawLiveBagRows
DrawBagPageMarkersEnd:
.ENDS

; Clear eight rows, waiting after the fourth.
.BANK 5 SLOT 0
.ORG $62E3
.SECTION "ClearBagPageRows" FORCE
ClearBagPageRows:
    lda.b #$08
    sta.b menuBagRows
    lda.b #$03
    sta.b menuBagLine
    ldx.b menuBagMap
    stx.b menuResult+$4
    ldx.w #$0000
    stx.b menuResult+$8
ClearBagRow:
    lda.w wBagColumn
    sta.b menuResult
    lda.b menuBagLine
    sta.b menuResult+$2
    lda.b #$0D
    sta.b menuResult+$6
    jsr.w QueueMenuText
    inc.b menuBagLine
    inc.b menuBagLine
    lda.b menuBagRows
    cmp.b #$05
    bne CountClearedRow
    jsr.w WaitMenuVBlank
    ldx.w #$0000
    stx.b menuTileCursor
CountClearedRow:
    dec.b menuBagRows
    bne ClearBagRow
    brl BagRowsComplete
ClearBagPageRowsEnd:
.ENDS

; Compute the first pair as page * 16. Highlight enabled field
; items and show counts or sale prices. Flush after four rows.
.BANK 5 SLOT 0
.ORG $631D
.SECTION "DrawLiveBagRows" FORCE
DrawLiveBagRows:
    lda.b menuBagIndex
    asl a
    asl a
    asl a
    sta.b menuBagIndex
    lda.w wBagSize
    sec
    sbc.b menuBagIndex
    cmp.b #$09
    bcc SetBagDrawCount
    lda.b #$08
SetBagDrawCount:
    sta.b menuBagRows
    lda.b #$03
    sta.b menuBagLine
    lda.b #$08
    sta.b menuBagSpace
    ldx.b menuBagMap
    stx.b menuResult+$4
    ldx.w #$01BE
    lda.w wBagColumn
    cmp.b #$12
    bne SetBagNameTile
    ldx.w #$00BA
SetBagNameTile:
    stx.b menuResult+$8
    lda.b menuBagRows
    bne LocateBagDrawPair
    brl DrawUnusedBagRows
LocateBagDrawPair:
    lda.b menuBagIndex
    asl a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
DrawNextBagRow:
    lda.w wBagColumn
    sta.b menuResult
    lda.b menuBagLine
    sta.b menuResult+$2
    lda.b #$08
    sta.b menuResult+$6
    lda.w wBagView,x
    jsr.w TestBagHighlight
    cmp.b #$00
    beq DrawNormalBagItem
    jsr.w QueueMenuHighlight
    bra DrawBagNumber
DrawNormalBagItem:
    jsr.w QueueMenuText
DrawBagNumber:
    ldy.b menuResult+$8
    phy
    lda.w wBagColumn
    clc
    adc.b #$09
    sta.b menuResult
    lda.b menuBagLine
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    lda.w wBagViewCount,x
    sta.b menuResult+$8
    stz.b menuResult+$9
    lda.w wBagColumn
    cmp.b #$12
    bne DrawOwnedCount
    lda.b #$04
    sta.b menuResult+$6
    lda.w wBagView,x
    jsr.w ReadShopPrice
    rep #$20
    lda.b menuResult
    lsr a
    sta.b menuResult+$8
    sep #$20
    lda.w wBagColumn
    clc
    adc.b #$08
    sta.b menuResult
    jsr.w QueueMenuNumber
    lda.w wBagColumn
    clc
    adc.b #$0C
    sta.b menuResult
    lda.b menuBagLine
    sta.b menuResult+$2
    lda.b #$01
    sta.b menuResult+$6
    phx
    ldx.w #$023A
    stx.b menuResult+$8
    plx
    jsr.w QueueMenuText
    bra AdvanceBagLine
DrawOwnedCount:
    jsr.w QueueMenuNumber
AdvanceBagLine:
    ply
    sty.b menuResult+$8
    inx
    inx
    inc.b menuBagLine
    inc.b menuBagLine
    lda.b menuBagSpace
    cmp.b #$05
    bne CountLiveBagLine
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b menuTileCursor
CountLiveBagLine:
    dec.b menuBagSpace
    dec.b menuBagRows
    beq CheckUnusedLines
    brl DrawNextBagRow
CheckUnusedLines:
    lda.b menuBagSpace
    beq BagRowsComplete
DrawLiveBagRowsEnd:
.ENDS

; Clear the numeric region on all trailing rows.
.BANK 5 SLOT 0
.ORG $6400
.SECTION "DrawUnusedBagRows" FORCE
DrawUnusedBagRows:
    lda.w wBagColumn
    sta.b menuResult
    lda.b menuBagLine
    sta.b menuResult+$2
    lda.b #$08
    sta.b menuResult+$6
    jsr.w QueueMenuText
    ldy.b menuResult+$8
    phy
    lda.w wBagColumn
    clc
    adc.b #$08
    sta.b menuResult
    lda.b menuBagLine
    sta.b menuResult+$2
    lda.b #$05
    sta.b menuResult+$6
    stz.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuText
    ply
    sty.b menuResult+$8
    inc.b menuBagLine
    inc.b menuBagLine
    lda.b menuBagSpace
    cmp.b #$05
    bne CountUnusedLine
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b menuTileCursor
CountUnusedLine:
    dec.b menuBagSpace
    bne DrawUnusedBagRows
BagRowsComplete:
    plp
    rts
DrawUnusedBagRowsEnd:
.ENDS

; Return the field-use enable bit in A without changing X.
.BANK 5 SLOT 0
.ORG $6445
.SECTION "TestBagHighlight" FORCE
TestBagHighlight:
    sep #$20
    cmp.b #$E0
    bcs CheckItemUseFlag
    lda.b #$00
    rts
CheckItemUseFlag:
    phx
    sec
    sbc.b #$E0
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.l FieldItemEffects,x
    and.b #$80
    plx
    rts
TestBagHighlightEnd:
.ENDS

; Hide eight consecutive sprites at OAM offset 148.
.BANK 5 SLOT 0
.ORG $6463
.SECTION "HideBagSprites" FORCE
HideBagSprites:
    php
    phx
    sep #$20
    lda.b #$E0
    ldx.w #$0000
HideNextBagSprite:
    sta.w $2149,x
    inx
    inx
    inx
    inx
    cpx.w #$0020
    bne HideNextBagSprite
    plx
    plp
    rts
HideBagSpritesEnd:
.ENDS

; Select the sale transfer address and sprite column.
.BANK 5 SLOT 0
.ORG $647B
.SECTION "StageSaleNames" FORCE
StageSaleNames:
    php
    rep #$20
    lda.w $068D
    and.w #$2000
    ora.w #$05D0
    sta.w wMenuTransferB
    lda.w #$0800
    sta.w wMenuTransferB+$2
    sep #$20
    lda.b #$80
    sta.w wBagColumn
    bra StageBagNamePage
StageSaleNamesEnd:
.ENDS

; Select the ordinary bag address and sprite column.
.BANK 5 SLOT 0
.ORG $6499
.SECTION "StageBagNames" FORCE
StageBagNames:
    php
    rep #$20
    lda.w $068D
    and.w #$2000
    ora.w #$0DF0
    sta.w wMenuTransferB
    lda.w #$0800
    sta.w wMenuTransferB+$2
    sep #$20
    lda.b #$90
    sta.w wBagColumn
StageBagNamesEnd:
.ENDS

; Input page in 06. Draw eight names in two transfers of four.
; FF selects the fallback name for vacant rows.
.BANK 5 SLOT 0
.ORG $64B5
.SECTION "StageBagNamePage" FORCE
StageBagNamePage:
    lda.b menuResult
    asl a
    asl a
    asl a
    sta.b menuResult
    lda.w wBagSize
    sec
    sbc.b menuResult
    cmp.b #$09
    bcc CountNamesToStage
    lda.b #$08
CountNamesToStage:
    sta.b menuBagNamesLeft
    lda.b #$18
    sta.b menuBagSpriteY
    lda.b #$08
    sta.b menuBagSprite
    lda.b #$08
    sta.b menuBagNameCells
    ldx.w #$0000
    stx.b menuResult+$4
    lda.b menuResult
    asl a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
StageBagName:
    lda.w wBagView,x
    inx
    inx
    pha
    sta.b menuResult
    lda.b menuBagNamesLeft
    beq StageUnusedName
    dec.b menuBagNamesLeft
    bra RenderBagName
StageUnusedName:
    pla
    lda.b #$FF
    pha
    sta.b menuResult
RenderBagName:
    jsr.w RenderMenuItemName
    rep #$20
    lda.w #$0200
    clc
    adc.b menuResult+$4
    sta.b menuResult+$4
    sep #$20
    pla
    sta.b menuResult
    lda.b menuBagSprite
    sta.b menuResult+1
    lda.w wBagColumn
    sta.b menuResult+$2
    lda.b menuBagSpriteY
    sta.b menuResult+$3
    jsr.w DrawEquipmentIcon
    inc.b menuBagSprite
    lda.b menuBagSpriteY
    clc
    adc.b #$10
    sta.b menuBagSpriteY
    lda.b menuBagNameCells
    cmp.b #$05
    bne NextBagName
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
NextBagName:
    dec.b menuBagNameCells
    bne StageBagName
    plp
    rts
StageBagNamePageEnd:
.ENDS
