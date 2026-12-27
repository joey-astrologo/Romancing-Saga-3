; 27. Substitute the current side's leader.
.BANK 3 SLOT 0
.ORG $09FE
.SECTION "InsertArmyLeader" FORCE
InsertArmyLeader:
    phy
    jsr.w SaveArmyText
    jsr.w PrintArmyLeader
    jsr.w RestoreArmyText
    ply
    iny
    jmp.w ReadPanelCode
InsertArmyLeaderEnd:
.ENDS

; 28. Side count less excluded and second subtotal.
.BANK 3 SLOT 0
.ORG $0A0D
.SECTION "InsertArmyRemainder" FORCE
InsertArmyRemainder:
    phy
    jsr.w SaveArmyText
    lda.b armyOrderLock
    bit.b #$01
    bne InsertArmyRemainderAt17
    lda.w wArmyPartyCount
    sec
    sbc.w wArmyPartyExcluded
    sec
    sbc.w $6CEA
    bra InsertArmyRemainderAt22
InsertArmyRemainderAt17:
    lda.w wArmyEnemyCount
    sec
    sbc.w wArmyEnemyExcluded
    sec
    sbc.w $6CED
InsertArmyRemainderAt22:
    sta.b armyPanelInput
    stz.b $3B
    jsr.w PackArmyDigits
    jsr.w DrawArmyPair
    jsr.w WaitStrategyFrame
    jsr.w RestoreArmyText
    ply
    iny
    jmp.w ReadPanelCode
InsertArmyRemainderEnd:
.ENDS

; 29. First subtotal selected by side.
.BANK 3 SLOT 0
.ORG $0A44
.SECTION "InsertArmyFirstCount" FORCE
InsertArmyFirstCount:
    phy
    jsr.w SaveArmyText
    lda.b armyOrderLock
    bit.b #$01
    bne InsertArmyFirstCountAt0F
    lda.w $6CE9
    bra InsertArmyFirstCountAt12
InsertArmyFirstCountAt0F:
    lda.w $6CEC
InsertArmyFirstCountAt12:
    sta.b armyPanelInput
    stz.b $3B
    jsr.w PackArmyDigits
    jsr.w DrawArmyPair
    jsr.w WaitStrategyFrame
    jsr.w RestoreArmyText
    ply
    iny
    jmp.w ReadPanelCode
InsertArmyFirstCountEnd:
.ENDS

; 2A. Second subtotal selected by side.
.BANK 3 SLOT 0
.ORG $0A6B
.SECTION "InsertArmySecondCount" FORCE
InsertArmySecondCount:
    phy
    jsr.w SaveArmyText
    lda.b armyOrderLock
    bit.b #$01
    bne InsertArmySecondCountAt0F
    lda.w $6CEA
    bra InsertArmySecondCountAt12
InsertArmySecondCountAt0F:
    lda.w $6CED
InsertArmySecondCountAt12:
    sta.b armyPanelInput
    stz.b $3B
    jsr.w PackArmyDigits
    jsr.w DrawArmyPair
    jsr.w WaitStrategyFrame
    jsr.w RestoreArmyText
    ply
    iny
    jmp.w ReadPanelCode
InsertArmySecondCountEnd:
.ENDS

; 2B. Select formation from party for nonzero, enemy for zero.
.BANK 3 SLOT 0
.ORG $0A92
.SECTION "InsertArmyFormation" FORCE
InsertArmyFormation:
    iny
    phy
    jsr.w SaveArmyText
    lda [armyTextPtr],y
    beq InsertArmyFormationAt0E
    lda.w $6F14
    bra InsertArmyFormationAt11
InsertArmyFormationAt0E:
    lda.w $7C69
InsertArmyFormationAt11:
    jsr.w PrintArmyFormation
    jsr.w RestoreArmyText
    ply
    iny
    jmp.w ReadPanelCode
InsertArmyFormationEnd:
.ENDS

