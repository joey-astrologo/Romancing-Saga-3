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

.ORG $2055
Hook_primula_542055:
    bne 118 ; to 5420CD

.ORG $2063
Hook_quince_542063:
    bmi 111 ; to 5420D4

.ORG $2308
Hook_sage_bedroom_542308:
    bne 118 ; to 542380

.ORG $2313
Hook_sycamore_542313:
    bne 46 ; to 542343

.ORG $2320
Hook_juniper_merge_542320:
    bne 78 ; to 542370

.ORG $244F
Hook_sage_bedroom_54244F:
    bne -89 ; to 5423F8

.ORG $2467
Hook_juniper_merge_542467:
    bne -121 ; to 5423F0
