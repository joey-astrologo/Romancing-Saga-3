; Only the four panels in FF:38E5 call this routine. Each double-byte
; source code selects one precomposed Bold block in bank 59.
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
.ORG $39e9
    phy
    rep #$20
    lda.b $8d
    and.w #$03ff
    asl a
    tax
    lda.l $597588,x
    tax
    lda.w #8
    sta.b $90
Row:
    lda.l $590000,x
    sta.w $2000,y
    lda.l $590010,x
    sta.w $2010,y
    lda.l $590020,x
    sta.w $2100,y
    lda.l $590030,x
    sta.w $2110,y
    inx
    inx
    iny
    iny
    dec.b $90
    bne Row
    ; Resume at the original VRAM position advance and transfer check.
    jmp $3aa6
