; Set the low scene bits from flags at 0903 and 0904.
.BANK 1 SLOT 0
.ORG $0712
.SECTION "SelectBattleScene" FORCE
SelectBattleScene:
    lda.w wC1SceneFlags
    bit.b #$20
    bne SelectBattleSceneAt0F
    lda.w wC1EntryFlags
    bit.b #$10
    bne SelectBattleSceneAt15
    rts
SelectBattleSceneAt0F:
    lda.b #$01
    tsb.w wC1SceneMode
    rts
SelectBattleSceneAt15:
    bit.b #$20
    bne SelectBattleSceneAt1F
    lda.b #$02
    tsb.w wC1SceneMode
    rts
SelectBattleSceneAt1F:
    lda.b #$03
    tsb.w wC1SceneMode
    rts
SelectBattleSceneEnd:
.ENDS

; Bit 2 uses the E2 seed. Values 1..4 in bits 3..5 select three wave tables.
.BANK 1 SLOT 0
.ORG $0737
.SECTION "PrepareEnvironmentWave" FORCE
PrepareEnvironmentWave:
    stz.w $7772
    lda.w wC1Environment
    bit.b #$04
    beq PrepareEnvironmentWaveAt0D
    jmp.w SeedBattleEnvironment
PrepareEnvironmentWaveAt0D:
    and.b #$38
    lsr a
    lsr a
    lsr a
    dec a
    beq PrepareEnvironmentWaveAt1F
    dec a
    beq PrepareEnvironmentWaveAt38
    dec a
    beq PrepareEnvironmentWaveAt51
    dec a
    beq PrepareEnvironmentWaveAt51
    rts
PrepareEnvironmentWaveAt1F:
    ldx.w #EnvironmentHorizontal
    jsr.w WidenEnvironmentWave
    lda.b #$A0
    sta.w $0D64
    lda.b #$08
    jsr.w RepeatEnvironmentWave
    lda.b #$42
    sta.w $0D64
    lda.b #$0F
    bra InstallEnvironmentHdma
PrepareEnvironmentWaveAt38:
    ldx.w #EnvironmentPairs
    jsr.w WidenEnvironmentWave
    lda.b #$90
    sta.w $0D64
    lda.b #$10
    jsr.w RepeatEnvironmentWave
    lda.b #$43
    sta.w $0D64
    lda.b #$0F
    bra InstallEnvironmentHdma
PrepareEnvironmentWaveAt51:
    ldx.w #EnvironmentVertical
    jsr.w WidenEnvironmentWave
    lda.b #$A0
    sta.w $0D64
    lda.b #$08
    jsr.w RepeatEnvironmentWave
    lda.b #$42
    sta.w $0D64
    lda.b #$10
    bra InstallEnvironmentHdma
PrepareEnvironmentWaveEnd:
.ENDS

; A selects the destination register. Indirect table and payload both live in 7E.
.BANK 1 SLOT 0
.ORG $07A1
.SECTION "InstallEnvironmentHdma" FORCE
InstallEnvironmentHdma:
    sta.l BBAD3
    lda.w $0D64
    sta.l DMAP3
    lda.b #$7E
    sta.l A1B3
    sta.l DASB3
    rep #$20
    lda.w #$76FB
    sta.l A1TL3
    stz.w $7770
    sep #$20
    lda.b #$08
    tsb.w wC1HdmaMask
    rts
InstallEnvironmentHdmaEnd:
.ENDS

; Widen 32 C1 samples to unsigned words.
.BANK 1 SLOT 0
.ORG $07CA
.SECTION "WidenEnvironmentWave" FORCE
WidenEnvironmentWave:
    ldy.w #$0000
WidenEnvironmentWaveLoop03:
    lda.l $C10000,x
    sta.w wC1Hdma3Values,y
    lda.b #$00
    sta.w $772D,y
    inx
    iny
    iny
    cpy.w #$0040
    bne WidenEnvironmentWaveLoop03
    rts
