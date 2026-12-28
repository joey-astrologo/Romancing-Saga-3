"""EF trade simulation. Keep product, owner and group lists in physical order."""
from functools import partial
from struct import pack

from .. import trade_rules
from ..cartridge import require
from .archive import Unit
from .fixed import table,columns
from .packing import word
from .records import encode

EF = 0x2F0000
PREDICATES = ("","","rule","chance","bit","address value","address threshold","address threshold",
              "address low middle high","","owner")


def conditions(rows):
    return dict(rules=[[dict(test=c["name"],negate=c["negate"],combine=c["combine"],
                             **dict(zip(PREDICATES[c["op"]].split(),c["args"])))
                        for c in row["clauses"]] for row in rows])


def emit_rules(data,offsets):
    out = bytearray()
    require(len(data["rules"])==255,"Condition count")
    for start,clauses in zip(offsets,data["rules"]):
        require(len(out)+0x4900==start,"Moved condition")
        for c in clauses:
            op = trade_rules.NAMES.index(c["test"])
            require(c["combine"] in ("and","or") and type(c["negate"]) is bool,"Invalid condition flags")
            out.append(op)
            out.extend(pack("<"+trade_rules.FORMATS[op],*(c[k] for k in PREDICATES[op].split())))
            out.append(128*c["negate"]+(c["combine"]=="and"))
    require(len(out)+0x4900==offsets[-1] and
            conditions(trade_rules.directory(bytes(0x4900)+out,offsets))==data,"Rule structure")
    return bytes(out)


def views(image):
    rules = trade_rules.rules(image)
    starts = [r["start"] for r in rules]+[rules[-1]["stop"]]
    yield Unit("MarketRules",0,EF+0x4900,EF+0x528B,conditions(rules),partial(emit_rules,offsets=starts),
               ("EvaluateTradeCondition",),"5K")
    yield from rows(image,"MarketRuleOffsets",0x5300,256,2,columns("offset",2),"EvaluateTradeCondition")


def rows(image,family,p,n,width,schema,*readers,first=0):
    return table(image,"5K",family,EF+p,n,width,schema,*readers,first=first)


def saved(row):
    for key,n in (("holdings",32),("levels",13),("relations",20),("groups",6),("tactics",8)):
        if key=="levels":
            row.value("rating")
        if key=="groups":
            row.value("cash",6)
            row.value("multiplier",2)
            row.columns("selection title home partner")
        for v in row.rows(key,n):
            if key=="levels":
                v.bits(even=4,odd=4)
            else:
                v.value("relation" if key=="relations" else "bits_lsb_first")

    for _ in range(4):
        row.marker(0)
    row.value("saved_rating")
    row.value("old_rank",2)


def firm(row):
    row.value("reserved",maximum=0)
    row.value("portrait")
    row.value("area",maximum=26)
    row.columns("rule rating_delta multiplier_delta weight level_bias")


def location(row):
    first,count,_,_ = row.columns("first count portrait partner_list")
    require(count and first+count<=255 and row.fields["partner_list"]<26,"Location bounds")


def weight(row):
    row.columns("coefficient shift bid_factor variation unused support flags risk unlock_chance")
    for v in row.rows("memberships",3):
        g = v.value("group")
        require(g==255 or g<48,"Invalid trade group")
    row.value("bonus")
    row.value("blocked_set",maximum=63)
    row.columns("parameter power")


def area(row):
    row.columns("factor_a factor_b factor_c factor_d name base_rating portrait label")
    row.columns("input_08 input_09 series_9 series_11 level_cap rule")
    for v in row.rows("demand",16):
        v.value("factor")
    row.columns("tail_a tail_b")


def profile(row):
    row.columns("reference name attribute cash_scale parameter_4 rating")
    row.columns("field_6 field_7 field_8 field_9 rank_rule participant_rule qualify_rule rival_rule flags strategy")


def strategy(row):
    row.columns("funds cash_chance bid_chance side tactic_a tactic_b tactic_c tactic_d")
    row.columns("field_8 field_9 blocked_set risk_limit high_threshold low_threshold")
    for key in ("high","middle","low"):
        with row.child(key) as action:
            action.columns("reference_chance reference_tactic tactic_chance tactic support_chance group_chance")


def product(row):
    row.bits(cluster=1,series_flags=4,price_enabled=1,vary=1,enabled=1)
    row.columns("price shift change_factor variance sensitivity supply_weight demand_weight")


def outputs(row):
    for v in row.rows("products",4):
        code = v.bits(index=7,conditional=1)
        require(code<64 or 128<=code<=161 and (code-128)%3==0,"Conditional product offset")
        v.value("amount")


def factors(row):
    row.columns("series multiplier bias level_a level_b level_c multiplier_a multiplier_b")
    row.columns("area_a area_b rating_a rating_b field_c field_d demand level_bias")


def tactic(row):
    row.columns("rule price shift")
    row.value("handler",maximum=23)
    row.columns("effect delay field_6 restrictions")


def opening(row):
    row.columns("firm rule amount")
    for _ in range(5):
        row.marker(0)


def boundary(fields,values):
    require(fields==dict(offsets=values),"Unsafe trade list relocation")
    return b"".join(word(v) for v in values)


