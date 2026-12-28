; Actor levels normally fit in two places. Keep the original handling
; for out-of-range saved bytes. Both paths use the same decimal formatter.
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
.ORG $FB80
Level:
    php
    lda.b $0E
    cmp.b #100
    bcs Native
    plp
    jmp $FA00
Native:
    plp
    jmp $F8EC
