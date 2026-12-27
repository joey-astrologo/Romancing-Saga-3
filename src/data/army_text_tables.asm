; Text controls 24 through 46. The index check allows higher invalid slots.
.BANK 3 SLOT 0
.ORG $08E4
.SECTION "ArmyTextControls" FORCE
ArmyTextControls:
    .DW NewArmyTextRow, DelayArmyText, OpenArmySpeech, InsertArmyLeader, InsertArmyRemainder
    .DW InsertArmyFirstCount, InsertArmySecondCount, InsertArmyFormation, InsertArmyOrder, ScrollArmyText
    .DW EndArmyText, ResetArmyTextPanel, TestArmySecondCount, InsertArmySideCount, SetArmyTextSound
    .DW RaiseArmyTextGroup, LowerArmyTextGroup, ResetArmyTextSound, PlayArmyTextEffect, ShowArmyContinue
    .DW InsertArmyOption, InsertArmySideName, PauseArmyUpdates, SoundArmyPause, InsertArmyShortName
    .DW SignalArmyTextGroup, OpenTallArmySpeech, InsertArmyTile, OpenWideArmySpeech, InsertArmyTurn
    .DW InsertCurrentOrder, InsertArmyProduct, InsertArmyValue, WaitArmyContinue, InsertArmyHistory
ArmyTextControlsEnd:
.ENDS

; FA display operations in command order.
.BANK 3 SLOT 0
.ORG $1628
.SECTION "ArmyPanelCommands" FORCE
ArmyPanelCommands:
    .DW NextArmyPanelRow, OpenArmyPanel, TransferArmyPanel, RefreshArmyPanel, EraseArmyPanel
    .DW DrawArmyOrderList, SpeakArmyMessage, HideArmyPanel, IntroduceArmyScenario, PrintArmyFormation
ArmyPanelCommandsEnd:
.ENDS

; Speaker, fixed color.
.BANK 3 SLOT 0
.ORG $09C0
.SECTION "ArmyPanelStyles" FORCE
ArmyPanelStyles:
    .DW $9F01, $3002, $9F00, $3000, $DF00
ArmyPanelStylesEnd:
.ENDS

; Packed glyphs.
.BANK 3 SLOT 0
.ORG $12C2
.SECTION "ArmyPackedLayout" FORCE
ArmyPackedLayout:
    ; Byte offset, ink mask, shift pair (right/left), hold/aligned flags.
    .DW $0000, $FFFC, $1000, $0100
    .DW $0000, $C000, $020E, $0000
    .DW $0020, $F000, $040C, $0000
    .DW $0040, $FC00, $060A, $0000
    .DW $0060, $FF00, $0808, $0000
    .DW $0080, $FFC0, $0A06, $0000
    .DW $00A0, $FFF0, $0C04, $0000
    .DW $00C0, $FFFC, $0E02, $0001
    .DW $00E0, $FFFC, $1000, $0100
    .DW $00E0, $C000, $020E, $0000
    .DW $0100, $F000, $040C, $0000
    .DW $0120, $FC00, $060A, $0000
    .DW $0140, $FF00, $0808, $0000
    .DW $0160, $FFC0, $0A06, $0000
    .DW $0180, $FFF0, $0C04, $0000
    .DW $01A0, $FFFC, $0E02, $0001
    .DW $01C0, $FFFC, $1000, $0100
    .DW $01C0, $C000, $020E, $0000
ArmyPackedLayoutEnd:
.ENDS

