"""Read back English menu pages, dry-fit alternatives and render from SFC pixels."""
from base64 import b64encode
from collections import Counter

from english import interface, layout
from research import require
from research.maze.dialogue import font
from tools.cartridge import sha
from . import prototype


HEAL = ("[Heal/Near/Single Ally] Restore HP.", "Cure sleep at Lv 15, paralysis at 30.")
LEVELS = ("The SFC recovery routine uses thresholds 15 and 30 for sleep and paralysis. "
          "Remaster method 5523 checks the same levels. These are battle effects.")
# Priority, fitted rows, evidence. All are proposals, including punctuation.
SUGGEST = {
    135:("Effect",("[Attack/Near/All Foes] Shoot arrows","that may blind all foes."),
         "Both versions flag the full enemy group. The SFC blindness effect can be resisted."),
    192:("Effect",HEAL,LEVELS),
    188:("Effect",HEAL,LEVELS),
    208:("Effect",("[Heal/Near/Single Ally] Restore HP.","Cure darkness at Lv 20."),
         "The second recovery table for Lunar Light clears blindness at 20. Method 5523 agrees."),
    57:("Effect",("[Attack/Near/Single Foe] An axe","blow that can lower strength.",
                  "Strong against skeletons."),
        "Shares the strength reduction record with Bonecrusher. The Japanese help includes this effect."),
    210:("Effect",("[Debuff/Near/All Foes] May charm","foes of the opposite sex."),
         "Both versions target the enemy group. The charm routine checks each pair for compatibility. "
         "Exact eligibility includes exceptions for unusual targets."),
    164:("Range",("[Attack/Long/Single Foe] Gather","energy and slam into a foe."),
         "Both remote flags are set. The Japanese remaster text also calls this a long attack."),
    63:("Range",("[Attack/Near/All Foes] Throw an axe","at each foe."),
        "The remote flags are clear despite the throwing animation. The remaster calls it long. "
        "Keep the current wording if the distinction adds little for group attacks."),
    193:("Range",("[Heal/Near/Single Ally] Cure all","ailments except petrification."),
         "Both remote flags are clear. This is an ally spell. The proposed wording also fixes the noun."),
    202:("Range",("[Attack/Near/All Foes] A solar wind","damages foes and may confuse them."),
         "Both remote flags are clear. The remaster calls it long. This is another group attack."),
    111:("Copy",("[Attack/Near/Single Foe] Strike","with the butt of your spear."),
         "Remove the double space and describe the end of the weapon directly."),
    113:("Copy",("[Attack/Near/Single Foe] Thrust","your spear for a critical hit."),
         "Tighten the English phrase about critical damage."),
}
NOTES = {
    156:"Keep lightning. Both versions specify blunt and lightning channels despite the Japanese speed idiom.",
    197:"The cost byte selects all remaining MP. The managed cost is 255. Avoid printing a fixed price.",
    182:"The existing text already mentions the delayed damage. The earlier controlled tests covered levels 20 and 21.",
    177:"The initial target and expanding area depend on proficiency. Preserve the explanation.",
    184:"Keep the explanation of additional targets as proficiency rises.",
    24:"Keep the explanation of additional targets as proficiency rises.",
}
INDEX = 0x456800


def line_width(f,line):
    return max(x for x,_ in interface.compose(f,line)[0])


