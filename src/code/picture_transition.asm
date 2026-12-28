; Load an image to 8200 through the standalone decoder. Selectors 9 and 10
; skip the prelude. Record byte 2 chooses one of five tile budgets.
.BANK 1 SLOT 0
.ORG $2125
.SECTION "PresentPictureTransition" FORCE
PresentPictureTransition:
    lda.w wC1PictureSelector
    cmp.b #$09
    beq PresentPictureTransitionAt1D
    cmp.b #$0A
    beq PresentPictureTransitionAt1D
    rep #$20
    lda.w #$0100
    sta.w $100E
    sep #$20
    lda.b #$FF
    sta.w $1010
    jsr.w WaitPresentationFrame
PresentPictureTransitionAt1D:
    lda.w wC1PictureSelector
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l PictureTransitions,x
    sta.w wC1PortraitId
    lda.w #$8200
    sta.w wC1PortraitDest
    sep #$20
    phx
    jsr.w DecodePreparedPicture
    plx
    lda.w wC1PictureSelector
    cmp.b #$09
    beq PresentPictureTransitionAt52
    cmp.b #$0A
    beq PresentPictureTransitionAt52
    jsr.w SweepPictureRegister
    lda.b #$08
    jsr.w WaitPictureFrames
    jsr.w SweepPictureRegister
PresentPictureTransitionAt52:
    lda.l PictureTransitions+$2,x
    cmp.b #$00
    beq DissolveFullPicture
    dec a
    beq DissolveSinglePalette
    dec a
    bne PresentPictureTransitionAt63
    jmp.w DissolveThreePalettes
PresentPictureTransitionAt63:
    dec a
    bne PresentPictureTransitionAt69
    jmp.w DissolveSmallPicture
PresentPictureTransitionAt69:
    dec a
    bne PresentPictureTransitionAt6F
    jmp.w DissolvePartialPicture
PresentPictureTransitionAt6F:
    rts
PresentPictureTransitionEnd:
.ENDS

; Blend 9*25+31 tiles per mask, then copy the finished image to VRAM 0400.
.BANK 1 SLOT 0
.ORG $2195
.SECTION "DissolveFullPicture" FORCE
DissolveFullPicture:
    lda.b #$E9
    jsr.w SendBattleCue18
    lda.b #$B0
    jsr.w SendBattleCue19
    lda.b #$7E
    sta.w wC1DmaBank
    ldx.w #$0000
DissolveFullPictureLoop12:
    ldy.w #$0000
    rep #$20
    lda.w #$3E00
    sta.w wC1DmaSource
    lda.w #$4400
    sta.w wC1DmaVram
    sep #$20
    lda.b #$19
    jsr.w BlendPictureBatch
    lda.b #$19
    jsr.w BlendPictureBatch
    lda.b #$19
    jsr.w BlendPictureBatch
    lda.b #$19
    jsr.w BlendPictureBatch
    lda.b #$19
    jsr.w BlendPictureBatch
    lda.b #$19
    jsr.w BlendPictureBatch
    lda.b #$19
    jsr.w BlendPictureBatch
    lda.b #$19
    jsr.w BlendPictureBatch
    lda.b #$19
    jsr.w BlendPictureBatch
    lda.b #$1F
    jsr.w BlendPictureBatch
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    cpx.w #$0080
    bne DissolveFullPictureLoop12
    jmp.w UploadFinishedPicture
DissolveFullPictureEnd:
.ENDS

; Blend 320 tiles with a common palette target reset twice per pass.
.BANK 1 SLOT 0
.ORG $21FC
.SECTION "DissolveSinglePalette" FORCE
DissolveSinglePalette:
    jsr.w PrimePictureColor
    lda.b #$E9
    jsr.w SendBattleCue18
    lda.b #$7E
    sta.w wC1DmaBank
    ldx.w #$0000
