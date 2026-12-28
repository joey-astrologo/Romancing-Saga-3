; Expand 06 word to RGB bytes at 06..08. Preserve P.
.BANK 5 SLOT 0
.ORG $15E8
.SECTION "SplitAtlasBgr" FORCE
SplitAtlasBgr:
    php
    sep #$20
    lda.b $06
    pha
    and.b #$1F
    sta.b $06
    pla
    lsr.b $07
    ror a
    lsr.b $07
    ror a
    lsr a
    lsr a
    lsr a
    pha
    lda.b $07
    sta.b $08
    pla
    sta.b $07
    plp
    rts
SplitAtlasBgrEnd:
.ENDS

; Subtract 0A from each component, floor at zero and repack at 06.
.BANK 5 SLOT 0
.ORG $1606
.SECTION "DarkenAtlasColor" FORCE
DarkenAtlasColor:
    sep #$20
    lda.b $06
    sec
    sbc.b $0A
    bcs DarkenAtlasColorAt0B
    lda.b #$00
DarkenAtlasColorAt0B:
    sta.b $38
    lda.b $07
    sec
    sbc.b $0A
    bcs DarkenAtlasColorAt16
    lda.b #$00
DarkenAtlasColorAt16:
    asl a
    asl a
    asl a
    stz.b $39
    asl a
    rol.b $39
    asl a
    rol.b $39
    ora.b $38
    sta.b $06
    lda.b $08
    sec
    sbc.b $0A
    bcs DarkenAtlasColorAt2E
    lda.b #$00
DarkenAtlasColorAt2E:
    asl a
    asl a
    ora.b $39
    sta.b $07
    rts
DarkenAtlasColorEnd:
.ENDS

; Compute two independent attenuation factors across clock intervals.
; Choose the BG2 map, shade sixteen background colors and two sets
; of eight object colors. Hide sky objects outside their time window.
.BANK 5 SLOT 0
.ORG $163B
.SECTION "ShadeAtlasLayers" FORCE
ShadeAtlasLayers:
    rep #$20
    lda.w wAtlasClock
    cmp.w #$0400
    bcs ShadeAtlasLayersAt20
    lda.w #$0400
    sec
    sbc.w wAtlasClock
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b $1E
    lda.w #$0020
    sta.b $22
    brl ShadeAtlasLayersAtD3
ShadeAtlasLayersAt20:
    cmp.w #$4844
    bcs ShadeAtlasLayersAt2F
    stz.b $1E
    lda.w #$0020
    sta.b $22
    brl ShadeAtlasLayersAtD3
ShadeAtlasLayersAt2F:
    cmp.w #$4C44
    bcs ShadeAtlasLayersAt47
    sec
    sbc.w #$4844
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b $1E
    lda.w #$0020
    sta.b $22
    brl ShadeAtlasLayersAtD3
ShadeAtlasLayersAt47:
    cmp.w #$5014
    bcs ShadeAtlasLayersAt63
    stz.b $1E
    lda.w wAtlasExtra
    and.w #$0007
    beq ShadeAtlasLayersAt5B
    lda.w #$0020
    sta.b $1E
ShadeAtlasLayersAt5B:
    lda.w #$0020
    sta.b $22
    brl ShadeAtlasLayersAtD3
ShadeAtlasLayersAt63:
    cmp.w #$5414
    bcs ShadeAtlasLayersAt88
    stz.b $1E
    lda.w wAtlasExtra
    and.w #$0007
    beq ShadeAtlasLayersAt77
    lda.w #$0020
    sta.b $1E
ShadeAtlasLayersAt77:
    lda.w #$5414
    sec
    sbc.w wAtlasClock
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b $22
    brl ShadeAtlasLayersAtD3
ShadeAtlasLayersAt88:
    cmp.w #$84D0
    bcs ShadeAtlasLayersAtB7
    lda.w wAtlasExtra
    and.w #$0007
    beq ShadeAtlasLayersAtB0
    lda.w wAtlasClock
    cmp.w #$5814
    bcs ShadeAtlasLayersAtB0
    lda.w #$5814
    sec
    sbc.w wAtlasClock
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b $1E
    stz.b $22
    brl ShadeAtlasLayersAtD3
