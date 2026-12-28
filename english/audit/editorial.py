"""Private concordance and decision register. Preserve weak matches as weak matches."""
import re
from collections import Counter
from tools.cartridge import sha,require
from ..build import ROOT,OUT,read,encoded
from .history import REFERENCE

# Supporting route notes for partial and control-only matches. A route note
# can document an earlier iteration. Installed text comes from the new read.
NOTES="""
767 feverfew
8DC 8DD 8DE 8E0 myules-third
B1F B21 B23 editorial
472 467 sumac
BC8 freesia
4D9 snow-leonid
4DD 84B thyme
4E0 basil
4E2 saffron-castle
4AB larkspur-rescue
4AD larkspur-return
478 pepper
47B crocus-sisters
481 peony
483 poppy
484 carnation
489 cumin-thomas
48A cumin-sisters
491 chervil-julian
492 cumin-travel
7A0 mullein
4C2 4C6 4D2 myules-ferry
4C9 saffron-pidona
840 hibiscus
842 fennel-route
844 845 dill-mikhail
84C 84D tavern-84c
84F yew-rumors
852 camp-brook
853 camp-guard
857 camp-branches
858 859 85A camp-juniper
85B army-radom
85C ash
860 yew-loanne
861 laurel-palace
400 marjoram
40D marjoram-intrusion
412 oregano-escape
414 lotus
4F6 pidona-port
505 506 pidona-workshop
526 572 foxglove
532 533 pidona-home
B59 throne-follow
B5E basil-sinon
B63 throne-confession
B64 B66 B67 throne-farewell
B69 throne-katarina
B6B throne-exile
B6C throne-resolve
6C9 marula
060 papaya
"""
ROUTES={event:line.split()[-1] for line in NOTES.splitlines()if line for event in line.split()[:-1]}
CASES={
    14833:"Gender alternatives share the question ending",
    18072:"NPC substitution and conditional plural",
    18086:"NPC substitution across the shared phrase",
    18093:"NPC substitution across the shared phrase",
    18120:"NPC substitution and conditional plural",
    34267:"SFC resource abbreviations SP and WP",
    34283:"Short level label for the SFC tutorial",
    34299:"Short level label for the SFC tutorial",
    36679:"Khalid table, Julian, Sarah or Ellen by speaker",
    36706:"Khalid table, Julian, Sarah or Ellen by speaker",
    37349:"Common Robin prefix and continuation in BC8 and BC9",
    47719:"Player call, stock or custom name",
    48984:"Grouped comparison points at 467. Farewell is in 469, Julian or Sarah",
    49597:"NPC call via 493",
    49986:"Julian name only",
    50077:"Place name only, Pidona",
    50658:"Reunion selects the lover and the player by role",
    60795:"Shared rumor opening continues in 850",
    61940:"Source conflict over who betrayed Mikhail. Retain approved Steam reading for review",
    65259:"Common phrase with role-specific player reference",
    68014:"Loot name, Dream Gem",
    68023:"Loot name, Tapir's Teardrop",
    68032:"Loot name, Silver Glove",
    74407:"Inherited correction to Khalid's camping line",
    75645:"Member 01 via 969 and related calls, default Lady Monika",
}
for group,reason in [
    ([56440,56522,57014,57103,57848],"Shared Vanguard branches, two groups of four speakers"),
    ([60552,60568,60591],"Live given name plus fixed surname"),
    ([63609,63615,63619,63624,63629,63634],"Fare includes a live number"),
]:
    CASES.update(dict.fromkeys(group,reason))


def assess(rows,links):
    partial=[]
    changes=[]
    for r in rows:
        i=r['line']
        a=links[str(i)]
        require(r==a['comparison'],"New source comparison "+str(i))
        if r['status']=="Logged correction" or i==74407:
            old,new,note=r['steam'],r['context'],r['note']
            if i==74407:
                old,new="A good a spot as any.","As good a spot as any."
                require(old in r['steam']and new in r['context'],"Camping correction")
                note=CASES[i]
            changes.append(dict(source=i,event=r['event'],previous=old,revised=new,reason=note,
                                evidence="editorial" if i!=74407 else "marula",inherited=True))
        if r['unmatched'] or not r['fragments']:
            key=r['event']
            require(r['status']=="Substitution" and r['fragments'] or i in CASES,"New branch or call")
            reason=CASES.get(i,"Compare live and default forms across lettering boundaries")
            note=ROUTES[key]
            require((REFERENCE/"docs"/(note+".md")).is_file(),"Missing supporting record "+note)
            partial.append(dict(line=i,event=key,ja=a["ja"],source=r["steam"],bindings=a["bindings"],
                                excerpt=r["context"],review=reason,evidence=note))
    require(len(partial)==134 and set(ROUTES)=={r["event"]for r in partial} and
            set(CASES)<={r["line"]for r in partial},"Revisit partial readings")
    require({r['source']for r in changes}=={53373,53392,64869,74407},"Review changed wording")
    for i in range(5):
        changes.append(dict(source=905+i,event="Zweig FE:FA00",previous=f"Japanese position {i+1}",
                            revised=f"{i+1}P",reason="Visible Japanese survived in the bracket",
                            evidence="english.positions",inherited=False))
    return partial,changes


