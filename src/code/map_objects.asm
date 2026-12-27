; Query the primary map dimensions, convert to pixels, and reserve
; the first buffer at 7F:0000. A size of 0800 has an edge adjustment.
.BANK 0 SLOT 0
.ORG $4838
.SECTION "LoadMapPlanes" FORCE
LoadMapPlanes:
    rep #$20
    lda.w wMapSourceOne
    sta.b dpEventArgument
    sep #$20
    lda.w wMapSourceOne+2
    sta.b $8F
    jsl.l LayoutDimensionsLong
    lda.w wMapColumns
    sta.w wMapWidth
    sta.w wMapPlaneWidth
    sta.w wMapPlaneWidth+1
    lda.w wMapRows
    sta.w wMapHeight
    sta.w wMapPlaneHeight
    sta.w wMapPlaneHeight+1
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wMapHeightPx
    lda.w wMapWidth
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wMapWidthPx
    lda.w #$0000
    sta.b dpMapCells
    lda.w wMapBytes
    sta.w wPlaneCells
    cmp.w #$0800
    bne CheckSmallMapWidth
    sep #$20
    inc.w wEastBound
    inc.w wCameraMaxX
    rep #$20
    bra AllocateFieldPlanes
LoadMapPlanesEnd:
.ENDS

; Widen a short walk interval when allowed. Preserve the byte size
; across the adjustment.
.BANK 0 SLOT 0
.ORG $4895
.SECTION "CheckSmallMapWidth" FORCE
CheckSmallMapWidth:
    pha
    sep #$20
    lda.w wMapOptions
    bit.b #$10
    bne RestorePlaneSize
    lda.w wEastBound
    sec
    sbc.w wWestBound
    cmp.b #$1E
    bcs RestorePlaneSize
    lda.w wWestBound
    clc
    adc.b #$1F
    sta.w wEastBound
    cmp.w wMapWidth
    bcc RestorePlaneSize
    lda.w wMapWidth
    dec a
    sta.w wEastBound
RestorePlaneSize:
    rep #$20
    pla
CheckSmallMapWidthEnd:
.ENDS

; Given a primary size of 2*N, reserve N bytes each for cell flags
; and terrain IDs, then two N/4 footprint planes. Clear both with
; word writes. Each plane row advances width / 4 bytes.
.BANK 0 SLOT 0
.ORG $48C2
.SECTION "AllocateFieldPlanes" FORCE
AllocateFieldPlanes:
    lsr a
    sta.b dpTileGrid
    lsr a
    lsr a
    sta.b $90
    lda.b dpTileGrid
    clc
    adc.b dpTileGrid
    sta.b dpPlaneA
    clc
    adc.b $90
    sta.b dpPlaneB
    clc
    adc.b $90
    sta.w wMapLayerOne
    clc
    adc.w wMapBytes
    sta.w wMapLayerTwo
    sep #$20
    lda.b #$7F
    sta.b $1B
    sta.b $1E
    sta.b $21
    sta.b $24
    rep #$20
    lda.w wMapColumns
    and.w #$00FF
    lsr a
    lsr a
    sta.w wPlaneStride
    ldy.w #$0000
    lda.w #$0000
ClearPlaneWord:
    sta [dpPlaneA],y
    iny
    iny
    dec.b $90
    bne ClearPlaneWord
AllocateFieldPlanesEnd:
.ENDS

