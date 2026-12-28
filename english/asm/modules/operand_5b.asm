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
.DEFINE ash_spells_Entry_FFE63D $FFE63D

.ORG $500E
Hook_magnolia_slots_5B500E:
    bne 40 ; to 5B5038

.ORG $5015
Hook_magnolia_slots_more_5B5015:
    bne 36 ; to 5B503B

.ORG $5032
Hook_ash_spells_5B5032:
    jml.l ash_spells_Entry_FFE63D

.ORG $5395
Hook_magnolia_slots_more_5B5395:
    bne 49 ; to 5B53C8

.ORG $581C
Hook_magnolia_slots_5B581C:
    bne -102 ; to 5B57B8

.ORG $583C
Hook_yew_magic_5B583C:
    bne 98 ; to 5B58A0

.ORG $590A
Hook_magnolia_slots_more_5B590A:
    bne -38 ; to 5B58E6

.ORG $5917
Hook_magnolia_slots_5B5917:
    bne -57 ; to 5B58E0

.ORG $593A
Hook_yew_magic_5B593A:
    bne -76 ; to 5B58F0

.ORG $598D
Hook_magnolia_center_5B598D:
    bra 65 ; to 5B59D0

.ORG $A3D6
Hook_hawthorn_5BA3D6:
    ldx.w #$0497

.ORG $DFB4
Hook_magnolia_slots_more_5BDFB4:
    bne 28 ; to 5BDFD2

.ORG $DFBB
Hook_magnolia_guard_5BDFBB:
    bne 18 ; to 5BDFCF

.ORG $DFC3
Hook_magnolia_guard_5BDFC3:
    bne 10 ; to 5BDFCF

.ORG $F555
Hook_magnolia_center_5BF555:
    lda.w #$61D9

.ORG $F55A
Hook_magnolia_center_5BF55A:
    lda.w #$5BF5

.ORG $F7A1
Hook_magnolia_center_5BF7A1:
    lda.w #$ADD9

.ORG $F7A6
Hook_magnolia_center_5BF7A6:
    lda.w #$5BF7

.ORG $F865
Hook_magnolia_center_5BF865:
    lda.w #$71D9

.ORG $F86A
Hook_magnolia_center_5BF86A:
    lda.w #$5BF8

.ORG $FC39
Hook_magnolia_center_5BFC39:
    lda.w #$45D9

.ORG $FC3E
Hook_magnolia_center_5BFC3E:
    lda.w #$5BFC
