; On a formation change, replace the pending order and set video bit 08.
; Otherwise select the applicable participant cue or return FF.
.BANK 2 SLOT 0
.ORG $1F40
.SECTION "ResolveCommanderPresentation" FORCE
ResolveCommanderPresentation:
    lda.b battleFormation
    and.b #$7F
    sta.b battleWorkA
    lda.b commanderFormation
    cmp.b battleWorkA
    beq ResolveCommanderPresentationAt20
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$00
    sta (battleCommand),y
    lda.b feVideoFlags
    ora.b #$08
    sta.b feVideoFlags
    bra ResolveCommanderPresentationAt3A
ResolveCommanderPresentationAt20:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    beq ResolveCommanderPresentationAt56
    cmp.b #$05
    beq ResolveCommanderPresentationAt56
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$2B
    beq ResolveCommanderPresentationAt56
    cmp.b #$21
    bcs ResolveCommanderPresentationAt41
ResolveCommanderPresentationAt3A:
    jsr.w TestFormationOrder
    beq ResolveCommanderPresentationAt4A
    bra ResolveCommanderPresentationAt56
ResolveCommanderPresentationAt41:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$03
    bne ResolveCommanderPresentationAt4E
ResolveCommanderPresentationAt4A:
    lda.b #$01
    bra ResolveCommanderPresentationAt50
ResolveCommanderPresentationAt4E:
    lda.b #$02
ResolveCommanderPresentationAt50:
    sta.b battleWorkA
    lda.b #$00
    bra ResolveCommanderPresentationAt58
ResolveCommanderPresentationAt56:
    lda.b #$FF
ResolveCommanderPresentationAt58:
    rts
ResolveCommanderPresentationEnd:
.ENDS

; Compact the five participant indices for message eight.
; Ineligible actors receive FF in the parallel cue array.
.BANK 2 SLOT 0
.ORG $1F99
.SECTION "SendParticipantCues" FORCE
SendParticipantCues:
    jsl.l ClearBattlePacket
    ldx.w #$0000
    txy
SendParticipantCuesLoop08:
    phx
    lda.w wCommanderParticipants,x
    cmp.b #$FF
    beq SendParticipantCuesAt2C
    phy
    sta.w wBattlePacketActor,y
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    jsr.w TestParticipantAvailability
    bne SendParticipantCuesAt22
    lda.b battleWorkA
    bra SendParticipantCuesAt24
SendParticipantCuesAt22:
    lda.b #$FF
SendParticipantCuesAt24:
    ply
    sta.w wBattlePacketEffect,y
    iny
    inc.w wBattlePacketCount
SendParticipantCuesAt2C:
    plx
    inx
    cpx.w #$0005
    bne SendParticipantCuesLoop08
    lda.b #$08
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    rts
SendParticipantCuesEnd:
.ENDS

; Set the actor, bounds and fifteen-byte command. Try forced behavior
; before restoring the saved cursor and entering manual input.
.BANK 2 SLOT 0
.ORG $1FD6
.SECTION "ReadMemberCommand" FORCE
ReadMemberCommand:
    lda.b battleInputIndex
    sta.b battleCommandSide
    sta.b battleBoundSlot
    jsr.w LocateBattleActor
    jsr.w LocateIndividualCommand
    jsr.w LocateActorWork
    ldx.b battleBoundPtr
    stx.b battleResult
    lda.b battleEffectFlags
    and.b #$F3
    sta.b battleEffectFlags
    ldy.w #$0000
    lda.b battleInputIndex
    ora.b #$00
    sta (battleCommand),y
    jsl.l ClearBattleChoiceWork
    jsr.w BuildMemberPages
    jsl.l TestBattleActorState
    bne ReadMemberCommandAt66
    jsl.l CheckFirstRoundFlag
    bne ReadMemberCommandAt66
    jsr.w ForceRandomMemberAction
    bne ReadMemberCommandAt76
    jsr.w ForceRandomPhysicalAction
    bne ReadMemberCommandAt76
    jsr.w CheckScriptedParticipant
    bne ReadMemberCommandAt76
    jsr.w TryPresetMemberCommand
    bne ReadMemberCommandAt76
    lda.w wBattleFirstInput
    cmp.b #$FF
    bne ReadMemberCommandAt58
    ldy.w #$0000
    lda (battleCommand),y
    sta.w wBattleFirstInput
ReadMemberCommandAt58:
    jsr.w RestoreMemberCursor
    jsr.w ShowCommandActor
    jsr.w OpenMemberWindow
    jsr.w ShowCommandCue
    bra ReadMemberCommandAt78
