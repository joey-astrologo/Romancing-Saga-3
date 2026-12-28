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
.DEFINE basil_actions_Call_5ED800 $5ED800
.DEFINE rowan_rescue_Call_ED5EC6 $ED5EC6

; basil_actions   $F902AA..$F902AD
.ORG $02AA
basil_actions_F902AA:
    jml.l basil_actions_Call_5ED800

; rowan_rescue   $F902EA..$F902ED
.ORG $02EA
rowan_rescue_F902EA:
    jml.l rowan_rescue_Call_ED5EC6
