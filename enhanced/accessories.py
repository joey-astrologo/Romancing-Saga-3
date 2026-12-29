"""Enhanced accessory definitions, native readers and English menu assets."""
from struct import pack

from english import menus
from english.build import read
from tools.cartridge import require
from . import ROOT, ITEM_START, ITEM_STOP, rules

SOURCE = "enhanced/accessories.py"
ITEMS = (
    ("Princess's Necklace",4, "Raises Will by 5.", "Khalid also gains 5 Charm."),
    ("Mage Ring",8, "Raises Magic by 5.", "Halves MP costs."),
    ("Expert Ring",128, "Raises Strength by 5.", "Halves WP costs."),
    ("Master Ring",64, "Raises Dexterity by 5.", "Easier mastery."),
)

# Reviewed LDA long,X sites for romArmor, grouped by native consumer.
# The two +7 bonus sites use the conditional helpers below.
LOADS = {
    "ChooseBattleArmorClass":((0xc211de,6),(0xc211e8,5)),
    "MergeBattleArmorPiece":((0xc21224,6),(0xc21235,4),(0xc21244,8),(0xc21255,8)),
    "RestoreArmorFlag":((0xc2a484,8),),
    "CheckEquipment":((0xc55889,5),(0xc55e19,5),(0xc55e50,5)),
    "ListArmorCandidates":((0xc56603,5),),
    "UpdateGearSummary":((0xc56745,7),(0xc5675c,8),(0xc56767,0),(0xc56778,2)),
    "DescribeArmor":((0xc56eb5,0),(0xc56ed7,2),(0xc56f26,8),(0xc56f4a,1),
                     (0xc56fbe,1),(0xc57054,0)),
    "GatherEquipmentMasks":((0xc57192,5),),
    "DrawEquipmentIcon":((0xc5e7b7,5),),
    "AddBattlePhysicalDefense":((0xfeca51,0),(0xfeca61,1),(0xfeca69,1)),
    "AddBattleMagicDefense":((0xfecaa1,2),(0xfecab1,3),(0xfecab9,3)),
}


def armor(stock):
    # Keep all 128 existing rows unchanged. E0–F5 are still field items,
    # FA–FE are unavailable. Pad to a bounded 160-row index space.
    data = bytearray(160*9)
    data[:128*9] = stock[0x3e0180:0x3e0600]
    for i,(_,bonus,_,_) in zip(rules.ACCESSORIES,ITEMS):
        p = (i-96)*9
        data[p:p+9] = bytes([3,0,3,0,0,32,0,bonus,0])
    return bytes(data)


def text(plan,font):
    rows = dict(read(ROOT/"private/english/resources/labels.json")["menu"]["items"])
    old = list(menus.inventory(font,rows))
    require([rows[i] for i in rules.ACCESSORIES]==[f"Item {i:02X}" for i in rules.ACCESSORIES],
            "Occupied accessory label")
    rows.update((i,row[0]) for i,row in zip(rules.ACCESSORIES,ITEMS))
    new = list(menus.inventory(font,rows))
    require(len(old)==len(new)==4,"Review dictionary expansion")
    for (name,p,before),(title,address,data) in zip(old,new):
        require((name,p,len(before))==(title,address,len(data)),"Changed atlas ownership")
        plan.hook("Accessory"+name,0xc00000+p,before,data,SOURCE,"DrawMenuItem",
                  owner=name,shadow=f"Shadow_{p+0x400000:06X}")
    # Extend the existing two-line Q/P description format. Its directory
    # and scripts fit unused cells inside the original English owner.
    tiles = bytearray()
    directory = bytearray()
    for _,_,top,bottom in ITEMS:
        for line in (top,bottom):
            count = (menus.compose(font,line)[1]+13)//16
            require(1<=count<=13,"Help line overflow")
            directory.extend(pack("<HH",count,0x2000+len(tiles)))
            tiles.extend(menus.raster(font,line,count))
    plan.menu("AccessoryHelpRows",0x5a4240,bytes(16),b"QPQ\0"*4,"ExtendedItemDescriptions","BeginHelp")
    plan.menu("AccessoryHelpWidths",0x5a4380,bytes(32),directory,"ExtendedItemDescriptions","CopyItemRow")
    require(0x442000+len(tiles)<=ITEM_STOP,"Accessory art overflow")
    plan.place("AccessoryText",0x442000,tiles,SOURCE,"CopyItemRow",256)


