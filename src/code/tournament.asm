; C5 mode 09. Expand ED graphics and clear staging rows.
.BANK 5 SLOT 0
.ORG $C080
.SECTION "LoadTournamentBoard" FORCE
LoadTournamentBoard:
    jsr.w WaitMenuVBlank
    ldy.w #$2B28
    ldx.w #$BD40
    lda.b #$7E
    xba
    lda.b #$ED
    jsl.l TradeServiceTwo
    jsr.w WaitMenuVBlank
    ldy.w #$3B90
    sty.w wMenuTransferB
    ldy.w #$08C0
    sty.w $2B26
    jsr.w WaitMenuVBlank
    lda.b #$8C
    sta.b bracketTemp
    lda.b #$08
    sta.b bracketMask
    ldy.w #$0000
    lda.b #$00
ClearBoardPair:
    sta.w wMenuFontBuffer,y
    iny
    sta.w wMenuFontBuffer,y
    iny
    dec.b bracketMask
    bne ClearBoardPair
    lda.b #$08
    sta.b bracketMask
    lda.b #$00
    dec.b bracketTemp
    bne ClearBoardPair
    lda.b #$44
    sta.b $8D
    lda.b #$27
    sta.b $8E
    jsr.w WaitMenuVBlank
LoadTournamentBoardEnd:
.ENDS

; First draw initializes the twelve slots. A loss resolves
; all remaining rounds without another player battle.
.BANK 5 SLOT 0
.ORG $C0D2
.SECTION "PrepareTournamentRound" FORCE
PrepareTournamentRound:
    lda.w wBracketRound
    bne CheckTournamentResult
    jsr.w DrawTournamentTeams
    jsr.w FindTournamentOpponent
    bra DrawTournamentBoard
CheckTournamentResult:
    lda.l wStrategyResult
    and.b #$0F
    bne AdvanceAfterTournamentWin
SimulateRemainingRounds:
    jsr.w ResolveTournamentRound
    inc.w wBracketRound
    lda.w wBracketRound
    cmp.b #$05
    bcc SimulateRemainingRounds
    dec.w wBracketRound
    lda.b #$FF
    sta.b bracketOpponent
    bra DrawTournamentBoard
AdvanceAfterTournamentWin:
    jsr.w ResolveTournamentRound
    jsr.w FindTournamentOpponent
PrepareTournamentRoundEnd:
.ENDS

; Draw twelve labels in groups of four, then the bracket
; and the two player fields.
.BANK 5 SLOT 0
.ORG $C103
.SECTION "DrawTournamentBoard" FORCE
DrawTournamentBoard:
    jsr.w WaitMenuVBlank
    lda.b #$1C
    jsr.w SelectMenuString
    rep #$20
    lda.w #$25D0
    sta.w wMenuTransferB
    lda.w #$0280
    sta.w $2B26
    lda.w #$000A
    sta.b bracketArgument
    stz.b bracketBuffer
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    stz.b bracketLabel
    ldy.w #$0000
    sty.b bracketLayer
DrawBoardLabel:
    lda.b bracketLabel
    sta.b bracketArgument
    jsr.w DrawBracketHighlight
    lda.b bracketLabel
    inc a
    sta.b bracketLabel
    and.b #$03
    bne CheckBoardLabelCount
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b bracketLayer
CheckBoardLabelCount:
    lda.b bracketLabel
    cmp.b #$0C
    bne DrawBoardLabel
    jsr.w DrawTeamNames
    jsr.w DrawBracketGrid
    jsr.w DrawPastRounds
    jsr.w SetUpBracketLines
    lda.w $F001
    sta.b bracketArgument
    lda.b #$80
    sta.b bracketBuffer
    ldx.w #$0000
    stx.b bracketLane
    jsr.w QueuePortraitPalette
    lda.w $F001
    sta.b bracketArgument
    lda.b #$90
    sta.b bracketBuffer
    ldx.w #$0022
    stx.b bracketLane
    jsr.w QueuePortraitPalette
    lda.b #$13
    sta.b $A7
    sta.b $A8
    jsr.w WaitMenuVBlank
