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
.DEFINE kalmia_Call_41581F $41581F
.DEFINE chervil_julian_Call_67E083 $67E083
.DEFINE chervil_julian_Call_6AA930 $6AA930

; kalmia   $67A1F0..$67A1F7
.ORG $A1F0
kalmia_67A1F0:
    lda.l $6CA000,x
    jml.l kalmia_Call_41581F

; chervil_julian   $67CBA0..$67CBAC
.ORG $CBA0
chervil_julian_67CBA0:
    bit.w #$FB6E
    beq Path_67CBA9
    jml.l chervil_julian_Call_67E083
Path_67CBA9:
    jml.l chervil_julian_Call_6AA930
