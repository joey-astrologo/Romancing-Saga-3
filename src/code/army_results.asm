; Condition 0001 when remaining enemy count equals exclusions.
.BANK 3 SLOT 0
.ORG $5EBB
.SECTION "ArmyTestEnemyEmpty" FORCE
ArmyTestEnemyEmpty:
    lda.w wArmyEnemyCount
    sec
    sbc.w wArmyEnemyExcluded
    bne EnemyCountNonzero
    rep #$20
    lda.w #$0001
    tsb.w wArmyConditions
    sep #$20
EnemyCountNonzero:
    rts
ArmyTestEnemyEmptyEnd:
.ENDS

; Condition 0002 for party exhaustion.
.BANK 3 SLOT 0
.ORG $5ECF
.SECTION "ArmyTestPartyEmpty" FORCE
ArmyTestPartyEmpty:
    lda.w wArmyPartyCount
    sec
    sbc.w wArmyPartyExcluded
    bne PartyCountNonzero
    rep #$20
    lda.w #$0002
    tsb.w wArmyConditions
    sep #$20
PartyCountNonzero:
    rts
ArmyTestPartyEmptyEnd:
.ENDS

; Condition 0004 for no enemy groups.
.BANK 3 SLOT 0
.ORG $5EE3
.SECTION "ArmyTestEnemyGroups" FORCE
ArmyTestEnemyGroups:
    lda.w wArmyEnemyGroups
    bne EnemyGroupsNonzero
    rep #$20
    lda.w #$0004
    tsb.w wArmyConditions
    sep #$20
EnemyGroupsNonzero:
    rts
ArmyTestEnemyGroupsEnd:
.ENDS

; Condition 0008 for no party groups.
.BANK 3 SLOT 0
.ORG $5EF3
.SECTION "ArmyTestPartyGroups" FORCE
ArmyTestPartyGroups:
    lda.w wArmyPartyGroups
    bne PartyGroupsNonzero
    rep #$20
    lda.w #$0008
    tsb.w wArmyConditions
    sep #$20
PartyGroupsNonzero:
    rts
ArmyTestPartyGroupsEnd:
.ENDS

; Condition 0010 for enemy order 05.
.BANK 3 SLOT 0
.ORG $5F03
.SECTION "ArmyTestEnemyOrderFive" FORCE
ArmyTestEnemyOrderFive:
    lda.w wArmyEnemyOrder
    cmp.b #$05
    bne EnemyOrderOther
    rep #$20
    lda.w #$0010
    tsb.w wArmyConditions
    sep #$20
EnemyOrderOther:
    rts
ArmyTestEnemyOrderFiveEnd:
.ENDS

; Condition 0020 for party order 05.
.BANK 3 SLOT 0
.ORG $5F15
.SECTION "ArmyTestPartyOrderFive" FORCE
ArmyTestPartyOrderFive:
    lda.w wArmyPartyOrder
    cmp.b #$05
    bne PartyOrderOther
    rep #$20
    lda.w #$0020
    tsb.w wArmyConditions
    sep #$20
PartyOrderOther:
    rts
ArmyTestPartyOrderFiveEnd:
.ENDS

; Exclude both counters. Enemy advantage sets 0040,
; equal sets 0080 and party advantage leaves both clear.
.BANK 3 SLOT 0
.ORG $5F27
.SECTION "ArmyCompareStrength" FORCE
ArmyCompareStrength:
    lda.w wArmyPartyCount
    sec
    sbc.w wArmyPartyExcluded
    sta.b armyTemp
    lda.w wArmyEnemyCount
    sec
    sbc.w wArmyEnemyExcluded
    cmp.b armyTemp
    bcc PartyStronger
    rep #$20
    beq ArmyEqualStrength
    lda.w #$0040
    bra StoreStrengthTest
ArmyEqualStrength:
    lda.w #$0080
StoreStrengthTest:
    tsb.w wArmyConditions
    sep #$20
PartyStronger:
    rts
ArmyCompareStrengthEnd:
.ENDS

