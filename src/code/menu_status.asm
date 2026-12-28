; Sum bytes 0 and 2 of four nine-byte armor records, with a cap of
; 99 per display byte. Adjust stat 20 by its bonuses and half the
; accumulated low six bits of byte 8. Double the nonnegative result.
.BANK 5 SLOT 0
.ORG $6714
.SECTION "UpdateGearSummary" FORCE
UpdateGearSummary:
    php
    phx
    sep #$20
    ldy.b menuGearOffset
    lda.w $F020,y
    sta.w wGearAdjustedStat
    stz.b $3D
    stz.b $3A
    stz.b $3B
    lda.b #$04
    sta.b $3C
NextSummaryArmor:
    lda.w wEquippedArmor,y
    iny
    cmp.b #$FF
    beq AdvanceSummarySlot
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
    lda.l romArmor+$7,x
    sta.b menuScratch
    and.b #$20
    beq AddArmorDefenses
    lda.b menuScratch
    and.b #$01
    clc
    adc.b #$01
    adc.w wGearAdjustedStat
    sta.w wGearAdjustedStat
AddArmorDefenses:
    lda.l romArmor+$8,x
    and.b #$3F
    clc
    adc.b $3D
    sta.b $3D
    lda.l romArmor,x
    clc
    adc.b $3A
    sta.b $3A
    cmp.b #$64
    bcc AddSecondDefense
    lda.b #$63
    sta.b $3A
AddSecondDefense:
    lda.l romArmor+$2,x
    clc
    adc.b $3B
    sta.b $3B
    cmp.b #$64
    bcc AdvanceSummarySlot
    lda.b #$63
    sta.b $3B
AdvanceSummarySlot:
    dec.b $3C
    bne NextSummaryArmor
    lda.b $3D
    lsr a
    sta.b $3D
    lda.w wGearAdjustedStat
    sec
    sbc.b $3D
    bcs StoreAdjustedStat
    lda.b #$00
StoreAdjustedStat:
    asl a
    sta.w wGearAdjustedStat
    lda.b $3A
    sta.w wPanelDefense
    lda.b $3B
    sta.w $3D43
    lda.b #$08
    sta.b menuResult
    lda.b #$16
    sta.b menuResult+$2
    ldx.w #$5400
    stx.b menuResult+$4
    lda.b #$02
    sta.b menuResult+$6
    lda.b $3A
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    lda.b #$08
    sta.b menuResult
    lda.b #$18
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    lda.b $3B
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    lda.b #$0A
    sta.b menuResult
    lda.b #$16
    sta.b menuResult+$2
    lda.b #$03
    sta.b menuResult+$6
    stz.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuText
    lda.b #$18
    sta.b menuResult+$2
    lda.b #$03
    sta.b menuResult+$6
    stz.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuText
    plx
    plp
    rts
UpdateGearSummaryEnd:
.ENDS

; Input member index at 06. Save slot * 80 at 26, render the FD
; ten-byte title and call the C2 panel service with index at 0906.
.BANK 5 SLOT 0
.ORG $D209
.SECTION "LoadMemberPanel" FORCE
LoadMemberPanel:
    php
    sep #$20
    jsr.w WaitMenuVBlank
    rep #$20
    lda.b menuResult
    pha
    and.w #$00FF
    xba
    lsr a
    tax
    sta.b menuSlotOffset
    lda.l wPanelTitle,x
    and.w #$00FF
    asl a
    sta.b menuScratch
    asl a
    asl a
    clc
    adc.b menuScratch
    adc.w #$1C80
    sta.b menuWorkPtr
    sep #$20
    lda.b #$FD
    sta.b menuWorkPtr+$2
    rep #$20
    lda.w #$1000
    sta.w wMenuTransferB
    lda.w #$0280
    sta.w wMenuTransferB+$2
    lda.w #$000A
    sta.b menuResult
    stz.b menuResult+$4
    jsr.w RenderMenuField
    pla
    sep #$20
    sta.w wPanelSlot
    lda.b #$01
    sta.w wPanelService
    jsl.l BattlePanelService
    lda.w wPanelBadge
    bne ShowMemberBadge
    lda.b #$E0
    sta.w $2179
    bra DrawMemberResources