def indexed(image,family,start,base,n,end,step,schema,*readers):
    starts = [int.from_bytes(image[EF+i:EF+i+2],"little") for i in range(start,start+2*n,2)]
    require(starts[0]==0 and starts==sorted(starts) and starts[-1]<=end and
            all(x%step==0 for x in starts),"Trade directory bounds")
    yield Unit(family+"Offsets",0,EF+start,EF+start+n*2,dict(offsets=starts.copy()),
               partial(boundary,values=starts),readers,"5K")
    for i,(p,q) in enumerate(zip(starts,starts[1:]+[end])):
        if p==q:
            continue
        def listing(row,count=(q-p)//step):
            for item in row.rows("entries",count):
                schema(item)
        yield from rows(image,family,base+p,1,q-p,listing,*readers,first=i)


def owner(row):
    row.value("rule",maximum=254)
    row.value("owner",maximum=30)


def supply(row):
    require(row.value("slot_offset",2,maximum=2046)%2==0,"Bad production slot")


def extract(image):
    def emit(*args,**kw):
        return rows(image,*args,**kw)
    for name,p,reader in (("NewTrade",0,"InitializeFixedLeader"),("VentureTrade",0x2FC0,"InitTradeVenture")):
        yield from emit(name,p,1,99,saved,reader,"SeedAreaRatings")
    yield from emit("Firms",0x80,255,8,firm,"CheckLocalFirm","WeighTradeFirm","RateTradeHoldings")
    yield from emit("Markets",0x880,32,4,location,"ListLocalFirms","SelectTradePartner")
    yield from emit("PeriodEvents",0x900,32,4,columns("rule handler parameter high"),"ProcessTradePeriodEvents")
    yield from emit("NoticeRules",0x980,128,1,columns("rule"),"SnapshotTradeNotices")
    yield from emit("NoticeText",0xA00,128,1,columns("message_offset"),"ShowNewTradeNotices")
    yield from emit("FirmWeights",0xA80,255,16,weight,"ScaleFirmWeight","TryTradeGroupUnlock","InitNegotiationState")
    yield from indexed(image,"GroupMembers",0x1C00,0x1A80,49,261,1,columns("firm"),"ApplyTradeGroupWeight","BeginTradeGroupWeights")
    yield from emit("GroupRules",0x1C70,48,2,columns("rule",2),"TryTradeGroupUnlock")
    yield from emit("TradeTactics",0x1CD0,64,8,tactic,"UpdateTradeUnlocks","CheckTradeTactic","ExecuteTradeTactic")
    yield from emit("TacticCues",0x1ED0,64,4,columns("intro_type intro action_type action"),
                    "IntroduceFirstTactic","ExecuteFirstTactic")
    yield from emit("ReservedTactics",0x1FD0,7,1,columns("tactic"),"ProcessReservedTactics")
    yield from emit("BlockedTactics",0x1FE0,64,8,columns("bits_0 bits_16 bits_32 bits_48",2),"InitNegotiationState")
    yield from emit("TradeOpenings",0x21E0,32,8,opening,"SetOpeningChallenge","SetOpeningDefense")
    yield from emit("LinkRules",0x22E0,64,1,columns("rule"),"CheckTradeLinks")
    yield from emit("TradeLinks",0x2320,64,2,columns("left right"),"BuildTradeClusters")
    yield from emit("TradeAreas",0x23A0,32,32,area,"SeedAreaRatings","CapTradeAreaLevels","AddTradeDemand")
    yield from emit("DemandAdjustments",0x27A0,24,2,columns("product area_column"),"AddTradeDemand","BuildTradePrices")
    yield from emit("TradePartners",0x27E0,130,1,columns("portrait"),"AcceptTradePartner")
    yield from emit("PartnerOffsets",0x28E0,27,1,columns("offset"),"SelectTradePartner")
    yield from emit("TradeOwners",0x2900,30,16,profile,"SelectTradeRival","ListTradeParticipants","CalculateTradeCash",first=1)
    yield from emit("RivalPlans",0x2AE0,20,32,strategy,"ChooseRivalBid","RollRivalTactic",first=1)
    yield from emit("RivalSupport",0x2EA0,20,8,columns("first second third fourth fifth sixth seventh eighth"),
                    "RollRivalSupport",first=1)
    yield from emit("ProductReport",0x3040,53,1,columns("product"),"BuildTradeProductReport")
    yield from emit("Products",0x3080,64,8,product,"RunTradeProducts","CalculateTradeIndex","SetTradePriceBase")
    yield from emit("Coefficients",0x3480,64,16,factors,"ApplyTradeProductFactors","AddTradeDemand")
    yield from emit("FirmOutputs",0x3C80,255,8,outputs,"CheckTradeProductSlot","AccumulateFirmProducts")
    yield from indexed(image,"Suppliers",0x4780,0x4480,64,714,2,supply,"BuildTradeProductReport","RunTradeProducts")
    yield from emit("ProductRules",0x4880,12,3,columns("product fallback rule"),"ResolveProductID","CheckTradeProductSlot")
    yield from indexed(image,"Ownership",0x5D00,0x5500,256,1802,2,owner,"FindTradeOwner")
