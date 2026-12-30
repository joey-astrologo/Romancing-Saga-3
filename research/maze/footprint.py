"""Physical accounting for the opt-in map pack and guarded future capacity."""
from collections import Counter
from contextlib import closing
import json
from pathlib import Path
import sqlite3

import numpy as np

from research import checked,require,space,PRIVATE
from tools import cartridge
from . import field
from .field import probe,media
from .scatter import GUARD


def controls(stock,seed):
    """Check ordinary reads on the released Enhanced image before reuse."""
    bus = """
local seen={}
local function visit(a)
    if (a&0xffff)<0x8000 and not seen[a] then
        record('bus',a)
        seen[a]=true
    end
end
hook(0x400000,visit,0x6fffff,emu.callbackType.read)
hook(0x400000,visit,0x6fffff)
"""
    t,keys = media.route(0,0,1)
    for label,end,buttons in (("continue",930,media.load_keys(0)),("ngplus",t+600,keys)):
        rows,save = probe.run("atlas-alias-"+label,end,buttons,raw=stock,seed=seed,
            body=bus,refresh=field.COLD,observe=f"""
if n=={end-10} then record('endroom',w(0xd0a7)) end""")
        require(["endroom",str(end-10),"250"] in rows,"Incomplete alias control")
        if label=="continue":
            require(save==seed,"Continue wrote SRAM")
        else:
            media.inspect(media.only(seed,save,1),1,0,True)
        yield label,{int(a,16) for tag,_,a in rows if tag=="bus"}


def references(ext,seed):
    spans = cartridge.ledger(Path("analysis/ownership.json"))
    japanese = checked("build/rs3.sfc").read_bytes()
    static,_,_ = space.static(japanese,ext.stock,spans)
    visits,stats = space.observations(checked("build/english/english/rs3.sfc").read_bytes())
    protected = np.zeros(len(ext.raw),bool)
    ledger = json.loads((probe.OUT/"manifest.json").read_text())["ledger"]
    for a,b,label in ext.writes:
        if a<0x400000:
            continue
        protected[a-GUARD:b+GUARD] = True
        if label=="choice marks":
            require(any(start<=a<b<=end and name=="Marks_420000_0" and kind=="field"
                        for start,end,name,kind,*_ in ledger),"Text marker owner changed")
        else:
            require(any(start<=a-GUARD<b+GUARD<=end for start,end in ext.valid),"Outside audited mirror")
    result = {}
    sets = {"static":static, **visits, **dict(controls(ext.stock,seed))}
    for key,addresses in sets.items():
        relevant = [p for p in addresses if 0x400000<=p<0x700000]
        conflict = [hex(a) for a in relevant if protected[a]]
        require(not conflict,f"Reused live addresses on {key} {conflict[:4]}")
        result[key] = len(relevant)
    return dict(addresses=result,english=stats)


def describe(ext):
    usage = Counter()
    raw = 0
    for a,b,label in ext.writes:
        if a<0x400000:
            usage["ordinary_hooks"] += b-a
        elif label=="choice marks":
            usage[label] += b-a
        else:
            family = label.split()[1] if label[0].isdigit() or label.startswith("d40") else label
            usage[family] += b-a
            raw += b-a
    candidate = sum(b-a for a,b in ext.valid)
    free = sum(b-a for a,b in ext.free)
    usable = sorted((b-a-2*GUARD for a,b in ext.free if b-a>2*GUARD),reverse=True)
    ranges = sorted([(a-GUARD,b+GUARD) for a,b,label in ext.writes if a>=0x400000 and
                     label!="choice marks"]+[(a,b) for a,b in ext.free if a<b])
    require(sum(b-a for a,b in ranges)==candidate and
            all(b<=c for (_,b),(c,_) in zip(ranges,ranges[1:])),"Inconsistent ledger")
    alias = [sum(x!=y for x,y in zip(ext.stock[a:b],ext.stock[a-0x400000:b-0x400000]))
             for a,b in ext.valid]
    # Use the same pinned inputs as the map reader, even in a fresh workspace
    # with no prior Phase 8 comparison reports. Count characters including markup.
    db = checked(PRIVATE / "reference/work/rs3.sqlite")
    with closing(sqlite3.connect(db.resolve().as_uri()+"?mode=ro&immutable=1",uri=True)) as conn:
        messages = {n:len(en or "") for n,en in conn.execute(
            "SELECT line,en FROM messages WHERE line BETWEEN 19469 AND 27374")}
    costs = {}
    for label,end in (("first",20905),("full",27374)):
        entries = [v for k,v in messages.items() if k<=end]
        units,chars = len(entries),sum(entries)
        # Stress cases only. Markup, glyph encoding, reuse and event logic
        # can all change this number. No story data is emitted.
        costs[label] = dict(messages=units,characters=chars,
            after_one_byte_plus_pointer=sum(usable)-chars-3*units,
            after_two_bytes_plus_pointer=sum(usable)-2*chars-3*units)
    counts = Counter(len(v) for v in ext.parts.values())
    return dict(candidate=candidate,spans=len(ext.valid),charged=raw,items=usage,
                different_mirrors=sum(bool(n) for n in alias),different_bytes=sum(alias),
                free=free,guards=candidate-free-raw,available=sum(usable),largest=usable[0],
                usable_ranges=len(usable),nontrivial=sum(n for n in usable if n>=256),
                distribution=counts,streams=sum(counts.values()),pieces=sum(k*v for k,v in counts.items()),
                story=costs,owners=ext.writes)
