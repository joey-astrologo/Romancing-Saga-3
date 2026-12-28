; 8F. Derive signed horizontal and vertical steps toward
; the center, keeping the magnitude and sign separate.
; Use the first argument for duration and second for height.
.BANK 3 SLOT 0
.ORG $E070
.SECTION "StartCaptionArc" FORCE
StartCaptionArc:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b armyTemp
    pha
    lda.l CaptionBank+2,x
    sta.w wCaptionActorRadius,y
    lda.b #$00
    sta.w $823F,y
    lda.b #$00
    sta.w wCaptionArcPhase,y
    lda.w $8236,y
    sta.w $8258,y
    pla
    lsr a
    sta.b armyMultiplier
    lda.b #$80
    sta.b $71
    stz.b $70
    jsr.w DivideArmyByte
    rep #$20
    lda.b $74
    sta.w wCaptionArcRate,y
    lda.w #$0000
    sta.w wCaptionActorAngle,y
    lda.w wCaptionY,y
    sta.w wCaptionBaseY,y
    stz.b armyCounter
    stz.b $30
    lda.w wCaptionCenterX,y
    sec
    sbc.w wCaptionX,y
    bcs StartCaptionArcAt57
    dec.b armyCounter
    sta.b $32
    lda.w #$0000
    sec
    sbc.b $32
StartCaptionArcAt57:
    sep #$20
    sta.b $71
    stz.b $70
    lda.b armyTemp
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyCounter
    sta.w $8242,y
    rep #$20
    lda.b $74
    sta.w wCaptionStepX,y
    lda.w wCaptionCenterY,y
    sec
    sbc.w wCaptionY,y
    bcs StartCaptionArcAt83
    dec.b $30
    sta.b $32
    lda.w #$0000
    sec
    sbc.b $32
StartCaptionArcAt83:
    sep #$20
    sta.b $71
    stz.b $70
    lda.b armyTemp
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b $30
    sta.w $8245,y
    rep #$20
    lda.b $74
    sta.w wCaptionStepY,y
    sep #$20
    rts
StartCaptionArcEnd:
.ENDS

; 90. Accumulate fractional X and baseline Y, with carry into
; the high bytes. Subtract the projected height from baseline Y.
.BANK 3 SLOT 0
.ORG $E10F
.SECTION "StepCaptionArc" FORCE
StepCaptionArc:
    tyx
    lda.w $8242,x
    rep #$20
    beq StepCaptionArcAt1A
    lda.w $8233,x
    sec
    sbc.w wCaptionStepX,x
    bcs StepCaptionArcAt2A
    sep #$20
    dec.w $8235,x
    bra StepCaptionArcAt2A
    rep #$20
StepCaptionArcAt1A:
    lda.w $8233,x
    clc
    adc.w wCaptionStepX,x
    bcc StepCaptionArcAt2A
    sep #$20
    inc.w $8235,x
    rep #$20
StepCaptionArcAt2A:
    sta.w $8233,x
    sep #$20
    lda.w $8245,x
    rep #$20
    beq StepCaptionArcAt48
    lda.w $8258,x
    sec
    sbc.w wCaptionStepY,x
    bcs StepCaptionArcAt58
    sep #$20
    dec.w $825A,x
    bra StepCaptionArcAt58
    rep #$20
StepCaptionArcAt48:
    lda.w $8258,x
    clc
    adc.w wCaptionStepY,x
    bcc StepCaptionArcAt58
    sep #$20
    inc.w $825A,x
    rep #$20
StepCaptionArcAt58:
    sta.w $8258,x
    lda.w wCaptionArcRate,x
    clc
    adc.w wCaptionArcPhase,x
    sta.w wCaptionArcPhase,x
    bcc StepCaptionArcAt6A
    inc.w $823D,x
StepCaptionArcAt6A:
    lda.w wCaptionActorAngle,x
    sta.b $96
    jsr.w AbsoluteArmyTrig
    rep #$20
    lda.b $92
    sta.b $72
    sep #$20
    lda.w wCaptionActorRadius,x
    sta.b armyFactor
    jsr.w MultiplyArmyWordByte
    rep #$20
    lda.w wCaptionBaseY,x
    sec
    sbc.b $75
    sta.w wCaptionY,x
    sep #$20
    rts
StepCaptionArcEnd:
.ENDS

