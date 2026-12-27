; Red to white. Constant red, equal five-bit green and blue.
; PulseChoiceColor reflects its phase to obtain an index in 0..31.
.BANK 0 SLOT 0
.ORG $3BF2
.SECTION "ChoiceGradient" FORCE
ChoiceGradient:
    .DW $001F + $0420 * 0, $001F + $0420 * 1, $001F + $0420 * 2, $001F + $0420 * 3
    .DW $001F + $0420 * 4, $001F + $0420 * 5, $001F + $0420 * 6, $001F + $0420 * 7
    .DW $001F + $0420 * 8, $001F + $0420 * 9, $001F + $0420 * 10, $001F + $0420 * 11
    .DW $001F + $0420 * 12, $001F + $0420 * 13, $001F + $0420 * 14, $001F + $0420 * 15
    .DW $001F + $0420 * 16, $001F + $0420 * 17, $001F + $0420 * 18, $001F + $0420 * 19
    .DW $001F + $0420 * 20, $001F + $0420 * 21, $001F + $0420 * 22, $001F + $0420 * 23
    .DW $001F + $0420 * 24, $001F + $0420 * 25, $001F + $0420 * 26, $001F + $0420 * 27
    .DW $001F + $0420 * 28, $001F + $0420 * 29, $001F + $0420 * 30, $001F + $0420 * 31
ChoiceGradientEnd:
.ENDS
