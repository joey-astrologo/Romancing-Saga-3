"""Recruitment, formation, advancement, stat and command selection data in FE."""
from ..cartridge import require
from .fixed import columns, table

STATS = "strength dexterity speed endurance intelligence will charm"


def member(row):
    row.columns("sprite title flags")
    row.bits(2,hp=10,hp_flags=5,scale_hp=1)
    row.value("lp")
    row.columns(STATS)
    for entry in row.rows("skills",8):
        entry.bits(level=5,school=2,scale=1)
    row.value("growth_order",maximum=7)
    row.value("aptitude",maximum=15)
    for group in ("techniques","spells","weapons","armor"):
        for entry in row.rows(group,4):
            item = entry.value("id")
            if group in ("weapons","armor") and item!=255:
                require((item<96 if group=="weapons" else 96<=item<224),"Initial equipment class")
    row.value("formation",maximum=10)
    row.value("star",maximum=4)
    row.value("aptitude_row",maximum=4)
    row.value("specialty",maximum=8)
    row.columns("weapon_class armor_class restrictions trailing")
    row.marker(255)


def affinity(row):
    for group,n in (("weapon",5),("school",6)):
        for entry in row.rows(group,n):
            entry.value("value")
    row.columns("field_0b threshold wp jp hp")


def order(row):
    require(sorted(v.value("field") for v in row.rows("priority",16))==list(range(16)), "Award permutation")


def roster(row):
    row.value("sprite")
    row.value("member",maximum=7)
    row.columns("label title")


def school_rule(row):
    row.value("specialty",maximum=8)
    row.value("star",maximum=4)
    row.value("mask",minimum=1)
    row.value("school",maximum=5)


def specialty(row):
    # C5:9664 indexes from F025. Choice eight increments F030.
    require(row.value("skill") in (0,1,2,3,4,11),"Unsafe starting skill offset")
    row.value("weapon",maximum=95)


def views(image):
    for name,p,count,width,schema,reader in (
        ("MemberTemplates",0x0600,48,48,member,"InitializeMember"),
        ("GrowthThresholds",0x31AA,21,1,columns("threshold"),"GrowthChanceFromScores"),
        ("GrowthAffinities",0x31BF,48,16,affinity,"CalculateLevelChances"),
        ("GrowthOrders",0x34BF,8,16,order,"ProcessGrowthOrder"),
        ("HeroRoster",0x961B,8,4,roster,"SelectHeroRecord"),
        ("HeroSchools",0x96EE,6,4,school_rule,"SetHeroStartingMagic"),
        ("HeroSpecialties",0x9706,9,2,specialty,"ApplyHeroSpecialty")):
        yield from table(image,"5I",name,0x3E0000+p,count,width,schema,reader)


def modifiers(row):
    for stat in (STATS+" hp").split():
        with row.child(stat) as delta:
            delta.bits(amount=7,subtract=1)


def formation(row):
    limits = [v.value("through") for v in row.rows("targets",5)]
    require(limits==sorted(limits) and limits[-1]==255,"Formation target bounds")
    for v in row.rows("positions",5):
        v.bits(quarters=2,slower=1,other=5)
    row.value("effect")


def positions(row):
    for pair in row.rows("slots",6):
        pair.columns("y x")


def moves(row):
    for v in row.rows("moves",6):
        i = v.value("combination")
        require(i==255 or 32<=i<96,"Combination outside roster")
    row.bits(flags=7,include_pairs=1)


def pairings(row):
    for v in row.rows("options",6):
        offset,action = v.columns("partner_field action")
        require((offset==action==255) or (42<=offset<=47 and action<96),"Unresolved partner")


def increases(row):
    limits = [v.value("threshold") for v in row.rows("steps_descending",8)]
    require(limits==sorted(limits),"Rank increase thresholds")


