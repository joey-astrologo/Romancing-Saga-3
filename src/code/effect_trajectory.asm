; Scan participant effect bit 7. A match alternates fixed color F0 and E0
; three times with three waits per state.
.BANK 1 SLOT 0
.ORG $5CC7
.SECTION "FlashMarkedEffects" FORCE
FlashMarkedEffects:
    lda.w wBattlePacketCount
    cmp.b #$00
    bne FlashMarkedEffectsAt08
    rts
FlashMarkedEffectsAt08:
    sta.w $0D6F
    ldx.w #$0000
FlashMarkedEffectsLoop0E:
    lda.w wBattlePacketEffect,x
    bit.b #$80
    bne FlashMarkedEffectsAt1C
    inx
    dec.w $0D6F
    bne FlashMarkedEffectsLoop0E
    rts
FlashMarkedEffectsAt1C:
    stz.w wC1ColorMath
    lda.b #$21
    sta.w wC1ColorBlend
    lda.b #$03
    sta.w $0D6F
FlashMarkedEffectsLoop29:
    lda.b #$F0
    sta.w wC1FixedColor
    jsr.w WaitPresentationFrame
    jsr.w WaitPresentationFrame
    jsr.w WaitPresentationFrame
    lda.b #$E0
    sta.w wC1FixedColor
    jsr.w WaitPresentationFrame
    jsr.w WaitPresentationFrame
    jsr.w WaitPresentationFrame
    dec.w $0D6F
    bne FlashMarkedEffectsLoop29
    rts
FlashMarkedEffectsEnd:
.ENDS

; Apply a signed displacement of 31 bytes per track to Y and return X.
.BANK 1 SLOT 0
.ORG $5D12
.SECTION "LocateRelativeTrack" FORCE
LocateRelativeTrack:
    lda.w wC1Param1
    bit.b #$80
    bne LocateRelativeTrackAt20
    sta.l WRMPYA
    lda.b #$1F
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    tya
    clc
    adc.l RDMPYL
    tax
    sep #$20
    rts
LocateRelativeTrackAt20:
    lda.b #$00
    sec
    sbc.w wC1Param1
    sta.l WRMPYA
    lda.b #$1F
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    tya
    sec
    sbc.l RDMPYL
    tax
    sep #$20
    rts
LocateRelativeTrackEnd:
.ENDS

; Select party or enemy and apply X minus 0D64 plus 0D66, Y minus 0D68 plus 0D6A.
.BANK 1 SLOT 0
.ORG $5D51
.SECTION "OffsetActorPosition" FORCE
OffsetActorPosition:
    bit.b #$80
    bne OffsetActorPositionAt39
    sta.l WRMPYA
    lda.b #$13
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    phy
    rep #$20
    lda.l RDMPYL
    tay
    lda.w wC1PartyX,y
    sec
    sbc.w $0D64
    clc
    adc.w $0D66
    sta.w wC1PartyX,y
    lda.w wC1PartyY,y
    sec
    sbc.w $0D68
    clc
    adc.w $0D6A
    sta.w wC1PartyY,y
    sep #$20
    ply
    rts
OffsetActorPositionAt39:
    and.b #$7F
    sta.l WRMPYA
    lda.b #$24
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    phy
    rep #$20
    lda.l RDMPYL
    tay
    lda.w wC1EnemyX,y
    sec
    sbc.w $0D64
    clc
    adc.w $0D66
    sta.w wC1EnemyX,y
    lda.w wC1EnemyY,y
    sec
    sbc.w $0D68
    clc
    adc.w $0D6A
    sta.w wC1EnemyY,y
    sep #$20
    ply
    rts
OffsetActorPositionEnd:
.ENDS

; Return center X,Y and half height,width in 0D64..6B. Preserve X.
.BANK 1 SLOT 0
.ORG $5DC1
.SECTION "MeasureActorCenter" FORCE
MeasureActorCenter:
    bit.b #$80
    bne MeasureActorCenterAt31
    phx
    jsr.w LocatePartyImage
    ldx.w $0D64
    rep #$20
    lda.w wC1PartyX,x
    clc
    adc.w #$000C
    sta.w $0D64
    lda.w wC1PartyY,x
    clc
    adc.w #$0010
    sta.w $0D66
    lda.w #$0010
    sta.w $0D68
    lda.w #$000C
    sta.w $0D6A
    sep #$20
    plx
    rts
