; D=0, DBR=7E. Clear transient actor and event state. Save six
; bytes from F313, index the F8 word directory with twice the
; map number and initialize the first layer destination.
.BANK 0 SLOT 0
.ORG $3C3D
.SECTION "LoadFieldMap" FORCE
LoadFieldMap:
    lda.b #$FF
    sta.w wEventActor
    stz.b $7D
    stz.w wSpecialActorPose
    stz.w wObjectLock
    stz.w $D09F
    stz.w $D8D8
    lda.b #$01
    sta.w wAnimationPhase
    rep #$20
    stz.w wAnimationCursor
    lda.w $F313
    sta.w wMapSavedPosition
    lda.w $F315
    sta.w wMapSavedNumber
    lda.w $F317
    sta.w wMapSavedSprite
    lda.w wFieldMap
    asl a
    tax
    lda.l MapDirectory,x
    sta.b dpMapSource
    lda.l MapDirectory+2,x
    sta.b dpMapNext
    lda.w #$0000
    sta.b dpMapDestination
    sta.w wMapLayerOne
    stz.w wMapBytes
LoadFieldMapEnd:
.ENDS

; Y is the descriptor offset. Read the layout byte and three-byte
; first layer pointer. Bits 6 and 5 add two optional long pointers.
.BANK 0 SLOT 0
.ORG $3C88
.SECTION "ReadMapSources" FORCE
ReadMapSources:
    sep #$20
    lda.b #$F8
    sta.b $B9
    lda.b #$7F
    sta.b $98
    ldy.w #$0000
    lda [dpMapSource],y
    iny
    sta.w wMapLayout
    rep #$20
    lda [dpMapSource],y
    sta.w wMapSourceOne
    sep #$20
    iny
    iny
    lda [dpMapSource],y
    sta.w wMapSourceOne+2
    iny
    jsr.w ClearVram5800
    lda.w wMapLayout
    bit.b #$40
    beq TestThirdMapPointer
    rep #$20
    lda [dpMapSource],y
    sta.w wMapSourceTwo
    sep #$20
    iny
    iny
    lda [dpMapSource],y
    sta.w wMapSourceTwo+2
    iny
TestThirdMapPointer:
    lda.w wMapLayout
    bit.b #$20
    beq ReadMapGraphics
    rep #$20
    lda [dpMapSource],y
    sta.w wMapSourceThree
    sep #$20
    iny
    iny
    lda [dpMapSource],y
    sta.w wMapSourceThree+2
    iny
ReadMapSourcesEnd:
.ENDS

; Read the common cell pointer, two resource selectors, the optional
; BG3 pair and one trailing selector. Disable BG3 when absent.
.BANK 0 SLOT 0
.ORG $3CDF
.SECTION "ReadMapGraphics" FORCE
ReadMapGraphics:
    rep #$20
    lda [dpMapSource],y
    sta.w wMapSourceCells
    sep #$20
    iny
    iny
    lda [dpMapSource],y
    sta.w wMapSourceCells+2
    iny
    lda [dpMapSource],y
    sta.w $D2DF
    phy
    jsl.l LoadFieldGraphicsLong
    ply
    iny
    lda [dpMapSource],y
    sta.w $D2E0
    phy
    jsl.l LoadFieldColorsLong
    ply
    iny
    lda.w wMapLayout
    and.b #$20
    sta.w wBg3ScrollPending
    beq DisableMapBG3
    lda [dpMapSource],y
    sta.w $D2E1
    jsl.l LoadThirdGraphicsLong
    iny
    lda [dpMapSource],y
    sta.w $D2E2
    jsl.l LoadThirdColorsLong
    iny
    bra LastMapResource
DisableMapBG3:
    phy
    jsr.w ClearBg3Vram
    jsr.w LoadFieldTextTiles
    ply
LastMapResource:
    lda [dpMapSource],y
    sta.w $D2E3
    phy
    jsl.l LoadBlockSetLong
    ply
    iny
ReadMapGraphicsEnd:
.ENDS

; Parse four bounds, place and option byte. Option 10 expands the
; horizontal walk interval. Feature bit zero adds the mode word.
.BANK 0 SLOT 0
.ORG $3D3C
.SECTION "ReadMapOptions" FORCE
ReadMapOptions:
    jsr.w ReadMapBounds
    lda [dpMapSource],y
    sta.w wCurrentPlace
    sta.w $F30E
    iny
    lda [dpMapSource],y
    sta.w wMapOptions
    and.b #$80
    sta.w wWrapEdges
    lda.w wMapOptions
    bit.b #$10
    beq ReadMapFeatures
    inc.w wEastBound
    inc.w wEastBound
    dec.w wWestBound
    dec.w wWestBound
ReadMapFeatures:
    iny
    lda.w wMapOptions
    and.b #$08
    lsr a
    lsr a
    lsr a
    sta.w $D8D9
    stz.w $D8DA
    rep #$20
    lda [dpMapSource],y
    sta.w wMapFeatures
    iny
    iny
    sep #$20
    stz.w wMapExtra
    stz.w wMapExtraHigh
    stz.w wMapMode
    lda.w wMapFeatures
    bit.b #$01
    beq ReadMapRanges
    rep #$20
    lda [dpMapSource],y
    sta.w wMapExtra
    iny
    iny
    sep #$20
    lda.w wMapExtra
    lsr a
    and.b #$0F
    sta.w wMapMode
ReadMapOptionsEnd:
.ENDS

; A conditional byte count precedes four-byte records. Reverse the
; last two bytes of each as it is copied into working RAM.
.BANK 0 SLOT 0
.ORG $3DA3
.SECTION "ReadMapRanges" FORCE
ReadMapRanges:
    stz.w wMapRanges
    jsl.l ResetSmallSlotsLong
    lda.w wMapFeatures
    bit.b #$02
    beq PrepareMapObjects
    lda [dpMapSource],y
    sta.w wMapRanges
    sta.b dpEventArgument
    iny
    ldx.w #$0000
