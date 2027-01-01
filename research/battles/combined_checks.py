"""Cold boots of the delivery image, using controller input and read-only observations."""
from concurrent.futures import ThreadPoolExecutor
from struct import unpack

from research import require
from . import checks, help_review, integration, native, trials, verify

START = "915select 1100a 1170a 1330down 1360down 1390down 1420down 1500a "
ARMOR = START+"1600right 1690left 1780b 1880a 1980a 2120r 2290l 2410b 2550b 2690b"
REMOVE = START+("1600up 1680a 1800down 1860a 1960up 2050a 2180down 2240a "
                "2340up 2420a 2540down 2600a 2700up 2790a 2900b 3030b 3160b")
GEAR = {
    "armor": (ARMOR,{1160:None,1300:10,1580:None,1670:None,1840:10,2070:6,2240:7,
                     2370:6,2500:None,2650:None,2830:None}),
    "remove":(REMOVE,{1650:None,1770:4,2140:2,2510:1,2890:0,3010:None,3140:None,3300:None}),
}
HELP = {
    "arts": ("915select 1100down 1150a 1230a 1370up 1410a 1570down",
             {1520:(135,0),1600:(57,0),1710:(57,1),1840:(57,0)}),
    "magic":("915select 1100down 1140down 1180a 1240a 1370down 1540down 1680r",
             {1350:(192,0),1480:(208,0),1640:(210,0),1810:(188,0),2010:(188,0)}),
}


def expected_tiles(total):
    require(0<=total<=60,"Armor sum")
    tens,ones = divmod(total,10)
    digits = (0x202e+4*tens,0x2056+4*ones) if tens else (0x2002+4*ones,0x2000)
    return (0x2000,0x238c,0x2000),(0x2000,*digits)


def menu(out,name,cart,battery,keys,photos,help_mode=False):
    n = max(photos)+3
    log = native.replay(name,cart,battery,out,setup=dict(frames=n,help=help_mode),
                        observer="menu.lua",steps=keys,photos=tuple(photos))
    require(checks.trace(log,name,n)["field"]==[(769,1,0)],name+" field or unexpected battle")
    tag = "help" if help_mode else "gear"
    data = {int(t):[bytes.fromhex(v) for v in fields] for event,t,*fields in
            map(str.split,log) if event==tag}
    require(list(data)==list(photos),name+" menu frames")
    return data


def equipment(out,key,cart,battery,control):
    from PIL import Image, ImageChops
    keys,totals = GEAR[key]
    before = menu(out,"control-"+key,control,battery,keys,totals)
    actual = menu(out,key,cart,battery,keys,totals)
    label = cart[integration.LABEL:integration.LABEL+64]
    for n,total in totals.items():
        top,bottom,stats,gear,tile = actual[n]
        a,b,old_stats,old_gear,_ = before[n]
        require((a[:4],b[:4],old_stats,old_gear)==(top[:4],bottom[:4],stats,gear),
                f"{key} defenses, stat or loadout at {n}")
        if total is not None:
            pair = tuple(unpack("<3H",r[4:]) for r in (top,bottom))
            require(pair==expected_tiles(total) and tile==label,f"{key} weight at {n}")
        # Animated portraits and the hand cursor vary between boots. Compare
        # both defense rows, the detail and resistance panel, and Page header.
        with Image.open(out/f"control-{key}-{n}.png") as src, Image.open(out/f"{key}-{n}.png") as dest:
            require(src.size==dest.size,"Changed menu resolution")
            delta = ImageChops.difference(src,dest)
            # On the party selector the animated sixth actor occupies
            # the former weight area. The defense readout is on the right.
            if n in (1160,2500,3010):
                require(not delta.crop((268,76,484,108)).getbbox(),f"{key} status at {n}")
                continue
            if n in (2650,2830,3140,3300):
                continue
            require(src.size==(512,478),f"{key} expected equipment at {n}")
            rect = delta.crop((0,366,512,432)).getbbox()
            require(not delta.crop((340,30,512,68)).getbbox() and
                    not delta.crop((270,320,512,432)).getbbox(),f"{key} detail at {n}")
            require((rect is None if total is None else
                     rect and 160<=rect[0]<rect[2]<=208),
                    f"{key} unexpected pixel difference at {n} {rect}")
    return {n:v for n,v in totals.items() if v is not None}


def descriptions(out,key,cart,battery):
    keys,checks_at = HELP[key]
    actual = menu(out,key,cart,battery,keys,checks_at,True)
    for frame,(k,page) in checks_at.items():
        p = help_review.pages(cart,k)[page]
        require(actual[frame]==[cart[p:p+832]],f"VRAM help mismatch {k}, page {page}")
    return checks_at


def practice_round(out,key,cart,battery):
    slot = trials.DRILLS.index(key)
    # Slot 1 also proves Equipment -> field -> R in one uninterrupted session.
    delay = 1965 if slot==0 else 0
    prefix = ARMOR+" " if delay else ""
    steps = prefix+" ".join(f"{t+delay}{k}" for t,k in
                            [(915,"r"),(1370,"down"),*((i,"a") for i in range(1460,1580,30)),(3500,"a")])
    n = 3670+delay
    photos = tuple(t+delay for t in trials.PHOTOS[key])
    extra = """hook(0x541600,function()
    if b(1)&16~=0 and b(0xf323)==1 then record("stage",w(0xf31a),b(0x1f80)) end
end)"""
    log = native.replay(key,cart,battery,out,setup=dict(frames=n),observer="drill.lua",
                        steps=steps,photos=photos,slot=slot,extra=extra)
    require(checks.trace(log,key,n)["stage"]==[(integration.FIRST+slot,slot)],"Slot or R")
    return dict(photos=photos,**verify.drill(key,log,frames=n))


def exercise(out,parent,cart,battery):
    require({k for _,items in HELP.values() for k,_ in items.values()}==set(integration.EFFECTS),
            "Incomplete help route")
    with ThreadPoolExecutor(3) as pool:
        work = {key:pool.submit(practice_round,out,key,cart,battery) for key in trials.DRILLS}
        work.update({key:pool.submit(equipment,out,key,cart,battery,parent) for key in GEAR})
        work.update({key:pool.submit(descriptions,out,key,cart,battery) for key in HELP})
        return {k:v.result() for k,v in work.items()}
