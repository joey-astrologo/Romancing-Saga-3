; Shared JSR from C5. A16 = actor ID, X/Y16, $75..77 = eight name bytes.
; The caller retains the source pointer, register sizes, X and Y.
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
.ORG $2a30
Name:
    php
    phx
    phy
    cmp.w #8
    bcs Original
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Compare:
    lda.b [$75],y
    cmp.l $fd1480,x
    bne Original
    inx
    inx
    iny
    iny
    cpy.w #8
    bcc Compare
    ; X is now one record beyond the matched stock name.
    lda.b $75
    pha
    lda.b $77
    pha
    txa
    clc
    adc.w #$2998
    sta.b $75
    sep #$20
    lda.b #$c5
    sta.b $77
    rep #$20
    jsr $2900
    pla
    sta.b $77
    pla
    sta.b $75
    bra Done
Original:
    lda.b $77
    and.w #$00ff
    cmp.w #$007e
    bne Native
    lda.b [$75]
    and.w #$00ff
    cmp.w #$00e6
    bcc Native
    jsr $2900
    bra Done
Native:
    jsr $de2d
Done:
    ply
    plx
    plp
    rts

.ORG $2aa0
Party:
    lda.l $7ef000,x
    and.w #$00ff
    jmp Name
