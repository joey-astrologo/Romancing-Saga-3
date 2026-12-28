; 46. Configure an indirect two-byte HDMA channel. Select
; four equal spans or six mixed spans. Expand 56 signed bytes
; from FA into two word tables in bank 7F.
.BANK 3 SLOT 0
.ORG $D5C1
.SECTION "SetupCaptionWave" FORCE
SetupCaptionWave:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b armyTemp
    lda.l CaptionBank+2,x
    sta.b armyCounter
    stz.b $2F
    lda.l CaptionBank+3,x
    sta.b $30
    rep #$20
    lda.l CaptionBank+4,x
    sta.b $32
    lda.l CaptionBank+6,x
    sta.b $34
    lda.l CaptionBank+8,x
    sta.b $36
    ldx.b armyCounter
    lda.w #$0E78
    clc
    adc.b $32
    sta.l A1TL0,x
    sep #$20
    lda.b #$42
    sta.l DMAP0,x
    lda.b $30
    sta.l BBAD0,x
    lda.b #$7F
    sta.l A1B0,x
    sta.l DASB0,x
    ldx.b $32
    lda.b armyTemp
    cmp.b #$00
    bne MixedCaptionSpans
    lda.b #$04
    sta.b $38
SetupCaptionWaveLoop5A:
    lda.b #$B8
    sta.w $0E78,x
    rep #$20
    lda.w #$0ECD
    clc
    adc.b $32
    sta.w $0E79,x
    sep #$20
    inx
    inx
    inx
    dec.b $38
    bne SetupCaptionWaveLoop5A
    stz.w $0E78,x
    bra SetupCaptionWaveAtBB
MixedCaptionSpans:
    lda.b #$0F
    sta.w $0E78,x
    lda.b #$A9
    sta.w $0E7B,x
    lda.b #$B8
    sta.w $0E7E,x
    lda.b #$B8
    sta.w $0E81,x
    lda.b #$9C
    sta.w $0E84,x
    lda.b #$1C
    sta.w $0E87,x
    stz.w $0E8A,x
    rep #$20
    lda.w #$0FAD
    clc
    adc.b $32
    sta.w $0E79,x
    sta.w $0E88,x
    lda.w #$0ECD
    clc
    adc.b $32
    sta.w $0E7C,x
    sta.w $0E7F,x
    sta.w $0E82,x
    sta.w $0E85,x
    sep #$20
SetupCaptionWaveAtBB:
    rep #$20
    stz.w $0FAD,x
    lda.w #$0ECD
    clc
    adc.b $32
    sta.b captionSource
    lda.w #$1D0B
    clc
    adc.b $36
    sta.b captionSecondPtr
    sep #$20
    lda.b #$7F
    sta.b captionSourceBank
    sta.b captionSecondBank
    ldx.b $34
    ldy.w #$0000
ExpandCaptionWave:
    iny
    lda.b #$00
    sta [captionSource],y
    sta [captionSecondPtr],y
    dey
    lda.l CaptionBank,x
    bit.b #$80
    beq SetupCaptionWaveAtF7
    pha
    iny
    lda.b #$FF
    sta [captionSource],y
    sta [captionSecondPtr],y
    dey
    pla
SetupCaptionWaveAtF7:
    sta [captionSource],y
    sta [captionSecondPtr],y
    iny
    iny
    inx
    cpy.w #$0070
    bcc ExpandCaptionWave
    rts
SetupCaptionWaveEnd:
.ENDS

; 47. Rotate 56 words. Add the selected base to the copy
; written to the first table.
.BANK 3 SLOT 0
.ORG $D6C5
.SECTION "CycleCaptionWave" FORCE
CycleCaptionWave:
    lda.b #$7F
    sta.b captionSourceBank
    sta.b captionSecondBank
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.b armyCounter
    lda.l CaptionBank+3,x
    sta.b $30
    lda.l CaptionBank+5,x
    tax
    lda.l $7F0000,x
    sta.b armyTemp
    rep #$20
    lda.w #$0ECD
    clc
    adc.b armyCounter
    sta.b captionSource
    lda.w #$1D0B
    clc
    adc.b $30
    sta.b captionSecondPtr
    ldy.w #$0000
    lda [captionSecondPtr],y
    sta.b $32
