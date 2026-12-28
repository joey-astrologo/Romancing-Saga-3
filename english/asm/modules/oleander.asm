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
.ORG $c27b
; Same cost as JML + REP + full event comparison on ordinary exits.
; Initial size follows the path through the cloned item underlay.
Eight:
    lda.l $7ed51b
    cmp.b #$4a
    beq PalaceByte
    cmp.b #$3c
    beq SquareByte
    bit.b #$ff
    rep #$20
Ordinary:
    lda.b $80
    cmp.w #7
    jml $ea0ee9
Sixteen:
    nop
    lda.l $7ed51b
    cmp.w #$0b4a
    beq Palace
    cmp.w #$0b3c
    beq Square
    lda.b $80
    cmp.w #7
    jml $ea0ee9
PalaceByte:
    rep #$20
    lda.l $7ed51b
    cmp.w #$0b4a
    bne Ordinary
    nop
    nop
    nop
    jmp $861c
Palace:
    nop
    nop
    nop
    nop
    .db $80,$00,$80,$00,$80,$00
    jmp $861c
SquareByte:
    rep #$20
    lda.l $7ed51b
    cmp.w #$0b3c
    bne Ordinary
Square:
    jmp $8210
