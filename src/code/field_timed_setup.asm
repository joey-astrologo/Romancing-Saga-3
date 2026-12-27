; Read ten-bit base and one-based type. The maximum
; short type introduces an extra selector byte. X indexes
; ten-byte slots and B7,Y is the map stream.
.BANK 63 SLOT 0
.ORG $9935
.SECTION "LoadTimedJobs" FORCE
LoadTimedJobs:
    stz.w wLinePreset
    rep #$20
    lda.w #$E509
    sta.b dpTimedData
    sep #$20
    lda.b #$FF
    sta.b dpTimedRecordBank
    lda.b dpAlternateVramClear
    bne LoadTimedJobsAt1A
    lda.b #$80
    sta.l VMAIN
LoadTimedJobsAt1A:
    ldx.w #$0000
    lda.w wTimedSlotCount
    sta.b $8D
LoadTimedJobsLoop22:
    rep #$20
    lda [dpMapSource],y
    and.w #$03FF
    sta.w wTimedSlotBase,x
    sep #$20
    iny
    lda [dpMapSource],y
    lsr a
    lsr a
    inc a
    sta.w wTimedSlotFlags,x
    iny
    cmp.b #$40
    bne LoadTimedJobsAt43
    lda [dpMapSource],y
    inc a
    sta.w wTimedSlotFlags,x
    iny
LoadTimedJobsAt43:
    dec a
    asl a
    rep #$20
    and.w #$00FF
    phx
    tax
    lda.l TimedJobPrograms,x
    plx
    sta.b dpTimedRecord
    lda.b dpTimedData
    sta.w wTimedSlotBuffer,x
    sep #$20
LoadTimedJobsEnd:
.ENDS

; F6..FF configure line effects with no active handler.
; Otherwise use the top two bits to select tile snapshots,
; palette transfer, cycling colors or channel adjustment.
.BANK 63 SLOT 0
.ORG $998F
.SECTION "ClassifyTimedJob" FORCE
ClassifyTimedJob:
    lda [dpTimedRecord]
    cmp.b #$FF
    bne ClassifyTimedJobAt09
    jmp.w ConfigureTimedLinesAt5D
ClassifyTimedJobAt09:
    cmp.b #$FE
    bne ClassifyTimedJobAt10
    jmp.w ConfigureTimedLinesAt59
ClassifyTimedJobAt10:
    cmp.b #$FD
    bne ClassifyTimedJobAt17
    jmp.w ConfigureTimedLinesAt55
ClassifyTimedJobAt17:
    cmp.b #$FC
    bne ClassifyTimedJobAt1E
    jmp.w ConfigureTimedLinesAt2B
ClassifyTimedJobAt1E:
    cmp.b #$FB
    bne ClassifyTimedJobAt25
    jmp.w ConfigureTimedLinesAt27
ClassifyTimedJobAt25:
    cmp.b #$FA
    bne ClassifyTimedJobAt2C
    jmp.w ConfigureTimedLinesAt0F
ClassifyTimedJobAt2C:
    cmp.b #$F9
    bne ClassifyTimedJobAt33
    jmp.w ConfigureTimedLines
ClassifyTimedJobAt33:
    cmp.b #$F8
    bne ClassifyTimedJobAt3A
    jmp.w ConfigureTimedLinesAt23
ClassifyTimedJobAt3A:
    cmp.b #$F7
    bne ClassifyTimedJobAt41
    jmp.w ConfigureTimedLinesAt1F
ClassifyTimedJobAt41:
    cmp.b #$F6
    bne ClassifyTimedJobAt48
    jmp.w ConfigureTimedLinesAt1B
ClassifyTimedJobAt48:
    cmp.b #$C0
    bcs ClassifyTimedJobAt5A
    bit.b #$80
    beq ClassifyTimedJobAt53
    jmp.w SnapshotTimedColors
ClassifyTimedJobAt53:
    bit.b #$40
    beq SnapshotTimedTiles
    jmp.w AssignTimedPalette
ClassifyTimedJobAt5A:
    jmp.w SplitTimedColors
ClassifyTimedJobEnd:
.ENDS

; For bases below 0280 read sixteen words per tile.
; Higher bases use eight at 3000 plus the adjusted index.
; Discard the first buffered read after writing VMADD.
.BANK 63 SLOT 0
.ORG $99EC
.SECTION "SnapshotTimedTiles" FORCE
SnapshotTimedTiles:
    sta.b dpTimedItems
    sta.w wTimedSlotSize,x
    rep #$20
    inc.b dpTimedRecord
    sep #$20
SnapshotTimedTilesLoop0B:
    lda.b dpAlternateVramClear
    bne QueueTimedReadback
    rep #$20
    lda.w wTimedSlotBase,x
    cmp.w #$0280
    bcc SnapshotTimedTilesAt4C
    sec
    sbc.w #$0280
    sta.b $96
    lda [dpTimedRecord]
    and.w #$00FF
    clc
    adc.b $96
    asl a
    asl a
    asl a
    clc
    adc.w #$3000
    sta.l VMADDL
    lda.l RDVRAML
    lda.w #$0008
    sta.b $96
