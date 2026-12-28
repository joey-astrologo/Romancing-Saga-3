; Two-bit marker mask
.BANK 4 SLOT 0
.ORG $8119
.SECTION "TradeHoldingMask" FORCE
TradeHoldingMask:
    .DB $55, $54, $50, $40, $00
TradeHoldingMaskEnd:
.ENDS

; Ring plane offsets
.BANK 4 SLOT 0
.ORG $82DD
.SECTION "HoldingPlanes" FORCE
HoldingPlanes:
    .DW $0800
    .DW $0B00
    .DW $0E00
    .DW $1100
    .DW $1400
    .DW $1700
    .DW $1A00
HoldingPlanesEnd:
.ENDS

; Ring text offsets
.BANK 4 SLOT 0
.ORG $82EB
.SECTION "HoldingTextBases" FORCE
HoldingTextBases:
    .DW $0400
    .DW $0580
    .DW $0700
    .DW $0880
    .DW $0A00
    .DW $0B80
    .DW $0D00
HoldingTextBasesEnd:
.ENDS

; Ring plane offsets
.BANK 4 SLOT 0
.ORG $8817
.SECTION "GroupPlanes" FORCE
GroupPlanes:
    .DW $1100
    .DW $1200
    .DW $1300
    .DW $1400
    .DW $1500
    .DW $1600
    .DW $1700
    .DW $1800
    .DW $1900
    .DW $1A00
    .DW $1B00
    .DW $1C00
    .DW $1D00
GroupPlanesEnd:
.ENDS

; Ring text offsets
.BANK 4 SLOT 0
.ORG $8831
.SECTION "GroupTextBases" FORCE
GroupTextBases:
    .DW $0880
    .DW $0900
    .DW $0980
    .DW $0A00
    .DW $0A80
    .DW $0B00
    .DW $0B80
    .DW $0C00
    .DW $0C80
    .DW $0D00
    .DW $0D80
    .DW $0E00
    .DW $0E80
GroupTextBasesEnd:
.ENDS

; Three columns
.BANK 4 SLOT 0
.ORG $884B
.SECTION "GroupColumnX" FORCE
GroupColumnX:
    .DB $18, $68, $B8
    .DB $18, $68, $B8
    .DB $18, $68, $B8
GroupColumnXEnd:
.ENDS

; Cursor baselines
.BANK 4 SLOT 0
.ORG $8854
.SECTION "GroupRowY" FORCE
GroupRowY:
    .DB $68, $68, $68
    .DB $78, $78, $78
    .DB $88, $88, $88
GroupRowYEnd:
.ENDS

; Three columns
.BANK 4 SLOT 0
.ORG $89CE
.SECTION "TacticColumnX" FORCE
TacticColumnX:
    .DB $18, $68, $B8
    .DB $18, $68, $B8
    .DB $18, $68, $B8
    .DB $18, $68, $B8
    .DB $18, $68, $B8
    .DB $18, $68, $B8
TacticColumnXEnd:
.ENDS

; Cursor baselines
.BANK 4 SLOT 0
.ORG $89E0
.SECTION "TacticRowY" FORCE
TacticRowY:
    .DB $70, $70, $70
    .DB $80, $80, $80
    .DB $90, $90, $90
    .DB $A0, $A0, $A0
    .DB $B0, $B0, $B0
    .DB $C0, $C0, $C0
TacticRowYEnd:
.ENDS

; Ring plane offsets
.BANK 4 SLOT 0
.ORG $8F8A
.SECTION "RankingPlanes" FORCE
RankingPlanes:
    .DW $0B00
    .DW $0E00
    .DW $1100
    .DW $1400
    .DW $1700
    .DW $1A00
    .DW $1D00
RankingPlanesEnd:
.ENDS

; Ring text offsets
.BANK 4 SLOT 0
.ORG $8F98
.SECTION "RankingTextBases" FORCE
RankingTextBases:
    .DW $0580
    .DW $0700
    .DW $0880
    .DW $0A00
    .DW $0B80
    .DW $0D00
    .DW $0E80
RankingTextBasesEnd:
.ENDS

; Standings map rows
.BANK 4 SLOT 0
.ORG $8FA6
.SECTION "RankingMapOffsets" FORCE
RankingMapOffsets:
    .DW $0208
    .DW $0248
    .DW $0288
    .DW $02C8
    .DW $0308
    .DW $0348
