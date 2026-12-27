; Reset fetches 00:FF00 in emulation mode. Mask IRQ, enter native mode
; with 8-bit A and indices, and switch PBR to C0. No stack or data accesses.
; C gets the old E bit. No return. Continue at InitializeWorkRam.
.BANK 0 SLOT 0
.ORG $FF00
.SECTION "ResetEntry" FORCE
ResetEntry:
    sei
    clc
    xce
    jml InitializeWorkRam
ResetEntryEnd:
.ENDS

; Native NMI. Keep the CPU interrupt frame and live registers intact.
; Transfer control to the installed handler. See tests/mesen/boot.lua.
.ORG $FF07
.SECTION "NativeNmi" FORCE
NativeNmi:
    jml [wNmiTarget]
NativeNmiEnd:
.ENDS

; Native IRQ. Same calling convention, separate pointer.
; Startup writes the slot. Dispatch remains unobserved in the boot test.
.ORG $FF0A
.SECTION "NativeIrq" FORCE
NativeIrq:
    jml [wIrqTarget]
NativeIrqEnd:
.ENDS