; Load the common cell stream, then the optional second layer at
; the end of the first. Keep the next free offset at 96.
.BANK 0 SLOT 0
.ORG $4909
.SECTION "DecodeMapLayers" FORCE
DecodeMapLayers:
    lda.w wMapSourceCells
    sta.b dpEventArgument
    sep #$20
    lda.w wMapSourceCells+2
    sta.b $8F
    jsl.l DecodeFlagsLong
    rep #$20
    lda.w wMapLayerTwo
    sta.b dpMapDestination
    sep #$20
    lda.w wMapLayout
    bit.b #$40
    beq DecodePrimaryMap
    rep #$20
    lda.w wMapSourceTwo
    sta.b dpEventArgument
    sep #$20
    lda.w wMapSourceTwo+2
    sta.b $8F
    lda.b #$01
    sta.b dpMapLayer
    jsl.l DecodeLayoutLong
    lda.w wMapRows
    sta.w wMapPlaneHeight
    lda.w wMapColumns
    sta.w wMapPlaneWidth
    rep #$20
    lda.w wMapBytes
    sta.w $D0D7
    lda.w wMapBytes
    clc
    adc.b dpMapDestination
    sta.b dpMapDestination
    sep #$20
DecodeMapLayersEnd:
.ENDS

; Save the third destination, decode the primary layer, and replace
; the working width and height with the actual result.
.BANK 0 SLOT 0
.ORG $495D
.SECTION "DecodePrimaryMap" FORCE
DecodePrimaryMap:
    rep #$20
    lda.b dpMapDestination
    sta.w wMapLayerThree
    lda.w wMapSourceOne
    sta.b dpEventArgument
    lda.w wMapLayerOne
    sta.b dpMapDestination
    sep #$20
    lda.w wMapSourceOne+2
    sta.b $8F
    lda.b #$7F
    sta.b $98
    lda.b #$00
    sta.b dpMapLayer
    jsl.l DecodeLayoutLong
    lda.w wMapRows
    sta.w wMapHeight
    stz.w $D0CE
    lda.w wMapColumns
    sta.w wMapWidth
    stz.w $D0D2
    rep #$20
    sep #$20
    lda.w wMapLayout
    bit.b #$20
    beq FinishMapLayers
DecodePrimaryMapEnd:
.ENDS

; Decode the third layer and normalize each word with EC7F and 2000.
.BANK 0 SLOT 0
.ORG $499E
.SECTION "DecodeThirdMap" FORCE
DecodeThirdMap:
    rep #$20
    lda.w wMapLayerThree
    sta.b dpMapDestination
    lda.w wMapSourceThree
    sta.b dpEventArgument
    sep #$20
    lda.w wMapSourceThree+2
    sta.b $8F
    lda.b #$02
    sta.b dpMapLayer
    jsl.l DecodeLayoutLong
    lda.w wMapRows
    sta.w wMapPlaneHeight+1
    lda.w wMapColumns
    sta.w wMapPlaneWidth+1
    rep #$20
    lda.w wMapBytes
    sta.w $D0D9
    clc
    adc.b dpMapDestination
    sta.b dpMapDestination
    ldy.w #$0000
    ldx.w wMapLayerThree
AdjustThirdWord:
    lda.l $7F0000,x
    and.w #$EC7F
    ora.w #$2000
    sta.l $7F0000,x
    inx
    inx
    iny
    iny
    cpy.w wMapBytes
    bne AdjustThirdWord
    sep #$20
DecodeThirdMapEnd:
.ENDS

; Restore the primary dimensions before the final FF service.
.BANK 0 SLOT 0
.ORG $49F1
.SECTION "FinishMapLayers" FORCE
FinishMapLayers:
    lda.w wMapHeight
    sta.w wMapRows
    lda.w wMapWidth
    sta.w wMapColumns
    jsl.l DecodeTerrainLong
    rts
FinishMapLayersEnd:
.ENDS

; Save ten decoded bytes as the template inherited by later records.
.BANK 0 SLOT 0
.ORG $4A02
.SECTION "SaveActorTemplate" FORCE
SaveActorTemplate:
    lda.w wMapActorData
    sta.w wMapActorTemplate
    lda.w wMapActorData+1
    sta.w wMapActorTemplate+1
    lda.w wMapActorData+2
    sta.w wMapActorTemplate+2
    lda.w wMapActorData+3
    sta.w wMapActorTemplate+3
    lda.w wMapActorData+4
    sta.w wMapActorTemplate+4
    lda.w wMapActorData+5
    sta.w wMapActorTemplate+5
    lda.w wMapActorData+8
    sta.w wMapActorTemplate+8
    lda.w wMapActorData+9
    sta.w wMapActorTemplate+9
    rep #$20
    lda.w wMapActorData+6
    sta.w wMapActorTemplate+6
    sep #$20
    rts
