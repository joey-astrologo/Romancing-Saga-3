; Depth one has already branched away. A holds the zero-extended depth.
; At depth two, the original EF routine accepts only 856. Preserve its
; bank, return-address and limit tests and the native path for other IDs.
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
.ORG $2380
    cmp.w #2
    bne Other
    lda.w $d51b
    cmp.w #$04dd
    beq Bedroom
    cmp.w #$0856
    bne Other
    jml $ef87ca
Other:
    ; Match Sarah's earlier battle clock at the ordinary name return.
    nop
    jml $c6a31c
Bedroom:
    jml $5dcb00
