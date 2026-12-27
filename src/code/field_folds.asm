; Mode 2. Offset adjacent columns in opposite directions
; with an eight-pixel step, then restore Mode 1 and both Y latches.
.BANK 63 SLOT 0
.ORG $7328
.SECTION "SplitFieldColumns" FORCE
SplitFieldColumns:
    jsl.l WaitForVBlank
    jsr.w SeedColumnOffsets
    jsr.w QueueColumnOffsets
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
    rep #$20
    lda.w #$0000
SplitFieldColumnsLoop3D:
    pha
    sta.b dpFoldDistance
    sep #$20
    lda.b #$D8
    sec
    sbc.b dpFoldDistance
    lsr a
    lsr a
    lsr a
    cmp.b #$0F
    bcs SplitFieldColumnsAt5E
    sta.b dpDisplayControl
    cmp.b #$00
    bne SplitFieldColumnsAt5A
    jsl.l BlackBackdropLong
    lda.b #$01
SplitFieldColumnsAt5A:
    sta.l INIDISP
SplitFieldColumnsAt5E:
    rep #$20
    ldx.w #$0000
SplitFieldColumnsLoop63:
    lda.w wScrollPositions
    clc
    adc.w #$000C
    and.w #$03FF
    ora.w #$6000
    sta.w wLineX,x
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    clc
    adc.b dpFoldDistance
    and.w #$03FF
    ora.w #$6000
    sta.w wLineY,x
    lda.w wScrollPositions
    clc
    adc.w #$000C
    and.w #$03FF
    ora.w #$6000
    sta.w $D6FD,x
    lda.b dpFoldDistance
    eor.w #$FFFF
    inc a
    clc
    adc.w wScrollPrimaryY
    clc
    adc.w #$000C
    and.w #$03FF
    ora.w #$6000
    sta.w $D73D,x
    inx
    inx
    inx
    inx
    cpx.w #$0040
    bne SplitFieldColumnsLoop63
    sep #$20
    jsr.w QueueColumnOffsets
    jsl.l WaitForVBlank
    rep #$20
    lda.b dpFoldDistance
    eor.w #$FFFF
    inc a
    clc
    adc.w wScrollPrimaryY
    clc
    adc.w #$000C
    sep #$20
    sta.l BG1VOFS
    xba
    sta.l BG1VOFS
    rep #$20
    lda.b dpFoldDistance
    eor.w #$FFFF
    inc a
    clc
    adc.w wScrollPlaneY
    clc
    adc.w #$000C
    sep #$20
    sta.l BG2VOFS
    xba
    sta.l BG2VOFS
    rep #$20
    pla
    clc
    adc.w #$0008
    cmp.w #$00E0
    beq SplitFieldColumnsAt104
    jmp.w SplitFieldColumnsLoop3D
SplitFieldColumnsAt104:
    sep #$20
    lda.b #$09
    sta.l BGMODE
    lda.w wColorWindow
    sta.l CGWSEL
    rep #$20
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    sep #$20
    sta.l BG1VOFS
    xba
    sta.l BG1VOFS
    rep #$20
    lda.w wScrollPlaneY
    clc
    adc.w #$000C
    sep #$20
    sta.l BG2VOFS
    xba
    sta.l BG2VOFS
    rtl
SplitFieldColumnsEnd:
.ENDS

; Offset 32 columns with the repeating 16-word curve
; at 7464. The horizontal component advances at half speed.
.BANK 63 SLOT 0
.ORG $74A4
.SECTION "WaveFieldColumns" FORCE
WaveFieldColumns:
    jsl.l WaitForVBlank
    stz.w wFieldLineMode
    jsr.w RepeatLineRun
    jsr.w SeedColumnOffsets
    jsr.w QueueColumnOffsets
    jsr.w WaveFieldLines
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
    rep #$20
    lda.w #$0000
