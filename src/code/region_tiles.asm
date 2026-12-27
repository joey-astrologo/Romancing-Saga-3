; Reuse D9 graphics after the first region. Reload layers on every visit.
.BANK 3 SLOT 0
.ORG $35EA
.SECTION "LoadRegionView" FORCE
LoadRegionView:
    stz.b $ED
    stz.b regionCount
    lda.b armyOptions
    bit.b #$80
    beq LoadRegionViewAt0D
    jmp.w LoadRegionPage
LoadRegionViewAt0D:
    rep #$20
    lda.w #$0000
    sta.l A1TL0
    lda.w #$2000
    sta.l DASL0
    lda.w #$0000
    sta.l VMADDL
    sep #$20
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$D9
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    ldx.w #$1000
    stx.b $2C
    ldx.w #$6D00
    stx.b captionSource
    lda.b #$D9
    sta.b captionSourceBank
    ldx.w #$9959
    jsr.w LoadArmyFourPlanes
    rep #$20
    lda.w #$2000
    sta.l A1TL0
    lda.w #$4000
    sta.l DASL0
    lda.w #$4000
    sta.l VMADDL
    sep #$20
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$D9
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rep #$20
    lda.w #$6000
    sta.l A1TL0
    lda.w #$0A00
    sta.l DASL0
    lda.w #$6000
    sta.l VMADDL
    sep #$20
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$D9
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
LoadRegionViewEnd:
.ENDS

; F9:0080 maps request ID to page and point. Save twice the page
; across expansion and copy 28 by 24 cells starting at row and column two.
.BANK 3 SLOT 0
.ORG $369E
.SECTION "LoadRegionPage" FORCE
LoadRegionPage:
    lda.b #$00
    xba
    lda.b armyRegion
    rep #$20
    asl a
    tax
    sep #$20
    lda.l $F90080,x
    sta.b armyOrigin
    lda.l $F90081,x
    sta.b regionTarget
    lda.b #$00
    xba
    lda.b armyOrigin
    rep #$20
    asl a
    tax
    phx
    lda.l $F90000,x
    sta.b captionSource
    sep #$20
    lda.b #$F9
    sta.b captionSourceBank
    ldx.w #$5265
    jsr.w DecodeArmyTwoPlanes
    rep #$20
    lda.w #$4265
    sta.b captionSource
    stz.b $2E
    lda.w #$0800
    sta.b $30
    sep #$20
    lda.b #$7F
    sta.b captionSourceBank
    jsr.w FillArmyWords
    rep #$20
    lda.w #$0018
    sta.b $2C
    ldx.w #$0000
    ldy.w #$0084
LoadRegionPageLoop57:
    lda.w #$001C
    sta.b $2E
CopyRegionCell:
    lda.w wRegionTiles,x
    sta.w wRegionMap,y
    lda.w wRegionLabels,x
    sta.w wRegionOverlay,y
    inx
    inx
    iny
    iny
    dec.b $2E
    bne CopyRegionCell
    txa
    clc
    adc.w #$0008
    tax
    tya
    clc
    adc.w #$0008
    tay
    dec.b $2C
    bne LoadRegionPageLoop57
    lda.w #$4265
    sta.l A1TL0
    lda.w #$1000
    sta.l DASL0
    lda.w #$7400
    sta.l VMADDL
    sep #$20
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$7F
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    ldx.w #$0000
LoadRegionPageEnd:
.ENDS

; Clear 0800 bytes of tilemap and VRAM. Substitute tile 3006
; for transparent cells in the expanded D9:6C00 overlay.
.BANK 3 SLOT 0
.ORG $3750
.SECTION "ResetRegionOverlay" FORCE
ResetRegionOverlay:
    rep #$20
    lda.w #$7C00
    sta.l VMADDL
    sep #$20
ResetRegionOverlayLoop0B:
    stz.w wRegionTiles,x
    stz.w $5266,x
    lda.b #$00
    sta.l VMDATAL
    sta.l VMDATAH
    inx
    inx
    cpx.w #$0800
    bcc ResetRegionOverlayLoop0B
    ldx.w #$6C00
    stx.b captionSource
    lda.b #$D9
    sta.b captionSourceBank
    ldx.w #$5A65
    jsr.w DecodeArmyTwoPlanes
    rep #$20
    ldx.w #$0000
ResetRegionOverlayLoop36:
    lda.w wRegionLabels,x
    ora.w #$2000
    cmp.w #$2000
    bne ResetRegionOverlayAt44
    lda.w #$3006
