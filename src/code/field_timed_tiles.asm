; Read delay at twice the frame index. Synthesize the
; return to 9D30 and push the slot offset for the handler.
; Zero words in the directory correspond to setup-only jobs.
.BANK 63 SLOT 0
.ORG $9D01
.SECTION "DispatchTimedJob" FORCE
DispatchTimedJob:
    lda.b #$FF
    sta.b dpTimedBank
    lda.w wTimedSlotFrame,x
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.w wTimedSlotSequence,x
    sta.b dpTimedFrame
    sep #$20
    lda [dpTimedFrame]
    sta.w wTimedSlotDelay,x
    ldy.w #AdvanceTimedFrame-1                ; RTS adds one to this stacked word.
    phy
    phx
    lda.w wTimedSlotFlags,x
    dec a
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jmp (TimedJobHandlers,x)
DispatchTimedJobEnd:
.ENDS

; Handlers leave the final operand at 8D. FF following
; that byte wraps to frame zero.
.BANK 63 SLOT 0
.ORG $9D30
.SECTION "AdvanceTimedFrame" FORCE
AdvanceTimedFrame:
    rep #$20
    inc.b dpTimedFrame
    sep #$20
    inc.w wTimedSlotFrame,x
    lda [dpTimedFrame]
    cmp.b #$FF
    bne AdvanceTimedFrameAt12
    stz.w wTimedSlotFrame,x
AdvanceTimedFrameAt12:
    rts
AdvanceTimedFrameEnd:
.ENDS

; Draw a new delay before the same single-tile transfer.
.BANK 63 SLOT 0
.ORG $9D43
.SECTION "RandomizeTimedDelay" FORCE
RandomizeTimedDelay:
    lda.b #$0A
    sta.b $0D
    lda.b #$03
    sta.b $0C
    jsl.l RandomRangeLong
    plx
    sta.w wTimedSlotDelay,x
    phx
    bra SendTimedTile
RandomizeTimedDelayEnd:
.ENDS

; Queue one 32-byte tile through the 1400 list.
.BANK 63 SLOT 0
.ORG $9D56
.SECTION "SendTimedTile" FORCE
SendTimedTile:
    plx
    rep #$20
    lda.b dpQueue1400Cursor
    tay
    clc
    adc.w #$0006
    sta.b dpQueue1400Cursor
    inc.b dpTimedFrame
    lda [dpTimedFrame]
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc.w wTimedSlotBuffer,x
    sta.w $0003,y
    lda.w wTimedSlotBase,x
    asl a
    asl a
    asl a
    asl a
    sta.w $0001,y
    sep #$20
    lda.b #$20
    sta.w $0000,y
    lda.b #$00
    sta.w $0006,y
    lda.b #$7E
    sta.w $0005,y
    rts
SendTimedTileEnd:
.ENDS

; Isolated variant. Rotate one byte out of every two
; using XBA and a word shift. Send one tile.
.BANK 63 SLOT 0
.ORG $9D90
.SECTION "RotateTimedStripes" FORCE
RotateTimedStripes:
    plx
    rep #$20
    lda.w wTimedSlotBuffer,x
    sta.b dpTimedData
    sep #$20
    lda.b #$08
    sta.b dpTimedCount
RotateTimedStripesLoop0E:
    lda (dpTimedData)
    xba
    lda (dpTimedData)
    rep #$20
    lsr a
    sep #$20
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    inc.b dpTimedData
    sep #$20
    dec.b dpTimedCount
    bne RotateTimedStripesLoop0E
SendRotatedTile:
    rep #$20
    lda.b dpQueue1400Cursor
    tay
    clc
    adc.w #$0006
    sta.b dpQueue1400Cursor
    lda.w wTimedSlotBuffer,x
    sta.w $0003,y
    lda.w wTimedSlotBase,x
    asl a
    asl a
    asl a
    asl a
    sta.w $0001,y
    sep #$20
    lda.b #$20
    sta.w $0000,y
    lda.b #$00
    sta.w $0006,y
    lda.b #$7E
    sta.w $0005,y
    rts
RotateTimedStripesEnd:
.ENDS

; Queue each packed color and rotate only the destination
; bytes in the triples. The next byte is the terminator.
.BANK 63 SLOT 0
.ORG $9DE3
.SECTION "CycleTimedColors" FORCE
CycleTimedColors:
    plx
    phx
    rep #$20
    lda.w wTimedSlotBuffer,x
    sta.b dpTimedData
    sep #$20
    lda (dpTimedData)
    sta.b dpTimedCount
    rep #$20
    inc.b dpTimedData
    sep #$20
    ldx.b dpQueue1900Cursor
