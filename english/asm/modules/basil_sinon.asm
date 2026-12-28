; A16 contains script cursor - 1 on the upper branch at 5D:1008.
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
.ORG $3000
    cmp.w #$b360
    bcc Invalid
    cmp.l $5d3180
    bcs Invalid
    sec
    sbc.w #$b360
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.b $7a
    cmp.b #$53
    bne Pop
    lda.l $5d3210,x
    jml $41581f
Pop:
    plx
Invalid:
    sep #$20
    jml $fa5b10

; The preceding guard confirmed bank 53 at the first name depth.
.ORG $3040
    lda.w $d520
    cmp.l $5d3180
    bne Old
    lda.w $d51b
    cmp.w #$0b5e
    bne Old
    ldx.w #0
Next:
    lda.w $d51d
    cmp.l $5d3190,x
    beq Found
    txa
    clc
    adc.w #10
    tax
    cpx.w #90
    bcc Next
Old:
    jml $54212a
Found:
    lda.b $7b
    cmp.l $5d3194,x
    bne Old
    lda.w $d56d
    cmp.l $5d3196,x
    bne Old
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $5d3198,x
    bne Old
    lda.b $78
    cmp.b $7b
    beq Index
    bcs Old
Index:
    sec
    sbc.w #$d56e
    bcc Old
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $5d3192,x
    tax
    ldy.w #0
Copy:
    lda.l $5d0000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac

; The edited member name joins the same line. Return the period.
.ORG $30c0
    lda.w $d520
    cmp.l $5d3180
    bne Other
    lda.w $d51b
    cmp.w #$0b5e
    bne Other
    lda.w $d51d
    cmp.l $5d3182
    beq Period
    cmp.l $5d3184
    beq Period
    cmp.l $5d3186
    bne Other
Period:
    lda.w #$0010
    jml $c6a287
Other:
    jml $ef87c0

; Carry the right part of “well,” and its five blank pixels of space.
.ORG $3100
    cmp.l $5d3180
    bne Prior
    lda.w $d51b
    cmp.w #$0b5e
    bne Done
    lda.w $d51d
    cmp.l $5d3182
    beq First
    cmp.l $5d3184
    beq First
    cmp.l $5d3186
    beq Second
Done:
    rtl
Prior:
    jml $534740
Second:
    lda.w #$fffe
    ldy.w $f301
    cpy.w #$5050
    beq Set
    sec
    sbc.w #16
Set:
    clc
    adc.b $93
    sta.b $93
    rtl
First:
    lda.w #14
    clc
    adc.b $93
    sta.b $93
    lda.b $78
    cmp.w #$d56e
    bne Done
    ldx.w #62
Fill:
    lda.l $5d3800,x
    sta.w $d33f,x
    dex
    dex
    bpl Fill
    rtl
