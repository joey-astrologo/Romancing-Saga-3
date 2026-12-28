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

.ORG $B6E2
Hook_rowan_tables_26B6E2:
    ldx.w #$5BD0

.ORG $B6E8
Hook_rowan_tables_26B6E8:
    mvn $ED,$7E

.ORG $E1B5
Hook_sycamore_age_26E1B5:
    cpx.w #$0182

.ORG $E2EC
Hook_world_map_26E2EC:
    lda.l $F999E9,x
