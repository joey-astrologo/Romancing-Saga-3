; Use the six-byte record selected by the indexed strike.
.BANK 2 SLOT 0
.ORG $C58E
.SECTION "ApplyIndexedExtras" FORCE
ApplyIndexedExtras:
    lda.b battlePower
    pha
    lda.b battleAttempts
    pha
    ldx.b battleSlot
    phx
    jsr.w CanApplyActionExtra
    bne ApplyIndexedExtrasAt21
    lda.w wBattleEffectParameter
    sta.b battleRandomLow
    lda.b #$06
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    jsr.w ApplyExtraFields
ApplyIndexedExtrasAt21:
    jsr.w CheckBattleEnd
    plx
    stx.b battleSlot
    pla
    sta.b battleAttempts
    pla
    sta.b battlePower
    rts
ApplyIndexedExtrasEnd:
.ENDS

; The first two masks select handlers. The third requests stat reduction.
.BANK 2 SLOT 0
.ORG $C5BC
.SECTION "ApplyExtraFields" FORCE
ApplyExtraFields:
    lda.l $FE2D01,x
    beq ApplyExtraFieldsAt0B
    sta.b battleWorkA
    jsr.w TryPrimaryExtras
ApplyExtraFieldsAt0B:
    lda.l $FE2D02,x
    beq ApplyExtraFieldsAt16
    sta.b battleWorkA
    jsr.w TrySecondaryExtras
ApplyExtraFieldsAt16:
    lda.l $FE2D03,x
    beq ApplyExtraFieldsAt21
    sta.b battleWorkA
    jsr.w TryStatReduction
ApplyExtraFieldsAt21:
    rts
ApplyExtraFieldsEnd:
.ENDS

; Reject the entire first mask on immunity. For each remaining bit
; test resistance before dispatch and clear the neutral result flag.
.BANK 2 SLOT 0
.ORG $C5DE
.SECTION "TryPrimaryExtras" FORCE
TryPrimaryExtras:
    phx
    ldy.w #$0063
    lda (battleTarget),y
    bit.b battleWorkA
    bne TryPrimaryExtrasAt1A
    lda.b #$00
    sta.b battleEffectIndex
TryPrimaryExtrasLoop0E:
    asl.b battleWorkA
    bcs TryPrimaryExtrasAt1C
TryPrimaryExtrasLoop12:
    inc.b battleEffectIndex
    lda.b battleEffectIndex
    cmp.b #$08
    bne TryPrimaryExtrasLoop0E
TryPrimaryExtrasAt1A:
    plx
    rts
TryPrimaryExtrasAt1C:
    lda.b battleWorkA
    pha
    jsr.w RollExtraResistance
    bne TryPrimaryExtrasAt44
    lda.b battleEffectIndex
    rep #$20
    and.w #$00FF
    sec
    sbc.w #$0000
    asl a
    tax
    sep #$20
    jsr (ActionPrimaryExtras,x)
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    and.w #$FFFE
    sta (battleResult),y
    sep #$20
TryPrimaryExtrasAt44:
    pla
    sta.b battleWorkA
    bra TryPrimaryExtrasLoop12
TryPrimaryExtrasEnd:
.ENDS

; Visit effects eight to fifteen with the same resistance check.
.BANK 2 SLOT 0
.ORG $C637
.SECTION "TrySecondaryExtras" FORCE
TrySecondaryExtras:
    phx
    lda.b #$08
    sta.b battleEffectIndex
TrySecondaryExtrasLoop05:
    asl.b battleWorkA
    bcs TrySecondaryExtrasAt13
TrySecondaryExtrasLoop09:
    inc.b battleEffectIndex
    lda.b battleEffectIndex
    cmp.b #$10
    bne TrySecondaryExtrasLoop05
    plx
    rts
TrySecondaryExtrasAt13:
    lda.b battleWorkA
    pha
    jsr.w RollExtraResistance
    bne TrySecondaryExtrasAt3B
    lda.b battleEffectIndex
    rep #$20
    and.w #$00FF
    sec
    sbc.w #$0008
    asl a
    tax
    sep #$20
    jsr (ActionSecondaryExtras,x)
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    and.w #$FFFE
    sta (battleResult),y
    sep #$20
TrySecondaryExtrasAt3B:
    pla
    sta.b battleWorkA
    bra TrySecondaryExtrasLoop09
TrySecondaryExtrasEnd:
.ENDS

; The last six handlers return immediately.
.BANK 2 SLOT 0
.ORG $C687
.SECTION "SkipSecondaryExtra" FORCE
SkipSecondaryExtra:
    rts
SkipSecondaryExtraEnd:
.ENDS

; Suppress immediate defeat when either high status bit is present.
.BANK 2 SLOT 0
.ORG $C688
.SECTION "TryDefeatExtra" FORCE
TryDefeatExtra:
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$C0
    bne TryDefeatExtraAt0C
    jsr.w ApplyClassDefeat
TryDefeatExtraAt0C:
    rts
TryDefeatExtraEnd:
.ENDS