MeasureActorCenterAt31:
    phx
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyWidth,x
    asl a
    asl a
    asl a
    asl a
    rep #$20
    and.w #$00FF
    sta.w $0D6A
    clc
    adc.w wC1EnemyX,x
    sta.w $0D64
    lda.w wC1EnemyHeight,x
    asl a
    asl a
    asl a
    asl a
    and.w #$00FF
    sta.w $0D68
    clc
    adc.w wC1EnemyY,x
    sta.w $0D66
    sep #$20
    plx
    rts
MeasureActorCenterEnd:
.ENDS

; Test bit 7 to select party or enemy indexing.
.BANK 1 SLOT 0
.ORG $5E27
.SECTION "LocatePresentationActor" FORCE
LocatePresentationActor:
    bit.b #$80
    bne LocateEnemyImage
LocatePresentationActorEnd:
.ENDS

; Multiply slot by 19 into 0D64.
.BANK 1 SLOT 0
.ORG $5E2B
.SECTION "LocatePartyImage" FORCE
LocatePartyImage:
    sta.l WRMPYA
    lda.b #$13
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    sta.w $0D64
    sep #$20
    rts
LocatePartyImageEnd:
.ENDS

; Remove the side bit and multiply slot by 36 into 0D64.
.BANK 1 SLOT 0
.ORG $5E44
.SECTION "LocateEnemyImage" FORCE
LocateEnemyImage:
    and.b #$7F
    sta.l WRMPYA
    lda.b #$24
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    sta.w $0D64
    sep #$20
    rts
LocateEnemyImageEnd:
.ENDS

; Read cell-based origins and extents as bytes. Return X at the selected record.
.BANK 1 SLOT 0
.ORG $5E5F
.SECTION "LoadActorHome" FORCE
LoadActorHome:
    bit.b #$80
    bne LoadActorHomeAt27
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1PartyCol,x
    asl a
    asl a
    asl a
    sta.w $0D64
    lda.w wC1PartyRow,x
    asl a
    asl a
    asl a
    sta.w $0D66
    lda.b #$10
    sta.w $0D68
    lda.b #$0C
    sta.w $0D6A
    rts
LoadActorHomeAt27:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyCol,x
    asl a
    asl a
    asl a
    asl a
    sta.w $0D64
    lda.w wC1EnemyRow,x
    asl a
    asl a
    asl a
    asl a
    sta.w $0D66
    lda.w wC1EnemyWidth,x
    asl a
    asl a
    asl a
    asl a
    sta.w $0D6A
    lda.w wC1EnemyHeight,x
    asl a
    asl a
    asl a
    asl a
    sta.w $0D68
    rts
LoadActorHomeEnd:
.ENDS

; Choose endpoints, clear fractions and phase, install nine-bit positions
; and derive per-frame steps for a specified duration.
.BANK 1 SLOT 0
.ORG $5EB5
.SECTION "StartTimedTrajectory" FORCE
StartTimedTrajectory:
    jsr.w SelectTrajectoryOrigin
    jsr.w SelectTrajectoryEnd
    lda.b #$00
    sta.w wC1TrackFracX,y
    sta.w wC1TrackFracY,y
    sta.w wC1TrackXHigh,y
    sta.w wC1TrackYHigh,y
    sta.w wC1TrackPivotX,y
    sta.w $ADAB,y
    rep #$20
    lda.w wC1StartX
    and.w #$01FF
    sta.w wC1TrackX,y
    lda.w wC1StartY
    and.w #$01FF
    sta.w wC1TrackY,y
    sep #$20
    jsr.w MeasureTrajectory
    jmp.w SetTrajectoryDuration
StartTimedTrajectoryEnd:
.ENDS

; Same endpoint preparation with a distance-dependent duration.
.BANK 1 SLOT 0
.ORG $5EEB
.SECTION "StartScaledTrajectory" FORCE
StartScaledTrajectory:
    jsr.w SelectTrajectoryOrigin
    jsr.w SelectTrajectoryEnd
    lda.b #$00
    sta.w wC1TrackFracX,y
    sta.w wC1TrackFracY,y
    sta.w wC1TrackXHigh,y
    sta.w wC1TrackYHigh,y
    sta.w wC1TrackPivotX,y
    sta.w $ADAB,y
    rep #$20
    lda.w wC1StartX
    and.w #$01FF
    sta.w wC1TrackX,y
    lda.w wC1StartY
    and.w #$01FF
    sta.w wC1TrackY,y
    sep #$20
    jsr.w MeasureTrajectory
    jmp.w ScaleTrajectoryDuration
