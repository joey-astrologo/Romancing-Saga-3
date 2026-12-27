; Toggle groups or return directly.
.BANK 63 SLOT 0
.ORG $91E1
.SECTION "MapGroupModes" FORCE
MapGroupModes:
    .DW ToggleMapGroups, ReturnMapGroup
MapGroupModesEnd:
.ENDS

; One entry per program. Zero indicates a line job consumed at load time.
.BANK 63 SLOT 0
.ORG $A5FF
.SECTION "TimedJobHandlers" FORCE
TimedJobHandlers:
    .DW CycleTimedColors, CycleTimedColors, SendTimedHalf, SendTimedHalf
    .DW CycleTimedColors, SendTimedHalf, SendTimedHalf, SendTimedHalf
    .DW SendTimedThird, SendTimedPalette, SendTimedThird, AdjustTimedChannels
    .DW SendTimedTile, AdjustTimedChannels, SendTimedHalf, SendTimedHalf
    .DW SendTimedThird, ReflectTimedBits, AdjustTimedChannels, SendTimedThird
    .DW CycleTimedColors, CycleTimedColors, SendTimedQuarter, SendTimedTextThird
    .DW SendTimedHalf, AdjustTimedChannels, $0000, AdjustTimedChannels
    .DW SendTimedPalette, SendTimedThird, AdjustTimedChannels, CycleTimedColors
    .DW SendTimedThird, AdjustTimedChannels, ShiftTimedPairs, $0000
    .DW $0000, SendTimedPalette, SendTimedThird, SendTimedThird
    .DW $0000, $0000, CycleTimedColors, CycleAllTimedColors
    .DW CycleTimedTail, CycleTimedTail, CycleTimedTail, SendTimedPalette
    .DW AdjustTimedChannels, AdjustTimedChannels, AdjustTimedChannels, CycleTimedTail
    .DW CycleTimedTail, $0000, CycleTimedColors, CycleTimedColors
    .DW $0000, SendTimedThird, SendTimedHalf, SendTimedQuarter
    .DW SendTimedQuarter, SendTimedQuarter, CycleTimedColors, AdjustTimedChannels
    .DW SendTimedTextHalf, SendTimedTextThird, SendTimedTextThird, CycleTimedColors
    .DW CycleTimedColors, CycleTimedColors, CycleTimedColors, CycleTimedColors
    .DW AdjustTimedChannels, AdjustTimedChannels, AdjustTimedChannels, $0000
    .DW SendTimedQuarter, SendTimedThird, AdjustTimedChannels, AdjustTimedChannels
    .DW SendTimedThird, CycleTimedColors, AdjustTimedChannels, AdjustTimedChannels
    .DW SendTimedSixth, CycleTimedColors, AdjustTimedChannels, AdjustTimedChannels
    .DW AdjustTimedChannels, AdjustTimedChannels, AdjustTimedChannels, SendTimedHalf
    .DW SendTimedTextHalf, SendTimedPalette, AdjustTimedChannels, AdjustTimedChannels
    .DW AdjustTimedChannels, $0000, CycleTimedColors, $0000
    .DW AdjustTimedChannels, AdjustTimedChannels, FlashObjectPalette, RandomizeTimedDelay
TimedJobHandlersEnd:
.ENDS

; One-based type maps to a program in FF. The initialization byte
; selects the record shape, including the ten setup-only entries.
.BANK 63 SLOT 0
.ORG $A6CF
.SECTION "TimedJobPrograms" FORCE
TimedJobPrograms:
    .DW $A79F, $A7A5, $A7AB, $A7C1, $A7CD, $A7D4, $A7F2, $A804
    .DW $A80E, $A81C, $A826, $A83C, $A873, $A87B, $A88E, $A8A8
    .DW $A8D4, $A8F6, $A8FD, $A922, $A92D, $A936, $A93F, $A826
    .DW $A961, $A981, $A9A5, $A9A6, $A9DB, $A9F9, $AA13, $AA38
    .DW $AA3E, $AA52, $AA7A, $AA8E, $AA8F, $AA90, $AAA6, $AAB7
    .DW $AAD4, $AAD5, $AAD6, $AADC, $AAF0, $AB41, $AB92, $AC85
    .DW $AC8B, $AC92, $AC99, $ABE3, $AC34, $ACA0, $ACA1, $ACA7
    .DW $ACAD, $ACAE, $ACD4, $ACE2, $ACFC, $AD16, $AD30, $AD36
    .DW $AD69, $AD77, $AD85, $ADA2, $ADA9, $ADAE, $ADB3, $ADB8
    .DW $ADBD, $ADD4, $ADE7, $AE1C, $AE1D, $AE5B, $AE74, $AE8A
    .DW $AEBD, $AF01, $AF0F, $AF34, $AF59, $AF79, $AF84, $AF8F
    .DW $AFC4, $AFF9, $B02E, $B063, $B075, $B087, $B095, $B0CB
    .DW $B104, $B13D, $B13E, $B14F, $B150, $B189, $B1C2, $B1C7
TimedJobProgramsEnd:
.ENDS