ReadMemberCommandAt66:
    ldy.w #$0005
    lda.b #$0D
    sta (battleCommand),y
    ldy.w #$0005
    lda (battleActor),y
    ora.b #$01
    sta (battleActor),y
ReadMemberCommandAt76:
    inc.b battleInputIndex
ReadMemberCommandAt78:
    rts
ReadMemberCommandEnd:
.ENDS

; Check cost and the two additional FE restrictions in sequence.
.BANK 2 SLOT 0
.ORG $204F
.SECTION "ValidateMemberChoice" FORCE
ValidateMemberChoice:
    jsr.w TestMemberPoints
    bne ValidateMemberChoiceAt0F
    jsl.l TestCommandRestriction
    bne ValidateMemberChoiceAt0F
    jsl.l CheckLeadStatusCommand
ValidateMemberChoiceAt0F:
    rts
ValidateMemberChoiceEnd:
.ENDS

; Select WP or JP from action bit 20. Flag 40 also requires a nonempty pool.
.BANK 2 SLOT 0
.ORG $205F
.SECTION "TestMemberPoints" FORCE
TestMemberPoints:
    jsr.w ComputeActionCost
    ldy.w #$000D
    lda [battleData],y
    sta.b battleWorkA
    bit.b #$20
    bne TestMemberPointsAt13
    ldy.w #$001A
    bra TestMemberPointsAt16
TestMemberPointsAt13:
    ldy.w #$001C
TestMemberPointsAt16:
    lda (battleActor),y
    cmp.b battlePointCost
    bcc TestMemberPointsAt2A
    lda.b battleWorkA
    bit.b #$40
    beq TestMemberPointsAt26
    lda (battleActor),y
    beq TestMemberPointsAt2A
TestMemberPointsAt26:
    lda.b #$00
    bra TestMemberPointsAt2C
TestMemberPointsAt2A:
    lda.b #$FF
TestMemberPointsAt2C:
    rts
TestMemberPointsEnd:
.ENDS

; Actor byte six bit two forces automatic input. Retry until usable
; and fall back to target zero when explicit selection would be needed.
.BANK 2 SLOT 0
.ORG $208C
.SECTION "ForceRandomMemberAction" FORCE
ForceRandomMemberAction:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$04
    beq ForceRandomMemberActionAt37
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$FF
    bne ForceRandomMemberActionAt33
ForceRandomMemberActionLoop12:
    jsr.w RollMemberPage
    jsr.w RollMemberOption
    jsr.w PopulateMemberCommand
    jsr.w ValidateMemberChoice
    bne ForceRandomMemberActionLoop12
    jsr.w SetImplicitMemberTarget
    beq ForceRandomMemberActionAt2C
    ldy.w #$0005
    lda.b #$00
    sta (battleCommand),y
ForceRandomMemberActionAt2C:
    jsl.l SaveBattleCursorPair
    jsr.w ShowCommandCue
ForceRandomMemberActionAt33:
    lda.b #$FF
    bra ForceRandomMemberActionAt39
ForceRandomMemberActionAt37:
    lda.b #$00
ForceRandomMemberActionAt39:
    rts
ForceRandomMemberActionEnd:
.ENDS

; Prefer the spell page on one outcome when spells are available.
.BANK 2 SLOT 0
.ORG $20C6
.SECTION "RollMemberPage" FORCE
RollMemberPage:
    jsr.w RollBattleBit
    bne RollMemberPageAt17
    ldx.w #$14E1
    stx.b battleSlot
    ldy.w #$0000
    lda (battleSlot),y
    beq RollMemberPageAt17
    lda.b #$05
    sta.b commanderPage
    bra RollMemberPageAt1A
RollMemberPageAt17:
    jsr.w RollPhysicalPage
RollMemberPageAt1A:
    rts
RollMemberPageEnd:
.ENDS

; Low bits both set force a physical command unless a target already exists.
.BANK 2 SLOT 0
.ORG $20E1
.SECTION "ForceRandomPhysicalAction" FORCE
ForceRandomPhysicalAction:
    ldy.w #$0006
    lda (battleActor),y
    and.b #$03
    cmp.b #$03
    bne ForceRandomPhysicalActionAt39
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$FF
    bne ForceRandomPhysicalActionAt35
ForceRandomPhysicalActionLoop14:
    jsr.w RollPhysicalPage
    jsr.w RollMemberOption
    jsr.w PopulateMemberCommand
    jsr.w ValidateMemberChoice
    bne ForceRandomPhysicalActionLoop14
    jsr.w SetImplicitMemberTarget
    beq ForceRandomPhysicalActionAt2E
    ldy.w #$0005
    lda.b #$00
    sta (battleCommand),y
