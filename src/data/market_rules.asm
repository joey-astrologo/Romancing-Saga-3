; EF:4900. Interpreter at C4:06E0. Each test ends in a fold byte.
; The accumulator begins at zero. Evaluate every clause, including nested calls.
; Equal adjacent offsets represent no bytes. The engine has no empty-rule guard.
.DEFINE ruleFalse 0
.DEFINE ruleTrue 1
.DEFINE ruleNested 2
.DEFINE ruleChance 3
.DEFINE ruleFlag 4
.DEFINE ruleByteEquals 5
.DEFINE ruleByteAtLeast 6
.DEFINE ruleWordAtLeast 7
.DEFINE ruleAmountAtLeast 8
.DEFINE ruleOwned 9
.DEFINE ruleOwnerEquals 10
.DEFINE ruleOr 0
.DEFINE ruleAnd 1
.DEFINE ruleOrNot 128
.DEFINE ruleAndNot 129

.BANK 47 SLOT 0
.ORG $4900
.SECTION "MarketRules" FORCE
MarketRules:
MarketRule000:
    .DB ruleFalse
    .DB ruleAnd
MarketRule001:
    .DB ruleTrue
    .DB ruleOr
MarketRule002:
    .DB ruleOwned
    .DB ruleOrNot
MarketRule003:
    .DB ruleOwned
    .DB ruleOr
MarketRule004:
    .DB ruleOwned
    .DB ruleOrNot
    .DB ruleOwnerEquals, 0
    .DB ruleAndNot
MarketRule005:
    .DB ruleByteEquals
    .DW $1316
    .DB 1
    .DB ruleOr
    .DB ruleAmountAtLeast
    .DW wTradeNetValue, $E100, $05F5, $0000
    .DB ruleAnd
MarketRule006:
    .DB ruleByteEquals
    .DW $1316
    .DB 3
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeOwners+$14
    .DB 4
    .DB ruleAndNot
MarketRule007:
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeQualifiedCount
    .DB 0
    .DB ruleAnd
MarketRule008:
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleOr
MarketRule009:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 3
    .DB ruleOr
MarketRule010:
    .DB ruleWordAtLeast
    .DW wTradePeriod, $0002
    .DB ruleOrNot
MarketRule011:
    .DB ruleWordAtLeast
    .DW wTradePeriod, $0003
    .DB ruleOrNot
MarketRule012:
    .DB ruleWordAtLeast
    .DW wTradePeriod, $000A
    .DB ruleOrNot
MarketRule013:
    .DB ruleFlag
    .DW $2A71  ; F000 bit index
    .DB ruleOr
MarketRule014:
    .DB ruleFlag
    .DW $2A71  ; F000 bit index
    .DB ruleOrNot
MarketRule015:  ; empty
MarketRule016:  ; empty
MarketRule017:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 38
    .DB ruleOr
MarketRule018:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 32
    .DB ruleOr
MarketRule019:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 27
    .DB ruleOr
MarketRule020:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 23
    .DB ruleOr
MarketRule021:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 20
    .DB ruleOr
MarketRule022:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 18
    .DB ruleOr
MarketRule023:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 16
    .DB ruleOr
MarketRule024:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 14
    .DB ruleOr
MarketRule025:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 12
    .DB ruleOr
MarketRule026:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 11
    .DB ruleOr
MarketRule027:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 4
    .DB ruleOr
MarketRule028:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 3
    .DB ruleOr
MarketRule029:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 2
    .DB ruleOr
MarketRule030:
    .DB ruleFlag
    .DW $5500  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule031:
    .DB ruleNested, 91
    .DB ruleOr
    .DB ruleChance, 26
    .DB ruleAnd
    .DB ruleChance, 26
    .DB ruleOr
    .DB ruleNested, 30
    .DB ruleOr
    .DB ruleNested, 73
    .DB ruleAndNot
MarketRule032:
    .DB ruleFlag
    .DW $5501  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule033:
    .DB ruleNested, 94
    .DB ruleOr
    .DB ruleChance, 33
    .DB ruleAnd
    .DB ruleChance, 51
    .DB ruleOr
    .DB ruleNested, 32
    .DB ruleOr
    .DB ruleNested, 75
    .DB ruleAndNot
MarketRule034:
    .DB ruleFlag
    .DW $5502  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule035:
    .DB ruleNested, 92
    .DB ruleOr
    .DB ruleChance, 32
    .DB ruleAnd
    .DB ruleChance, 32
    .DB ruleOr
    .DB ruleNested, 34
    .DB ruleOr
MarketRule036:
    .DB ruleFlag
    .DW $5503  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule037:
    .DB ruleNested, 93
    .DB ruleOr
    .DB ruleChance, 17
    .DB ruleAnd
    .DB ruleChance, 26
    .DB ruleOr
    .DB ruleNested, 36
    .DB ruleOr
    .DB ruleNested, 74
    .DB ruleAndNot
