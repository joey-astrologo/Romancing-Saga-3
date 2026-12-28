; Width eight and two rows. Draw string 03, advance four columns
; and append suffix 11. Set the growth notice flag.
.BANK 2 SLOT 0
.ORG $CD7A
.SECTION "ShowHPGrowth" FORCE
ShowHPGrowth:
    lda.b #$08
    sta.b battleNoticeWidth
    lda.b #$02
    sta.b battleNoticeRows
    jsr.w FrameSpokenAction
    lda.b #$03
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeColumn
    clc
    adc.b #$04
    sta.b battleNoticeColumn
    lda.b #$11
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EE
    sta.b battleNoticeFlags
    jsl.l QueueBattleTextUpload
    jsl.l AwaitBattlePress
    lda.b battleWindowFlags
    ora.b #$04
    sta.b battleWindowFlags
    rts
ShowHPGrowthEnd:
.ENDS

; Width nine. Type 0 or 1 selects string 0F or 10. Append
; the same suffix after six columns.
.BANK 2 SLOT 0
.ORG $CDB7
.SECTION "ShowResourceGrowth" FORCE
ShowResourceGrowth:
    lda.b #$09
    sta.b battleNoticeWidth
    lda.b #$02
    sta.b battleNoticeRows
    jsr.w FrameSpokenAction
    lda.b battleGrowthType
    clc
    adc.b #$0F
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeColumn
    clc
    adc.b #$06
    sta.b battleNoticeColumn
    lda.b #$11
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EE
    sta.b battleNoticeFlags
    jsl.l QueueBattleTextUpload
    jsl.l AwaitBattlePress
    lda.b battleWindowFlags
    ora.b #$04
    sta.b battleWindowFlags
    rts
ShowResourceGrowthEnd:
.ENDS

; Select level label by type plus four. Content length determines
; box width and suffix position. Preserve AA..AC across framing.
.BANK 2 SLOT 0
.ORG $CDF7
.SECTION "ShowLevelGrowth" FORCE
ShowLevelGrowth:
    lda.b battleGrowthType
    clc
    adc.b #$04
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l CountBattleGlyphs
    cmp.b #$03
    bcs SizeLongLevelBox
    clc
    adc.b #$06
    bra SetLevelBoxWidth
SizeLongLevelBox:
    clc
    adc.b #$07
SetLevelBoxWidth:
    sta.b battleNoticeWidth
    lda.b #$02
    sta.b battleNoticeRows
    ldx.b battleNamePtr
    phx
    lda.b battleNamePtr+$2
    pha
    jsr.w FrameSpokenAction
    pla
    sta.b battleNamePtr+$2
    plx
    stx.b battleNamePtr
    jsl.l DrawBattleString
    jsl.l CountBattleGlyphs
    asl a
    clc
    adc.b battleNoticeColumn
    sta.b battleNoticeColumn
    lda.b #$11
    sta.b battleTextID
    jsr.w LocateBattleMessage
    jsl.l DrawBattleString
    lda.b battleNoticeFlags
    and.b #$EE
    sta.b battleNoticeFlags
    jsl.l QueueBattleTextUpload
    jsl.l AwaitBattlePress
    lda.b battleWindowFlags
    ora.b #$04
    sta.b battleWindowFlags
    rts
ShowLevelGrowthEnd:
.ENDS

; D=0900 DBR=7E. Active battle records start at 2280 with
; stride 80 hex. Ignore the excluded pointer and status masks
; 84 at +07 and C0 at +05. Build sixteen thresholds per actor.
.BANK 2 SLOT 0
.ORG $DB7C
.SECTION "AwardBattleGrowth" FORCE
AwardBattleGrowth:
    ldx.w #$153D
    stx.b battleRangeStart
    ldx.w #$2280
    stx.b battleActor
    lda.b battleGrowthFlags
    and.b #$FE
    sta.b battleGrowthFlags
    lda.b #$00
NextGrowthActor:
    pha
    ldy.w #$0000
    sta (battleRangeStart),y
    ldx.b battleActor
    cpx.w wGrowthExcluded
    beq AdvanceGrowthActor
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne AdvanceGrowthActor
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$C0
    bne AdvanceGrowthActor
    jsr.w CalculateHPChance
    jsr.w CalculateResourceChances
    jsr.w CalculateLevelChances
    jsr.w ComputeGrowthPenalty
    jsr.w ProcessGrowthOrder
AwardBattleGrowthEnd:
.ENDS