RotateCaptionWave:
    iny
    iny
    lda [captionSecondPtr],y
    dey
    dey
    sta [captionSecondPtr],y
    clc
    adc.b armyTemp
    sta [captionSource],y
    iny
    iny
    cpy.w #$006E
    bcc RotateCaptionWave
    lda.b $32
    sta [captionSecondPtr],y
    clc
    adc.b armyTemp
    sta [captionSource],y
    sep #$20
    rts
CycleCaptionWaveEnd:
.ENDS

; 48. Load center, radius and projection. Call 2770.
.BANK 3 SLOT 0
.ORG $D71F
.SECTION "ProjectCaptionSpanA" FORCE
ProjectCaptionSpanA:
    rep #$20
    lda.w wCaptionActorRadius,y
    sta.b $90
    lda.w wCaptionCenterX,y
    sta.b $8A
    lda.w wCaptionCenterY,y
    sta.b $84
    sep #$20
    lda.w wCaptionProjection,y
    sta.b $80
    jsr.w BuildArmyWindow
    rts
ProjectCaptionSpanAEnd:
.ENDS

; 49. Use 2867 with the same arguments.
.BANK 3 SLOT 0
.ORG $D73B
.SECTION "ProjectCaptionSpanB" FORCE
ProjectCaptionSpanB:
    rep #$20
    lda.w wCaptionActorRadius,y
    sta.b $90
    lda.w wCaptionCenterX,y
    sta.b $8A
    lda.w wCaptionCenterY,y
    sta.b $84
    sep #$20
    lda.w wCaptionProjection,y
    sta.b $80
    jsr.w BuildOtherArmyWindow
    rts
ProjectCaptionSpanBEnd:
.ENDS

; 4A. Clear the requested bits from 0042 and AA.
.BANK 3 SLOT 0
.ORG $D757
.SECTION "DisableCaptionLayers" FORCE
DisableCaptionLayers:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    trb.w $0042
    lda.l CaptionBank+2,x
    trb.b $AA
    rts
DisableCaptionLayersEnd:
.ENDS

; 4B. Sign-extend FA bytes into the word table up to offset 70.
.BANK 3 SLOT 0
.ORG $D767
.SECTION "ReadCaptionOffsets" FORCE
ReadCaptionOffsets:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    tay
    lda.l CaptionBank+3,x
    tax
    sep #$20
    lda.b #$38
    sta.b armyTemp
ReadCaptionOffsetsLoop14:
    lda.b #$00
    sta.w $1D0C,y
    lda.l CaptionBank,x
    bit.b #$80
    beq ReadCaptionOffsetsAt28
    pha
    lda.b #$FF
    sta.w $1D0C,y
    pla
ReadCaptionOffsetsAt28:
    sta.w wCaptionOffsets,y
    iny
    iny
    inx
    cpy.w #$0070
    bcc ReadCaptionOffsetsLoop14
    rts
ReadCaptionOffsetsEnd:
.ENDS

; 4C. Add a logical half to each of 56 words.
.BANK 3 SLOT 0
.ORG $D79B
.SECTION "AmplifyCaptionOffsets" FORCE
AmplifyCaptionOffsets:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    tax
    ldy.w #$0038
AmplifyCaptionOffsetsLoop0C:
    lda.w wCaptionOffsets,x
    lsr a
    clc
    adc.w wCaptionOffsets,x
    sta.w wCaptionOffsets,x
    inx
    inx
    dey
    bne AmplifyCaptionOffsetsLoop0C
    sep #$20
    rts
AmplifyCaptionOffsetsEnd:
.ENDS

; 4D. Subtract a logical half from each word.
.BANK 3 SLOT 0
.ORG $D7BA
.SECTION "ReduceCaptionOffsets" FORCE
ReduceCaptionOffsets:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    tax
    ldy.w #$0038