; FF sentinel in enemy leader record.
.BANK 3 SLOT 0
.ORG $5F4D
.SECTION "ArmyIfNoEnemyLeader" FORCE
ArmyIfNoEnemyLeader:
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcc EnemyLeaderPresent
    jmp.w ArmyJump
EnemyLeaderPresent:
    iny
    iny
    rts
ArmyIfNoEnemyLeaderEnd:
.ENDS

; Store byte immediately before enemy exclusions.
.BANK 3 SLOT 0
.ORG $5F5A
.SECTION "ArmySaveEnemyCounter" FORCE
ArmySaveEnemyCounter:
    tax
    lda.w $6CED
    sta.w wArmyRegisters,x
    iny
    rts
ArmySaveEnemyCounterEnd:
.ENDS

; Store byte immediately before party exclusions.
.BANK 3 SLOT 0
.ORG $5F63
.SECTION "ArmySavePartyCounter" FORCE
ArmySavePartyCounter:
    tax
    lda.w $6CEA
    sta.w wArmyRegisters,x
    iny
    rts
ArmySavePartyCounterEnd:
.ENDS

; Class count at most the supplied bound.
.BANK 3 SLOT 0
.ORG $5F6C
.SECTION "ArmyIfEnemyTypeAtMost" FORCE
ArmyIfEnemyTypeAtMost:
    tax
    lda.w wArmyEnemyTypes,x
CompareArmyType:
    iny
    cmp [armyScript],y
    beq TakeArmyTypeBranch
    bcs SkipArmyTypeBranch
TakeArmyTypeBranch:
    iny
    jmp.w ArmyJump
SkipArmyTypeBranch:
    iny
    iny
    iny
    rts
ArmyIfEnemyTypeAtMostEnd:
.ENDS

; Reuse the enemy comparison after party lookup.
.BANK 3 SLOT 0
.ORG $5F7F
.SECTION "ArmyIfPartyTypeAtMost" FORCE
ArmyIfPartyTypeAtMost:
    tax
    lda.w wArmyPartyTypes,x
    bra CompareArmyType
ArmyIfPartyTypeAtMostEnd:
.ENDS

; Word mask must be contained in 7F61. Consume the
; mask and either jump or skip a word.
.BANK 3 SLOT 0
.ORG $5F85
.SECTION "ArmyIfConditions" FORCE
ArmyIfConditions:
    rep #$20
    lda [armyScript],y
    and.w wArmyConditions
    cmp [armyScript],y
    sep #$20
    bne SkipArmyConditions
    iny
    iny
    jmp.w ArmyJump
SkipArmyConditions:
    iny
    iny
    iny
    iny
    rts
ArmyIfConditionsEnd:
.ENDS

; OR into the shared field result. Goblin script passes
; 80 for a win and 08 for a loss.
.BANK 3 SLOT 0
.ORG $5F9C
.SECTION "ArmyReturnBits" FORCE
ArmyReturnBits:
    ora.l wStrategyResult
    sta.l wStrategyResult
    iny
    rts
ArmyReturnBitsEnd:
.ENDS

; Branch for 00, 10, 20 or 30 in the low six bits.
.BANK 3 SLOT 0
.ORG $5FA6
.SECTION "ArmyIfUndecided" FORCE
ArmyIfUndecided:
    lda.w wArmyConditions
    and.b #$3F
    beq TakeUndecidedBranch
    cmp.b #$10
    beq TakeUndecidedBranch
    cmp.b #$20
    beq TakeUndecidedBranch
    cmp.b #$30
    bne SkipUndecidedBranch
TakeUndecidedBranch:
    jmp.w ArmyJump
SkipUndecidedBranch:
    iny
    iny
    rts
ArmyIfUndecidedEnd:
.ENDS

; Force high bit of parameter.
.BANK 3 SLOT 0
.ORG $5FBF
.SECTION "ArmySetPendingByte" FORCE
ArmySetPendingByte:
    sta.w $7F63
    lda.b #$80
    tsb.w $7F63
    iny
    rts
ArmySetPendingByteEnd:
.ENDS

