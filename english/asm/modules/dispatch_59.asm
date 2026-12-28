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
.DEFINE Jump_Call_FFF000 $FFF000

; Jump   $59E540..$59E56C
.ORG $E540
Jump_59E540:
    php
    rep #$20
    pha
    lda.b $AA
    cmp.w #$287E
    bne 45 ; to $59E578
    lda.b $7E
    cmp.w #$0D0E
    bne 38 ; to $59E578
    lda.b $80
    cmp.w #$0007
    bne 31 ; to $59E578
    sep #$20
    lda.b $AC
    cmp.b #$FD
    bne 23 ; to $59E578
    rep #$20
    inc.b $AA
    inc.b $AA
    pla
    plp
    jsl.l Jump_Call_FFF000
