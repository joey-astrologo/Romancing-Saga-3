"""Menu class and price lookup, armor, weapon, aptitude and attack checks."""
from collections import defaultdict
from copy import deepcopy
import json

from ..cartridge import require
from . import gear, skills
from .combat_checks import SETUP, attack_case, compare
from .packing import word
from .probe import execute
from .runtime import differences


def defenses(fields):
    x = fields["base"]
    scaled = (x,0,x//2,x+x//2,x*2,x*3,x,128)[fields["scale"]]
    return bytes(min(255,scaled) if fields["channels"]&mask else x for mask in (8,4,2,1))


def armor_case(u,fields=None):
    f = fields or u.fields
    asm = SETUP+f"""ldx.w #$0064
ClearArmor{u.slot}:
stz.w $2000,x
dex
bpl ClearArmor{u.slot}
ldx.w #$2000
stx.b $B8
stz.b $82
lda.b #${u.slot:02X}
jsr.w $1214
lda.b $82
sta.w $2000"""
    bonuses = bytes(f[k]*(1+f["double"]) for k in ("strength","dexterity","speed","endurance","intelligence","will","charm"))
    a,b = f["physical"],f["magic"]
    return (asm,0x2000,100),{0:f["weight"],4:f["field_flags"]<<3,7:f["status10"]<<4,30:bonuses,
                              89:bytes([a["base"],b["base"]])+defenses(a)+defenses(b),99:f["resistance"]}


def weapon_case(u,masks):
    asm = SETUP+f"""ldx.w #$2000
stx.b $B8
ldx.w #$FFFF
stx.w $2047
stx.w $2049
lda.b #${u.slot:02X}
sta.w $2047
jsl.l $FECBCC
jsl.l $FECB6A"""
    v = u.pack(u.fields)
    expected = {0:masks[v[0]>>3].fields["mask"]}
    if v[0]&248 in (96,112,120):
        expected[13] = v[2:]+(bytes([v[1]&127]) if v[2]&128 else b"")
    return (asm,0x2057,16),expected


def learn_case(u,aptitude,weapons):
    i = u.slot
    kind = (i*7)%16
    weapon = weapons[i][0] if weapons[i] else 255
    asm = SETUP+f"""ldx.w #$2000
stx.b $B8
lda.b #${kind:02X}
sta.w $2036
lda.b #${i:02X}
sta.b $42
jsr.w $A85B
beq NoBit{i}
lda.b #$01
bra SaveBit{i}
NoBit{i}:
lda.b #$00
SaveBit{i}:
sta.w $2000
ldx.w #$153D
stx.b $9E
stz.w $153D
lda.b #${weapon:02X}
sta.b $E4
jsr.w $A882
sta.w $2001
lda.b #$FF
sta.b $E4
jsr.w $A882
sta.w $2002"""
    gated = u.fields["priority_flags"]&2
    return (asm,0x2000,3),{0:aptitude.fields["types"]>>kind&1,
                            1:255 if gated and not weapons[i] else 0,2:255 if gated else 0}


def menu(image,folder,data,refresh):
    classes = {}
    for u in data["ArtCategories"]:
        for row in u.fields["arts"]:
            classes.setdefault(row["action"],u.slot)
    extra = sorted(set(image[0x3E38D1:0x3E39A5])-classes.keys())
    classes.update(dict.fromkeys(extra,15))
    cases,expected = [],bytearray()
    for u in data["PlayerAttacks"]:
        i = u.slot
        asm = f"""ldx.w #$EEEE
stx.b $06
stx.b $08
lda.w #${i:04X}
jsr.w $46C5
lda.w #${i:04X}
ldx.b $06
stx.b $10
ldx.b $08
stx.b $12
jsr.w $B13E
ldx.b $06
stx.b $13"""
        cases.append((asm,16,5))
        if i in classes:
            c = image[0x546A5+classes[i]]
            expected.extend([c,image[0x546B5+c],255 if u.fields["all_points"] else u.fields["cost"]])
        else:
            expected.extend([238]*3)
        expected.extend(word(data["ShopPrices"][i].fields["price"]))
    require(execute(image,0xC5,cases,folder/"items",refresh)==expected, "Menu category, cost or price")
    cases,expected = [],bytearray()
    prices = {255:0}
    for u in data["SchoolOffers"]:
        i = u.fields["action"]
        cases.append((f"stz.b $01\nlda.w #${i:04X}\njsr.w $55DD\nsta.b $10",16,2))
        expected.extend(word(prices.setdefault(i,u.fields["price"])))
    require(execute(image,0xC5,cases,folder/"spells",refresh)==expected,"School offer price")
    return extra


def check(image,output,refresh=False):
    folder = output/"resources/gear"
    data = defaultdict(list)
    for iterator in (gear.extract,gear.views,skills.extract):
        for u in iterator(image):
            data[u.family].append(u)
    extra = menu(image,folder,data,refresh)
    armor = data["Armor"]
    compare(image,folder/"armor",[armor_case(u) for u in armor],refresh)
    compare(image,folder/"weapons",[weapon_case(u,data["WeaponMasks"]) for name in ("RecoveryItems","Weapons","Guards")
                                   for u in data[name]],refresh)
    attacks = data["PlayerAttacks"]
    compare(image,folder/"player",[attack_case(u) for u in attacks],refresh)
    ordinary = []
    for u in data["SharedAttacks"]:
        asm = SETUP+f"lda.b #${u.slot:02X}\nsta.b $42\njsr.w $048C\njsr.w $B77B"
        ordinary.append(((asm,0x9B0,48),attack_case(u)[1]))
    compare(image,folder/"ordinary",ordinary,refresh)
    weapons = defaultdict(list)
    for row in data["SparkWeapons"][0].fields["matches"]:
        weapons[row["action"]].append(row["weapon"])
    compare(image,folder/"learn",[learn_case(u,data["Aptitudes"][u.slot],weapons) for u in attacks],refresh)
    u = armor[0]
    fields = deepcopy(u.fields)
    fields["physical"]["base"] ^= 1
    edits,digest = differences(image,u,fields,[u.start])
    compare(image,folder/"change",[armor_case(u,fields)],refresh,edits)
    report = dict(overlap_hits=extra,armor=len(armor),player=len(attacks),edited=u.key,variant=digest)
    (folder/"report.json").write_text(json.dumps(report,sort_keys=True,indent=2)+"\n")
    print(f"PASS armor, weapon classes, action costs, aptitude, prices, {len(extra)} overlapping menu hits and armor edit")
