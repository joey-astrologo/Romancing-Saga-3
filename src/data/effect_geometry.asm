; Angle bytes by result count (row) and sequence index. Scale by four. Reader C1:6A56.
.BANK 1 SLOT 0
.ORG $6A70
.SECTION "PartyAngles" FORCE
PartyAngles:
    .DB $C0, $00, $00, $00, $00
    .DB $E0, $A0, $00, $00, $00
    .DB $C0, $F0, $90, $00, $00
    .DB $F0, $B0, $30, $70, $00
    .DB $C0, $F0, $90, $20, $60
PartyAnglesEnd:
.ENDS

; Angle bytes by result count (row) and sequence index. Scale by four. Reader C1:6A5C.
.BANK 1 SLOT 0
.ORG $6A89
.SECTION "EnemyAngles" FORCE
EnemyAngles:
    .DB $40, $00, $00, $00, $00
    .DB $20, $60, $00, $00, $00
    .DB $40, $10, $70, $00, $00
    .DB $10, $50, $D0, $90, $00
    .DB $40, $10, $70, $E0, $A0
EnemyAnglesEnd:
.ENDS

; Count, then radius, phase, signed X and Y offsets in each record. Reader C1:6B33.
.BANK 1 SLOT 0
.ORG $6C5B
.SECTION "SingleWindowA" FORCE
SingleWindowA:
    .DB $04
    .DB $08
    .DW $0000, $0000, $FFE8
    .DB $0A
    .DW $0100, $0018, $0000
    .DB $0C
    .DW $0200, $0000, $0018
    .DB $0E
    .DW $0300, $FFE8, $0000
SingleWindowAEnd:
.ENDS

; Count, then radius, phase, signed X and Y offsets in each record. Reader C1:6B3C.
.BANK 1 SLOT 0
.ORG $6C78
.SECTION "SingleWindowB" FORCE
SingleWindowB:
    .DB $04
    .DB $0E
    .DW $0080, $0018, $FFE8
    .DB $0A
    .DW $0180, $0018, $0018
    .DB $08
    .DW $0280, $FFE8, $FFE8
    .DB $0C
    .DW $0380, $FFE8, $0018
SingleWindowBEnd:
.ENDS

; Count, then radius, phase, signed X and Y offsets in each record. Reader C1:6B74.
.BANK 1 SLOT 0
.ORG $6C95
.SECTION "PairWindowA" FORCE
PairWindowA:
    .DB $04
    .DB $0A
    .DW $0070, $0018, $FFE8
    .DB $08
    .DW $0190, $0018, $0018
    .DB $0C
    .DW $0290, $FFE8, $FFE8
    .DB $0E
    .DW $0370, $FFE8, $0018
PairWindowAEnd:
.ENDS

; Count, then radius, phase, signed X and Y offsets in each record. Reader C1:6B7D.
.BANK 1 SLOT 0
.ORG $6CB2
.SECTION "PairWindowB" FORCE
PairWindowB:
    .DB $04
    .DB $0C
    .DW $0090, $0018, $FFE8
    .DB $0E
    .DW $0170, $0018, $0018
    .DB $0A
    .DW $0270, $FFE8, $FFE8
    .DB $08
    .DW $0390, $FFE8, $0018
PairWindowBEnd:
.ENDS

; Count, then radius, phase, signed X and Y offsets in each record. Reader C1:6C47.
.BANK 1 SLOT 0
.ORG $6CCF
.SECTION "TripleWindowA" FORCE
TripleWindowA:
    .DB $04
    .DB $20
    .DW $0000, $0000, $FFF0
    .DB $20
    .DW $0100, $0010, $0000
    .DB $20
    .DW $0200, $0000, $0010
    .DB $20
    .DW $0300, $FFF0, $0000
TripleWindowAEnd:
.ENDS

; Count, then radius, phase, signed X and Y offsets in each record. Reader C1:6C50.
.BANK 1 SLOT 0
.ORG $6CEC
.SECTION "TripleWindowB" FORCE
TripleWindowB:
    .DB $04
    .DB $20
    .DW $0080, $0010, $FFF0
    .DB $20
    .DW $0180, $0010, $0010
    .DB $20
    .DW $0280, $FFF0, $FFF0
    .DB $20
    .DW $0380, $FFF0, $0010
TripleWindowBEnd:
.ENDS

