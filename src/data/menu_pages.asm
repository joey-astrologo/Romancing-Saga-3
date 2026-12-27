; Menu page bytes. Read at C5:DB4A.
.BANK 5 SLOT 0
.ORG $F510
.SECTION "CommandPage" FORCE
CommandPage:
; Column, row, width and menu A index. FF index introduces a tile word.
    .DB $12, $03, $03, $00
    .DB $12, $05, $03, $01
    .DB $12, $07, $03, $02
    .DB $12, $09, $03, $03
    .DB $12, $0D, $03, $04
    .DB $12, $0F, $03, $05
    .DB $12, $11, $03, $06
    .DB $12, $14, $04, $07
    .DB $12, $16, $04, $08
    .DB $12, $18, $04, $09
    .DB $1B, $18, $01, $0A
    .DB $16, $14, $0A, $FF
    .DW $0200
    .DB $16, $16, $0A, $FF
    .DW $0228
    .DB $FF
CommandPageEnd:
.ENDS

; Menu page bytes. Read at C5:DB8C.
.BANK 5 SLOT 0
.ORG $F549
.SECTION "StatusPage" FORCE
StatusPage:
; Column, row, width and menu A index. FF index introduces a tile word.
    .DB $1A, $02, $03, $0B
    .DB $11, $06, $03, $0C
    .DB $17, $06, $06, $0D
    .DB $12, $08, $03, $01
    .DB $12, $0A, $03, $02
    .DB $18, $08, $01, $15
    .DB $18, $0A, $01, $15
    .DB $11, $0C, $03, $0E
    .DB $11, $0E, $03, $0F
    .DB $11, $10, $03, $10
    .DB $11, $12, $03, $11
    .DB $11, $14, $03, $12
    .DB $11, $16, $03, $13
    .DB $11, $18, $03, $14
    .DB $11, $02, $08, $FF
    .DW $0200
    .DB $1D, $02, $02, $FF
    .DW $0220
    .DB $FF
StatusPageEnd:
.ENDS

; Menu page bytes. Read at C5:DBAA.
.BANK 5 SLOT 0
.ORG $F58E
.SECTION "NameFieldPage" FORCE
NameFieldPage:
; Column, row, width and menu B index. FF index introduces a tile word.
    .DB $07, $03, $08, $FF
    .DW $009A
    .DB $FF
NameFieldPageEnd:
.ENDS

; Menu page bytes. Read at C5:DBC2.
.BANK 5 SLOT 0
.ORG $F595
.SECTION "DetailPage" FORCE
DetailPage:
; Column, row, width and menu B index. FF index introduces a tile word.
    .DB $02, $06, $03, $0B
    .DB $02, $0E, $03, $0C
    .DB $07, $02, $08, $FF
    .DW $009A
    .DB $FF
DetailPageEnd:
.ENDS

; Menu page bytes. Read at C5:DBD5.
.BANK 5 SLOT 0
.ORG $F5A4
.SECTION "PartyPage" FORCE
PartyPage:
; Column, row, width and menu A index. FF index introduces a tile word.
    .DB $12, $01, $03, $03
    .DB $FF
PartyPageEnd:
.ENDS

; Menu page bytes. Read at C5:DBF3.
.BANK 5 SLOT 0
.ORG $F5A9
.SECTION "FooterPage" FORCE
FooterPage:
; Column, row, width and menu A index. FF index introduces a tile word.
    .DB $04, $02, $03, $06
    .DB $10, $07, $04, $08
    .DB $10, $05, $05, $FF
    .DW $0380
    .DB $14, $07, $0A, $FF
    .DW $0228
    .DB $FF
FooterPageEnd:
.ENDS

; Menu page bytes. Read at C5:DAF9.
.BANK 5 SLOT 0
.ORG $F5BE
.SECTION "TacticsPage" FORCE
TacticsPage:
; Column, row, width and menu B index. FF index introduces a tile word.
    .DB $04, $0A, $02, $FF
    .DW $0388
    .DB $06, $0A, $01, $FF
    .DW $002A
    .DB $11, $0A, $02, $FF
    .DW $0390
    .DB $13, $0A, $01, $FF
    .DW $002A
    .DB $08, $0A, $06, $FF
    .DW $00BA
    .DB $08, $0C, $06, $FF
    .DW $00D2
    .DB $15, $0A, $06, $FF
    .DW $00EA
    .DB $15, $0C, $06, $FF
    .DW $0102
    .DB $15, $0E, $06, $FF
    .DW $011A
    .DB $15, $10, $06, $FF
    .DW $0132
    .DB $15, $12, $06, $FF
    .DW $014A
    .DB $15, $14, $06, $FF
    .DW $0162
    .DB $FF
TacticsPageEnd:
.ENDS

; Menu page bytes. Read at C5:DB11.
.BANK 5 SLOT 0
.ORG $F613
.SECTION "TacticsLeft" FORCE
TacticsLeft:
; Column, row, width and menu B index. FF index introduces a tile word.
    .DB $04, $0A, $02, $FF
    .DW $0388
    .DB $06, $0A, $01, $FF
    .DW $002A
    .DB $08, $0A, $06, $FF
    .DW $00BA
    .DB $08, $0C, $06, $FF
    .DW $00D2
    .DB $FF
TacticsLeftEnd:
.ENDS

; Menu page bytes. Read at C5:DB29.
.BANK 5 SLOT 0
.ORG $F62C
.SECTION "TacticsRight" FORCE
TacticsRight:
; Column, row, width and menu B index. FF index introduces a tile word.
    .DB $11, $0A, $02, $FF
    .DW $0390
    .DB $13, $0A, $01, $FF
    .DW $002A
    .DB $15, $0A, $06, $FF
    .DW $00EA
    .DB $15, $0C, $06, $FF
    .DW $0102
    .DB $15, $0E, $06, $FF
    .DW $011A
    .DB $15, $10, $06, $FF
    .DW $0132
    .DB $15, $12, $06, $FF
    .DW $014A
    .DB $15, $14, $06, $FF
    .DW $0162
    .DB $FF
TacticsRightEnd:
.ENDS
