; Operand 80 reloads a palette and FE submits a cue.
; Otherwise increment on zero or decrement each component,
; clamping E0..FF to zero and 20..DF to 31 for output.
.BANK 63 SLOT 0
.ORG $A0C5
.SECTION "AdjustTimedChannels" FORCE
AdjustTimedChannels:
    plx
    phx
    rep #$20
    lda.w wTimedSlotBuffer,x
    sta.b dpTimedData
    inc.b dpTimedFrame
    sep #$20
    lda [dpTimedFrame]
    cmp.b #$80
    bne AdjustTimedChannelsAt19
    jmp.w ReloadTimedColors
AdjustTimedChannelsLoop16:
    jmp.w SendTimedCue
AdjustTimedChannelsAt19:
    cmp.b #$FE
    beq AdjustTimedChannelsLoop16
    lda [dpTimedFrame]
    sta.b $99
    lda (dpTimedData)
    sta.b dpTimedCount
    rep #$20
    inc.b dpTimedData
    sep #$20
    ldx.b dpQueue1900Cursor
AdjustTimedChannelsLoop2D:
    lda (dpTimedData)
    sta.b $00,x
    lda.b #$80
    sta.b $01,x
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.b $99
    beq AdjustTimedChannelsAt62
    lda (dpTimedData)
    dec a
    sta (dpTimedData)
    sta.b dpTimedRed
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    dec a
    sta (dpTimedData)
    sta.b dpTimedGreen
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    dec a
    sta (dpTimedData)
    sta.b dpTimedBlue
    bra AdjustTimedChannelsAt83
AdjustTimedChannelsAt62:
    lda (dpTimedData)
    inc a
    sta (dpTimedData)
    sta.b dpTimedRed
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    inc a
    sta (dpTimedData)
    sta.b dpTimedGreen
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    inc a
    sta (dpTimedData)
    sta.b dpTimedBlue
AdjustTimedChannelsAt83:
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.b dpTimedGreen
    cmp.b #$E0
    bcc AdjustTimedChannelsAt91
    lda.b #$00
AdjustTimedChannelsAt91:
    cmp.b #$20
    bcc AdjustTimedChannelsAt97
    lda.b #$1F
AdjustTimedChannelsAt97:
    rep #$20
    and.w #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b dpTimedOutput
    sep #$20
    lda.b dpTimedRed
    cmp.b #$E0
    bcc AdjustTimedChannelsAtAD
    lda.b #$00
AdjustTimedChannelsAtAD:
    cmp.b #$20
    bcc AdjustTimedChannelsAtB3
    lda.b #$1F
AdjustTimedChannelsAtB3:
    ora.b dpTimedOutput
    sta (dpTimedData)
    sta.b $02,x
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.b dpTimedBlue
    cmp.b #$E0
    bcc AdjustTimedChannelsAtC7
    lda.b #$00
AdjustTimedChannelsAtC7:
    cmp.b #$20
    bcc AdjustTimedChannelsAtCD
    lda.b #$1F
AdjustTimedChannelsAtCD:
    asl a
    asl a
    ora.b $A0
    sta (dpTimedData)
    sta.b $03,x
    rep #$20
    inc.b dpTimedData
    sep #$20
    inx
    inx
    inx
    inx
    dec.b dpTimedCount
    beq AdjustTimedChannelsAtE6
    jmp.w AdjustTimedChannelsLoop2D
AdjustTimedChannelsAtE6:
    rep #$20
    stz.b $00,x
    sep #$20
    stx.b dpQueue1900Cursor
    plx
    rts
AdjustTimedChannelsEnd:
.ENDS

; Queue one tile, then transform all 32 bytes in place
; through the E1:5526 substitution table.
.BANK 63 SLOT 0
.ORG $A1B5
.SECTION "ReflectTimedBits" FORCE
ReflectTimedBits:
    plx
    phx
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
    sta.b dpTimedData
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
    lda.b #$20
    sta.b $99
    lda.b #$00
    xba
ReflectTimedBitsLoop43:
    lda (dpTimedData)
    tax
    lda.l $E15526,x
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    sep #$20
    dec.b $99
    bne ReflectTimedBitsLoop43
    plx
    rts
ReflectTimedBitsEnd:
.ENDS

; Copy one quarter of the recorded count in 32-byte units.
.BANK 63 SLOT 0
.ORG $A20D
.SECTION "SendTimedQuarter" FORCE
SendTimedQuarter:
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
    lsr a
    lsr a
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
SendTimedQuarterEnd:
.ENDS

