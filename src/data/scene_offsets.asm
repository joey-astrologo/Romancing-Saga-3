; Four streams write alternating bytes in the two halves of each tile.
.BANK 42 SLOT 0
.ORG $B242
.SECTION "ScenePlaneOffsets" FORCE
ScenePlaneOffsets:
    .DW 0, 1, 16, 17
ScenePlaneOffsetsEnd:
.ENDS
