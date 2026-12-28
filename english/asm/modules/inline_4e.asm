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
.DEFINE rowan_rescue_Call_ED5EBD $ED5EBD

; rowan_rescue   $4EFFBA..$4EFFBD
.ORG $FFBA
rowan_rescue_4EFFBA:
    jml.l rowan_rescue_Call_ED5EBD
