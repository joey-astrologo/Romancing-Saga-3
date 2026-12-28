; Read the F9:AD00 long directory by three times A.
; Choose direct VRAM or the WRAM queue implementation.
.BANK 63 SLOT 0
.ORG $1065
.SECTION "LoadThirdGraphics" FORCE
LoadThirdGraphics:
    pha
    lda.b dpAlternateVramClear
    beq WriteThirdGraphics
    tdc
    pla
    jsr.w QueueThirdGraphics
    rts
LoadThirdGraphicsEnd:
.ENDS

; Write word runs to 3000. Zero ends the stream. High
; bit set means literal words, otherwise repeat one word.
; Nonzero lengths are one plus the low seven bits.
.BANK 63 SLOT 0
.ORG $1070
.SECTION "WriteThirdGraphics" FORCE
WriteThirdGraphics:
    tdc
    pla
    phy
    rep #$20
    sta.b dpGraphicSource
    asl a
    clc
    adc.b dpGraphicSource
    tax
    lda.l romGraphicSources,x
    sta.b dpGraphicSource
    sep #$20
    lda.l romGraphicSources+$2,x
    sta.b dpGraphicBank
    lda.b #$00
    pha
    plb
    lda.b #$80
    sta.w VMAIN
    rep #$20
    lda.w #$3000
    sta.w VMADDL
    sep #$20
    ldy.w #$0000
WriteThirdGraphicsLoop30:
    lda [dpGraphicSource],y
    beq WriteThirdGraphicsAt55
    iny
    bit.b #$80
    bne WriteThirdGraphicsAt5B
    inc a
    sta.b dpThirdRun
    rep #$20
    lda [dpGraphicSource],y
    sta.b dpThirdWord
    sep #$20
    iny
    iny
WriteThirdGraphicsLoop46:
    rep #$20
    lda.b dpThirdWord
    sta.w VMDATAL
    sep #$20
    dec.b dpThirdRun
    bne WriteThirdGraphicsLoop46
    bra WriteThirdGraphicsLoop30
WriteThirdGraphicsAt55:
    ply
    lda.b #$7E
    pha
    plb
    rts
WriteThirdGraphicsAt5B:
    and.b #$7F
    inc a
    sta.b dpThirdRun
WriteThirdGraphicsLoop60:
    rep #$20
    lda [dpGraphicSource],y
    sta.w VMDATAL
    iny
    iny
    sep #$20
    dec.b dpThirdRun
    bne WriteThirdGraphicsLoop60
    bra WriteThirdGraphicsLoop30
WriteThirdGraphicsEnd:
.ENDS

; Expand at BB25. The repeat loop checks X against 0800
; each time. Queue 0800 bytes after waiting for the frame
; and wait again before restoring X and Y.
.BANK 63 SLOT 0
.ORG $10E1
.SECTION "QueueThirdGraphics" FORCE
QueueThirdGraphics:
    phy
    phx
    rep #$20
    sta.b dpGraphicSource
    asl a
    clc
    adc.b dpGraphicSource
    tax
    lda.l romGraphicSources,x
    sta.b dpGraphicSource
    sep #$20
    lda.l romGraphicSources+$2,x
    sta.b dpGraphicBank
    ldx.w #$0000
    ldy.w #$0000
QueueThirdGraphicsLoop1F:
    lda [dpGraphicSource],y
    beq QueueThirdGraphicsAt4B
    iny
    bit.b #$80
    bne QueueThirdGraphicsAt80
    inc a
    sta.b dpThirdRun
    rep #$20
    lda [dpGraphicSource],y
    sta.b dpThirdWord
    sep #$20
    iny
    iny
QueueThirdGraphicsLoop35:
    rep #$20
    lda.b dpThirdWord
    sta.w $BB25,x
    inx
    inx
    sep #$20
    cpx.w #$0800
    bcs QueueThirdGraphicsAt4B
    dec.b dpThirdRun
    bne QueueThirdGraphicsLoop35
    bra QueueThirdGraphicsLoop1F
QueueThirdGraphicsAt4B:
    jsl.l WaitForVBlank
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.w #$BB25
    sta.b $03,x
    lda.w #$3000
    sta.b $01,x
    lda.w #$0800
    sta.b $06,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    plx
    ply
    rts
