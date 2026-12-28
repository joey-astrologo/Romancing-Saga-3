; Battle map strips. Reader FE:A1CC.
.BANK 62 SLOT 0
.ORG $A1F3
.SECTION "BattleMapStrips" FORCE
BattleMapStrips:
; Counts in bytes, VRAM destinations in words, sources in bank 7E.
    .DW $01C0, $01C0, $01C0, $01C0
    .DW $1800, $18E0, $19C0, $1AA0
    .DW $C200, $C3C0, $C580, $C740
BattleMapStripsEnd:
.ENDS

; Battle graphics strips. Reader FE:A232.
.BANK 62 SLOT 0
.ORG $A259
.SECTION "BattlePixelStrips" FORCE
BattlePixelStrips:
; Counts in bytes, VRAM destinations in words, sources in bank 7E.
    .DW $0E00, $0E00, $0E00, $0E00
    .DW $2000, $2700, $2E00, $3500
    .DW $8200, $9000, $9E00, $AC00
BattlePixelStripsEnd:
.ENDS

; Two-byte tokens. Reader FE:B5CF.
.BANK 62 SLOT 0
.ORG $B5ED
.SECTION "BattleWideTokens" FORCE
BattleWideTokens:
    .DB $20, $21, $22, $23, $25, $FF
BattleWideTokensEnd:
.ENDS

; Digit thresholds. Reader FE:B66E.
.BANK 62 SLOT 0
.ORG $B691
.SECTION "BattleDigitStarts" FORCE
BattleDigitStarts:
    .DW 10000, $09D4
    .DW 1000, $09D5
    .DW 100, $09D6
    .DW 10, $09D7
    .DW 1, $09D8
BattleDigitStartsEnd:
.ENDS

; Text positions. Reader FE:C208.
.BANK 23 SLOT 0
.ORG $E5E3
.SECTION "BattleColumnOffsets" FORCE
BattleColumnOffsets:
    .DW $0000
    .DW $0020
    .DW $0030
    .DW $0050
    .DW $0070
    .DW $0090
    .DW $00A0
    .DW $00C0
    .DW $00E0
    .DW $0100
    .DW $0110
    .DW $0130
    .DW $0150
    .DW $0170
    .DW $0180
    .DW $01A0
    .DW $01C0
    .DW $01E0
BattleColumnOffsetsEnd:
.ENDS

; Text advances. Reader FE:C362.
.BANK 23 SLOT 0
.ORG $E607
.SECTION "BattleColumnSteps" FORCE
BattleColumnSteps:
    .DB $20, $10, $20, $20, $20, $10, $20, $20, $20, $10, $20, $20, $20, $10, $20, $20, $20
BattleColumnStepsEnd:
.ENDS

; Shift quartets. Reader FE:C32E.
.BANK 23 SLOT 0
.ORG $E620
.SECTION "BattleShifts" FORCE
BattleShifts:
; Right and left for the first quadrant, then for the second. FF skips.
    .DB $02, $06, $02, $FF
    .DB $00, $FF, $FF, $00
    .DB $06, $02, $06, $02
    .DB $04, $04, $04, $04
BattleShiftsEnd:
.ENDS

; D7 shift pair pointers. Reader FE:C32E.
.BANK 23 SLOT 0
.ORG $E618
.SECTION "BattleShiftPairs" FORCE
BattleShiftPairs:
    .DW BattleShifts+0
    .DW BattleShifts+4
    .DW BattleShifts+8
    .DW BattleShifts+12
BattleShiftPairsEnd:
.ENDS
