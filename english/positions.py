"""Compare tournament entrance tiles to the live Mesen framebuffer."""
from concurrent.futures import ThreadPoolExecutor
from PIL import Image,ImageChops
from .watch import ROOT,special
from .watch import FOLDER,carts,encoded,require,sha,survey,routes

PAIRS=((0,1),(2,1),(3,4),(5,6),(7,6))
FRAMES=(4340,5000,5480,6080)
START=0x3efa00
CONTROL="first-cell"


def ink(cart,index):
    points=set()
    for x in range(32):
        cell=PAIRS[index][x//16]
        for y in range(16):
            address=START+32*cell+256*(y//8)+16*(x//8%2)+2*(y%8)
            bits=(b>>(7-x%8)&1 for b in cart[address:address+2])
            if tuple(bits)==(1,0):
                points.add((x+40,y+14))
    return points


def sample(name):
    side="english" if name==CONTROL else name
    folder=FOLDER/"positions-verified"/name
    folder.mkdir(exist_ok=True,parents=True)
    source=FOLDER/"bracket/advance"/side/"probe.lua"
    image=carts()[side]
    if name==CONTROL:
        # Introduce 1P in place of 2P to exercise the otherwise unseen cell.
        copy=bytearray(image)
        for a in (START,START+256):
            copy[a+64:a+96]=image[a:a+32]
        image=bytes(copy)
    probe=folder/"probe.lua"
    body=source.read_text().replace("local opened=false",(ROOT/"english/tiebreak.lua").read_text()+"\nlocal opened=false")
    probe.write_text(body.replace(" if n==1510",
        ' if n==4340 or n==5000 or n==5480 or n==6080 then menuScreen("t"..n) end\n if n==1510'))
    trace=survey._capture(image,probe,folder,scenario="advance",fixture=True,timeout=360)
    rows,pics=routes.read(trace,"advance",9900,hires=True)
    require([r[3]for r in rows if r[1:3]==("roll",0xc5c656)]==[232,67,60],"Alignment")
    require(sum(r[1]=="nativeTie"for r in rows)==3,"Raw draws")
    special.tournament("advance",rows,image)
    shots=[]
    for i,t in enumerate(FRAMES,1):
        pic=Image.frombytes("RGB",(256,239),pics["t"+str(t)])
        pic.save(folder/f"{t}.png")
        points={(x,y)for x in range(40,72)for y in range(14,30)if pic.getpixel((x,y))==(222,222,222)}
        choice=0 if i==1 and name==CONTROL else i
        require(points==ink(carts()[side],choice) and len(points)>35,f"Position ink {name} {t}")
        shots.append(pic)
    # Toss records the incoming (free-running) index before bracket.lua.
    # Compare the exact index after alignment and every other state field.
    checked=[]
    before=[r[3] for r in rows if r[1]=="toss"]
    consumed=[r[3] for r in rows if r[1]=="consumed"]
    require(len(before)==len(consumed)==7,"Round snapshots")
    require(consumed==[306,489,755,953,192,114,308],"Unexpected RNG input")
    (folder/"draws.json").write_bytes(encoded(dict(before=before,consumed=consumed)))
    for r in rows:
        if r[1] in ("pairs","match","draw","result","request","roll","consumed"):
            if r[0]>7000 and r[1]=="request" and r[3] in (0x5cd,0x5d0):
                # After the draw, one video frame of variation at the
                # bulletin. Exactly 24 frames to its continuation.
                start=next(s[0]for s in rows if s[0]>7000 and s[1]=="request" and s[3]==0x5cd)
                require(start in (7357,7358) and r[0]==start+24*int(r[3]==0x5d0),"Bulletin timing")
                checked.append((r[0]-start,*r[1:]))
            else:
                checked.append(r)
        elif r[1]=="toss":
            checked.append((*r[:3],*r[4:]))
    return shots,checked


def verify():
    sides=[*carts(),CONTROL]
    with ThreadPoolExecutor(3) as pool:
        data=dict(zip(sides,pool.map(sample,sides)))
    jp,bb,en,forced=(data[s][0] for s in sides)
    require(data["blackberry"][1]==data["english"][1]==data[CONTROL][1] and
            len(data[CONTROL][1])>=30,"Zweig state or RNG")
    bounds=[]
    for i,(a,b,c,d) in enumerate(zip(jp,bb,en,forced)):
        require(a.tobytes()==b.tobytes(),"Japanese label in baseline")
        for p,q in ((b,c),(b,d)):
            x,y,r,t=ImageChops.difference(p,q).getbbox()
            require(40<=x<r<=72 and 14<=y<t<=30,"Unrelated pixels changed")
            bounds.append([x,y,r,t])
        require((c.tobytes()==d.tobytes())==bool(i),"First-cell control")
    evidence=dict(rom=sha(carts()["english"]),bounds=bounds,control=CONTROL,frames=FRAMES,
                  checkpoints=len(data[CONTROL][1]))
    (FOLDER/"positions.json").write_bytes(encoded(evidence))
    print("PASS Zweig 2P..5P, injected 1P and state",evidence["checkpoints"])


if __name__=="__main__":
    verify()