DrawTournamentBoardEnd:
.ENDS

; Animate up to brightness 0F. Round four adds the center
; panel. Wait for a nonzero menu response.
.BANK 5 SLOT 0
.ORG $C184
.SECTION "PollTournament" FORCE
PollTournament:
    jsr.w AnimateTournamentTeam
    jsr.w WaitMenuVBlank
    lda.b bracketBrightness
    cmp.b #$0F
    beq UpdateBracketLines
    inc.b bracketBrightness
    bra PollTournament
UpdateBracketLines:
    jsr.w StepBracketLines
    lda.w wBracketRound
    cmp.b #$04
    bne ReadTournamentChoice
    ldy.w #$0000
    sty.b bracketLayer
    lda.b #$10
    sta.b bracketArgument
    jsr.w DrawBracketHighlight
ReadTournamentChoice:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuButtons
    lda.b bracketArgument
    beq PollTournament
    jsr.w WaitMenuVBlank
PollTournamentEnd:
.ENDS

; Round four or a missing opponent leaves via normal menu
; exit. Otherwise transition to formation selection.
.BANK 5 SLOT 0
.ORG $C1B7
.SECTION "AcceptTournament" FORCE
AcceptTournament:
    jsr.w SendMenuCommand80
    lda.w wBracketRound
    cmp.b #$04
    bcs BranchTournamentExit
    lda.b bracketOpponent
    cmp.b #$FF
    bne BeginTournamentFade
BranchTournamentExit:
    brl LeaveTournament
BeginTournamentFade:
    lda.b #$33
    sta.b $A0
    lda.b #$03
    sta.b $A2
    stz.b $A3
    lda.b #$FF
    sta.b $A4
StepTournamentFade:
    jsr.w WaitMenuVBlank
    lda.b $A3
    clc
    adc.b #$08
    sta.b $A3
    lda.b $A4
    sec
    sbc.b #$08
    sta.b $A4
    dec.b bracketBrightness
    bne StepTournamentFade
AcceptTournamentEnd:
.ENDS

; Force blank and disable interrupts before vector restore.
.BANK 5 SLOT 0
.ORG $C1ED
.SECTION "BlankTournament" FORCE
BlankTournament:
    lda.b #$80
    sta.l INIDISP
    sta.w $068A
    jsr.w WaitMenuVBlank
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$00
    sta.w $06BC
    sta.w $06BB
    sta.l MDMAEN
    sta.l HDMAEN
    jsr.w SendMenuCommandF0
BlankTournamentEnd:
.ENDS

; Set field battle flag 04 across C2 entry. Clear the bit
; on return to the script. Caller registers were stacked.
.BANK 5 SLOT 0
.ORG $C224
.SECTION "EnterTournamentFormation" FORCE
EnterTournamentFormation:
    lda.b #$04
    sta.l wBracketBattleFlags
    rep #$20
    rep #$10
    pld
    ply
    plx
    pla
    plp
    plb
    jsl.l BattleServices
    sep #$20
    lda.l wBracketBattleFlags
    and.b #$FB
    sta.l wBracketBattleFlags
    rtl
EnterTournamentFormationEnd:
.ENDS

; Fade to one then use the ordinary C5 return.
.BANK 5 SLOT 0
.ORG $C245
.SECTION "LeaveTournament" FORCE
LeaveTournament:
    jsr.w WaitMenuVBlank
    dec.b bracketBrightness
    lda.b bracketBrightness
    cmp.b #$01
    bne LeaveTournament
    jsr.w SendMenuCommandF0
    jmp.w RestoreFieldVBlank
LeaveTournamentEnd:
.ENDS

; Reset slots and class flags. All twelve slot bits start set.
.BANK 5 SLOT 0
.ORG $C262
.SECTION "DrawTournamentTeams" FORCE
DrawTournamentTeams:
    sep #$20
    ldy.w #$F0FF
    sty.w wBracketActive
    lda.b #$00
    sta.b $22
    lda.b #$04
    sta.b $23
    lda.b #$08
    sta.b $24
    lda.b #$FF
    ldy.w #$0000