ReduceCaptionOffsetsLoop0C:
    lda.w wCaptionOffsets,x
    lsr a
    sta.b armyTemp
    lda.w wCaptionOffsets,x
    sec
    sbc.b armyTemp
    sta.w wCaptionOffsets,x
    inx
    inx
    dey
    bne ReduceCaptionOffsetsLoop0C
    sep #$20
    rts
ReduceCaptionOffsetsEnd:
.ENDS

; 4E. Rotate the first offset row and add its bytes to
; four groups of 56 scanline pairs. Preserve 00 and FF.
; Clamp an unsigned overflow to FF.
.BANK 3 SLOT 0
.ORG $D7DD
.SECTION "ShiftCaptionEdges" FORCE
ShiftCaptionEdges:
    ldx.w #$0000
    ldy.w #$0000
    lda.w wCaptionOffsets,y
    sta.b armyCounter
ShiftCaptionEdgesLoop0B:
    lda.w $1D0D,y
    sta.w wCaptionOffsets,y
    lda.w wCaptionEdges,x
    beq ShiftCaptionEdgesAt28
    cmp.b #$FF
    beq ShiftCaptionEdgesAt28
    clc
    adc.w wCaptionOffsets,y
    sta.w wCaptionEdges,x
    bcc ShiftCaptionEdgesAt28
    lda.b #$FF
    sta.w wCaptionEdges,x
ShiftCaptionEdgesAt28:
    lda.w $B95A,x
    beq ShiftCaptionEdgesAt3F
    cmp.b #$FF
    beq ShiftCaptionEdgesAt3F
    clc
    adc.w wCaptionOffsets,y
    sta.w $B95A,x
    bcc ShiftCaptionEdgesAt3F
    lda.b #$FF
    sta.w $B95A,x
ShiftCaptionEdgesAt3F:
    inx
    inx
    iny
    iny
    cpy.w #$006E
    bcc ShiftCaptionEdgesLoop0B
    lda.b armyCounter
    sta.w wCaptionOffsets,y
    lda.w wCaptionEdges,x
    beq ShiftCaptionEdgesAt64
    cmp.b #$FF
    beq ShiftCaptionEdgesAt64
    clc
    adc.w wCaptionOffsets,y
    sta.w wCaptionEdges,x
    bcc ShiftCaptionEdgesAt64
    lda.b #$FF
    sta.w wCaptionEdges,x
ShiftCaptionEdgesAt64:
    lda.w $B95A,x
    beq ShiftCaptionEdgesAt7B
    cmp.b #$FF
    beq ShiftCaptionEdgesAt7B
    clc
    adc.w wCaptionOffsets,y
    sta.w $B95A,x
    bcc ShiftCaptionEdgesAt7B
    lda.b #$FF
    sta.w $B95A,x
ShiftCaptionEdgesAt7B:
    inx
    inx
    lda.b #$03
    sta.b armyTemp
ShiftCaptionEdgesLoop81:
    ldy.w #$0000
ShiftCaptionEdgesLoop84:
    lda.w wCaptionEdges,x
    beq ShiftCaptionEdgesAt9B
    cmp.b #$FF
    beq ShiftCaptionEdgesAt9B
    clc
    adc.w wCaptionOffsets,y
    sta.w wCaptionEdges,x
    bcc ShiftCaptionEdgesAt9B
    lda.b #$FF
    sta.w wCaptionEdges,x
ShiftCaptionEdgesAt9B:
    lda.w $B95A,x
    beq ShiftCaptionEdgesAtB2
    cmp.b #$FF
    beq ShiftCaptionEdgesAtB2
    clc
    adc.w wCaptionOffsets,y
    sta.w $B95A,x
    bcc ShiftCaptionEdgesAtB2
    lda.b #$FF
    sta.w $B95A,x
ShiftCaptionEdgesAtB2:
    inx
    inx
    iny
    iny
    cpy.w #$0070
    bcc ShiftCaptionEdgesLoop84
    dec.b armyTemp
    bne ShiftCaptionEdgesLoop81
    rts
ShiftCaptionEdgesEnd:
.ENDS

; 4F. Repeat the operation using the second row and BB59.
.BANK 3 SLOT 0
.ORG $D89D
.SECTION "ShiftOtherCaptionEdges" FORCE
ShiftOtherCaptionEdges:
    ldx.w #$0000
    ldy.w #$0000
    lda.w wCaptionSecondOffsets,y
    sta.b armyCounter