MarketRule038:
    .DB ruleFlag
    .DW $5504  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule039:
    .DB ruleNested, 95
    .DB ruleOr
    .DB ruleChance, 33
    .DB ruleAnd
    .DB ruleChance, 51
    .DB ruleOr
    .DB ruleNested, 38
    .DB ruleOr
    .DB ruleNested, 76
    .DB ruleAndNot
MarketRule040:
    .DB ruleFlag
    .DW $5505  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule041:
    .DB ruleNested, 96
    .DB ruleOr
    .DB ruleChance, 17
    .DB ruleAnd
    .DB ruleChance, 26
    .DB ruleOr
    .DB ruleNested, 40
    .DB ruleOr
    .DB ruleNested, 77
    .DB ruleAndNot
MarketRule042:
    .DB ruleFlag
    .DW $5506  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule043:
    .DB ruleNested, 97
    .DB ruleOr
    .DB ruleChance, 26
    .DB ruleAnd
    .DB ruleChance, 39
    .DB ruleOr
    .DB ruleNested, 42
    .DB ruleOr
    .DB ruleNested, 78
    .DB ruleAndNot
MarketRule044:
    .DB ruleFlag
    .DW $5507  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule045:
    .DB ruleChance, 13
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $1316
    .DB 3
    .DB ruleAnd
    .DB ruleChance, 13
    .DB ruleOr
    .DB ruleNested, 44
    .DB ruleOr
    .DB ruleNested, 70
    .DB ruleAndNot
MarketRule046:
    .DB ruleFlag
    .DW $5508  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule047:
    .DB ruleChance, 64
    .DB ruleOr
    .DB ruleNested, 46
    .DB ruleOr
MarketRule048:
    .DB ruleFlag
    .DW $5509  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule049:
    .DB ruleNested, 98
    .DB ruleOr
    .DB ruleChance, 17
    .DB ruleAnd
    .DB ruleChance, 26
    .DB ruleOr
    .DB ruleNested, 48
    .DB ruleOr
    .DB ruleNested, 79
    .DB ruleAndNot
MarketRule050:
    .DB ruleFlag
    .DW $550A  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule051:
    .DB ruleNested, 99
    .DB ruleOr
    .DB ruleChance, 21
    .DB ruleAnd
    .DB ruleChance, 32
    .DB ruleOr
    .DB ruleNested, 50
    .DB ruleOr
    .DB ruleNested, 80
    .DB ruleAndNot
MarketRule052:
    .DB ruleFlag
    .DW $550B  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule053:
    .DB ruleNested, 100
    .DB ruleOr
    .DB ruleChance, 26
    .DB ruleAnd
    .DB ruleChance, 13
    .DB ruleOr
    .DB ruleNested, 52
    .DB ruleOr
    .DB ruleNested, 81
    .DB ruleAndNot
MarketRule054:
    .DB ruleFlag
    .DW $550C  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule055:
    .DB ruleChance, 13
    .DB ruleOr
    .DB ruleNested, 54
    .DB ruleOr
    .DB ruleNested, 72
    .DB ruleAndNot
MarketRule056:
    .DB ruleFlag
    .DW $550D  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule057:
    .DB ruleNested, 92
    .DB ruleOr
    .DB ruleChance, 43
    .DB ruleAnd
    .DB ruleChance, 26
    .DB ruleOr
    .DB ruleNested, 56
    .DB ruleOr
MarketRule058:
    .DB ruleFlag
    .DW $550E  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule059:
    .DB ruleNested, 101
    .DB ruleOr
    .DB ruleChance, 32
    .DB ruleAnd
    .DB ruleChance, 32
    .DB ruleOr
    .DB ruleNested, 58
    .DB ruleOr
    .DB ruleNested, 86
    .DB ruleAndNot
MarketRule060:
    .DB ruleFlag
    .DW $550F  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule061:
    .DB ruleNested, 102
    .DB ruleOr
    .DB ruleChance, 51
    .DB ruleAnd
    .DB ruleChance, 26
    .DB ruleOr
    .DB ruleNested, 60
    .DB ruleOr
    .DB ruleNested, 83
    .DB ruleAndNot
MarketRule062:
    .DB ruleFlag
    .DW $5510  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 170
    .DB ruleAnd
MarketRule063:
    .DB ruleChance, 51
    .DB ruleOr
    .DB ruleNested, 62
    .DB ruleOr
    .DB ruleNested, 84
    .DB ruleAndNot
MarketRule064:
    .DB ruleFlag
    .DW $5511  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
MarketRule065:
    .DB ruleChance, 39
    .DB ruleOr
    .DB ruleNested, 64
    .DB ruleOr
    .DB ruleNested, 85
    .DB ruleAndNot
MarketRule066:
    .DB ruleChance, 64
    .DB ruleOr
MarketRule067:  ; empty
MarketRule068:  ; empty
MarketRule069:  ; empty
MarketRule070:
    .DB ruleFlag
    .DW $5561  ; F000 bit index
    .DB ruleOr
MarketRule071:
    .DB ruleNested, 70
    .DB ruleOr
MarketRule072:
    .DB ruleNested, 70
    .DB ruleOr
