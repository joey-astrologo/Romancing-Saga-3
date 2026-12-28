; Template specialty from zero to eight, including six school preferences.
.BANK 2 SLOT 0
.ORG $4A92
.SECTION "BattleSpecialtyOrders" FORCE
BattleSpecialtyOrders:
    .DW ChooseWeaponOrder, ChooseSpellOrder, ChooseSpellOrder
    .DW ChooseSpellOrder, ChooseSpellOrder, ChooseSpellOrder
    .DW ChooseSpellOrder, ChooseHybridOrder, ChooseSpecialOrder
BattleSpecialtyOrdersEnd:
.ENDS

; Ten scenario stages share six command sequences.
.BANK 2 SLOT 0
.ORG $5533
.SECTION "ScenarioEnemyPatterns" FORCE
ScenarioEnemyPatterns:
    .DW AlternateScenarioPattern, ChainScenarioPair
    .DW ChainScenarioTriple, ChainScenarioFour
    .DW ChainMarkedOptions, ChainMarkedOptions
    .DW ChainBothOptions, ChainBothOptions
    .DW ChainBothOptions, ChainBothOptions
ScenarioEnemyPatternsEnd:
.ENDS

; The five high bits of action byte nine are tested from left to right.
.BANK 2 SLOT 0
.ORG $57AA
.SECTION "EnemyTargetRules" FORCE
EnemyTargetRules:
    .DW SeekTargetClass80, SeekTargetClass40, TryFormationTarget, ChooseFallbackTarget, SeekLowestHpTarget
EnemyTargetRulesEnd:
.ENDS

; Actor patterns 04..1F, with the final twelve sharing the skip path.
.BANK 2 SLOT 0
.ORG $5E0C
.SECTION "ActorPatternHandlers" FORCE
ActorPatternHandlers:
    .DW PickPrimaryPattern, PickSecondaryPattern, AlternatePatternPage, UseLastSecondarySlot
    .DW UseLateSecondarySlot, PickAnyPrimarySlot, PickAnySecondarySlot, UseFifthPrimarySlot
    .DW UseFirstPrimarySlot, MarkPrimarySlot, RepeatMarkedSlot, AvoidMarkedSlot
    .DW UseFirstPrimaryHalf, PickPrimaryWithSecondWeapon, UseFirstSecondaryHalf, PickFullSecondaryRange
    .DW SkipPatternCommand, SkipPatternCommand, SkipPatternCommand, SkipPatternCommand
    .DW SkipPatternCommand, SkipPatternCommand, SkipPatternCommand, SkipPatternCommand
    .DW SkipPatternCommand, SkipPatternCommand, SkipPatternCommand, SkipPatternCommand
ActorPatternHandlersEnd:
.ENDS
