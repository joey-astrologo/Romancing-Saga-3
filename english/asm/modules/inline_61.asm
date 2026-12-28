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
.DEFINE dahlia_fix_Call_618D50_local $8D50

; dahlia_fix   $6182CE..$6182D0
.ORG $82CE
dahlia_fix_6182CE:
    jmp.w dahlia_fix_Call_618D50_local
