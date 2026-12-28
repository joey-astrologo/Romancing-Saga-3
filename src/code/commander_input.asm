; Wait for accepted input. A either reports an unavailable
; order or proceeds to target selection.
.BANK 2 SLOT 0
.ORG $29AA
.SECTION "ReadCommanderInput" FORCE
ReadCommanderInput:
    jsl.l ReadBattleRepeat
    bne ReadCommanderInput
    ldx.b battleConfirm
    cpx.w #$0080
    bne DispatchCommanderKey
    jsr.w TestCommanderOrder
    beq AcceptCommanderOrder
    lda.b #$01
    sta.b battleSound
    jsl.l TryBattleSound
    jsl.l AwaitBattleRelease
    jmp.w RefreshCommanderCursor
AcceptCommanderOrder:
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b #$E4
    sta.w $CC05
    jsr.w ConfirmCommanderChoice
    bne RepaintCommander
    jmp.w LeaveCommanderInput
ReadCommanderInputEnd:
.ENDS

; Rebuild all three window elements on retry.
.BANK 2 SLOT 0
.ORG $29E0
.SECTION "RepaintCommander" FORCE
RepaintCommander:
    jsr.w DrawCommanderWindow
    jsr.w DrawCommanderHeader
    jsr.w RefreshCommanderDetail
    bra RefreshCommanderCursor
RepaintCommanderEnd:
.ENDS

; B opens formation selection, directions navigate, X and
; Y enter auxiliary windows. R requests escape.
.BANK 2 SLOT 0
.ORG $29EB
.SECTION "DispatchCommanderKey" FORCE
DispatchCommanderKey:
    cpx.w #$8000
    bne TestCommanderUp
    jsr.w ChooseCommanderFormation
    bne RepaintCommander
    jmp.w LeaveCommanderInput
TestCommanderUp:
    cpx.w #$0800
    bne TestCommanderDown
    jsr.w PreviousCommanderRow
    bra RefreshCommanderCursor
TestCommanderDown:
    cpx.w #$0400
    bne TestCommanderLeft
    jsr.w NextCommanderRow
    bra RefreshCommanderCursor
TestCommanderLeft:
    cpx.w #$0200
    bne TestCommanderRight
    jsr.w CommanderPageLeft
    bra ResumeCommanderCursor
TestCommanderRight:
    cpx.w #$0100
    bne TestCommanderX
    jsr.w CommanderPageRight
    bra ResumeCommanderCursor
TestCommanderX:
    cpx.w #$0040
    bne TestCommanderY
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w ShowPartyResources
    jsl.l AwaitBattleRelease
    bra RepaintCommander
TestCommanderY:
    cpx.w #$4000
    bne TestCommanderR
    jsr.w CommanderAuxiliaryWindow
    lda.b battleFlags
    bit.b #$01
    bne LeaveCommanderInput
    bra RepaintCommander
TestCommanderR:
    cpx.w #$0010
    bne ResumeCommanderCursor
    jsr.w TryCommanderEscape
    beq LeaveCommanderInput
DispatchCommanderKeyEnd:
.ENDS

; Restore cursor and poll again.
.BANK 2 SLOT 0
.ORG $2A50
.SECTION "RefreshCommanderCursor" FORCE
RefreshCommanderCursor:
    jsl.l PlaceBattleRowMarker
    jsl.l QueueBattleTextUpload
ResumeCommanderCursor:
    jsl.l PlaceBattleRowMarker
    jmp.w ReadCommanderInput
RefreshCommanderCursorEnd:
.ENDS

; Save page and row only for non-item orders.
.BANK 2 SLOT 0
.ORG $2A5F
.SECTION "LeaveCommanderInput" FORCE
LeaveCommanderInput:
    lda.b commanderPage
    cmp.b #$01
    beq EndCommanderKey
    sta.w wCommanderPage
    lda.b commanderRow
    sta.w wCommanderRow
EndCommanderKey:
    rts
LeaveCommanderInputEnd:
.ENDS

; Dispatch target selection by page.
.BANK 2 SLOT 0
.ORG $2A6E
.SECTION "ConfirmCommanderChoice" FORCE
ConfirmCommanderChoice:
    lda.b commanderPage
    cmp.b #$00
    bne SelectCommanderItemTarget
    jsr.w TargetCommanderMove
    bra ReturnCommanderTarget
