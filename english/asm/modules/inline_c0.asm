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
.DEFINE tavern_84c_Call_542200 $542200

; tavern_84c   $C0FEE0..$C0FEE3
.ORG $FEE0
tavern_84c_C0FEE0:
    jml.l tavern_84c_Call_542200
