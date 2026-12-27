; Copy 0460 bytes, seven background rows and seven
; object rows at five bytes per color, from BB25 to B100.
.BANK 63 SLOT 0
.ORG $B567
.SECTION "SaveEffectColors" FORCE
SaveEffectColors:
    rep #$20
    ldx.w #$0000
SaveEffectColorsLoop05:
    lda.w wEffectColors,x
    sta.w wSavedEffectColors,x
    inx
    inx
    cpx.w #$0460
    bne SaveEffectColorsLoop05
    sep #$20
    rtl
SaveEffectColorsEnd:
.ENDS

; Collect object colors and shift 0280 bytes up by 0230
; with a forward copy. Fill the first seven rows from the
; map set. The last 50 bytes overlap the source.
.BANK 63 SLOT 0
.ORG $B57C
.SECTION "GatherEffectColors" FORCE
GatherEffectColors:
    jsl.l SplitObjectPalettes
    rep #$20
    ldx.w #$0000
GatherEffectColorsLoop09:
    lda.w wEffectColors,x
    sta.w wEffectShifted,x
    inx
    inx
    cpx.w #$0280
    bne GatherEffectColorsLoop09
    sep #$20
    lda.w wFieldColorSet
    rep #$20
    and.w #$00FF
    sta.b $96
    asl a
    asl a
    asl a
    sec
    sbc.b $96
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
    sta.b $96
    lda.w #$BB25
    sta.b $90
    sep #$20
    lda.b #$EC
    sta.b $8F
    ldy.w #$0000
    lda.b #$07
    sta.b $92
GatherEffectColorsLoop4D:
    lda.l $FCF400,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b $96
    sta.b $8D
    lda.w #$0010
    sta.b $95
GatherEffectColorsLoop65:
    rep #$20
    lda [$8D]
    sta.b $93
    inc.b $8D
    inc.b $8D
    sep #$20
    lda.b $93
    and.b #$1F
    sta ($90),y
    iny
    rep #$20
    lda.b $93
    and.w #$03E0
    sta ($90),y
    iny
    iny
    lda.b $94
    and.w #$007C
    sta ($90),y
    sep #$20
    iny
    iny
    dec.b $95
    bne GatherEffectColorsLoop65
    inx
    dec.b $92
    bne GatherEffectColorsLoop4D
    rtl
GatherEffectColorsEnd:
.ENDS

; Move 240 colors one channel step toward B100 indexed
; by X. The last row is beyond the 0460-byte backup.
.BANK 63 SLOT 0
.ORG $B614
.SECTION "RecoverEffectColors" FORCE
RecoverEffectColors:
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$F0
    sta.b $8D
RecoverEffectColorsLoop0A:
    lda.w wEffectColors,x
    bmi RecoverEffectColorsAt19
    cmp.w wSavedEffectColors,x
    beq RecoverEffectColorsAt1A
    bcc RecoverEffectColorsAt19
    dec a
    bra RecoverEffectColorsAt1A
RecoverEffectColorsAt19:
    inc a
RecoverEffectColorsAt1A:
    sta.w wEffectColors,x
    inx
    rep #$20
    lda.w wEffectColors,x
    bmi RecoverEffectColorsAt32
    cmp.w wSavedEffectColors,x
    beq RecoverEffectColorsAt36
    bcc RecoverEffectColorsAt32
    sec
    sbc.w #$0020
    bra RecoverEffectColorsAt36
RecoverEffectColorsAt32:
    clc
    adc.w #$0020
RecoverEffectColorsAt36:
    sta.w wEffectColors,x
    inx
    inx
    lda.w wEffectColors,x
    bmi RecoverEffectColorsAt4D
    cmp.w wSavedEffectColors,x
    beq RecoverEffectColorsAt51
    bcc RecoverEffectColorsAt4D
    sec
    sbc.w #$0004
    bra RecoverEffectColorsAt51
RecoverEffectColorsAt4D:
    clc
    adc.w #$0004
RecoverEffectColorsAt51:
    sta.w wEffectColors,x
    inx
    inx
    sep #$20
    jsr.w PackSignedEffect
    dec.b $8D
    bne RecoverEffectColorsLoop0A
    jsr.w QueueEffectColors
    rtl
RecoverEffectColorsEnd:
.ENDS

; Use the same 240 iterations with one fixed RGB target.
.BANK 63 SLOT 0
.ORG $B677
.SECTION "ApproachFieldRGB" FORCE
ApproachFieldRGB:
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$F0
    sta.b $8D
ApproachFieldRGBLoop0A:
    lda.w wEffectColors,x
    bmi ApproachFieldRGBAt19
    cmp.w wEffectRed
    beq ApproachFieldRGBAt1A
    bcc ApproachFieldRGBAt19
    dec a
    bra ApproachFieldRGBAt1A
ApproachFieldRGBAt19:
    inc a
