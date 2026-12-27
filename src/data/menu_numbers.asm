; The field width selects the initial divisor. The units digit
; goes through the final write even when higher digits were blank.
.BANK 5 SLOT 0
.ORG $CB9E
.SECTION "MenuDecimalPowers" FORCE
MenuDecimalPowers:
    .DW 1, 10, 100, 1000, 10000
MenuDecimalPowersEnd:
.ENDS