; Aligned glyphs.
.BANK 3 SLOT 0
.ORG $1352
.SECTION "ArmyGridLayout" FORCE
ArmyGridLayout:
    ; Byte offset, ink mask, shift pair (right/left), hold/aligned flags.
    .DW $0000, $FFFC, $1000, $0100
    .DW $0020, $FFFC, $1000, $0100
    .DW $0040, $FFFC, $1000, $0100
    .DW $0060, $FFFC, $1000, $0100
    .DW $0080, $FFFC, $1000, $0100
    .DW $00A0, $FFFC, $1000, $0100
    .DW $00C0, $FFFC, $1000, $0100
    .DW $00E0, $FFFC, $1000, $0100
    .DW $0100, $FFFC, $1000, $0100
    .DW $0120, $FFFC, $1000, $0100
    .DW $0140, $FFFC, $1000, $0100
    .DW $0160, $FFFC, $1000, $0100
    .DW $0180, $FFFC, $1000, $0100
    .DW $01A0, $FFFC, $1000, $0100
    .DW $01C0, $FFFC, $1000, $0100
    .DW $01E0, $FFFC, $1000, $0100
ArmyGridLayoutEnd:
.ENDS

; Pulse and vector offsets.
.BANK 3 SLOT 0
.ORG $15D3
.SECTION "ArmyButtonPriority" FORCE
ArmyButtonPriority:
    .DW $0009, $0221, $0406, $061E, $0800, $0A03
    .DW $0C18, $0E1B, $100C, $120F, $1412, $1615
ArmyButtonPriorityEnd:
.ENDS

; Class bonus offsets.
.BANK 3 SLOT 0
.ORG $45F5
.SECTION "ArmyBonusOffsets" FORCE
ArmyBonusOffsets:
    .DW $0000, $0005, $000A
ArmyBonusOffsetsEnd:
.ENDS

; Class bonus checks.
.BANK 3 SLOT 0
.ORG $45FB
.SECTION "ArmyBonusChecks" FORCE
ArmyBonusChecks:
    .DB 2
    .DW LearnMarkedOrder, TestEnemyThreshold
    .DB 2
    .DW LearnMarkedOrder, TestPartyThreshold
    .DB 1
    .DW LearnMarkedOrder
ArmyBonusChecksEnd:
.ENDS

; Indexed button calls.
.BANK 3 SLOT 0
.ORG $4868
.SECTION "ArmyButtonVectors" FORCE
ArmyButtonVectors:
    ; Rows for inactive, order and formation modes. Columns follow ArmyButtonPriority.
    .DW OpenArmyOrderMenu, IgnoreArmyButton, IgnoreArmyButton, IgnoreArmyButton
    .DW IgnoreArmyButton, OpenArmyOrderMenu, IgnoreArmyButton, IgnoreArmyButton
    .DW IgnoreArmyButton, IgnoreArmyButton, IgnoreArmyButton, IgnoreArmyButton
    .DW ConfirmArmyOrderA, CancelArmyOrder, IgnoreArmyButton, IgnoreArmyButton
    .DW IgnoreArmyButton, ConfirmArmyOrderL, IgnoreArmyButton, CancelArmyOrder
    .DW IgnoreArmyButton, IgnoreArmyButton, SelectNextOrder, SelectPreviousOrder
    .DW AcceptArmyChoice, IgnoreArmyButton, IgnoreArmyButton, IgnoreArmyButton
    .DW IgnoreArmyButton, AcceptArmyChoice, IgnoreArmyButton, IgnoreArmyButton
    .DW IgnoreArmyButton, IgnoreArmyButton, NextArmyChoice, PreviousArmyChoice
ArmyButtonVectorsEnd:
.ENDS

; Button rows.
.BANK 3 SLOT 0
.ORG $4862
.SECTION "ArmySelectionRows" FORCE
ArmySelectionRows:
    .DW ArmyButtonVectors, ArmyButtonVectors+24, ArmyButtonVectors+48
ArmySelectionRowsEnd:
.ENDS

; Scenario caption.
.BANK 3 SLOT 0
.ORG $4B4A
.SECTION "ArmyStartCaptions" FORCE
ArmyStartCaptions:
    .DB $04, $32, $2C, $33, $30, $35, $36, $04
ArmyStartCaptionsEnd:
.ENDS
