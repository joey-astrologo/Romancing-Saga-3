; Installed for both interrupt slots. Only NMI observed. Save P, full A, DBR,
; D, X, Y below the native interrupt frame. Select DBR=7E and D=0.
; At 100 hours saturate at 99:59:59 plus 59 ticks and inhibit updates.
.BANK 63 SLOT 0
.ORG $00B1
.SECTION "FieldVBlank" FORCE
FieldVBlank:
    php
    rep #$20
    pha
    sep #$20
    rep #$10
    phb
    phd
    phx
    phy
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    lda.w wReadAt4210           ; Bus reads 7E:4210, not the hardware status port.
    jsr.w PrepareScrollHdma
    lda.w wInhibitClock
    bne DrainDmaQueue
    inc.w wPlayFrames
    lda.w wPlayFrames
    cmp.b #$3C
    bcc DrainDmaQueue
    stz.w wPlayFrames
    inc.w wPlaySeconds
    lda.w wPlaySeconds
    cmp.b #$3C
    bcc DrainDmaQueue
    stz.w wPlaySeconds
    inc.w wPlayMinutes
    lda.w wPlayMinutes
    cmp.b #$3C
    bcc DrainDmaQueue
    stz.w wPlayMinutes
    inc.w wPlayHours
    lda.w wPlayHours
    cmp.b #$64
    bcc DrainDmaQueue
    lda.b #$3B
    sta.w wPlayFrames
    sta.w wPlaySeconds
    sta.w wPlayMinutes
    lda.b #$63
    sta.w wPlayHours
    inc.w wInhibitClock
FieldVBlankEnd:
.ENDS

; Switch to DBR=00. Force blank, reset OAM and service DMA.
; Save S and use PLA as a stream reader at 0100, with no calls until S
; is restored. Each record has flags, two destination bytes, source24, size16.
.BANK 63 SLOT 0
.ORG $0115
.SECTION "DrainDmaQueue" FORCE
DrainDmaQueue:
    lda.b #$00
    pha
    plb
    lda.b #$80
    sta.w INIDISP
    lda.b #$00
    sta.w HDMAEN
    sta.w MDMAEN
    sta.w OAMADDL
    sta.w OAMADDH
    jsr.w UploadFieldSprites
    jsr.w PrepareColorHdma
    lda.b dpPendingDma
    sta.w MDMAEN
    stz.b dpPendingDma
    tsx
    stx.b dpHandlerStack
    ldx.w #$00FF
    txs                         ; Next pull reads 00:0100. No push is safe here.
ReadDmaFlags:
    pla
    beq DrainShortVramQueue
    sta.b dpDmaFlags
    bit.b #$40
    beq SelectVramDirection
    pla
    sta.w CGADD
    pla                         ; Discard high destination byte in the color form.
    rep #$20
    lda.w #$2200
    sta.w DMAP2
    bra LoadDmaSource
SelectVramDirection:
    and.b #$87
    sta.w VMAIN
    pla
    sta.w VMADDL
    pla
    sta.w VMADDH
    lda.b dpDmaFlags
    bit.b #$10
    beq SelectVramWrite
    rep #$20
    lda.w #$3981                ; Static reverse DMA from RDVRAML/H, with a dummy read.
    sta.w DMAP2
    lda.w RDVRAML
    bra LoadDmaSource
SelectVramWrite:
    lda.b #$18
    xba
    lda.b dpDmaFlags
    and.b #$08                  ; Bit 3 selects fixed source. Low mode bits become 1.
    inc a
    rep #$20
    sta.w DMAP2
LoadDmaSource:
    pla
    sta.w A1TL2
    pla                         ; Word spans source bank and low count.
    sta.w A1B2
    sep #$20
    pla
    sta.w DASH2
    lda.b #$04
    sta.w MDMAEN
    bra ReadDmaFlags
DrainDmaQueueEnd:
.ENDS

