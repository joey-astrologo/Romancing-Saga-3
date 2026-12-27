; Isolated routine, no known caller. Wait floor((party+enemy)/10)
; iterations with both effect updates per frame.
.BANK 3 SLOT 0
.ORG $56FE
.SECTION "DelayByArmySize" FORCE
DelayByArmySize:
    sep #$20
    lda.w wArmyPartyCount
    clc
    adc.w wArmyEnemyCount
    sta.b armyDividend
    stz.b $71
    lda.b #$0A
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    sta.b $4A
    beq DelayByArmySizeAt27
DelayByArmySizeLoop1A:
    jsr.w TickArmyEffects
    jsr.w PulseArmyColors
    jsr.w WaitStrategyFrame
    dec.b $4A
    bne DelayByArmySizeLoop1A
DelayByArmySizeAt27:
    rts
DelayByArmySizeEnd:
.ENDS

; Skip to the text check if either group list is empty.
; Otherwise remember the current message and start the EF script
; from the enemy preset with Y at zero.
.BANK 3 SLOT 0
.ORG $5749
.SECTION "StartArmyScript" FORCE
StartArmyScript:
    lda.w wArmyPartyGroups
    beq CloseArmyScript
    lda.w wArmyEnemyGroups
    beq CloseArmyScript
    rep #$20
    lda.w $0080
    sta.w $0082
    lda.w $7C6A
    sta.b armyScript
    sep #$20
    lda.b #$EF
    sta.b armyScriptBank
    ldy.w #$0000
StartArmyScriptEnd:
.ENDS
