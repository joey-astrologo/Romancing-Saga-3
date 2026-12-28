"""FE equipment, shop, school and menu selectors."""
from ..cartridge import require
from .fixed import columns,table


def weapon(row):
    row.bits(requirement=3,group=5)
    row.bits(power=7,high=1)
    row.columns("technique_a technique_b")


def guard(row):
    row.bits(requirement=3,group=5)
    row.value("parameter")
    row.bits(rate=7,numeric_mode=1)
    row.value("channels")


def armor(row):
    for group in ("physical","magic"):
        with row.child(group) as defense:
            defense.value("base")
            defense.bits(scale=3,flag=1,channels=4)
    row.value("resistance")
    row.bits(equip_mask=7,locked=1)
    row.bits(armor_class=3,field_flags=5)
    row.bits(double=1,charm=1,will=1,intelligence=1,endurance=1,speed=1,dexterity=1,strength=1)
    row.bits(weight=6,status10=1,high=1)


def spell(row):
    action = row.value("action")
    price = row.value("price",2)
    require((action==255 and price==65535) or (171<=action<=211 and price!=65535),"Spell offer or sentinel")


def unlock(row):
    row.value("source",maximum=1)
    row.value("chance",maximum=100)
    for slot in row.rows("candidates",8):
        slot.value("id")


def extract(image):
    def rows(family,p,n,width,fn,*readers,first=0):
        return table(image,"5H",family,0x3E0000+p,n,width,fn,*readers,first=first)
    yield from rows("RecoveryItems",0,8,4,columns("class_flags power parameter secondary"),
                    "ResolveItemRecovery","SelectItemHelp")
    yield from rows("Weapons",0x20,72,4,weapon,"DescribeWeapon","ComputeStrikePower","LocateWeaponTechniques",first=8)
    yield from rows("Guards",0x140,16,4,guard,"DescribeGuard","FindBattleGuard",first=80)
    yield from rows("Armor",0x180,128,9,armor,"MergeBattleArmorPiece","AddArmorStatBonus","CheckArmorSwap",first=96)
    yield from rows("ArtHelpIds",0x94C3,256,1,columns("message"),"DrawArtHelp")
    yield from rows("RecoveryHelpIds",0x95C3,8,1,columns("message"),"SelectItemHelp")
    yield from rows("WeaponIcons",0x95CB,32,2,columns("group_mask icon"),"DrawEquipmentIcon")
    yield from rows("ArmorIcons",0x960B,8,2,columns("equip_mask icon"),"DrawEquipmentIcon")
    yield from rows("ItemHelpIds",0x9778,32,1,columns("message"),"SelectItemHelp",first=224)
    yield from rows("ResistanceChecks",0x9798,16,3,columns("base full_stats half_stats"),"RollExtraResistance")
    yield from rows("SchoolOffers",0x9CA6,48,3,spell,"SpellPrice","ListSchoolOffers")
    yield from rows("SchoolMasks",0x9D36,16,1,columns("schools"),"ListAvailableSchools")
    yield from rows("Recipes",0x9DCE,48,4,columns("product parameter1 material parameter3"),"FindShopRecipe")
    yield from rows("EncounterUnlocks",0x9E8E,16,10,unlock,"CheckRosterUnlocks","CheckEnemyActionUnlock")


def stock(row):
    end = False
    for entry in row.rows("offers",10):
        item = entry.value("item")
        require(not end or item==255, "Hidden shop entry")
        end = item==255


def field_item(row):
    row.bits(mode=2,flag=1,wp=1,jp=1,lp=1,consume=1,enabled=1)
    row.bits(amount=7,full=1)


def property_flags(row):
    row.value("item")
    row.value("flags",2,maximum=2047)
    row.value("schools",maximum=63)


def views(image):
    for family,p,n,size,schema,reader in (
        ("ShopStock",0x97C8,40,10,stock,"LoadShopOffers"),
        ("ShopPrices",0x9958,256,2,columns("price",2),"ReadShopPrice"),
        ("FieldItemEffects",0x9738,32,2,field_item,"DecodeBagEffect"),
        ("BattleEquipmentProperties",0x9D4E,32,4,property_flags,"TestBattleEquipment")):
        yield from table(image,"5H",family,0x3E0000+p,n,size,schema,reader,first=224 if family=="FieldItemEffects" else 0)
