; Bank 53 first-depth fallback. Only the indirect name in 8CF can match.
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
.ORG $8000
    lda.w $d51d
    cmp.w #AliasReturn
    bne Old
    lda.w $d520
    cmp.w #AliasLimit
    bne Old
    ldx.w #0
Next:
    lda.b $7b
    cmp.l $5d8180,x
    beq Found
Advance:
    txa
    clc
    adc.w #12
    tax
    cpx.w #96
    bcc Next
Old:
    jml $54212a
Found:
    lda.w $d56d
    cmp.l $5d8184,x
    bne Advance
    ; Compare the last pair even for the three-byte names.
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $5d818a,x
    bne Advance
    lda.b $7b
    cmp.w #$d571
    bcc Bounds
    lda.w $d56f
    cmp.l $5d8186,x
    bne Advance
Bounds:
    lda.b $78
    cmp.b $7b
    beq Position
    bcs Old
Position:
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
    adc.l $5d8182,x
    tax
    jmp Copy

; Bank 53 second-depth fallback, after all earlier guards miss. The two
; original 16-bit glyphs in NPC slot FF use two live output cells.
.ORG $8090
    lda.b $77
    cmp.b #2
    bne Reject
    rep #$20
    lda.w $d56d
    cmp.w #$8223
    bne Miss
    lda.w $d56f
    cmp.w #$b720
    bne Miss
    lda.b $7b
    cmp.w #$d571
    bne Miss
    ldx.w #0
Find:
    lda.w $d522
    cmp.l $5d81e0,x
    beq Friend
    txa
    clc
    adc.w #6
    tax
    cpx.w #FriendBytes
    bcc Find
Miss:
    sep #$20
Reject:
    jml $fa5b90
Friend:
    lda.w $d525
    cmp.l $5d81e2,x
    bne Miss
    lda.b $78
    cmp.w #$d56f
    beq First
    cmp.w #$d571
    bne Miss
    lda.w #64
    bra Get
First:
    lda.w #0
Get:
    clc
    adc.l $5d81e4,x
    tax
Copy:
    ldy.w #0
Loop:
    lda.l $5d0000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Loop
    jml $fa5cac
