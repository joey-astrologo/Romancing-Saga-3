; Share the shop's compact two-digit preview and Inventory's stack renderer.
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
.ORG $0120
Scope:
    lda.b $00
    and.w #255
    cmp.w #8
    beq Accept
    cmp.w #7
    beq Bag
    cmp.w #0
    bne Skip
Bag:
    lda.b $18
    cmp.w #$5800
    bne Skip
Accept:
    jml $5ae061
Skip:
    jml $5ae0ab

.ORG $0150
Destination:
    lda.b $8d
    and.w #$2000
    ora.w #$1880
    sta.w $3728
    rtl

.ORG $0160
StackBank:
    ldx.b $8d
    cpx.w #$2000
    bcc Store
    ora.w #$2000
Store:
    sta.w $3728
    rts

.ORG $0170
Stack:
    lda.b $00
    beq Allowed
    cmp.b #7
    bne Fallback
Allowed:
    lda.b $0b
    jml $5e0015
Fallback:
    jml $5e0029
