; Compute candidate index and fall back to FF outside the list.
; Only armor requires a provisional defense calculation.
.BANK 5 SLOT 0
.ORG $67FE
.SECTION "PreviewEquipment" FORCE
PreviewEquipment:
    sep #$20
    lda.w wGearRow
    cmp.b #$08
    beq PreviewNoEquipment
    lda.w wGearPage
    asl a
    asl a
    asl a
    asl a
    sta.b menuScratch
    lda.w wGearRow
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
    beq PreviewNoEquipment
    dec a
    asl a
    cmp.b menuScratch
    bcs LoadPreviewID
PreviewNoEquipment:
    lda.b #$FF
    sta.b $3C
LoadPreviewID:
    lda.b $3C
    sta.b gearPreview
    ldx.w #$0000
    stx.b menuTileCursor
    jsr.w DescribeGearItem
    jsr.w WaitMenuVBlank
    lda.b gearSlot
    cmp.b #$04
    bcs CheckPreviewArmor
    brl EndArmorPreview
PreviewEquipmentEnd:
.ENDS

; Save both baseline defenses. If unchanged, use normal totals.
.BANK 5 SLOT 0
.ORG $684D
.SECTION "CheckPreviewArmor" FORCE
CheckPreviewArmor:
    ldx.w wPanelDefense
    stx.b gearBaseline
    lda.b gearSlot
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    phx
    sep #$20
    lda.w wEquipment,x
    cmp.b gearPreview
    bne PreviewArmorStats
    ldx.w #$0000
    stx.b menuTileCursor
    jsr.w UpdateGearSummary
    plx
    brl EndArmorPreview
CheckPreviewArmorEnd:
.ENDS

; Temporarily replace the armor ID in active WRAM. Recompute
; summary, then derive absolute differences and sign palettes.
.BANK 5 SLOT 0
.ORG $6873
.SECTION "PreviewArmorStats" FORCE
PreviewArmorStats:
    sta.b gearRestore
    lda.b gearPreview
    sta.w wEquipment,x
    ldx.w #$0001
    stx.b menuTileCursor
    jsr.w UpdateGearSummary
    stz.b $40
    stz.b $42
    lda.b #$01
    sta.b $44
    sta.b $45
    lda.w wPanelDefense
    sec
    sbc.b gearBaseline
    sta.b $41
    bcs CompareSecondDefense
    eor.b #$FF
    inc a
    sta.b $41
    lda.b #$04
    sta.b $40
    inc.b $44
CompareSecondDefense:
    lda.w $3D43
    sec
    sbc.b gearBaselineHigh
    sta.b $43
    bcs ShowArmorDeltas
    eor.b #$FF
    inc a
    sta.b $43
    lda.b #$04
    sta.b $42
    inc.b $45
PreviewArmorStatsEnd:
.ENDS

; Write the two magnitudes and sign tiles. Restore baseline
; defenses and equipment. The adjusted stat can outlive preview.
.BANK 5 SLOT 0
.ORG $68B6
.SECTION "ShowArmorDeltas" FORCE
ShowArmorDeltas:
    ldx.w #$0000
    stx.b menuTileCursor
    lda.b #$0C
    sta.b menuResult
    lda.b #$16
    sta.b menuResult+$2
    lda.b #$01
    sta.b menuResult+$6
    stz.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuText
    lda.b #$18
    sta.b menuResult+$2
    lda.b #$01
    sta.b menuResult+$6
    jsr.w QueueMenuText
    lda.b #$0B
    sta.b menuResult
    lda.b #$16
    sta.b menuResult+$2
    ldx.w #$5400
    stx.b menuResult+$4
    lda.b #$02
    sta.b menuResult+$6
    lda.b $41
    sta.b menuResult+$8
    cmp.b #$0A
    bcs FirstDeltaDigits
    dec.b menuResult
FirstDeltaDigits:
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    lda.b $44
    sta.b menuResult
    lda.b #$02
    jsr.w SetRecentDigitPalette
    lda.b #$0B
    sta.b menuResult
    lda.b #$18
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    lda.b $43
    sta.b menuResult+$8
    cmp.b #$0A
    bcs SecondDeltaDigits
    dec.b menuResult
SecondDeltaDigits:
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    lda.b $45
    sta.b menuResult
    lda.b #$02
    jsr.w SetRecentDigitPalette
    lda.b #$0A
    sta.b menuResult
    lda.b #$16
    sta.b menuResult+$2
    lda.b #$01
    sta.b menuResult+$6
    lda.b #$84
    clc
    adc.b $40
    sta.b menuResult+$8
    lda.b #$03
    sta.b menuResult+$9
    jsr.w QueueMenuText
    lda.b $44
    sta.b menuResult
    lda.b #$01
    jsr.w SetRecentDigitPalette
    lda.b #$0A
    sta.b menuResult
    lda.b #$18
    sta.b menuResult+$2
    lda.b #$01
    sta.b menuResult+$6
    lda.b #$84
    clc
    adc.b $42
    sta.b menuResult+$8
    lda.b #$03
    sta.b menuResult+$9
    jsr.w QueueMenuText
    lda.b $45
    sta.b menuResult
    lda.b #$01
    jsr.w SetRecentDigitPalette
    ldx.b gearBaseline
    stx.w wPanelDefense
    plx
    lda.b gearRestore
    sta.w wEquipment,x
EndArmorPreview:
    rts
ShowArmorDeltasEnd:
.ENDS

; Read current slot and tail through the item detail routine.
.BANK 5 SLOT 0
.ORG $6978
.SECTION "ShowGearAtCursor" FORCE
ShowGearAtCursor:
    sep #$20
    lda.b gearSlot
IndexGearDetail:
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    stz.b menuTileCursor
    sep #$20
    lda.w wEquipment,x
    jsr.w DescribeGearItem
    rts
ShowGearAtCursorEnd:
.ENDS

; Display the item at the proposed swap slot.
.BANK 5 SLOT 0
.ORG $6990
.SECTION "ShowGearSwapTarget" FORCE
ShowGearSwapTarget:
    sep #$20
    lda.w wGearPage
    bra IndexGearDetail
ShowGearSwapTargetEnd:
.ENDS
