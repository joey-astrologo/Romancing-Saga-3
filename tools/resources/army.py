"""EF mass combat. Model the shared scenario pair once and keep ranks separate from weights."""
from functools import partial

from ..cartridge import require
from .archive import Unit
from .fixed import table,columns
from .packing import Reader,word
from .records import decode,encode
from .strategy import program

EF = 0x2F0000


def troops(row):
    row.value("type_mask")
    row.value("sprite",maximum=39)
    row.columns("attack defense speed resolve")


def commander(row):
    row.columns("class attack_scale defense_scale step resolve bonus")
    row.value("preset",maximum=69)
    alternate = row.value("alternate")
    require(alternate==255 or alternate<70,"Invalid alternative preset")
    row.columns("parameter regroup",2)


def orders(row):
    for v in row.rows("orders",8):
        order = v.value("id")
        require(order==255 or order<50,"Invalid order")


def initial(row):
    for v in row.rows("known",16):
        v.value("bits_msb_first")
    row.columns("formation alternate")
    orders(row)
    for v in row.rows("tail",4):
        v.value("state",2,maximum=0)


def preset(row):
    row.value("formation",maximum=31)
    row.value("script",2,0xC01D,0x9592)
    orders(row)


def formation(row):
    row.columns("attack_roll attack_base defense_roll defense_base step_roll step_base")
    selector = row.bits(leader_squad=4,placement=4)
    g = row.value("group_count",maximum=3,minimum=1)
    seen = 0
    for mask in row.rows("groups",g):
        bits = mask.value("members",2,minimum=1)
        require(not seen&bits,"Repeated squad")
        seen |= bits
    n = row.value("squad_count",maximum=16,minimum=1)
    require(seen==(1<<n)-1 and selector&15<n and selector>>4<3,"Bad formation")
    for squad in row.rows("squads",n):
        for key in ("start","end"):
            with squad.child(key) as end:
                end.bits(y=4,x=4)
    total = sum(r.value("share") for r in row.rows("weights",n))
    require(0<total<256,"Invalid troop distribution")
    for rank in row.rows("ranks",n):
        rank.value("attribute",maximum=3)


def scenario(row,shared=False,shared_header=False):
    flags = row.bits(party_scale=1,enemy_scale=1,scale_options=6)
    mask = row.value("type_mask")
    require(not shared_header or flags==mask==0,"Changed shared troop pair")
    row.columns("strength attack defense speed resolve enemy_threshold party_threshold")
    row.columns("map map_colors sound")
    row.value("terrain",maximum=11)
    row.columns("enemy_limit party_limit enemy_y party_y")
    row.value("script",2,0xC01D,0x9592)
    row.value("parameter",2)
    row.value("party_palette",maximum=15)
    row.value("enemy_palette",maximum=15)
    row.bits(options=6,autostart=1,override_bonus=1)
    for side in ("party","enemy"):
        with row.child(side) as team:
            leader = team.value("commander")
            require(leader==255 or leader<88,"Invalid commander")
            team.value("leader_type",maximum=47)
            n = team.value("type_count",maximum=5,minimum=1)
            if shared and side=="enemy":
                require(n==5,"Changed shared roster")
                n -= 1
            for item in team.rows("types",n):
                item.value("type",maximum=47)
                item.bits(count=6,requires_flag=1,from_wram=1)


def diagram(row):
    row.value("divider",maximum=21)
    for marker in row.rows("markers",21):
        xy = marker.bits(x=4,y=4)
        require(xy==255 or xy<192,"Marker outside prep grid")


def terrain(row):
    for line in row.rows("rows",8):
        for cell in line.rows("cells",16):
            cell.value("effect",maximum=12)


def order(row):
    row.bits(duration_group=4,uses=4)
    row.columns("parameter_one parameter_two parameter_three")


def caption(row):
    row.columns("primary effect a b c")
    row.columns("before after delay",2)
    row.columns("secondary next_effect next_a next_b next_c")


def directory(image,p,count,base,limit,schema,family,*readers):
    stream = Reader(image,EF+p)
    offsets = [stream.number() for _ in range(count)]
    unique = sorted(set(offsets))
    require(unique[0]==0 and unique[-1]<limit,"Invalid army directory")
    def freeze(data):
        require(data["offsets"]==offsets,"Moved army offsets")
        return b"".join(map(word,offsets))
    yield Unit(family+"Offsets",0,EF+p,stream.p,dict(offsets=offsets.copy()),freeze,readers,"5K")
    if schema==scenario:
        require(offsets==unique and image[EF+base+offsets[16]:EF+base+offsets[16]+2]==bytes(2),
                "Changed scenario 15 shared troop pair")
    for off,end in zip(unique,unique[1:]+[limit]):
        index = offsets.index(off)
        reader = Reader(image,EF+base+off,EF+base+end)
        layout = partial(scenario,shared=index==15,shared_header=index==16) if schema==scenario else schema
        fields = decode(layout,reader)
        require(reader.end-reader.p==({15:0,25:1}.get(index,0) if schema==scenario else {6:1,22:12}.get(index,0)),
                f"Unexplained tail in {family}/{index}")
        yield Unit(family,index,EF+base+off,reader.p,fields,partial(encode,layout),readers,"5K")