ShadeAtlasLayersAtB0:
    stz.b $1E
    stz.b $22
    brl ShadeAtlasLayersAtD3
ShadeAtlasLayersAtB7:
    cmp.w #$88D0
    bcs ShadeAtlasLayersAtCC
    sec
    sbc.w #$84D0
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b $1E
    sta.b $22
    brl ShadeAtlasLayersAtD3
ShadeAtlasLayersAtCC:
    lda.w #$0020
    sta.b $1E
    sta.b $22
ShadeAtlasLayersAtD3:
    sep #$20
    lda.b $22
    cmp.b #$20
    bne ShadeAtlasLayersAtEE
    lda.b #$09
    sta.b $38
    lda.b #$55
    ldx.w #$0000
ShadeAtlasLayersLoopE4:
    sta.w $2214,x
    inx
    dec.b $38
    bne ShadeAtlasLayersLoopE4
    bra ShadeAtlasLayersAtFF
ShadeAtlasLayersAtEE:
    lda.b #$09
    sta.b $38
    lda.b #$00
    ldx.w #$0000
ShadeAtlasLayersLoopF7:
    sta.w $2214,x
    inx
    dec.b $38
    bne ShadeAtlasLayersLoopF7
ShadeAtlasLayersAtFF:
    lda.b #$74
    sta.b atlasMap2
    ldx.w wAtlasClock
    cpx.w #$4C44
    bcc ShadeAtlasLayersAt10F
    lda.b #$78
    sta.b atlasMap2
ShadeAtlasLayersAt10F:
    lda.b #$10
    sta.b $62
    ldx.w #$0000
    ldy.w #$0000
ShadeAtlasLayersLoop119:
    lda.w wAtlasColors,y
    sta.b $06
    lda.w $3BE1,y
    sta.b $07
    lda.w $3BE2,y
    sta.b $08
    lda.b $1E
    sta.b $0A
    jsr.w DarkenAtlasColor
    lda.b $06
    sta.w $3CD0,x
    lda.b $07
    sta.w $3CD1,x
    iny
    iny
    iny
    inx
    inx
    dec.b $62
    bne ShadeAtlasLayersLoop119
    lda.b #$08
    sta.b $62
    ldx.w #$0000
    ldy.w #$0000
ShadeAtlasLayersLoop14C:
    lda.w wAtlasSpriteColors,y
    sta.b $06
    lda.w $3CA1,y
    sta.b $07
    lda.w $3CA2,y
    sta.b $08
    lda.b $1E
    sta.b $0A
    jsr.w DarkenAtlasColor
    lda.b $06
    sta.w $3CF0,x
    lda.b $07
    sta.w $3CF1,x
    lda.w $3CB8,y
    sta.b $06
    lda.w $3CB9,y
    sta.b $07
    lda.w $3CBA,y
    sta.b $08
    iny
    iny
    iny
    lda.b $22
    sta.b $0A
    jsr.w DarkenAtlasColor
    lda.b $06
    sta.w $3D00,x
    lda.b $07
    sta.w $3D01,x
    inx
    inx
    dec.b $62
    bne ShadeAtlasLayersLoop14C
    rep #$20
    lda.w wAtlasExtra
    and.w #$0007
    bne ShadeAtlasLayersAt1A7
    lda.w wAtlasClock
    cmp.w #$4CF4
    bcs AnimateAtlasSky
ShadeAtlasLayersAt1A7:
    ldx.w #$0000
    lda.w #$000F
    sta.b $38
    lda.w #$00E0
ShadeAtlasLayersLoop1B2:
    sta.w $20F1,x
    inx
    inx
    inx
    inx
    dec.b $38
    bne ShadeAtlasLayersLoop1B2
    brl AnimateAtlasSkyAtD4
ShadeAtlasLayersEnd:
.ENDS