WidenEnvironmentWaveEnd:
.ENDS

; A counts three-byte entries. Reuse the same payload pointer and append a zero.
.BANK 1 SLOT 0
.ORG $07E2
.SECTION "RepeatEnvironmentWave" FORCE
RepeatEnvironmentWave:
    sta.w $0D6F
    ldx.w #$0000
RepeatEnvironmentWaveLoop06:
    lda.w $0D64
    sta.w wC1Hdma3Table,x
    rep #$20
    lda.w #$772C
    sta.w $76FC,x
    sep #$20
    inx
    inx
    inx
    dec.w $0D6F
    bne RepeatEnvironmentWaveLoop06
    stz.w wC1Hdma3Table,x
    rts
RepeatEnvironmentWaveEnd:
.ENDS

; Copy 32 bytes from E2 and clear the parallel buffer.
.BANK 1 SLOT 0
.ORG $0804
.SECTION "SeedBattleEnvironment" FORCE
SeedBattleEnvironment:
    ldx.w #$0000
SeedBattleEnvironmentLoop03:
    lda.l $E27AC0,x
    sta.w wC1EnvironmentSeed,x
    stz.w wC1EnvironmentWork,x
    inx
    cpx.w #$0020
    bne SeedBattleEnvironmentLoop03
    rts
SeedBattleEnvironmentEnd:
.ENDS

; Use four-byte records, with alternate mode/index pairs for 35..38
; and a separate palette path for the bit 6 selectors.
.BANK 1 SLOT 0
.ORG $0878
.SECTION "LoadBattleBackdrop" FORCE
LoadBattleBackdrop:
    lda.w wC1Backdrop
    cmp.b #$35
    beq LoadBattleBackdropAt85
    cmp.b #$36
    beq LoadBattleBackdropAt85
    cmp.b #$37
    beq LoadBattleBackdropAt85
    cmp.b #$38
    beq LoadBattleBackdropAt85
    bit.b #$40
    bne LoadBattleBackdropAt48
    sta.w wC1BackdropId
LoadSelectedBackdrop:
    sta.l WRMPYA
    lda.b #$04
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    sta.w wC1BackdropIndex
    tax
    sep #$20
    lda.l BackdropLayers,x
    and.b #$7F
    sta.w wC1BackdropMode
    jsr.w SelectBackdropWave
    jsr.w LoadBackdropTiles
    jsr.w LoadBackdropMaps
    jmp.w LoadBackdropColors
LoadBattleBackdropAt48:
    and.b #$3F
    asl a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l BackdropVariants,x
    and.b #$7F
    sta.w wC1BackdropMode
    lda.l BackdropVariants+$1,x
    sta.w wC1BackdropId
    sta.l WRMPYA
    lda.b #$04
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    sta.w wC1BackdropIndex
    tax
    sep #$20
    jsr.w LoadBackdropTiles
    jsr.w LoadBackdropMaps
    jmp.w LoadAlternateBackdropColors
LoadBattleBackdropAt85:
    sec
    sbc.b #$35
    asl a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l BackdropSubstitutes,x
    and.b #$7F
    sta.w wC1BackdropMode
    phx
    jsr.w SelectBackdropWave
    plx
    lda.l BackdropSubstitutes+$1,x
    sta.w wC1BackdropId
    sta.l WRMPYA
    lda.b #$04
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    sta.w wC1BackdropIndex
    tax
    sep #$20
    jsr.w LoadBackdropTiles
    jsr.w LoadBackdropMaps
    jmp.w LoadBackdropColors
LoadBattleBackdropEnd:
.ENDS

