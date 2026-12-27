; Used by the alternate tile upload at 656E.
.BANK 63 SLOT 0
.ORG $5A86
.SECTION "UnpackFourPlanesLong" FORCE
UnpackFourPlanesLong:
    jsr.w UnpackFourPlanes
    rtl
UnpackFourPlanesLongEnd:
.ENDS

; No live caller established. The two source addresses
; are 22 bytes apart and each transfer is eleven tile words.
; The low byte of 0960 at 650B follows the title RTS.
.BANK 63 SLOT 0
.ORG $6537
.SECTION "QueueTitleExtraRows" FORCE
QueueTitleExtraRows:
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    sta.b $08,x
    stz.b $10,x
    lda.b #$FF
    sta.b $05,x
    sta.b $0D,x
    rep #$20
    lda.w #$52AB
    sta.b $01,x
    lda.w #$52CB
    sta.b $09,x
    lda.w #$650B                ; Low word of TitleExtraRows.
    sta.b dpPadTwoHeld,x
    lda.w #$6521                ; Second row begins eleven words later.
    sta.b $0B,x
    lda.w #$0016
    sta.b $06,x
    sta.b $0E,x
    txa
    clc
    adc.w #$0010
    sta.b dpQueue0100Cursor
    sep #$20
    rtl
QueueTitleExtraRowsEnd:
.ENDS

; Unpack EB:E2A2 to 7F and upload 02C0 bytes to VRAM 1600.
.BANK 63 SLOT 0
.ORG $656E
.SECTION "UploadTitleExtraTiles" FORCE
UploadTitleExtraTiles:
    rep #$20
    lda.w #$E2A2
    sta.b dpScreenColumns
    sep #$20
    lda.b #$EB
    sta.b $98
    jsl.l UnpackFourPlanesLong
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.w #$1600
    sta.l VMADDL
    ldx.w #$0000
UploadTitleExtraTilesLoop23:
    lda.l $7F0000,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$02C0
    bne UploadTitleExtraTilesLoop23
    sep #$20
    rtl
UploadTitleExtraTilesEnd:
.ENDS

; Reset scroll and DMA. Send a 64 by 32 map to 5000 and
; one screen to 5800 before calling the secondary setup.
.BANK 63 SLOT 0
.ORG $6806
.SECTION "DrawFieldModeOne" FORCE
DrawFieldModeOne:
    stz.b dpPendingHdma
    stz.b $08
    lda.b #$00
    sta.l MDMAEN
    sta.l HDMAEN
    sta.l BG1HOFS
    sta.l BG1HOFS
    sta.l BG1VOFS
    sta.l BG1VOFS
    sta.l BG2HOFS
    sta.l BG2HOFS
    sta.l BG2VOFS
    sta.l BG2VOFS
    sta.l BG3HOFS
    sta.l BG3HOFS
    sta.l BG3VOFS
    sta.l BG3VOFS
    rep #$20
    lda.w wMapLayerOne
    sta.b dpScreenStart
    lda.w #$5000
    sta.b dpScreenVram
    lda.w #$0001
    sta.b dpScreenRows
    sep #$20
    lda.b #$7F
    sta.b dpScreenBank
    jsr.w WriteFieldScreenPairs
    rep #$20
    lda.w wMapLayerTwo
    sta.b dpScreenStart
    lda.w #$5800
    sta.b dpScreenVram
    sep #$20
    lda.b #$7F
    sta.b dpScreenBank
    jsr.w WriteFieldScreen
    lda.b #$06
    sta.b dpScreenSource
    jsl.l DarkenTimedGroups
    rtl
DrawFieldModeOneEnd:
.ENDS

; BG1SC=53, BG2SC=63, BG3SC=28. Load four screens per
; plane from a 64-word stride in bank 7F.
.BANK 63 SLOT 0
.ORG $687C
.SECTION "DrawReservedField" FORCE
DrawReservedField:
    stz.b dpPendingHdma
    stz.b $08
    lda.b #$00
    sta.l MDMAEN
    sta.l HDMAEN
    sta.l BG1HOFS
    sta.l BG1HOFS
    sta.l BG1VOFS
    sta.l BG1VOFS
    sta.l BG2HOFS
    sta.l BG2HOFS
    sta.l BG2VOFS
    sta.l BG2VOFS
    sta.l BG3HOFS
    sta.l BG3HOFS
    sta.l BG3VOFS
    sta.l BG3VOFS
    lda.b #$53
    sta.l BG1SC
    lda.b #$63
    sta.l BG2SC
    lda.b #$28
    sta.l BG3SC
    rep #$20
    lda.w wMapLayerOne
    sta.b dpScreenStart
    lda.w #$5000
    sta.b dpScreenVram
    lda.w #$0002
    sta.b dpScreenRows
    sep #$20
    lda.b #$7F
    sta.b dpScreenBank
    jsr.w WriteFieldScreenPairs
    rep #$20
    lda.w wMapLayerTwo
    sta.b dpScreenStart
    lda.w #$6000
    sta.b dpScreenVram
    lda.w #$0002
    sta.b dpScreenRows
    sep #$20
    lda.b #$7F
    sta.b dpScreenBank
    jsr.w WriteFieldScreenPairs
    rtl
