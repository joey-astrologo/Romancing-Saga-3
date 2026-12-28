; Use the individual firm weight. Save the binary target and packed unit,
; then render the target, income, product outputs and owner.
.BANK 4 SLOT 0
.ORG $ABED
.SECTION "DrawChallengedFirm" FORCE
DrawChallengedFirm:
    lda.w wTradeFirm
    jsr.w ScaleFirmWeight
    ldx.w #$0A00
    ldy.w #$0004
    jsr.w ParseTradeAmount
    lda.b marketWork
    sta.w wTradeTargetValue
    lda.b marketWorkMid
    sta.w wTradeTargetMid
    lda.b marketWorkHigh
    sta.w wTradeTargetHigh
    lda.b marketWork
    ldx.b marketWorkMid
    ldy.b marketWorkHigh
    jsr.w FormatTradeAmount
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
    sec
    sbc.w #$0004
    and.w #$00FF
    xba
    ora.w #$0008
    ldx.w #$0A00
    ldy.w #$0B0C
    jsr.w ShiftTradeBytes
    lda.w #$0000
    sta.b tradeGlyphLayout
    lda.w #$0302
    sta.b tradeTextStyle
    lda.w #$0500
    sta.b tradeTextX
    stz.b tradeTextY
    lda.w wTradeTargetValue
    ldx.w wTradeTargetMid
    ldy.w wTradeTargetHigh
    jsr.w FormatTradeAmount
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    sep #$30
    lda.b #$06
    sta.l WRMPYA
    lda.w wTradeFirm
    sta.l WRMPYB
    rep #$30
    lda.w #$0580
    sta.b tradeTextX
    lda.l RDMPYL
    tay
    lda.w wTradeFirmValues,y
    sta.b marketWork
    lda.w wTradeFirmValuesMid,y
    sta.b marketWorkMid
    lda.w wTradeFirmValuesHigh,y
    sta.b marketWorkHigh
    ldx.w #DrawSavedTradeValueSlot
    jsr.w RightAlignTradeText
    lda.w #$0002
    sta.b tradeTextStyle
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$013B
    jsr.w DrawTradeCaption
    lda.w #$00FF
    trb.b defensePrintedProduct
    lda.w wTradeFirm
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    ldy.w #$0004
DrawChallengedFirmLoopCC:
    lda.w wTradeOutput,x
    beq DrawChallengedFirmAt110
    phy
    phx
    lda.b defensePrintedProduct
    and.w #$00FF
    beq DrawChallengedFirmAtE0
    lda.w #$0033
    jsr.w DrawTradeCaption
DrawChallengedFirmAtE0:
    plx
    phx
    lda.l $EF3C80,x
    jsr.w ResolveProductID
    clc
    adc.w #$0182
    jsr.w DrawTradeCaption
    pla
    pha
    clc
    adc.w #$BA00
    ldx.w #$0001
    ldy.w #$0010
    jsr.w NormalizeTradeValue
    lda.b $90
    inc a
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    lda.w #$0001
    tsb.b defensePrintedProduct
    plx
    ply
DrawChallengedFirmAt110:
    inx
    inx
    dey
    bne DrawChallengedFirmLoopCC
    lda.w #$0700
    sta.b tradeTextX
    lda.w wTradeFirm
    jsr.w DrawTradeFirmName
    lda.w #$0880
    sta.b tradeTextX
    ldx.w #PrintDefendingPlayerSlot
    jsr.w RightAlignTradeText
    rts
DrawChallengedFirmEnd:
.ENDS

