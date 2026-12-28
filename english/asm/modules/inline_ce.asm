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

; basil_actions   $CEFFBB..$CEFFBD
.ORG $FFBB
basil_actions_CEFFBB:
    ; The JML opcode at FFBA belongs to action_linden.
    .DL $5ED920
