; One eight-row mask per pass. Each adds four pixels to the previous coverage. Reader C1:2529.
.BANK 1 SLOT 0
.ORG $25A0
.SECTION "DissolveMasks" FORCE
DissolveMasks:
    .DB $80, $04, $00, $00, $10, $00, $40, $00
    .DB $80, $04, $20, $01, $10, $02, $40, $08
    .DB $90, $04, $22, $01, $50, $02, $44, $08
    .DB $90, $44, $22, $09, $50, $0A, $44, $28
    .DB $91, $44, $22, $49, $50, $2A, $44, $2A
    .DB $91, $54, $A2, $49, $54, $2A, $54, $2A
    .DB $95, $54, $AA, $49, $55, $2A, $55, $2A
    .DB $95, $55, $AA, $4B, $55, $AA, $55, $AA
    .DB $B5, $55, $AE, $4B, $75, $AA, $5D, $AA
    .DB $B5, $5D, $AE, $6B, $75, $AE, $5D, $EA
    .DB $B7, $5D, $EE, $6B, $77, $AE, $DD, $EA
    .DB $B7, $7D, $EE, $7B, $77, $EE, $DD, $EE
    .DB $F7, $7D, $EF, $7B, $7F, $EE, $DF, $EE
    .DB $F7, $7F, $EF, $FB, $7F, $EF, $DF, $FE
    .DB $FF, $7F, $FF, $FB, $FF, $EF, $FF, $FE
    .DB $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
DissolveMasksEnd:
.ENDS

; Image ID, transition method, reserved byte. Reader C1:214D.
.BANK 1 SLOT 0
.ORG $2620
.SECTION "PictureTransitions" FORCE
PictureTransitions:
    .DW $010F
    .DB $00, $00
    .DW $0110
    .DB $00, $00
    .DW $0111
    .DB $00, $00
    .DW $0136
    .DB $01, $00
    .DW $0137
    .DB $01, $00
    .DW $0138
    .DB $02, $00
    .DW $0139
    .DB $01, $00
    .DW $013A
    .DB $01, $00
    .DW $0126
    .DB $03, $00
    .DW $012B
    .DB $04, $00
    .DW $001D
    .DB $04, $00
PictureTransitionsEnd:
.ENDS

; Weapon selector by item flags bits 3..7 unless overridden. Reader C1:32E4.
.BANK 1 SLOT 0
.ORG $32EA
.SECTION "WeaponAnimations" FORCE
WeaponAnimations:
    .DB $01, $02, $05, $05, $03, $04, $04, $01
    .DB $00, $00, $00, $00, $00, $00, $00, $00
    .DB $06, $07, $06, $08, $0A, $09, $0B, $0C
    .DB $00, $00, $00, $00, $00, $00, $00, $00
WeaponAnimationsEnd:
.ENDS

; Y coordinates for the five party slots. Reader C1:70B2.
.BANK 1 SLOT 0
.ORG $70D1
.SECTION "ActorLineRows" FORCE
ActorLineRows:
    .DB $70, $50, $90, $30, $B0
ActorLineRowsEnd:
.ENDS

; Animation tile indices. Reader C1:BD97.
.BANK 1 SLOT 0
.ORG $BCAB
.SECTION "FourFrameIcon" FORCE
FourFrameIcon:
    .DB $26, $28, $2A, $2C
FourFrameIconEnd:
.ENDS

; Animation tile indices. Reader C1:BDC2.
.BANK 1 SLOT 0
.ORG $BCAF
.SECTION "ThreeFrameIcon" FORCE
ThreeFrameIcon:
    .DB $20, $22, $24
ThreeFrameIconEnd:
.ENDS

; Animation tile indices. Reader C1:BDEB.
.BANK 1 SLOT 0
.ORG $BCB2
.SECTION "FiveFrameIcon" FORCE
FiveFrameIcon:
    .DB $00, $02, $04, $02, $00
FiveFrameIconEnd:
.ENDS

; Animation tile indices. Reader C1:BE69.
.BANK 1 SLOT 0
.ORG $BCB7
.SECTION "EightFrameIcon" FORCE
EightFrameIcon:
    .DB $0A, $0C, $0E, $0C, $0A, $0C, $0E, $0C
EightFrameIconEnd:
.ENDS

; Low OBJ tile number for the six-bit cell index, by row. Reader C1:C28E.
.BANK 1 SLOT 0
.ORG $C2EB
.SECTION "EffectObjTiles" FORCE
EffectObjTiles:
    .DB $00, $02, $04, $06, $08, $0A, $0C, $0E
    .DB $20, $22, $24, $26, $28, $2A, $2C, $2E
    .DB $40, $42, $44, $46, $48, $4A, $4C, $4E
    .DB $60, $62, $64, $66, $68, $6A, $6C, $6E
    .DB $80, $82, $84, $86, $88, $8A, $8C, $8E
    .DB $A0, $A2, $A4, $A6, $A8, $AA, $AC, $AE
    .DB $C0, $C2, $C4, $C6, $C8, $CA, $CC, $CE
    .DB $E0, $E2, $E4, $E6, $E8, $EA, $EC, $EE
EffectObjTilesEnd:
.ENDS