QueueThirdGraphicsAt80:
    and.b #$7F
    inc a
    sta.b dpThirdRun
QueueThirdGraphicsLoop85:
    rep #$20
    lda [dpGraphicSource],y
    sta.w $BB25,x
    inx
    inx
    iny
    iny
    sep #$20
    dec.b dpThirdRun
    bne QueueThirdGraphicsLoop85
    bra QueueThirdGraphicsLoop1F
QueueThirdGraphicsEnd:
.ENDS

; Write 32 bytes at color zero from EC:A000 plus 32*A.
.BANK 63 SLOT 0
.ORG $1179
.SECTION "LoadThirdColors" FORCE
LoadThirdColors:
    pha
    lda.b dpAlternateVramClear
    beq LoadThirdColorsAt0B
    tdc
    pla
    jsr.w QueueThirdColors
    rts
LoadThirdColorsAt0B:
    tdc
    pla
    phy
    rep #$20
    xba
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.b #$00
    pha
    plb
    lda.b #$00
    sta.w CGADD
    ldy.w #$0020
LoadThirdColorsLoop23:
    lda.l $ECA000,x
    sta.w CGDATA
    inx
    dey
    bne LoadThirdColorsLoop23
    ply
    lda.b #$7E
    pha
    plb
    rts
LoadThirdColorsEnd:
.ENDS

; Use a mode 40 record with a long EC source.
.BANK 63 SLOT 0
.ORG $11AD
.SECTION "QueueThirdColors" FORCE
QueueThirdColors:
    phy
    phx
    ldx.b dpQueue0100Cursor
    rep #$20
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc.w #$A000
    sta.b $03,x
    sep #$20
    lda.b #$EC
    sta.b $05,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    rep #$20
    stz.b $01,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    plx
    ply
    rts
QueueThirdColorsEnd:
.ENDS

; F9:A800 holds five page IDs per set. Load each to the
; next 0800-word boundary.
.BANK 63 SLOT 0
.ORG $11E2
.SECTION "LoadFieldGraphicPages" FORCE
LoadFieldGraphicPages:
    rep #$20
    and.w #$00FF
    sta.b $8D
    asl a
    asl a
    adc.b $8D
    tax
    lda.l $F9A800,x
    sta.w wFieldGraphicsPages
    lda.l $F9A802,x
    sta.w $D0BA
    lda.w #$D0B8
    sta.b dpGraphicIds
    lda.w #$0000
    sta.b dpGraphicBase
    sep #$20
    lda.l $F9A804,x
    sta.w $D0BC
    lda.b #$05
    sta.b dpGraphicCount
LoadFieldGraphicPagesLoop31:
    jsr.w LoadFieldGraphicPage
    rep #$20
    lda.b dpGraphicBase
    clc
    adc.w #$0800
    sta.b dpGraphicBase
    inc.b dpGraphicIds
    sep #$20
    dec.b dpGraphicCount
    bne LoadFieldGraphicPagesLoop31
    rts
LoadFieldGraphicPagesEnd:
.ENDS

; Read the F9:AD00 pointer using one page ID. For direct
; upload set DBR to 00 for port access.
.BANK 63 SLOT 0
.ORG $1229
.SECTION "LoadFieldGraphicPage" FORCE
LoadFieldGraphicPage:
    lda.b dpAlternateVramClear
    beq LoadFieldGraphicPageAt08
    jsr.w StageFieldGraphicPage
    rts
LoadFieldGraphicPageAt08:
    tdc
    lda (dpGraphicIds)
    rep #$20
    sta.b dpGraphicSource
    asl a
    clc
    adc.b dpGraphicSource
    tax
    lda.l romGraphicSources,x
    sta.b dpGraphicSource
    lda.b dpGraphicBase
    sta.b dpGraphicDest
    sep #$20
    lda.l romGraphicSources+$2,x
    sta.b dpGraphicBank
    lda.b #$00
    pha
    plb
    ldy.w #$0000
    lda.b #$02
    sta.b dpGraphicHalf
LoadFieldGraphicPageEnd:
.ENDS

; Decode low then high bytes in groups of eight. Repeat
; the two passes at +8 words for the second plane pair.
; Each pass ends on a zero token.
.BANK 63 SLOT 0
.ORG $125A
.SECTION "WritePagePlanes" FORCE
WritePagePlanes:
    lda.b #$08
    sta.b dpGraphicRows
    lda.b #$00
    sta.w VMAIN
    rep #$20
    lda.b dpGraphicDest
    sta.b dpGraphicLine
    sta.w VMADDL
    sep #$20