ResetRegionOverlayAt44:
    sta.w wRegionLabels,x
    inx
    inx
    cpx.w #$0800
    bcc ResetRegionOverlayLoop36
    sep #$20
    plx
    jsr.w ExpandRegionPoints
ResetRegionOverlayEnd:
.ENDS

; Copy D9 colors with a 192-byte selection from F9:0300.
; Keep the WRAM mirror in sync and force backdrop color zero.
.BANK 3 SLOT 0
.ORG $37A4
.SECTION "LoadRegionColors" FORCE
LoadRegionColors:
    lda.b #$00
    sta.l CGADD
    ldx.w #$0000
LoadRegionColorsLoop09:
    lda.l $D96A00,x
    sta.l CGDATA
    sta.w wCaptionPalette,x
    inx
    lda.l $D96A00,x
    sta.l CGDATA
    sta.w wCaptionPalette,x
    inx
    cpx.w #$0040
    bne LoadRegionColorsLoop09
    txy
    lda.b regionColors
    sta.b armyFactor
    lda.b #$C0
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
LoadRegionColorsLoop34:
    lda.l $F90300,x
    sta.l CGDATA
    sta.w wCaptionPalette,y
    inx
    iny
    lda.l $F90300,x
    sta.l CGDATA
    sta.w wCaptionPalette,y
    inx
    iny
    cpy.w #$0100
    bne LoadRegionColorsLoop34
    tyx
LoadRegionColorsLoop54:
    lda.l $D96A00,x
    sta.l CGDATA
    sta.w wCaptionPalette,x
    inx
    lda.l $D96A00,x
    sta.l CGDATA
    sta.w wCaptionPalette,x
    inx
    cpx.w #$0200
    bne LoadRegionColorsLoop54
    lda.b #$00
    sta.l CGADD
    lda.b #$00
    sta.l CGDATA
    sta.l CGDATA
    sta.w wCaptionPalette
    sta.w $35FE
    inc.b captionPaletteDirty
LoadRegionColorsEnd:
.ENDS

; Option 40 uses a quarter of the dimensions as inset.
; For ordinary links put the marker on the opposite edge.
.BANK 3 SLOT 0
.ORG $382D
.SECTION "PositionRegionCursor" FORCE
PositionRegionCursor:
    lda.b #$40
    bit.b armyOptions
    beq PositionRegionCursorAt33
    lda.b #$40
    trb.b armyOptions
    lda.b regionTarget
    cmp.b regionCount
    bcs PositionRegionCursorAt39
    sta.b armyFactor
    lda.b #$0B
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    lda.w wRegionWidth,x
    lsr a
    lsr a
    clc
    adc.w wRegionX,x
    sta.b regionX
    lda.w wRegionHeight,x
    lsr a
    lsr a
    clc
    adc.w wRegionY,x
    sta.b regionY
    bra PositionRegionCursorAt67
PositionRegionCursorAt33:
    lda.b #$80
    bit.b armyOptions
    bne PositionRegionCursorAt45
PositionRegionCursorAt39:
    ldx.w #$0078
    stx.b regionX
    ldx.w #$0068
    stx.b regionY
    bra PositionRegionCursorAt67
PositionRegionCursorAt45:
    lda.b armyRegionEdge
    cmp.b #$02
    beq PositionRegionCursorAt53
    bcs PositionRegionCursorAt59
    lda.b #$C0
    sta.b regionY
    bra PositionRegionCursorAt67
PositionRegionCursorAt53:
    lda.b #$00
    sta.b regionY
    bra PositionRegionCursorAt67
PositionRegionCursorAt59:
    cmp.b #$03
    beq PositionRegionCursorAt63
    lda.b #$10
    sta.b regionX
    bra PositionRegionCursorAt67
PositionRegionCursorAt63:
    lda.b #$F0
    sta.b regionX
PositionRegionCursorAt67:
    lda.b armyOptions
    bit.b #$10
    beq PositionRegionCursorAt79
    lda.l wStrategyEvent
    cmp.b regionCount
    bcc PositionRegionCursorAt77
    lda.b #$00
PositionRegionCursorAt77:
    sta.b regionTarget
PositionRegionCursorAt79:
    rts
PositionRegionCursorEnd:
.ENDS

; Read a palette number and rows of twelve bytes up to FF.
; Build 11-byte records. Disabled points retain stale icon fields.
.BANK 3 SLOT 0
.ORG $38A7
.SECTION "ExpandRegionPoints" FORCE
ExpandRegionPoints:
    rep #$20
    lda.l $F90040,x
    tax
    ldy.w #$0000
    sep #$20
    lda.l $F90000,x
    sta.b regionColors
    inx
    stz.b regionCount
