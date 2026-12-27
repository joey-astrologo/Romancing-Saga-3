; Path bytes. Read at C5:C772.
.BANK 5 SLOT 0
.ORG $C680
.SECTION "BracketPaths" FORCE
BracketPaths:
; Shared between halves. F0, F1 and F2 precede column, row, mask triples.
; Path 1
    .DB $F0
    .DB $F1
    .DB $00, $00, $08
    .DB $01, $00, $08
    .DB $02, $00, $0C
    .DB $02, $01, $08
    .DB $03, $01, $08
    .DB $F2
    .DB $03, $01, $0C
    .DB $03, $02, $08
    .DB $03, $03, $08
    .DB $03, $04, $08
; Path 2
    .DB $F0
    .DB $00, $02, $08
    .DB $01, $02, $0C
    .DB $01, $03, $04
    .DB $02, $03, $08
    .DB $F1
    .DB $02, $03, $0C
    .DB $02, $02, $88
    .DB $03, $01, $08
    .DB $F2
    .DB $03, $01, $0C
    .DB $03, $02, $08
    .DB $03, $03, $08
    .DB $03, $04, $08
; Path 3
    .DB $F0
    .DB $00, $04, $08
    .DB $01, $04, $0C
    .DB $01, $03, $84
    .DB $02, $03, $08
    .DB $F1
    .DB $02, $03, $0C
    .DB $02, $02, $88
    .DB $03, $01, $08
    .DB $F2
    .DB $03, $01, $0C
    .DB $03, $02, $08
    .DB $03, $03, $08
    .DB $03, $04, $08
; Path 4
    .DB $F0
    .DB $00, $06, $08
    .DB $01, $06, $0C
    .DB $01, $07, $04
    .DB $02, $07, $08
    .DB $F1
    .DB $02, $07, $0C
    .DB $02, $08, $08
    .DB $03, $08, $08
    .DB $F2
    .DB $03, $08, $0C
    .DB $03, $07, $88
    .DB $03, $06, $88
    .DB $03, $05, $88
; Path 5
    .DB $F0
    .DB $00, $08, $08
    .DB $01, $08, $0C
    .DB $01, $07, $84
    .DB $02, $07, $08
    .DB $F1
    .DB $02, $07, $0C
    .DB $02, $08, $08
    .DB $03, $08, $08
    .DB $F2
    .DB $03, $08, $0C
    .DB $03, $07, $88
    .DB $03, $06, $88
    .DB $03, $05, $88
; Path 6
    .DB $F0
    .DB $F1
    .DB $00, $0A, $08
    .DB $01, $0A, $08
    .DB $02, $0A, $0C
    .DB $02, $09, $88
    .DB $03, $08, $08
    .DB $F2
    .DB $03, $08, $0C
    .DB $03, $07, $88
    .DB $03, $06, $88
    .DB $03, $05, $88
    .DB $F0
BracketPathsEnd:
.ENDS

; Grid row. Read at C5:C9A0.
.BANK 5 SLOT 0
.ORG $C8EB
.SECTION "BracketGrid" FORCE
BracketGrid:
    .DB $01, $01, $03, $00
    .DB $00, $00, $05, $0D
    .DB $01, $03, $05, $0F
    .DB $00, $06, $04, $0F
    .DB $02, $04, $00, $0F
    .DB $00, $00, $00, $0F
    .DB $01, $03, $00, $0F
    .DB $00, $06, $03, $0F
    .DB $02, $04, $05, $0E
    .DB $00, $00, $05, $00
    .DB $02, $02, $04, $00
BracketGridEnd:
.ENDS

; Base tile. Read at C5:C9B8.
.BANK 5 SLOT 0
.ORG $C917
.SECTION "BracketCells" FORCE
BracketCells:
    .DW $0000, $0382, $8382, $03A6, $83A6, $03DA, $03DA
BracketCellsEnd:
.ENDS

; Icon pairs. Read at C5:E807.
.BANK 5 SLOT 0
.ORG $E84D
.SECTION "MenuIcons" FORCE
MenuIcons:
    .DB $52, $06
    .DB $54, $06
    .DB $56, $06
    .DB $58, $06
    .DB $5A, $06
    .DB $5C, $06
    .DB $5E, $06
    .DB $70, $06
    .DB $72, $06
    .DB $74, $06
    .DB $76, $06
    .DB $78, $06
    .DB $7A, $06
    .DB $7C, $06
    .DB $7E, $06
    .DB $90, $06
    .DB $92, $06
    .DB $94, $06
    .DB $96, $06
    .DB $98, $06
    .DB $9A, $06
    .DB $9C, $06
    .DB $9E, $06
    .DB $B0, $06
    .DB $B2, $06
    .DB $B4, $06
    .DB $B6, $06
    .DB $B8, $06
    .DB $BA, $06
    .DB $BC, $06
    .DB $BE, $06
    .DB $D0, $06
    .DB $D2, $06
    .DB $D4, $06
    .DB $D6, $06
    .DB $D8, $06
    .DB $DA, $06
    .DB $DC, $06
    .DB $DE, $06
MenuIconsEnd:
.ENDS
