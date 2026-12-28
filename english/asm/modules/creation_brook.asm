; Opening character selection. Three local hooks enter A16, exit A8.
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
.ORG $f380
First:
    phx
    phy
    ldx.w #0
    ldy.w #0
    lda.w #224
    bra Copy
.ORG $f390
Second:
    phx
    phy
    ldx.w #224
    ldy.w #448
    lda.w #544
    bra Copy
.ORG $f3a0
Switch:
    phx
    phy
    lda.w $3d83
    and.w #1
    asl a
    tax
    lda.l $fff3fc,x
    tax
Wait:
    dex
    bne Wait
    ldx.w #544
    ldy.w #0
    lda.w #864
Copy:
    sta.b $12
Expand:
    lda.l $fff400,x
    and.w #255
    sta.w $2b28,y
    iny
    iny
    inx
    cpx.b $12
    bcc Expand
    stz.b $12
    sty.b $06
    ply
    plx
    sep #$20
    rtl