; Compare character ID at the first party slot.
.BANK 3 SLOT 0
.ORG $5FC9
.SECTION "ArmyIfLeaderID" FORCE
ArmyIfLeaderID:
    ldx.w #$0000
    cmp.l wPartyLeaderLong,x
    bne SkipLeaderID
    iny
    jmp.w ArmyJump
SkipLeaderID:
    iny
    iny
    iny
    rts
ArmyIfLeaderIDEnd:
.ENDS

; Scan 80-byte character records using the active count.
.BANK 3 SLOT 0
.ORG $5FDA
.SECTION "ArmyIfMemberID" FORCE
ArmyIfMemberID:
    sta.b armyCounter
    lda.l wPartyCountLong
    sta.b armyTemp
    ldx.w #$0000
SearchArmyMember:
    lda.l wPartyLeaderLong,x
    cmp.b armyCounter
    bne AdvanceArmyMember
    iny
    jmp.w ArmyJump
AdvanceArmyMember:
    rep #$20
    txa
    clc
    adc.w #$0080
    tax
    sep #$20
    dec.b armyTemp
    bne SearchArmyMember
    iny
    iny
    iny
    rts
ArmyIfMemberIDEnd:
.ENDS

; Fill the first vacant party order, then derive its paired byte.
.BANK 3 SLOT 0
.ORG $6003
.SECTION "ArmyLearnOrder" FORCE
ArmyLearnOrder:
    sta.b armyCounter
    lda.b #$08
    sta.b armyTemp
    ldx.w #$0000
FindOrderVacancy:
    lda.w wArmyPartyOrders,x
    cmp.b #$FF
    beq AddArmyOrder
    inx
    dec.b armyTemp
    bne FindOrderVacancy
    bra DoneLearningOrder
AddArmyOrder:
    lda.b #$00
    xba
    lda.b armyCounter
    sta.w wArmyPartyOrders,x
    jsr.w GetArmyOrderUses
    sta.w $6F1F,x
DoneLearningOrder:
    iny
    rts
ArmyLearnOrderEnd:
.ENDS

; Clear message mode bit before B6D5.
.BANK 3 SLOT 0
.ORG $602A
.SECTION "ArmyMessageClear" FORCE
ArmyMessageClear:
    phy
    pha
    lda.b #$01
    trb.b armyMessageMode
    pla
    jsr.w PlayArmyProgramEntry
    ply
    iny
    rts
ArmyMessageClearEnd:
.ENDS

; Set message mode bit before B6D5.
.BANK 3 SLOT 0
.ORG $6037
.SECTION "ArmyMessageSet" FORCE
ArmyMessageSet:
    phy
    pha
    lda.b #$01
    tsb.b armyMessageMode
    pla
    jsr.w PlayArmyProgramEntry
    ply
    iny
    rts
ArmyMessageSetEnd:
.ENDS

; Call 65FA preserving stream position.
.BANK 3 SLOT 0
.ORG $6044
.SECTION "ArmyRunLeaderService" FORCE
ArmyRunLeaderService:
    phy
    jsr.w WaitArmyOrder
    ply
    rts
ArmyRunLeaderServiceEnd:
.ENDS

; Increment indexed script byte modulo 256.
.BANK 3 SLOT 0
.ORG $604A
.SECTION "ArmyIncrementRegister" FORCE
ArmyIncrementRegister:
    tax
    inc.w wArmyRegisters,x
    iny
    rts
ArmyIncrementRegisterEnd:
.ENDS

; Branch on enemy order lock.
.BANK 3 SLOT 0
.ORG $6050
.SECTION "ArmyIfEnemyLocked" FORCE
ArmyIfEnemyLocked:
    lda.b #$20
    bit.b armyOrderLock
    beq SkipEnemyLocked
    jmp.w ArmyJump
SkipEnemyLocked:
    iny
    iny
    rts
ArmyIfEnemyLockedEnd:
.ENDS