ShowMemberBadge:
    lda.b #$24
    sta.b menuResult
    lda.b #$14
    sta.b menuResult+1
    lda.b #$87
    sta.b menuResult+$2
    lda.w wPanelBadge
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b #$30
    sta.b menuResult+$3
    jsr.w PositionPanelSprite
LoadMemberPanelEnd:
.ENDS

; Pick a four-character label from the high two flag bits. Draw
; the word at 16 and three resource pairs from 18, 1A and 1C.
.BANK 5 SLOT 0
.ORG $D284
.SECTION "DrawMemberResources" FORCE
DrawMemberResources:
    lda.b #$02
    sta.b menuScratch
    stz.b $39
    ldx.b menuSlotOffset
    lda.l wPanelFlagLong,x
    and.b #$C0
    beq DrawPanelLabel
    cmp.b #$C0
    beq DrawPanelLabel
    and.b #$80
    beq UsePanelLabelOne
    stz.b menuScratch
    bra DrawPanelLabel
UsePanelLabelOne:
    lda.b #$01
    sta.b menuScratch
DrawPanelLabel:
    lda.b menuScratch
    jsr.w SelectMenuString
    rep #$20
    lda.w #$0004
    sta.b menuResult
    lda.w #$0200
    sta.b menuResult+$4
    jsr.w RenderMenuField
    sep #$20
    lda.b #$13
    sta.b menuResult
    lda.b #$06
    sta.b menuResult+$2
    lda.b #$03
    sta.b menuResult+$6
    rep #$20
    lda.w #$4800
    sta.b menuResult+$4
    ldx.b menuSlotOffset
    lda.l wPanelHealth,x
    sta.b menuResult+$8
    stz.b menuTileCursor
    jsr.w QueueMenuNumber
    sep #$20
    lda.b #$19
    sta.b menuResult
    lda.b #$06
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    lda.l wPanelResources,x
    and.b #$7F
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    lda.l wPanelResources+1,x
    xba
    lda.l wPanelResources,x
    jsr.w ColorSmallResource
    lda.b #$1C
    sta.b menuResult
    lda.b #$06
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    lda.l wPanelResources+1,x
    and.b #$7F
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    lda.b #$15
    sta.b menuResult
    lda.b #$08
    sta.b menuResult+$2
    lda.b #$03
    sta.b menuResult+$6
    lda.l wPanelResources+2,x
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    lda.l wPanelResources+3,x
    xba
    lda.l wPanelResources+2,x
    jsr.w ColorLargeResource
    lda.b #$19
    sta.b menuResult
    lda.b #$08
    sta.b menuResult+$2
    lda.b #$03
    sta.b menuResult+$6
    lda.l wPanelResources+3,x
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    lda.b #$15
    sta.b menuResult
    lda.b #$0A
    sta.b menuResult+$2
    lda.b #$03
    sta.b menuResult+$6
    lda.l wPanelResources+4,x
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    lda.l wPanelResources+5,x
    xba
    lda.l wPanelResources+4,x
    jsr.w ColorLargeResource
    lda.b #$19
    sta.b menuResult
    lda.b #$0A
    sta.b menuResult+$2
    lda.b #$03
    sta.b menuResult+$6
    lda.l wPanelResources+5,x
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    ldy.w #$3D88
    sty.b menuWorkPtr
    lda.b #$7E
    sta.b menuWorkPtr+$2
    ldx.b menuSlotOffset
    jsr.w SumArmorStatBonuses
    jsr.w WaitMenuVBlank
    ldx.w #$4800
    stx.b menuResult+$4
    ldx.w #$0000
    stx.b menuTileCursor
    ldx.b menuSlotOffset
    ldy.w #$0000
