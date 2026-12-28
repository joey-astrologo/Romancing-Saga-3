; Load location portrait, draw current cash and the amount labels.
.BANK 4 SLOT 0
.ORG $A5B7
.SECTION "DrawTradeMarketHeader" FORCE
DrawTradeMarketHeader:
    rep #$30
    lda.w wTradeLocation
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l $EF0882,x
    and.w #$00FF
    pha
    ldy.w #$000D
    jsr.w CopyTradePortraitPalette
    plx
    lda.w #$0001
    ldy.w #$4080
    jsr.w BuildTradePortrait
    lda.w #$0080
    tsb.b c4PendingTasks
    lda.w #$4000
    sta.b tradeSource
    lda.w #$6000
    sta.b tradeDestination
    lda.w #$0800
    sta.b tradeLength
    sep #$30
    lda.b #$03
    sta.b tradeTransfer
    rep #$30
    lda.w #$03FE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0320
    sta.b tradeTextX
    ldx.w #PrintMarketCashSlot
    jsr.w RightAlignTradeText
    lda.w #$032A
    sta.b tradeTextX
    lda.w #$0136
    jsr.w DrawTradeCaption
    lda.w #$0360
    sta.b tradeTextX
    lda.w #$0139
    jsr.w DrawTradeCaption
    lda.w #$0388
    sta.b tradeTextX
    lda.w #$013A
    jsr.w DrawTradeCaption
    lda.w #$03D8
    sta.b tradeTextX
    lda.w #$013B
    jsr.w DrawTradeCaption
    jsr.w DrawTradeMarketHint
    sep #$30
    rts
DrawTradeMarketHeaderEnd:
.ENDS

; Replace the lower strip with caption 134.
.BANK 4 SLOT 0
.ORG $A644
.SECTION "DrawTradeMarketHint" FORCE
DrawTradeMarketHint:
    lda.w #$01FE
    ldx.w #$3100
    ldy.w #$3101
    mvn $7E,$7E
    lda.w #$0880
    sta.b tradeTextX
    lda.w #$0134
    jsr.w DrawTradeCaption
    rts
DrawTradeMarketHintEnd:
.ENDS

; Draw the reference firm and area, count, rank or missing marker,
; net value and owner caption.
.BANK 4 SLOT 0
.ORG $A65C
.SECTION "DrawRivalTerms" FORCE
DrawRivalTerms:
    lda.w #$0DFE
    ldx.w #$3100
    ldy.w #$3101
    mvn $7E,$7E
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0880
    sta.b tradeTextX
    lda.w #$0135
    jsr.w DrawTradeCaption
    lda.w #$0918
    sta.b tradeTextX
    lda.w #$0137
    jsr.w DrawTradeCaption
    lda.w #$093C
    sta.b tradeTextX
    lda.w #$0138
    jsr.w DrawTradeCaption
    lda.w #$0980
    sta.b tradeTextX
    lda.w #$0130
    jsr.w DrawTradeCaption
    lda.w wTradeFirm
    jsr.w TradeRivalReference
    jsr.w DrawTradeFirmName
    lda.w #$0000
    sta.b tradeGlyphLayout
    lda.w #$0AFF
    sta.b tradeTextX
    ldx.w #PrintMarketAreaSlot
    jsr.w RightAlignTradeText
    lda.w #$0B00
    sta.b tradeTextX
    lda.w #$012D
    jsr.w DrawTradeCaption
    jsr.w CountTradeRivalFirms
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    lda.w #$0B80
    sta.b tradeTextX
    lda.w #$013C
    jsr.w DrawTradeCaption
    lda.w wTradeFirm
    jsr.w FindTradeRank
    cpx.w #$0800
    bcs DrawRivalTermsAt8F
    txa
    lsr a
    lsr a
    lsr a
    inc a
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    bra DrawRivalTermsAt95
DrawRivalTermsAt8F:
    lda.w #$0038
    jsr.w DrawTradeCaption
