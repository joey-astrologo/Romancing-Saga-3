"""Compare 846 name resolution and 401 gates against both source languages."""
import sys
from tools import dialogue, routes
from tools.cartridge import require, sha
from .build import ROOT, OUT, shared, read, encoded
from .pilot import record, reference


def pixels(case,first,second):
    require(first.keys()==second.keys(),"Missing snapshots")
    result={}
    if "spoken" in first:
        keys=("early","spoken","late")
        hold=("hold4","hold5","hold6")
        require(set(keys+hold)==first.keys(),"Missing name presentation frames")
        for label,left,right in (("reference",first,second),("new",second,first)):
            frame=left["spoken"]
            # Water and the last glyph update independently at the reveal.
            # Match all pixels of both bands, then the entire settled frame.
            bands={}
            for band,section in [("field",slice(None,128*256*3)),("line",slice(128*256*3,None))]:
                bands[band]=[i-1 for i,k in enumerate(keys) if right[k][section]==frame[section]]
            settled=left["hold5"]
            matches=[i-1 for i,k in enumerate(hold) if right[k]==settled]
            require(all(bands.values()) and matches and min(len(set(v)) for v in (frame,settled))>10,
                    "No exact dialogue frame "+case+" "+label)
            result[label]=dict(captures=[sha(left[k])for k in keys+hold],bands=bands,matches=matches)
        return result
    for key,a in first.items():
        b=second[key]
        changed=[]
        for j in range(0,len(a),3):
            if a[j:j+3]==b[j:j+3]:
                continue
            x,y=(j//3)%256,(j//3)//256
            # Only the pulsing foreground color of selected text may vary.
            lo=103 if case=="wait" else 119
            require(key=="options" and 16<=x<=161 and lo<=y<lo+12 and
                    all(r==255 and g==blue and g<255 for r,g,blue in (a[j:j+3],b[j:j+3])),
                    f"Unexpected pixel {case} {key} {x} {y}")
            changed.append((a[j+1],b[j+1]))
        require(len(set(changed))<=1,"Inconsistent palette change")
        result[key]=dict(first=sha(a),second=sha(b),pulse=len(changed),colors=sorted(set(changed)))
    return result


def semantics(case,events):
    def rows(key):
        return [r[2:] for r in events if r[1]==key]
    chain=[r[0] for r in rows("event")]
    path=rows("fetch")
    if case in ("fixed","renamed"):
        custom=case=="renamed"
        value=0xf85162e652535455 if custom else 0x8ca8
        count=8 if custom else 2
        require(chain==[0x800,0x846,0x848] and rows("buffer")==[(count,value,0xfce338)],"Name expansion")
        require([r[0] for r in rows("site") if r[0] in (0xc03196,0xc031cb)]==
                [0xc031cb if custom else 0xc03196],"Name handler")
        pcs=[r[0] for r in path]
        pos=pcs.index(0xfce336)
        require(pcs[pos+1:pos+count+2]==[*range(0x7ed56d,0x7ed56d+count),0xfce338],
                "Unexpected WRAM fetch order")
        require(len(rows("draw"))==131+count and len(rows("advance"))==131+count,"Glyph consumption")
    else:
        expected=[0x800,0x840,0x841,0x401,0x842,0xb48,0xb3a,0x400,0x401]
        require(chain==expected+([0x40d] if case=="wait" else []),"Room event chain")
        gates=[(r[0],*r[-2:]) for r in path if r[0] in (0xfa5842,0xfa5847,0xfa584e)]
        flags=(3 if case=="blocked-story" else 2,10 if case=="blocked-actor" else 12)
        require(gates==[(0xfa5842,1,10),(0xfa5842,*flags),(0xfa5847,*flags)]+
                ([] if case=="blocked-actor" else [(0xfa584e,*flags)]),"Unexpected gate")
        blocked=case.startswith("blocked")
        require(len(rows("draw"))==(0 if blocked else 24),"Question and answer rendering")
        require([r[3:5] for r in path if r[0]==0xfa58d2]==([] if blocked else [(int(case=="prepare"),2)]),
                "Incorrect response")
        expected={"blocked-actor":0xfa584c,"blocked-story":0xfa5853,"prepare":0xfa58d5}
        require([r[1] for r in rows("site") if r[0]==0xc02779]==
                ([expected[case]] if case in expected else []),"Wrong return")
    return chain


def synchronized(rows,center=9890):
    # getScreenBuffer and screenshots are asynchronous. Compare the
    # complete active video state synchronously for seven successive VM
    # steps. Prove excluded memory is identical to its *own* cold state.
    name=center!=9890
    initial=[r for r in rows if r[1]=="vstart"]
    require(len(initial)==1 and initial[0][0]==0,"Unexpected VRAM tail write")
    tail=initial[0][2].to_bytes(128 if name else 32,"big")
    require([r[0]for r in rows if r[1]=="video"]==list(range(center-3,center+4)),"Video samples")
    for frame,key,*fields in rows:
        if key=="vstart":
            yield frame,key,"unchanged"
        elif key=="video":
            vram=fields[0].to_bytes(65536,"big")
            if name:
                require(vram[0x79c0:0x7a20]==tail[:96],"Unused name VRAM changed")
                vram=vram[:0x79c0]+bytes(96)+vram[0x7a20:]
            require(vram[0x7fe0:0x8000]==tail[-32:],"VRAM tail not equal to initial")
            yield frame,key,sha(vram[:0x7fe0]+vram[0x8000:]),*fields[1:]
        else:
            yield frame,key,*fields


def reveal(image,first,second):
    """Match every 40D picture against frames from a synchronous frontend."""
    from .trials import play,platforms as pp
    from tools.review.cores import pixels as rgb
    from concurrent.futures import ThreadPoolExecutor

    keys=pp.buttons(7,7920,7920)
    for f in range(7800,9800):
        k=next((key for t,key in [(7824,"down"),(7930,"left"),(8100,"down"),(8224,"left"),(8300,"down")] if f<t),None)
        if 9000<=f<9040:
            k="up"
        elif f>=8300 and not 9200<=f<9260 and f%30<4:
            k="a"
        if k:
            keys[f+120]=k
    marks=list(range(9875,9907))
    def run(cart):
        return play(cart,marks[-1],keys,marks,marks)
    with ThreadPoolExecutor(2) as pool:
        r,b=pool.map(run,[image,reference()])
    require(all(r[k]==b[k] for k in ("ram","vram","video","save")),"Snes9x reveal drift")
    require([int.from_bytes(r["ram"][i][0x78:0x7b],"little")for i in range(9887,9894)]==
            [0x53c484,0x53c488,0x53c48d,0x53c492,0x53c497,0x53c49d,0x53c4a2],"Snes9x reveal phase")
    frames={i:rgb(r,i)for i in marks}
    report=dict(english=r["cache"],blackberry=b["cache"])
    # Mesen returns repeated or skipped video frames even at consecutive
    # endFrame callbacks. Check the moving light above row 36 separately.
    # Compare *all* visible pixels, including each partially drawn letter.
    for tag,screens in [("blackberry",first),("english",second)]:
        phases={}
        for i in range(9887,9894):
            k="outcome" if i==9890 else "phase"+str(i)
            raw=screens.pop(k)
            visible=pp.visible(raw)
            matches=[[n for n in range(i-3,i+2) if frames[n][sl]==visible[sl]]
                     for sl in (slice(0,768*36),slice(768*36,None))]
            require(all(matches),"Unknown 40D picture "+tag+" "+k)
            phases[i]=[sha(raw),matches]
        report[tag+"Frames"]=phases
    return report


def water(rows,center):
    # Only the three water colors rotate, with a one-frame phase difference.
    palettes=[(i,p.to_bytes(512,"big")) for i,k,_,p,_ in
              (row for row in rows if row[1]=="video")]
    states=list(dict.fromkeys(p for _,p in palettes))
    require(len(states)==2,"Unexpected water cycle")
    a,b=states
    pivot=next(i for i,p in palettes if p==b)
    require(pivot in (center-1,center) and all((i<pivot)==(p==a) for i,p in palettes),
            "Water clock")
    require(a[:154]==b[:154] and a[160:]==b[160:] and
            sorted(a[j:j+2]for j in (154,156,158))==sorted(b[j:j+2]for j in (154,156,158)),
            "Palette did not rotate")
    return [pivot,[sha(p) for p in states]]


def check(label):
    stock=shared()
    english=(OUT/label/"rs3.sfc").read_bytes()
    bb=reference()
    report={}
    for case,last in dialogue.CASES.items():
        text=routes.replay(ROOT,ROOT/"build",stock,"original","dialogue",case,fixture=case.startswith("blocked"))
        original,_=routes.read(text,case,last)
        if case in ("fixed","renamed"):
            dialogue.name_path(case,original,stock)
        else:
            dialogue.room_path(case,original)
        old,left=record(bb,"bb",case)
        new,right=record(english,label,case)
        chain=semantics(case,new)
        require(chain==[r[2] for r in original if r[1]=="event"],"Japanese calls")
        presentation={}
        if case=="wait":
            # Both scripts are still speaking at this endpoint. Check each
            # live window explicitly, then compare after the entire arrest.
            from .arrest import compare
            require(original[-1][2:]==(3,1,0x40d,64,0,1,0,0,0) and
                    new[-1][2:]==(3,1,0x40d,0,1,0,0,0,0),"Interim state in 40D")
            require([r[2] for r in new if r[1]=="reveal"]==
                    [0x53c484,0x53c488,0x53c48d,0x53c492,0x53c497,0x53c49d,0x53c4a2],
                    "40D reveal phase")
            compare(label)
            presentation=reveal(english,left,right)
            old,new=[list(synchronized(events)) for events in (old,new)]
        else:
            if case in ("fixed","renamed"):
                center=1678 if case=="fixed" else 2308
                old,new=[list(synchronized(events,center)) for events in (old,new)]
                a,b=water(old,center),water(new,center)
                require(a[1]==b[1],"Water colors")
                presentation=dict(blackberry=a,english=b)
                def align(rows):
                    return [(r[0],r[1],r[2],"verified palette",r[4]) if r[1]=="video" else r for r in rows]
                # The two exact palettes and their switch points are verified
                # above. Compare the rest of all seven samples at the same time.
                old,new=align(old),align(new)
            require(new[-1][2:]==original[-1][2:],"Game state after return")
        require([r[1:] for r in old]==[r[1:] for r in new],"English trace state "+case)
        delta=max(abs(r[0]-s[0]) for r,s in zip(old,new))
        require(delta<=1,"Changed English timing")
        report[case]=dict(events=chain,observations=len(new),maximum_frame_delta=delta,
                          frames=pixels(case,left,right),presentation=presentation,final=new[-1],fixture=case.startswith("blocked"))
    (OUT/label/"pilot.json").write_bytes(encoded(dict(sha256=sha(english),routes=report)))
    print("Verified six Mesen event paths with both references")


if __name__=="__main__":
    check(sys.argv[1])