ShiftOtherCaptionEdgesLoop0B:
    lda.w $1D7D,y
    sta.w wCaptionSecondOffsets,y
    lda.w wCaptionOtherEdges,x
    beq ShiftOtherCaptionEdgesAt28
    cmp.b #$FF
    beq ShiftOtherCaptionEdgesAt28
    clc
    adc.w wCaptionSecondOffsets,y
    sta.w wCaptionOtherEdges,x
    bcc ShiftOtherCaptionEdgesAt28
    lda.b #$FF
    sta.w wCaptionOtherEdges,x
ShiftOtherCaptionEdgesAt28:
    lda.w $BB5A,x
    beq ShiftOtherCaptionEdgesAt3F
    cmp.b #$FF
    beq ShiftOtherCaptionEdgesAt3F
    clc
    adc.w wCaptionSecondOffsets,y
    sta.w $BB5A,x
    bcc ShiftOtherCaptionEdgesAt3F
    lda.b #$FF
    sta.w $BB5A,x
ShiftOtherCaptionEdgesAt3F:
    inx
    inx
    iny
    iny
    cpy.w #$006E
    bcc ShiftOtherCaptionEdgesLoop0B
    lda.b armyCounter
    sta.w wCaptionSecondOffsets,y
    lda.w wCaptionOtherEdges,x
    beq ShiftOtherCaptionEdgesAt64
    cmp.b #$FF
    beq ShiftOtherCaptionEdgesAt64
    clc
    adc.w wCaptionSecondOffsets,y
    sta.w wCaptionOtherEdges,x
    bcc ShiftOtherCaptionEdgesAt64
    lda.b #$FF
    sta.w wCaptionOtherEdges,x
ShiftOtherCaptionEdgesAt64:
    lda.w $BB5A,x
    beq ShiftOtherCaptionEdgesAt7B
    cmp.b #$FF
    beq ShiftOtherCaptionEdgesAt7B
    clc
    adc.w wCaptionSecondOffsets,y
    sta.w $BB5A,x
    bcc ShiftOtherCaptionEdgesAt7B
    lda.b #$FF
    sta.w $BB5A,x
ShiftOtherCaptionEdgesAt7B:
    inx
    inx
    lda.b #$03
    sta.b armyTemp
ShiftOtherCaptionEdgesLoop81:
    ldy.w #$0000
ShiftOtherCaptionEdgesLoop84:
    lda.w wCaptionOtherEdges,x
    beq ShiftOtherCaptionEdgesAt9B
    cmp.b #$FF
    beq ShiftOtherCaptionEdgesAt9B
    clc
    adc.w wCaptionSecondOffsets,y
    sta.w wCaptionOtherEdges,x
    bcc ShiftOtherCaptionEdgesAt9B
    lda.b #$FF
    sta.w wCaptionOtherEdges,x
ShiftOtherCaptionEdgesAt9B:
    lda.w $BB5A,x
    beq ShiftOtherCaptionEdgesAtB2
    cmp.b #$FF
    beq ShiftOtherCaptionEdgesAtB2
    clc
    adc.w wCaptionSecondOffsets,y
    sta.w $BB5A,x
    bcc ShiftOtherCaptionEdgesAtB2
    lda.b #$FF
    sta.w $BB5A,x
ShiftOtherCaptionEdgesAtB2:
    inx
    inx
    iny
    iny
    cpy.w #$0070
    bcc ShiftOtherCaptionEdgesLoop84
    dec.b armyTemp
    bne ShiftOtherCaptionEdgesLoop81
    rts
ShiftOtherCaptionEdgesEnd:
.ENDS

; 50. Transfer through 2958.
.BANK 3 SLOT 0
.ORG $D95D
.SECTION "CommitCaptionEdges" FORCE
CommitCaptionEdges:
    jsr.w CloseArmyWindow
    rts
CommitCaptionEdgesEnd:
.ENDS

