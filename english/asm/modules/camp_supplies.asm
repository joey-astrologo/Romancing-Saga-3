; Hazel has checked the native place bytes and the ordinal in A (0..4).
; These five 16-pixel blocks span the town and part of the suffix.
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
.ORG $1400
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Loop:
    lda.l $451440,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Loop
    pla
    sep #$20
    pla
    rep #$20
    jml $fa5cac