DrawMemberResourcesEnd:
.ENDS

; Copy seven base stats. ID 10 with BF equipped gains 16 on the
; first two displayed values. Apply mask-dependent penalties to
; the last stat. No writes back to the party member.
.BANK 5 SLOT 0
.ORG $D3AE
.SECTION "CollectPanelStats" FORCE
CollectPanelStats:
    lda.w wPanelStats,x
    sta.w wPanelValues,y
    lda.b #$00
    sta.w wPanelPalettes,y
    inx
    iny
    cpy.w #$0007
    bne CollectPanelStats
    ldx.b menuSlotOffset
    lda.w wPartyMembers,x
    cmp.b #$10
    bne PrepareStatPenalty
    lda.b #$BF
    jsr.w IsArmorEquipped
    cmp.b #$00
    beq PrepareStatPenalty
    lda.b #$10
    clc
    adc.w wPanelValues
    sta.w wPanelValues
    lda.b #$10
    clc
    adc.w $4F82
    sta.w $4F82
    lda.b #$01
    sta.w wPanelPalettes
    sta.w $4F89
PrepareStatPenalty:
    ldx.w #$0000
CheckPanelPenalty:
    lda.l $FE9FA3,x
    sta.b $3C
    lda.l $FE9FA2,x
    phx
    cmp.b #$FF
    beq AdvancePanelPenalty
    ldx.b menuSlotOffset
    jsr.w IsArmorEquipped
    cmp.b #$00
    beq AdvancePanelPenalty
    lda.w wPanelFlagByte,x
    and.b $3C
    bne AdvancePanelPenalty
    lsr.w $4F87
    lda.b #$02
    sta.w $4F8E
AdvancePanelPenalty:
    plx
    inx
    inx
    cpx.w #$0010
    bne CheckPanelPenalty
CollectPanelStatsEnd:
.ENDS

; Draw values and palette overrides. Append bonus symbols or
; blank both cells before advancing two rows.
.BANK 5 SLOT 0
.ORG $D41E
.SECTION "DrawPanelStats" FORCE
DrawPanelStats:
    lda.b #$07
    sta.b menuStatusRows
    lda.b #$0C
    sta.b menuStatusY
    ldy.w #$0000
DrawStatLine:
    phy
    lda.b #$15
    sta.b menuResult
    lda.b menuStatusY
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    lda.w wPanelValues,y
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    ply
    lda.w wPanelPalettes,y
    beq CheckPanelBonus
    sta.b menuResult
    lda.b #$02
    jsr.w SetRecentDigitPalette
CheckPanelBonus:
    lda.w wPanelBonuses,y
    beq ErasePanelBonus
    phx
    ldx.b menuTileCursor
    asl a
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0098
    sta.b menuResult
    lda.b menuStatusY
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$4817
    sta.w wMenuTiles,x
    sep #$20
    lda.b #$01
    sta.w $3FE0,x
    lda.b menuResult
    sta.w $3FE1,x
    lda.b menuResult+1
    ora.b #$24
    sta.w $3FE2,x
    lda.b #$00
    sta.w $3FE3,x
    sta.w $3FE4,x
    plx
    rep #$20
    lda.w #$0007
    clc
    adc.b menuTileCursor
    sta.b menuTileCursor
    sep #$20
    bra AdvancePanelStat
ErasePanelBonus:
    phx
    ldx.b menuTileCursor
    lda.b menuStatusY
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$4817
    sta.w wMenuTiles,x
    lda.w #$0002
    sta.w $3FE0,x
    lda.w #$0000
    sta.w $3FE1,x
    sta.w $3FE3,x
    sta.w $3FE5,x
    sta.w $3FE7,x
    lda.w #$000B
    clc
    adc.b menuTileCursor
    sta.b menuTileCursor
    sep #$20
    plx
AdvancePanelStat:
    inc.b menuStatusY
    inc.b menuStatusY
    iny
    inx
    dec.b menuStatusRows
    beq DrawPanelLevels
    brl DrawStatLine