; 91. Use the full byte instead of the low nibble in command 05.
.BANK 3 SLOT 0
.ORG $E19F
.SECTION "ReadCaptionOrdinal" FORCE
ReadCaptionOrdinal:
    lda.b captionActors
    sec
    sbc.b captionRemaining
    sta.w wCaptionCounter,y
    lda.b #$00
    sta.w $824C,y
    rts
ReadCaptionOrdinalEnd:
.ENDS

; 92. Raise the low five bits of 0028 to 31.
.BANK 3 SLOT 0
.ORG $E1AD
.SECTION "IncreaseCaptionFixed" FORCE
IncreaseCaptionFixed:
    lda.w $0028
    and.b #$1F
    cmp.b #$1F
    bcs IncreaseCaptionFixedAt0C
    inc.w $0028
IncreaseCaptionFixedAt0C:
    rts
IncreaseCaptionFixedEnd:
.ENDS

; 93. Lower them until zero.
.BANK 3 SLOT 0
.ORG $E1BA
.SECTION "ReduceCaptionFixed" FORCE
ReduceCaptionFixed:
    lda.w $0028
    and.b #$1F
    cmp.b #$00
    beq ReduceCaptionFixedAt0C
    dec.w $0028
ReduceCaptionFixedAt0C:
    rts
ReduceCaptionFixedEnd:
.ENDS

; 94. Set scroll to the negated position minus 0100 and
; the offsets, indexed by twice the layer number.
.BANK 3 SLOT 0
.ORG $E1C7
.SECTION "AlignCaptionLayer" FORCE
AlignCaptionLayer:
    ldx.b captionCursor
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    rep #$20
    asl a
    pha
    lda.l CaptionBank+2,x
    sta.b armyTemp
    lda.l CaptionBank+4,x
    sta.b armyCounter
    plx
    lda.w #$0000
    sec
    sbc.w wCaptionX,y
    sec
    sbc.w #$0100
    sec
    sbc.b armyTemp
    sta.w $0008,x
    lda.w #$0000
    sec
    sbc.w wCaptionY,y
    sec
    sbc.w #$0100
    sec
    sbc.b armyCounter
    sta.w $0010,x
    sep #$20
    rts
AlignCaptionLayerEnd:
.ENDS

; 94. Add the horizontal offset instead.
.BANK 3 SLOT 0
.ORG $E206
.SECTION "AlignReverseLayer" FORCE
AlignReverseLayer:
    ldx.b captionCursor
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    rep #$20
    asl a
    pha
    lda.l CaptionBank+2,x
    sta.b armyTemp
    lda.l CaptionBank+4,x
    sta.b armyCounter
    plx
    lda.w #$0000
    sec
    sbc.w wCaptionX,y
    sec
    sbc.w #$0100
    clc
    adc.b armyTemp
    sta.w $0008,x
    lda.w #$0000
    sec
    sbc.w wCaptionY,y
    sec
    sbc.w #$0100
    sec
    sbc.b armyCounter
    sta.w $0010,x
    sep #$20
    rts
AlignReverseLayerEnd:
.ENDS

; 95. Save the center in the position backup pair.
.BANK 3 SLOT 0
.ORG $E245
.SECTION "SaveCaptionCenter" FORCE
SaveCaptionCenter:
    rep #$20
    lda.w wCaptionCenterX,y
    sta.w wCaptionSavedX,y
    lda.w wCaptionCenterY,y
    sta.w wCaptionSavedY,y
    sep #$20
    rts
SaveCaptionCenterEnd:
.ENDS

; 96. Recover the center from that pair.
.BANK 3 SLOT 0
.ORG $E256
.SECTION "RestoreCaptionCenter" FORCE
RestoreCaptionCenter:
    rep #$20
    lda.w wCaptionSavedX,y
    sta.w wCaptionCenterX,y
    lda.w wCaptionSavedY,y
    sta.w wCaptionCenterY,y
    sep #$20
    rts
RestoreCaptionCenterEnd:
.ENDS

; 97. Subtract half the actor size from the center coordinates.
.BANK 3 SLOT 0
.ORG $E267
.SECTION "OffsetCaptionCenter" FORCE
OffsetCaptionCenter:
    lda.b #$08
    sta.b armyTemp
    stz.b armyParam
    lda.w wCaptionFacing,y
    bit.b #$02
    beq OffsetCaptionCenterAt11
    lda.b #$10
    sta.b armyTemp