; Introduce at most twelve randomly blinking stars with time.
; A separate object moves left six and down seven per update.
.BANK 5 SLOT 0
.ORG $17FB
.SECTION "AnimateAtlasSky" FORCE
AnimateAtlasSky:
    sec
    sbc.w #$4CF4
    xba
    and.w #$00FF
    inc a
    cmp.w #$000C
    bcc AnimateAtlasSkyAt11
    lda.w #$000C
AnimateAtlasSkyAt11:
    sta.b $0A
    ldx.w #$0000
    ldy.w #$0000
AnimateAtlasSkyLoop19:
    jsr.w SampleAtlasNoise
    and.w #$0001
    beq AnimateAtlasSkyAt27
    lda.l AtlasStars,x
    bra AnimateAtlasSkyAt2A
AnimateAtlasSkyAt27:
    lda.w #$E0E0
AnimateAtlasSkyAt2A:
    inx
    inx
    sta.w $20F0,y
    iny
    iny
    lda.l AtlasStars,x
    inx
    and.w #$0001
    asl a
    clc
    adc.w #$0C00
    sta.w $20F0,y
    iny
    iny
    dec.b $0A
    bne AnimateAtlasSkyLoop19
    sep #$20
    lda.w wAtlasActorDelay
    cmp.b #$96
    beq AnimateAtlasSkyAt90
    jsr.w SampleAtlasNoise
    and.b #$07
    bne AnimateAtlasSkyAtD1
    inc.w wAtlasActorDelay
    lda.w wAtlasActorDelay
    cmp.b #$6E
    bne AnimateAtlasSkyAtD1
    lda.b #$96
    sta.w wAtlasActorDelay
    jsr.w SampleAtlasNoise
    cmp.b #$78
    bcc AnimateAtlasSkyAt7F
    lsr a
    sta.b $06
    lda.b #$FF
    sec
    sbc.b $06
    sta.w wAtlasActorX
    lda.b #$00
    sta.w wAtlasActorY
    bra AnimateAtlasSkyAtD1
AnimateAtlasSkyAt7F:
    sec
    sbc.b #$8C
    lsr a
    lsr a
    sta.b $06
    sta.w wAtlasActorY
    lda.b #$F6
    sta.w wAtlasActorX
    bra AnimateAtlasSkyAtD1
AnimateAtlasSkyAt90:
    lda.w wAtlasActorX
    sta.w $2128
    lda.w wAtlasActorY
    sta.w $2129
    lda.b #$00
    sta.w $212A
    lda.b #$0C
    sta.w $212B
    lda.b #$07
    clc
    adc.w wAtlasActorY
    sta.w wAtlasActorY
    lda.w wAtlasActorX
    sec
    sbc.b #$06
    sta.w wAtlasActorX
    bcs AnimateAtlasSkyAtC2
    stz.w wAtlasActorDelay
    lda.b #$E1
    sta.w $2129
AnimateAtlasSkyAtC2:
    lda.w wAtlasActorY
    cmp.b #$E0
    bcc AnimateAtlasSkyAtD1
    stz.w wAtlasActorDelay
    lda.b #$E1
    sta.w $2129
AnimateAtlasSkyAtD1:
    brl AnimateAtlasSkyAtD4
AnimateAtlasSkyAtD4:
    rts
AnimateAtlasSkyEnd:
.ENDS

; Read high then low nibble for a 16 by 14 grid of object cells.
; Skip empty cells, emit four OAM bytes for each nonzero cell.
.BANK 5 SLOT 0
.ORG $18D0
.SECTION "PlaceAtlasSkyTiles" FORCE
PlaceAtlasSkyTiles:
    stz.b $62
    stz.b $64
    ldx.w #AtlasSky
    stx.b $75
    lda.b #$C5
    sta.b $77
    ldx.w #$0000
    ldy.w #$0000
PlaceAtlasSkyTilesLoop13:
    lda [$75],y
    iny
    sta.b $06
    and.b #$F0
    beq PlaceAtlasSkyTilesAt38
    lsr a
    lsr a
    lsr a
    clc
    adc.b #$02
    sta.w $2142,x
    lda.b #$0C
    sta.w $2143,x
    lda.b $64
    sta.w $2141,x
    lda.b $62
    sta.w $2140,x
    inx
    inx
    inx
    inx
