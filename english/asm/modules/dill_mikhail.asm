; Existing guards covered depth one and return bank 53.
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
.ORG $4400
    lda.w $d51b
    cmp.w #$0844
    beq First
    cmp.w #$0845
    bne Old
    lda.w $d520
    cmp.l $674502
    bne Old
    ldx.w #20
    bra Find
First:
    lda.w $d520
    cmp.l $674500
    bne Old
    ldx.w #0
Find:
    lda.w $d51d
    cmp.l $674510,x
    beq Found
    txa
    clc
    adc.w #10
    tax
    cmp.w #40
    bcc Find
Old:
    jml $54212a
Found:
    lda.b $7b
    cmp.l $674514,x
    bne Old
    lda.w $d56d
    cmp.l $674516,x
    bne Old
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $674518,x
    bne Old
    lda.b $78
    cmp.b $7b
    beq Load
    bcs Old
Load:
    sec
    sbc.w #$d56e
    bcc Old
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $674512,x
    tax
    ldy.w #0
Copy:
    lda.l $670000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
.ORG $44c0
    lda.w $d51b
    cmp.w #$0844
    bne Prior
    lda.w $d520
    cmp.l $674500
    bne Prior
    lda.w $d51d
    cmp.l $674510
    bne Prior
    lda.w #$001c
    jml $c6a287
Prior:
    jml $ef87c0