; 2C. Print at most six glyphs from FD:52C0 + 12 times order.
.BANK 3 SLOT 0
.ORG $0AAE
.SECTION "InsertArmyOrder" FORCE
InsertArmyOrder:
    iny
    phy
    jsr.w SaveArmyText
    lda [armyTextPtr],y
    beq InsertArmyOrderAt0E
    lda.w wArmyPartyOrder
    bra PrintArmyOrderName
InsertArmyOrderAt0E:
    lda.w wArmyEnemyOrder
PrintArmyOrderName:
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
    lda.b #$7C
    trb.b armyTextStyle
    lda.b #$08
    tsb.b armyTextStyle
    lda.b #$06
    sta.b armyTextRemaining
    jsr.w PrintArmyText
    jsr.w RestoreArmyText
    ply
    iny
    jmp.w ReadPanelCode
InsertArmyOrderEnd:
.ENDS

; 2D. Advance BG3 one pixel on each of sixteen updates.
.BANK 3 SLOT 0
.ORG $0AFA
.SECTION "ScrollArmyText" FORCE
ScrollArmyText:
    phy
    lda.b #$10
ScrollArmyTextLoop03:
    pha
    rep #$20
    inc.w $0014
    sep #$20
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    pla
    dec a
    bne ScrollArmyTextLoop03
    stz.b armyTextIndex
    lda.b armyTextColumn
    sta.b armyTextX
    inc.b armyTextY
    inc.b armyTextY
    ply
    iny
    jmp.w ReadPanelCode
ScrollArmyTextEnd:
.ENDS

; 2E. Return nonzero with Y past the stop.
.BANK 3 SLOT 0
.ORG $0B1E
.SECTION "EndArmyText" FORCE
EndArmyText:
    iny
    lda.b #$01
    sta.b $2C
    jmp.w ReturnPanelCode
EndArmyTextEnd:
.ENDS

; 2F. Clear the page and restore origin after one delay.
.BANK 3 SLOT 0
.ORG $0B26
.SECTION "ResetArmyTextPanel" FORCE
ResetArmyTextPanel:
    phy
    ldx.b $2E
    phx
    lda.b #$01
    jsr.w WaitStrategyPress
    jsr.w EraseArmyPanel
    jsr.w WaitStrategyFrame
    plx
    stx.b $2E
    stz.w $0014
    stz.w $0015
    stz.b armyTextIndex
    lda.b armyTextColumn
    sta.b armyTextX
    lda.b armyTextRow
    sta.b armyTextY
    ply
    iny
    jmp.w ReadPanelCode
ResetArmyTextPanelEnd:
.ENDS

; 30. End early when the selected subtotal is zero.
.BANK 3 SLOT 0
.ORG $0B4D
.SECTION "TestArmySecondCount" FORCE
TestArmySecondCount:
    lda.b armyOrderLock
    bit.b #$01
    bne TestArmySecondCountAt0B
    lda.w $6CEA
    bra TestArmySecondCountAt0E
TestArmySecondCountAt0B:
    lda.w $6CED
TestArmySecondCountAt0E:
    bne TestArmySecondCountAt13
    jmp.w EndArmyText
TestArmySecondCountAt13:
    iny
    jmp.w ReadPanelCode
TestArmySecondCountEnd:
.ENDS

; 31. Count minus exclusions, three spaces for zero.
; The zero path advances past two additional bytes.
.BANK 3 SLOT 0
.ORG $0B64
.SECTION "InsertArmySideCount" FORCE
InsertArmySideCount:
    iny
    phy
    jsr.w SaveArmyText
    lda [armyTextPtr],y
    beq InsertArmySideCountAt12
    lda.w wArmyPartyCount
    sec
    sbc.w wArmyPartyExcluded
    bra InsertArmySideCountAt19
InsertArmySideCountAt12:
    lda.w wArmyEnemyCount
    sec
    sbc.w wArmyEnemyExcluded
