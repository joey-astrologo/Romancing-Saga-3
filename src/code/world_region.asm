; First C3 NMI installed. Select initial region, hide the
; cursor with FF, prepare the marker and optional delay.
.BANK 3 SLOT 0
.ORG $337D
.SECTION "InitializeRegionView" FORCE
InitializeRegionView:
    lda.b #$08
    tsb.b armyOptions
ResetRegionOptions:
    lda.b #$40
    tsb.b armyOptions
    stz.b armyState
    stz.b armyRegionEdge
ReloadRegion:
    jsr.w InitializeArmyScreen
    lda.b #$FF
    sta.b armyCursor
    jsr.w LoadRegionView
    jsr.w SaveCaptionColors
    jsr.w SnapshotArmyScreen
    lda.b #$00
    jsr.w PlaySecondaryCaption
    lda.b #$80
    tsb.b armyOptions
    jsr.w EnterRegionTransition
    ldx.w #$3214
    stx.w wArmyOam+2
    lda.b regionX
    sta.w wArmyOam
    lda.b regionY
    sta.w wArmyOam+1
    lda.b #$02
    sta.b armyOamBits
    stz.b armyOamIndex
    jsr.w SetArmyObjectBits
    lda.b armyOptions
    bit.b #$10
    beq SelectRegionPoint
    jsr.w FindRegionPoint
    lda.b #$5A
    jsr.w DelayStrategyFrames
InitializeRegionViewEnd:
.ENDS

; Automatic selection uses an 11-byte point record.
; Otherwise read the pad and transfer to the ordinary loop.
.BANK 3 SLOT 0
.ORG $33CC
.SECTION "SelectRegionPoint" FORCE
SelectRegionPoint:
    jsr.w WaitStrategyFrame
    lda.b armyOptions
    bit.b #$10
    beq SampleRegionInput
    jsr.w ApproachRegionPoint
    lda.b armyCursor
    cmp.b regionTarget
    beq ReadAutomaticPoint
    jmp.w DrawRegionPoints
ReadAutomaticPoint:
    lda.b #$5A
    jsr.w DelayStrategyFrames
    lda.b armyCursor
    sta.b armyFactor
    lda.b #$0B
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    jmp.w FollowRegionPoint
SampleRegionInput:
    jsr.w UpdateArmyKeys
SelectRegionPointEnd:
.ENDS

; Unconditional skip over the mode 81 path.
.BANK 3 SLOT 0
.ORG $33F9
.SECTION "SkipRegionDiagnostic" FORCE
SkipRegionDiagnostic:
    bra TestRegionMenu
SkipRegionDiagnosticEnd:
.ENDS

; No proven live entry. Preserve request, invoke 3F3E with
; mode 81 then restore and reload the region view.
.BANK 3 SLOT 0
.ORG $33FB
.SECTION "RegionDiagnostic" FORCE
RegionDiagnostic:
    lda.b #$20
    cmp.b armyKeys
    bne TestRegionMenu
    lda.l wStrategyMode
    pha
    lda.l wStrategyIndex
    pha
    lda.l wStrategyEvent
    pha
    lda.b #$81
    sta.l wStrategyMode
    jsr.w DimRegion
    jsr.w InitializeRegionDiagnostic
    jsr.w BlankStrategyDisplay
    stz.b armyOptions
    pla
    sta.l wStrategyEvent
    pla
    sta.l wStrategyIndex
    pla
    sta.l wStrategyMode
    jmp.w InstallFirstC3VBlank
RegionDiagnosticEnd:
.ENDS

; X opens C5. Reconstruct the region from the original
; request or the returned selector.
.BANK 3 SLOT 0
.ORG $3433
.SECTION "TestRegionMenu" FORCE
TestRegionMenu:
    lda.b #$40
    bit.b armyKeys
    beq TestRegionCancel
    jsr.w PlayArmyEffectTen
    jsr.w DimRegion
    jsr.w BlankStrategyDisplay
    lda.b armyOrigin
    sta.l wMapRegionReturn
    lda.b #$00
    sta.l wRosterService
    jsl.l CallMapService
    stz.b armyOptions
    lda.b #$08
    tsb.b armyOptions
    stz.b armyRegionEdge
    lda.l wMapRegionReturn
    asl a
    bcc UseSelectedRegion
    lda.l wStrategyIndex
    sta.b armyRegion
    jmp.w ResetRegionOptions
UseSelectedRegion:
    lda.l wMapRegionSelection
    sta.b armyRegion
    jmp.w ReloadRegion
TestRegionMenuEnd:
.ENDS