; High nibbles 3,4,6 target BG1 vertical scroll. Mode 5 sets up horizontal bands.
.BANK 1 SLOT 0
.ORG $0940
.SECTION "SelectBackdropWave" FORCE
SelectBackdropWave:
    and.b #$F0
    cmp.b #$30
    beq SelectBackdropWaveAt13
    cmp.b #$40
    beq SelectBackdropWaveAt1D
    cmp.b #$50
    beq SelectBackdropWaveAt31
    cmp.b #$60
    beq SelectBackdropWaveAt27
    rts
SelectBackdropWaveAt13:
    ldx.w #BackdropLargeWave
    jsr.w WidenBackdropWave
    lda.b #$0E
    bra RepeatBackdropWave
SelectBackdropWaveAt1D:
    ldx.w #BackdropSmallWave
    jsr.w WidenBackdropWave
    lda.b #$0E
    bra RepeatBackdropWave
SelectBackdropWaveAt27:
    ldx.w #BackdropFineWave
    jsr.w WidenBackdropWave
    lda.b #$0E
    bra RepeatBackdropWave
SelectBackdropWaveAt31:
    ldx.w #BackdropLevelBands
    jsr.w WidenBackdropWave
    lda.b #$1F
    sta.w wC1Hdma2Table
    lda.b #$50
    sta.w $76A3
    sta.w $76A6
    lda.b #$40
    sta.w $76A9
    stz.w $76AC
    rep #$20
    stz.w wC1Hdma2Values
    lda.w #$76B9
    sta.w $76A1
    stz.w $76BB
    lda.w #$76BB
    sta.w $76A4
    sta.w $76A7
    stz.w $76BD
    lda.w #$76BD
    sta.w $76AA
    sep #$20
    lda.b #$0D
    bra InstallBackdropHdma
SelectBackdropWaveEnd:
.ENDS

; Eight 32-line entries share the expanded payload.
.BANK 1 SLOT 0
.ORG $09B2
.SECTION "RepeatBackdropWave" FORCE
RepeatBackdropWave:
    pha
    lda.b #$08
    sta.w $0D6F
    ldx.w #$0000
RepeatBackdropWaveLoop09:
    lda.b #$A0
    sta.w wC1Hdma2Table,x
    rep #$20
    lda.w #$76B9
    sta.w $76A1,x
    sep #$20
    inx
    inx
    inx
    dec.w $0D6F
    bne RepeatBackdropWaveLoop09
    stz.w wC1Hdma2Table,x
    pla
RepeatBackdropWaveEnd:
.ENDS

; Use indirect mode 2 on channel 2, both banks 7E.
.BANK 1 SLOT 0
.ORG $09D6
.SECTION "InstallBackdropHdma" FORCE
InstallBackdropHdma:
    sta.l BBAD2
    lda.b #$42
    sta.l DMAP2
    lda.b #$7E
    sta.l A1B2
    sta.l DASB2
    rep #$20
    lda.w #$76A0
    sta.l A1TL2
    sep #$20
    lda.b #$04
    tsb.w wC1HdmaMask
    rts
InstallBackdropHdmaEnd:
.ENDS

; Widen the selected 32 C1 samples into the channel 2 payload.
.BANK 1 SLOT 0
.ORG $09FB
.SECTION "WidenBackdropWave" FORCE
WidenBackdropWave:
    ldy.w #$0000
WidenBackdropWaveLoop03:
    lda.l $C10000,x
    sta.w wC1Hdma2Values,y
    lda.b #$00
    sta.w $76BA,y
    inx
    iny
    iny
    cpy.w #$0040
    bne WidenBackdropWaveLoop03
    rts
WidenBackdropWaveEnd:
.ENDS

; Decode up to three tile blocks for VRAM 6000, 6800 and 7000.
.BANK 1 SLOT 0
.ORG $0A93
.SECTION "LoadBackdropTiles" FORCE
LoadBackdropTiles:
    ldx.w wC1BackdropIndex
    inx
    jsr.w LocateF9Backdrop
    ldx.w #$6000
    jsr.w UploadBackdropTiles
    ldx.w wC1BackdropIndex
    inx
    inx
    jsr.w LocateF9Backdrop
    ldx.w #$6800
    jsr.w UploadBackdropTiles
    lda.w wC1EntryFlags
    bit.b #$08
    beq LoadBackdropTilesAt23
    rts
