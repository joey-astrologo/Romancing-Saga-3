; Y is the actor offset. Convert the proposed pixel position to
; a cell. Type 98 skips boundary and wrap checks.
.BANK 0 SLOT 0
.ORG $57FF
.SECTION "TestActorTerrain" FORCE
TestActorTerrain:
    stz.w wMaskBypass
TestActorTerrainWithMask:
    lda.w wObjectHeading,y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.w wObjectX,y
    clc
    adc.l FacingDeltas,x
    lsr a
    lsr a
    lsr a
    sta.b dpTileX
    lda.w wObjectY,y
    clc
    adc.l FacingDeltas+2,x
    lsr a
    lsr a
    lsr a
    sta.b dpTileY
    sep #$20
    lda.w wFieldObjects,y
    cmp.b #$98
    beq ReadActorTerrain
    lda.w wWrapEdges
    bne WrapActorCoordinates
    lda.b $9D
    cmp.b #$1F
    beq ActorOutOfBounds
    lda.b $9A
    cmp.b #$1F
    beq ActorOutOfBounds
    lda.b dpTileX
    cmp.w wWestBound
    bcc ActorOutOfBounds
    cmp.w wEastBound
    bcs ActorOutOfBounds
    lda.b dpTileY
    cmp.w wNorthBound
    bcc ActorOutOfBounds
    cmp.w wSouthBound
    bcc WrapActorCoordinates
TestActorTerrainEnd:
.ENDS

; Signal failure in A without reading terrain.
.BANK 0 SLOT 0
.ORG $5859
.SECTION "ActorOutOfBounds" FORCE
ActorOutOfBounds:
    lda.b #$01
    rts
ActorOutOfBoundsEnd:
.ENDS

; Reduce unsigned coordinates by whole map dimensions.
.BANK 0 SLOT 0
.ORG $585C
.SECTION "WrapActorCoordinates" FORCE
WrapActorCoordinates:
    lda.b dpTileX
    sec
    sbc.w wMapWidth
    bcc ReduceActorRow
    sta.b dpTileX
    bra WrapActorCoordinates
ReduceActorRow:
    lda.b dpTileY
    sec
    sbc.w wMapHeight
    bcc ReadActorTerrain
    sta.b dpTileY
    bra ReduceActorRow
WrapActorCoordinatesEnd:
.ENDS

; Read the property word pair. Exempt actors can return immediately.
; Test object and terrain attributes before reading cell flags.
.BANK 0 SLOT 0
.ORG $5874
.SECTION "ReadActorTerrain" FORCE
ReadActorTerrain:
    jsr.w ReadTerrainCell
    lda.w wFieldObjects,y
    bit.b #$08
    beq CheckTileObjectFlags
    lda.b #$00
    rts
CheckTileObjectFlags:
    lda.w wTerrainFlags
    and.b #$88
    cmp.b #$08
    beq TileRejectsActor
    bit.b #$80
    bne TestActorClass
    lda.w wTerrainFlags
    bit.b #$02
    beq TestActorClass
TileRejectsActor:
    jmp.w DenyActorStep
TestActorClass:
    lda.w wFieldObjects,y
    bit.b #$04
    beq TestActorCellFlags
    lda.w wObjectFlags,y
    and.b #$30
    cmp.b #$10
    beq TestActorCellFlags
    lda.w wTerrainFlags
    bit.b #$40
    beq DenyActorStep
ReadActorTerrainEnd:
.ENDS

; Bit 3 blocks movement. When enabled, compare the two layer bits
; against the leader plane and adjust cached attributes.
.BANK 0 SLOT 0
.ORG $58AF
.SECTION "TestActorCellFlags" FORCE
TestActorCellFlags:
    phy
    lda.w wMapWidth
    sta.l WRMPYA
    lda.b dpTileY
    sta.l WRMPYB
    rep #$20
    lda.b dpTileX
    and.w #$00FF
    clc
    adc.l RDMPYL
    tay
    sep #$20
    lda [dpMapCells],y
    ply
    bit.b #$08
    bne DenyActorStep
    pha
    lda.w wMapLayerGate
    beq DropLayerFlags
    pla
    and.b #$30
    cmp.w wMapLayerBits
    beq TestActorLayers
    eor.b #$10
    cmp.w wMapLayerBits
    beq TestActorLayers
    eor.b #$20
    cmp.w wMapLayerBits
    beq TestActorLayers
    lda.b #$08
    trb.w $D8FD
    bra TestActorLayers
DropLayerFlags:
    pla
TestActorCellFlagsEnd:
.ENDS

; Test actor compatibility with the cell. A compatible layer still
; requires a clear directional edge bit.
.BANK 0 SLOT 0
.ORG $58F7
.SECTION "TestActorLayers" FORCE
TestActorLayers:
    lda.w wObjectFlags,y
    and.b #$30
    cmp.b #$10
    bne TestActorSolid
    and.w wTerrain
    beq CheckTerrainEdge
    rts
TestActorSolid:
    lda.w wTerrain
    and.b #$C0
    cmp.b #$C0
    beq DenyActorStep
    lda.w wMaskBypass
    bne CheckTerrainEdge
    lda.w wObjectFlags,y
    and.b #$F0
    and.w wTerrain
    beq CheckTerrainEdge
    rts
DenyActorStep:
    lda.b #$01
    rts
TestActorLayersEnd:
.ENDS
