; Mask BG3 for commands 08, 09 and 0A.
.BANK 62 SLOT 0
.ORG $B88B
.SECTION "HideBattleMessageLayer" FORCE
HideBattleMessageLayer:
    lda.w wBattleMessage
    cmp.b #$08
    beq HideBattleMessageLayerAt0F
    cmp.b #$09
    beq HideBattleMessageLayerAt0F
    cmp.b #$0A
    bne HideBattleMessageLayerAt17
HideBattleMessageLayerAt0F:
    lda.w wFeMainScreen
    and.b #$FB
    sta.w wFeMainScreen
HideBattleMessageLayerAt17:
    rts
HideBattleMessageLayerEnd:
.ENDS

; Start both strip sequences at index zero and wait four frames.
.BANK 62 SLOT 0
.ORG $B8A3
.SECTION "QueueBattleTextUpload" FORCE
QueueBattleTextUpload:
    stz.b feUploadPart
    lda.b battleFlags
    ora.b #$04
    sta.b battleFlags
    lda.b #$04
    sta.b feWait
    jsl.l WaitBattleFrames
    rtl
QueueBattleTextUploadEnd:
.ENDS

; Request a refresh but clear it after one frame.
.BANK 62 SLOT 0
.ORG $B8B4
.SECTION "FlushFirstBattleStrip" FORCE
FlushFirstBattleStrip:
    stz.b feUploadPart
    lda.b battleFlags
    ora.b #$04
    sta.b battleFlags
    jsl.l WaitBattleFrame
    lda.b battleFlags
    and.b #$FB
    sta.b battleFlags
    stz.b feUploadPart
    rtl
FlushFirstBattleStripEnd:
.ENDS

; Return zero on a pulse with the word in 12. Initial countdown
; ten then four. Releasing all buttons clears the counter.
.BANK 62 SLOT 0
.ORG $B8C9
.SECTION "ReadBattleRepeat" FORCE
ReadBattleRepeat:
    jsl.l WaitBattleFrame
    ldx.b battleConfirm
    bne ReadBattleRepeatAt0C
    stz.b feRepeatDelay
    bra ReadBattleRepeatAt28
ReadBattleRepeatAt0C:
    lda.b feRepeatDelay
    bne ReadBattleRepeatAt16
    lda.b #$0A
    sta.b feRepeatDelay
    bra ReadBattleRepeatAt20
ReadBattleRepeatAt16:
    dec.b feRepeatDelay
    lda.b feRepeatDelay
    bne ReadBattleRepeatAt28
    lda.b #$04
    sta.b feRepeatDelay
ReadBattleRepeatAt20:
    ldx.b battleConfirm
    stx.b feRepeatKeys
    lda.b #$00
    bra ReadBattleRepeatAt2A
ReadBattleRepeatAt28:
    lda.b #$FF
ReadBattleRepeatAt2A:
    rtl
ReadBattleRepeatEnd:
.ENDS

; Hide BG3, reset pixel and map buffers and upload before revealing.
.BANK 62 SLOT 0
.ORG $B8F4
.SECTION "ResetBattleLayer" FORCE
ResetBattleLayer:
    lda.w wFeMainScreen
    and.b #$FB
    sta.w wFeMainScreen
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    jsl.l QueueBattleTextUpload
    lda.w wFeMainScreen
    ora.b #$04
    sta.w wFeMainScreen
    rtl
ResetBattleLayerEnd:
.ENDS

; Clear all 4000 bytes at 8200 in parallel pages.
.BANK 62 SLOT 0
.ORG $B911
.SECTION "ClearBattlePixels" FORCE
ClearBattlePixels:
    rep #$20
    lda.w #$0000
    tax
    ldy.w #$0080
