; Require top attribute bits 80.
.BANK 2 SLOT 0
.ORG $57B4
.SECTION "SeekTargetClass80" FORCE
SeekTargetClass80:
    lda.b #$80
    sta.b battleWorkA
    jsr.w CollectTargetClass
    rts
SeekTargetClass80End:
.ENDS

; Require top attribute bits 40.
.BANK 2 SLOT 0
.ORG $57BC
.SECTION "SeekTargetClass40" FORCE
SeekTargetClass40:
    lda.b #$40
    sta.b battleWorkA
    jsr.w CollectTargetClass
    rts
SeekTargetClass40End:
.ENDS

; Filter active, visible actors and store each matching tagged slot.
.BANK 2 SLOT 0
.ORG $57C4
.SECTION "CollectTargetClass" FORCE
CollectTargetClass:
    jsr.w SelectTargetSide
    lda.b battleTargetCount
    and.b #$80
    sta.b battleWorkC
    lda.b battleTargetCount
    and.b #$7F
    sta.b battleTargetCount
    stz.b battleWorkWord
    stz.b $8B
    ldx.w #$0000
    stz.b battleWorkB
    stz.b battleWorkD
CollectTargetClassLoop1A:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne CollectTargetClassAt41
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$20
    bne CollectTargetClassAt41
    ldy.w #$0003
    lda (battleActor),y
    and.b #$E0
    cmp.b battleWorkA
    bne CollectTargetClassAt41
    lda.b battleWorkB
    ora.b battleWorkC
    sta.w wBattleCandidates,x
    inx
    inc.b battleWorkD
CollectTargetClassAt41:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleWorkB
    lda.b battleWorkB
    cmp.b battleTargetCount
    bne CollectTargetClassLoop1A
    lda.b battleWorkD
    beq CollectTargetClassAt5C
    jsr.w PickEnemyCandidate
CollectTargetClassAt5C:
    rts
CollectTargetClassEnd:
.ENDS

; Require a party target, a normal formation and no hidden members.
.BANK 2 SLOT 0
.ORG $5821
.SECTION "TryFormationTarget" FORCE
TryFormationTarget:
    jsr.w SelectTargetSide
    lda.b battleTargetCount
    bit.b #$80
    bne TryFormationTargetAt1C
    lda.b battleFormation
    bit.b #$80
    bne TryFormationTargetAt1C
    jsl.l CompareHiddenParty
    beq TryFormationTargetAt1C
    lda.b battleHiddenCount
    bne TryFormationTargetAt1C
    jsr.w RollFormationPriority
TryFormationTargetAt1C:
    rts
TryFormationTargetEnd:
.ENDS

; Compare a byte roll with every second byte of the eleven-byte
; formation row, counting down from party size minus one.
.BANK 2 SLOT 0
.ORG $583E
.SECTION "RollFormationPriority" FORCE
RollFormationPriority:
    lda.b battleFormation
    and.b #$7F
    sta.b battleRandomLow
    lda.b #$0B
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$68CB
    sta.b battleNamePtr
    sep #$20
    lda.b #$FE
    sta.b feTextBank
    stz.b battleRandomLow
    lda.b #$FF
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleTargetCount
    dec a
    sta.b battleWorkA
RollFormationPriorityLoop2B:
    ldy.w #$0000
    lda [battleNamePtr],y
    cmp.b battleRandomLow
    bcs RollFormationPriorityAt42
    ldx.b battleNamePtr
    inx
    inx
    stx.b battleNamePtr
    lda.b battleWorkA
    beq RollFormationPriorityAt42
    dec.b battleWorkA
    bne RollFormationPriorityLoop2B
RollFormationPriorityAt42:
    ldy.w #$0005
    lda.b battleWorkA
    sta (battleCommand),y
    rts
RollFormationPriorityEnd:
.ENDS

; Delegate to the shared target selection helper.
.BANK 2 SLOT 0
.ORG $5888
.SECTION "ChooseFallbackTarget" FORCE
ChooseFallbackTarget:
    jsr.w PickLivePartySlot
    rts
ChooseFallbackTargetEnd:
.ENDS