OffsetCaptionCenterAt11:
    rep #$20
    lda.w wCaptionCenterX,y
    sec
    sbc.b armyTemp
    sta.w wCaptionCenterX,y
    lda.w wCaptionCenterY,y
    sec
    sbc.b armyTemp
    sta.w wCaptionCenterY,y
    sep #$20
    rts
OffsetCaptionCenterEnd:
.ENDS

; 98. Generate 224 three-byte entries in seven groups. Index
; 32 pairs through the scaled roll. Optionally blank the first
; 16 and last 24 rows. Program the selected HDMA channel.
.BANK 3 SLOT 0
.ORG $E28F
.SECTION "BuildCaptionLines" FORCE
BuildCaptionLines:
    ldx.b captionCursor
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    sta.b armyTemp
    lda.l CaptionBank+2,x
    sta.b armyCounter
    stz.b $2F
    lda.l CaptionBank+3,x
    sta.b $30
    lda.l CaptionBank+8,x
    sta.b $32
    rep #$20
    lda.l CaptionBank+4,x
    sta.b $34
    lda.l CaptionBank+6,x
    sta.b $36
    sep #$20
    ldy.w #$0000
    lda.b #$07
    sta.b $38
BuildCaptionLineGroup:
    lda.b #$20
    sta.b $3A
    sta.b $63
    jsr.w RollArmyScale
    rep #$20
    lda.b $63
    asl a
    clc
    adc.b $36
    tax
    sep #$20
BuildCaptionLine:
    lda.b #$00
    sta.w wCaptionLines,y
    sta.w $335F,y
    lda.b $32
    sta.b armyMultiplier
    lda.l CaptionBank,x
    sta.b $71
    sta.w $30BE,y
    stz.b $70
    jsr.w DivideArmyByte
    rep #$20
    lda.b $74
    sta.w wCaptionRates,y
    sep #$20
    lda.l CaptionBank+1,x
    sta.b $71
    sta.w $30BF,y
    stz.b $70
    jsr.w DivideArmyByte
    rep #$20
    lda.b $74
    clc
    adc.w $335E,y
    sta.w $335E,y
    sep #$20
    inx
    inx
    iny
    iny
    iny
    dec.b $3A
    bne BuildCaptionLine
    dec.b $38
    bne BuildCaptionLineGroup
    lda.b armyTemp
    cmp.b #$00
    beq BuildCaptionLinesAtD1
    lda.b #$10
    sta.b $38
    ldx.w #$0000
BuildCaptionLinesLoopA2:
    stz.w wCaptionRates,x
    rep #$20
    stz.w $30BE,x
    stz.w $335E,x
    sep #$20
    inx
    inx
    inx
    dec.b $38
    bne BuildCaptionLinesLoopA2
    lda.b #$18
    sta.b $38
    ldx.w #$029D
BuildCaptionLinesLoopBD:
    stz.w wCaptionRates,x
    rep #$20
    stz.w $30BE,x
    stz.w $335E,x
    sep #$20
    dex
    dex
    dex
    dec.b $38
    bne BuildCaptionLinesLoopBD
BuildCaptionLinesAtD1:
    ldx.b armyCounter
    lda.b #$42
    sta.l DMAP0,x
    lda.b $30
    sta.l BBAD0,x
    lda.b #$7F
    sta.l A1B0,x
    sta.l DASB0,x
    rep #$20
    lda.w #$0E78
    clc
    adc.b $34
    sta.l A1TL0,x
    ldx.b $34
    lda.w #$0ECD
    clc
    adc.b $34
    sta.w $0E79,x
    lda.w #$0FAD
    clc
    adc.b $34
    sta.w $0E7C,x
    sep #$20
    lda.b #$F0
    sta.w $0E78,x
    lda.b #$F0
    sta.w $0E7B,x
    stz.w $0E7E,x
    rts
BuildCaptionLinesEnd:
.ENDS

; 99. Subtract each three-byte rate and add the high word
; to the base for each scanline.
.BANK 3 SLOT 0
.ORG $E3A8
.SECTION "TickCaptionLines" FORCE
TickCaptionLines:
    ldx.b captionCursor
    stz.b captionSource
    rep #$20
    lda.l CaptionBank+1,x
    tay
    lda.l CaptionBank+3,x
    tax
    lda.l $7F0000,x
    sta.b armyTemp
    ldx.w #$0000
    lda.w #$00E0
    sta.b $30
