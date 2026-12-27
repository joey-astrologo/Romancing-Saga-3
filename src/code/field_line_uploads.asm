; Set both layer flags and fill 32 pairs with the primary
; origin. Upload to BG3, select mode 2 and set line mode 4.
.BANK 0 SLOT 0
.ORG $FC48
.SECTION "SetVerticalLineOffsets" FORCE
SetVerticalLineOffsets:
    jsl.l WaitForVBlank
    rep #$20
    lda.w wScrollPositions
    clc
    adc.w #$000C
    sta.b $8D
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    sta.b $90
    ldx.w #$0000
SetVerticalLineOffsetsLoop1B:
    lda.b $8D
    and.w #$03FF
    ora.w #$6000
    sta.w wLineX,x
    lda.b $90
    and.w #$03FF
    ora.w #$6000
    sta.w wLineY,x
    inx
    inx
    cpx.w #$0040
    bne SetVerticalLineOffsetsLoop1B
    sep #$20
    jsr.w UploadLineOffsets
    jsl.l WaitForVBlank
    lda.b #$00
    sta.l BG3HOFS
    sta.l BG3HOFS
    sta.l BG3VOFS
    sta.l BG3VOFS
    lda.b #$A0
    sta.l CGWSEL
    lda.b #$03
    sta.l W34SEL
    lda.b #$EE
    sta.l WOBJSEL
    lda.b #$0A
    sta.l BGMODE
    lda.b #$04
    sta.w wFieldLineMode
    rts
SetVerticalLineOffsetsEnd:
.ENDS

; Cross-bank entry for the single-layer variation.
.BANK 0 SLOT 0
.ORG $FCB9
.SECTION "SetTwoAxisLinesLong" FORCE
SetTwoAxisLinesLong:
    jsr.w SetTwoAxisLineOffsets
    rtl
SetTwoAxisLinesLongEnd:
.ENDS

; Set only flag 2000. Select line mode 9 after upload.
.BANK 0 SLOT 0
.ORG $FCBD
.SECTION "SetTwoAxisLineOffsets" FORCE
SetTwoAxisLineOffsets:
    jsl.l WaitForVBlank
    rep #$20
    lda.w wScrollPositions
    clc
    adc.w #$000C
    sta.b $8D
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    sta.b $90
    ldx.w #$0000
SetTwoAxisLineOffsetsLoop1B:
    lda.b $8D
    and.w #$03FF
    ora.w #$2000
    sta.w wLineX,x
    lda.b $90
    and.w #$03FF
    ora.w #$2000
    sta.w wLineY,x
    inx
    inx
    cpx.w #$0040
    bne SetTwoAxisLineOffsetsLoop1B
    sep #$20
    jsr.w UploadLineOffsets
    jsl.l WaitForVBlank
    lda.b #$00
    sta.l BG3HOFS
    sta.l BG3HOFS
    sta.l BG3VOFS
    sta.l BG3VOFS
    lda.b #$0A
    sta.l BGMODE
    lda.b #$09
    sta.w wFieldLineMode
    rts
SetTwoAxisLineOffsetsEnd:
.ENDS

; Queue 0080 bytes from the contiguous X and Y arrays to
; VRAM 2800. The cursor points to the next eight-byte slot.
.BANK 0 SLOT 0
.ORG $FD1C
.SECTION "UploadLineOffsets" FORCE
UploadLineOffsets:
    rep #$20
    ldx.b dpQueue0100Cursor
    lda.w #$2800
    sta.b $01,x
    lda.w #$D6FB
    sta.b $03,x
    lda.w #$0080
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rts
UploadLineOffsetsEnd:
.ENDS

; Restore BG mode 1, color window and both X latches.
.BANK 0 SLOT 0
.ORG $FD43
.SECTION "ClearLineOffsets" FORCE
ClearLineOffsets:
    jsl.l WaitForVBlank
    lda.b #$09
    sta.l BGMODE
    lda.w wColorWindow
    sta.l CGWSEL
    stz.w wFieldLineMode
    rep #$20
    lda.w wScrollPositions
    clc
    adc.w #$000C
    sep #$20
    sta.l BG1HOFS
    xba
    sta.l BG1HOFS
    rep #$20
    lda.w wScrollPositions
    clc
    adc.w #$000C
    sep #$20
    sta.l BG2HOFS
    xba
    sta.l BG2HOFS
    rts
ClearLineOffsetsEnd:
.ENDS

; Configure two runs of 100 and 124 fixed color bytes at
; BB25. Switch to line mode 6 after the first refresh.
.BANK 0 SLOT 0
.ORG $FD80
.SECTION "StartColorLines" FORCE
StartColorLines:
    lda.b #$E4
    sta.w wLineColorTable
    lda.b #$FC
    sta.w $BE28
    lda.b #$00
    sta.w $BE2B
    rep #$20
    lda.w #$BB25
    sta.w $BE26
    lda.w #$BB89
    sta.w $BE29
    sep #$20
    jsr.w TickColorLines
    lda.b #$06
    sta.w wFieldLineMode
    rts
