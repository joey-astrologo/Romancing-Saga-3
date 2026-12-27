; Certain outgoing attributes notify the tile handler using the old
; cell. Convert pixel positions to eight-pixel units. Preserve Y.
.BANK 0 SLOT 0
.ORG $5413
.SECTION "CommitObjectTerrain" FORCE
CommitObjectTerrain:
    lda.w wObjectSlope,y
    bit.b #$20
    bne TestLeavingTile
    lda.w wObjectRedirect,y
    bit.b #$02
    beq TestLeavingTile
    lda.w wObjectFlags,y
    and.b #$30
    cmp.b #$10
    beq TestLeavingTile
    rep #$20
    lda.w wObjectFacing,y
    and.w #$0003
    inc a
    sta.b $96
    lda.w wObjectY,y
    lsr a
    lsr a
    lsr a
    sta.b $91
    lda.w wObjectX,y
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b $90
    lda.b #$02
    sta.b $98
    jsr.w ChangeFieldLayerCell
TestLeavingTile:
    lda.w wFieldObjects,y
    and.b #$08
    bne SetObjectTerrain
    lda.w wObjectSlope,y
    and.b #$88
    cmp.b #$08
    bne SetObjectTerrain
    lda.w wObjectFlags,y
    and.b #$30
    cmp.b #$10
    beq SetObjectTerrain
    rep #$20
    lda.w wObjectX,y
    lsr a
    lsr a
    lsr a
    sta.w wTileActionX
    lda.w wObjectY,y
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wTileActionY
    phy
    jsl.l ResetActionTileLong
    ply
CommitObjectTerrainEnd:
.ENDS

; Copy four cached terrain bytes to actor offsets 3B..3E. Adjust
; layer bits on eligible actors. The 80 bit at D8FD keeps the layer.
.BANK 0 SLOT 0
.ORG $5483
.SECTION "SetObjectTerrain" FORCE
SetObjectTerrain:
    rep #$20
    lda.w wTerrain
    sta.w wObjectTerrain,y
    lda.w wTerrainFlags
    sta.w wObjectSlope,y
    sep #$20
RefreshActorLayer:
    lda.w wObjectTask,y
    cmp.b #$30
    beq ApplyActorLayer
    lda.w wFieldObjects,y
    and.b #$08
    bne CheckTileVisibility
ApplyActorLayer:
    lda.w $D8FD
    and.b #$80
    bne CheckRaisedActor
    lda.w wObjectFlags,y
    and.b #$3F
    sta.w wObjectFlags,y
    lda.w wTerrain
    and.b #$C0
    beq MergeActorLayer
    eor.b #$C0
MergeActorLayer:
    sta.b $90
    lda.w wObjectFlags,y
    ora.b $90
    sta.w wObjectFlags,y
    and.b #$C0
    beq ClearActorLayerBit
    bit.b #$80
    beq ClearActorLayerBit
    lda.w wFieldObjects+$17,y
    ora.b #$10
    sta.w wFieldObjects+$17,y
    bra CheckRaisedActor
ClearActorLayerBit:
    lda.w wFieldObjects+$17,y
    and.b #$EF
    sta.w wFieldObjects+$17,y
CheckRaisedActor:
    lda.w wObjectFlags,y
    and.b #$30
    cmp.b #$10
    bne CheckTileVisibility
    lda.w wFieldObjects+$17,y
    ora.b #$30
    sta.w wFieldObjects+$17,y
CheckTileVisibility:
    lda.w wObjectSlope,y
    and.b #$40
    bne NotifyDestinationCell
    lda.w wFieldObjects,y
    and.b #$BF
    sta.w wFieldObjects,y
SetObjectTerrainEnd:
.ENDS