DrawPanelStatsEnd:
.ENDS

; Draw the five values from offset 25. Two sprites accompany each.
.BANK 5 SLOT 0
.ORG $D4DF
.SECTION "DrawPanelLevels" FORCE
DrawPanelLevels:
    ldx.b menuSlotOffset
    lda.b #$05
    sta.b menuStatusRows
    lda.b #$0C
    sta.b menuStatusY
    stz.b menuStatusIcon
DrawLevelLine:
    lda.b #$1D
    sta.b menuResult
    lda.b menuStatusY
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    lda.l wPanelLevels,x
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    lda.b menuStatusIcon
    sta.b menuResult
    sta.b menuResult+1
    lda.b #$C6
    sta.b menuResult+$2
    lda.b menuStatusY
    asl a
    asl a
    asl a
    sta.b menuResult+$3
    jsr.w PositionPanelSprite
    lda.b #$0B
    sta.b menuResult
    lda.b menuStatusIcon
    clc
    adc.b #$05
    sta.b menuResult+1
    lda.b #$D7
    sta.b menuResult+$2
    lda.b menuStatusY
    asl a
    asl a
    asl a
    sta.b menuResult+$3
    jsr.w PositionPanelSprite
    inc.b menuStatusIcon
    inc.b menuStatusY
    inc.b menuStatusY
    inx
    dec.b menuStatusRows
    bne DrawLevelLine
DrawPanelLevelsEnd:
.ENDS

; Clear both optional lines. Scan six values from 2A, showing at
; most the first two nonzero entries in record order.
.BANK 5 SLOT 0
.ORG $D53A
.SECTION "DrawPanelSchools" FORCE
DrawPanelSchools:
    ldy.w #$0000
    sty.b menuResult+$8
    lda.b #$1D
    sta.b menuResult
    lda.b #$16
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    jsr.w QueueMenuText
    ldy.w #$0000
    sty.b menuResult+$8
    lda.b #$1D
    sta.b menuResult
    lda.b #$18
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    jsr.w QueueMenuText
    lda.b #$E0
    sta.w $2151
    sta.w $2155
    sta.w $2159
    sta.w $215D
    ldx.b menuSlotOffset
    lda.b #$06
    sta.b menuStatusRows
    lda.b #$16
    sta.b menuStatusY
    lda.b #$02
    sta.b menuStatusIcon
    lda.b #$05
    sta.b $25
CheckSchoolLevel:
    lda.l wPanelSchools,x
    beq NextSchoolSlot
    sta.b menuResult+$8
    stz.b menuResult+$9
    lda.b #$1D
    sta.b menuResult
    lda.b menuStatusY
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    jsr.w QueueMenuNumber
    lda.b $25
    sta.b menuResult
    lda.b #$0C
    sec
    sbc.b menuStatusIcon
    sta.b menuResult+1
    lda.b #$C6
    sta.b menuResult+$2
    lda.b menuStatusY
    asl a
    asl a
    asl a
    sta.b menuResult+$3
    jsr.w PositionPanelSprite
    lda.b #$0B
    sta.b menuResult
    lda.b #$0E
    sec
    sbc.b menuStatusIcon
    sta.b menuResult+1
    lda.b #$D7
    sta.b menuResult+$2
    lda.b menuStatusY
    asl a
    asl a
    asl a
    sta.b menuResult+$3
    jsr.w PositionPanelSprite
    inc.b menuStatusY
    inc.b menuStatusY
    dec.b menuStatusIcon
    beq DrawPanelGearSummary
NextSchoolSlot:
    inx
    inc.b $25
    dec.b menuStatusRows
    bne CheckSchoolLevel
DrawPanelSchoolsEnd:
.ENDS