def parameters(row):
    row.value("hp_multiplier")
    row.value("hp_divisor",minimum=1)
    row.columns("recovery list_limit reduction periodic mastery evasion action_a action_b group prize")
    row.value("specialty_offset",minimum=1)
    row.columns("specialty_ratio dry_bonus")


def extract(image):
    def rows(family,p,n,width,fn,*readers):
        return table(image,"5I",family,0x3E0000+p,n,width,fn,*readers)
    yield from rows("ConditionLevels",0x2E20,8,4,columns("level_a effect_a level_b effect_b"),"ClearConditionsByLevel")
    yield from rows("BattleConstants",0x3170,1,15,parameters,"CalculateHPChance","AddDryGrowthBonus",
                    "IsWeaponSpecialist","ComputeConditionRecovery","CalculateEnemyActionLimit","AddEnemyPrize")
    yield from rows("ChanceCurves",0x3180,21,1,columns("normal"),"LookupBattleChance")
    yield from rows("AlternateCurves",0x3195,21,1,columns("alternate"),"LookupBattleChance")
    yield from rows("FormationEffects",0x68CB,32,11,formation,"RollFormationTarget","RollFormationPriority","ApplyFormationSpeed")
    yield from rows("FormationPositions",0x73EB,32,12,positions,"BuildBattlePartyBounds","LocateBattleFormation")
    yield from rows("FormationPanels",0x763B,32,12,positions,"LocateBattleFormationBonus","ShowPlacementResources")
    yield from rows("CommanderMoves",0x939B,32,7,moves,"BuildCommanderMoves","AppendCommanderMoves")
    yield from rows("SchoolPairs",0x947B,6,12,pairings,"GatherCombinedArts","ScoreCombinedArts")
    yield from rows("StarNames",0x963B,5,1,columns("name"),"LoadStarNames")
    yield from rows("SpecialtyNames",0x9640,9,1,columns("name"),"LoadWeaponNames")
    yield from rows("StarModifiers",0x9649,5,8,modifiers,"ApplyMemberTraits")
    yield from rows("SpecialtyModifiers",0x9679,9,8,modifiers,"ApplyMemberTraits")
    yield from rows("LeaderAptitudes",0x96C1,5,9,columns("sword greatsword axe mace spear shortsword bow unarmed magic"),
                    "RestoreMemberTemplateFields")
    yield from rows("RetainEquipment",0x9718,32,1,columns("keep_lsb_first"),"TestEquipmentRetention")
    yield from rows("RankIncreases",0x9B7D,17,8,increases,"RaiseGlobalBattleRank","RaiseLocalBattleRank")
    yield from rows("RankCaps",0x9C05,17,1,columns("maximum"),"ClampBattleProgress")
    yield from rows("BackdropFields",0x9C16,80,1,lambda v:v.bits(environment=7,random_change=1),
                    "ResetBattleState","TryBackdropEvent")
    yield from rows("FormationHelp",0x9C66,32,1,columns("message"),"LocateFormationHelp")
    yield from rows("FormationOverrides",0x9C86,32,1,columns("combination"),"TestFormationOrder","AppendCommanderMoves")
    yield from table(image,"5I","PartyOrder",0x17E000,32,6,navigation,"BuildBattlePartyBounds","BuildPartyBounds")
    yield from table(image,"5I","CombinedSchools",0x17E4F4,9,6,partner,
                     "OrderCombinationPartners","SetCombinedBattleLevel",first=87)


def navigation(row):
    slots = [v.value("slot") for v in row.rows("order",6)]
    live = [i for i in slots if i!=255]
    require(slots[:len(live)]==live and sorted(live)==list(range(len(live)-1))+[5],"Invalid formation order")


def partner(row):
    row.value("action",minimum=87,maximum=95)
    row.value("lead",minimum=5,maximum=10)
    for v in row.rows("support",4):
        i = v.value("skill")
        require(i==255 or 5<=i<=10,"Invalid partner skill")