SelectCommanderItemTarget:
    jsr.w TargetCommanderItem
ReturnCommanderTarget:
    rts
ConfirmCommanderChoiceEnd:
.ENDS

; Preserve action ID across target selection. Effect bit
; 08 means retry and requires window restore.
.BANK 2 SLOT 0
.ORG $2A7D
.SECTION "TargetCommanderMove" FORCE
TargetCommanderMove:
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleActionID
    lda.b commanderRow
    bne PickCommanderTarget
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$2B
    beq AcceptCommanderMove
    jsr.w TestFormationOrder
    bne AcceptCommanderMove
PickCommanderTarget:
    ldy.w #$0008
    lda (battleCommand),y
    pha
    lda.b battleActionID
    sta (battleCommand),y
    jsr.w SendCombinationHighlights
    ldx.b battleSubject
    stx.b battleActor
    jsr.w ChooseMemberTarget
    pla
    ldy.w #$0008
    sta (battleCommand),y
    lda.b battleEffectFlags
    bit.b #$08
    beq AcceptCommanderMove
    and.b #$F7
    sta.b battleEffectFlags
    jsr.w SendPartyResultPreview
    lda.b #$FF
    bra ReturnCommanderMove
AcceptCommanderMove:
    lda.b #$00
ReturnCommanderMove:
    rts
TargetCommanderMoveEnd:
.ENDS

; Temporarily set the subject byte to zero while targeting.
.BANK 2 SLOT 0
.ORG $2AC4
.SECTION "TargetCommanderItem" FORCE
TargetCommanderItem:
    ldy.w #$0000
    lda (battleCommand),y
    pha
    lda.b #$00
    sta (battleCommand),y
    ldx.b battleSubject
    stx.b battleActor
    jsr.w ChooseMemberTarget
    pla
    ldy.w #$0000
    sta (battleCommand),y
    lda.b battleEffectFlags
    bit.b #$08
    beq EndCommanderItem
    and.b #$F7
    sta.b battleEffectFlags
    lda.b #$FF
EndCommanderItem:
    rts
TargetCommanderItemEnd:
.ENDS

; Wrap to last entry on up from zero.
.BANK 2 SLOT 0
.ORG $2AE8
.SECTION "PreviousCommanderRow" FORCE
PreviousCommanderRow:
    jsr.w RestoreCommanderRowColor
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b commanderRow
    beq WrapCommanderUp
    dec.b commanderRow
    bra HighlightPreviousRow
WrapCommanderUp:
    ldy.w #$0000
    lda (commanderList),y
    dec a
    sta.b commanderRow
HighlightPreviousRow:
    jsr.w SetCommanderAction
    jsr.w HighlightCommanderRow
    jsr.w RefreshCommanderDetail
    rts
PreviousCommanderRowEnd:
.ENDS

; Wrap to zero at end of list.
.BANK 2 SLOT 0
.ORG $2B0D
.SECTION "NextCommanderRow" FORCE
NextCommanderRow:
    jsr.w RestoreCommanderRowColor
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    ldy.w #$0000
    lda (commanderList),y
    dec a
    cmp.b commanderRow
    beq WrapCommanderDown
    inc.b commanderRow
    bra HighlightNextRow
WrapCommanderDown:
    stz.b commanderRow
HighlightNextRow:
    jsr.w SetCommanderAction
    jsr.w HighlightCommanderRow
    jsr.w RefreshCommanderDetail
    rts
NextCommanderRowEnd:
.ENDS

; Redraw between leftward transition calls if accepted.
.BANK 2 SLOT 0
.ORG $2B32
.SECTION "CommanderPageLeft" FORCE
CommanderPageLeft:
    jsr.w SwitchCommanderPage
    bne EndCommanderLeft
    jsl.l SlideBattleRowsLeft
    jsr.w DrawCommanderWindow
    jsr.w DrawCommanderHeader
    jsr.w RefreshCommanderDetail
    jsl.l RevealBattleRowsLeft
    stz.b $19
EndCommanderLeft:
    rts
