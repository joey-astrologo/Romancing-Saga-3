; No extra fields for this mode.
.BANK 2 SLOT 0
.ORG $0A96
.SECTION "SkipEncounterParameters" FORCE
SkipEncounterParameters:
    rts
SkipEncounterParametersEnd:
.ENDS

; Copy the group selector and rank adjustment.
.BANK 2 SLOT 0
.ORG $0A97
.SECTION "ReadEncounterPair" FORCE
ReadEncounterPair:
    ldy.w #$0000
    lda [battleData],y
    sta.w wBattleGroupKind
    ldy.w #$0001
    lda [battleData],y
    sta.w wBattleRankAdjust
    rts
ReadEncounterPairEnd:
.ENDS

; The third byte sets the party HP reduction.
.BANK 2 SLOT 0
.ORG $0AA8
.SECTION "ReadEncounterTriple" FORCE
ReadEncounterTriple:
    jsr.w ReadEncounterPair
    ldy.w #$0002
    lda [battleData],y
    sta.w wBattleHpCut
    rts
ReadEncounterTripleEnd:
.ENDS

; The leading count skips four-byte records. FF omits the script.
.BANK 2 SLOT 0
.ORG $0AB4
.SECTION "ReadEncounterScript" FORCE
ReadEncounterScript:
    ldy.w #$0000
    lda [battleData],y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    inc a
    tay
    sep #$20
    lda [battleData],y
    cmp.b #$FF
    beq ReadEncounterScriptAt1C
    sta.w wBattleScriptIndex
    jsr.w LocateEnemyScript
ReadEncounterScriptAt1C:
    rts
ReadEncounterScriptEnd:
.ENDS

; Read an additional reduction byte after the script selector.
.BANK 2 SLOT 0
.ORG $0AD1
.SECTION "ReadEncounterScriptAndCut" FORCE
ReadEncounterScriptAndCut:
    jsr.w ReadEncounterScript
    iny
    lda [battleData],y
    sta.w wBattleHpCut
    rts
ReadEncounterScriptAndCutEnd:
.ENDS

; Record the initial mask and actor byte offset.
.BANK 2 SLOT 0
.ORG $0ADB
.SECTION "ReadEncounterCondition" FORCE
ReadEncounterCondition:
    ldy.w #$0002
    lda [battleData],y
    sta.w wBattleConditionBits
    ldy.w #$0003
    lda [battleData],y
    sta.w wBattleConditionOffset
    rts
ReadEncounterConditionEnd:
.ENDS

; Pick a tagged layout and set width eight.
.BANK 2 SLOT 0
.ORG $0AEC
.SECTION "RollEncounterLayout" FORCE
RollEncounterLayout:
    jsr.w TagRandomBattleLayout
    lda.b #$08
    sta.w wBattleLayoutWidth
    rts
RollEncounterLayoutEnd:
.ENDS

; Copy the first parameter to 1451.
.BANK 2 SLOT 0
.ORG $0AF5
.SECTION "ReadEncounterDuelParameter" FORCE
ReadEncounterDuelParameter:
    ldy.w #$0000
    lda [battleData],y
    sta.w wBattleDuelParam
    rts
ReadEncounterDuelParameterEnd:
.ENDS

; Copy five words and two bytes, then retain the address at offset 17.
.BANK 2 SLOT 0
.ORG $0AFE
.SECTION "ReadEncounterWaveFields" FORCE
ReadEncounterWaveFields:
    ; Attract battle F2 borrows all of F3 and bytes 0..3 of F4 here.
    ; ModeTail points at F4+4, where SelectWaveScript sees count zero.
    rep #$20
    ldy.w #$000B
    ldx.w #$0000
ReadEncounterWaveFieldsLoop08:
    lda [battleData],y
    sta.w wBattleModeWords,x
    inx
    inx
    iny
    iny
    cpy.w #$0015
    bne ReadEncounterWaveFieldsLoop08
    lda.b battleData
    clc
    adc.w #$0017
    sta.w wBattleModeTail
    sep #$20
    ldy.w #$0015
    lda [battleData],y
    sta.w wBattleModeByteA
    ldy.w #$0016
    lda [battleData],y
    sta.w wBattleModeByteB
    rts
ReadEncounterWaveFieldsEnd:
.ENDS

; Seek past the count and that many words. Extract two trailing parameters.
.BANK 2 SLOT 0
.ORG $0B30
.SECTION "ReadEncounterListTail" FORCE
ReadEncounterListTail:
    ldy.w #$0000
    lda [battleData],y
    rep #$20
    and.w #$00FF
    asl a
    clc
    inc a
    adc.b battleData
    sta.b battleData
    sep #$20
    ldy.w #$0001
    lda [battleData],y
    sta.w wBattleListParamA
    ldy.w #$0002
    lda [battleData],y
    sta.w wBattleListParamB
    rts
ReadEncounterListTailEnd:
.ENDS

; Copy offsets four and five to 1454.
.BANK 2 SLOT 0
.ORG $0B54
.SECTION "ReadEncounterModePair" FORCE
ReadEncounterModePair:
    ldy.w #$0004
    lda [battleData],y
    sta.w wBattleModePair
    ldy.w #$0005
    lda [battleData],y
    sta.w wBattleModePairHi
    rts
ReadEncounterModePairEnd:
.ENDS

; Skip the word list and one extra byte before reading the script.
.BANK 2 SLOT 0
.ORG $0B65
.SECTION "ReadEncounterListScript" FORCE
ReadEncounterListScript:
    ldy.w #$0000
    lda [battleData],y
    rep #$20
    and.w #$00FF
    asl a
    inc a
    inc a
    tay
    sep #$20
    lda [battleData],y
    cmp.b #$FF
    beq ReadEncounterListScriptAt1C
    sta.w wBattleScriptIndex
    jsr.w LocateEnemyScript
ReadEncounterListScriptAt1C:
    rts
ReadEncounterListScriptEnd:
.ENDS

; Use the byte after the layout selector as the initiative test.
.BANK 2 SLOT 0
.ORG $0B82
.SECTION "ReadEncounterPriority" FORCE
ReadEncounterPriority:
    ldy.w #$0000
    lda [battleData],y
    rep #$20
    and.w #$00FF
    asl a
    inc a
    inc a
    tay
    sep #$20
    lda [battleData],y
    sta.w wBattlePriorityTest
    rts
ReadEncounterPriorityEnd:
.ENDS