LoadBackdropTilesAt23:
    ldx.w wC1BackdropIndex
    lda.l BackdropLayers,x
    inx
    inx
    inx
    bit.b #$80
    beq LoadBackdropTilesAt36
    jsr.w LocateF9Backdrop
    bra LoadBackdropTilesAt39
LoadBackdropTilesAt36:
    jsr.w LocateE2Backdrop
LoadBackdropTilesAt39:
    ldx.w #$7000
    jmp.w UploadBackdropTiles
LoadBackdropTilesEnd:
.ENDS

; Use the E2 offset directory and its header adjustment.
.BANK 1 SLOT 0
.ORG $0AD2
.SECTION "LocateE2Backdrop" FORCE
LocateE2Backdrop:
    lda.l BackdropLayers,x
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $E20000,x
    clc
    adc.w #$0020
    sta.w wC1Source
    sep #$20
    lda.b #$E2
    sta.w $1049
    jmp.w DecodeBackdropPlanes
LocateE2BackdropEnd:
.ENDS

; Load a three-byte source from F9:AD00.
.BANK 1 SLOT 0
.ORG $0AF2
.SECTION "LocateF9Backdrop" FORCE
LocateF9Backdrop:
    lda.l BackdropLayers,x
    sta.l WRMPYA
    lda.b #$03
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    tax
    lda.l romGraphicSources,x
    sta.w wC1Source
    sep #$20
    lda.l romGraphicSources+$2,x
    sta.w $1049
    jmp.w DecodeBackdropPlanes
LocateF9BackdropEnd:
.ENDS

; With D=1000 decode four streams at byte offsets 0, 1, 16 and 17.
.BANK 1 SLOT 0
.ORG $0B1D
.SECTION "DecodeBackdropPlanes" FORCE
DecodeBackdropPlanes:
    ldx.w #$1000
    phx
    pld
    ldy.w #$0000
    ldx.w #$0000
    jsr.w DecodeBackdropRuns
    iny
    ldx.w #$0001
    jsr.w DecodeBackdropRuns
    iny
    ldx.w #$0010
    jsr.w DecodeBackdropRuns
    iny
    ldx.w #$0011
    jsr.w DecodeBackdropRuns
    ldx.w #$0000
    phx
    pld
    rts
DecodeBackdropPlanesEnd:
.ENDS

; High bit selects literal bytes. The low bits encode length minus one.
.BANK 1 SLOT 0
.ORG $0B46
.SECTION "DecodeBackdropRuns" FORCE
DecodeBackdropRuns:
    lda.b #$08
    sta.w $0D64
DecodeBackdropRunsLoop05:
    lda [c1Source],y
    iny
    bit.b #$80
    beq DecodeBackdropRunsAt29
    and.b #$7F
    inc a
    sta.w $0D65
DecodeBackdropRunsLoop12:
    lda [c1Source],y
    sta.w $8200,x
    jsr.w AdvanceBackdropPlane
    iny
    inx
    inx
    dec.w $0D65
    bne DecodeBackdropRunsLoop12
    lda [c1Source],y
    cmp.b #$00
    bne DecodeBackdropRunsLoop05
    rts
DecodeBackdropRunsAt29:
    inc a
    sta.w $0D65
DecodeBackdropRunsLoop2D:
    lda [c1Source],y
    sta.w $8200,x
    jsr.w AdvanceBackdropPlane
    inx
    inx
    dec.w $0D65
    bne DecodeBackdropRunsLoop2D
    iny
    lda [c1Source],y
    cmp.b #$00
    bne DecodeBackdropRunsLoop05
    rts