; The scroll gate is closed. Skip the upload.
.BANK 63 SLOT 0
.ORG $A25B
.SECTION "SkipTimedTextTile" FORCE
SkipTimedTextTile:
    sep #$20
    rts
SkipTimedTextTileEnd:
.ENDS

; Use 16-byte tiles in the upper character range.
.BANK 63 SLOT 0
.ORG $A25E
.SECTION "SendTimedTextThird" FORCE
SendTimedTextThird:
    plx
    rep #$20
    inc.b dpTimedFrame
    lda.w wBg3ScrollPending
    and.w #$00FF
    beq SkipTimedTextTile
    lda.b dpQueue0100Cursor
    tay
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    lda [dpTimedFrame]
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.w wTimedSlotBuffer,x
    sta.w $0003,y
    lda.w wTimedSlotBase,x
    sec
    sbc.w #$0280
    asl a
    asl a
    asl a
    clc
    adc.w #$3000
    sta.w $0001,y
    sep #$20
    lda.w wTimedSlotSize,x
    stz.b dpTimedData
SendTimedTextThirdLoop3F:
    sec
    sbc.b #$03
    bcc SendTimedTextThirdAt48
    inc.b dpTimedData
    bra SendTimedTextThirdLoop3F
SendTimedTextThirdAt48:
    lda.b dpTimedData
    rep #$20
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
SendTimedTextThirdEnd:
.ENDS

; Rotate each pair of corresponding bytes across two
; tiles. On seven ticks in eight, arrange a second return
; through A31D to cancel the frame increment.
.BANK 63 SLOT 0
.ORG $A2C6
.SECTION "ShiftTimedPairs" FORCE
ShiftTimedPairs:
    plx
    phx
    rep #$20
    lda.w wTimedSlotBuffer,x
    sta.b dpTimedData
    clc
    adc.w #$0020
    sta.b $93
    sep #$20
    lda.b #$06
    sta.b $95
ShiftTimedPairsLoop15:
    lda.b #$20
    sta.b dpTimedCount
ShiftTimedPairsLoop19:
    lda ($93)
    lsr a
    lda (dpTimedData)
    ror a
    sta (dpTimedData)
    lda ($93)
    ror a
    sta ($93)
    rep #$20
    inc.b dpTimedData
    inc.b $93
    sep #$20
    dec.b dpTimedCount
    bne ShiftTimedPairsLoop19
    rep #$20
    lda.b dpTimedData
    clc
    adc.w #$0020
    sta.b dpTimedData
    clc
    adc.w #$0020
    sta.b $93
    sep #$20
    dec.b $95
    bne ShiftTimedPairsLoop15
    lda.b dpVBlankCounter
    and.b #$07
    beq AdvanceTimedPair
    plx
    ldy.w #HoldTimedPair-1
    phy
    phx
    jmp.w SendTimedThird
ShiftTimedPairsEnd:
.ENDS

; Back up both the byte cursor and the frame index.
.BANK 63 SLOT 0
.ORG $A31D
.SECTION "HoldTimedPair" FORCE
HoldTimedPair:
    rep #$20
    dec.b dpTimedFrame
    dec.b dpTimedFrame
    sep #$20
    dec.w wTimedSlotFrame,x
    rts
HoldTimedPairEnd:
.ENDS

; Use the normal frame update every eighth tick.
.BANK 63 SLOT 0
.ORG $A329
.SECTION "AdvanceTimedPair" FORCE
AdvanceTimedPair:
    jmp.w SendTimedThird
AdvanceTimedPairEnd:
.ENDS

; Rotate destinations starting at entry seven on even
; ticks. Test the frame mask before changing the channels.
.BANK 63 SLOT 0
.ORG $A32C
.SECTION "CycleTimedTail" FORCE
CycleTimedTail:
    plx
    phx
    lda.b #$01
    sta.w wTimedSlotDelay,x
    rep #$20
    lda.w wTimedSlotBuffer,x
    sta.b dpTimedData
    sep #$20
    ldy.w #$0001
    lda [dpTimedFrame],y
    cmp.b #$FE
    bne CycleTimedTailAt1C
    jmp.w SendTimedCue
CycleTimedTailAt1C:
    lda [dpTimedFrame],y
    sta.b $99
    lda.b dpVBlankCounter
    and.b #$01
    bne TestTimedColorFrame
    lda (dpTimedData)
    dec a
    sec
    sbc.b #$07
    sta.b dpTimedCount
    ldy.w #$002B
    lda (dpTimedData),y
    sta.b dpTimedRed
    rep #$20
    lda.b dpTimedData
    clc
    adc.w #$0006
    sta.b dpTimedOutput
    sep #$20
