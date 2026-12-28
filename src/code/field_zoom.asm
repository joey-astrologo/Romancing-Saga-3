; Action 17/5D. Reduce both diagonal terms by an initial
; 0080 per update. Halve the decrement every 32 and fade
; when it reaches one.
.BANK 63 SLOT 0
.ORG $8DA8
.SECTION "RunFieldZoom" FORCE
RunFieldZoom:
    jsr.w LoadZoomPattern
    jsl.l WaitForVBlank
    lda.b #$11
    sta.l TM
    rep #$20
    lda.w #$2000
    sta.b dpZoomScale
    lda.w #$0080
    sta.b dpZoomRate
    sep #$20
    lda.b #$20
    sta.b dpZoomTicks
RunFieldZoomLoop1F:
    jsl.l WaitForVBlank
    lda.b dpZoomScale
    sta.l M7A
    lda.b dpZoomHigh
    sta.l M7A
    lda.b dpZoomScale
    sta.l M7D
    lda.b dpZoomHigh
    sta.l M7D
    rep #$20
    lda.b dpZoomScale
    sec
    sbc.b dpZoomRate
    sta.b dpZoomScale
    bmi RunFieldZoomAt6A
    sep #$20
    lda.b dpZoomRate
    cmp.b #$01
    bne RunFieldZoomAt55
    lda.b dpDisplayControl
    beq RunFieldZoomAt6A
    dec a
    sta.b dpDisplayControl
RunFieldZoomAt55:
    dec.b dpZoomTicks
    bne RunFieldZoomLoop1F
    lda.b #$20
    sta.b dpZoomTicks
    lda.b dpZoomRate
    lsr a
    sta.b dpZoomRate
    bne RunFieldZoomLoop1F
    lda.b #$01
    sta.b dpZoomRate
    bra RunFieldZoomLoop1F
RunFieldZoomAt6A:
    sep #$20
    jsl.l BlackBackdropLong
    rtl
RunFieldZoomEnd:
.ENDS

; Call C1 with the selected ID and destination 2000.
; Read width and height in groups of four tiles. Reserve
; ID zero for blanks and upload in strips.
.BANK 63 SLOT 0
.ORG $8E19
.SECTION "LoadZoomPattern" FORCE
LoadZoomPattern:
    rep #$20
    lda.w $EF00
    sta.w $0F00
    lda.w #$2000
    sta.w $0F02
    sep #$20
    jsl.l LoadEnemyPicture
    jsl.l WaitForVBlank
    lda.b #$10
    sta.l TM
    lda.b #$7E
    sta.b dpZoomBank
    rep #$20
    lda.w #$0000
    sta.b $99
    lda.w #$2076
    sta.b dpZoomSource
    stz.b $96
    lda.w #$4900
    sta.b dpZoomIds
    sep #$20
    stz.b dpZoomTile
    ldy.w #$0000
    lda.w wZoomHeight
    asl a
    asl a
    sta.b $8D
LoadZoomPatternLoop43:
    lda.w wZoomWidth
    asl a
    asl a
    sta.b $8E
    ldx.w #$0001
LoadZoomPatternLoop4D:
    jsr.w ReadZoomPalette
    asl a
    asl a
    asl a
    asl a
    sta.w $E29D
    phy
    phx
    lda.b #$40
LoadZoomPatternLoop5B:
    stz.w $50FF,x
    inx
    inx
    dec a
    bne LoadZoomPatternLoop5B
    plx
    cpy.w #$0000
    beq LoadZoomPatternAt6E
    jsr.w TestZoomTile
    bcc LoadZoomPatternAt79
LoadZoomPatternAt6E:
    jsr.w ExpandZoomTile
    lda.b dpZoomTile
    sta (dpZoomIds)
    inc.b dpZoomTile
    bra LoadZoomPatternAt7D
LoadZoomPatternAt79:
    lda.b #$00
    sta (dpZoomIds)
LoadZoomPatternAt7D:
    rep #$20
    pla
    clc
    adc.w #$0020
    tay
    inc.b $96
    inc.b dpZoomIds
    sep #$20
    dec.b $8E
    bne LoadZoomPatternLoop4D
    cpx.w #$0001
    beq LoadZoomPatternAtC0
    lda.b #$80
    sta.w $0100
    stz.w $0108
    lda.b #$7E
    sta.w $0105
    rep #$20
    lda.b $99
    sta.w $0101
    lda.w #$5100
    sta.w $0103
    txa
    dec a
    sta.w $0106
    lsr a
    clc
    adc.b $99
    sta.b $99
    lda.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
LoadZoomPatternAtC0:
    jsl.l WaitForVBlank
    dec.b $8D
    beq ArrangeZoomTiles
    jmp.w LoadZoomPatternLoop43
LoadZoomPatternEnd:
.ENDS

; Send 47 colors starting at entry one. Scatter each
; 4 by 4 group onto rows 128 bytes apart, then update
; the low VRAM lanes and center the display.
.BANK 63 SLOT 0
.ORG $8EE4
.SECTION "ArrangeZoomTiles" FORCE
ArrangeZoomTiles:
    stz.w $2016
    stz.w $2017
    lda.b #$40
    sta.w $0100
    stz.w $0108
    lda.b #$7E
    sta.w $0105
    rep #$20
    lda.w #$0001
    sta.w $0101
    lda.w #$2018
    sta.w $0103
    lda.w #$005E
    sta.w $0106
    lda.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    stz.w wZoomBuffer
    stz.b $8D
    lda.b #$00
    sta.b $8E
    jsr.w ClearZoomQuadrant
    lda.b #$10
    sta.b $8E
    jsr.w ClearZoomQuadrant
    lda.b #$20
    sta.b $8E
    jsr.w ClearZoomQuadrant
    lda.b #$30
    sta.b $8E
    jsr.w ClearZoomQuadrant
    jsl.l WaitForVBlank
    stz.b $95
    rep #$20
    ldx.w #$0000