ClearBattlePixelsLoop09:
    sta.w wFePixels,x
    sta.w $8300,x
    sta.w $8400,x
    sta.w $8500,x
    sta.w $8600,x
    sta.w $8700,x
    sta.w $8800,x
    sta.w $8900,x
    sta.w $8A00,x
    sta.w $8B00,x
    sta.w $8C00,x
    sta.w $8D00,x
    sta.w $8E00,x
    sta.w $8F00,x
    sta.w $9000,x
    sta.w $9100,x
    sta.w $9200,x
    sta.w $9300,x
    sta.w $9400,x
    sta.w $9500,x
    sta.w $9600,x
    sta.w $9700,x
    sta.w $9800,x
    sta.w $9900,x
    sta.w $9A00,x
    sta.w $9B00,x
    sta.w $9C00,x
    sta.w $9D00,x
    sta.w $9E00,x
    sta.w $9F00,x
    sta.w $A000,x
    sta.w $A100,x
    sta.w $A200,x
    sta.w $A300,x
    sta.w $A400,x
    sta.w $A500,x
    sta.w $A600,x
    sta.w $A700,x
    sta.w $A800,x
    sta.w $A900,x
    sta.w $AA00,x
    sta.w $AB00,x
    sta.w $AC00,x
    sta.w $AD00,x
    sta.w $AE00,x
    sta.w $AF00,x
    sta.w $B000,x
    sta.w $B100,x
    sta.w $B200,x
    sta.w $B300,x
    sta.w $B400,x
    sta.w $B500,x
    sta.w $B600,x
    sta.w $B700,x
    sta.w $B800,x
    sta.w $B900,x
    sta.w $BA00,x
    sta.w $BB00,x
    sta.w $BC00,x
    sta.w $BD00,x
    sta.w $BE00,x
    sta.w $BF00,x
    sta.w $C000,x
    sta.w $C100,x
    inx
    inx
    dey
    beq ClearBattlePixelsAtD1
    jmp.w ClearBattlePixelsLoop09
ClearBattlePixelsAtD1:
    sep #$20
    rtl
ClearBattlePixelsEnd:
.ENDS

; Sequential tile numbers from 2000 through 23FF on the BG3 map.
.BANK 62 SLOT 0
.ORG $B9E5
.SECTION "BuildBattleTextMap" FORCE
BuildBattleTextMap:
    rep #$20
    lda.w #$2000
    sta.w $0A97
    lda.w #$2080
    sta.w $0A99
    lda.w #$2100
    sta.w $0A9B
    lda.w #$2180
    sta.w $0A9D
    lda.w #$2200
    sta.w $0A9F
    lda.w #$2280
    sta.w $0AA1
    lda.w #$2300
    sta.w $0AA3
    lda.w #$2380
    sta.w $0AA5
    ldx.w #$0000
    ldy.w #$0080
BuildBattleTextMapLoop38:
    lda.w $0A97
    sta.w wFeTileMap,x
    lda.w $0A99
    sta.w $C300,x
    lda.w $0A9B
    sta.w $C400,x
    lda.w $0A9D
    sta.w $C500,x
    lda.w $0A9F
    sta.w $C600,x
    lda.w $0AA1
    sta.w $C700,x
    lda.w $0AA3
    sta.w $C800,x
    lda.w $0AA5
    sta.w $C900,x
    inc.w $0A97
    inc.w $0A99
    inc.w $0A9B
    inc.w $0A9D
    inc.w $0A9F
    inc.w $0AA1
    inc.w $0AA3
    inc.w $0AA5
    inx
    inx
    dey
    bne BuildBattleTextMapLoop38
    sep #$20
    rtl
BuildBattleTextMapEnd:
.ENDS

; Initialize eight half rows, then 28 rows with alternating attributes.
.BANK 62 SLOT 0
.ORG $BA6D
.SECTION "BuildBattlePanelMap" FORCE
BuildBattlePanelMap:
    rep #$20
    lda.w #$2000
    sta.w $0A97
    lda.w #$2010
    sta.w $0A99
    lda.w #$2020
    sta.w $0A9B
    lda.w #$2030
    sta.w $0A9D
    lda.w #$2040
    sta.w $0A9F
    lda.w #$2050
    sta.w $0AA1
    lda.w #$2060
    sta.w $0AA3
    lda.w #$2070
    sta.w $0AA5
    ldx.w #$0000
    ldy.w #$0010