WritePagePlanesLoop14:
    lda [dpGraphicSource],y
    beq WritePagePlanesAt3F
    bit.b #$80
    bne WritePagePlanesAt2E
    inc a
    sta.b dpGraphicRun
    iny
    lda [dpGraphicSource],y
    iny
WritePagePlanesLoop23:
    pha
    jsr.w WritePageLow
    pla
    dec.b dpGraphicRun
    bne WritePagePlanesLoop23
    bra WritePagePlanesLoop14
WritePagePlanesAt2E:
    and.b #$7F
    inc a
    iny
WritePagePlanesLoop32:
    pha
    lda [dpGraphicSource],y
    jsr.w WritePageLow
    iny
    pla
    dec a
    bne WritePagePlanesLoop32
    bra WritePagePlanesLoop14
WritePagePlanesAt3F:
    iny
    lda.b #$80
    sta.w VMAIN
    lda.b #$08
    sta.b dpGraphicRows
    rep #$20
    lda.b dpGraphicDest
    sta.b dpGraphicLine
    sta.w VMADDL
    sep #$20
WritePagePlanesLoop54:
    lda [dpGraphicSource],y
    beq WritePagePlanesAt7F
    bit.b #$80
    bne WritePagePlanesAt6E
    inc a
    sta.b dpGraphicRun
    iny
    lda [dpGraphicSource],y
    iny
WritePagePlanesLoop63:
    pha
    jsr.w WritePageHigh
    pla
    dec.b dpGraphicRun
    bne WritePagePlanesLoop63
    bra WritePagePlanesLoop54
WritePagePlanesAt6E:
    and.b #$7F
    inc a
    iny
WritePagePlanesLoop72:
    pha
    lda [dpGraphicSource],y
    jsr.w WritePageHigh
    iny
    pla
    dec a
    bne WritePagePlanesLoop72
    bra WritePagePlanesLoop54
WritePagePlanesAt7F:
    iny
    rep #$20
    lda.b dpGraphicDest
    clc
    adc.w #$0008
    sta.b dpGraphicDest
    sep #$20
    dec.b dpGraphicHalf
    bne WritePagePlanesAt95
    lda.b #$7E
    pha
    plb
    rts
WritePagePlanesAt95:
    jmp.w WritePagePlanes
WritePagePlanesEnd:
.ENDS

; Store a low byte and reset VMADD every eight rows,
; advancing the original tile address by sixteen words.
.BANK 63 SLOT 0
.ORG $12F2
.SECTION "WritePageLow" FORCE
WritePageLow:
    sta.w VMDATAL
    dec.b dpGraphicRows
    bne WritePageLowAt1A
    lda.b #$08
    sta.b dpGraphicRows
    rep #$20
    lda.b dpGraphicLine
    clc
    adc.w #$0010
    sta.b dpGraphicLine
    sta.w VMADDL
    sep #$20
WritePageLowAt1A:
    rts
WritePageLowEnd:
.ENDS

; Same pattern on the high port, with increment after high.
.BANK 63 SLOT 0
.ORG $130D
.SECTION "WritePageHigh" FORCE
WritePageHigh:
    sta.w VMDATAH
    dec.b dpGraphicRows
    bne WritePageHighAt1A
    lda.b #$08
    sta.b dpGraphicRows
    rep #$20
    lda.b dpGraphicLine
    clc
    adc.w #$0010
    sta.b dpGraphicLine
    sta.w VMADDL
    sep #$20
WritePageHighAt1A:
    rts
WritePageHighEnd:
.ENDS

; Decode the four streams into interleaved plane pairs
; at 2400. Queue a 1000-byte transfer and wait.
.BANK 63 SLOT 0
.ORG $1328
.SECTION "StageFieldGraphicPage" FORCE
StageFieldGraphicPage:
    tdc
    lda (dpGraphicIds)
    rep #$20
    sta.b dpGraphicSource
    asl a
    clc
    adc.b dpGraphicSource
    tax
    lda.l romGraphicSources,x
    sta.b dpGraphicSource
    lda.b dpGraphicBase
    sta.b dpGraphicDest
    sep #$20
    lda.l romGraphicSources+$2,x
    sta.b dpGraphicBank
    ldy.w #$0000
    lda.b #$02
    sta.b dpGraphicHalf
