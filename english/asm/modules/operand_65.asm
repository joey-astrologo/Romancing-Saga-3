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

.ORG $D03E
Hook_saffron_menu_65D03E:
    mvn $65,$7E

.ORG $D12D
Hook_saffron_menu_65D12D:
    bne 97 ; to 65D190