DissolveSinglePaletteLoop10:
    ldy.w #$0000
    rep #$20
    lda.w #$3E00
    sta.w wC1DmaSource
    lda.w #$4400
    sta.w wC1DmaVram
    sep #$20
    jsr.w BlendOnePictureColor
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    jsr.w BlendOnePictureColor
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    cpx.w #$0080
    bne DissolveSinglePaletteLoop10
    jsr.w FillPictureOverlay
    jsr.w RefreshBattleActors
    jmp.w UploadFinishedPicture
DissolveSinglePaletteEnd:
.ENDS

; Build the overlay map and update three separate targets per half pass.
.BANK 1 SLOT 0
.ORG $226D
.SECTION "DissolveThreePalettes" FORCE
DissolveThreePalettes:
    jsr.w PrimeThreePictureColors
    jsr.w BuildPictureOverlay
    jsr.w RefreshBattleActors
    lda.b #$E9
    jsr.w SendBattleCue18
    lda.b #$7E
    sta.w wC1DmaBank
    ldx.w #$0000
DissolveThreePalettesLoop16:
    ldy.w #$0000
    rep #$20
    lda.w #$3E00
    sta.w wC1DmaSource
    lda.w #$4400
    sta.w wC1DmaVram
    sep #$20
    jsr.w BlendThreePictureColors
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    jsr.w BlendThreePictureColors
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    cpx.w #$0080
    bne DissolveThreePalettesLoop16
    jmp.w UploadFinishedPicture
DissolveThreePalettesEnd:
.ENDS

; Blend two batches of 32 tiles per mask.
.BANK 1 SLOT 0
.ORG $22DE
.SECTION "DissolveSmallPicture" FORCE
DissolveSmallPicture:
    lda.b #$7E
    sta.w wC1DmaBank
    ldx.w #$0000
DissolveSmallPictureLoop08:
    ldy.w #$0000
    rep #$20
    lda.w #$3E00
    sta.w wC1DmaSource
    lda.w #$4400
    sta.w wC1DmaVram
    sep #$20
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    cpx.w #$0080
    bne DissolveSmallPictureLoop08
    jmp.w UploadFinishedPicture
DissolveSmallPictureEnd:
.ENDS

; Blend 240 tiles and leave overlay mode on completion.
.BANK 1 SLOT 0
.ORG $2313
.SECTION "DissolvePartialPicture" FORCE
DissolvePartialPicture:
    jsr.w PrimePictureColor
    lda.b #$E9
    jsr.w SendBattleCue18
    lda.b #$7E
    sta.w wC1DmaBank
    ldx.w #$0000
DissolvePartialPictureLoop10:
    ldy.w #$0000
    rep #$20
    lda.w #$3E00
    sta.w wC1DmaSource
    lda.w #$4400
    sta.w wC1DmaVram
    sep #$20
    jsr.w BlendOnePictureColor
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    jsr.w BlendOnePictureColor
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$20
    jsr.w BlendPictureBatch
    lda.b #$10
    jsr.w BlendPictureBatch
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    cpx.w #$0080
    bne DissolvePartialPictureLoop10
    jsr.w FillPictureOverlay
    jsr.w RefreshBattleActors
    jmp.w UploadFinishedPicture
DissolvePartialPictureEnd:
.ENDS

; Set up individual source palettes for slots 0D..0F.
.BANK 1 SLOT 0
.ORG $237A
.SECTION "BlendThreePictureColors" FORCE
BlendThreePictureColors:
    phx
    phy
    ldx.w #$0000
    jsr.w CopyPictureBlendTarget
    lda.b #$0D
    jsr.w ApproachPalette
    ldx.w #$0020
    jsr.w CopyPictureBlendTarget
    lda.b #$0E
    jsr.w ApproachPalette
    ldx.w #$0040
    jsr.w CopyPictureBlendTarget
    lda.b #$0F
    jsr.w ApproachPalette
    ply
    plx
    rts
BlendThreePictureColorsEnd:
.ENDS

; Reuse one source palette for all three slots.
.BANK 1 SLOT 0
.ORG $23A0
.SECTION "BlendOnePictureColor" FORCE
BlendOnePictureColor:
    phx
    phy
    ldx.w #$0000
    jsr.w CopyPictureBlendTarget
    lda.b #$0D
    jsr.w ApproachPalette
    lda.b #$0E
    jsr.w ApproachPalette
    lda.b #$0F
    jsr.w ApproachPalette
    ply
    plx
    rts