; Run C2 with scenario 19. Clear the corresponding leader
; unit field 16 on return codes 2 in each result nibble.
.BANK 3 SLOT 0
.ORG $605C
.SECTION "ArmyNestedEncounter" FORCE
ArmyNestedEncounter:
    sta.l $7E1306
    iny
    lda [armyScript],y
    sta.l $7EF4A4
    phy
    lda.b #$00
    sta.l $7E1307
    sta.l $7E1308
    sta.l $7E1309
    sta.l $7E130A
    sta.l $7E130B
    sta.l $7E130C
    lda.b #$19
    sta.l $7E1314
    lda.b #$00
    sta.l $7EF4A2
    sta.l wStrategyResult
    jsr.w FadeArmyPresentation
    jsl.l BattleServices
    lda.b #$70
    sta.l cpuMailbox
    lda.b #$02
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
    jsr.w RestoreArmyPresentation
    lda.l wStrategyResult
    and.b #$F0
    cmp.b #$20
    bne CheckNestedEnemy
    ldx.w wArmyPartyUnit
    stz.w $0016,x
CheckNestedEnemy:
    lda.l wStrategyResult
    and.b #$0F
    cmp.b #$02
    bne FinishNestedEncounter
    ldx.w wArmyEnemyUnit
    stz.w $0016,x
FinishNestedEncounter:
    ply
    iny
    rts
ArmyNestedEncounterEnd:
.ENDS

; Clear one bit in the FAD9 array.
.BANK 3 SLOT 0
.ORG $60CF
.SECTION "ArmyClearPersistentBit" FORCE
ArmyClearPersistentBit:
    jsr.w FindArmyByteBit
    ldx.b armyCounter
    lda.b #$FF
    sec
    sbc.b armyTemp
    and.l wArmyFlags,x
    sta.l wArmyFlags,x
    iny
    rts
ArmyClearPersistentBitEnd:
.ENDS

; Set one bit in the same array.
.BANK 3 SLOT 0
.ORG $60E3
.SECTION "ArmySetPersistentBit" FORCE
ArmySetPersistentBit:
    jsr.w FindArmyByteBit
    ldx.b armyCounter
    lda.l wArmyFlags,x
    ora.b armyTemp
    sta.l wArmyFlags,x
    iny
    rts
ArmySetPersistentBitEnd:
.ENDS

; Branch on any masked result bit.
.BANK 3 SLOT 0
.ORG $60F4
.SECTION "ArmyIfResultBits" FORCE
ArmyIfResultBits:
    sta.b armyTemp
    lda.l wStrategyResult
    bit.b armyTemp
    beq SkipResultBits
    iny
    jmp.w ArmyJump
SkipResultBits:
    iny
    iny
    iny
    rts
ArmyIfResultBitsEnd:
.ENDS

; Use party half of the order handler pair unless locked.
.BANK 3 SLOT 0
.ORG $6106
.SECTION "ArmyIssuePartySlot" FORCE
ArmyIssuePartySlot:
    phy
    tax
    lda.b armyOrderLock
    bit.b #$10
    bne FinishPartySlot
    lda.w wArmyPartyOrders,x
    sta.w wArmyOrder
    rep #$20
    asl a
    asl a
    tax
    sta.w wArmyOrderOffset
    sep #$20
    jsr (ArmyOrderStarts,x)
FinishPartySlot:
    ply
    iny
    rts
ArmyIssuePartySlotEnd:
.ENDS

; Test the whole CE word for nonzero.
.BANK 3 SLOT 0
.ORG $6124
.SECTION "ArmyIfWordCE" FORCE
ArmyIfWordCE:
    ldx.b $CE
    beq SkipWordCE
    jmp.w ArmyJump
SkipWordCE:
    iny
    iny
    rts
ArmyIfWordCEEnd:
.ENDS

; Replace the default FFFF word at 7F68.
.BANK 3 SLOT 0
.ORG $612E
.SECTION "ArmySetParameter68" FORCE
ArmySetParameter68:
    sta.w $7F68
    iny
    lda [armyScript],y
    sta.w $7F69
    iny
    rts
ArmySetParameter68End:
.ENDS

; Clear mode bit, wait for frame then enter B6F0.
.BANK 3 SLOT 0
.ORG $6139
.SECTION "ArmyWaitAndMessage" FORCE
ArmyWaitAndMessage:
    phy
    pha
    lda.b #$01
    trb.b armyMessageMode
    jsr.w WaitStrategyFrame
    pla
    jsr.w PlayPrimaryCaption
    ply
    iny
    rts