RULES={
    "name":r"\b(?:Vangaurd|Micheal|Michael|Catalina|Harid|Monica|Piddona|Jullian|Sarahh|Khaled|Loane|Loanna|Mikail|Sharle)\b",
    "case":r"\b(?:julian|ellen|sarah|khalid|monika|katarina|mikhail|thomas|loanne|pidona|zweig|vanguard)\b",
    "repeat":r"(?i)\b(\w+)\s+\1\b",
    "space":r"\w +[,.!?]",
}
APPROVED={
    "name":{64869:"Inherited spelling fix"},
    "case":{19333:"Military unit",61779:"Military unit"},
    "repeat":{42380:"Infant speech",43110:"Conjunction followed by contraction",
              **dict.fromkeys((79579,79589,79599,79614,79898,80142),"Laughter")},
    "space":{},
}


def scan(rows):
    issues=[]
    for key,pattern in RULES.items():
        found=set()
        for row in rows:
            # Internal role codes include spellings that are never displayed.
            s=re.sub(r"\[.*?\]","@",row["steam"])
            for match in re.finditer(pattern,s):
                i=row["line"]
                require(i in APPROVED[key],f"Check {key} in {i}")
                issues.append([i,key,match.group(),APPROVED[key][i]])
                found.add(i)
        require(found==set(APPROVED[key]),"Changed official readings "+key)
    return issues


def review():
    digest=sha((OUT/"english/rs3.sfc").read_bytes())
    base=OUT.parent/"phase7/systems"/digest
    data=read(base/"field.json")
    glossary=read(base/"menus.json")["labels"]
    terms={(x["group"],x["field"]):x for x in glossary}
    require(len(terms)==len(glossary)==765,"Glossary collision")
    sources=read(ROOT/"private/english/catalog/associations.json")
    rows=data["rows"]
    require(len(sources)==len(rows)==len({r["line"]for r in rows})==3022,"Source coverage")
    # Follow native substitutions and graphics when the ordinary compiler
    # index has no corresponding line. Keep the stock caller and live owner.
    compiled=read(ROOT/"private/english/catalog/field.json")
    direct={i for entry in compiled.values() for i in entry["lines"]}
    other={r["line"]:r["event"] for r in rows if r["line"] not in direct}
    require(len(direct)==3005 and other=={
        15685:"805",15707:"806",15731:"807",15756:"808",27579:"972",28176:"972",
        62067:"977",82439:"7AC",82450:"7AD",82460:"7AD",82471:"7AD",82473:"7AD",
        82475:"7AD",82537:"7AF",82545:"7B0",82555:"7B1",82563:"7B2"} and
        all(r["status"]=="Text found" for r in rows if r["line"]in other),
        "Missing art, forge, army or Zweig association")
    partial,changes=assess(rows,sources)
    live=data["lettering"]["live"]
    require(len(live)==235 and sum(v["values"]for v in live)==7381 and
            all(0<v["ink"]<=v["room"]for v in live),"Substitution layout")
    margin=sorted(live,key=lambda v:(v["room"]-v["ink"],v["pc"]))
    require([v["pc"]for v in margin if v["room"]==v["ink"]]==["53AA2E"],"Review tight fits")
    notes=(REFERENCE/"docs/editorial.md").read_text().split("\n## ")[1:]
    require(len(notes)==89,"Editorial history")
    report=dict(sha256=digest,delegated=other,history=notes,changes=changes,comparisons=Counter(r["status"]for r in rows),
                checks=scan(rows),partial=partial,glossary=glossary,fit=margin,
                fixed=Counter(r["status"]for r in glossary),manual=[61940])
    (OUT/"editorial.json").write_bytes(encoded(report))
    print("PASS",len(rows),"comparisons,",len(partial),"partial dispositions,",len(terms),"terms,",
          len(changes),"register entries,",len(report["checks"]),"source flags")


if __name__=="__main__":
    review()