CycleTimedTailLoop41:
    lda (dpTimedOutput),y
    sta (dpTimedData),y
    rep #$20
    tya
    clc
    adc.w #$0006
    tay
    sep #$20
    dec.b dpTimedCount
    bne CycleTimedTailLoop41
    lda.b dpTimedRed
    sta (dpTimedData),y
CycleTimedTailEnd:
.ENDS

; When masked out, queue existing words and discard the
; synthetic return. Otherwise adjust and repack.
.BANK 63 SLOT 0
.ORG $A383
.SECTION "TestTimedColorFrame" FORCE
TestTimedColorFrame:
    lda [dpTimedFrame]
    and.b dpVBlankCounter
    beq ChangeTimedBrightness
    lda (dpTimedData)
    sta.b dpTimedCount
    ldx.b dpQueue1900Cursor
    ldy.w #$0001
TestTimedColorFrameLoop0F:
    lda (dpTimedData),y
    sta.b $00,x
    lda.b #$80
    sta.b $01,x
    rep #$20
    iny
    iny
    iny
    iny
    lda (dpTimedData),y
    sta.b $02,x
    iny
    iny
    txa
    clc
    adc.w #$0004
    tax
    sep #$20
    dec.b dpTimedCount
    bne TestTimedColorFrameLoop0F
    rep #$20
    stz.b $00,x
    sep #$20
    stx.b dpQueue1900Cursor
    plx
    ply
    rts
TestTimedColorFrameEnd:
.ENDS

; Signed-negative values clamp to zero here. Retain the
; unclamped channel bytes for the next pass.
.BANK 63 SLOT 0
.ORG $A3BD
.SECTION "ChangeTimedBrightness" FORCE
ChangeTimedBrightness:
    rep #$20
    inc.b dpTimedFrame
    sep #$20
    lda (dpTimedData)
    sta.b dpTimedCount
    rep #$20
    inc.b dpTimedData
    sep #$20
    ldx.b dpQueue1900Cursor
ChangeTimedBrightnessLoop12:
    lda (dpTimedData)
    sta.b $00,x
    lda.b #$80
    sta.b $01,x
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.b $99
    beq ChangeTimedBrightnessAt47
    lda (dpTimedData)
    dec a
    sta (dpTimedData)
    sta.b dpTimedRed
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    dec a
    sta (dpTimedData)
    sta.b dpTimedGreen
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    dec a
    sta (dpTimedData)
    sta.b dpTimedBlue
    bra ChangeTimedBrightnessAt68
ChangeTimedBrightnessAt47:
    lda (dpTimedData)
    inc a
    sta (dpTimedData)
    sta.b dpTimedRed
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    inc a
    sta (dpTimedData)
    sta.b dpTimedGreen
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    inc a
    sta (dpTimedData)
    sta.b dpTimedBlue
ChangeTimedBrightnessAt68:
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.b dpTimedGreen
    bpl ChangeTimedBrightnessAt74
    lda.b #$00
ChangeTimedBrightnessAt74:
    cmp.b #$20
    bcc ChangeTimedBrightnessAt7A
    lda.b #$1F
ChangeTimedBrightnessAt7A:
    rep #$20
    and.w #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b dpTimedOutput
    sep #$20
    lda.b dpTimedRed
    bpl ChangeTimedBrightnessAt8E
    lda.b #$00
ChangeTimedBrightnessAt8E:
    cmp.b #$20
    bcc ChangeTimedBrightnessAt94
    lda.b #$1F
ChangeTimedBrightnessAt94:
    ora.b dpTimedOutput
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.b dpTimedBlue
    bpl ChangeTimedBrightnessAtA4
    lda.b #$00
ChangeTimedBrightnessAtA4:
    cmp.b #$20
    bcc ChangeTimedBrightnessAtAA
    lda.b #$1F
ChangeTimedBrightnessAtAA:
    asl a
    asl a
    ora.b $A0
    sta (dpTimedData)
    rep #$20
    dec.b dpTimedData
    lda (dpTimedData)
    sta.b $02,x
    inc.b dpTimedData
    inc.b dpTimedData
    txa
    clc
    adc.w #$0004
    tax
    sep #$20
    dec.b dpTimedCount
    beq ChangeTimedBrightnessAtCB
    jmp.w ChangeTimedBrightnessLoop12