PlaceAtlasSkyTilesAt38:
    lda.b #$10
    clc
    adc.b $62
    sta.b $62
    lda.b $06
    and.b #$0F
    beq PlaceAtlasSkyTilesAt5F
    asl a
    clc
    adc.b #$02
    sta.w $2142,x
    lda.b #$0C
    sta.w $2143,x
    lda.b $64
    sta.w $2141,x
    lda.b $62
    sta.w $2140,x
    inx
    inx
    inx
    inx
PlaceAtlasSkyTilesAt5F:
    lda.b #$10
    clc
    adc.b $62
    sta.b $62
    bne PlaceAtlasSkyTilesLoop13
    lda.b #$10
    clc
    adc.b $64
    sta.b $64
    cmp.b #$E0
    bne PlaceAtlasSkyTilesLoop13
    rts
PlaceAtlasSkyTilesEnd:
.ENDS

; Shade before advancing by four. Interpolate the next fixed color
; through six clock ranges, wrapping at 8C5C.
.BANK 5 SLOT 0
.ORG $1944
.SECTION "AdvanceAtlasClock" FORCE
AdvanceAtlasClock:
    jsr.w ShadeAtlasLayers
    rep #$20
    lda.w wAtlasClock
    clc
    adc.w #$0004
    sta.w wAtlasClock
    lda.w wAtlasClock
    cmp.w #$3A98
    bcs AdvanceAtlasClockAt29
    stz.w wAtlasRed
    lda.w #$001C
    sta.w wAtlasGreen
    lda.w #$001F
    sta.w wAtlasBlue
    jmp.w AdvanceAtlasClockAt17E
AdvanceAtlasClockAt29:
    cmp.w #$4358
    bcs AdvanceAtlasClockAt7F
    sec
    sbc.w #$3A98
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    cmp.w #$001C
    bmi AdvanceAtlasClockAt40
    lda.w #$001C
AdvanceAtlasClockAt40:
    sta.w wAtlasRed
    lda.w #$4358
    sec
    sbc.w wAtlasClock
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    cmp.w #$001C
    bcc AdvanceAtlasClockAt58
    lda.w #$001C
AdvanceAtlasClockAt58:
    sta.w wAtlasGreen
    lda.w wAtlasClock
    sec
    sbc.w #$3A98
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    cmp.w #$0011
    bmi AdvanceAtlasClockAt71
    lda.w #$0011
AdvanceAtlasClockAt71:
    sta.b $06
    lda.w #$001F
    sec
    sbc.b $06
    sta.w wAtlasBlue
    jmp.w AdvanceAtlasClockAt17E
AdvanceAtlasClockAt7F:
    cmp.w #$4DBC
    bcs AdvanceAtlasClockAt96
    lda.w #$001C
    sta.w wAtlasRed
    stz.w wAtlasGreen
    lda.w #$000E
    sta.w wAtlasBlue
    jmp.w AdvanceAtlasClockAt17E
AdvanceAtlasClockAt96:
    cmp.w #$54BC
    bcs AdvanceAtlasClockAtE4
    lda.w #$54BC
    sec
    sbc.w wAtlasClock
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w wAtlasRed
    lda.w wAtlasExtra
    and.w #$0007
    beq AdvanceAtlasClockAtC1
    lda.w wAtlasRed
    cmp.w #$000E
    bcs AdvanceAtlasClockAtC1
    lda.w #$000E
    sta.w wAtlasRed
AdvanceAtlasClockAtC1:
    stz.w wAtlasGreen
    lda.w wAtlasClock
    sec
    sbc.w #$4DBC
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.w #$000E
    cmp.w #$0019
    bmi AdvanceAtlasClockAtDE
    lda.w #$0019
AdvanceAtlasClockAtDE:
    sta.w wAtlasBlue
    jmp.w AdvanceAtlasClockAt17E
AdvanceAtlasClockAtE4:
    cmp.w #$81B0
    bcs AdvanceAtlasClockAt106
    stz.w wAtlasRed
    lda.w wAtlasExtra
    and.w #$0007
    beq AdvanceAtlasClockAtFA
    lda.w #$000E
    sta.w wAtlasRed
