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
.DEFINE Timing_Call_5BD400 $5BD400

; Timing   $FFE5FC..$FFE5FF
.ORG $E5FC
Timing_FFE5FC:
    jml.l Timing_Call_5BD400