WaveFieldColumnsLoop46:
    pha
    sta.b dpFoldDistance
    sep #$20
    lda.b #$40
    sec
    sbc.b dpFoldDistance
    lsr a
    lsr a
    cmp.b #$0F
    bcs WaveFieldColumnsAt66
    sta.b dpDisplayControl
    cmp.b #$00
    bne WaveFieldColumnsAt62
    jsl.l BlackBackdropLong
    lda.b #$01
WaveFieldColumnsAt62:
    sta.l INIDISP
WaveFieldColumnsAt66:
    rep #$20
    lda.b dpFoldDistance
    lsr a
    inc a
    and.w #$000F
    asl a
    tax
    ldy.w #$0000
WaveFieldColumnsLoop74:
    lda.w wScrollPositions
    clc
    adc.w #$000C
    and.w #$03FF
    ora.w #$6000
    sta.w wLineX,y
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    clc
    adc.l $FF7464,x
    and.w #$03FF
    ora.w #$6000
    sta.w wLineY,y
    inx
    inx
    cpx.w #$0020
    bne WaveFieldColumnsAtA3
    ldx.w #$0000
WaveFieldColumnsAtA3:
    iny
    iny
    cpy.w #$0040
    bne WaveFieldColumnsLoop74
    sep #$20
    jsr.w QueueColumnOffsets
    jsr.w WaveFieldLines
    jsl.l WaitForVBlank
    rep #$20
    lda.b dpFoldDistance
    lsr a
    and.w #$000F
    asl a
    tax
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    clc
    adc.l $FF7464,x
    sep #$20
    sta.l BG1VOFS
    xba
    sta.l BG1VOFS
    rep #$20
    lda.w wScrollPlaneY
    clc
    adc.w #$000C
    clc
    adc.l $FF7464,x
    sep #$20
    sta.l BG2VOFS
    xba
    sta.l BG2VOFS
    rep #$20
    pla
    inc a
    cmp.w #$0040
    beq WaveFieldColumnsAtFC
    jmp.w WaveFieldColumnsLoop46
WaveFieldColumnsAtFC:
    sep #$20
    lda.b #$09
    sta.l BGMODE
    lda.w wColorWindow
    sta.l CGWSEL
    rep #$20
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    sep #$20
    sta.l BG1VOFS
    xba
    sta.l BG1VOFS
    rep #$20
    lda.w wScrollPlaneY
    clc
    adc.w #$000C
    sep #$20
    sta.l BG2VOFS
    xba
    sta.l BG2VOFS
    rtl
WaveFieldColumnsEnd:
.ENDS

; Fill both rows with the scroll origins plus twelve.
; Both layers participate via the two high enable bits.
.BANK 63 SLOT 0
.ORG $75D8
.SECTION "SeedColumnOffsets" FORCE
SeedColumnOffsets:
    rep #$20
    lda.w wScrollPositions
    clc
    adc.w #$000C
    sta.b dpFoldDistance
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    sta.b $90
    ldx.w #$0000
SeedColumnOffsetsLoop17:
    lda.b dpFoldDistance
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
    bne SeedColumnOffsetsLoop17
    sep #$20
    rts
SeedColumnOffsetsEnd:
.ENDS

; Rotate sixteen horizontal samples from FF:7484.
; Channels three and four drive BG1HOFS and BG2HOFS.
.BANK 63 SLOT 0
.ORG $760F
.SECTION "WaveFieldLines" FORCE
WaveFieldLines:
    lda.b dpFoldDistance
    lsr a
    lsr a
    rep #$20
    and.w #$000F
    asl a
    tax
    ldy.w #$0000
WaveFieldLinesLoop0E:
    lda.w wScrollPositions
    clc
    adc.w #$000C
    clc
    adc.l $FF7484,x
    sta.w wLineValuesA,y
    inx
    inx
    cpx.w #$0020
    bne WaveFieldLinesAt27
    ldx.w #$0000
