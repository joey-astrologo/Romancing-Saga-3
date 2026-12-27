; Four-byte shadow entry and shared high pair. Split the
; size-dependent tile index, pack X bit 8, and clip Y
; outside -32..223 by setting E0.
.BANK 42 SLOT 0
.ORG $AD07
.SECTION "SetSceneObject" FORCE
SetSceneObject:
    rep #$20
    phx
    phy
    and.w #$00FF
    sta.b $3A
    asl a
    asl a
    tax
    lda.b $3A
    lsr a
    lsr a
    tay
    sep #$20
    lda.b #$01
    sta.b $38
    lda.b $3A
    and.b #$03
    beq SetSceneObjectAt27
    sta.b $3A
SetSceneObjectLoop1F:
    asl.b $38
    asl.b $38
    dec.b $3A
    bne SetSceneObjectLoop1F
SetSceneObjectAt27:
    lda.b $0C
    bne SetSceneObjectAt57
    lda.b $38
    asl a
    eor.b #$FF
    and.w wEaHighBits,y
    sta.w wEaHighBits,y
    lda.b $0B
    and.b #$07
    asl a
    sta.b $3A
    stz.b $3B
    rep #$20
    lda.b $0B
    and.w #$00F8
    asl a
    asl a
    ora.b $3A
    sep #$20
    sta.w wEaObjectTile,x
    xba
    ora.b $0A
    sta.w wEaAttributes,x
    bra SetSceneObjectAt82
SetSceneObjectAt57:
    lda.b $38
    asl a
    ora.w wEaHighBits,y
    sta.w wEaHighBits,y
    lda.b $0B
    and.b #$03
    asl a
    asl a
    sta.b $3A
    stz.b $3B
    rep #$20
    lda.b $0B
    and.w #$00FC
    asl a
    asl a
    asl a
    asl a
    ora.b $3A
    sep #$20
    sta.w wEaObjectTile,x
    xba
    ora.b $0A
    sta.w wEaAttributes,x
SetSceneObjectAt82:
    lda.b $06
    sta.w wEaOam,x
    lda.b $07
    beq SetSceneObjectAt95
    lda.b $38
    ora.w wEaHighBits,y
    sta.w wEaHighBits,y
    bra SetSceneObjectAt9F
SetSceneObjectAt95:
    lda.b $38
    eor.b #$FF
    and.w wEaHighBits,y
    sta.w wEaHighBits,y
SetSceneObjectAt9F:
    lda.b $09
    cmp.b #$80
    bcs SetSceneObjectAtB6
    lda.b $09
    bne SetSceneObjectAtAF
    lda.b $08
    cmp.b #$E0
    bcc SetSceneObjectAtB1
SetSceneObjectAtAF:
    lda.b #$E0
SetSceneObjectAtB1:
    sta.w wEaObjectY,x
    bra SetSceneObjectAtC2
SetSceneObjectAtB6:
    ldy.b $08
    cpy.w #$FFE0
    bcc SetSceneObjectAtAF
    lda.b $08
    sta.w wEaObjectY,x
SetSceneObjectAtC2:
    ply
    plx
    rts
SetSceneObjectEnd:
.ENDS

; Skip A blocks delimited by FF FF. Apply runs of
; word count, word offset and paired tile bytes to 421B.
.BANK 42 SLOT 0
.ORG $ADCC
.SECTION "ApplySceneMapPatch" FORCE
ApplySceneMapPatch:
    phy
    sep #$20
    sta.b $38
    stx.w wEaVramWord
    ldy.w #$0000
    cmp.b #$00
    beq ApplySceneMapPatchAt21
ApplySceneMapPatchLoop0F:
    lda [eaStream],y
    iny
    cmp.b #$FF
    bne ApplySceneMapPatchLoop0F
    lda [eaStream],y
    iny
    cmp.b #$FF
    bne ApplySceneMapPatchLoop0F
    dec.b $38
    bne ApplySceneMapPatchLoop0F
ApplySceneMapPatchAt21:
    lda [eaStream],y
    cmp.b #$FF
    beq ApplySceneMapPatchAt4C
ApplySceneMapPatchLoop27:
    sta.b $38
    iny
    rep #$20
    lda [eaStream],y
    asl a
    tax
    sep #$20
    iny
    iny
ApplySceneMapPatchLoop34:
    lda [eaStream],y
    sta.w wEaMapBuffer,x
    iny
    inx
    lda [eaStream],y
    sta.w wEaMapBuffer,x
    iny
    inx
    dec.b $38
    bne ApplySceneMapPatchLoop34
    lda [eaStream],y
    cmp.b #$FF
    bne ApplySceneMapPatchLoop27
ApplySceneMapPatchAt4C:
    ply
    rts
ApplySceneMapPatchEnd:
.ENDS

