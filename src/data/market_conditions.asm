; EF:4900 predicate operations in opcode order. Each exits at its combine byte.
.BANK 4 SLOT 0
.ORG $0738
.SECTION "TradeConditions" FORCE
TradeConditions:
    .DW TradeAlwaysFalse, TradeAlwaysTrue
    .DW TradeNestedCondition, TradeChanceCondition
    .DW TradeFlagCondition, TradeByteEquals
    .DW TradeByteAtLeast, TradeWordAtLeast
    .DW TradeAmountAtLeast, TradeOwnedCondition
    .DW TradeOwnerEquals
TradeConditionsEnd:
.ENDS
