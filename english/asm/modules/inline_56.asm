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
.DEFINE army_strategy_Call_69C300 $69C300

; army_strategy   $5616A2..$5616A8
.ORG $16A2
army_strategy_5616A2:
    stz.b $09
    plb
    jml.l army_strategy_Call_69C300
