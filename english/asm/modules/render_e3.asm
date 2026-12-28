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
.DEFINE digits_juniper_Call_E3F8F8_local $F8F8
.DEFINE digits_juniper_Call_E3F904_local $F904
.DEFINE digits_juniper_Call_C1D148 $C1D148
.DEFINE digits_juniper_Call_CCE9DE $CCE9DE

; digits_juniper   $E3FCE1..$E3FCFA
.ORG $FCE1
digits_juniper_E3FCE1:
    jsr.w digits_juniper_Call_E3F8F8_local
    rep #$20
    jsl.l digits_juniper_Call_CCE9DE
    lda.l $7EF01A,x
    jsr.w digits_juniper_Call_E3F904_local
    rep #$20
    jml.l digits_juniper_Call_C1D148
    nop
    nop
    nop
    nop
