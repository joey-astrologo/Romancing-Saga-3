; Round the group count up to triples, minimum nine. Start a 3 by 3
; grid using a twelve-cell text ring and a separate detail panel.
.BANK 4 SLOT 0
.ORG $82F9
.SECTION "OpenTradeGroupReport" FORCE
OpenTradeGroupReport:
    jsr.w BuildTradeGroups
    rep #$31
    lda.w wTradeGroupCount
    and.w #$00FF
    adc.w #$0002
    sta.l WRDIVL
    sep #$30
    lda.b #$03
    sta.l WRDIVB
    stz.b ledgerAfter
    stz.b ledgerRow
    stz.b ledgerRing
    stz.b ledgerHeight
    stz.b tradeTextY
    stz.b $C2
    lda.l RDDIVL
    asl a
    adc.l RDDIVL
    cmp.b #$09
    bcs OpenTradeGroupReportAt35
    lda.b #$09
OpenTradeGroupReportAt35:
    sta.b ledgerCapacity
    stz.b tradeScrollStep
    lda.b #$00
    sta.b tradeGlyphLayout
    jsr.w NextGroupPage
    rep #$30
    lda.w #$68F0
    sta.w $1820
    lda.w #$88F0
    sta.w $1824
    lda.w #$44B8
    sta.w $1828
    lda.w #$32E8
    sta.w $182A
    lda.w #$1F00
    sta.b tradePlaneLimit
    lda.w #$0108
    sta.b tradeScrollOrigin
    lda.w #$A0A0
    sta.b tradeScrollTable
    lda.w #$C7EE
    sta.l A1TL2
    sep #$30
    lda.b #$01
    sta.b $99
    lda.b #$40
    sta.b tradeScrollRange
    jsr.w InitTradeScroll
    stz.w wTradeCoinFraction
    lda.b #$50
    sta.w wTradeCoinEnd
    lda.b #$08
    sta.w $A004
    lda.b #$04
    tsb.b tradeHdma
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    lda.b #$7F
    sta.w wTradePanelBand
    lda.b #$58
    sta.w wTradePanelLines
    lda.b #$60
    tsb.b c4PendingTasks
OpenTradeGroupReportEnd:
.ENDS

; Refresh arrows and dispatch button bits.
.BANK 4 SLOT 0
.ORG $839C
.SECTION "TickGroupReport" FORCE
TickGroupReport:
    jsr.w WaitTradeFrame
    jsr.w GroupReportArrows
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
TickGroupReportLoop10:
    jsr.w NextC4Task
    beq TickGroupReport
    jsr (GroupReportButtons-10,x)
    bra TickGroupReportLoop10
TickGroupReportEnd:
.ENDS

; Check upper and lower page bounds.
.BANK 4 SLOT 0
.ORG $83CE
.SECTION "GroupReportArrows" FORCE
GroupReportArrows:
    lda.b #$02
    ldx.b ledgerCapacity
    dex
    cpx.b ledgerAfter
    rol a
    rol a
    ldx.b ledgerAfter
    cpx.b #$0C
    rol a
    sta.b $A3
    and.w $1A02
    sta.w $1A02
    lda.b $A3
    eor.b #$55
    tsb.w $1A02
    rts
GroupReportArrowsEnd:
.ENDS

; Change view and flip a tile attribute.
.BANK 4 SLOT 0
.ORG $83EC
.SECTION "ToggleGroupDetails" FORCE
ToggleGroupDetails:
    stz.b tradeRepeatTimer
    jsr.w TradeCue1810
    lda.b ledgerHeight
    eor.b #$FF
    sta.b ledgerHeight
    jsr.w FocusTradeGroup
    wai
    rep #$30
    lda.w #$3697
    sta.l VMADDL
    lda.l RDVRAML
    eor.w #$2000
    tax
    lda.w #$3697
    sta.l VMADDL
    txa
    sta.l VMDATAL
    sep #$30
    rts
ToggleGroupDetailsEnd:
.ENDS

; Clamp selection to actual count, position pointer and redraw the members.
.BANK 4 SLOT 0
.ORG $841B
.SECTION "FocusTradeGroup" FORCE
FocusTradeGroup:
    sec
    lda.b ledgerAfter
    sbc.b #$08
    clc
    adc.b ledgerRow
    cmp.w wTradeGroupCount
    bcc FocusTradeGroupAt17
    lda.w wTradeGroupCount
    sbc.b ledgerAfter
    clc
    adc.b #$08
    sta.b ledgerRow
FocusTradeGroupAt17:
    ldx.b ledgerRow
    lda.l GroupColumnX,x
    sta.b tradeSpriteX
    lda.l GroupRowY,x
    sta.b tradeSpriteY
    rep #$30
    jsr.w DrawTradeGroupMembers
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$1100
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    rts
FocusTradeGroupEnd:
.ENDS