SaveActorTemplateEnd:
.ENDS

; Seed the next actor record from B904 before reading its mask.
.BANK 0 SLOT 0
.ORG $4A3D
.SECTION "RestoreActorTemplate" FORCE
RestoreActorTemplate:
    lda.w wMapActorTemplate
    sta.w wMapActorData
    lda.w wMapActorTemplate+1
    sta.w wMapActorData+1
    lda.w wMapActorTemplate+2
    sta.w wMapActorData+2
    lda.w wMapActorTemplate+3
    sta.w wMapActorData+3
    lda.w wMapActorTemplate+4
    sta.w wMapActorData+4
    lda.w wMapActorTemplate+5
    sta.w wMapActorData+5
    lda.w wMapActorTemplate+8
    sta.w wMapActorData+8
    lda.w wMapActorTemplate+9
    sta.w wMapActorData+9
    rep #$20
    lda.w wMapActorTemplate+6
    sta.w wMapActorData+6
    sep #$20
    rts
RestoreActorTemplateEnd:
.ENDS

; Reject a conditional record without advancing the live slot.
.BANK 0 SLOT 0
.ORG $4A78
.SECTION "SkipConditionalActor" FORCE
SkipConditionalActor:
    rts
SkipConditionalActorEnd:
.ENDS

; The high nibble is an inclusive lower bound, the low nibble an
; inclusive upper bound. 8E bypasses the test for an unconditional slot.
.BANK 0 SLOT 0
.ORG $4A79
.SECTION "CheckMapActor" FORCE
CheckMapActor:
    lda.b $8E
    bne InstallActorRecord
    lda.w wMapActorData+1
    and.b #$0F
    inc a
    sta.b $91
    lda.w wMapActorData+1
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b $90
    lda.w wMapActorData
    jsr.w ReadEventFlag
    cmp.b $90
    bcc SkipConditionalActor
    cmp.b $91
    bcs SkipConditionalActor
CheckMapActorEnd:
.ENDS

; Set the action word, facing and pace. Keep source order distinct
; from installed order when conditional records are skipped.
.BANK 0 SLOT 0
.ORG $4A9C
.SECTION "InstallActorRecord" FORCE
InstallActorRecord:
    lda.b #$01
    sta.w wFieldObjects,x
    stz.w wObjectAnim,x
    rep #$20
    lda.w wMapActorData+6
    xba
    sta.w wObjectEvent,x
    sep #$20
    lda.w wMapActorData+4
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w wObjectFacing,x
    lda.w wMapActorData+4
    and.b #$03
    asl a
    ora.w wFieldObjects,x
    sta.w wFieldObjects,x
    lda.w wMapActorData+4
    and.b #$30
    lsr a
    lsr a
    lsr a
    lsr a
    phx
    phy
    txy
    jsr.w SetObjectPace
    ply
    plx
    lda.w wObjectPace,x
    sta.w wObjectSpeeds,x
    lda.w wObjectStepWidth,x
    sta.b $8E
    lda.b $D9
    sta.w wFieldObjects+$3F,x
    and.b #$1F
    inc a
    sta.w wObjectInput,x
    stz.w wObjectTask,x
    lda.b dpLoopIndex
    and.b #$07
    beq StaggerActorMotion
    sta.b dpEventArgument
RotateActorPhase:
    lsr.b $8E
    bcc NextPhaseRotation
    lda.b #$80
    ora.b $8E
    sta.b $8E