InsertArmySideCountAt19:
    sta.b armyPanelInput
    stz.b $3B
    jsr.w PackArmyDigits
    cmp.b #$00
    bne InsertArmySideCountAt2F
    lda.b #$03
    jsr.w DrawArmySpaces
    ply
    iny
    iny
    phy
    bra InsertArmySideCountAt35
InsertArmySideCountAt2F:
    jsr.w DrawArmyPair
    jsr.w WaitStrategyFrame
InsertArmySideCountAt35:
    jsr.w RestoreArmyText
    ply
    iny
    jmp.w ReadPanelCode
InsertArmySideCountEnd:
.ENDS

; 32. Consume a set ID.
.BANK 3 SLOT 0
.ORG $0BA1
.SECTION "SetArmyTextSound" FORCE
SetArmyTextSound:
    iny
    lda [armyTextPtr],y
    jsr.w RequestArmySet
    iny
    jmp.w ReadPanelCode
SetArmyTextSoundEnd:
.ENDS

; 33. Control group three with FF.
.BANK 3 SLOT 0
.ORG $0BAB
.SECTION "RaiseArmyTextGroup" FORCE
RaiseArmyTextGroup:
    lda.b #$FF
    jsr.w ArmyControl81GroupThree
    iny
    jmp.w ReadPanelCode
RaiseArmyTextGroupEnd:
.ENDS

; 34. Control group three with zero.
.BANK 3 SLOT 0
.ORG $0BB4
.SECTION "LowerArmyTextGroup" FORCE
LowerArmyTextGroup:
    lda.b #$00
    jsr.w ArmyControl81GroupThree
    iny
    jmp.w ReadPanelCode
LowerArmyTextGroupEnd:
.ENDS

; 35. Reset sound control.
.BANK 3 SLOT 0
.ORG $0BBD
.SECTION "ResetArmyTextSound" FORCE
ResetArmyTextSound:
    jsr.w ResetArmyControl
    iny
    jmp.w ReadPanelCode
ResetArmyTextSoundEnd:
.ENDS

; 3D. Send FF to group zero.
.BANK 3 SLOT 0
.ORG $0BC4
.SECTION "SignalArmyTextGroup" FORCE
SignalArmyTextGroup:
    lda.b #$FF
    jsr.w ArmyControl81GroupZero
    iny
    jmp.w ReadPanelCode
SignalArmyTextGroupEnd:
.ENDS

; 36. One effect number follows.
.BANK 3 SLOT 0
.ORG $0BCD
.SECTION "PlayArmyTextEffect" FORCE
PlayArmyTextEffect:
    iny
    lda [armyTextPtr],y
    jsr.w PlayArmyEffect19
    iny
    jmp.w ReadPanelCode
PlayArmyTextEffectEnd:
.ENDS

; 37. Save coordinates, draw a 2 by 2 marker and require
; two controller changes before erasing the marker.
.BANK 3 SLOT 0
.ORG $0BD7
.SECTION "ShowArmyContinue" FORCE
ShowArmyContinue:
    phy
    jsr.w SaveArmyText
    ldx.b armyTextX
    stx.w $C965
    ldx.b armyTextY
    stx.w $C967
    ldx.b armyTextColumn
    stx.w $C969
    ldx.b armyTextRow
    stx.w $C96B
    ldx.b armyKeys
    stx.b armyPrevious
    lda.w $0014
    lsr a
    lsr a
    lsr a
    clc
    adc.b #$08
    sta.b armyTextRow
    sta.b $2D
    lda.b #$18
    sta.b armyTextColumn
    sta.b $2C
    jsr.w IndexArmyCell
    rep #$20
    phx
    lda.w #$2048
    sta.w $0000,x
    inc a
    sta.w $0002,x
    clc
    adc.w #$0010
    sta.w $0042,x
    dec a
    sta.w $0040,x
    sep #$20
    jsr.w RefreshArmyPanel
    lda.b #$01
    sta.b armyTextLength
    ldx.w #$0400
    stx.b $2E
    jsr.w HighlightArmyText
    lda.b #$01
    tsb.b armyTextStyle
    lda.b #$02
    trb.b armyTextStyle
    jsr.w WaitStrategyFrame
