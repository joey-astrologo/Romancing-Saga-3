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

.ORG $ED83
Hook_staff_roll_2BED83:
    nop
    nop
    nop

.ORG $EE18
Hook_staff_roll_2BEE18:
    lda.l $790000,x
