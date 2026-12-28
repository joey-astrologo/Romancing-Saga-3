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
.DEFINE pidona_home_Entry_6B0540 $6B0540

.ORG $967F
Hook_pidona_home_67967F:
    bit.w #$B8BF

.ORG $9682
Hook_pidona_home_679682:
    bne -84 ; to 679630

.ORG $9684
Hook_pidona_home_679684:
    jml.l pidona_home_Entry_6B0540

.ORG $A295
Hook_acacia_67A295:
    cmp.w #$00FD

.ORG $A38F
Hook_marjoram_67A38F:
    bne 111 ; to 67A400

.ORG $CB26
Hook_chervil_scene_67CB26:
    bne 120 ; to 67CBA0

.ORG $E086
Hook_lotus_67E086:
    bne 116 ; to 67E0FC