; 51. Skip a byte by way of the command record.
.BANK 3 SLOT 0
.ORG $D961
.SECTION "IgnoreCaptionParameter" FORCE
IgnoreCaptionParameter:
    rts
IgnoreCaptionParameterEnd:
.ENDS

; 52. Merge the supplied bits into the actor flags.
.BANK 3 SLOT 0
.ORG $D962
.SECTION "SetCaptionFlags" FORCE
SetCaptionFlags:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    ora.w wCaptionFlags,y
    sta.w wCaptionFlags,y
    rts
SetCaptionFlagsEnd:
.ENDS

; 53. Clear the supplied mask.
.BANK 3 SLOT 0
.ORG $D96F
.SECTION "ClearCaptionFlags" FORCE
ClearCaptionFlags:
    ldx.b captionCursor
    lda.w wCaptionFlags,y
    sta.b armyTemp
    lda.l CaptionBank+1,x
    trb.b armyTemp
    lda.b armyTemp
    sta.w wCaptionFlags,y
    rts
ClearCaptionFlagsEnd:
.ENDS

; 54. Jump if none of the selected bits is set. The length
; load uses X after it was replaced with the FA cursor.
.BANK 3 SLOT 0
.ORG $D982
.SECTION "BranchOnMissingCaptionFlags" FORCE
BranchOnMissingCaptionFlags:
    ldx.b captionCursor
    lda.w wCaptionFlags,y
    sta.b armyTemp
    lda.l CaptionBank+1,x
    bit.b armyTemp
    bne BranchOnMissingCaptionFlagsAt24
    lda.l CaptionCommands+4,x
    sta.b armyTemp
    stz.b armyParam
    rep #$20
    lda.l CaptionBank+2,x
    sec
    sbc.b armyTemp
    sta.b captionCursor
    sep #$20
BranchOnMissingCaptionFlagsAt24:
    rts
BranchOnMissingCaptionFlagsEnd:
.ENDS

; 55. Jump if the remaining count lacks any selected bit.
.BANK 3 SLOT 0
.ORG $D9A7
.SECTION "BranchOnMissingActorBits" FORCE
BranchOnMissingActorBits:
    lda.l CaptionCommands+4,x
    sta.b armyTemp
    stz.b armyParam
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    and.b captionRemaining
    cmp.l CaptionBank+1,x
    beq BranchOnMissingActorBitsAt23
    rep #$20
    lda.l CaptionBank+2,x
    sec
    sbc.b armyTemp
    sta.b captionCursor
    sep #$20
BranchOnMissingActorBitsAt23:
    rts
BranchOnMissingActorBitsEnd:
.ENDS

; 56. Replace BD directly.
.BANK 3 SLOT 0
.ORG $D9CB
.SECTION "SetPartyArrivals" FORCE
SetPartyArrivals:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b captionPartyDone
    rts
SetPartyArrivalsEnd:
.ENDS

; 56. Replace BF directly.
.BANK 3 SLOT 0
.ORG $D9D4
.SECTION "SetEnemyArrivals" FORCE
SetEnemyArrivals:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b captionEnemyDone
    rts
SetEnemyArrivalsEnd:
.ENDS

; 58. Shift the low counter byte at least once.
.BANK 3 SLOT 0
.ORG $D9DD
.SECTION "ShiftCaptionCountLeft" FORCE
ShiftCaptionCountLeft:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b armyTemp
    tyx
ShiftCaptionCountLeftLoop09:
    asl.w wCaptionCounter,x
    dec.b armyTemp
    bne ShiftCaptionCountLeftLoop09
    rts
ShiftCaptionCountLeftEnd:
.ENDS

; 57. Shift right with zero fill.
.BANK 3 SLOT 0
.ORG $D9EE
.SECTION "ShiftCaptionCountRight" FORCE
ShiftCaptionCountRight:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b armyTemp
    tyx
ShiftCaptionCountRightLoop09:
    lsr.w wCaptionCounter,x
    dec.b armyTemp
    bne ShiftCaptionCountRightLoop09
    rts
ShiftCaptionCountRightEnd:
.ENDS