StartScaledTrajectoryEnd:
.ENDS

; Upper three bits select actor, track, target, actor base or actor right edge.
.BANK 1 SLOT 0
.ORG $5F21
.SECTION "SelectTrajectoryOrigin" FORCE
SelectTrajectoryOrigin:
    lda.w wC1Param1
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    and.b #$07
    beq SelectTrajectoryOriginAt19
    dec a
    beq SelectTrajectoryOriginAt30
    dec a
    beq SelectTrajectoryOriginAt41
    dec a
    beq SelectTrajectoryOriginAt58
    dec a
    beq SelectTrajectoryOriginAt73
    rts
SelectTrajectoryOriginAt19:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w wC1StartX
    lda.w $0D66
    sta.w wC1StartY
    sep #$20
    rts
SelectTrajectoryOriginAt30:
    rep #$20
    lda.w wC1TrackX,y
    sta.w wC1StartX
    lda.w wC1TrackY,y
    sta.w wC1StartY
    sep #$20
    rts
SelectTrajectoryOriginAt41:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w wC1StartX
    lda.w $0D66
    sta.w wC1StartY
    sep #$20
    rts
SelectTrajectoryOriginAt58:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w wC1StartX
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w wC1StartY
    sep #$20
    rts
SelectTrajectoryOriginAt73:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    sta.w wC1StartX
    lda.w $0D66
    sta.w wC1StartY
    sep #$20
    rts
SelectTrajectoryOriginEnd:
.ENDS

; Low five bits index the decrement cascade. Value 31 leaves the endpoint intact.
.BANK 1 SLOT 0
.ORG $5FAF
.SECTION "SelectTrajectoryEnd" FORCE
SelectTrajectoryEnd:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    lda.w wC1Param1
    and.b #$1F
    bne SelectTrajectoryEndAt10
    jmp.w AimAtCenter
SelectTrajectoryEndAt10:
    dec a
    bne SelectTrajectoryEndAt16
    jmp.w AimAtFeet
SelectTrajectoryEndAt16:
    dec a
    bne SelectTrajectoryEndAt1C
    jmp.w AimAtRightEdge
SelectTrajectoryEndAt1C:
    dec a
    bne SelectTrajectoryEndAt22
    jmp.w AimAtTrack
SelectTrajectoryEndAt22:
    dec a
    bne SelectTrajectoryEndAt28
    jmp.w AimNearCenter
SelectTrajectoryEndAt28:
    dec a
    bne SelectTrajectoryEndAt2E
    jmp.w AimAtLowerLeft
SelectTrajectoryEndAt2E:
    dec a
    bne SelectTrajectoryEndAt34
    jmp.w AimAtUpperRight
SelectTrajectoryEndAt34:
    dec a
    bne SelectTrajectoryEndAt3A
    jmp.w AimPastCenter
SelectTrajectoryEndAt3A:
    dec a
    bne SelectTrajectoryEndAt40
    jmp.w AimAtActorHome
SelectTrajectoryEndAt40:
    dec a
    bne SelectTrajectoryEndAt46
    jmp.w AimAboveTarget
SelectTrajectoryEndAt46:
    dec a
    bne SelectTrajectoryEndAt4C
    jmp.w AimBeyondRight
SelectTrajectoryEndAt4C:
    dec a
    bne SelectTrajectoryEndAt52
    jmp.w AimNearLowerRight
SelectTrajectoryEndAt52:
    dec a
    bne SelectTrajectoryEndAt58
    jmp.w AimAtTargetHome
SelectTrajectoryEndAt58:
    dec a
    bne SelectTrajectoryEndAt5E
    jmp.w AimAtLeftEdge
SelectTrajectoryEndAt5E:
    dec a
    bne SelectTrajectoryEndAt64
    jmp.w AimAcrossActors
SelectTrajectoryEndAt64:
    dec a
    bne SelectTrajectoryEndAt6A
    jmp.w AimOutsideCorner
SelectTrajectoryEndAt6A:
    dec a
    bne SelectTrajectoryEndAt70
    jmp.w AimAtSecondResult