BuildBattlePanelMapLoop38:
    lda.w $0A97
    sta.w wFeTileMap,x
    lda.w $0A99
    sta.w $C220,x
    lda.w $0A9B
    sta.w $C240,x
    lda.w $0A9D
    sta.w $C260,x
    lda.w $0A9F
    sta.w $C280,x
    lda.w $0AA1
    sta.w $C2A0,x
    lda.w $0AA3
    sta.w $C2C0,x
    lda.w $0AA5
    sta.w $C2E0,x
    inc.w $0A97
    inc.w $0A99
    inc.w $0A9B
    inc.w $0A9D
    inc.w $0A9F
    inc.w $0AA1
    inc.w $0AA3
    inc.w $0AA5
    inx
    inx
    dey
    bne BuildBattlePanelMapLoop38
    lda.w #$2080
    sta.w $0A97
    lda.w #$20A0
    sta.w $0A99
    lda.w #$2CC0
    sta.w $0A9B
    lda.w #$2CE0
    sta.w $0A9D
    lda.w #$2100
    sta.w $0A9F
    lda.w #$2120
    sta.w $0AA1
    lda.w #$2D40
    sta.w $0AA3
    lda.w #$2D60
    sta.w $0AA5
    lda.w #$2180
    sta.w $0AA7
    lda.w #$21A0
    sta.w $0AA9
    lda.w #$2DC0
    sta.w $0AAB
    lda.w #$2DE0
    sta.w $0AAD
    lda.w #$2200
    sta.w $0AAF
    lda.w #$2220
    sta.w $0AB1
    lda.w #$2E40
    sta.w $0AB3
    lda.w #$2E60
    sta.w $0AB5
    lda.w #$2280
    sta.w $0AB7
    lda.w #$22A0
    sta.w $0AB9
    lda.w #$2EC0
    sta.w $0ABB
    lda.w #$2EE0
    sta.w $0ABD
    lda.w #$2300
    sta.w $0ABF
    lda.w #$2320
    sta.w $0AC1
    lda.w #$2F40
    sta.w $0AC3
    lda.w #$2F60
    sta.w $0AC5
    lda.w #$2380
    sta.w $0AC7
    lda.w #$23A0
    sta.w $0AC9
    lda.w #$2FC0
    sta.w $0ACB
    lda.w #$2FE0
    sta.w $0ACD
    ldx.w #$0000
    ldy.w #$0020
BuildBattlePanelMapLoop133:
    lda.w $0A97
    sta.w $C300,x
    lda.w $0A99
    sta.w $C340,x
    lda.w $0A9B
    sta.w $C380,x
    lda.w $0A9D
    sta.w $C3C0,x
    lda.w $0A9F
    sta.w $C400,x
    lda.w $0AA1
    sta.w $C440,x
    lda.w $0AA3
    sta.w $C480,x
    lda.w $0AA5
    sta.w $C4C0,x
    lda.w $0AA7
    sta.w $C500,x
    lda.w $0AA9
    sta.w $C540,x
    lda.w $0AAB
    sta.w $C580,x
    lda.w $0AAD
    sta.w $C5C0,x
    lda.w $0AAF
    sta.w $C600,x
    lda.w $0AB1
    sta.w $C640,x
    lda.w $0AB3
    sta.w $C680,x
    lda.w $0AB5
    sta.w $C6C0,x
    lda.w $0AB7
    sta.w $C700,x
    lda.w $0AB9
    sta.w $C740,x
    lda.w $0ABB
    sta.w $C780,x
    lda.w $0ABD
    sta.w $C7C0,x
    lda.w $0ABF
    sta.w $C800,x
    lda.w $0AC1
    sta.w $C840,x
    lda.w $0AC3
    sta.w $C880,x
    lda.w $0AC5
    sta.w $C8C0,x
    lda.w $0AC7
    sta.w $C900,x
    lda.w $0AC9
    sta.w $C940,x
    lda.w $0ACB
    sta.w $C980,x
    lda.w $0ACD
    sta.w $C9C0,x
    inc.w $0A97
    inc.w $0A99
    inc.w $0A9B
    inc.w $0A9D
    inc.w $0A9F
    inc.w $0AA1
    inc.w $0AA3
    inc.w $0AA5
    inc.w $0AA7
    inc.w $0AA9
    inc.w $0AAB
    inc.w $0AAD
    inc.w $0AAF
    inc.w $0AB1
    inc.w $0AB3
    inc.w $0AB5
    inc.w $0AB7
    inc.w $0AB9
    inc.w $0ABB
    inc.w $0ABD
    inc.w $0ABF
    inc.w $0AC1
    inc.w $0AC3
    inc.w $0AC5
    inc.w $0AC7
    inc.w $0AC9
    inc.w $0ACB
    inc.w $0ACD
    inx
    inx
    dey
    beq BuildBattlePanelMapAt237
    jmp.w BuildBattlePanelMapLoop133
