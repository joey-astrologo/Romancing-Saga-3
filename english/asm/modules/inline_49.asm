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
.DEFINE citron_scene_Call_49D400 $49D400

; citron_scene   $49952A..$49952D
.ORG $952A
citron_scene_49952A:
    jml.l citron_scene_Call_49D400
