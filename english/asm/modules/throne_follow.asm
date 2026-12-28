; Enter only after the B59 depth, bank, limit and return checks.
; The existing one-letter Sarah continuation is handled first.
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
.ORG $6a00
    cpx.w #48
    bne Sir
    jml $5561a4
Sir:
    cpx.w #72
    bcc Done
    lda.b $93
    clc
    adc.w #3
    sta.b $93
Done:
    rtl
