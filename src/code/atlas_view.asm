; Split D9:C000..C00F into three adjacent bytes per color. Returns A16.
.BANK 5 SLOT 0
.ORG $0CB5
.SECTION "ExpandAtlasColors" FORCE
ExpandAtlasColors:
    sep #$20
    ldx.w #$C000
    stx.b $75
    lda.b #$D9
    sta.b $77
    rep #$20
    ldx.w #$0000
    ldy.w #$0000
ExpandAtlasColorsLoop13:
    lda [$75],y
    sta.b $06
    iny
    iny
    jsr.w SplitAtlasBgr
    lda.b $06
    sta.w wAtlasColors,x
    inx
    inx
    lda.b $08
    sta.w wAtlasColors,x
    inx
    cpy.w #$0010
    bne ExpandAtlasColorsLoop13
    rts
ExpandAtlasColorsEnd:
.ENDS

; Skip while the port command is occupied. Send F2, then 18 with
; effect ID in 06 and level 7F.
.BANK 5 SLOT 0
.ORG $0CE4
.SECTION "RequestAtlasEffect" FORCE
RequestAtlasEffect:
    php
    sep #$20
    lda.l cpuMailbox
    bne RequestAtlasEffectAt2F
    lda.b #$F2
    sta.l cpuMailbox
    lda.b #$01
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
    lda.b #$18
    sta.l cpuMailbox
    lda.b $06
    sta.l cpuMailboxArg
    lda.b #$7F
    sta.l cpuMailboxParam
    jsl.l ProcessSoundCommand
RequestAtlasEffectAt2F:
    plp
    rts
RequestAtlasEffectEnd:
.ENDS

; Timed mode holds back one brightness level per frame.
.BANK 5 SLOT 0
.ORG $0D15
.SECTION "AdjustTimedAtlasFade" FORCE
AdjustTimedAtlasFade:
    sep #$20
    lda.w wAtlasAuto
    bne AdjustTimedAtlasFadeAt08
    rts
AdjustTimedAtlasFadeAt08:
    dec.b menuVideoShadow
    lda.b menuVideoShadow
    cmp.b #$0F
    bne AdjustTimedAtlasFadeAt1D
    lda.b #$96
    sta.w wAtlasActorDelay
    lda.b #$E6
    sta.w wAtlasActorX
    stz.w wAtlasActorY
AdjustTimedAtlasFadeAt1D:
    rts
AdjustTimedAtlasFadeEnd:
.ENDS

; Run the main clock, then optional BG2 distortion and color cycle.
.BANK 5 SLOT 0
.ORG $0D33
.SECTION "UpdateAtlasLighting" FORCE
UpdateAtlasLighting:
    sep #$20
    jsr.w AdvanceAtlasClock
    lda.w wAtlasExtra
    beq UpdateAtlasLightingAt0D
    jsr.w AnimateAtlasOffsets
UpdateAtlasLightingAt0D:
    rts
UpdateAtlasLightingEnd:
.ENDS

; Offset sixteen BG2 rows with two waves at different speeds.
; From 4C44 rotate fifteen of the sixteen RGB triples.
; From 4DBC also limit the blue level with a triangle wave.
.BANK 5 SLOT 0
.ORG $0D61
.SECTION "AnimateAtlasOffsets" FORCE
AnimateAtlasOffsets:
    rep #$20
    lda.w wAtlasClock
    cmp.w #$4DBC
    bcc AnimateAtlasOffsetsAt2C
    sep #$20
    lda.w wAtlasPulse
    inc a
    and.b #$7F
    sta.w wAtlasPulse
    cmp.b #$40
    bcc AnimateAtlasOffsetsAt1F
    lda.b #$7F
    sec
    sbc.w wAtlasPulse
AnimateAtlasOffsetsAt1F:
    lsr a
    lsr a
    clc
    adc.b #$0B
    cmp.w wAtlasBlue
    bcs AnimateAtlasOffsetsAt2C
    sta.w wAtlasBlue
AnimateAtlasOffsetsAt2C:
    sep #$20
    jsr.w BuildAtlasGradient
    lda.w wAtlasWaveA
    inc a
    and.b #$3F
    sta.w wAtlasWaveA
    lsr a
    lsr a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    ldy.w #$0000
AnimateAtlasOffsetsLoop47:
    lda.l AtlasWaveX,x
    phx
    ldx.w wAtlasClock
    cpx.w #$4C44
    bcs AnimateAtlasOffsetsAt56
    lda.b #$00