NextPhaseRotation:
    dec.b dpEventArgument
    bne RotateActorPhase
InstallActorRecordEnd:
.ENDS

; Phase the initial movement mask and animation counter using the
; installed slot. Unpack class and plane flags.
.BANK 0 SLOT 0
.ORG $4B07
.SECTION "StaggerActorMotion" FORCE
StaggerActorMotion:
    lda.b $8E
    sta.w wFieldObjects+$2B,x
    sta.w wObjectStepWidth,x
    lda.w wFieldObjects+$9,x
    clc
    adc.b dpLoopIndex
ReduceActorCounter:
    sec
    sbc.w wFieldObjects+$9,x
    beq SaveActorCounter
    bcs ReduceActorCounter
SaveActorCounter:
    clc
    adc.w wFieldObjects+$9,x
    sta.w wFieldObjects+$8,x
    stz.w wObjectAnim,x
    lda.b #$01
    sta.w wFieldObjects+$B,x
    lda.b #$00
    sta.w wObjectFlags,x
    lda.w wMapActorData+8
    and.b #$0C
    ora.w wObjectFlags,x
    sta.w wObjectFlags,x
    lda.w wMapActorData+8
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora.w wObjectFlags,x
    sta.w wObjectFlags,x
    lda.w wMapActorData+8
    and.b #$30
    beq SetActorAppearance
    cmp.b #$30
    beq MarkActorPace
    ora.w wObjectFlags,x
    sta.w wObjectFlags,x
    bra SetActorAppearance
MarkActorPace:
    lda.w wObjectSpeeds,x
    ora.b #$40
    sta.w wObjectSpeeds,x
StaggerActorMotionEnd:
.ENDS

; Read the animation script through the F8 directory. Code 15
; overrides the initial pose and code 28 sets special flags.
.BANK 0 SLOT 0
.ORG $4B66
.SECTION "SetActorAppearance" FORCE
SetActorAppearance:
    rep #$20
    stz.w wFieldObjects+$16,x
    lda.w #$2000
    sta.w wFieldObjects+$16,x
    sep #$20
    lda.w wMapActorData+5
    sta.w wObjectKind,x
    lda.w wMapActorData+9
    sta.w wFieldObjects+$C,x
    lda.w wMapActorData+4
    asl a
    asl a
    and.b #$30
    ora.b #$80
    sta.w wObjectAttr,x
    rep #$20
    stz.w wFieldObjects+$1B,x
    lda.w wFieldObjects+$C,x
    and.w #$0FFF
    asl a
    phx
    tax
    lda.l $F80000,x
    sta.b $93
    plx
    sep #$20
    lda.b #$F8
    sta.b $95
    lda [$93]
    cmp.b #$15
    bne TestScript28
    rep #$20
    inc.b $93
    sep #$20
    lda [$93]
    sta.w wObjectAnim,x
    lda.b #$04
    sta.w wObjectFacing,x
    lda.w wObjectAttr,x
    ora.b #$80
    sta.w wObjectAttr,x
    bra PositionMapActor
TestScript28:
    cmp.b #$28
    bne PositionMapActor
    lda.w wFieldObjects,x
    ora.b #$38
    sta.w wFieldObjects,x
SetActorAppearanceEnd:
.ENDS

; Scale both unsigned cell coordinates to pixels. Advance X by 40.
.BANK 0 SLOT 0
.ORG $4BD2
.SECTION "PositionMapActor" FORCE
PositionMapActor:
    rep #$20
    lda.w wMapActorData+2
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wObjectX,x
    lda.w wMapActorData+3
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wObjectY,x
    txa
    clc
    adc.w #$0040
    tax
    sep #$20
    inc.b dpLoopIndex
    rts
PositionMapActorEnd:
.ENDS