MarketRule073:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 251
    .DB ruleAnd
    .DB ruleNested, 70
    .DB ruleAnd
    .DB ruleNested, 91
    .DB ruleAndNot
MarketRule074:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleNested, 70
    .DB ruleAnd
MarketRule075:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleFalse
    .DB ruleOr
    .DB ruleNested, 70
    .DB ruleAnd
    .DB ruleNested, 94
    .DB ruleAndNot
    .DB ruleNested, 180
    .DB ruleAnd
MarketRule076:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleFalse
    .DB ruleOr
    .DB ruleNested, 70
    .DB ruleAnd
    .DB ruleNested, 95
    .DB ruleAndNot
    .DB ruleNested, 180
    .DB ruleAnd
MarketRule077:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 234
    .DB ruleAnd
    .DB ruleNested, 70
    .DB ruleAnd
    .DB ruleNested, 96
    .DB ruleAndNot
MarketRule078:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleFlag
    .DW $5531  ; F000 bit index
    .DB ruleAnd
    .DB ruleNested, 70
    .DB ruleAnd
    .DB ruleNested, 97
    .DB ruleAndNot
MarketRule079:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 196
    .DB ruleAnd
    .DB ruleNested, 70
    .DB ruleAnd
    .DB ruleNested, 98
    .DB ruleAndNot
MarketRule080:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 206
    .DB ruleAnd
    .DB ruleNested, 70
    .DB ruleAnd
    .DB ruleNested, 99
    .DB ruleAndNot
MarketRule081:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleFlag
    .DW $5532  ; F000 bit index
    .DB ruleAnd
    .DB ruleNested, 70
    .DB ruleAnd
    .DB ruleNested, 100
    .DB ruleAndNot
MarketRule082:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
MarketRule083:
    .DB ruleFlag
    .DW $5533  ; F000 bit index
    .DB ruleOr
    .DB ruleNested, 70
    .DB ruleAnd
    .DB ruleNested, 102
    .DB ruleAndNot
MarketRule084:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 177
    .DB ruleAnd
    .DB ruleNested, 70
    .DB ruleAnd
    .DB ruleNested, 182
    .DB ruleAnd
MarketRule085:
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 177
    .DB ruleOr
    .DB ruleNested, 70
    .DB ruleAnd
MarketRule086:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleFalse
    .DB ruleOr
    .DB ruleNested, 70
    .DB ruleAnd
    .DB ruleNested, 180
    .DB ruleAnd
MarketRule087:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 158
    .DB ruleAnd
MarketRule088:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 206
    .DB ruleAnd
MarketRule089:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 251
    .DB ruleAnd
MarketRule090:
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleOr
MarketRule091:
    .DB ruleByteAtLeast
    .DW $FA92
    .DB 8
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$0A
    .DB 12
    .DB ruleOrNot
    .DB ruleNested, 70
    .DB ruleOrNot
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule092:
    .DB ruleFlag
    .DW $5514  ; F000 bit index
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $FA92
    .DB 8
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$0A
    .DB 12
    .DB ruleOrNot
    .DB ruleNested, 70
    .DB ruleOrNot
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule093:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 5
    .DB ruleOrNot
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule094:
    .DB ruleFlag
    .DW $5514  ; F000 bit index
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $FA92
    .DB 6
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$19
    .DB 11
    .DB ruleOrNot
    .DB ruleNested, 180
    .DB ruleAnd
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule095:
    .DB ruleByteAtLeast
    .DW $FA92
    .DB 6
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$19
    .DB 11
    .DB ruleOrNot
    .DB ruleNested, 180
    .DB ruleAnd
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule096:
    .DB ruleFlag
    .DW $5515  ; F000 bit index
    .DB ruleOr
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule097:
    .DB ruleFlag
    .DW $5516  ; F000 bit index
    .DB ruleOr
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule098:
    .DB ruleWordAtLeast
    .DW $FA91, $0380
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$0E
    .DB 3
    .DB ruleOrNot
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule099:
    .DB ruleFlag
    .DW $5517  ; F000 bit index
    .DB ruleOr
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule100:
    .DB ruleFlag
    .DW $5518  ; F000 bit index
    .DB ruleOr
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule101:
    .DB ruleByteAtLeast
    .DW $FA92
    .DB 6
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$19
    .DB 11
    .DB ruleOrNot
    .DB ruleNested, 180
    .DB ruleAnd
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule102:
    .DB ruleFlag
    .DW $5519  ; F000 bit index
    .DB ruleOr
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule103:  ; empty
MarketRule104:  ; empty
MarketRule105:  ; empty
MarketRule106:  ; empty
MarketRule107:
    .DB ruleByteAtLeast
    .DW $FA92
    .DB 5
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 120
    .DB ruleOrNot
    .DB ruleNested, 70
    .DB ruleOrNot
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule108:
    .DB ruleByteAtLeast
    .DW $FA92
    .DB 6
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 158
    .DB ruleOrNot
    .DB ruleNested, 70
    .DB ruleOrNot
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule109:
    .DB ruleByteAtLeast
    .DW $FA92
    .DB 7
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 196
    .DB ruleOrNot
    .DB ruleNested, 70
    .DB ruleOrNot
    .DB ruleByteEquals
    .DW $1316
    .DB 5
    .DB ruleAnd