def install(plan,stock,labels,font):
    plan.place("ExpandedArmor",ITEM_START,armor(stock),SOURCE,"ArmorIndex",256)
    for consumer,sites in LOADS.items():
        for pc,column in sites:
            def load(p):
                return b"\xbf"+(p+column).to_bytes(3,"little")
            plan.hook(f"Armor_{pc:06X}",pc,load(0xfe0180),load(ITEM_START),SOURCE,consumer,
                      shadow="mirror" if pc&0x8000 else None)

    def call(name):
        return b"\x22"+labels[name].to_bytes(3,"little")

    def hook(name,pc,old,code=b""):
        before = bytes.fromhex(old)
        data = (code or call(name)).ljust(len(before),b"\xea")
        plan.hook(f"Bind_{pc:06X}",pc,before,data,SOURCE,name,
                  shadow="mirror" if pc&0x8000 else None)

    # Both C5 storage sites have already handled 00..07. Their next
    # branch is BCC large. F6..F9 join the ordinary nine-copy equipment.
    for pc in (0xc579d3,0xc57a10):
        hook("StorageClass",pc,"c9e09004c9f0")
    hook("BagLimit",0xc5609e,"bd2bf3c963")
    hook("BagLimit",0xc02e50,"bf2bf37ec963")
    hook("BagLimit",0xfeebef,"bd2bf3c963")
    hook("NormalizeCount",0xc56145,"c9649002a963")
    hook("StoryDeposit",0xc02a8e,"9f6af37e")
    hook("StorageByte",0xc02d49,"9002a9ff")
    # On overflow, leave the copy in storage (4F27) or use the
    # existing full-bag equipment fallback for a forced removal.
    hook("TakeBagCopy",0xc02ac6,"bf2bf37e1a9f2bf37e",
         call("TakeBagCopy")+bytes.fromhex("9003fa8018"))
    hook("MemberCopy",0xc02d23,"b92bf31a992bf3",call("MemberCopy")+bytes.fromhex("b0c5"))
    hook("ArmorIndex",0xc565e9,"38e9609047c980b043",call("ArmorIndex")+bytes.fromhex("b046"))
    hook("ArmorIndex",0xc5e7a0,"c9e0b03c38e960",call("ArmorIndex")+bytes.fromhex("b03a"))
    hook("MenuBonus",0xc5d717,"bf8701fe")
    hook("MenuAmount",0xc5d730,"29011a18")
    hook("CombatBonus",0xfecb3b,"bf8701fe")
    hook("CombatAmount",0xfecb53,"8584a01e00")
    hook("CampCost",0xc54719,"bf0d0ffe")
    hook("MasteryEligible",0xc2c396,"a547c904")
    hook("HalfCost",0xc2c019,"22bee6fe")
    hook("MasteryLimit",0xc2c3cc,"af7631fec548f030902e38e548858a648b",
         call("MasteryLimit")+bytes.fromhex("9032"))
    hook("HelpSelector",0xc56ac5,"c9e0902038e9e0c22029ff00aabf7897fe29ff00c9ff00d019",
         call("HelpSelector")+bytes.fromhex("b01e100b4820586a68")+call("BeginHelp")+
         bytes.fromhex("8048c9ff00d01a"))
    for name,pc,original,suffix in (
            ("CopyItemRow",0x5a40bc,"bf02435aaaa54a29ff000a0a0a0a0a0a3a547e5a",""),
            ("ItemHeight",0x5a4141,"a575c906f010c916f00cc924f004c934d009a9088002a918","f015"),
            ("BagHeight",0x5a4178,"c903f0dbc904f0d7c905f0cfc906f0cbc907f0c7c9f0f0c380ca","f0de80d9")):
        before = bytes.fromhex(original)
        data = (call(name)+bytes.fromhex(suffix)).ljust(len(before),b"\xea")
        owner = "item_help_rows_"+("5A40A0" if name=="CopyItemRow" else "5A4120")
        plan.menu(name+"Reader",pc,before,data,owner,name)
    text(plan,font)