BlendOnePictureColorEnd:
.ENDS

; Copy 32 bytes from the decoded picture to 0A40.
.BANK 1 SLOT 0
.ORG $23BA
.SECTION "CopyPictureBlendTarget" FORCE
CopyPictureBlendTarget:
    ldy.w #$0000
CopyPictureBlendTargetLoop03:
    lda.w $8216,x
    sta.w wC1BlendTarget,y
    inx
    iny
    cpy.w #$0020
    bne CopyPictureBlendTargetLoop03
    rts
CopyPictureBlendTargetEnd:
.ENDS

; Duplicate the first base palette and load 96 working color bytes.
.BANK 1 SLOT 0
.ORG $23CB
.SECTION "PrimeThreePictureColors" FORCE
PrimeThreePictureColors:
    ldx.w #$0000
PrimeThreePictureColorsLoop03:
    lda.w $CBA0,x
    sta.w $CBC0,x
    sta.w $CBE0,x
    inx
    cpx.w #$0020
    bne PrimeThreePictureColorsLoop03
    ldx.w #$0000
PrimeThreePictureColorsLoop15:
    lda.w $8216,x
    sta.w $CAA0,x
    inx
    cpx.w #$0060
    bne PrimeThreePictureColorsLoop15
    rts
PrimeThreePictureColorsEnd:
.ENDS

; Load the first 32 working color bytes.
.BANK 1 SLOT 0
.ORG $23ED
.SECTION "PrimePictureColor" FORCE
PrimePictureColor:
    ldx.w #$0000
PrimePictureColorLoop03:
    lda.w $8216,x
    sta.w $CAA0,x
    inx
    cpx.w #$0020
    bne PrimePictureColorLoop03
    rts
PrimePictureColorEnd:
.ENDS

; Expand twenty packed selectors into four OBJ tile words each.
.BANK 1 SLOT 0
.ORG $23FD
.SECTION "BuildPictureOverlay" FORCE
BuildPictureOverlay:
    lda.b #$40
    sta.w wC1EnemyLayout
    rep #$20
    stz.w $0D64
    ldx.w #$0000
    ldy.w #$0000
BuildPictureOverlayLoop10:
    lda.w $0D64
    asl a
    asl a
    pha
    asl a
    asl a
    and.w #$01C0
    sta.w $0D66
    pla
    and.w #$000C
    ora.w $0D66
    clc
    adc.w #$0A40
    sta.w $0D66
    inc.w $0D64
    lda.w $8201,x
    pha
    and.w #$FF00
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    and.w #$0600
    clc
    adc.w $0D66
    sta.w wC1EnemyOverlay,y
    pla
    inc.w $0D66
    inc.w $0D66
    pha
    and.w #$FF00
    lsr a
    lsr a
    lsr a
    and.w #$0600
    clc
    adc.w $0D66
    sta.w $7602,y
    lda.w $0D66
    clc
    adc.w #$001E
    sta.w $0D66
    pla
    pha
    and.w #$FF00
    lsr a
    and.w #$0600
    clc
    adc.w $0D66
    sta.w $7604,y
    pla
    inc.w $0D66
    inc.w $0D66
    and.w #$FF00
    asl a
    and.w #$0600
    clc
    adc.w $0D66
    sta.w $7606,y
    inx
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    cpy.w #$00A0
    beq BuildPictureOverlayAt9D
    jmp.w BuildPictureOverlayLoop10
BuildPictureOverlayAt9D:
    sep #$20
    rts
BuildPictureOverlayEnd:
.ENDS

; Disable overlay mode and fill the 160-byte map with A.
.BANK 1 SLOT 0
.ORG $249D
.SECTION "FillPictureOverlay" FORCE
FillPictureOverlay:
    stz.w wC1EnemyLayout
    ldx.w #$0000