ForceRandomPhysicalActionAt2E:
    jsl.l SaveBattleCursorPair
    jsr.w ShowCommandCue
ForceRandomPhysicalActionAt35:
    lda.b #$FF
    bra ForceRandomPhysicalActionAt3B
ForceRandomPhysicalActionAt39:
    lda.b #$00
ForceRandomPhysicalActionAt3B:
    rts
ForceRandomPhysicalActionEnd:
.ENDS

; Choose among four equipped lists and basic techniques. Retry empty lists.
.BANK 2 SLOT 0
.ORG $211D
.SECTION "RollPhysicalPage" FORCE
RollPhysicalPage:
    stz.b battleRandomLow
    lda.b #$04
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    sta.b commanderPage
    lda.b #$0C
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$14A5
    sta.b battleSlot
    sep #$20
    ldy.w #$0000
    lda (battleSlot),y
    beq RollPhysicalPage
    rts
RollPhysicalPageEnd:
.ENDS

; Pick from the counted page, rejecting FF and IDs at or above DC.
.BANK 2 SLOT 0
.ORG $2145
.SECTION "RollMemberOption" FORCE
RollMemberOption:
    stz.b battleRandomLow
    ldy.w #$0000
    lda (battleSlot),y
    dec a
    beq RollMemberOptionAt0F
    sta.b battleRandomHigh
    jsr.w RollBattleRange
RollMemberOptionAt0F:
    lda.b #$00
    xba
    lda.b battleRandomLow
    sta.b commanderRow
    clc
    adc.b #$01
    tay
    lda (battleSlot),y
    cmp.b #$FF
    beq RollMemberOption
    cmp.b #$DC
    bcs RollMemberOption
    rts
RollMemberOptionEnd:
.ENDS

; In mode 12 with the formation and flag checks satisfied, test
; the current actor against up to five commander participants.
.BANK 2 SLOT 0
.ORG $216A
.SECTION "CheckScriptedParticipant" FORCE
CheckScriptedParticipant:
    lda.w wBattleFormation
    cmp.b #$00
    bne CheckScriptedParticipantAt2F
    lda.w wBattleMode
    cmp.b #$12
    bne CheckScriptedParticipantAt2F
    lda.b battleOrderFlags
    bit.b #$02
    beq CheckScriptedParticipantAt2F
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battleWorkA
    ldx.w #$0000
CheckScriptedParticipantLoop1E:
    lda.w wCommanderParticipants,x
    cmp.b #$FF
    beq CheckScriptedParticipantAt29
    cmp.b battleWorkA
    beq CheckScriptedParticipantAt33
CheckScriptedParticipantAt29:
    inx
    cpx.w #$0005
    bne CheckScriptedParticipantLoop1E
CheckScriptedParticipantAt2F:
    lda.b #$00
    bra CheckScriptedParticipantAt35
CheckScriptedParticipantAt33:
    lda.b #$FF
CheckScriptedParticipantAt35:
    rts
CheckScriptedParticipantEnd:
.ENDS

; Validate both saved coordinates and retry the first page on failure.
.BANK 2 SLOT 0
.ORG $21A0
.SECTION "RestoreCommanderCursor" FORCE
RestoreCommanderCursor:
    lda.b battleFormation
    and.b #$7F
    sta.b commanderFormation
    lda.w wBattleOptionLo
    cmp.b #$02
    bcs RestoreCommanderCursorAt46
    sta.b battleWorkA
    lda.w wBattleOptionHi
    cmp.b #$0A
    bcs RestoreCommanderCursorAt46
    sta.b battleWorkB
    lda.b battleWorkA
    cmp.b #$00
    bne RestoreCommanderCursorAt23
    ldx.w #$14ED
    bra RestoreCommanderCursorAt26
RestoreCommanderCursorAt23:
    ldx.w #$14F8
RestoreCommanderCursorAt26:
    stx.b battleSlot
    ldy.w #$0000
    lda (battleSlot),y
    beq RestoreCommanderCursorAt46
    dec a
    cmp.b battleWorkB
    bcs RestoreCommanderCursorAt36
    stz.b battleWorkB
RestoreCommanderCursorAt36:
    lda.b battleWorkA
    sta.b commanderPage
    lda.b battleWorkB
    sta.b commanderRow
    jsr.w SetCommanderAction
    jsr.w TestCommanderOrder
    beq RestoreCommanderCursorAt51
