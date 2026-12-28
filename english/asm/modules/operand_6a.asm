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

.ORG $33CF
Hook_cumin_thomas_6A33CF:
    cpx.w #$D882

.ORG $900F
Hook_caper_commands_6A900F:
    bcs 18 ; to 6A9023

.ORG $9094
Hook_caper_commands_6A9094:
    bne -103 ; to 6A902F

.ORG $A9C6
Hook_chervil_julian_6AA9C6:
    bne -16 ; to 6AA9B8
