"""Six ordinary palace walks and an assisted max-name rendering test."""
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
from tools import routes,survey
from .build import ROOT,OUT,shared
from .trials import play,carts,encoded,cores,platforms,sha,require
from .catalog import Catalog
from .interface import compose
from .fixtures import DIR,stage

CASES={"throne":(0x258,0x909,0x53aacd),"table":(0x25b,0x415,0x53ac97),
       "guard_0":(0x256,0x415,0x53ac97),"stairs":(0x255,0x415,0x53ac97),
       "east_0":(0x256,0x402,0x53ac6d),"west_0":(0x256,0x402,0x53ac6d)}
FOLDER=OUT/"scenarios/palace"


def tape(key):
    return (DIR/"clover-palace/paired/trial"/(key+".keys")).read_bytes()


def walk(key):
    raw=tape(key)
    buttons={i:cores.KEYS[k] for i,k in enumerate(raw) if k!=255}
    end=len(raw)
    marks=[*range(8000,end,20),end]
    photos=list(range(end-450,end+1,50))
    games=[play(carts()[k],end,buttons,marks,photos) for k in ("english","blackberry")]
    m=games[0]["ram"][end]
    area,event,pc=CASES[key]
    require((platforms.word(m,0xd0a7),platforms.word(m,0xd51b),int.from_bytes(m[120:123],"little"))==
            (area,event,pc),"Palace route "+key)
    for field in ("video","vram","save"):
        require(games[0][field]==games[1][field],"Palace "+field+" "+key)
    for n in marks:
        a,b=(g["ram"][n]for g in games)
        for lo,hi in ((0x76,0x80),(0xd0a7,0xda00),(0xf000,0xf500)):
            require(a[lo:hi]==b[lo:hi],"Palace WRAM "+key+" "+str(n))
    print("Controller",key,hex(event),hex(pc),flush=True)
    return dict(frames=end,event=event,area=area,cache=[g["cache"]for g in games])


def throne(side):
    name=side.split("-")[0]
    wide=side.endswith("wide")
    folder=FOLDER/side
    folder.mkdir(parents=True,exist_ok=True)
    probe=folder/"probe.lua"
    keys='local keys={'+','.join('[%d]="%s"'%(i,cores.KEYS[k])for i,k in enumerate(tape("throne"))if k!=255)+'}\n'
    body=(ROOT/"english/throne.lua").read_text().replace("NAME","0xfc" if wide else "i==0 and 0xe6 or 0x50")
    probe.write_text((ROOT/"tests/mesen/routes.lua").read_text()+"\n"+keys+body)
    raw=survey._capture(carts()[name],probe,folder,scenario=side,fixture=True,timeout=120)
    rows,pics=routes.read(raw,side,10480)
    require([r[3]for r in rows if r[1]=="request"][-2:]==[0x908,0x909] and
            rows[-2][2:4]==(0x909,0x53aacd),"Throne dispatch")
    image=Image.frombytes('RGB',(256,239),pics["t10360"])
    image.save(folder/"checked.png")
    expected,_=compose(Catalog(shared()).font,("W"*8 if wide else "A")+"'s throne...")
    actual={(x-48,y-46) for x in range(44,190)for y in range(46,61)if image.getpixel((x,y))==(255,255,255)}
    require(actual==expected and len(expected)==(640 if wide else 254),"Clipped throne reaction")
    return dict(ink=len(actual),right=max(x for x,y in actual),screen=sha(image.tobytes()))


def main():
    stage()
    names=("english-wide","english","blackberry-wide","blackberry")
    with ThreadPoolExecutor(2)as pool:
        seats=dict(zip(names,pool.map(throne,names)))
        walks=dict(zip(CASES,pool.map(walk,CASES)))
    for a,b in zip(names[:2],names[2:]):
        require(seats[a]==seats[b],"Throne frame")
    (FOLDER/"report.json").write_bytes(encoded(dict(rom=sha(carts()["english"]),assisted=seats,walks=walks)))
    print("PASS six palace walks and four assisted name limits")


if __name__=="__main__":
    main()
