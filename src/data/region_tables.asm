; Initial view, top, bottom, left, right.
.BANK 3 SLOT 0
.ORG $3A00
.SECTION "RegionEntryHandlers" FORCE
RegionEntryHandlers:
    .DW FadeIntoRegion, EnterRegionTop, EnterRegionBottom, EnterRegionLeft, EnterRegionRight
RegionEntryHandlersEnd:
.ENDS

; Nonzero edge codes only. The reader subtracts two from the base.
.BANK 3 SLOT 0
.ORG $3C9E
.SECTION "RegionScrollHandlers" FORCE
RegionScrollHandlers:
    .DW RegionScrollUp, RegionScrollDown, RegionScrollLeft, RegionScrollRight
RegionScrollHandlersEnd:
.ENDS

; Dim in place or slide toward an edge.
.BANK 3 SLOT 0
.ORG $3D04
.SECTION "RegionExitHandlers" FORCE
RegionExitHandlers:
    .DW DimRegion, LeaveRegionTop, LeaveRegionBottom, LeaveRegionLeft, LeaveRegionRight
RegionExitHandlersEnd:
.ENDS

; Selection rectangle builders in row order.
.BANK 3 SLOT 0
.ORG $418F
.SECTION "RegionDiagnosticMarks" FORCE
RegionDiagnosticMarks:
    .DW MarkRegionTestPage, MarkRegionTestLeader, MarkRegionTestFlag, MarkRegionTestMenu, MarkRegionTestExit
RegionDiagnosticMarksEnd:
.ENDS

; Edit page, leader or flag. Last two rows invoke menu services.
.BANK 3 SLOT 0
.ORG $41DA
.SECTION "RegionDiagnosticActions" FORCE
RegionDiagnosticActions:
    .DW EditRegionTestPage, EditRegionTestLeader, EditRegionTestFlag, TestRegionServiceTen, TestRegionServiceZero
RegionDiagnosticActionsEnd:
.ENDS

; Repeat the pattern across each 16-scanline band.
.BANK 3 SLOT 0
.ORG $3C5C
.SECTION "RegionHorizontalWave" FORCE
RegionHorizontalWave:
    .DW 0,2,4,6,8,10,12,14,14,12,10,8,6,4,2,0
RegionHorizontalWaveEnd:
.ENDS

; Signed offsets added to BG3VOFS, rotated left each frame.
.BANK 3 SLOT 0
.ORG $3C7C
.SECTION "RegionVerticalWave" FORCE
RegionVerticalWave:
    .DW 0,$FFFF,$FFFE,$FFFD,$FFFE,$FFFF,0,1
    .DW 2,1,0,$FFFF,$FFFE,$FFFD,$FFFE,$FFFF
RegionVerticalWaveEnd:
.ENDS
