; 48-byte records at FE:0600. Script recruitment excludes ID 2F.
; Preserve slot numbering, including the repeated variant rows.
; The last two bytes are kept even though FF:6A37 stops at +2D.
.DEFINE LevelScales $80
.DEFINE HealthScales $8000
.DEFINE EmptyAbility $FF
.DEFINE NoGear $FF
.BANK 62 SLOT 0
.ORG $0600
.SECTION "MemberTemplates" FORCE
MemberTemplates:
; ID 00
    .DB 1, 0, 149  ; type, title, flags
    .DW HealthScales+80  ; HP
    .DB 10  ; LP
    .DB 19, 17, 15, 16, 15, 23, 12  ; base stats
    .DB LevelScales+2, 0, 0, 0, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 1, 1  ; fields 32 and 36
    .DB $0F, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $08, NoGear, NoGear, $00, $90, $C0, NoGear, NoGear  ; equipment
    .DB 2, 0, 2, 0, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 01
    .DB 4, 0, 85  ; type, title, flags
    .DW HealthScales+85  ; HP
    .DB 10  ; LP
    .DB 16, 18, 20, 12, 17, 16, 22  ; base stats
    .DB 0, LevelScales+1, 0, 0, LevelScales+3  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 3, 8  ; fields 32 and 36
    .DB $38, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $1E, NoGear, NoGear, $00, $90, $C0, NoGear, NoGear  ; equipment
    .DB 2, 3, 3, 2, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 02
    .DB 5, 0, 87  ; type, title, flags
    .DW HealthScales+70  ; HP
    .DB 10  ; LP
    .DB 18, 16, 19, 15, 21, 11, 19  ; base stats
    .DB 0, 0, LevelScales+0, LevelScales+1, 0  ; weapon levels
    .DB 64, 0, 0  ; school selectors and levels, level 30
    .DB 4, 7  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $43, NoGear, NoGear, $00, $A8, $C0, NoGear, NoGear  ; equipment
    .DB 9, 0, 3, 6, 255, 255, 0  ; traits
    .DB 7, 255  ; trailing pair
; ID 03
    .DB 3, 0, 149  ; type, title, flags
    .DW HealthScales+75  ; HP
    .DB 10  ; LP
    .DB 15, 14, 16, 17, 22, 16, 19  ; base stats
    .DB LevelScales+1, LevelScales+1, LevelScales+2, LevelScales+2, LevelScales+1  ; weapon levels
    .DB 98, 0, LevelScales+0  ; school selectors and levels, level 30
    .DB 5, 6  ; fields 32 and 36
    .DB $6E, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $43, $39, NoGear, $01, $90, $AB, $C0, NoGear  ; equipment
    .DB 2, 4, 4, 5, 255, 255, 0  ; traits
    .DB 7, 255  ; trailing pair
; ID 04
    .DB 6, 1, 152  ; type, title, flags
    .DW HealthScales+170  ; HP
    .DB 10  ; LP
    .DB 19, 14, 21, 15, 16, 18, 19  ; base stats
    .DB LevelScales+7, 2, LevelScales+1, 0, LevelScales+2  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 0, 1  ; fields 32 and 36
    .DB $0F, $11, $6E, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $0B, $39, NoGear, $00, $91, $A8, $C0, NoGear  ; equipment
    .DB 10, 3, 0, 0, 8, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 05
    .DB 2, 2, 150  ; type, title, flags
    .DW HealthScales+145  ; HP
    .DB 10  ; LP
    .DB 16, 17, 19, 17, 17, 21, 17  ; base stats
    .DB LevelScales+2, 3, LevelScales+7, 2, 0  ; weapon levels
    .DB 0, 5, LevelScales+5  ; school selectors and levels, level 30
    .DB 2, 5  ; fields 32 and 36
    .DB $5E, $61, $4A, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $32, $01, $2E, $05, $68, $C0, NoGear, NoGear  ; equipment
    .DB 8, 2, 2, 4, 255, 255, 0  ; traits
    .DB 7, 255  ; trailing pair