AdvanceAtlasClockAtFA:
    stz.w wAtlasGreen
    lda.w #$0018
    sta.w wAtlasBlue
    jmp.w AdvanceAtlasClockAt17E
AdvanceAtlasClockAt106:
    cmp.w #$8C5C
    bcs AdvanceAtlasClockAt16C
    stz.w wAtlasRed
    lda.w wAtlasExtra
    and.w #$0007
    beq AdvanceAtlasClockAt13F
    sep #$20
    lda.w wAtlasPulse
    cmp.b #$40
    bcc AdvanceAtlasClockAt121
    dec a
    dec a
AdvanceAtlasClockAt121:
    sta.w wAtlasPulse
    rep #$20
    lda.w #$8C5C
    sec
    sbc.w wAtlasClock
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    cmp.w #$000E
    bcc AdvanceAtlasClockAt13C
    lda.w #$000E
AdvanceAtlasClockAt13C:
    sta.w wAtlasRed
AdvanceAtlasClockAt13F:
    lda.w wAtlasClock
    sec
    sbc.w #$81B0
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    cmp.w #$001C
    bcc AdvanceAtlasClockAt154
    lda.w #$001C
AdvanceAtlasClockAt154:
    sta.w wAtlasGreen
    lda.w wAtlasClock
    sec
    sbc.w #$81B0
    xba
    and.w #$00FF
    lsr a
    clc
    adc.w #$0019
    sta.w wAtlasBlue
    bra AdvanceAtlasClockAt17E
AdvanceAtlasClockAt16C:
    stz.w wAtlasRed
    lda.w #$001C
    sta.w wAtlasGreen
    lda.w #$001F
    sta.w wAtlasBlue
    stz.w wAtlasClock
AdvanceAtlasClockAt17E:
    sep #$20
    lda.w wAtlasExtra
    bne AdvanceAtlasClockAt188
    jsr.w BuildAtlasGradient
AdvanceAtlasClockAt188:
    rts
AdvanceAtlasClockEnd:
.ENDS

; Divide each starting intensity in 8.8 by 80. Emit red separately
; from the green and blue pair into the two COLDATA streams.
.BANK 5 SLOT 0
.ORG $1ACD
.SECTION "BuildAtlasGradient" FORCE
BuildAtlasGradient:
    sep #$20
    lda.w wAtlasRed
    sta.b $13
    lda.w wAtlasGreen
    sta.b $17
    lda.w wAtlasBlue
    sta.b $1B
    lda.b $13
    stz.b $12
    sta.b $07
    stz.b $06
    lda.b #$50
    sta.b $0A
    stz.b $0B
    jsr.w AtlasDivide16
    lda.b $06
    sta.b $14
    lda.b $07
    sta.b $15
    lda.b $17
    stz.b $16
    sta.b $07
    stz.b $06
    lda.b #$50
    sta.b $0A
    stz.b $0B
    jsr.w AtlasDivide16
    lda.b $06
    sta.b $18
    lda.b $07
    sta.b $19
    lda.b $1B
    stz.b $1A
    sta.b $07
    stz.b $06
    lda.b #$50
    sta.b $0A
    stz.b $0B
    jsr.w AtlasDivide16
    lda.b $06
    sta.b $1C
    lda.b $07
    sta.b $1D
    ldy.w #$0028
    ldx.w #$00B4
    lda.b #$D0
    sta.w wAtlasBlendLines,y
    iny
    lda.b #$D0
    sta.w wAtlasBlendLines,x
    inx
    lda.b #$4F
    sta.b $62