; Read 1400 records through S. A zero count ends the list. Each nonzero
; count is followed by a VRAM word address and a 24-bit source.
.BANK 63 SLOT 0
.ORG $019A
.SECTION "DrainShortVramQueue" FORCE
DrainShortVramQueue:
    stz.w wQueue0100
    lda.b #$80
    sta.w VMAIN
    lda.b #$01
    sta.w DMAP2
    lda.b #$18
    sta.w BBAD2
    ldx.w #$13FF
    txs
ReadShortCount:
    pla
    beq FinishShortQueue
    sta.w DASL2
    rep #$20
    pla
    sta.w VMADDL
    pla
    sta.w A1TL2
    sep #$20
    pla
    sta.w A1B2
    stz.w DASH2
    lda.b #$04
    sta.w MDMAEN
    bra ReadShortCount
FinishShortQueue:
    stz.w wQueue1400
    ldx.w dpHandlerStack
    txs
DrainShortVramQueueEnd:
.ENDS

; D=2100 makes direct-page stores hit the PPU. Read pairs of words
; through S at 1900. Restore the real stack and D before using WRAM.
.BANK 63 SLOT 0
.ORG $01D7
.SECTION "DrainRegisterQueue" FORCE
DrainRegisterQueue:
    ldx.w #$2100
    phx
    pld
    rep #$20
    lda.w #$18FF
    tcs
ReadRegisterCommand:
    pla
    beq ResetQueueCursors
    bmi ReadTaggedRegister
    sta.b ppuVmadd              ; Positive commands write a complete VRAM word.
    pla
    sta.b ppuVmdata
    bra ReadRegisterCommand
ReadTaggedRegister:
    bit.w #$4000
    beq WriteQueuedColor
    and.w #$3FFF                ; 11xx tags write only the low data byte.
    sta.b ppuVmadd
    pla
    sep #$20
    sta.b ppuVmdata
    rep #$20
    bra ReadRegisterCommand
WriteQueuedColor:
    sep #$20
    sta.b ppuCgadd              ; 10xx tags use the low byte as palette index.
    pla
    sta.b ppuCgdata
    pla
    sta.b ppuCgdata
    rep #$20
    bra ReadRegisterCommand
ResetQueueCursors:
    stz.w wQueue1900
    sep #$20
    ldx.w dpHandlerStack
    txs
    ldx.w #$0000
    phx
    pld
    lda.b dpPendingHdma
    sta.w HDMAEN
    stz.b dpPendingHdma
    ldx.w #wQueue0100
    stx.b dpQueue0100Cursor
    ldx.w #wQueue1900
    stx.b dpQueue1900Cursor
    ldx.w #wQueue1400
    stx.b dpQueue1400Cursor
DrainRegisterQueueEnd:
.ENDS

; Sum three word contributions and 12 pixels modulo 65536. The latch
; needs low then high byte at the same register. BG2 Y and BG3 have gates.
.BANK 63 SLOT 0
.ORG $0233
.SECTION "CommitFieldScroll" FORCE
CommitFieldScroll:
    rep #$20
    lda.l wLayerScroll
    clc
    adc.l wScrollOffsetX
    clc
    adc.l wLayerScrollDeltas
    clc
    adc.w #$000C
    sep #$20
    sta.w BG1HOFS
    xba
    sta.w BG1HOFS
    rep #$20
    lda.l wLayerScroll+$02
    clc
    adc.l wScrollOffsetY
    clc
    adc.l wLayerScrollDeltas+$02
    clc
    adc.w #$000C
    sep #$20
    sta.w BG1VOFS
    xba
    sta.w BG1VOFS
    rep #$20
    lda.l wLayerScroll+$04
    clc
    adc.l wScrollOffsetX
    clc
    adc.l wLayerScrollDeltas+$04
    clc
    adc.w #$000C
    sep #$20
    sta.w BG2HOFS
    xba
    sta.w BG2HOFS
    lda.l wBgScrollFlags
    bit.b #$20
    bne FixedBg2Y
    rep #$20
    lda.l wLayerScroll+$0A
    clc
    adc.l wScrollOffsetY
    clc
    adc.l wLayerScrollDeltas+$06
    clc
    adc.w #$000C
    sep #$20
    sta.w BG2VOFS
    xba
    sta.w BG2VOFS
    bra TestBg3Scroll