RestoreCommanderCursorAt46:
    lda.b #$00
    sta.b commanderPage
    stz.b commanderRow
    ldx.w #$14ED
    stx.b battleSlot
RestoreCommanderCursorAt51:
    rts
RestoreCommanderCursorEnd:
.ENDS

; Check page below six and row below eleven against the current list.
; Empty weapon zero falls back to basic techniques.
.BANK 2 SLOT 0
.ORG $21F2
.SECTION "RestoreMemberCursor" FORCE
RestoreMemberCursor:
    lda.b battleInputIndex
    sta.b battleRandomLow
    lda.b #$0F
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$153D
    sta.b battleCommand
    sep #$20
    lda.b battleInputIndex
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.w wBattleActorOptions,x
    cmp.b #$06
    bcs RestoreMemberCursorAt73
    sta.b battleWorkA
    lda.w wBattleActorRows,x
    cmp.b #$0B
    bcs RestoreMemberCursorAt73
    sta.b battleWorkB
    lda.b battleWorkA
    sta.b battleRandomLow
    lda.b #$0C
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$14A5
    sta.b battleSlot
    sep #$20
    ldy.w #$0000
    lda (battleSlot),y
    beq RestoreMemberCursorAt73
    dec a
    cmp.b battleWorkB
    bcs RestoreMemberCursorAt59
    stz.b battleWorkB
RestoreMemberCursorAt59:
    lda.b battleWorkA
    sta.b commanderPage
    lda.b battleWorkB
    sta.b commanderRow
    jsr.w PopulateMemberCommand
    jsr.w ValidateMemberChoice
    beq RestoreMemberCursorAt90
    lda.b commanderPage
    cmp.b #$05
    beq RestoreMemberCursorAt90
    stz.b commanderRow
    bra RestoreMemberCursorAt90
RestoreMemberCursorAt73:
    lda.w wBattleWeapons
    beq RestoreMemberCursorAt85
    lda.b #$00
    sta.b commanderPage
    stz.b commanderRow
    ldx.w #$14A5
    stx.b battleSlot
    bra RestoreMemberCursorAt90
RestoreMemberCursorAt85:
    lda.b #$04
    sta.b commanderPage
    stz.b commanderRow
    ldx.w #$14D5
    stx.b battleSlot
RestoreMemberCursorAt90:
    rts
RestoreMemberCursorEnd:
.ENDS

; Seed the page with the formation and inspect six optional commands.
; The last flag byte enables further FE processing.
.BANK 2 SLOT 0
.ORG $2283
.SECTION "BuildCommanderMoves" FORCE
BuildCommanderMoves:
    ldx.w #$14ED
    stx.b battleSlot
    lda.b battleFormation
    and.b #$7F
    sta.b battleRandomLow
    lda.b #$07
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$939B
    sta.b battleNamePtr
    sep #$20
    lda.b #$FE
    sta.b feTextBank
    ldy.w #$0000
    lda.b #$00
    sta (battleSlot),y
    ldy.w #$0001
    lda.b battleFormation
    and.b #$7F
    sta (battleSlot),y
    ldy.w #$0000
    lda (battleSlot),y
    inc a
    sta (battleSlot),y
    jsr.w AppendCommanderMoves
    ldy.w #$0006
    lda [battleNamePtr],y
    bit.b #$80
    beq BuildCommanderMovesAt5A
    lda.w wBattleRequest
    bit.b #$08
    beq BuildCommanderMovesAt53
    jsl.l AppendBattleFallback
    bra BuildCommanderMovesAt5A
BuildCommanderMovesAt53:
    jsl.l GatherCombinedArts
    jsr.w AddScenarioOrder
BuildCommanderMovesAt5A:
    rts
BuildCommanderMovesEnd:
.ENDS

; Skip FF, locked moves outside demo and the current formation override.
.BANK 2 SLOT 0
.ORG $22DE
.SECTION "AppendCommanderMoves" FORCE
AppendCommanderMoves:
    ldy.w #$0000
AppendCommanderMovesLoop03:
    phy
    lda [battleNamePtr],y
    cmp.b #$FF
    beq AppendCommanderMovesAt3B
    sta.b battleActionID
    lda.w wBattleRequest
    bit.b #$02
    bne AppendCommanderMovesAt18
    jsr.w IsCombinationLearned
    beq AppendCommanderMovesAt3B
