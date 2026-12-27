; Offset from 30:6002, one per visible slot. The next bytes begin
; TickMenuPlayClock. The index mask does not make 3 a valid slot.
.BANK 5 SLOT 0
.ORG $F321
.SECTION "SaveSlotOffsets" FORCE
SaveSlotOffsets:
    .DW $0000, $0AAA, $1554
SaveSlotOffsetsEnd:
.ENDS
