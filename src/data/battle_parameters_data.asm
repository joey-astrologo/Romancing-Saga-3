; High bit first for long bitmap stores, tests and remembered enemy actions.
.BANK 2 SLOT 0
.ORG $0417
.SECTION "BattleBitMasks" FORCE
BattleBitMasks:
    .DB $80, $40, $20, $10, $08, $04, $02, $01
BattleBitMasksEnd:
.ENDS

; Party sizes one through five. Three member indices and three corresponding pointers.
.BANK 2 SLOT 0
.ORG $0FF5
.SECTION "CombinationRoles" FORCE
CombinationRoles:
    .DB $00, $FF, $FF
    .DW $2280, $FFFF, $FFFF
    .DB $00, $01, $00
    .DW $2280, $2300, $2280
    .DB $00, $01, $02
    .DW $2280, $2300, $2380
    .DB $00, $02, $03
    .DW $2280, $2380, $2400
    .DB $00, $03, $04
    .DW $2280, $2400, $2480
CombinationRolesEnd:
.ENDS

; Equipment priority for the first nonzero low class field.
.BANK 2 SLOT 0
.ORG $120E
.SECTION "ArmorClassPriority" FORCE
ArmorClassPriority:
    .DB $20, $01, $02, $04, $08, $10
ArmorClassPriorityEnd:
.ENDS

; Preset command rows for actor patterns four and five.
.BANK 2 SLOT 0
.ORG $1EC2
.SECTION "ForcedOrderRows" FORCE
ForcedOrderRows:
    .DB $03, $00
ForcedOrderRowsEnd:
.ENDS

; School flag and matching actor proficiency offset.
.BANK 2 SLOT 0
.ORG $312D
.SECTION "CasterSchoolLevels" FORCE
CasterSchoolLevels:
    .DB $80, $2A
    .DB $40, $2B
    .DB $20, $2C
    .DB $10, $2D
CasterSchoolLevelsEnd:
.ENDS

; Participant slot bits use the opposite order to the learned masks.
.BANK 2 SLOT 0
.ORG $3318
.SECTION "ParticipantBits" FORCE
ParticipantBits:
    .DB $01, $02, $04, $08, $10
ParticipantBitsEnd:
.ENDS

; Six specialty masks tested against actor byte 58.
.BANK 2 SLOT 0
.ORG $4C5A
.SECTION "PreferredSchools" FORCE
PreferredSchools:
    .DB $80, $40, $20, $10, $08, $04
PreferredSchoolsEnd:
.ENDS

; MSB-first whitelist indexed by effect ID, with four unused low bits.
.BANK 2 SLOT 0
.ORG $4DF7
.SECTION "AutomaticEffectBits" FORCE
AutomaticEffectBits:
    .DB $F3, $CC, $80, $B8, $40, $88, $00
AutomaticEffectBitsEnd:
.ENDS

; Guaranteed combination rounds before the random test.
.BANK 2 SLOT 0
.ORG $5465
.SECTION "EnemyRoundBits" FORCE
EnemyRoundBits:
    .DB $80, $40, $20
EnemyRoundBitsEnd:
.ENDS

; Inclusive first-page limit for a roll from one to eight.
.BANK 2 SLOT 0
.ORG $5A38
.SECTION "EnemyPageThresholds" FORCE
EnemyPageThresholds:
    .DB $07, $06, $04, $02
EnemyPageThresholdsEnd:
.ENDS

; Stored action and replay animation. Player, enemy and two shared commands.
.BANK 2 SLOT 0
.ORG $7AC8
.SECTION "DelayedEffectPairs" FORCE
DelayedEffectPairs:
    .DB $B6, $19
    .DB $E3, $EE
    .DB $51, $01
    .DB $54, $07
DelayedEffectPairsEnd:
.ENDS

; Five animations indexed by the bounded strike result.
.BANK 2 SLOT 0
.ORG $7D51
.SECTION "StrikeAnimations" FORCE
StrikeAnimations:
    .DB $D2, $D3, $D4, $D5, $D6
StrikeAnimationsEnd:
.ENDS

; Stage six through nine. Presentation effect and field bits.
.BANK 2 SLOT 0
.ORG $806B
.SECTION "StageFieldPairs" FORCE
StageFieldPairs:
    .DB $04, $08
    .DB $05, $10
    .DB $06, $18
    .DB $07, $20
StageFieldPairsEnd:
.ENDS

; Independent low condition masks.
.BANK 2 SLOT 0
.ORG $A167
.SECTION "ConditionChoices" FORCE
ConditionChoices:
    .DB $01, $02, $04, $08
ConditionChoicesEnd:
.ENDS

; Action ID and minimum proficiency, terminated by FF.
.BANK 2 SLOT 0
.ORG $A6E2
.SECTION "AreaRequirements" FORCE
AreaRequirements:
    .DB $B1, $14
    .DB $B8, $14
    .DB $FF
AreaRequirementsEnd:
.ENDS

; IDs with a delayed slot followed by FF.
.BANK 2 SLOT 0
.ORG $A904
.SECTION "DeferredActions" FORCE
DeferredActions:
    .DB $71
    .DB $FF
DeferredActionsEnd:
.ENDS

; Lowest active form bit to reaction action.
.BANK 2 SLOT 0
.ORG $AC35
.SECTION "FormReactions" FORCE
FormReactions:
    .DB $E6, $B3, $C2, $CC, $AC, $DB
FormReactionsEnd:
.ENDS

; Reject already visited stages when drawing a new index.
.BANK 2 SLOT 0
.ORG $B329
.SECTION "StageSelectionBits" FORCE
StageSelectionBits:
    .DB $01, $02, $04, $08
StageSelectionBitsEnd:
.ENDS

; Stat byte and corresponding temporary modifier, terminated by FF.
.BANK 2 SLOT 0
.ORG $B931
.SECTION "PartnerStatModifiers" FORCE
PartnerStatModifiers:
    .DB $1E, $0E
    .DB $22, $0F
    .DB $21, $10
    .DB $20, $11
    .DB $FF
PartnerStatModifiersEnd:
.ENDS

; Four rows, message 35 hex.
.BANK 2 SLOT 0
.ORG $CAC7
.SECTION "SpecialSceneMessage" FORCE
SpecialSceneMessage:
    .DB $83
SpecialSceneMessageEnd:
.ENDS

; Six rows, special message 15 hex.
.BANK 2 SLOT 0
.ORG $CE71
.SECTION "BattleCompletionMessage" FORCE
BattleCompletionMessage:
    .DB $D5
BattleCompletionMessageEnd:
.ENDS

; Two successive frameless notices.
.BANK 2 SLOT 0
.ORG $D932
.SECTION "StageFiveMessages" FORCE
StageFiveMessages:
    .DB $12
    .DB $13
StageFiveMessagesEnd:
.ENDS

; Inclusive zero-based roll maxima for columns zero through three.
.BANK 2 SLOT 0
.ORG $E0D4
.SECTION "DropRollMaxima" FORCE
DropRollMaxima:
    .DB $00, $0F, $1F, $3F
DropRollMaximaEnd:
.ENDS

; Four rows, message 42 hex.
.BANK 2 SLOT 0
.ORG $F345
.SECTION "DuelChangeMessage" FORCE
DuelChangeMessage:
    .DB $90
DuelChangeMessageEnd:
.ENDS

; Record the stage visited before restoring the ordinary enemy.
.BANK 2 SLOT 0
.ORG $FB43
.SECTION "StageCompletionBits" FORCE
StageCompletionBits:
    .DB $01, $02, $04, $08
StageCompletionBitsEnd:
.ENDS