; Keep ties and treat the high bit of status byte five as zero HP.
.BANK 2 SLOT 0
.ORG $588C
.SECTION "SeekLowestHpTarget" FORCE
SeekLowestHpTarget:
    jsr.w SelectTargetSide
    lda.b battleTargetCount
    and.b #$80
    sta.b battleWorkB
    lda.b battleTargetCount
    and.b #$7F
    sta.b battleTargetCount
    ldx.w #$FFFF
    stx.b battleWorkWord
    ldx.w #$0000
    stz.b battleWorkA
    stz.b battleWorkC
SeekLowestHpTargetLoop1B:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne SeekLowestHpTargetAt6D
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$20
    bne SeekLowestHpTargetAt6D
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$80
    beq SeekLowestHpTargetAt40
    ldx.b battleWorkWord
    beq SeekLowestHpTargetAt61
    stz.b battleWorkWord
    stz.b $8B
    bra SeekLowestHpTargetAt51
SeekLowestHpTargetAt40:
    rep #$20
    ldy.w #$0014
    lda (battleActor),y
    cmp.b battleWorkWord
    beq SeekLowestHpTargetAt61
    bcs SeekLowestHpTargetAt6D
    sta.b battleWorkWord
    sep #$20
SeekLowestHpTargetAt51:
    lda.b battleWorkA
    ora.b battleWorkB
    sta.w wBattleCandidates
    lda.b #$01
    sta.b battleWorkC
    ldx.w #$0001
    bra SeekLowestHpTargetAt6D
SeekLowestHpTargetAt61:
    sep #$20
    lda.b battleWorkA
    ora.b battleWorkB
    sta.w wBattleCandidates,x
    inx
    inc.b battleWorkC
SeekLowestHpTargetAt6D:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleWorkA
    lda.b battleWorkA
    cmp.b battleTargetCount
    bne SeekLowestHpTargetLoop1B
    lda.b battleWorkC
    beq SeekLowestHpTargetAt88
    jsr.w PickEnemyCandidate
SeekLowestHpTargetAt88:
    rts
SeekLowestHpTargetEnd:
.ENDS

; Adjacent reverse comparison with no slot in the five-entry table.
; The equal path retains 16-bit A for the candidate write.
.BANK 2 SLOT 0
.ORG $5915
.SECTION "SeekHighestHpTarget" FORCE
SeekHighestHpTarget:
    jsr.w SelectTargetSide
    lda.b battleTargetCount
    and.b #$80
    sta.b battleWorkB
    lda.b battleTargetCount
    and.b #$7F
    sta.b battleTargetCount
    stz.b battleWorkWord
    stz.b $8B
    ldx.w #$0000
    stz.b battleWorkA
    stz.b battleWorkC
SeekHighestHpTargetLoop1A:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne SeekHighestHpTargetAt57
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$20
    bne SeekHighestHpTargetAt57
    rep #$20
    ldy.w #$0014
    lda (battleActor),y
    cmp.b battleWorkWord
    bcc SeekHighestHpTargetAt57
    beq SeekHighestHpTargetAt4D
    sta.b battleWorkWord
    sep #$20
    lda.b battleWorkA
    ora.b battleWorkB
    sta.w wBattleCandidates
    lda.b #$01
    sta.b battleWorkC
    ldx.w #$0001
    bra SeekHighestHpTargetAt57
SeekHighestHpTargetAt4D:
    lda.b battleWorkA
    ora.b battleWorkB
    sta.w wBattleCandidates,x
    inx
    inc.b battleWorkC
SeekHighestHpTargetAt57:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleWorkA
    lda.b battleWorkA
    cmp.b battleTargetCount
    bne SeekHighestHpTargetLoop1A
    lda.b battleWorkC
    beq SeekHighestHpTargetAt72
    jsr.w PickEnemyCandidate
SeekHighestHpTargetAt72:
    rts
SeekHighestHpTargetEnd:
.ENDS

; Use index zero for a single candidate or roll uniformly over the list.
.BANK 2 SLOT 0
.ORG $5988
.SECTION "PickEnemyCandidate" FORCE
PickEnemyCandidate:
    cmp.b #$01
    bne PickEnemyCandidateAt09
    ldx.w #$0000
    bra PickEnemyCandidateAt17