CommanderPageLeftEnd:
.ENDS

; Mirror the page change for right input.
.BANK 2 SLOT 0
.ORG $2B4B
.SECTION "CommanderPageRight" FORCE
CommanderPageRight:
    jsr.w SwitchCommanderPage
    bne EndCommanderRight
    jsl.l SlideBattleRowsRight
    jsr.w DrawCommanderWindow
    jsr.w DrawCommanderHeader
    jsr.w RefreshCommanderDetail
    jsl.l RevealBattleRowsRight
    stz.b $19
EndCommanderRight:
    rts
CommanderPageRightEnd:
.ENDS

; Toggle between moves and items. Empty list restores
; old pointer and page. Clamp unavailable rows to zero.
.BANK 2 SLOT 0
.ORG $2B64
.SECTION "SwitchCommanderPage" FORCE
SwitchCommanderPage:
    lda.b commanderPage
    sta.b battleWorkA
    ldx.b commanderList
    stx.b commanderPreviousList
    lda.b commanderPage
    cmp.b #$00
    bne UseCommanderMoves
    lda.b #$01
    ldx.w #$14F8
    bra TestCommanderList
UseCommanderMoves:
    lda.b #$00
    ldx.w #$14ED
TestCommanderList:
    sta.b commanderPage
    stx.b commanderList
    ldy.w #$0000
    lda (commanderList),y
    bne CheckCommanderRow
    lda.b #$01
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b battleWorkA
    sta.b commanderPage
    ldx.b commanderPreviousList
    stx.b commanderList
    jsl.l AwaitBattleRelease
    lda.b #$FF
    bra EndCommanderPage
CheckCommanderRow:
    dec a
    cmp.b commanderRow
    bcs AcceptCommanderPage
    stz.b commanderRow
AcceptCommanderPage:
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b #$00
EndCommanderPage:
    rts
SwitchCommanderPageEnd:
.ENDS

; Request bit zero blocks escape. Require A at the prompt
; to set the outcome and exit flag.
.BANK 2 SLOT 0
.ORG $2BB3
.SECTION "TryCommanderEscape" FORCE
TryCommanderEscape:
    lda.w wBattleRequest
    bit.b #$01
    beq AskCommanderEscape
    jsr.w ShowEscapeBlocked
    jsr.w DrawCommanderWindow
    jsr.w DrawCommanderHeader
    jsr.w RefreshCommanderDetail
    bra RestoreCommanderList
AskCommanderEscape:
    jsr.w PromptMemberEscape
    ldx.b battleConfirm
    cpx.w #$0080
    bne CancelCommanderEscape
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    lda.b #$03
    sta.b battleOutcome
    lda.b #$00
    sta.b battleOutcomeSide
    lda.b battleFlags
    ora.b #$01
    sta.b battleFlags
    lda.b #$00
    bra ReturnCommanderEscape
TryCommanderEscapeEnd:
.ENDS

; Restore cursor colors, redraw the current choice and retry.
.BANK 2 SLOT 0
.ORG $2BEC
.SECTION "CancelCommanderEscape" FORCE
CancelCommanderEscape:
    lda.b #$02
    sta.b battleSound
    jsl.l TryBattleSound
RestoreCommanderList:
    jsr.w ClearBattleRow
    lda.b commanderRow
    bit.b #$01
    bne OddCommanderColor
    ldx.w #$0000
    bra ApplyCommanderColor
OddCommanderColor:
    ldx.w #$0C00
ApplyCommanderColor:
    stx.b commanderPalette
    jsr.w PaintBattleRow
    jsr.w HighlightCommanderRow
    lda.b commanderPage
    cmp.b #$00
    bne ReprintCommanderItem
    jsr.w PrintCommanderMove
    bra RetryCommanderEscape
ReprintCommanderItem:
    jsr.w PrintCommanderItem
RetryCommanderEscape:
    lda.b #$FF
ReturnCommanderEscape:
    rts
CancelCommanderEscapeEnd:
.ENDS