MarketRule110:
    .DB ruleChance, 154
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule111:
    .DB ruleChance, 154
    .DB ruleOr
    .DB ruleFlag
    .DW $54EE  ; F000 bit index
    .DB ruleAnd
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule112:
    .DB ruleChance, 64
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule113:  ; empty
MarketRule114:  ; empty
MarketRule115:  ; empty
MarketRule116:  ; empty
MarketRule117:  ; empty
MarketRule118:  ; empty
MarketRule119:  ; empty
MarketRule120:  ; empty
MarketRule121:  ; empty
MarketRule122:  ; empty
MarketRule123:  ; empty
MarketRule124:  ; empty
MarketRule125:  ; empty
MarketRule126:  ; empty
MarketRule127:  ; empty
MarketRule128:  ; empty
MarketRule129:  ; empty
MarketRule130:
    .DB ruleChance, 160
    .DB ruleOr
    .DB ruleNested, 137
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
    .DB ruleByteEquals
    .DW wTradeResult
    .DB 1
    .DB ruleAnd
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule131:
    .DB ruleByteAtLeast
    .DW wTradeRating
    .DB 85
    .DB ruleOr
    .DB ruleNested, 134
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
    .DB ruleByteEquals
    .DW wTradeResult
    .DB 1
    .DB ruleAnd
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule132:
    .DB ruleFlag
    .DW $5248  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5285  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52E5  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5322  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5329  ; F000 bit index
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule133:
    .DB ruleFlag
    .DW $5266  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5288  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $529A  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52A6  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52B7  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52D6  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52D5  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52DE  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52DF  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52EB  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52F2  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5307  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5316  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5325  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5337  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5338  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $533C  ; F000 bit index
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule134:
    .DB ruleNested, 137
    .DB ruleOr
    .DB ruleChance, 85
    .DB ruleAnd
    .DB ruleFlag
    .DW $524B  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52AD  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $533C  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
    .DB ruleFlag
    .DW $528E  ; F000 bit index
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule135:
    .DB ruleFlag
    .DW $5289  ; F000 bit index
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeResult
    .DB 1
    .DB ruleAnd
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule136:
    .DB ruleFlag
    .DW $524A  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $528E  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52A9  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5312  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5320  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5341  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 64
    .DB ruleAnd
    .DB ruleNested, 134
    .DB ruleAnd
    .DB ruleFlag
    .DW $5283  ; F000 bit index
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule137:
    .DB ruleFlag
    .DW $524A  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $525E  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5298  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52AC  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52EC  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $530A  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $533D  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule138:
    .DB ruleNested, 70
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 96
    .DB ruleAnd
    .DB ruleChance, 85
    .DB ruleAnd
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule139:
    .DB ruleFlag
    .DW $52D7  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52D8  ; F000 bit index
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule140:
    .DB ruleFlag
    .DW $5251  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5284  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5285  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5286  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5287  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5288  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $528A  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $528B  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $528C  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
    .DB ruleFlag
    .DW $5289  ; F000 bit index
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule141:
    .DB ruleFlag
    .DW $528E  ; F000 bit index
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule142:
    .DB ruleByteEquals
    .DW wTradeResult
    .DB 1
    .DB ruleOrNot
    .DB ruleChance, 128
    .DB ruleAnd
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule143:
    .DB ruleFlag
    .DW $5280  ; F000 bit index
    .DB ruleOr
    .DB ruleNested, 137
    .DB ruleOr
    .DB ruleChance, 128
    .DB ruleAnd
    .DB ruleFlag
    .DW $5253  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $525D  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5267  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52AB  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52D7  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5340  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5341  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 64
    .DB ruleAnd
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule144:
    .DB ruleFlag
    .DW $5257  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $526A  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52BE  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52C7  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52E3  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5302  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52B5  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5330  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $531F  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $52A7  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5322  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 43
    .DB ruleAnd
    .DB ruleFlag
    .DW $5267  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $529B  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $533B  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5340  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5341  ; F000 bit index
    .DB ruleOr
    .DB ruleChance, 85
    .DB ruleAnd
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule145:
    .DB ruleFlag
    .DW $52EE  ; F000 bit index
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule146:  ; empty
MarketRule147:  ; empty
MarketRule148:  ; empty
MarketRule149:
    .DB ruleFalse
    .DB ruleAnd
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 26
    .DB ruleAndNot