; Move left, wrapping to the preceding row if available.
.BANK 4 SLOT 0
.ORG $8456
.SECTION "PreviousTradeGroup" FORCE
PreviousTradeGroup:
    lda.b ledgerAfter
    sec
    sbc.b #$09
    bne PreviousTradeGroupAt14
    lda.b ledgerRow
    beq PreviousTradeGroupAt13
PreviousTradeGroupLoop0B:
    dec.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusTradeGroup
PreviousTradeGroupAt13:
    rts
PreviousTradeGroupAt14:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne TradeGroupUp
    lda.b ledgerRow
    bne PreviousTradeGroupLoop0B
    inc.b ledgerRow
    inc.b ledgerRow
    stz.b tradeTextStyle
    jsr.w FocusTradeGroup
    stz.b tradeUpdate
    lda.b #$02
    sta.b tradeTextStyle
    bra ScrollTradeGroupsUp
PreviousTradeGroupEnd:
.ENDS

; Move one row or page with Y.
.BANK 4 SLOT 0
.ORG $8488
.SECTION "TradeGroupUp" FORCE
TradeGroupUp:
    lda.b ledgerAfter
    sec
    sbc.b #$09
    bne TradeGroupUpAt17
    lda.b ledgerRow
    sec
    sbc.b #$03
    bcc TradeGroupUpAt16
    sta.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusTradeGroup
TradeGroupUpAt16:
    rts
TradeGroupUpAt17:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne PreviousGroupPage
    lda.b ledgerRow
    sec
    sbc.b #$03
    bcc ScrollTradeGroupsUp
    sta.b ledgerRow
    jsr.w FocusTradeGroup
    rts
TradeGroupUpEnd:
.ENDS

; Back up twelve, render three labels and adjust ring for reverse motion.
.BANK 4 SLOT 0
.ORG $84B5
.SECTION "ScrollTradeGroupsUp" FORCE
ScrollTradeGroupsUp:
    lda.b ledgerAfter
    sec
    sbc.b #$0C
    sta.b ledgerAfter
    jsr.w WaitTradePlane
    rep #$30
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tax
    lda.l GroupPlanes+6,x
    pha
    lda.l GroupPlanes,x
    pha
    lda.w #$0003
ScrollTradeGroupsUpLoop20:
    pha
    jsr.w DrawTradeGroupCell
    pla
    dec a
    bne ScrollTradeGroupsUpLoop20
    pla
    sta.b tradePlaneOffset
    pla
    sta.b tradePlaneLimit
    sep #$30
    jsr.w WaitTradeSecondTransfer
    lda.b #$FE
    sta.b tradeScrollStep
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    lda.b ledgerAfter
    clc
    adc.b #$06
    sta.b ledgerAfter
    rep #$30
    jsr.w DrawTradeGroupMembers
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$1100
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    lda.b ledgerRing
    sec
    sbc.b #$06
    bcs ScrollTradeGroupsUpAt63
    adc.b #$0C
ScrollTradeGroupsUpAt63:
    sta.b ledgerRing
    rts
ScrollTradeGroupsUpEnd:
.ENDS

; Rewind eighteen and redraw nine.
.BANK 4 SLOT 0
.ORG $851B
.SECTION "PreviousGroupPage" FORCE
PreviousGroupPage:
    jsr.w WaitTradePlane
    lda.b ledgerAfter
    sec
    sbc.b #$12
    bcs PreviousGroupPageAt0C
    lda.b #$00
PreviousGroupPageAt0C:
    sta.b ledgerAfter
    rep #$30
    lda.w #$0009
PreviousGroupPageLoop13:
    pha
    jsr.w DrawTradeGroupCell
    pla
    dec a
    bne PreviousGroupPageLoop13
    jsr.w DrawTradeGroupMembers
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$1D00
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    jsr.w WaitTradeSecondTransfer
    lda.b #$30
    sta.b tradeScrollStep
    rts
PreviousGroupPageEnd:
.ENDS

; Move right across the actual count.
.BANK 4 SLOT 0
.ORG $8554
.SECTION "NextTradeGroup" FORCE
NextTradeGroup:
    lda.b ledgerAfter
    cmp.b ledgerCapacity
    bcc NextTradeGroupAt19
    sbc.b #$08
    clc
    adc.b ledgerRow
    cmp.w wTradeGroupCount
    bcs NextTradeGroupAt18
NextTradeGroupLoop10:
    inc.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusTradeGroup
NextTradeGroupAt18:
    rts
