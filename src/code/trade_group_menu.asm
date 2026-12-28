; Restore group position and shared template.
.BANK 4 SLOT 0
.ORG $60B7
.SECTION "InitGroupGrid" FORCE
InitGroupGrid:
    rep #$30
    lda.w #$013F
    ldx.w #$7BC0
    ldy.w #$A873
    mvn $7E,$7E
    lda.w wTradeGroupCapacity
    sta.b gridCapacity
    lda.w wTradeGroupPosition
    sta.b gridColumn
    sep #$30
    stz.b gridMask
    rts
InitGroupGridEnd:
.ENDS

; Refresh detail and upload list.
.BANK 4 SLOT 0
.ORG $60D4
.SECTION "OpenGroupGrid" FORCE
OpenGroupGrid:
    jsr.w PreviewGroupBid
    rep #$30
    lda.w #$0800
    sta.b tradePlaneOffset
    lda.w #$1C00
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    sta.b gridUpload
    rts
OpenGroupGridEnd:
.ENDS

; Color by risk across selected members. Caption BB plus group ID.
.BANK 4 SLOT 0
.ORG $60EC
.SECTION "DrawGroupGrid" FORCE
DrawGroupGrid:
    ldx.b gridCell
    lda.l TradeFirmCells+4,x
    sta.b tradePlaneOffset
    lda.l TradeFirmCells+5,x
    sta.b $D1
    stz.b tradeUpdate
DrawGroupGridLoop10:
    phy
    ldx.b gridCell
    rep #$30
    lda.b tradePlaneOffset
    sta.b gridFirstPlane
    lda.l TradeFirmCells,x
    sta.b tradeTextX
    lda.l TradeFirmCells+2,x
    sta.b tradeTextY
    lda.l TradeFirmCells+4,x
    sta.b gridLastPlane
    tax
    ldy.w #$0100
DrawGroupGridLoop2F:
    stz.w wTradePixels,x
    inx
    inx
    dey
    dey
    bne DrawGroupGridLoop2F
    lda.b gridCell
    and.w #$00FF
    tax
    lda.l TradeFirmCells+6,x
    tax
    sep #$30
    lda.b gridAfter
    sta.b gridIndex
    tay
    lda.w wTradeGroupIDs,y
    bmi DrawGroupGridAt7F
    rep #$30
    and.w #$00FF
    pha
    phx
    ldy.w #$FFFF
    jsr.w SelectTradeSupport
    jsr.w EstimateSupportRisk
    sep #$20
    plx
    ply
    jsr.w ColorTradeCell
    jsr.w ClearTradeSupport
    lda.b #$00
    xba
    lda.b gridAfter
    tay
    rep #$31
    lda.w wTradeGroupIDs,y
    and.w #$00FF
    adc.w #$00BB
    jsr.w DrawTradeCaption
    sep #$20
DrawGroupGridAt7F:
    clc
    lda.b #$08
    adc.b gridCell
    cmp.b #$60
    bcc DrawGroupGridAt8A
    lda.b #$00
DrawGroupGridAt8A:
    sta.b gridCell
    inc.b gridAfter
    rep #$30
    lda.b gridFirstPlane
    sta.b tradePlaneOffset
    clc
    lda.w #$0100
    adc.b gridLastPlane
    sta.b tradePlaneLimit
    sep #$30
    ply
    dey
    beq DrawGroupGridAtA5
    brl DrawGroupGridLoop10
DrawGroupGridAtA5:
    lda.b gridUpload
    sta.b tradeUpdate
    rts
DrawGroupGridEnd:
.ENDS

; Refresh only if enabled.
.BANK 4 SLOT 0
.ORG $6196
.SECTION "UpdateGroupGrid" FORCE
UpdateGroupGrid:
    lda.b gridUpload
    bne PreviewGroupBid
    rts
UpdateGroupGridEnd:
.ENDS

; Compute support across held firms in the group, clear the selection
; and show both amount and name.
.BANK 4 SLOT 0
.ORG $619B
.SECTION "PreviewGroupBid" FORCE
PreviewGroupBid:
    lda.b tradeUpdate
    bne PreviewGroupBid
    lda.b gridRow
    asl a
    adc.b gridRow
    adc.b gridColumn
    clc
    adc.b gridAfter
    clc
    adc.b #$F7
    sta.b gridIndex
    rep #$30
    lda.b gridIndex
    and.w #$00FF
    tax
    lda.w wTradeGroupIDs,x
    and.w #$00FF
    pha
    ldy.w #$FFFF
    jsr.w SelectTradeSupport
    pla
    jsr.w EstimateSupportAmount
    jsr.w ClearTradeSupport
    ldx.w #$0100
PreviewGroupBidLoop32:
    dex
    dex
    stz.w $3A00,x
    bne PreviewGroupBidLoop32
    jsr.w ShowTradeEstimate
    lda.b gridIndex
    and.w #$00FF
    tax
    lda.w wTradeGroupIDs,x
    bit.w #$0080
    bne PreviewGroupBidAt5D
    ldx.w #$0100
    stx.b tradeTextX
    ldx.w #$0060
    stx.b tradeTextY
    and.w #$00FF
    adc.w #$00BB
    jsr.w DrawTradeCaption
