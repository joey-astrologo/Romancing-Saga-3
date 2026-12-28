"""Exercise the same party slots through original initialization, menu and battle code."""
from collections import defaultdict
from copy import deepcopy
import json

from .. import growth, members
from ..cartridge import require
from . import party
from .combat_checks import SETUP, compare
from .packing import word
from .probe import execute
from .runtime import differences


def member_case(u,progress,fields=None):
    asm = f"""sep #$20
lda.b #$7E
pha
plb
lda.b #${progress:02X}
sta.w $F532
ldx.w #$007F
Clear{u.slot}_{progress}:
stz.w $F000,x
dex
bpl Clear{u.slot}_{progress}
ldx.w #$0000
lda.b #${u.slot:02X}
jsl.l $FF6A37"""
    expected = members.initialize(bytes(128),u.slot,u.pack(fields or u.fields),progress)
    return (asm,0xF000,128),{0:expected}


def delta(v):
    return (-1 if v["subtract"] else 1)*v["amount"]


def traits(image,folder,data,refresh):
    cases,expected = [],bytearray()
    for star in data["StarModifiers"]:
        for weapon in data["SpecialtyModifiers"]:
            u = data["MemberTemplates"][(star.slot*9+weapon.slot)%8]
            asm = f"""sep #$20
lda.b #$7E
pha
plb
stz.b $06
lda.b #$01
sta.b $08
lda.b #${u.slot:02X}
sta.w $F000
lda.b #${star.slot:02X}
sta.w $F308
lda.b #${weapon.slot:02X}
sta.w $F309
jsr.w $E8B3"""
            cases.append((asm,0xF014,17))
            def stat(name):
                return u.fields[name]+delta(star.fields[name])+delta(weapon.fields[name])
            expected.extend(word(stat("hp"))*2+bytes(6)+bytes(stat(k) for k in party.STATS.split()))
    actual = execute(image,0xC5,cases,folder,refresh)
    for i in range(0,len(expected),17):
        require(expected[i:i+4]==actual[i:i+4] and expected[i+10:i+17]==actual[i+10:i+17], f"Trait mismatch {i//17}")


def formation_case(u,disabled):
    asm = SETUP+f"""lda.b #${u.slot+128*disabled:02X}
sta.b $38
lda.b #$05
sta.b $2D
"""
    checks = {}
    for i,v in enumerate(u.fields["positions"]):
        speed = 11+4*i
        asm += f"lda.b #${speed:02X}\nsta.w ${0x22E9+128*i:04X}\n"
        flags = v["quarters"]+4*v["slower"]+8*v["other"]
        checks[128*i+10] = 0 if disabled else flags
        adjustment = (speed//4)*v["quarters"]*(-1 if v["slower"] else 1)
        checks[128*i+32] = speed if disabled else speed+adjustment
    return (asm+"jsr.w $6586",0x2280,545),checks


def threshold_case(image,u):
    rank = u.slot%20
    actor = members.initialize(bytes(128),u.slot,u.pack(u.fields),u.slot*5)
    actor = bytearray(actor)
    actor[52:54] = word(0xFFE0)
    actor[122] = u.slot*5
    values,penalty = growth.thresholds(image,actor,rank)
    asm = member_case(u,u.slot*5)[0][0]+"\nrep #$30\n"+SETUP+f"""ldx.w #$F000
stx.b $B8
ldx.w #$FFE0
stx.w $F034
lda.b #${actor[122]:02X}
sta.w $F07A
lda.b #${rank:02X}
sta.w $2032
jsr.w $DE63
jsr.w $DEBE
jsr.w $DDCE
jsr.w $DF47"""
    return (asm,0x1489,17),{0:bytes(values[:11]),13:bytes(values[13:]+[penalty])}


def check(image,output,refresh=False):
    folder = output/"resources/party"
    data = defaultdict(list)
    for source in (party.views,party.extract):
        for u in source(image):
            data[u.family].append(u)
    templates = data["MemberTemplates"]
    compare(image,folder/"initial",[member_case(u,p) for u in templates for p in (0,255)],refresh)
    traits(image,folder/"traits",data,refresh)
    compare(image,folder/"formation",[formation_case(u,d) for u in data["FormationEffects"] for d in (False,True)],refresh)
    compare(image,folder/"growth",[threshold_case(image,u) for u in templates],refresh)
    caps = SETUP+"""ldx.w #$2000
stx.b $B8
ldx.w #$03E6
stx.w $2016
lda.b #$14
sta.w $2021
jsr.w $DCB3
lda.b #$FF
sta.w $201B
sta.w $201D
sta.w $2025
lda.b #$0D
jsr.w $DCED
lda.b #$0E
jsr.w $DCED
lda.b #$00
jsr.w $DD54"""
    compare(image,folder/"caps",[((caps,0x2016,16),{0:word(999),5:250,7:250,15:50})],refresh)
    curves = []
    for name,flag in (("ChanceCurves",0),("AlternateCurves",1)):
        for gap in range(-12,13):
            asm = SETUP+f"""lda.b #${20+gap:02X}
sta.b $83
lda.b #$14
sta.b $84
lda.b #${flag:02X}
sta.b $85
jsl.l $FEE8A7
sta.w $2000"""
            curves.append(((asm,0x2000,1),{0:next(iter(data[name][max(0,min(20,gap+10))].fields.values()))}))
    compare(image,folder/"curves",curves,refresh)
    u = templates[0]
    row = deepcopy(u.fields)
    row["strength"] ^= 1
    changes,digest = differences(image,u,row,[u.start+6])
    compare(image,folder/"change",[member_case(u,0,row)],refresh,changes)
    report = dict(templates=len(templates),formations=32,traits=45,edited=u.key,variant=digest)
    (folder/"report.json").write_text(json.dumps(report,sort_keys=True,indent=2)+"\n")
    print("PASS 48 party templates at two growth extremes, 45 traits, 32 formations, award thresholds, HP cap and stat edit")
