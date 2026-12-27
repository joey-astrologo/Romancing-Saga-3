; Isolated variant of packed movement. Extract six input bits
; and a two-bit direction and force the first animation frame.
.BANK 0 SLOT 0
.ORG $60B2
.SECTION "ReadAlternateWalk" FORCE
ReadAlternateWalk:
    jsr.w ReadActorParameter
    and.b #$3F
    sta.w wObjectInput,y
    lda [dpActorInstruction]
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    jsr.w StartDirectedWalk
    lda.w wObjectAnim,y
    bne ReadAlternateWalkAt20
    lda.w wObjectAttr,y
    and.b #$7F
    sta.w wObjectAttr,y
ReadAlternateWalkAt20:
    lda.b #$00
    sta.w wObjectAnim,y
    rts
ReadAlternateWalkEnd:
.ENDS

; Read the actor's current cell and commit terrain before
; resetting its phase. No confirmed task vector.
.BANK 0 SLOT 0
.ORG $6117
.SECTION "RefreshStationaryTerrain" FORCE
RefreshStationaryTerrain:
    rep #$20
    lda.w wObjectX,y
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileX
    rep #$20
    lda.w wObjectY,y
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileY
    jsr.w ReadTerrainCell
    jsr.w CommitObjectTerrain
    lda.w wObjectStepTicks,y
    sta.w wObjectPhase,y
    rts
RefreshStationaryTerrainEnd:
.ENDS

; Clear the dirty bit and force mode one. No proved caller.
.BANK 0 SLOT 0
.ORG $6BFE
.SECTION "SetAlternateActorMode" FORCE
SetAlternateActorMode:
    lda.w wObjectAttr,y
    and.b #$7F
    sta.w wObjectAttr,y
    lda.b #$01
    sta.w wObjectMode,y
    rts
SetAlternateActorModeEnd:
.ENDS

; LatchMovementKeys sets bit 10 and bypasses this code.
; Try right, left, down, up, then stop a run and dirty the sprite.
.BANK 0 SLOT 0
.ORG $7EC3
.SECTION "ReadUnforcedDirections" FORCE
ReadUnforcedDirections:
    lsr a
    bcs SetUnforcedEast
    lsr a
    bcs SetUnforcedWest
    lsr a
    bcs SetUnforcedSouth
    lsr a
    bcs SetUnforcedNorth
    lda.b dpRunActive
    beq ReadUnforcedDirectionsAt13
    jsr.w MarkLayerActorsDirty
ReadUnforcedDirectionsAt13:
    stz.b dpRunActive
    lda.w wObjectAnim
    inc a
    and.b #$02
    sta.w wObjectAnim
    lda.b #$01
    sta.w wObjectTimer
    lda.w wObjectAttr
    ora.b #$80
    sta.w wObjectAttr
    rts
ReadUnforcedDirectionsEnd:
.ENDS

; Use heading zero and prepare the lead actor.
.BANK 0 SLOT 0
.ORG $7F08
.SECTION "SetUnforcedNorth" FORCE
SetUnforcedNorth:
    lda.b #$00
    sta.w wObjectHeading
    ldy.w #$0000
    jsr.w PrepareObjectHeading
    jmp.w TryUnforcedStep
SetUnforcedNorthEnd:
.ENDS

; Translate the first direction bit to heading three.
.BANK 0 SLOT 0
.ORG $7F16
.SECTION "SetUnforcedEast" FORCE
SetUnforcedEast:
    lda.b #$03
    sta.w wObjectHeading
    ldy.w #$0000
    jsr.w PrepareObjectHeading
    jmp.w TryUnforcedStep
SetUnforcedEastEnd:
.ENDS

; Use heading two.
.BANK 0 SLOT 0
.ORG $7F24
.SECTION "SetUnforcedWest" FORCE
SetUnforcedWest:
    lda.b #$02
    sta.w wObjectHeading
    ldy.w #$0000
    jsr.w PrepareObjectHeading
    jmp.w TryUnforcedStep
SetUnforcedWestEnd:
.ENDS

; Use heading one.
.BANK 0 SLOT 0
.ORG $7F32
.SECTION "SetUnforcedSouth" FORCE
SetUnforcedSouth:
    lda.b #$01
    sta.w wObjectHeading
    ldy.w #$0000
    jsr.w PrepareObjectHeading
    jmp.w TryUnforcedStep
SetUnforcedSouthEnd:
.ENDS

; Bypass clears terrain and contact. Otherwise test terrain,
; probe the footprint, and forward a collision or a normal step.
.BANK 0 SLOT 0
.ORG $7F40
.SECTION "TryUnforcedStep" FORCE
TryUnforcedStep:
    lda.w wTileBypass
    beq TryUnforcedStepAt14
    rep #$20
    stz.w wNextContact
    stz.w wTerrain
    stz.w wTerrainFlags
    sep #$20
    bra BeginLeadStep
TryUnforcedStepAt14:
    ldy.w #$0000
    jsr.w TestLeadTerrain
    bne TryUnforcedStepAt2F
    jsr.w ProbeObjectStep
    bcs TryUnforcedStepAt2C
    rep #$20
    lda.b dpContactAfter
    sta.w wNextContact
    sep #$20
    bra BeginLeadStep
TryUnforcedStepAt2C:
    jmp.w TestLeadContact
TryUnforcedStepAt2F:
    jmp.w StopBlockedRun
TryUnforcedStepEnd:
.ENDS

; Cancel an active run and force a sprite refresh.
.BANK 0 SLOT 0
.ORG $7FE8
.SECTION "StopBlockedRun" FORCE
StopBlockedRun:
    lda.b dpRunActive
    beq StopBlockedRunAt11
    jsr.w MarkLayerActorsDirty
    lda.w wObjectAttr
    ora.b #$80
    sta.w wObjectAttr
    stz.b dpRunActive
StopBlockedRunAt11:
    rts
StopBlockedRunEnd:
.ENDS