ShowArmyContinueLoop66:
    jsr.w TickArmyEffects
    jsr.w PulseArmyColors
    jsr.w WaitStrategyFrame
    ldx.b armyPrevious
    cpx.b armyKeys
    beq ShowArmyContinueLoop66
    ldx.b armyKeys
    stx.b armyPrevious
ShowArmyContinueLoop79:
    jsr.w TickArmyEffects
    jsr.w PulseArmyColors
    jsr.w WaitStrategyFrame
    ldx.b armyPrevious
    cpx.b armyKeys
    beq ShowArmyContinueLoop79
    jsr.w PlayArmyEffectTen
    lda.b #$01
    jsr.w DismissArmySelection
    plx
    rep #$20
    lda.w #$0000
    sta.w $0000,x
    sta.w $0002,x
    sta.w $0042,x
    sta.w $0040,x
    sep #$20
    jsr.w RefreshArmyPanel
    jsr.w WaitStrategyFrame
    ldx.w $C96B
    stx.b armyTextRow
    ldx.w $C969
    stx.b armyTextColumn
    ldx.w $C967
    stx.b armyTextY
    ldx.w $C965
    stx.b armyTextX
    jsr.w RestoreArmyText
    ply
    iny
    jmp.w ReadPanelCode
ShowArmyContinueEnd:
.ENDS

; 38. Print the order selected in direct byte 4A.
.BANK 3 SLOT 0
.ORG $0C9D
.SECTION "InsertArmyOption" FORCE
InsertArmyOption:
    phy
    jsr.w SaveArmyText
    lda.b armyPanelOption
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
    lda.b #$7C
    trb.b armyTextStyle
    lda.b #$08
    tsb.b armyTextStyle
    lda.b #$06
    sta.b armyTextRemaining
    stz.b armyTextIndex
    jsr.w DrawArmyText
    jsr.w WaitStrategyFrame
    jsr.w RestoreArmyText
    ply
    iny
    jmp.w ReadPanelCode
InsertArmyOptionEnd:
.ENDS

; 39. Print the requested side's leader with ordinary padding.
.BANK 3 SLOT 0
.ORG $0CE3
.SECTION "InsertArmySideName" FORCE
InsertArmySideName:
    phy
    jsr.w SaveArmyText
    lda.b armyOrderLock
    pha
    lda.b #$01
    tsb.b armyOrderLock
    iny
    lda [armyTextPtr],y
    beq InsertArmySideNameAt14
    lda.b #$01
    trb.b armyOrderLock
InsertArmySideNameAt14:
    jsr.w SelectArmyLeader
    jsr.w PrintArmyText
    pla
    sta.b armyOrderLock
    jsr.w RestoreArmyText
    ply
    iny
    iny
    jmp.w ReadPanelCode
InsertArmySideNameEnd:
.ENDS

; 3A. Pass the following byte to the update delay.
.BANK 3 SLOT 0
.ORG $0D09
.SECTION "PauseArmyUpdates" FORCE
PauseArmyUpdates:
    iny
    lda [armyTextPtr],y
    phy
    jsr.w DelayStrategyFrames
    ply
    iny
    jmp.w ReadPanelCode
PauseArmyUpdatesEnd:
.ENDS

; 3B. Effect 40, then an interruptible eight-frame wait.
.BANK 3 SLOT 0
.ORG $0D15
.SECTION "SoundArmyPause" FORCE
SoundArmyPause:
    phy
    lda.b #$40
    jsr.w PlayArmyEffect19
    lda.b #$08
    jsr.w WaitForArmyText
    ply
    iny
    jmp.w ReadPanelCode
SoundArmyPauseEnd:
.ENDS