; Mark destination X and blank the 0800-byte staging map.
.BANK 42 SLOT 0
.ORG $AE1A
.SECTION "ClearSceneMap" FORCE
ClearSceneMap:
    sep #$20
    stx.w wEaVramWord
    ldx.w #$0000
    lda.b #$00
ClearSceneMapLoop0A:
    sta.w wEaMapBuffer,x
    inx
    sta.w wEaMapBuffer,x
    inx
    cpx.w #$0800
    bne ClearSceneMapLoop0A
    rts
ClearSceneMapEnd:
.ENDS

; Split one color into channels in bytes 06..08.
.BANK 42 SLOT 0
.ORG $AE32
.SECTION "SeparateSceneColor" FORCE
SeparateSceneColor:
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
    rts
SeparateSceneColorEnd:
.ENDS

; Pack three channels back into a BGR555 word.
.BANK 42 SLOT 0
.ORG $AE4E
.SECTION "CombineSceneColor" FORCE
CombineSceneColor:
    sep #$20
    lda.b #$00
    lsr.b $07
    ror a
    lsr.b $07
    ror a
    lsr.b $07
    ror a
    ora.b $06
    sta.b $06
    lda.b $08
    asl a
    asl a
    ora.b $07
    sta.b $07
    rts
CombineSceneColorEnd:
.ENDS

; Add channel offsets in 38..3A and clamp to white.
.BANK 42 SLOT 0
.ORG $AE68
.SECTION "AddSceneColor" FORCE
AddSceneColor:
    php
    sep #$20
    lda.b $06
    and.b #$1F
    clc
    adc.b $38
    cmp.b #$1F
    bcc AddSceneColorAt10
    lda.b #$1F
AddSceneColorAt10:
    sta.b $08
    asl.b $3A
    asl.b $3A
    lda.b $07
    and.b #$7C
    clc
    adc.b $3A
    cmp.b #$7C
    bcc AddSceneColorAt23
    lda.b #$7C
AddSceneColorAt23:
    sta.b $09
    stz.b $38
    rep #$20
    lsr.b $38
    lsr.b $38
    lsr.b $38
    lda.b $06
    and.w #$03E0
    clc
    adc.b $38
    cmp.w #$03E0
    bcc AddSceneColorAt3F
    lda.w #$03E0
AddSceneColorAt3F:
    ora.b $08
    plp
    rts
AddSceneColorEnd:
.ENDS

; Subtract channel offsets in 38..3A and clamp to black.
.BANK 42 SLOT 0
.ORG $AEAB
.SECTION "SubtractSceneColor" FORCE
SubtractSceneColor:
    php
    sep #$20
    lda.b $06
    and.b #$1F
    sec
    sbc.b $38
    bcs SubtractSceneColorAt0E
    lda.b #$00
SubtractSceneColorAt0E:
    sta.b $08
    asl.b $3A
    asl.b $3A
    lda.b $07
    and.b #$7C
    sec
    sbc.b $3A
    bcs SubtractSceneColorAt1F
    lda.b #$00
SubtractSceneColorAt1F:
    sta.b $09
    stz.b $38
    rep #$20
    lsr.b $38
    lsr.b $38
    lsr.b $38
    lda.b $06
    and.w #$03E0
    sec
    sbc.b $38
    bcs SubtractSceneColorAt38
    lda.w #$0000
SubtractSceneColorAt38:
    ora.b $08
    plp
    rts
SubtractSceneColorEnd:
.ENDS

; Read the original colors through [75] and decrease
; all channels by A. Start and count in bytes 06 and 07.
.BANK 42 SLOT 0
.ORG $AEE7
.SECTION "DimScenePalette" FORCE
DimScenePalette:
    sep #$20
    sta.b $3C
    lda.b $06
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.b $07
    sta.b $3D
    ldy.w #$0000
DimScenePaletteLoop16:
    lda [eaStream],y
    sta.b $06
    iny
    lda [eaStream],y
    sta.b $07
    iny
    lda.b $3C
    sta.b $38
    sta.b $39
    sta.b $3A
    jsr.w SubtractSceneColor
    sta.w wEaPalette,x
    inx
    xba
    sta.w wEaPalette,x
    inx
    dec.b $3D
    bne DimScenePaletteLoop16
    rts
DimScenePaletteEnd:
.ENDS

; Increase all three channels by the same amount.
.BANK 42 SLOT 0
.ORG $AF20
.SECTION "LightenScenePalette" FORCE
LightenScenePalette:
    sep #$20
    sta.b $3C
    lda.b $06
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.b $07
    sta.b $3D
    ldy.w #$0000
LightenScenePaletteLoop16:
    lda [eaStream],y
    sta.b $06
    iny
    lda [eaStream],y
    sta.b $07
    iny
    lda.b $3C
    sta.b $38
    sta.b $39
    sta.b $3A
    jsr.w AddSceneColor
    sta.w wEaPalette,x
    inx
    xba
    sta.w wEaPalette,x
    inx
    dec.b $3D
    bne LightenScenePaletteLoop16
    rts
