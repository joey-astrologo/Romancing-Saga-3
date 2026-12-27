; Sum levels in the half-open offset interval [9E,A0) of
; the battle actor and add twice the largest. Return min(250,
; sum + bonus) as a byte. Mirrors starting WP and JP formulas.
.BANK 62 SLOT 0
.ORG $CCA7
.SECTION "CalculateLevelCapacity" FORCE
CalculateLevelCapacity:
    stz.b battleThreshold
    stz.b battleThreshold+$1
    stz.b battleMaxLevel
    stz.b battleMaxLevel+$1
    ldy.b battleRangeStart
SumNextLevel:
    lda (battleActor),y
    cmp.b battleMaxLevel
    beq AddCurrentLevel
    bcc AddCurrentLevel
    sta.b battleMaxLevel
AddCurrentLevel:
    rep #$20
    and.w #$00FF
    clc
    adc.b battleThreshold
    sta.b battleThreshold
    sep #$20
    iny
    cpy.b battleRangeEnd
    bne SumNextLevel
    rep #$20
    asl.b battleMaxLevel
    lda.b battleThreshold
    clc
    adc.b battleMaxLevel
    sta.b battleThreshold
    cmp.w #$00FA
    sep #$20
    beq ReturnCapacity
    bcc ReturnCapacity
    lda.b #$FA
ReturnCapacity:
    rtl
CalculateLevelCapacityEnd:
.ENDS

; Clamp current minus target to -10..10 and index the 21-byte
; threshold table at FE:31AA. Positive gaps reduce the chance.
.BANK 62 SLOT 0
.ORG $E8E5
.SECTION "GrowthChanceFromScores" FORCE
GrowthChanceFromScores:
    lda.b #$00
    xba
    lda.b battleCurrentScore
    cmp.b battleTargetScore
    bcs SetPositiveGap
    lda.b battleTargetScore
    sec
    sbc.b battleCurrentScore
    cmp.b #$0A
    beq SetNegativeGap
    bcc SetNegativeGap
    lda.b #$0A
SetNegativeGap:
    sta.b battleDifference
    lda.b #$0A
    sec
    sbc.b battleDifference
    tax
    bra ReadGrowthThreshold
SetPositiveGap:
    sec
    sbc.b battleTargetScore
    cmp.b #$0A
    beq IndexPositiveGap
    bcc IndexPositiveGap
    lda.b #$0A
IndexPositiveGap:
    clc
    adc.b #$0A
    tax
ReadGrowthThreshold:
    lda.l GrowthThresholds,x
    rtl
GrowthChanceFromScoresEnd:
.ENDS
