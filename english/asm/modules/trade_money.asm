; Trade only. Enter after the native rounding routines at C4:3C9A.
; DB = 7E. X points at packed decimal pairs, least significant first.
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
Amount:
    sta.b $8c
    and.w #255
    stz.b $20
    jsr Format
    jml $c43d09
.ORG $7010
; Both sides have 128 contiguous pixels. Keep the original currency tile.
Bid:
    plx
    txa
    clc
    adc.w #4
    tax
    lda.b $bf
    clc
    adc.w #144
    sta.b $20
    lda.w #7
    jsr Format
    jml $c473e8

; Leave the input ($00..$07 for the conversion buffer) unchanged.
; Stack holds 16-bit glyph offsets, with a sentinel under the units.
Format:
    tay
    asl a
    sta.b $1e
    pea $ffff
    stz.b $22
    lda.w #3
    sta.b $18
.MACRO PushDigit
    sta.b $1a
    lda.b $18
    bne Count\@
    pea 10
    lda.b $22
    clc
    adc.w #4
    sta.b $22
    lda.w #3
Count\@:
    dec a
    sta.b $18
    lda.b $22
    clc
    adc.w #8
    sta.b $22
    lda.b $1a
    pha
.ENDM
Pair:
    lda.w $0000,x
    and.w #255
    sta.b $1c
    and.w #15
    PushDigit
    lda.b $1c
    lsr a
    lsr a
    lsr a
    lsr a
    PushDigit
    inx
    dey
    bne Pair
Trim:
    pla
    cmp.w #10
    beq Separator
    cmp.w #0
    bne Length
    lda.b $22
    cmp.w #8
    beq Zero
    dec.b $1e
    sec
    sbc.w #8
    sta.b $22
    bra Trim
Separator:
    lda.b $22
    sec
    sbc.w #4
    sta.b $22
    bra Trim
Zero:
    lda.w #0
Length:
    pha
    lda.b $20
    beq Inline
    sec
    sbc.b $22
    sta.b $bf
    ; Coin movement runs on the auction clock. Reproduce the cost of
    ; a native bid draw per visible digit, excluding punctuation.
    lda.w #350
    ldy.w #500
    ldx.b $c9
    beq Pace
    lda.w #750
    ldy.w #1360
Pace:
    sty.b $1a
    ldx.b $1e
More:
    dex
    beq Hold
    clc
    adc.b $1a
    bra More
Hold:
    tax
Wait:
    dex
    bne Wait
Inline:
    lda.b $c3
    and.w #255
    bne Draw
    lda.b $22
    clc
    adc.b $bf
    sta.b $bf
Discard:
    pla
    bpl Discard
    bra Done
Draw:
    lda.b $c1
    and.w #$07f0
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $0e
    jsr Tile
    inc a
    inc a
    sta.b $d0
Next:
    pla
    bmi Finish
    jsr Digit
    bra Next
Finish:
    dec.b $bf
    jsr Tile
    inc.b $bf
    clc
    adc.w #$8e
    sta.b $d2
    sep #$20
    stz.b $09
    rep #$20
Done:
    stz.b $20
    stz.b $22
    lda.w #0
    rts

Tile:
    lda.b $bf
    and.w #$ff80
    asl a
    clc
    adc.b $0e
    sta.b $12
    lda.b $bf
    and.w #$78
    ora.b $12
    rts

Digit:
    ldx.w #8
    cmp.w #10
    bne Regular
    ldx.w #4
Regular:
    stx.b $16
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $14
    lda.b $bf
    and.w #3
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.b $14
    tax
    jsr Tile
    tay
    lda.b $bf
    bit.w #4
    bne High
    and.w #$78
    cmp.w #$78
    bne Low
    jsr LowBoundary
    bra Advance
Low:
    jsr LowRows
    bra Advance
High:
    and.w #$78
    cmp.w #$78
    beq Edge
    jsr HighRows
    bra Advance
Edge:
    jsr EdgeRows
Advance:
    lda.b $bf
    clc
    adc.b $16
    sta.b $bf
    rts

; Shifted Bold masks. Each tile column has eight consecutive scanlines.
.MACRO Rows
    .REPT 2 INDEX half
    .REPT 4 INDEX row
    lda.l \1+half*16+row*2,x
    ora.w $2000+half*128+row*2,y
    sta.w $2000+half*128+row*2,y
    lda.l \1+half*16+row*2+8,x
    ora.w \2+half*128+row*2,y
    sta.w \2+half*128+row*2,y
    .ENDR
    .ENDR
    rts
.ENDM
LowRows:
    Rows $6c7720 $2008
HighRows:
    Rows $6c80c0 $2008
EdgeRows:
    Rows $6c80c0 $2088
LowBoundary:
    Rows $6c7720 $2088