AnimateAtlasOffsetsAt56:
    plx
    sta.w wAtlasXOffsets,y
    iny
    lda.b #$00
    sta.w wAtlasXOffsets,y
    iny
    iny
    iny
    inx
    cpx.w #$0010
    bne AnimateAtlasOffsetsAt6C
    ldx.w #$0000
AnimateAtlasOffsetsAt6C:
    cpy.w #$0040
    bne AnimateAtlasOffsetsLoop47
    lda.w wAtlasWaveB
    inc a
    and.b #$7F
    sta.w wAtlasWaveB
    lsr a
    lsr a
    lsr a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    ldy.w #$0000
AnimateAtlasOffsetsLoop88:
    lda.l AtlasWaveY,x
    rep #$20
    and.w #$00FF
    eor.w #$FFFF
    inc a
    phx
    ldx.w wAtlasClock
    cpx.w #$4C44
    bcs AnimateAtlasOffsetsAtA1
    lda.w #$0000
AnimateAtlasOffsetsAtA1:
    plx
    sta.w wAtlasYOffsets,y
    sep #$20
    iny
    iny
    iny
    iny
    inx
    cpx.w #$0010
    bne AnimateAtlasOffsetsAtB4
    ldx.w #$0000
AnimateAtlasOffsetsAtB4:
    cpy.w #$0040
    bne AnimateAtlasOffsetsLoop88
    ldx.w wAtlasClock
    cpx.w #$4C44
    bcc AnimateAtlasOffsetsAt108
    lda.w wAtlasCycle
    inc a
    and.b #$7F
    sta.w wAtlasCycle
    lsr a
    lsr a
    lsr a
    rep #$20
    and.w #$00FF
    sta.b $38
    asl a
    clc
    adc.b $38
    tax
    sep #$20
    lda.b #$0F
    sta.b $38
    ldy.w #$0003
AnimateAtlasOffsetsLoopE2:
    lda.w wAtlasCycleColors,x
    sta.w wAtlasColors,y
    inx
    iny
    lda.w wAtlasCycleColors,x
    sta.w wAtlasColors,y
    inx
    iny
    lda.w wAtlasCycleColors,x
    sta.w wAtlasColors,y
    inx
    iny
    cpx.w #$0030
    bne AnimateAtlasOffsetsAt102
    ldx.w #$0000
AnimateAtlasOffsetsAt102:
    dec.b $38
    bne AnimateAtlasOffsetsLoopE2
    bra AnimateAtlasOffsetsAt10B
AnimateAtlasOffsetsAt108:
    jsr.w ExpandAtlasColors
AnimateAtlasOffsetsAt10B:
    rts
AnimateAtlasOffsetsEnd:
.ENDS

; Enable extra assets only for low nibble four.
.BANK 5 SLOT 0
.ORG $0E6D
.SECTION "DetectAtlasOverlay" FORCE
DetectAtlasOverlay:
    sep #$20
    lda.w wAtlasFlags
    and.b #$0F
    cmp.b #$04
    bne DetectAtlasOverlayAt10
    lda.b #$01
    sta.w wAtlasExtra
DetectAtlasOverlayAt10:
    rts
DetectAtlasOverlayEnd:
.ENDS

; Decrement that nibble and set F46A bit 7 when leaving in [55F0,8660).
.BANK 5 SLOT 0
.ORG $0E7E
.SECTION "ConsumeAtlasOverlay" FORCE
ConsumeAtlasOverlay:
    sep #$20
    ldx.w wAtlasClock
    cpx.w #$8660
    bcs ConsumeAtlasOverlayAt23
    cpx.w #$55F0
    bcc ConsumeAtlasOverlayAt23
    lda.w wAtlasFlags
    and.b #$0F
    cmp.b #$04
    bne ConsumeAtlasOverlayAt23
    dec.w wAtlasFlags
    lda.w wPackedFlags
    ora.b #$80
    sta.w wPackedFlags
ConsumeAtlasOverlayAt23:
    rts
ConsumeAtlasOverlayEnd:
.ENDS

; On all four bits of 3030, blank, disable NMI and request F0 before reset.
.BANK 5 SLOT 0
.ORG $0EA2
.SECTION "CheckAtlasReset" FORCE
CheckAtlasReset:
    php
    rep #$20
    lda.w #$3030
    and.b menuPadHeld
    cmp.w #$3030
    bne CheckAtlasResetAt29
    sep #$20
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$F0
    sta.l cpuMailbox
    jsl.l ProcessSoundCommand
    jml.l $00FF00