; 59. Jump if all selected bits are present.
.BANK 3 SLOT 0
.ORG $D9FF
.SECTION "BranchOnActorBits" FORCE
BranchOnActorBits:
    lda.l CaptionCommands+4,x
    sta.b armyTemp
    stz.b armyParam
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    and.b captionRemaining
    cmp.l CaptionBank+1,x
    bne BranchOnActorBitsAt23
    rep #$20
    lda.l CaptionBank+2,x
    sec
    sbc.b armyTemp
    sta.b captionCursor
    sep #$20
BranchOnActorBitsAt23:
    rts
BranchOnActorBitsEnd:
.ENDS

; 5A. Replace the pointer into FA.
.BANK 3 SLOT 0
.ORG $DA23
.SECTION "PointCaptionParameters" FORCE
PointCaptionParameters:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.w wCaptionParameters,y
    sep #$20
    rts
PointCaptionParametersEnd:
.ENDS

; 5B. Rotate from low addresses toward high.
.BANK 3 SLOT 0
.ORG $DA31
.SECTION "RotateCaptionColorsRight" FORCE
RotateCaptionColorsRight:
    ldx.b captionCursor
    lda.b #$00
    xba
    lda.l CaptionBank+3,x
    rep #$20
    dec a
    sta.b armyTemp
    asl a
    clc
    adc.l CaptionBank+1,x
    tax
    lda.w wCaptionBaseColors,x
    sta.b armyCounter
    lda.w wCaptionPalette,x
    sta.b $30
RotateCaptionColorsRightLoop1F:
    lda.w $39FB,x
    sta.w wCaptionBaseColors,x
    lda.w $35FB,x
    sta.w wCaptionPalette,x
    dex
    dex
    dec.b armyTemp
    bne RotateCaptionColorsRightLoop1F
    lda.b armyCounter
    sta.w wCaptionBaseColors,x
    lda.b $30
    sta.w wCaptionPalette,x
    sep #$20
    inc.b captionPaletteDirty
    rts
RotateCaptionColorsRightEnd:
.ENDS

; 5C. Replace the adjustment byte.
.BANK 3 SLOT 0
.ORG $DA71
.SECTION "SetCaptionLight" FORCE
SetCaptionLight:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.w wCaptionLight,y
    rts
SetCaptionLightEnd:
.ENDS

; 5D. Increment up to 31.
.BANK 3 SLOT 0
.ORG $DA7B
.SECTION "IncreaseCaptionLight" FORCE
IncreaseCaptionLight:
    lda.w wCaptionLight,y
    cmp.b #$1F
    bcs IncreaseCaptionLightAt0B
    inc a
    sta.w wCaptionLight,y
IncreaseCaptionLightAt0B:
    rts
IncreaseCaptionLightEnd:
.ENDS

; 5E. Decrement down to zero.
.BANK 3 SLOT 0
.ORG $DA87
.SECTION "DecreaseCaptionLight" FORCE
DecreaseCaptionLight:
    lda.w wCaptionLight,y
    beq DecreaseCaptionLightAt09
    dec a
    sta.w wCaptionLight,y
DecreaseCaptionLightAt09:
    rts
DecreaseCaptionLightEnd:
.ENDS

; 5F. Add the adjustment to every channel of a saved range.
; Saturate at 31 and request the new colors.
.BANK 3 SLOT 0
.ORG $DA91
.SECTION "LightenCaptionRange" FORCE
LightenCaptionRange:
    ldx.b captionCursor
    lda.l CaptionBank+3,x
    sta.b armyTemp
    stz.b armyParam
    lda.b #$00
    xba
    lda.w wCaptionLight,y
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
    lda.l CaptionBank+1,x
    tax
AddCaptionLight:
    lda.w wCaptionBaseColors,x
    and.w #$001F
    clc
    adc.b armyCounter
    cmp.w #$001F
    bcc LightenCaptionRangeAt38
    lda.w #$001F
LightenCaptionRangeAt38:
    sta.b $34
    lda.w wCaptionBaseColors,x
    and.w #$03E0
    clc
    adc.b $30
    cmp.w #$03E0
    bcc LightenCaptionRangeAt4B
    lda.w #$03E0