NextTradeGroupAt19:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne TradeGroupDown
    lda.b ledgerRow
    cmp.b #$08
    bcc NextTradeGroupLoop10
    dec.b ledgerRow
    dec.b ledgerRow
    stz.b tradeTextStyle
    jsr.w FocusTradeGroup
    stz.b tradeUpdate
    lda.b #$02
    sta.b tradeTextStyle
    bra ScrollTradeGroupsDown
NextTradeGroupEnd:
.ENDS

; Advance by three while a lower row exists.
.BANK 4 SLOT 0
.ORG $858D
.SECTION "TradeGroupDown" FORCE
TradeGroupDown:
    lda.b ledgerAfter
    cmp.b ledgerCapacity
    bcc TradeGroupDownAt1D
    sbc.b #$06
    clc
    adc.b ledgerRow
    cmp.w wTradeGroupCount
    bcs TradeGroupDownAt1C
    lda.b ledgerRow
    adc.b #$03
    sta.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusTradeGroup
TradeGroupDownAt1C:
    rts
TradeGroupDownAt1D:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne NextGroupPage
    lda.b ledgerRow
    clc
    adc.b #$03
    cmp.b #$09
    bcs ScrollTradeGroupsDown
    sta.b ledgerRow
    jsr.w FocusTradeGroup
    rts
TradeGroupDownEnd:
.ENDS

; Replace three ring cells and animate by two pixels per update.
.BANK 4 SLOT 0
.ORG $85C2
.SECTION "ScrollTradeGroupsDown" FORCE
ScrollTradeGroupsDown:
    jsr.w WaitTradePlane
    rep #$30
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tax
    lda.l GroupPlanes+6,x
    pha
    lda.l GroupPlanes,x
    pha
    lda.w #$0003
ScrollTradeGroupsDownLoop19:
    pha
    jsr.w DrawTradeGroupCell
    pla
    dec a
    bne ScrollTradeGroupsDownLoop19
    pla
    sta.b tradePlaneOffset
    pla
    sta.b tradePlaneLimit
    sep #$30
    jsr.w WaitTradeSecondTransfer
    lda.b #$02
    sta.b tradeScrollStep
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    jsr.w FocusTradeGroup
    stz.b tradeUpdate
    rep #$30
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$1100
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    rts
ScrollTradeGroupsDownEnd:
.ENDS

; Clamp the start and redraw nine choices.
.BANK 4 SLOT 0
.ORG $8611
.SECTION "NextGroupPage" FORCE
NextGroupPage:
    jsr.w WaitTradePlane
    lda.b ledgerCapacity
    sec
    sbc.b ledgerAfter
    cmp.b #$09
    bcs NextGroupPageAt13
    lda.b ledgerCapacity
    sec
    sbc.b #$09
    sta.b ledgerAfter
NextGroupPageAt13:
    rep #$30
    lda.w #$0009
NextGroupPageLoop18:
    pha
    jsr.w DrawTradeGroupCell
    pla
    dec a
    bne NextGroupPageLoop18
    sep #$30
    jsr.w FocusTradeGroup
    stz.b tradeUpdate
    rep #$30
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$1D00
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    jsr.w WaitTradeSecondTransfer
    lda.b #$30
    sta.b tradeScrollStep
    rts
NextGroupPageEnd:
.ENDS

; Clear one plane interval. Omit labels beyond count.
.BANK 4 SLOT 0
.ORG $8655
.SECTION "DrawTradeGroupCell" FORCE
DrawTradeGroupCell:
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tax
    phx
    lda.l GroupPlanes+2,x
    sec
    sbc.l GroupPlanes,x
    dec a
    dec a
    pha
    lda.l GroupPlanes,x
    clc
    adc.b tradePlaneSource
    tax
    inc a
    tay
    pla
    mvn $7E,$7E
    plx
    lda.l GroupTextBases,x
    sta.b tradeTextX
    stz.b tradeTextY
    sep #$30
    ldx.b ledgerAfter
    cpx.w wTradeGroupCount
    bcs DrawTradeGroupCellAt44
    lda.w wTradeGroupIDs,x
    rep #$31
    and.w #$00FF
    adc.w #$00BB
    jsr.w DrawTradeCaption
    sep #$30
DrawTradeGroupCellAt44:
    lda.b ledgerRing
    inc a
    cmp.b #$0C
    bcc DrawTradeGroupCellAt4D
    lda.b #$00
DrawTradeGroupCellAt4D:
    sta.b ledgerRing
    inc.b ledgerAfter
    rep #$30
    rts
DrawTradeGroupCellEnd:
.ENDS