FixedBg2Y:
    rep #$20
    lda.l wLayerScroll+$0A
    clc
    adc.w #$000C
    sep #$20
    sta.w BG2VOFS
    xba
    sta.w BG2VOFS
TestBg3Scroll:
    lda.l wWriteBg3Scroll
    beq FinishFieldVBlank
    rep #$20
    lda.l wLayerScroll+$0E
    clc
    adc.w #$000C
    sep #$20
    sta.w BG3HOFS
    xba
    sta.w BG3HOFS
    rep #$20
    lda.l wLayerScroll+$10
    clc
    adc.w #$000C
    sep #$20
    sta.w BG3VOFS
    xba
    sta.w BG3VOFS
CommitFieldScrollEnd:
.ENDS

; Acknowledge the foreground, apply brightness and advance the word counter.
; Restore the ten software-saved bytes before RTI consumes the CPU frame.
.BANK 63 SLOT 0
.ORG $02F0
.SECTION "FinishFieldVBlank" FORCE
FinishFieldVBlank:
    jsr.w ReadAutoPads
    stz.b dpAwaitingVBlank
    lda.b dpDisplayControl
    bne ApplyDisplayControl     ; A zero shadow requests brightness 1.
    lda.b #$01
ApplyDisplayControl:
    sta.w INIDISP
    rep #$20
    inc.b dpVBlankCounter
    sep #$20
    ply
    plx
    pld
    plb
    rep #$20
    pla
    plp
    rti
FinishFieldVBlankEnd:
.ENDS

; DBR=00, A8. Channel 6 transfers 544 bytes from the 7E OAM shadow.
.BANK 63 SLOT 0
.ORG $030D
.SECTION "UploadFieldSprites" FORCE
UploadFieldSprites:
    rep #$20
    lda.w #$0400
    sta.w DMAP6
    lda.w #wOamShadow
    sta.w A1TL6
    lda.w #$0220
    sta.w DASL6
    sep #$20
    lda.b #$7E
    sta.w A1B6
    lda.b #$40
    sta.w MDMAEN
    rts
UploadFieldSpritesEnd:
.ENDS

; DBR=00, A8. Optional indirect mode 3 to CGADD and CGDATA.
; D09F was zero on the opening route. The body is static.
.BANK 63 SLOT 0
.ORG $032E
.SECTION "PrepareColorHdma" FORCE
PrepareColorHdma:
    lda.l wColorHdmaEnabled
    beq ColorHdmaDone
    lda.b #$10
    sec
    sbc.l dpVBlankCounter
    asl a
    and.b #$0F
    inc a
    ora.b #$80
    sta.l $7EBC25
    lda.b #$20
    trb.b dpPendingHdma
    lda.b #$43
    sta.w DMAP5
    lda.b #$21
    sta.w BBAD5
    rep #$20
    lda.w #wColorLineTable
    sta.w A1TL5
    sep #$20
    lda.b #$7E
    sta.w A1B5
    sta.w DASB5
    lda.b #$20
    tsb.b dpPendingHdma
ColorHdmaDone:
    rts
PrepareColorHdmaEnd:
.ENDS

; Poll HVBJOY, then latch both controllers into direct page. The exact
; 3030 chord can bypass the normal interrupt return via a warm restart.
.BANK 63 SLOT 0
.ORG $036A
.SECTION "ReadAutoPads" FORCE
ReadAutoPads:
    lda.w HVBJOY
    bit.b #$01
    bne ReadAutoPads
    rep #$20
    lda.w JOY1L
    sta.b dpPadHeld
    lda.l wDisablePadReset
    and.w #$00FF
    bne ReadPadTwo
    lda.b dpPadHeld
    cmp.w #$3030
    bne ReadPadTwo
    stz.b dpPadHeld             ; Unobserved. Clear the first pad and post command F0.
    sep #$20
    lda.b #$80
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$00
    sta.l NMITIMEN
    sta.l HDMAEN
    sta.l MDMAEN
    lda.b #$F0
    sta.w wSoundCommand
    jsl.l SubmitSoundCommand
    jml.l InitializeWorkRam     ; JML bypasses the normal pull sequence and RTI.
