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
.DEFINE army_radom_Call_532D00 $532D00
.DEFINE juniper_merge_Call_556180 $556180
.DEFINE sycamore_Call_556A40 $556A40

; army_radom   $542247..$54224A
.ORG $2247
army_radom_542247:
    jml.l army_radom_Call_532D00

; sycamore   $542432..$542435
.ORG $2432
sycamore_542432:
    jml.l sycamore_Call_556A40

; juniper_merge   $54243C..$54243F
.ORG $243C
juniper_merge_54243C:
    jml.l juniper_merge_Call_556180