; Restore alternating row colors or 0400 if unavailable.
.BANK 2 SLOT 0
.ORG $2C1E
.SECTION "RestoreCommanderRowColor" FORCE
RestoreCommanderRowColor:
    jsr.w TestCommanderOrder
    bne RestoreDisabledColor
    lda.b commanderRow
    bit.b #$01
    bne RestoreOddColor
    ldx.w #$0000
    bra ApplyRestoredColor
RestoreOddColor:
    ldx.w #$0C00
    bra ApplyRestoredColor
RestoreDisabledColor:
    ldx.w #$0400
ApplyRestoredColor:
    stx.b commanderPalette
    jsr.w PaintBattleRow
    rts
RestoreCommanderRowColorEnd:
.ENDS

; Distinguish selectable and disabled orders.
.BANK 2 SLOT 0
.ORG $2C3C
.SECTION "HighlightCommanderRow" FORCE
HighlightCommanderRow:
    jsr.w TestCommanderOrder
    bne DisabledCommanderRow
    ldx.w #$0800
    bra SetCommanderHighlight
DisabledCommanderRow:
    ldx.w #$0400
SetCommanderHighlight:
    stx.b commanderPalette
    jsr.w PaintBattleRow
    rts
HighlightCommanderRowEnd:
.ENDS

; Save both list pointers and cursor across the formation
; screen. Restore them even on an escape result.
.BANK 2 SLOT 0
.ORG $2C4F
.SECTION "ChooseCommanderFormation" FORCE
ChooseCommanderFormation:
    ldx.b battleCommand
    phx
    ldx.b commanderList
    phx
    lda.b commanderPage
    pha
    lda.b commanderRow
    pha
    lda.b battlePartySize
    cmp.b #$01
    beq DenyCommanderFormation
    cmp.b $2E
    beq EnterCommanderFormation
DenyCommanderFormation:
    lda.b #$01
    sta.b battleSound
    jsl.l TryBattleSound
    bra RestoreCommanderFormation
EnterCommanderFormation:
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w BuildFormationSet
    jsr.w BuildFormationPages
    jsr.w RestoreFormationCursor
    jsr.w OpenFormationMenu
    lda.b battleOutcome
    cmp.b #$03
    bne CheckCommanderFormation
    pla
    sta.b commanderRow
    pla
    sta.b commanderPage
    plx
    stx.b commanderList
    plx
    stx.b battleCommand
    jsr.w SetCommanderAction
    lda.b #$00
    bra ReturnCommanderFormation
ChooseCommanderFormationEnd:
.ENDS

; Reject unchanged selection. Restore command context
; before entering confirmation.
.BANK 2 SLOT 0
.ORG $2C9C
.SECTION "CheckCommanderFormation" FORCE
CheckCommanderFormation:
    lda.b #$FF
    sta.b battleOutcome
    sta.b battleOutcomeSide
    lda.b battleFlags
    and.b #$FE
    sta.b battleFlags
    lda.b battleEffectFlags
    bit.b #$04
    beq TestChangedFormation
    and.b #$FB
    sta.b battleEffectFlags
    bra RestoreCommanderFormation
TestChangedFormation:
    lda.b #$00
    xba
    lda.b commanderRow
    clc
    adc.b #$01
    tay
    lda (commanderList),y
    cmp.b commanderFormation
    beq RestoreCommanderFormation
    sta.w wCommanderNewFormation
    pla
    sta.b commanderRow
    pla
    sta.b commanderPage
    plx
    stx.b commanderList
    plx
    stx.b battleCommand
    jsr.w ApplyCommanderFormation
    beq ReturnCommanderFormation
    bra RetryCommanderFormation
RestoreCommanderFormation:
    pla
    sta.b commanderRow
    pla
    sta.b commanderPage
    plx
    stx.b commanderList
    plx
    stx.b battleCommand
RetryCommanderFormation:
    jsl.l AwaitBattleRelease
    lda.b #$FF
ReturnCommanderFormation:
    rts
CheckCommanderFormationEnd:
.ENDS