; 3C. Stop at the first name pad.
.BANK 3 SLOT 0
.ORG $0D25
.SECTION "InsertArmyShortName" FORCE
InsertArmyShortName:
    phy
    jsr.w SaveArmyText
    lda.b armyOrderLock
    pha
    lda.b #$01
    tsb.b armyOrderLock
    iny
    lda [armyTextPtr],y
    beq InsertArmyShortNameAt14
    lda.b #$01
    trb.b armyOrderLock
InsertArmyShortNameAt14:
    jsr.w PrintArmyLeader
    pla
    sta.b armyOrderLock
    jsr.w RestoreArmyText
    ply
    iny
    iny
    jmp.w ReadPanelCode
InsertArmyShortNameEnd:
.ENDS

; 3F. Place four consecutive tiles with row pitch sixteen.
.BANK 3 SLOT 0
.ORG $0D48
.SECTION "InsertArmyTile" FORCE
InsertArmyTile:
    iny
    lda [armyTextPtr],y
    phy
    pha
    lda.b armyTextY
    sta.b $2D
    lda.b armyTextX
    sta.b $2C
    jsr.w IndexArmyCell
    sep #$20
    lda.b #$20
    xba
    pla
    rep #$20
    sta.w $0000,x
    inc a
    sta.w $0002,x
    clc
    adc.w #$0010
    sta.w $0042,x
    dec a
    sta.w $0040,x
    sep #$20
    jsr.w RefreshArmyPanel
    ply
    iny
    jmp.w ReadPanelCode
InsertArmyTileEnd:
.ENDS

; 41. Display the selected counter plus one.
.BANK 3 SLOT 0
.ORG $0D7C
.SECTION "InsertArmyTurn" FORCE
InsertArmyTurn:
    phy
    jsr.w SaveArmyText
    lda.b armyOrderLock
    bit.b #$01
    bne InsertArmyTurnAt0F
    lda.w $81F9
    bra InsertArmyTurnAt12
InsertArmyTurnAt0F:
    lda.w $81FB
InsertArmyTurnAt12:
    inc a
    sta.b armyPanelInput
    stz.b $3B
    jsr.w PackArmyDigits
    jsr.w DrawArmyTriple
    jsr.w WaitStrategyFrame
    jsr.w RestoreArmyText
    ply
    iny
    jmp.w ReadPanelCode
InsertArmyTurnEnd:
.ENDS

; 42. Reuse the order printer with the current side.
.BANK 3 SLOT 0
.ORG $0DA4
.SECTION "InsertCurrentOrder" FORCE
InsertCurrentOrder:
    phy
    jsr.w SaveArmyText
    lda.b armyOrderLock
    bit.b #$01
    bne InsertCurrentOrderAt0F
    lda.w wArmyPartyOrder
    bra InsertCurrentOrderAt12
InsertCurrentOrderAt0F:
    lda.w wArmyEnemyOrder
InsertCurrentOrderAt12:
    jmp.w PrintArmyOrderName
InsertCurrentOrderEnd:
.ENDS

; 43. Multiply the two bytes at 7F59 before printing.
.BANK 3 SLOT 0
.ORG $0DB9
.SECTION "InsertArmyProduct" FORCE
InsertArmyProduct:
    phy
    jsr.w SaveArmyText
    lda.w $7F59
    sta.b armyFactor
    lda.w $7F5A
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.b armyProduct
    sta.b armyPanelInput
    stz.b $3B
    jsr.w PackArmyDigits
    jsr.w DrawArmyTriple
    jsr.w WaitStrategyFrame
    jsr.w RestoreArmyText
    ply
    iny
    jmp.w ReadPanelCode
InsertArmyProductEnd:
.ENDS

; 44. Print the value at 7F58.
.BANK 3 SLOT 0
.ORG $0DE1
.SECTION "InsertArmyValue" FORCE
InsertArmyValue:
    phy
    jsr.w SaveArmyText
    lda.w $7F58
    sta.b armyPanelInput
    stz.b $3B
    jsr.w PackArmyDigits
    jsr.w DrawArmyTriple
    jsr.w WaitStrategyFrame
    jsr.w RestoreArmyText
    ply
    iny
    jmp.w ReadPanelCode
