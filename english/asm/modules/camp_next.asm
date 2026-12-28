; Branch here only for E1, ED or EF outside the original 8 KiB pools.
; The dispatcher stacked X then its bitmap page (0, 400 or 800).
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
.ORG $5900
    pla
    beq First
    cmp.w #$0400
    beq Second
    lda.b $78
    sec
    sbc.w #$8801
    cmp.w #$0600
    bcs Miss
    clc
    adc.w #$0a00
    bra Test
First:
    lda.b $78
    sec
    sbc.w #$aa01
    cmp.w #$0600
    bcs Miss
    bra Test
Second:
    lda.b $78
    sec
    sbc.w #$5c01
    cmp.w #$0400
    bcs Miss
    clc
    adc.w #$0600
Test:
    lsr a
    lsr a
    lsr a
    tax
    lda.b $8d
    cmp.w #16
    bcs Miss
    sep #$20
    lda.l $e15a00,x
    ; Enter the common bit test just after the original bitmap load.
    jml $edfe4c
Miss:
    sep #$20
    plx
    jml $fa5b10