ArrangeZoomTilesLoop5E:
    stz.w wZoomBuffer,x
    inx
    inx
    cpx.w #$0A00
    bne ArrangeZoomTilesLoop5E
    stz.b $93
    lda.w #$5100
    sta.b $96
    lda.w wZoomHeight
    and.w #$00FF
    sta.b $9C
ArrangeZoomTilesLoop77:
    lda.b $96
    pha
    lda.w wZoomWidth
    and.w #$00FF
    sta.b $99
ArrangeZoomTilesLoop82:
    lda.w #$0004
    sta.b $90
    lda.b $96
    sta.b $9F
ArrangeZoomTilesLoop8B:
    sep #$20
    lda.b #$04
    sta.b $8D
    ldy.w #$0000
ArrangeZoomTilesLoop94:
    rep #$20
    lda.b $93
    tax
    inc.b $93
    sep #$20
    lda.w wZoomTileIds,x
    sta ($9F),y
    iny
    dec.b $8D
    bne ArrangeZoomTilesLoop94
    rep #$20
    lda.b $9F
    clc
    adc.w #$0080
    sta.b $9F
    lda.b $93
    clc
    adc.w #$000C
    sta.b $93
    dec.b $90
    bne ArrangeZoomTilesLoop8B
    sep #$20
    lda.b $95
    clc
    adc.b #$04
    sta.b $95
    rep #$20
    and.w #$00F0
    asl a
    asl a
    sta.b dpZoomIds
    lda.b $95
    and.w #$000C
    ora.b dpZoomIds
    sta.b $93
    lda.b $96
    clc
    adc.w #$0004
    sta.b $96
    dec.b $99
    bne ArrangeZoomTilesLoop82
    pla
    clc
    adc.w #$0200
    sta.b $96
    dec.b $9C
    bne ArrangeZoomTilesLoop77
    sep #$20
    jsl.l WaitForVBlank
    lda.b #$01
    trb.b dpPendingDma
    lda.b #$00
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w #$5100
    sta.l A1TL0
    lda.b $96
    sec
    sbc.w #$5100
    sta.l DASL0
    lda.w #$0000
    sta.l VMADDL
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$00
    sta.l DASB0
    lda.b #$00
    sta.l VMAIN
    lda.b #$01
    tsb.b dpPendingDma
    jsl.l WaitForVBlank
    lda.b #$80
    sta.l M7SEL
    lda.w wZoomWidth
    asl a
    asl a
    asl a
    asl a
    asl a
    lsr a
    sta.b $8D
    sec
    sbc.b #$8C
    sta.w wScrollPositions
    lda.b #$FF
    sta.w $D940
    lda.b $8D
    sta.l M7X
    lda.b #$00
    sta.l M7X
    lda.w wZoomHeight
    asl a
    asl a
    asl a
    asl a
    asl a
    lsr a
    sta.b $8D
    sec
    sbc.b #$70
    sta.w wScrollPrimaryY
    lda.b #$FF
    sta.w $D942
    lda.b $8D
    sta.l M7Y
    lda.b #$00
    sta.l M7Y
    lda.b #$07
    sta.l BGMODE
    lda.b #$00
    sta.l M7A
    lda.b #$50
    sta.l M7A
    lda.b #$00
    sta.l M7B
    sta.l M7B
    sta.l M7C
    sta.l M7C
    sta.l M7D
    lda.b #$50
    sta.l M7D
    rts
ArrangeZoomTilesEnd:
.ENDS

; Channel zero repeats one byte in the low lane for 4096
; words. Caller supplies the destination at 8D.
.BANK 63 SLOT 0
.ORG $9098
.SECTION "ClearZoomQuadrant" FORCE
ClearZoomQuadrant:
    jsl.l WaitForVBlank
    lda.b #$01
    trb.b dpPendingDma
    lda.b #$08
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w #$5100
    sta.l A1TL0
    lda.w #$1000
    sta.l DASL0
    lda.b $8D
    sta.l VMADDL
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$00
    sta.l DASB0
    lda.b #$00
    sta.l VMAIN
    lda.b #$01
    tsb.b dpPendingDma
    rts
ClearZoomQuadrantEnd:
.ENDS

; Extract two bits for a 2 by 2 group from the palette
; selector array following the dimensions.
.BANK 63 SLOT 0
.ORG $90DB
.SECTION "ReadZoomPalette" FORCE
ReadZoomPalette:
    rep #$20
    lda.b $96
    and.w #$03C0
    asl a
    asl a
    xba
    sep #$20
    asl a
    asl a
    sta.b $93
    lda.b $96
    and.b #$0C
    lsr a
    lsr a
    clc
    adc.b $93
    rep #$20
    and.w #$00FF
    phx
    tax
    sep #$20
    lda.w wZoomPalettes,x
    plx
    sta.b $93
    lda.b $96
    bit.b #$02
    bne ReadZoomPaletteAt32
    lsr.b $93
    lsr.b $93
ReadZoomPaletteAt32:
    lda.b $96
    bit.b #$20
    bne ReadZoomPaletteAt40
    lsr.b $93
    lsr.b $93
    lsr.b $93
    lsr.b $93
ReadZoomPaletteAt40:
    lda.b $93
    and.b #$03
    rts
ReadZoomPaletteEnd:
.ENDS