WaveFieldLinesAt27:
    iny
    iny
    cpy.w #$0020
    bne WaveFieldLinesLoop0E
    sep #$20
    lda.b #$18
    trb.b dpPendingHdma
    lda.b #$42
    sta.l DMAP3
    sta.l $004340
    lda.b #$0D
    sta.l BBAD3
    lda.b #$0F
    sta.l $004341
    rep #$20
    lda.w #$D780
    sta.l A1TL3
    sta.l $004342
    sep #$20
    lda.b #$7E
    sta.l A1B3
    sta.l DASB3
    sta.l $004344
    sta.l $004347
    lda.b #$18
    tsb.b dpPendingHdma
    rts
WaveFieldLinesEnd:
.ENDS

; Send 32 X words followed by 32 Y words to VRAM 2800.
.BANK 63 SLOT 0
.ORG $767F
.SECTION "QueueColumnOffsets" FORCE
QueueColumnOffsets:
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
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
    rts
QueueColumnOffsetsEnd:
.ENDS

; Alternate opposite window bounds for successive lines
; and offset even and odd rows in opposite directions.
.BANK 63 SLOT 0
.ORG $76A6
.SECTION "SplitFieldLines" FORCE
SplitFieldLines:
    jsl.l WaitForVBlank
    lda.b #$A0
    sta.l CGWSEL
    lda.b #$03
    sta.l W34SEL
    lda.b #$EE
    sta.l WOBJSEL
    stz.w wFieldLineMode
    jsr.w RepeatLineRun
    rep #$20
    lda.w #$00FF
    ldx.w #$0000
SplitFieldLinesLoop24:
    sta.w wWordScanlines,x
    inx
    inx
    cpx.w #$01C0
    bne SplitFieldLinesLoop24
    lda.w #$0001
SplitFieldLinesLoop31:
    pha
    sep #$20
    lsr a
    lsr a
    lsr a
    lsr a
    beq SplitFieldLinesAt43
    sta.b dpFoldDistance
    lda.b #$10
    sec
    sbc.b dpFoldDistance
    sta.b dpDisplayControl
SplitFieldLinesAt43:
    rep #$20
    pla
    pha
    xba
    sta.b dpFoldDistance
    lda.w #$FF00
    sec
    sbc.b dpFoldDistance
    xba
    ora.w #$FF00
    sta.b $90
    lda.w #$00FF
    ldx.w #$0000
SplitFieldLinesLoop5C:
    lda.b dpFoldDistance
    sta.w wWordScanlines,x
    inx
    inx
    lda.b $90
    sta.w wWordScanlines,x
    inx
    inx
    cpx.w #$01C0
    bne SplitFieldLinesLoop5C
    lda.b dpFoldDistance
    xba
    sta.b dpFoldDistance
    ldx.w #$0000
SplitFieldLinesLoop77:
    lda.w wScrollPositions
    clc
    adc.w #$000C
    sec
    sbc.b dpFoldDistance
    sta.w wLineValuesA,x
    inx
    inx
    lda.w wScrollPositions
    clc
    adc.w #$000C
    clc
    adc.b dpFoldDistance
    sta.w wLineValuesA,x
    inx
    inx
    cpx.w #$0020
    bne SplitFieldLinesLoop77
    sep #$20
    jsr.w EnableHorizontalRuns
    jsl.l EnableFieldWindowLong
    jsl.l WaitForVBlank
    rep #$20
    pla
    clc
    adc.w #$000A
    cmp.w #$0100
    bcs SplitFieldLinesAtB6
    jmp.w SplitFieldLinesLoop31
SplitFieldLinesAtB6:
    sep #$20
    stz.b dpDisplayControl
    jsl.l BlackBackdropLong
    lda.w wColorWindow
    sta.l CGWSEL
    jsl.l InitializeWordLinesLong
    rtl
SplitFieldLinesEnd:
.ENDS