CheckAtlasResetAt29:
    plp
    rts
CheckAtlasResetEnd:
.ENDS

; Carry frames into seconds, minutes and hours. Cap the hour at 99.
.BANK 5 SLOT 0
.ORG $0ECD
.SECTION "TickAtlasPlayClock" FORCE
TickAtlasPlayClock:
    sep #$20
    inc.w wPlayFrames
    lda.w wPlayFrames
    cmp.b #$3C
    bcc TickAtlasPlayClockAt38
    stz.w wPlayFrames
    inc.w wPlaySeconds
    lda.w wPlaySeconds
    cmp.b #$3C
    bcc TickAtlasPlayClockAt38
    stz.w wPlaySeconds
    inc.w wPlayMinutes
    lda.w wPlayMinutes
    cmp.b #$3C
    bcc TickAtlasPlayClockAt38
    stz.w wPlayMinutes
    inc.w wPlayHours
    lda.w wPlayHours
    cmp.b #$64
    bcc TickAtlasPlayClockAt38
    lda.b #$63
    sta.w wPlayHours
TickAtlasPlayClockAt38:
    rts
TickAtlasPlayClockEnd:
.ENDS

; Static helper. Use total whole seconds modulo 598 times 60.
; Extra mode forces 2710. Current setup uses a constant instead.
.BANK 5 SLOT 0
.ORG $0F06
.SECTION "ComputeAtlasClockFromSave" FORCE
ComputeAtlasClockFromSave:
    sep #$20
    lda.w wPlayMinutes
    sta.b $3C
    stz.b $3D
    lda.w wPlaySeconds
    sta.b $3E
    lda.w wPlayHours
    sta.b $0A
    rep #$20
    lda.w #$003C
    sta.b $06
    jsr.w AtlasMultiply
    lda.b $06
    clc
    adc.b $3C
    sta.b $06
    sep #$20
    lda.b #$3C
    sta.b $0A
    jsr.w AtlasMultiply
    lda.b $06
    clc
    adc.b $3E
    sta.b $06
    lda.b $07
    adc.b #$00
    sta.b $07
    lda.b $08
    adc.b #$00
    sta.b $08
    ldy.w #$0256
    sty.b $0A
    stz.b $0C
    jsr.w AtlasDivide24
    ldy.b $3C
    sty.b $06
    lda.b #$3C
    sta.b $0A
    jsr.w AtlasMultiply
    ldy.b $06
    sty.w wAtlasClock
    lda.w wAtlasExtra
    beq ComputeAtlasClockFromSaveAt65
    ldy.w #$2710
    sty.w wAtlasClock
ComputeAtlasClockFromSaveAt65:
    rts
ComputeAtlasClockFromSaveEnd:
.ENDS

; Put E0 in the Y byte of each of 128 objects, two at a time.
.BANK 5 SLOT 0
.ORG $0F6C
.SECTION "HideAtlasSprites" FORCE
HideAtlasSprites:
    php
    sep #$20
    ldx.w #$0000
    lda.b #$40
    sta.b $38
    lda.b #$E0
HideAtlasSpritesLoop0C:
    sta.w wAtlasOamY,x
    inx
    inx
    inx
    inx
    sta.w wAtlasOamY,x
    inx
    inx
    inx
    inx
    dec.b $38
    bne HideAtlasSpritesLoop0C
    plp
    rts
HideAtlasSpritesEnd:
.ENDS

; Convert eight bitplanes into 64 chunky indices for a high-lane
; DMA to 64*(1+7*y+x). Draw a BF border on exterior tile edges.
.BANK 5 SLOT 0
.ORG $0F8C
.SECTION "BuildAtlasZoomTile" FORCE
BuildAtlasZoomTile:
    rep #$20
    lda.w wAtlasTileX
    and.w #$00FF
    sta.b $4A
    lda.w wAtlasTileY
    and.w #$00FF
    sta.b $48
    asl a
    asl a
    asl a
    sec
    sbc.b $48
    clc
    adc.b $4A
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0040
    sta.w $3BCC
    lda.w #$3B4A
    sta.w $3BCA
    lda.w #$0040
    sta.w $3BCE
    lda.w #$1900
    sta.w $3BD0
    stz.w wAtlasPixelX
    sep #$20
    jsr.w FindAtlasSourcePixel
    ldx.w #$0000
    lda.b #$08
    sta.b $1E
    lda.b #$08
    sta.b $22
BuildAtlasZoomTileLoop4D:
    lda.b $39
    and.b #$08
    beq BuildAtlasZoomTileAt57
    lda.b #$00
    bra BuildAtlasZoomTileAtCD
