; Copy slot zero and its saved options back to the field before
; restoring the original party size and formation.
.BANK 2 SLOT 0
.ORG $E2D6
.SECTION "RestorePairedMember" FORCE
RestorePairedMember:
    ldx.w #$2280
    stx.b battleTarget
    ldx.w #$F000
    stx.b battleActor
    jsl.l CopyBattleActor
    stz.b battleCommand
    stz.b $9F
    stz.b battleResult
    stz.b $A1
    jsl.l StoreOneBattleOption
    lda.w wBattleFormerCount
    sta.w wPartyCount
    lda.w wBattleFormerFormation
    sta.b battleFormation
    sta.w wBattleSetupFormation
    lda.b #$01
    sta.b battlePartySize
    rts
RestorePairedMemberEnd:
.ENDS

; Exclude the final guest from the placement-based return.
.BANK 2 SLOT 0
.ORG $E303
.SECTION "DropGuestAndRestore" FORCE
DropGuestAndRestore:
    dec.b battlePartySize
    jsr.w RestorePlacedMembers
    rts
DropGuestAndRestoreEnd:
.ENDS

; Copy the current participant back to its placement. Start another
; round if another member and opponent remain, otherwise restore field state.
.BANK 2 SLOT 0
.ORG $E309
.SECTION "FinishDuelMember" FORCE
FinishDuelMember:
    stz.b battleWorkA
    ldx.w #$0000
FinishDuelMemberLoop05:
    lda.w wBattlePlacement,x
    cmp.w wBattlePlacementFilter
    beq FinishDuelMemberAt12
    inc.b battleWorkA
    inx
    bra FinishDuelMemberLoop05
FinishDuelMemberAt12:
    lda.b battleWorkA
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex128
    clc
    adc.w #$F000
    sta.b battleActor
    sep #$20
    ldx.w #$2280
    stx.b battleTarget
    jsl.l CopyBattleActor
    stz.b battleCommand
    stz.b $9F
    lda.b battleWorkA
    sta.b battleResult
    stz.b $A1
    jsl.l StoreOneBattleOption
    lda.w wBattleDuelIndex
    cmp.w wBattleDuelParam
    bne FinishDuelMemberAt50
    lda.w wBattleDuelWins
    cmp.w wBattleDuelParam
    bne FinishDuelMemberAtB1
    jsr.w ShowDuelResult
    bra FinishDuelMemberAtB1
FinishDuelMemberAt50:
    inc.w wBattlePlacementFilter
    lda.w wBattlePlacementFilter
    cmp.b #$05
    beq FinishDuelMemberAtB1
    lda.b battleOutcome
    cmp.b #$01
    beq FinishDuelMemberAtB1
    jsr.w FindNextDuelSlot
    bne FinishDuelMemberAtB1
    lda.b battleOutcome
    cmp.b #$03
    beq FinishDuelMemberAt74
    lda.b #$16
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
FinishDuelMemberAt74:
    lda.b #$0D
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l ClearBattlePacket
    jsr.w SelectDuelMember
    bne FinishDuelMemberAtB1
    stz.b battleRound
    jsr.w RebuildPartyCombatStats
    jsl.l CountStandingParty
    lda.b #$00
    sta.b battleCommandSide
    jsr.w ShowDuelSlot
    ldx.w #$0000
    stx.w $0F46
    lda.b #$0B
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    lda.b battleFlags
    and.b #$FE
    sta.b battleFlags
    lda.b #$00
    sta.b battlePhase
    bra FinishDuelMemberAtBF
FinishDuelMemberAtB1:
    lda.w wBattleFormerCount
    sta.w wPartyCount
    lda.w wBattleFormerFormation
    sta.b battleFormation
    sta.w wBattleSetupFormation
FinishDuelMemberAtBF:
    rts
FinishDuelMemberEnd:
.ENDS

; Search up to six placements, stopping on the first FF.
.BANK 2 SLOT 0
.ORG $E3C9
.SECTION "FindNextDuelSlot" FORCE
FindNextDuelSlot:
    ldx.w #$0000
FindNextDuelSlotLoop03:
    lda.w wBattlePlacement,x
    cmp.b #$FF
    beq FindNextDuelSlotAt15
    cmp.w wBattlePlacementFilter
    beq FindNextDuelSlotAt19
    inx
    cpx.w #$0006
    bne FindNextDuelSlotLoop03
FindNextDuelSlotAt15:
    lda.b #$FF
    bra FindNextDuelSlotAt1B
FindNextDuelSlotAt19:
    lda.b #$00
FindNextDuelSlotAt1B:
    rts
FindNextDuelSlotEnd:
.ENDS

; Invert F323 for each active slot, transferring actor records
; and option pairs before restoring the saved formation.
.BANK 2 SLOT 0
.ORG $E3E5
.SECTION "RestorePlacedMembers" FORCE
RestorePlacedMembers:
    stz.b battleCommand
    stz.b $9F
    ldx.w #$2280
    stx.b battleTarget
    stz.b battleWorkA
RestorePlacedMembersLoop0B:
    ldx.w #$0000
RestorePlacedMembersLoop0E:
    lda.w wBattlePlacement,x
    cmp.b battleWorkA
    beq RestorePlacedMembersAt1D
    inx
    cpx.w #$0006
    bne RestorePlacedMembersLoop0E
    bra RestorePlacedMembersAt4D
RestorePlacedMembersAt1D:
    rep #$20
    txa
    sta.b battleResult
    jsr.w ScaleBattleIndex128
    clc
    adc.w #$F000
    sta.b battleActor
    sep #$20
    jsl.l CopyBattleActor
    jsl.l StoreOneBattleOption
    rep #$20
    inc.b battleCommand
    inc.b battleCommand
    lda.b battleTarget
    clc
    adc.w #$0080
    sta.b battleTarget
    sep #$20
    inc.b battleWorkA
    lda.b battleWorkA
    cmp.b battlePartySize
    bne RestorePlacedMembersLoop0B
RestorePlacedMembersAt4D:
    lda.w wBattleFormerCount
    sta.w wPartyCount
    lda.w wBattleFormerFormation
    sta.b battleFormation
    sta.w wBattleSetupFormation
    rts
RestorePlacedMembersEnd:
.ENDS
