; Extend the Relay reader before its first pointer check. The source is
; already in A, with matching bank and 16-bit accumulator and indexes.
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
.ORG $F452
    cmp.w #$2860
    bcc Original
    cmp.w #$2a86
    bcc Names
    cmp.w #$62c2
    bcc Original
    cmp.w #$660d
    bcs Original
    ldx.w #$0668
    bra Scan
Original:
    cmp.w #$2e64
    jmp $f311
Names:
    ldx.w #$04d0
Scan:
    lda.b $75
    cmp.l $ebf500,x
    beq Match
    txa
    clc
    adc.w #8
    tax
    cpx.w #$0840
    bcc Scan
    jmp $f33d
Match:
    jmp $f343
