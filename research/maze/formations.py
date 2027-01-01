"""Private rendering audit of a private chapter. No installed session needed."""
from concurrent.futures import ThreadPoolExecutor
import json
import os
from unittest.mock import patch

from research import OUT,managed,require
from . import allrooms,episode,field,overnight,starts,trials,visits
from .field import probe

HOME = (OUT/"maze-formations").resolve()

# Capture the command screen and the first stable enemy map during a turn.
# The latter is a single 16-pixel tilemap. Sprite overlaps that looked fine
# in OAM can erase pieces of earlier enemies here, even with no OBJ overflow.
OBSERVER = """
local stable,done=0,false
local function observe(n,menu)
    if n==menu then
        record("command",b(0x1306),hex(0x1681,45),hex(0x106f,180))
    end
    if n<=menu or done then return end
    if b(0x106f)&0xb0==0xa0 then stable=stable+1 else stable=0 end
    if stable<10 then return end
    local pixels=emu.getScreenBuffer()
    assert(#pixels==256*239)
    local colors={}
    for i=1,#pixels do colors[i]=string.format("%06X",pixels[i]&0xffffff) end
    local state=emu.getState()
    record("mapped",hex(0x3a00,1024),hex(0x106f,180),
           tostring(state["ppu.rangeOver"]),tostring(state["ppu.timeOver"]),table.concat(colors))
    done=true
end
"""


def capture(raw,n,data):
    key = "group-"+str(n)
    menu,initial = {176:(1800,"920a 1060:1500:55a"),
                    177:(3120,"920a 1060:2800:60a"),
                    178:(3890,"920a 1050:3320:7a"),
                    179:(4870,"920a 1050:4350:7a"),
                    180:(4520,"920a 1050:3820:7a"),
                    181:(1800,"920a 1050:1300:7a")}.get(n,(1360,"910up"))
    end = menu+1050
    keys = trials.buttons(initial+f" {menu+60}:{end}:7a")
    observer = OBSERVER
    if n in (180,181):
        # Zahhak and Yama use a separate per-cell palette map.
        size = 8*(20 if n==180 else 15)
        observer = observer.replace("table.concat(colors)",f"hex(0x7600,{size}),table.concat(colors)")
    rows,after = probe.run(key,end,keys,frames=[menu],seed=data,raw=raw,body=observer,
                           observe=f"observe(n,{menu})",refresh=field.COLD)
    require(after==data and [r[0] for r in rows]==["command","mapped"] and
            int(rows[0][2],16)==n,f"Missing rendering phase for {n}")
    command,mapped = rows
    (probe.TEST/key/"mapped.png").write_bytes(probe.png(bytes.fromhex(mapped[-1])))
    return command,mapped[:-1]


def cases(grounds,vm,julian):
    sources = {}
    second = getattr(vm,"second",False)
    third = getattr(vm,"third",False)
    fourth = getattr(vm,"fourth",False)
    for floor,key in enumerate(allrooms.ROOMS[1:21 if fourth else 16 if third else 11 if second else 6],1):
        for a in grounds[key].nav["actors"]:
            if a["event"]<6400:
                continue
            n = a["event"]-6400
            if n not in sources:
                sources[n] = (floor,trials.symbol(julian,grounds[key],a))
    for n,floor,key in ((176,0,"sphinx"),(177,5,"khalid-member")):
        sources[n] = (floor,starts.seed(julian,starts.cases(vm)[key]))
    expected = set(range(145,163))|{176,177}
    if second:
        sources[178] = (10,starts.seed(julian,starts.cases(vm)["tatyana-away"]))
        expected.update(range(163,176),range(183,188),[178])
    if third:
        from .encounters import THIRD
        sources[179] = (15,starts.seed(julian,starts.cases(vm)["boy-away"]))
        expected.update(k-6400 for k in THIRD)
    if fourth:
        from .encounters import FOURTH
        sources[180] = (20,starts.seed(julian,starts.cases(vm)["woods-away"]))
        expected.update(k-6400 for k in FOURTH)
    if getattr(vm,"summit",False):
        sources[181] = (21,starts.seed(julian,starts.cases(vm)["yama"]))
        expected.add(181)
    require(set(sources)==expected,"Incomplete formation coverage")
    return sources


