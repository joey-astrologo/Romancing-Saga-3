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
.ORG $0700
; C5:4629 has DB=WRAM and 16-bit A, X and Y.
; Copy the selected heading from the existing category atlas. Keep the
; original four-cell upload at $39D0 and fill any unused cells with zero.
    phx
    phy
    lda.b $d8
    and.w #$ff
    asl a
    asl a
    tax
    lda.l $eb0752,x
    sta.b $06
    lda.l $eb0750,x
    tax
    ldy.w #0
Copy:
    lda.l $d7f600,x
    sta.w $2b28,y
    inx
    inx
    iny
    iny
    cpy.b $06
    bcc Copy
    lda.w #0
Blank:
    cpy.w #$0100
    bcs Done
    sta.w $2b28,y
    iny
    iny
    bra Blank
Done:
    sty.b $06
    stz.b $12
    ply
    plx
    sep #$20
    rtl
