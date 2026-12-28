; Check immunity at actor byte 63 then route to status bytes
; five or six. Recheck victory conditions even on failure.
.BANK 2 SLOT 0
.ORG $9F34
.SECTION "ApplyBattleStatus" FORCE
ApplyBattleStatus:
    ldy.w #$0063
    lda (battleTarget),y
    bit.b battleAttempts
    bne RejectCondition
    lda.b battleScale
    cmp.b #$05
    bne CheckSecondaryCondition
    jsr.w ApplyPrimaryCondition
    bra FinishStatusEffect
CheckSecondaryCondition:
    cmp.b #$06
    bne RejectCondition
    jsr.w ApplySecondaryCondition
    bra FinishStatusEffect
RejectCondition:
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
FinishStatusEffect:
    jsr.w CheckBattleEnd
    rts
ApplyBattleStatusEnd:
.ENDS

; Reject already fallen recipients. Bit 02 requires no other
; active condition. Timed conditions 38 initialize counter 0C.
.BANK 2 SLOT 0
.ORG $9F63
.SECTION "ApplyPrimaryCondition" FORCE
ApplyPrimaryCondition:
    ldx.b battleSlot
    phx
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$C0
    beq SelectPrimaryCondition
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    jmp.w EndPrimaryCondition
SelectPrimaryCondition:
    lda.b battlePower
    bit.b #$80
    beq CheckCondition40
    jsr.w ApplyClassDefeat
    bra EndPrimaryCondition
CheckCondition40:
    bit.b #$40
    beq CheckCondition02
    jsr.w CheckEnemyLifeException
    bne EndPrimaryCondition
    jsr.w SetCondition40
    bra EndPrimaryCondition
CheckCondition02:
    bit.b #$02
    beq CheckTimedCondition
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$FE
    bne EndPrimaryCondition
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$10
    sta (battleResult),y
    bra MergePrimaryCondition
CheckTimedCondition:
    bit.b #$38
    beq EndPrimaryCondition
    ldy.w #$0005
    lda (battleTarget),y
    ora.b #$01
    sta (battleTarget),y
MergePrimaryCondition:
    ldy.w #$0005
    lda (battleTarget),y
    ora.b battlePower
    sta (battleTarget),y
    lda.b battlePower
    bit.b #$38
    beq EndPrimaryCondition
    ldy.w #$000C
    sty.b battleSlot
    jsr.w ExtendConditionTimer
EndPrimaryCondition:
    plx
    stx.b battleSlot
    rts
ApplyPrimaryConditionEnd:
.ENDS

; Command BD has a party exception. On enemies invalidate
; the target slot. Reset secondary conditions and timers.
.BANK 2 SLOT 0
.ORG $9FD9
.SECTION "SetCondition40" FORCE
SetCondition40:
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne SetPrimary40
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$BD
    bne SetPrimary40
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra FinishCondition40
SetPrimary40:
    ldy.w #$0005
    lda.b #$40
    sta (battleTarget),y
    lda.b #$00
    ldy.w #$0006
    sta (battleTarget),y
    ldy.w #$0009
    sta (battleTarget),y
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne RemoveConditionEnemy
    ldy.w #$0007
    lda (battleTarget),y
    and.b #$80
    sta (battleTarget),y
    bra ClearConditionEffects
RemoveConditionEnemy:
    ldy.w #$0007
    lda.b #$80
    sta (battleTarget),y
    lda.b battleWindowFlags
    bit.b #$10
    beq TestCommandBD
    ldy.w #$0005
    lda (battleTarget),y
    ora.b #$04
    sta (battleTarget),y
TestCommandBD:
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$BD
    bne RemoveConditionWork
    jsr.w AddTargetPrize
RemoveConditionWork:
    jsr.w InvalidateTargetWork