; Close eight lines at each end per update. Hide the
; covered lines with the inverted window word FF00.
.BANK 63 SLOT 0
.ORG $7770
.SECTION "FoldFieldVertically" FORCE
FoldFieldVertically:
    jsl.l WaitForVBlank
    lda.b #$A0
    sta.l CGWSEL
    lda.b #$03
    sta.l W34SEL
    lda.b #$EE
    sta.l WOBJSEL
    stz.w wFieldLineMode
    lda.b #$E4
    sta.w wLineRunsA
    lda.b #$FC
    sta.w $D783
    sta.w $D786
    inx
    rep #$20
    lda.w #$BB25
    sta.w $D781
    lda.w #$BBED
    sta.w $D784
    sep #$20
    rep #$20
    lda.w #$00FF
    ldx.w #$0000
FoldFieldVerticallyLoop3F:
    sta.w wWordScanlines,x
    inx
    inx
    cpx.w #$01C0
    bne FoldFieldVerticallyLoop3F
    lda.w #$0001
FoldFieldVerticallyLoop4C:
    pha
    sep #$20
    lsr a
    lsr a
    lsr a
    beq FoldFieldVerticallyAt5D
    sta.b dpFoldDistance
    lda.b #$10
    sec
    sbc.b dpFoldDistance
    sta.b dpDisplayControl
FoldFieldVerticallyAt5D:
    rep #$20
    pla
    pha
    sta.b dpFoldDistance
    sta.b $90
    ldx.w #$0000
FoldFieldVerticallyLoop68:
    lda.w #$FF00
    sta.w wWordScanlines,x
    inx
    inx
    dec.b $90
    bne FoldFieldVerticallyLoop68
    lda.b dpFoldDistance
    sta.b $90
    ldx.w #$01BE
FoldFieldVerticallyLoop7B:
    lda.w #$FF00
    sta.w wWordScanlines,x
    dex
    dex
    dec.b $90
    bne FoldFieldVerticallyLoop7B
    sep #$20
    jsr.w BuildFoldOffsets
    jsl.l EnableFieldWindowLong
    jsl.l WaitForVBlank
    rep #$20
    pla
    clc
    adc.w #$0008
    cmp.w #$0070
    bcs FoldFieldVerticallyAtA3
    jmp.w FoldFieldVerticallyLoop4C
FoldFieldVerticallyAtA3:
    sep #$20
    stz.b dpDisplayControl
    jsl.l BlackBackdropLong
    lda.w wColorWindow
    sta.l CGWSEL
    jsl.l InitializeWordLinesLong
    rtl
FoldFieldVerticallyEnd:
.ENDS

; Divide 112 by the current distance. Step the first
; half down and the second up at that period, then apply
; each word to both BG1VOFS and BG2VOFS.
.BANK 63 SLOT 0
.ORG $7827
.SECTION "BuildFoldOffsets" FORCE
BuildFoldOffsets:
    lda.b #$70
    sta.l WRDIVL
    lda.b #$00
    sta.l WRDIVH
    lda.b dpFoldDistance
    sta.l WRDIVB
    lda.b dpFoldDistance
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.w #$0000
    sta.b dpFoldTicks
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    sec
    sbc.b dpFoldDistance
    sta.b dpFoldY
    sep #$20
    lda.l $004214
    sta.b dpFoldPeriod
    stz.b $91
    rep #$20
BuildFoldOffsetsLoop38:
    lda.b dpFoldY
    sta.w wFoldTable,x
    inc.b dpFoldTicks
    lda.b dpFoldTicks
    cmp.b dpFoldPeriod
    bne BuildFoldOffsetsAt49
    inc.b dpFoldY
    stz.b dpFoldTicks
BuildFoldOffsetsAt49:
    inx
    inx
    cpx.w #$00E0
    bne BuildFoldOffsetsLoop38
    lda.w #$00E0
    sec
    sbc.b dpFoldDistance
    and.w #$00FF
    asl a
    tax
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    clc
    adc.b dpFoldDistance
    sta.b dpFoldY
    stz.b dpFoldTicks
