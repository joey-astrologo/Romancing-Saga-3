; Use the FD:A800 relative directory and FD:A900 base.
; Set bit 10 before positioning the line.
.BANK 43 SLOT 0
.ORG $ED0E
.SECTION "LocateStaffString" FORCE
LocateStaffString:
    lda.b staffString
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FDA800,x
    clc
    adc.w #$A900
    sta.b staffText
    sep #$20
    lda.b #$FD
    sta.b staffTextBank
    lda.b staffFontFlags
    ora.b #$10
    sta.b staffFontFlags
    rtl
LocateStaffStringEnd:
.ENDS

; Read Y then X by cumulative line number, not string ID.
.BANK 43 SLOT 0
.ORG $ED2E
.SECTION "LocateStaffLine" FORCE
LocateStaffLine:
    lda.w wStaffLine
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.l StaffPositions,x
    sta.b staffTop
    lda.l StaffPositions+1,x
    sta.b staffLeft
    rtl
LocateStaffLineEnd:
.ENDS

; The first byte below 50 carries the high bits with bit
; 20 masked out. Single-byte glyphs subtract 50. Step X by two.
.BANK 43 SLOT 0
.ORG $ED47
.SECTION "DrawStaffLine" FORCE
DrawStaffLine:
    lda.b staffLeft
    sta.b staffColumn
    lda.b staffTop
    sta.b staffRow
    jsr.w CountStaffGlyphs
ReadStaffCharacter:
    pha
    lda [staffText]
    cmp.b #$50
    bcc ReadStaffPair
    sec
    sbc.b #$50
    sta.b staffGlyph
    stz.b staffGlyphHigh
    bra PrintStaffCharacter
ReadStaffPair:
    and.b #$DF
    sta.b staffGlyphHigh
    ldx.b staffText
    inx
    stx.b staffText
    lda [staffText]
    sta.b staffGlyph
PrintStaffCharacter:
    jsr.w DrawStaffGlyph
    inc.b staffColumn
    inc.b staffColumn
    ldx.b staffText
    inx
    stx.b staffText
    pla
    dec a
    bne ReadStaffCharacter
    rtl
DrawStaffLineEnd:
.ENDS

; Place four 8x8 quadrants. The second pair is 80 bytes
; down in the font and 80 words down in the Mode 7 map.
.BANK 43 SLOT 0
.ORG $ED80
.SECTION "DrawStaffGlyph" FORCE
DrawStaffGlyph:
    jsr.w SetStaffDestinations
    jsr.w LocateStaffGlyph
    ldx.w wStaffMap
    phx
    ldx.b staffFontOffset
    phx
    jsr.w UploadStaffQuadrant
    jsr.w MapStaffQuadrant
    inc.w wStaffTile
    rep #$20
    lda.b staffFontOffset
    clc
    adc.w #$0008
    sta.b staffFontOffset
    lda.w wStaffPattern
    clc
    adc.w #$0040
    sta.w wStaffPattern
    inc.w wStaffMap
    sep #$20
    jsr.w UploadStaffQuadrant
    jsr.w MapStaffQuadrant
    inc.w wStaffTile
    rep #$20
    pla
    clc
    adc.w #$0080
    sta.b staffFontOffset
    pla
    clc
    adc.w #$0080
    sta.w wStaffMap
    lda.w wStaffPattern
    clc
    adc.w #$0040
    sta.w wStaffPattern
    sep #$20
    jsr.w UploadStaffQuadrant
    jsr.w MapStaffQuadrant
    inc.w wStaffTile
    rep #$20
    lda.b staffFontOffset
    clc
    adc.w #$0008
    sta.b staffFontOffset
    lda.w wStaffPattern
    clc
    adc.w #$0040
    sta.w wStaffPattern
    inc.w wStaffMap
    sep #$20
    jsr.w UploadStaffQuadrant
    jsr.w MapStaffQuadrant
    inc.w wStaffTile
    rts
DrawStaffGlyphEnd:
.ENDS

; Expand 8 rows MSB first through the high VRAM port,
; one byte per pixel. Use only colors zero and one.
.BANK 43 SLOT 0
.ORG $EE01
.SECTION "UploadStaffQuadrant" FORCE
UploadStaffQuadrant:
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.w wStaffPattern
    sta.l VMADDL
    sep #$20
    ldx.b staffFontOffset
    lda.b #$08
NextStaffRow:
    pha
    phx
    lda.l $FA6000,x
    sta.b staffBits
    lda.b #$08