ClearTournamentSlot:
    sta.w wBracketTeams,y
    iny
    cpy.w #$000C
    bne ClearTournamentSlot
    lda.b #$00
    ldy.w #$0000
ClearTournamentClass:
    sta.w wBracketClass,y
    iny
    cpy.w #$0010
    bne ClearTournamentClass
DrawTournamentTeamsEnd:
.ENDS

; Reserve team 00 in the seeded pool and team 0F in
; the open pool. Fill remaining vacancies with F669 tests.
.BANK 5 SLOT 0
.ORG $C292
.SECTION "PickTournamentClasses" FORCE
PickTournamentClasses:
    lda.b $22
    cmp.b #$FF
    beq ReservePlayerTeam
    rep #$20
    and.w #$00FF
    tay
    sep #$20
    lda.b #$02
    sta.w wBracketClass,y
    dec.b $23
    lda.b $22
    cmp.b #$0F
    beq SelectSeedPool
ReservePlayerTeam:
    lda.b #$01
    sta.w $3D9E
    dec.b $24
SelectSeedPool:
    ldy.w #$000A
TrySeedCandidate:
    lda.w wBracketClass,y
    bne NextSeedCandidate
    jsr.w RollWithVideoCounters
    and.b #$03
    beq MarkSeedCandidate
NextSeedCandidate:
    iny
    cpy.w #$000F
    bne TrySeedCandidate
    ldy.w #$000A
    bra TrySeedCandidate
MarkSeedCandidate:
    lda.b #$02
    sta.w wBracketClass,y
    dec.b $23
    bne TrySeedCandidate
    ldy.w #$0000
TryOpenCandidate:
    lda.w wBracketClass,y
    bne NextOpenCandidate
    jsr.w RollWithVideoCounters
    and.b #$07
    beq MarkOpenCandidate
NextOpenCandidate:
    iny
    cpy.w #$000D
    bne TryOpenCandidate
    ldy.w #$0000
    bra TryOpenCandidate
MarkOpenCandidate:
    lda.b #$01
    sta.w wBracketClass,y
    dec.b $24
    bne TryOpenCandidate
PickTournamentClassesEnd:
.ENDS

; Eight teams into open slots. Rejection sampling skips
; occupied positions and requires two clear random bits.
.BANK 5 SLOT 0
.ORG $C2FA
.SECTION "PlaceOpenTeams" FORCE
PlaceOpenTeams:
    lda.b #$08
    sta.b bracketIndex
    ldy.w #$FFFF
FindOpenClass:
    iny
    lda.w wBracketClass,y
    cmp.b #$01
    bne FindOpenClass
    lda.b #$00
    sta.w wBracketClass,y
    tya
    sta.b $3C
    ldx.w #$FFFF
TryOpenSlot:
    inx
    cpx.w #$0008
    bne ReadOpenSlot
    ldx.w #$0000
ReadOpenSlot:
    phx
    lda.l TournamentOpenSlots,x
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    stx.b bracketPosition
    lda.w wBracketTeams,x
    plx
    cmp.b #$FF
    bne TryOpenSlot
    jsr.w RollWithVideoCounters
    and.b #$03
    bne TryOpenSlot
    ldx.b bracketPosition
    lda.b $3C
    sta.w wBracketTeams,x
    dec.b bracketIndex
    bne FindOpenClass
PlaceOpenTeamsEnd:
.ENDS

; Four seeds go into positions 0, 5, 6 and 11.
.BANK 5 SLOT 0
.ORG $C346
.SECTION "PlaceSeededTeams" FORCE
PlaceSeededTeams:
    lda.b #$04
    sta.b bracketIndex
    ldy.w #$FFFF
FindSeedClass:
    iny
    lda.w wBracketClass,y
    cmp.b #$02
    bne FindSeedClass
    lda.b #$00
    sta.w wBracketClass,y
    tya
    sta.b $3C
    ldx.w #$FFFF
TrySeedSlot:
    inx
    cpx.w #$0004
    bne ReadSeedSlot
    ldx.w #$0000
