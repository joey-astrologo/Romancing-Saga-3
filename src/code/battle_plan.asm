; Reset the count at 0A4E and invalidate the next 31 bytes.
.BANK 62 SLOT 0
.ORG $D763
.SECTION "ClearBattleCandidates" FORCE
ClearBattleCandidates:
    stz.w wBattleChoiceCount
    ldy.w #$001F
    ldx.w #$0000
    lda.b #$FF
ClearBattleCandidatesLoop0B:
    sta.w wBattleChoices,x
    inx
    dey
    bne ClearBattleCandidatesLoop0B
    rtl
ClearBattleCandidatesEnd:
.ENDS

; Compare command ID against two FE lists specified by A4/A6
; and 8A/8C. Offset FFFF disables a list. Zero indicates membership.
.BANK 62 SLOT 0
.ORG $D776
.SECTION "FilterBattleCandidate" FORCE
FilterBattleCandidate:
    ldx.b $A4
    phx
    ldx.b $A6
    phx
    ldx.b battleWorkWord
    phx
    ldx.b battleTerm
    phx
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleWorkA
    ldx.b $A4
    cpx.w #$FFFF
    beq FilterBattleCandidateAt27
FilterBattleCandidateLoop1A:
    lda.l romArtCategories,x
    cmp.b battleWorkA
    beq FilterBattleCandidateAt4B
    inx
    dec.b battleWorkWord
    bne FilterBattleCandidateLoop1A
FilterBattleCandidateAt27:
    ldx.b $A6
    cpx.w #$FFFF
    beq FilterBattleCandidateAt3B
FilterBattleCandidateLoop2E:
    lda.l romArtCategories,x
    cmp.b battleWorkA
    beq FilterBattleCandidateAt4B
    inx
    dec.b battleTerm
    bne FilterBattleCandidateLoop2E
FilterBattleCandidateAt3B:
    plx
    stx.b battleTerm
    plx
    stx.b battleWorkWord
    plx
    stx.b $A6
    plx
    stx.b $A4
    lda.b #$FF
    bra FilterBattleCandidateAt59
FilterBattleCandidateAt4B:
    plx
    stx.b battleTerm
    plx
    stx.b battleWorkWord
    plx
    stx.b $A6
    plx
    stx.b $A4
    lda.b #$00
FilterBattleCandidateAt59:
    rtl
FilterBattleCandidateEnd:
.ENDS

; Repeatedly remove the last highest scoring entry, copying
; only the ID to 0A4F. Stop once all are FF.
.BANK 62 SLOT 0
.ORG $D7D0
.SECTION "SortBattleCandidates" FORCE
SortBattleCandidates:
    ldy.w #$0000
SortBattleCandidatesLoop03:
    stz.b battleWorkA
    ldx.w #$FFFF
    stx.b battleResult
    ldx.w #$0000
    lda.w wBattleChoiceCount
SortBattleCandidatesLoop10:
    pha
    lda.w wBattleChoiceScores,x
    cmp.b #$FF
    beq SortBattleCandidatesAt23
    lda.w $0A5A,x
    cmp.b battleWorkA
    bcc SortBattleCandidatesAt23
    sta.b battleWorkA
    stx.b battleResult
SortBattleCandidatesAt23:
    inx
    inx
    pla
    dec a
    bne SortBattleCandidatesLoop10
    ldx.b battleResult
    cpx.w #$FFFF
    beq SortBattleCandidatesAt3E
    lda.w wBattleChoiceScores,x
    sta.w wBattleChoices,y
    lda.b #$FF
    sta.w wBattleChoiceScores,x
    iny
    bra SortBattleCandidatesLoop03
SortBattleCandidatesAt3E:
    rtl
SortBattleCandidatesEnd:
.ENDS

; Search D7 at the base in 146C for command byte five.
.BANK 62 SLOT 0
.ORG $D80F
.SECTION "FindBattleKey" FORCE
FindBattleKey:
    ldy.w #$0005
    lda (battleCommand),y
    sta.b battleWorkA
    ldx.w wBattleKeyList
    stx.b battleNamePtr
    lda.b #$D7
    sta.b $AC
FindBattleKeyLoop10:
    lda [battleNamePtr]
    cmp.b battleWorkA
    beq FindBattleKeyAt1D
    ldx.b battleNamePtr
    inx
    stx.b battleNamePtr
    bra FindBattleKeyLoop10
FindBattleKeyAt1D:
    rtl
FindBattleKeyEnd:
.ENDS