SnapshotTimedTilesLoop3B:
    lda.l RDVRAML
    sta (dpTimedData)
    inc.b dpTimedData
    inc.b dpTimedData
    dec.b $96
    bne SnapshotTimedTilesLoop3B
    jmp.w QueueTimedReadbackAtA1
SnapshotTimedTilesAt4C:
    lda [dpTimedRecord]
    and.w #$00FF
    clc
    adc.w wTimedSlotBase,x
    asl a
    asl a
    asl a
    asl a
    sta.l VMADDL
    lda.l RDVRAML
    lda.w #$0010
    sta.b $96
SnapshotTimedTilesLoop66:
    lda.l RDVRAML
    sta (dpTimedData)
    inc.b dpTimedData
    inc.b dpTimedData
    dec.b $96
    bne SnapshotTimedTilesLoop66
    jmp.w QueueTimedReadbackAtA1
SnapshotTimedTilesEnd:
.ENDS

; With 82 nonzero queue a type 90 transfer and wait.
; Reserve either sixteen or 32 bytes of the E509 arena.
.BANK 63 SLOT 0
.ORG $9A63
.SECTION "QueueTimedReadback" FORCE
QueueTimedReadback:
    rep #$20
    lda.w wTimedSlotBase,x
    cmp.w #$0280
    bcc QueueTimedReadbackAt5B
    sec
    sbc.w #$0280
    sta.b $96
    phx
    ldx.b dpQueue0100Cursor
    lda [dpTimedRecord]
    and.w #$00FF
    clc
    adc.b $96
    asl a
    asl a
    asl a
    clc
    adc.w #$3000
    sta.b $01,x
    sep #$20
    lda.b #$90
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.b dpTimedData
    sta.b $03,x
    lda.w #$0010
    sta.b $06,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    lda.b dpTimedData
    clc
    adc.w #$0010
    sta.b dpTimedData
    sep #$20
    jsl.l TickConditionalScroll
    jsl.l WaitForVBlank
    plx
    bra QueueTimedReadbackAtA1
QueueTimedReadbackAt5B:
    lda [dpTimedRecord]
    and.w #$18FF
    adc.w wTimedSlotBase,x
    phx
    ldx.b dpQueue0100Cursor
    asl a
    asl a
    asl a
    asl a
    sta.b $01,x
    sep #$20
    lda.b #$90
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.b dpTimedData
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    lda.b dpTimedData
    clc
    adc.w #$0020
    sta.b dpTimedData
    sep #$20
    jsl.l TickConditionalScroll
    jsl.l WaitForVBlank
    plx
QueueTimedReadbackAtA1:
    rep #$20
    inc.b dpTimedRecord
    sep #$20
    dec.b dpTimedItems
    beq CommitTimedJob
    jmp.w SnapshotTimedTilesLoop0B
QueueTimedReadbackEnd:
.ENDS

; Record delay, zero the frame and save the sequence pointer.
; Advance to the next ten-byte slot.
.BANK 63 SLOT 0
.ORG $9B11
.SECTION "CommitTimedJob" FORCE
CommitTimedJob:
    lda.b $8D
    sta.w wTimedSlotDelay,x
    stz.w wTimedSlotFrame,x
    rep #$20
    lda.b dpTimedRecord
    sta.w wTimedSlotSequence,x
    txa
    clc
    adc.w #$000A
    tax
    sep #$20
    dec.b $8D
    beq CommitTimedJobAt1E
    jmp.w LoadTimedJobsLoop22
CommitTimedJobAt1E:
    rtl
CommitTimedJobEnd:
.ENDS

; F9 and FA have additional setup calls. FC repoints
; several line runs at D853. Remove these special selectors
; from the active count and clear the handler byte.
.BANK 63 SLOT 0
.ORG $9B30
.SECTION "ConfigureTimedLines" FORCE
ConfigureTimedLines:
    lda.w wTimedSlotBase,x
    phy
    phx
    jsl.l ResetFiveBandsLong
    plx
    ply
    lda.b #$0B
    bra ConfigureTimedLinesAt5F
ConfigureTimedLinesAt0F:
    phx
    phy
    jsl.l ResetBandClocks
    ply
    plx
    lda.b #$0A
    bra ConfigureTimedLinesAt5F
ConfigureTimedLinesAt1B:
    lda.b #$10
    bra ConfigureTimedLinesAt5F
ConfigureTimedLinesAt1F:
    lda.b #$0F
    bra ConfigureTimedLinesAt5F
ConfigureTimedLinesAt23:
    lda.b #$0D
    bra ConfigureTimedLinesAt5F
ConfigureTimedLinesAt27:
    lda.b #$08
    bra ConfigureTimedLinesAt5F
