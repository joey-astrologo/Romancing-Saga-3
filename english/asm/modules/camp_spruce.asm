; Second-depth expansion only. The caller checked the WRAM bank and depth.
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
.ORG $CE80
    lda.w $d524
    .ifdef Expanded
    cmp.b #$43
    beq Camp
    cmp.b #$ef
    beq Upper
    .else
    cmp.b #$ef
    beq Camp
    .endif
    cmp.b #$fc
    jml $fa5b41
    .ifdef Expanded
Upper:
    rep #$20
    lda.w $d51b
    cmp.w #$0854
    beq Julian
    bra Native
    .endif
Camp:
    rep #$20
    lda.w $d51b
    .ifndef Expanded
    cmp.w #$0854
    beq Julian
    .endif
    cmp.w #$0853
    bne Native
    lda.w $d522
    cmp.w #$74d1
    bne Native
    lda.w $d525
    cmp.w #$7665
    beq CheckName
    bra Native
Julian:
    lda.w $d522
    cmp.w #Resume
    bne Native
    lda.w $d525
    cmp.w #Limit
    bne Native
CheckName:
    ; Only replace the complete three-byte default name. A custom name
    ; including a matching prefix continues through the stock renderer.
    lda.b $7b
    cmp.w #$d570
    bne Native
    lda.w $d56d
    cmp.w #$97a4
    bne Native
    lda.w $d56e
    cmp.w #$8797
    bne Native
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #3
    bcs Native
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
    lda.w $d51b
    cmp.w #$0854
    beq Left
Copy:
    .ifdef Expanded
    lda.l $450100,x
    .else
    lda.l $edcf40,x
    .endif
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
Native:
    sep #$20
    jml $fa5b90
; Start Monika on the same pixel as her two neighboring rows.
; The existing 852 greeting includes a comma. Replace its six rows of
; foreground and outline in the last tile after copying the third block.

Left:
    lda.l $e1a940,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Left
    cpx.w #192
    bne Draw
    lda.w #$80c0
    sta.w $d371
    sta.w $d373
    sta.w $d375
    lda.w #$0080
    sta.w $d377
    stz.w $d379
    stz.w $d37b
Draw:
    jml $fa5cac
