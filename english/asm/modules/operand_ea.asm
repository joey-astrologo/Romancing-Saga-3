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

.ORG $0EE9
Hook_larch_strips_2A0EE9:
    bne 123 ; to EA0F66

.ORG $0EFF
Hook_yew_magic_2A0EFF:
    bne 92 ; to EA0F5D
