; Mode including third source flag, two F9 selectors, third selector (F9 if bit 7, E2 otherwise). Reader C1:08AB.
.BANK 1 SLOT 0
.ORG $0E74
.SECTION "BackdropLayers" FORCE
BackdropLayers:
    .DB $00, $3E, $3F, $00
    .DB $00, $A5, $A6, $00
    .DB $00, $42, $46, $00
    .DB $95, $A0, $A1, $A4
    .DB $00, $6B, $6C, $02
    .DB $00, $20, $26, $02
    .DB $00, $B0, $22, $02
    .DB $00, $B2, $B3, $02
    .DB $82, $1E, $1F, $1B
    .DB $81, $1E, $1F, $61
    .DB $00, $B9, $00, $01
    .DB $03, $18, $19, $01
    .DB $00, $08, $09, $03
    .DB $00, $08, $17, $03
    .DB $00, $12, $13, $03
    .DB $00, $80, $81, $07
    .DB $00, $89, $8A, $04
    .DB $20, $08, $17, $03
    .DB $00, $75, $2A, $04
    .DB $07, $A5, $A6, $00
    .DB $00, $7B, $78, $05
    .DB $00, $7D, $7E, $05
    .DB $00, $37, $7F, $05
    .DB $C0, $58, $59, $BB
    .DB $03, $18, $19, $01
    .DB $00, $C0, $C1, $01
    .DB $00, $5C, $5D, $01
    .DB $00, $5E, $5F, $01
    .DB $04, $5E, $5F, $06
    .DB $00, $5E, $5F, $06
    .DB $20, $08, $17, $03
    .DB $86, $58, $59, $BB
    .DB $00, $B4, $B6, $02
    .DB $80, $6F, $90, $6D
    .DB $00, $92, $93, $02
    .DB $86, $58, $59, $5B
    .DB $30, $1C, $1D, $00
    .DB $80, $C0, $BC, $BE
    .DB $0A, $0D, $0E, $07
    .DB $00, $80, $81, $07
    .DB $00, $39, $38, $00
    .DB $00, $03, $3A, $00
    .DB $00, $B2, $B3, $02
    .DB $80, $20, $26, $22
    .DB $80, $1E, $1F, $61
    .DB $0B, $2F, $8D, $04
    .DB $00, $49, $00, $07
    .DB $00, $68, $69, $00
    .DB $80, $20, $21, $23
    .DB $00, $63, $65, $00
    .DB $6C, $63, $65, $00
    .DB $50, $63, $64, $00
    .DB $50, $63, $64, $00
BackdropLayersEnd:
.ENDS

; Mode override and backdrop index. Reader C1:0909.
.BANK 1 SLOT 0
.ORG $0F48
.SECTION "BackdropSubstitutes" FORCE
BackdropSubstitutes:
    .DB $43, $0B
    .DB $44, $1C
    .DB $46, $1F
    .DB $40, $0F
BackdropSubstitutesEnd:
.ENDS

; Mode override and backdrop index. Reader C1:08CB.
.BANK 1 SLOT 0
.ORG $0F50
.SECTION "BackdropVariants" FORCE
BackdropVariants:
    .DB $02, $08
    .DB $08, $0B
    .DB $09, $08
    .DB $02, $08
    .DB $00, $02
    .DB $00, $0E
    .DB $00, $0E
BackdropVariantsEnd:
.ENDS