RankingMapOffsetsEnd:
.ENDS

; Standings tile rows
.BANK 4 SLOT 0
.ORG $8FB2
.SECTION "RankingTileWords" FORCE
RankingTileWords:
    .DW $2160
    .DW $21C0
    .DW $2220
    .DW $2280
    .DW $22E0
    .DW $2340
RankingTileWordsEnd:
.ENDS

; Ring plane offsets
.BANK 4 SLOT 0
.ORG $93FB
.SECTION "AreaPlanes" FORCE
AreaPlanes:
    .DW $0800
    .DW $0B00
    .DW $0E00
    .DW $1100
    .DW $1400
    .DW $1700
    .DW $1A00
AreaPlanesEnd:
.ENDS

; Ring text offsets
.BANK 4 SLOT 0
.ORG $9409
.SECTION "AreaTextBases" FORCE
AreaTextBases:
    .DW $0400
    .DW $0580
    .DW $0700
    .DW $0880
    .DW $0A00
    .DW $0B80
    .DW $0D00
AreaTextBasesEnd:
.ENDS

; Ring plane offsets
.BANK 4 SLOT 0
.ORG $9738
.SECTION "ProductPlanes" FORCE
ProductPlanes:
    .DW $0800
    .DW $0B00
    .DW $0E00
    .DW $1100
    .DW $1400
    .DW $1700
    .DW $1A00
ProductPlanesEnd:
.ENDS

; Ring text offsets
.BANK 4 SLOT 0
.ORG $9746
.SECTION "ProductTextBases" FORCE
ProductTextBases:
    .DW $0400
    .DW $0580
    .DW $0700
    .DW $0880
    .DW $0A00
    .DW $0B80
    .DW $0D00
ProductTextBasesEnd:
.ENDS

; Availability bytes
.BANK 4 SLOT 0
.ORG $98F6
.SECTION "ReportCounts" FORCE
ReportCounts:
    .DW wTradeOwnedCount
    .DW wTradeGroupCount
    .DW wTradeTacticCount
    .DW wTradeRankCount
    .DW wTradeAreaCount
    .DW wTradeProductCount
ReportCountsEnd:
.ENDS

; Map offset and banks
.BANK 4 SLOT 0
.ORG $9932
.SECTION "ReportMaps" FORCE
ReportMaps:
    .DW $4253, $7EED
    .DW $4498, $7EED
    .DW $46FC, $7EED
    .DW $4960, $7EED
    .DW $4BBF, $7EED
    .DW $4E32, $7EED
ReportMapsEnd:
.ENDS

; Report tab positions
.BANK 4 SLOT 0
.ORG $9A0B
.SECTION "ReportTabPositions" FORCE
ReportTabPositions:
    .DW $0069
    .DW $006E
    .DW $0073
    .DW $0089
    .DW $008E
    .DW $0093
ReportTabPositionsEnd:
.ENDS

; Ring plane offsets
.BANK 4 SLOT 0
.ORG $A7F0
.SECTION "TargetPlanes" FORCE
TargetPlanes:
    .DW $1300
    .DW $1400
    .DW $1500
    .DW $1600
    .DW $1700
    .DW $1800
    .DW $1900
    .DW $1A00
    .DW $1B00
    .DW $1C00
    .DW $1D00
    .DW $1E00
    .DW $1F00
TargetPlanesEnd:
.ENDS

; Ring text offsets
.BANK 4 SLOT 0
.ORG $A80A
.SECTION "TargetTextBases" FORCE
TargetTextBases:
    .DW $0980
    .DW $0A00
    .DW $0A80
    .DW $0B00
    .DW $0B80
    .DW $0C00
    .DW $0C80
    .DW $0D00
    .DW $0D80
    .DW $0E00
    .DW $0E80
    .DW $0F00
    .DW $0F80
TargetTextBasesEnd:
.ENDS

; Three columns
.BANK 4 SLOT 0
.ORG $A824
.SECTION "TargetColumnX" FORCE
TargetColumnX:
    .DB $18, $68, $B8
    .DB $18, $68, $B8
    .DB $18, $68, $B8
TargetColumnXEnd:
.ENDS

; Cursor baselines
.BANK 4 SLOT 0
.ORG $A82D
.SECTION "TargetRowY" FORCE
TargetRowY:
    .DB $68, $68, $68
    .DB $78, $78, $78
    .DB $88, $88, $88
