"""Prove the production resource path with in-memory editorial and art changes."""
from collections import Counter
from tools.build import toolchain
from tools.cartridge import require,sha
from ..build import ROOT,OUT,Layout,audit,protected,shared,read,encoded
from ..resources import changes,fields,link,overrides,sources


def probe():
    stock=shared()
    require(not changes()and not overrides(),"Use an unedited baseline for the negative controls")
    original=(OUT/"english/rs3.sfc").read_bytes()
    before=read(OUT/"english/manifest.json")["ledger"]
    examples=[
        (["art",0,4,0],None),
        (["labels","help",0,"lines",1],"Defend with the sword."),
        (["windows","labels",0,3,0,1],"Sell"),
        (["labels","menu","items",0,1],"Salve"),
        (["lettering_art",0,2,0,3],"Julio"),
    ]
    source=sources([])
    lookup=dict(fields(source))
    edits=[]
    for path,value in examples:
        old=lookup[tuple(path)]
        edits.append(dict(path=path,before=old,after=value or "+"+old[1:],
                          reason="Disposable edit",evidence="english.audit.edits"))
    image,ledger=link(Layout(stock,protected()),[],edits,toolchain())
    audit(stock,image,ledger)
    require(original[0x5ff70:0x60000]==image[0x5ff70:0x60000] and
            image[0x4cf60:0x50000]==stock[0x4cf60:0x50000] and
            image[0x5fc00:0x5ff70]==stock[0x5fc00:0x5ff70],"Save code or stock data changed")
    affected=Counter()
    for a,b,name,kind,*_ in ledger:
        if original[a:b]!=image[a:b]:
            affected[kind]+=sum(x!=y for x,y in zip(original[a:b],image[a:b]))
    require(set(affected)==set("replica menus shared help windows lettering cartridge battle-strip assembly".split())
            and affected["assembly"]==affected["battle-strip"]==1,"Unexpected edit scope")
    from ..catalog import Catalog
    from ..interface import compose
    font=Catalog(stock).font
    for i,label in sources(edits)["labels"]["menu"]["items"]:
        row=image[0x5fb00+i]-1
        dots=set()
        for j in range(16):
            p=0x2ee000+32*row+2*j
            addr=0x430000+2*int.from_bytes(image[p:p+2],"little")
            require(row>=0 and 0x430000<=addr<=0x435ff0,"Unexpected edited item pointer")
            for y,v in enumerate(image[addr:addr+16]):
                dots.update((j*8+x+1,y)for x in range(8)if v&(128>>x))
        require(dots==compose(font,label)[0],"Item ink "+str(i))
    report={}
    for item in (224,0):
        readings=[menu(cart,item)for cart in (original,image)]
        require(readings[0][0]==readings[1][0],"Item service changed")
        a,b=[v[1]for v in readings]
        require(a.keys()==b.keys()and a,"Missing item picture")
        report[item]={k:sum(v!=w for v,w in zip(a[k],b[k]))for k in a}
        print(item,report[item],flush=True)
    require(not any(report[224].values()) and any(report[0].values()),"Edited item visibility")
    restored,_=link(Layout(stock,protected()),[],[],toolchain())
    require(restored==original,"Edit reversal")
    (OUT/"edits.json").write_bytes(encoded(dict(edits=edits,changes=affected,menu=report,trial=sha(image))))
    print("PASS reversible edits and expanded item pool")


def menu(image,item):
    from tools import routes,survey
    from ..media import BASE
    from PIL import Image
    src=ROOT/"tests/mesen"
    path=OUT/"edit-menu"/sha(image)/str(item)
    path.mkdir(parents=True,exist_ok=True)
    script=path/"probe.lua"
    body=(src/"items.lua").read_text().replace("single=224","single="+str(item))
    body=body.replace('if keys[f] then snap', 'if f==8260 or f==8320 then screen("list"..f) end\n    if keys[f] then snap')
    helpers=(src/"routes.lua").read_text()
    helpers=helpers.replace("assert(#raw==256*239)","local w=(#raw==512*478) and 512 or 256")
    helpers=helpers.replace("y=0,238","y=0,#raw//w-1").replace("x=1,256","x=1,w").replace("raw[y*256","raw[y*w")
    script.write_text(helpers+"\n"+body)
    seed=(BASE/"english/room/katarina/8100/state.mss").read_bytes()
    trace=survey._capture(image,script,path,scenario="single",fixture=True,seed=seed,timeout=180)
    rows,pics=routes.read(trace,"single",9240,hires=True)
    for key,rgb in pics.items():
        Image.frombytes("RGB",(256,239)if len(rgb)==256*239*3 else (512,478),rgb).save(path/(key+".png"))
    return rows,pics


if __name__=="__main__":
    probe()