DecodeBackdropRunsEnd:
.ENDS

; Skip to the next tile after eight rows of a plane.
.BANK 1 SLOT 0
.ORG $0B8A
.SECTION "AdvanceBackdropPlane" FORCE
AdvanceBackdropPlane:
    dec.w $0D64
    beq AdvanceBackdropPlaneAt06
    rts
AdvanceBackdropPlaneAt06:
    lda.b #$08
    sta.w $0D64
    rep #$20
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    rts
AdvanceBackdropPlaneEnd:
.ENDS

; Transfer 1000 bytes directly or queue two halves for messages 03, 05 and 13.
.BANK 1 SLOT 0
.ORG $0BA0
.SECTION "UploadBackdropTiles" FORCE
UploadBackdropTiles:
    lda.w wBattleMessage
    cmp.b #$03
    beq UploadBackdropTilesAt2A
    cmp.b #$05
    beq UploadBackdropTilesAt2A
    cmp.b #$13
    beq UploadBackdropTilesAt2A
    rep #$20
    txa
    sta.l VMADDL
    ldx.w #$0000
UploadBackdropTilesLoop19:
    lda.w $8200,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$1000
    bne UploadBackdropTilesLoop19
    sep #$20
    rts
UploadBackdropTilesAt2A:
    stx.w wC1DmaVram
    ldx.w #$8200
    stx.w wC1DmaSource
    ldx.w #$0800
    stx.w wC1DmaBytes
    lda.b #$7E
    sta.w wC1DmaBank
    jsr.w TransferBattleFrame
    rep #$20
    lda.w wC1DmaVram
    clc
    adc.w #$0400
    sta.w wC1DmaVram
    lda.w #$8A00
    sta.w wC1DmaSource
    sep #$20
    jmp.w TransferBattleFrame
UploadBackdropTilesEnd:
.ENDS

; Set up E8 tilemaps for VRAM 2A00 and 3200.
.BANK 1 SLOT 0
.ORG $0BF8
.SECTION "LoadBackdropMaps" FORCE
LoadBackdropMaps:
    lda.w wC1EntryFlags
    bit.b #$08
    bne LoadBackdropMapsAt2E
    ldy.w #$2A00
    sty.w $0D64
    lda.w wC1BackdropId
    jsr.w DecodeBackdropMap
    ldx.w #$2A00
    ldy.w #$7800
    jsr.w UploadBackdropMap
    lda.w wC1SceneFlags
    bit.b #$20
    bne LoadBackdropMapsAt24
    rts
LoadBackdropMapsAt24:
    ldy.w #$3200
    sty.w $0D64
    lda.b #$11
    bra DecodeBackdropMap
LoadBackdropMapsAt2E:
    ldy.w #$2A00
    sty.w $0D64
    lda.w wC1BackdropId
    jsr.w DecodeBackdropMap
    ldy.w #$2A00
    jsr.w AdjustBackdropPalette
    ldx.w #$2A00
    ldy.w #$7000
    jsr.w UploadBackdropMap
    lda.w wC1BackdropId
    cmp.b #$33
    beq LoadBackdropMapsAt51
    rts
LoadBackdropMapsAt51:
    ldy.w #$3200
    sty.w $0D64
    lda.b #$34
    jsr.w DecodeBackdropMap
    ldy.w #$3200
    jsr.w AdjustBackdropPalette
    ldx.w #$3200
    ldy.w #$7400
    jmp.w UploadBackdropMap
LoadBackdropMapsEnd:
.ENDS

; Locate the map, then combine four independent streams.
.BANK 1 SLOT 0
.ORG $0C63
.SECTION "DecodeBackdropMap" FORCE
DecodeBackdropMap:
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $E80000,x
    tax
    sep #$20
    jsr.w DecodeBackdropFlips
    jsr.w DecodeBackdropColors
    jsr.w DecodeBackdropPage
    jmp.w ExpandBackdropDictionary