def cells(record,overlay=None):
    """MapEnemyBlocks, C1:17D9. Each 32px block owns four 16px map cells."""
    width,height,left,top = record[3:7]
    alternate = record[35]&0xf0==0x40
    require(0<width*height<=20 and (not record[35]&0xf0 or
            alternate and overlay is not None and len(overlay)==width*height*8),"Unsupported enemy layout")
    for j,block in enumerate(record[15:15+width*height]):
        tile = 0x40+((block<<4)&0x1c0)+4*(block&3)
        attrs = 0x2000|(record[13]<<10)
        for dy,dx in ((0,0),(0,1),(1,0),(1,1)):
            x,y = left+2*(j%width)+dx,top+2*(j//width)+dy
            value = attrs|(tile+32*dy+2*dx)
            if alternate:
                # C1:186A uses a separate packed palette index for each 16px cell.
                src = trials.word(overlay,8*j+4*dy+2*dx)
                require(src&511==value&511,"Wrong overlay tile owner")
                value = 0x2000|((src<<1)&0x1c00)|(src&511)
            yield x,y,value


def inspect(ids,bounds,sprites,mapped,tilemap,overlay=None):
    require(len(bounds)==45 and len(sprites)==len(mapped)==180 and len(tilemap)==1024,
            "Truncated rendering snapshot")
    images,claims,invalid,conflicts = [],{},[],[]
    for i,enemy in enumerate(ids):
        roi = bounds[i*9:i*9+9]
        obj = sprites[i*36:i*36+36]
        bg = mapped[i*36:i*36+36]
        require(int.from_bytes(roi[1:3],"little")==enemy and roi[0]&1 and
                obj[0]&0xb0==0x90 and bg[0]&0xb0==0xa0 and
                obj[3:7]==bg[3:7] and obj[15:]==bg[15:],"Sprite or map changed during sample")
        w,h,x,y = obj[3:7]
        require((w*4,h*4,x,y)==(roi[7],roi[8],roi[4]//2,roi[3]//2),"Bounds mismatch")
        blocks = list(obj[15:15+w*h])
        invalid.extend(b for b in blocks if b>=20)
        images.append(dict(enemy=enemy,x=16*x,y=16*y,width=w*32,height=h*32,blocks=blocks))
        for col,row,value in cells(bg,overlay):
            offset = 32*row+col
            require(offset<512,"Write outside enemy map")
            if offset in claims:
                previous,old = claims[offset]
                require(value!=old,"Indistinguishable map owners")
                conflicts.append([previous,i,col,row])
            claims[offset] = (i,value)
    for offset,(_,word) in claims.items():
        require(trials.word(tilemap,2*offset)==word,"Map write order or tile changed")
    issues = []
    if any(a['x']+a['width']>160 or a['y']+a['height']>224 for a in images):
        issues.append("outside")
    if invalid:
        issues.append("pool")
    if conflicts:
        issues.append("overlap")
    return dict(issues=issues,images=images,allocated=len({b for a in images for b in a["blocks"]}),
                blocks=sum(len(a["blocks"]) for a in images),
                invalid=invalid,conflicts=conflicts,verified_cells=len(claims))


def check(raw,n,ids,floor,data):
    command,mapped = capture(raw,n,data)
    stats = inspect(ids,*(bytes.fromhex(s) for s in (command[3],command[4],mapped[3],mapped[2],*mapped[6:])))
    return dict(group=n,floor=floor,command=int(command[1]),mapped=int(mapped[1]),
                range_over=mapped[4],time_over=mapped[5],**stats)


def collect(grounds,vm,raw,encounters,julian):
    sources = cases(grounds,vm,julian)
    jobs = int(os.environ.get("MAZE_JOBS","3"))
    require(1<=jobs<=8 and set(sources)==set(encounters),"Check job count or group list")
    def review(n):
        return check(raw,n,encounters[n]["ids"],*sources[n])
    with ThreadPoolExecutor(jobs) as pool:
        return list(pool.map(review,sorted(sources)))


def footprint(rom,ids):
    """Conservative screen for later floors. One allocation per ordinary image."""
    sizes = {}
    for enemy in ids:
        dim = rom[0x26e400+enemy]
        sizes[enemy] = (dim&15)*(dim>>4)
    require(ids and all(sizes.values()),"Missing enemy dimensions")
    return dict(blocks=sum(sizes[i] for i in ids),distinct_blocks=sum(sizes.values()))


def survey(rom,grounds,tables,checks):
    result = {}
    for floor,key in enumerate(allrooms.ROOMS[1:21],1):
        for actor in grounds[key].nav["actors"]:
            script = actor["event"]
            if script<6400:
                continue
            if script not in result:
                enemies = tables["orders"][script]["enemies"]
                ids = [enemies[k] for k in sorted(enemies,key=int)]
                result[script] = dict(floors=[],ids=ids,**footprint(rom,ids))
            if floor not in result[script]["floors"]:
                result[script]["floors"].append(floor)
    require(len(result)==74,"Changed roaming group count")
    for row in checks:
        if not 176<=row["group"]<=178:
            expected = result[6400+row["group"]]
            require(expected["blocks"]==row["blocks"] and
                    expected["ids"]==[a["enemy"] for a in row["images"]],"Footprint mismatch")
    return result


def main():
    os.umask(0o077)
    HOME.mkdir(parents=True,exist_ok=True)
    with patch.object(probe,"TEST",HOME/"tests"):
        tables = managed.extract()[0]
        story = episode.Episode(tables)
        grounds,_,_,ext = allrooms.build(compact=True,story=story)
        digest = probe.sha(ext.raw)
        require(digest==overnight.CONTROL,"Expected the first chapter playtest")
        # Wandering NPC coordinates vary between cold openings. Check the
        # exact 01 starter after staging removes them, with Julian standing.
        def standing(body):
            body[starts.ACTORS+16] &= 127
        julian = visits.revise(field.julian(),standing)
        require(probe.sha(starts.seed(julian,starts.cases(story.vm)["map"]))==overnight.START,
                "Changed playtest starter")
        groups = collect(grounds,story.vm,ext.raw,ext.encounters,julian)
    estimates = survey(ext.raw,grounds,tables,groups)
    report = dict(rom=digest,groups=groups,roaming_estimates=estimates)
    (HOME/"report.json").write_text(json.dumps(report,indent=2)+"\n")
    write(groups,estimates)
    print("Flagged groups",[g["group"] for g in groups if g["issues"]])
    print(HOME/"index.html")


def write(groups,estimates,filename="index.html"):
    last = max(g["floor"] for g in groups)
    flagged = sum(bool(g["issues"]) for g in groups)
    parts = [f"""<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Phantom Maze · Battle layout review</title>
<style>
*{{box-sizing:border-box}}body{{margin:0 auto;padding:4vh 4vw 8vh;max-width:1160px;
font:16px/1.5 system-ui;background:#191726;color:#e9e6ef}}
h1,h2{{font:normal 2.7rem/1.1 Georgia,serif;color:#ffda96;margin:.45em 0}}h2{{font-size:1.5rem}}
p{{max-width:53em;margin:.6em 0}}a,strong{{color:#a0e6df}}small,figcaption{{color:#c4bdd7}}
nav{{display:flex;gap:.6em 1em;flex-wrap:wrap;margin:1em 0}}
section{{margin:1.5rem 0;padding:1rem;border:1px solid #504961;border-radius:12px;background:#232132}}
.issue strong{{color:#ffbb98}}.pair{{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,290px),1fr));gap:1em;margin-top:1em}}
figure{{margin:0}}img{{width:100%;image-rendering:pixelated}}label{{color:#ffda96;cursor:pointer}}
#only:checked~section:not(.issue){{display:none}}input{{accent-color:#a0e6df}}
</style>
<small>{"8H1b" if last==10 else "8G2"}　 /　 MESEN　 /　 PRIVATE PLAYTEST</small>
<h1>Phantom Maze · Battle layouts</h1>
<p><strong>{flagged} of {len(groups)} groups flagged</strong> across the entrance and Floors 1–{last}.
Each pair shows the same battle before and during the first turn. The game switches
from separate sprites to a shared background. Compare the edges of enemies where they meet.</p>
<p>A flagged group can have several issues. A clear sample covers the measured positions,
allocated graphics blocks and map writes. Other animations and party formations can still vary.</p>
<nav><a href="#g149">Floor 3 flower</a><a href="#g155">Floor 4 blob</a>
<a href="#g157">Floor 5 Pyroclast</a><a href="#g162">Floor 5 hair</a><a href="report.json">Measurements</a></nav>
<input type="checkbox" id="only"><label for="only"> Show flagged groups only</label>"""]
    for g in sorted(groups,key=lambda g:(g["floor"],g["group"])):
        n = g["group"]
        location = {176:"Hub · Sphinx",177:"Floor 5 · Pale Nymph",178:"Floor 10 · Taotie"}.get(n,f'Floor {g["floor"]}')
        labels = {"pool":"Outside graphics pool","outside":"Outside enemy area",
                  "overlap":f'{len(g["conflicts"])} map cells overwritten'}
        title = " · ".join(labels[k] for k in g["issues"]) or "Clear in both samples"
        kind = "issue" if g["issues"] else "clear"
        parts.append(f"""<section class="{kind}" id="g{n}"><h2>{location} · Group {n}</h2>
<strong>{title}</strong> · {g["allocated"]} / 20 distinct blocks · {len(g["images"])} enemies<div class="pair">""")
        for step,label,file in [("command","Command menu",g["command"]),("mapped","During action","mapped")]:
            src = f'tests/group-{n}/{file}.png'
            require((HOME/src).is_file(),"Missing capture")
            parts.append(f'<figure><a href="{src}"><img loading="lazy" src="{src}" alt="Group {n} {label}"></a>'
                         f'<figcaption>{label} · Frame {g[step]}</figcaption></figure>')
        parts.append('</div></section>')
    parts.append(f"""<h2>Later floors · Estimates only</h2>
<p>Of the other {sum(min(row["floors"])>last for row in estimates.values())} roaming groups, these exceed the 20-block pool if each enemy gets its
own graphics. The last column estimates sharing identical graphics. These groups are
outside the playable chapter. No placement or in-game result is implied.</p>
<table style="text-align:left;border-spacing:1em .3em">
<tr><th>Floor</th><th>Script</th><th>Blocks</th><th>Shared</th></tr>""")
    for script,row in estimates.items():
        if min(row["floors"])>last and row["blocks"]>20:
            parts.append(f'<tr><td>{min(row["floors"])}</td><td>{script}</td>'
                         f'<td>{row["blocks"]}</td><td>{row["distinct_blocks"]}</td></tr>')
    parts.append("</table>")
    (HOME/filename).write_text("\n".join(parts)+"\n</html>\n")


if __name__=="__main__":
    main()