NextMapRange:
    lda [dpMapSource],y
    sta.w wMapRanges+1,x
    iny
    lda [dpMapSource],y
    sta.w wMapRanges+2,x
    iny
    lda [dpMapSource],y
    sta.w wMapRanges+4,x
    iny
    lda [dpMapSource],y
    sta.w wMapRanges+3,x
    iny
    inx
    inx
    inx
    inx
    dec.b dpEventArgument
    bne NextMapRange
ReadMapRangesEnd:
.ENDS

; Load layer data while preserving the descriptor cursor. Clear
; actor storage and initialize the eight entry bytes to FF.
.BANK 0 SLOT 0
.ORG $3DDC
.SECTION "PrepareMapObjects" FORCE
PrepareMapObjects:
    phy
    phx
    jsr.w LoadMapPlanes
    jsl.l ApplyMapPriorityLong
    plx
    ply
    phy
    jsr.w InitializeFieldObjects
    stz.w $D6E1
    ldy.w #$0000
    lda.b #$FF
ClearMapEntries:
    sta.w $D6E2,y
    iny
    cpy.w #$0008
    bne ClearMapEntries
    ply
    lda.w wMapSections
    bit.b #$80
    bne ReadMapActorList
    jmp.w ReadMapChestList
PrepareMapObjectsEnd:
.ENDS

; Begin at slot 1. Each record starts with a change mask. Bit 7
; ends the list, bit 6 adds the flag test. Restore defaults
; before each record, then apply only the present fields.
.BANK 0 SLOT 0
.ORG $3E07
.SECTION "ReadMapActorList" FORCE
ReadMapActorList:
    ldx.w #$0040
    stz.b dpLoopIndex
    stz.b $D9
NextMapActor:
    jsr.w RestoreActorTemplate
    lda [dpMapSource],y
    iny
    bit.b #$80
    beq ReadActorChanges
    jmp.w ReadMapChestList
ReadActorChanges:
    sta.b dpEventArgument
    stz.b $8E
    asl.b dpEventArgument
    asl.b dpEventArgument
    bcs TestActorGate
    inc.b $8E
TestActorGate:
    asl.b dpEventArgument
    bcc TestActorPosition
    lda [dpMapSource],y
    sta.w wMapActorData
    iny
    lda [dpMapSource],y
    sta.w wMapActorData+1
    iny
TestActorPosition:
    asl.b dpEventArgument
    bcc TestActorKind
    lda [dpMapSource],y
    sta.w wMapActorData+2
    iny
    lda [dpMapSource],y
    sta.w wMapActorData+3
    iny
    lda [dpMapSource],y
    sta.w wMapActorData+4
    iny
TestActorKind:
    asl.b dpEventArgument
    bcc TestActorAction
    lda [dpMapSource],y
    sta.w wMapActorData+5
    iny
TestActorAction:
    asl.b dpEventArgument
    bcc TestActorFlags
    rep #$20
    lda [dpMapSource],y
    sta.w wMapActorData+6
    sep #$20
    iny
    iny
TestActorFlags:
    asl.b dpEventArgument
    bcc TestActorDefaults
    lda [dpMapSource],y
    sta.w wMapActorData+8
    iny
    lda [dpMapSource],y
    sta.w wMapActorData+9
    iny
TestActorDefaults:
    asl.b dpEventArgument
    bcc InstallMapActor
    jsr.w SaveActorTemplate
InstallMapActor:
    jsr.w CheckMapActor
    inc.b $D9
    jmp.w NextMapActor
ReadMapActorListEnd:
.ENDS

; Eight-byte WRAM records terminated by a zero flag byte. Tag 08
; omits the normal content byte and appends a big-endian action.
.BANK 0 SLOT 0
.ORG $3E85
.SECTION "ReadMapChestList" FORCE
ReadMapChestList:
    stz.w wChests
    lda.w wMapSections
    bit.b #$40
    beq ReadMapLayerGate
    lda [dpMapSource],y
    sta.b dpEventArgument
    iny
    lda [dpMapSource],y
    sta.w wChestStage
    iny
    lda [dpMapSource],y
    sta.w wChestSound
    iny
    ldx.w #$0000
NextMapChest:
    lda [dpMapSource],y
    sta.w wChests,x
    iny
    lda.w wChests,x
    and.b #$0C
    cmp.b #$08
    beq ReadChestLocation
    lda [dpMapSource],y
    sta.w wChests+1,x
    iny
ReadChestLocation:
    lda [dpMapSource],y
    sta.w wChests+2,x
    iny
    lda [dpMapSource],y
    dec a
    sta.w wChests+3,x
    iny
    lda [dpMapSource],y
    dec a
    dec a
    sta.w wChests+4,x
    iny
    lda.w wChests,x
    and.b #$0C
    cmp.b #$08
    bne AdvanceChestTarget
    rep #$20
    lda [dpMapSource],y
    xba
    sta.w wChests+5,x
    iny
    iny
    sep #$20
AdvanceChestTarget:
    rep #$20
    txa
    clc
    adc.w #$0008
    tax
    sep #$20
    dec.b dpEventArgument
    bne NextMapChest
    stz.w wChests,x
    phy
    jsl.l DrawChestsLong
    ply
ReadMapChestListEnd:
.ENDS

; Split the size byte into nibbles. Four trailing bytes feed the
; layer service, including a lookup index at D996.
.BANK 0 SLOT 0
.ORG $3EF9
.SECTION "ReadMapLayerGate" FORCE
ReadMapLayerGate:
    stz.w wMapLayerGate
    lda.w wMapSections
    bit.b #$20
    beq ChooseMapLayers
    inc.w wMapLayerGate
    lda [dpMapSource],y
    sta.w wMapLayerGate+1
    iny
    and.b #$0F
    dec a
    sta.w wMapLayerGate+4
    lda.w wMapLayerGate+1
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w wMapLayerGate+1
    dec a
    sta.w wMapLayerGate+3
    lda [dpMapSource],y
    sta.w wMapLayerGate+5
    iny
    lda [dpMapSource],y
    sta.w wMapLayerGate+6
    iny
    lda [dpMapSource],y
    sta.w wMapLayerGate+7
    iny
    lda [dpMapSource],y
    sta.w wMapLayerGate+8
    iny
    jsr.w BuildScenePatterns