SelectTrajectoryEndAt70:
    dec a
    bne SelectTrajectoryEndAt76
    jmp.w AimAtThirdResult
SelectTrajectoryEndAt76:
    dec a
    bne SelectTrajectoryEndAt7C
    jmp.w AimAtScreenEdge
SelectTrajectoryEndAt7C:
    dec a
    bne SelectTrajectoryEndAt82
    jmp.w AimAtScreenTop
SelectTrajectoryEndAt82:
    dec a
    bne SelectTrajectoryEndAt88
    jmp.w AimAtScreenBottom
SelectTrajectoryEndAt88:
    dec a
    bne SelectTrajectoryEndAt8E
    jmp.w AimAtUpperApproach
SelectTrajectoryEndAt8E:
    dec a
    bne SelectTrajectoryEndAt94
    jmp.w AimAtLowerApproach
SelectTrajectoryEndAt94:
    dec a
    bne SelectTrajectoryEndAt9A
    jmp.w AimDownLeft
SelectTrajectoryEndAt9A:
    dec a
    bne SelectTrajectoryEndAtA0
    jmp.w AimUpLeft
SelectTrajectoryEndAtA0:
    dec a
    bne SelectTrajectoryEndAtA6
    jmp.w AimFarRight
SelectTrajectoryEndAtA6:
    dec a
    bne SelectTrajectoryEndAtAC
    jmp.w AimFarLeft
SelectTrajectoryEndAtAC:
    dec a
    bne SelectTrajectoryEndAtB2
    jmp.w AimBelowCenter
SelectTrajectoryEndAtB2:
    dec a
    bne SelectTrajectoryEndAtB8
    jmp.w AimBesideTarget
SelectTrajectoryEndAtB8:
    dec a
    bne SelectTrajectoryEndAtBE
    jmp.w AimAtLeadingCorner
SelectTrajectoryEndAtBE:
    dec a
    bne SelectTrajectoryEndAtC4
    jmp.w AimBeforeHome
SelectTrajectoryEndAtC4:
    rts
SelectTrajectoryEndEnd:
.ENDS

; Copy the measured center.
.BANK 1 SLOT 0
.ORG $6074
.SECTION "AimAtCenter" FORCE
AimAtCenter:
    rep #$20
    lda.w $0D64
    sta.w wC1EndX
    lda.w $0D66
    sta.w wC1EndY
    sep #$20
    rts
AimAtCenterEnd:
.ENDS

; Add half height to Y.
.BANK 1 SLOT 0
.ORG $6085
.SECTION "AimAtFeet" FORCE
AimAtFeet:
    rep #$20
    lda.w $0D64
    sta.w wC1EndX
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w wC1EndY
    sep #$20
    rts
AimAtFeetEnd:
.ENDS

; Add half width to X.
.BANK 1 SLOT 0
.ORG $609A
.SECTION "AimAtRightEdge" FORCE
AimAtRightEdge:
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    sta.w wC1EndX
    lda.w $0D66
    sta.w wC1EndY
    sep #$20
    rts
AimAtRightEdgeEnd:
.ENDS

; Use the track's integer position.
.BANK 1 SLOT 0
.ORG $60AF
.SECTION "AimAtTrack" FORCE
AimAtTrack:
    rep #$20
    lda.w wC1TrackX,y
    sta.w wC1EndX
    lda.w wC1TrackY,y
    sta.w wC1EndY
    sep #$20
    rts
AimAtTrackEnd:
.ENDS

; Add four pixels to X.
.BANK 1 SLOT 0
.ORG $60C0
.SECTION "AimNearCenter" FORCE
AimNearCenter:
    rep #$20
    lda.w $0D64
    inc a
    inc a
    inc a
    inc a
    sta.w wC1EndX
    lda.w $0D66
    sta.w wC1EndY
    sep #$20
    rts
AimNearCenterEnd:
.ENDS

; Subtract half width and add half height.
.BANK 1 SLOT 0
.ORG $60D5
.SECTION "AimAtLowerLeft" FORCE
AimAtLowerLeft:
    rep #$20
    lda.w $0D64
    sec
    sbc.w $0D6A
    sta.w wC1EndX
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w wC1EndY
    sep #$20
    rts
AimAtLowerLeftEnd:
.ENDS

