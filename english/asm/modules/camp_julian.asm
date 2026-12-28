; Nested bank 42 names, after the existing 43 and EF checks.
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
.ORG $1100
    ; Only bank 42 reaches the nested reader's former native fallback.
    lda.w $d51b
    cmp.w #$0854
    bne Native
Question:
    lda.w $d525
    cmp.w #Limit
    bne Native
    lda.w $d522
    cmp.w #Resume
    bne Native
    lda.b $7b
    cmp.w #$d570
    bne Native
    lda.w $d56d
    cmp.w #$97a4
    bne Native
    lda.w $d56e
    cmp.w #$8797
    bne Native
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #3
    bcs Native
    cmp.w #2
    bne Copy
    ; Skip the edited-name branch at the end of the default lookup.
    inc.w $d522
    inc.w $d522
Copy:
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Loop:
    lda.l $451200,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Loop
    jml $fa5cac
Native:
    sep #$20
    jml $fa5b90