; Supply mask 40 to the primary condition helper.
.BANK 2 SLOT 0
.ORG $C695
.SECTION "SetPrimaryCondition40" FORCE
SetPrimaryCondition40:
    lda.b #$40
    sta.b battlePower
    jsr.w ApplyPrimaryCondition
    rts
SetPrimaryCondition40End:
.ENDS

; Supply mask 20 to the primary condition helper.
.BANK 2 SLOT 0
.ORG $C69D
.SECTION "SetPrimaryCondition20" FORCE
SetPrimaryCondition20:
    lda.b #$20
    sta.b battlePower
    jsr.w ApplyPrimaryCondition
    rts
SetPrimaryCondition20End:
.ENDS

; Supply mask 10 to the primary condition helper.
.BANK 2 SLOT 0
.ORG $C6A5
.SECTION "SetPrimaryCondition10" FORCE
SetPrimaryCondition10:
    lda.b #$10
    sta.b battlePower
    jsr.w ApplyPrimaryCondition
    rts
SetPrimaryCondition10End:
.ENDS

; Supply mask 80 to the secondary helper.
.BANK 2 SLOT 0
.ORG $C6AD
.SECTION "SetSecondaryCondition80" FORCE
SetSecondaryCondition80:
    lda.b #$80
    sta.b battlePower
    jsr.w ApplySecondaryCondition
    rts
SetSecondaryCondition80End:
.ENDS

; Request the third low condition level.
.BANK 2 SLOT 0
.ORG $C6B5
.SECTION "SetSecondaryCondition03" FORCE
SetSecondaryCondition03:
    lda.b #$03
    sta.b battlePower
    jsr.w ApplySecondaryCondition
    rts
SetSecondaryCondition03End:
.ENDS

; Supply mask 40 to the secondary helper.
.BANK 2 SLOT 0
.ORG $C6BD
.SECTION "SetSecondaryCondition40" FORCE
SetSecondaryCondition40:
    lda.b #$40
    sta.b battlePower
    jsr.w ApplySecondaryCondition
    rts
SetSecondaryCondition40End:
.ENDS

; Supply mask two to the primary helper.
.BANK 2 SLOT 0
.ORG $C6C5
.SECTION "SetPrimaryCondition02" FORCE
SetPrimaryCondition02:
    lda.b #$02
    sta.b battlePower
    jsr.w ApplyPrimaryCondition
    rts
SetPrimaryCondition02End:
.ENDS

; Supply mask 20 to the secondary helper.
.BANK 2 SLOT 0
.ORG $C6CD
.SECTION "SetSecondaryCondition20" FORCE
SetSecondaryCondition20:
    lda.b #$20
    sta.b battlePower
    jsr.w ApplySecondaryCondition
    rts
SetSecondaryCondition20End:
.ENDS

; Supply mask eight to the secondary helper.
.BANK 2 SLOT 0
.ORG $C6D5
.SECTION "SetSecondaryCondition08" FORCE
SetSecondaryCondition08:
    lda.b #$08
    sta.b battlePower
    jsr.w ApplySecondaryCondition
    rts
SetSecondaryCondition08End:
.ENDS

; Test resistance index nine, then apply the fourth parameter to
; selected stats and saved defenses.
.BANK 2 SLOT 0
.ORG $C6DD
.SECTION "TryStatReduction" FORCE
TryStatReduction:
    phx
    lda.b battleWorkA
    pha
    lda.b #$09
    sta.b battleEffectIndex
    jsr.w RollExtraResistance
    bne TryStatReductionAt23
    pla
    sta.b battleWorkA
    plx
    lda.b battleWorkA
    sta.b battlePower
    lda.l $FE2D04,x
    sta.b battleAttempts
    jsr.w ReduceSelectedStats
    jsr.w ReduceSavedDefenses
    bra TryStatReductionAt27
TryStatReductionAt23:
    pla
    sta.b battleWorkA
    plx
TryStatReductionAt27:
    rts
TryStatReductionEnd:
.ENDS

; Read the base and first mask in a three-byte row at FE:9798.
; Add the full sum and half of a second sum. Roll <= total resists.
; SumResistanceStats returns X = battleActor. The second mask at
; C2:C730 therefore comes from FE:979A + actor, in battle text CODE,
; not from byte 2 of this row. Preserve these bytes when editing.
.BANK 2 SLOT 0
.ORG $C705
.SECTION "RollExtraResistance" FORCE
RollExtraResistance:
    lda.b battleEffectIndex
    sta.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    lda.l $FE9798,x
    sta.b battleWorkWord
    stz.b $8B
    lda.l $FE9799,x
    sta.b battleWorkA
    jsr.w SumResistanceStats
    rep #$20
    lda.b battleTerm
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.l $FE979A,x   ; FE:B79A..BC1A in steps of $80
    sta.b battleWorkA
    jsr.w SumResistanceStats
    rep #$20
    lda.b battleTerm
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq RollExtraResistanceAt54
    bcc RollExtraResistanceAt54
    lda.b #$00
    bra RollExtraResistanceAt56
RollExtraResistanceAt54:
    lda.b #$FF