ReadMapLayerGateEnd:
.ENDS

; Default to 17 on both screens. Section bit 4 overrides layers
; and color math. Bit 5 of the main mask adds a flag interval.
.BANK 0 SLOT 0
.ORG $3F3B
.SECTION "ChooseMapLayers" FORCE
ChooseMapLayers:
    lda.b #$17
    sta.w wMainLayers
    sta.w wSubLayers
    lda.b #$00
    sta.w wColorWindow
    sta.w wColorMath
    sta.w wFixedColor
    lda.w wMapSections
    bit.b #$10
    beq ApplyMapColorMath
    lda [dpMapSource],y
    iny
    sta.w wMainLayers
    bit.b #$20
    beq ReadColorSettings
    lda [dpMapSource],y
    iny
    sta.b dpEventArgument
    lda [dpMapSource],y
    iny
    sta.b $8E
ReadColorSettings:
    lda [dpMapSource],y
    iny
    sta.w wSubLayers
    lda [dpMapSource],y
    iny
    sta.w wColorWindow
    lda [dpMapSource],y
    iny
    sta.w wColorMath
    lda [dpMapSource],y
    iny
    sta.w wFixedColor
    lda.w wMainLayers
    bit.b #$20
    beq ApplyMapColorMath
    and.b #$1F
    sta.w wMainLayers
    lda.b $8E
    and.b #$0F
    inc a
    sta.b $8F
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lda.b dpEventArgument
    jsr.w ReadEventFlag
    cmp.b $8E
    bcc RestoreMapLayerDefaults
    cmp.b $8F
    bcc ApplyMapColorMath
RestoreMapLayerDefaults:
    lda.b #$17
    sta.w wMainLayers
    sta.w wSubLayers
    lda.b #$00
    sta.w wColorWindow
    sta.w wColorMath
    sta.w wFixedColor
    stz.w wBg3ScrollPending
    phy
    jsr.w ClearBg3Vram
    jsr.w LoadFieldTextTiles
    ply
ChooseMapLayersEnd:
.ENDS

; When permitted, copy the layer and color shadows to the PPU and
; clear all three window selection registers.
.BANK 0 SLOT 0
.ORG $3FC7
.SECTION "ApplyMapColorMath" FORCE
ApplyMapColorMath:
    lda.b $82
    bne ReadAlternateBounds
    lda.w wMainLayers
    sta.l TM
    lda.w wSubLayers
    sta.l TS
    lda.w wColorWindow
    sta.l CGWSEL
    lda.w wColorMath
    sta.l CGADSUB
    lda.w wFixedColor
    sta.l COLDATA
    lda.b #$00
    sta.l W12SEL
    sta.l W34SEL
    sta.l WOBJSEL
ApplyMapColorMathEnd:
.ENDS

; Four replacement bounds follow each flag and inclusive nibble
; range. Consume all records, applying only matching intervals.
.BANK 0 SLOT 0
.ORG $3FFC
.SECTION "ReadAlternateBounds" FORCE
ReadAlternateBounds:
    lda.w wMapSections
    bit.b #$08
    beq LoadTimedMapJobs
    lda [dpMapSource],y
    iny
NextAlternateBound:
    pha
    lda [dpMapSource],y
    iny
    sta.b dpEventArgument
    lda [dpMapSource],y
    iny
    sta.b $8E
    and.b #$0F
    inc a
    sta.b $8F
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lda.b dpEventArgument
    jsr.w ReadEventFlag
    cmp.b $8E
    bcc SkipBoundOverride
    cmp.b $8F
    bcs SkipBoundOverride
    jsr.w ReadMapBounds
    lda.w wMapOptions
    bit.b #$10
    beq FinishBoundOverride
    inc.w wEastBound
    inc.w wEastBound
    dec.w wWestBound
    dec.w wWestBound
FinishBoundOverride:
    bra TestMoreBounds
SkipBoundOverride:
    iny
    iny
    iny
    iny
TestMoreBounds:
    pla
    dec a
    bne NextAlternateBound
ReadAlternateBoundsEnd:
.ENDS

; Save the source pointer before consuming the job count. A high
; bit clears the live count after the FF reader returns.
.BANK 0 SLOT 0
.ORG $404B
.SECTION "LoadTimedMapJobs" FORCE
LoadTimedMapJobs:
    stz.w wTimedSlotCount
    stz.w wTimedSlotCount+1
    jsr.w InitializeLineTables
    lda.w wMapSections
    bit.b #$04
    beq ReadFieldCancelAction
    rep #$20
    tya
    clc
    adc.b dpMapSource
    sta.w wTimedSlotCount+2
    sep #$20
    lda.b $B9
    sta.w wTimedSlotCount+4
    lda [dpMapSource],y
    iny
    sta.w wTimedSlotCount+1
    and.b #$7F
    sta.w wTimedSlotCount
    jsl.l LoadTimedJobs
    lda.w wTimedSlotCount+1
    bit.b #$80
    beq ReadFieldCancelAction
    stz.w wTimedSlotCount
LoadTimedMapJobsEnd:
.ENDS

; Default to FFFF. Section bit one supplies the queue word used by X.
.BANK 0 SLOT 0
.ORG $4084
.SECTION "ReadFieldCancelAction" FORCE
ReadFieldCancelAction:
    rep #$20
    lda.w #$FFFF
    sta.w wFieldCancelAction
    sep #$20
    lda.w wMapSections
    bit.b #$02
    beq ResetMapScrolling
    rep #$20
    lda [dpMapSource],y
    iny
    iny
    sta.w wFieldCancelAction
    sep #$20
ReadFieldCancelActionEnd:
.ENDS

