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
.DEFINE camp_advance_Entry_FA58E0 $FA58E0

.ORG $1B86
Hook_camp_advance_001B86:
    jsl.l camp_advance_Entry_FA58E0
