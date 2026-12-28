; Low OAM only. Loss pairs are row-major. List templates reserve four corners,
; then six groups of four and six single sprites. Scroll Y uses ReportSprites+17.
; Sprite x y tile flags
.BANK 4 SLOT 0
.ORG $7D64
.SECTION "DashboardSprites" FORCE
DashboardSprites:
    .DB $1C, $30, $00, $28
    .DB $CC, $30, $04, $2A
    .DB $0C, $70, $08, $2C
    .DB $0C, $B0, $0C, $2E
    .DB $E8, $C8, $EA, $30
    .DB $EA, $A8, $CC, $30
    .DB $EA, $A8, $CE, $30
    .DB $F0, $70, $E8, $B2
    .DB $F0, $90, $E8, $32
    .DB $90, $3C, $E6, $72
    .DB $B0, $3C, $E6, $32
DashboardSpritesEnd:
.ENDS

; Sprite x y tile flags
.BANK 4 SLOT 0
.ORG $C81F
.SECTION "LossSprites" FORCE
LossSprites:
    .DB $20, $A0, $C4, $36
    .DB $30, $A0, $C6, $36
    .DB $70, $A0, $C4, $36
    .DB $80, $A0, $C6, $36
    .DB $C0, $A0, $C4, $36
    .DB $D0, $A0, $C6, $36
    .DB $20, $B0, $C4, $36
    .DB $30, $B0, $C6, $36
    .DB $70, $B0, $C4, $36
    .DB $80, $B0, $C6, $36
    .DB $C0, $B0, $C4, $36
    .DB $D0, $B0, $C6, $36
    .DB $20, $C0, $C4, $36
    .DB $30, $C0, $C6, $36
    .DB $70, $C0, $C4, $36
    .DB $80, $C0, $C6, $36
    .DB $C0, $C0, $C4, $36
    .DB $D0, $C0, $C6, $36
LossSpritesEnd:
.ENDS

; Sprite x y tile flags
.BANK 4 SLOT 0
.ORG $C867
.SECTION "ReportSprites" FORCE
ReportSprites:
    .DB $01, $60, $C0, $02
    .DB $20, $60, $C0, $02
    .DB $01, $CE, $C0, $02
    .DB $20, $CE, $C0, $02
    .DB $20, $80, $EA, $30
    .DB $18, $80, $EA, $30
    .DB $10, $80, $EA, $30
    .DB $08, $80, $EA, $30
    .DB $20, $90, $EA, $30
    .DB $18, $90, $EA, $30
    .DB $10, $90, $EA, $30
    .DB $08, $90, $EA, $30
    .DB $20, $A0, $EA, $30
    .DB $18, $A0, $EA, $30
    .DB $10, $A0, $EA, $30
    .DB $08, $A0, $EA, $30
    .DB $20, $B0, $EA, $30
    .DB $18, $B0, $EA, $30
    .DB $10, $B0, $EA, $30
    .DB $08, $B0, $EA, $30
    .DB $20, $C0, $EA, $30
    .DB $18, $C0, $EA, $30
    .DB $10, $C0, $EA, $30
    .DB $08, $C0, $EA, $30
    .DB $20, $D0, $EA, $30
    .DB $18, $D0, $EA, $30
    .DB $10, $D0, $EA, $30
    .DB $08, $D0, $EA, $30
    .DB $10, $80, $EC, $30
    .DB $10, $90, $EC, $30
    .DB $10, $A0, $EC, $30
    .DB $10, $B0, $EC, $30
    .DB $10, $C0, $EC, $30
    .DB $10, $D0, $EC, $30
ReportSpritesEnd:
.ENDS

; Sprite x y tile flags
.BANK 4 SLOT 0
.ORG $C8EF
.SECTION "RankingSprites" FORCE
RankingSprites:
    .DB $01, $60, $C0, $02
    .DB $20, $60, $C0, $02
    .DB $01, $D0, $C0, $02
    .DB $20, $D0, $C0, $02
    .DB $01, $80, $CE, $30
    .DB $01, $80, $CC, $30
    .DB $00, $00, $00, $00
    .DB $00, $00, $00, $00
    .DB $01, $90, $CE, $30
    .DB $01, $90, $CC, $30
    .DB $00, $00, $00, $00
    .DB $00, $00, $00, $00
    .DB $01, $A0, $CE, $30
    .DB $01, $A0, $CC, $30
    .DB $00, $00, $00, $00
    .DB $00, $00, $00, $00
    .DB $01, $B0, $CE, $30
    .DB $01, $B0, $CC, $30
    .DB $00, $00, $00, $00
    .DB $00, $00, $00, $00
    .DB $01, $C0, $CE, $30
    .DB $01, $C0, $CC, $30
    .DB $00, $00, $00, $00
    .DB $00, $00, $00, $00
    .DB $01, $D0, $CE, $30
    .DB $01, $D0, $CC, $30
    .DB $00, $00, $00, $00
    .DB $00, $00, $00, $00
    .DB $10, $80, $EC, $30
    .DB $10, $90, $EC, $30
    .DB $10, $A0, $EC, $30
    .DB $10, $B0, $EC, $30
    .DB $10, $C0, $EC, $30
    .DB $10, $D0, $EC, $30
RankingSpritesEnd:
.ENDS