; Prepare player, partner, rival and target sheets. Upload them together
; and draw headings, rival data and firm details.
.BANK 4 SLOT 0
.ORG $AD19
.SECTION "LoadChallengePortraits" FORCE
LoadChallengePortraits:
    rep #$30
    lda.w $F001
    ldy.w #$000C
    jsr.w CopyTradePortraitPalette
    lda.w #$0001
    ldx.w $F001
    ldy.w #$4000
    jsr.w BuildTradePortrait
    lda.w wTradePartner
    and.w #$00FF
    pha
    ldy.w #$000D
    jsr.w CopyTradePortraitPalette
    plx
    lda.w #$0001
    ldy.w #$4080
    jsr.w BuildTradePortrait
    lda.w wTradeFirm
    jsr.w TradeOwnerAttribute
    pha
    ldy.w #$000E
    jsr.w CopyTradePortraitPalette
    plx
    lda.w #$0001
    ldy.w #$4100
    jsr.w BuildTradePortrait
    lda.w wTradeFirm
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$1,x
    pha
    ldy.w #$000F
    jsr.w CopyTradePortraitPalette
    plx
    lda.w #$0001
    ldy.w #$4180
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
    rep #$30
    lda.w #$1AFE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0320
    sta.b tradeTextX
    stz.b tradeTextY
    ldx.w #PrintChallengeCashSlot
    jsr.w RightAlignTradeText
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
    jsr.w DrawChallengerStats
    jsr.w DrawChallengedFirm
    sep #$30
    rts
LoadChallengePortraitsEnd:
.ENDS

; Resolve reference, area, count, rank and value for the attacker.
.BANK 4 SLOT 0
.ORG $ADE1
.SECTION "DrawChallengerStats" FORCE
DrawChallengerStats:
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0880
    sta.b tradeTextX
    lda.w wTradeFirm
    jsr.w DrawTradeFirmName
    lda.w #$003D
    jsr.w DrawTradeCaption
    lda.w #$0033
    jsr.w DrawTradeCaption
    lda.w #$0E80
    sta.b tradeTextX
    lda.w #$0162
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
    ldx.w #PrintChallengerAreaSlot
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
    bcs DrawChallengerStatsAt84
    txa
    lsr a
    lsr a
    lsr a
    inc a
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    bra DrawChallengerStatsAt8A
DrawChallengerStatsAt84:
    lda.w #$0038
    jsr.w DrawTradeCaption
DrawChallengerStatsAt8A:
    lda.w #$0037
    jsr.w DrawTradeCaption
    lda.w #$0302
    sta.b tradeTextStyle
    lda.w #$0C80
    sta.b tradeTextX
    stz.b tradeTextY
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
DrawChallengerStatsEnd:
.ENDS

; Signed player cash after caption 12A.
.BANK 4 SLOT 0
.ORG $AEA3
.SECTION "PrintChallengeCash" FORCE
PrintChallengeCash:
    lda.w #$012A
    jsr.w DrawTradeCaption
    lda.w wTradeCash
    ldx.w wTradeCashMiddle
    ldy.w wTradeCashHigh
    jsr.w DrawTradeSignedValue
    rts
PrintChallengeCashEnd:
.ENDS

; Draw the name field and title with caption 12E.
.BANK 4 SLOT 0
.ORG $AEB8
.SECTION "PrintDefendingPlayer" FORCE
PrintDefendingPlayer:
    lda.w #$F300
    ldx.w #$087E
    jsr.w DrawTradeString
    clc
    lda.w wTradeTitle
    and.w #$000F
    adc.w #$00AD
    jsr.w DrawTradeCaption
    lda.w #$012E
    jsr.w DrawTradeCaption
    rts
PrintDefendingPlayerEnd:
.ENDS

; Draw the short area name of the attacker's reference firm.
.BANK 4 SLOT 0
.ORG $AED7
.SECTION "PrintChallengerArea" FORCE
PrintChallengerArea:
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
PrintChallengerAreaEnd:
.ENDS

; Return to the period loop.
.BANK 4 SLOT 0
.ORG $AEFF
.SECTION "ReturnTradeChallenge" FORCE
ReturnTradeChallenge:
    rts
ReturnTradeChallengeEnd:
.ENDS