ApproachFieldRGBAt1A:
    sta.w wEffectColors,x
    inx
    rep #$20
    lda.w wEffectColors,x
    bmi ApproachFieldRGBAt32
    cmp.w wEffectGreen
    beq ApproachFieldRGBAt36
    bcc ApproachFieldRGBAt32
    sec
    sbc.w #$0020
    bra ApproachFieldRGBAt36
ApproachFieldRGBAt32:
    clc
    adc.w #$0020
ApproachFieldRGBAt36:
    sta.w wEffectColors,x
    inx
    inx
    lda.w wEffectColors,x
    bmi ApproachFieldRGBAt4D
    cmp.w wEffectBlue
    beq ApproachFieldRGBAt51
    bcc ApproachFieldRGBAt4D
    sec
    sbc.w #$0004
    bra ApproachFieldRGBAt51
ApproachFieldRGBAt4D:
    clc
    adc.w #$0004
ApproachFieldRGBAt51:
    sta.w wEffectColors,x
    inx
    inx
    sep #$20
    jsr.w PackSignedEffect
    dec.b $8D
    bne ApproachFieldRGBLoop0A
    jsr.w QueueEffectColors
    rtl
ApproachFieldRGBEnd:
.ENDS

; Upload 480 bytes starting at CGRAM 10.
.BANK 63 SLOT 0
.ORG $B6DA
.SECTION "QueueEffectColors" FORCE
QueueEffectColors:
    phx
    ldx.b dpQueue0100Cursor
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$10
    sta.b $01,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    lda.w #$C125
    sta.b $03,x
    lda.w #$01E0
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    plx
    rts
QueueEffectColorsEnd:
.ENDS

; Expand the third plane palette from EC:A000.
.BANK 63 SLOT 0
.ORG $B702
.SECTION "LoadThirdChannels" FORCE
LoadThirdChannels:
    lda.w wFieldThirdColors
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc.w #$A000
    sta.b $8D
    sep #$20
    lda.b #$EC
    sta.b $8F
    ldx.w #$BAB5
    stx.b $90
    jsr.w SplitEffectPalette
    rtl
LoadThirdChannelsEnd:
.ENDS

; Subtract 32 from all channel values. Pack all sixteen
; and send them starting at color zero.
.BANK 63 SLOT 0
.ORG $B723
.SECTION "BlackenThirdPlane" FORCE
BlackenThirdPlane:
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$10
    sta.b $8D
BlackenThirdPlaneLoop0A:
    lda.w wEffectRed,x
    sec
    sbc.b #$20
    sta.w wEffectRed,x
    inx
    rep #$20
    lda.w wEffectRed,x
    sec
    sbc.w #$0400
    sta.w wEffectRed,x
    inx
    inx
    lda.w wEffectRed,x
    sec
    sbc.w #$0080
    sta.w wEffectRed,x
    inx
    inx
    sep #$20
    jsr.w PackThirdColor
    dec.b $8D
    bne BlackenThirdPlaneLoop0A
    jsr.w QueueThirdPackedRow
    rtl
BlackenThirdPlaneEnd:
.ENDS

; Add one to the signed components of all sixteen.
.BANK 63 SLOT 0
.ORG $B75E
.SECTION "BrightenThirdPlane" FORCE
BrightenThirdPlane:
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$10
    sta.b $8D
BrightenThirdPlaneLoop0A:
    inc.w wEffectRed,x
    inx
    rep #$20
    lda.w wEffectRed,x
    clc
    adc.w #$0020
    sta.w wEffectRed,x
    inx
    inx
    lda.w wEffectRed,x
    clc
    adc.w #$0004
    sta.w wEffectRed,x
    inx
    inx
    sep #$20
    jsr.w PackThirdColor
    dec.b $8D
    bne BrightenThirdPlaneLoop0A
    jsr.w QueueThirdPackedRow
    rtl
BrightenThirdPlaneEnd:
.ENDS

; A selects one five-byte record. Update just that
; packed word before transferring the full row.
.BANK 63 SLOT 0
.ORG $B793
.SECTION "BrightenThirdColor" FORCE
BrightenThirdColor:
    rep #$20
    and.w #$00FF
    sta.b $90
    asl a
    tay
    asl a
    clc
    adc.b $90
    tax
    sep #$20
    inc.w wEffectRed,x
    inx
    rep #$20
    lda.w wEffectRed,x
    clc
    adc.w #$0020
    sta.w wEffectRed,x
    inx
    inx
    lda.w wEffectRed,x
    clc
    adc.w #$0004
    sta.w wEffectRed,x
    inx
    inx
    sep #$20
    jsr.w PackThirdColor
    jsr.w QueueThirdPackedRow
    rtl
BrightenThirdColorEnd:
.ENDS

; Subtract one from each component.
.BANK 63 SLOT 0
.ORG $B7CA
.SECTION "DimThirdPlane" FORCE
DimThirdPlane:
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$10
    sta.b $8D