LightenCaptionRangeAt4B:
    ora.b $34
    sta.b $34
    lda.w wCaptionBaseColors,x
    and.w #$7C00
    clc
    adc.b $32
    cmp.w #$7C00
    bcc LightenCaptionRangeAt60
    lda.w #$7C00
LightenCaptionRangeAt60:
    ora.b $34
    sta.w wCaptionPalette,x
    inx
    inx
    dec.b armyTemp
    bne AddCaptionLight
    sep #$20
    inc.b captionPaletteDirty
    rts
LightenCaptionRangeEnd:
.ENDS

; 60. Subtract per channel and clamp at zero.
.BANK 3 SLOT 0
.ORG $DB01
.SECTION "DarkenCaptionRange" FORCE
DarkenCaptionRange:
    ldx.b captionCursor
    lda.l CaptionBank+3,x
    sta.b armyTemp
    stz.b armyParam
    lda.b #$00
    xba
    lda.w wCaptionLight,y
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
    lda.l CaptionBank+1,x
    tax
SubtractCaptionLight:
    lda.w wCaptionBaseColors,x
    and.w #$001F
    sec
    sbc.b armyCounter
    bcs DarkenCaptionRangeAt35
    lda.w #$0000
DarkenCaptionRangeAt35:
    sta.b $34
    lda.w wCaptionBaseColors,x
    and.w #$03E0
    sec
    sbc.b $30
    bcs DarkenCaptionRangeAt45
    lda.w #$0000
DarkenCaptionRangeAt45:
    ora.b $34
    sta.b $34
    lda.w wCaptionBaseColors,x
    and.w #$7C00
    sec
    sbc.b $32
    bcs DarkenCaptionRangeAt57
    lda.w #$0000
DarkenCaptionRangeAt57:
    ora.b $34
    sta.w wCaptionPalette,x
    inx
    inx
    dec.b armyTemp
    bne SubtractCaptionLight
    sep #$20
    inc.b captionPaletteDirty
    rts
DarkenCaptionRangeEnd:
.ENDS

; 61. Build nine-byte transfer records. Use a destination step
; of 80 for D9 or 100 otherwise. Guard the request count
; with bit seven and advance the pattern modulo the argument.
.BANK 3 SLOT 0
.ORG $DB68
.SECTION "QueueCaptionPattern" FORCE
QueueCaptionPattern:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.b armyTemp
    lda.l CaptionBank+3,x
    sta.b armyCounter
    lda.w #$0100
    sta.b $38
    sep #$20
    lda.l CaptionBank+5,x
    sta.b $36
    cmp.b #$D9
    bne QueueCaptionPatternAt2A
    rep #$20
    lda.w #$0080
    sta.b $38
    sep #$20
QueueCaptionPatternAt2A:
    lda.l CaptionBank+6,x
    sta.b $30
    stz.b $31
    lda.l CaptionBank+7,x
    sta.b $32
    sta.b armyFactor
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.b armyProduct
    sta.b armyFactor
    lda.l CaptionBank+8,x
    sta.b $34
    lda.w wCaptionPattern,y
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.b armyProduct
    sta.b armyFactor
    lda.b $30
    sta.b $70
    stz.b $71
    lda.b $32
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b $74
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    rep #$20
    lda.b armyProduct
    clc
    adc.b armyCounter
    sta.b armyCounter
    sep #$20
    lda.w wCaptionTransferCount
    sta.b armyFactor
    lda.b #$80
    tsb.w wCaptionTransferCount
    lda.b #$09
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
AppendCaptionPattern:
    lda.w wCaptionTransferCount
    and.b #$7F
    cmp.b #$40
    bcs QueueCaptionPatternAtD1
    rep #$20
    lda.b armyTemp
    sta.w wCaptionTransferWord,x
    lda.b armyCounter
    sta.w wCaptionTransferSource,x
    lda.b $30
    sta.w wCaptionTransferBytes,x
    sep #$20
    lda.b #$01
    sta.w wCaptionTransferMode,x
    lda.b #$18
    sta.w wCaptionTransferPort,x
    lda.b $36
    sta.w wCaptionTransferBank,x
    inc.w wCaptionTransferCount
    rep #$20
    lda.b armyTemp
    clc
    adc.b $38
    sta.b armyTemp
    lda.b $30
    clc
    adc.b armyCounter
    sta.b armyCounter
    txa
    clc
    adc.w #$0009
    tax
    sep #$20
    dec.b $32
    bne AppendCaptionPattern