; Clear the periodic masks, split settings and style. No custom
; style skips the parameter block entirely.
.BANK 0 SLOT 0
.ORG $40A0
.SECTION "ResetMapScrolling" FORCE
ResetMapScrolling:
    stz.w $D008
    stz.w wScrollCycle
    stz.b dpScrollSplitRow
    stz.b $36
    stz.w $D8DD
    stz.w wReservedSpriteMode
    rep #$20
    stz.w wScrollPatternX
    stz.w wScrollPatternX+2
    stz.w wScrollPatternY
    stz.w wScrollPatternY+2
    stz.w wScrollSecondaryX
    stz.w wScrollSecondaryX+2
    stz.w wScrollSecondaryY
    stz.w wScrollSecondaryY+2
    stz.w wScrollFinalX
    stz.w wScrollFinalX+2
    stz.w wScrollFinalY
    stz.w wScrollFinalY+2
    stz.w wCameraStyle
    sep #$20
    lda.w wMapFeatures
    bit.b #$80
    beq SkipScrollStyle
ResetMapScrollingEnd:
.ENDS

; Two style bytes select periodic motion and optional splits.
; Variant two enables the reserved sprite region and disables BG3.
.BANK 0 SLOT 0
.ORG $40E2
.SECTION "ReadScrollStyle" FORCE
ReadScrollStyle:
    rep #$20
    lda [dpMapSource],y
    sta.w wCameraStyle
    iny
    iny
    sep #$20
    lda.w wCameraStyle+1
    and.b #$03
    beq ConfigureSecondaryMotion
    cmp.b #$02
    beq SplitStyleTwo
    cmp.b #$03
    beq SplitStyleThree
    lda.b #$1E
    sta.b dpScrollSplitRow
    bra SkipScrollStyle
SplitStyleThree:
    lda.b #$09
    sta.b dpScrollSplitRow
    inc.b $36
    bra SkipScrollStyle
SplitStyleTwo:
    lda.b #$01
    sta.w wReservedSpriteMode
    stz.w wScrollCycle
    stz.w wBg3ScrollPending
    phy
    jsr.w ClearBg3Vram
    jsr.w LoadFieldTextTiles
    ply
    lda.b #$26
    sta.b dpScrollSplitRow
    lda.w $D0A6
    ora.b #$08
    sta.w $D0A6
    jsr.w ResetSpriteSlots
    bra ConfigureSecondaryMotion
SkipScrollStyle:
    jmp.w ReadMapEdgeEvents
ReadScrollStyleEnd:
.ENDS

; Prepare layer two X and Y mask/delta pairs, including the sign
; bits. The low index pair for vertical motion comes from D976.
.BANK 0 SLOT 0
.ORG $4131
.SECTION "ConfigureSecondaryMotion" FORCE
ConfigureSecondaryMotion:
    inc.w wScrollCycle
    lda.w wCameraStyle+1
    bit.b #$40
    beq TestFinalMotion
    lda.w wCameraStyle
    and.b #$0C
    beq TestSecondaryY
    lda.w wCameraStyle+1
    and.b #$0C
    rep #$20
    and.w #$00FF
    tax
    lda.l LayerScrollPairs,x
    sta.w wScrollSecondaryX
    lda.w wCameraStyle
    bit.w #$0008
    bne NegateSecondaryX
    lda.l LayerScrollPairs+2,x
    sta.w wScrollSecondaryX+2
    bra TestSecondaryY
NegateSecondaryX:
    lda.l LayerScrollPairs+2,x
    eor.w #$FFFF
    inc a
    sta.w wScrollSecondaryX+2
TestSecondaryY:
    sep #$20
    lda.w wCameraStyle
    and.b #$30
    beq TestFinalMotion
    lda.w wCameraStyle
    and.b #$03
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l LayerScrollPairs,x
    sta.w wScrollSecondaryY
    lda.w wCameraStyle
    bit.w #$0020
    bne NegateSecondaryY
    lda.l LayerScrollPairs+2,x
    sta.w wScrollSecondaryY+2
    bra TestFinalMotion
NegateSecondaryY:
    lda.l LayerScrollPairs+2,x
    eor.w #$FFFF
    inc a
    sta.w wScrollSecondaryY+2
TestFinalMotion:
    sep #$20
    lda.w wCameraStyle+1
    bit.b #$20
    bne ConfigureFinalMotion
    jmp.w ReadMapEdgeEvents
ConfigureSecondaryMotionEnd:
.ENDS

; Prepare layer three motion. The reserved sprite variant has a
; different vertical lookup at FF:2AA8.
.BANK 0 SLOT 0
.ORG $41B5
.SECTION "ConfigureFinalMotion" FORCE
ConfigureFinalMotion:
    lda.w wCameraStyle
    and.b #$0C
    beq TestFinalY
    lda.w wCameraStyle+1
    and.b #$0C
    rep #$20
    and.w #$00FF
    tax
    lda.l LayerScrollPairs,x
    sta.w wScrollFinalX
    lda.w wCameraStyle
    bit.w #$0008
    bne NegateFinalX
    lda.l LayerScrollPairs+2,x
    sta.w wScrollFinalX+2
    bra TestFinalY
NegateFinalX:
    lda.l LayerScrollPairs+2,x
    eor.w #$FFFF
    inc a
    sta.w wScrollFinalX+2
TestFinalY:
    sep #$20
    lda.w wCameraStyle
    and.b #$30
    beq ReadMapEdgeEvents
    lda.w wReservedSpriteMode
    beq RegularFinalY
    lda.w wCameraStyle
    and.b #$03
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l ReservedScrollPairs,x
    sta.w wScrollFinalY
    lda.w wCameraStyle
    bit.w #$0020
    bne NegateFinalReservedY
    lda.l ReservedScrollPairs+2,x
    sta.w wScrollFinalY+2
    bra ReadMapEdgeEvents
NegateFinalReservedY:
    lda.l ReservedScrollPairs+2,x
    eor.w #$FFFF
    inc a
    sta.w wScrollFinalY+2
    bra ReadMapEdgeEvents
RegularFinalY:
    lda.w wCameraStyle
    and.b #$03
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l LayerScrollPairs,x
    sta.w wScrollFinalY
    lda.w wCameraStyle
    bit.w #$0020
    bne NegateRegularFinalY
    lda.l LayerScrollPairs+2,x
    sta.w wScrollFinalY+2
    bra ReadMapEdgeEvents