; Search D7 at 146E with side bit removed. Vertical input
; advances the search origin by the row count at 143B.
.BANK 62 SLOT 0
.ORG $D82D
.SECTION "FindBattleRow" FORCE
FindBattleRow:
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$7F
    sta.b battleWorkA
    ldx.w wBattleRowList
    stx.b battleNamePtr
    lda.b #$D7
    sta.b $AC
    rep #$20
    lda.b $12
    bit.w #$0C00
    sep #$20
    beq FindBattleRowAt2C
    lda.w $143B
    rep #$20
    and.w #$00FF
    clc
    adc.b battleNamePtr
    sta.b battleNamePtr
    sep #$20
FindBattleRowAt2C:
    lda [battleNamePtr]
    cmp.b battleWorkA
    beq FindBattleRowAt39
    ldx.b battleNamePtr
    inx
    stx.b battleNamePtr
    bra FindBattleRowAt2C
FindBattleRowAt39:
    rtl
FindBattleRowEnd:
.ENDS

; In mode 0A change high-side targets to 80 or 81 based on 143A.
.BANK 62 SLOT 0
.ORG $D867
.SECTION "AdjustModeTenTarget" FORCE
AdjustModeTenTarget:
    lda.w wBattleMode
    cmp.b #$0A
    bne AdjustModeTenTargetAt1D
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    beq AdjustModeTenTargetAt1D
    cmp.w $143A
    bne AdjustModeTenTargetAt19
    lda.b #$81
    bra AdjustModeTenTargetAt1B
AdjustModeTenTargetAt19:
    lda.b #$80
AdjustModeTenTargetAt1B:
    sta (battleCommand),y
AdjustModeTenTargetAt1D:
    rtl
AdjustModeTenTargetEnd:
.ENDS

; Select target side in command byte five by action flag 02
; and the high bit of the originating actor.
.BANK 62 SLOT 0
.ORG $D885
.SECTION "SetEnemyCommandSide" FORCE
SetEnemyCommandSide:
    ldy.w #$0005
    lda [battleData],y
    bit.b #$02
    beq SetEnemyCommandSideAt14
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne SetEnemyCommandSideAt1D
    bra SetEnemyCommandSideAt21
SetEnemyCommandSideAt14:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne SetEnemyCommandSideAt21
SetEnemyCommandSideAt1D:
    lda.b #$80
    bra SetEnemyCommandSideAt23
SetEnemyCommandSideAt21:
    lda.b #$00
SetEnemyCommandSideAt23:
    ldy.w #$0005
    sta (battleCommand),y
    rtl
SetEnemyCommandSideEnd:
.ENDS

; Check party initiative values in 3..FC. Only store FD if
; adding five would exceed FD. Smaller scores stay unmodified.
.BANK 62 SLOT 0
.ORG $D8AE
.SECTION "ClampPartyPriority" FORCE
ClampPartyPriority:
    ldx.w #$0000
    lda.b battlePlayerTurns
ClampPartyPriorityLoop05:
    pha
    lda.w wBattleInitiative,x
    beq ClampPartyPriorityAt27
    cmp.b #$03
    bcc ClampPartyPriorityAt27
    cmp.b #$FD
    bcs ClampPartyPriorityAt27
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0005
    cmp.w #$00FD
    sep #$20
    beq ClampPartyPriorityAt27
    bcc ClampPartyPriorityAt27
    lda.b #$FD
ClampPartyPriorityAt27:
    sta.w wBattleInitiative,x
    inx
    pla
    dec a
    bne ClampPartyPriorityLoop05
    rtl
ClampPartyPriorityEnd:
.ENDS

; Repeat the same check after the party's last turn.
.BANK 62 SLOT 0
.ORG $D8DE
.SECTION "ClampEnemyPriority" FORCE
ClampEnemyPriority:
    lda.b #$00
    xba
    lda.b battlePlayerTurns
    tax
    lda.b battleEnemyTurns
ClampEnemyPriorityLoop08:
    pha
    lda.w wBattleInitiative,x
    beq ClampEnemyPriorityAt2A
    cmp.b #$03
    bcc ClampEnemyPriorityAt2A
    cmp.b #$FD
    bcs ClampEnemyPriorityAt2A
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0005
    cmp.w #$00FD
    sep #$20
    beq ClampEnemyPriorityAt2A
    bcc ClampEnemyPriorityAt2A
    lda.b #$FD
ClampEnemyPriorityAt2A:
    sta.w wBattleInitiative,x
    inx
    pla
    dec a
    bne ClampEnemyPriorityLoop08
    rtl
ClampEnemyPriorityEnd:
.ENDS