; Walk all 32 actors. Prepare special IDs and fall back to stationary
; heading 18 after a rejected initial terrain test.
.BANK 0 SLOT 0
.ORG $4BF7
.SECTION "InitializeMapOccupancy" FORCE
InitializeMapOccupancy:
    lda.b #$18
    sta.w wObjectHeading
    ldy.w #$0000
    lda.b #$20
    sta.b dpLoopIndex
NextOccupancySlot:
    lda.w wFieldObjects,y
    bne CheckSpecialAppearance
    jmp.w AdvanceOccupancySlot
CheckSpecialAppearance:
    lda.w wObjectKind,y
    cmp.b #$FD
    bcc TestInitialTerrain
    pha
    lda.w wFieldObjects,y
    ora.b #$20
    sta.w wFieldObjects,y
    lda.w wObjectFlags,y
    ora.b #$0C
    sta.w wObjectFlags,y
    pla
TestInitialTerrain:
    phy
    jsr.w LoadActorGraphics
    ply
    jsr.w TestActorTerrain
    beq SetInitialActorLayer
    lda.b #$18
    sta.w wObjectHeading,y
    jsr.w TestActorTerrain
InitializeMapOccupancyEnd:
.ENDS

; Merge terrain and slot attributes, preserving the requested layer
; when bit 7 of the second terrain byte is set.
.BANK 0 SLOT 0
.ORG $4C36
.SECTION "SetInitialActorLayer" FORCE
SetInitialActorLayer:
    lda.w $D8FD
    and.b #$80
    beq SetInitialPlane
    lda.w wObjectFlags,y
    bra CheckInitialPriority
SetInitialPlane:
    lda.w wObjectFlags,y
    and.b #$3F
    sta.w wObjectFlags,y
    lda.w wTerrain
    and.b #$C0
    beq StoreInitialPlane
    eor.b #$C0
StoreInitialPlane:
    sta.b $90
    lda.w wObjectFlags,y
    ora.b $90
    sta.w wObjectFlags,y
CheckInitialPriority:
    and.b #$C0
    beq ClearInitialPriority
    bit.b #$80
    beq ClearInitialPriority
    lda.w wFieldObjects+$17,y
    ora.b #$10
    sta.w wFieldObjects+$17,y
    bra CheckInitialHeight
ClearInitialPriority:
    lda.w wFieldObjects+$17,y
    and.b #$EF
    sta.w wFieldObjects+$17,y
CheckInitialHeight:
    lda.w wObjectFlags,y
    and.b #$30
    cmp.b #$10
    bne PlaceActorFootprint
    lda.w wFieldObjects+$17,y
    ora.b #$30
    sta.w wFieldObjects+$17,y
SetInitialActorLayerEnd:
.ENDS

; Resolve shape pointer and cache dimensions, shift and plane offset.
; Stamp eligible actors, then read their four terrain bytes.
.BANK 0 SLOT 0
.ORG $4C88
.SECTION "PlaceActorFootprint" FORCE
PlaceActorFootprint:
    rep #$20
    lda.w wFieldObjects+$C,y
    and.w #$0FFF
    asl a
    tax
    lda.l $F80000,x
    sta.w wFieldObjects+$19,y
    lda.w wObjectX,y
    sta.b dpTileX
    lda.w wObjectY,y
    sta.b dpTileY
    sep #$20
    jsr.w TestProposedFootprint
    lda.b dpTileY
    sta.w wShapeShift,y
    lda.b dpNewColumns
    sta.w wShapeColumns,y
    lda.b dpNewRows
    sta.w wShapeRows,y
    rep #$20
    lda.b dpNewShape
    sta.w wShapeOffset,y
    lda.b dpNewPlaneIndex
    sta.w wShapePlaneIndex,y
    sep #$20
    lda.w wFieldObjects,y
    and.b #$18
    bne CacheActorCell
    lda.w wObjectFlags,y
    eor.b #$C0
    jsr.w StampFootprint
