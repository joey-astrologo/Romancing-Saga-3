; 15 periods. Bit 7 enables the extra phase delay. Offsets alias 11 terminated programs.
.BANK 63 SLOT 0
.ORG $1EF5
.SECTION "SmallFramePeriods" FORCE
SmallFramePeriods:
    .DB $1E, $89, $89, $08, $08, $08, $14, $1E, $1E, $1E, $03, $0F, $03, $03, $03
SmallFrameOffsets:
    .DW StampFrames0, StampFrames1, StampFrames2, StampFrames3, StampFrames4
    .DW StampFrames0, StampFrames5, StampFrames6, StampFrames7, StampFrames8
    .DW StampFrames9, StampFrames10, StampFrames9, StampFrames9, StampFrames9
StampFrames0:
    .DB 0, 1, $80
StampFrames1:
    .DB 0, 1, 11, 2, 3, 4, 5, 10, 9, 8, 7, 6, 0, $80
StampFrames2:
    .DB 6, 7, 8, 9, 10, 5, 4, 3, 2, 0, 1, 11, $80
StampFrames3:
    .DB 0, 1, 2, $80
StampFrames4:
    .DB 0, 1, 2, 3, $80
StampFrames5:
    .DB 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 3, 2, 1, $80
StampFrames6:
    .DB 0, 1, 0, 0, 1, 0, $80
StampFrames7:
    .DB 0, 0, 2, 0, 0, 2, $80
StampFrames8:
    .DB 0, 0, 0, 3, 0, 0, $80
StampFrames9:
    .DB 0, 0, 0, 1, 2, 2, 2, $80
StampFrames10:
    .DB 0, 1, $80
SmallFramePeriodsEnd:
.ENDS

; Rotating masks and pixel increments for the four camera styles.
.BANK 63 SLOT 0
.ORG $2A98
.SECTION "LayerScrollPairs" FORCE
LayerScrollPairs:
    .DW $8888, $0001
    .DW $AAAA, $0001
    .DW $FFFF, $0001
    .DW $0000, $0000
LayerScrollPairsEnd:
.ENDS

; Alternate final Y rates with reserved sprites.
.BANK 63 SLOT 0
.ORG $2AA8
.SECTION "ReservedScrollPairs" FORCE
ReservedScrollPairs:
    .DW $8888, $0001
    .DW $AAAA, $0001
    .DW $FFFF, $0001
    .DW $FFFF, $0002
ReservedScrollPairsEnd:
.ENDS

; Scripted layer speed from stopped to every tick.
.BANK 63 SLOT 0
.ORG $2AB8
.SECTION "SceneSpeedPairs" FORCE
SceneSpeedPairs:
    .DW $0000, $0000
    .DW $0008, $0001
    .DW $0808, $0001
    .DW $4210, $0001
    .DW $8888, $0001
    .DW $4924, $0001
    .DW $AAAA, $0001
    .DW $EEEE, $0001
    .DW $FFFF, $0001
SceneSpeedPairsEnd:
.ENDS

; Pairs of sprite windows, in VRAM words.
.BANK 63 SLOT 0
.ORG $65A3
.SECTION "SpriteSlotOffsets" FORCE
SpriteSlotOffsets:
    .DW $0000, $0080, $0400, $0480, $0800, $0880, $0C00, $0C80
    .DW $1000, $1080, $1400, $1480, $1800, $1880, $1C00, $1C80
SpriteSlotOffsetsEnd:
.ENDS

; Four heading groups, low byte X and high byte Y.
.BANK 63 SLOT 0
.ORG $65E8
.SECTION "StepAxisMasks" FORCE
StepAxisMasks:
    .DW $FFFF, $FFFF, $AAFF, $88FF
StepAxisMasksEnd:
.ENDS

; Four pace rows, each with 16 signed X and Y pairs in heading order.
.BANK 63 SLOT 0
.ORG $65F0
.SECTION "PaceDeltas" FORCE
PaceDeltas:
    ; Pace 0
    .DW 0, -1, 0, 1, -1, 0, 1, 0
    .DW -1, -1, -1, 1, 1, 1, 1, -1
    .DW -1, -1, -1, 1, 1, 1, 1, -1
    .DW -1, -1, -1, 1, 1, 1, 1, -1
    ; Pace 1
    .DW 0, -1, 0, 1, -1, 0, 1, 0
    .DW -1, -1, -1, 1, 1, 1, 1, -1
    .DW -1, -1, -1, 1, 1, 1, 1, -1
    .DW -1, -1, -1, 1, 1, 1, 1, -1
    ; Pace 2
    .DW 0, -2, 0, 2, -2, 0, 2, 0
    .DW -2, -2, -2, 2, 2, 2, 2, -2
    .DW -2, -2, -2, 2, 2, 2, 2, -2
    .DW -2, -2, -2, 2, 2, 2, 2, -2
    ; Pace 3
    .DW 0, -4, 0, 4, -4, 0, 4, 0
    .DW -4, -4, -4, 4, 4, 4, 4, -4
    .DW -4, -4, -4, 4, 4, 4, 4, -4
    .DW -4, -4, -4, 4, 4, 4, 4, -4
PaceDeltasEnd:
.ENDS

; Terrain and interaction offsets. The diagonal groups have narrower Y components.
.BANK 63 SLOT 0
.ORG $6700
.SECTION "FacingDeltas" FORCE
FacingDeltas:
    .DW 0, -8, 0, 8, -8, 0, 8, 0
    .DW -8, -8, -8, 8, 8, 8, 8, -8
    .DW -8, -4, -8, 4, 8, 4, 8, -4
    .DW -8, -2, -8, 2, 8, 2, 8, -2
FacingDeltasEnd:
.ENDS

; Per-frame change in elevation. Subtract from screen Y.
.BANK 63 SLOT 0
.ORG $6780
.SECTION "ArcDelta" FORCE
ArcDelta:
    .DW 5, 4, 4, 3, 3, 2, 1, 1
    .DW -1, -1, -2, -3, -3, -4, -4, -5
ArcDeltaEnd:
.ENDS

; Cumulative elevation including both grounded endpoints.
.BANK 63 SLOT 0
.ORG $67A0
.SECTION "ArcHeight" FORCE
ArcHeight:
    .DW 0, 5, 9, 13, 16, 19, 21, 22
    .DW 23, 22, 21, 19, 16, 13, 9, 5
    .DW 0
ArcHeightEnd:
.ENDS

; Next facing for the four turning-walk directions.
.BANK 63 SLOT 0
.ORG $6802
.SECTION "TurningFacings" FORCE
TurningFacings:
    .DB 2, 1, 3, 0
TurningFacingsEnd:
.ENDS
