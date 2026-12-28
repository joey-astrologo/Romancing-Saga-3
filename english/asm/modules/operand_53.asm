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

.ORG $600C
Hook_throne_exile_53600C:
    bne 102 ; to 536074

.ORG $7A14
Hook_rosemary_pub_party_537A14:
    bne -17 ; to 537A05

.ORG $CA29
Hook_rosemary_cry_53CA29:
    ldx.w #$CC40