BuildBattlePanelMapAt237:
    sep #$20
    rtl
BuildBattlePanelMapEnd:
.ENDS

; Clear five 0200-byte rows starting at offset X.
.BANK 62 SLOT 0
.ORG $BCA7
.SECTION "ClearBattlePixelBand" FORCE
ClearBattlePixelBand:
    rep #$20
    lda.w #$0000
    ldy.w #$0100
ClearBattlePixelBandLoop08:
    sta.w wFePixels,x
    sta.w $8400,x
    sta.w $8600,x
    sta.w $8800,x
    sta.w $8A00,x
    inx
    inx
    dey
    bne ClearBattlePixelBandLoop08
    sep #$20
    rtl
ClearBattlePixelBandEnd:
.ENDS

; Clear the final 0080 bytes in the first four rows.
.BANK 62 SLOT 0
.ORG $BCC6
.SECTION "ClearBattleRightMargin" FORCE
ClearBattleRightMargin:
    rep #$20
    lda.w #$0000
    tax
    ldy.w #$0040
ClearBattleRightMarginLoop09:
    sta.w $8380,x
    sta.w $8580,x
    sta.w $8780,x
    sta.w $8980,x
    inx
    inx
    dey
    bne ClearBattleRightMarginLoop09
    sep #$20
    rtl
ClearBattleRightMarginEnd:
.ENDS

; Copy 0400 bytes from row 83 to row 82. Exit retaining only
; bit 08 of the drawing flags.
.BANK 62 SLOT 0
.ORG $BCE3
.SECTION "MoveBattleRowPair" FORCE
MoveBattleRowPair:
    ldx.b battleCommand
    phx
    ldx.b battleResult
    phx
    lda.b feTextFlags
    ora.b #$08
    sta.b feTextFlags
    stz.b feColumn
    lda.b battleWorkA
    sta.b feRow
    jsr.w LocateBattlePixels
    ldx.b feBufferAddress
    stx.b battleCommand
    stz.b feColumn
    lda.b battleWorkB
    sta.b feRow
    jsr.w LocateBattlePixels
    ldx.b feBufferAddress
    stx.b battleResult
    rep #$20
    ldy.w #$0000
MoveBattleRowPairLoop2B:
    lda (battleCommand),y
    sta (battleResult),y
    iny
    iny
    cpy.w #$0400
    bne MoveBattleRowPairLoop2B
    sep #$20
    lda.b feTextFlags
    and.b #$08
    sta.b feTextFlags
    plx
    stx.b battleResult
    plx
    stx.b battleCommand
    rts
MoveBattleRowPairEnd:
.ENDS

; Zero BG3 offsets and reset both markers and the palette before waiting.
.BANK 62 SLOT 0
.ORG $BD28
.SECTION "ResetBattleMarkers" FORCE
ResetBattleMarkers:
    lda.b #$00
    sta.w wFeLayerThreeX
    sta.w $191C
    sta.w wFeLayerThreeY
    sta.w $191E
    jsr.w HideBattleMarkers
    jsr.w SetBattleAccentColors
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    jsl.l WaitBattleFrame
    rtl
