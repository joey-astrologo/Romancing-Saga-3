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
.DEFINE rowan_rescue_Call_ED5EBD $ED5EBD

; rowan_rescue   $59BFBA..$59BFBD
.ORG $BFBA
rowan_rescue_59BFBA:
    jml.l rowan_rescue_Call_ED5EBD

; juniper_columns   $59E15A..$59E178
.ORG $E15A
juniper_columns_59E15A:
    jml.l rowan_rescue_Call_ED5EBD
    ldx.w #$CB5F
    ldy.w #$8440
    lda.w #$003F
    mvn $E6,$7E
    ldx.w #$E4A4
    ldy.w #$8640
    lda.w #$003F
    mvn $EB,$7E
    ldx.w #$2AB6
