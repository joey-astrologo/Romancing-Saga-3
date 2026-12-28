; Draw two responses. Initialize the first palette and submit six tile words.
.BANK 4 SLOT 0
.ORG $B83F
.SECTION "AskTradeExit" FORCE
AskTradeExit:
    rep #$30
    jsr.w WaitTradePlane
    jsr.w ClearTradeExitPanel
    lda.w #$0200
    sta.b tradeTextX
    stz.b tradeTextY
    lda.w #$0142
    jsr.w DrawTradeCaption
    lda.w #$0360
    sta.b tradeTextX
    lda.w #$0137
    jsr.w DrawTradeCaption
    lda.w #$0390
    sta.b tradeTextX
    lda.w #$0138
    jsr.w DrawTradeCaption
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    ldx.w #$0003
    ldy.w #$000C
AskTradeExitLoop3B:
    dey
    dey
    lda.w $611C,y
    and.w #$E3FF
    sta.w $611C,y
    dex
    bne AskTradeExitLoop3B
    ldx.w #$0003
AskTradeExitLoop4C:
    dey
    dey
    lda.w $611C,y
    and.w #$E3FF
    ora.w #$0C00
    sta.w $611C,y
    dex
    bne AskTradeExitLoop4C
    lda.w #$611C
    sta.b tradeSource
    lda.w #$348E
    sta.b tradeDestination
    lda.w #$000C
    sta.b tradeLength
    lda.w #$0001
    tsb.b tradeUpdate
    lda.w #$0003
    tsb.b tradeTransfer
    jsr.w WaitTradePlane
    jsr.w WaitTradeTransfer
AskTradeExitEnd:
.ENDS

; A checks palette bits, B declines and horizontal inputs swap the palettes.
.BANK 4 SLOT 0
.ORG $B8BB
.SECTION "ReadTradeExitChoice" FORCE
ReadTradeExitChoice:
    lda.w #$8380
    jsr.w WaitTradeButtons
    bit.w #$0080
    beq ReadTradeExitChoiceAt15
    lda.w $611C
    and.w #$1C00
    beq DeclineTradeExit
    bra LeaveTradeFromThirdTab
ReadTradeExitChoiceAt15:
    bit.w #$8000
    bne DeclineTradeExit
    jsr.w TradeCue1810
    ldx.w #$0006
    ldy.w #$000C
ReadTradeExitChoiceLoop23:
    dey
    dey
    lda.w $611C,y
    eor.w #$0C00
    sta.w $611C,y
    dex
    bne ReadTradeExitChoiceLoop23
    lda.w #$611C
    sta.b tradeSource
    lda.w #$348E
    sta.b tradeDestination
    lda.w #$000C
    sta.b tradeLength
    lda.w #$0003
    tsb.b tradeTransfer
    jsr.w WaitTradeTransfer
    bra ReadTradeExitChoice
ReadTradeExitChoiceEnd:
.ENDS

; Pull four return words. After a delay set the field result to FF
; and rejoin the common fade with the caller context still stacked.
.BANK 4 SLOT 0
.ORG $B905
.SECTION "LeaveTradeFromThirdTab" FORCE
LeaveTradeFromThirdTab:
    jsr.w TradeCue1804
    pla
    pla
    pla
    pla
    sep #$30
    lda.b #$1E
    jsr.w WaitTradeFrames
    lda.b #$FF
    sta.w wTradeRequest
    brl FadeAndRestoreTrade
LeaveTradeFromThirdTabEnd:
.ENDS

; Redraw the third tab labels.
.BANK 4 SLOT 0
.ORG $B91B
.SECTION "DeclineTradeExit" FORCE
DeclineTradeExit:
    jsr.w TradeCue1802
    jsr.w ClearTradeExitPanel
    lda.w #$0019
    ldx.w #$001D
    jsr.w DrawTradeLabelRange
    lda.w #$0480
    sta.b tradeTextX
    stz.b tradeTextY
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    rts
DeclineTradeExitEnd:
.ENDS

; Reset the exit strip.
.BANK 4 SLOT 0
.ORG $B945
.SECTION "ClearTradeExitPanel" FORCE
ClearTradeExitPanel:
    lda.w #$03FE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    rts
ClearTradeExitPanelEnd:
.ENDS

; Read a pair of EF:28E0 offsets for the area's partner list.
; Save the existing portrait sprite before previewing.
.BANK 4 SLOT 0
.ORG $B952
.SECTION "SelectTradePartner" FORCE
SelectTradePartner:
    lda.w wTradeLocation
    asl a
    asl a
    tax
    lda.l $EF0883,x
    tax
    lda.l $EF28E0,x
    sta.b partnerFirst
    sec
    lda.l $EF28E1,x
    sbc.l $EF28E0,x
    sta.b partnerCount
    stz.b $21
    stz.b $23
    stz.b partnerIndex
    stz.b $25
    lda.b partnerCount
    cmp.b #$02
    bcc SelectTradePartnerAt2E
    lda.b #$50
    sta.b $A3