ChangeTimedBrightnessAtCB:
    rep #$20
    stz.b $00,x
    sep #$20
    stx.b dpQueue1900Cursor
    plx
    rts
ChangeTimedBrightnessEnd:
.ENDS

; Same frame gate, rotating destinations from entry zero.
.BANK 63 SLOT 0
.ORG $A492
.SECTION "CycleAllTimedColors" FORCE
CycleAllTimedColors:
    plx
    phx
    lda.b #$01
    sta.w wTimedSlotDelay,x
    rep #$20
    lda.w wTimedSlotBuffer,x
    sta.b dpTimedData
    sep #$20
    ldy.w #$0001
    lda [dpTimedFrame],y
    cmp.b #$FE
    bne CycleAllTimedColorsAt1C
    jmp.w SendTimedCue
CycleAllTimedColorsAt1C:
    lda [dpTimedFrame],y
    sta.b $99
    lda.b dpVBlankCounter
    and.b #$01
    bne CycleAllTimedColorsAt54
    lda (dpTimedData)
    dec a
    sta.b dpTimedCount
    ldy.w #$0001
    lda (dpTimedData),y
    sta.b dpTimedRed
    rep #$20
    lda.b dpTimedData
    clc
    adc.w #$0006
    sta.b dpTimedOutput
    sep #$20
CycleAllTimedColorsLoop3E:
    lda (dpTimedOutput),y
    sta (dpTimedData),y
    rep #$20
    tya
    clc
    adc.w #$0006
    tay
    sep #$20
    dec.b dpTimedCount
    bne CycleAllTimedColorsLoop3E
    lda.b dpTimedRed
    sta (dpTimedData),y
CycleAllTimedColorsAt54:
    jmp.w TestTimedColorFrame
CycleAllTimedColorsEnd:
.ENDS

; No transfer while the scroll byte is zero.
.BANK 63 SLOT 0
.ORG $A4E9
.SECTION "SkipTimedTextPair" FORCE
SkipTimedTextPair:
    sep #$20
    rts
SkipTimedTextPairEnd:
.ENDS

; Copy half the count at sixteen bytes per tile.
.BANK 63 SLOT 0
.ORG $A4EC
.SECTION "SendTimedTextHalf" FORCE
SendTimedTextHalf:
    plx
    rep #$20
    inc.b dpTimedFrame
    lda.w wBg3ScrollPending
    and.w #$00FF
    beq SkipTimedTextPair
    lda.b dpQueue0100Cursor
    tay
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    lda [dpTimedFrame]
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.w wTimedSlotBuffer,x
    sta.w $0003,y
    lda.w wTimedSlotBase,x
    sec
    sbc.w #$0280
    asl a
    asl a
    asl a
    clc
    adc.w #$3000
    sta.w $0001,y
    sep #$20
    lda.w wTimedSlotSize,x
    lsr a
    rep #$20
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
SendTimedTextHalfEnd:
.ENDS

; Use a six-frame divisor and 32-byte tiles.
.BANK 63 SLOT 0
.ORG $A548
.SECTION "SendTimedSixth" FORCE
SendTimedSixth:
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
SendTimedSixthLoop2F:
    sec
    sbc.b #$06
    bcc SendTimedSixthAt38
    inc.b dpTimedData
    bra SendTimedSixthLoop2F
SendTimedSixthAt38:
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
SendTimedSixthEnd:
.ENDS

; Find AD among object palettes and alternate two sources
; at EC:8000 by bit one of the frame counter.
.BANK 63 SLOT 0
.ORG $A5A1
.SECTION "FlashObjectPalette" FORCE
FlashObjectPalette:
    rep #$20
    inc.b dpTimedFrame
    sep #$20
    lda.w wObjectPaletteCount
    sta.b dpTimedData
    ldy.w #$0000
FlashObjectPaletteLoop0E:
    lda.w wObjectPalettes,y
    cmp.b #$AD
    beq FlashObjectPaletteAt1C
    iny
    dec.b dpTimedData
    bne FlashObjectPaletteLoop0E
    plx
    rts
FlashObjectPaletteAt1C:
    tya
    clc
    adc.b #$08
    asl a
    asl a
    asl a
    asl a
    sta.b dpTimedData
    ldx.b dpQueue0100Cursor
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b dpTimedData
    sta.b $01,x
    lda.b #$EC
    sta.b $05,x
    rep #$20
    lda.b dpVBlankCounter
    and.w #$0002
    lsr a
    clc
    adc.w #$00AD
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc.w #$8000
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    plx
    rts
FlashObjectPaletteEnd:
.ENDS
