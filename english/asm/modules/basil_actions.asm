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
; Guards after the established actor paths in Linden. DB, Y, X, A and
; status have already been saved. The original bank and origin guards
; are shared. Every unrecognized combination returns to ED:5EBD.
.ORG $d800
    cpy.w #3
    bne Original
    cmp.w #$1579
    beq First
    cmp.w #$154c
    bne Original
    jmp $d8a0
First:
    jmp $d820
Original:
    jml $ed5ebd
.ORG $d920
    cpy.w #4
    bne KneeFail
    cmp.w #$155b
    bne KneeFail
    jmp $d940
KneeFail:
    jml $ed5ebd
.ORG $d9a0
    cpy.w #5
    bne FeintFail
    cmp.w #$15b5
    bne FeintFail
    jmp $d9c0
FeintFail:
    jml $ed5ebd
