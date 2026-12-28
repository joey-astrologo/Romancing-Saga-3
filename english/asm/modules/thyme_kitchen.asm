; 84B occupies the gap below the 4D9 castle scene in bank 53.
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
.ORG $6000
    cmp.w #$8400
    bcc Reject
    cmp.l $5d6100
    bcs Reject
    sec
    sbc.w #$8400
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.b $7a
    cmp.b #$53
    bne Pop
    lda.l $5d6200,x
    jml $41581f
Pop:
    plx
Reject:
    sep #$20
    jml $fa5b10

; Existing guard has checked the depth and the bank of the return address.
.ORG $6040
    lda.w $d520
    cmp.l $5d6100
    bne Old
    lda.w $d51b
    cmp.w #$084b
    bne Old
    lda.b $7b
    cmp.w #$d571
    bne Old
    ldx.w #0
    lda.w $d51d
    cmp.l $5d6102
    beq Test
    ldx.w #6
    cmp.l $5d6108
    bne Old
Test:
    lda.w $d56d
    cmp.l $5d6104,x
    bne Old
    lda.w $d56f
    cmp.l $5d6106,x
    bne Old
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #4
    bcs Old
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    cpx.w #0
    beq First
    ora.w #$0100
First:
    tax
    ldy.w #0
Copy:
    lda.l $5d6300,x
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

; After typed Thomas the comma is part of the proportional name.
.ORG $60c0
    lda.w $d520
    cmp.l $5d6100
    bne Other
    lda.w $d51b
    cmp.w #$084b
    bne Other
    lda.w $d51d
    cmp.l $5d6102
    bne Other
    lda.w #$001c
    jml $c6a287
Other:
    jml $ef87c0
