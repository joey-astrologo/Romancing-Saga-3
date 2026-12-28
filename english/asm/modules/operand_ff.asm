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

.ORG $E113
Hook_laurel_wide_3FE113:
    bne 27 ; to FFE130

.ORG $E61D
Hook_holly_short_3FE61D:
    bcc -35 ; to FFE5FC

.ORG $E63B
Hook_ash_spells_3FE63B:
    bcs 113 ; to FFE6AE

.ORG $ECDE
Hook_dogwood_faye_3FECDE:
    bne 22 ; to FFECF6