BuildAtlasZoomTileAt57:
    lda.b $38
    inc a
    stz.b $48
    lda [$78]
    and.b $44
    beq BuildAtlasZoomTileAt64
    inc.b $48
BuildAtlasZoomTileAt64:
    ldy.w #$0001
    lda [$78],y
    and.b $44
    beq BuildAtlasZoomTileAt71
    inc.b $48
    inc.b $48
BuildAtlasZoomTileAt71:
    ldy.w #$0010
    lda [$78],y
    and.b $44
    beq BuildAtlasZoomTileAt80
    lda.b $48
    ora.b #$04
    sta.b $48
BuildAtlasZoomTileAt80:
    ldy.w #$0011
    lda [$78],y
    and.b $44
    beq BuildAtlasZoomTileAt8F
    lda.b $48
    ora.b #$08
    sta.b $48
BuildAtlasZoomTileAt8F:
    ldy.w #$0020
    lda [$78],y
    and.b $44
    beq BuildAtlasZoomTileAt9E
    lda.b $48
    ora.b #$10
    sta.b $48
BuildAtlasZoomTileAt9E:
    ldy.w #$0021
    lda [$78],y
    and.b $44
    beq BuildAtlasZoomTileAtAD
    lda.b $48
    ora.b #$20
    sta.b $48
BuildAtlasZoomTileAtAD:
    ldy.w #$0030
    lda [$78],y
    and.b $44
    beq BuildAtlasZoomTileAtBC
    lda.b $48
    ora.b #$40
    sta.b $48
BuildAtlasZoomTileAtBC:
    ldy.w #$0031
    lda [$78],y
    and.b $44
    beq BuildAtlasZoomTileAtCB
    lda.b $48
    ora.b #$80
    sta.b $48
BuildAtlasZoomTileAtCB:
    lda.b $48
BuildAtlasZoomTileAtCD:
    sta.w wAtlasPacket,x
    inx
    inc.w wAtlasPixelX
    lsr.b $44
    bne BuildAtlasZoomTileAtDB
    jsr.w FindAtlasSourcePixel
BuildAtlasZoomTileAtDB:
    dec.b $1E
    beq BuildAtlasZoomTileAtE2
    brl BuildAtlasZoomTileLoop4D
BuildAtlasZoomTileAtE2:
    stz.w wAtlasPixelX
    lda.b #$08
    sta.b $1E
    inc.w wAtlasPixelY
    jsr.w FindAtlasSourcePixel
    dec.b $22
    beq BuildAtlasZoomTileAtF6
    brl BuildAtlasZoomTileLoop4D
BuildAtlasZoomTileAtF6:
    ldx.w #$0000
    lda.w wAtlasTileY
    beq BuildAtlasZoomTileAt105
    ldx.w #$0038
    cmp.b #$06
    bne BuildAtlasZoomTileAt117
BuildAtlasZoomTileAt105:
    lda.b #$04
    sta.b $38
    lda.b #$BF
BuildAtlasZoomTileLoop10B:
    sta.w wAtlasPacket,x
    inx
    sta.w wAtlasPacket,x
    inx
    dec.b $38
    bne BuildAtlasZoomTileLoop10B
BuildAtlasZoomTileAt117:
    ldx.w #$0000
    lda.w wAtlasTileX
    beq BuildAtlasZoomTileAt126
    ldx.w #$0007
    cmp.b #$06
    bne BuildAtlasZoomTileAt144
BuildAtlasZoomTileAt126:
    lda.b #$08
    sta.b $38
    lda.b #$BF
    sta.w wAtlasPacket,x
    sta.w $3B52,x
    sta.w $3B5A,x
    sta.w $3B62,x
    sta.w $3B6A,x
    sta.w $3B72,x
    sta.w $3B7A,x
    sta.w $3B82,x
BuildAtlasZoomTileAt144:
    rts
BuildAtlasZoomTileEnd:
.ENDS

; Combine origin, tile and pixel offsets. Limit source to 30 by 15.
; Select a nine-bit tile from F9, then D8 row pointer and MSB mask.
; 0FFF supplies transparent pixels.
.BANK 5 SLOT 0
.ORG $10D1
.SECTION "FindAtlasSourcePixel" FORCE
FindAtlasSourcePixel:
    sep #$20
    phx
    lda.w wAtlasTileX
    asl a
    asl a
    asl a
    clc
    adc.w wAtlasOriginX
    clc
    adc.w wAtlasPixelX
    lsr a
    lsr a
    lsr a
    cmp.b #$1E
    bcc FindAtlasSourcePixelAt20
    ldx.w #$0FFF
    stx.b $38
    brl FindAtlasSourcePixelAt8D
