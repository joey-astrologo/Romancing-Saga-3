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
.DEFINE camp_juniper_Call_450200 $450200
.DEFINE camp_juniper_Call_536000 $536000
.DEFINE camp_juniper_Call_557710 $557710

; camp_juniper   $FA5B00..$FA5B0B
.ORG $5B00
camp_juniper_FA5B00:
    jml.l camp_juniper_Call_450200
    jml.l camp_juniper_Call_536000
    jml.l camp_juniper_Call_557710
