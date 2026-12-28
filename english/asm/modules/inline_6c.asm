; English rendering and dispatch routines, grouped by original program bank.
.MEMORYMAP
    DEFAULTSLOT 0
    SLOTSIZE $10000
    SLOT 0 $0000
.ENDME
.ROMBANKMAP
    BANKSTOTAL 1
    BANKSIZE $10000
    BANKS 1
.ENDRO
.BANK 0 SLOT 0
.DEFINE trade_setup_Call_6C98A0_local $98A0

; trade_setup   $6C1BE6..$6C1BE9
.ORG $1BE6
trade_setup_6C1BE6:
    jsr.w trade_setup_Call_6C98A0_local
    nop
