; Choose the actor row by layer bits. Move it 31 steps
; toward the fixed grayscale levels.
.BANK 63 SLOT 0
.ORG $BB62
.SECTION "GrayActorPalette" FORCE
GrayActorPalette:
    lda.w wObjectLayer,x
    lsr a
    rep #$20
    and.w #$0007
    tay
    sep #$20
    and.b #$07
    clc
    adc.b #$08
    sta.w wEffectColorSlot
    lda.w wObjectPalettes,y
    sta.w wEffectColorA
    jsr.w LoadEffectActorRow
    ldx.w #$0000
GrayActorPaletteLoop20:
    lda.l GrayActorChannels,x
    sta.w wEffectOtherColors,x
    inx
    cpx.w #$0050
    bne GrayActorPaletteLoop20
    lda.b #$1F
GrayActorPaletteLoop2F:
    pha
    jsl.l BlendObjectRow
    jsl.l RunTransferFrame
    pla
    dec a
    bne GrayActorPaletteLoop2F
    rtl
GrayActorPaletteEnd:
.ENDS

; Thirty more steps with the current source and target.
.BANK 63 SLOT 0
.ORG $BB9F
.SECTION "RestoreGrayPalette" FORCE
RestoreGrayPalette:
    lda.b #$1E
RestoreGrayPaletteLoop02:
    pha
    jsl.l BlendObjectRow
    jsl.l RunTransferFrame
    pla
    dec a
    bne RestoreGrayPaletteLoop02
    rtl
RestoreGrayPaletteEnd:
.ENDS

; Put the actor row in the target buffer and start from
; the grayscale records. Apply the first step immediately.
.BANK 63 SLOT 0
.ORG $BBAF
.SECTION "SeedGrayPalette" FORCE
SeedGrayPalette:
    lda.w wObjectLayer,x
    lsr a
    rep #$20
    and.w #$0007
    tay
    sep #$20
    and.b #$07
    clc
    adc.b #$08
    sta.w wEffectColorSlot
    lda.w wObjectPalettes,y
    sta.w wEffectColorA
    jsr.w LoadEffectActorRow
    ldx.w #$0000
SeedGrayPaletteLoop20:
    lda.w wEffectColors,x
    sta.w wEffectOtherColors,x
    lda.l GrayActorChannels,x
    sta.w wEffectColors,x
    inx
    cpx.w #$0050
    bne SeedGrayPaletteLoop20
    jsl.l BlendObjectRow
    rtl
SeedGrayPaletteEnd:
.ENDS

; Resolve the palette ID and hardware slot from layer bits.
.BANK 63 SLOT 0
.ORG $BBE7
.SECTION "PulseActorRow" FORCE
PulseActorRow:
    lda.w wObjectLayer,x
    lsr a
    rep #$20
    and.w #$0007
    tay
    sep #$20
    pha
    lda.w wObjectPalettes,y
    sta.w wEffectColorA
    pla
    bra PulseSelectedPalette
PulseActorRowEnd:
.ENDS

; Search the list first. Leave without a fade if missing.
.BANK 63 SLOT 0
.ORG $BBFD
.SECTION "PulsePalette2C" FORCE
PulsePalette2C:
    lda.b #$2C
    sta.w wEffectColorA
    lda.w wObjectPaletteCount
    sta.b $8D
    ldy.w #$0000
PulsePalette2CLoop0D:
    lda.w wObjectPalettes,y
    cmp.b #$2C
    beq PulseSelectedPalette
    iny
    dec.b $8D
    bne PulsePalette2CLoop0D
    rtl
PulsePalette2CEnd:
.ENDS

; Block action processing and take seven steps over 28
; frames. The blue target here is the literal word 7C00.
.BANK 63 SLOT 0
.ORG $BC17
.SECTION "PulseSelectedPalette" FORCE
PulseSelectedPalette:
    tya
    clc
    adc.b #$08
    sta.w wEffectColorSlot
    inc.w wEventFadeBusy
    stz.w wActionReady
    jsr.w LoadEffectActorRow
    ldx.w #$0000