; ID 06
    .DB 0, 3, 86  ; type, title, flags
    .DW HealthScales+65  ; HP
    .DB 10  ; LP
    .DB 17, 17, 18, 18, 13, 17, 21  ; base stats
    .DB 0, 0, 0, 0, 0  ; weapon levels
    .DB 96, LevelScales+32, 0  ; school selectors and levels, level 30
    .DB 2, 5  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $30, NoGear, NoGear, $05, $A9, NoGear, NoGear, NoGear  ; equipment
    .DB 0, 1, 1, 4, 255, 255, 0  ; traits
    .DB 7, 255  ; trailing pair
; ID 07
    .DB 7, 4, 86  ; type, title, flags
    .DW HealthScales+140  ; HP
    .DB 10  ; LP
    .DB 16, 20, 24, 15, 12, 17, 17  ; base stats
    .DB LevelScales+6, 0, LevelScales+4, 0, LevelScales+1  ; weapon levels
    .DB 64, 32, 0  ; school selectors and levels, level 30
    .DB 2, 2  ; fields 32 and 36
    .DB $5E, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $34, $00, $00, $05, $A9, NoGear, NoGear, NoGear  ; equipment
    .DB 2, 4, 0, 1, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 08
    .DB 10, 5, 191  ; type, title, flags
    .DW 666  ; HP
    .DB 128  ; LP
    .DB 16, 17, 22, 14, 27, 13, 26  ; base stats
    .DB 20, 0, 20, 0, 20  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 2, 5  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB $D4, $D5, $D6, $D7  ; spells
    .DB $31, NoGear, NoGear, NoGear, $9F, NoGear, NoGear, NoGear  ; equipment
    .DB 0, 2, 2, 7, 255, 255, 63  ; traits
    .DB 8, 255  ; trailing pair
; ID 09
    .DB 8, 6, 151  ; type, title, flags
    .DW HealthScales+180  ; HP
    .DB 10  ; LP
    .DB 21, 16, 20, 14, 17, 11, 16  ; base stats
    .DB LevelScales+3, 0, 0, LevelScales+1, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 0, 9  ; fields 32 and 36
    .DB $29, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $19, NoGear, NoGear, NoGear, $91, $AA, NoGear, NoGear  ; equipment
    .DB 1, 2, 0, 1, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 0A
    .DB 9, 7, 153  ; type, title, flags
    .DW HealthScales+90  ; HP
    .DB 8  ; LP
    .DB 15, 13, 13, 18, 20, 20, 14  ; base stats
    .DB 0, LevelScales+1, 0, 0, 0  ; weapon levels
    .DB LevelScales+105, LevelScales+4, 0  ; school selectors and levels, level 30
    .DB 5, 0  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB $C0, $C1, $C4, $C9  ; spells
    .DB $2E, NoGear, NoGear, NoGear, $98, $C0, NoGear, NoGear  ; equipment
    .DB 3, 1, 3, 3, 255, 255, 0  ; traits
    .DB 5, 255  ; trailing pair