FindAtlasSourcePixelAt20:
    sta.b $06
    stz.b $07
    lda.w wAtlasTileY
    asl a
    asl a
    asl a
    clc
    adc.w wAtlasOriginY
    clc
    adc.w wAtlasPixelY
    lsr a
    lsr a
    lsr a
    cmp.b #$0F
    bcc FindAtlasSourcePixelAt40
    ldx.w #$0FFF
    stx.b $38
    bra FindAtlasSourcePixelAt8D
FindAtlasSourcePixelAt40:
    sta.b $0A
    stz.b $0B
    rep #$20
    lda.b $0A
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b $06
    asl a
    tax
    lda.w wAtlasPage
    and.w #$000F
    bne FindAtlasSourcePixelAt60
    txa
    clc
    adc.w #$0800
    tax
FindAtlasSourcePixelAt60:
    lda.l $F9F000,x
    and.w #$01FF
    sta.b $38
    lda.w wAtlasPixelY
    clc
    adc.w wAtlasOriginY
    and.w #$0007
    asl a
    sta.b $44
    lda.b $38
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0000
    clc
    adc.b $44
    sta.b $78
    sep #$20
    lda.b #$D8
    sta.b $7A
FindAtlasSourcePixelAt8D:
    lda.b #$80
    sta.b $44
    lda.w wAtlasPixelX
    clc
    adc.w wAtlasOriginX
    and.b #$07
    sta.b $48
    beq FindAtlasSourcePixelAtA7
    lda.b #$80
FindAtlasSourcePixelLoopA0:
    lsr a
    dec.b $48
    bne FindAtlasSourcePixelLoopA0
    sta.b $44
FindAtlasSourcePixelAtA7:
    plx
    rts
FindAtlasSourcePixelEnd:
.ENDS

; Initialize crop origin from 06 and 0A and clear both pairs of indices.
.BANK 5 SLOT 0
.ORG $117A
.SECTION "SetAtlasZoomOrigin" FORCE
SetAtlasZoomOrigin:
    sep #$20
    stz.w wAtlasPixelX
    stz.w wAtlasPixelY
    stz.w wAtlasTileX
    stz.w wAtlasTileY
    lda.b $06
    sta.w wAtlasOriginX
    lda.b $0A
    sta.w wAtlasOriginY
    rts
SetAtlasZoomOriginEnd:
.ENDS

; Zero ID emits 224 closed windows. Otherwise prepare a pair
; of edges for the highlighted region using the screen origin.
.BANK 5 SLOT 0
.ORG $1193
.SECTION "DrawAtlasSelection" FORCE
DrawAtlasSelection:
    sep #$20
    lda.b $06
    bne DrawAtlasSelectionAt2C
    ldy.w #$0000
    lda.b #$70
    sta.b $38
DrawAtlasSelectionLoop0D:
    lda.b #$FF
    sta.w wAtlasWindows,y
    iny
    lda.b #$00
    sta.w wAtlasWindows,y
    iny
    lda.b #$FF
    sta.w wAtlasWindows,y
    iny
    lda.b #$00
    sta.w wAtlasWindows,y
    iny
    dec.b $38
    bne DrawAtlasSelectionLoop0D
    brl RasterizeAtlasSelectionAt12
DrawAtlasSelectionAt2C:
    lda.b #$01
    sta.b $38
    lda.b $06
    jsr.w AtlasSelectionBit
    cmp.b #$00
    bne DrawAtlasSelectionAt3D
    lda.b #$41
    sta.b $38
DrawAtlasSelectionAt3D:
    lda.b $38
    sta.w $374F
    rep #$20
    lda.w wAtlasXMin
    and.w #$00FF
    clc
    adc.w #$0008
    adc.w wAtlasBias
    sta.w $3D11
    lda.w wAtlasXMax
    and.w #$00FF
    clc
    adc.w #$0008
    adc.w wAtlasBias
    sta.w $3D19
    lda.w wAtlasYMin
    and.w #$00FF
    clc
    adc.w #$004A
    sta.w $3D13
    sta.w $3D1B
    lda.w wAtlasYMax
    sec
    sbc.w wAtlasYMin
    and.w #$00FF
    sta.l WRDIVL
    sep #$20
    lda.b #$05
    sta.l WRDIVB
    rep #$20
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda.l RDDIVL
    sta.b $38
    lda.w wAtlasXMin
    and.w #$00FF
    sec
    sbc.b $38
    clc
    adc.w #$0008
    adc.w wAtlasBias
    sta.w $3D15
    lda.w wAtlasXMax
    and.w #$00FF
    clc
    adc.b $38
    adc.w #$0008
    adc.w wAtlasBias
    sta.w $3D1D
    lda.w wAtlasYMax
    and.w #$00FF
    clc
    adc.w #$004A
    sta.w $3D17
    sta.w $3D1F
    sep #$20
    brl RasterizeAtlasSelection