; Use a temporary category 03 command. Commit formation
; only on acceptance and restore both original fields.
.BANK 2 SLOT 0
.ORG $2CEC
.SECTION "ApplyCommanderFormation" FORCE
ApplyCommanderFormation:
    lda.b commanderPage
    pha
    lda.b commanderRow
    pha
    ldy.w #$0007
    lda (battleCommand),y
    pha
    ldy.w #$0008
    lda (battleCommand),y
    pha
    ldy.w #$0007
    lda.b #$03
    sta (battleCommand),y
    ldy.w #$0008
    lda.w wCommanderNewFormation
    sta (battleCommand),y
    lda.b #$00
    sta.b commanderPage
    stz.b commanderRow
    jsr.w ConfirmCommanderChoice
    bne DeclineCommanderFormation
    lda.w wCommanderNewFormation
    sta.b commanderFormation
    pla
    ldy.w #$0008
    sta (battleCommand),y
    pla
    ldy.w #$0007
    sta (battleCommand),y
    pla
    sta.b commanderRow
    pla
    sta.b commanderPage
    lda.b #$00
    bra EndCommanderFormation
DeclineCommanderFormation:
    pla
    ldy.w #$0008
    sta (battleCommand),y
    pla
    ldy.w #$0007
    sta (battleCommand),y
    pla
    sta.b commanderRow
    pla
    sta.b commanderPage
    lda.b #$FF
EndCommanderFormation:
    rts
ApplyCommanderFormationEnd:
.ENDS

; Y path. Preserve list and command pointers across 3390.
.BANK 2 SLOT 0
.ORG $2D48
.SECTION "CommanderAuxiliaryWindow" FORCE
CommanderAuxiliaryWindow:
    ldx.b battleCommand
    phx
    ldx.b commanderList
    phx
    lda.b commanderPage
    pha
    lda.b commanderRow
    pha
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    jsr.w ChooseBattleStrategy
    jsl.l AwaitBattleRelease
    pla
    sta.b commanderRow
    pla
    sta.b commanderPage
    plx
    stx.b commanderList
    plx
    stx.b battleCommand
    rts
CommanderAuxiliaryWindowEnd:
.ENDS

; Initialize five participant bytes to FF. Items and 56
; use a separate eligibility test. Zero indicates enabled.
.BANK 2 SLOT 0
.ORG $2D70
.SECTION "TestCommanderOrder" FORCE
TestCommanderOrder:
    ldx.w #$0000
    lda.b #$FF
ClearCommanderParticipant:
    sta.w wCommanderParticipants,x
    inx
    cpx.w #$0005
    bne ClearCommanderParticipant
    lda.b commanderPage
    cmp.b #$01
    beq CheckItemOrSpecial
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$56
    bne CheckCommanderMove
CheckItemOrSpecial:
    jsr.w ValidateSidePoints
    bne BlockCommanderOrder
    lda.b #$05
    sta.w wCommanderParticipants
    bra AllowCommanderOrder
CheckCommanderMove:
    lda.b commanderRow
    beq AllowCommanderOrder
    jsr.w TestCommanderRequirements
    bne BlockCommanderOrder
    jsr.w ValidateParticipants
    bne BlockCommanderOrder
    jsr.w ValidateSidePoints
    bra ReturnCommanderOrder
AllowCommanderOrder:
    lda.b #$00
    bra ReturnCommanderOrder
BlockCommanderOrder:
    lda.b #$FF
ReturnCommanderOrder:
    rts
TestCommanderOrderEnd:
.ENDS

; Prefer action byte 6, then bit tests in action byte 7.
.BANK 2 SLOT 0
.ORG $2DB3
.SECTION "TestCommanderRequirements" FORCE
TestCommanderRequirements:
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleActionID
    jsr.w LocateBattleCombination
    ldy.w #$0006
    lda [commanderAction],y
    beq ReadCommanderRequirements
    jsr.w CollectCommandActors
    bra EndCommanderRequirements
ReadCommanderRequirements:
    ldy.w #$0007
    lda [commanderAction],y
    beq EndCommanderRequirements
    bit.b #$01
    beq TestSecondRequirement
    jsr.w OrderCombinationPartners
    bra EndCommanderRequirements
TestSecondRequirement:
    bit.b #$02
    beq OtherCommanderRequirement
    jsr.w CollectRoleCasters
    bra EndCommanderRequirements
OtherCommanderRequirement:
    jsr.w MatchCombinationSchool
EndCommanderRequirements:
    rts
TestCommanderRequirementsEnd:
.ENDS
