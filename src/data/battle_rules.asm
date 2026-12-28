; FE:E0EC reads 32 x 4.
.BANK 62 SLOT 0
.ORG $9D4E
.SECTION "BattleEquipmentProperties" FORCE
BattleEquipmentProperties:
; Item, property bits, school flags. FF entries are empty.
    .DB $4F
    .DW $0040
    .DB $00
    .DB $57
    .DW $0024
    .DB $3F
    .DB $72
    .DW $0002
    .DB $00
    .DB $BF
    .DW $0001
    .DB $00
    .DB $C9
    .DW $0000
    .DB $20
    .DB $D7
    .DW $0000
    .DB $08
    .DB $88
    .DW $0008
    .DB $00
    .DB $66
    .DW $0020
    .DB $00
    .DB $9F
    .DW $0100
    .DB $00
    .DB $87
    .DW $0200
    .DB $08
    .DB $C7
    .DW $0400
    .DB $00
    .DB $25
    .DW $0020
    .DB $00
    .DB $1B
    .DW $0010
    .DB $00
    .DB $9B
    .DW $0000
    .DB $10
    .DB $9C
    .DW $0000
    .DB $20
    .DB $49
    .DW $0100
    .DB $00
    .DB $D9
    .DW $0100
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
    .DB $FF
    .DW $0000
    .DB $00
BattleEquipmentPropertiesEnd:
.ENDS

; FE:C3D3 reads 4 x 21.
.BANK 62 SLOT 0
.ORG $9F2E
.SECTION "BattleDemoRoster" FORCE
BattleDemoRoster:
; Encounter, formation, size. Six placements, six sprites, six +0B bytes.
    .DB $F0, $0A, $06
    .DB $00, $01, $02, $03, $04, $05
    .DB $01, $00, $02, $03, $04, $05
    .DB $0C, $1F, $1F, $1F, $1F, $1F
    .DB $F1, $04, $06
    .DB $00, $01, $02, $03, $04, $05
    .DB $01, $00, $02, $03, $04, $05
    .DB $1F, $1F, $1F, $1F, $1F, $1F
    .DB $F2, $09, $06
    .DB $05, $00, $01, $02, $03, $04
    .DB $05, $00, $01, $02, $03, $04
    .DB $05, $1F, $1F, $1F, $1F, $1F
    .DB $F3, $04, $06
    .DB $05, $00, $01, $02, $03, $04
    .DB $05, $00, $01, $02, $03, $04
    .DB $04, $1F, $1F, $1F, $1F, $1F
BattleDemoRosterEnd:
.ENDS

; FE:BE85 reads 1 x 1.
.BANK 62 SLOT 0
.ORG $BEBA
.SECTION "BattleClearByte" FORCE
BattleClearByte:
    .DB $00
BattleClearByteEnd:
.ENDS

; FE:C65F reads 4 x 1.
.BANK 62 SLOT 0
.ORG $C667
.SECTION "BattleOppositeFacings" FORCE
BattleOppositeFacings:
    .DB $01, $00, $03, $02
BattleOppositeFacingsEnd:
.ENDS

; FE:CCF1 reads 19 x 1.
.BANK 62 SLOT 0
.ORG $CD0A
.SECTION "BattleSavedFields" FORCE
BattleSavedFields:
; Stats, four weapon slots, eight defenses. Destination starts at +67.
    .DB $1E, $1F, $20, $21, $22, $23, $24, $47, $48, $49, $4A, $5B, $5C, $5D, $5E, $5F, $60, $61, $62
    .DB $FF
BattleSavedFieldsEnd:
.ENDS

; FE:D35C reads 11 x 1.
.BANK 62 SLOT 0
.ORG $D37A
.SECTION "BattleRoundMasks" FORCE
BattleRoundMasks:
; One AND mask per direct-page byte from 1B to 25.
    .DB $CF, $00, $00, $00, $20, $08, $8A, $FF, $AC, $92, $F7
BattleRoundMasksEnd:
.ENDS

; FE:DAD4 reads 3 x 4.
.BANK 62 SLOT 0
.ORG $DB35
.SECTION "BattleStatusEffects" FORCE
BattleStatusEffects:
; Condition word, animation and padding.
    .DW $0100
    .DB $0C, $FF
    .DW $0020
    .DB $80, $FF
    .DW $0010
    .DB $7F, $FF
BattleStatusEffectsEnd:
.ENDS

; FE:DC2F reads 6 x 1.
.BANK 62 SLOT 0
.ORG $DC56
.SECTION "BattleFieldBonuses" FORCE
BattleFieldBonuses:
    .DB $08, $10, $18, $20, $01, $02
BattleFieldBonusesEnd:
.ENDS

; FE:DDCE reads 7 x 1.
.BANK 62 SLOT 0
.ORG $DDEB
.SECTION "BattleEndModes" FORCE
BattleEndModes:
    .DB $0A, $0B, $0C, $0E, $0F, $10, $13
    .DB $FF
BattleEndModesEnd:
.ENDS

; FE:DF16 reads 5 x 2.
.BANK 62 SLOT 0
.ORG $DF42
.SECTION "BattleImmunityMasks" FORCE
BattleImmunityMasks:
; Action bit, matching target bit.
    .DB $80, $80
    .DB $20, $40
    .DB $10, $20
    .DB $08, $10
    .DB $01, $08
BattleImmunityMasksEnd:
.ENDS

; FE:DFCF reads 6 x 1.
.BANK 62 SLOT 0
.ORG $DFE0
.SECTION "BattleClassMasks" FORCE
BattleClassMasks:
    .DB $01, $02, $04, $08, $10, $20
BattleClassMasksEnd:
.ENDS

; FE:E966 reads 8 x 1.
.BANK 62 SLOT 0
.ORG $E971
.SECTION "BattleActorFields" FORCE
BattleActorFields:
    .DB $00, $08, $10, $18, $20, $01, $02, $03
BattleActorFieldsEnd:
.ENDS

; FE:EB1E reads 2 x 3.
.BANK 62 SLOT 0
.ORG $EB41
.SECTION "BattleEnemyLevels" FORCE
BattleEnemyLevels:
    .DB $09, $1B, $09
    .DB $0A, $0A, $0A
BattleEnemyLevelsEnd:
.ENDS

; FE:EDA5 reads 6 x 3.
.BANK 62 SLOT 0
.ORG $EDD2
.SECTION "BattleResultExceptions" FORCE
BattleResultExceptions:
; Encounter mask and actor selector.
    .DW $0010
    .DB $01
    .DW $0080
    .DB $80
    .DW $0020
    .DB $83
    .DW $0020
    .DB $80
    .DW $0800
    .DB $80
    .DW $2000
    .DB $80
    .DW $FFFF
BattleResultExceptionsEnd:
.ENDS

; FE:EDF8 reads 9 x 4.
.BANK 62 SLOT 0
.ORG $EE32
.SECTION "BattleEndEffects" FORCE
BattleEndEffects:
; Encounter mask, result, animation.
    .DW $0080
    .DB $00, $00
    .DW $0010
    .DB $01, $01
    .DW $0010
    .DB $02, $01
    .DW $0020
    .DB $02, $03
    .DW $0020
    .DB $01, $03
    .DW $0800
    .DB $00, $05
    .DW $0800
    .DB $01, $06
    .DW $0800
    .DB $02, $06
    .DW $2000
    .DB $00, $00
    .DW $FFFF
BattleEndEffectsEnd:
.ENDS