DrawAtlasSelectionEnd:
.ENDS

; Compute two depths around the target center and project
; each endpoint of the twenty-unit band separately.
.BANK 5 SLOT 0
.ORG $1266
.SECTION "ProjectAtlasSelection" FORCE
ProjectAtlasSelection:
    lda.w wAtlasTargetX
    sta.b $06
    lda.w wAtlasTargetY
    sta.b $0A
    jsr.w UnprojectAtlasX
    sta.b $12
    lda.b #$8B
    sta.b $06
    lda.w wAtlasTargetY
    clc
    adc.b #$0B
    sta.b $0A
    jsr.w ProjectAtlasX
    sec
    sbc.b #$80
    clc
    adc.w wAtlasTargetY
    sta.b $13
    clc
    adc.b #$4A
    sta.w $3D17
    stz.w $3D18
    sta.w $3D1F
    stz.w $3D20
    lda.b #$8B
    sta.b $06
    lda.w wAtlasTargetY
    sta.b $0A
    jsr.w ProjectAtlasX
    sec
    sbc.b #$80
    sta.b $38
    lda.w wAtlasTargetY
    sec
    sbc.b $38
    sta.b $14
    clc
    adc.b #$4A
    sta.w $3D13
    stz.w $3D14
    sta.w $3D1B
    stz.w $3D1C
    lda.b $12
    clc
    adc.b #$0A
    sta.b $06
    sta.b $40
    lda.b $14
    sta.b $0A
    jsr.w ProjectAtlasX
    clc
    adc.b #$08
    sta.w $3D11
    stz.w $3D12
    lda.b $40
    sta.b $06
    lda.b $13
    sta.b $0A
    jsr.w ProjectAtlasX
    clc
    adc.b #$08
    sta.w $3D15
    stz.w $3D16
    lda.b $12
    sec
    sbc.b #$0A
    sta.b $06
    sta.b $40
    lda.b $14
    sta.b $0A
    jsr.w ProjectAtlasX
    clc
    adc.b #$08
    sta.w $3D19
    stz.w $3D1A
    lda.b $40
    sta.b $06
    lda.b $13
    sta.b $0A
    jsr.w ProjectAtlasX
    clc
    adc.b #$08
    sta.w $3D1D
    stz.w $3D1E
ProjectAtlasSelectionEnd:
.ENDS

; Feed two edges and the 3350 output pointer to the window renderer.
.BANK 5 SLOT 0
.ORG $131E
.SECTION "RasterizeAtlasSelection" FORCE
RasterizeAtlasSelection:
    lda.b #$02
    sta.w wAtlasVertices
    ldx.w #$3350
    stx.b $0A
    ldx.w #$3D10
    stx.b $06
    jsr.w BuildAtlasWindows
RasterizeAtlasSelectionAt12:
    rts
RasterizeAtlasSelectionEnd:
.ENDS

; Convert a one-based ID to an MSB-first bit. The AND uses FF
; unconditionally even though X also computes the byte index.
.BANK 5 SLOT 0
.ORG $1331
.SECTION "AtlasSelectionBit" FORCE
AtlasSelectionBit:
    sep #$20
    phx
    dec a
    sta.b $35
    lsr a
    lsr a
    lsr a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.b #$80
    sta.b $34
    lda.b $35
    and.b #$07
    beq AtlasSelectionBitAt20
AtlasSelectionBitLoop1B:
    lsr.b $34
    dec a
    bne AtlasSelectionBitLoop1B
AtlasSelectionBitAt20:
    lda.b #$FF
    and.b $34
    plx
    rts
AtlasSelectionBitEnd:
.ENDS

; Search eight-byte F9 records to FF. Inclusive bounds, first hit wins.
; Copy event and center, cap displayed bottom at 72. Return zero on miss.
.BANK 5 SLOT 0
.ORG $1357
.SECTION "FindAtlasRegion" FORCE
FindAtlasRegion:
    sep #$20
    ldx.w #AtlasShort
    lda.w wAtlasPage
    beq FindAtlasRegionAt0D
    ldx.w #AtlasExtended
