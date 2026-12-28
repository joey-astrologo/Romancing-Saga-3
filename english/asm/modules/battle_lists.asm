; Share the same lookup for sizing and drawing, including B redraws.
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
.ORG $2b00
Measure:
    jsl $feb585
    rep #$20
    pha
    phx
    sep #$20
    jsr Lookup
    bcc Keep
    lda.l $640000,x
    cmp.b #3
    bcs Sized
    lda.b #3
Sized:
    sta.b 3,s
Keep:
    plx
    rep #$20
    pla
    sep #$20
    rtl
Lookup:
    lda.b $ac
    cmp.b #$fd
    bne Invalid
    rep #$20
    lda.b $aa
    cmp.w #$9a0d
    beq Punch
    cmp.w #$9b1a
    beq Pincer
    cmp.w #$0a78
    beq Khamsin
    cmp.w #$0280
    bcc Reject
    cmp.w #$0500
    bcc Item
    cmp.w #$27c0
    bcc Reject
    cmp.w #$31c0
    bcc Skill
    cmp.w #$3bc0
    bcc Reject
    cmp.w #$3e40
    bcs Reject
    sbc.w #$16bf
    bra SkillLength
Skill:
    adc.w #$9d40
SkillLength:
    tax
    sep #$20
    lda.b $4b
    cmp.b #10
    bne Invalid
    bra Found
Punch:
    ldx.w #$2a88
    bra Variable
Pincer:
    ldx.w #$2a90
Variable:
    sep #$20
    lda.b $1e
    and.b #16
    beq Invalid
    bra Found
Khamsin:
    lda.w #$2a80
    bra ItemLength
Item:
    bit.w #7
    bne Reject
    clc
    adc.w #$2580
ItemLength:
    tax
    sep #$20
    lda.b $4b
    cmp.b #8
    bne Invalid
Found:
    lda.l $640007,x
    cmp.b #$52
    bne Invalid
    sec
    rts
Reject:
    sep #$20
Invalid:
    clc
    rts

.ORG $2c00
Draw:
    php
    rep #$20
    pha
    phx
    phy
    phb
    sep #$20
    lda.b $7e
    cmp.b #4
    bne Old
    lda.b $2a
    cmp.b #10
    bcs Old
    asl a
    clc
    adc.b #4
    cmp.b $7f
    bne Old
    jsr Lookup
    bcc Old
    lda.b $80
    cmp.l $640000,x
    bcc Old
    lda.l $640006,x
    cmp.b #$77
    beq First
    cmp.b #$78
    beq Second
    cmp.b #$64
    beq Local
Old:
    plb
    ply
    plx
    rep #$20
    pla
    plp
    jml $feaada
First:
    jsr Setup
    .db $54,$7e,$77
    pla
    plx
    ply
    .db $54,$7e,$77
    bra Done
Second:
    jsr Setup
    .db $54,$7e,$78
    pla
    plx
    ply
    .db $54,$7e,$78
    bra Done
Local:
    jsr Setup
    .db $54,$7e,$64
    pla
    plx
    ply
    .db $54,$7e,$64
Done:
    ; Drawing the selected row directly saves most of a frame. Keep
    ; the original input window on the standard four-cell list.
    ldx.w #7200
    lda.b $2a
    and.w #255
    beq Wait
    ldx.w #8500
Wait:
    dex
    bne Wait
    plb
    ply
    plx
    pla
    plp
    clc
    rtl
Setup:
    rep #$20
    ply
    lda.b $7e
    and.w #$ff00
    asl a
    clc
    adc.w #$8440
    pha
    lda.l $640004,x
    pha
    lda.l $640001,x
    and.w #255
    pha
    pha
    lda.l $640002,x
    tax
    pla
    phy
    pha
    lda.b $7e
    and.w #$ff00
    asl a
    clc
    adc.w #$8240
    tay
    pla
    rts
