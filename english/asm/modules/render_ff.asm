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
.DEFINE anise_peck_Call_FEAAEE $FEAAEE

; anise_peck   $FFEE28..$FFEE37
.ORG $EE28
anise_peck_FFEE28:
    phx
    pha
    lda.b $1D
    and.b #$FB
    sta.b $1D
    ldx.b $7E
    stx.b $72
    jml.l anise_peck_Call_FEAAEE