NegateRegularFinalY:
    lda.l LayerScrollPairs+2,x
    eor.w #$FFFF
    inc a
    sta.w wScrollFinalY+2
ConfigureFinalMotionEnd:
.ENDS

; Bit 6 adds four little-endian queue words in N, S, W, E order.
.BANK 0 SLOT 0
.ORG $425A
.SECTION "ReadMapEdgeEvents" FORCE
ReadMapEdgeEvents:
    sep #$20
    stz.w wEnableEdgeEvents
    lda.w wMapFeatures
    bit.b #$40
    beq ReadMapSoundSelectors
    inc.w wEnableEdgeEvents
    rep #$20
    lda [dpMapSource],y
    sta.w wEdgeNorth
    iny
    iny
    lda [dpMapSource],y
    sta.w wEdgeSouth
    iny
    iny
    lda [dpMapSource],y
    sta.w wEdgeWest
    iny
    iny
    lda [dpMapSource],y
    sta.w wEdgeEast
    iny
    iny
    sep #$20
ReadMapEdgeEventsEnd:
.ENDS

; Defaults are 26, 26 and zero. Section bit zero permits a single
; override instead of a three-byte tuple.
.BANK 0 SLOT 0
.ORG $4289
.SECTION "ReadMapSoundSelectors" FORCE
ReadMapSoundSelectors:
    lda.b #$00
    sta.w $D2FE
    lda.b #$26
    sta.w $D2FC
    sta.w $D2FD
    lda.w wMapFeatures
    bit.b #$20
    beq ReadMapOverlays
    lda [dpMapSource],y
    iny
    sta.w $D2FC
    lda.w wMapSections
    bit.b #$01
    bne ReadMapOverlays
    lda [dpMapSource],y
    iny
    sta.w $D2FD
    lda [dpMapSource],y
    iny
    sta.w $D2FE
ReadMapSoundSelectorsEnd:
.ENDS

; Optional groups appear in reverse layer order. A count with bit
; 7 clear includes a flag interval before every long pointer.
; Process the BG3 group first.
.BANK 0 SLOT 0
.ORG $42B6
.SECTION "ReadMapOverlays" FORCE
ReadMapOverlays:
    lda.w wMapFeatures
    bit.b #$10
    bne ReadOverlayFlags
    jmp.w ReadTileActionSettings
ReadOverlayFlags:
    phy
    jsl.l ApplyMapPriorityLong
    ply
    lda [dpMapSource],y
    sta.w wMapOverlayFlags
    iny
    lda.w wMapOverlayFlags
    bit.b #$10
    beq ApplyLayerTwoOverlays
    lda [dpMapSource],y
    sta.w wMapOverlayCount
    iny
NextThirdOverlay:
    lda.w wMapOverlayCount
    bit.b #$80
    bne UseThirdOverlay
    lda [dpMapSource],y
    iny
    sta.b dpEventArgument
    lda [dpMapSource],y
    iny
    sta.b $8E
    and.b #$0F
    inc a
    sta.b $8F
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lda.b dpEventArgument
    jsr.w ReadEventFlag
    cmp.b $8E
    bcc SkipThirdOverlay
    cmp.b $8F
    bcs SkipThirdOverlay
UseThirdOverlay:
    rep #$20
    lda [dpMapSource],y
    sta.b dpEventArgument
    lda.w wMapLayerThree
    sta.b dpMapDestination
    sep #$20
    iny
    iny
    lda [dpMapSource],y
    sta.b $8F
    iny
    lda.b #$7F
    sta.b $98
    lda.b #$02
    sta.b dpMapLayer
    phy
    jsl.l PatchLayoutLong
    ply
    bra CountThirdOverlay
SkipThirdOverlay:
    iny
    iny
    iny
CountThirdOverlay:
    dec.w wMapOverlayCount
    lda.w wMapOverlayCount
    and.b #$7F
    bne NextThirdOverlay
ReadMapOverlaysEnd:
.ENDS

; Evaluate each optional interval before calling FF:0670 for layer 1.
.BANK 0 SLOT 0
.ORG $4335
.SECTION "ApplyLayerTwoOverlays" FORCE
ApplyLayerTwoOverlays:
    lda.w wMapOverlayFlags
    bit.b #$20
    beq ApplyLayerOneOverlays
    lda [dpMapSource],y
    sta.w wMapOverlayCount
    iny
NextSecondOverlay:
    lda.w wMapOverlayCount
    bit.b #$80
    bne UseSecondOverlay
    lda [dpMapSource],y
    iny
    sta.b dpEventArgument
    lda [dpMapSource],y
    iny
    sta.b $8E
    and.b #$0F
    inc a
    sta.b $8F
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lda.b dpEventArgument
    jsr.w ReadEventFlag
    cmp.b $8E
    bcc AdvanceSecondOverlay
    cmp.b $8F
    bcs AdvanceSecondOverlay
UseSecondOverlay:
    rep #$20
    lda [dpMapSource],y
    sta.b dpEventArgument
    lda.w wMapLayerTwo
    sta.b dpMapDestination
    sep #$20
    iny
    iny
    lda [dpMapSource],y
    dey
    dey
    sta.b $8F
    lda.b #$7F
    sta.b $98
    lda.b #$01
    sta.b dpMapLayer
    phy
    jsl.l PatchLayoutLong
    ply
AdvanceSecondOverlay:
    iny
    iny
    iny
    dec.w wMapOverlayCount
    lda.w wMapOverlayCount
    and.b #$7F
    bne NextSecondOverlay
ApplyLayerTwoOverlaysEnd:
.ENDS

; Evaluate each optional interval before calling FF:0670 for layer 0.
.BANK 0 SLOT 0
.ORG $439D
.SECTION "ApplyLayerOneOverlays" FORCE
ApplyLayerOneOverlays:
    lda.w wMapOverlayFlags
    bit.b #$40
    beq ApplyCellOverlays
    lda [dpMapSource],y
    sta.w wMapOverlayCount
    iny