CycleTimedColorsLoop17:
    lda (dpTimedData)
    sta.b $00,x
    lda.b #$80
    sta.b $01,x
    rep #$20
    inc.b dpTimedData
    lda (dpTimedData)
    sta.b $02,x
    inc.b dpTimedData
    inc.b dpTimedData
    inx
    inx
    inx
    inx
    sep #$20
    dec.b dpTimedCount
    bne CycleTimedColorsLoop17
    rep #$20
    stz.b $00,x
    sep #$20
    stx.b dpQueue1900Cursor
    plx
    rep #$20
    lda.w wTimedSlotBuffer,x
    sta.b dpTimedData
    sep #$20
    lda (dpTimedData)
    dec a
    sta.b dpTimedCount
    rep #$20
    inc.b dpTimedData
    lda.b dpTimedData
    sta.b $93
    inc.b dpTimedData
    inc.b dpTimedData
    inc.b dpTimedData
    sep #$20
    ldy.w #$0000
    lda ($93)
    pha
CycleTimedColorsLoop62:
    lda (dpTimedData),y
    sta ($93),y
    iny
    iny
    iny
    dec.b dpTimedCount
    bne CycleTimedColorsLoop62
    pla
    sta ($93),y
    rts
CycleTimedColorsEnd:
.ENDS

; Isolated shift family sharing the queue tail at 9DB6.
.BANK 63 SLOT 0
.ORG $9E54
.SECTION "RotateTimedTileRight" FORCE
RotateTimedTileRight:
    plx
    rep #$20
    lda.w wTimedSlotBuffer,x
    sta.b dpTimedData
    sep #$20
    lda.b #$20
    sta.b dpTimedCount
RotateTimedTileRightLoop0E:
    lda (dpTimedData)
    xba
    lda (dpTimedData)
    rep #$20
    lsr a
    sep #$20
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    sep #$20
    dec.b dpTimedCount
    bne RotateTimedTileRightLoop0E
    jmp.w SendRotatedTile
RotateTimedTileRightEnd:
.ENDS

; Double the replicated byte and store its high half.
.BANK 63 SLOT 0
.ORG $9E7B
.SECTION "RotateTimedTileLeft" FORCE
RotateTimedTileLeft:
    plx
    rep #$20
    lda.w wTimedSlotBuffer,x
    sta.b dpTimedData
    sep #$20
    lda.b #$20
    sta.b dpTimedCount
RotateTimedTileLeftLoop0E:
    lda (dpTimedData)
    xba
    lda (dpTimedData)
    rep #$20
    asl a
    sep #$20
    xba
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    sep #$20
    dec.b dpTimedCount
    bne RotateTimedTileLeftLoop0E
    jmp.w SendRotatedTile
RotateTimedTileLeftEnd:
.ENDS

; Rotate two groups of eight words toward lower addresses.
.BANK 63 SLOT 0
.ORG $9EA3
.SECTION "RollTimedRowsUp" FORCE
RollTimedRowsUp:
    plx
    rep #$20
    lda.w wTimedSlotBuffer,x
    sta.b dpTimedData
    sep #$20
    lda.b #$02
    sta.b $95
    ldy.w #$0002
RollTimedRowsUpLoop11:
    rep #$20
    lda (dpTimedData)
    sta.b $93
    sep #$20
    lda.b #$07
    sta.b dpTimedCount
RollTimedRowsUpLoop1D:
    rep #$20
    lda (dpTimedData),y
    sta (dpTimedData)
    inc.b dpTimedData
    inc.b dpTimedData
    sep #$20
    dec.b dpTimedCount
    bne RollTimedRowsUpLoop1D
    rep #$20
    lda.b $93
    sta (dpTimedData)
    inc.b dpTimedData
    inc.b dpTimedData
    sep #$20
    dec.b $95
    bne RollTimedRowsUpLoop11
    jmp.w SendRotatedTile
RollTimedRowsUpEnd:
.ENDS

; Reverse the two rotations, starting at byte thirty.
.BANK 63 SLOT 0
.ORG $9EE3
.SECTION "RollTimedRowsDown" FORCE
RollTimedRowsDown:
    plx
    rep #$20
    lda.w wTimedSlotBuffer,x
    clc
    adc.w #$001E
    sta.b dpTimedData
    sep #$20
    lda.b #$02
    sta.b $95
    ldy.w #$0002
RollTimedRowsDownLoop15:
    rep #$20
    lda (dpTimedData)
    sta.b $93
    dec.b dpTimedData
    dec.b dpTimedData
    sep #$20
    lda.b #$07
    sta.b dpTimedCount
RollTimedRowsDownLoop25:
    rep #$20
    lda (dpTimedData)
    sta (dpTimedData),y
    dec.b dpTimedData
    dec.b dpTimedData
    sep #$20
    dec.b dpTimedCount
    bne RollTimedRowsDownLoop25
    rep #$20
    lda.b $93
    sta (dpTimedData),y
    sep #$20
    dec.b $95
    bne RollTimedRowsDownLoop15
    jmp.w SendRotatedTile
RollTimedRowsDownEnd:
.ENDS