InsertArmyValueEnd:
.ENDS

; 45. Two key state changes without the marker.
.BANK 3 SLOT 0
.ORG $0DFD
.SECTION "WaitArmyContinue" FORCE
WaitArmyContinue:
    phy
    jsr.w SaveArmyText
    ldx.b armyKeys
    stx.b armyPrevious
WaitArmyContinueLoop08:
    jsr.w TickArmyEffects
    jsr.w PulseArmyColors
    jsr.w WaitStrategyFrame
    ldx.b armyPrevious
    cpx.b armyKeys
    beq WaitArmyContinueLoop08
    ldx.b armyKeys
    stx.b armyPrevious
WaitArmyContinueLoop1B:
    jsr.w TickArmyEffects
    jsr.w PulseArmyColors
    jsr.w WaitStrategyFrame
    ldx.b armyPrevious
    cpx.b armyKeys
    beq WaitArmyContinueLoop1B
    jsr.w PlayArmyEffectTen
    jsr.w RestoreArmyText
    ply
    iny
    jmp.w ReadPanelCode
WaitArmyContinueEnd:
.ENDS

; 46. Pick the first maximum over seven history bytes.
; Use the default label when all are zero.
.BANK 3 SLOT 0
.ORG $0E32
.SECTION "InsertArmyHistory" FORCE
InsertArmyHistory:
    phy
    jsr.w SaveArmyText
    lda.b #$06
    sta.b $32
    ldx.w #$0000
    stx.b $30
    lda.l wArmyHistory
    sta.b $2E
InsertArmyHistoryLoop13:
    inx
    lda.l wArmyHistory,x
    cmp.b $2E
    bcc InsertArmyHistoryAt22
    beq InsertArmyHistoryAt22
    sta.b $2E
    stx.b $30
InsertArmyHistoryAt22:
    dec.b $32
    bne InsertArmyHistoryLoop13
    ldy.w #$0080
    ldx.b $30
    lda.l wArmyHistory,x
    beq InsertArmyHistoryAt3F
    iny
    iny
    sty.b $30
    rep #$20
    txa
    asl a
    clc
    adc.b $30
    tay
    sep #$20
InsertArmyHistoryAt3F:
    tyx
    lda.b #$FD
    sta.b armyTextBank
    rep #$20
    lda.l $FDB000,x
    clc
    adc.w #$B094
    sta.b armyTextPtr
    sep #$20
    lda.b #$03
    jsr.w SetArmyTextLimit
    jsr.w DrawArmyText
    jsr.w WaitStrategyFrame
    jsr.w RestoreArmyText
    ply
    iny
    jmp.w ReadPanelCode
InsertArmyHistoryEnd:
.ENDS

; Count until newline, stop, blank or cursor limit.
; Treat bytes below 50 as two-byte codes after testing delimiters.
.BANK 3 SLOT 0
.ORG $0E97
.SECTION "MeasureArmyLabel" FORCE
MeasureArmyLabel:
    ldx.b armyTextPtr
    ldy.w #$0000
    sty.b $2C
MeasureArmyLabelLoop07:
    lda [armyTextPtr],y
    cmp.b #$24
    beq MeasureArmyLabelAt2B
    cmp.b #$2E
    beq MeasureArmyLabelAt2B
    cmp.l $FAB1EA
    beq MeasureArmyLabelAt2B
    cmp.b #$50
    bcc MeasureArmyLabelAt21
    iny
    inx
    inc.b $2C
    bra MeasureArmyLabelAt27
MeasureArmyLabelAt21:
    iny
    iny
    inx
    inx
    inc.b $2C
MeasureArmyLabelAt27:
    cpx.b armyTextEnd
    bcc MeasureArmyLabelLoop07
MeasureArmyLabelAt2B:
    lda.b $2C
    rts
MeasureArmyLabelEnd:
.ENDS
