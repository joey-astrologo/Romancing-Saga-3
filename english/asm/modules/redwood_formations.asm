; Expanded formation table. Native widths are in fourteen-pixel cells.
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
.ORG $7000
    pha
    phx
    lda.b $ac
    cmp.b #$fd
    bne Fallback
    lda.b $4b
    cmp.b #10
    bne Fallback
    ldx.b $aa
    cpx.w #$0137
    bcs Fallback
    lda.l $5a7408,x
    beq Fallback
    ldx.b $7e
    cpx.w #$010f
    beq FullCheck
    lda.b $80
    cmp.b #2
    bcc Fallback
    cmp.b #10
    bcs Fallback
    cpx.w #$0105
    beq Translate
    lda.b $7e
    cmp.b #4
    bne Fallback
    lda.b $7f
    cmp.b #4
    bcc Fallback
    cmp.b #25
    bcs Fallback
    bra Translate
FullCheck:
    ldx.b $aa
    lda.l $7e09d8
    cmp.l $5a7408,x
    bne Fallback
    lda.b $80
    cmp.b #7
    bcc Fallback
    cmp.b #15
    bcc Translate
Fallback:
    plx
    pla
    jml $5da280
Translate:
    plx
    pla
    ldx.b $aa
    phx
    lda.l $5a7409,x
    clc
    adc.b $aa
    sta.b $aa
    inc.b $7e
    inc.b $7e
    jsl $feaada
    plx
    php
    stx.b $aa
    inc.b $64
    dec.b $7e
    dec.b $7e
    rep #$30
    pha
    phx
    phy
    phb
    lda.b $7e
    cmp.w #$010f
    beq Heading
    lda.b $7f
    and.w #255
    xba
    asl a
    clc
    adc.w #$8240
    tay
    phy
    lda.l $5a7404,x
    pha
    lda.l $5a7400,x
    tax
    bra Copy
Heading:
    ldy.w #$8440
    phy
    lda.l $5a7406,x
    pha
    lda.l $5a7402,x
    tax
Copy:
    pla
    pha
    .db $54,$7e,$5a
    pla
    ply
    pha
    tya
    clc
    adc.w #512
    tay
    pla
    .db $54,$7e,$5a
    ldx.b $aa
    lda.b $7e
    cmp.w #$010f
    beq LongWait
    cmp.w #$0105
    beq SmallWait
    lda.l $5a7600,x
    bra Wait
SmallWait:
    lda.l $5a7604,x
    beq Unchanged
    ldy.w #208
    jsr Extend
Unchanged:
    lda.l $5a7608,x
    bra Wait
LongWait:
    lda.l $5a7606,x
    beq NativeSize
    ldy.w #352
    jsr Extend
NativeSize:
    lda.l $5a7602,x
Wait:
    dec a
    bne Wait
    plb
    ply
    plx
    pla
    plp
    rtl

; Expand the frame on the staging surface only. The native routine still
; draws its normal width. In the fourth strip the list owns the lower half.
Extend:
    tax
    phy
Edge:
    lda.w #$ffff
    sta.w $8248,x
    sta.w $824e,x
    sta.w $8840,x
    sta.w $8846,x
    lda.w #$00ff
    sta.w $824a,x
    sta.w $824c,x
    sta.w $8842,x
    sta.w $8844,x
    txa
    clc
    adc.w #16
    tax
    cmp.b $01,s
    bcc Edge
    ply
    lda.w #$c0c0
    sta.w $8248,x
    sta.w $8846,x
    lda.w #$30f0
    sta.w $824a,x
    sta.w $8844,x
    lda.w #$08f8
    sta.w $824c,x
    sta.w $8842,x
    lda.w #$04fc
    sta.w $824e,x
    sta.w $8840,x
    lda.w #$84fc
    ldy.w #8
Right:
    sta.w $8440,x
    sta.w $8640,x
    inx
    inx
    dey
    bne Right
    ldx.b $aa
    rts