ArmyWaitAndMessageEnd:
.ENDS

; Set scenario parameter at 7F66.
.BANK 3 SLOT 0
.ORG $6149
.SECTION "ArmySetParameter66" FORCE
ArmySetParameter66:
    sta.w $7F66
    iny
    lda [armyScript],y
    sta.w $7F67
    iny
    rts
ArmySetParameter66End:
.ENDS

; Set scenario parameter at 7F64.
.BANK 3 SLOT 0
.ORG $6154
.SECTION "ArmySetParameter64" FORCE
ArmySetParameter64:
    sta.w $7F64
    iny
    lda [armyScript],y
    sta.w $7F65
    iny
    rts
ArmySetParameter64End:
.ENDS

; Compare register and immediate for equality.
.BANK 3 SLOT 0
.ORG $615F
.SECTION "ArmyCompareLiteral" FORCE
ArmyCompareLiteral:
    tax
    lda.w wArmyRegisters,x
    iny
    cmp [armyScript],y
    bne SkipCompareLiteral
    iny
    jmp.w ArmyJump
SkipCompareLiteral:
    iny
    iny
    iny
    rts
ArmyCompareLiteralEnd:
.ENDS

; Branch if register below immediate.
.BANK 3 SLOT 0
.ORG $6170
.SECTION "ArmyCompareBelow" FORCE
ArmyCompareBelow:
    tax
    lda.w wArmyRegisters,x
    iny
    cmp [armyScript],y
    bcs SkipCompareBelow
    iny
    jmp.w ArmyJump
SkipCompareBelow:
    iny
    iny
    iny
    rts
ArmyCompareBelowEnd:
.ENDS

; Direct ID. Require unlocked and zero from validation at 4A4F.
.BANK 3 SLOT 0
.ORG $6181
.SECTION "ArmyIssueEnemyOrder" FORCE
ArmyIssueEnemyOrder:
    phy
    sta.b armyCounter
    lda.b armyOrderLock
    bit.b #$20
    bne FinishEnemyOrder
    lda.b armyCounter
    jsr.w CheckEnemyOrderLock
    bne FinishEnemyOrder
    lda.b armyCounter
    sta.w wArmyOrder
    rep #$20
    asl a
    asl a
    tax
    sta.w wArmyOrderOffset
    sep #$20
    jsr (ArmyOrderStarts+2,x)
FinishEnemyOrder:
    ply
    iny
    rts
ArmyIssueEnemyOrderEnd:
.ENDS

; Direct party order ID when unlocked.
.BANK 3 SLOT 0
.ORG $61A6
.SECTION "ArmyIssuePartyOrder" FORCE
ArmyIssuePartyOrder:
    phy
    sta.b armyCounter
    lda.b armyOrderLock
    bit.b #$10
    bne FinishPartyOrder
    lda.b armyCounter
    sta.w wArmyOrder
    rep #$20
    asl a
    asl a
    tax
    sta.w wArmyOrderOffset
    sep #$20
    jsr (ArmyOrderStarts,x)
FinishPartyOrder:
    ply
    iny
    rts
ArmyIssuePartyOrderEnd:
.ENDS

; Write enemy leader record byte zero.
.BANK 3 SLOT 0
.ORG $61C4
.SECTION "ArmySetEnemyLeader" FORCE
ArmySetEnemyLeader:
    sta.w wArmyEnemyLeader
    iny
    rts
ArmySetEnemyLeaderEnd:
.ENDS

; Set message mode and pass saved byte F0.
.BANK 3 SLOT 0
.ORG $61C9
.SECTION "ArmyRepeatMessage" FORCE
ArmyRepeatMessage:
    phy
    lda.b #$01
    tsb.b armyMessageMode
    lda.b $F0
    jsr.w PlayPrimaryCaption
    ply
    rts
ArmyRepeatMessageEnd:
.ENDS