CacheActorCell:
    rep #$20
    lda.w wObjectX,y
    lsr a
    lsr a
    lsr a
    sta.b dpTileX
    lda.w wObjectY,y
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileY
    jsr.w ReadTerrainCell
    rep #$20
    lda.w wTerrain
    sta.w wObjectTerrain,y
    lda.w wTerrainFlags
    sta.w wObjectSlope,y
    sep #$20
AdvanceOccupancySlot:
    rep #$20
    tya
    clc
    adc.w #$0040
    tay
    sep #$20
    dec.b dpLoopIndex
    beq EndOccupancy
    jmp.w NextOccupancySlot
EndOccupancy:
    rts
PlaceActorFootprintEnd:
.ENDS

; Set the ordinary pace and sprite. The FE flag selects alternate
; pace and sprite paths.
.BANK 0 SLOT 0
.ORG $4D0D
.SECTION "InitializeMapLeader" FORCE
InitializeMapLeader:
    lda.b #$01
    sta.w wFieldObjects
    lda.b #$00
    sta.w wObjectAnim
    rep #$20
    lda.w #$2000
    sta.w wFieldObjects+$16
    sep #$20
    ldy.w #$0000
    lda.b #$01
    jsr.w SetObjectPace
    lda.b #$00
    sta.w wFieldObjects+$C
    lda.b #$80
    sta.w wObjectAttr
    lda.b #$FE
    jsr.w ReadEventFlag
    cmp.b #$00
    beq UseLeaderAppearance
    pha
    ldy.w #$0000
    lda.b #$02
    jsr.w SetObjectPace
    lda.b #$01
    sta.w wFieldObjects+$C
    lda.b #$80
    sta.w wObjectAttr
    pla
    cmp.b #$01
    beq FirstAltAppearance
    lda.w wMapSavedSprite
    ldy.w #$0000
    sta.w wObjectKind
    jsr.w LoadActorGraphics
    bra ResetLeaderAnimation
FirstAltAppearance:
    lda.w wMapSavedSprite+1
    ldy.w #$0000
    sta.w wObjectKind
    jsr.w LoadActorGraphics
    bra CheckSavedMapActor
UseLeaderAppearance:
    ldy.w #$0000
    lda.w $F001
    sta.w wObjectKind
    jsr.w LoadActorGraphics
InitializeMapLeaderEnd:
.ENDS

; Compare the saved ten-bit map number before restoring an extra slot.
.BANK 0 SLOT 0
.ORG $4D7C
.SECTION "CheckSavedMapActor" FORCE
CheckSavedMapActor:
    rep #$20
    lda.w wMapSavedNumber
    and.w #$03FF
    cmp.w wFieldMap
    bne ResetLeaderAnimation
    sep #$20
    jsr.w FindSavedActorSlot
CheckSavedMapActorEnd:
.ENDS

; Resolve the animation pointer and set tick counts before the
; initial terrain probe.
.BANK 0 SLOT 0
.ORG $4D8E
.SECTION "ResetLeaderAnimation" FORCE
ResetLeaderAnimation:
    sep #$20
    rep #$20
    lda.w wFieldObjects+$C
    and.w #$0FFF
    asl a
    phx
    tax
    lda.l $F80000,x
    plx
    sta.w wFieldObjects+$19
    stz.w wFieldObjects+$1B
    sep #$20
    lda.b #$07
    sta.w wFieldObjects+$8
    stz.w wObjectAnim
    lda.b #$04
    sta.w wFieldObjects+$B
    lda.w wObjectStepWidth
    sta.w wFieldObjects+$2B
    lda.w wObjectPace
    sta.w wObjectSpeeds
    lda.w wFieldObjects+$9
    sta.w wFieldObjects+$8
    jsr.w TestActorTerrain
    lda.w $D8FD
    and.b #$80
    beq SetLeaderLayer
    lda.w wObjectFlags
    bra CheckLeaderPriority
ResetLeaderAnimationEnd:
.ENDS

