; Select a seven-entry row at FC:F400. The low two layout
; bits select one of four EC pages at A400 plus 2000*n.
.BANK 63 SLOT 0
.ORG $15D4
.SECTION "LoadFieldColorSet" FORCE
LoadFieldColorSet:
    rep #$20
    and.w #$00FF
    sta.b dpPaletteIndex
    asl a
    asl a
    asl a
    sec
    sbc.b dpPaletteIndex
    tax
    lda.w wMapLayout
    and.w #$0003
    xba
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$A400
    sta.b dpPaletteTable
    sep #$20
    lda.b #$EC
    sta.b dpPaletteBank
    lda.b dpAlternateVramClear
    beq WriteFieldColors
    jsr.w QueueFieldColors
    rts
LoadFieldColorSetEnd:
.ENDS

; DBR zero. Copy seven 32-byte rows to CGRAM 10..7F
; through the data port, then restore DBR to 7E.
.BANK 63 SLOT 0
.ORG $1602
.SECTION "WriteFieldColors" FORCE
WriteFieldColors:
    lda.b #$00
    pha
    plb
    lda.b #$10
    sta.w CGADD
    lda.b #$07
    sta.b dpPaletteSets
WriteFieldColorsLoop0D:
    tdc
    lda.l $FCF400,x
    rep #$20
    asl a
    asl a
    asl a
    asl a
    asl a
    tay
    sep #$20
    lda.b #$20
    sta.b dpPaletteLeft
WriteFieldColorsLoop20:
    lda [dpPaletteTable],y
    sta.w CGDATA
    iny
    dec.b dpPaletteLeft
    bne WriteFieldColorsLoop20
    inx
    dec.b dpPaletteSets
    bne WriteFieldColorsLoop0D
    lda.b #$7E
    pha
    plb
    rts
WriteFieldColorsEnd:
.ENDS

; Gather the same rows in 7E:BB25. Post one E0-byte
; transfer beginning at color 10.
.BANK 63 SLOT 0
.ORG $1636
.SECTION "QueueFieldColors" FORCE
QueueFieldColors:
    rep #$20
    lda.w #$BB25
    sta.b dpPaletteDest
    sep #$20
    lda.b #$07
    sta.b dpPaletteSets
QueueFieldColorsLoop0D:
    tdc
    lda.l $FCF400,x
    rep #$20
    asl a
    asl a
    asl a
    asl a
    asl a
    tay
    sep #$20
    lda.b #$20
    sta.b dpPaletteLeft
QueueFieldColorsLoop20:
    lda [dpPaletteTable],y
    sta (dpPaletteDest)
    rep #$20
    inc.b dpPaletteDest
    sep #$20
    iny
    dec.b dpPaletteLeft
    bne QueueFieldColorsLoop20
    inx
    dec.b dpPaletteSets
    bne QueueFieldColorsLoop0D
    ldx.b dpQueue0100Cursor
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.w #$0010
    sta.b $01,x
    lda.w #$BB25
    sta.b $03,x
    lda.w #$00E0
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    rts
QueueFieldColorsEnd:
.ENDS
