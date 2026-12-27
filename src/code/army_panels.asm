; Fill 1024 words with zero and publish the blank map.
.BANK 3 SLOT 0
.ORG $1C34
.SECTION "EraseArmyPanel" FORCE
EraseArmyPanel:
    stz.b $2E
    stz.b $2F
    ldx.w #$0400
    stx.b $30
    lda.b #$7F
    sta.b captionSourceBank
    ldx.w #$5265
    stx.b captionSource
    jsr.w FillArmyWords
    jsr.w RefreshArmyPanel
    rts
EraseArmyPanelEnd:
.ENDS

; Display one 12-byte order name per row with its remaining
; uses. Apply alternate attributes to unavailable choices.
.BANK 3 SLOT 0
.ORG $1C4D
.SECTION "DrawArmyOrderList" FORCE
DrawArmyOrderList:
    lda.w $0092
    sta.b armyPanelOption
    stz.b $4C
    stz.b $4D
    ldx.w wArmyOrderOffset
DrawArmyOrderListLoop0C:
    phx
    lda.w $0014,x
    cmp.w wArmyOrder
    bne DrawArmyOrderListAt1C
    pha
    lda.b $4C
    sta.w $0089
    pla
DrawArmyOrderListAt1C:
    sta.b armyFactor
    lda.b #$0C
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    rep #$20
    lda.b armyProduct
    clc
    adc.w #$52C0
    sta.b armyTextPtr
    clc
    adc.w #$000C
    sta.b armyTextEnd
    sep #$20
    lda.b #$FD
    sta.b armyTextBank
    ldy.w #$2100
    sty.b $2E
    lda.w wArmyPartyTroop
    bit.b #$E0
    beq DrawArmyOrderListAt4F
    lda.w $0014,x
    jsr.w CheckPartyOrderLock
    bne DrawArmyOrderListAt54
DrawArmyOrderListAt4F:
    lda.w $001C,x
    bne DrawArmyOrderListAt59
DrawArmyOrderListAt54:
    ldy.w #$2900
    sty.b $2E
DrawArmyOrderListAt59:
    lda.b #$7C
    trb.b armyTextStyle
    lda.b #$08
    tsb.b armyTextStyle
    lda.b #$06
    sta.b armyTextRemaining
    stz.b armyTextIndex
    jsr.w DrawArmyText
    inc.b armyTextX
    plx
    phx
    lda.w $001C,x
    sta.b armyPanelInput
    stz.b $3B
    jsr.w PackArmyDigits
    jsr.w DrawArmyDigit
    jsr.w WaitStrategyFrame
    jsr.w NextArmyPanelRow
    plx
    inx
    inc.b $4C
    dec.b armyPanelOption
    bne DrawArmyOrderListLoop0C
    rts
DrawArmyOrderListEnd:
.ENDS

; Skip FFFF. Decode the FD:C000 message directory and render
; one glyph per step. The second word is added to the start.
.BANK 3 SLOT 0
.ORG $1CD7
.SECTION "SpeakArmyMessage" FORCE
SpeakArmyMessage:
    lda.b #$04
    tsb.w $0022
    rep #$20
    lda.w $0080
    cmp.w #$FFFF
    beq SpeakArmyMessageAt3E
    asl a
    tax
    lda.l $FDC000,x
    clc
    adc.w #$C200
    sta.b armyTextPtr
    clc
    adc.l $FDC002,x
    sta.b armyTextEnd
    sep #$20
    lda.b #$FD
    sta.b armyTextBank
    jsr.w ResetArmyTypesetter
    ldx.w #$2100
    stx.b $2E
    lda.b #$7C
    trb.b armyTextStyle
    stz.b armyTextRemaining
    jsr.w PrintArmyText
    lda.b #$01
    jsr.w WaitStrategyPress
SpeakArmyMessageAt3E:
    sep #$20
    rts
SpeakArmyMessageEnd:
.ENDS