ResetBattleMarkersEnd:
.ENDS

; Conditionally load three more colors from FE:FC08.
.BANK 62 SLOT 0
.ORG $BD4B
.SECTION "SetBattleAccentColors" FORCE
SetBattleAccentColors:
    rep #$20
    lda.l $FEFC04
    sta.w $CB26
    sep #$20
    lda.w wBattleRequest
    bit.b #$0C
    beq SetBattleAccentColorsAt2B
    rep #$20
    lda.l $FEFC08
    sta.w $CBC2
    lda.l $FEFC0A
    sta.w $CBC4
    lda.l $FEFC0C
    sta.w $CBC6
    sep #$20
SetBattleAccentColorsAt2B:
    rts
SetBattleAccentColorsEnd:
.ENDS

; Copy sixteen colors from FE at the current palette offset.
.BANK 62 SLOT 0
.ORG $BD77
.SECTION "LoadBattlePanelColors" FORCE
LoadBattlePanelColors:
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    ldx.b battleCommand
    phx
    ldx.w wFePaletteOffset
    stx.b battleNamePtr
    lda.b #$FE
    sta.b feTextBank
    ldx.w #$CA00
    stx.b battleCommand
    ldy.w #$0000
LoadBattlePanelColorsLoop1A:
    lda [battleNamePtr],y
    sta (battleCommand),y
    iny
    cpy.w #$0020
    bne LoadBattlePanelColorsLoop1A
    plx
    stx.b battleCommand
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    rtl
LoadBattlePanelColorsEnd:
.ENDS

; Put both markers at Y=E4 and initialize their tile and attribute pairs.
.BANK 62 SLOT 0
.ORG $BDA5
.SECTION "HideBattleMarkers" FORCE
HideBattleMarkers:
    lda.b #$00
    sta.w wFeObjects
    sta.w wFeMarkerX
    lda.b #$E4
    sta.w wFeMarkerY
    sta.w wFeObjectY
    ldx.w #$322E
    stx.w wFeObjectTile
    stx.w wFeMarkerTile
    lda.w wFeObjectBits
    and.b #$FC
    sta.w wFeObjectBits
    rts
HideBattleMarkersEnd:
.ENDS

; Move the second marker and select 322E or 3C2E.
.BANK 62 SLOT 0
.ORG $BDC7
.SECTION "DrawBattleSecondMarker" FORCE
DrawBattleSecondMarker:
    ldx.w #$0004
    jsr.w PlaceBattleMarker
    lda.b $1F
    bit.b #$10
    bne DrawBattleSecondMarkerAt11
    ldx.w #$322E
    bra DrawBattleSecondMarkerAt14
DrawBattleSecondMarkerAt11:
    ldx.w #$3C2E
DrawBattleSecondMarkerAt14:
    stx.w wFeMarkerTile
    rtl
DrawBattleSecondMarkerEnd:
.ENDS

; Use the alternate slot pointer at A4 for object zero.
.BANK 62 SLOT 0
.ORG $BDDF
.SECTION "DrawBattleFirstMarker" FORCE
DrawBattleFirstMarker:
    ldx.b battleSlot
    phx
    ldx.b $A4
    stx.b battleSlot
    ldx.w #$0000
    jsr.w PlaceBattleMarker
    plx
    stx.b battleSlot
    rtl
DrawBattleFirstMarkerEnd:
.ENDS

; Choose slot or list positioning at the 1681 boundary. Mode 0B
; has an exception for 1654 and 0C for 1681.
.BANK 62 SLOT 0
.ORG $BDF0
.SECTION "PlaceBattleMarker" FORCE
PlaceBattleMarker:
    ldy.b battleSlot
    cpy.w #$1681
    bcs PlaceBattleMarkerAt36
    lda.w wBattleMode
    cmp.b #$0B
    bne PlaceBattleMarkerAt15
    ldy.b battleSlot
    cpy.w #$1654
    beq PlaceBattleMarkerAt36