BuildAtlasGradientLoop72:
    lda.b $62
    lda.b $13
    ora.b #$20
    sta.w wAtlasBlendLines,y
    iny
    lda.b $17
    ora.b #$40
    sta.w wAtlasBlendLines,x
    inx
    lda.b $1B
    ora.b #$80
    sta.w wAtlasBlendLines,x
    inx
    rep #$20
    lda.b $12
    sec
    sbc.b $14
    sta.b $12
    lda.b $16
    sec
    sbc.b $18
    sta.b $16
    lda.b $1A
    sec
    sbc.b $1C
    sta.b $1A
    sep #$20
    dec.b $62
    bne BuildAtlasGradientLoop72
    lda.b #$00
    sta.w wAtlasBlendLines,y
    sta.w wAtlasBlendLines,x
    lda.b #$CF
    sta.w $374B,x
    lda.b #$00
    sta.w $374B,y
    sta.w $374C,x
    rts
BuildAtlasGradientEnd:
.ENDS

; Decrement nonzero intensity bytes in one C0-byte group. FF disables.
.BANK 5 SLOT 0
.ORG $1B8C
.SECTION "FadeAtlasLights" FORCE
FadeAtlasLights:
    php
    rep #$20
    lda.w wAtlasFadeRow
    and.w #$00FF
    cmp.w #$00FF
    beq FadeAtlasLightsAt27
    asl a
    tax
    lda.l $C51D7B,x
    tay
    sep #$20
    ldx.w #$00C0
FadeAtlasLightsLoop1A:
    lda.w $0000,y
    beq FadeAtlasLightsAt23
    dec a
    sta.w $0000,y
FadeAtlasLightsAt23:
    iny
    dex
    bne FadeAtlasLightsLoop1A
FadeAtlasLightsAt27:
    plp
    rts
FadeAtlasLightsEnd:
.ENDS

; Zero the 960-byte light field and phase. Invalidate 128 records
; at stride ten by clearing their first byte.
.BANK 5 SLOT 0
.ORG $1BB5
.SECTION "ClearAtlasLights" FORCE
ClearAtlasLights:
    sep #$20
    ldx.w #$0000
    lda.b #$00
ClearAtlasLightsLoop07:
    sta.w wAtlasFadeRow,x
    inx
    cpx.w #$03C1
    bne ClearAtlasLightsLoop07
    ldx.w #$0000
    lda.b #$80
    sta.b $44
ClearAtlasLightsLoop17:
    stz.w wAtlasLife,x
    rep #$20
    txa
    clc
    adc.w #$000A
    tax
    sep #$20
    dec.b $44
    bne ClearAtlasLightsLoop17
    rts
ClearAtlasLightsEnd:
.ENDS

; Advance one interleaved quarter of the records. Add life/8 to a
; two by two group, saturating at 31. Integrate both signed velocities.
.BANK 5 SLOT 0
.ORG $1BDE
.SECTION "StepAtlasSparks" FORCE
StepAtlasSparks:
    sep #$20
    lda.w wAtlasExtra
    beq StepAtlasSparksAt15
    ldx.w wAtlasClock
    cpx.w #$4C44
    bcc StepAtlasSparksAt15
    lda.b #$FF
    sta.w wAtlasFadeRow
    rts
StepAtlasSparksAt15:
    lda.w wAtlasFadeRow
    cmp.b #$FF
    bne StepAtlasSparksAt1F
    stz.w wAtlasFadeRow
StepAtlasSparksAt1F:
    lda.w wAtlasQuarter
    and.b #$03
    asl a
    sta.b $38
    asl a
    asl a
    clc
    adc.b $38
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    inc.w wAtlasQuarter
    lda.b #$20
    sta.b $1A
StepAtlasSparksLoop3B:
    lda.w wAtlasLife,x
    bne StepAtlasSparksAt43
    brl StepAtlasSparksAtC0
StepAtlasSparksAt43:
    lsr a
    lsr a
    lsr a
    sta.b $40
    lda.w $2242,x
    lsr a
    sta.b $38
    stz.b $39
    lda.w $2244,x
    lsr a
    sta.b $3C
    stz.b $3D
    rep #$20
    lda.b $3C
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc.b $38
    tay
    sep #$20
    cpy.w #$03A0
    bcs StepAtlasSparksAtA7
    lda.w wAtlasLight,y
    clc
    adc.b $40
    cmp.b #$20
    bcc StepAtlasSparksAt77
    lda.b #$1F