; Step 15 bytes in work records. After the last actor try
; fallback HP if no visible award set bit zero.
.BANK 2 SLOT 0
.ORG $DBBC
.SECTION "AdvanceGrowthActor" FORCE
AdvanceGrowthActor:
    rep #$20
    lda.b battleRangeStart
    clc
    adc.w #$000F
    sta.b battleRangeStart
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    inc a
    cmp.b battlePartySize
    bne NextGrowthActor
    lda.b battleGrowthFlags
    bit.b #$01
    bne ClearGrowthResults
    jsr.w AwardFallbackHP
ClearGrowthResults:
    lda.b battleGrowthFlags
    and.b #$FC
    sta.b battleGrowthFlags
    rts
AdvanceGrowthActorEnd:
.ENDS

; Index the FE:34BF list with actor byte 32 times sixteen.
; Save the cursor on the stack across each test. Ignore 0B, 0C,
; FF and out-of-range commands.
.BANK 2 SLOT 0
.ORG $DBE6
.SECTION "ProcessGrowthOrder" FORCE
ProcessGrowthOrder:
    lda.b battleGrowthFlags
    and.b #$FD
    sta.b battleGrowthFlags
    ldy.w #$0032
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex16
    clc
    adc.w #$34BF
    sta.b battleGrowthOrder
    sep #$20
    lda.b #$FE
    sta.b battleGrowthOrder+$2
    lda.b #$10
ReadGrowthSelector:
    pha
    ldx.b battleGrowthOrder
    phx
    lda.b battleGrowthOrder+$2
    pha
    lda [battleGrowthOrder]
    cmp.b #$FF
    beq RestoreGrowthCursor
    cmp.b #$0C
    beq RestoreGrowthCursor
    cmp.b #$0B
    bcs CheckResourceSelector
    jsr.w TestLevelGrowth
    bra RestoreGrowthCursor
CheckResourceSelector:
    cmp.b #$0D
    beq RunResourceTest
    cmp.b #$0E
    bne CheckHPSelector
RunResourceTest:
    jsr.w TestResourceGrowth
    bra RestoreGrowthCursor
CheckHPSelector:
    cmp.b #$0F
    bne RestoreGrowthCursor
    jsr.w TestHPGrowth
RestoreGrowthCursor:
    pla
    sta.b battleGrowthOrder+$2
    plx
    inx
    stx.b battleGrowthOrder
    pla
    dec a
    bne ReadGrowthSelector
ProcessGrowthOrderEnd:
.ENDS

; Byte 7A counts checks without growth. Saturate it at FF.
.BANK 2 SLOT 0
.ORG $DC40
.SECTION "FinishGrowthActor" FORCE
FinishGrowthActor:
    lda.b battleGrowthFlags
    bit.b #$02
    bne ReturnGrowthActor
    ldy.w #$007A
    lda (battleActor),y
    cmp.b #$FF
    beq ReturnGrowthActor
    inc a
    sta (battleActor),y
ReturnGrowthActor:
    rts
FinishGrowthActorEnd:
.ENDS

; Clamp max HP to 999. A nonzero threshold triggers a 0..255
; draw. Accept only when draw + 1 is strictly below threshold.
.BANK 2 SLOT 0
.ORG $DC53
.SECTION "TestHPGrowth" FORCE
TestHPGrowth:
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    cmp.w #$03E7
    bcc CheckHPThreshold
    lda.w #$03E7
    sta (battleActor),y
    sep #$20
    bra EndHPRoll
CheckHPThreshold:
    sep #$20
    lda.w wGrowthHP
    beq EndHPRoll
    sta.b battleThreshold
    stz.b battleThreshold+$1
    stz.b battleRandomLow
    lda.b #$FF
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    inc a
    cmp.b battleThreshold
    sep #$20
    bcc AwardMaxHP
EndHPRoll:
    rts
TestHPGrowthEnd:
.ENDS

; Reset the dry counter and raise HP. Bit 5 suppresses the
; notice and threshold reduction.
.BANK 2 SLOT 0
.ORG $DC8B
.SECTION "AwardMaxHP" FORCE
AwardMaxHP:
    ldy.w #$007A
    lda.b #$00
    sta (battleActor),y
    lda.b battleGrowthFlags
    ora.b #$02
    sta.b battleGrowthFlags
    jsr.w RaiseMaxHP
    lda.b battleGrowthFlags
    bit.b #$20
    bne EndHPRoll
    lda.b battleGrowthFlags
    ora.b #$01
    sta.b battleGrowthFlags
    jsl.l PlayBattleGrowthPose
    jsr.w ShowHPGrowth
    jsr.w ReduceGrowthThresholds
    bra EndHPRoll
