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
.DEFINE tavern_84c_Call_542000 $542000
.DEFINE camp_spaces_Call_550200 $550200
.DEFINE tavern_84c_Call_747010 $747010

; tavern_84c   $415841..$41584C
.ORG $5841
tavern_84c_415841:
    bit.b #$01
    beq Path_415849
    jml.l tavern_84c_Call_542000
Path_415849:
    jml.l tavern_84c_Call_747010

; camp_spaces   $415870..$415873
.ORG $5870
camp_spaces_415870:
    jml.l camp_spaces_Call_550200