NextStaffPixel:
    pha
    asl.b staffBits
    bcs StaffForeground
    lda.b #$00
    bra EmitStaffPixel
StaffForeground:
    lda.b #$01
EmitStaffPixel:
    sta.l VMDATAH
    pla
    dec a
    bne NextStaffPixel
    plx
    inx
    pla
    dec a
    bne NextStaffRow
    rts
UploadStaffQuadrantEnd:
.ENDS

; Increment on low port writes to update the map byte
; without touching the interleaved pixel data.
.BANK 43 SLOT 0
.ORG $EE3A
.SECTION "MapStaffQuadrant" FORCE
MapStaffQuadrant:
    lda.b #$00
    sta.l VMAIN
    rep #$20
    lda.w wStaffMap
    sta.l VMADDL
    sep #$20
    lda.w wStaffTile
    sta.l VMDATAL
    rts
MapStaffQuadrantEnd:
.ENDS

; Pattern word = tile * 64. Map word = Y * 128 + X.
.BANK 43 SLOT 0
.ORG $EE53
.SECTION "SetStaffDestinations" FORCE
SetStaffDestinations:
    lda.w wStaffTile
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w wStaffPattern
    sep #$20
    lda.b staffColumn
    sta.b staffMapX
    stz.b staffMapXHi
    lda.b staffRow
    sta.b staffMapY
    stz.b staffMapYHi
    rep #$20
    lda.b staffMapY
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b staffMapX
    sta.w wStaffMap
    sep #$20
    rts
SetStaffDestinationsEnd:
.ENDS

; Eight full-size characters per font strip.
; Offset = row * 256 + column * 16.
.BANK 43 SLOT 0
.ORG $EE86
.SECTION "LocateStaffGlyph" FORCE
LocateStaffGlyph:
    rep #$20
    lda.b staffGlyph
    and.w #$FFF8
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b staffFontOffset
    lda.b staffGlyph
    and.w #$0007
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b staffFontOffset
    sta.b staffFontOffset
    sep #$20
    rts
LocateStaffGlyphEnd:
.ENDS

; Count glyphs using adjacent offsets. The counter skips
; an extra byte below 24, a stricter test than the drawer.
.BANK 43 SLOT 0
.ORG $EEA5
.SECTION "CountStaffGlyphs" FORCE
CountStaffGlyphs:
    ldx.b staffWord
    phx
    lda.b staffBits
    pha
    lda.b staffString
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FDA800,x
    sta.b staffWord
    sep #$20
    lda.b staffString
    rep #$20
    and.w #$00FF
    inc a
    asl a
    tax
    lda.l $FDA800,x
    sec
    sbc.b staffWord
    sta.b staffWord
    sep #$20
    stz.b staffLength
    ldy.w #$0000
MeasureStaffCharacter:
    lda [staffText],y
    cmp.b #$24
    bcs CountStaffCharacter
    iny
CountStaffCharacter:
    iny
    inc.b staffLength
    cpy.b staffWord
    bne MeasureStaffCharacter
    pla
    sta.b staffBits
    plx
    stx.b staffWord
    lda.b staffLength
    rts
CountStaffGlyphsEnd:
.ENDS

; Enable NMI at brightness one. Step both Mode 7 axes
; from 0020 to 0100 in increments of eight while fading in.
.BANK 43 SLOT 0
.ORG $EEED
.SECTION "RevealStaffCard" FORCE
RevealStaffCard:
    ldx.w #$0020
    stx.w wStaffScale
    lda.b #$81
    sta.l NMITIMEN
    lda.b #$01
    sta.l INIDISP
    sta.b staffLight
    lda.w wStaffScale
    sta.l M7A
    lda.w wStaffScaleHi
    sta.l M7A
    lda.w wStaffScale
    sta.l M7D
    lda.w wStaffScaleHi
    sta.l M7D
AnimateStaffScale:
    jsl.l WaitBattleFrame
    lda.b staffLight
    cmp.b #$0F
    beq AdvanceStaffScale
    inc a
    sta.b staffLight
AdvanceStaffScale:
    rep #$20
    lda.w wStaffScale
    clc
    adc.w #$0008
    sta.w wStaffScale
    cmp.w #$0100
    sep #$20
    bcc AnimateStaffScale
    ldx.w #$0100
    stx.w wStaffScale
    rtl
RevealStaffCardEnd:
.ENDS
