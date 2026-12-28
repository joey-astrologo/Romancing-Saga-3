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
.DEFINE rowan_tables_Call_D3FD19 $D3FD19

; rowan_tables   $E3FFF9..$E3FFFC
.ORG $FFF9
rowan_tables_E3FFF9:
    jml.l rowan_tables_Call_D3FD19