; Depending on the new attributes, send either a tile command
; or an FF-bank notification for the cell ahead.
.BANK 0 SLOT 0
.ORG $54FD
.SECTION "NotifyDestinationCell" FORCE
NotifyDestinationCell:
    lda.w wObjectSlope,y
    bit.b #$20
    bne TestEnteringTile
    lda.w wObjectRedirect,y
    bit.b #$01
    beq TestEnteringTile
    rep #$20
    lda.w #$FFFF
    sta.b $96
    lda.w wObjectHeading,y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.w wObjectY,y
    clc
    adc.l FacingDeltas+2,x
    lsr a
    lsr a
    lsr a
    sta.b $91
    lda.w wObjectX,y
    clc
    adc.l FacingDeltas,x
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b $90
    lda.b #$01
    sta.b $98
    jsr.w ChangeFieldLayerCell
TestEnteringTile:
    lda.w wFieldObjects,y
    and.b #$08
    bne TerrainCommitted
    lda.w wObjectSlope,y
    and.b #$88
    cmp.b #$08
    bne TerrainCommitted
    lda.w wObjectHeading,y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.w wObjectY,y
    clc
    adc.l FacingDeltas+2,x
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wTileActionY
    rep #$20
    lda.w wObjectX,y
    clc
    adc.l FacingDeltas,x
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wTileActionX
    phy
    jsl.l SetActionTileLong
    ply
TerrainCommitted:
    rts
NotifyDestinationCellEnd:
.ENDS

; Test directional blocking with masks 08,04,02,01 for the low
; two bits of heading. BIT passes the result to the caller in Z.
.BANK 0 SLOT 0
.ORG $5922
.SECTION "CheckTerrainEdge" FORCE
CheckTerrainEdge:
    lda.b #$08
    sta.b dpEdgeMask
    lda.w wObjectHeading,y
    and.b #$03
ShiftTerrainMask:
    beq TestTerrainMask
    lsr.b dpEdgeMask
    dec a
    bra ShiftTerrainMask
TestTerrainMask:
    lda.w wTerrain
    bit.b dpEdgeMask
    rts
CheckTerrainEdgeEnd:
.ENDS

; Branch stubs for wrap-enabled maps and out-of-bounds coordinates.
.BANK 0 SLOT 0
.ORG $5938
.SECTION "JumpWrappedCell" FORCE
JumpWrappedCell:
    jmp.w WrapTerrainCell
JumpInvalidCell:
    jmp.w RejectTerrainStep
JumpWrappedCellEnd:
.ENDS

; Add the FF:6700 delta for this heading, divide both coordinates
; by eight, and test the four map edges unless wrapping is enabled.
.BANK 0 SLOT 0
.ORG $593E
.SECTION "TestLeadTerrain" FORCE
TestLeadTerrain:
    lda.w wObjectHeading
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.w wObjectX
    clc
    adc.l FacingDeltas,x
    lsr a
    lsr a
    lsr a
    sta.b dpTileX
    lda.w wObjectY
    clc
    adc.l FacingDeltas+2,x
    lsr a
    lsr a
    lsr a
    sta.b dpTileY
    sep #$20
    lda.w wWrapEdges
    bne JumpWrappedCell
    lda.b $9D
    cmp.b #$1F
    beq JumpInvalidCell
    lda.b $9A
    cmp.b #$1F
    beq JumpInvalidCell
    lda.b dpTileX
    cmp.w wWestBound
    bcc JumpInvalidCell
    bne CheckEastExit
TestLeadTerrainEnd:
.ENDS

; Westward delta on the western boundary. Enqueue the west action
; with FF in X and the proposed Y when edge actions are enabled.
.BANK 0 SLOT 0
.ORG $597F
.SECTION "CheckWestExit" FORCE
CheckWestExit:
    lda.l FacingDeltas,x
    beq CheckEastExit
    bpl CheckEastExit
    lda.w wEnableEdgeEvents
    beq CheckEastExit
    lda.b #$FF
    sta.w wExitX
    lda.b dpTileY
    sta.w wExitY
    rep #$20
    lda.w wEdgeWest
    phy
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    ply
    sep #$20
    jmp.w WrapTerrainCell
CheckWestExitEnd:
.ENDS