ClearConditionEffects:
    ldy.w #$0008
    lda (battleTarget),y
    and.b #$C0
    sta (battleTarget),y
    ldx.b battleActor
    phx
    ldx.b battleTarget
    stx.b battleActor
    jsr.w ChooseBattleArmorClass
    plx
    stx.b battleActor
    jsr.w ClearTargetTimers
FinishCondition40:
    rts
SetCondition40End:
.ENDS

; Mask 20 flags a bank 1 target command. Timed low-nibble
; conditions use timer 0D.
.BANK 2 SLOT 0
.ORG $A061
.SECTION "ApplySecondaryCondition" FORCE
ApplySecondaryCondition:
    ldx.b battleSlot
    phx
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$C0
    beq SelectSecondaryCondition
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    bra EndSecondaryCondition
SelectSecondaryCondition:
    lda.b battlePower
    bit.b #$0F
    beq TestSecondary80
    jsr.w MergeBattleCondition
    bra CheckSecondaryTimer
TestSecondary80:
    bit.b #$80
    beq TestSecondary20
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$20
    sta (battleResult),y
    bra MergeSecondaryCondition
TestSecondary20:
    bit.b #$20
    beq MergeSecondaryCondition
    jsr.w LocateTargetCommand
    ldy.w #$0007
    lda (battleSlot),y
    cmp.b #$01
    bne MergeSecondaryCondition
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$10
    sta (battleResult),y
MergeSecondaryCondition:
    ldy.w #$0006
    lda (battleTarget),y
    ora.b battlePower
    sta (battleTarget),y
CheckSecondaryTimer:
    lda.b battlePower
    bit.b #$0F
    beq EndSecondaryCondition
    ldy.w #$000D
    sty.b battleSlot
    jsr.w ExtendConditionTimer
EndSecondaryCondition:
    plx
    stx.b battleSlot
    rts
ApplySecondaryConditionEnd:
.ENDS

; Clear short-lived bits before testing removal. Update both
; sides and the extra actor. Only eligible actors produce
; fourteen-byte result records.
.BANK 2 SLOT 0
.ORG $D288
.SECTION "TickBattleConditions" FORCE
TickBattleConditions:
    jsl.l ClearBattlePacket
    lda.b #$06
    sta.w wBattleMessage
    ldx.w #$153D
    stx.b battleCommand
    ldx.w #$0F1D
    stx.b battleResult
    ldx.w #$2280
    stx.b battleActor
    stz.b battleWorkA
TickPartyActor:
    lda.b battleWorkA
    pha
    jsl.l ClearRoundConditions
    ldy.w #$0006
    lda.b #$FF
    sta (battleCommand),y
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne AdvancePartyTick
    ldy.w #$0000
    lda.b battleWorkA
    sta (battleResult),y
    ldy.w #$000C
    sty.b battleSlot
    jsr.w DecayBattleCondition
    ldy.w #$000D
    sty.b battleSlot
    jsr.w DecayBattleCondition
    jsr.w DecayCombatModifiers
    ldx.w #$0003
    stx.b battleSlot
    jsr.w ComputeActorFlags
    inc.w $0F1C
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
AdvancePartyTick:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    inc a
    sta.b battleWorkA
    cmp.b battlePartySize
    bne TickPartyActor
    ldx.w #$1597
    stx.b battleCommand
    ldx.w #$2000
    stx.b battleActor
    stz.b battleWorkA
TickEnemyActor:
    lda.b battleWorkA
    pha
    jsl.l ClearRoundConditions
    ldy.w #$0006
    lda.b #$FF
    sta (battleCommand),y
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne AdvanceEnemyTick
    ldy.w #$0000
    lda.b battleWorkA
    ora.b #$80
    sta (battleResult),y
    ldy.w #$000C
    sty.b battleSlot
    jsr.w DecayBattleCondition
    ldy.w #$000D
    sty.b battleSlot
    jsr.w DecayBattleCondition
    jsr.w DecayCombatModifiers
    ldx.w #$0003
    stx.b battleSlot
    jsr.w ComputeActorFlags
    inc.w $0F1C
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
AdvanceEnemyTick:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    inc a
    sta.b battleWorkA
    cmp.b battleEnemyCount
    bne TickEnemyActor
    ldx.b battleSubject
    stx.b battleActor
    jsl.l ClearRoundConditions
    jsr.w PresentCommandResult
    jsr.w CheckLastMemberAction
    jsr.w RefreshBattleFormation
    lda.b battleFlags
    bit.b #$01
    rts
