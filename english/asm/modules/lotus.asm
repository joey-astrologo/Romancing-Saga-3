; Only the event-number miss in Oregano comes here. Keep its validation
; failure path pointing at the original fallback, including for 414.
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
.ORG $e190
    cmp.w #$0414
    bne Old
    lda.w $d520
    cmp.l $67e188
    bne Old
    ldx.w #$0060
Find:
    lda.w $d51d
    cmp.l $67e100,x
    beq Found
    txa
    clc
    adc.w #10
    tax
    cmp.w #$0088
    bcc Find
Old:
    jmp $e0a8
Found:
    jmp $e0ac