def pack(f,lines):
    require(2<=len(lines)<=4,"Help requires one or two pages")
    data = b"".join(interface.help_line(f,line) for line in lines)
    return data.ljust(832*((len(lines)+1)//2),b"\0")


def pages(raw,k):
    slot = raw[INDEX+8*k:][:8]
    require(slot[0] in (3,4) and slot[1] in (0,1),"Bad page count")
    return [layout.physical(int.from_bytes(slot[i:i+3],"little"))
            for i in range(2,3+3*slot[1],3)]


def readback(raw,k):
    return b"".join(raw[p:p+832] for p in pages(raw,k))


def fit(raw,f,k,lines):
    edits = {}
    before = readback(raw,k)
    after = pack(f,lines)
    require(len(after)<=len(before) and after!=before,f"Help budget {k}")
    locations = pages(raw,k)
    for j in range(0,len(after),832):
        edits[locations[j//832]] = (before[j:j+832],after[j:j+832])
    if len(after)<len(before):
        i = INDEX+8*k+1
        edits[i] = (raw[i:i+7],b"\0"+raw[i+1:i+4]*2)
    return edits


def evidence(raw):
    def row(i):
        return raw[0x3e0f00+14*i:][:14]
    def extra(i):
        p = 0x3e2d00+6*row(i)[3]
        return raw[p:p+6]
    require(all(row(i)[8]&128 for i in (57,77,135)) and
            extra(57)==extra(77)==bytes.fromhex("0e0000800500") and extra(135)[1]==8,
            "Strength and blindness records")
    require(row(156)[4]==0x42 and row(210)[10]==32 and row(210)[5]==0xa4 and
            row(135)[5]==0xa4, "Damage channels or target dispatch")
    require([row(i)[3] for i in (188,192,208)]==[0,0,2] and
            all(row(i)[10]==10 for i in (188,192,208)) and
            raw[0x3e2e20:0x3e2e2c]==bytes.fromhex("1e0c0f04 1402ffff 1420ffff"),"Recovery data")


def describe(raw,record,skill):
    k = record["k"]
    r = raw[0x3e0f00+14*k:][:14]
    # skill_player starts with a category. Later fields are one place
    # further along than in skill_enemy. Compare the overloaded bytes too.
    m = skill[1:]
    flags = sum(v<<(7-j) for j,v in enumerate(m[5:13]))
    require((r[4],r[5]>>3&3,r[5]>>5&1,r[5]>>6&1,r[10])==
            (flags,m[14],m[15],m[17],m[25]),f"Review skill {k} channels, targeting or routine")
    require((r[13]&31 if not r[13]&64 else 255)==max(0,m[35],m[36]),f"Review cost {k}")
    require((r[2]>>4,r[2]&15)==tuple(m[2:4]) or (0,r[2])==tuple(m[2:4]),f"Review scaling {k}")
    require(r[1]==m[1] and (r[0]==m[0] or k in (176,180,183,211)),f"Review parameters {k}")
    header = record["lines"][0]
    require(("/Long/" in header)!=bool(m[17]) if k in (57,63,135,164,193,202)
            else ("/Long/" in header)==bool(m[17]),f"Range review {k}")
    amount = "All" if r[13]&64 else str(r[13]&31)
    return dict(cost=amount+(" MP" if r[13]&32 else " WP"),routine=r[10],
                remote=bool(m[17]),all_flag=bool(m[15]),side=m[13],channels=r[4],
                raw=r.hex(" "),first_byte=[r[0],m[0]],split=((r[2]>>4,r[2]&15)==tuple(m[2:4])))


def build(raw,stock,t,labels):
    f = font()
    records = labels["help"]
    evidence(raw)
    for name,offset,data in interface.help_pages(f,stock,records):
        require(raw[offset:offset+len(data)]==data,"Recheck installed "+name)
    require(len(t["skill_player"])==256 and
            Counter(r["group"] for r in records)=={"Skill help":103,"Spell help":42},
            "Skill roster changed")
    rows,edits,used = [],{},set()
    for r in records:
        k,current = r["k"],r["lines"]
        require(" ".join(" ".join(current).split())==" ".join(r["steam"].split()),f"English source {k}")
        require(readback(raw,k)==pack(f,current),f"Read back original {k}")
        for p in pages(raw,k):
            require(p not in used,"Aliased help page")
            used.add(p)
        group,lines,note = SUGGEST.get(k,("Keep",current,NOTES.get(k,"")))
        if k in SUGGEST:
            edits.update(fit(raw,f,k,lines))
        rows.append(dict(id=k,name=r["field"].split(" · ",1)[1],kind=r["group"].split()[0],
                         group=group,before=current,after=lines,note=note,source=r["steam"],
                         widths=[[line_width(f,l) for l in ls] for ls in (current,lines)],
                         **describe(raw,r,t["skill_player"][k])))
    # The dry fit leaves retired second pages untouched. No help bank moves.
    fitted = prototype.apply(raw,edits)
    for r in rows:
        require(readback(fitted,r["id"])==pack(f,r["after"]),f"Read back proposal {r['id']}")
    require(len(SUGGEST)==sum(r["group"]!="Keep" for r in rows),"Missing proposal")
    rows.sort(key=lambda r:list(SUGGEST).index(r["id"]) if r["id"] in SUGGEST else 256+r["id"])
    return dict(rows=rows,fitted=sha(fitted),changes=len(SUGGEST),
                pages=[sum((len(r[key])+1)//2 for r in rows) for key in ("before","after")],
                widths=[max(max(r["widths"][i]) for r in rows if r["id"] in SUGGEST) for i in (0,1)])


def preview(report):
    """Native 13-cell help rows and measured menu labels. No screenshots needed."""
    f = font()
    text = {l for row in report["help"]["rows"] for key in ("before","after") for l in row[key]}
    text.update(["Wt","Phys DEF","Mag DEF","Slot","Speed",*map(str,range(100)),"-1","-2","-3"])
    # The font has a plus/minus glyph. Use only the upper cross in this
    # optional layout to avoid adding a new sign to the English alphabet.
    plus = {(x,y) for x,y in f.ink["±"] if y<10}
    require(plus and line_width(f,"Wt")<=24 and
            max(line_width(f,str(n)) for n in range(100))<=24,"Equipment column")
    data = {}
    for line in sorted(text):
        data[line] = [line_width(f,line),b64encode(interface.help_line(f,line)).decode("ascii")]
    return dict(lines=data,plus=sorted(plus))