; Stage a shared heading, refresh equipment totals and draw both
; two-digit values at row four.
.BANK 5 SLOT 0
.ORG $D5DC
.SECTION "DrawPanelGearSummary" FORCE
DrawPanelGearSummary:
    jsr.w WaitMenuVBlank
    lda.b #$17
    jsr.w SelectMenuString
    rep #$20
    lda.w #$1140
    sta.w wMenuTransferB
    lda.w #$0200
    sta.w wMenuTransferB+$2
    stz.b menuResult+$4
    sep #$20
    lda.b #$08
    sta.b menuResult
    jsr.w RenderMenuString
    lda.b #$11
    sta.b menuResult
    lda.b #$04
    sta.b menuResult+$2
    ldx.w #$4800
    stx.b menuResult+$4
    lda.b #$04
    sta.b menuResult+$6
    ldx.w #$0228
    stx.b menuResult+$8
    ldx.w #$0000
    stx.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$18
    sta.b menuResult
    lda.b #$04
    sta.b menuResult+$6
    ldx.w #$0238
    stx.b menuResult+$8
    jsr.w QueueMenuText
    ldx.b menuSlotOffset
    stx.b menuGearOffset
    ldx.b menuTileCursor
    phx
    jsr.w UpdateGearSummary
    plx
    stx.b menuTileCursor
    lda.b #$15
    sta.b menuResult
    lda.b #$04
    sta.b menuResult+$2
    ldx.w #$4800
    stx.b menuResult+$4
    lda.b #$02
    sta.b menuResult+$6
    lda.w wPanelDefense
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    lda.b #$1C
    sta.b menuResult
    lda.b #$04
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    lda.w $3D43
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    plp
    rts
DrawPanelGearSummaryEnd:
.ENDS

; Input ID in A, member offset in X. Search four armor slots only.
.BANK 5 SLOT 0
.ORG $D66B
.SECTION "IsArmorEquipped" FORCE
IsArmorEquipped:
    sep #$20
    phx
    sta.b menuScratch
    lda.b #$04
    sta.b $39
CompareArmorID:
    lda.w wEquippedArmor,x
    cmp.b menuScratch
    bne NextArmorID
    lda.b #$01
    plx
    rts
NextArmorID:
    inx
    dec.b $39
    bne CompareArmorID
    lda.b #$00
    plx
    rts
IsArmorEquippedEnd:
.ENDS

; Packed current in A and maximum in B. Palette 0 at full, 2 at
; or below one quarter, otherwise 1. Eight-bit product.
.BANK 5 SLOT 0
.ORG $D688
.SECTION "ColorSmallResource" FORCE
ColorSmallResource:
    sep #$20
    sta.b menuScratch
    xba
    sta.b $39
    stz.b menuResult
    lda.b menuScratch
    cmp.b $39
    beq FinishSmallPalette
    inc.b menuResult
    lda.b menuScratch
    asl a
    asl a
    cmp.b $39
    beq SmallResourceLow
    bcs FinishSmallPalette
SmallResourceLow:
    inc.b menuResult
FinishSmallPalette:
    lda.b #$02
    jsr.w SetRecentDigitPalette
    rts
ColorSmallResourceEnd:
.ENDS

; As above with a wider comparison for three digits. Equality
; jumps to the earlier two-digit tail even in this routine.
.BANK 5 SLOT 0
.ORG $D6AB
.SECTION "ColorLargeResource" FORCE
ColorLargeResource:
    sep #$20
    sta.b menuScratch
    xba
    sta.b $39
    stz.b menuResult
    lda.b menuScratch
    cmp.b $39
    beq FinishSmallPalette
    inc.b menuResult
    stz.b $3A
    lda.b menuScratch
    asl a
    rol.b $3A
    asl a
    rol.b $3A
    cmp.b $39
    beq CheckLargeProduct
    bcs FinishLargePalette
CheckLargeProduct:
    lda.b $3A
    bne FinishLargePalette
    inc.b menuResult
FinishLargePalette:
    lda.b #$03
    jsr.w SetRecentDigitPalette
    rts
ColorLargeResourceEnd:
.ENDS