; Merge layer flags for slot zero as for the other objects.
.BANK 0 SLOT 0
.ORG $4DD6
.SECTION "SetLeaderLayer" FORCE
SetLeaderLayer:
    lda.w wObjectFlags
    and.b #$3F
    sta.w wObjectFlags
    lda.w wTerrain
    and.b #$C0
    beq StoreLeaderPlane
    eor.b #$C0
StoreLeaderPlane:
    sta.b $90
    lda.w wObjectFlags
    ora.b $90
    sta.w wObjectFlags
CheckLeaderPriority:
    and.b #$C0
    beq ClearLeaderPriority
    bit.b #$80
    beq ClearLeaderPriority
    lda.w wFieldObjects+$17
    ora.b #$10
    sta.w wFieldObjects+$17
    bra CheckLeaderHeight
ClearLeaderPriority:
    lda.w wFieldObjects+$17
    and.b #$EF
    sta.w wFieldObjects+$17
CheckLeaderHeight:
    lda.w wObjectFlags
    and.b #$30
    cmp.b #$10
    bne PlaceLeaderFootprint
    lda.w wFieldObjects+$17
    ora.b #$30
    sta.w wFieldObjects+$17
SetLeaderLayerEnd:
.ENDS

; Initialize the contact word used by actor interaction before
; stamping the leader into the selected plane.
.BANK 0 SLOT 0
.ORG $4E1C
.SECTION "PlaceLeaderFootprint" FORCE
PlaceLeaderFootprint:
    rep #$20
    lda.w wObjectX
    sta.b dpTileX
    lda.w wObjectY
    sta.b dpTileY
    sep #$20
    ldy.w #$0000
    jsr.w TestProposedFootprint
    lda.b dpTileY
    sta.w wShapeShift
    lda.b dpNewColumns
    sta.w wShapeColumns
    lda.b dpNewRows
    sta.w wShapeRows
    rep #$20
    lda.b dpNewShape
    sta.w wShapeOffset
    lda.b dpNewPlaneIndex
    sta.w wShapePlaneIndex
    lda.b dpContactMask
    sta.w wNextContact
    sep #$20
    lda.w wFieldObjects,y
    and.b #$18
    bne FinishLeaderPlacement
    lda.w wObjectFlags
    eor.b #$C0
    jsr.w StampFootprint
FinishLeaderPlacement:
    rts
PlaceLeaderFootprintEnd:
.ENDS

; Return if all 32 slots are active.
.BANK 0 SLOT 0
.ORG $4E62
.SECTION "FindSavedActorSlot" FORCE
FindSavedActorSlot:
    ldy.w #$0000
    lda.b #$20
    sta.b dpLoopIndex
FindObjectHole:
    lda.w wFieldObjects,y
    beq RestoreSavedMapActor
    rep #$20
    tya
    clc
    adc.w #$0040
    tay
    sep #$20
    dec.b dpLoopIndex
    bne FindObjectHole
    rts
FindSavedActorSlotEnd:
.ENDS

