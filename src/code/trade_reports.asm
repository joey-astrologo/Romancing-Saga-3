; Group held firms by area, bias the signed six-byte income by flipping
; its sign range, then insert descending. Remove bias and append home if absent.
.BANK 4 SLOT 0
.ORG $29A0
.SECTION "BuildTradeAreaReport" FORCE
BuildTradeAreaReport:
    lda.b #$06
    sta.l WRMPYA
    rep #$30
    stz.w wTradeAreaReport
    lda.w #$00CE
    ldx.w #$CDFA
    ldy.w #$CDFB
    mvn $7E,$7E
    stz.b reportLength
    lda.w wTradeHome
    and.w #$001F
    sta.b reportHome
    sep #$30
    ldy.b #$00
    lda.w wTradeOwnedCount
    bne BuildTradeAreaReportAt38
    lda.w wTradeHome
    and.b #$1F
    sta.w wTradeAreaReport
    lda.b #$01
    sta.w wTradeAreaCount
    rts
BuildTradeAreaReportAt38:
    phy
    lda.w wTradeOwnedIDs,y
    rep #$30
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$2,x
    and.w #$00FF
    sta.b reportArea
    cmp.b reportHome
    bne BuildTradeAreaReportAt57
    lda.w #$FFFF
    sta.b reportHome
BuildTradeAreaReportAt57:
    stz.b reportFirms
    stz.b reportLow
    stz.b reportMid
    lda.w #$8000
    sta.b reportHigh
    sep #$30
    ply
BuildTradeAreaReportLoop65:
    phy
    lda.w wTradeOwnedIDs,y
    sta.l WRMPYB
    rep #$30
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$2,x
    and.w #$00FF
    cmp.b reportArea
    bne BuildTradeAreaReportAtA8
    inc.b reportFirms
    lda.l RDMPYL
    tay
    clc
    lda.w wTradeFirmValues,y
    adc.b reportLow
    sta.b reportLow
    lda.w wTradeFirmValuesMid,y
    adc.b reportMid
    sta.b reportMid
    lda.w wTradeFirmValuesHigh,y
    adc.b reportHigh
    sta.b reportHigh
    sep #$30
    ply
    iny
    cpy.w wTradeOwnedCount
    bne BuildTradeAreaReportLoop65
    phy
BuildTradeAreaReportAtA8:
    rep #$30
    jsr.w InsertTradeArea
    sep #$30
    ply
    cpy.w wTradeOwnedCount
    bne BuildTradeAreaReportAt38
    rep #$30
    ldy.w #$0000
BuildTradeAreaReportLoopBA:
    sec
    lda.w wTradeAreaIncomeHigh,y
    sbc.w #$8000
    sta.w wTradeAreaIncomeHigh,y
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    cpy.b reportLength
    bne BuildTradeAreaReportLoopBA
    lda.b reportHome
    bmi BuildTradeAreaReportAtDF
    sta.w wTradeAreaReport,y
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
BuildTradeAreaReportAtDF:
    tya
    lsr a
    lsr a
    lsr a
    sep #$30
    sta.w wTradeAreaCount
    rts
BuildTradeAreaReportEnd:
.ENDS

; Find first lesser amount and move the tail backwards by eight bytes.
.BANK 4 SLOT 0
.ORG $2A89
.SECTION "InsertTradeArea" FORCE
InsertTradeArea:
    lda.w #$0000
InsertTradeAreaLoop03:
    pha
    tay
    sec
    lda.w wTradeAreaIncome,y
    sbc.b reportLow
    lda.w wTradeAreaIncomeMid,y
    sbc.b reportMid
    lda.w wTradeAreaIncomeHigh,y
    sbc.b reportHigh
    bcs InsertTradeAreaAt1A
    pla
    bra InsertTradeAreaAt21
InsertTradeAreaAt1A:
    pla
    clc
    adc.w #$0008
    bra InsertTradeAreaLoop03
InsertTradeAreaAt21:
    cpy.b reportLength
    beq InsertTradeAreaAt3E
    phy
    sty.b $8C
    clc
    lda.b reportLength
    adc.w #$CE01
    tay
    sec
    sbc.w #$0008
    tax
    lda.b reportLength
    sec
    sbc.b $8C
    dec a
    mvp $7E,$7E
    ply
