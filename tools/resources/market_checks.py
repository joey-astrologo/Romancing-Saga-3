"""Compare trade conditions, owner chains and weights with C4 on controlled WRAM."""
from collections import defaultdict
import json

from ..cartridge import require
from ..trade_rules import rules
from . import market
from .packing import word
from .probe import execute
from .runtime import differences

SETUP = """lda.w #$0A00
tcd
sep #$20
lda.b #$7E
pha
plb
rep #$30
"""


def seed(state):
    # AdvanceTradeSeed uses signed M7A partial products, and carries the
    # overflow of the first high byte addition into the second multiplicand.
    def signed(x):
        return ((x+32768)&65535)-32768
    lo,hi = signed(state),signed(state>>16)
    a = (lo*109&0xFFFFFF)+((lo*78&0xFFFFFF)<<8)
    return (a+((hi*109+(a>>32))<<16)+(hi*78<<24)+0x300039)&0xFFFFFFFF


def evaluate(rows,index,fill,random):
    require(rows[index]["clauses"],"No predicate for empty interval")
    result = False
    value = lambda n:int.from_bytes(bytes([fill])*n,"little")
    for clause in rows[index]["clauses"]:
        op,args = clause["op"],clause["args"]
        if op<=1:
            test = op==1
        elif op==2:
            test = evaluate(rows,args[0],fill,random)
        elif op==3:
            random[0] = seed(random[0])
            test = ((random[0]>>16)&255)+args[0]>=256
        elif op==4:
            test = bool(fill&(1<<(args[0]%8)))
        elif op==5:
            test = fill==args[1]
        elif op in (6,7):
            test = value(op-5)>=args[1]
        elif op==8:
            test = fill<128 and value(6)>=sum(v<<(16*i) for i,v in enumerate(args[1:]))
        elif op==9:
            test = bool(fill&(1<<(random[1]%8)))
        else:
            test = fill==args[0]
        test ^= clause["negate"]
        result = (result and test) if clause["combine"]=="and" else (result or test)
    return result


def prelude(v):
    # All tested predicate loads fall in these ranges in Rev 1.
    return SETUP+f"""ldx.w #$0AFC
lda.w #${v*257:04X}
Prepare:
sta.w $F000,x
sta.w $B800,x
sta.w $C900,x
dex
dex
bpl Prepare
sta.w $0B00
sta.w $0B02
sta.w $1316
"""


def batch(image,cases,folder,refresh,start="",edits=()):
    for i in range(0,len(cases),128):
        chunk = cases[i:i+128]
        commands = [((start if j==0 else "")+asm,addr,len(expected))
                    for j,(asm,addr,expected) in enumerate(chunk)]
        actual = execute(image,0xC4,commands,folder/str(i),refresh,edits)
        for j,(_,_,expected) in enumerate(chunk):
            require(actual[:len(expected)]==expected,
                    f"{folder.name}/{i+j} {actual[:len(expected)].hex()} expected {expected.hex()}")
            actual = actual[len(expected):]


def gates(image,folder,refresh,ownership):
    definitions = rules(image)
    require(sum(bool(r["clauses"]) for r in definitions)==213,"Trade rule population")
    for v in (0,85):
        tests = []
        for i,row in enumerate(definitions):
            if not row["clauses"]:
                continue
            random = [0,i]
            answer = evaluate(definitions,i,v,random)
            asm = SETUP+f"""stz.b $88
stz.b $8A
lda.w #${i:04X}
sta.b $08
jsr.w $06E0
sta.b $8C"""
            tests.append((asm,0xA88,random[0].to_bytes(4,"little")+word(255*answer)))
        batch(image,tests,folder/f"gates{v}",refresh,prelude(v))
        owners = []
        for i,u in ownership.items():
            random = [0,i]
            for entry in u.fields["entries"]:
                owner = entry["owner"]
                if evaluate(definitions,entry["rule"],v,random) and (owner==0 or owner>=21 or v):
                    break
            else:
                raise ValueError("Unterminated ownership list")
            asm = SETUP+f"""stz.b $88
stz.b $8A
lda.w #${i:04X}
sta.b $08
jsr.w $0763
sta.b $8C"""
            owners.append((asm,0xA88,random[0].to_bytes(4,"little")+word(owner)))
        batch(image,owners,folder/f"owners{v}",refresh,prelude(v))


def weight_case(u,level,fields=None):
    f = fields or u.fields
    amount = (level+f["level_bias"])&255
    expected = 0 if amount>=128 else min(255,f["weight"]*amount//4)
    code = SETUP+f"""sep #$20
lda.b #${level:02X}
sta.w ${0xCCE0+f['area']:04X}
stz.w ${0xB800+u.slot:04X}
stz.w ${0x8000+f['area']:04X}
ldy.w #${u.slot:04X}
jsr.w $12BC
rep #$30"""
    return code,0xB900+u.slot,bytes([expected])


def validate(image,data):
    valid = {r["id"] for r in rules(image) if r["clauses"]}
    for family in data.values():
        for unit in family.values():
            for k,v in unit.fields.items():
                if k=="rule" or k.endswith("_rule"):
                    require(v in valid,f"Missing condition {unit.key}")
    visited = set()
    for i,u in data["Suppliers"].items():
        for item in u.fields["entries"]:
            p = item["slot_offset"]
            slot = data["FirmOutputs"][p//8].fields["products"][p%8//2]
            product = data["ProductRules"][slot["index"]//3].fields["product"] if slot["conditional"] else slot["index"]
            require(product==i and p not in visited,"Mismatched product/firm lists")
            visited.add(p)
    present = {8*i+2*j for i,u in data["FirmOutputs"].items() for j,v in enumerate(u.fields["products"])
               if v["index"] or v["conditional"]}
    require(present==visited and len(present)==357,"Missing supplier")
    groups = {(i,j["firm"]) for i,u in data["GroupMembers"].items() for j in u.fields["entries"]}
    hints = {(j["group"],i) for i,u in data["FirmWeights"].items() for j in u.fields["memberships"] if j["group"]!=255}
    return dict(suppliers=len(visited),only_list=sorted(groups-hints),only_hint=sorted(hints-groups))


def check(image,output,refresh=False):
    folder = output/"resources/trade"
    data = defaultdict(dict)
    for u in market.extract(image):
        data[u.family][u.slot] = u
    report = validate(image,data)
    gates(image,folder,refresh,data["Ownership"])
    batch(image,[weight_case(u,1+i%15) for i,u in data["Firms"].items()],folder/"weights",refresh)
    u = data["Firms"][0]
    f = dict(u.fields,weight=u.fields["weight"]+1)
    edits,digest = differences(image,u,f,[u.start+6])
    batch(image,[weight_case(u,10,f)],folder/"edit",refresh,edits=edits)
    report.update(edited=u.key,variant=digest)
    (folder/"report.json").write_text(json.dumps(report,indent=2,sort_keys=True)+"\n")
    print("PASS 213 nonempty trade rules and 256 owner chains twice, 357 suppliers, 255 weights and reversible edit")