PulseSelectedPaletteLoop13:
    lda.b #$1F
    sta.w wEffectOtherColors,x
    rep #$20
    lda.w #$03E0
    sta.w $BB76,x
    lda.w #$7C00
    sta.w $BB78,x
    sep #$20
    inx
    inx
    inx
    inx
    inx
    cpx.w #$0050
    bne PulseSelectedPaletteLoop13
    lda.b #$07
PulseSelectedPaletteLoop34:
    pha
    jsl.l BlendObjectRow
    jsl.l RunFrameWithoutVmLong
    jsl.l RunFrameWithoutVmLong
    jsl.l RunFrameWithoutVmLong
    jsl.l RunFrameWithoutVmLong
    pla
    dec a
    bne PulseSelectedPaletteLoop34
    stz.w wEventFadeBusy
    lda.b #$01
    sta.w wActionReady
    rtl
PulseSelectedPaletteEnd:
.ENDS

; Use the corresponding actor palette as the initial ID.
.BANK 63 SLOT 0
.ORG $BC6D
.SECTION "DarkenActorRow" FORCE
DarkenActorRow:
    lda.w wObjectLayer,x
    lsr a
    rep #$20
    and.w #$0007
    tay
    sep #$20
    pha
    lda.w wObjectPalettes,y
    sta.w wEffectColorA
    pla
    clc
    adc.b #$08
    sta.w wEffectColorSlot
    bra DarkenPalette2CAt05
DarkenActorRowEnd:
.ENDS

; Preserve the current row across a reload and exchange.
; Clear the target and take seven steps toward black.
.BANK 63 SLOT 0
.ORG $BC89
.SECTION "DarkenPalette2C" FORCE
DarkenPalette2C:
    lda.b #$2C
    sta.w wEffectColorA
DarkenPalette2CAt05:
    inc.w wEventFadeBusy
    stz.w wActionReady
    ldx.w #$0000
DarkenPalette2CLoop0E:
    lda.w wEffectColors,x
    sta.w wEffectOtherColors,x
    inx
    cpx.w #$0050
    bne DarkenPalette2CLoop0E
    jsr.w LoadEffectActorRow
    ldx.w #$0000
DarkenPalette2CLoop20:
    lda.w wEffectOtherColors,x
    pha
    lda.w wEffectColors,x
    sta.w wEffectOtherColors,x
    pla
    sta.w wEffectColors,x
    inx
    cpx.w #$0050
    bne DarkenPalette2CLoop20
    ldx.w #$0000
DarkenPalette2CLoop37:
    lda.b #$00
    sta.w wEffectOtherColors,x
    inx
    cpx.w #$0050
    bne DarkenPalette2CLoop37
    lda.b #$07
DarkenPalette2CLoop44:
    pha
    jsl.l BlendObjectRow
    jsl.l RunFrameWithoutVmLong
    jsl.l RunFrameWithoutVmLong
    jsl.l RunFrameWithoutVmLong
    jsl.l RunFrameWithoutVmLong
    pla
    dec a
    bne DarkenPalette2CLoop44
    stz.w wEventFadeBusy
    lda.b #$01
    sta.w wActionReady
    rtl
DarkenPalette2CEnd:
.ENDS

; Expand a pair of independent row IDs into BB25 and BB75.
.BANK 63 SLOT 0
.ORG $BCEF
.SECTION "SplitFieldPair" FORCE
SplitFieldPair:
    rep #$20
    lda.w wMapLayout
    and.w #$0003
    xba
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$A400
    sta.b dpEffectSource
    lda.w wEffectColorA
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b dpEffectSource
    sta.b dpEffectSource
    sep #$20
    lda.b #$EC
    sta.b dpEffectBank
    ldx.w #$BB25
    stx.b dpEffectDestination
    jsr.w SplitEffectPalette
    rep #$20
    lda.w wMapLayout
    and.w #$0003
    xba
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$A400
    sta.b dpEffectSource
    lda.w wEffectColorB
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b dpEffectSource
    sta.b dpEffectSource
    sep #$20
    lda.b #$EC
    sta.b dpEffectBank
    ldx.w #$BB75
    stx.b dpEffectDestination
    jsr.w SplitEffectPalette
    rtl