PlaceBattleMarkerAt15:
    ldy.w #$0004
    lda (battleSlot),y
    sec
    sbc.b #$02
    cpx.w #$0000
    bne PlaceBattleMarkerAt23
    dec a
PlaceBattleMarkerAt23:
    asl a
    asl a
    asl a
    sta.w wFeObjects,x
    ldy.w #$0003
    lda (battleSlot),y
    asl a
    asl a
    asl a
    sta.w wFeObjectY,x
    bra PlaceBattleMarkerAt6D
PlaceBattleMarkerAt36:
    lda.w wBattleMode
    cmp.b #$0C
    bne PlaceBattleMarkerAt48
    ldy.b battleSlot
    cpy.w #$1681
    bne PlaceBattleMarkerAt48
    lda.b #$00
    bra PlaceBattleMarkerAt50
PlaceBattleMarkerAt48:
    ldy.w #$0004
    lda (battleSlot),y
    beq PlaceBattleMarkerAt50
    dec a
PlaceBattleMarkerAt50:
    asl a
    asl a
    asl a
    sta.w wFeObjects,x
    ldy.w #$0008
    lda (battleSlot),y
    lsr a
    lsr a
    sta.b battleWorkA
    ldy.w #$0003
    lda (battleSlot),y
    clc
    adc.b battleWorkA
    asl a
    asl a
    asl a
    sta.w wFeObjectY,x
PlaceBattleMarkerAt6D:
    rts
PlaceBattleMarkerEnd:
.ENDS

; Second marker at x=6, y=32 + 16*row.
.BANK 62 SLOT 0
.ORG $BE5E
.SECTION "PlaceBattleRowMarker" FORCE
PlaceBattleRowMarker:
    lda.b #$06
    sta.w wFeMarkerX
    lda.b $2A
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b #$20
    sta.w wFeMarkerY
    ldx.w #$322E
    stx.w wFeMarkerTile
    rtl
PlaceBattleRowMarkerEnd:
.ENDS

; Use the fixed zero byte at BEBA and WMDATA to erase 2000..283F.
.BANK 62 SLOT 0
.ORG $BE76
.SECTION "ClearBattleWorkspace" FORCE
ClearBattleWorkspace:
    lda.b #$00
    sta.l MDMAEN
    rep #$20
    lda.w #$2000
    sta.l $002181
    lda.w #BattleClearByte
    sta.l A1TL0
    lda.w #$0840
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l $002183
    lda.b #$08
    sta.l DMAP0
    lda.b #$80
    sta.l BBAD0
    lda.b #$FE
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$00
    sta.l MDMAEN
    rtl
ClearBattleWorkspaceEnd:
.ENDS

; Two indirect HDMA descriptors. Each covers two 112-line runs
; and selects either BG3 vertical or horizontal scroll.
.BANK 62 SLOT 0
.ORG $BEBB
.SECTION "PrepareBattleScroll" FORCE
PrepareBattleScroll:
    ldx.w #$0000
    ldy.w #$0002
PrepareBattleScrollLoop06:
    lda.b #$F0
    sta.w wFeVerticalLines,x
    sta.w $1931,x
    stz.w $1934,x
    rep #$20
    txa
    clc
    adc.w #$0007
    tax
    sep #$20
    dey
    bne PrepareBattleScrollLoop06
    lda.b #$42
    sta.w wFeChannels
    lda.b #$12
    sta.w $1923
    ldx.w #$192E
    stx.w $1924
    lda.b #$7E
    sta.w $1926
    lda.b #$7E
    sta.w $1927
    ldx.w #$2580
    stx.w $192F
    ldx.w #$2660
    stx.w $1932
    lda.b #$42
    sta.w $1928
    lda.b #$11
    sta.w $1929
    ldx.w #$1935
    stx.w $192A
    lda.b #$7E
    sta.w $192C
    lda.b #$7E
    sta.w $192D
    ldx.w #$2580
    stx.w $1936
    ldx.w #$2660
    stx.w $1939
    rtl
PrepareBattleScrollEnd:
.ENDS
