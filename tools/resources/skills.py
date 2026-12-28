"""Player and shared actions, technique availability, learning and upgrades."""
from functools import partial

from ..cartridge import require
from .actions import action
from .archive import Unit
from .fixed import columns, table
from .packing import Reader
from .records import decode, encode

BASE = 0x3E0000


def combination(row):
    for role in row.rows("roles",5):
        role.value("role",maximum=2)
    row.bits(participants=5,reserved=2,any_ready=1)
    row.columns("weapon_mask school_mask bypass_role compare_a compare_b chance")


def choices(row):
    row.value("basic")
    for name in ("primary","secondary"):
        k = row.value(name)
        require(k==255 or k<=7, "Unresolved weapon group")


def level(row):
    for column in row.rows("columns",16):
        column.value("multiplier")


def keyed(row, upgrades):
    seen = set()
    for group in row.rows("sources",stop=255):
        key = group.value("source",maximum=254)
        require(key not in seen, "Shadowed learning source")
        seen.add(key)
        for pair in group.rows("targets",group.value("count",minimum=1)):
            pair.value("action",maximum=95 if upgrades else 254)
            pair.value("difficulty")


def gates(row):
    for gate in row.rows("matches",stop=255):
        gate.value("action",maximum=254)
        gate.value("weapon",maximum=95)


def category(row):
    row.value("id")
    for entry in row.rows("arts",row.value("count",minimum=1)):
        entry.value("action")


def extract(image):
    def rows(family,p,n,width,fn,*readers,first=0):
        return table(image,"5H",family,BASE+p,n,width,fn,*readers,first=first)
    yield from rows("PlayerAttacks",0x0F00,256,14,action,
                    "LocateAlternateAction","ReadActionParameters","ComputeActionCost","FindArtClass")
    yield from rows("SharedAttacks",0x6EAB,96,14,action,"LocateOrdinaryAction","ReadActionParameters")
    yield from rows("Combinations",0x6A2B,96,12,combination,
                    "LocateBattleCombination","ValidateParticipants","LoadCombinationParameters")
    yield from rows("Proficiency",0x2E40,51,16,level,"ReadActionProficiency","SetBattleWeaponLevel")
    yield from rows("Aptitudes",0x353F,256,2,columns("types",2),"CheckTechniqueAptitude")
    yield from rows("Discounts",0x373F,48,2,columns("categories",2),"ApplyMemberDiscount")
    yield from rows("WeaponActions",0x379F,32,3,choices,"LocateWeaponTechniques")
    stream = Reader(image,BASE+0x37FF,BASE+0x38CF)
    for i,k in enumerate((*range(8),*range(170,206,7),216)):
        start = stream.p
        data = decode(category,stream)
        require(k==data["id"],"Wrong art category")
        yield Unit("ArtCategories",i,start,stream.p,data,partial(encode,category),
                   ("LocateWeaponTechniques","GatherKnownArts","FindArtClass"),"5H")
    # FindArtClass skips 38CF. Its extra read spans ArtSearchPrefix and two subsequent tables.
    require(stream.p==stream.end and image[stream.p:stream.p+2]==b"\xfe\xd4","Art category tail")
    yield from rows("WeaponMasks",0x392B,32,1,columns("mask"),"ComputeBattleWeaponMask")
    yield from rows("SparkWeapons",0x394B,1,0x63,gates,"CheckSparkWeapon")
    for family,p,end,combo,readers in (
        ("TechniqueSparks",0x3A4B,0x3C66,False,("SearchTechniqueSparks",)),
        ("CombinationSparks",0x3E4B,0x3E9A,True,("TryCombinationUpgrade",)),
        ("CommanderCounters",0x3F0B,0x3F1A,True,("SearchCommanderCounters",)),
        ("PersonalCounters",0x3F1B,0x3F3C,False,("SearchPersonalCounters","TryCounterUpgrade"))):
        yield from rows(family,p,1,end-p,partial(keyed,upgrades=combo),*readers)
    yield from rows("EvasionDifficulty",0x3D4B,256,1,columns("difficulty"),"LearnBattleEvasion")
    yield from rows("CombinationBits",0x3F4B,64,1,columns("learned_index"),
                    "IsCombinationLearned","LearnCombination",first=32)
    yield from rows("StrikeParameters",0x9B58,5,1,columns("parameter"),"ResolveIndexedStrike")
