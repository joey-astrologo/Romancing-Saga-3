; After installing the NMI handler, load the scenario
; and initialize the secondary actor set. Use record +2
; as the primary animation program and clear bits 3..6.
.BANK 3 SLOT 0
.ORG $FC14
.SECTION "PlayEndingCaption" FORCE
PlayEndingCaption:
    stz.b armyState
    jsr.w InitializeArmyScreen
    lda.b #$62
    sta.l OBSEL
    lda.b #$09
    sta.l BGMODE
    sta.w $0003
    lda.b #$66
    sta.l BG12NBA
    lda.b #$07
    sta.l BG34NBA
    jsr.w LoadCaptionScene
    lda.b #$00
    jsr.w PlaySecondaryCaption
    lda.b #$00
    sta.l TM
    sta.w $0022
    jsr.w EnableStrategyDisplay
    lda.b #$01
    trb.b armyMessageMode
    lda.b #$00
    xba
    lda.b captionIndex
    asl a
    asl a
    asl a
    tax
    lda.l $FAB281,x
    jsr.w PlayPrimaryCaption
    lda.b #$78
    trb.w $0042
    rts
PlayEndingCaptionEnd:
.ENDS

; Load three shared graphic sets. Index the eight-byte
; record by A6. +0 and +1 select EF resources, +4 and +5
; are scaled by eight. +3 selects a FA pointer. Process
; palette indices 20..7F before enabling display.
.BANK 3 SLOT 0
.ORG $FCBF
.SECTION "LoadCaptionScene" FORCE
LoadCaptionScene:
    ldx.w #$FEC0
    stx.b captionSource
    ldx.w #$4000
    stx.b armyTemp
    lda.b #$FA
    sta.b captionSourceBank
    ldx.w #$9959
    jsr.w LoadArmyFourPlanes
    ldx.w #$FD80
    stx.b captionSource
    ldx.w #$7000
    stx.b armyTemp
    lda.b #$FA
    sta.b captionSourceBank
    ldx.w #$9959
    jsr.w LoadArmyTwoPlanes
    ldx.w #$F900
    stx.b captionSource
    ldx.w #$6000
    stx.b armyTemp
    lda.b #$EF
    sta.b captionSourceBank
    ldx.w #$9959
    jsr.w LoadArmyFourPlanes
    lda.b #$00
    xba
    lda.b captionIndex
    asl a
    asl a
    asl a
    tax
    lda.l $FAB280,x
    pha
    lda.l $FAB27F,x
    rep #$20
    asl a
    pha
    tax
    lda.l $EFE000,x
    clc
    adc.w #$E010
    sta.b captionSource
    sep #$20
    lda.b #$EF
    sta.b captionSourceBank
    ldx.w #$9959
    jsr.w DecodeArmyFourPlanes
    rep #$20
    pla
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b armyCounter
    sep #$20
    lda.b #$10
    sta.b armyTemp
    sta.b armyParam
    jsl.l ConvertOverlayTiles
    jsl.l UploadOverlayTiles
    lda.b #$00
    xba
    pla
    jsl.l SetOverlayColors
    lda.b #$00
    xba
    lda.b captionIndex
    asl a
    asl a
    asl a
    tax
    lda.b #$00
    xba
    lda.l $FAB283,x
    rep #$20
    asl a
    asl a
    asl a
    jsr.w WrapCaptionScrollX
    sep #$20
    lda.b #$00
    xba
    lda.l $FAB284,x
    rep #$20
    asl a
    asl a
    asl a
    jsr.w WrapCaptionScrollY
    sep #$20
    lda.b #$00
    xba
    lda.l $FAB282,x
    asl a
    tax
    rep #$20
    lda.l $FAB9F0,x
    clc
    adc.w #$BC00
    sta.b captionSource
    sep #$20
    lda.b #$FA
    sta.b captionSourceBank
    ldx.w #$9959
    jsl.l ExpandOverlayMap
    ldx.w #$0000
    stx.b $96
    ldx.w #$0001
    stx.b $98
    jsl.l SetOverlayModes
    jsr.w BuildArmyLineMatrices
    jsl.l PlaceOverlaySprites
    lda.b #$20
    sta.b captionPaletteFirst
    lda.b #$00
    sta.b captionPaletteHigh
NextCaptionPalette:
    jsr.w SetArmyObjectBits
    inc.b captionPaletteFirst
    lda.b captionPaletteFirst
    cmp.b #$80
    bcc NextCaptionPalette
    jsr.w SaveCaptionColors
    jsr.w SnapshotArmyScreen
    rts
LoadCaptionSceneEnd:
.ENDS

; Compute a nonzero offset from the quotient and set
; two window positions symmetrically around 70.
.BANK 3 SLOT 0
.ORG $FDC8
.SECTION "PositionCaption" FORCE
PositionCaption:
    rep #$20
    lda.b $98
    sec
    sbc.w #$0001
    sta.b $72
    sep #$20
    lda.b #$14
    sta.b $78
    jsr.w MultiplyArmyWordByte
    lda.b #$28
    sec
    sbc.b $75
    sta.b armyTemp
    bne SetCaptionOffset
    inc.b armyTemp
SetCaptionOffset:
    lda.b armyTemp
    sta.w $12A2
    sta.w $14B7
    lda.b #$70
    sec
    sbc.b armyTemp
    sta.w $12A5
    sta.w $14BA
    ldx.b $75
    stx.w $0012
    stx.w $0014
    jsl.l ScrollOverlaySprites
    jsr.w PrepareCaptionMap
    rts
PositionCaptionEnd:
.ENDS

; Prepare three strides from a quarter-size distance
; and tail-call the tilemap writer.
.BANK 3 SLOT 0
.ORG $FE09
.SECTION "PrepareCaptionMap" FORCE
PrepareCaptionMap:
    lda.b #$0E
    sta.b armyTemp
    stz.b armyParam
    lda.b #$00
    xba
    lda.b #$29
    sec
    sbc.w $12A2
    lsr a
    lsr a
    rep #$20
    sta.b armyCounter
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $30
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $32
    ldx.w #$0184
    jmp.w $DB28
PrepareCaptionMapEnd:
.ENDS