SubtractCaptionRate:
    lda.w wCaptionLines,x
    sec
    sbc.w wCaptionRates,x
    sta.w wCaptionLines,x
    bcs TickCaptionLinesAt2F
    sep #$20
    dec.w $30BF,x
TickCaptionLinesAt2F:
    sep #$20
    lda.w $30BF,x
    sec
    sbc.w $335F,x
    sta.w $30BF,x
    rep #$20
    lda.w $30BE,x
    clc
    adc.b armyTemp
    sta.w $0ECD,y
    inx
    inx
    inx
    iny
    iny
    dec.b $30
    bne SubtractCaptionRate
    sep #$20
    rts
TickCaptionLinesEnd:
.ENDS

; 9A. Subtract the high word from the base on alternate rows.
.BANK 3 SLOT 0
.ORG $E3FA
.SECTION "TickAlternateLines" FORCE
TickAlternateLines:
    ldx.b captionCursor
    stz.b captionSource
    rep #$20
    lda.l CaptionBank+1,x
    tay
    lda.l CaptionBank+3,x
    tax
    lda.l $7F0000,x
    sta.b armyTemp
    ldx.w #$0000
    lda.w #$00E0
    sta.b $30
SubtractAlternateRate:
    lda.w wCaptionLines,x
    sec
    sbc.w wCaptionRates,x
    sta.w wCaptionLines,x
    bcs TickAlternateLinesAt2F
    sep #$20
    dec.w $30BF,x
TickAlternateLinesAt2F:
    sep #$20
    lda.w $30BF,x
    sec
    sbc.w $335F,x
    sta.w $30BF,x
    rep #$20
    lda.b $30
    lsr a
    bcs TickAlternateLinesAt4A
    lda.w $30BE,x
    clc
    adc.b armyTemp
    bra TickAlternateLinesAt50
TickAlternateLinesAt4A:
    lda.b armyTemp
    sec
    sbc.w $30BE,x
TickAlternateLinesAt50:
    sta.w $0ECD,y
    inx
    inx
    inx
    iny
    iny
    dec.b $30
    bne SubtractAlternateRate
    sep #$20
    rts
TickAlternateLinesEnd:
.ENDS

; 9B. Use byte 6F3B as the actor facing.
.BANK 3 SLOT 0
.ORG $E459
.SECTION "UsePartyFacing" FORCE
UsePartyFacing:
    lda.w $6F3B
    sta.w wCaptionFacing,y
    rts
UsePartyFacingEnd:
.ENDS

; 9B. Use byte 75CB instead.
.BANK 3 SLOT 0
.ORG $E460
.SECTION "UseEnemyFacing" FORCE
UseEnemyFacing:
    lda.w $75CB
    sta.w wCaptionFacing,y
    rts
UseEnemyFacingEnd:
.ENDS

; 9D. Only recover the saved vertical center.
.BANK 3 SLOT 0
.ORG $E467
.SECTION "RestoreCaptionCenterY" FORCE
RestoreCaptionCenterY:
    rep #$20
    lda.w wCaptionSavedY,y
    sta.w wCaptionCenterY,y
    sep #$20
    rts
RestoreCaptionCenterYEnd:
.ENDS

; 9E. Set the requested bits at A8.
.BANK 3 SLOT 0
.ORG $E472
.SECTION "SetCaptionViewFlags" FORCE
SetCaptionViewFlags:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    tsb.b $A8
    rts
SetCaptionViewFlagsEnd:
.ENDS

; 9F. Clear the requested bits at A8.
.BANK 3 SLOT 0
.ORG $E47B
.SECTION "ClearCaptionViewFlags" FORCE
ClearCaptionViewFlags:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    trb.b $A8
    rts
ClearCaptionViewFlagsEnd:
.ENDS