MarketRule150:
    .DB ruleFlag
    .DW $524F  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $524C  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5249  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $524E  ; F000 bit index
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule151:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$00
    .DB 192
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule152:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$01
    .DB 171
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule153:
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 192
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule154:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$05
    .DB 171
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule155:
    .DB ruleFlag
    .DW $528E  ; F000 bit index
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule156:
    .DB ruleNested, 70
    .DB ruleOrNot
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule157:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 21
    .DB ruleOrNot
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule158:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 11
    .DB ruleOrNot
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule159:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$0A
    .DB 171
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule160:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$0A
    .DB 192
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 6
    .DB ruleAndNot
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule161:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$0C
    .DB 192
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule162:
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 96
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule163:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$0E
    .DB 154
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule164:
    .DB ruleByteAtLeast
    .DW $FAAA
    .DB 21
    .DB ruleOrNot
    .DB ruleNested, 165
    .DB ruleAnd
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule165:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$13
    .DB 154
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW wTradeRatings+$14
    .DB 141
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW wTradeRatings+$15
    .DB 171
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW wTradeRatings+$13
    .DB 77
    .DB ruleAnd
    .DB ruleByteAtLeast
    .DW wTradeRatings+$14
    .DB 85
    .DB ruleAnd
    .DB ruleByteAtLeast
    .DW wTradeRatings+$15
    .DB 70
    .DB ruleAnd
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule166:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$16
    .DB 192
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule167:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$16
    .DB 171
    .DB ruleOr
    .DB ruleNested, 179
    .DB ruleOr
    .DB ruleNested, 70
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule168:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$18
    .DB 192
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule169:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$19
    .DB 180
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule170:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$19
    .DB 192
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule171:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$19
    .DB 205
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule172:
    .DB ruleNested, 185
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule173:
    .DB ruleNested, 206
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule174:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$11
    .DB 128
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule175:
    .DB ruleByteAtLeast
    .DW wTradeRatings+$11
    .DB 171
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule176:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 3
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
MarketRule177:  ; empty
MarketRule178:  ; empty
MarketRule179:
    .DB ruleFlag
    .DW $525C  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $525D  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5312  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $531C  ; F000 bit index
    .DB ruleOr
    .DB ruleNested, 4
    .DB ruleAnd
    .DB ruleFalse
    .DB ruleAnd
MarketRule180:
    .DB ruleFlag
    .DW $5567  ; F000 bit index
    .DB ruleOr
MarketRule181:
    .DB ruleFlag
    .DW $5566  ; F000 bit index
    .DB ruleOr
MarketRule182:
    .DB ruleFlag
    .DW $5565  ; F000 bit index
    .DB ruleOr
MarketRule183:
    .DB ruleFlag
    .DW $5540  ; F000 bit index
    .DB ruleOr
MarketRule184:
    .DB ruleFlag
    .DW $5540  ; F000 bit index
    .DB ruleOrNot
MarketRule185:
    .DB ruleFlag
    .DW $5563  ; F000 bit index
    .DB ruleOr
MarketRule186:
    .DB ruleFlag
    .DW $5562  ; F000 bit index
    .DB ruleOr
MarketRule187:
    .DB ruleFlag
    .DW $5562  ; F000 bit index
    .DB ruleOrNot
MarketRule188:
    .DB ruleFlag
    .DW $5541  ; F000 bit index
    .DB ruleOrNot
MarketRule189:
    .DB ruleTrue
    .DB ruleOr
MarketRule190:
    .DB ruleFalse
    .DB ruleAnd
MarketRule191:
    .DB ruleFlag
    .DW $553C  ; F000 bit index
    .DB ruleOr
MarketRule192:
    .DB ruleFlag
    .DW $553C  ; F000 bit index
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 127
    .DB ruleAnd
    .DB ruleFlag
    .DW $52C8  ; F000 bit index
    .DB ruleAnd
MarketRule193:
    .DB ruleFlag
    .DW $553D  ; F000 bit index
    .DB ruleOrNot
MarketRule194:
    .DB ruleFlag
    .DW $553D  ; F000 bit index
    .DB ruleOr
MarketRule195:
    .DB ruleFlag
    .DW $553E  ; F000 bit index
    .DB ruleOr
MarketRule196:
    .DB ruleFlag
    .DW $553F  ; F000 bit index
    .DB ruleOrNot
MarketRule197:
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$0B
    .DB 3
    .DB ruleOr
    .DB ruleFlag
    .DW $553F  ; F000 bit index
    .DB ruleAndNot
MarketRule198:
    .DB ruleFlag
    .DW $54E3  ; F000 bit index
    .DB ruleOr
MarketRule199:
    .DB ruleFlag
    .DW $54E3  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5563  ; F000 bit index
    .DB ruleAnd
MarketRule200:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 4
    .DB ruleOrNot
    .DB ruleByteEquals
    .DW wTradeOwners+$14
    .DB 4
    .DB ruleAnd
MarketRule201:
    .DB ruleNested, 70
    .DB ruleOrNot
    .DB ruleFlag
    .DW $525D  ; F000 bit index
    .DB ruleOrNot
    .DB ruleFlag
    .DW $553D  ; F000 bit index
    .DB ruleAndNot
MarketRule202:
    .DB ruleByteAtLeast
    .DW wTradeMultiplier+1
    .DB 127
    .DB ruleOrNot
    .DB ruleFlag
    .DW $5312  ; F000 bit index
    .DB ruleAndNot
    .DB ruleFlag
    .DW $553D  ; F000 bit index
    .DB ruleAndNot