BuildFoldOffsetsLoop69:
    lda.b dpFoldY
    sta.w wFoldTable,x
    inc.b dpFoldTicks
    lda.b dpFoldTicks
    cmp.b dpFoldPeriod
    bne BuildFoldOffsetsAt7A
    dec.b dpFoldY
    stz.b dpFoldTicks
BuildFoldOffsetsAt7A:
    dex
    dex
    cpx.w #$00E0
    bne BuildFoldOffsetsLoop69
    sep #$20
    lda.b #$18
    trb.b dpPendingHdma
    lda.b #$42
    sta.l DMAP3
    sta.l $004340
    lda.b #$0E
    sta.l BBAD3
    lda.b #$10
    sta.l $004341
    rep #$20
    lda.w #$D780
    sta.l A1TL3
    sta.l $004342
    sep #$20
    lda.b #$7E
    sta.l A1B3
    sta.l DASB3
    sta.l $004344
    sta.l $004347
    lda.b #$18
    tsb.b dpPendingHdma
    rts
BuildFoldOffsetsEnd:
.ENDS

; Emit sixteen runs of sixteen lines with the same
; indirect pointer. Visible rows consume only a prefix.
.BANK 63 SLOT 0
.ORG $78EA
.SECTION "RepeatLineRun" FORCE
RepeatLineRun:
    lda.b #$10
    sta.b $96
    ldx.w #$0000
RepeatLineRunLoop07:
    lda.b #$90
    sta.w wLineRunsA,x
    inx
    rep #$20
    lda.w #$D813
    sta.w wLineRunsA,x
    sep #$20
    inx
    inx
    dec.b $96
    bne RepeatLineRunLoop07
    lda.b #$00
    sta.w wLineRunsA,x
    rts
RepeatLineRunEnd:
.ENDS

; Use the shared descriptor stream for both X origins.
.BANK 63 SLOT 0
.ORG $790D
.SECTION "EnableHorizontalRuns" FORCE
EnableHorizontalRuns:
    lda.b #$18
    trb.b dpPendingHdma
    lda.b #$42
    sta.l DMAP3
    sta.l $004340
    lda.b #$0D
    sta.l BBAD3
    lda.b #$0F
    sta.l $004341
    rep #$20
    lda.w #$D780
    sta.l A1TL3
    sta.l $004342
    sep #$20
    lda.b #$7E
    sta.l A1B3
    sta.l DASB3
    sta.l $004344
    sta.l $004347
    lda.b #$18
    tsb.b dpPendingHdma
    rts
EnableHorizontalRunsEnd:
.ENDS

; Decrease the split four lines per frame and dim the
; display during the last sixty.
.BANK 63 SLOT 0
.ORG $794D
.SECTION "FoldFieldOut" FORCE
FoldFieldOut:
    lda.b #$E4
    sta.w wFoldTable
    lda.b #$FC
    sta.w $BB28
    lda.b #$00
    sta.w $BB2B
    rep #$20
    lda.w #$BB35
    sta.w wFoldFirst
    lda.w #$BBFD
    sta.w wFoldLast
    sep #$20
    jsr.w SeedFoldRows
FoldFieldOutLoop22:
    jsl.l RunTransferFrame
    jsr.w LowerFoldBoundary
    lda.w wFoldHeight
    cmp.b #$3C
    bcs FoldFieldOutLoop22
    lsr a
    lsr a
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.w wFoldHeight
    cmp.b #$04
    bcs FoldFieldOutLoop22
    jsl.l BlackBackdropLong
    rtl
FoldFieldOutEnd:
.ENDS

