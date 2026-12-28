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
.DEFINE marigold_robin_Entry_5EDE70 $5EDE70

.ORG $5008
Hook_daphne_6D5008:
    bne 112 ; to 6D507A

.ORG $A93C
Hook_redbud_wave_6DA93C:
    ldx.w #$02B7

.ORG $A996
Hook_redbud_wave_6DA996:
    ldx.w #$0204

.ORG $B283
Hook_marigold_robin_6DB283:
    jml.l marigold_robin_Entry_5EDE70