NextFirstOverlay:
    lda.w wMapOverlayCount
    bit.b #$80
    bne UseFirstOverlay
    lda [dpMapSource],y
    iny
    sta.b dpEventArgument
    lda [dpMapSource],y
    iny
    sta.b $8E
    and.b #$0F
    inc a
    sta.b $8F
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lda.b dpEventArgument
    jsr.w ReadEventFlag
    cmp.b $8E
    bcc AdvanceFirstOverlay
    cmp.b $8F
    bcs AdvanceFirstOverlay
UseFirstOverlay:
    rep #$20
    lda [dpMapSource],y
    sta.b dpEventArgument
    lda.w wMapLayerOne
    sta.b dpMapDestination
    sep #$20
    iny
    iny
    lda [dpMapSource],y
    dey
    dey
    sta.b $8F
    lda.b #$7F
    sta.b $98
    lda.b #$00
    sta.b dpMapLayer
    phy
    jsl.l PatchLayoutLong
    ply
AdvanceFirstOverlay:
    iny
    iny
    iny
    dec.w wMapOverlayCount
    lda.w wMapOverlayCount
    and.b #$7F
    bne NextFirstOverlay
ApplyLayerOneOverlaysEnd:
.ENDS

; Update the common cells through the FF reader. Restore primary
; dimensions before rebuilding the derived map.
.BANK 0 SLOT 0
.ORG $4405
.SECTION "ApplyCellOverlays" FORCE
ApplyCellOverlays:
    lda.w wMapOverlayFlags
    bit.b #$80
    beq CompleteOverlayUpdate
    lda [dpMapSource],y
    sta.w wMapOverlayCount
    iny
NextCellOverlay:
    lda.w wMapOverlayCount
    bit.b #$80
    bne UseCellOverlay
    lda [dpMapSource],y
    iny
    sta.b dpEventArgument
    lda [dpMapSource],y
    iny
    sta.b $8E
    and.b #$0F
    inc a
    sta.b $8F
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lda.b dpEventArgument
    jsr.w ReadEventFlag
    cmp.b $8E
    bcc AdvanceCellOverlay
    cmp.b $8F
    bcs AdvanceCellOverlay
UseCellOverlay:
    inc.w wKeepTerrain
    rep #$20
    lda [dpMapSource],y
    sta.b dpEventArgument
    sep #$20
    iny
    iny
    lda [dpMapSource],y
    sta.b $8F
    dey
    dey
    phy
    jsl.l DecodeFlagsLong
    ply
    lda.w wMapHeight
    sta.w wMapRows
    lda.w wMapWidth
    sta.w wMapColumns
    phy
    jsl.l DecodeTerrainLong
    ply
    stz.w wKeepTerrain
AdvanceCellOverlay:
    iny
    iny
    iny
    dec.w wMapOverlayCount
    lda.w wMapOverlayCount
    and.b #$7F
    bne NextCellOverlay
CompleteOverlayUpdate:
    phy
    jsl.l ApplyMapPriorityLong
    ply
ApplyCellOverlaysEnd:
.ENDS

; Feature bit 3 supplies three bytes. Clear local scroll deltas, then
; derive the direction override and split flags from the extra word.
.BANK 0 SLOT 0
.ORG $447E
.SECTION "ReadTileActionSettings" FORCE
ReadTileActionSettings:
    lda.w wMapFeatures
    bit.b #$08
    beq ClearMapMotion
    lda [dpMapSource],y
    sta.w $D0E7
    iny
    lda [dpMapSource],y
    sta.w $D0EA
    iny
    lda [dpMapSource],y
    sta.w $D0EB
    iny
ClearMapMotion:
    stz.w $D6EA
    rep #$20
    stz.w $D6EB
    stz.w $D6ED
    stz.w $D6F3
    stz.w $D6F5
    stz.w $D6F7
    stz.w $D6F9
    stz.w $D6EF
    stz.w $D6F1
    sep #$20
    stz.w wRedirectEnabled
    lda.w wMapExtraHigh
    bit.b #$40
    beq ReadMapColorBands
    inc.w wRedirectEnabled
    lda [dpMapSource],y
    sta.w wRedirectFlags
    and.b #$18
    beq AdvanceRedirectFlag
    asl a
    asl a
    sta.w $D6EA
    cmp.b #$60
    bne AdvanceRedirectFlag
    lda.b #$08
    sta.w $D8DD
AdvanceRedirectFlag:
    iny
ReadTileActionSettingsEnd:
.ENDS

; Optional PPU math overrides and height/color pairs. Accumulate
; the end of each band. Zero height terminates the list.
.BANK 0 SLOT 0
.ORG $44DB
.SECTION "ReadMapColorBands" FORCE
ReadMapColorBands:
    stz.w wMapBandCount
    lda.w wMapExtraHigh
    and.b #$80
    beq LocateMapOverrides
    lda [dpMapSource],y
    sta.w wColorWindow
    sta.l CGWSEL
    iny
    lda [dpMapSource],y
    sta.w wColorMath
    sta.l CGADSUB
    iny
    ldx.w #$0000
    rep #$20
    stz.b dpEventArgument
    sep #$20
NextColorBand:
    lda [dpMapSource],y
    beq EndColorBands
    sta.w wMapBandLines,x
    rep #$20
    and.w #$00FF
    clc
    adc.b dpEventArgument
    sta.b dpEventArgument
    phx
    txa
    asl a
    tax
    lda.b dpEventArgument
    sta.w wMapBandEnds,x
    plx
    sep #$20
    iny
    lda [dpMapSource],y
    sta.w wMapBandColors,x
    sta.w wFixedColor
    sta.l COLDATA
    iny
    inx
    inc.w wMapBandCount
    bra NextColorBand
EndColorBands:
    iny
    rep #$20
    lda.b dpEventArgument
    sta.w wMapBandHeight
    sep #$20
ReadMapColorBandsEnd:
.ENDS

