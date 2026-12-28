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
.DEFINE creation_lower_Entry_E3FB40_near $FB40

.ORG $FA65
Hook_creation_lower_23FA65:
    jsr.w creation_lower_Entry_E3FB40_near

.ORG $FA71
Hook_creation_lower_23FA71:
    lda.w #$FC00

.ORG $FA90
Hook_creation_lower_23FA90:
    lda.l $E3FC80,x