FindAtlasRegionAt0D:
    stx.b $75
    inx
    inx
    stx.b $78
    inx
    inx
    inx
    inx
    stx.b $7B
    lda.b #$F9
    sta.b $77
    sta.b $7A
    sta.b $7D
    stz.b $40
    stz.b $3C
    ldy.w #$0000
FindAtlasRegionLoop28:
    lda [$75],y
    sty.b $38
    cmp.b #$FF
    beq FindAtlasRegionAt88
    inc.b $40
    lda.b $06
    cmp [$78],y
    bcc FindAtlasRegionAt7B
    iny
    lda.b $0A
    cmp [$78],y
    bcc FindAtlasRegionAt7B
    iny
    lda [$78],y
    cmp.b $06
    bcc FindAtlasRegionAt7B
    iny
    lda [$78],y
    cmp.b $0A
    bcc FindAtlasRegionAt7B
    ldy.b $38
    lda.b $40
    sta.b $3C
    rep #$20
    lda [$7B],y
    sta.w wAtlasEvent
    lda [$75],y
    sta.w wAtlasTargetX
    iny
    iny
    lda [$75],y
    sta.w wAtlasXMin
    iny
    iny
    lda [$75],y
    sep #$20
    sta.w wAtlasXMax
    xba
    cmp.b #$72
    bcc FindAtlasRegionAt76
    lda.b #$72
FindAtlasRegionAt76:
    sta.w wAtlasYMax
    bra FindAtlasRegionAt88
FindAtlasRegionAt7B:
    rep #$20
    lda.b $38
    clc
    adc.w #$0008
    tay
    sep #$20
    bra FindAtlasRegionLoop28
FindAtlasRegionAt88:
    lda.b $3C
    sta.b $06
    rts
FindAtlasRegionEnd:
.ENDS

; Repeat movement and projection, hit test and redraw only on ID change.
.BANK 5 SLOT 0
.ORG $13E4
.SECTION "RefreshAtlasRegion" FORCE
RefreshAtlasRegion:
    jsr.w MoveAtlasPointer
    jsr.w DrawAtlasPointer
    lda.w wAtlasProjectedX
    sta.b $06
    lda.w wAtlasY
    sta.b $0A
    jsr.w FindAtlasRegion
    lda.b $06
    sta.w wAtlasRegion
    cmp.w wAtlasLastRegion
    beq RefreshAtlasRegionAt28
    lda.w wAtlasRegion
    sta.w wAtlasLastRegion
    sta.b $06
    jsr.w DrawAtlasSelection
RefreshAtlasRegionAt28:
    rts
RefreshAtlasRegionEnd:
.ENDS

; One unit per call or three with Y. Clamp horizontal to 0C..D4
; or 0C..88 on the alternate page, vertical to 0A..6A.
.BANK 5 SLOT 0
.ORG $1410
.SECTION "MoveAtlasPointer" FORCE
MoveAtlasPointer:
    rep #$20
    lda.b menuPadHeld
    sta.b $06
    lda.w #$0001
    sta.b $0A
    lda.w #$4000
    bit.b $06
    beq MoveAtlasPointerAt17
    lda.w #$0003
    sta.b $0A
MoveAtlasPointerAt17:
    lda.w #$0200
    bit.b $06
    beq MoveAtlasPointerAt34
    sec
    lda.w wAtlasX
    sbc.b $0A
    bcc MoveAtlasPointerAt2E
    sta.w wAtlasX
    cmp.w #$000C
    bcs MoveAtlasPointerAt34
MoveAtlasPointerAt2E:
    lda.w #$000C
    sta.w wAtlasX
MoveAtlasPointerAt34:
    lda.w #$00D4
    sta.b $0E
    lda.w wAtlasPage
    and.w #$000F
    bne MoveAtlasPointerAt49
    lda.b $0E
    sec
    sbc.w #$004C
    sta.b $0E
MoveAtlasPointerAt49:
    lda.w #$0100
    bit.b $06
    beq MoveAtlasPointerAt62
    lda.w wAtlasX
    clc
    adc.b $0A
    sta.w wAtlasX
    cmp.b $0E
    bcc MoveAtlasPointerAt62
    lda.b $0E
    sta.w wAtlasX