QueueCaptionPatternAtD1:
    lda.w wCaptionPattern,y
    inc a
    sta.w wCaptionPattern,y
    cmp.b $34
    bcc QueueCaptionPatternAtE1
    lda.b #$00
    sta.w wCaptionPattern,y
QueueCaptionPatternAtE1:
    lda.b #$80
    trb.w wCaptionTransferCount
    rts
QueueCaptionPatternEnd:
.ENDS

; 62. Store the facing byte used by the sprite builder.
.BANK 3 SLOT 0
.ORG $DC4F
.SECTION "SetCaptionFacing" FORCE
SetCaptionFacing:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.w wCaptionFacing,y
    rts
SetCaptionFacingEnd:
.ENDS

; 63. Replace the full pose word.
.BANK 3 SLOT 0
.ORG $DC59
.SECTION "SetCaptionPose" FORCE
SetCaptionPose:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.w wCaptionPose,y
    sep #$20
    rts
SetCaptionPoseEnd:
.ENDS

; 64. Save the old value and clear bit six of the mode
; shadow while calling 15EB with B278.
.BANK 3 SLOT 0
.ORG $DC67
.SECTION "ChangeCaptionBackdrop" FORCE
ChangeCaptionBackdrop:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    cmp.w $0080
    beq ChangeCaptionBackdropAt2D
    pha
    lda.w $0080
    sta.w $0082
    pla
    sta.w $0080
    sep #$20
    lda.w $0003
    pha
    and.b #$BF
    sta.w $0003
    ldx.w #$B278
    jsr.w RunArmyPanel
    pla
    sta.w $0003
ChangeCaptionBackdropAt2D:
    sep #$20
    rts
ChangeCaptionBackdropEnd:
.ENDS

; 65. Request a change only if the ID differs.
.BANK 3 SLOT 0
.ORG $DC97
.SECTION "ChangeCaptionSound" FORCE
ChangeCaptionSound:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    cmp.w wCaptionSound
    beq ChangeCaptionSoundAt19
    pha
    lda.w wCaptionSound
    sta.w $8220
    pla
    sta.w wCaptionSound
    jsr.w PlayArmyEffect1A
ChangeCaptionSoundAt19:
    rts
ChangeCaptionSoundEnd:
.ENDS

; 66. Replace BC.
.BANK 3 SLOT 0
.ORG $DCB1
.SECTION "SetPartySpawnCount" FORCE
SetPartySpawnCount:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b captionPartyCount
    rts
SetPartySpawnCountEnd:
.ENDS

; 66. Replace BE.
.BANK 3 SLOT 0
.ORG $DCBA
.SECTION "SetEnemySpawnCount" FORCE
SetEnemySpawnCount:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b captionEnemyCount
    rts
SetEnemySpawnCountEnd:
.ENDS

; 68. Write the brightness shadow.
.BANK 3 SLOT 0
.ORG $DCC3
.SECTION "SetCaptionBrightness" FORCE
SetCaptionBrightness:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.w $0000
    rts
SetCaptionBrightnessEnd:
.ENDS

; 69. Increase brightness up to 15.
.BANK 3 SLOT 0
.ORG $DCCD
.SECTION "BrightenCaption" FORCE
BrightenCaption:
    lda.w $0000
    cmp.b #$0F
    bcs BrightenCaptionAt0A
    inc.w $0000
BrightenCaptionAt0A:
    rts
BrightenCaptionEnd:
.ENDS

; 6A. Stop when the value is below two.
.BANK 3 SLOT 0
.ORG $DCD8
.SECTION "DimCaption" FORCE
DimCaption:
    lda.w $0000
    cmp.b #$02
    bcc DimCaptionAt0A
    dec.w $0000
DimCaptionAt0A:
    rts
DimCaptionEnd:
.ENDS