StartColorLinesEnd:
.ENDS

; Offset the 16-phase wave by the frame counter. Add the
; signed phase byte, clamp each intensity to 0..31, enable
; all three components and submit on indirect channel 0.
.BANK 0 SLOT 0
.ORG $FDA8
.SECTION "TickColorLines" FORCE
TickColorLines:
    lda.w $0014
    rep #$20
    and.w #$000F
    tax
    sep #$20
    ldy.w #$0000
TickColorLinesLoop0E:
    lda.l FixedColorWave,x
    clc
    adc.w wEffectPosition
    cmp.b #$80
    bcs TickColorLinesAt22
    cmp.b #$20
    bcc TickColorLinesAt24
    lda.b #$1F
    bra TickColorLinesAt24
TickColorLinesAt22:
    lda.b #$00
TickColorLinesAt24:
    ora.b #$E0
    sta.w wLineColors,y
    inx
    cpx.w #$0010
    bne TickColorLinesAt32
    ldx.w #$0000
TickColorLinesAt32:
    iny
    cpy.w #$00E0
    bne TickColorLinesLoop0E
    lda.b #$01
    trb.b dpPendingHdma
    lda.b #$40
    sta.l DMAP0
    lda.b #$32
    sta.l BBAD0
    rep #$20
    lda.w #$BE25
    sta.l A1TL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    sta.l DASB0
    lda.b #$01
    tsb.b dpPendingHdma
    rts
TickColorLinesEnd:
.ENDS

; Stage two EC palettes at CB9F and CBBF and queue them
; at CGRAM 30 and 70. Initialize the rotating color index.
.BANK 0 SLOT 0
.ORG $FE0A
.SECTION "LoadWarpColors" FORCE
LoadWarpColors:
    ldx.w #$CB9F
    stx.b $93
    ldx.w #$1FC0
    lda.b #$10
    sta.b $8D
LoadWarpColorsLoop0C:
    rep #$20
    lda.l $ECC400,x
    sta ($93)
    inc.b $93
    inc.b $93
    sep #$20
    inx
    inx
    dec.b $8D
    bne LoadWarpColorsLoop0C
    ldx.w #$1FE0
    lda.b #$10
    sta.b $8D
LoadWarpColorsLoop27:
    rep #$20
    lda.l $ECC400,x
    sta ($93)
    inc.b $93
    inc.b $93
    sep #$20
    inx
    inx
    dec.b $8D
    bne LoadWarpColorsLoop27
    ldx.b dpQueue0100Cursor
    lda.b #$40
    sta.b $00,x
    sta.b $08,x
    stz.b $10,x
    lda.b #$7E
    sta.b $05,x
    sta.b $0D,x
    rep #$20
    lda.w #$0030
    sta.b $01,x
    lda.w #$0070
    sta.b $09,x
    lda.w #$CB9F
    sta.b $03,x
    lda.w #$CBBF
    sta.b $0B,x
    lda.w #$0020
    sta.b $06,x
    sta.b $0E,x
    txa
    clc
    adc.w #$0010
    sta.b dpQueue0100Cursor
    sep #$20
    lda.b #$31
    sta.w wLineColorCursor
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    rts
LoadWarpColorsEnd:
.ENDS

; Write fourteen colors from CBA1 to the 1900 queue.
; Wrap within 31..3E and advance the initial index by one.
.BANK 0 SLOT 0
.ORG $FE88
.SECTION "RotateWarpColors" FORCE
RotateWarpColors:
    lda.w wLineColorCursor
    sta.b $90
    ldx.b dpQueue1900Cursor
    ldy.w #$CBA1
RotateWarpColorsLoop0A:
    lda.b $90
    sta.b $00,x
    lda.b #$80
    sta.b $01,x
    rep #$20
    lda.w $0000,y
    sta.b $02,x
    inx
    inx
    inx
    inx
    sep #$20
    inc.b $90
    lda.b $90
    cmp.b #$3F
    bne RotateWarpColorsAt2B
    lda.b #$31
    sta.b $90
RotateWarpColorsAt2B:
    iny
    iny
    cpy.w #$CBBD
    bne RotateWarpColorsLoop0A
    rep #$20
    stz.b $00,x
    sep #$20
    stx.b dpQueue1900Cursor
    lda.w wLineColorCursor
    inc a
    cmp.b #$3F
    bcc RotateWarpColorsAt44
    lda.b #$31
RotateWarpColorsAt44:
    sta.w wLineColorCursor
    rts
RotateWarpColorsEnd:
.ENDS
