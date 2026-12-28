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
.DEFINE anise_peck_Call_5ED180 $5ED180

; anise_peck   $FE9FCC..$FE9FCF
.ORG $9FCC
anise_peck_FE9FCC:
    jml.l anise_peck_Call_5ED180
