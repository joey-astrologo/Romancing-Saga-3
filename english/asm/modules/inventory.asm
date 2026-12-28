; C5:D768 is the item-only call to DE2D. The game has already handled FF
; and set the source to FD:0280 + 8 * item, the cell count to 8 and M to 1.
; Leave every other user of the fixed-width text reader on its stock path.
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
.ORG $fa00
    php
    phx
    phy
    rep #$20
    lda.b $75
    sec
    sbc.w #$0280
    lsr a
    lsr a
    lsr a
    tax
    lda.l $c5fb00,x
    and.w #$00ff
    bne Mapped
    ply
    plx
    plp
    jmp $de2d

Mapped:
    ; One-based label ID selects a row of sixteen strip pointers.
    dec a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w #8
    sta.b $12
    sta.b $14
    lda.b $0a
    sta.b $06
Cell:
    lda.l $eee000,x
    sta.b $38
    lda.l $eee002,x
    sta.b $3a
    phx
    ldx.b $06
    ; Use the original tile copier and staging order for each 16 x 16 cell.
    lda.b $38
    ldy.w #0
    jsr Draw
    rep #$20
    lda.b $3a
    ldy.w #0
    jsr Draw
    rep #$20
    lda.b $38
    ldy.w #8
    jsr Draw
    rep #$20
    lda.b $3a
    ldy.w #8
    jsr Draw
    rep #$20
    plx
    inx
    inx
    inx
    inx
    lda.b $06
    clc
    adc.w #$40
    sta.b $06
    dec.b $12
    bne Cell
    ply
    plx
    plp
    rts

Draw:
    ; Word offsets from C4:0000 (bit 15 selects C5) or the replacement
    ; dictionary bank selected by the linker when an edit grows the atlas.
    asl a
    sta.b $78
    sep #$20
    .IFDEF ItemBank
    lda.b #ItemBank
    .ELSE
    lda.b #$c4
    .ENDIF
    adc.b #0
    sta.b $7a
    jmp $df0e