AppendCommanderMovesAt18:
    lda.b #$00
    xba
    lda.b battleFormation
    tax
    lda.l $FE9C86,x
    cmp.b battleActionID
    beq AppendCommanderMovesAt3B
    ldy.w #$0000
    lda (battleSlot),y
    clc
    adc.b #$01
    tay
    lda.b battleActionID
    sta (battleSlot),y
    ldy.w #$0000
    lda (battleSlot),y
    inc a
    sta (battleSlot),y
AppendCommanderMovesAt3B:
    ply
    iny
    cpy.w #$0006
    bne AppendCommanderMovesLoop03
    rts
AppendCommanderMovesEnd:
.ENDS

; Build a temporary counted list of usable orders and copy all eleven bytes back.
.BANK 2 SLOT 0
.ORG $2321
.SECTION "FilterCommanderMoves" FORCE
FilterCommanderMoves:
    lda.b commanderPage
    pha
    lda.b commanderRow
    pha
    lda.w wBattleRequest
    bit.b #$02
    bne FilterCommanderMovesAt5D
    lda.b battleWindowFlags
    ora.b #$02
    sta.b battleWindowFlags
    lda.b #$00
    sta.b commanderPage
    stz.b commanderRow
    ldx.w #$14ED
    stx.b battleSlot
    stz.w wBattleMoveCount
    ldy.w #$0000
    lda (battleSlot),y
    beq FilterCommanderMovesAt5D
FilterCommanderMovesLoop28:
    pha
    jsr.w SetCommanderAction
    jsr.w TestCommanderOrder
    bne FilterCommanderMovesAt48
    lda.b #$00
    xba
    lda.b commanderRow
    clc
    adc.b #$01
    tay
    lda (battleSlot),y
    pha
    lda.w wBattleMoveCount
    tay
    pla
    sta.w wBattleValidMoves,y
    inc.w wBattleMoveCount
FilterCommanderMovesAt48:
    inc.b commanderRow
    pla
    dec a
    bne FilterCommanderMovesLoop28
    ldx.w #$0000
FilterCommanderMovesLoop51:
    lda.w wBattleMoveCount,x
    sta.w wCommanderMoves,x
    inx
    cpx.w #$000B
    bne FilterCommanderMovesLoop51
FilterCommanderMovesAt5D:
    lda.b battleWindowFlags
    and.b #$FD
    sta.b battleWindowFlags
    pla
    sta.b commanderRow
    pla
    sta.b commanderPage
    rts
FilterCommanderMovesEnd:
.ENDS

; Mode 12 compares stage nibbles. A later stage permits ID 56
; or a one-in-eight chance to raise the alternate bit.
.BANK 2 SLOT 0
.ORG $238B
.SECTION "AddScenarioOrder" FORCE
AddScenarioOrder:
    lda.w wBattleMode
    cmp.b #$12
    bne AddScenarioOrderAt4C
    lda.w wBattleStageLow
    and.b #$0F
    sta.b battleWorkA
    lda.w wBattleStageHigh
    and.b #$0F
    cmp.b battleWorkA
    beq AddScenarioOrderAt4C
    bcc AddScenarioOrderAt4C
    lda.b battleOrderFlags
    bit.b #$02
    beq AddScenarioOrderAt39
    lda.b #$00
    xba
    ldy.w #$0000
    lda (battleSlot),y
    clc
    adc.b #$01
    tay
    lda.b #$56
    sta (battleSlot),y
    ldy.w #$0000
    lda (battleSlot),y
    inc a
    sta (battleSlot),y
    bra AddScenarioOrderAt4C
AddScenarioOrderAt39:
    stz.b battleRandomLow
    lda.b #$07
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    bne AddScenarioOrderAt4C
    lda.b battleOrderFlags
    ora.b #$04
    sta.b battleOrderFlags
AddScenarioOrderAt4C:
    rts
AddScenarioOrderEnd:
.ENDS

; Branch to the special FE lists or build equipment, spell and basic pages.
.BANK 2 SLOT 0
.ORG $23D8
.SECTION "BuildMemberPages" FORCE
BuildMemberPages:
    jsr.w CheckSpecialActionSet
    bne BuildMemberPagesAt18
    lda.w wBattleMode
    cmp.b #$0B
    bne BuildMemberPagesAt12
    jsl.l ListBattleTechniques
    bra BuildMemberPagesAt23
BuildMemberPagesAt12:
    jsl.l ListFormationCommands
    bra BuildMemberPagesAt23
BuildMemberPagesAt18:
    jsr.w BuildWeaponPages
    jsl.l ListBattleSpells
    jsl.l ListBasicTechniques
BuildMemberPagesAt23:
    rts
BuildMemberPagesEnd:
.ENDS