MarketRule203:
    .DB ruleNested, 70
    .DB ruleOrNot
    .DB ruleFlag
    .DW $531C  ; F000 bit index
    .DB ruleOrNot
    .DB ruleFlag
    .DW $553D  ; F000 bit index
    .DB ruleAndNot
MarketRule204:
    .DB ruleNested, 70
    .DB ruleOrNot
MarketRule205:
    .DB ruleFlag
    .DW $5563  ; F000 bit index
    .DB ruleOrNot
MarketRule206:
    .DB ruleFlag
    .DW $553F  ; F000 bit index
    .DB ruleOr
MarketRule207:
    .DB ruleFlag
    .DW $5541  ; F000 bit index
    .DB ruleOr
MarketRule208:
    .DB ruleFlag
    .DW $5566  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5541  ; F000 bit index
    .DB ruleAndNot
MarketRule209:
    .DB ruleFlag
    .DW $54EE  ; F000 bit index
    .DB ruleOr
MarketRule210:
    .DB ruleFlag
    .DW $5567  ; F000 bit index
    .DB ruleOrNot
MarketRule211:
    .DB ruleFlag
    .DW $54C6  ; F000 bit index
    .DB ruleOrNot
MarketRule212:  ; empty
MarketRule213:  ; empty
MarketRule214:  ; empty
MarketRule215:  ; empty
MarketRule216:  ; empty
MarketRule217:  ; empty
MarketRule218:  ; empty
MarketRule219:  ; empty
MarketRule220:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 2
    .DB ruleOr
MarketRule221:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 4
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeOwners+$15
    .DB 4
    .DB ruleAndNot
MarketRule222:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 6
    .DB ruleOr
MarketRule223:
    .DB ruleByteAtLeast
    .DW $CD0A
    .DB 32
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW $CD0A
    .DB 129
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $CD0A
    .DB 1
    .DB ruleAnd
    .DB ruleByteAtLeast
    .DW $CD0A
    .DB 160
    .DB ruleAndNot
    .DB ruleByteEquals
    .DW wTradeActive
    .DB 0
    .DB ruleAnd
MarketRule224:
    .DB ruleByteAtLeast
    .DW $CD0A
    .DB 32
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $CD0A
    .DB 128
    .DB ruleAndNot
    .DB ruleByteAtLeast
    .DW $CD0A
    .DB 160
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeActive
    .DB 0
    .DB ruleAnd
MarketRule225:
    .DB ruleByteEquals
    .DW wTradeActive
    .DB 0
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW wTradeRank
    .DB 11
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW wTradeRank
    .DB 21
    .DB ruleAndNot
MarketRule226:
    .DB ruleByteEquals
    .DW wTradeActive
    .DB 0
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW wTradeRank
    .DB 1
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW wTradeRank
    .DB 11
    .DB ruleAndNot
MarketRule227:
    .DB ruleByteEquals
    .DW wTradeRank
    .DB 1
    .DB ruleOr
MarketRule228:
    .DB ruleFlag
    .DW $5564  ; F000 bit index
    .DB ruleOr
MarketRule229:
    .DB ruleAmountAtLeast
    .DW wTradeCash, $0001, $0000, $0000
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW $FA90
    .DB 128
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeActive
    .DB 0
    .DB ruleAnd
MarketRule230:
    .DB ruleAmountAtLeast
    .DW wTradeCash, $86A0, $0001, $0000
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW $FA90
    .DB 128
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeActive
    .DB 0
    .DB ruleAnd
MarketRule231:
    .DB ruleFlag
    .DW $2A70  ; F000 bit index
    .DB ruleOrNot
    .DB ruleFlag
    .DW $5459  ; F000 bit index
    .DB ruleAnd
    .DB ruleNested, 230
    .DB ruleAnd
MarketRule232:
    .DB ruleFlag
    .DW $2A70  ; F000 bit index
    .DB ruleOrNot
    .DB ruleFlag
    .DW $5459  ; F000 bit index
    .DB ruleAndNot
    .DB ruleNested, 230
    .DB ruleAnd
MarketRule233:
    .DB ruleFlag
    .DW $2A70  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5459  ; F000 bit index
    .DB ruleAnd
    .DB ruleNested, 230
    .DB ruleAnd
MarketRule234:
    .DB ruleFlag
    .DW $2A70  ; F000 bit index
    .DB ruleOr
    .DB ruleFlag
    .DW $5459  ; F000 bit index
    .DB ruleAndNot
    .DB ruleNested, 230
    .DB ruleAnd
MarketRule235:
    .DB ruleByteAtLeast
    .DW $1316
    .DB 4
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeOwners+$15
    .DB 4
    .DB ruleAnd
MarketRule236:  ; empty
MarketRule237:  ; empty
MarketRule238:
    .DB ruleNested, 70
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW $1316
    .DB 3
    .DB ruleAnd
    .DB ruleChance, 6
    .DB ruleAnd
MarketRule239:
    .DB ruleNested, 70
    .DB ruleOrNot
    .DB ruleByteAtLeast
    .DW $1316
    .DB 3
    .DB ruleAnd
    .DB ruleChance, 6
    .DB ruleAnd