SelectTradePartnerAt2E:
    rep #$30
    lda.w #$72E6
    sta.w $182A
    lda.w #$3C90
    sta.w $1828
    lda.w #$3CB0
    sta.w $182C
    lda.w $180C
    pha
    lda.w $180E
    pha
    lda.w #$309C
    sta.w $180C
    lda.w #$2C08
    sta.w $180E
    jsr.w WaitTradePlane
    jsr.w ClearTradePartnerPanel
    lda.w #$0200
    sta.b tradeTextX
    stz.b tradeTextY
    lda.w #$0143
    jsr.w DrawTradeCaption
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w WaitTradePlane
SelectTradePartnerEnd:
.ENDS

; Build a third portrait. Cycle the local index, suppressing movement cues
; for a one-entry list. Cancel skips the partner write.
.BANK 4 SLOT 0
.ORG $B9CD
.SECTION "PreviewTradePartner" FORCE
PreviewTradePartner:
    clc
    lda.b partnerFirst
    adc.b partnerIndex
    tax
    lda.l $EF27E0,x
    pha
    ldy.w #$000E
    jsr.w CopyTradePortraitPalette
    plx
    lda.w #$0001
    ldy.w #$4100
    jsr.w BuildTradePortrait
    lda.w #$4000
    sta.b tradeSource
    lda.w #$6000
    sta.b tradeDestination
    lda.w #$0800
    sta.b tradeLength
    lda.w #$0003
    tsb.b tradeTransfer
    lda.w #$0080
    tsb.b c4PendingTasks
    jsr.w WaitTradeTransfer
    lda.w #$55A9
    sta.w wTradeOamHigh
    lda.w #$8380
    jsr.w WaitTradeButtons
    bit.w #$0080
    bne AcceptTradePartner
    bit.w #$8000
    bne PreviewTradePartnerAt79
    bit.w #$0100
    bne PreviewTradePartnerAt64
    lda.b partnerIndex
    bne PreviewTradePartnerAt58
    lda.b partnerCount
PreviewTradePartnerAt58:
    dec a
    cmp.b partnerIndex
    beq PreviewTradePartnerAt62
    sta.b partnerIndex
    jsr.w TradeCue1810
PreviewTradePartnerAt62:
    bra PreviewTradePartner
PreviewTradePartnerAt64:
    lda.b partnerIndex
    inc a
    cmp.b partnerCount
    bcc PreviewTradePartnerAt6E
    lda.w #$0000
PreviewTradePartnerAt6E:
    cmp.b partnerIndex
    beq PreviewTradePartnerAt77
    sta.b partnerIndex
    jsr.w TradeCue1810
PreviewTradePartnerAt77:
    bra PreviewTradePartner
PreviewTradePartnerAt79:
    jsr.w TradeCue1802
    bra RestorePartnerPanel
PreviewTradePartnerEnd:
.ENDS

; Store only the selected low byte at FA96 and replace the second portrait.
.BANK 4 SLOT 0
.ORG $BA4B
.SECTION "AcceptTradePartner" FORCE
AcceptTradePartner:
    jsr.w TradeCue1804
    lda.w #$00FF
    trb.w wTradePartner
    clc
    lda.b partnerFirst
    adc.b partnerIndex
    tax
    lda.l $EF27E0,x
    and.w #$00FF
    tsb.w wTradePartner
    pha
    ldy.w #$000D
    jsr.w CopyTradePortraitPalette
    plx
    lda.w #$0001
    ldy.w #$4080
    jsr.w BuildTradePortrait
    lda.w #$4000
    sta.b tradeSource
    lda.w #$6000
    sta.b tradeDestination
    lda.w #$0800
    sta.b tradeLength
    lda.w #$0003
    tsb.b tradeTransfer
    lda.w #$0080
    tsb.b c4PendingTasks
    jsr.w WaitTradeTransfer
AcceptTradePartnerEnd:
.ENDS

; Restore sprite, clear the strip and draw the labels.
.BANK 4 SLOT 0
.ORG $BA91
.SECTION "RestorePartnerPanel" FORCE
RestorePartnerPanel:
    lda.w #$5569
    sta.w wTradeOamHigh
    pla
    sta.w $180E
    pla
    sta.w $180C
    jsr.w ClearTradePartnerPanel
    lda.w #$0019
    ldx.w #$001D
    jsr.w DrawTradeLabelRange
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    rts
RestorePartnerPanelEnd:
.ENDS

; Clear one 1024-byte strip by forward replication.
.BANK 4 SLOT 0
.ORG $BABF
.SECTION "ClearTradePartnerPanel" FORCE
ClearTradePartnerPanel:
    lda.w #$03FE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    rts
ClearTradePartnerPanelEnd:
.ENDS