; Read a possible two-byte setting. Remember the optional override
; list and skip its variable-length records until the base table exists.
.BANK 0 SLOT 0
.ORG $453D
.SECTION "LocateMapOverrides" FORCE
LocateMapOverrides:
    stz.w $0033
    stz.w $0034
    lda.w wMapFeatures
    and.b #$04
    beq CheckMapOverrideList
    rep #$20
    lda [dpMapSource],y
    sta.w $0033
    iny
    iny
    sep #$20
CheckMapOverrideList:
    stz.w wMapOverride
    lda.w wMapExtraHigh
    and.b #$20
    sta.w wMapOverride
    beq ReadMapTriggerOptions
    lda [dpMapSource],y
    sta.w wMapOverrideCount
    sta.b $91
    sta.b $92
    iny
    sty.w wMapOverrideOffset
SkipMapOverrideRecord:
    iny
    iny
    lda [dpMapSource],y
    iny
    bit.b #$80
    beq CountMapOverrides
    iny
    iny
CountMapOverrides:
    dec.b $92
    bne SkipMapOverrideRecord
LocateMapOverridesEnd:
.ENDS

; Split a parameter into two indexes and the top bit. Swap the
; following word and pass the values to DBE2.
.BANK 0 SLOT 0
.ORG $457E
.SECTION "ReadMapTriggerOptions" FORCE
ReadMapTriggerOptions:
    lda.w wMapExtraHigh
    and.b #$10
    sta.w wTimedTriggerEnabled
    beq ReadMapGroups
    lda [dpMapSource],y
    iny
    sta.b dpEventArgument
    and.b #$0F
    sta.w wTimedTriggerBase
    lda.b dpEventArgument
    and.b #$70
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w wTimedTriggerSpan
    lda.b dpEventArgument
    and.b #$80
    sta.w wTimedTriggerRandom
    rep #$20
    lda [dpMapSource],y
    xba
    sta.w wTimedTriggerAction
    sep #$20
    iny
    iny
    jsr.w ResetTimedMapAction
ReadMapTriggerOptionsEnd:
.ENDS

; Each group occupies a 16-byte working area with four-byte entries.
; Store a count and random initial value. FE ends all groups.
.BANK 0 SLOT 0
.ORG $45B3
.SECTION "ReadMapGroups" FORCE
ReadMapGroups:
    lda.w wMapExtraHigh
    and.b #$08
    sta.w wMapGroups
    beq ConfigureMapVideo
    lda [dpMapSource],y
    sta.w wMapGroupMode
    iny
    rep #$20
    lda.w #$E2D9
    sta.b dpMapDestination
    lda.w #$E2E9
    sta.b $93
    sep #$20
    ldx.w #$0000
BeginMapGroup:
    phx
    stz.b dpEventArgument
NextGroupRecord:
    lda [dpMapSource],y
    sta.w wMapGroupData,x
    iny
    cmp.b #$FE
    bcs EndMapGroup
    lda [dpMapSource],y
    sta.w wMapGroupY,x
    iny
    rep #$20
    lda [dpMapSource],y
    sta.w wMapGroupWord,x
    sep #$20
    iny
    iny
    inx
    inx
    inx
    inx
    inc.b dpEventArgument
    bra NextGroupRecord
EndMapGroup:
    pha
    lda.b dpEventArgument
    sta (dpMapDestination)
    lda.b #$10
    sta.b $0D
    stz.b $0C
    jsr.w RandomRange
    ora.b #$80
    sta ($93)
    pla
    plx
    pha
    rep #$20
    inc.b dpMapDestination
    inc.b $93
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    pla
    cmp.b #$FE
    bne BeginMapGroup
    lda.b #$00
    sta (dpMapDestination)
ReadMapGroupsEnd:
.ENDS

; Reset mosaic and screen mode. Mode 0E uses a dedicated setup
; with interlace flags, windows and an extra service call.
.BANK 0 SLOT 0
.ORG $4626
.SECTION "ConfigureMapVideo" FORCE
ConfigureMapVideo:
    lda.b $82
    beq ResetMapVideoRegisters
    jsl.l WaitForVBlank
ResetMapVideoRegisters:
    lda.b #$00
    sta.l MOSAIC
    sta.l SETINI
    lda.w wMapMode
    cmp.b #$0E
    bne ConfigureSpecialMap
    lda.b #$08
    sta.l SETINI
    lda.b #$17
    sta.w wMainLayers
    sta.l TM
    lda.b #$17
    sta.w wSubLayers
    sta.l TS
    lda.b #$13
    sta.l TMW
    lda.b #$00
    sta.l TSW
    lda.b #$33
    sta.l W12SEL
    sta.l W34SEL
    sta.l WOBJSEL
    lda.b #$11
    sta.w $D77B
    lda.b #$60
    sta.b dpTileY
    stz.b $9D
    phy
    phx
    jsr.w DrawFieldIris
    plx
    ply
ConfigureMapVideoEnd:
.ENDS

; Dispatch presentation settings for modes 0C, 0B, 0A, 07 and 04.
; The timed-slot scan expects an entry marked 45.
.BANK 0 SLOT 0
.ORG $4683
.SECTION "ConfigureSpecialMap" FORCE
ConfigureSpecialMap:
    lda.w wMapMode
    cmp.b #$0C
    bne TestMapModeEleven
    phy
    phx
    lda.b #$07
    sta.w $BAB7
    jsl.l SplitDimFieldSpecial
    jsl.l PackFieldColors
    plx
    ply
TestMapModeEleven:
    lda.w wMapMode
    cmp.b #$0B
    beq ClearSpecialScroll
    cmp.b #$0A
    bne TestMapModeSeven
ClearSpecialScroll:
    lda.b #$00
    sta.w $D6EA
TestMapModeSeven:
    lda.w wMapMode
    cmp.b #$07
    beq SetSpecialWindow
    cmp.b #$04
    bne ReadMapActionWords
    lda.b #$03
    sta.l W34SEL
    lda.b #$17
    sta.l TSW
SetSpecialWindow:
    phy
    jsl.l LoadThirdChannels
    jsl.l BlackenThirdPlane
    ply
    lda.b #$03
    sta.l W34SEL
    lda.b #$17
    sta.l TSW
    lda.b #$00
    sta.l WH0
    lda.b #$C0
    sta.l WH1
    ldx.w #$0000