DrawReservedFieldEnd:
.ENDS

; Send two 32-column halves in succession. Step 0080 per
; row in bytes and 1000 for the next pair of screens.
.BANK 63 SLOT 0
.ORG $6901
.SECTION "WriteFieldScreenPairs" FORCE
WriteFieldScreenPairs:
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.b dpScreenVram
    sta.l VMADDL
WriteFieldScreenPairsLoop0E:
    lda.w #$0002
    sta.b dpScreenColumns
WriteFieldScreenPairsLoop13:
    lda.b dpScreenStart
    sta.b dpScreenSource
    ldx.w #$0020
WriteFieldScreenPairsLoop1A:
    ldy.w #$0000
WriteFieldScreenPairsLoop1D:
    lda [dpScreenSource],y
    sta.l VMDATAL
    iny
    iny
    cpy.w #$0040
    bne WriteFieldScreenPairsLoop1D
    lda.b dpScreenSource
    clc
    adc.w #$0080
    sta.b dpScreenSource
    dex
    bne WriteFieldScreenPairsLoop1A
    lda.b dpScreenStart
    clc
    adc.w #$0040
    sta.b dpScreenStart
    dec.b dpScreenColumns
    bne WriteFieldScreenPairsLoop13
    lda.b dpScreenStart
    clc
    adc.w #$0F80
    sta.b dpScreenStart
    dec.b dpScreenRows
    bne WriteFieldScreenPairsLoop0E
    sep #$20
    rts
WriteFieldScreenPairsEnd:
.ENDS

; Upload one 0800-byte screen at the requested address.
.BANK 63 SLOT 0
.ORG $6951
.SECTION "WriteFieldScreen" FORCE
WriteFieldScreen:
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.b dpScreenVram
    sta.l VMADDL
    lda.b dpScreenStart
    sta.b dpScreenSource
    ldy.w #$0000
WriteFieldScreenLoop15:
    lda [dpScreenSource],y
    sta.l VMDATAL
    iny
    iny
    cpy.w #$0800
    bne WriteFieldScreenLoop15
    sep #$20
    rts
WriteFieldScreenEnd:
.ENDS

; The live entry always branches back to the preceding RTL.
.BANK 63 SLOT 0
.ORG $69A5
.SECTION "SkipRasterMeter" FORCE
SkipRasterMeter:
    bra ReturnFromRasterMeter
SkipRasterMeterEnd:
.ENDS

; Skipped pad-two diagnostic. Capture the peak scanline
; through the PPU latch and darken its brightness entry.
; Bit 10 clears the previous maximum.
.BANK 63 SLOT 0
.ORG $69A7
.SECTION "DrawRasterMeter" FORCE
DrawRasterMeter:
    lda.b dpPadTwoHeld
    bit.b #$20
    beq ReturnFromRasterMeter
    bit.b #$10
    beq DrawRasterMeterAt1E
    lda.w wRasterPeak
    rep #$20
    and.w #$00FF
    tax
    lda.w #$000F
    sep #$20
    sta.w wByteScanlines,x
    stz.w wRasterPeak
DrawRasterMeterAt1E:
    lda.b #$01
    trb.b dpPendingHdma
    lda.b #$40
    sta.l DMAP0
    lda.b #$00
    sta.l BBAD0
    lda.l STAT78
    lda.l SLHV
    lda.l OPVCT
    pha
    lda.l OPVCT
    and.b #$01
    beq DrawRasterMeterAt48
    pla
    lda.b #$FF
    bra DrawRasterMeterAt49
DrawRasterMeterAt48:
    pla
DrawRasterMeterAt49:
    cmp.w wRasterPeak
    bcc DrawRasterMeterAt72
    pha
    lda.w wRasterPeak
    rep #$20
    and.w #$00FF
    tax
    lda.w #$000F
    sep #$20
    sta.w wByteScanlines,x
    pla
    sta.w wRasterPeak
    rep #$20
    and.w #$00FF
    tax
    lda.w #$0001
    sep #$20
    sta.w wByteScanlines,x
DrawRasterMeterAt72:
    rep #$20
    lda.w #$CA98
    sta.l A1TL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    sta.l DASB0
    lda.b #$01
    tsb.b dpPendingHdma
    rtl
DrawRasterMeterEnd:
.ENDS
