"""FE enemy templates, program pages, ranked groups, placement and rewards."""
from ..cartridge import require
from .fixed import columns, table


def profile(row):
    row.columns("class_flags field_flags")
    row.value("status",maximum=3)
    row.bits(pattern=5,rank=3)
    row.value("hp",2)
    row.columns("strength dexterity speed endurance intelligence will charm")
    row.columns("weapon_level spell_level growth_level spark_level")
    row.columns("primary secondary weapon_a weapon_b guard armor_a armor_b")
    row.bits(drop=6,reward_flags=2)


def transform(row):
    for key in ("before","after"):
        with row.child(key) as item:
            v = item.bits(2,enemy=13,flags=3)
            require(v&8191<320 or (key=="after" and v==65535), "Transformation ID")
    require((row.value("effect")==254)==(v==65535),"Inconsistent stage flag")


def choices(row):
    for c in row.rows("slots",8):
        c.value("action")


def rule(row):
    row.bits(chance=3,flags=2,round_three=1,round_two=1,round_one=1)
    for slot in row.rows("options",4):
        slot.bits(participants=5,flags=2,any_ready=1)
        slot.value("combination",maximum=95)


def layout(row):
    row.value("capacity",minimum=1,maximum=5)
    row.columns("height width")
    for slot in row.rows("slots",5):
        slot.columns("x y")


def navigation(row):
    for group in row.rows("rows",3):
        group.columns("one two three four five")


def lead(row):
    for slot in row.rows("ranks",16):
        slot.value("enemy")
        slot.value("layout",maximum=15)


def companions(row):
    previous = 255
    for slot in row.rows("choices",48):
        previous = slot.value("threshold",maximum=previous)
        slot.value("enemy")


def available_actions(row):
    for group in row.rows("groups",32):
        group.bits(**{f"slot{k}":1 for k in range(7,-1,-1)})

def extract(image):
    def rows(name,p,n,width,fn,*consumers):
        return table(image,"5G",name,0x3E0000+p,n,width,fn,*consumers)

    yield from rows("Enemies",0x3F8B,320,25,profile,"LocateEnemyTemplate","ExpandEnemyTemplate","ScaleEnemyHP")
    yield from rows("ActionPages",0x5ECB,256,8,choices,"CopyBattleProfile","ReadEnemyActionSlot")
    yield from rows("SoloEnemies",0x66CB,30,2,columns("enemy",2),"SetSingleEnemyFlag")
    yield from rows("Transformations",0x670B,16,5,transform,"TryEnemyTransformation")
    require(image[0x3E6707:0x3E6709]==image[0x3E675B:0x3E675D]==b"\xff\xff","Enemy list stop")
    yield from rows("Rewards",0x678B,64,5,columns("first second third fourth prize"),"FindBattleDrop","AddEnemyPrize")
    yield from rows("EnemyLayouts",0x756B,16,13,layout,"LocateEnemyLayout","BuildEnemyBounds")
    yield from rows("LeadGroups",0x77BB,16,32,lead,"PickLeadEnemy","RollIndependentEnemies")
    yield from rows("Companions",0x79BB,15,96,companions,"RollMixedCompanions")
    yield from rows("EncounterText",0x915B,8,8,columns("intro round_two round_three exit stage1 stage2 stage3 stage4"),
                    "ShowEncounterIntroduction","ShowEncounterRoundText","ShowTransformationText")
    yield from rows("WeaponFreeActions",0x9B5D,1,32,available_actions,"ValidateEnemyAction")
    yield from rows("EnemyScripts",0x926B,8,9,rule,"LocateEnemyScript","TryEnemyCombination","RollEnemyCombination")
    yield from table(image,"5G","EnemyNavigation",0x17E0C0,16,15,navigation,"LocateEnemyLayout")
    yield from rows("StageEnemyIds",0x9F82,10,2,columns("enemy",2),"RebuildStageEnemy")
    yield from table(image,"5G","SpecialEncounterRows",0x17E1B0,3,5,row_pair,"LocateEncounterRows")
    yield from table(image,"5G","EncounterOrderEight",0x17E1BF,3,8,columns("a b c d e f g h"),"LocateEncounterRows")
    yield from table(image,"5G","EncounterOrderFive",0x17E1D7,3,5,columns("a b c d e"),"LocateEncounterRows")


def row_pair(row):
    require(row.value("encounter") in (8,9,27),"Unknown encounter row")
    require((row.value("start",2),row.value("tail",2)) in ((0xE1BF,0xE1CF),(0xE1D7,0xE1E1)),
            "Bad navigation pair")
