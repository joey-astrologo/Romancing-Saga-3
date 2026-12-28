; Indexed by three armor bits. Zero and six share the identity.
.BANK 62 SLOT 0
.ORG $CAFF
.SECTION "BattleDefenseScales" FORCE
BattleDefenseScales:
    .DW KeepBattleDefense, ZeroBattleDefense, HalveBattleDefense, IncreaseBattleDefense
    .DW DoubleBattleDefense, TripleBattleDefense, KeepBattleDefense, FixedBattleDefense
BattleDefenseScalesEnd:
.ENDS