AwardMaxHPEnd:
.ENDS

; Add floor(stat 21 / 4) + 2 plus a draw between one and
; that quotient. The range helper returns zero if upper <= one.
; Clamp at 999. This routine changes the maximum only.
.BANK 2 SLOT 0
.ORG $DCB3
.SECTION "RaiseMaxHP" FORCE
RaiseMaxHP:
    ldy.w #$0021
    lda (battleActor),y
    lsr a
    lsr a
    sta.b battleThreshold
    stz.b battleThreshold+$1
    sta.b battleRandomHigh
    lda.b #$01
    sta.b battleRandomLow
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleThreshold
    adc.w #$0002
    sta.b battleThreshold
    ldy.w #$0016
    lda (battleActor),y
    clc
    adc.b battleThreshold
    cmp.w #$03E7
    beq StoreGrowthHP
    bcc StoreGrowthHP
    lda.w #$03E7
StoreGrowthHP:
    sta (battleActor),y
    sep #$20
    rts
RaiseMaxHPEnd:
.ENDS

; Type 0D selects max WP and 0E selects max JP. Clamp at
; 250. Skip the draw if disabled. Preserve Y across the roll.
.BANK 2 SLOT 0
.ORG $DCED
.SECTION "TestResourceGrowth" FORCE
TestResourceGrowth:
    cmp.b #$0D
    bne CheckJPGrowth
    ldy.w #$001B
    ldx.w #$000D
    bra CheckResourceCap
CheckJPGrowth:
    ldy.w #$001D
    ldx.w #$000E
CheckResourceCap:
    sec
    sbc.b #$0D
    sta.b battleGrowthType
    lda (battleActor),y
    cmp.b #$FA
    bcc CheckResourceChance
    lda.b #$FA
    sta (battleActor),y
    bra EndResourceRoll
CheckResourceChance:
    sep #$20
    lda.w wGrowthThresholds,x
    beq EndResourceRoll
    phy
    sta.b battleThreshold
    stz.b battleThreshold+$1
    stz.b battleRandomLow
    lda.b #$FF
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    inc a
    cmp.b battleThreshold
    sep #$20
    bcc AwardMaxResource
RestoreResourceOffset:
    ply
EndResourceRoll:
    rts
TestResourceGrowthEnd:
.ENDS

; Increase the selected maximum by one, clear the dry counter
; and reduce later thresholds after the notice.
.BANK 2 SLOT 0
.ORG $DD35
.SECTION "AwardMaxResource" FORCE
AwardMaxResource:
    ply
    lda (battleActor),y
    inc a
    sta (battleActor),y
    ldy.w #$007A
    lda.b #$00
    sta (battleActor),y
    lda.b battleGrowthFlags
    ora.b #$03
    sta.b battleGrowthFlags
    jsl.l PlayBattleGrowthPose
    jsr.w ShowResourceGrowth
    jsr.w ReduceGrowthThresholds
    bra EndResourceRoll
AwardMaxResourceEnd:
.ENDS

; Actor offset 25 plus selector 00..0A. Cap at 50 and apply
; the same strict comparison as for HP.
.BANK 2 SLOT 0
.ORG $DD54
.SECTION "TestLevelGrowth" FORCE
TestLevelGrowth:
    sta.b battleGrowthType
    rep #$20
    and.w #$00FF
    tax
    clc
    adc.w #$0025
    tay
    sep #$20
    lda (battleActor),y
    cmp.b #$32
    bcc CheckLevelChance
    lda.b #$32
    sta (battleActor),y
    bra EndLevelRoll
CheckLevelChance:
    lda.w wGrowthThresholds,x
    beq EndLevelRoll
    phy
    sta.b battleThreshold
    stz.b battleThreshold+$1
    stz.b battleRandomLow
    lda.b #$FF
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    inc a
    cmp.b battleThreshold
    sep #$20
    bcc AwardBattleLevel
RestoreLevelOffset:
    ply
EndLevelRoll:
    rts
TestLevelGrowthEnd:
.ENDS