SplitFieldPairEnd:
.ENDS

; Two triples at EF00 supply source, target and hardware
; row. Move both pairs one step per four frames, 32 times.
.BANK 63 SLOT 0
.ORG $BD54
.SECTION "BlendTwoFieldRows" FORCE
BlendTwoFieldRows:
    lda.w $EF02
    sta.w wEffectColorSlot
    lda.w $EF05
    sta.w wEffectSecondSlot
    ldx.w #$BB25
    stx.b dpEffectDestination
    lda.w $EF00
    jsr.w SplitFieldRow
    ldx.w #$BB75
    stx.b dpEffectDestination
    lda.w $EF01
    jsr.w SplitFieldRow
    ldx.w #$BBC5
    stx.b dpEffectDestination
    lda.w $EF03
    jsr.w SplitFieldRow
    ldx.w #$BC15
    stx.b dpEffectDestination
    lda.w $EF04
    jsr.w SplitFieldRow
    lda.b #$20
BlendTwoFieldRowsLoop3A:
    pha
    jsr.w BlendRowPair
    jsl.l RunFrameWithoutVmLong
    jsl.l RunFrameWithoutVmLong
    jsl.l RunFrameWithoutVmLong
    jsl.l RunFrameWithoutVmLong
    pla
    dec a
    bne BlendTwoFieldRowsLoop3A
    rtl
BlendTwoFieldRowsEnd:
.ENDS

; Use the layout to select the 2000-byte set, then index
; the palette with A and expand into the caller buffer.
.BANK 63 SLOT 0
.ORG $BDA7
.SECTION "SplitFieldRow" FORCE
SplitFieldRow:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b dpEffectSource
    lda.w wMapLayout
    and.w #$0003
    xba
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$A400
    clc
    adc.b dpEffectSource
    sta.b dpEffectSource
    sep #$20
    lda.b #$EC
    sta.b dpEffectBank
    jsr.w SplitEffectPalette
    rts
SplitFieldRowEnd:
.ENDS

; Expand both IDs from the object palette pool in EC.
.BANK 63 SLOT 0
.ORG $BDD2
.SECTION "SplitObjectPair" FORCE
SplitObjectPair:
    rep #$20
    lda.w wEffectColorA
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc.w #$8000
    sta.b dpEffectSource
    sep #$20
    lda.b #$EC
    sta.b dpEffectBank
    ldx.w #$BB25
    stx.b dpEffectDestination
    jsr.w SplitEffectPalette
    rep #$20
    lda.w wEffectColorB
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc.w #$8000
    sta.b dpEffectSource
    sep #$20
    lda.b #$EC
    sta.b dpEffectBank
    ldx.w #$BB75
    stx.b dpEffectDestination
    jsr.w SplitEffectPalette
    rtl
SplitObjectPairEnd:
.ENDS

; Initialize the first row to zero and expand the second.
.BANK 63 SLOT 0
.ORG $BE13
.SECTION "SplitBlackPair" FORCE
SplitBlackPair:
    ldx.w #$0000
SplitBlackPairLoop03:
    stz.w wEffectColors,x
    inx
    cpx.w #$0050
    bne SplitBlackPairLoop03
    rep #$20
    lda.w wEffectColorA
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc.w #$8000
    sta.b dpEffectSource
    sep #$20
    lda.b #$EC
    sta.b dpEffectBank
    ldx.w #$BB75
    stx.b dpEffectDestination
    jsr.w SplitEffectPalette
    rtl
SplitBlackPairEnd:
.ENDS