; OR operand into battle state.
.BANK 3 SLOT 0
.ORG $61D5
.SECTION "ArmySetState" FORCE
ArmySetState:
    tsb.b armyState
    iny
    rts
ArmySetStateEnd:
.ENDS

; Branch if the selected FAD9 bit is set.
.BANK 3 SLOT 0
.ORG $61D9
.SECTION "ArmyIfPersistentBit" FORCE
ArmyIfPersistentBit:
    jsr.w FindArmyByteBit
    ldx.b armyCounter
    lda.l wArmyFlags,x
    bit.b armyTemp
    beq SkipPersistentBit
    iny
    jmp.w ArmyJump
SkipPersistentBit:
    iny
    iny
    iny
    rts
ArmyIfPersistentBitEnd:
.ENDS

; Compare one enemy order slot with a literal.
.BANK 3 SLOT 0
.ORG $61EE
.SECTION "ArmyIfEnemySlot" FORCE
ArmyIfEnemySlot:
    iny
    tax
    lda.w wArmyEnemyOrders,x
    cmp [armyScript],y
    bne SkipEnemySlot
    iny
    jmp.w ArmyJump
SkipEnemySlot:
    iny
    iny
    iny
    rts
ArmyIfEnemySlotEnd:
.ENDS

; Test the shared D2 countdown.
.BANK 3 SLOT 0
.ORG $61FF
.SECTION "ArmyIfTimerWord" FORCE
ArmyIfTimerWord:
    ldx.b armyTimer
    beq SkipTimerWord
    jmp.w ArmyJump
SkipTimerWord:
    iny
    iny
    rts
ArmyIfTimerWordEnd:
.ENDS

; Set the countdown word and initialize 3E5D graphics state.
.BANK 3 SLOT 0
.ORG $6209
.SECTION "ArmyStartCountdown" FORCE
ArmyStartCountdown:
    sta.b armyTimer
    iny
    lda [armyScript],y
    sta.b $D3
    rep #$20
    lda.w #$0000
    sta.w $3E5F
    lda.w #$E001
    sta.w $3E5D
    sep #$20
    iny
    rts
ArmyStartCountdownEnd:
.ENDS

; Send operand through 735D and wait for frame.
.BANK 3 SLOT 0
.ORG $6222
.SECTION "ArmyDisplayAndWait" FORCE
ArmyDisplayAndWait:
    jsr.w LoadArmyTerrain
    jsr.w WaitStrategyFrame
    iny
    rts
ArmyDisplayAndWaitEnd:
.ENDS

; Single parameter passed to display service 32B3.
.BANK 3 SLOT 0
.ORG $622A
.SECTION "ArmyDisplay32B3" FORCE
ArmyDisplay32B3:
    jsr.w PlayArmyEffect18
    iny
    rts
ArmyDisplay32B3End:
.ENDS

; Single parameter passed to display service 325C.
.BANK 3 SLOT 0
.ORG $622F
.SECTION "ArmyDisplay325C" FORCE
ArmyDisplay325C:
    jsr.w UploadArmyEffect
    iny
    rts
ArmyDisplay325CEnd:
.ENDS

; No operands consumed.
.BANK 3 SLOT 0
.ORG $6234
.SECTION "ArmyRefresh3287" FORCE
ArmyRefresh3287:
    jsr.w StopArmyEffect
    rts
ArmyRefresh3287End:
.ENDS

; Rebuild the two class histograms.
.BANK 3 SLOT 0
.ORG $6238
.SECTION "ArmyRecount" FORCE
ArmyRecount:
    phy
    jsr.w CountSurvivingArmyTypes
    ply
    rts
ArmyRecountEnd:
.ENDS

; Replace indexed timer word without testing the armed flag.
.BANK 3 SLOT 0
.ORG $623E
.SECTION "ArmyReplaceTimer" FORCE
ArmyReplaceTimer:
    sta.b armyTemp
    tax
    iny
    lda.b armyTemp
    asl a
    tax
    rep #$20
    lda [armyScript],y
    sta.w wArmyTimers,x
    sep #$20
    iny
    iny
    rts
ArmyReplaceTimerEnd:
.ENDS

