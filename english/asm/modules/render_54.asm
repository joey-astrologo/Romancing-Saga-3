; English rendering and dispatch routines, grouped by original program bank.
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

; sycamore   $542343..$54234D
.ORG $2343
sycamore_542343:
    cmp.w #$0055
    beq 10 ; to $542352
    bra Path_54234A
Path_54234A:
    bra Path_54234C
Path_54234C:
    bra 0 ; to $54234E