DecodeBackdropMapEnd:
.ENDS

; Top two bits give the flips for each run of map cells.
.BANK 1 SLOT 0
.ORG $0C7D
.SECTION "DecodeBackdropFlips" FORCE
DecodeBackdropFlips:
    ldy.w #$0400
    sty.w $0D66
    ldy.w $0D64
DecodeBackdropFlipsLoop09:
    lda.l $E80080,x
    pha
    and.b #$C0
    sta.w $0D68
    pla
    and.b #$3F
    sta.w $0D69
DecodeBackdropFlipsLoop19:
    lda.w $0D68
    sta.w $0001,y
    iny
    iny
    rep #$20
    dec.w $0D66
    sep #$20
    dec.w $0D69
    bne DecodeBackdropFlipsLoop19
    inx
    lda.w $0D66
    ora.w $0D67
    bne DecodeBackdropFlipsLoop09
    rts
DecodeBackdropFlipsEnd:
.ENDS

; Fold the palette bits into each existing high byte.
.BANK 1 SLOT 0
.ORG $0CB4
.SECTION "DecodeBackdropColors" FORCE
DecodeBackdropColors:
    ldy.w #$0400
    sty.w $0D66
    ldy.w $0D64
DecodeBackdropColorsLoop09:
    lda.l $E80080,x
    pha
    and.b #$C0
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.b #$08
    sta.w $0D68
    pla
    and.b #$3F
    sta.w $0D69
DecodeBackdropColorsLoop20:
    lda.w $0D68
    ora.w $0001,y
    sta.w $0001,y
    iny
    iny
    rep #$20
    dec.w $0D66
    sep #$20
    dec.w $0D69
    bne DecodeBackdropColorsLoop20
    inx
    lda.w $0D66
    ora.w $0D67
    bne DecodeBackdropColorsLoop09
    rts
DecodeBackdropColorsEnd:
.ENDS

; Expand runs of the ninth tile index bit.
.BANK 1 SLOT 0
.ORG $0CF5
.SECTION "DecodeBackdropPage" FORCE
DecodeBackdropPage:
    ldy.w #$0400
    sty.w $0D66
    ldy.w $0D64
DecodeBackdropPageLoop09:
    lda.l $E80080,x
    pha
    rol a
    rol a
    and.b #$01
    sta.w $0D68
    pla
    and.b #$7F
    sta.w $0D69
DecodeBackdropPageLoop1B:
    lda.w $0D68
    ora.w $0001,y
    sta.w $0001,y
    iny
    iny
    rep #$20
    dec.w $0D66
    sep #$20
    dec.w $0D69
    bne DecodeBackdropPageLoop1B
    inx
    lda.w $0D66
    ora.w $0D67
    bne DecodeBackdropPageLoop09
    rts
DecodeBackdropPageEnd:
.ENDS

; Expand 256 block indices with four low tile bytes per dictionary entry.
.BANK 1 SLOT 0
.ORG $0D31
.SECTION "ExpandBackdropDictionary" FORCE
ExpandBackdropDictionary:
    rep #$20
    txa
    clc
    adc.w #$0100
    sta.w $0D6A
    lda.w #$0100
    sta.w $0D66
    sep #$20
    ldy.w $0D64
ExpandBackdropDictionaryLoop15:
    phx
    lda.l $E80080,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    clc
    adc.w $0D6A
    tax
    sep #$20
    lda.l $E80080,x
    sta.w $0000,y
    lda.l $E80081,x
    sta.w $0002,y
    lda.l $E80082,x
    sta.w $0004,y
    lda.l $E80083,x
    sta.w $0006,y
    plx
    inx
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    rep #$20
    dec.w $0D66
    sep #$20
    lda.w $0D66
    ora.w $0D67
    bne ExpandBackdropDictionaryLoop15
    rts
ExpandBackdropDictionaryEnd:
.ENDS

