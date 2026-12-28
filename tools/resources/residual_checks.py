"""5N independent boundary cases for FE's threshold walk and C1's E8 tile stamps."""
from copy import deepcopy
import json

from ..cartridge import require,sha
from .probe import execute
from .runtime import differences
from .residual_battle import battle,patterns

SETUP = """sep #$20
lda.b #$7E
pha
plb
"""


def animation(side,command,value):
    return (SETUP+f"""ldx.w #$1400
stx.b $9E
lda.b #${side*128:02X}
sta.w $1400
lda.b #${command:02X}
sta.w $1408
lda.b #${value:02X}
sta.w $140A
sta.b $E1
lda.b #$FE
sta.w $0F1B
jsl.l $FEE37C""",0x0F1B,1)


def stamp(fields):
    buf = bytearray()
    for line in fields["lines"]:
        for cell in line["cells"]:
            i = cell["tile"]
            buf.extend((((i//8)*32+(i%8)*2+32)&255, cell["flip_x"]*64+cell["flip_y"]*128))
    return bytes(buf)


def check(image,output,refresh=False):
    folder = output/"resources/residual"
    cases,expected = [],bytearray()
    for unit in battle(image):
        if unit.family!="AnimationBands":
            continue
        for group in unit.fields["actions"]:
            start = 0
            for step in group["steps"]:
                for value in sorted({start,step["through"]}):
                    cases.append(animation(unit.slot,group["action"],value))
                    expected.append(step["animation"])
                start = step["through"]+1
    require(execute(image,0xFE,cases,folder/"threshold",refresh)==expected,"FE animation switch")
    blocks = [u for u in patterns(image) if u.family=="EffectStamps"]
    expected = bytearray()
    calls = []
    for unit in blocks:
        f = unit.fields
        n = f["height"]*64
        calls.append((SETUP+f"""stz.w $0D69
ldx.w #${unit.slot+2:04X}
ldy.w #$0000
jsr.w $A932""",0x9600,n))
    raw = execute(image,0xC1,calls,folder/"blocks",refresh)
    for unit in blocks:
        f = unit.fields
        n = f["height"]*64
        require(b"".join(raw[i:i+f["width"]*2] for i in range(0,n,64))==stamp(f),
                f"C1 stamp {unit.slot:04X}")
        raw = raw[n:]
    unit = blocks[0]
    fields = deepcopy(unit.fields)
    fields["lines"][0]["cells"][0]["flip_y"] ^= 1
    edits,_ = differences(image,unit,fields,[unit.start+4])
    raw = execute(image,0xC1,calls[:1],folder/"edit",refresh,edits)
    require(raw[:2]==stamp(fields)[:2]!=stamp(unit.fields)[:2],"Stamp reflection edit")
    report = dict(switches=len(cases),blocks=len(blocks),edit=unit.key,rollback=sha(image))
    (folder/"report.json").write_text(json.dumps(report,indent=2,sort_keys=True)+"\n")
    print(f"PASS {len(cases)} animation thresholds, {len(blocks)} E8 stamps and reversible flip")
