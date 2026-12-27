; Use the list of palette IDs at D6E2 to fill the
; five-byte records sequentially, sixteen per ID.
.BANK 63 SLOT 0
.ORG $B8ED
.SECTION "SplitObjectPalettes" FORCE
SplitObjectPalettes:
    lda.w wObjectPaletteCount
    beq SplitObjectPalettesAt22
    ldx.w #$BB25
    stx.b $90
    ldy.w #$0000
    ldx.w #$0000
    stz.b $8F
SplitObjectPalettesLoop12:
    lda.w wObjectPalettes,x
    jsr.w AppendObjectPalette
    inx
    inc.b $8F
    lda.b $8F
    cmp.w wObjectPaletteCount
    bne SplitObjectPalettesLoop12
SplitObjectPalettesAt22:
    rtl
SplitObjectPalettesEnd:
.ENDS

; Alternate offset. Begin the read and write one row later.
.BANK 63 SLOT 0
.ORG $B910
.SECTION "BiasLaterPalettes" FORCE
BiasLaterPalettes:
    lda.w wObjectPaletteCount
    beq BiasObjectPalettesAt4A
    ldx.w #$0050
    ldy.w #$0020
    bra BiasObjectPalettesAt0B
BiasLaterPalettesEnd:
.ENDS

; Raise each component by 32 and saturate the packed copy.
.BANK 63 SLOT 0
.ORG $B91D
.SECTION "BiasObjectPalettes" FORCE
BiasObjectPalettes:
    lda.w wObjectPaletteCount
    beq BiasObjectPalettesAt4A
    ldx.w #$0000
    ldy.w #$0000
BiasObjectPalettesAt0B:
    stz.b $8F
BiasObjectPalettesLoop0D:
    lda.b #$10
    sta.b $8D
BiasObjectPalettesLoop11:
    lda.w wEffectColors,x
    clc
    adc.b #$20
    sta.w wEffectColors,x
    inx
    rep #$20
    lda.w wEffectColors,x
    clc
    adc.w #$0400
    sta.w wEffectColors,x
    inx
    inx
    lda.w wEffectColors,x
    clc
    adc.w #$0080
    sta.w wEffectColors,x
    inx
    inx
    sep #$20
    jsr.w PackUnsignedEffect
    dec.b $8D
    bne BiasObjectPalettesLoop11
    inc.b $8F
    lda.b $8F
    cmp.w wObjectPaletteCount
    bne BiasObjectPalettesLoop0D
    jsr.w QueueObjectPalettes
BiasObjectPalettesAt4A:
    rtl
BiasObjectPalettesEnd:
.ENDS

; Raise each component by one and queue every selected row.
.BANK 63 SLOT 0
.ORG $B968
.SECTION "RaiseObjectPalettes" FORCE
RaiseObjectPalettes:
    lda.w wObjectPaletteCount
    beq RaiseObjectPalettesAt44
    ldx.w #$0000
    ldy.w #$0000
    stz.b $8F
RaiseObjectPalettesLoop0D:
    lda.b #$10
    sta.b $8D
RaiseObjectPalettesLoop11:
    inc.w wEffectColors,x
    inx
    rep #$20
    lda.w wEffectColors,x
    clc
    adc.w #$0020
    sta.w wEffectColors,x
    inx
    inx
    lda.w wEffectColors,x
    clc
    adc.w #$0004
    sta.w wEffectColors,x
    inx
    inx
    sep #$20
    jsr.w PackUnsignedEffect
    dec.b $8D
    bne RaiseObjectPalettesLoop11
    inc.b $8F
    lda.b $8F
    cmp.w wObjectPaletteCount
    bne RaiseObjectPalettesLoop0D
    jsr.w QueueObjectPalettes
RaiseObjectPalettesAt44:
    rtl
RaiseObjectPalettesEnd:
.ENDS

