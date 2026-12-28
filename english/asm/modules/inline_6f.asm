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
.DEFINE camp_rowan_Call_EF87C0 $EF87C0

; camp_rowan   $6F8D75..$6F8D78
.ORG $8D75
camp_rowan_6F8D75:
    jml.l camp_rowan_Call_EF87C0