; Clear the panel and selection mask. Resolve the group index and reject FF.
.BANK 4 SLOT 0
.ORG $86A9
.SECTION "DrawTradeGroupMembers" FORCE
DrawTradeGroupMembers:
    lda.w #$0CFE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    jsr.w ClearTradeSupport
    lda.w #$0400
    sta.b tradeTextX
    stz.b tradeTextY
    lda.w #wTradeHoldings
    sta.b tradeReadBits
    lda.b ledgerAfter
    and.w #$00FF
    sec
    sbc.w #$0009
    clc
    adc.b ledgerRow
    and.w #$00FF
    tax
    lda.w wTradeGroupIDs,x
    and.w #$00FF
    cmp.w #$0030
    bcc SumTradeMembers
    rts
DrawTradeGroupMembersEnd:
.ENDS

; Collect the two firm coefficients and print each held name. The default
; view uses FF as target to estimate the group independently.
.BANK 4 SLOT 0
.ORG $86E0
.SECTION "SumTradeMembers" FORCE
SumTradeMembers:
    pha
    asl a
    tax
    lda.l romGroupMembersOffsets+$2,x
    sta.b $8C
    stz.b $8E
    stz.b $90
    lda.w #$FFFE
    sta.b $92
    lda.l romGroupMembersOffsets,x
    tax
SumTradeMembersLoop17:
    phx
    lda.l romGroupMembers,x
    and.w #$00FF
    pha
    tay
    jsr.w TradeTestBit16
    beq SumTradeMembersAt60
    plx
    phx
    lda.w wTradeSupportMask,x
    ora.w #$0020
    sta.w wTradeSupportMask,x
    txa
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF0A85,x
    and.w #$00FF
    clc
    adc.b $8E
    sta.b $8E
    lda.l $EF0A8C,x
    and.w #$00FF
    clc
    adc.b $90
    sta.b $90
    inc.b $92
    pla
    pha
    ldx.b tradeTextX
    phx
    jsr.w DrawTradeFirmName
    clc
    pla
    adc.w #$0080
    sta.b tradeTextX
SumTradeMembersAt60:
    pla
    plx
    inx
    cpx.b $8C
    bne SumTradeMembersLoop17
    plx
    lda.b ledgerHeight
    and.w #$00FF
    bne DrawTradeBonuses
    phx
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0200
    sta.b tradeTextX
    clc
    txa
    adc.w #$00EB
    jsr.w DrawTradeCaption
    lda.w #$0000
    sta.b tradeGlyphLayout
    lda.w #$0300
    sta.b tradeTextX
    lda.w #$0132
    jsr.w DrawTradeCaption
    lda.w #$03F0
    sta.b tradeTextX
    lda.w #$00FF
    tsb.w wTradeFirm
    pla
    jsr.w EstimateSupportAmount
    lda.w #$0302
    sta.b tradeTextStyle
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    lda.w #$0002
    sta.b tradeTextStyle
    rts
SumTradeMembersEnd:
.ENDS

; Show coefficient-derived bonuses. The first requires two members.
.BANK 4 SLOT 0
.ORG $8792
.SECTION "DrawTradeBonuses" FORCE
DrawTradeBonuses:
    sep #$30
    lda.b $90
    pha
    lda.b #$0A
    sta.l WRMPYA
    lda.b $92
    bpl DrawTradeBonusesAt11
    stz.b $8E
DrawTradeBonusesAt11:
    lda.b $8E
    sta.l WRMPYB
    rep #$30
    and.w #$00FF
    beq DrawTradeBonusesAt27
    lda.l RDMPYL
    lsr a
    sec
    sbc.w #$000A
DrawTradeBonusesAt27:
    ldx.w #$0000
    txy
    jsr.w FormatTradeAmount
    lda.w #$02C0
    sta.b tradeTextX
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    sep #$30
    pla
    sta.l WRMPYB
    rep #$30
    and.w #$00FF
    beq DrawTradeBonusesAt4F
    lda.l RDMPYL
    lsr a
    lsr a
    lsr a
    lsr a
DrawTradeBonusesAt4F:
    ldx.w #$0000
    txy
    jsr.w FormatTradeAmount
    lda.w #$03C0
    sta.b tradeTextX
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    lda.w #$0021
    ldx.w #$0023
    jsr.w DrawTradeLabelRange
    rts
DrawTradeBonusesEnd:
.ENDS

; B leaves alternate view first. Otherwise unwind dispatch and restore row mode.
.BANK 4 SLOT 0
.ORG $87FD
.SECTION "CloseGroupReport" FORCE
CloseGroupReport:
    lda.b ledgerHeight
    beq CloseGroupReportAt07
    brl ToggleGroupDetails
CloseGroupReportAt07:
    pla
    pla
    lda.b #$1F
    sta.w wTradePanelBand
    lda.b #$10
    sta.w wTradePanelLines
    stz.b $99
    lda.b #$02
    sta.b tradeGlyphLayout
    rts
CloseGroupReportEnd:
.ENDS
