; Read CGRAM entry zero, then build a mirrored pattern of
; darkened colors alternating with black. Repeat the same
; run fifteen times via an indirect table at BC25.
.BANK 63 SLOT 0
.ORG $7AA8
.SECTION "MakeBackdropBands" FORCE
MakeBackdropBands:
    jsl.l RunTransferFrame
    lda.b #$00
    sta.l CGADD
    lda.l RDCGRAM
    sta.w wBandColor
    lda.l RDCGRAM
    sta.w wBandColorHi
    ldx.w #$0000
    lda.b #$0F
    sta.b $8D
MakeBackdropBandsLoop1F:
    lda.b #$90
    sta.w wBandRuns,x
    rep #$20
    lda.w #$BB25
    sta.w wBandPointer,x
    sep #$20
    inx
    inx
    inx
    dec.b $8D
    bne MakeBackdropBandsLoop1F
    lda.b #$00
    sta.w wBandRuns,x
    lda.w wBandColor
    and.b #$1F
    sta.b dpBandRed
    rep #$20
    lda.w wBandColor
    and.w #$03E0
    sta.b dpBandGreen
    sep #$20
    and.b #$7C
    sta.b dpBandBlue
    rep #$20
    lda.w #$7BA1
    sta.b dpBandCurve
    sep #$20
    lda.b #$FF
    sta.b $9E
    lda.b #$10
    sta.b $96
    ldx.w #$0000
    ldy.w #$0000
MakeBackdropBandsLoop68:
    lda [dpBandCurve],y
    sta.b dpBandDepth
    stz.b dpBandDepthHi
    jsr.w DarkenBandColor
    rep #$20
    lda.w #$0000
    sta.w wBandColors,x
    lda.b dpBandWord
    sta.w wBandOdd,x
    lda.w #$0000
    sta.w wBandCopy,x
    lda.b dpBandWord
    sta.w wBandCopyOdd,x
    sep #$20
    iny
    inx
    inx
    inx
    inx
    dec.b $96
    bne MakeBackdropBandsLoop68
    lda.b #$10
    sta.b $96
    ldx.w #$003C
    ldy.w #$0040
MakeBackdropBandsLoop9E:
    rep #$20
    lda.w #$0000
    sta.w wBandColors,y
    sta.w wBandCopy,y
    lda.w wBandOdd,x
    sta.w wBandOdd,y
    sta.w wBandCopyOdd,y
    sep #$20
    dex
    dex
    dex
    dex
    iny
    iny
    iny
    iny
    dec.b $96
    bne MakeBackdropBandsLoop9E
    lda.b #$01
    sta.w wBandActive
    rtl
MakeBackdropBandsEnd:
.ENDS

; Subtract a clamped depth from each packed channel.
; The high component comes from the masked green intermediate.
.BANK 63 SLOT 0
.ORG $7B6E
.SECTION "DarkenBandColor" FORCE
DarkenBandColor:
    lda.b dpBandRed
    sec
    sbc.b dpBandDepth
    bpl DarkenBandColorAt09
    lda.b #$00
DarkenBandColorAt09:
    sta.b dpBandWord
    asl.b dpBandDepth
    asl.b dpBandDepth
    lda.b dpBandBlue
    sec
    sbc.b dpBandDepth
    bpl DarkenBandColorAt18
    lda.b #$00
DarkenBandColorAt18:
    sta.b dpBandHigh
    rep #$20
    asl.b dpBandDepth
    asl.b dpBandDepth
    asl.b dpBandDepth
    lda.b dpBandGreen
    sec
    sbc.b dpBandDepth
    bpl DarkenBandColorAt2C
    lda.w #$0000
DarkenBandColorAt2C:
    ora.b dpBandWord
    sta.b dpBandWord
    sep #$20
    rts
DarkenBandColorEnd:
.ENDS

; Fill 226 boundary pairs, expand from the midpoint and
; restore the tail pointer to C5B5 before leaving.
.BANK 63 SLOT 0
.ORG $7BB1
.SECTION "ExpandFieldWindow" FORCE
ExpandFieldWindow:
    jsl.l WaitForVBlank
    rep #$20
    lda.w #$00FF
    ldx.w #$0000
ExpandFieldWindowLoop0C:
    sta.w wWordScanlines,x
    inx
    inx
    cpx.w #$01C4
    bne ExpandFieldWindowLoop0C
    sep #$20
    lda.b #$ED
    sta.w wIrisTail
    lda.b #$C4
    sta.w wIrisTailHi
    jsr.w EnableExpandingWindow
    jsl.l WaitForVBlank
    lda.b #$20
    sta.l WOBJSEL
    lda.b #$00
    sta.l TM
    lda.b #$40
    sta.l CGWSEL
    lda.b #$00
    sta.l CGADD
    lda.b #$FF
    sta.l CGDATA
    sta.l CGDATA
    lda.b #$00
ExpandFieldWindowLoop4D:
    pha
    sta.b $8D
    lda.b #$80
    sec
    sbc.b $8D
    xba
    lda.b $8D
    clc
    adc.b #$80
    xba
    rep #$20
    ldx.w #$0000
ExpandFieldWindowLoop61:
    sta.w wWordScanlines,x
    inx
    inx
    cpx.w #$01C4
    bne ExpandFieldWindowLoop61
    sep #$20
    jsr.w EnableExpandingWindow
    jsl.l WaitForVBlank
    pla
    inc a
    cmp.b #$80
    bne ExpandFieldWindowLoop4D
    jsl.l WaitForVBlank
    lda.b #$01
    sta.l WH0
    lda.b #$00
    sta.l WH1
    lda.b #$00
    sta.l CGWSEL
    lda.b #$00
    sta.l WOBJSEL
    lda.b #$3F
    sta.l CGADSUB
    lda.b #$FF
    sta.l COLDATA
    lda.b #$B5
    sta.w wIrisTail
    lda.b #$C5
    sta.w wIrisTailHi
    inc.b $82
    rtl
ExpandFieldWindowEnd:
.ENDS

; Use channel zero to write WH0 and WH1 from the C825 runs.
.BANK 63 SLOT 0
.ORG $7C60
.SECTION "EnableExpandingWindow" FORCE
EnableExpandingWindow:
    lda.b #$01
    trb.b dpPendingHdma
    lda.b #$41
    sta.l DMAP0
    lda.b #$26
    sta.l BBAD0
    rep #$20
    lda.w #$C825
    sta.l A1TL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    sta.l DASB0
    lda.b #$01
    tsb.b dpPendingHdma
    rts
EnableExpandingWindowEnd:
.ENDS