; Add half width and subtract half height.
.BANK 1 SLOT 0
.ORG $60EE
.SECTION "AimAtUpperRight" FORCE
AimAtUpperRight:
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    sta.w wC1EndX
    lda.w $0D66
    sec
    sbc.w $0D68
    sta.w wC1EndY
    sep #$20
    rts
AimAtUpperRightEnd:
.ENDS

; Add half height plus 16 to X.
.BANK 1 SLOT 0
.ORG $6107
.SECTION "AimPastCenter" FORCE
AimPastCenter:
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D68
    clc
    adc.w #$0010
    sta.w wC1EndX
    lda.w $0D66
    sta.w wC1EndY
    sep #$20
    rts
AimPastCenterEnd:
.ENDS

; Use the actor's cell-based center modulo 256.
.BANK 1 SLOT 0
.ORG $6120
.SECTION "AimAtActorHome" FORCE
AimAtActorHome:
    lda.w wC1TrackActor,y
AimAtActorHomeLoop03:
    jsr.w LoadActorHome
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    and.w #$00FF
    sta.w wC1EndX
    lda.w $0D66
    clc
    adc.w $0D68
    and.w #$00FF
    sta.w wC1EndY
    sep #$20
    rts
AimAtActorHomeEnd:
.ENDS

; Add 24 to X and subtract half height.
.BANK 1 SLOT 0
.ORG $6145
.SECTION "AimAboveTarget" FORCE
AimAboveTarget:
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0018
    sta.w wC1EndX
    lda.w $0D66
    sec
    sbc.w $0D68
    sta.w wC1EndY
    sep #$20
    rts
AimAboveTargetEnd:
.ENDS

; Add half width plus 24 to X and subtract six from Y.
.BANK 1 SLOT 0
.ORG $615E
.SECTION "AimBeyondRight" FORCE
AimBeyondRight:
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    clc
    adc.w #$0018
    sta.w wC1EndX
    lda.w $0D66
    sec
    sbc.w #$0006
    sta.w wC1EndY
    sep #$20
    rts
AimBeyondRightEnd:
.ENDS

; Bias the lower right corner upward sixteen pixels.
.BANK 1 SLOT 0
.ORG $617B
.SECTION "AimNearLowerRight" FORCE
AimNearLowerRight:
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    sta.w wC1EndX
    lda.w $0D66
    clc
    adc.w $0D68
    sec
    sbc.w #$0010
    sta.w wC1EndY
    sep #$20
    rts
AimNearLowerRightEnd:
.ENDS

; Use the target ID with the home placement path.
.BANK 1 SLOT 0
.ORG $6198
.SECTION "AimAtTargetHome" FORCE
AimAtTargetHome:
    lda.w wC1TrackTarget,y
    bra AimAtActorHomeLoop03
AimAtTargetHomeEnd:
.ENDS

; Subtract half width from X.
.BANK 1 SLOT 0
.ORG $619D
.SECTION "AimAtLeftEdge" FORCE
AimAtLeftEdge:
    rep #$20
    lda.w $0D64
    sec
    sbc.w $0D6A
    sta.w wC1EndX
    lda.w $0D66
    sta.w wC1EndY
    sep #$20
    rts
AimAtLeftEdgeEnd:
.ENDS

; Combine target Y with actor X plus target half width.
.BANK 1 SLOT 0
.ORG $61B2
.SECTION "AimAcrossActors" FORCE
AimAcrossActors:
    rep #$20
    lda.w $0D66
    sta.w wC1EndY
    lda.w $0D6A
    sta.w wC1EndX
    sep #$20
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    clc
    adc.w wC1EndX
    sta.w wC1EndX
    sep #$20
    rts
AimAcrossActorsEnd:
.ENDS

; Bias the upper right corner by (+16,-32).
.BANK 1 SLOT 0
.ORG $61D7
.SECTION "AimOutsideCorner" FORCE
AimOutsideCorner:
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    clc
    adc.w #$0010
    sta.w wC1EndX
    lda.w $0D66
    sec
    sbc.w $0D68
    sec
    sbc.w #$0020
    sta.w wC1EndY
    sep #$20
    rts
AimOutsideCornerEnd:
.ENDS

; Use the second result's target center.
.BANK 1 SLOT 0
.ORG $61F8
.SECTION "AimAtSecondResult" FORCE
AimAtSecondResult:
    lda.w $0F2B
    jsr.w MeasureActorCenter
    jmp.w AimAtCenter
