; Command 10..17 shares one entry. The second dispatch retains
; the slot list when bit one is clear, invalidates it otherwise.
.BANK 6 SLOT 0
.ORG $0CC3
.SECTION "ApuCommands" FORCE
ApuCommands:
    .DW RequestApuSet, RequestApuSet, RequestApuSet, RequestApuSet
    .DW RequestApuSet, RequestApuSet, RequestApuSet, RequestApuSet
ApuCommandsEnd:
.ENDS

.ORG $0CD3
.SECTION "ApuCachePolicies" FORCE
ApuCachePolicies:
    .DW RetainApuCache, RetainApuCache, InvalidateApuCache, InvalidateApuCache
    .DW RetainApuCache, RetainApuCache, InvalidateApuCache, InvalidateApuCache
ApuCachePoliciesEnd:
.ENDS