InsertTradeAreaAt3E:
    clc
    lda.b reportLength
    adc.w #$0008
    sta.b reportLength
    sep #$20
    lda.b reportArea
    sta.w wTradeAreaReport,y
    lda.b reportFirms
    sta.w wTradeAreaFirms,y
    rep #$30
    lda.b reportLow
    sta.w wTradeAreaIncome,y
    lda.b reportMid
    sta.w wTradeAreaIncomeMid,y
    lda.b reportHigh
    sta.w wTradeAreaIncomeHigh,y
    rts
InsertTradeAreaEnd:
.ENDS

; For each of 53 product IDs sum output from player slots with saturation.
; Omit zero totals. Store product, firm count and word output.
.BANK 4 SLOT 0
.ORG $2AED
.SECTION "BuildTradeProductReport" FORCE
BuildTradeProductReport:
    rep #$30
    stz.w wTradeProductReport
    lda.w #$00D2
    ldx.w #$CECA
    ldy.w #$CECB
    mvn $7E,$7E
    ldx.w #$0000
    txy
BuildTradeProductReportLoop15:
    phx
    phy
    lda.l $EF3040,x
    and.w #$00FF
    sta.b $00
    stz.b $02
    stz.b $04
    asl a
    tax
    lda.l $EF4782,x
    sta.b $8C
    lda.l $EF4780,x
    tax
BuildTradeProductReportLoop31:
    lda.l $EF4480,x
    lsr a
    lsr a
    lsr a
    tay
    lda.w wTradeOwners,y
    and.w #$00FF
    bit.w #$0080
    beq BuildTradeProductReportAt58
    inc.b $02
    lda.l $EF4480,x
    tay
    clc
    lda.w wTradeOutput,y
    adc.b $04
    bcc BuildTradeProductReportAt56
    lda.w #$FFFF
BuildTradeProductReportAt56:
    sta.b $04
BuildTradeProductReportAt58:
    inx
    inx
    cpx.b $8C
    bne BuildTradeProductReportLoop31
    lda.b $04
    beq BuildTradeProductReportAt79
    ply
    sta.w wTradeProductOutput,y
    sep #$20
    lda.b $00
    sta.w wTradeProductReport,y
    lda.b $02
    sta.w wTradeProductFirms,y
    rep #$30
    iny
    iny
    iny
    iny
    phy
BuildTradeProductReportAt79:
    ply
    plx
    inx
    cpx.w #$0035
    bne BuildTradeProductReportLoop15
    tya
    lsr a
    lsr a
    sep #$30
    sta.w wTradeProductCount
    beq MarkTradeLeadersAt79
    rep #$30
BuildTradeProductReportEnd:
.ENDS

; Compare each in reverse order to every other owner. Sum grouped firms
; and compare independent slots separately. Flag bit 7 only for an outright lead.
.BANK 4 SLOT 0
.ORG $2B7A
.SECTION "MarkTradeLeaders" FORCE
MarkTradeLeaders:
    dec a
    pha
    stz.w wTradeAreaFactor
    lda.w #$0026
    ldx.w #$8000
    ldy.w #$8001
    mvn $7E,$7E
    pla
    pha
    asl a
    asl a
    tay
    sty.b $00
    lda.w wTradeProductReport,y
    and.w #$00FF
    asl a
    tax
    lda.l $EF4782,x
    sta.b $02
    lda.l $EF4780,x
    tax
MarkTradeLeadersLoop2B:
    phx
    lda.l $EF4480,x
    tax
    lsr a
    lsr a
    lsr a
    tay
    lda.w wTradeOwners,y
    bit.w #$0080
    bne MarkTradeLeadersAt62
    and.w #$007F
    beq MarkTradeLeadersAt62
    cmp.w #$0015
    bcs MarkTradeLeadersAt55
    dec a
    asl a
    tay
    lda.w wTradeOutput,x
    adc.w wTradeAreaFactor,y
    sta.w wTradeAreaFactor,y
    bra MarkTradeLeadersAt58
MarkTradeLeadersAt55:
    lda.w wTradeOutput,x