; Five sets of five X/Y coordinates. The last pair in each set belongs to method AA 12.3. Reader C1:723C.
.BANK 1 SLOT 0
.ORG $7253
.SECTION "TargetPoints" FORCE
TargetPoints:
    .DB $64, $00
    .DB $32, $E0
    .DB $FF, $84
    .DB $00, $58
    .DB $96, $E0
    .DB $FF, $58
    .DB $C8, $E0
    .DB $96, $00
    .DB $00, $B0
    .DB $32, $E0
    .DB $64, $E0
    .DB $32, $00
    .DB $96, $E0
    .DB $FF, $B0
    .DB $C8, $00
    .DB $00, $84
    .DB $FF, $2C
    .DB $96, $E0
    .DB $00, $2C
    .DB $FF, $84
    .DB $C8, $00
    .DB $FF, $2C
    .DB $00, $B0
    .DB $64, $E0
    .DB $64, $00
TargetPointsEnd:
.ENDS

; Word displacement per sixteen-line HDMA band. Reader C1:782E.
.BANK 1 SLOT 0
.ORG $7843
.SECTION "BandIncrements" FORCE
BandIncrements:
    .DW $0002
    .DW $0005
    .DW $0004
    .DW $0002
    .DW $0003
    .DW $0005
    .DW $0002
    .DW $0004
    .DW $0003
    .DW $0002
    .DW $0005
    .DW $0002
    .DW $0004
    .DW $0003
BandIncrementsEnd:
.ENDS

; One period of signed-magnitude samples. Zero is unsigned in both halves. Reader C1:7FD0.
.BANK 1 SLOT 0
.ORG $805C
.SECTION "ColumnWaveCycle" FORCE
ColumnWaveCycle:
    .DB $00, $05, $09, $0C, $0E, $0F, $10, $0F
    .DB $0E, $0C, $09, $05, $00, $85, $89, $8C
    .DB $8E, $8F, $90, $8F, $8E, $8C, $89, $85
ColumnWaveCycleEnd:
.ENDS

; Center X/Y, phase, radius, reserved byte and angular step. Reader C1:8423.
.BANK 1 SLOT 0
.ORG $84E1
.SECTION "PerspectiveSequence" FORCE
PerspectiveSequence:
    .DW $0018, $0008, $0000
    .DB $B4, $00
    .DW $0014
    .DW $0010, $0010, $0317
    .DB $5A, $00
    .DW $000A
    .DW $0010, $0010, $01C4
    .DB $3C, $00
    .DW $0008
    .DW $0030, $0010, $00E2
    .DB $78, $00
    .DW $000A
    .DW $0018, $0018, $02A6
    .DB $46, $00
    .DW $000C
    .DW $0010, $0010, $0071
    .DB $64, $00
    .DW $0008
    .DW $0010, $0010, $0235
    .DB $50, $00
    .DW $000E
    .DW $0010, $0010, $0388
    .DB $8C, $00
    .DW $000A
    .DW $0010, $0010, $0153
    .DB $A0, $00
    .DW $0008
    .DW $0018, $0018, $0000
    .DB $00, $00
    .DW $0000
PerspectiveSequenceEnd:
.ENDS

; Radius, initial phase and radius increment. Phase also supplies angular step. Reader C1:854F.
.BANK 1 SLOT 0
.ORG $85C4
.SECTION "OrbitChildren" FORCE
OrbitChildren:
    .DB $29
    .DW $028C
    .DB $03
    .DB $34
    .DW $0018
    .DB $02
    .DB $2C
    .DW $008A
    .DB $01
    .DB $3B
    .DW $01CE
    .DB $02
    .DB $41
    .DW $0337
    .DB $03
    .DB $34
    .DW $019B
    .DB $02
    .DB $2E
    .DW $024E
    .DB $01
    .DB $18
    .DW $00E9
    .DB $02
    .DB $3F
    .DW $035C
    .DB $03
    .DB $1C
    .DW $012E
    .DB $02
    .DB $28
    .DW $0218
    .DB $01
    .DB $20
    .DW $0045
    .DB $02
    .DB $3F
    .DW $0361
    .DB $03
    .DB $2B
    .DW $0273
    .DB $02
OrbitChildrenEnd:
.ENDS

; Three byte offsets into four interleaved coordinate pairs. Reader C1:A4E9.
.BANK 1 SLOT 0
.ORG $A54F
.SECTION "TrianglePointOffsets" FORCE
TrianglePointOffsets:
    .DW $0000, $0002, $0004
    .DW $0000, $0004, $0006
    .DW $0000, $0002, $0006
    .DW $0002, $0004, $0006
TrianglePointOffsetsEnd:
.ENDS
