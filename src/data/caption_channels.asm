; Transfer descriptors. Word offset in 7F, then VRAM destination.
; Two selectors use separate copies of the same three records.
.BANK 3 SLOT 0
.ORG $D39A
.SECTION "CaptionMapTargets" FORCE
CaptionMapTargets:
    .DW $4265,$7400
    .DW $4A65,$7800
    .DW $5A65,$7C00
    .DW $4265,$7400
    .DW $4A65,$7800
    .DW $5A65,$7C00
CaptionMapTargetsEnd:
.ENDS

; Script operand at +3 is a byte offset into each pair.
.ORG $EBDA
.SECTION "CaptionChannelStarts" FORCE
CaptionChannelStarts:
    .DW MakeCaptionRamp, MakeCaptionBands
CaptionChannelStartsEnd:
.ENDS

.ORG $EC91
.SECTION "CaptionChannelSteps" FORCE
CaptionChannelSteps:
    .DW RotateCaptionRamp, AdvanceCaptionBands
CaptionChannelStepsEnd:
.ENDS