; Lower the same channels. The common packer only
; checks unsigned upper limits on this path.
.BANK 63 SLOT 0
.ORG $B9AD
.SECTION "LowerObjectPalettes" FORCE
LowerObjectPalettes:
    lda.w wObjectPaletteCount
    beq LowerObjectPalettesAt44
    ldx.w #$0000
    ldy.w #$0000
    stz.b $8F
LowerObjectPalettesLoop0D:
    lda.b #$10
    sta.b $8D
LowerObjectPalettesLoop11:
    dec.w wEffectColors,x
    inx
    rep #$20
    lda.w wEffectColors,x
    sec
    sbc.w #$0020
    sta.w wEffectColors,x
    inx
    inx
    lda.w wEffectColors,x
    sec
    sbc.w #$0004
    sta.w wEffectColors,x
    inx
    inx
    sep #$20
    jsr.w PackUnsignedEffect
    dec.b $8D
    bne LowerObjectPalettesLoop11
    inc.b $8F
    lda.b $8F
    cmp.w wObjectPaletteCount
    bne LowerObjectPalettesLoop0D
    jsr.w QueueObjectPalettes
LowerObjectPalettesAt44:
    rtl
LowerObjectPalettesEnd:
.ENDS

; Expand EC:8000 plus A times 32. Keep Y across palettes.
.BANK 63 SLOT 0
.ORG $B9F2
.SECTION "AppendObjectPalette" FORCE
AppendObjectPalette:
    phx
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.b #$10
    sta.b dpEffectCount
AppendObjectPaletteLoop11:
    rep #$20
    lda.l $EC8000,x
    sta.b dpEffectWord
    sep #$20
    inx
    inx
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
    bne AppendObjectPaletteLoop11
    plx
    rts
AppendObjectPaletteEnd:
.ENDS

; Send all packed rows at 80. If option bit 6 is set,
; repeat with the destination offset by 40.
.BANK 63 SLOT 0
.ORG $BA32
.SECTION "QueueObjectPalettes" FORCE
QueueObjectPalettes:
    phx
    phy
    ldx.b dpQueue0100Cursor
    lda.b #$7E
    sta.b $05,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$80
    sta.b $01,x
    rep #$20
    lda.w #$C125
    sta.b $03,x
    lda.w wObjectPaletteCount
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sec
    sbc.w #$0100
    tay
    sep #$20
    lda.w wMapOptions
    and.b #$40
    beq QueueObjectPalettesAt6F
    rep #$20
    lda.b $03,x
    sta.w $0103,y
    sep #$20
    lda.b $05,x
    sta.w $0105,y
    lda.b #$40
    sta.w $0100,y
    lda.b #$00
    sta.w $0108,y
    lda.b $01,x
    clc
    adc.b #$40
    sta.w $0101,y
    rep #$20
    lda.b $06,x
    sta.w $0106,y
    tya
    clc
    adc.w #$0008
    clc
    adc.w #$0100
    sta.b dpQueue0100Cursor
    sep #$20
QueueObjectPalettesAt6F:
    ply
    plx
    rts
QueueObjectPalettesEnd:
.ENDS

; Use the fixed offset 0E00 within the field palette set.
.BANK 63 SLOT 0
.ORG $BAA4
.SECTION "SplitFieldSpecial" FORCE
SplitFieldSpecial:
    rep #$20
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
    clc
    adc.w #$0E00
    sta.b dpEffectSource
    sep #$20
    lda.b #$EC
    sta.b dpEffectBank
    ldx.w #$BB25
    stx.b dpEffectDestination
    jsr.w SplitEffectPalette
    rtl
SplitFieldSpecialEnd:
.ENDS

; Same row, subtracting eight from all channels.
.BANK 63 SLOT 0
.ORG $BACB
.SECTION "SplitDimFieldSpecial" FORCE
SplitDimFieldSpecial:
    rep #$20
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
    clc
    adc.w #$0E00
    sta.b dpEffectSource
    sep #$20
    lda.b #$EC
    sta.b dpEffectBank
    ldx.w #$BB25
    stx.b dpEffectDestination
    jsr.w SplitDimPalette
    rtl
SplitDimFieldSpecialEnd:
.ENDS
