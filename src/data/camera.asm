; Each pair is a 16-bit countdown mask followed by a positive
; pixel step. The direction routines apply the sign at runtime.
.BANK 0 SLOT 0
.ORG $82DD
.SECTION "CameraPaces" FORCE
CameraPaces:
    .DW $AAAA, 1
    .DW $00FF, 1
    .DW $000F, 2
    .DW $0003, 4
    .DW $0001, 6
    .DW $0001, 8
CameraPacesEnd:
.ENDS

; Style bit 6 replaces one layer's mask and step.
.BANK 0 SLOT 0
.ORG $82F5
.SECTION "SecondaryCameraPaces" FORCE
SecondaryCameraPaces:
    .DW $2A2A, 1
    .DW $0077, 1
    .DW $0007, 2
    .DW $0003, 3
    .DW $0003, 3
    .DW $0003, 3
SecondaryCameraPacesEnd:
.ENDS

; Both C0:8591 and C0:85B2 use twice the heading as the index.
.BANK 0 SLOT 0
.ORG $85B5
.SECTION "CameraHeadings" FORCE
CameraHeadings:
    .DW CheckNorthCamera, CheckSouthCamera, CheckWestCamera, CheckEastCamera
    .DW ScrollNorthWest, ScrollSouthWest, ScrollSouthEast, ScrollNorthEast
    .DW ScrollNorthWest, ScrollSouthWest, ScrollSouthEast, ScrollNorthEast
    .DW ScrollNorthWest, ScrollSouthWest, ScrollSouthEast, ScrollNorthEast
    .DW SteadyNorthScroll, SteadySouthScroll, SteadyWestScroll, SteadyEastScroll
    .DW SteadyNorthScroll, SteadySouthScroll, SteadyWestScroll, SteadyEastScroll
    .DW IgnoreCameraStep, IgnoreCameraStep, IgnoreCameraStep, IgnoreCameraStep
CameraHeadingsEnd:
.ENDS