; B when enabled returns mode bit 40 at the origin. Other
; regions go back to the original region first.
.BANK 3 SLOT 0
.ORG $3473
.SECTION "TestRegionCancel" FORCE
TestRegionCancel:
    lda.b #$80
    bit.b armyKeyHigh
    beq TestRegionConfirm
    lda.l wMapCancelLock
    bne TestRegionConfirm
    lda.b #$02
    jsr.w PlayArmyEffect19
    lda.b #$00
    xba
    lda.l wStrategyIndex
    rep #$20
    asl a
    tax
    sep #$20
    lda.l $F90080,x
    cmp.b armyOrigin
    beq CancelAtRegionOrigin
    lda.b #$40
    tsb.b armyOptions
    lda.l wStrategyIndex
    sta.b armyRegion
    lda.b #$00
    jmp.w ChangeRegion
CancelAtRegionOrigin:
    lda.l wStrategyMode
    ora.b #$40
    sta.l wStrategyMode
    jsr.w DimRegion
    jmp.w EndRegionView
TestRegionCancelEnd:
.ENDS

; A requires a selected point and a valid action pair.
.BANK 3 SLOT 0
.ORG $34B8
.SECTION "TestRegionConfirm" FORCE
TestRegionConfirm:
    lda.b #$80
    bit.b armyKeys
    beq RefreshRegionPoints
    lda.b armyCursor
    cmp.b #$FF
    beq RefreshRegionPoints
    sta.b armyFactor
    lda.b #$0B
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    rep #$20
    lda.w wRegionCommand,x
    cmp.w #$FFFF
    bne FollowRegionPoint
TestRegionConfirmEnd:
.ENDS

; Refresh markers and call C5 service 0C.
.BANK 3 SLOT 0
.ORG $34D9
.SECTION "RefreshRegionPoints" FORCE
RefreshRegionPoints:
    sep #$20
    jsr.w MoveRegionMarker
DrawRegionPoints:
    jsr.w FindRegionPoint
    jsr.w TickSecondaryCaption
    lda.b #$0C
    sta.l wRosterService
    jsl.l CallMenuService
    jmp.w SelectRegionPoint
RefreshRegionPointsEnd:
.ENDS

; Action 16 is a region link. Classify marker coordinates
; against the four edges to choose the transition direction.
.BANK 3 SLOT 0
.ORG $34F1
.SECTION "FollowRegionPoint" FORCE
FollowRegionPoint:
    sep #$20
    jsr.w PlayArmyEffectTen
    lda.l wStrategyMode
    and.b #$BF
    sta.l wStrategyMode
    lda.w wRegionCommand,x
    cmp.b #$16
    bne ReturnRegionEvent
    lda.w wRegionArgument,x
    sta.b armyRegion
    stz.b armyCounter
    stz.b $2F
    lda.w wRegionHeight,x
    lsr a
    lsr a
    clc
    adc.w $6A66,x
    cmp.b #$B8
    bcc CheckUpperRegionEdge
    lda.b #$01
    tsb.b armyCounter
    bra TestRegionX
CheckUpperRegionEdge:
    cmp.b #$18
    beq SetUpperRegionEdge
    bcs TestRegionX
SetUpperRegionEdge:
    lda.b #$02
    tsb.b armyCounter
TestRegionX:
    lda.w wRegionWidth,x
    lsr a
    lsr a
    clc
    adc.w $6A65,x
    cmp.b #$E8
    bcc CheckLeftRegionEdge
    lda.b #$04
    tsb.b armyCounter
    bra PickRegionDirection
CheckLeftRegionEdge:
    cmp.b #$18
    beq SetLeftRegionEdge
    bcs PickRegionDirection
SetLeftRegionEdge:
    lda.b #$08
    tsb.b armyCounter
PickRegionDirection:
    lda.b armyCounter
    bit.b #$01
    beq CheckRegionUp
    lda.b #$02
    bra ChangeRegion
CheckRegionUp:
    bit.b #$02
    beq CheckRegionRight
    lda.b #$01
    bra ChangeRegion
CheckRegionRight:
    bit.b #$04
    beq UseRegionLeft
    lda.b #$04
    bra ChangeRegion
UseRegionLeft:
    lda.b #$03
ChangeRegion:
    sta.b armyRegionEdge
    jsr.w LeaveRegionTransition
    jsr.w BlankStrategyDisplay
    jmp.w ReloadRegion
FollowRegionPointEnd:
.ENDS

; Other action pairs go back to C0 as a queued word.
.BANK 3 SLOT 0
.ORG $3571
.SECTION "ReturnRegionEvent" FORCE
ReturnRegionEvent:
    sta.l wStrategyEvent
    lda.w wRegionArgument,x
    sta.l $001310
    lda.b #$00
    sta.l wMapCancelLock
    jsr.w AcceptRegionEvent
EndRegionView:
    rts
ReturnRegionEventEnd:
.ENDS