; Resolve the palette ID at BAB5 into the first row.
.BANK 63 SLOT 0
.ORG $BE40
.SECTION "LoadEffectActorRow" FORCE
LoadEffectActorRow:
    rep #$20
    lda.w wEffectColorA
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc.w #$8000
    sta.b dpEffectSource
    sep #$20
    lda.b #$EC
    sta.b dpEffectBank
    ldx.w #$BB25
    stx.b dpEffectDestination
    jsr.w SplitEffectPalette
    rts
LoadEffectActorRowEnd:
.ENDS

; Take one step toward BB75 and send a single row.
.BANK 63 SLOT 0
.ORG $BE61
.SECTION "BlendObjectRow" FORCE
BlendObjectRow:
    jsr.w StepFirstPair
    jsr.w QueueBlendRow
    rtl
BlendObjectRowEnd:
.ENDS

; Step both pairs before queueing either result.
.BANK 63 SLOT 0
.ORG $BE68
.SECTION "BlendRowPair" FORCE
BlendRowPair:
    jsr.w StepFirstPair
    jsr.w StepSecondPair
    jsr.w QueueBlendPair
    rts
BlendRowPairEnd:
.ENDS

; Offset source and destination by two rows and output by one.
.BANK 63 SLOT 0
.ORG $BE72
.SECTION "StepSecondPair" FORCE
StepSecondPair:
    ldx.w #$00A0
    ldy.w #$0020
    bra StepFirstPairAt06
StepSecondPairEnd:
.ENDS

; Change sixteen five-byte entries. Negative channels always
; increase, other values approach the corresponding target.
.BANK 63 SLOT 0
.ORG $BE7A
.SECTION "StepFirstPair" FORCE
StepFirstPair:
    ldx.w #$0000
    ldy.w #$0000
StepFirstPairAt06:
    lda.b #$10
    sta.b $8D
StepFirstPairLoop0A:
    lda.w wEffectColors,x
    bmi StepFirstPairAt19
    cmp.w wEffectOtherColors,x
    beq StepFirstPairAt1A
    bcc StepFirstPairAt19
    dec a
    bra StepFirstPairAt1A
StepFirstPairAt19:
    inc a
StepFirstPairAt1A:
    sta.w wEffectColors,x
    inx
    rep #$20
    lda.w wEffectColors,x
    bmi StepFirstPairAt32
    cmp.w wEffectOtherColors,x
    beq StepFirstPairAt36
    bcc StepFirstPairAt32
    sec
    sbc.w #$0020
    bra StepFirstPairAt36
StepFirstPairAt32:
    clc
    adc.w #$0020
StepFirstPairAt36:
    sta.w wEffectColors,x
    inx
    inx
    lda.w wEffectColors,x
    bmi StepFirstPairAt4D
    cmp.w wEffectOtherColors,x
    beq StepFirstPairAt51
    bcc StepFirstPairAt4D
    sec
    sbc.w #$0004
    bra StepFirstPairAt51
StepFirstPairAt4D:
    clc
    adc.w #$0004
StepFirstPairAt51:
    sta.w wEffectColors,x
    inx
    inx
    sep #$20
    jsr.w PackSignedEffect
    dec.b $8D
    bne StepFirstPairLoop0A
    rts
StepFirstPairEnd:
.ENDS

; Pack and queue one row without adjusting it first.
.BANK 63 SLOT 0
.ORG $BEDA
.SECTION "PackFieldColors" FORCE
PackFieldColors:
    ldx.w #$0000
    ldy.w #$0000
    lda.b #$10
    sta.b $8D
PackFieldColorsLoop0A:
    inx
    inx
    inx
    inx
    inx
    jsr.w PackSignedEffect
    dec.b $8D
    bne PackFieldColorsLoop0A
    jsr.w QueueBlendRow
    rtl
PackFieldColorsEnd:
.ENDS