RollExtraResistanceAt56:
    rts
RollExtraResistanceEnd:
.ENDS

; Bit zero includes actor byte 62. Sum selected adjusted attributes
; from the seven high bits.
.BANK 2 SLOT 0
.ORG $C75C
.SECTION "SumResistanceStats" FORCE
SumResistanceStats:
    ldx.b battleActor
    phx
    stz.b battleTerm
    stz.b $8D
    lda.b battleWorkA
    bit.b #$01
    beq SumResistanceStatsAt1B
    ldy.w #$0062
    lda (battleTarget),y
    rep #$20
    and.w #$00FF
    sta.b battleTerm
    sep #$20
SumResistanceStatsAt1B:
    ldx.b battleTarget
    stx.b battleActor
    jsr.w BuildCombatStats
    ldx.w #$0000
SumResistanceStatsLoop25:
    asl.b battleWorkA
    bcc SumResistanceStatsAt38
    lda.w wBattleStrength,x
    rep #$20
    and.w #$00FF
    clc
    adc.b battleTerm
    sta.b battleTerm
    sep #$20
SumResistanceStatsAt38:
    inx
    cpx.w #$0007
    bne SumResistanceStatsLoop25
    plx
    stx.b battleActor
    rts
SumResistanceStatsEnd:
.ENDS

; Split the final effect byte into a mask and a magnitude in steps of four.
.BANK 2 SLOT 0
.ORG $C79E
.SECTION "ApplyCommandBoost" FORCE
ApplyCommandBoost:
    lda.b battlePower
    pha
    lda.b battleAttempts
    pha
    jsr.w IndexBattleSixByteEntry
    bne ApplyCommandBoostAt20
    lda.l $FE2D05,x
    beq ApplyCommandBoostAt20
    pha
    and.b #$F8
    sta.b battlePower
    pla
    and.b #$07
    asl a
    asl a
    sta.b battleAttempts
    jsr.w IncreaseTemporaryStats
ApplyCommandBoostAt20:
    pla
    sta.b battleAttempts
    pla
    sta.b battlePower
    rts
ApplyCommandBoostEnd:
.ENDS

; Test bits 04, 02 and 01 of the second mask in priority order.
.BANK 2 SLOT 0
.ORG $C7C5
.SECTION "SelectActionPresentation" FORCE
SelectActionPresentation:
    jsr.w IndexBattleSixByteEntry
    bne SelectActionPresentationAt22
    lda.l $FE2D02,x
    bit.b #$04
    beq SelectActionPresentationAt12
    jsr.w AppendSubjectCondition
    bra SelectActionPresentationAt22
SelectActionPresentationAt12:
    bit.b #$02
    beq SelectActionPresentationAt1B
    jsr.w SetActionResultMarker
    bra SelectActionPresentationAt22
SelectActionPresentationAt1B:
    bit.b #$01
    beq SelectActionPresentationAt22
    jsr.w ConcealActingMember
SelectActionPresentationAt22:
    rts
SelectActionPresentationEnd:
.ENDS

; Mark the actor and append an additional result with flag 10.
.BANK 2 SLOT 0
.ORG $C7E8
.SECTION "AppendSubjectCondition" FORCE
AppendSubjectCondition:
    ldx.b battleTarget
    phx
    ldx.b battleResult
    phx
    ldy.w #$0005
    lda (battleActor),y
    ora.b #$02
    sta (battleActor),y
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    ldy.w #$0000
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$10
    sta (battleResult),y
    inc.w wBattlePacketResults
    ldx.b battleActor
    stx.b battleTarget
    jsl.l CopyTargetDamageFlags
    plx
    stx.b battleResult
    plx
    stx.b battleTarget
    rts
AppendSubjectConditionEnd:
.ENDS

; Set bit 40 on the current result at offset 0B.
.BANK 2 SLOT 0
.ORG $C828
.SECTION "SetActionResultMarker" FORCE
SetActionResultMarker:
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$40
    sta (battleResult),y
    rts
SetActionResultMarkerEnd:
.ENDS

; Set actor byte nine bit 20 and preserve it for this command.
.BANK 2 SLOT 0
.ORG $C832
.SECTION "ConcealActingMember" FORCE
ConcealActingMember:
    ldy.w #$0009
    lda (battleActor),y
    ora.b #$20
    sta (battleActor),y
    lda.b battleModeBits
    ora.b #$80
    sta.b battleModeBits
    rts
ConcealActingMemberEnd:
.ENDS

; Test exit, target validity, nested attacks and result mask 1002.
.BANK 2 SLOT 0
.ORG $C842
.SECTION "CanApplyActionExtra" FORCE
CanApplyActionExtra:
    lda.b battleFlags
    bit.b #$01
    bne CanApplyActionExtraAt1D
    jsr.w TestRemovedTarget
    bne CanApplyActionExtraAt1D
    lda.b battleEffectFlags
    bit.b #$10
    bne CanApplyActionExtraAt1D
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    bit.w #$1002
    sep #$20
CanApplyActionExtraAt1D:
    rts
CanApplyActionExtraEnd:
.ENDS