; Four twelve-byte lists hold one count followed by selectable IDs.
.BANK 2 SLOT 0
.ORG $23FC
.SECTION "BuildWeaponPages" FORCE
BuildWeaponPages:
    ldx.w #$14A5
    stx.b battleSlot
    ldy.w #$0047
BuildWeaponPagesLoop08:
    phy
    stz.b battleWorkA
    lda (battleActor),y
    cmp.b #$FF
    beq BuildWeaponPagesAt39
    sta.b battleItemId
    jsr.w LocateWeaponTechniques
    bne BuildWeaponPagesAt39
    ldx.b battleFirstChoice
    cpx.w #$FFFF
    beq BuildWeaponPagesAt27
    lda.b battleWorkWord
    sta.b battleWorkB
    jsl.l FilterBattleTechniques
BuildWeaponPagesAt27:
    ldx.b battleSecondChoice
    cpx.w #$FFFF
    beq BuildWeaponPagesAt36
    lda.b battleTerm
    sta.b battleWorkB
    jsl.l FilterBattleTechniques
BuildWeaponPagesAt36:
    jsr.w AppendLearnedWeaponActions
BuildWeaponPagesAt39:
    ldy.w #$0000
    lda.b battleWorkA
    sta (battleSlot),y
    rep #$20
    lda.b battleSlot
    clc
    adc.w #$000C
    sta.b battleSlot
    sep #$20
    ply
    iny
    cpy.w #$004B
    bne BuildWeaponPagesLoop08
    rts
BuildWeaponPagesEnd:
.ENDS

; Resolve a default attack and two optional subgroup offsets in FE:37FF.
; Each variable record holds a key, length and that many action IDs.
.BANK 2 SLOT 0
.ORG $2450
.SECTION "LocateWeaponTechniques" FORCE
LocateWeaponTechniques:
    ldx.w #$FFFF
    stx.b battleFirstChoice
    stx.b battleSecondChoice
    lda.b battleItemId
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
    bne LocateWeaponTechniquesAt36
    lda.b #$FF
    jmp.w LocateWeaponTechniquesAtBD
LocateWeaponTechniquesAt36:
    sta.b battleWorkB
    lda.b battlePhase
    cmp.b #$03
    beq LocateWeaponTechniquesAt47
    ldy.w #$0001
    lda.b battleWorkB
    sta (battleSlot),y
    inc.b battleWorkA
LocateWeaponTechniquesAt47:
    lda.l $FE37A0,x
    sta.b battleWorkB
    lda.l $FE37A1,x
    sta.b battleWorkC
    lda.b battleWorkB
    cmp.b #$FF
    beq LocateWeaponTechniquesAt86
    ldx.w #$0000
LocateWeaponTechniquesLoop5C:
    lda.l romArtCategories,x
    cmp.b battleWorkB
    beq LocateWeaponTechniquesAt7A
    lda.l romArtCategories+$1,x
    rep #$20
    and.w #$00FF
    sta.b battleWorkWord
    txa
    clc
    adc.b battleWorkWord
    inc a
    inc a
    tax
    sep #$20
    bra LocateWeaponTechniquesLoop5C
LocateWeaponTechniquesAt7A:
    lda.l romArtCategories+$1,x
    sta.b battleWorkWord
    stz.b $8B
    inx
    inx
    stx.b battleFirstChoice
LocateWeaponTechniquesAt86:
    lda.b battleWorkC
    cmp.b #$FF
    beq LocateWeaponTechniquesAtB9
    ldx.w #$0000
LocateWeaponTechniquesLoop8F:
    lda.l romArtCategories,x
    cmp.b battleWorkC
    beq LocateWeaponTechniquesAtAD
    lda.l romArtCategories+$1,x
    rep #$20
    and.w #$00FF
    sta.b battleTerm
    txa
    clc
    adc.b battleTerm
    inc a
    inc a
    tax
    sep #$20
    bra LocateWeaponTechniquesLoop8F
LocateWeaponTechniquesAtAD:
    lda.l romArtCategories+$1,x
    sta.b battleTerm
    stz.b $8D
    inx
    inx
    stx.b battleSecondChoice
LocateWeaponTechniquesAtB9:
    lda.b #$00
    bra LocateWeaponTechniquesAtBD
LocateWeaponTechniquesAtBD:
    rts
LocateWeaponTechniquesEnd:
.ENDS