ReadSeedSlot:
    phx
    lda.l TournamentSeedSlots,x
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    stx.b bracketPosition
    lda.w wBracketTeams,x
    plx
    cmp.b #$FF
    bne TrySeedSlot
    jsr.w RollWithVideoCounters
    and.b #$03
    bne TrySeedSlot
    ldx.b bracketPosition
    lda.b $3C
    sta.w wBracketTeams,x
    dec.b bracketIndex
    bne FindSeedClass
    rts
PlaceSeededTeamsEnd:
.ENDS

; Preview the next pairings using a copy of the surviving
; mask. Team 0F represents the player's slot.
.BANK 5 SLOT 0
.ORG $C393
.SECTION "FindTournamentOpponent" FORCE
FindTournamentOpponent:
    sep #$20
    inc.w wBracketRound
    lda.w wBracketRound
    dec a
    asl a
    rep #$20
    and.w #$00FF
    tax
    lda.w wBracketActive
    sta.w wBracketHistory,x
    sep #$20
    lda.b #$FF
    sta.b bracketOpponent
    ldx.w #$FFFF
ReadPendingPair:
    jsr.w ReadTournamentPair
    lda.b bracketFirstID
    cmp.b #$0F
    bne TestSecondTeam
    lda.b bracketSecondID
    sta.b bracketOpponent
TestSecondTeam:
    lda.b bracketSecondID
    cmp.b #$0F
    bne NextPendingPair
    lda.b bracketFirstID
    sta.b bracketOpponent
NextPendingPair:
    lda.b bracketTerminator
    cmp.b #$FF
    beq ReadPendingPair
    dec.w wBracketRound
    rts
FindTournamentOpponentEnd:
.ENDS

; Use redraw counter bits 3 and 4. Different palette and
; center marker when the party won the final round.
.BANK 5 SLOT 0
.ORG $C3D3
.SECTION "AnimateTournamentTeam" FORCE
AnimateTournamentTeam:
    sep #$20
    inc.w wMenuRedraw
    inc.w wMenuRedraw
    lda.w wMenuRedraw
    and.b #$1F
    lsr a
    lsr a
    lsr a
    sta.b bracketTemp
    lda.w wBracketRound
    beq AnimateTournamentColors
    cmp.b #$04
    bne TestTournamentElimination
    lda.l wStrategyResult
    and.b #$0F
    beq TestTournamentElimination
    lda.b #$04
    sta.b $69
    lda.w wMenuRedraw
    and.b #$1F
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    bne TestTournamentElimination
    lda.b #$12
    sta.b $69
TestTournamentElimination:
    lda.l wStrategyResult
    and.b #$0F
    bne AnimateTournamentColors
    lda.b #$13
    sta.b bracketTemp
AnimateTournamentColors:
    stz.b bracketArgument
    lda.b bracketTemp
    sta.b $68
    sta.b bracketBuffer
    ldx.w #$6000
    stx.b bracketLane
    ldx.w #$0000
    stx.b bracketLayer
    jsr.w LoadPortraitBySlot
    jsr.w WaitMenuVBlank
    stz.b bracketArgument
    lda.b $69
    sta.b bracketBuffer
    ldx.w #$60C0
    stx.b bracketLane
    ldx.w #$0000
    stx.b bracketLayer
    jsr.w LoadPortraitBySlot
    lda.b $68
    sta.b $0B
    stz.b bracketArgument
    stz.b bracketBuffer
    lda.b #$24
    sta.b bracketLane
    lda.b #$0F
    jsr.w FindTeamPosition
    sta.b bracketTemp
    cmp.b #$06
    bcc PlaceTournamentMarker
    sec
    sbc.b #$06
    sta.b bracketTemp
    lda.b #$C4
    sta.b bracketLane
PlaceTournamentMarker:
    lda.b bracketTemp
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b #$0D
    sta.b $0F
    stz.b $12
    jsr.w DrawFixedPortrait
    lda.w wBracketRound
    cmp.b #$04
    bne DoneTournamentMarker
    lda.b bracketBrightness
    cmp.b #$0F
    bne DoneTournamentMarker
    lda.l wStrategyResult
    and.b #$0F
    beq DoneTournamentMarker
    lda.b $69
    sta.b $0B
    lda.b #$01
    sta.b bracketArgument
    stz.b bracketBuffer
    lda.b #$74
    sta.b bracketLane
    lda.b #$5D
    sta.b $0F
    lda.b #$0C
    sta.b $12
    jsr.w DrawFixedPortrait