; Queue size times sixteen bytes from a 32-byte frame offset.
.BANK 63 SLOT 0
.ORG $9F27
.SECTION "SendTimedHalf" FORCE
SendTimedHalf:
    plx
    rep #$20
    lda.b dpQueue0100Cursor
    tay
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    inc.b dpTimedFrame
    lda [dpTimedFrame]
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc.w wTimedSlotBuffer,x
    sta.w $0003,y
    lda.w wTimedSlotBase,x
    asl a
    asl a
    asl a
    asl a
    sta.w $0001,y
    lda.w wTimedSlotSize,x
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.w $0006,y
    sep #$20
    lda.b #$80
    sta.w $0000,y
    lda.b #$00
    sta.w $0008,y
    lda.b #$7E
    sta.w $0005,y
    rts
SendTimedHalfEnd:
.ENDS

; Queue the integer quotient of size by three in tile units.
.BANK 63 SLOT 0
.ORG $9F6E
.SECTION "SendTimedThird" FORCE
SendTimedThird:
    plx
    rep #$20
    lda.b dpQueue0100Cursor
    tay
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    inc.b dpTimedFrame
    lda [dpTimedFrame]
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc.w wTimedSlotBuffer,x
    sta.w $0003,y
    lda.w wTimedSlotBase,x
    asl a
    asl a
    asl a
    asl a
    sta.w $0001,y
    sep #$20
    lda.w wTimedSlotSize,x
    stz.b dpTimedData
SendTimedThirdLoop2F:
    sec
    sbc.b #$03
    bcc SendTimedThirdAt38
    inc.b dpTimedData
    bra SendTimedThirdLoop2F
SendTimedThirdAt38:
    lda.b dpTimedData
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0006,y
    sep #$20
    lda.b #$80
    sta.w $0000,y
    lda.b #$00
    sta.w $0008,y
    lda.b #$7E
    sta.w $0005,y
    rts
SendTimedThirdEnd:
.ENDS

; Restore X from the stack for a direct dispatch.
.BANK 63 SLOT 0
.ORG $9FC7
.SECTION "SendTimedPalette" FORCE
SendTimedPalette:
    plx
SendTimedPaletteEnd:
.ENDS

; Send sixteen colors. EC:A400 plus layout times 2000
; selects the set, then advance 32 bytes per palette.
.BANK 63 SLOT 0
.ORG $9FC8
.SECTION "QueueTimedPalette" FORCE
QueueTimedPalette:
    txy
    phx
    rep #$20
    inc.b dpTimedFrame
    sep #$20
    ldx.b dpQueue0100Cursor
    lda.w wTimedSlotBase,y
    sta.b $01,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$20
    sta.b $06,x
    stz.b $07,x
    lda.w wTimedSlotSize,y
    clc
    adc [dpTimedFrame]
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    pha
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
    sta.b $93
    pla
    clc
    adc.b $93
    sta.b $03,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    lda.b #$EC
    sta.b $05,x
    plx
    rts
QueueTimedPaletteEnd:
.ENDS

; Skip an extra frame index and pass the following byte
; to the field sound command.
.BANK 63 SLOT 0
.ORG $A01B
.SECTION "SendTimedCue" FORCE
SendTimedCue:
    plx
    inc.w wTimedSlotFrame,x
    rep #$20
    inc.b dpTimedFrame
    sep #$20
    lda [dpTimedFrame]
    jsl.l SendFieldCueLong
    rts
SendTimedCueEnd:
.ENDS

; Schedule the palette and expand its final eleven
; colors from EC into the working channel triples.
.BANK 63 SLOT 0
.ORG $A02C
.SECTION "ReloadTimedColors" FORCE
ReloadTimedColors:
    plx
    jsr.w QueueTimedPalette
    inc.w wTimedSlotFrame,x
    phx
    lda.w wTimedSlotSize,x
    clc
    adc [dpTimedFrame]
    rep #$20
    inc.b dpTimedFrame
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    pha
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
    sta.b $93
    pla
    clc
    adc.b $93
    clc
    adc.w #$000A
    sta.b $9C
    sep #$20
    lda.b #$EC
    sta.b $9E
    lda.b #$0B
    sta.b $98
    rep #$20
    lda.w wTimedSlotBuffer,x
    sta.b dpTimedData
    inc.b dpTimedData
    sep #$20
ReloadTimedColorsLoop4C:
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda [$9C]
    sta.b $99
    and.b #$1F
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    inc.b $9C
    sep #$20
    lda [$9C]
    sta.b $9A
    rep #$20
    inc.b $9C
    lda.b $99
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    and.b #$1F
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.b $9A
    and.b #$7C
    lsr a
    lsr a
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    lda.b $99
    sta (dpTimedData)
    inc.b dpTimedData
    inc.b dpTimedData
    sep #$20
    dec.b $98
    bne ReloadTimedColorsLoop4C
    plx
    rts
ReloadTimedColorsEnd:
.ENDS
