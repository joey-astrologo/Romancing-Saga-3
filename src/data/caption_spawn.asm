; X is the even mode in byte 3 of the spawn descriptor.
.BANK 3 SLOT 0
.ORG $C4E8
.SECTION "PartySpawnHandlers" FORCE
PartySpawnHandlers:
    .DW TakePartyCaption, ForcePartyLeader, RollPartyCaption, RollPartyCaption
    .DW TakeMarkedPartyCaption, MarkPartyCaption, RollPartyCaption, CheckPartyTrait
    .DW ScatterPartyCaptions, CheckPartyMarkEight, RollPartyTrait
PartySpawnHandlersEnd:
.ENDS

.ORG $C4FE
.SECTION "EnemySpawnHandlers" FORCE
EnemySpawnHandlers:
    .DW TakeEnemyCaption, ForceEnemyLeader, RollEnemyCaption, RollEnemyCaption
    .DW TakeMarkedEnemyCaption, MarkEnemyCaption, RollEnemyCaption, SkipEnemyTrait
    .DW SkipEnemyScatter, CheckEnemyMarkEight, SkipEnemyTraitRoll
EnemySpawnHandlersEnd:
.ENDS