DrawRivalTermsAt95:
    lda.w #$0037
    jsr.w DrawTradeCaption
    lda.w #$0302
    sta.b tradeTextStyle
    lda.w #$0C80
    sta.b tradeTextX
    lda.w wTradeFirm
    jsr.w ComputeTradeValue
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    lda.w #$0002
    sta.b tradeTextStyle
    lda.w #$0002
    sta.b tradeGlyphLayout
    clc
    lda.w wTradeRival
    and.w #$00FF
    adc.w #$0163
    jsr.w DrawTradeCaption
    rts
DrawRivalTermsEnd:
.ENDS

; Player cash as a signed value.
.BANK 4 SLOT 0
.ORG $A727
.SECTION "PrintMarketCash" FORCE
PrintMarketCash:
    lda.w #$012A
    jsr.w DrawTradeCaption
    lda.w wTradeCash
    ldx.w wTradeCashMiddle
    ldy.w wTradeCashHigh
    jsr.w DrawTradeSignedValue
    rts
PrintMarketCashEnd:
.ENDS

; Reference firm name and caption indicating whether it matches the target.
.BANK 4 SLOT 0
.ORG $A73C
.SECTION "PrintMarketOwner" FORCE
PrintMarketOwner:
    lda.w wTradeFirm
    jsr.w TradeRivalReference
    pha
    jsr.w DrawTradeFirmName
    pla
    sep #$20
    ldx.w #$012E
    cmp.w wTradeFirm
    bne PrintMarketOwnerAt16
    inx
PrintMarketOwnerAt16:
    rep #$30
    txa
    jsr.w DrawTradeCaption
    rts
PrintMarketOwnerEnd:
.ENDS

; Resolve reference firm area and use its short name ID.
.BANK 4 SLOT 0
.ORG $A75B
.SECTION "PrintMarketArea" FORCE
PrintMarketArea:
    lda.w #$0128
    jsr.w DrawTradeCaption
    lda.w wTradeFirm
    jsr.w TradeRivalReference
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$2,x
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l romTradeAreas+$4,x
    and.w #$00FF
    jsr.w DrawTradeName10
    rts
PrintMarketAreaEnd:
.ENDS

; Reset display tasks and restore the partner portrait.
.BANK 4 SLOT 0
.ORG $A783
.SECTION "RestoreTradeDashboard" FORCE
RestoreTradeDashboard:
    lda.b #$60
    trb.b c4PendingTasks
    lda.b #$69
    sta.w wTradeOamHigh
    stz.b $A3
    lda.b #$55
    sta.w $1A02
    stz.b $9D
    lda.b #$04
    trb.b tradeHdma
    wai
    lda.b #$02
    sta.l BG12NBA
    lda.b #$7F
    sta.w wTradePanelBand
    lda.b #$50
    sta.w wTradePanelLines
    stz.b $99
    lda.b #$00
    sta.b $CF
    lda.b #$02
    sta.b tradeGlyphLayout
    rep #$30
    lda.w wTradePartner
    ldy.w #$000D
    jsr.w CopyTradePortraitPalette
    lda.w #$0001
    ldx.w wTradePartner
    ldy.w #$4080
    jsr.w BuildTradePortrait
    lda.w #$4000
    sta.b tradeSource
    lda.w #$6000
    sta.b tradeDestination
    lda.w #$0800
    sta.b tradeLength
    lda.w #$0080
    tsb.b c4PendingTasks
    sep #$30
    lda.b #$03
    sta.b tradeTransfer
    jsr.w WaitTradeTransfer
RestoreTradeDashboardEnd:
.ENDS

; Drop the inner return word and hide the markers.
.BANK 4 SLOT 0
.ORG $A7E8
.SECTION "LeaveTargetMenu" FORCE
LeaveTargetMenu:
    pla
    pla
    lda.b #$55
    sta.w $1A01
    rts
LeaveTargetMenuEnd:
.ENDS
