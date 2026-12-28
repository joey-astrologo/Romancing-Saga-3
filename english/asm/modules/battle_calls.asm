; Shared width and two-row speech masks. A8, X/Y16, D=$0900.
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
.ORG $d800
    rep #$20
    pha
    phx
    sep #$20
    jsr Lookup
    bcc Native
    lda.l $520000,x
    dec a
    dec a
    sta 3,s
    plx
    rep #$20
    pla
    sep #$20
    rtl
Native:
    plx
    rep #$20
    pla
    sep #$20
    jml $ea0fd0
Lookup:
    lda.b $ac
    cmp.b #$fd
    bne Unknown
    rep #$20
    lda.b $aa
    cmp.w #$2842
    bcc Reject
    cmp.w #$31c0
    bcc Skill
    cmp.w #$3bc0
    bcc Reject
    cmp.w #$3e40
    bcs Reject
    adc.w #$9940
    bra Found
Skill:
    adc.w #$1e40
Found:
    tax
    lda.l $520008,x
    cmp.w #$5352
    bne Reject
    sep #$20
    sec
    rts
Reject:
    sep #$20
Unknown:
    clc
    rts

.ORG $d860
    rep #$20
    pha
    lda 6,s
    cmp.w #$cc13
    bne OtherWindow
    pla
    sep #$20
    jml $fea4d0
OtherWindow:
    pla
    sep #$20
    jml $d9fad0

.ORG $d880
    phx
    jsr Lookup
    bcc Fallback
    lda.l $520000,x
    cmp.b $80
    bne Fallback
    phy
    phb
    lda.l $520006,x
    cmp.b #$52
    beq First
    jsr Setup
    .db $54,$7e,$50
    pla
    plx
    ply
    .db $54,$7e,$50
    bra Done
Fallback:
    plx
    lda.b $ac
    jml $ea0f80
First:
    jsr Setup
    .db $54,$7e,$52
    pla
    plx
    ply
    .db $54,$7e,$52
Done:
    ldx.w #4900
Wait:
    dex
    bne Wait
    plb
    ply
    plx
    ; The mark is part of the mask. Resume after the mark draw.
    lda.w #$cc3a
    sta 1,s
    ldx.w #$9b25
    stx.b $aa
    sep #$20
    lda.b #$28
    sta.b $65
    lda.b $80
    dec a
    dec a
    asl a
    sta.b $82
    clc
    adc.b $7e
    sta.b $7e
    lda.b #0
    rtl

Setup:
    rep #$20
    ply
    ; Round to the closest eight-pixel tile in the paper region.
    lda.b $7e
    and.w #$fe
    pha
    asl a
    asl a
    asl a
    sec
    sbc 1,s
    sta 1,s
    lda.l $520001,x
    and.w #$ff
    clc
    adc 1,s
    and.w #$f8
    sta 1,s
    lda.b $7e
    and.w #$ff00
    ora 1,s
    asl a
    clc
    adc.w #$8400
    sta 1,s
    lda.l $520004,x
    pha
    lda.l $520007,x
    and.w #255
    pha
    lda.l $520002,x
    tax
    tya
    pha
    lda 7,s
    sec
    sbc.w #$0200
    tay
    lda 3,s
    rts
