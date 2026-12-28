; Enter from 67:A38F. Fennel already checked 842's end. Select only the
; Monika call in the new 400 scene and reuse its original mask reader.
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
.ORG $a400
    cmp.l $67a504
    bne Old
    lda.w $d51b
    cmp.w #$0400
    bne Old
    lda.w $d51d
    cmp.l $67a592
    bne Old
    lda.w $d51f
    and.w #$00ff
    cmp.w #$0053
    bne Old
    ldx.w #130
    jmp $a3ad
Old:
    jml $54212a
