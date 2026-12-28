; C2:CC41 and C2:CC78 share the pointer in $AA. The source tables
; remain in FD. Index an aligned ten-byte directory in bank 4E.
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
.ORG $8b00
Measure:
    jsl $feb585
    phx
    pha
    jsr Lookup
    bcc Keep
    pla
    lda.l $4e0000,x
    plx
    rtl
Keep:
    pla
    plx
    rtl

.ORG $8b30
Lookup:
    lda.b $ac
    cmp.b #$fd
    bne Miss
    lda.b $4b
    cmp.b #10
    bne Miss
    rep #$20
    lda.b $aa
    cmp.w #$27c0
    bcc Reject
    cmp.w #$31c0
    bcc Skill
    cmp.w #$3bc0
    bcc Enemy
    cmp.w #$3e40
    bcs Reject
    adc.w #$9640
    bra Find
Skill:
    adc.w #$a040
    bra Find
Enemy:
    adc.w #$4f40
Find:
    tax
    lda.l $4e0007,x
    cmp.w #$5352
    bne Reject
    sep #$20
    lda.l $4e0009,x
    cmp.b #$33
    bne Miss
    sec
    rts
Reject:
    sep #$20
Miss:
    clc
    rts

.ORG $8ba0
Draw:
    php
    rep #$20
    pha
    phx
    phy
    phb
    sep #$20
    jsr Lookup
    bcc Old
    lda.l $4e0000,x
    cmp.b $80
    bne Old
    ldy.b $7e
    cpy.w #$0105
    bne Old
    lda.b $1d
    and.b #9
    bne Old
    lda.l $4e0006,x
    cmp.b #$77
    beq First
    cmp.b #$78
    beq Second
Old:
    plb
    ply
    plx
    rep #$20
    pla
    plp
    jml $fa5e20
First:
    jsr Setup
    .db $54,$7e,$77
    pla
    plx
    ldy.w #$8640
    .db $54,$7e,$77
    bra Done
Second:
    jsr Setup
    .db $54,$7e,$78
    pla
    plx
    ldy.w #$8640
    .db $54,$7e,$78
Done:
    plb
    ply
    plx
    pla
    plp
    clc
    rtl
Setup:
    rep #$20
    ply
    lda.l $4e0004,x
    pha
    lda.l $4e0001,x
    and.w #255
    pha
    pha
    lda.l $4e0002,x
    tax
    pla
    phy
    ldy.w #$8440
    rts