AimAtSecondResultEnd:
.ENDS

; Use the third result's target center.
.BANK 1 SLOT 0
.ORG $6201
.SECTION "AimAtThirdResult" FORCE
AimAtThirdResult:
    lda.w $0F39
    jsr.w MeasureActorCenter
    jmp.w AimAtCenter
AimAtThirdResultEnd:
.ENDS

; Select X=0 for enemies and 255 for party.
.BANK 1 SLOT 0
.ORG $620A
.SECTION "AimAtScreenEdge" FORCE
AimAtScreenEdge:
    rep #$20
    lda.w $0D66
    sta.w wC1EndY
    stz.w wC1EndX
    sep #$20
    lda.w wC1TrackTarget,y
    bit.b #$80
    beq AimAtScreenEdgeAt15
    rts
AimAtScreenEdgeAt15:
    rep #$20
    lda.w #$00FF
    sta.w wC1EndX
    sep #$20
    rts
AimAtScreenEdgeEnd:
.ENDS

; Fix coordinates at (64,0).
.BANK 1 SLOT 0
.ORG $622A
.SECTION "AimAtScreenTop" FORCE
AimAtScreenTop:
    rep #$20
    lda.w #$0040
    sta.w wC1EndX
    stz.w wC1EndY
    sep #$20
    rts
AimAtScreenTopEnd:
.ENDS

; Fix coordinates at (64,255).
.BANK 1 SLOT 0
.ORG $6238
.SECTION "AimAtScreenBottom" FORCE
AimAtScreenBottom:
    rep #$20
    lda.w #$0040
    sta.w wC1EndX
    lda.w #$00FF
    sta.w wC1EndY
    sep #$20
    rts
AimAtScreenBottomEnd:
.ENDS

; Party uses (-32,-24), enemies use half width on both axes.
.BANK 1 SLOT 0
.ORG $6249
.SECTION "AimAtUpperApproach" FORCE
AimAtUpperApproach:
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne AimAtUpperApproachAt20
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0020
    sta.w wC1EndX
    lda.w $0D66
    sec
    sbc.w #$0018
    sta.w wC1EndY
    sep #$20
    rts
AimAtUpperApproachAt20:
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    sta.w wC1EndX
    lda.w $0D66
    sec
    sbc.w $0D6A
    sta.w wC1EndY
    sep #$20
    rts
AimAtUpperApproachEnd:
.ENDS

; Party uses (-32,+24), enemies use half width on both axes.
.BANK 1 SLOT 0
.ORG $6282
.SECTION "AimAtLowerApproach" FORCE
AimAtLowerApproach:
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne AimAtLowerApproachAt20
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0020
    sta.w wC1EndX
    lda.w $0D66
    clc
    adc.w #$0018
    sta.w wC1EndY
    sep #$20
    rts
AimAtLowerApproachAt20:
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    sta.w wC1EndX
    lda.w $0D66
    clc
    adc.w $0D6A
    sta.w wC1EndY
    sep #$20
    rts
AimAtLowerApproachEnd:
.ENDS

; Use half width for both displacements.
.BANK 1 SLOT 0
.ORG $62BB
.SECTION "AimDownLeft" FORCE
AimDownLeft:
    rep #$20
    lda.w $0D64
    sec
    sbc.w $0D6A
    sta.w wC1EndX
    lda.w $0D66
    clc
    adc.w $0D6A
    sta.w wC1EndY
    sep #$20
    rts
AimDownLeftEnd:
.ENDS

; Use negative half width for both displacements.
.BANK 1 SLOT 0
.ORG $62D4
.SECTION "AimUpLeft" FORCE
AimUpLeft:
    rep #$20
    lda.w $0D64
    sec
    sbc.w $0D6A
    sta.w wC1EndX
    lda.w $0D66
    sec
    sbc.w $0D6A
    sta.w wC1EndY
    sep #$20
    rts
AimUpLeftEnd:
.ENDS

; Set displacement to (+55,-32).
.BANK 1 SLOT 0
.ORG $62ED
.SECTION "AimFarRight" FORCE
AimFarRight:
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0037
    sta.w wC1EndX
    lda.w $0D66
    sec
    sbc.w #$0020
    sta.w wC1EndY
    sep #$20
    rts
AimFarRightEnd:
.ENDS

