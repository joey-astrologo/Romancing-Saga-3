; English entry points, grouped by original program bank.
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
.DEFINE camp_advance_Entry_EDFE00 $EDFE00

.ORG $1FF7
Hook_camp_advance_3F1FF7:
    jml.l camp_advance_Entry_EDFE00
    nop