; ID 0B
    .DB 14, 8, 152  ; type, title, flags
    .DW HealthScales+180  ; HP
    .DB 15  ; LP
    .DB 19, 19, 13, 19, 13, 16, 14  ; base stats
    .DB LevelScales+7, LevelScales+4, 4, 0, 4  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 1, 2  ; fields 32 and 36
    .DB $28, $2B, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $15, $29, NoGear, NoGear, $90, $AB, $B8, $C0  ; equipment
    .DB 0, 3, 4, 1, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 0C
    .DB 19, 9, 148  ; type, title, flags
    .DW HealthScales+120  ; HP
    .DB 11  ; LP
    .DB 19, 16, 15, 21, 14, 15, 14  ; base stats
    .DB LevelScales+2, 0, 0, LevelScales+5, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 7, 9  ; fields 32 and 36
    .DB $0F, $82, $83, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $44, $08, NoGear, $58, $90, $A8, $C0, NoGear  ; equipment
    .DB 9, 0, 3, 6, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 0D
    .DB 12, 10, 148  ; type, title, flags
    .DW HealthScales+180  ; HP
    .DB 12  ; LP
    .DB 22, 14, 17, 15, 18, 15, 14  ; base stats
    .DB 10, 0, LevelScales+10, 0, 0  ; weapon levels
    .DB LevelScales+10, 0, 0  ; school selectors and levels, level 30
    .DB 7, 5  ; fields 32 and 36
    .DB $5D, $63, $62, EmptyAbility  ; techniques
    .DB $AB, $AC, $AE, EmptyAbility  ; spells
    .DB $31, NoGear, NoGear, NoGear, $AA, $C0, NoGear, NoGear  ; equipment
    .DB 7, 4, 1, 4, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 0E
    .DB 11, 10, 148  ; type, title, flags
    .DW HealthScales+200  ; HP
    .DB 9  ; LP
    .DB 18, 15, 20, 21, 11, 15, 16  ; base stats
    .DB LevelScales+6, 0, LevelScales+12, 0, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 7, 5  ; fields 32 and 36
    .DB $5D, $63, $64, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $31, NoGear, NoGear, NoGear, $AA, $C0, NoGear, NoGear  ; equipment
    .DB 7, 1, 3, 4, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 0F
    .DB 15, 11, 84  ; type, title, flags
    .DW HealthScales+110  ; HP
    .DB 6  ; LP
    .DB 20, 17, 17, 15, 14, 16, 22  ; base stats
    .DB 0, 0, 0, 0, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 5, 0  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB NoGear, NoGear, NoGear, $05, $A9, $CF, NoGear, NoGear  ; equipment
    .DB 0, 1, 1, 8, 255, 255, 0  ; traits
    .DB 6, 255  ; trailing pair
; ID 10
    .DB 16, 12, 148  ; type, title, flags
    .DW HealthScales+240  ; HP
    .DB 9  ; LP
    .DB 2, 5, 17, 20, 19, 16, 17  ; base stats
    .DB 10, 0, 15, 0, 0  ; weapon levels
    .DB LevelScales+47, 0, 0  ; school selectors and levels, level 30
    .DB 6, 10  ; fields 32 and 36
    .DB $71, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB $B3, $B4, $B6, EmptyAbility  ; spells
    .DB $39, NoGear, NoGear, NoGear, $A8, $C0, NoGear, NoGear  ; equipment
    .DB 5, 2, 2, 5, 255, 255, 13  ; traits
    .DB 7, 255  ; trailing pair
; ID 11
    .DB 17, 13, 148  ; type, title, flags
    .DW HealthScales+120  ; HP
    .DB 10  ; LP
    .DB 19, 17, 15, 16, 14, 17, 22  ; base stats
    .DB LevelScales+3, LevelScales+3, LevelScales+3, LevelScales+3, LevelScales+3  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 7, 1  ; fields 32 and 36
    .DB $49, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $26, NoGear, NoGear, $28, $D3, $91, $A8, $C0  ; equipment
    .DB 0, 4, 3, 3, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 12
    .DB 18, 23, 84  ; type, title, flags
    .DW HealthScales+65  ; HP
    .DB 10  ; LP
    .DB 18, 16, 15, 21, 16, 13, 16  ; base stats
    .DB 0, 0, LevelScales+0, 0, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 7, 5  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $30, NoGear, NoGear, NoGear, $70, NoGear, NoGear, NoGear  ; equipment
    .DB 0, 2, 4, 4, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 13
    .DB 24, 15, 148  ; type, title, flags
    .DW HealthScales+250  ; HP
    .DB 12  ; LP
    .DB 13, 13, 21, 14, 19, 21, 16  ; base stats
    .DB 5, LevelScales+5, 5, 5, LevelScales+10  ; weapon levels
    .DB 96, LevelScales+47, 0  ; school selectors and levels, level 30
    .DB 6, 10  ; fields 32 and 36
    .DB $98, $9A, EmptyAbility, EmptyAbility  ; techniques
    .DB $D1, $D2, EmptyAbility, EmptyAbility  ; spells
    .DB NoGear, NoGear, NoGear, NoGear, $99, NoGear, NoGear, NoGear  ; equipment
    .DB 4, 0, 0, 8, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 14
    .DB 20, 16, 89  ; type, title, flags
    .DW HealthScales+330  ; HP
    .DB 7  ; LP
    .DB 12, 16, 17, 17, 23, 18, 10  ; base stats
    .DB 0, 0, 0, 0, 0  ; weapon levels
    .DB 117, 0, 0  ; school selectors and levels, level 30
    .DB 5, 0  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB $C0, $C2, $C3, $C4  ; spells
    .DB $27, NoGear, NoGear, NoGear, $9A, $A9, NoGear, NoGear  ; equipment
    .DB 5, 4, 4, 8, 255, 255, 0  ; traits
    .DB 4, 255  ; trailing pair