def extract(image):
    def emit(name,p,n,width,schema,*readers):
        return table(image,"5K",name,EF+p,n,width,schema,*readers)
    yield from emit("HeroTactics",0x8000,8,34,initial,"LoadHeroScratch","GatherPrepOrders")
    yield from emit("Troops",0x8110,48,6,troops,"CreateArmyTroops","SetArmyLeaderStats")
    yield from emit("Commanders",0x8290,89,12,commander,"LoadPartyArmyLeader","PreviewGuestLeader")
    presets = list(emit("ArmyPresets",0x8E90,70,11,preset,"SelectPartyArmyPreset","SetEnemyArmyPreset"))
    yield from presets
    yield from directory(image,0xC792,32,0x9192,0x39B,formation,"Squads",
                         "BuildPartyArmyGroups","SetPartySquadEndpoints","DividePartySquads","AssignPartySquads")
    scenarios = list(directory(image,0xC756,30,0xC056,1395,scenario,"ArmyScenarios",
                               "ReadArmyScenario","BuildArmyParty","BuildArmyEnemy","EvaluateArmyScenario"))
    yield from scenarios
    yield from program(image,tuple(r.fields["script"] for r in presets+scenarios[1:]))
    yield from emit("ContactCosts",0xC7D2,50,4,columns("normal guard evade class_three"),"ArmyContactCost")
    yield from emit("ResolveRates",0xC89A,50,2,columns("spend recover"),"TickEnemyResolve","TickPartyResolve")
    yield from emit("ArmyImpulse",0xC8FE,1,3,lambda r:(r.value("push",2),r.value("drain_percent")),"QueuePartyPush","DrainEnemyCharge")
    yield from emit("ArmyCaptions",0xC901,39,16,caption,"ResolveCaptionProgram","FinishCaption","DispatchArmyEffect")
    yield from emit("TroopColors",0xCB81,16,3,columns("first second third"),"LoadArmyTroopColors")
    yield from emit("TroopTiles",0xCBB1,40,2,columns("offset_from_a000",2),"SetPartyTroopTiles")
    def timing(row):
        row.value("timing")
        row.bits(animation=5,flags=3)
    yield from emit("TroopTiming",0xCC01,40,2,timing,"SetEnemyTroopTiles")
    yield from emit("ArmyGround",0xCC51,12,128,terrain,"LoadArmyTerrain")
    yield from emit("GroundEffects",0xD3D1,13,8,columns("mask match handler a b c d e"),
                    "ApplyArmyTerrain","MatchArmyTerrain","DamageArmyObstacle")
    yield from emit("Orders",0xD471,50,4,order,"GetArmyOrderUses","AccumulateArmyOrderTime","PartyOrderParameterOne")
    yield from emit("OrderThresholds",0xD539,3,1,columns("prefix_count"),"TestArmyOrderPool")
    yield from emit("OrderPool",0xD53C,32,1,columns("known_bit"),"LearnArmyOrder")
    yield from emit("MarkedOrders",0xD55C,16,1,columns("known_bit"),"LearnMarkedOrder")
    yield from emit("OrderAnnouncements",0xD56C,50,1,columns("program"),"AnnouncePartyOrder")
    yield from emit("ArmyDiagrams",0xD59E,16,22,diagram,"DrawFormationDiagram")
    yield from emit("GuestPortraits",0xD6FE,32,1,columns("portrait"),"PreviewGuestLeader")
    yield from emit("ArmyIntroductions",0xD71E,30,2,columns("message",2),"IntroduceArmyScenario")
    yield from emit("ArmyZones",0xD75A,3,2,columns("left right"),"CheckArmyZone")
    yield from emit("ArmyScatter",0xD760,3,2,columns("limit divisor"),"ComputeArmyScatter")
    yield from emit("ScatterScale",0xD766,1,1,columns("multiplier"),"ComputeArmyScatter")
    yield from emit("ZoneReduction",0xD767,1,2,columns("subtract",2),"ApplyArmyRegionTest")
    yield from emit("ArmyRegions",0xD769,2,4,columns("left right top bottom"),"ApplyArmyRegionTest","MarkPartyInRegion")
    yield from emit("ArmyStages",0xD771,6,4,columns("map colors caption terrain"),"LoadArmyCaptionStage")
    def order_class(row):
        row.bits(group=7,add_duration=1)
    yield from emit("OrderClasses",0xD789,50,1,order_class,"AccumulateArmyOrderTime","IssuePartyOrder")
    yield from emit("ClassBonuses",0xD7BB,7,2,columns("ticks",2),"IssuePartyOrder")
    yield from emit("PrepOrders",0xD7C9,48,1,columns("id"),"GatherPrepOrders")
    yield from emit("ArmyBonus",0xD7FB,1,3,columns("attack_scale defense_scale strength"),"ApplyArmyItemBonus")
    yield from emit("GuardReduction",0xD7FE,1,1,columns("deduction"),"RollAreaGauge")