; Clear seven output bytes via [75]. Each equipped record supplies
; seven flags in byte 7 and a low bit selecting a bonus of 1 or 2.
.BANK 5 SLOT 0
.ORG $D6D8
.SECTION "SumArmorStatBonuses" FORCE
SumArmorStatBonuses:
    php
    phx
    phy
    sep #$20
    ldy.w #$0000
    lda.b #$00
    sta [menuWorkPtr],y
    iny
    sta [menuWorkPtr],y
    iny
    sta [menuWorkPtr],y
    iny
    sta [menuWorkPtr],y
    iny
    sta [menuWorkPtr],y
    iny
    sta [menuWorkPtr],y
    iny
    sta [menuWorkPtr],y
    lda.b #$04
    sta.b $3C
ReadBonusArmor:
    lda.l wArmorLong,x
    inx
    cmp.b #$FF
    beq AdvanceBonusSlot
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
    phx
    tax
    sep #$20
    lda.l romArmor+$7,x
    sta.b $40
    lda.b #$07
    sta.b $3D
    lda.b #$80
    sta.b $3E
    ldy.w #$0000
TestBonusBit:
    lda.b $40
    and.b $3E
    beq AdvanceBonusField
    lda.b $40
    and.b #$01
    inc a
    clc
    adc [menuWorkPtr],y
    sta [menuWorkPtr],y
AdvanceBonusField:
    iny
    lsr.b $3E
    dec.b $3D
    bne TestBonusBit
    plx
AdvanceBonusSlot:
    dec.b $3C
    bne ReadBonusArmor
    ply
    plx
    plp
    rts
SumArmorStatBonusesEnd:
.ENDS

; FD:0280 plus ID * 8. ID FF selects the fallback string.
.BANK 5 SLOT 0
.ORG $D748
.SECTION "RenderMenuItemName" FORCE
RenderMenuItemName:
    php
    phx
    rep #$20
    lda.b menuResult
    and.w #$00FF
    cmp.w #$00FF
    beq EmptyItemName
    asl a
    asl a
    asl a
    adc.w #$0280
    sta.b menuWorkPtr
    sep #$20
    lda.b #$08
    sta.b menuResult
    lda.b #$FD
    sta.b menuWorkPtr+$2
    jsr.w RenderMenuField
    plx
    plp
    rts
EmptyItemName:
    sep #$20
    lda.b #$1A
    jsr.w SelectMenuString
    lda.b #$08
    sta.b menuResult
    jsr.w RenderMenuString
    plx
    plp
    rts
RenderMenuItemNameEnd:
.ENDS

; FD:27C0 plus ID * 10. ID FF selects the fallback string.
.BANK 5 SLOT 0
.ORG $D77F
.SECTION "RenderMenuTenByteName" FORCE
RenderMenuTenByteName:
    php
    phx
    rep #$20
    lda.b menuResult
    and.w #$00FF
    cmp.w #$00FF
    beq EmptyMenuName
    asl a
    sta.b menuScratch
    asl a
    asl a
    adc.b menuScratch
    adc.w #$27C0
    sta.b menuWorkPtr
    sep #$20
    lda.b #$0A
    sta.b menuResult
    lda.b #$FD
    sta.b menuWorkPtr+$2
    jsr.w RenderMenuField
    plx
    plp
    rts
EmptyMenuName:
    sep #$20
    lda.b #$1A
    jsr.w SelectMenuString
    lda.b #$0A
    sta.b menuResult
    jsr.w RenderMenuString
    plx
    plp
    rts
RenderMenuTenByteNameEnd:
.ENDS

