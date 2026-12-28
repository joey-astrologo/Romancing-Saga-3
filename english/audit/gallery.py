"""Build a local contact sheet from verified controller, scenario and ending checks."""
from collections import Counter,defaultdict
from html import escape
from pathlib import Path
import re
import zlib
from PIL import Image

from tools.review.cores import pixels
from ..build import OUT,read,encoded,require,sha
from .history import OUT as ARCHIVE,REFERENCE,BB


def pictures(key,digest):
    folder=OUT/"replays"/key
    meta=read(folder/"meta.json")
    require(meta["rom"]==digest and meta["cache"]==key,"Stale gallery replay")
    for frame in sorted(map(int,meta["frames"])):
        name=f"video{frame}"
        raw=zlib.decompress((folder/name).read_bytes())
        require(sha(raw)==meta["blobs"][name],"Changed video sample")
        w,h=meta["frames"][str(frame)][:2]
        rgb=pixels(dict(meta,video={frame:raw}),frame)
        yield frame,Image.frombytes("RGB",(w,h),rgb).point([i*255//31 if i<32 else 255 for i in range(256)]*3)


def play(digest):
    for slot in range(8):
        meta=read(OUT/f"openings/{slot}-english.json")
        for frame,img in pictures(meta["cache"],digest):
            yield "Cold openings",f"Slot {slot} · {frame}",img
    for group,items in [("Controller routes",[(v["slot"],v)for v in read(OUT/"journeys.json")]),
                        ("Loanne",read(OUT/"loanne.json").items())]:
        for key,row in items:
            for frame,img in pictures(row["english"],digest):
                yield f"{group} · {key}",str(frame),img


def sorted_files(root):
    def order(p):
        return re.sub(r"\d+",lambda m:m[0].zfill(8),str(p))
    files=sorted(root.rglob("*.png"),key=order)
    require(files,"Missing pictures "+str(root))
    return files


def assisted(digest):
    report=read(OUT/"illustrations.json")
    require(report["rom"]==digest,"Stale menu checks")
    base=OUT/"illustrations"/digest
    for name,frames in report["screens"]["english"].items():
        for frame,expected in frames.items():
            img=Image.open(base/name/(frame+".png")).convert("RGB")
            require(sha(img.tobytes())==expected,"Stale menu picture")
            yield "Scenario · "+name,frame,img
    menu=read(OUT/"soldier.json")
    require(menu["rom"]==digest,"Stale soldier test")
    for row,(t,expected)in menu["routes"]["english/standby"]["highlights"].items():
        img=Image.open(OUT/"soldier"/digest/"standby"/f"frame{t}.png").convert("RGB")
        require(sha(img.tobytes())==expected,"Stale training image")
        yield "Assisted · soldier interaction",f"Row {int(row)+1} · {t}",img
    root=OUT/"scenarios/watch"
    require(read(root/"positions.json")["rom"]==digest,"Stale positions")
    for case in ("english","first-cell"):
        for path in sorted_files(root/"positions-verified"/case):
            yield "Zweig · "+case,path.stem,Image.open(path).convert("RGB")
    for key in ("business","ship","roll","epilogues"):
        require(read(ARCHIVE/(key+".json"))["rom"]==digest,"Stale "+key)
    work=REFERENCE/"work"
    for group in ["trade-setup","trade-actions","trade-firms","trade-panels","trade-results",
                  "epilogue","sloe/first","staffroll"]:
        folder=work/group/digest[:8]
        for path in sorted_files(folder):
            yield "Assisted · "+group,str(path.relative_to(folder)),Image.open(path).convert("RGB")


STYLE="""body{background:#171a20;color:#f7f2df;font:16px system-ui;margin:2rem}
summary{cursor:pointer;padding:.7em 0;border-top:1px solid #414650}
section{display:flex;flex-wrap:wrap;gap:12px}figure{margin:0}figcaption{padding:.5em 0;color:#dfc999}
img{image-rendering:pixelated;width:256px}a:focus img,img:hover{outline:3px solid #fec163}
p{max-width:72ch;line-height:1.5}"""


def generate():
    digest=sha((OUT/"english/rs3.sfc").read_bytes())
    target=OUT/"gallery"/digest
    target.mkdir(exist_ok=True,parents=True)
    groups=defaultdict(list)
    unique=set()
    for source in (play,assisted):
        for group,label,img in source(digest):
            h=sha(img.tobytes())
            name=h+".png"
            if h not in unique:
                img.save(target/name)
                unique.add(h)
            groups[group].append([label,name])
    total=sum(map(len,groups.values()))
    page=['<!doctype html><meta charset="utf-8"><title>RS3 private screen review</title>',
          '<style>'+STYLE+'</style><h1>English screen review</h1>',
          f'<p>{escape(digest)}<br>{total} samples · {len(unique)} distinct pictures</p>',
          '<p>Open a section, then select a frame for its original size. Openings, routes and Loanne start at power-on. Scenario and ending sections include assisted play. Zweig first-cell forces a label. The forced orders/start probe skips choice setup at AAC. Frame 7970 wraps its highlight. See the four soldier interaction pictures for the inherited menu. The forced army_win entry nests a top-level event, exposing Japanese at frame 3200. Compare the normal English speech on routes 2 and 3. Some captures repeat or contain animation and transitions.</p>']
    for group,entries in groups.items():
        page.append(f'<details><summary>{escape(group)} ({len(entries)})</summary><section>')
        for label,name in entries:
            t=escape(label)
            page.append(f'<figure><a href="{name}"><img loading="lazy" alt="{t}" src="{name}"></a>'
                        f'<figcaption>{t}</figcaption></figure>')
        page.append('</section></details>')
    (target/"index.html").write_text("\n".join(page)+"\n",encoding="utf8")
    (target/"index.json").write_bytes(encoded(dict(rom=digest,groups=groups,total=total,unique=len(unique))))
    print("Gallery",total,len(unique),target/"index.html")


if __name__=="__main__":
    generate()