; Alternate immediate renderer with matching pointer arithmetic.
; No confirmed entry in the current traces.
.BANK 3 SLOT 0
.ORG $1D18
.SECTION "DrawArmyMessage" FORCE
DrawArmyMessage:
    rep #$20
    lda.w $0080
    asl a
    tax
    lda.l $FDC000,x
    clc
    adc.w #$C200
    sta.b armyTextPtr
    clc
    adc.l $FDC002,x
    sta.b armyTextEnd
    sep #$20
    lda.b #$FD
    sta.b armyTextBank
    ldx.w #$2100
    stx.b $2E
    lda.b #$7C
    trb.b armyTextStyle
    stz.b armyTextRemaining
    jsr.w DrawArmyText
    rts
DrawArmyMessageEnd:
.ENDS

; Restore BG3 offset, clipping, color math and HDMA masks.
.BANK 3 SLOT 0
.ORG $1D45
.SECTION "HideArmyPanel" FORCE
HideArmyPanel:
    lda.b #$02
    trb.b armyPanelOpen
    ldx.w $0036
    stx.w $0014
    lda.b #$04
    trb.w $0022
    ldx.w #$7F80
    stx.w $001C
    stz.w $0019
    stz.w $001B
    stz.w $0026
    stz.w $0027
    lda.b #$E0
    sta.w $0028
    lda.b #$1E
    trb.w $0042
    jsr.w WaitStrategyFrame
    rts
HideArmyPanelEnd:
.ENDS

; Select the scenario introduction via EF:D71E. Prepare
; the enemy before prompting for a formation or using the preset.
.BANK 3 SLOT 0
.ORG $1D74
.SECTION "IntroduceArmyScenario" FORCE
IntroduceArmyScenario:
    lda.b #$02
    tsb.b armyOrderLock
    lda.b #$00
    xba
    lda.b armyOrigin
    rep #$20
    asl a
    tax
    lda.l $EFD71E,x
    sta.w $0080
    tax
    sep #$20
    cpx.w #$FFFF
    beq IntroduceArmyScenarioAt25
    ldx.w #$B278
    jsr.w RunArmyPanel
    jsr.w WaitStrategyFrame
IntroduceArmyScenarioAt25:
    lda.b #$80
    tsb.b armyMessageMode
    jsr.w WaitEnemyArmyReady
    jsr.w WaitStrategyFrame
    lda.b #$80
    bit.b armyState
    beq PromptArmyFormation
    lda.b #$80
    tsb.b armySoundOptions
    ldx.w #$00CD
    stx.w $0080
    ldx.w #$B278
    jsr.w RunArmyPanel
    jsr.w WaitStrategyFrame
    lda.b #$00
    xba
    lda.w wArmyPartyOrders
    sta.w wArmyOrder
    sta.w wArmyPartyOrder
    rep #$20
    stz.w wArmyOrderOffset
    asl a
    asl a
    tax
    sep #$20
    lda.b #$A0
    tsb.b armyMessageMode
    jsr.w IssuePartyOrder
    lda.b #$A0
    trb.b armyMessageMode
    jmp.w PromptArmyFormationAtC6
IntroduceArmyScenarioEnd:
.ENDS

; One or two choices. Restore both order slots and play the
; leader line and the final prompt after accepting.
.BANK 3 SLOT 0
.ORG $1DE0
.SECTION "PromptArmyFormation" FORCE
PromptArmyFormation:
    ldx.w #$003A
    stx.w $0080
    ldx.w #$B278
    jsr.w RunArmyPanel
    jsr.w WaitStrategyFrame
    stz.w $0089
    stz.w $008E
    stz.w $008F
    jsr.w EraseArmyPanel
    jsr.w WaitStrategyFrame
    lda.b $4D
    cmp.b #$FF
    beq PromptArmyFormationAt27
    inc.w $008F
PromptArmyFormationAt27:
    lda.w $008F
    inc a
    sta.w $0092
    stz.w $0093
    lda.b #$9F
    sta.w $0028
    lda.b #$06
    sta.b armyTextLength
    jsr.w SetArmyWindowRow
    lda.b #$04
    tsb.w $0022
    stz.b armyTextIndex
    lda.b $4E
    jsr.w PrintArmyFormation
    jsr.w NextArmyPanelRow
    lda.b $4D
    cmp.b #$FF
    beq PromptArmyFormationAt59
    stz.b armyTextIndex
    lda.b $4F
    jsr.w PrintArmyFormation
