; Private trial. C5:DD91 and C5:DDA3, DB=7E, M8/X16.
; Leave the original source parser, skill pager and DMA queue intact.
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
.ORG $0000
Width:
    phx
    jsr Find
    bcc Native
    lda.l $5a0400,x
    bra Store
Native:
    lda.b $4a
Store:
    plx
    sta.b $0c
    rtl

.ORG $0020
Paint:
    phx
    jsr Find
    bcc Done
    phy
    phb
    lda.l $5a0400,x
    sta.b $4a
    rep #$20
    lda.b $0a
    clc
    adc.w #$2b28
    tay
    lda.l $5a0402,x
    tax
    lda.b $4a
    and.w #$ff
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    dec a
    .db $54,$7e,$5a
    plb
    ply
Done:
    plx
    rep #$20
    lda.b $4a
    rtl

; The two FD ranges map to indices 000..27F and 280..2FF.
Find:
    lda.b $77
    cmp.b #$fd
    bne Miss
    rep #$20
    lda.b $75
    cmp.w #$7000
    bcs Upper
    sec
    sbc.w #$6236
    cmp.w #$0080
    bcs Out
    ora.w #$0280
    bra Lookup
Upper:
    sec
    sbc.w #$7000
    cmp.w #$0280
    bcs Out
Lookup:
    tax
    lda.l $5a0100,x
    and.w #$ff
    tax
    sep #$20
    beq Miss
    sec
    rts
Out:
    sep #$20
Miss:
    clc
    rts
