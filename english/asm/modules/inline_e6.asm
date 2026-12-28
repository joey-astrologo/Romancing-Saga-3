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
.DEFINE sycamore_age_Call_5C2B00 $5C2B00
.DEFINE rowan_tables_Call_ED5F2F $ED5F2F

; rowan_tables   $E6B6F4..$E6B6F7
.ORG $B6F4
rowan_tables_E6B6F4:
    jml.l rowan_tables_Call_ED5F2F

; sycamore_age   $E6E1BD..$E6E1C2
.ORG $E1BD
sycamore_age_E6E1BD:
    jsl.l sycamore_age_Call_5C2B00
    bra 6 ; to $E6E1C9
