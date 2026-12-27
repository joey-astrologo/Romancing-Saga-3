; Initial output offsets in a planar tile. Two-plane mode uses the first pair.
.BANK 3 SLOT 0
.ORG $2402
.SECTION "ArmyPlaneOffsets" FORCE
ArmyPlaneOffsets:
    .DW 0, 1, 16, 17
ArmyPlaneOffsetsEnd:
.ENDS