PreviewGroupBidAt5D:
    lda.w #$1A00
    sta.b tradePlaneOffset
    lda.w #$1C00
    sta.b tradePlaneLimit
    sep #$30
    lda.b gridUpload
    sta.b tradeUpdate
    jsr.w TradeCue1810
    rts
PreviewGroupBidEnd:
.ENDS

; Reject empty or zero bids. Replace the list with group members, wait for
; A or B, then apply the bid or restore the list with result 1.
.BANK 4 SLOT 0
.ORG $620C
.SECTION "CommitGroupBid" FORCE
CommitGroupBid:
    rep #$30
    lda.b gridIndex
    and.w #$00FF
    tax
    lda.w wTradeGroupIDs,x
    bit.w #$0080
    beq CommitGroupBidAt16
CommitGroupBidLoop10:
    sep #$30
    jsr.w ClearTradeSupport
    rts
CommitGroupBidAt16:
    rep #$30
    pha
    ldy.w #$FFFF
    jsr.w SelectTradeSupport
    pla
    and.w #$00FF
    jsr.w EstimateSupportAmount
    lda.b marketWork
    ora.b marketWorkMid
    ora.b marketWorkHigh
    ora.b marketWorkTop
    beq CommitGroupBidLoop10
    sep #$30
    stz.b $A3
    lda.b #$55
    sta.w $1A02
    lda.b #$04
    trb.b c4PendingTasks
    ldy.b #$09
    jsr.w DrawSupportMembers
    rep #$30
    lda.w #$0800
    sta.b tradePlaneOffset
    lda.w #$1400
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$20
    sta.b tradeSpriteX
    lda.b #$90
    sta.b tradeSpriteY
    lda.b #$04
    tsb.b c4PendingTasks
    lda.b #$D0
    sta.b gridStep
    lda.b #$01
    sta.b tradeUpdate
    jsr.w TradeCue1810
    rep #$30
    lda.w #$8080
    jsr.w WaitTradeButtons
    bit.w #$8000
    bne CommitGroupBidAtA8
    lda.w #$0A3C
    jsr.w EnqueueTradeNotice
    stz.w wTradeLossMask
    lda.b gridIndex
    and.w #$00FF
    tax
    lda.w wTradeGroupIDs,x
    and.w #$00FF
    jsr.w ApplySupportLosses
    sep #$30
    ldx.b gridIndex
    lda.w wTradeGroupIDs,x
    sta.w wTradeTacticTwo
    lda.b #$FF
    sta.b tradeDone
    lda.b #$08
    sta.b gridMenu
    lda.b #$20
    trb.b c4PendingTasks
    lda.b #$55
    sta.w wTradeOamHigh
    rts
CommitGroupBidAtA8:
    sep #$30
    jsr.w ClearTradeSupport
    stz.b tradeRepeatTimer
    lda.b #$01
    sta.b tradeDone
    rts
CommitGroupBidEnd:
.ENDS

; Retain list start and cursor.
.BANK 4 SLOT 0
.ORG $62C0
.SECTION "SaveGroupGrid" FORCE
SaveGroupGrid:
    rep #$30
    lda.b gridCapacity
    sta.w wTradeGroupCapacity
    lda.b gridColumn
    sta.w wTradeGroupPosition
    sep #$30
    rts
SaveGroupGridEnd:
.ENDS

; Scan the selection bits and color each name by risk with threshold 32.
; The first nine entries replace the normal grid temporarily.
.BANK 4 SLOT 0
.ORG $62CF
.SECTION "DrawSupportMembers" FORCE
DrawSupportMembers:
    lda.b gridAfter
    pha
    stz.b gridAfter
    ldx.b gridCell
    lda.l TradeFirmCells+4,x
    sta.b tradePlaneOffset
    lda.l TradeFirmCells+5,x
    sta.b $D1
    stz.b tradeUpdate
DrawSupportMembersLoop15:
    phy
    ldx.b gridCell
    rep #$30
    lda.b tradePlaneOffset
    sta.b gridFirstPlane
    lda.l TradeFirmCells,x
    sta.b tradeTextX
    lda.l TradeFirmCells+2,x
    sta.b tradeTextY
    lda.l TradeFirmCells+4,x
    sta.b gridLastPlane
    tax
    ldy.w #$0100
DrawSupportMembersLoop34:
    stz.w wTradePixels,x
    inx
    inx
    dey
    dey
    bne DrawSupportMembersLoop34
    lda.b gridAfter
    and.w #$00FF
    tay
    cpy.w #$00FF
    beq DrawSupportMembersAt56
DrawSupportMembersLoop48:
    lda.w wTradeSupportMask,y
    bit.w #$0020
    bne DrawSupportMembersAt56
    iny
    cpy.w #$00FF
    bne DrawSupportMembersLoop48