; Raise the level by one and reset the dry counter.
.BANK 2 SLOT 0
.ORG $DD92
.SECTION "AwardBattleLevel" FORCE
AwardBattleLevel:
    ply
    lda (battleActor),y
    inc a
    sta (battleActor),y
    ldy.w #$007A
    lda.b #$00
    sta (battleActor),y
    lda.b battleGrowthFlags
    ora.b #$03
    sta.b battleGrowthFlags
    jsl.l PlayBattleGrowthPose
    jsr.w ShowLevelGrowth
    jsr.w ReduceGrowthThresholds
    bra EndLevelRoll
AwardBattleLevelEnd:
.ENDS

; Subtract the actor's penalty from each of sixteen threshold
; bytes, flooring negative results at zero.
.BANK 2 SLOT 0
.ORG $DDB1
.SECTION "ReduceGrowthThresholds" FORCE
ReduceGrowthThresholds:
    ldx.w #$0000
NextGrowthThreshold:
    lda.w wGrowthThresholds,x
    cmp.w wGrowthPenalty
    bcs SubtractThresholdPenalty
    lda.b #$00
    bra StoreGrowthThreshold
SubtractThresholdPenalty:
    sec
    sbc.w wGrowthPenalty
StoreGrowthThreshold:
    sta.w wGrowthThresholds,x
    inx
    cpx.w #$0010
    bne NextGrowthThreshold
    rts
ReduceGrowthThresholdsEnd:
.ENDS

; Enable WP for action bits F800, JP for 07E0. FF affinity
; disables. Compare current maxima against level capacities.
.BANK 2 SLOT 0
.ORG $DDCE
.SECTION "CalculateResourceChances" FORCE
CalculateResourceChances:
    ldx.b battleRangeStart
    phx
    stz.w wGrowthWP
    stz.w wGrowthJP
    rep #$20
    ldy.w #$0034
    lda (battleActor),y
    bit.w #$F800
    sep #$20
    beq CalculateJPChance
    ldy.w #$0000
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex16
    tax
    sep #$20
    lda.l GrowthAffinities+13,x
    cmp.b #$FF
    beq CalculateJPChance
    ldy.w #$001B
    lda (battleActor),y
    sta.b battleCurrentScore
    ldy.w #$0025
    sty.b battleRangeStart
    ldy.w #$002A
    sty.b battleRangeEnd
    jsl.l CalculateLevelCapacity
    sta.b battleTargetScore
    jsl.l GrowthChanceFromScores
    sta.w wGrowthWP
CalculateJPChance:
    rep #$20
    ldy.w #$0034
    lda (battleActor),y
    bit.w #$07E0
    sep #$20
    beq RestoreGrowthWork
    ldy.w #$0000
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex16
    tax
    sep #$20
    lda.l GrowthAffinities+14,x
    cmp.b #$FF
    beq RestoreGrowthWork
    ldy.w #$001D
    lda (battleActor),y
    sta.b battleCurrentScore
    ldy.w #$002A
    sty.b battleRangeStart
    ldy.w #$0030
    sty.b battleRangeEnd
    jsl.l CalculateLevelCapacity
    sta.b battleTargetScore
    jsl.l GrowthChanceFromScores
    sta.w wGrowthJP
RestoreGrowthWork:
    plx
    stx.b battleRangeStart
    rts
CalculateResourceChancesEnd:
.ENDS

; Current score = low byte of max HP * FE:3170 / FE:3171.
; Compare against battle rank plus the actor's HP affinity.
.BANK 2 SLOT 0
.ORG $DE63
.SECTION "CalculateHPChance" FORCE
CalculateHPChance:
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    sta.b battleDividend
    sep #$20
    lda.l $FE3170
    sta.b battleDivisor
    stz.b battleDivisor+$1
    jsr.w MultiplyBattleWords
    sep #$20
    ldx.b battleQuotient
    stx.b battleDividend
    lda.l $FE3171
    sta.b battleDivisor
    stz.b battleDivisor+$1
    jsr.w DivideBattleWords
    sep #$20
    lda.b battleQuotient
    sta.b battleCurrentScore
    lda.w wBattleRank
    sta.b battleRank
    ldy.w #$0000
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex16
    tax
    sep #$20
    lda.l GrowthAffinities+15,x
    cmp.b #$FF
    bne AddHPAffinity
    lda.b #$00
    bra StoreHPThreshold
AddHPAffinity:
    clc
    adc.b battleRank
    sta.b battleTargetScore
    jsl.l GrowthChanceFromScores
StoreHPThreshold:
    sta.w wGrowthHP
    rts
CalculateHPChanceEnd:
.ENDS

