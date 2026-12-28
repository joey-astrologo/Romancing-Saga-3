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
.DEFINE lotus_Call_67E190_local $E190
.DEFINE pidona_home_Call_534740 $534740
.DEFINE fennel_palace_Call_67A380 $67A380
.DEFINE oregano_escape_Call_67E080 $67E080
.DEFINE acacia_Call_75F608 $75F608

; fennel_palace   $67443B..$67443E
.ORG $443B
fennel_palace_67443B:
    jml.l fennel_palace_Call_67A380

; pidona_home   $679630..$679633
.ORG $9630
pidona_home_679630:
    jml.l pidona_home_Call_534740

; kalmia   $67A21A..$67A21F
.ORG $A21A
kalmia_67A21A:
    bne -44 ; to $67A1F0
    lda.l $699800,x

; acacia   $67A37C..$67A385
.ORG $A37C
acacia_67A37C:
    jml.l acacia_Call_75F608
    lda.w $D51B
    bit.w #$F3BD

; marjoram_intrusion   $67A3AA..$67A3AC
.ORG $A3AA
marjoram_intrusion_67A3AA:
    ; The JML opcode at A3A9 is part of fennel_palace.
    .DL $67CB20

; oregano_escape   $67CB48..$67CB4B
.ORG $CB48
oregano_escape_67CB48:
    jml.l oregano_escape_Call_67E080

; lotus   $67E0FC..$67E0FE
.ORG $E0FC
lotus_67E0FC:
    jmp.w lotus_Call_67E190_local
