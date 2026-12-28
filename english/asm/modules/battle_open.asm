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
.ORG $6200
    jsl $feb585
    lda.b $65
    cmp.b #$2d
    beq Wide
    lda.b #7
    rtl
Wide:
    lda.b #9
    rtl
.ORG $6220
    lda.b $ab
    cmp.b #$9a
    bcc Move
    jsr Identify
    bcc Move
    lda.b #5
    rtl
Move:
    lda.b $ac
    jml $4e8b00
Identify:
    lda.b $ac
    cmp.b #$fd
    bne Skip
    lda.b $1e
    bit.b #16
    beq Skip
    rep #$20
    lda.b $aa
    cmp.w #$9ad4
    beq Found
    cmp.w #$9b06
    beq Found
    cmp.w #$9b0e
    beq Found
    sep #$20
Skip:
    clc
    rts
Found:
    sep #$20
    sec
    rts
.ORG $6280
    php
    rep #$20
    pha
    sep #$20
    jsr Identify
    bcs Title
    rep #$20
    pla
    plp
    jml $4e8ba0
Title:
    phx
    phy
    phb
    rep #$20
    ldx.w #$9480
    lda.b $aa
    cmp.w #$9ad4
    beq Go
    ldx.w #$95c0
    cmp.w #$9b06
    beq Go
    ldx.w #$9700
Go:
    ldy.w #$8440
    lda.w #159
    jsr Both
    jmp Done

.ORG $62d0
    php
    rep #$20
    pha
    phx
    phy
    phb
    ldy.w #$8a40
    ldx.w #$7300
    lda.b $aa
    cmp.w #$9b1d
    beq Short
    ldx.w #$74a0
    cmp.w #$9b29
    beq Short
    ldx.w #$a600
    lda.w #271
    bra Copy
Short:
    lda.w #207
Copy:
    jsr Both
    ldx.w #12900
Wait:
    dex
    bne Wait
Done:
    plb
    ply
    plx
    pla
    plp
    rtl
Both:
    pha
    phy
    .db $54,$7e,$60
    pla
    clc
    adc.w #$0200
    tay
    pla
    .db $54,$7e,$60
    rts
.ORG $6350
; Preserve the original seven display updates and let B close the notice.
    php
    rep #$20
    pha
    phx
    phy
    ldy.w #$8a40
    ldx.w #$6400
Next:
    phb
    phy
    lda.w #31
    cpy.w #$8b00
    bne Draw
    lda.w #15
Draw:
    jsr Both
    ply
    plb
    phx
    phy
    sep #$20
    jsl $fec14e
    rep #$20
    ply
    plx
    tya
    clc
    adc.w #32
    tay
    cpy.w #$8b20
    bcc Next
    ply
    plx
    pla
    plp
    rtl