MarketRule240:
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 158
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW wTradeRatings+$08
    .DB 153
    .DB ruleAnd
    .DB ruleChance, 43
    .DB ruleAnd
MarketRule241:
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 206
    .DB ruleOr
    .DB ruleFlag
    .DW $550B  ; F000 bit index
    .DB ruleAndNot
    .DB ruleChance, 43
    .DB ruleAnd
MarketRule242:
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 158
    .DB ruleOrNot
    .DB ruleChance, 43
    .DB ruleAnd
MarketRule243:
    .DB ruleByteAtLeast
    .DW $FAA9
    .DB 120
    .DB ruleOr
    .DB ruleChance, 43
    .DB ruleAnd
MarketRule244:  ; empty
MarketRule245:
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 6
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeResult
    .DB 1
    .DB ruleAnd
    .DB ruleChance, 64
    .DB ruleAnd
    .DB ruleByteAtLeast
    .DW $CD00
    .DB 1
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$00
    .DB 5
    .DB ruleOrNot
    .DB ruleChance, 128
    .DB ruleAnd
    .DB ruleNested, 239
    .DB ruleOr
MarketRule246:
    .DB ruleWordAtLeast
    .DW $FA91, $0480
    .DB ruleOr
    .DB ruleByteEquals
    .DW $CD00
    .DB 0
    .DB ruleAnd
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$00
    .DB 6
    .DB ruleAnd
    .DB ruleChance, 64
    .DB ruleAnd
    .DB ruleNested, 238
    .DB ruleOr
MarketRule247:
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 7
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeResult
    .DB 1
    .DB ruleAnd
    .DB ruleChance, 43
    .DB ruleAnd
    .DB ruleByteAtLeast
    .DW $CD08
    .DB 1
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$08
    .DB 4
    .DB ruleOrNot
    .DB ruleNested, 239
    .DB ruleOr
MarketRule248:
    .DB ruleWordAtLeast
    .DW $FA91, $0440
    .DB ruleOr
    .DB ruleByteEquals
    .DW $CD08
    .DB 0
    .DB ruleAnd
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$08
    .DB 5
    .DB ruleAnd
    .DB ruleChance, 64
    .DB ruleAnd
    .DB ruleNested, 238
    .DB ruleOr
MarketRule249:
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 11
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeResult
    .DB 1
    .DB ruleAnd
    .DB ruleByteAtLeast
    .DW $CD13
    .DB 1
    .DB ruleOr
    .DB ruleChance, 43
    .DB ruleAnd
    .DB ruleNested, 239
    .DB ruleOr
MarketRule250:
    .DB ruleWordAtLeast
    .DW $FA91, $04C0
    .DB ruleOr
    .DB ruleByteEquals
    .DW $CD13
    .DB 0
    .DB ruleAnd
    .DB ruleChance, 32
    .DB ruleAnd
    .DB ruleNested, 238
    .DB ruleOr
MarketRule251:
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 12
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeResult
    .DB 1
    .DB ruleAnd
    .DB ruleByteAtLeast
    .DW $CD14
    .DB 1
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$14
    .DB 4
    .DB ruleOrNot
    .DB ruleChance, 43
    .DB ruleAnd
    .DB ruleNested, 239
    .DB ruleOr
MarketRule252:
    .DB ruleWordAtLeast
    .DW $FA91, $0500
    .DB ruleOr
    .DB ruleByteEquals
    .DW $CD14
    .DB 0
    .DB ruleAnd
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$14
    .DB 5
    .DB ruleAnd
    .DB ruleChance, 64
    .DB ruleAnd
    .DB ruleNested, 238
    .DB ruleOr
MarketRule253:
    .DB ruleByteEquals
    .DW wTradeRival
    .DB 16
    .DB ruleOr
    .DB ruleByteEquals
    .DW wTradeResult
    .DB 1
    .DB ruleAnd
    .DB ruleChance, 128
    .DB ruleAnd
    .DB ruleByteAtLeast
    .DW $CD0D
    .DB 1
    .DB ruleOr
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$0D
    .DB 3
    .DB ruleOrNot
    .DB ruleChance, 64
    .DB ruleAnd
    .DB ruleNested, 239
    .DB ruleOr
MarketRule254:
    .DB ruleWordAtLeast
    .DW $FA91, $0380
    .DB ruleOr
    .DB ruleByteEquals
    .DW $CD0D
    .DB 0
    .DB ruleAnd
    .DB ruleByteAtLeast
    .DW wTradeAreaLevels+$0D
    .DB 4
    .DB ruleAnd
    .DB ruleChance, 64
    .DB ruleAnd
    .DB ruleNested, 238
    .DB ruleOr
MarketRulesEnd:
.ENDS

