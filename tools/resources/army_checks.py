"""Native C3 army probes, with the strategy loop's direct page and data bank."""
from collections import defaultdict
import json

from .army import extract
from .packing import word
from .probe import execute
from .runtime import differences
from ..cartridge import require

ENTER = """lda.w #$0300
tcd
sep #$20
lda.b #$7F
pha
plb
"""


def run(image,folder,cases,refresh,edits=()):
    commands = [(ENTER+asm,p,len(v)) for asm,p,v in cases]
    result = execute(image,0xC3,commands,folder,refresh,edits)
    for i,(_,_,v) in enumerate(cases):
        require(result[:len(v)]==v,f"Army {folder.name}/{i} {result[:len(v)].hex()} expected {v.hex()}")
        result = result[len(v):]


def troop(i,fields):
    code = f"""ldx.w #${6*i:04X}
stz.b $2F
stz.b $78
stz.b $7C
ldy.w #$6F31
lda.b #$01
sta.b $36
sta.b $30
jsr.w Spawn{i}
bra Done{i}
Spawn{i}:
phx
jmp.w $75EF
Done{i}:"""
    return code,0x16F47,b"\x80\x80"+bytes(fields[k] for k in ("attack","defense","speed","resolve") for _ in range(2))


def check(image,output,refresh=False):
    folder = output/"resources/army"
    data = defaultdict(dict)
    for u in extract(image):
        data[u.family][u.slot] = u
    cases = [troop(i,u.fields) for i,u in data["Troops"].items()]
    for i,u in data["Orders"].items():
        n = u.fields["uses"]
        cases.append((f"rep #$20\nlda.w #${i:04X}\nsep #$20\njsr.w $7784\nsta.b $40",
                      0x340,bytes([n if n<10 else 255])))
    run(image,folder/"values",cases,refresh)
    # The preset is copied independently of the leader override at +17.
    cases = []
    for i,u in data["ArmyPresets"].items():
        f = u.fields
        code = f"ldx.w #$0000\nstx.b $54\nlda.b #${i:02X}\njsr.w $7B30"
        cases.append((code,0x17C69,bytes([f["formation"]])+word(f["script"])+bytes(o["id"] for o in f["orders"])))
    run(image,folder/"presets",cases,refresh)
    u = data["ArmyScenarios"][16]
    p = u.start-0x2FC072+1
    run(image,folder/"shared",[(f"ldx.w #${p:04X}\njsr.w $766F\nsta.b $40",0x340,b"\x00")],refresh)
    commands = {v["pc"]:v for v in data["ArmyScript"][0].fields["commands"]}
    entry = commands[data["ArmyScenarios"][15].fields["script"]]
    require(entry["operation"]=="ArmyCall" and entry["args"]["target"]==0xBF7B,"Changed strategy gateway")
    cases = []
    for n,m,result in ((20,0,0x80),(0,40,8),(20,40,0),(20,20,0),(40,20,0)):
        setup = f"""lda.b #${n:02X}
sta.w $6CD1
lda.b #${m:02X}
sta.w $6CD3
stz.w $6CEB
stz.w $6CEE
stz.w $6CE1
stz.w $6CE5
lda.b #$01
sta.w $7C86
sta.w $6CF9
ldx.w #$0000
stx.w $7F61
stx.w $0080
stx.w $0082
lda.b #$00
sta.l $7EF4A3
ldx.w #$BF7B
stx.b $58
lda.b #$EF
sta.b $5A
ldy.w #$0000
jsr.w $5769"""
        conditions = (m==0)+2*(n==0)+64*(m>n)+128*(m==n)
        cases.extend([(setup,0x17F61,word(conditions)),("",0xF4A3,bytes([result]))])
    run(image,folder/"decision",cases,refresh)
    u = data["Troops"][1]
    changed = dict(u.fields,attack=u.fields["attack"]+1)
    edits,digest = differences(image,u,changed,[u.start+2])
    run(image,folder/"edit",[troop(1,changed)],refresh,edits)
    report = dict(commands=len(commands),reachable=sum(c["reachable"] for c in commands.values()),
                  edited=u.key,variant=digest)
    (folder/"report.json").write_text(json.dumps(report,indent=2,sort_keys=True)+"\n")
    print("PASS 48 troop stat sets, 50 order uses, 70 presets, shared count, five army decisions and reversible edit")