StageFieldGraphicPageLoop25:
    lda.b #$08
    sta.b dpGraphicRows
    rep #$20
    lda.b dpGraphicDest
    and.w #$07FF
    sta.b dpGraphicLine
    asl a
    tax
    sep #$20
StageFieldGraphicPageLoop36:
    lda [dpGraphicSource],y
    beq StageFieldGraphicPageAt61
    bit.b #$80
    bne StageFieldGraphicPageAt50
    inc a
    sta.b dpGraphicRun
    iny
    lda [dpGraphicSource],y
    iny
StageFieldGraphicPageLoop45:
    pha
    jsr.w StorePageLow
    pla
    dec.b dpGraphicRun
    bne StageFieldGraphicPageLoop45
    bra StageFieldGraphicPageLoop36
StageFieldGraphicPageAt50:
    and.b #$7F
    inc a
    iny
StageFieldGraphicPageLoop54:
    pha
    lda [dpGraphicSource],y
    jsr.w StorePageLow
    iny
    pla
    dec a
    bne StageFieldGraphicPageLoop54
    bra StageFieldGraphicPageLoop36
StageFieldGraphicPageAt61:
    iny
    lda.b #$08
    sta.b dpGraphicRows
    rep #$20
    lda.b dpGraphicDest
    and.w #$07FF
    sta.b dpGraphicLine
    asl a
    tax
    sep #$20
StageFieldGraphicPageLoop73:
    lda [dpGraphicSource],y
    beq StageFieldGraphicPageAt9E
    bit.b #$80
    bne StageFieldGraphicPageAt8D
    inc a
    sta.b dpGraphicRun
    iny
    lda [dpGraphicSource],y
    iny
StageFieldGraphicPageLoop82:
    pha
    jsr.w StorePageHigh
    pla
    dec.b dpGraphicRun
    bne StageFieldGraphicPageLoop82
    bra StageFieldGraphicPageLoop73
StageFieldGraphicPageAt8D:
    and.b #$7F
    inc a
    iny
StageFieldGraphicPageLoop91:
    pha
    lda [dpGraphicSource],y
    jsr.w StorePageHigh
    iny
    pla
    dec a
    bne StageFieldGraphicPageLoop91
    bra StageFieldGraphicPageLoop73
StageFieldGraphicPageAt9E:
    iny
    rep #$20
    lda.b dpGraphicDest
    clc
    adc.w #$0008
    sta.b dpGraphicDest
    sep #$20
    dec.b dpGraphicHalf
    bne StageFieldGraphicPageAtE1
    jsl.l WaitForVBlank
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.w #$2400
    sta.b $03,x
    lda.b dpGraphicBase
    sta.b $01,x
    lda.w #$1000
    sta.b $06,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    rts
StageFieldGraphicPageAtE1:
    jmp.w StageFieldGraphicPageLoop25
StageFieldGraphicPageEnd:
.ENDS

; Advance X by two per low byte, reposition at tile boundaries.
.BANK 63 SLOT 0
.ORG $140C
.SECTION "StorePageLow" FORCE
StorePageLow:
    sta.w $2400,x
    inx
    inx
    dec.b dpGraphicRows
    bne StorePageLowAt1E
    lda.b #$08
    sta.b dpGraphicRows
    rep #$20
    lda.b dpGraphicLine
    clc
    adc.w #$0010
    sta.b dpGraphicLine
    and.w #$0FFF
    asl a
    tax
    sep #$20
StorePageLowAt1E:
    rts
StorePageLowEnd:
.ENDS

; Same stride, high byte at 2401 plus X.
.BANK 63 SLOT 0
.ORG $142B
.SECTION "StorePageHigh" FORCE
StorePageHigh:
    sta.w $2401,x
    inx
    inx
    dec.b dpGraphicRows
    bne StorePageHighAt1E
    lda.b #$08
    sta.b dpGraphicRows
    rep #$20
    lda.b dpGraphicLine
    clc
    adc.w #$0010
    sta.b dpGraphicLine
    and.w #$0FFF
    asl a
    tax
    sep #$20
StorePageHighAt1E:
    rts
StorePageHighEnd:
.ENDS