PromptArmyFormationAt59:
    lda.b #$06
    sta.b armyTextLength
    ldx.w #$0400
    stx.b $2E
    jsr.w HighlightArmyText
    lda.b #$01
    tsb.b armyTextStyle
    lda.b #$02
    trb.b armyTextStyle
    lda.b #$01
    jsr.w WaitStrategyPress
    jsr.w WaitArmyFormation
    lda.b #$80
    trb.b armyMessageMode
    jsr.w WaitStrategyFrame
    ldx.w $7C65
    stx.w $0080
    ldx.w #$B278
    jsr.w RunArmyPanel
    jsr.w WaitStrategyFrame
    ldx.w #$0008
    stx.w $0080
    ldx.w #$B278
    jsr.w RunArmyPanel
    jsr.w WaitStrategyFrame
    lda.b #$00
    xba
    lda.w wArmyPartyOrders
    sta.w wArmyOrder
    sta.w wArmyPartyOrder
    rep #$20
    stz.w wArmyOrderOffset
    asl a
    asl a
    tax
    sep #$20
    lda.b #$80
    tsb.b armySoundOptions
    lda.b #$A0
    tsb.b armyMessageMode
    jsr.w IssuePartyOrder
    jsr.w WaitStrategyFrame
    lda.b #$A0
    trb.b armyMessageMode
    lda.b #$80
    trb.b armySoundOptions
PromptArmyFormationAtC6:
    lda.b armyOrderLock
    bit.b #$80
    bne PromptArmyFormationAtFF
    lda.b #$00
    jsr.w ArmyControl81GroupOne
    lda.b #$1E
    jsr.w DelayStrategyFrames
    lda.b #$80
    trb.b armyMessageMode
    lda.b #$31
    jsr.w RequestArmySet
    lda.b #$FF
    jsr.w ArmyControl81GroupZero
    ldx.w #$003B
    stx.w $0080
    ldx.w #$B278
    jsr.w RunArmyPanel
    jsr.w WaitStrategyFrame
    lda.b #$02
    trb.b armyOrderLock
    jsr.w PlayPartyOrderEffect
    lda.b #$1E
    jsr.w DelayStrategyFrames
PromptArmyFormationAtFF:
    rts
PromptArmyFormationEnd:
.ENDS

; Read FD:5740 + 12 times formation. Cap the label at six.
.BANK 3 SLOT 0
.ORG $1EE0
.SECTION "PrintArmyFormation" FORCE
PrintArmyFormation:
    sta.b armyFactor
    lda.b #$0C
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    rep #$20
    lda.w #$5740
    clc
    adc.b armyProduct
    sta.b armyTextPtr
    clc
    adc.w #$000C
    sta.b armyTextEnd
    sep #$20
    lda.b #$FD
    sta.b armyTextBank
    ldx.w #$2100
    stx.b $2E
    lda.b #$7C
    trb.b armyTextStyle
    lda.b #$08
    tsb.b armyTextStyle
    lda.b #$06
    sta.b armyTextRemaining
    jsr.w PrintArmyText
    rts
PrintArmyFormationEnd:
.ENDS

; Save the text origin and clear fill, tile and glyph counters.
.BANK 3 SLOT 0
.ORG $1F14
.SECTION "ResetArmyTypesetter" FORCE
ResetArmyTypesetter:
    stz.w $0087
    stz.w $0088
    lda.b armyTextColumn
    sta.b armyTextStartColumn
    lda.b armyTextRow
    sta.b armyTextStartRow
    rep #$20
    lda.w #$0000
    sta.b armyTextTile
    sta.b armyTextPriorTile
    sep #$20
    stz.b armyTextIndex
    rts
ResetArmyTypesetterEnd:
.ENDS

; Use A as the character count and set tile attributes to 2100.
.BANK 3 SLOT 0
.ORG $1F30
.SECTION "SetArmyTextLimit" FORCE
SetArmyTextLimit:
    sta.b armyTextRemaining
    ldx.w #$2100
    stx.b $2E
    lda.b #$7C
    trb.b armyTextStyle
    lda.b #$04
    tsb.b armyTextStyle
    stz.b armyTextIndex
    rts
SetArmyTextLimitEnd:
.ENDS