FillPictureOverlayLoop06:
    sta.w wC1EnemyOverlay,x
    inx
    cpx.w #$00A0
    bne FillPictureOverlayLoop06
    rts
FillPictureOverlayEnd:
.ENDS

; Decrement the shadow byte at 1010 once per wait for 31 iterations.
.BANK 1 SLOT 0
.ORG $24AD
.SECTION "SweepPictureRegister" FORCE
SweepPictureRegister:
    phx
    lda.b #$D5
    jsr.w SendBattleCue18
    lda.b #$FF
    sta.w $1010
    lda.b #$1F
SweepPictureRegisterLoop0D:
    pha
    dec.w $1010
    jsr.w WaitPresentationFrame
    pla
    dec a
    bne SweepPictureRegisterLoop0D
    plx
    rts
SweepPictureRegisterEnd:
.ENDS

; Preserve X while waiting A frames.
.BANK 1 SLOT 0
.ORG $24C7
.SECTION "WaitPictureFrames" FORCE
WaitPictureFrames:
    phx
WaitPictureFramesLoop01:
    pha
    jsr.w WaitPresentationFrame
    pla
    dec a
    bne WaitPictureFramesLoop01
    plx
    rts
WaitPictureFramesEnd:
.ENDS

; Split the staging buffer into three transfers starting at VRAM 0400.
.BANK 1 SLOT 0
.ORG $24D2
.SECTION "UploadFinishedPicture" FORCE
UploadFinishedPicture:
    phx
    lda.b #$7E
    sta.w wC1DmaBank
    ldx.w #$0E00
    stx.w wC1DmaBytes
    ldx.w #$3E00
    stx.w wC1DmaSource
    ldx.w #$0400
    stx.w wC1DmaVram
    jsr.w TransferBattleFrame
    ldx.w #$4C00
    stx.w wC1DmaSource
    ldx.w #$0B00
    stx.w wC1DmaVram
    jsr.w TransferBattleFrame
    ldx.w #$0C00
    stx.w wC1DmaBytes
    ldx.w #$5A00
    stx.w wC1DmaSource
    ldx.w #$1200
    stx.w wC1DmaVram
    jsr.w TransferBattleFrame
    plx
    rts
UploadFinishedPictureEnd:
.ENDS

; A counts tiles, X selects an eight-row bit mask, Y advances over both images.
; Replace masked pixels in all four planes before each transfer. Advance VRAM in words.
.BANK 1 SLOT 0
.ORG $2513
.SECTION "BlendPictureBatch" FORCE
BlendPictureBatch:
    pha
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w wC1DmaBytes
    sep #$20
    pla
BlendPictureBatchLoop11:
    pha
    phx
    lda.b #$08
BlendPictureBatchLoop15:
    pha
    lda.l DissolveMasks,x
    sta.w $0D6A
    sta.w $0D6B
    eor.b #$FF
    sta.w $0D68
    sta.w $0D69
    rep #$20
    lda.w $0D6A
    and.w $8276,y
    sta.w $0D64
    lda.w $0D6A
    and.w $8286,y
    sta.w $0D66
    lda.w wC1EnemyTiles,y
    and.w $0D68
    ora.w $0D64
    sta.w wC1EnemyTiles,y
    lda.w $3E10,y
    and.w $0D68
    ora.w $0D66
    sta.w $3E10,y
    sep #$20
    inx
    iny
    iny
    pla
    dec a
    bne BlendPictureBatchLoop15
    rep #$20
    tya
    clc
    adc.w #$0010
    tay
    sep #$20
    plx
    pla
    dec a
    bne BlendPictureBatchLoop11
    phx
    phy
    jsr.w TransferBattleFrame
    ply
    plx
    rep #$20
    lda.w wC1DmaBytes
    clc
    adc.w wC1DmaSource
    sta.w wC1DmaSource
    lda.w wC1DmaBytes
    lsr a
    clc
    adc.w wC1DmaVram
    sta.w wC1DmaVram
    sep #$20
    rts
BlendPictureBatchEnd:
.ENDS
