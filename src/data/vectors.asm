; Vector words use the 16-bit offsets of the bank-zero entry mirrors.
.BANK 0 SLOT 0
.ORG $FFE0
.SECTION "CpuVectors" FORCE
CpuVectors:
    .DW $FFFF,$FFFF            ; native reserved
    .DW $FFFF,$FFFF,$FFFF      ; COP, BRK, ABORT
    .DW NativeNmi
    .DW $FFFF                  ; reserved
    .DW NativeIrq
    .DW $FFFF,$FFFF            ; emulation reserved
    .DW $FFFF,$FFFF            ; COP, reserved
    .DW $FFFF,$FFFF            ; ABORT, NMI
    .DW ResetEntry
    .DW $FFFF                  ; IRQ/BRK
CpuVectorsEnd:
.ENDS