; Paired start/end reader. Slot FF is the end word of FE.
.BANK 47 SLOT 0
.ORG $5300
.SECTION "MarketRuleOffsets" FORCE
MarketRuleOffsets:
    .DW MarketRule000, MarketRule001, MarketRule002, MarketRule003
    .DW MarketRule004, MarketRule005, MarketRule006, MarketRule007
    .DW MarketRule008, MarketRule009, MarketRule010, MarketRule011
    .DW MarketRule012, MarketRule013, MarketRule014, MarketRule015
    .DW MarketRule016, MarketRule017, MarketRule018, MarketRule019
    .DW MarketRule020, MarketRule021, MarketRule022, MarketRule023
    .DW MarketRule024, MarketRule025, MarketRule026, MarketRule027
    .DW MarketRule028, MarketRule029, MarketRule030, MarketRule031
    .DW MarketRule032, MarketRule033, MarketRule034, MarketRule035
    .DW MarketRule036, MarketRule037, MarketRule038, MarketRule039
    .DW MarketRule040, MarketRule041, MarketRule042, MarketRule043
    .DW MarketRule044, MarketRule045, MarketRule046, MarketRule047
    .DW MarketRule048, MarketRule049, MarketRule050, MarketRule051
    .DW MarketRule052, MarketRule053, MarketRule054, MarketRule055
    .DW MarketRule056, MarketRule057, MarketRule058, MarketRule059
    .DW MarketRule060, MarketRule061, MarketRule062, MarketRule063
    .DW MarketRule064, MarketRule065, MarketRule066, MarketRule067
    .DW MarketRule068, MarketRule069, MarketRule070, MarketRule071
    .DW MarketRule072, MarketRule073, MarketRule074, MarketRule075
    .DW MarketRule076, MarketRule077, MarketRule078, MarketRule079
    .DW MarketRule080, MarketRule081, MarketRule082, MarketRule083
    .DW MarketRule084, MarketRule085, MarketRule086, MarketRule087
    .DW MarketRule088, MarketRule089, MarketRule090, MarketRule091
    .DW MarketRule092, MarketRule093, MarketRule094, MarketRule095
    .DW MarketRule096, MarketRule097, MarketRule098, MarketRule099
    .DW MarketRule100, MarketRule101, MarketRule102, MarketRule103
    .DW MarketRule104, MarketRule105, MarketRule106, MarketRule107
    .DW MarketRule108, MarketRule109, MarketRule110, MarketRule111
    .DW MarketRule112, MarketRule113, MarketRule114, MarketRule115
    .DW MarketRule116, MarketRule117, MarketRule118, MarketRule119
    .DW MarketRule120, MarketRule121, MarketRule122, MarketRule123
    .DW MarketRule124, MarketRule125, MarketRule126, MarketRule127
    .DW MarketRule128, MarketRule129, MarketRule130, MarketRule131
    .DW MarketRule132, MarketRule133, MarketRule134, MarketRule135
    .DW MarketRule136, MarketRule137, MarketRule138, MarketRule139
    .DW MarketRule140, MarketRule141, MarketRule142, MarketRule143
    .DW MarketRule144, MarketRule145, MarketRule146, MarketRule147
    .DW MarketRule148, MarketRule149, MarketRule150, MarketRule151
    .DW MarketRule152, MarketRule153, MarketRule154, MarketRule155
    .DW MarketRule156, MarketRule157, MarketRule158, MarketRule159
    .DW MarketRule160, MarketRule161, MarketRule162, MarketRule163
    .DW MarketRule164, MarketRule165, MarketRule166, MarketRule167
    .DW MarketRule168, MarketRule169, MarketRule170, MarketRule171
    .DW MarketRule172, MarketRule173, MarketRule174, MarketRule175
    .DW MarketRule176, MarketRule177, MarketRule178, MarketRule179
    .DW MarketRule180, MarketRule181, MarketRule182, MarketRule183
    .DW MarketRule184, MarketRule185, MarketRule186, MarketRule187
    .DW MarketRule188, MarketRule189, MarketRule190, MarketRule191
    .DW MarketRule192, MarketRule193, MarketRule194, MarketRule195
    .DW MarketRule196, MarketRule197, MarketRule198, MarketRule199
    .DW MarketRule200, MarketRule201, MarketRule202, MarketRule203
    .DW MarketRule204, MarketRule205, MarketRule206, MarketRule207
    .DW MarketRule208, MarketRule209, MarketRule210, MarketRule211
    .DW MarketRule212, MarketRule213, MarketRule214, MarketRule215
    .DW MarketRule216, MarketRule217, MarketRule218, MarketRule219
    .DW MarketRule220, MarketRule221, MarketRule222, MarketRule223
    .DW MarketRule224, MarketRule225, MarketRule226, MarketRule227
    .DW MarketRule228, MarketRule229, MarketRule230, MarketRule231
    .DW MarketRule232, MarketRule233, MarketRule234, MarketRule235
    .DW MarketRule236, MarketRule237, MarketRule238, MarketRule239
    .DW MarketRule240, MarketRule241, MarketRule242, MarketRule243
    .DW MarketRule244, MarketRule245, MarketRule246, MarketRule247
    .DW MarketRule248, MarketRule249, MarketRule250, MarketRule251
    .DW MarketRule252, MarketRule253, MarketRule254, MarketRulesEnd
MarketRuleOffsetsEnd:
.ENDS
