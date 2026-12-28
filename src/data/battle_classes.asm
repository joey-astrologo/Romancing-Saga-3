; Combination parameters test class, affinity or ordered types.
.BANK 2 SLOT 0
.ORG $B547
.SECTION "PartnerClassHandlers" FORCE
PartnerClassHandlers:
    .DW RequirePartnerClass, RequireMatchingAffinities, RequireOrderedTypes
PartnerClassHandlersEnd:
.ENDS
