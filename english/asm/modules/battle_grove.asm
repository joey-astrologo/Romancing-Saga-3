; Battle actor names at C2:37CB. Preserve the existing width and frame.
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
.ORG $90c0
    php
    rep #$30
    pha
    phx
    phy
    lda.b $7e
    cmp.w #$0105
    bne Native
    sep #$20
    lda.b $4b
    cmp.b #8
    bne Native
    lda.b $ac
    cmp.b #$fd
    beq Member
    cmp.b #$7e
    bne Native
    rep #$20
    lda.b $aa
    cmp.w #$f300
    bne Native
    lda.l $7ef000
    and.w #$00ff
    cmp.w #8
    bcs Native
    asl a
    asl a
    asl a
    tax
    ; The protagonist must still have exactly their own default.
    lda.l $7ef300
    cmp.l $fd1480,x
    bne Native
    lda.l $7ef302
    cmp.l $fd1482,x
    bne Native
    lda.l $7ef304
    cmp.l $fd1484,x
    bne Native
    lda.l $7ef306
    cmp.l $fd1486,x
    bne Native
    bra Match
Member:
    rep #$20
    lda.b $aa
    sec
    sbc.w #$1480
    cmp.w #64
    bcs Native
    bit.w #7
    bne Native
    tax
Match:
    sep #$20
    lda.l $d891c0,x
    cmp.b $80
    beq Draw
Native:
    rep #$20
    ply
    plx
    pla
    plp
    jml $fff900
Draw:
    ; Only for a fully verified default record. Katarina's four stock
    ; glyphs otherwise cross VBlank on her solo turn. Stage the last
    ; three, then cover all four cells with the complete English name.
    phx
    cpx.w #56
    bne Full
    inc.b $aa
    jsl $fff900
    dec.b $aa
    bra Copy
Full:
    jsl $fff900
Copy:
    plx
    ; Block moves keep the second header after Punch ahead of VBlank.
    ; MVP decrements both indices, so copy the bottom half first.
    phb
    rep #$20
    lda.l $d891c2,x
    inc a
    pha
    clc
    adc.w #$8630
    tay
    lda.l $d891c4,x
    inc a
    pha
    lda.l $d891c0,x
    cmp.w #$d900
    plx
    pla
    bcs BankD9
    pha
    .db $44,$7e,$d8 ; MVP D8 to 7E
    pla
    pha
    clc
    adc.w #$8430
    tay
    pla
    .db $44,$7e,$d8
    bra Done
BankD9:
    pha
    .db $44,$7e,$d9 ; MVP D9 to 7E
    pla
    pha
    clc
    adc.w #$8430
    tay
    pla
    .db $44,$7e,$d9
Done:
    plb
    ply
    plx
    pla
    plp
    rtl