; Eastward motion at the eastern edge can enqueue a different action.
.BANK 0 SLOT 0
.ORG $59A8
.SECTION "CheckEastExit" FORCE
CheckEastExit:
    lda.b dpTileX
    cmp.w wEastBound
    bcc CheckNorthExit
    bne JumpInvalidCell
    lda.l FacingDeltas,x
    beq CheckNorthExit
    bmi CheckNorthExit
    lda.w wEnableEdgeEvents
    beq RejectTerrainStep
    lda.b #$FF
    sta.w wExitX
    lda.b dpTileY
    sta.w wExitY
    rep #$20
    lda.w wEdgeEast
    phy
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    ply
    sep #$20
    bra WrapTerrainCell
CheckEastExitEnd:
.ENDS

; Save the proposed X and mark Y as FF on a north exit.
.BANK 0 SLOT 0
.ORG $59D9
.SECTION "CheckNorthExit" FORCE
CheckNorthExit:
    lda.b dpTileY
    cmp.w wNorthBound
    bcc RejectTerrainStep
    bne CheckSouthExit
    lda.l FacingDeltas+2,x
    beq CheckSouthExit
    bpl CheckSouthExit
    lda.w wEnableEdgeEvents
    beq CheckSouthExit
    lda.b dpTileX
    sta.w wExitX
    lda.b #$FF
    sta.w wExitY
    rep #$20
    lda.w wEdgeNorth
    phy
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    ply
    sep #$20
    bra WrapTerrainCell
CheckNorthExitEnd:
.ENDS

; South edge check. Use the southern action word with Y marked FF.
.BANK 0 SLOT 0
.ORG $5A0A
.SECTION "CheckSouthExit" FORCE
CheckSouthExit:
    lda.b dpTileY
    cmp.w wSouthBound
    bcc WrapTerrainCell
    bne RejectTerrainStep
    lda.l FacingDeltas+2,x
    beq WrapTerrainCell
    bmi WrapTerrainCell
    lda.w wEnableEdgeEvents
    beq RejectTerrainStep
    lda.b dpTileX
    sta.w wExitX
    lda.b #$FF
    sta.w wExitY
    rep #$20
    lda.w wEdgeSouth
    phy
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    ply
    sep #$20
    bra WrapTerrainCell
CheckSouthExitEnd:
.ENDS

; Nonzero A signals failure to the direction handler.
.BANK 0 SLOT 0
.ORG $5A3B
.SECTION "RejectTerrainStep" FORCE
RejectTerrainStep:
    lda.b #$01
    rts
RejectTerrainStepEnd:
.ENDS

; Reduce proposed cell coordinates by repeated subtraction of the
; map dimensions. Both dimensions must be nonzero.
.BANK 0 SLOT 0
.ORG $5A3E
.SECTION "WrapTerrainCell" FORCE
WrapTerrainCell:
    lda.b dpTileX
    sec
    sbc.w wMapWidth
    bcc WrapTerrainRow
    sta.b dpTileX
    bra WrapTerrainCell
WrapTerrainRow:
    lda.b dpTileY
    sec
    sbc.w wMapHeight
    bcc TestTerrainFlags
    sta.b dpTileY
    bra WrapTerrainRow
WrapTerrainCellEnd:
.ENDS

; Load tile properties. Compare layer masks, then check the
; directional edge bits. Actors with bit 3 set bypass this comparison.
.BANK 0 SLOT 0
.ORG $5A56
.SECTION "TestTerrainFlags" FORCE
TestTerrainFlags:
    jsr.w ReadTerrainCell
    lda.w wFieldObjects
    bit.b #$08
    bne AcceptTerrainStep
    lda.w wObjectFlags
    and.b #$30
    cmp.b #$10
    bne CheckSolidLayer
    and.w wTerrain
    beq TestHeadingBit
    rts
CheckSolidLayer:
    lda.w wTerrain
    and.b #$C0
    cmp.b #$C0
    beq TryStepDeflection
    lda.w wObjectFlags
    and.b #$F0
    and.w wTerrain
    beq TestHeadingBit
    bra TryStepDeflection
TestHeadingBit:
    jmp.w CheckTerrainEdge
AcceptTerrainStep:
    lda.b #$00
    rts