; A0. Bias coordinates A2 and A0 by 0100. Select mode two
; and start a radius of B0 at angle zero.
.BANK 3 SLOT 0
.ORG $E484
.SECTION "CenterOnArmyPoint" FORCE
CenterOnArmyPoint:
    lda.b $AF
    sta.b armyFactor
    lda.b #$0B
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    rep #$20
    lda.b $A2
    clc
    adc.w #$0100
    sta.w wCaptionCenterX,y
    lda.b $A0
    clc
    adc.w #$0100
    sta.w wCaptionCenterY,y
    lda.w #$00B0
    sta.w wCaptionActorRadius,y
    lda.w #$0000
    sta.w wCaptionActorAngle,y
    sep #$20
    lda.b #$02
    sta.w wCaptionProjection,y
    rts
CenterOnArmyPointEnd:
.ENDS

; A1. Store a word at absolute 002A plus the supplied offset.
.BANK 3 SLOT 0
.ORG $E4B9
.SECTION "SetCaptionTransform" FORCE
SetCaptionTransform:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+3,x
    pha
    lda.l CaptionBank+1,x
    tax
    pla
    sta.w $002A,x
    sep #$20
    rts
SetCaptionTransformEnd:
.ENDS

; A2. Add to the indexed word.
.BANK 3 SLOT 0
.ORG $E4CE
.SECTION "AddCaptionTransform" FORCE
AddCaptionTransform:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+3,x
    pha
    lda.l CaptionBank+1,x
    tax
    pla
    clc
    adc.w $002A,x
    sta.w $002A,x
    sep #$20
    rts
AddCaptionTransformEnd:
.ENDS

; A3. Blank, clear 4000 bytes, select an eleven-byte record,
; upload the high tile lane then the low map lane. Restore
; brightness and NMI after all rows.
.BANK 3 SLOT 0
.ORG $E4E7
.SECTION "LoadCaptionPlane" FORCE
LoadCaptionPlane:
    jsr.w BlankStrategyDisplay
    rep #$20
    lda.w #$0000
    sta.l VMADDL
    stz.b $30
    lda.w #$0330
    sta.l A1TL0
    lda.w #$4000
    sta.l DASL0
    sep #$20
    lda.b #$09
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$00
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b $AF
    sta.b armyFactor
    lda.b #$0B
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    lda.w $6A6F,x
    bit.b #$80
    beq LoadCaptionPlaneAt52
    lda.b #$10
    sta.w $0032
    sta.w $0034
LoadCaptionPlaneAt52:
    lda.w $6A65,x
    sta.w $0008
    stz.w $0009
    lda.w $6A66,x
    sta.w $0010
    stz.w $0011
    lda.b #$00
    xba
    lda.w $6A6E,x
    and.b #$0E
    ora.b #$10
    asl a
    asl a
    asl a
    sta.b armyCounter
    rep #$20
    asl a
    tay
    lda.w #$0000
    sta.w wCaptionPalette,y
    inc.b captionPaletteDirty
    lda.w #$0000
    sec
    sbc.w $0008
    sta.w $0008
    lda.w #$0000
    sec
    sbc.w $0010
    sta.w $0010
    lda.w $6A6D,x
    and.w #$01FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0000
    sta.b captionSource
    sep #$20
    lda.b #$D9
    sta.b captionSourceBank
    ldy.w #$0101
    sty.b armyTemp
    lda.w $6A6F,x
    bit.b #$80
    beq LoadCaptionPlaneAtBB
    ldy.w #$0404
    sty.b armyTemp
LoadCaptionPlaneAtBB:
    jsr.w ExpandArmyTiles
    rep #$20
    lda.w #$0040
    sta.l VMADDL
    lda.w #$9959
    sta.l A1TL0
    lda.b armyProduct
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.l DASL0
    sep #$20
    lda.b #$00
    sta.l DMAP0
    lda.b #$19
    sta.l BBAD0
    lda.b #$7F
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    ldx.w #$0000
    lda.b #$01
LoadCaptionPlaneLoopF9:
    sta.w $9959,x
    inc a
    inx
    dec.b armyProduct
    bne LoadCaptionPlaneLoopF9
    lda.b #$00
    sta.l VMAIN
    stz.b armyCounter
    stz.b $2F
    stz.b $30
    stz.b $31