; Update first enemy marker and associated object,
; subtracting 10 from both horizontal fields.
.BANK 3 SLOT 0
.ORG $6252
.SECTION "ArmyMoveEnemyMarker" FORCE
ArmyMoveEnemyMarker:
    phy
    lda.b #$48
    jsr.w PlayArmyEffect19
    lda.b #$1E
    sta.w $75C9
    lda.b #$02
    sta.w $75CB
    sta.b $7D
    lda.b #$00
    xba
    lda.w $75CA
    sta.b $7C
    rep #$20
    asl a
    asl a
    tax
    lda.w #$6784
    sta.w $75CC
    sta.w $3E27,x
    sep #$20
    lda.w $75D0
    sec
    sbc.b #$10
    sta.w $75D0
    sta.w $3E26,x
    jsr.w SetArmyObjectBits
    ply
    rts
ArmyMoveEnemyMarkerEnd:
.ENDS

; Fixed message 0E followed by display code 06.
.BANK 3 SLOT 0
.ORG $628D
.SECTION "ArmyClosingMessage" FORCE
ArmyClosingMessage:
    phy
    jsr.w WaitStrategyFrame
    lda.b #$01
    trb.b armyMessageMode
    lda.b #$0E
    jsr.w PlayPrimaryCaption
    jsr.w WaitStrategyFrame
    lda.b #$00
    xba
    lda.b #$06
    jsr.w LoadArmyTerrain
    ply
    rts
ArmyClosingMessageEnd:
.ENDS

; Follow nested index lists. Exclude inactive units, stop
; when an eligible unit has byte 01 bit zero set.
.BANK 3 SLOT 0
.ORG $62A7
.SECTION "ScanArmyPartyGroup" FORCE
ScanArmyPartyGroup:
    lda.w $6CFA,y
    sta.b armyCounter
ReadPartyList:
    phy
    lda.w $6CFD,y
    jsr.w IndexArmySquad
    lda.w $6E2D,x
    sta.b $30
    beq NextPartyList
    rep #$20
    lda.w $6E2B,x
    tay
    sep #$20
ReadPartyUnit:
    phy
    lda.w $6EAB,y
    jsr.w IndexArmyTroop
    lda.w $6F31,x
    bit.b #$80
    bne NextPartyUnit
    dec.b $30
    bit.b #$60
    bne NextPartyUnit
    lda.w $6F32,x
    bit.b #$01
    beq NextPartyUnit
    lda.b #$01
    tsb.b armyTemp
    ply
    ply
    bra DonePartyGroup
NextPartyUnit:
    ply
    iny
    lda.b $30
    bne ReadPartyUnit
NextPartyList:
    ply
    iny
    dec.b armyCounter
    bne ReadPartyList
DonePartyGroup:
    rts
ScanArmyPartyGroupEnd:
.ENDS

; Mirrored scan using enemy group and unit arrays.
.BANK 3 SLOT 0
.ORG $62F2
.SECTION "ScanArmyEnemyGroup" FORCE
ScanArmyEnemyGroup:
    lda.w $7C87,y
    sta.b armyCounter
ReadEnemyList:
    phy
    lda.w $7C8A,y
    jsr.w IndexArmySquad
    lda.w $7DBA,x
    sta.b $30
    beq NextEnemyList
    rep #$20
    lda.w $7DB8,x
    tay
    sep #$20
ReadEnemyUnit:
    phy
    lda.w $7E38,y
    jsr.w IndexArmyTroop
    lda.w $75C1,x
    bit.b #$80
    bne NextEnemyUnit
    dec.b $30
    bit.b #$60
    bne NextEnemyUnit
    lda.w $75C2,x
    bit.b #$01
    beq NextEnemyUnit
    lda.b #$01
    tsb.b armyTemp
    ply
    ply
    bra DoneEnemyGroup
NextEnemyUnit:
    ply
    iny
    lda.b $30
    bne ReadEnemyUnit
NextEnemyList:
    ply
    iny
    dec.b armyCounter
    bne ReadEnemyList
DoneEnemyGroup:
    rts
ScanArmyEnemyGroupEnd:
.ENDS