TickBattleConditionsEnd:
.ENDS

; Set timer to three times floor(old/4) less effective stat 21.
; At zero clear the corresponding condition mask.
.BANK 2 SLOT 0
.ORG $D38E
.SECTION "DecayBattleCondition" FORCE
DecayBattleCondition:
    ldy.w #$0021
    lda (battleActor),y
    sta.b battleWorkWord
    stz.b battleWorkWord+$1
    ldy.w #$0010
    lda (battleActor),y
    clc
    adc.b battleWorkWord
    jsr.w CapCombatStat
    sta.b battleWorkWord
    ldy.b battleSlot
    lda (battleActor),y
    beq EndConditionDecay
    lsr a
    lsr a
    sta.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    cmp.b battleWorkWord
    beq ClearExpiredTimer
    bcc ClearExpiredTimer
    sec
    sbc.b battleWorkWord
    sep #$20
    ldy.b battleSlot
    sta (battleActor),y
    bra EndConditionDecay
ClearExpiredTimer:
    sep #$20
    ldy.b battleSlot
    lda.b #$00
    sta (battleActor),y
    ldy.b battleSlot
    cpy.w #$000C
    bne ExpireSecondaryCondition
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$08
    beq ExpirePrimaryCondition
    ldx.b battleActor
    stx.b battleTarget
    jsr.w ReplaceBattleCondition
ExpirePrimaryCondition:
    ldy.w #$0005
    lda (battleActor),y
    and.b #$C7
    sta (battleActor),y
    bra EndConditionDecay
ExpireSecondaryCondition:
    ldy.w #$0006
    lda (battleActor),y
    and.b #$F0
    sta (battleActor),y
EndConditionDecay:
    rts
DecayBattleConditionEnd:
.ENDS

; Multiply modifiers 0E..12 by 3/4. Nonzero byte 13 grows by
; five. On reaching 64, reset conditions to 40 and clear timers.
.BANK 2 SLOT 0
.ORG $D3FE
.SECTION "DecayCombatModifiers" FORCE
DecayCombatModifiers:
    ldy.w #$000E
NextTemporaryStat:
    lda (battleActor),y
    beq AdvanceTemporaryStat
    sta.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    lsr a
    lsr a
    sep #$20
    sta (battleActor),y
AdvanceTemporaryStat:
    iny
    cpy.w #$0013
    bne NextTemporaryStat
    ldy.w #$0013
    lda (battleActor),y
    beq TestConditionOutcome
    clc
    adc.b #$05
    cmp.b #$40
    bcs CommitCondition40
    sta (battleActor),y
    bra TestConditionOutcome
CommitCondition40:
    ldy.w #$0005
    lda.b #$40
    sta (battleActor),y
    lda.b #$00
    ldy.w #$0006
    sta (battleActor),y
    ldy.w #$0009
    sta (battleActor),y
    ldy.w #$0007
    lda (battleActor),y
    and.b #$80
    sta (battleActor),y
    jsr.w ClearActorConditions
    ldy.w #$000C
    lda.b #$00
ClearExpiredModifier:
    sta (battleActor),y
    iny
    cpy.w #$0014
    bne ClearExpiredModifier
TestConditionOutcome:
    ldx.b battleActor
    stx.b battleTarget
    jsr.w CheckBattleEnd
    rts
DecayCombatModifiersEnd:
.ENDS
