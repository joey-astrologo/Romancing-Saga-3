; Company index. Independent owners at 15 and higher add
; their own component after conversion.
.BANK 4 SLOT 0
.ORG $09CC
.SECTION "ComputeTradeValue" FORCE
ComputeTradeValue:
    and.w #$00FF
    cmp.w #$00FF
    beq ComputePlayerValue
    pha
    jsr.w CalculateTradeCash
    ldx.w #$0A00
    ldy.w #$0004
    jsr.w ParseTradeAmount
    pla
    ldx.b $04
    phx
    ldx.b $02
    phx
    ldx.b $00
    phx
    tay
    lda.w wTradeOwners,y
    and.w #$007F
    cmp.w #$0015
    bcc AddTradeComponents
    tya
    jsr.w MeasureTradeGroup
AddTradeComponents:
    clc
    pla
    adc.b tradeValue
    sta.b tradeValue
    pla
    adc.b tradeValueMid
    sta.b tradeValueMid
    pla
    adc.b tradeValueHigh
    sta.b tradeValueHigh
    bra ConvertTradeValue
ComputeTradeValueEnd:
.ENDS

; FF selects the player. Add the three cash words to
; the business value with carry propagation.
.BANK 4 SLOT 0
.ORG $0A0D
.SECTION "ComputePlayerValue" FORCE
ComputePlayerValue:
    jsr.w MeasureTradeGroup
    clc
    lda.w wTradeCash
    adc.b tradeValue
    sta.b tradeValue
    lda.w wTradeCashMiddle
    adc.b tradeValueMid
    sta.b tradeValueMid
    lda.w wTradeCashHigh
    adc.b tradeValueHigh
    sta.b tradeValueHigh
ComputePlayerValueEnd:
.ENDS

; Tail uses the calculated 48-bit total as A, X and Y.
.BANK 4 SLOT 0
.ORG $0A26
.SECTION "ConvertTradeValue" FORCE
ConvertTradeValue:
    lda.b tradeValue
    ldx.b tradeValueMid
    ldy.b tradeValueHigh
    jsr.w FormatTradeAmount
    rts
ConvertTradeValueEnd:
.ENDS

; Copy ownership and zero 256 ranking records. Preserve
; the original player value at CDD2 while ranking negative
; totals as zero.
.BANK 4 SLOT 0
.ORG $2807
.SECTION "BuildTradeRanking" FORCE
BuildTradeRanking:
    lda.w #$00FE
    ldx.w #$B800
    ldy.w #$8000
    mvn $7E,$7E
    stz.w wTradeRanking
    lda.w #$07FE
    ldx.w #$B000
    ldy.w #$B001
    mvn $7E,$7E
    lda.w #$FFFF
    jsr.w ComputeTradeValue
    stz.w wTradeRanking
    lda.b $1E
    sta.w wTradeRankID
    lda.b tradeValue
    sta.w wTradeRankValue
    sta.w wTradeNetValue
    lda.b tradeValueMid
    sta.w $B004
    sta.w $CDD4
    lda.b tradeValueHigh
    sta.w $B006
    sta.w $CDD6
    bpl FilterTradeCompanies
    stz.w wTradeRankValue
    stz.w $B004
    stz.w $B006
BuildTradeRankingEnd:
.ENDS

; Remove player-owned firms from the work copy.
.BANK 4 SLOT 0
.ORG $2853
.SECTION "FilterTradeCompanies" FORCE
FilterTradeCompanies:
    stz.b tradeGroup
    stz.b tradeCompanyID
    lda.w #$0008
    sta.b tradeListBytes
    sep #$30
    ldy.b #$00
CheckOwnedFirm:
    lda.w $8000,y
    bpl NextOwnedFirm
    lda.b #$00
    sta.w $8000,y
NextOwnedFirm:
    iny
    bne CheckOwnedFirm
FilterTradeCompaniesEnd:
.ENDS

; Insert eligible companies. Clear matching entries together
; for owner IDs below 15 so a group is ranked once.
.BANK 4 SLOT 0
.ORG $286D
.SECTION "RankNextOwner" FORCE
RankNextOwner:
    ldy.b #$00
TestTradeOwner:
    lda.w $8000,y
    beq AdvanceTradeOwner
    sta.b tradeGroup
    sty.b tradeCompanyID
    rep #$30
    sta.b tradeGroup
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF290A,x
    jsr.w EvaluateTradeCondition
    beq SkipTradeInsertion
    lda.b tradeCompanyID
    jsr.w ComputeTradeValue
    jsr.w InsertTradeOwner
SkipTradeInsertion:
    sep #$30
    lda.b tradeGroup
    ldy.b tradeCompanyID
    cmp.b #$15
    bcs ClearSingleOwner
    phy