DrawSupportMembersAt56:
    tya
    sta.b $8C
    lda.b gridAfter
    and.w #$FF00
    ora.b $8C
    sta.b gridAfter
    lda.b gridCell
    and.w #$00FF
    tax
    lda.l TradeFirmCells+6,x
    tax
    sep #$20
    phy
    lda.w wTradeFirmFlags,y
    ldy.w #$0000
    cmp.b #$01
    bcc DrawSupportMembersAt8A
    iny
    cmp.b #$20
    bcc DrawSupportMembersAt8A
    iny
    cmp.b #$40
    bcc DrawSupportMembersAt8A
    iny
    cmp.b #$80
    bcc DrawSupportMembersAt8A
    iny
DrawSupportMembersAt8A:
    tya
    asl a
    asl a
    sta.b $8C
    ldy.w #$0008
DrawSupportMembersLoop92:
    inx
    inx
    lda.b #$E3
    and.w wTradeCellColor,x
    ora.b $8C
    sta.w wTradeCellColor,x
    dey
    bne DrawSupportMembersLoop92
    ply
    tya
    jsr.w DrawTradeFirmName
    clc
    lda.b #$08
    adc.b gridCell
    cmp.b #$60
    bcc DrawSupportMembersAtB1
    lda.b #$00
DrawSupportMembersAtB1:
    sta.b gridCell
    lda.b gridAfter
    cmp.b #$FF
    beq DrawSupportMembersAtBA
    inc a
DrawSupportMembersAtBA:
    sta.b gridAfter
    rep #$20
    lda.b gridFirstPlane
    sta.b tradePlaneOffset
    clc
    lda.w #$0100
    adc.b gridLastPlane
    sta.b tradePlaneLimit
    sep #$30
    ply
    dey
    beq DrawSupportMembersAtD3
    brl DrawSupportMembersLoop15
DrawSupportMembersAtD3:
    lda.b gridUpload
    sta.b tradeUpdate
    lda.b #$02
    sta.b gridMenu
    pla
    clc
    adc.b #$09
    sta.b gridAfter
    rts
DrawSupportMembersEnd:
.ENDS

; Select a palette with thresholds 1, 26, 64 and 128. Rewrite only
; bits 2..4 of eight tile attribute bytes.
.BANK 4 SLOT 0
.ORG $63B1
.SECTION "ColorTradeCell" FORCE
ColorTradeCell:
    ldy.w #$0000
    cmp.b #$01
    bcc ColorTradeCellAt17
    iny
    cmp.b #$1A
    bcc ColorTradeCellAt17
    iny
    cmp.b #$40
    bcc ColorTradeCellAt17
    iny
    cmp.b #$80
    bcc ColorTradeCellAt17
    iny
ColorTradeCellAt17:
    tya
    asl a
    asl a
    sta.b $8C
    ldy.w #$0008
ColorTradeCellLoop1F:
    inx
    inx
    lda.b #$E3
    and.w wTradeCellColor,x
    ora.b $8C
    sta.w wTradeCellColor,x
    dey
    bne ColorTradeCellLoop1F
    rts
ColorTradeCellEnd:
.ENDS

; Keep eight significant bits of packed amount, restore its scale and
; right align in the last strip.
.BANK 4 SLOT 0
.ORG $63E0
.SECTION "ShowTradeEstimate" FORCE
ShowTradeEstimate:
    lda.w #$0A00
    ldx.w #$0008
    ldy.w #$0040
    jsr.w NormalizeTradeValue
    ldx.b $90
    lda.b $8F
    and.w #$00FF
    sta.b marketWork
    stz.b marketWorkMid
    stz.b marketWorkHigh
    stz.b marketWorkTop
    txa
    xba
    ora.w #$0008
    ldx.w #$0A00
    txy
    jsr.w ShiftTradeBytes
    ldx.w #$0100
ShowTradeEstimateLoop2A:
    dex
    dex
    stz.w $3B00,x
    bne ShowTradeEstimateLoop2A
    lda.w #$0200
    sta.b tradeTextX
    lda.w #$0060
    sta.b tradeTextY
    ldx.w #DrawTradeEstimateSlot
    jsr.w RightAlignTradeText
    rts
ShowTradeEstimateEnd:
.ENDS

; Preserve all words across grouped printing with mode 0108.
.BANK 4 SLOT 0
.ORG $6424
.SECTION "DrawTradeEstimate" FORCE
DrawTradeEstimate:
    lda.b marketWork
    pha
    lda.b marketWorkMid
    pha
    lda.b marketWorkHigh
    pha
    lda.b marketWorkTop
    pha
    lda.w #$0108
    ldx.w #$0A00
    jsr.w DrawTradeAmount
    pla
    sta.b marketWorkTop
    pla
    sta.b marketWorkHigh
    pla
    sta.b marketWorkMid
    pla
    sta.b marketWork
    rts
DrawTradeEstimateEnd:
.ENDS