MarkTradeLeadersAt58:
    ldy.b $00
    cmp.w wTradeProductOutput,y
    bcc MarkTradeLeadersAt62
    plx
    bra MarkTradeLeadersAt74
MarkTradeLeadersAt62:
    plx
    inx
    inx
    cpx.b $02
    bne MarkTradeLeadersLoop2B
    ldy.b $00
    lda.w wTradeProductFirms,y
    ora.w #$0080
    sta.w wTradeProductFirms,y
MarkTradeLeadersAt74:
    pla
    bne MarkTradeLeaders
    sep #$30
MarkTradeLeadersAt79:
    rts
MarkTradeLeadersEnd:
.ENDS

; Return FFFF if absent, the group reference for 1..20, otherwise input firm.
.BANK 4 SLOT 0
.ORG $2BF4
.SECTION "TradeRivalReference" FORCE
TradeRivalReference:
    and.w #$00FF
    tay
    lda.w wTradeRival
    and.w #$007F
    bne TradeRivalReferenceAt10
    lda.w #$FFFF
    rts
TradeRivalReferenceAt10:
    cmp.w #$0015
    bcs TradeRivalReferenceAt23
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF2900,x
    and.w #$00FF
    rts
TradeRivalReferenceAt23:
    tya
    rts
TradeRivalReferenceEnd:
.ENDS

; Resolve the owner and return group byte 2 or individual firm byte 1.
.BANK 4 SLOT 0
.ORG $2C19
.SECTION "TradeOwnerAttribute" FORCE
TradeOwnerAttribute:
    and.w #$00FF
    tay
    lda.w wTradeOwners,y
    and.w #$007F
    bne TradeOwnerAttributeAt10
    lda.w #$FFFF
    rts
TradeOwnerAttributeAt10:
    cmp.w #$0015
    bcs TradeOwnerAttributeAt23
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF2902,x
    and.w #$00FF
    rts
TradeOwnerAttributeAt23:
    tya
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$1,x
    and.w #$00FF
    rts
TradeOwnerAttributeEnd:
.ENDS

; Decode the high-bit indirection into EF:4880.
.BANK 4 SLOT 0
.ORG $2C49
.SECTION "ResolveProductID" FORCE
ResolveProductID:
    and.w #$00FF
    bit.w #$0080
    beq ResolveProductIDAt13
    and.w #$007F
    tax
    lda.l $EF4880,x
    and.w #$00FF
ResolveProductIDAt13:
    rts
ResolveProductIDEnd:
.ENDS

; Count exact owner matches for grouped rivals, otherwise return one.
.BANK 4 SLOT 0
.ORG $2C5D
.SECTION "CountTradeRivalFirms" FORCE
CountTradeRivalFirms:
    sep #$30
    ldx.w wTradeFirm
    lda.w wTradeOwners,x
    and.b #$7F
    cmp.b #$15
    bcs CountTradeRivalFirmsAt1E
    ldx.b #$00
    txy
CountTradeRivalFirmsLoop11:
    cmp.w wTradeOwners,x
    bne CountTradeRivalFirmsAt17
    iny
CountTradeRivalFirmsAt17:
    inx
    bne CountTradeRivalFirmsLoop11
    rep #$30
    tya
    rts
CountTradeRivalFirmsAt1E:
    rep #$30
    lda.w #$0001
    rts
CountTradeRivalFirmsEnd:
.ENDS

; Scan the 48 saved group bits and count lists containing the firm.
.BANK 4 SLOT 0
.ORG $2C81
.SECTION "CountUnlockedMemberships" FORCE
CountUnlockedMemberships:
    and.w #$00FF
    sta.b $02
    lda.w #wTradeGroups
    sta.b tradeReadBits
    stz.b $00
    ldy.w #$0000
CountUnlockedMembershipsLoop0F:
    phy
    jsr.w TradeTestBit16
    beq CountUnlockedMembershipsAt38
    pla
    pha
    asl a
    tax
    lda.l romGroupMembersOffsets+$2,x
    sta.b $04
    lda.l romGroupMembersOffsets,x
    tax