; Begin at zero. Brighten while restoring the top
; portion of the scroll table.
.BANK 63 SLOT 0
.ORG $7991
.SECTION "FoldFieldIn" FORCE
FoldFieldIn:
    lda.b #$E4
    sta.w wFoldTable
    lda.b #$FC
    sta.w $BB28
    lda.b #$00
    sta.w $BB2B
    rep #$20
    lda.w #$BB35
    sta.w wFoldFirst
    lda.w #$BBFD
    sta.w wFoldLast
    sep #$20
    jsr.w SeedFoldRows
    rep #$20
    lda.w #$0000
    sta.w wFoldHeight
    sep #$20
    jsr.w RaiseFoldBoundary
    jsl.l RunTransferFrame
    jsl.l RestoreLayersLong
    jsr.w RaiseFoldBoundary
    lda.b #$00
    sta.b dpDisplayControl
FoldFieldInLoop3E:
    jsl.l RunTransferFrame
    jsr.w RaiseFoldBoundary
    lda.w wFoldHeight
    cmp.b #$E0
    bcs FoldFieldInAt5A
    cmp.b #$40
    bcs FoldFieldInLoop3E
    lsr a
    lsr a
    sta.l INIDISP
    sta.b dpDisplayControl
    bra FoldFieldInLoop3E
FoldFieldInAt5A:
    lda.b #$0F
    sta.b dpDisplayControl
    rtl
FoldFieldInEnd:
.ENDS

; Preset all 224 lines with vertical scroll plus twelve.
.BANK 63 SLOT 0
.ORG $79F0
.SECTION "SeedFoldRows" FORCE
SeedFoldRows:
    rep #$20
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    ldx.w #$0000
SeedFoldRowsLoop0C:
    sta.w wFoldOffsets,x
    inx
    inx
    cpx.w #$01C0
    bne SeedFoldRowsLoop0C
    lda.w #$00E0
    sta.w wFoldHeight
    sep #$20
    rts
SeedFoldRowsEnd:
.ENDS

; Fill the lower portion with descending nine-bit offsets.
; Update the BG1 vertical latch on channel four.
.BANK 63 SLOT 0
.ORG $7A0F
.SECTION "LowerFoldBoundary" FORCE
LowerFoldBoundary:
    rep #$20
    lda.w wFoldHeight
    sec
    sbc.w #$0004
    bcc LowerFoldBoundaryAt2C
    sta.w wFoldHeight
    and.w #$00FF
    asl a
    tax
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    dec a
    and.w #$01FF
LowerFoldBoundaryLoop1E:
    sta.w wFoldOffsets,x
    dec a
    and.w #$01FF
    inx
    inx
    cpx.w #$01C0
    bcc LowerFoldBoundaryLoop1E
LowerFoldBoundaryAt2C:
    sep #$20
    lda.b #$10
    trb.b dpPendingHdma
    lda.b #$42
    sta.l $004340
    lda.b #$0E
    sta.l $004341
    rep #$20
    lda.w #$BB25
    sta.l $004342
    sep #$20
    lda.b #$7E
    sta.l $004344
    sta.l $004347
    lda.b #$10
    tsb.b dpPendingHdma
    rts
LowerFoldBoundaryEnd:
.ENDS

; Increase the split and reset all preceding entries
; before returning through the same channel setup.
.BANK 63 SLOT 0
.ORG $7A67
.SECTION "RaiseFoldBoundary" FORCE
RaiseFoldBoundary:
    rep #$20
    lda.w wFoldHeight
    clc
    adc.w #$0004
    cmp.w #$00E1
    bcs LowerFoldBoundaryAt2C
    sta.w wFoldHeight
    and.w #$00FF
    asl a
    tax
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    dec a
    and.w #$01FF
    phx
RaiseFoldBoundaryLoop22:
    sta.w wFoldOffsets,x
    dec a
    and.w #$01FF
    inx
    inx
    cpx.w #$01C0
    bcc RaiseFoldBoundaryLoop22
    plx
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
RaiseFoldBoundaryLoop38:
    dex
    dex
    bmi LowerFoldBoundaryAt2C
    sta.w wFoldOffsets,x
    bra RaiseFoldBoundaryLoop38
RaiseFoldBoundaryEnd:
.ENDS
