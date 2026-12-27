; Read RDNMI, enable NMI and auto-joypad, then wait for a frame.
.BANK 63 SLOT 0
.ORG $00A2
.SECTION "EnableVBlankLong" FORCE
EnableVBlankLong:
    lda.l RDNMI
    lda.b #$81
    sta.l NMITIMEN
    jsl.l WaitForVBlank
    rtl
EnableVBlankLongEnd:
.ENDS

; Remember the long return frame. A button can unwind nested waits
; directly to the caller at C0:0092. Otherwise continue at FF:3433.
.BANK 63 SLOT 0
.ORG $3423
.SECTION "BeginPresentation" FORCE
BeginPresentation:
    tsx
    stx.b dpPresentationStack
    lda.b #$FF
    sta.w $C424
    jsr.w ShowOpeningScreen
    lda.b #$3C
    jsr.w WaitPresentationFrames
BeginPresentationEnd:
.ENDS

; A8 frames. A zero input wraps to 256. Input bypasses the final RTS.
.BANK 63 SLOT 0
.ORG $537E
.SECTION "WaitPresentationFrames" FORCE
WaitPresentationFrames:
    pha
    jsr.w PollPresentationFrame
    pla
    dec a
    bne WaitPresentationFrames
    rts
WaitPresentationFramesEnd:
.ENDS

; Blank the display and decode EB:0800 to bank 7F. Upload two ranges,
; initialize the BG1 map and load 128 colors. Raise brightness to 15.
.BANK 63 SLOT 0
.ORG $5947
.SECTION "ShowOpeningScreen" FORCE
ShowOpeningScreen:
    lda.b #$80
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$49
    sta.l BGMODE
    lda.b #$50
    sta.l BG1SC
    lda.b #$01
    sta.l TM
    rep #$20
    lda.w #$0800
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b dpPlaneStream+2
    phy
    jsr.w UnpackFourPlanes
    ply
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.w #$6000
    sta.l VMADDL
    ldx.w #$0000
CopyOpeningHighTiles:
    lda.l wTileStaging+$2E00,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0A00
    bne CopyOpeningHighTiles
    lda.w #$0000
    sta.l VMADDL
    ldx.w #$0000
CopyOpeningTiles:
    lda.l wTileStaging,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$4000
    bne CopyOpeningTiles
    lda.w #$5000
    sta.l VMADDL
    ldx.w #$0000
    lda.w #$0000
ClearOpeningMap:
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0800
    bne ClearOpeningMap
    lda.w #$51AA
    sta.l VMADDL
    sep #$20
    ldx.w #$0000
SetOpeningRow:
    lda.l $FF5A7A,x             ; Twelve tile indices from a separate table. High byte is fixed.
    sta.l VMDATAL
    lda.b #$3C
    sta.l VMDATAH
    inx
    cpx.w #$000C
    bne SetOpeningRow
    lda.b #$00
    sta.l CGADD
    ldx.w #$0000
LoadOpeningPalette:
    lda.l $EB0000,x
    sta.l CGDATA
    inx
    cpx.w #$0100
    bne LoadOpeningPalette
    rep #$20
    lda.w #$FFF4
    sta.w $D93F
    lda.w #$FFF0
    sta.w $D941
    lda.w #$0000
    sta.w $D6EB
    sta.w $D6ED
    sep #$20
    jsl.l EnableVBlankLong
    jsr.w PollPresentationFrame
    lda.b #$01
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$02
BrightenOpening:
    pha                         ; Two frames per step after brightness 1.
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    pla
    sta.l INIDISP
    sta.b dpDisplayControl
    inc a
    cmp.b #$10
    bne BrightenOpening
    rts
ShowOpeningScreenEnd:
.ENDS

; One frame. Nonzero pad bytes abandon this and all enclosing JSRs.
.BANK 63 SLOT 0
.ORG $5A40
.SECTION "PollPresentationFrame" FORCE
PollPresentationFrame:
    jsl.l WaitForVBlank
    lda.b dpPadHeld
    ora.b dpPadHeld+1
    bne SkipPresentation
    rts
PollPresentationFrameEnd:
.ENDS

; Disable display and interrupts, set the advance flag and recover S.
; RTL uses the caller frame saved at BeginPresentation.
.BANK 63 SLOT 0
.ORG $5A4B
.SECTION "SkipPresentation" FORCE
SkipPresentation:
    stz.b $09
    lda.b #$80
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$00
    sta.l HDMAEN
    sta.l TM
    sta.l TS
    sta.l CGWSEL
    sta.l CGADSUB
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$01
    sta.w wOpeningAdvance
    ldx.b dpPresentationStack
    txs
    rtl
