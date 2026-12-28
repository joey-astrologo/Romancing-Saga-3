; Depth two. The 491 announcement has already tried its two returns.
; Match one of four Pidona or Khalid return addresses at its own limit.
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
.ORG $3900
    lda.w $d524
    and.w #$00ff
    cmp.w #$0053
    bne Old
    lda.w $d51b
    cmp.w #$0490
    beq Tom
    cmp.w #$0492
    bne Old
    lda.w $d525
    cmp.l $6a3982
    bne Old
    ldx.w #$1318
    bra Search
Tom:
    lda.w $d525
    cmp.l $6a3980
    bne Old
    ldx.w #$12f0
Search:
    lda.w $d522
    ldy.w #4
Next:
    cmp.l $6a2710,x
    beq Match
    pha
    txa
    clc
    adc.w #10
    tax
    pla
    dey
    bne Next
    bra Old
Match:
    jsr $2612
    bcc Old
    jmp $2654
Old:
    jml $5dc01d
