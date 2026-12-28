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

.ORG $0B99
Hook_aster_sinon_6B0B99:
    cmp.w #$8713

.ORG $0BA1
Hook_aster_sinon_6B0BA1:
    cmp.w #$86F1