; Two ten-byte fields selected by F322 and F30E, transferred together.
.BANK 5 SLOT 0
.ORG $D7BA
.SECTION "RenderCommandLabels" FORCE
RenderCommandLabels:
    php
    rep #$20
    lda.w #$1000
    sta.w wMenuTransferB
    lda.l $7EF322
    and.w #$00FF
    asl a
    sta.b menuScratch
    asl a
    asl a
    clc
    adc.b menuScratch
    adc.w #$0000
    sta.b menuWorkPtr
    stz.b menuResult+$4
    lda.w #$000A
    sta.b menuResult
    sep #$20
    lda.b #$FD
    sta.b menuWorkPtr+$2
    jsr.w RenderMenuField
    rep #$20
    lda.w #$0500
    sta.w wMenuTransferB+$2
    lda.l $7EF30E
    and.w #$00FF
    asl a
    sta.b menuScratch
    asl a
    asl a
    clc
    adc.b menuScratch
    adc.w #$1DC0
    sta.b menuWorkPtr
    lda.w #$0280
    sta.b menuResult+$4
    lda.w #$000A
    sta.b menuResult
    sep #$20
    lda.b #$FD
    sta.b menuWorkPtr+$2
    jsr.w RenderMenuField
    plp
    rts
RenderCommandLabelsEnd:
.ENDS

; Input A counts digits. Walk backward over twice as many tile
; attributes and replace palette bits from 06. Preserve X.
.BANK 5 SLOT 0
.ORG $D818
.SECTION "SetRecentDigitPalette" FORCE
SetRecentDigitPalette:
    php
    phx
    asl a
    sta.b menuScratch
    asl.b menuResult
    asl.b menuResult
    ldx.b menuTileCursor
RecolorPreviousTile:
    dex
    dex
    lda.w $3FDF,x
    and.b #$E3
    ora.b menuResult
    sta.w $3FDF,x
    dec.b menuScratch
    bne RecolorPreviousTile
    plx
    plp
    rts
SetRecentDigitPaletteEnd:
.ENDS

; A is the row. Use the second cursor at OAM offset 124.
.BANK 5 SLOT 0
.ORG $E63D
.SECTION "PositionSecondCursor" FORCE
PositionSecondCursor:
    sep #$20
    ldy.w #$0124
    brl DrawMenuPointer
PositionSecondCursorEnd:
.ENDS

; Add 16 times the row and four pixels to the origin Y. X comes
; from the low byte of the origin word at 06.
.BANK 5 SLOT 0
.ORG $E645
.SECTION "PositionMenuCursor" FORCE
PositionMenuCursor:
    sep #$20
    ldy.w #$0000
DrawMenuPointer:
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b menuResult+1
    sec
    sbc.b #$FC
    sta.w wMenuOam+$1,y
    lda.b menuResult
    sta.w wMenuOam,y
    lda.b #$50
    sta.w wMenuOam+$2,y
    lda.b #$3C
    sta.w wMenuOam+$3,y
    rts
PositionMenuCursorEnd:
.ENDS

; As for the menu cursor with 32-pixel row spacing.
.BANK 5 SLOT 0
.ORG $E667
.SECTION "PositionMemberCursor" FORCE
PositionMemberCursor:
    sep #$20
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b menuResult+1
    sec
    sbc.b #$FC
    sta.w wMenuOam+$1
    lda.b menuResult
    sta.w wMenuOam
    lda.b #$50
    sta.w wMenuOam+$2
    lda.b #$3C
    sta.w wMenuOam+$3
    rts
PositionMemberCursorEnd:
.ENDS

; Convert sprite number 07 to a four-byte offset. Read the tile
; and attribute pair selected by 06, writing to OAM shadow 2128.
.BANK 5 SLOT 0
.ORG $E81C
.SECTION "PositionPanelSprite" FORCE
PositionPanelSprite:
    php
    phx
    phy
    rep #$20
    lda.b menuResult+1
    and.w #$00FF
    asl a
    asl a
    tay
    lda.b menuResult+$2
    dec a
    sta.w wPanelSprites,y
    lda.b menuResult
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.l MenuIcons,x
    sta.w $212A,y
    lda.l MenuIcons+1,x
    asl a
    ora.b #$20
    sta.w $212B,y
    ply
    plx
    plp
    rts
PositionPanelSpriteEnd:
.ENDS
