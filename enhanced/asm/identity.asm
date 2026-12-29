; Internal build tag, schema and isolated board size. Cold long-call bank.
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
.ORG $1400
EnhancedIdentity:
    .DB "RS3E"
    .DW $0005
    .DW $8000
    .DB "ENGLISH",0