DimThirdPlaneLoop0A:
    dec.w wEffectRed,x
    inx
    rep #$20
    lda.w wEffectRed,x
    sec
    sbc.w #$0020
    sta.w wEffectRed,x
    inx
    inx
    lda.w wEffectRed,x
    sec
    sbc.w #$0004
    sta.w wEffectRed,x
    inx
    inx
    sep #$20
    jsr.w PackThirdColor
    dec.b $8D
    bne DimThirdPlaneLoop0A
    jsr.w QueueThirdPackedRow
    rtl
DimThirdPlaneEnd:
.ENDS

; Long entry to the same queue builder.
.BANK 63 SLOT 0
.ORG $B7FF
.SECTION "QueueThirdLong" FORCE
QueueThirdLong:
    jsr.w QueueThirdPackedRow
    rtl
QueueThirdLongEnd:
.ENDS

; Send BB05..BB24 as sixteen colors starting at zero.
.BANK 63 SLOT 0
.ORG $B803
.SECTION "QueueThirdPackedRow" FORCE
QueueThirdPackedRow:
    ldx.b dpQueue0100Cursor
    lda.b #$7E
    sta.b $05,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$00
    sta.b $01,x
    rep #$20
    lda.w #$BB05
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    rts
QueueThirdPackedRowEnd:
.ENDS

; Call with X just past the five-byte record.
.BANK 63 SLOT 0
.ORG $B829
.SECTION "PackThirdLong" FORCE
PackThirdLong:
    jsr.w PackThirdColor
    rtl
PackThirdLongEnd:
.ENDS

; Clamp red, green and blue separately, then advance Y
; by two packed bytes. The high byte overlaps green.
.BANK 63 SLOT 0
.ORG $B82D
.SECTION "PackThirdColor" FORCE
PackThirdColor:
    stz.b $91
    lda.w $BAB0,x
    cmp.b #$1F
    bcc PackThirdColorAt11
    bmi PackThirdColorAt0F
    lda.b #$1F
    bra PackThirdColorAt11
PackThirdColorAt0F:
    lda.b #$00
PackThirdColorAt11:
    sta.b $90
    rep #$20
    lda.w $BAB1,x
    cmp.w #$03E0
    bcc PackThirdColorAt27
    bmi PackThirdColorAt24
    lda.w #$03E0
    bra PackThirdColorAt27
PackThirdColorAt24:
    lda.w #$0000
PackThirdColorAt27:
    ora.b $90
    sta.b $90
    lda.w $BAB3,x
    cmp.w #$007C
    bcc PackThirdColorAt3D
    bmi PackThirdColorAt3A
    lda.w #$007C
    bra PackThirdColorAt3D
PackThirdColorAt3A:
    lda.w #$0000
PackThirdColorAt3D:
    ora.b $91
    sta.b $91
    lda.b $90
    sta.w wThirdPacked,y
    iny
    iny
    sep #$20
    rts
PackThirdColorEnd:
.ENDS

; Expand sixteen colors. Store red as one byte, green
; as a mask in a word and blue as a word scaled by four.
.BANK 63 SLOT 0
.ORG $B878
.SECTION "SplitEffectPalette" FORCE
SplitEffectPalette:
    ldy.w #$0000
    lda.b #$10
    sta.b dpEffectCount
SplitEffectPaletteLoop07:
    rep #$20
    lda [dpEffectSource]
    sta.b dpEffectWord
    inc.b dpEffectSource
    inc.b dpEffectSource
    sep #$20
    lda.b dpEffectWord
    and.b #$1F
    sta (dpEffectDestination),y
    iny
    rep #$20
    lda.b dpEffectWord
    and.w #$03E0
    sta (dpEffectDestination),y
    iny
    iny
    lda.b dpEffectHigh
    and.w #$007C
    sta (dpEffectDestination),y
    sep #$20
    iny
    iny
    dec.b dpEffectCount
    bne SplitEffectPaletteLoop07
    rts
SplitEffectPaletteEnd:
.ENDS

; Apply a negative bias of eight to each component.
.BANK 63 SLOT 0
.ORG $B8AD
.SECTION "SplitDimPalette" FORCE
SplitDimPalette:
    ldy.w #$0000
    lda.b #$10
    sta.b dpEffectCount
SplitDimPaletteLoop07:
    rep #$20
    lda [dpEffectSource]
    sta.b dpEffectWord
    inc.b dpEffectSource
    inc.b dpEffectSource
    sep #$20
    lda.b dpEffectWord
    and.b #$1F
    sec
    sbc.b #$08
    sta (dpEffectDestination),y
    iny
    rep #$20
    lda.b dpEffectWord
    and.w #$03E0
    sec
    sbc.w #$0100
    sta (dpEffectDestination),y
    iny
    iny
    lda.b dpEffectHigh
    and.w #$007C
    sec
    sbc.w #$0020
    sta (dpEffectDestination),y
    sep #$20
    iny
    iny
    dec.b dpEffectCount
    bne SplitDimPaletteLoop07
    rts
SplitDimPaletteEnd:
.ENDS