ConfigureTimedLinesAt2B:
    phx
    ldx.w #$0000
ConfigureTimedLinesLoop2F:
    inx
    rep #$20
    lda.w #$D853
    sta.w wLineRunsA,x
    sep #$20
    inx
    inx
    cpx.w #$0012
    bne ConfigureTimedLinesLoop2F
    rep #$20
    lda.w #$D853
    sta.w $D7A2
    sep #$20
    lda.b #$00
    sta.w $D7A4
    plx
    lda.b #$07
    bra ConfigureTimedLinesAt5F
ConfigureTimedLinesAt55:
    lda.b #$03
    bra ConfigureTimedLinesAt5F
ConfigureTimedLinesAt59:
    lda.b #$02
    bra ConfigureTimedLinesAt5F
ConfigureTimedLinesAt5D:
    lda.b #$01
ConfigureTimedLinesAt5F:
    sta.w wFieldLineMode
    dec.w wTimedSlotCount
    stz.w wTimedSlotFlags,x
    dec.b $8D
    beq CommitTimedJobAt1E
    jmp.w LoadTimedJobsLoop22
ConfigureTimedLinesEnd:
.ENDS

; Store count followed by CGRAM index and packed word
; triples. Add sixteen times the slot base to each index.
.BANK 63 SLOT 0
.ORG $9B9F
.SECTION "SnapshotTimedColors" FORCE
SnapshotTimedColors:
    and.b #$7F
    sta.b dpTimedItems
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.w wTimedSlotBase,x
    asl a
    asl a
    asl a
    asl a
    sta.b $96
    rep #$20
    inc.b dpTimedRecord
    sep #$20
SnapshotTimedColorsLoop1B:
    lda.b dpAlternateVramClear
    beq SnapshotTimedColorsAt27
    jsl.l TickConditionalScroll
    jsl.l WaitForVBlank
SnapshotTimedColorsAt27:
    lda.b $96
    clc
    adc [dpTimedRecord]
    sta.l CGADD
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.l RDCGRAM
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.l RDCGRAM
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    inc.b dpTimedRecord
    sep #$20
    dec.b dpTimedItems
    bne SnapshotTimedColorsLoop1B
    jmp.w CommitTimedJob
SnapshotTimedColorsEnd:
.ENDS

; Use seven entries per field color set to map a
; one-based palette to the EC table index.
.BANK 63 SLOT 0
.ORG $9BF8
.SECTION "AssignTimedPalette" FORCE
AssignTimedPalette:
    dec.w wTimedSlotBase,x
    lda.w wFieldColorSet
    rep #$20
    and.w #$00FF
    sta.b $96
    asl a
    asl a
    asl a
    sec
    sbc.b $96
    clc
    adc.w wTimedSlotBase,x
    phx
    tax
    inc.b dpTimedRecord
    sep #$20
    lda.l $FCF400,x
    plx
    sta.w wTimedSlotSize,x
    lda.w wTimedSlotBase,x
    inc a
    asl a
    asl a
    asl a
    asl a
    sta.w wTimedSlotBase,x
    jmp.w CommitTimedJob
AssignTimedPaletteEnd:
.ENDS

; Store count and six bytes per color. Keep both the
; three channel bytes and the original packed word, then
; perform the same palette mapping.
.BANK 63 SLOT 0
.ORG $9C2B
.SECTION "SplitTimedColors" FORCE
SplitTimedColors:
    and.b #$3F
    sta.b dpTimedItems
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.w wTimedSlotBase,x
    asl a
    asl a
    asl a
    asl a
    sta.b $96
    rep #$20
    inc.b dpTimedRecord
    sep #$20
SplitTimedColorsLoop1B:
    lda.b dpAlternateVramClear
    beq SplitTimedColorsAt27
    jsl.l TickConditionalScroll
    jsl.l WaitForVBlank
SplitTimedColorsAt27:
    lda.b $96
    clc
    adc [dpTimedRecord]
    sta.l CGADD
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.l RDCGRAM
    sta.b $99
    and.b #$1F
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.l RDCGRAM
    sta.b $9A
    rep #$20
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
    inc.b dpTimedRecord
    sep #$20
    dec.b dpTimedItems
    bne SplitTimedColorsLoop1B
    dec.w wTimedSlotBase,x
    lda.w wFieldColorSet
    rep #$20
    and.w #$00FF
    sta.b $96
    asl a
    asl a
    asl a
    sec
    sbc.b $96
    clc
    adc.w wTimedSlotBase,x
    phx
    tax
    sep #$20
    lda.l $FCF400,x
    plx
    sta.w wTimedSlotSize,x
    lda.w wTimedSlotBase,x
    inc a
    asl a
    asl a
    asl a
    asl a
    sta.w wTimedSlotBase,x
    jmp.w CommitTimedJob
SplitTimedColorsEnd:
.ENDS