; Shift the usage mask high bit first across eleven slots.
; Unused slots and FF affinities get zero chance. Otherwise
; compare level with adjusted affinity plus rank.
.BANK 2 SLOT 0
.ORG $DEBE
.SECTION "CalculateLevelChances" FORCE
CalculateLevelChances:
    ldx.b battleRangeStart
    phx
    lda.w wBattleRank
    sta.b battleRank
    ldx.w #$1489
    stx.b battleRangeStart
    ldy.w #$0000
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex16
    clc
    adc.w #$0000
    tax
    ldy.w #$0034
    lda (battleActor),y
    sta.b battleThreshold
    sep #$20
    ldy.w #$0025
NextLevelChance:
    phx
    phy
    rep #$20
    asl.b battleThreshold
    sep #$20
    bcc DisableLevelChance
    lda.b #$00
    xba
    lda (battleActor),y
    sta.b battleCurrentScore
    lda.l GrowthAffinities,x
    cmp.b #$FF
    beq DisableLevelChance
    clc
    adc.b battleRank
    sta.b battleTargetScore
    jsr.w AddDryGrowthBonus
    jsl.l GrowthChanceFromScores
    bra SetLevelChance
DisableLevelChance:
    lda.b #$00
SetLevelChance:
    sta (battleRangeStart)
    ldx.b battleRangeStart
    inx
    stx.b battleRangeStart
    ply
    plx
    inx
    iny
    cpy.w #$0030
    bne NextLevelChance
    plx
    stx.b battleRangeStart
    rts
CalculateLevelChancesEnd:
.ENDS

; Add the high product byte of dry count and FE:317E.
.BANK 2 SLOT 0
.ORG $DF26
.SECTION "AddDryGrowthBonus" FORCE
AddDryGrowthBonus:
    ldy.w #$007A
    lda (battleActor),y
    beq EndDryBonus
    sta.b battleRandomLow
    lda.l $FE317E
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    jsr.w ShiftBattleRightEight
    sep #$20
    clc
    adc.b battleTargetScore
    sta.b battleTargetScore
EndDryBonus:
    rts
AddDryGrowthBonusEnd:
.ENDS

; Sum the twelve bytes at offsets 25..30, take the integer
; square root and halve it to get the later-roll penalty.
.BANK 2 SLOT 0
.ORG $DF47
.SECTION "ComputeGrowthPenalty" FORCE
ComputeGrowthPenalty:
    stz.b battleDividend
    stz.b battleDividend+$1
    ldy.w #$0025
SumLevelForPenalty:
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    clc
    adc.b battleDividend
    sta.b battleDividend
    sep #$20
    iny
    cpy.w #$0031
    bne SumLevelForPenalty
    jsr.w BattleSqrtWord
    sep #$20
    lda.b battleDividend
    lsr a
    sta.w wGrowthPenalty
    rts
ComputeGrowthPenaltyEnd:
.ENDS

; Choose the first lowest maximum below 999 among actors
; passing the two status tests. This scan omits the excluded
; pointer test from the main loop. Add one and show a notice.
.BANK 2 SLOT 0
.ORG $DF6E
.SECTION "AwardFallbackHP" FORCE
AwardFallbackHP:
    ldx.w #$153D
    stx.b battleRangeStart
    ldx.w #$2280
    stx.b battleActor
    ldx.w #$03E7
    stx.b battleThreshold
    lda.b #$00
CheckFallbackActor:
    pha
    ldy.w #$0000
    sta (battleRangeStart),y
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne NextFallbackActor
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$C0
    bne NextFallbackActor
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    cmp.b battleThreshold
    bcs NextFallbackActor
    sta.b battleThreshold
    sep #$20
    ldx.b battleRangeStart
    stx.b battleRangeEnd
    ldx.b battleActor
    stx.b battleFallbackActor
NextFallbackActor:
    rep #$20
    lda.b battleRangeStart
    clc
    adc.w #$000F
    sta.b battleRangeStart
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    inc a
    cmp.b battlePartySize
    bne CheckFallbackActor
    ldx.b battleThreshold
    cpx.w #$03E7
    beq EndFallbackHP
    ldx.b battleRangeEnd
    stx.b battleRangeStart
    ldx.b battleFallbackActor
    stx.b battleActor
    rep #$20
    ldy.w #$0016
    lda (battleActor),y
    inc a
    sta (battleActor),y
    sep #$20
    jsl.l PlayBattleGrowthPose
    jsr.w ShowHPGrowth
EndFallbackHP:
    rts
AwardFallbackHPEnd:
.ENDS