MoveAtlasPointerAt62:
    lda.w #$0800
    bit.b $06
    beq MoveAtlasPointerAt7F
    lda.w wAtlasY
    sec
    sbc.b $0A
    bcc MoveAtlasPointerAt79
    sta.w wAtlasY
    cmp.w #$000A
    bcs MoveAtlasPointerAt7F
MoveAtlasPointerAt79:
    lda.w #$000A
    sta.w wAtlasY
MoveAtlasPointerAt7F:
    lda.w #$0400
    bit.b $06
    beq MoveAtlasPointerAt9A
    lda.w wAtlasY
    clc
    adc.b $0A
    sta.w wAtlasY
    cmp.w #$006A
    bcc MoveAtlasPointerAt9A
    lda.w #$006A
    sta.w wAtlasY
MoveAtlasPointerAt9A:
    sep #$20
    rts
MoveAtlasPointerEnd:
.ENDS

; Project X and choose one of the depth-dependent marker tiles.
.BANK 5 SLOT 0
.ORG $14AD
.SECTION "DrawAtlasPointer" FORCE
DrawAtlasPointer:
    sep #$20
    lda.w wAtlasX
    sta.b $06
    lda.w wAtlasY
    sta.b $0A
    jsr.w ProjectAtlasX
    sta.w wAtlasProjectedX
    clc
    adc.b #$08
    adc.w wAtlasBias
    sta.w wAtlasPointerX
    lda.w wAtlasY
    clc
    adc.b #$3B
    sta.w wAtlasPointerY
    lda.b #$6D
    sec
    sbc.w wAtlasY
    sta.l WRDIVL
    lda.b #$00
    sta.l WRDIVH
    lda.b #$1C
    sta.l WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda.l RDDIVL
    asl a
    and.b #$FE
    clc
    adc.b #$20
    sta.w wAtlasPointerTile
    lda.b #$2E
    sta.w wAtlasPointerAttr
    rts
DrawAtlasPointerEnd:
.ENDS

; Scale displacement from 120 by (120-floor((120-y)/5))/120.
; Return A8 with sign reapplied after the hardware divide.
.BANK 5 SLOT 0
.ORG $1502
.SECTION "ProjectAtlasX" FORCE
ProjectAtlasX:
    sep #$20
    lda.b #$78
    sec
    sbc.b $0A
    sta.l WRDIVL
    lda.b #$00
    sta.l WRDIVH
    lda.b #$05
    sta.l WRDIVB
    stz.b $38
    lda.b $06
    sec
    sbc.b #$78
    bcs ProjectAtlasXAt25
    inc.b $38
    eor.b #$FF
    inc a
ProjectAtlasXAt25:
    sta.b $3C
    lda.b #$78
    sec
    sbc.l RDDIVL
    sta.l WRMPYA
    lda.b $3C
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l RDMPYL
    sta.l WRDIVL
    lda.l RDMPYH
    sta.l WRDIVH
    lda.b #$78
    sta.l WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda.l RDDIVL
    sta.b $3C
    lda.b $38
    beq ProjectAtlasXAt6B
    lda.b $3C
    eor.b #$FF
    inc a
    sta.b $3C
ProjectAtlasXAt6B:
    lda.b $3C
    clc
    adc.b #$78
    rts
ProjectAtlasXEnd:
.ENDS

; Exchange multiplier and divisor for initial cursor placement.
.BANK 5 SLOT 0
.ORG $1573
.SECTION "UnprojectAtlasX" FORCE
UnprojectAtlasX:
    sep #$20
    lda.b #$78
    sec
    sbc.b $0A
    sta.l WRDIVL
    lda.b #$00
    sta.l WRDIVH
    lda.b #$05
    sta.l WRDIVB
    stz.b $38
    lda.b $06
    sec
    sbc.b #$78
    bcs UnprojectAtlasXAt25
    inc.b $38
    eor.b #$FF
    inc a
UnprojectAtlasXAt25:
    sta.b $3C
    lda.b #$78
    sec
    sbc.l RDDIVL
    sta.b $39
    lda.b #$78
    sta.l WRMPYA
    lda.b $3C
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l RDMPYL
    sta.l WRDIVL
    lda.l RDMPYH
    sta.l WRDIVH
    lda.b $39
    sta.l WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda.l RDDIVL
    sta.b $3C
    lda.b $38
    beq UnprojectAtlasXAt6F
    lda.b $3C
    eor.b #$FF
    inc a
    sta.b $3C
UnprojectAtlasXAt6F:
    lda.b $3C
    clc
    adc.b #$78
    rts
UnprojectAtlasXEnd:
.ENDS
