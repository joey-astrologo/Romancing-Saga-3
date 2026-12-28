"""Exercise C2 native stat, action and encounter setup against FE records."""
from copy import deepcopy
import json

from ..cartridge import require
from . import actions, encounters, enemies
from .packing import word
from .probe import execute
from .runtime import differences

SETUP = """lda.w #$0900
tcd
sep #$20
lda.b #$7E
pha
plb
ldx.w #$0000
stx.b $03
stx.b $14
"""


def compare(image,folder,cases,refresh=False,edits=(),batch=96):
    for p in range(0,len(cases),batch):
        group = cases[p:p+batch]
        commands,checks = zip(*group)
        raw = execute(image,0xC2,commands,folder/str(p),refresh,edits)
        for i,((_,_,n),fields) in enumerate(group):
            for offset,value in fields.items():
                expected = bytes([value]) if type(value) is int else value
                actual = raw[offset:offset+len(expected)]
                require(actual==expected,f"{folder.name} case {p+i} +{offset:X} expected {expected.hex()} got {actual.hex()}")
            raw = raw[n:]


def scaled_hp(hp,progress,factor):
    return min(65535,(hp+(hp//32)*(progress//8))*factor)


def enemy_case(u,pages,hp=None):
    i,f = u.slot,u.fields
    actor = 0x2000+(i%2)*128
    progress = (i*13)%256
    factor = 1+i%3
    asm = SETUP+f"""ldx.w #${actor:04X}
stx.b $B8
ldx.w #${0x8000+i:04X}
stx.w ${actor:04X}
stz.w $F4A2
lda.b #${progress:02X}
sta.w $F532
lda.b #$01
sta.b $04
lda.b #${factor:02X}
sta.w ${0x1422+i%2:04X}
jsr.w $055F
jsr.w $19BD"""
    raw = u.pack(f)
    scaled = scaled_hp(f["hp"] if hp is None else hp,progress,factor)
    wp = min(250,f["weapon_level"]*7)
    jp = min(250,f["spell_level"]*8)
    return ((asm,actor,80),{
        3:raw[:2],7:f["status"],11:raw[3],20:word(scaled)*2,24:bytes([1,1,wp,wp,jp,jp]),
        30:raw[6:13],37:bytes([raw[13]])*5+bytes([raw[14]])*6+raw[13:14],50:raw[15:17],
        55:pages[f["primary"]]+pages[f["secondary"]],71:raw[19:22]+b"\xff"+raw[22:24]+b"\xff\xff"+raw[24:] })


def header_case(u,image):
    f = u.fields
    asm = SETUP+f"""stz.w $1314
lda.b #${u.slot:02X}
sta.w $1306
jsr.w $09F4"""
    result = {0:f["mode"],8:bytes((f["lead_scale"],f["other_scale"])),28:word((u.start+6)&65535)}
    if f["messages"]!=255:
        result[30] = word(0x915B+8*f["messages"])
    if f["mode"]==14:
        result[0x145D-0x141A] = image[u.start+17:u.start+29]
        result[0x1469-0x141A] = word((u.start+29)&65535)
    if f["mode"]==17 and f["script"]!=255:
        result[0x1539-0x141A] = bytes([f["script"]])+word(0x926B+9*f["script"])
    if f["mode"] in (0,1,3):
        result[1] = bytes([f["lead_group"]|f["companion_group"]<<4,f["rank_delta"]|f["negative"]<<7])
    return (asm,0x141A,0x124),result


def attack_case(u):
    asm = SETUP+f"""ldx.w #$153D
stx.b $A2
lda.b #${128 if u.family=='EnemyAttacks' else 0:02X}
sta.w $153D
lda.b #${u.slot:02X}
sta.b $42
jsr.w $04A8
ldx.b $AD
stx.b $B0
lda.b $AF
sta.b $B2
jsr.w $B77B"""
    f = u.fields
    return (asm,0x9B0,48),{0:(u.start+0xC00000).to_bytes(3,"little"),
                          41:bytes(f[k] for k in ("accuracy","power","attempts","scale")),47:f["parameter"]}


def check(image,output,refresh=False):
    folder = output/"resources/combat"
    population = list(enemies.extract(image))
    pages = {u.slot:u.pack(u.fields) for u in population if u.family=="ActionPages"}
    actors = [u for u in population if u.family=="Enemies"]
    compare(image,folder/"templates",[enemy_case(u,pages) for u in actors],refresh)
    headers = [u for u in encounters.extract(image) if u.family=="Encounters"]
    compare(image,folder/"headers",[header_case(u,image) for u in headers],refresh)
    attacks = [u for u in actions.extract(image) if u.family=="EnemyAttacks"]
    compare(image,folder/"attacks",[attack_case(u) for u in attacks],refresh)
    rewards = [u for u in population if u.family=="Rewards"]
    compare(image,folder/"prizes",[reward_case(u,image) for u in rewards],refresh)
    compare(image,folder/"drops",[drop_case(u,i,k) for u in rewards
                                  for i,k in enumerate(("first","second","third","fourth"))],refresh)
    u = actors[0]
    fields = deepcopy(u.fields)
    fields["hp"] ^= 1
    changes,digest = differences(image,u,fields,[u.start+4])
    compare(image,folder/"hp",[enemy_case(u,pages,fields["hp"])],refresh,changes)
    report = dict(rewards=64,drop_columns=256,actors=len(actors),headers=len(headers),actions=len(attacks),edited=u.key,variant=digest)
    (folder/"report.json").write_text(json.dumps(report,sort_keys=True,indent=2)+"\n")
    print("PASS 320 scaled enemies, both action pages per enemy, 256 encounter headers, 256 attacks, 64 rewards and HP edit")


def reward_case(r, image):
    factor = r.slot%8
    source = r.fields["prize"]
    roll = 0 if source<=1 else image[0x17E63C]%source+1
    total = min(1000,(source+roll)*(image[0x3E317B]+factor))
    asm = SETUP+f"""ldx.w #$2000
stx.b $B8
ldx.w #$0000
stx.w $1487
lda.b #${0xC0+r.slot:02X}
sta.w $204F
lda.b #${factor:02X}
sta.b $5E
jsr.w $E1D5"""
    return (asm,0x1487,2),{0:word(total)}


def drop_case(r,i,column):
    # Single defeated, eligible enemy, force a zero roll by setting max=0.
    v = r.fields[column]
    expected = {253:17,254:18,255:0}.get(v,v)
    asm = SETUP+f"""ldx.w #$8000
stx.w $2000
lda.b #$01
sta.b $34
stz.b $46
stz.w $2005
lda.b #$80
sta.w $2007
lda.b #${r.slot:02X}
sta.w $204F
ldx.w #$1211
stx.w $2047
stz.w $0A3B
lda.b #${i:02X}
sta.w $0A3A
jsr.w $E0D8"""
    return (asm,0x946,1),{0:expected}


def forest(image, raw):
    # All six paired controller/fixture routes have this roster at the first phase.
    data = {u.slot:u for u in enemies.extract(image) if u.family=="Enemies"}
    for p,i in ((0,32),(128,240)):
        enemy = raw[p:p+128]
        u = data[i]
        require(int.from_bytes(enemy[:2],"little")&8191==i and enemy[20:24]==word(u.fields["hp"])*2,
                "Unexpected forest enemy")
        for key,dest in (("primary",55),("secondary",63)):
            offset = 0x3E5ECB+8*u.fields[key]
            require(enemy[dest:dest+8]==image[offset:offset+8],"Forest AI profile")
        require(enemy[71:74]==u.pack(u.fields)[19:22] and enemy[79]==u.pack(u.fields)[24],"Forest equipment")
