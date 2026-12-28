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

.ORG $5850
Hook_aspen_expansion_215850:
    cmp.b #$44

.ORG $5908
Hook_spruce_expansion_215908:
    bra 64 ; to E1594A

.ORG $5960
Hook_aspen_expansion_215960:
    cmp.b #$44

.ORG $5E00
Hook_aspen_expansion_215E00:
    cmp.b #$44