FindSlot45:
    lda.w $E45F,x
    cmp.b #$45
    bne AdvanceSpecialSlot
    stz.w $E45F,x
    stz.w $E469,x
    stz.w $E473,x
    stz.w $E47D,x
    txa
    sta.w $E3F9
    bra ReadMapActionWords
AdvanceSpecialSlot:
    rep #$20
    txa
    clc
    adc.w #$000A
    tax
    sep #$20
    bra FindSlot45
ConfigureSpecialMapEnd:
.ENDS

; Handle modes 09 and 03, then copy words at 0037 until a low
; byte FF. The long pointer following that marker is saved later.
.BANK 0 SLOT 0
.ORG $470C
.SECTION "ReadMapActionWords" FORCE
ReadMapActionWords:
    lda.w wMapMode
    cmp.b #$09
    bne TestMapModeThree
    lda.b #$0B
    sta.b dpScrollSplitRow
TestMapModeThree:
    lda.w wMapMode
    cmp.b #$03
    bne BeginMapActions
    phx
    phy
    jsl.l ResetBandClocks
    ply
    plx
    lda.b #$0C
    sta.w $D77B
BeginMapActions:
    ldx.w #$0000
NextMapAction:
    rep #$20
    lda [dpMapSource],y
    sta.w $0037,x
    sep #$20
    iny
    cmp.b #$FF
    beq ApplyMapOverrides
    iny
    inx
    inx
    bra NextMapAction
ReadMapActionWordsEnd:
.ENDS

; Revisit the deferred list. Test inclusive flag ranges. Ordinary
; entries replace a local action word or restore the default 20.
.BANK 0 SLOT 0
.ORG $4741
.SECTION "ApplyMapOverrides" FORCE
ApplyMapOverrides:
    lda.w wMapOverride
    bne RestoreOverrideCursor
    jmp.w SaveMapContinuation
RestoreOverrideCursor:
    phy
    lda.w wMapOverrideCount
    sta.b $92
    ldy.w wMapOverrideOffset
NextOverrideTest:
    lda [dpMapSource],y
    iny
    sta.b dpEventArgument
    lda [dpMapSource],y
    iny
    sta.b $8E
    and.b #$0F
    inc a
    sta.b $8F
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lda.b dpEventArgument
    jsr.w ReadEventFlag
    cmp.b $8E
    bcc SkipOverrideValue
    cmp.b $8F
    bcs SkipOverrideValue
    lda [dpMapSource],y
    rep #$20
    and.w #$007F
    asl a
    tax
    sep #$20
    lda [dpMapSource],y
    iny
    bit.b #$40
    bne OverrideMapEdge
    bit.b #$80
    beq StoreMapOverride
    rep #$20
    lda [dpMapSource],y
    iny
    iny
    bra StoreLocalAction
ApplyMapOverridesEnd:
.ENDS

; Use the low two selector bits for one of four edge actions.
.BANK 0 SLOT 0
.ORG $4794
.SECTION "OverrideMapEdge" FORCE
OverrideMapEdge:
    bit.b #$04
    bne OverrideMapCancel
    bit.b #$80
    beq ClearEdgeAction
    rep #$20
    and.w #$0003
    asl a
    tax
    lda [dpMapSource],y
    sta.w wEdgeNorth,x
    iny
    iny
    bra AdvanceMapOverride
ClearEdgeAction:
    rep #$20
    and.w #$0003
    asl a
    tax
    lda.w #$0020
    sta.w wEdgeNorth,x
    bra AdvanceMapOverride
OverrideMapEdgeEnd:
.ENDS

; Bit 2 selects the X action instead of an edge.
.BANK 0 SLOT 0
.ORG $47BB
.SECTION "OverrideMapCancel" FORCE
OverrideMapCancel:
    bit.b #$80
    beq ClearCancelAction
    rep #$20
    lda [dpMapSource],y
    sta.w wFieldCancelAction
    iny
    iny
    bra AdvanceMapOverride
ClearCancelAction:
    rep #$20
    lda.w #$0020
    sta.w wFieldCancelAction
    bra AdvanceMapOverride
OverrideMapCancelEnd:
.ENDS

; Consume the optional word even on a failed flag test.
; Recover the cursor at the end of the base table.
.BANK 0 SLOT 0
.ORG $47D4
.SECTION "StoreMapOverride" FORCE
StoreMapOverride:
    rep #$20
    lda.w #$0020
StoreLocalAction:
    sta.w $0037,x
    sep #$20
    bra AdvanceMapOverride
SkipOverrideValue:
    lda [dpMapSource],y
    iny
    bit.b #$80
    beq AdvanceMapOverride
    iny
    iny
AdvanceMapOverride:
    sep #$20
    dec.b $92
    beq RestoreActionCursor
    jmp.w NextOverrideTest
RestoreActionCursor:
    ply
StoreMapOverrideEnd:
.ENDS

; The tail begins at F8 base plus Y. Keep the long pointer at 28.
.BANK 0 SLOT 0
.ORG $47F3
.SECTION "SaveMapContinuation" FORCE
SaveMapContinuation:
    jsl.l FindFieldTriggersLong
    rep #$20
    tya
    clc
    adc.b dpMapSource
    sta.w dpMapExits
    sep #$20
    lda.b $B9
    sta.w dpMapExits+2
    rts
SaveMapContinuationEnd:
.ENDS

; Index the primary byte plane by the leader cell and keep bits 4..5.
.BANK 0 SLOT 0
.ORG $4808
.SECTION "ReadActorLayerBits" FORCE
ReadActorLayerBits:
    lda.w wMapWidth
    sta.l WRMPYA
    rep #$20
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.l WRMPYB
    rep #$20
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    and.w #$00FF
    clc
    adc.l RDMPYL
    tay
    sep #$20
    lda [dpMapCells],y
    and.b #$30
    sta.w wMapLayerBits
    rts
ReadActorLayerBitsEnd:
.ENDS