LightenScenePaletteEnd:
.ENDS

; Increase red and blue with half the change in green.
.BANK 42 SLOT 0
.ORG $AF59
.SECTION "TintScenePalette" FORCE
TintScenePalette:
    sep #$20
    sta.b $3C
    lda.b $06
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.b $07
    sta.b $3D
    ldy.w #$0000
TintScenePaletteLoop16:
    lda [eaStream],y
    sta.b $06
    iny
    lda [eaStream],y
    sta.b $07
    iny
    lda.b $3C
    sta.b $3A
    sta.b $38
    lsr a
    sta.b $39
    jsr.w AddSceneColor
    sta.w wEaPalette,x
    inx
    xba
    sta.w wEaPalette,x
    inx
    dec.b $3D
    bne TintScenePaletteLoop16
    rts
TintScenePaletteEnd:
.ENDS

; Mix two state words with beam registers and the incoming
; carry. Restore P after loading the result byte.
.BANK 42 SLOT 0
.ORG $B4AD
.SECTION "RollSceneRandom" FORCE
RollSceneRandom:
    php
    rep #$20
    lda.w wEaCarry
    adc.w wEaSeed
    rol a
    ror.w wEaCarry
    adc.w wEaCarry
    sta.w wEaCarry
    adc.l SLHV
    adc.l STAT77
    adc.l OPHCT
    sta.w wEaSeed
    ror.w wEaSeed
    rol a
    adc.w wEaSeed
    sta.w wEaRandom
    sep #$20
    lda.w wEaRandom
    plp
    rts
RollSceneRandomEnd:
.ENDS

; Read one quadrant at D9:C200, then swap and negate
; components according to the high two angle bits.
.BANK 42 SLOT 0
.ORG $B4E0
.SECTION "SceneUnitVector" FORCE
SceneUnitVector:
    phx
    php
    rep #$20
    lda.b $06
    and.w #$007F
    asl a
    asl a
    tax
    lda.b $06
    asl.b $06
    rol a
    xba
    and.w #$01FF
    sta.b $06
    lda.l $D9C200,x
    sta.b $0A
    lda.l $D9C202,x
    sta.b $0E
    lda.b $06
    beq SceneUnitVectorAt65
    cmp.w #$0001
    bne SceneUnitVectorAt3E
    lda.b $0A
    ldx.b $0E
    sta.b $0E
    stx.b $0A
    lda.w #$FFFF
    eor.b $0A
    inc a
    sta.b $0A
    bra SceneUnitVectorAt65
SceneUnitVectorAt3E:
    cmp.w #$0002
    bne SceneUnitVectorAt55
    lda.w #$FFFF
    eor.b $0A
    inc a
    sta.b $0A
    lda.w #$FFFF
    eor.b $0E
    inc a
    sta.b $0E
    bra SceneUnitVectorAt65
SceneUnitVectorAt55:
    lda.b $0A
    ldx.b $0E
    sta.b $0E
    stx.b $0A
    lda.w #$FFFF
    eor.b $0E
    inc a
    sta.b $0E
SceneUnitVectorAt65:
    lda.b $0A
    sta.b $06
    lda.b $0E
    sta.b $0A
    plp
    plx
    rts
SceneUnitVectorEnd:
.ENDS

; Multiply 16-bit 06 by byte 0A using two hardware
; products. Store the 24-bit result at 06.
.BANK 42 SLOT 0
.ORG $B550
.SECTION "MultiplySceneByByte" FORCE
MultiplySceneByByte:
    php
    sep #$20
    lda.b $0A
    sta.l WRMPYA
    lda.b $06
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l RDMPYL
    sta.b $06
    lda.l $004217
    sta.b $0C
    lda.b $07
    sta.l WRMPYB
    lda.b $0C
    sta.b $07
    stz.b $08
    rep #$20
    clc
    lda.l RDMPYL
    adc.b $07
    sta.b $07
    plp
    rts
MultiplySceneByByteEnd:
.ENDS

; Two restoring steps per loop. Return quotient in 06
; and remainder in 0A.
.BANK 42 SLOT 0
.ORG $B588
.SECTION "DivideSceneWords" FORCE
DivideSceneWords:
    php
    phx
    rep #$20
    lda.w #$0000
    sta.b $08
    ldx.w #$0008
DivideSceneWordsLoop0C:
    asl.b $08
    asl.b $06
    rol a
    cmp.b $0A
    bcc DivideSceneWordsAt19
    sbc.b $0A
    inc.b $08
DivideSceneWordsAt19:
    asl.b $08
    asl.b $06
    rol a
    cmp.b $0A
    bcc DivideSceneWordsAt26
    sbc.b $0A
    inc.b $08
DivideSceneWordsAt26:
    dex
    bne DivideSceneWordsLoop0C
    sta.b $0A
    lda.b $08
    sta.b $06
    plx
    plp
    rts
DivideSceneWordsEnd:
.ENDS