; ID 15
    .DB 22, 17, 84  ; type, title, flags
    .DW HealthScales+160  ; HP
    .DB 12  ; LP
    .DB 15, 21, 13, 20, 11, 20, 14  ; base stats
    .DB 0, 0, 0, LevelScales+13, 11  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 4, 7  ; fields 32 and 36
    .DB $85, $88, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $45, NoGear, NoGear, NoGear, $91, $AA, $C0, NoGear  ; equipment
    .DB 9, 0, 0, 6, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 16
    .DB 13, 18, 148  ; type, title, flags
    .DW HealthScales+210  ; HP
    .DB 4  ; LP
    .DB 9, 24, 12, 8, 18, 22, 14  ; base stats
    .DB 6, LevelScales+9, 0, 0, 0  ; weapon levels
    .DB LevelScales+7, 0, 0  ; school selectors and levels, level 30
    .DB 3, 3  ; fields 32 and 36
    .DB $38, $3A, $3C, EmptyAbility  ; techniques
    .DB $AC, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $2F, $22, NoGear, $53, $91, $AB, $C0, NoGear  ; equipment
    .DB 6, 3, 3, 2, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 17
    .DB 21, 19, 148  ; type, title, flags
    .DW HealthScales+180  ; HP
    .DB 9  ; LP
    .DB 16, 19, 20, 16, 16, 19, 10  ; base stats
    .DB 0, 5, 0, 0, 0  ; weapon levels
    .DB LevelScales+69, LevelScales+5, 0  ; school selectors and levels, level 30
    .DB 5, 0  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB $BA, $BC, $C8, EmptyAbility  ; spells
    .DB $27, NoGear, NoGear, NoGear, $91, $A8, NoGear, NoGear  ; equipment
    .DB 3, 2, 2, 8, 255, 255, 0  ; traits
    .DB 7, 255  ; trailing pair
; ID 18
    .DB 25, 24, 89  ; type, title, flags
    .DW HealthScales+300  ; HP
    .DB 13  ; LP
    .DB 21, 13, 16, 22, 18, 16, 5  ; base stats
    .DB 0, 0, 0, 0, 0  ; weapon levels
    .DB 27, 0, 0  ; school selectors and levels, level 30
    .DB 5, 0  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB $AB, $AD, $AE, $AF  ; spells
    .DB NoGear, NoGear, NoGear, NoGear, $99, $C0, NoGear, NoGear  ; equipment
    .DB 5, 1, 0, 8, 255, 255, 14  ; traits
    .DB 1, 255  ; trailing pair
