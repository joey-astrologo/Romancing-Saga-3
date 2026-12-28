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

.ORG $9F9D
Hook_juniper_columns_399F9D:
    ldx.w #$FBEA

.ORG $9FA6
Hook_juniper_columns_399FA6:
    mvn $D0,$7E

.ORG $9FA9
Hook_juniper_columns_399FA9:
    ldx.w #$936F

.ORG $9FB2
Hook_juniper_columns_399FB2:
    mvn $E6,$7E