ReadPadTwo:
    lda.w JOY2L
    sta.b dpPadTwoHeld
    sep #$20
    rts
ReadAutoPadsEnd:
.ENDS

; DBR=7E. A zero split row bypasses both calls on the observed route.
.BANK 63 SLOT 0
.ORG $03B7
.SECTION "PrepareScrollHdma" FORCE
PrepareScrollHdma:
    lda.b dpScrollSplitRow
    beq ScrollHdmaDone
    jsr.w BuildScrollLineTable
    jsr.w EnableScrollHdma
ScrollHdmaDone:
    rts
PrepareScrollHdmaEnd:
.ENDS

; Static. Select alternate builder on D019, fixed bands on D977 bits 0..1
; equal to 1. Otherwise compare the row-derived split against 120 and 224.
; Each direct HDMA run holds two words at BG2HOFS and BG2VOFS.
.BANK 63 SLOT 0
.ORG $03C2
.SECTION "BuildScrollLineTable" FORCE
BuildScrollLineTable:
    lda.w wReservedSpriteMode
    beq CheckFixedSplit
    jsr.w BuildAlternateScrollLines
    rts
UseFixedScrollBands:
    lda.b #$2F
    sta.w wScrollLineTable
    lda.b #$70
    sta.w wScrollLineTable+$05
    lda.b #$01
    sta.w wScrollLineTable+$0A
    lda.b #$00
    sta.w wScrollLineTable+$0F
    rep #$20
    lda.w wScrollPositions+$06
    and.w #$8000                ; Restore the original sign bit after shifting right.
    sta.b dpScrollScratch
    lda.w wScrollPositions+$06
    lsr a
    ora.b dpScrollScratch
    clc
    adc.w #$000C
    sta.w wScrollPositions+$0E
    lda.w #$000C
    sta.w wScrollLineTable+$01
    lda.w #$000C
    sta.w wScrollLineTable+$03
    lda.w wScrollPositions+$06
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$06
    lda.w wScrollPositions+$0C
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$08
    lda.w wScrollPositions+$04
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$0B
    lda.w wScrollPositions+$0A
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$0D
    sep #$20
    rts
JumpToShortSplit:
    jmp.w WriteShortSplit
CheckFixedSplit:
    lda.w $D977
    and.b #$03
    cmp.b #$01
    beq UseFixedScrollBands
    lda.w $D93E
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.w wScrollPositions+$0A
    clc
    adc.w #$0004
    sta.b dpScrollScratch
    lda.b dpScrollSplitRow
    and.w #$00FF
    asl a
    asl a
    asl a
    sec
    sbc.b dpScrollScratch
    beq SplitBeforeScreen
    bmi SplitBeforeScreen
    cmp.w #$0079                ; A difference of 1..120 fits one initial band.
    bcc JumpToShortSplit
    cmp.w #$00E0
    bcs SplitAfterScreen
    sec                         ; Break a long band into 120 and the remainder.
    sbc.w #$0078
    sep #$20
    sta.w wScrollLineTable+$05
    lda.b #$01
    sta.w wScrollLineTable+$0A
    lda.b #$00
    sta.w wScrollLineTable+$0F
    lda.b #$78
    sta.w wScrollLineTable
    rep #$20
    lda.w wScrollPositions+$06
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$01
    sta.w wScrollLineTable+$06
    lda.w wScrollPositions+$0A
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$03
    sta.w wScrollLineTable+$08
    lda.w wScrollPositions+$04
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$0B
    lda.w wScrollPositions+$0A
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$0D
    sep #$20
    rts
SplitAfterScreen:
    sep #$20
    lda.b #$01
    sta.w wScrollLineTable
    lda.b #$00
    sta.w wScrollLineTable+$05
    rep #$20
    lda.w wScrollPositions+$06
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$01
    lda.w wScrollPositions+$0A
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$03
    sep #$20
    rts