TargetRowYEnd:
.ENDS

; Ring plane offsets
.BANK 4 SLOT 0
.ORG $B334
.SECTION "ParticipantPlanes" FORCE
ParticipantPlanes:
    .DW $0B00
    .DW $0C00
    .DW $0D00
    .DW $0E00
    .DW $0F00
    .DW $1000
    .DW $1100
    .DW $1200
    .DW $1300
    .DW $1400
    .DW $1500
    .DW $1600
    .DW $1700
    .DW $1800
    .DW $1900
    .DW $1A00
    .DW $1B00
    .DW $1C00
    .DW $1D00
ParticipantPlanesEnd:
.ENDS

; Ring text offsets
.BANK 4 SLOT 0
.ORG $B35A
.SECTION "ParticipantTextBases" FORCE
ParticipantTextBases:
    .DW $0580
    .DW $0600
    .DW $0680
    .DW $0700
    .DW $0780
    .DW $0800
    .DW $0880
    .DW $0900
    .DW $0980
    .DW $0A00
    .DW $0A80
    .DW $0B00
    .DW $0B80
    .DW $0C00
    .DW $0C80
    .DW $0D00
    .DW $0D80
    .DW $0E00
    .DW $0E80
ParticipantTextBasesEnd:
.ENDS

; Three columns
.BANK 4 SLOT 0
.ORG $B380
.SECTION "ParticipantColumnX" FORCE
ParticipantColumnX:
    .DB $18, $68, $B8
    .DB $18, $68, $B8
    .DB $18, $68, $B8
    .DB $18, $68, $B8
    .DB $18, $68, $B8
ParticipantColumnXEnd:
.ENDS

; Cursor baselines
.BANK 4 SLOT 0
.ORG $B38F
.SECTION "ParticipantRowY" FORCE
ParticipantRowY:
    .DB $80, $80, $80
    .DB $90, $90, $90
    .DB $A0, $A0, $A0
    .DB $B0, $B0, $B0
    .DB $C0, $C0, $C0
ParticipantRowYEnd:
.ENDS

; Ring plane offsets
.BANK 4 SLOT 0
.ORG $B7D5
.SECTION "QualifiedPlanes" FORCE
QualifiedPlanes:
    .DW $0B00
    .DW $0C00
    .DW $0D00
    .DW $0E00
    .DW $0F00
    .DW $1000
    .DW $1100
    .DW $1200
    .DW $1300
    .DW $1400
    .DW $1500
    .DW $1600
    .DW $1700
    .DW $1800
    .DW $1900
    .DW $1A00
    .DW $1B00
    .DW $1C00
    .DW $1D00
QualifiedPlanesEnd:
.ENDS

; Ring text offsets
.BANK 4 SLOT 0
.ORG $B7FB
.SECTION "QualifiedTextBases" FORCE
QualifiedTextBases:
    .DW $0580
    .DW $0600
    .DW $0680
    .DW $0700
    .DW $0780
    .DW $0800
    .DW $0880
    .DW $0900
    .DW $0980
    .DW $0A00
    .DW $0A80
    .DW $0B00
    .DW $0B80
    .DW $0C00
    .DW $0C80
    .DW $0D00
    .DW $0D80
    .DW $0E00
    .DW $0E80
QualifiedTextBasesEnd:
.ENDS

; Three columns
.BANK 4 SLOT 0
.ORG $B821
.SECTION "QualifiedColumnX" FORCE
QualifiedColumnX:
    .DB $18, $68, $B8
    .DB $18, $68, $B8
    .DB $18, $68, $B8
    .DB $18, $68, $B8
    .DB $18, $68, $B8
QualifiedColumnXEnd:
.ENDS

; Cursor baselines
.BANK 4 SLOT 0
.ORG $B830
.SECTION "QualifiedRowY" FORCE
QualifiedRowY:
    .DB $80, $80, $80
    .DB $90, $90, $90
    .DB $A0, $A0, $A0
    .DB $B0, $B0, $B0
    .DB $C0, $C0, $C0
QualifiedRowYEnd:
.ENDS

; Venture tab positions
.BANK 4 SLOT 0
.ORG $BBCD
.SECTION "VentureTabPositions" FORCE
VentureTabPositions:
    .DW $0089
    .DW $008E
    .DW $0093
    .DW $0069
    .DW $006E
    .DW $0073
VentureTabPositionsEnd:
.ENDS