PickEnemyCandidateAt09:
    dec a
    sta.b battleRandomHigh
    stz.b battleRandomLow
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    tax
PickEnemyCandidateAt17:
    ldy.w #$0005
    lda.w wBattleCandidates,x
    sta (battleCommand),y
    rts
PickEnemyCandidateEnd:
.ENDS

; Require the bounds flag unless the action overrides reach.
.BANK 2 SLOT 0
.ORG $5B7F
.SECTION "TestActionReach" FORCE
TestActionReach:
    jsr.w LocateBattleAction
    ldy.w #$0005
    lda [battleData],y
    bit.b #$40
    bne TestActionReachAt19
    ldy.w #$0000
    lda (battleResult),y
    bit.b #$80
    bne TestActionReachAt19
    lda.b #$FF
    bra TestActionReachAt1B
TestActionReachAt19:
    lda.b #$00
TestActionReachAt1B:
    rts
TestActionReachEnd:
.ENDS

; Resolve a default attack by class, treating FF as unarmed.
.BANK 2 SLOT 0
.ORG $5B9B
.SECTION "DeriveWeaponCommand" FORCE
DeriveWeaponCommand:
    ldy.w #$000A
    lda (battleCommand),y
    cmp.b #$FF
    beq DeriveWeaponCommandAt31
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$F8
    jsr.w ShiftBattleRightThree
    sta.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    lda.l romWeaponActions,x
    cmp.b #$FF
    bne DeriveWeaponCommandAt33
DeriveWeaponCommandAt31:
    lda.b #$00
DeriveWeaponCommandAt33:
    ldy.w #$0008
    sta (battleCommand),y
    rts
DeriveWeaponCommandEnd:
.ENDS

; Copy tagged actor indices to the active combination and fill
; equipment bytes for physical IDs below 50.
.BANK 2 SLOT 0
.ORG $5D77
.SECTION "AssignEnemyParticipants" FORCE
AssignEnemyParticipants:
    lda.b battleModeBits
    bit.b #$04
    beq AssignEnemyParticipantsAt65
    lda.b #$80
    sta.b battleCommandSide
    jsr.w LocateSideCommand
    ldx.b battleSlot
    stx.b battleCommand
    stz.b battleWorkA
    ldy.w #$0005
    lda [battleAlternate],y
    and.b #$40
    sta.b battleWorkB
    ldx.w #$0000
    ldy.w #$0000
AssignEnemyParticipantsLoop22:
    phx
    phy
    lda.w wBattleEnemyParticipants,x
    cmp.b #$FF
    beq AssignEnemyParticipantsAt5C
    sta (battleCommand),y
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$50
    bcs AssignEnemyParticipantsAt5C
    lda.b battleWorkB
    bne AssignEnemyParticipantsAt46
    ldy.w #$0047
    lda (battleActor),y
    bra AssignEnemyParticipantsAt48
AssignEnemyParticipantsAt46:
    lda.b #$FF
AssignEnemyParticipantsAt48:
    pha
    lda.b battleWorkA
    rep #$20
    and.w #$00FF
    clc
    adc.w #$000A
    tay
    sep #$20
    pla
    sta (battleCommand),y
    inc.b battleWorkA
AssignEnemyParticipantsAt5C:
    ply
    plx
    inx
    iny
    cpy.w #$0005
    bne AssignEnemyParticipantsLoop22
AssignEnemyParticipantsAt65:
    rts
AssignEnemyParticipantsEnd:
.ENDS

; FE:926B contains nine-byte records indexed by 1539.
.BANK 2 SLOT 0
.ORG $5DDD
.SECTION "LocateEnemyScript" FORCE
LocateEnemyScript:
    lda.w wBattleScriptIndex
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$926B
    sta.w wBattleScriptPtr
    sep #$20
    rts
LocateEnemyScriptEnd:
.ENDS

; Dispatch the low five bits of actor byte 0B minus four.
.BANK 2 SLOT 0
.ORG $5DF7
.SECTION "DispatchActorPattern" FORCE
DispatchActorPattern:
    ldy.w #$000B
    lda (battleActor),y
    rep #$20
    and.w #$001F
    sec
    sbc.w #$0004
    asl a
    tax
    sep #$20
    jmp (ActorPatternHandlers,x)
DispatchActorPatternEnd:
.ENDS