; Set displacement to (-55,-32).
.BANK 1 SLOT 0
.ORG $6306
.SECTION "AimFarLeft" FORCE
AimFarLeft:
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0037
    sta.w wC1EndX
    lda.w $0D66
    sec
    sbc.w #$0020
    sta.w wC1EndY
    sep #$20
    rts
AimFarLeftEnd:
.ENDS

; Add 64 pixels to Y.
.BANK 1 SLOT 0
.ORG $631F
.SECTION "AimBelowCenter" FORCE
AimBelowCenter:
    rep #$20
    lda.w $0D64
    sta.w wC1EndX
    lda.w $0D66
    clc
    adc.w #$0040
    sta.w wC1EndY
    sep #$20
    rts
AimBelowCenterEnd:
.ENDS

; Offset party X by -24 or enemy X by half width.
.BANK 1 SLOT 0
.ORG $6334
.SECTION "AimBesideTarget" FORCE
AimBesideTarget:
    rep #$20
    lda.w $0D66
    sta.w wC1EndY
    sep #$20
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne AimBesideTargetAt20
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0018
    sta.w wC1EndX
    sep #$20
    rts
AimBesideTargetAt20:
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    sta.w wC1EndX
    sep #$20
    rts
AimBesideTargetEnd:
.ENDS

; Party uses (-12,-16). Special layouts select the left enemy corner.
.BANK 1 SLOT 0
.ORG $6363
.SECTION "AimAtLeadingCorner" FORCE
AimAtLeadingCorner:
    lda.w wC1TrackTarget,y
    bit.b #$80
    beq AimAtLeadingCornerAt33
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyLayout,x
    bit.b #$30
    bne AimAtLeadingCornerAt52
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    sta.w wC1EndX
    lda.w $0D66
    sec
    sbc.w $0D68
    sta.w wC1EndY
    sep #$20
    rts
AimAtLeadingCornerAt33:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$000C
    sta.w wC1EndX
    lda.w $0D66
    sec
    sbc.w #$0010
    sta.w wC1EndY
    sep #$20
    rts
AimAtLeadingCornerAt52:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sec
    sbc.w $0D6A
    sta.w wC1EndX
    lda.w $0D66
    sec
    sbc.w $0D68
    sta.w wC1EndY
    sep #$20
    rts
AimAtLeadingCornerEnd:
.ENDS

; Subtract 64 from the home center X.
.BANK 1 SLOT 0
.ORG $63D4
.SECTION "AimBeforeHome" FORCE
AimBeforeHome:
    jsr.w AimAtActorHome
    rep #$20
    lda.w wC1EndX
    sec
    sbc.w #$0040
    sta.w wC1EndX
    sep #$20
    rts
AimBeforeHomeEnd:
.ENDS

; Bias both endpoints by 256, compute absolute distances and clear
; direction bits 0 and 1 on positive motion.
.BANK 1 SLOT 0
.ORG $63E6
.SECTION "MeasureTrajectory" FORCE
MeasureTrajectory:
    lda.b #$03
    sta.w wC1TrackSigns,y
    rep #$20
    lda.w wC1StartX
    clc
    adc.w #$0100
    sta.w wC1StartX
    lda.w wC1StartY
    clc
    adc.w #$0100
    sta.w wC1StartY
    lda.w wC1EndX
    clc
    adc.w #$0100
    sta.w wC1EndX
    lda.w wC1EndY
    clc
    adc.w #$0100
    sta.w wC1EndY
    lda.w wC1StartX
    sec
    sbc.w wC1EndX
    bcs MeasureTrajectoryAt48
    lda.w wC1TrackSigns,y
    and.w #$FFFE
    sta.w wC1TrackSigns,y
    lda.w wC1EndX
    sec
    sbc.w wC1StartX
MeasureTrajectoryAt48:
    sta.w $0D64
    lda.w wC1StartY
    sec
    sbc.w wC1EndY
    bcs MeasureTrajectoryAt64
    lda.w wC1TrackSigns,y
    and.w #$FFFD
    sta.w wC1TrackSigns,y
    lda.w wC1EndY
    sec
    sbc.w wC1StartY
MeasureTrajectoryAt64:
    sta.w $0D66
    sep #$20
    rts
MeasureTrajectoryEnd:
.ENDS