StepAtlasSparksAt77:
    sta.w wAtlasLight,y
    lda.w $2741,y
    clc
    adc.b $40
    cmp.b #$20
    bcc StepAtlasSparksAt86
    lda.b #$1F
StepAtlasSparksAt86:
    sta.w $2741,y
    lda.w $2760,y
    clc
    adc.b $40
    cmp.b #$20
    bcc StepAtlasSparksAt95
    lda.b #$1F
StepAtlasSparksAt95:
    sta.w $2760,y
    lda.w $2761,y
    clc
    adc.b $40
    cmp.b #$20
    bcc StepAtlasSparksAtA4
    lda.b #$1F
StepAtlasSparksAtA4:
    sta.w $2761,y
StepAtlasSparksAtA7:
    dec.w wAtlasLife,x
    rep #$20
    lda.w wAtlasVelocityX,x
    clc
    adc.w wAtlasSparkX,x
    sta.w wAtlasSparkX,x
    lda.w wAtlasVelocityY,x
    clc
    adc.w wAtlasSparkY,x
    sta.w wAtlasSparkY,x
StepAtlasSparksAtC0:
    rep #$20
    txa
    clc
    adc.w #$0028
    tax
    sep #$20
    dec.b $1A
    beq StepAtlasSparksAtD1
    brl StepAtlasSparksLoop3B
StepAtlasSparksAtD1:
    jsr.w SpawnAtlasSparks
    rts
StepAtlasSparksEnd:
.ENDS

; When the first slot is free, randomly start a burst of four
; rotated groups of 32 from a common origin and lifetime.
.BANK 5 SLOT 0
.ORG $1CB3
.SECTION "SpawnAtlasSparks" FORCE
SpawnAtlasSparks:
    php
    sep #$20
    lda.w wAtlasLife
    bne SpawnAtlasSparksAt11
    jsr.w SampleAtlasNoise
    and.b #$7F
    cmp.b #$7B
    beq SpawnAtlasSparksAt14
SpawnAtlasSparksAt11:
    brl SpawnAtlasSparksAtBC
SpawnAtlasSparksAt14:
    lda.b #$20
    sta.b $16
    stz.b $17
    jsr.w SampleAtlasNoise
    and.b #$07
    clc
    adc.b #$29
    sta.b $1B
    jsr.w SampleAtlasNoise
    and.b #$1F
    clc
    adc.b #$10
    sta.b $1F
    stz.b $1E
    jsr.w SampleAtlasNoise
    and.b #$0F
    clc
    adc.b #$0E
    sta.b $21
    stz.b $20
    stz.w wAtlasQuarter
    ldx.w #$0000
    rep #$20
    lda.w #$0000
    sta.b $18
SpawnAtlasSparksLoop49:
    lda.b $18
    sta.b $06
    jsr.w AtlasRotationPair
    lda.b $06
    sta.w wAtlasVelocityX,x
    eor.w #$FFFF
    inc a
    sta.w $2387,x
    lda.b $0A
    sta.w wAtlasVelocityY,x
    sta.w $2385,x
    lda.b $06
    eor.w #$FFFF
    inc a
    sta.w $24C5,x
    eor.w #$FFFF
    inc a
    sta.w $2607,x
    lda.b $0A
    eor.w #$FFFF
    inc a
    sta.w $24C7,x
    sta.w $2605,x
    lda.b $1E
    sta.w wAtlasSparkX,x
    sta.w $2381,x
    sta.w $24C1,x
    sta.w $2601,x
    lda.b $20
    sta.w wAtlasSparkY,x
    sta.w $2383,x
    sta.w $24C3,x
    sta.w $2603,x
    lda.b $1B
    sta.w wAtlasLife,x
    sta.w $237F,x
    sta.w $24BF,x
    sta.w $25FF,x
    lda.b $18
    clc
    adc.w #$0004
    sta.b $18
    txa
    clc
    adc.w #$000A
    tax
    dec.b $16
    bne SpawnAtlasSparksLoop49
SpawnAtlasSparksAtBC:
    plp
    rts
SpawnAtlasSparksEnd:
.ENDS