CountUnlockedMembershipsLoop24:
    lda.l romGroupMembers,x
    and.w #$00FF
    cmp.b $02
    bne CountUnlockedMembershipsAt33
    inc.b $00
    bra CountUnlockedMembershipsAt38
CountUnlockedMembershipsAt33:
    inx
    cpx.b $04
    bne CountUnlockedMembershipsLoop24
CountUnlockedMembershipsAt38:
    ply
    iny
    cpy.w #$0030
    bne CountUnlockedMembershipsLoop0F
    rts
CountUnlockedMembershipsEnd:
.ENDS

; Build a temporary 48-bit mask of groups containing any holding,
; then count those that also contain the input firm.
.BANK 4 SLOT 0
.ORG $2CC1
.SECTION "CountSharedTradeGroups" FORCE
CountSharedTradeGroups:
    pha
    stz.b $06
    stz.b $08
    stz.b $0A
    lda.w #wTradeHoldings
    sta.b tradeReadBits
    lda.w #$0A06
    sta.b tradeWriteBits
    lda.w #$0000
CountSharedTradeGroupsLoop14:
    pha
    asl a
    tax
    lda.l romGroupMembersOffsets+$2,x
    sta.b $04
    lda.l romGroupMembersOffsets,x
    tax
CountSharedTradeGroupsLoop22:
    phx
    lda.l romGroupMembers,x
    and.w #$00FF
    tay
    jsr.w TradeTestBit16
    beq CountSharedTradeGroupsAt37
    plx
    ply
    phy
    phx
    jsr.w TradeSetBit16
CountSharedTradeGroupsAt37:
    plx
    inx
    cpx.b $04
    bne CountSharedTradeGroupsLoop22
    pla
    inc a
    cmp.w #$0030
    bne CountSharedTradeGroupsLoop14
    lda.w #$0A06
    sta.b tradeReadBits
    pla
    and.w #$00FF
    sta.b $02
    stz.b $00
    ldy.w #$0000
CountSharedTradeGroupsLoop54:
    phy
    jsr.w TradeTestBit16
    beq CountSharedTradeGroupsAt7D
    pla
    pha
    asl a
    tax
    lda.l romGroupMembersOffsets+$2,x
    sta.b $04
    lda.l romGroupMembersOffsets,x
    tax
CountSharedTradeGroupsLoop69:
    lda.l romGroupMembers,x
    and.w #$00FF
    cmp.b $02
    bne CountSharedTradeGroupsAt78
    inc.b $00
    bra CountSharedTradeGroupsAt7D
CountSharedTradeGroupsAt78:
    inx
    cpx.b $04
    bne CountSharedTradeGroupsLoop69
CountSharedTradeGroupsAt7D:
    ply
    iny
    cpy.w #$0030
    bne CountSharedTradeGroupsLoop54
    rts
CountSharedTradeGroupsEnd:
.ENDS

; Temporarily remove two owner bytes from the pool. Count cyclically
; and return Y=FF if empty. Restore both bytes from the rival ID.
.BANK 4 SLOT 0
.ORG $2D46
.SECTION "PickAlternateRivalFirm" FORCE
PickAlternateRivalFirm:
    php
    rep #$30
    lda.w wTradeFirm
    jsr.w TradeRivalReference
    sep #$30
    tax
    phx
    stz.w wTradeOwners,x
    ldx.w wTradeFirm
    stz.w wTradeOwners,x
    jsr.w AdvanceTradeSeed
    and.b #$3F
    tax
    stx.b $8C
    lda.w wTradeRival
    ldy.b #$00
PickAlternateRivalFirmLoop23:
    cmp.w wTradeOwners,y
    bne PickAlternateRivalFirmAt2B
    dex
    beq PickAlternateRivalFirmAt34
PickAlternateRivalFirmAt2B:
    iny
    bne PickAlternateRivalFirmLoop23
    cpx.b $8C
    bne PickAlternateRivalFirmLoop23
    ldy.b #$FF
PickAlternateRivalFirmAt34:
    lda.w wTradeRival
    ldx.w wTradeFirm
    sta.w wTradeOwners,x
    plx
    sta.w wTradeOwners,x
    plp
    rts
PickAlternateRivalFirmEnd:
.ENDS