; Set the second counter and step divisor from parameter two.
.BANK 1 SLOT 0
.ORG $6450
.SECTION "SetTrajectoryDuration" FORCE
SetTrajectoryDuration:
    lda.w wC1Param2
    sta.w wC1TrackLoopCount,y
    sta.w $0D6F
SetTrajectoryDurationEnd:
.ENDS

; For each axis divide distance, then divide remainder times 256
; to obtain the fractional byte. Use 512 divided by duration as the arc step.
.BANK 1 SLOT 0
.ORG $6459
.SECTION "DivideTrajectory" FORCE
DivideTrajectory:
    rep #$20
    lda.w $0D64
    sta.l WRDIVL
    sep #$20
    lda.w $0D6F
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    lda.b #$00
    sta.w wC1TrackStepX,y
    lda.l $004214
    sta.w $ADB2,y
    lda.l RDMPYL
    sta.l WRDIVH
    lda.b #$00
    sta.l WRDIVL
    lda.w $0D6F
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l $004214
    clc
    adc.w wC1TrackStepX,y
    sta.w wC1TrackStepX,y
    lda.w $0D66
    sta.l WRDIVL
    sep #$20
    lda.w $0D6F
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    lda.b #$00
    sta.w wC1TrackStepY,y
    lda.l $004214
    sta.w $ADB4,y
    lda.l RDMPYL
    sta.l WRDIVH
    lda.b #$00
    sta.l WRDIVL
    lda.w $0D6F
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l $004214
    clc
    adc.w wC1TrackStepY,y
    sta.w wC1TrackStepY,y
    lda.w #$0200
    sta.l WRDIVL
    sep #$20
    lda.w $0D6F
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l $004214
    sta.w wC1TrackPivotY,y
    sep #$20
    rts
DivideTrajectoryEnd:
.ENDS

; Divide the greater distance by low five bits plus one, then by upper
; three bits plus one. Use the latter divisor and a count of one on fallback.
.BANK 1 SLOT 0
.ORG $650B
.SECTION "ScaleTrajectoryDuration" FORCE
ScaleTrajectoryDuration:
    rep #$20
    lda.w $0D64
    cmp.w $0D66
    bcs ScaleTrajectoryDurationAt0D
    lda.w $0D66
ScaleTrajectoryDurationAt0D:
    sta.l WRDIVL
    sep #$20
    lda.w wC1Param2
    pha
    and.b #$1F
    inc a
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l $004214
    sta.l WRDIVL
    sta.w $0D68
    sep #$20
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    sta.w $0D6A
    lda.w $0D68
    sec
    sbc.l RDMPYL
    cmp.b #$00
    beq ScaleTrajectoryDurationAt5D
    sta.w $0D6F
    lda.l $004214
    sta.w wC1TrackLoopCount,y
    jmp.w DivideTrajectory
ScaleTrajectoryDurationAt5D:
    lda.w $0D6A
    sta.w $0D6F
    lda.b #$01
    sta.w wC1TrackLoopCount,y
    jmp.w DivideTrajectory
ScaleTrajectoryDurationEnd:
.ENDS

; AA. Upper six bits index the first word directory.
.BANK 1 SLOT 0
.ORG $6576
.SECTION "SelectEffectGroupA" FORCE
SelectEffectGroupA:
    rep #$20
    lda.w wC1Param1
    and.w #$00FC
    lsr a
    tax
    lda.l EffectDirectoryA,x
    bra DispatchEffectMethod
SelectEffectGroupAEnd:
.ENDS

; AB. Upper six bits index the second word directory.
.BANK 1 SLOT 0
.ORG $6586
.SECTION "SelectEffectGroupB" FORCE
SelectEffectGroupB:
    rep #$20
    lda.w wC1Param1
    and.w #$00FC
    lsr a
    tax
    lda.l EffectDirectoryB,x
SelectEffectGroupBEnd:
.ENDS

; Add twice the low two bits to the selected C1 offset. Resolve the
; method word and tail dispatch through the same bank-zero slot.
.BANK 1 SLOT 0
.ORG $6594
.SECTION "DispatchEffectMethod" FORCE
DispatchEffectMethod:
    sta.w $0D64
    lda.w wC1Param1
    and.w #$0003
    asl a
    clc
    adc.w $0D64
    tax
    lda.l $C10000,x
    sta.w wC1Handler
    sep #$20
    jmp (wC1Handler)
DispatchEffectMethodEnd:
.ENDS
