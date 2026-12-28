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

.ORG $1A64
Hook_basil_sinon_5D1A64:
    cpy.w #$5D30

.ORG $30C7
Hook_pidona_home_5D30C7:
    bne 40 ; to 5D30F1

.ORG $60C7
Hook_chervil_scene_5D60C7:
    bne 28 ; to 5D60E5

.ORG $7AF6
Hook_dill_5D7AF6:
    cpy.w #$6744

.ORG $8094
Hook_sage_bedroom_5D8094:
    bne -34 ; to 5D8074

.ORG $901A
Hook_anise_menu_5D901A:
    bcs 62 ; to 5D905A

.ORG $A369
Hook_sequoia_formations_5DA369:
    lda.b $D8

.ORG $CA40
Hook_chervil_julian_5DCA40:
    nop
    nop

.ORG $F992
Hook_ash_digits_5DF992:
    ldx.w #$BB81

.ORG $F9AA
Hook_ash_digits_5DF9AA:
    lda.w #$1500