TestTerrainFlagsEnd:
.ENDS

; Reject a second retry. For a cardinal heading, return the axis
; to its previous coordinate and examine two lateral neighbors.
.BANK 0 SLOT 0
.ORG $5A8A
.SECTION "TryStepDeflection" FORCE
TryStepDeflection:
    lda.w wTerrainFlags
    and.b #$84
    cmp.b #$04
    bne CheckDeflectionUsed
    lda.b #$01
    sta.w wMoveRetry
CheckDeflectionUsed:
    lda.w wMoveRetry
    bne DeflectionFailed
    lda.w wObjectHeading
    beq DeflectNorth
    dec a
    beq DeflectSouth
    dec a
    beq DeflectWest
    dec a
    beq DeflectEast
DeflectionFailed:
    lda.b #$01
    rts
TryStepDeflectionEnd:
.ENDS

; North and South test West before East.
.BANK 0 SLOT 0
.ORG $5AAE
.SECTION "DeflectNorth" FORCE
DeflectNorth:
    inc.b dpTileY
    jsr.w ProbeNorthWest
    beq RedirectWest
    jsr.w ProbeNorthEast
    beq RedirectEast
    rts
DeflectNorthEnd:
.ENDS

; Back up one row then examine the two neighboring columns.
.BANK 0 SLOT 0
.ORG $5ABB
.SECTION "DeflectSouth" FORCE
DeflectSouth:
    dec.b dpTileY
    jsr.w ProbeSouthWest
    beq RedirectWest
    jsr.w ProbeSouthEast
    beq RedirectEast
    rts
DeflectSouthEnd:
.ENDS

; West and East test North before South.
.BANK 0 SLOT 0
.ORG $5AC8
.SECTION "DeflectWest" FORCE
DeflectWest:
    inc.b dpTileX
    jsr.w ProbeNorthWest
    beq RedirectNorth
    jsr.w ProbeSouthWest
    beq RedirectSouth
    rts
DeflectWestEnd:
.ENDS

; Back up one column then examine the two neighboring rows.
.BANK 0 SLOT 0
.ORG $5AD5
.SECTION "DeflectEast" FORCE
DeflectEast:
    dec.b dpTileX
    jsr.w ProbeNorthEast
    beq RedirectNorth
    jsr.w ProbeSouthEast
    beq RedirectSouth
    rts
DeflectEastEnd:
.ENDS

; Keep Z clear to take the retry path in CheckVerticalMove.
.BANK 0 SLOT 0
.ORG $5AE2
.SECTION "RedirectWest" FORCE
RedirectWest:
    lda.b #$02
    sta.w wMoveKeys
    rts
RedirectWestEnd:
.ENDS

; Supply Right to the retry path.
.BANK 0 SLOT 0
.ORG $5AE8
.SECTION "RedirectEast" FORCE
RedirectEast:
    lda.b #$01
    sta.w wMoveKeys
    rts
RedirectEastEnd:
.ENDS

; Supply Up to the horizontal retry path.
.BANK 0 SLOT 0
.ORG $5AEE
.SECTION "RedirectNorth" FORCE
RedirectNorth:
    lda.b #$08
    sta.w wMoveKeys
    rts
RedirectNorthEnd:
.ENDS

; Supply Down to the horizontal retry path.
.BANK 0 SLOT 0
.ORG $5AF4
.SECTION "RedirectSouth" FORCE
RedirectSouth:
    lda.b #$04
    sta.w wMoveKeys
    rts
RedirectSouthEnd:
.ENDS

; Check terrain one cell up and left from the adjusted coordinates.
; Restore both input bytes after reading. Zero permits deflection.
.BANK 0 SLOT 0
.ORG $5AFA
.SECTION "ProbeNorthWest" FORCE
ProbeNorthWest:
    dec.b dpTileY
    dec.b dpTileX
    jsr.w ReadTerrainCell
    inc.b dpTileY
    inc.b dpTileX
    lda.w wObjectFlags
    and.b #$30
    cmp.b #$10
    bne NorthWestLayers
    and.w wTerrain
    beq NorthWestOpen
    rts