; Apply the special palette bias for message 1B.
.BANK 1 SLOT 0
.ORG $0D8F
.SECTION "AdjustBackdropPalette" FORCE
AdjustBackdropPalette:
    lda.w wBattleMessage
    cmp.b #$1B
    beq AdjustBackdropPaletteAt08
    rts
AdjustBackdropPaletteAt08:
    ldx.w #$0400
AdjustBackdropPaletteLoop0B:
    lda.w $0001,y
    clc
    adc.b #$0C
    sta.w $0001,y
    iny
    iny
    dex
    bne AdjustBackdropPaletteLoop0B
    rts
AdjustBackdropPaletteEnd:
.ENDS

; Choose immediate DMA or a queued 0800-byte tilemap.
.BANK 1 SLOT 0
.ORG $0DA9
.SECTION "UploadBackdropMap" FORCE
UploadBackdropMap:
    lda.w wBattleMessage
    cmp.b #$03
    beq UploadBackdropMapAt28
    cmp.b #$05
    beq UploadBackdropMapAt28
    cmp.b #$13
    beq UploadBackdropMapAt28
    rep #$20
    tya
    sta.l VMADDL
    ldy.w #$0400
UploadBackdropMapLoop19:
    lda.w $0000,x
    sta.l VMDATAL
    inx
    inx
    dey
    bne UploadBackdropMapLoop19
    sep #$20
    rts
UploadBackdropMapAt28:
    stx.w wC1DmaSource
    sty.w wC1DmaVram
    ldx.w #$0800
    stx.w wC1DmaBytes
    lda.b #$7E
    sta.w wC1DmaBank
    jmp.w TransferBattleFrame
UploadBackdropMapEnd:
.ENDS

; Copy 96 bytes from the E6:9800 pool to the palette buffers.
.BANK 1 SLOT 0
.ORG $0DE5
.SECTION "LoadBackdropColors" FORCE
LoadBackdropColors:
    lda.w wC1BackdropId
    sta.l WRMPYA
    lda.b #$60
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    tax
    sep #$20
    lda.w wBattleMessage
    cmp.b #$03
    beq LoadBackdropColorsAt3E
    cmp.b #$05
    beq LoadBackdropColorsAt3E
    cmp.b #$13
    beq LoadBackdropColorsAt3E
    cmp.b #$1B
    beq LoadBackdropColorsAt50
    ldy.w #$0000
LoadBackdropColorsLoop2F:
    lda.l $E69800,x
    sta.w $CA40,y
    inx
    iny
    cpy.w #$0060
    bne LoadBackdropColorsLoop2F
    rts
LoadBackdropColorsAt3E:
    ldy.w #$0000
LoadBackdropColorsLoop41:
    lda.l $E69800,x
    sta.w $0AA0,y
    inx
    iny
    cpy.w #$0060
    bne LoadBackdropColorsLoop41
    rts
LoadBackdropColorsAt50:
    ldy.w #$0000
LoadBackdropColorsLoop53:
    lda.l $E69800,x
    sta.w $CAA0,y
    inx
    iny
    cpy.w #$0060
    bne LoadBackdropColorsLoop53
    rts
LoadBackdropColorsEnd:
.ENDS

; Alternate mode uses the E6:AC00 pool.
.BANK 1 SLOT 0
.ORG $0E47
.SECTION "LoadAlternateBackdropColors" FORCE
LoadAlternateBackdropColors:
    lda.w wC1Backdrop
    and.b #$3F
    sta.l WRMPYA
    lda.b #$60
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    tax
    sep #$20
    ldy.w #$0000
LoadAlternateBackdropColorsLoop1E:
    lda.l $E6AC00,x
    sta.w $CA40,y
    inx
    iny
    cpy.w #$0060
    bne LoadAlternateBackdropColorsLoop1E
    rts
LoadAlternateBackdropColorsEnd:
.ENDS
