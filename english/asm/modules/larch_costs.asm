; Skills / Spells. Schedule the ten unit cells plus the only tens cell.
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
.ORG $FC00
Enter:
    sep #$20
    pha
    lda.w $3d7f
    cmp.b #3
    beq List
    cmp.b #4
    bne Skip
List:
    lda.w $3728
    cmp.b #$ff
    bne Skip
    ldx.w #$02c0
    stx.w $372a
    ldx.w #$3b10
    stx.w $3728
Skip:
    pla
    ldx.w #$25d0
    rtl

.ORG $FC30
Cost:
    stz.b $0f
    phk
    pea.w Ready-1
    pea.w $2e7e
    jml $c5cba8
Ready:
    php
    rep #$20
    pha
    phx
    lda.w $3d7f
    and.w #255
    cmp.w #3
    beq Test
    cmp.w #4
    bne Done
Test:
    lda.b $42
    and.w #255
    tax
    lda.l $5dfe00,x
    and.w #255
    beq Done
    lda.w $3fd6,y
    cmp.w #$2000
    beq Unit
    lda.w #$2362
    sta.w $3fd6,y
    inc a
    inc a
    sta.w $3fd8,y
Unit:
    lda.w $3fda,y
    cmp.w #$2012
    bcs High
    clc
    adc.w #$0364
    bra Store
High:
    ; $2012 -> $23e8
    clc
    adc.w #$03d6
Store:
    sta.w $3fda,y
    inc a
    inc a
    sta.w $3fdc,y
Done:
    plx
    pla
    plp
    rtl

.ORG $FCB0
Transfer:
    rep #$20
    lda.w $3728
    cmp.w #$3b10
    bne Other
    lda.w $372a
    cmp.w #$02c0
    bne Resume
    lda.w $3d7f
    and.w #255
    cmp.w #3
    beq Digits
    cmp.w #4
    beq Digits
Resume:
    lda.w $3728
Other:
    jml $456305
Digits:
    lda.w #$1801
    sta.l $004300
    lda.w #$3b10
    sta.l $002116
    lda.w #$b6c0
    sta.l $004302
    lda.w #64
    sta.l $004305
    sep #$20
    lda.b #$5d
    sta.l $004304
    lda.b #1
    sta.l $00420b
    rep #$20
    lda.w #$b900
    sta.l $004302
    lda.w #256
    sta.l $004305
    sep #$20
    lda.b #1
    sta.l $00420b
    rep #$20
    lda.w #$3f40
    sta.l $002116
    lda.w #384
    sta.l $004305
    sep #$20
    lda.b #1
    sta.l $00420b
    ; Keep the hidden accumulator byte from the main name transfer.
    rep #$20
    lda.w $2b26
    sep #$20
    lda.b #$ff
    sta.w $3728
    sec
    rtl
