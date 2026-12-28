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
.DEFINE saffron_actions_Call_5ED400 $5ED400
.DEFINE daphne_Call_6A903E $6A903E
.DEFINE daphne_Call_6A9A00 $6A9A00
.DEFINE daphne_Call_6D8114 $6D8114
.DEFINE daphne_Call_FFE146 $FFE146
.DEFINE daphne_Call_FFE16E $FFE16E

; saffron_actions   $D9BFBA..$D9BFBD
.ORG $BFBA
saffron_actions_D9BFBA:
    jml.l saffron_actions_Call_5ED400

; daphne   $D9E503..$D9E511
.ORG $E503
daphne_D9E503:
    cmp.w #$2C2A
    beq daphne_D9E516
    cmp.w #$2860
    bcs Path_D9E51A
    nop
    jml.l daphne_Call_FFE146

; daphne   $D9E516..$D9E52E
.ORG $E516
daphne_D9E516:
    jml.l daphne_Call_6D8114
Path_D9E51A:
    beq Path_D9E525
    cmp.w #$2874
    beq Path_D9E52B
    jml.l daphne_Call_FFE16E
Path_D9E525:
    nop
    nop
    jml.l daphne_Call_6A903E
Path_D9E52B:
    jml.l daphne_Call_6A9A00