; ID 19
    .DB 23, 25, 88  ; type, title, flags
    .DW HealthScales+140  ; HP
    .DB 14  ; LP
    .DB 23, 25, 13, 14, 12, 15, 13  ; base stats
    .DB 0, LevelScales+8, LevelScales+4, 0, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 1, 4  ; fields 32 and 36
    .DB $4A, $4C, $70, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $26, $39, NoGear, NoGear, $91, $AA, $C0, NoGear  ; equipment
    .DB 8, 0, 3, 3, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 1A
    .DB 155, 18, 148  ; type, title, flags
    .DW HealthScales+210  ; HP
    .DB 12  ; LP
    .DB 14, 24, 17, 13, 18, 22, 16  ; base stats
    .DB 6, LevelScales+9, 0, 0, 0  ; weapon levels
    .DB LevelScales+7, 0, 0  ; school selectors and levels, level 30
    .DB 3, 3  ; fields 32 and 36
    .DB $38, $3A, $3C, EmptyAbility  ; techniques
    .DB $AC, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $2F, $22, NoGear, $53, $91, $AA, $C0, NoGear  ; equipment
    .DB 6, 3, 0, 2, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 1B
    .DB 0, 0, 148  ; type, title, flags
    .DW HealthScales+500  ; HP
    .DB 10  ; LP
    .DB 18, 18, 18, 18, 18, 18, 18  ; base stats
    .DB 0, 0, 0, 0, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 1, 0  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB NoGear, NoGear, NoGear, NoGear, NoGear, NoGear, NoGear, NoGear  ; equipment
    .DB 0, 0, 0, 0, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 1C
    .DB 28, 20, 223  ; type, title, flags
    .DW HealthScales+140  ; HP
    .DB 7  ; LP
    .DB 17, 25, 25, 7, 13, 11, 21  ; base stats
    .DB 10, 0, LevelScales+14, LevelScales+8, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 4, 6  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $3A, $44, NoGear, NoGear, $86, NoGear, NoGear, NoGear  ; equipment
    .DB 1, 3, 1, 5, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 1D
    .DB 27, 21, 31  ; type, title, flags
    .DW HealthScales+170  ; HP
    .DB 17  ; LP
    .DB 14, 14, 18, 15, 25, 20, 9  ; base stats
    .DB 0, 0, 0, 0, LevelScales+15  ; weapon levels
    .DB LevelScales+106, 0, 0  ; school selectors and levels, level 30
    .DB 5, 8  ; fields 32 and 36
    .DB $99, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB NoGear, NoGear, NoGear, NoGear, $87, NoGear, NoGear, NoGear  ; equipment
    .DB 4, 4, 4, 7, 255, 255, 7  ; traits
    .DB 7, 255  ; trailing pair
; ID 1E
    .DB 26, 6, 159  ; type, title, flags
    .DW HealthScales+280  ; HP
    .DB 36  ; LP
    .DB 15, 19, 7, 21, 21, 20, 14  ; base stats
    .DB LevelScales+3, 0, 0, 0, LevelScales+12  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 3, 3  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB NoGear, NoGear, NoGear, NoGear, $72, NoGear, NoGear, NoGear  ; equipment
    .DB 3, 3, 0, 7, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 1F
    .DB 29, 22, 31  ; type, title, flags
    .DW HealthScales+180  ; HP
    .DB 8  ; LP
    .DB 13, 13, 9, 26, 13, 24, 15  ; base stats
    .DB 0, 0, 0, 0, 5  ; weapon levels
    .DB 111, 0, 0  ; school selectors and levels, level 30
    .DB 7, 8  ; fields 32 and 36
    .DB $98, $99, EmptyAbility, EmptyAbility  ; techniques
    .DB $C0, $C1, $C3, $C4  ; spells
    .DB NoGear, NoGear, NoGear, NoGear, $71, NoGear, NoGear, NoGear  ; equipment
    .DB 0, 4, 4, 8, 255, 255, 7  ; traits
    .DB 7, 255  ; trailing pair
