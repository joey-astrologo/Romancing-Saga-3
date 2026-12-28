; First-depth name fallback on Saffron's bank 53 path. Each substitution
; has five single-byte Japanese glyphs. Validate the full source spelling.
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
.ORG $5400
    lda.w $d520
    cmp.l $5d54d0
    bne Old
    lda.w $d51b
    cmp.w #$04e0
    bne Old
    lda.b $7b
    cmp.w #$d572
    bne Old
    ldx.w #0
    lda.w $d51d
    cmp.l $5d54d2
    beq Inspect
    ldx.w #10
    cmp.l $5d54dc
    bne Old
Inspect:
    lda.w $d56d
    cmp.l $5d54d6,x
    bne Old
    lda.w $d56f
    cmp.l $5d54d8,x
    bne Old
    lda.w $d570
    cmp.l $5d54da,x
    bne Old
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #5
    bcs Old
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $5d54d4,x
    tax
    ldy.w #0
Copy:
    lda.l $5d0000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
Old:
    jml $54212a