NorthWestLayers:
    lda.w wTerrain
    and.b #$C0
    cmp.b #$C0
    beq NorthWestSolid
    lda.w wObjectFlags
    and.b #$F0
    and.w wTerrain
    beq NorthWestOpen
NorthWestSolid:
    lda.b #$01
    rts
NorthWestOpen:
    lda.b #$00
    rts
ProbeNorthWestEnd:
.ENDS

; Same layer test for the upper right.
.BANK 0 SLOT 0
.ORG $5B2D
.SECTION "ProbeNorthEast" FORCE
ProbeNorthEast:
    dec.b dpTileY
    inc.b dpTileX
    jsr.w ReadTerrainCell
    inc.b dpTileY
    dec.b dpTileX
    lda.w wObjectFlags
    and.b #$30
    cmp.b #$10
    bne NorthEastLayers
    and.w wTerrain
    beq NorthEastOpen
    rts
NorthEastLayers:
    lda.w wTerrain
    and.b #$C0
    cmp.b #$C0
    beq NorthEastSolid
    lda.w wObjectFlags
    and.b #$F0
    and.w wTerrain
    beq NorthEastOpen
NorthEastSolid:
    lda.b #$01
    rts
NorthEastOpen:
    lda.b #$00
    rts
ProbeNorthEastEnd:
.ENDS

; Same layer test for the lower left.
.BANK 0 SLOT 0
.ORG $5B60
.SECTION "ProbeSouthWest" FORCE
ProbeSouthWest:
    inc.b dpTileY
    dec.b dpTileX
    jsr.w ReadTerrainCell
    dec.b dpTileY
    inc.b dpTileX
    lda.w wObjectFlags
    and.b #$30
    cmp.b #$10
    bne SouthWestLayers
    and.w wTerrain
    beq SouthWestOpen
    rts
SouthWestLayers:
    lda.w wTerrain
    and.b #$C0
    cmp.b #$C0
    beq SouthWestSolid
    lda.w wObjectFlags
    and.b #$F0
    and.w wTerrain
    beq SouthWestOpen
SouthWestSolid:
    lda.b #$01
    rts
SouthWestOpen:
    lda.b #$00
    rts
ProbeSouthWestEnd:
.ENDS

; Same layer test for the lower right.
.BANK 0 SLOT 0
.ORG $5B93
.SECTION "ProbeSouthEast" FORCE
ProbeSouthEast:
    inc.b dpTileY
    inc.b dpTileX
    jsr.w ReadTerrainCell
    dec.b dpTileY
    dec.b dpTileX
    lda.w wObjectFlags
    and.b #$30
    cmp.b #$10
    bne SouthEastLayers
    and.w wTerrain
    beq SouthEastOpen
    rts
SouthEastLayers:
    lda.w wTerrain
    and.b #$C0
    cmp.b #$C0
    beq SouthEastSolid
    lda.w wObjectFlags
    and.b #$F0
    and.w wTerrain
    beq SouthEastOpen
SouthEastSolid:
    lda.b #$01
    rts
SouthEastOpen:
    lda.b #$00
    rts
ProbeSouthEastEnd:
.ENDS

; Hardware product Y * width plus X indexes the one-byte cell map.
; Use four times its ID for the two property words at F9:A400.
; Preserve Y and return the cell ID in A.
.BANK 0 SLOT 0
.ORG $5BC6
.SECTION "ReadTerrainCell" FORCE
ReadTerrainCell:
    lda.b dpTileY
    sta.l WRMPYA
    lda.w wMapWidth
    sta.l WRMPYB
    rep #$20
    lda.b dpTileX
    and.w #$00FF
    clc
    adc.l RDMPYL
    phy
    tay
    lda [dpTileGrid],y
    ply
    and.w #$00FF
    pha
    asl a
    asl a
    tax
    lda.l $F9A400,x
    sta.w wTerrain
    lda.l $F9A402,x
    sta.w wTerrainFlags
    pla
    sep #$20
    rts
ReadTerrainCellEnd:
.ENDS