; ID 20
    .DB 8, 6, 151  ; type, title, flags
    .DW HealthScales+100  ; HP
    .DB 10  ; LP
    .DB 21, 16, 20, 14, 17, 11, 16  ; base stats
    .DB LevelScales+3, 0, 0, LevelScales+1, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 1, 9  ; fields 32 and 36
    .DB $29, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $19, NoGear, NoGear, NoGear, $91, $AA, NoGear, NoGear  ; equipment
    .DB 1, 2, 0, 1, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 21
    .DB 18, 14, 84  ; type, title, flags
    .DW HealthScales+65  ; HP
    .DB 10  ; LP
    .DB 18, 16, 15, 21, 16, 13, 16  ; base stats
    .DB 0, 0, LevelScales+0, 0, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 1, 1  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $30, NoGear, NoGear, NoGear, $70, NoGear, NoGear, NoGear  ; equipment
    .DB 0, 2, 0, 4, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 22
    .DB 18, 14, 84  ; type, title, flags
    .DW HealthScales+65  ; HP
    .DB 10  ; LP
    .DB 18, 16, 15, 21, 16, 13, 16  ; base stats
    .DB 0, 0, LevelScales+0, 0, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 1, 1  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $30, NoGear, NoGear, NoGear, $70, NoGear, NoGear, NoGear  ; equipment
    .DB 0, 2, 0, 4, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 23
    .DB 18, 14, 84  ; type, title, flags
    .DW HealthScales+65  ; HP
    .DB 10  ; LP
    .DB 18, 16, 15, 21, 16, 13, 16  ; base stats
    .DB 0, 0, LevelScales+0, 0, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 1, 1  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $30, NoGear, NoGear, NoGear, $70, NoGear, NoGear, NoGear  ; equipment
    .DB 0, 2, 0, 4, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 24
    .DB 18, 14, 84  ; type, title, flags
    .DW HealthScales+65  ; HP
    .DB 10  ; LP
    .DB 18, 16, 15, 21, 16, 13, 16  ; base stats
    .DB 0, 0, LevelScales+0, 0, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 1, 1  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $30, NoGear, NoGear, NoGear, $70, NoGear, NoGear, NoGear  ; equipment
    .DB 0, 2, 0, 4, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 25
    .DB 18, 14, 84  ; type, title, flags
    .DW HealthScales+65  ; HP
    .DB 10  ; LP
    .DB 18, 16, 15, 21, 16, 13, 16  ; base stats
    .DB 0, 0, LevelScales+0, 0, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 1, 1  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $30, NoGear, NoGear, NoGear, $70, NoGear, NoGear, NoGear  ; equipment
    .DB 0, 2, 0, 4, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 26
    .DB 18, 14, 84  ; type, title, flags
    .DW HealthScales+65  ; HP
    .DB 10  ; LP
    .DB 18, 16, 15, 21, 16, 13, 16  ; base stats
    .DB 0, 0, LevelScales+0, 0, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 1, 1  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $30, NoGear, NoGear, NoGear, $70, NoGear, NoGear, NoGear  ; equipment
    .DB 0, 2, 0, 4, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 27
    .DB 18, 14, 84  ; type, title, flags
    .DW HealthScales+65  ; HP
    .DB 10  ; LP
    .DB 18, 16, 15, 21, 16, 13, 16  ; base stats
    .DB 0, 0, LevelScales+0, 0, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 1, 1  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $30, NoGear, NoGear, NoGear, $70, NoGear, NoGear, NoGear  ; equipment
    .DB 0, 2, 0, 4, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 28
    .DB 18, 14, 84  ; type, title, flags
    .DW HealthScales+65  ; HP
    .DB 10  ; LP
    .DB 18, 16, 15, 21, 16, 13, 16  ; base stats
    .DB 0, 0, LevelScales+0, 0, 0  ; weapon levels
    .DB 96, 0, 0  ; school selectors and levels, level 30
    .DB 1, 1  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $30, NoGear, NoGear, NoGear, $70, NoGear, NoGear, NoGear  ; equipment
    .DB 0, 2, 0, 4, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 29
    .DB 1, 0, 148  ; type, title, flags
    .DW HealthScales+80  ; HP
    .DB 10  ; LP
    .DB 19, 17, 15, 16, 15, 23, 12  ; base stats
    .DB LevelScales+25, 0, 0, 0, 0  ; weapon levels
    .DB 0, 0, 0  ; school selectors and levels, level 30
    .DB 1, 0  ; fields 32 and 36
    .DB $1D, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $08, NoGear, NoGear, $43, $90, $C0, NoGear, NoGear  ; equipment
    .DB 2, 0, 2, 0, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 2A
    .DB 4, 0, 84  ; type, title, flags
    .DW HealthScales+85  ; HP
    .DB 10  ; LP
    .DB 16, 18, 20, 12, 17, 16, 22  ; base stats
    .DB 0, LevelScales+1, 0, 0, LevelScales+3  ; weapon levels
    .DB 0, 32, 0  ; school selectors and levels, level 30
    .DB 1, 0  ; fields 32 and 36
    .DB $38, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $1E, NoGear, NoGear, $43, $90, $C0, NoGear, NoGear  ; equipment
    .DB 2, 3, 3, 2, 255, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 2B
    .DB 5, 0, 84  ; type, title, flags
    .DW HealthScales+70  ; HP
    .DB 10  ; LP
    .DB 18, 16, 19, 15, 21, 11, 19  ; base stats
    .DB 0, 0, LevelScales+0, LevelScales+1, 0  ; weapon levels
    .DB 0, 0, 0  ; school selectors and levels, level 30
    .DB 1, 0  ; fields 32 and 36
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $43, NoGear, NoGear, NoGear, $A8, $C0, NoGear, NoGear  ; equipment
    .DB 9, 0, 3, 6, 255, 255, 0  ; traits
    .DB 7, 255  ; trailing pair