SkipPresentationEnd:
.ENDS

; A8, XY16. Decode four terminated RLE streams from [dpPlaneStream],Y.
; Write two interleaved plane pairs, Y returns the input byte count.
.BANK 63 SLOT 0
.ORG $5A8A
.SECTION "UnpackFourPlanes" FORCE
UnpackFourPlanes:
    stz.b dpFirstPlaneWord
    stz.b dpFirstPlaneWord+1
    ldy.w #$0000
    lda.b #$02
    sta.b dpPlanePairs
BeginPlanePair:
    lda.b #$08
    sta.b dpTileRowsLeft
    rep #$20
    lda.b dpFirstPlaneWord
    sta.b dpPlaneWord
    asl a
    tax
    sep #$20
ReadEvenCommand:
    lda [dpPlaneStream],y
    beq BeginOddLane            ; 00 terminates this lane.
    bit.b #$80                  ; 01..7F repeat one byte n+1 times.
    bne CopyEvenRows
    inc a
    sta.b dpRepeatLeft
    iny
    lda [dpPlaneStream],y
    iny
RepeatEvenRow:
    pha
    jsr.w StoreEvenPlaneRow
    pla
    dec.b dpRepeatLeft
    bne RepeatEvenRow
    bra ReadEvenCommand
CopyEvenRows:
    and.b #$7F                  ; 80..FF literal run of (n & 7F)+1 bytes.
    inc a
    iny
LiteralEvenRow:
    pha
    lda [dpPlaneStream],y
    jsr.w StoreEvenPlaneRow
    iny
    pla
    dec a
    bne LiteralEvenRow
    bra ReadEvenCommand
BeginOddLane:
    iny
    lda.b #$08
    sta.b dpTileRowsLeft
    rep #$20
    lda.b dpFirstPlaneWord
    sta.b dpPlaneWord
    asl a
    tax
    sep #$20
ReadOddCommand:
    lda [dpPlaneStream],y
    beq FinishPlanePair
    bit.b #$80
    bne CopyOddRows
    inc a
    sta.b dpRepeatLeft
    iny
    lda [dpPlaneStream],y
    iny
RepeatOddRow:
    pha
    jsr.w StoreOddPlaneRow
    pla
    dec.b dpRepeatLeft
    bne RepeatOddRow
    bra ReadOddCommand
CopyOddRows:
    and.b #$7F
    inc a
    iny
LiteralOddRow:
    pha
    lda [dpPlaneStream],y
    jsr.w StoreOddPlaneRow
    iny
    pla
    dec a
    bne LiteralOddRow
    bra ReadOddCommand
FinishPlanePair:
    iny
    rep #$20
    lda.b dpFirstPlaneWord
    clc
    adc.w #$0008                ; Second pair starts 16 bytes into each tile.
    sta.b dpFirstPlaneWord
    sep #$20
    dec.b dpPlanePairs
    bne NextPlanePair
    rts
NextPlanePair:
    jmp.w BeginPlanePair
UnpackFourPlanesEnd:
.ENDS

; Store A to the even lane, stride two bytes. After eight rows advance
; the base by one 32-byte tile. A is scratch on return.
.BANK 63 SLOT 0
.ORG $5B1D
.SECTION "StoreEvenPlaneRow" FORCE
StoreEvenPlaneRow:
    sta.l wTileStaging,x
    inx
    inx
    dec.b dpTileRowsLeft
    bne EvenRowDone
    lda.b #$08
    sta.b dpTileRowsLeft
    rep #$20
    lda.b dpPlaneWord
    clc
    adc.w #$0010
    sta.b dpPlaneWord
    asl a
    tax
    sep #$20
EvenRowDone:
    rts
StoreEvenPlaneRowEnd:
.ENDS

; Odd lane of the same tile layout. As above, X tracks the even byte.
.BANK 63 SLOT 0
.ORG $5B3A
.SECTION "StoreOddPlaneRow" FORCE
StoreOddPlaneRow:
    sta.l wTileStaging+1,x
    inx
    inx
    dec.b dpTileRowsLeft
    bne OddRowDone
    lda.b #$08
    sta.b dpTileRowsLeft
    rep #$20
    lda.b dpPlaneWord
    clc
    adc.w #$0010
    sta.b dpPlaneWord
    asl a
    tax
    sep #$20
OddRowDone:
    rts
StoreOddPlaneRowEnd:
.ENDS