DoneTournamentMarker:
    rts
AnimateTournamentTeamEnd:
.ENDS

; Search by ID. No bounds check. Caller requires membership.
.BANK 5 SLOT 0
.ORG $C4A1
.SECTION "FindTeamPosition" FORCE
FindTeamPosition:
    phy
    sep #$20
    sta.b bracketTemp
    ldy.w #$FFFF
ScanTeamID:
    iny
    lda.w wBracketTeams,y
    cmp.b bracketTemp
    bne ScanTeamID
    tya
    ply
    rts
FindTeamPositionEnd:
.ENDS

; Read history byte for round index in 06, then test a
; slot from the high bit down.
.BANK 5 SLOT 0
.ORG $C4B4
.SECTION "TestBracketSlot" FORCE
TestBracketSlot:
    phy
    sep #$20
    sta.b bracketTemp
    lsr a
    lsr a
    lsr a
    rep #$20
    and.w #$0001
    sta.b bracketMask
    lda.b bracketArgument
    and.w #$000F
    asl a
    clc
    adc.b bracketMask
    tay
    sep #$20
    lda.b #$80
    sta.b bracketMask
    lda.b bracketTemp
    and.b #$07
    beq ReadTeamBit
ShiftTeamTestMask:
    lsr.b bracketMask
    dec a
    bne ShiftTeamTestMask
ReadTeamBit:
    lda.b bracketMask
    and.w wBracketHistory,y
    ply
    rts
TestBracketSlotEnd:
.ENDS

; Clear the corresponding history bit.
.BANK 5 SLOT 0
.ORG $C4E5
.SECTION "EliminateBracketSlot" FORCE
EliminateBracketSlot:
    phy
    sep #$20
    sta.b bracketTemp
    lsr a
    lsr a
    lsr a
    rep #$20
    and.w #$0001
    sta.b bracketMask
    lda.b bracketArgument
    and.w #$000F
    asl a
    clc
    adc.b bracketMask
    tay
    sep #$20
    lda.b #$80
    sta.b bracketMask
    lda.b bracketTemp
    and.b #$07
    beq ClearTeamBit
ShiftEliminationMask:
    lsr.b bracketMask
    dec a
    bne ShiftEliminationMask
ClearTeamBit:
    lda.b bracketMask
    eor.b #$FF
    and.w wBracketHistory,y
    sta.w wBracketHistory,y
    ply
    rts
EliminateBracketSlotEnd:
.ENDS

; FFFF seeks the current round marker. Pick active slots
; from each side of FF. Return X at the group terminator.
.BANK 5 SLOT 0
.ORG $C55E
.SECTION "ReadTournamentPair" FORCE
ReadTournamentPair:
    sep #$20
    cpx.w #$FFFF
    bne BeginFirstSide
    lda.w wBracketRound
    dec a
    cmp.b #$04
    bcc MakeRoundMarker
    lda.b #$03
MakeRoundMarker:
    ora.b #$F0
    sta.b bracketTemp
SeekRoundMarker:
    inx
    lda.l TournamentPairs,x
    cmp.b bracketTemp
    bne SeekRoundMarker
BeginFirstSide:
    inx
ScanFirstSide:
    lda.l TournamentPairs,x
    cmp.b #$E0
    bcs BeginSecondSide
    sta.b bracketTestSlot
    rep #$20
    and.w #$000F
    tay
    sep #$20
    lda.w wBracketTeams,y
    sta.b bracketTerminator
    lda.w wBracketRound
    dec a
    sta.b bracketArgument
    lda.b bracketTestSlot
    jsr.w TestBracketSlot
    cmp.b #$00
    beq NextFirstSlot
    lda.b bracketTerminator
    sta.b bracketFirstID
    lda.b bracketTestSlot
    sta.b bracketFirstSlot
NextFirstSlot:
    inx
    bra ScanFirstSide
