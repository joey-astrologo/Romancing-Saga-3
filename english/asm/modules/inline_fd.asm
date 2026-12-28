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
.DEFINE digits_juniper_Call_FD7630_local $7630
.DEFINE digits_juniper_Call_C1D108 $C1D108
.DEFINE digits_juniper_Call_E3F83E $E3F83E
.DEFINE digits_juniper_Call_E3FCE1 $E3FCE1

; digits_juniper   $FD7670..$FD7673
.ORG $7670
digits_juniper_FD7670:
    jsl.l digits_juniper_Call_C1D108

; digits_juniper   $FD76AD..$FD76B8
.ORG $76AD
digits_juniper_FD76AD:
    ply
    plx
    jsl.l digits_juniper_Call_E3FCE1
    rtl
    nop
    nop
    nop
    nop
    nop

; digits_juniper   $FD9D99..$FD9DA7
.ORG $9D99
digits_juniper_FD9D99:
    jsl.l digits_juniper_Call_E3F83E
    ldx.w #$0540
    lda.w #$0700
    sta.b $14
    lda.w #$00E0

; digits_juniper   $FD9DAF..$FD9DB1
.ORG $9DAF
digits_juniper_FD9DAF:
    jsr.w digits_juniper_Call_FD7630_local
