; Fallthrough from the first-depth 53 name guards after kitchen.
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
.ORG $7a60
    lda.w $d520
    cmp.l $5d7b10
    bne Old
    jsr Expected
    bcc Old
    lda.b $7b
    cmp.w #$d570
    bne Old
    lda.w $d56d
    cmp.w #$97a4
    bne Old
    lda.w $d56f
    and.w #$ff
    cmp.w #$87
    bne Old
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #3
    bcs Old
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Copy:
    lda.l $5d7b20,x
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
Expected:
    lda.w $d51b
    cmp.w #$04db
    bne No
    lda.w $d51d
    cmp.l $5d7b12
    beq Yes
No:
    clc
    rts
Yes:
    sec
    rts

; Only the shared last row in the 4DB companion reply uses the period.
.ORG $7ae0
    lda.w $d520
    cmp.l $5d7b10
    bne Other
    jsr Expected
    bcc Other
    lda.w #$0010
    jml $c6a287
Other:
    jml $ef87c0