BeginSecondSide:
    inx
ScanSecondSide:
    lda.l TournamentPairs,x
    cmp.b #$E0
    bcs EndPairScan
    sta.b bracketTestSlot
    rep #$20
    and.w #$000F
    tay
    sep #$20
    lda.w wBracketTeams,y
    sta.b bracketTerminator
    lda.w wBracketRound
    dec a
    sta.b bracketArgument
    lda.b bracketTestSlot
    jsr.w TestBracketSlot
    cmp.b #$00
    beq NextSecondSlot
    lda.b bracketTerminator
    sta.b bracketSecondID
    lda.b bracketTestSlot
    sta.b bracketSecondSlot
NextSecondSlot:
    inx
    bra ScanSecondSide
EndPairScan:
    sta.b bracketTerminator
    rts
ReadTournamentPairEnd:
.ENDS

; Copy active mask to history and use field result low
; nibble to select the loser in a party pairing.
.BANK 5 SLOT 0
.ORG $C5E3
.SECTION "ResolveTournamentRound" FORCE
ResolveTournamentRound:
    sep #$20
    lda.w wBracketRound
    bne SaveRoundMask
    rts
SaveRoundMask:
    lda.w wBracketRound
    dec a
    asl a
    rep #$20
    and.w #$00FF
    tax
    lda.w wBracketActive
    sta.w wBracketHistory,x
    sep #$20
    ldx.w #$FFFF
ReadNextTournamentPair:
    jsr.w ReadTournamentPair
    phx
    lda.b bracketFirstID
    cmp.b #$0F
    bne PartyOnSecondSide
    lda.l wStrategyResult
    and.b #$0F
    beq EliminateFirstTeam
    bra EliminateSecondTeam
PartyOnSecondSide:
    lda.b bracketSecondID
    cmp.b #$0F
    bne ResolveNonplayerPair
    lda.l wStrategyResult
    and.b #$0F
    bne EliminateFirstTeam
EliminateSecondTeam:
    lda.b bracketSecondSlot
    jsr.w EliminateBracketSlot
    bra AdvanceTournamentPair
EliminateFirstTeam:
    lda.b bracketFirstSlot
    jsr.w EliminateBracketSlot
    bra AdvanceTournamentPair
ResolveTournamentRoundEnd:
.ENDS

; Prefer IDs 0A and above over lower IDs. Equal classes
; use bit 2 of a random byte.
.BANK 5 SLOT 0
.ORG $C631
.SECTION "ResolveNonplayerPair" FORCE
ResolveNonplayerPair:
    lda.b bracketFirstID
    cmp.b #$0A
    bcs FirstTeamFavored
    lda.b bracketSecondID
    cmp.b #$0A
    bcc RollTournamentMatch
    lda.b bracketFirstSlot
    sta.b bracketIndex
    bra ApplyTournamentLoss
FirstTeamFavored:
    lda.b bracketSecondID
    cmp.b #$0A
    bcs RollTournamentMatch
    lda.b bracketSecondSlot
    sta.b bracketIndex
    bra ApplyTournamentLoss
RollTournamentMatch:
    lda.b bracketFirstSlot
    sta.b bracketIndex
    jsr.w RollWithVideoCounters
    and.b #$07
    cmp.b #$04
    bcc ApplyTournamentLoss
    lda.b bracketSecondSlot
    sta.b bracketIndex
ApplyTournamentLoss:
    lda.b bracketIndex
    jsr.w EliminateBracketSlot
ResolveNonplayerPairEnd:
.ENDS

; Continue at FF. Round marker ends the pass and commits
; survivor bits to the live mask.
.BANK 5 SLOT 0
.ORG $C665
.SECTION "AdvanceTournamentPair" FORCE
AdvanceTournamentPair:
    plx
    lda.b bracketTerminator
    cmp.b #$FF
    beq ReadNextTournamentPair
    lda.w wBracketRound
    dec a
    asl a
    rep #$20
    and.w #$00FF
    tax
    lda.w wBracketHistory,x
    sta.w wBracketActive
    sep #$20
    rts
AdvanceTournamentPairEnd:
.ENDS