SplitBeforeScreen:
    sep #$20
    lda.b #$01
    sta.w wScrollLineTable
    lda.b #$00
    sta.w wScrollLineTable+$05
    rep #$20
    lda.w wScrollPositions+$04
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$01
    lda.w wScrollPositions+$0A
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$03
    sep #$20
    rts
WriteShortSplit:
    sep #$20
    sta.w wScrollLineTable
    lda.b #$01
    sta.w wScrollLineTable+$05
    lda.b #$00
    sta.w wScrollLineTable+$0A
    rep #$20
    lda.w wScrollPositions+$06
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$01
    lda.w wScrollPositions+$0A
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$03
    lda.w wScrollPositions+$04
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$06
    lda.w wScrollPositions+$0A
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$08
    sep #$20
    rts
BuildScrollLineTableEnd:
.ENDS

; Static. Compare (row word * 8 - BG1 Y - 13) as unsigned.
; Return A8 after writing one or three bands at D780.
.BANK 63 SLOT 0
.ORG $0538
.SECTION "BuildAlternateScrollLines" FORCE
BuildAlternateScrollLines:
    rep #$20
    lda.b dpScrollSplitRow      ; Here the split row is read as a word.
    asl a
    asl a
    asl a
    sec
    sbc.w wScrollPositions+$02
    sec
    sbc.w #$000D
    cmp.w #$0079
    bcc AlternateShortSplit
    cmp.w #$00E0
    bcs AlternateSingleBand
    sec
    sbc.w #$0078
    sep #$20
    sta.w wScrollLineTable+$05
    lda.b #$78
    sta.w wScrollLineTable
    lda.b #$01
    sta.w wScrollLineTable+$0A
    lda.b #$00
    sta.w wScrollLineTable+$0F
    rep #$20
    lda.w wScrollPositions+$06
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$01
    sta.w wScrollLineTable+$06
    lda.w wScrollPositions+$0C
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$03
    sta.w wScrollLineTable+$08
    lda.w wScrollPositions+$08
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$0B
    lda.w wScrollPositions+$0C
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$0D
    sep #$20
    rts
AlternateSingleBand:
    sep #$20
    lda.b #$01
    sta.w wScrollLineTable
    lda.b #$00
    sta.w wScrollLineTable+$05
    rep #$20
    lda.w wScrollPositions+$06
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$01
    lda.w wScrollPositions+$0C
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$03
    sep #$20
    rts
AlternateShortSplit:
    sep #$20
    sta.w wScrollLineTable
    lda.b #$58
    sta.w wScrollLineTable+$05
    lda.b #$01
    sta.w wScrollLineTable+$0A
    lda.b #$00
    sta.w wScrollLineTable+$0F
    rep #$20
    lda.w wScrollPositions+$06
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$01
    lda.w wScrollPositions+$0C
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$03
    lda.w wScrollPositions+$08
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$06
    lda.w wScrollPositions+$0C
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$08
    lda.w wScrollPositions+$04
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$0B
    lda.w wScrollPositions+$0A
    clc
    adc.w #$000C
    sta.w wScrollLineTable+$0D
    sep #$20
    rts
BuildAlternateScrollLinesEnd:
.ENDS

; Static. Configure channel 3 for direct mode 3, two writes to each scroll
; register. Queue its enable bit for DrainRegisterQueue.
.BANK 63 SLOT 0
.ORG $0616
.SECTION "EnableScrollHdma" FORCE
EnableScrollHdma:
    lda.b #$08
    trb.b dpPendingHdma
    lda.b #$03
    sta.l DMAP3
    lda.b #$0F
    sta.l BBAD3
    rep #$20
    lda.w #wScrollLineTable
    sta.l A1TL3
    sep #$20
    lda.b #$7E
    sta.l A1B3
    sta.l DASB3
    lda.b #$08
    tsb.b dpPendingHdma
    rts
EnableScrollHdmaEnd:
.ENDS