; Install action 2517 and restore direction, appearance and pixel
; coordinates from the saved record. Cache the footprint and terrain.
.BANK 0 SLOT 0
.ORG $4E7D
.SECTION "RestoreSavedMapActor" FORCE
RestoreSavedMapActor:
    rep #$20
    lda.w #$2517
    sta.w wObjectEvent,y
    lda.w #$0000
    sta.w wFieldObjects+$1B,y
    lda.w #$2000
    sta.w wFieldObjects+$16,y
    sep #$20
    lda.w $D8F9
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w wObjectFacing,y
    lda.b #$FE
    sta.w wFieldObjects+$3F,y
    lda.b #$01
    sta.w wFieldObjects,y
    lda.w wMapSavedSprite
    sta.w wObjectKind,y
    rep #$20
    lda.w #$8001
    sta.w wFieldObjects+$C,y
    sep #$20
    lda.b #$00
    sta.w wObjectAnim,y
    lda.b #$04
    sta.w wFieldObjects+$B,y
    lda.b #$01
    jsr.w SetObjectPace
    lda.w wObjectStepWidth,y
    sta.w wFieldObjects+$2B,y
    lda.w wObjectPace,y
    sta.w wObjectSpeeds,y
    lda.w wFieldObjects+$9,y
    sta.w wFieldObjects+$8,y
    lda.b #$28
    sta.w wObjectFlags,y
    rep #$20
    lda.w wMapSavedPosition
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wObjectX,y
    lda.w $D8F7
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wObjectY,y
    sep #$20
    lda.w wObjectKind,y
    phy
    jsr.w LoadActorGraphics
    ply
    rep #$20
    lda.w wFieldObjects+$C,y
    and.w #$0FFF
    asl a
    tax
    lda.l $F80000,x
    sta.w wFieldObjects+$19,y
    lda.w wObjectX,y
    sta.b dpTileX
    lda.w wObjectY,y
    sta.b dpTileY
    sep #$20
    jsr.w TestProposedFootprint
    lda.b dpTileY
    sta.w wShapeShift,y
    lda.b dpNewColumns
    sta.w wShapeColumns,y
    lda.b dpNewRows
    sta.w wShapeRows,y
    rep #$20
    lda.b dpNewShape
    sta.w wShapeOffset,y
    lda.b dpNewPlaneIndex
    sta.w wShapePlaneIndex,y
    sep #$20
    lda.w wTerrain
    jsr.w StampFootprint
    rep #$20
    lda.w wObjectX,y
    lsr a
    lsr a
    lsr a
    sta.b dpTileX
    lda.w wObjectY,y
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileY
    jsr.w ReadTerrainCell
    rep #$20
    lda.w wTerrain
    sta.w wObjectTerrain,y
    lda.w wTerrainFlags
    sta.w wObjectSlope,y
    sep #$20
    rts
RestoreSavedMapActorEnd:
.ENDS

; Read west, north, east, south in cells. The camera interval uses
; offsets +17, +16, -17 and -13 in decimal. Movement uses separate
; insets. Set the fixed camera flag when X has no positive span.
.BANK 0 SLOT 0
.ORG $4F6E
.SECTION "ReadMapBounds" FORCE
ReadMapBounds:
    lda [dpMapSource],y
    sta.w wWestBound
    iny
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0011
    asl a
    asl a
    asl a
    sta.w wCameraMinX
    sep #$20
    lda [dpMapSource],y
    sta.w wNorthBound
    iny
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0010
    asl a
    asl a
    asl a
    sta.w wCameraMinY
    sep #$20
    lda [dpMapSource],y
    sta.w wEastBound
    iny
    rep #$20
    and.w #$00FF
    sec
    sbc.w #$0011
    asl a
    asl a
    asl a
    sta.w wCameraMaxX
    sep #$20
    lda [dpMapSource],y
    sta.w wSouthBound
    iny
    cmp.b #$20
    bcs ComputeSouthLimit
    lda.b #$1C
ComputeSouthLimit:
    rep #$20
    and.w #$00FF
    sec
    sbc.w #$000D
    asl a
    asl a
    asl a
    sta.w wCameraMaxY
    sep #$20
    inc.w wWestBound
    inc.w wWestBound
    inc.w wNorthBound
    inc.w wNorthBound
    inc.w wNorthBound
    inc.w wNorthBound
    dec.w wEastBound
    dec.w wEastBound
    dec.w wSouthBound
    stz.w wMapFixedCamera
    rep #$20
    lda.w wCameraMinX
    cmp.w wCameraMaxX
    bcc EndMapBounds
    sep #$20
    lda.b #$01
    sta.w wMapFixedCamera
EndMapBounds:
    sep #$20
    rts
ReadMapBoundsEnd:
.ENDS