; Clamp high unsigned values to each component maximum.
.BANK 63 SLOT 0
.ORG $BEF4
.SECTION "PackUnsignedEffect" FORCE
PackUnsignedEffect:
    stz.b $91
    lda.w $BB20,x
    cmp.b #$1F
    bcc PackUnsignedEffectAt0B
    lda.b #$1F
PackUnsignedEffectAt0B:
    sta.b $90
    rep #$20
    lda.w $BB21,x
    cmp.w #$03E0
    bcc PackUnsignedEffectAt1A
    lda.w #$03E0
PackUnsignedEffectAt1A:
    ora.b $90
    sta.b $90
    lda.w $BB23,x
    cmp.w #$007C
    bcc PackUnsignedEffectAt29
    lda.w #$007C
PackUnsignedEffectAt29:
    ora.b $91
    sta.b $91
    lda.b $90
    sta.w wEffectPacked,y
    iny
    iny
    sep #$20
    rts
PackUnsignedEffectEnd:
.ENDS

; Apply zero floors as well. Inputs end immediately
; before X, output starts at C125 plus Y.
.BANK 63 SLOT 0
.ORG $BF2B
.SECTION "PackSignedEffect" FORCE
PackSignedEffect:
    stz.b $91
    lda.w $BB20,x
    bmi PackSignedEffectAt0F
    cmp.b #$1F
    bcc PackSignedEffectAt11
    lda.b #$1F
    bra PackSignedEffectAt11
PackSignedEffectAt0F:
    lda.b #$00
PackSignedEffectAt11:
    sta.b $90
    rep #$20
    lda.w $BB21,x
    bmi PackSignedEffectAt24
    cmp.w #$03E0
    bcc PackSignedEffectAt27
    lda.w #$03E0
    bra PackSignedEffectAt27
PackSignedEffectAt24:
    lda.w #$0000
PackSignedEffectAt27:
    ora.b $90
    sta.b $90
    lda.w $BB23,x
    bmi PackSignedEffectAt3A
    cmp.w #$007C
    bcc PackSignedEffectAt3D
    lda.w #$007C
    bra PackSignedEffectAt3D
PackSignedEffectAt3A:
    lda.w #$0000
PackSignedEffectAt3D:
    ora.b $91
    sta.b $91
    lda.b $90
    sta.w wEffectPacked,y
    iny
    iny
    sep #$20
    rts
PackSignedEffectEnd:
.ENDS

; Send one row, destination BAB7 times sixteen.
.BANK 63 SLOT 0
.ORG $BF76
.SECTION "QueueBlendRow" FORCE
QueueBlendRow:
    phx
    ldx.b dpQueue0100Cursor
    lda.b #$7E
    sta.b $05,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.w wEffectColorSlot
    asl a
    asl a
    asl a
    asl a
    sta.b $01,x
    rep #$20
    lda.w #$C125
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
QueueBlendRowEnd:
.ENDS

; Append two consecutive entries and a single terminator.
; Destinations come from BAB7 and BABA.
.BANK 63 SLOT 0
.ORG $BFA3
.SECTION "QueueBlendPair" FORCE
QueueBlendPair:
    phx
    ldx.b dpQueue0100Cursor
    lda.b #$7E
    sta.b $05,x
    sta.b $0D,x
    lda.b #$40
    sta.b $00,x
    sta.b $08,x
    stz.b $10,x
    lda.w wEffectColorSlot
    asl a
    asl a
    asl a
    asl a
    sta.b $01,x
    lda.w wEffectSecondSlot
    asl a
    asl a
    asl a
    asl a
    sta.b $09,x
    rep #$20
    lda.w #$C125
    sta.b $03,x
    lda.w #$C145
    sta.b $0B,x
    lda.w #$0020
    sta.b $06,x
    sta.b $0E,x
    txa
    clc
    adc.w #$0010
    sta.b dpQueue0100Cursor
    sep #$20
    plx
    rts
QueueBlendPairEnd:
.ENDS
