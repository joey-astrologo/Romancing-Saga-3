; High-to-low scan of the first effect mask.
.BANK 2 SLOT 0
.ORG $C627
.SECTION "ActionPrimaryExtras" FORCE
ActionPrimaryExtras:
    .DW TryDefeatExtra, SetPrimaryCondition40, SetPrimaryCondition20, SetPrimaryCondition10
    .DW SetSecondaryCondition80, SetSecondaryCondition03, SetSecondaryCondition40, SetPrimaryCondition02
ActionPrimaryExtrasEnd:
.ENDS

; The last six slots point to one RTS.
.BANK 2 SLOT 0
.ORG $C677
.SECTION "ActionSecondaryExtras" FORCE
ActionSecondaryExtras:
    .DW SetSecondaryCondition20, SetSecondaryCondition08, SkipSecondaryExtra, SkipSecondaryExtra
    .DW SkipSecondaryExtra, SkipSecondaryExtra, SkipSecondaryExtra, SkipSecondaryExtra
ActionSecondaryExtrasEnd:
.ENDS

; Party and enemy sweeps share the same pair.
.BANK 2 SLOT 0
.ORG $D554
.SECTION "PeriodicDamageHandlers" FORCE
PeriodicDamageHandlers:
    .DW ApplyFieldDamage, ApplyConditionDamage
PeriodicDamageHandlersEnd:
.ENDS

; Passive recovery precedes the formation pass.
.BANK 2 SLOT 0
.ORG $D693
.SECTION "PeriodicRecoveryHandlers" FORCE
PeriodicRecoveryHandlers:
    .DW TryPassiveRecovery, TryFormationRecovery
PeriodicRecoveryHandlersEnd:
.ENDS