ReadRegionPoint:
    lda.l $F90000,x
    cmp.b #$FF
    bne ExpandRegionPointsAt20
    jmp.w AdvanceRegionPointAt15
ExpandRegionPointsAt20:
    lda.l $F90001,x
    sta.w wRegionName,y
    lda.l $F90002,x
    sta.w wRegionCommand,y
    lda.l $F90003,x
    sta.w wRegionArgument,y
    lda.l $F90004,x
    and.b #$0F
    asl a
    asl a
    asl a
    sta.w wRegionWidth,y
    lda.l $F90004,x
    and.b #$F0
    lsr a
    sta.w wRegionHeight,y
    lda.l $F90006,x
    sta.w wRegionX,y
    lda.l $F90007,x
    sta.w wRegionY,y
    phx
    lda.b #$00
    sta.w wRegionActive,y
    lda.l $F90000,x
    jsr.w FindArmyByteBit
    ldx.b $2E
    lda.l wRegionReveal,x
    plx
    bit.b $2C
    bne PlaceRegionSprites
    jmp.w AdvanceRegionPoint
ExpandRegionPointsEnd:
.ENDS

; Split packed attributes into two palette and size nibbles.
; Use OAM indices 0A and 2A plus the point ordinal.
.BANK 3 SLOT 0
.ORG $391B
.SECTION "PlaceRegionSprites" FORCE
PlaceRegionSprites:
    lda.b #$01
    sta.w wRegionActive,y
    lda.l $F90005,x
    sta.w wRegionAttributes,y
    and.b #$0F
    sta.b $2D
    lda.b #$00
    sta.b armyOamBits
    lda.b #$08
    trb.b $2D
    beq PlaceRegionSpritesAt1E
    lda.b #$02
    sta.b armyOamBits
PlaceRegionSpritesAt1E:
    asl.b $2D
    lda.b #$20
    clc
    adc.b $2D
    sta.b $2D
    lda.l $F90008,x
    sta.b $2C
    lda.l $F90005,x
    and.b #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b $2F
    lda.b #$00
    sta.b $32
    lda.b #$08
    trb.b $2F
    beq PlaceRegionSpritesAt47
    lda.b #$02
    sta.b $32
PlaceRegionSpritesAt47:
    asl.b $2F
    lda.b #$20
    clc
    adc.b $2F
    sta.b $2F
    lda.l $F9000B,x
    sta.b $2E
    lda.l $F90009,x
    clc
    adc.w wRegionX,y
    sta.b $30
    lda.l $F9000A,x
    clc
    adc.w wRegionY,y
    sta.b $31
    phx
    lda.b #$00
    xba
    lda.b regionCount
    clc
    adc.b #$0A
    sta.b armyOamIndex
    rep #$20
    asl a
    asl a
    tax
    lda.b $2C
    sta.w $3E27,x
    sep #$20
    lda.w wRegionX,y
    sta.w wArmyOam,x
    lda.w wRegionY,y
    sta.w $3E26,x
    jsr.w SetArmyObjectBits
    lda.b #$00
    xba
    lda.b armyOamIndex
    clc
    adc.b #$20
    sta.b armyOamIndex
    rep #$20
    asl a
    asl a
    tax
    lda.b $2E
    sta.w $3E27,x
    sta.w wRegionIcon,y
    lda.b $30
    sta.w wArmyOam,x
    sep #$20
    lda.b $32
    sta.b armyOamBits
    jsr.w SetArmyObjectBits
    plx
PlaceRegionSpritesEnd:
.ENDS

; Move to the next source row and destination slot.
.BANK 3 SLOT 0
.ORG $39D1
.SECTION "AdvanceRegionPoint" FORCE
AdvanceRegionPoint:
    rep #$20
    txa
    clc
    adc.w #$000C
    tax
    tya
    clc
    adc.w #$000B
    tay
    sep #$20
    inc.b regionCount
    jmp.w ReadRegionPoint
AdvanceRegionPointAt15:
    rts
AdvanceRegionPointEnd:
.ENDS

; Index the five entry routines with twice the incoming edge.
.BANK 3 SLOT 0
.ORG $39E7
.SECTION "EnterRegionTransition" FORCE
EnterRegionTransition:
    lda.b #$01
    trb.b armyMessageMode
    lda.b #$13
    sta.w $0022
    lda.b #$03
    sta.w $0023
    lda.b #$00
    xba
    lda.b armyRegionEdge
    asl a
    tax
    jsr (RegionEntryHandlers,x)
    rts
EnterRegionTransitionEnd:
.ENDS
