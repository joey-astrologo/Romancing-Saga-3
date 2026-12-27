; Actor pose. Read at C5:E271.
.BANK 5 SLOT 0
.ORG $E496
.SECTION "MenuPoses" FORCE
MenuPoses:
; Four rows of three per frame. FF leaves a hole.
    .DB $00, $01, $02, $03, $04, $05, $13, $14, $15, $23, $24, $25
    .DB $00, $01, $02, $10, $11, $12, $20, $21, $22, $30, $31, $32
    .DB $00, $01, $02, $06, $07, $08, $16, $17, $18, $26, $27, $28
    .DB $00, $01, $02, $10, $11, $12, $20, $21, $22, $30, $31, $32
    .DB $09, $0A, $0B, $19, $1A, $1B, $29, $2A, $2B, $39, $3A, $3B
    .DB $09, $0A, $0B, $0C, $0D, $0E, $1C, $1D, $1E, $2C, $2D, $2E
    .DB $09, $0A, $0B, $3C, $3D, $3E, $4C, $4D, $4E, $5C, $5D, $5E
    .DB $09, $0A, $0B, $0C, $0D, $0E, $1C, $1D, $1E, $2C, $2D, $2E
    .DB $36, $37, $38, $46, $47, $48, $56, $57, $58, $66, $67, $68
    .DB $49, $4A, $4B, $59, $5A, $5B, $69, $6A, $6B, $79, $7A, $7B
    .DB $36, $37, $38, $6C, $6D, $6E, $7C, $7D, $7E, $76, $77, $78
    .DB $49, $4A, $4B, $59, $5A, $5B, $69, $6A, $6B, $79, $7A, $7B
    .DB $09, $0A, $0B, $19, $1A, $1B, $29, $2A, $2B, $39, $3A, $3B
    .DB $09, $0A, $0B, $0F, $3F, $1B, $1F, $4F, $2B, $2F, $5F, $3B
    .DB $49, $4A, $4B, $59, $5A, $5B, $69, $6A, $6B, $79, $7A, $7B
    .DB $89, $8A, $8B, $99, $9A, $9B, $A9, $AA, $AB, $B9, $BA, $BB
    .DB $86, $87, $88, $96, $97, $98, $A6, $A7, $A8, $B6, $B7, $B8
    .DB $86, $87, $88, $96, $6F, $98, $A6, $A7, $A8, $B6, $B7, $B8
    .DB $C3, $C4, $C5, $C6, $C7, $C8, $C9, $CA, $CB, $CC, $CD, $CE
    .DB $FF, $FF, $FF, $8C, $8D, $8E, $9C, $9D, $9E, $7F, $8F, $9F
    .DB $00, $01, $02, $0C, $0D, $0E, $0F, $10, $11, $12, $13, $14
    .DB $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0A, $0B
    .DB $00, $01, $02, $15, $16, $17, $18, $19, $1A, $1B, $1C, $1D
    .DB $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0A, $0B
    .DB $3C, $3D, $3E, $3F, $40, $41, $42, $43, $44, $45, $46, $47
    .DB $3C, $3D, $3E, $48, $49, $4A, $4B, $4C, $4D, $4E, $4F, $50
    .DB $3C, $3D, $3E, $51, $52, $53, $54, $55, $56, $57, $58, $59
    .DB $3C, $3D, $3E, $48, $49, $4A, $4B, $4C, $4D, $4E, $4F, $50
MenuPosesEnd:
.ENDS

; Reflected pose. Read at C5:E30E.
.BANK 5 SLOT 0
.ORG $E5E6
.SECTION "MirrorPoses" FORCE
MirrorPoses:
; Four rows of three per frame. Bit seven reflects a tile.
    .DB $00, $01, $02, $0A, $0B, $0C, $0D, $0E, $0F, $10, $11, $12
    .DB $00, $01, $02, $03, $04, $05, $87, $06, $07, $89, $08, $09
    .DB $00, $01, $02, $8C, $0B, $8A, $8F, $8E, $8D, $92, $91, $90
    .DB $00, $01, $02, $03, $04, $05, $87, $06, $07, $89, $08, $09
MirrorPosesEnd:
.ENDS

; Alternate pose indices. Read at C5:E23B.
.BANK 5 SLOT 0
.ORG $E616
.SECTION "MenuPoseMap" FORCE
MenuPoseMap:
    .DB $14, $15, $16, $17, $19, $1A, $1B, $18, $19, $1A, $1B, $18, $19, $1A, $1B, $18, $19, $19, $18
MenuPoseMapEnd:
.ENDS

; Vertical offsets. Read at C5:E07E.
.BANK 5 SLOT 0
.ORG $E629
.SECTION "MenuPoseY" FORCE
MenuPoseY:
    .DB $00, $FF, $00, $FF, $00, $FF, $00, $FF, $00, $01, $00, $01, $00, $00, $01, $00, $00, $00, $FF, $00
MenuPoseYEnd:
.ENDS
