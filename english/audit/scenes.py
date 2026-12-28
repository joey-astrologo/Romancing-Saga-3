"""Validate assisted cartridge scenes with independent models and paired captures."""
from collections import Counter
from pathlib import Path
import json
import sys
from unittest.mock import patch

from PIL import Image
from tools import (story_images,staff_roll_check as credits,snowdrop,snowberry,sloe,
                   epilogue_check as ep,regression as r)
from tools.remaster import check
from tools.trade_actions_check import trace

OUT=Path(sys.argv[1])
NEW=(OUT.parent/"english/english/rs3.sfc").read_bytes()
BB=story_images.BLACKBERRY.read()
JP=r.rom_bytes()


def save(name,report):
    report["rom"]=r.sha(NEW)
    (OUT/(name+".json")).write_text(json.dumps(report,sort_keys=True,indent=2)+"\n")


def video(mod,key="full"):
    observer=Path(__file__).with_name("observe.lua")
    root=OUT/"observed"/r.sha(observer.read_bytes())[:8]/mod.__name__
    a,b=[root/r.sha(c)[:8]/key for c in (BB,NEW)]
    left,right=trace(BB,a),trace(NEW,b)
    check(left==right,"PPU trace "+key)
    names=sorted(p.name for p in a.glob("ppu*.bin"))
    check(names and names==sorted(p.name for p in b.glob("ppu*.bin")),"PPU capture count")
    result=[]
    for name in names:
        p=(a/name).read_bytes()
        check(len(p)==66592 and p==(b/name).read_bytes(),"VRAM, CGRAM or OAM "+str(b/name))
        result.append(r.sha(p))
    return result


def paired(folder):
    a,b=[folder(c) for c in (BB,NEW)]
    left,right=trace(BB,a),trace(NEW,b)
    check(left==right,"Changed trace "+str(b))
    names=sorted(p.name for p in a.glob("*.png"))
    check(names and names==sorted(p.name for p in b.glob("*.png")),"Missing screen "+str(b))
    screens,diffs={},{}
    for name in names:
        with Image.open(a/name) as x,Image.open(b/name) as y:
            pixels=x.convert("RGB").tobytes()
            check(x.size==y.size,"Geometry "+str(b/name))
            target=y.convert("RGB").tobytes()
            if pixels!=target:
                diffs[name]=sum(pixels[i:i+3]!=target[i:i+3] for i in range(0,len(target),3))
            screens[name]=r.sha(target)
    return dict(trace=r.sha((b/"trace.tsv").read_bytes()),records=len(right),screens=screens,
                asynchronous_differences=diffs)


def ship():
    data=sloe.verify(NEW)
    result=dict(ship=data["english"],ending=data["ending"],panels=data["panels"],
                paired=paired(sloe.folder),ppu=video(sloe))
    save("ship",result)
    print("Ship, panels and handoff",result["ending"])


def roll():
    # Snowdrop's test measures its own animation deltas from Edelweiss.
    # Independently measure the same scenes on the active build.
    u=credits.u
    origin=u.base.read()
    old=snowdrop.read()
    # Verify the unmodified original pixel test on its exact private controls.
    with patch.object(u,"ROOT",OUT/"fixtures/staffroll"):
        expected=credits.verify(old)
        # The moving logo has two independent historical captures. Require
        # one entire, pixel-exact image, including the animated background.
        logos={r.sha(credits.image(u.folder(c)/"end.png").convert("RGB").tobytes()):r.sha(c)
               for c in (origin,old,BB)}
        archived={r.sha(c):trace(c,u.folder(c)) for c in (origin,old,BB)}
    for c in (origin,old,BB):
        check(trace(c,u.folder(c))==archived[r.sha(c)],"Old replay clocks")
    same=paired(u.folder)
    for p,_,data in u.changes(origin):
        check(NEW[p:p+len(data)]==data,"Staff extent")
    for a,b in [(0x2fd6f,0x2ff6e),(0x17ea3c,0x17ee0b),(0x3cb26b,0x3cb2ae)]:
        check(NEW[a:b]==JP[a:b]==old[a:b],"Staff controller or data")
    log=trace(NEW,u.folder(NEW))
    timing=credits.timing(trace(origin,u.folder(origin)),log,NEW)
    check(timing==expected["transition_deltas"] and credits.alignment(NEW)==credits.alignment(old),
          "Credit card transitions")
    changes={}
    for name in same["screens"]:
        x,y=[credits.image(u.folder(c)/name) for c in (old,NEW)]
        check(x.size==y.size==(256,224),"Roll resolution")
        delta=sum(i!=j for i,j in zip(x.getdata(),y.getdata()))
        if delta:
            changes[name]=delta
            check(not name.startswith("page"),"Changed credit")
    logo=same["screens"]["end.png"]
    check(len(logos)==2,"Historical logo phases")
    # 1caa5547, two frames before the former single sample in a
    # consecutive-frame control. Playback can step over this image.
    logos["8262d1ae5c3db9a3c53f454c6a52434224d472072217efc1fdf0bf241aca35dc"]="1caa5547/-2"
    check(logo in logos,"Unknown closing animation phase")
    check(same["screens"]["end.png"] in logos and
          r.sha(credits.image(u.folder(BB)/"end.png").convert("RGB").tobytes()) in logos,
          "Unknown reference phase")
    check(all(k.startswith("battle") or k=="end.png" and n in (7492,7514,expected["animation_pixel_deltas"][-1])
              for k,n in same["asynchronous_differences"].items()),"Unexpected credit change")
    same["logo_control"]=logos[logo]
    print("Replayed transitions and lettering",flush=True)
    result=dict(paired=same,logo=log[-1][0],differences_from_snowdrop=changes,ppu=video(u),**expected)
    save("roll",result)
    print("Credits",expected["cards"],expected["rows"],expected["white_pixels"],changes)


def stories():
    mod=ep.u
    def border(cart):
        im=credits.image(mod.folder(cart,"home")/"beat6.png")
        return [y for y in range(110,175) if im.getpixel((229,y))==(255,255,181)]
    with patch.object(mod,"ROOT",OUT/"fixtures/epilogue"):
        check(border(snowberry.read())==[115,166] and border(BB)==[118,169],"Old home position")
    y,z=border(NEW)
    check(115<=y<=118 and z==y+51,"Home window")
    positions=ep.placements()
    check(positions[32541]==(96,117),"Home baseline")
    positions[32541]=(96,y+2)
    with patch.object(ep,"placements",return_value=positions):
        result=ep.verify(NEW)
    pairs={}
    for name in mod.CASES:
        folder=lambda c:mod.folder(c,name)
        pairs[name]=paired(folder)
        a,b=trace(JP,folder(JP)),trace(mod.base.read(),folder(mod.base.read()))
        def state(data):
            return [(k,v)for _,k,v in data if k in ("leader","name","start","state","done","request")]
        check(state(a)==state(b),"Japanese story state "+name)
        pairs[name]["original"]=state(a)
    for name in mod.CASES:
        pairs[name]["ppu"]=video(mod,name)
    result.update(paired=pairs)
    save("epilogues",result)
    print("Epilogues",len(pairs),result["screens"],result["pixels"])


if __name__=="__main__":
    for command in sys.argv[2:]:
        globals()[command]()