TransferCaptionMapRow:
    rep #$20
    lda.b armyCounter
    sta.l VMADDL
    lda.b $30
    clc
    adc.w #$9959
    sta.l A1TL0
    sep #$20
    lda.b armyTemp
    sta.l DASL0
    lda.b #$00
    sta.l DASH0
    lda.b #$00
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$7F
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$00
    xba
    lda.b armyTemp
    rep #$20
    clc
    adc.b $30
    sta.b $30
    lda.b armyCounter
    clc
    adc.w #$0080
    sta.b armyCounter
    sep #$20
    dec.b armyParam
    bne TransferCaptionMapRow
    lda.b #$80
    sta.l VMAIN
    lda.b #$0F
    sta.l INIDISP
    sta.w $0000
    lda.b #$81
    sta.l NMITIMEN
    rts
LoadCaptionPlaneEnd:
.ENDS

; A4. Configure channel six for four segments writing 212C
; and 212D from 1936, 1938 and 193A.
.BANK 3 SLOT 0
.ORG $E65F
.SECTION "WindowCaptionLayers" FORCE
WindowCaptionLayers:
    lda.b #$41
    sta.l DMAP6
    lda.b #$2C
    sta.l BBAD6
    rep #$20
    lda.w #$18E1
    sta.l A1TL6
    lda.w #$1936
    sta.w $18E2
    lda.w #$1938
    sta.w $18E5
    lda.w #$1938
    sta.w $18E8
    lda.w #$193A
    sta.w $18EB
    sep #$20
    lda.b #$7F
    sta.l A1B6
    sta.l DASB6
    lda.b #$0F
    sta.w $18E1
    lda.b #$61
    sta.w $18E4
    lda.b #$58
    sta.w $18E7
    lda.b #$18
    sta.w $18EA
    stz.w $18ED
    lda.b #$02
    sta.w $1936
    stz.w $1937
    lda.w $0022
    sta.w $1938
    lda.w $0023
    sta.w $1939
    lda.b #$12
    sta.w $193A
    stz.w $193B
    lda.b #$40
    tsb.w $0042
    rts
WindowCaptionLayersEnd:
.ENDS

; A5. Replace pose bit 14 with the argument.
.BANK 3 SLOT 0
.ORG $E6D1
.SECTION "SetCaptionXFlip" FORCE
SetCaptionXFlip:
    ldx.b captionCursor
    lda.w $8231,y
    and.b #$BF
    ora.l CaptionBank+1,x
    sta.w $8231,y
    rts
SetCaptionXFlipEnd:
.ENDS

; A6. Copy both 24-bit positions using a relative record offset.
.BANK 3 SLOT 0
.ORG $E6E0
.SECTION "CloneCaptionPosition" FORCE
CloneCaptionPosition:
    sty.b armyTemp
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    clc
    adc.b armyTemp
    tax
    lda.w wCaptionX,y
    sta.w wCaptionX,x
    lda.w wCaptionY,y
    sta.w wCaptionY,x
    sep #$20
    lda.w $8233,y
    sta.w $8233,x
    lda.w $8236,y
    sta.w $8236,x
    rts
CloneCaptionPositionEnd:
.ENDS

; A7. Set the next four-byte slot offset.
.BANK 3 SLOT 0
.ORG $E709
.SECTION "BeginCaptionGraphics" FORCE
BeginCaptionGraphics:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.w wCaptionNextGraphic
    sep #$20
    rts
BeginCaptionGraphicsEnd:
.ENDS

; A8. Consume the current slot and advance by four.
.BANK 3 SLOT 0
.ORG $E717
.SECTION "AssignCaptionGraphic" FORCE
AssignCaptionGraphic:
    rep #$20
    lda.w wCaptionNextGraphic
    sta.w wCaptionGraphic,y
    inc.w wCaptionNextGraphic
    inc.w wCaptionNextGraphic
    inc.w wCaptionNextGraphic
    inc.w wCaptionNextGraphic
    sep #$20
    rts
AssignCaptionGraphicEnd:
.ENDS

; A9. Jump and persist on actor flag 80.
.BANK 3 SLOT 0
.ORG $E72E
.SECTION "BranchAlternateCaption" FORCE
BranchAlternateCaption:
    lda.w wCaptionFlags,y
    bit.b #$80
    beq BranchAlternateCaptionAt21
    lda.l CaptionCommands+4,x
    sta.b armyTemp
    stz.b armyParam
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sec
    sbc.b armyTemp
    sta.b captionCursor
    sta.w wCaptionScript,y
    sep #$20
BranchAlternateCaptionAt21:
    rts
BranchAlternateCaptionEnd:
.ENDS
