"""Power-on cross-check of Julian's journey via Leonid, the cave and the two invitations."""
from concurrent.futures import ThreadPoolExecutor
from tools import persistence
from .fixtures import stage,DIR
from .trials import play,carts,cores,platforms as pp,OUT,encoded,require,sha

CHOICES=("thomas","khalid","castle")


def visit(choice):
    require(choice in CHOICES,"Unknown destination")
    name="thomas" if choice=="castle" else choice
    b=(DIR/f"sumac/final/{name}.keys").read_bytes()
    require(len(b)==(88797 if name=="thomas" else 88805)+49500 and
            set(b)<=set(range(12))|{255},"Sumac controller tape")
    def hold(n,k=255):
        return bytes([k])*n
    def battle(n,period):
        return ((hold(4,8)+hold(period-4))*(n//period+1))[:n]
    # Original ranges are half-open, zero-based. Retiming changes collisions.
    # All input comes from the two movies, directions, idle or A pulses.
    k=(b[:28612]+hold(72)+b[28612:30103]+b[40413:41525]+hold(189)+
       b[41525:47074]+hold(350)+b[46422:46968]+hold(165)+b[46968:47382]+
       battle(8590,30)+hold(1,6)+hold(24)+b[47465:50280]+hold(45)+b[87119:87320]+
       b[101453:101877]+battle(12498,18)+hold(80)+b[115890:116470]+
       b[70826:75516]+hold(9)+b[75516:75879]+b[83857:87118]+hold(8)+
       hold(100,4)+hold(328,7)+b[115914:116427]+battle(5639,18)+hold(150)+
       hold(52,6)+hold(79,4))
    require(len(k)==78950,"Castle return timing")
    if choice=="castle":
        return k+b[128583:136633]
    # First accept in the throne room, then walk to the pub. Move the first
    # Down pulse between the second and third A, then rejoin the common tape.
    decision=bytearray(b[128583:134783])
    decision[84917-78950:84920-78950]=hold(3)
    decision[85000-78950:85003-78950]=hold(3,5)
    return k+decision+hold(100)+b[134750:]


def walk(job):
    choice,side=job
    tape=visit(choice)
    controls={i:cores.KEYS[k]for i,k in enumerate(tape)if k!=255}
    t=len(tape)
    end=t+790
    controls.update({i:k for i,k in pp.buttons(0,t,end).items() if i>=t})
    marks=sorted({*range(6500,t,150),*range(84000,t,30),t,t+320,end})
    photos=sorted({*range(7000,t,500),*range(84000,t,75),t,t+320,end})
    result=play(carts()[side],end,controls,marks,photos)
    print(side,choice,result["cache"][:12],flush=True)
    return result


def capture(side):
    with ThreadPoolExecutor(3)as pool:
        return dict(zip(CHOICES,pool.map(walk,[(c,side)for c in CHOICES])))


EXPECT={
    "thomas":([0xb68,0x466,0x467,0xb3b,0x46f,0x490,0x472],0x5a,272,136,[0,3],"c11a00"),
    "khalid":([0xb68,0x46f,0x470,0xb3b,0x466,0x492,0x469],0x5a,192,208,[0,4],"c110a0"),
    "castle":([0xb5b],0x4c,352,176,[0],"c00000")
}


def arrived(choice,w):
    party=list(w[0xf000:0xf000+128*w[0xf319]:128])
    state=tuple(pp.word(w,i)for i in (0xd0a7,0xd9aa,0xd9ac))+(party,w[0xf482:0xf485].hex())
    require(state==EXPECT[choice][1:] and w[0x76]==0,"Map, party or progress mismatch "+choice)
    return state


def restart(choice,seed):
    def check_media(raw):
        require(raw[:2]==bytes([255,0]) and raw[2732:]==persistence.BLANK[2732:] and
                persistence.valid(raw[2:2732],0),"Unexpected save slot")
    start=pp.pulse({**pp.START,330:"a"})
    controls={**start,**{i:k for i,k in pp.buttons(0,800,1590).items()if i>=800}}
    check_media(seed)
    second=play(carts()["english"],1590,controls,[750,1590],[1100],seed=seed)
    check_media(second["save"])
    require(second["save"]!=seed,"Missed overwrite")
    for w in second["ram"].values():
        arrived(choice,w)
    third=play(carts()["blackberry"],750,start,[750],[750],seed=second["save"],core="ACCURACY_CORE")
    arrived(choice,third["ram"][750])
    require(third["save"]==second["save"],"Load mutated media")
    return [second["cache"],third["cache"]]


def check(choice,left,right):
    for field in ("ram","vram","save","video"):
        require(left[field]==right[field],"English drift "+choice+" "+field)
    marks=sorted(left["ram"])
    trail=[]
    for f in marks:
        w=left["ram"][f]
        pair=[pp.word(w,i)for i in (0xd51b,0xd0a7)]
        if not trail or pair!=trail[-1][1:]:
            trail.append([f,*pair])
    events=iter(row[1]for row in trail)
    route=[0x84e,0x852,0x854,0xb3e,0x85f,0x4d8,0x4d9,0x4e1,0x4e9,0x4d6,0x4e2,
           0xb59,0xb37,0xb5a,0xb71,0xb6e,0xb72,0xb6f]+EXPECT[choice][0]
    require(all(key in events for key in route),"Missing story beat "+choice)
    t=len(visit(choice))
    for f in (t,t+790):
        state=arrived(choice,left["ram"][f])
    return dict(english=left["cache"],blackberry=right["cache"],trail=trail,frames=t+790,
                sessions=restart(choice,left["save"]),state=state,controls=sha(visit(choice)),
                observations=len(marks),screens=len(left["video"]),save=sha(left["save"]))


if __name__=="__main__":
    stage()
    left,right=[capture(s)for s in ("english","blackberry")]
    report={k:check(k,left[k],right[k])for k in CHOICES}
    (OUT/"loanne.json").write_bytes(encoded(report))
    print("PASS three Julian routes",sum(x["frames"]for x in report.values()),"frames per side plus two reboots each")