; For equipment 08..4F append its two optional actions only if learned at F50A.
.BANK 2 SLOT 0
.ORG $250E
.SECTION "AppendLearnedWeaponActions" FORCE
AppendLearnedWeaponActions:
    lda.b battleItemId
    cmp.b #$08
    bcc AppendLearnedWeaponActionsAt47
    cmp.b #$50
    bcs AppendLearnedWeaponActionsAt47
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.b #$02
AppendLearnedWeaponActionsLoop16:
    pha
    phx
    lda.l $FE0002,x
    cmp.b #$FF
    beq AppendLearnedWeaponActionsAt41
    sta.b battleActionID
    sta.b battleRandomLow
    ldx.w #$F50A
    stx.b battleBits
    lda.b #$7E
    sta.b battleBitsBank
    jsr.w TestBattleBit
    beq AppendLearnedWeaponActionsAt41
    lda.b #$00
    xba
    lda.b battleWorkA
    clc
    adc.b #$01
    tay
    lda.b battleActionID
    sta (battleSlot),y
    inc.b battleWorkA
AppendLearnedWeaponActionsAt41:
    plx
    inx
    pla
    dec a
    bne AppendLearnedWeaponActionsLoop16
AppendLearnedWeaponActionsAt47:
    rts
AppendLearnedWeaponActionsEnd:
.ENDS

; Resolve priority overrides first. Otherwise combine twice speed
; with a random term and apply a floor of three before FE adjustment.
.BANK 2 SLOT 0
.ORG $2556
.SECTION "RollPartyInitiative" FORCE
RollPartyInitiative:
    ldx.w #$153D
    stx.b battleCommand
    ldx.w #$2280
    stx.b battleActor
    ldx.w #$0000
    lda.b battlePartySize
RollPartyInitiativeLoop0F:
    pha
    phx
    jsl.l TestBattleLock
    bne RollPartyInitiativeAt41
    jsr.w ReadCommandPriority
    bne RollPartyInitiativeAt41
    jsr.w RollEquipmentPriority
    bne RollPartyInitiativeAt41
    jsr.w BuildCombatStats
    lda.w wBattleSpeed
    asl a
    pha
    lsr a
    sta.b battleRandomHigh
    lda.b #$01
    sta.b battleRandomLow
    jsr.w RollBattleRange
    pla
    clc
    adc.b battleRandomLow
    cmp.b #$03
    bcs RollPartyInitiativeAt3D
    lda.b #$03
RollPartyInitiativeAt3D:
    jsl.l ApplyOpeningAdvantage
RollPartyInitiativeAt41:
    plx
    sta.w wBattleInitiative,x
    inx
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
    dec a
    bne RollPartyInitiativeLoop0F
    rts
RollPartyInitiativeEnd:
.ENDS

; Ignore special targets. Action byte eight can force score 02 or FE.
.BANK 2 SLOT 0
.ORG $25B5
.SECTION "ReadCommandPriority" FORCE
ReadCommandPriority:
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$7F
    cmp.b #$0C
    bcs ReadCommandPriorityAt23
    jsr.w LocateBattleAction
    ldy.w #$0008
    lda [battleData],y
    bit.b #$04
    beq ReadCommandPriorityAt1B
    lda.b #$02
    bra ReadCommandPriorityAt25
ReadCommandPriorityAt1B:
    bit.b #$08
    beq ReadCommandPriorityAt23
    lda.b #$FE
    bra ReadCommandPriorityAt25
ReadCommandPriorityAt23:
    lda.b #$00
ReadCommandPriorityAt25:
    rts
ReadCommandPriorityEnd:
.ENDS

; Property 0400 permits a one-in-ten priority of FE.
.BANK 2 SLOT 0
.ORG $25DB
.SECTION "RollEquipmentPriority" FORCE
RollEquipmentPriority:
    lda.b #$00
    sta.w wBattleBonusMode
    ldx.w #$0400
    stx.w wBattleBonusMask
    jsl.l TestBattleEquipment
    bne RollEquipmentPriorityAt22
    stz.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    bne RollEquipmentPriorityAt22
    lda.b #$FE
    bra RollEquipmentPriorityAt24
RollEquipmentPriorityAt22:
    lda.b #$00
RollEquipmentPriorityAt24:
    rts
RollEquipmentPriorityEnd:
.ENDS

; Walk six slots up to the enemy side. Action byte five bit seven
; tags every listed participant at actor byte seven.
.BANK 2 SLOT 0
.ORG $2600
.SECTION "CountPartyCommands" FORCE
CountPartyCommands:
    ldx.w #$153D
    stx.b battleCommand
    stz.b battlePlayerTurns