; Require formation mode zero, flag 40 and actor zero.
.BANK 62 SLOT 0
.ORG $D911
.SECTION "CheckBattleReorder" FORCE
CheckBattleReorder:
    lda.w wBattleFormation
    cmp.b #$00
    bne CheckBattleReorderAt18
    lda.b $1F
    bit.b #$40
    beq CheckBattleReorderAt1D
    ldy.w #$0000
    lda (battleCommand),y
    cmp.b #$00
    beq CheckBattleReorderAt1A
    bra CheckBattleReorderAt1D
CheckBattleReorderAt18:
    bra CheckBattleReorderAt1D
CheckBattleReorderAt1A:
    jsr.w ReorderRemainingTurns
CheckBattleReorderAt1D:
    rtl
CheckBattleReorderEnd:
.ENDS

; Preserve the prefix through the current turn, then stably
; partition remaining command pointers at 1597, party first.
.BANK 62 SLOT 0
.ORG $D92F
.SECTION "ReorderRemainingTurns" FORCE
ReorderRemainingTurns:
    rep #$20
    ldx.w wBattleTurnCursor
    beq ReorderRemainingTurnsAt17
    ldx.w #$0000
ReorderRemainingTurnsLoop0A:
    lda.w wBattleTurnOrder,x
    sta.w $0A1F,x
    inx
    inx
    cpx.w wBattleTurnCursor
    bne ReorderRemainingTurnsLoop0A
ReorderRemainingTurnsAt17:
    lda.w wBattleTurnOrder,x
    sta.w $0A1F,x
    inx
    inx
    phx
    txy
ReorderRemainingTurnsLoop21:
    lda.w wBattleTurnOrder,x
    cmp.w #$FFFF
    beq ReorderRemainingTurnsAt37
    cmp.w #$1597
    bcs ReorderRemainingTurnsAt33
    sta.w $0A1F,y
    iny
    iny
ReorderRemainingTurnsAt33:
    inx
    inx
    bra ReorderRemainingTurnsLoop21
ReorderRemainingTurnsAt37:
    plx
ReorderRemainingTurnsLoop38:
    lda.w wBattleTurnOrder,x
    cmp.w #$FFFF
    beq ReorderRemainingTurnsAt4E
    cmp.w #$1597
    bcc ReorderRemainingTurnsAt4A
    sta.w $0A1F,y
    iny
    iny
ReorderRemainingTurnsAt4A:
    inx
    inx
    bra ReorderRemainingTurnsLoop38
ReorderRemainingTurnsAt4E:
    sta.w $0A1F,y
    ldx.w #$0000
ReorderRemainingTurnsLoop54:
    lda.w $0A1F,x
    sta.w wBattleTurnOrder,x
    cmp.w #$FFFF
    beq ReorderRemainingTurnsAt63
    inx
    inx
    bra ReorderRemainingTurnsLoop54
ReorderRemainingTurnsAt63:
    sep #$20
    rts
ReorderRemainingTurnsEnd:
.ENDS

; Set the primary condition word at result plus A2. Removed
; enemies can trigger a special scenario exception.
.BANK 62 SLOT 0
.ORG $D995
.SECTION "SetPrimaryBattleConditions" FORCE
SetPrimaryBattleConditions:
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$40
    beq SetPrimaryBattleConditionsAt21
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$4000
    sta (battleResult),y
    sep #$20
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne SetPrimaryBattleConditionsAt33
    bra SetPrimaryBattleConditionsAt76
SetPrimaryBattleConditionsAt21:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    beq SetPrimaryBattleConditionsAt48
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    beq SetPrimaryBattleConditionsAt51
SetPrimaryBattleConditionsAt33:
    jsl.l CheckBattleResultException
    bne SetPrimaryBattleConditionsAt76
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$C000
    sta (battleResult),y
    sep #$20
    bra SetPrimaryBattleConditionsAt76
SetPrimaryBattleConditionsAt48:
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$80
    beq SetPrimaryBattleConditionsAt60
SetPrimaryBattleConditionsAt51:
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$2000
    sta (battleResult),y
    sep #$20
    bra SetPrimaryBattleConditionsAt76
SetPrimaryBattleConditionsAt60:
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$20
    beq SetPrimaryBattleConditionsAt76
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$1000
    sta (battleResult),y
    sep #$20
SetPrimaryBattleConditionsAt76:
    rtl
SetPrimaryBattleConditionsEnd:
.ENDS

; Merge the low HP and secondary status bits into the same word.
.BANK 62 SLOT 0
.ORG $DA0C
.SECTION "AddSecondaryBattleConditions" FORCE
AddSecondaryBattleConditions:
    jsl.l TestBattleCritical
    beq AddSecondaryBattleConditionsAt13
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$0800
    sta (battleResult),y
    sep #$20
AddSecondaryBattleConditionsAt13:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$40
    beq AddSecondaryBattleConditionsAt29
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$0400
    sta (battleResult),y
    sep #$20