; ID 2C
    .DB 3, 0, 148  ; type, title, flags
    .DW HealthScales+75  ; HP
    .DB 10  ; LP
    .DB 14, 14, 16, 17, 23, 16, 19  ; base stats
    .DB LevelScales+1, LevelScales+2, LevelScales+2, LevelScales+1, LevelScales+1  ; weapon levels
    .DB 0, 0, LevelScales+0  ; school selectors and levels, level 30
    .DB 1, 0  ; fields 32 and 36
    .DB $6E, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $26, $39, NoGear, $43, $A8, NoGear, NoGear, NoGear  ; equipment
    .DB 2, 4, 4, 5, 255, 255, 0  ; traits
    .DB 7, 255  ; trailing pair
; ID 2D
    .DB 6, 1, 148  ; type, title, flags
    .DW HealthScales+170  ; HP
    .DB 10  ; LP
    .DB 19, 14, 21, 15, 16, 18, 19  ; base stats
    .DB LevelScales+7, 2, LevelScales+1, 0, LevelScales+2  ; weapon levels
    .DB 0, 32, 0  ; school selectors and levels, level 30
    .DB 1, 0  ; fields 32 and 36
    .DB $0F, $11, $6E, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $0B, $39, NoGear, $43, $91, $A8, $C0, NoGear  ; equipment
    .DB 10, 3, 0, 0, 8, 255, 0  ; traits
    .DB 0, 255  ; trailing pair
; ID 2E
    .DB 2, 2, 148  ; type, title, flags
    .DW HealthScales+145  ; HP
    .DB 10  ; LP
    .DB 15, 16, 19, 17, 17, 21, 17  ; base stats
    .DB LevelScales+2, 3, LevelScales+7, 2, 0  ; weapon levels
    .DB 0, 5, LevelScales+5  ; school selectors and levels, level 30
    .DB 1, 0  ; fields 32 and 36
    .DB $5E, $61, $4A, EmptyAbility  ; techniques
    .DB EmptyAbility, EmptyAbility, EmptyAbility, EmptyAbility  ; spells
    .DB $32, $01, $2E, $43, $68, $C0, NoGear, NoGear  ; equipment
    .DB 3, 2, 2, 4, 255, 255, 0  ; traits
    .DB 7, 255  ; trailing pair
; ID 2F
    .DB 16, 12, 148  ; type, title, flags
    .DW HealthScales+250  ; HP
    .DB 9  ; LP
    .DB 20, 21, 17, 20, 19, 16, 17  ; base stats
    .DB 12, 0, 15, 0, 0  ; weapon levels
    .DB LevelScales+47, 0, 0  ; school selectors and levels, level 30
    .DB 1, 0  ; fields 32 and 36
    .DB $71, EmptyAbility, EmptyAbility, EmptyAbility  ; techniques
    .DB $B3, $B4, $B6, EmptyAbility  ; spells
    .DB $39, NoGear, NoGear, NoGear, $A8, $C0, NoGear, NoGear  ; equipment
    .DB 5, 2, 0, 5, 255, 255, 13  ; traits
    .DB 7, 255  ; trailing pair
MemberTemplatesEnd:
.ENDS