CountPartyCommandsLoop07:
    ldx.b battleCommand
    cpx.w #$1597
    bne CountPartyCommandsAt0F
    rts
CountPartyCommandsAt0F:
    ldy.w #$0000
    lda (battleCommand),y
    cmp.b #$FF
    beq CountPartyCommandsAt50
    inc.b battlePlayerTurns
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$7F
    cmp.b #$0C
    bcs CountPartyCommandsAt50
    jsr.w LocateBattleAction
    ldy.w #$0005
    lda [battleData],y
    bit.b #$80
    beq CountPartyCommandsAt50
    ldy.w #$0000
CountPartyCommandsLoop34:
    phy
    lda (battleCommand),y
    cmp.b #$FF
    beq CountPartyCommandsAt49
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    ldy.w #$0007
    lda (battleActor),y
    ora.b #$20
    sta (battleActor),y
CountPartyCommandsAt49:
    ply
    iny
    cpy.w #$0005
    bne CountPartyCommandsLoop34
CountPartyCommandsAt50:
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    sep #$20
    bra CountPartyCommandsLoop07
CountPartyCommandsEnd:
.ENDS

; Send message eight with one unmarked party slot.
.BANK 2 SLOT 0
.ORG $265E
.SECTION "ShowCommandActor" FORCE
ShowCommandActor:
    jsr.w CheckSpecialActionSet
    beq ShowCommandActorAt24
    jsl.l ClearBattlePacket
    ldy.w #$0000
    lda (battleCommand),y
    sta.w wBattlePacketActor
    lda.b #$00
    sta.w wBattlePacketEffect
    lda.b #$01
    sta.w wBattlePacketCount
    lda.b #$08
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
ShowCommandActorAt24:
    rts
ShowCommandActorEnd:
.ENDS

; Translate command, target and actor status to the cue in 0F07.
.BANK 2 SLOT 0
.ORG $2683
.SECTION "ShowCommandCue" FORCE
ShowCommandCue:
    jsr.w CheckSpecialActionSet
    beq ShowCommandCueAt67
    jsl.l ClearBattlePacket
    ldy.w #$0000
    lda (battleCommand),y
    sta.w wBattlePacketActor
    jsl.l TestBattleCritical
    beq ShowCommandCueAt1B
    lda.b #$04
    bra ShowCommandCueAt58
ShowCommandCueAt1B:
    ldy.w #$000A
    lda (battleActor),y
    bit.b #$80
    bne ShowCommandCueAt2D
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$0C
    bne ShowCommandCueAt31
ShowCommandCueAt2D:
    lda.b #$03
    bra ShowCommandCueAt58
ShowCommandCueAt31:
    cmp.b #$0D
    bne ShowCommandCueAt39
    lda.b #$FF
    bra ShowCommandCueAt58
ShowCommandCueAt39:
    lda.b battleFlags
    bit.b #$01
    bne ShowCommandCueAt45
    lda.b battleEffectFlags
    bit.b #$04
    beq ShowCommandCueAt49
ShowCommandCueAt45:
    lda.b #$05
    bra ShowCommandCueAt58
ShowCommandCueAt49:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$00
    bne ShowCommandCueAt56
    lda.b #$01
    bra ShowCommandCueAt58
ShowCommandCueAt56:
    lda.b #$02
ShowCommandCueAt58:
    sta.w wBattlePacketEffect
    inc.w wBattlePacketCount
    lda.b #$08
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
ShowCommandCueAt67:
    rts
ShowCommandCueEnd:
.ENDS

; Actor pattern four and above supplies the action directly.
; Resolve its target and omit presentation in demo mode.
.BANK 2 SLOT 0
.ORG $26EB
.SECTION "TryPresetMemberCommand" FORCE
TryPresetMemberCommand:
    ldy.w #$000B
    lda (battleActor),y
    and.b #$1F
    cmp.b #$04
    bcc TryPresetMemberCommandAt2F
    jsr.w DispatchActorPattern
    jsr.w TryEnemyTargetRules
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$FF
    bne TryPresetMemberCommandAt21
    jsl.l SetEnemyCommandSide
    jsr.w RetargetCommand
TryPresetMemberCommandAt21:
    lda.w wBattleRequest
    bit.b #$02
    bne TryPresetMemberCommandAt2B
    jsr.w ShowCommandCue
TryPresetMemberCommandAt2B:
    lda.b #$FF
    bra TryPresetMemberCommandAt31
TryPresetMemberCommandAt2F:
    lda.b #$00
TryPresetMemberCommandAt31:
    rts
TryPresetMemberCommandEnd:
.ENDS