AddSecondaryBattleConditionsAt29:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$80
    beq AddSecondaryBattleConditionsAt3F
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$0200
    sta (battleResult),y
    sep #$20
AddSecondaryBattleConditionsAt3F:
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$20
    beq AddSecondaryBattleConditionsAt55
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$0900
    sta (battleResult),y
    sep #$20
AddSecondaryBattleConditionsAt55:
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$18
    beq AddSecondaryBattleConditionsAt6B
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$0880
    sta (battleResult),y
    sep #$20
AddSecondaryBattleConditionsAt6B:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$08
    beq AddSecondaryBattleConditionsAt81
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$0040
    sta (battleResult),y
    sep #$20
AddSecondaryBattleConditionsAt81:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$04
    beq AddSecondaryBattleConditionsAt97
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$0020
    sta (battleResult),y
    sep #$20
AddSecondaryBattleConditionsAt97:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$03
    beq AddSecondaryBattleConditionsAtAD
    rep #$20
    ldy.b battleSlot
    lda (battleResult),y
    ora.w #$0010
    sta (battleResult),y
    sep #$20
AddSecondaryBattleConditionsAtAD:
    rtl
AddSecondaryBattleConditionsEnd:
.ENDS

; Save the 256-byte animation packet. Three passes over
; fourteen-byte results issue individual effects in mask order.
.BANK 62 SLOT 0
.ORG $DABA
.SECTION "PlayBattleStatusEffects" FORCE
PlayBattleStatusEffects:
    ldx.b battleResult
    phx
    lda.w wBattlePacketResults
    beq PlayBattleStatusEffectsAt73
    jsl.l SaveBattlePacket
    stz.w wBattlePacketEffect
    lda.b #$00
PlayBattleStatusEffectsLoop11:
    pha
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l BattleStatusEffects,x
    sta.b battleWorkWord
    sep #$20
    lda.l BattleStatusEffects+2,x
    sta.w wBattleAnimation
    ldx.w #wBattleFirstResult
    stx.b battleResult
    lda.w wBattlePacketResults
PlayBattleStatusEffectsLoop31:
    pha
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    bit.b battleWorkWord
    sep #$20
    beq PlayBattleStatusEffectsAt5D
    ldy.w #$0000
    lda (battleResult),y
    sta.w wBattlePacketActor
    bit.b #$80
    bne PlayBattleStatusEffectsAt4F
    lda.b #$02
    bra PlayBattleStatusEffectsAt51
PlayBattleStatusEffectsAt4F:
    lda.b #$03
PlayBattleStatusEffectsAt51:
    sta.w wBattleMessage
    lda.b #$01
    sta.w wBattlePacketCount
    jsl.l RunBattleAnimation
PlayBattleStatusEffectsAt5D:
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    pla
    dec a
    bne PlayBattleStatusEffectsLoop31
    pla
    inc a
    cmp.b #$03
    bne PlayBattleStatusEffectsLoop11
PlayBattleStatusEffectsAt73:
    plx
    stx.b battleResult
    jsl.l RestoreBattlePacket
    rtl
PlayBattleStatusEffectsEnd:
.ENDS

; Gather IDs with result bit 0200. Submit one effect 38
; when the list is nonempty and restore the packet.
.BANK 62 SLOT 0
.ORG $DB41
.SECTION "PlayBattleGroupEffect" FORCE
PlayBattleGroupEffect:
    ldx.b battleResult
    phx
    lda.w wBattlePacketResults
    beq PlayBattleGroupEffectAt5E
    jsl.l SaveBattlePacket
    ldx.w #wBattleFirstResult
    stx.b battleResult
    stz.w wBattlePacketEffect
    stz.w wBattlePacketCount
    lda.w wBattlePacketResults
PlayBattleGroupEffectLoop1A:
    pha
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    bit.w #$0200
    sep #$20
    beq PlayBattleGroupEffectAt3B
    lda.b #$00
    xba
    lda.w wBattlePacketCount
    tax
    ldy.w #$0000
    lda (battleResult),y
    sta.w wBattlePacketActor,x
    inc.w wBattlePacketCount
PlayBattleGroupEffectAt3B:
    rep #$20
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    pla
    dec a
    bne PlayBattleGroupEffectLoop1A
    lda.w wBattlePacketCount
    beq PlayBattleGroupEffectAt5E
    lda.b #$38
    sta.w wBattleAnimation
    lda.b #$02
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
PlayBattleGroupEffectAt5E:
    plx
    stx.b battleResult
    jsl.l RestoreBattlePacket
    rtl
PlayBattleGroupEffectEnd:
.ENDS
