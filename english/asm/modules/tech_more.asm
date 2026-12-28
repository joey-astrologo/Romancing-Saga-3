; Chain into the previous reader when the source lies outside this set.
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
.ORG $F48D
    cmp.w #$2946
    beq Names
    cmp.w #$2a9a
    bcc Original
    cmp.w #$2bf8
    bcc Names
    cmp.w #$660d
    bcc Original
    cmp.w #$6843
    bcs Original
    ldx.w #$0960
    bra Scan
Original:
    cmp.w #$2860
    jmp $f455
Names:
    ldx.w #$0840
Scan:
    lda.b $75
    cmp.l $ebf500,x
    beq Match
    txa
    clc
    adc.w #8
    tax
    cpx.w #$0a98
    bcc Scan
    jmp $f33d
Match:
    jmp $f343