FindRelatedOwner:
    cmp.w $8000,y
    bne NextRelatedOwner
    pha
    lda.b #$00
    sta.w $8000,y
    pla
NextRelatedOwner:
    iny
    bne FindRelatedOwner
    ply
    bra AdvanceTradeOwner
ClearSingleOwner:
    lda.b #$00
    sta.w $8000,y
AdvanceTradeOwner:
    iny
    bne TestTradeOwner
RankNextOwnerEnd:
.ENDS

; Number of entries is byte size divided by eight. Locate the
; player entry and convert the offset to one-based rank.
; Restore the original value to the selected record.
.BANK 4 SLOT 0
.ORG $28B8
.SECTION "PublishTradeRank" FORCE
PublishTradeRank:
    stz.w wTradeRankCount
    rep #$30
    lda.b tradeListBytes
    lsr a
    lsr a
    lsr a
    tsb.w wTradeRankCount
    lda.w #$FFFF
    jsr.w FindTradeRank
    txa
    lsr a
    lsr a
    lsr a
    inc a
    sta.w wTradeRank
    lda.w wTradeRanking,x
    tsb.w wTradeRank
    lda.w wTradeNetValue
    sta.w wTradeRankValue,x
    lda.w $CDD4
    sta.w $B004,x
    lda.w $CDD6
    sta.w $B006,x
    rts
PublishTradeRankEnd:
.ENDS

; Find first strictly lower value, then use a backward
; overlapping copy to make space.
.BANK 4 SLOT 0
.ORG $28EC
.SECTION "InsertTradeOwner" FORCE
InsertTradeOwner:
    lda.w #$0000
CompareRankingEntry:
    pha
    tax
    sec
    lda.w wTradeRankValue,x
    sbc.b tradeValue
    lda.w $B004,x
    sbc.b tradeValueMid
    lda.w $B006,x
    sbc.b tradeValueHigh
    bcs CompareNextOwner
    pla
    bra MoveLowerOwners
CompareNextOwner:
    pla
    clc
    adc.w #$0008
    bra CompareRankingEntry
MoveLowerOwners:
    cpx.b tradeListBytes
    beq StoreTradeOwner
    phx
    stx.b $8C
    clc
    lda.b tradeListBytes
    adc.w #$B007
    tay
    sec
    sbc.w #$0008
    tax
    lda.b tradeListBytes
    sec
    sbc.b $8C
    dec a
    mvp $7E,$7E
    plx
InsertTradeOwnerEnd:
.ENDS

; Append eight bytes to list extent. Store value, owner
; and group-specific ID or standalone firm index.
.BANK 4 SLOT 0
.ORG $292A
.SECTION "StoreTradeOwner" FORCE
StoreTradeOwner:
    clc
    lda.b tradeListBytes
    adc.w #$0008
    sta.b tradeListBytes
    lda.b tradeValue
    sta.w wTradeRankValue,x
    lda.b tradeValueMid
    sta.w $B004,x
    lda.b tradeValueHigh
    sta.w $B006,x
    sep #$20
    lda.b tradeGroup
    sta.w wTradeRanking,x
    cmp.b #$15
    bcs StoreStandaloneFirm
    lda.b $1E
    sta.w wTradeRankID,x
    rts
StoreStandaloneFirm:
    lda.b tradeCompanyID
    sta.w wTradeRankID,x
    rts
StoreTradeOwnerEnd:
.ENDS

; FF selects owner zero. Compare just the owner byte for
; groups and the full ID pair for independent companies.
.BANK 4 SLOT 0
.ORG $2958
.SECTION "FindTradeRank" FORCE
FindTradeRank:
    sep #$30
    cmp.b #$FF
    bne ReadRankOwner
    lda.b #$00
    bra FindGroupRank
ReadRankOwner:
    tay
    xba
    lda.w wTradeOwners,y
    and.b #$7F
    cmp.b #$15
    bcs FindCompanyRank
FindGroupRank:
    rep #$10
    ldx.w #$0000
CompareRankGroup:
    cmp.w wTradeRanking,x
    beq ReturnRankOffset
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    cpx.w #$0800
    bne CompareRankGroup
    bra ReturnRankOffset
FindCompanyRank:
    rep #$30
    ldx.w #$0000
CompareRankCompany:
    cmp.w wTradeRanking,x
    beq ReturnWideOffset
    tay
    clc
    txa
    adc.w #$0008
    tax
    tya
    cpx.w #$0800
    bne CompareRankCompany
ReturnRankOffset:
    rep #$30
ReturnWideOffset:
    rts
FindTradeRankEnd:
.ENDS
