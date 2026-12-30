"""Construct the private field set in logical coordinates before final placement."""
import json
import numpy as np
from PIL import Image

from research import require
from . import OUTPUT,ROOMS,atlas,board,depth,field_art,gates,ground,motifs,navigation,verify,walking
from .ground import HUB,FIRST,LARGE,IDS,STARTS

SUMMIT = ROOMS[21]
COURT,DINING,TEMPLE,BRIDGE,WOOD = ROOMS[22:]


def floors():
    grounds = {k:ground.read(k) for k in ROOMS[:22]}
    hub = board.hub(IDS[FIRST])
    hub.number = IDS[HUB]
    field_art.hub(hub)
    rooms = {HUB:hub}
    pool = []
    for names in [(FIRST,LARGE)]+[(n,) for n in ROOMS[2:21] if n!=LARGE]:
        batch,_ = walking.group(grounds,names,pool)
        rooms.update(batch)
    return grounds,rooms,motifs.Motifs(rooms)


def project(source,shape,shift,fill):
    """Intersect the art with the logical field including signed offstage borders."""
    y,x = np.indices(shape)
    x += shift[0]
    y += shift[1]
    ok = (x>=0)&(x<source.shape[1])&(y>=0)&(y<len(source))
    result = np.full((*shape,*source.shape[2:]),fill,dtype=source.dtype)
    result[ok] = source[y[ok],x[ok]]
    return result


def stage(name):
    folder = OUTPUT/name
    info = json.loads((folder/'room.json').read_text())
    nav = info['navigation']
    data = folder/'revised'
    dx,dy = np.subtract(nav["offset"],ground.OFFSETS[name])
    layers = []
    if name==SUMMIT:
        g = ground.read(name)
        data = folder
        rgb = np.array(Image.open(folder/'sfc.png'))>>3
        high = depth.coverage(folder,info)
        layers.append(verify.layout((folder/'grid.layout').read_bytes()))
    else:
        rgb = np.array(Image.open(data/'scene.png'))>>3
        high = np.array(Image.open(data/'priority.png'),bool)
        raw = np.fromfile(folder/'terrain.u16','<u2').reshape(nav['grid'][::-1])
        bits = np.vectorize(lambda u:nav['terrain_bits'][str(u)])(raw)
        l,t,r,b = nav['outer']
        y,x = np.indices(raw.shape)
        inside = (x>l)&(x<r)&(y>t+4)&(y<b)
        open_cells = inside & ((bits&224)!=224)&((bits&0x840000)!=0x40000)
        reached = navigation.region(open_cells,STARTS[name])
        require(reached.any(),"Actor is offstage")
        # These are cutscenes. Only expose the component under our stand-in.
        # No story triggers, scripted motion, height or control flags.
        walk = ground.place(reached,raw.shape,ground.OFFSETS[name],False)
        require(not walk[:4].any() and not walk[:,:2].any() and
                not walk[-2:].any() and not walk[:,-3:].any(),"Offstage walk bounds")
        g = ground.Ground(name,nav,np.where(walk,0,31).astype('u1'),reached)
        for path in sorted(data.glob('plane*.layout')):
            layers.append(verify.layout(path.read_bytes()))
    shape = g.grid.shape
    if name!=SUMMIT:
        layers = [project(a,shape,(dx,dy),a[-1,0]) for a in layers]
    room = board.Room(IDS[name],(data/'colors.pal').read_bytes(),
                      (data/'pages.rle').read_bytes(),layers)
    view = tuple(8*v for v in shape)
    offset = dx*8,dy*8
    expected = project(rgb,view,offset,verify.raster(room.pages,layers[0][-1:,:1],room.palettes)[0,0]>>3)
    mask = project(high,view,offset,False)
    room.bounds = {COURT:(0,34,47,68),TEMPLE:(0,0,51,34),
                   WOOD:(0,20,57,54),BRIDGE:(2,32,61,66)}.get(name,())
    room.reference = expected,mask
    return g,room


def scenes(grounds,rooms):
    from . import occlusion
    for name in ROOMS[21:]:
        g,r = stage(name)
        occlusion.fit(g,r)
        grounds[name],rooms[name] = g,r


# All keys below refer to the original logical coordinates. Story scenes
# do not have normal doors. Their test-only gates start on traversable art.
NAMES = ("hub",*(f"floor{i}" for i in range(1,21)),"summit","courtyard","dining","temple","bridge","woodland")
START = dict(zip(NAMES,ROOMS))
RETURN = {COURT:(5,(37,43)),DINING:(10,(44,46)),TEMPLE:(15,(58,52)),
          BRIDGE:(15,(58,52)),WOOD:(20,(58,42))}
VISIT = {COURT:(37,44),DINING:(44,45),TEMPLE:(58,51),WOOD:(58,41)}
LEAVE = {COURT:(19,58),DINING:(14,17),TEMPLE:(18,12),BRIDGE:(33,59),WOOD:(26,34)}


def bind(grounds,rooms):
    routes = []
    choices = []
    links = {k:[] for k in ROOMS}

    def link(name,xy,dest,landing,text=None,kind="local"):
        here = grounds[name].check(xy)
        if dest=="field":
            there = 592,*landing
        else:
            there = IDS[dest],*grounds[dest].check(landing)
        links[name].append((*here,*there))
        if text:
            choices.append(gates.Gate(name,here,text))
        routes.append(dict(room=name,cell=tuple(xy),target=dest,arrival=tuple(landing),
                           prompt=text,kind=kind))

    for key in ROOMS[:22]:
        for item in grounds[key].nav["exits"]:
            for xy in item["source_cells"]:
                link(key,xy,item["target"],item["xy"])
    require(len(routes)==37,"Local jump count changed")
    link(HUB,(32,23),FIRST,STARTS[FIRST],"Enter Floor 1","warp")
    link(HUB,(32,61),"field",(12,58),"Leave test area","test")
    for n in (5,10,15,20):
        key,dest = ROOMS[n:n+2]
        trigger, = (p["xy"] for p in grounds[key].nav["triggers"] if "exit" not in p)
        require(grounds[key].nav["exits"][0]["xy"]==list(STARTS[dest]),"Next checkpoint")
        text = "Test summit" if n==20 else f"Test Floor {n+1}"
        link(key,trigger,dest,STARTS[dest],text,"warp")
    link(SUMMIT,(32,27),HUB,STARTS[HUB],"Return to hub","warp")
    for key,xy in VISIT.items():
        source = ROOMS[RETURN[key][0]]
        require(list(xy) in [actor["xy"] for actor in grounds[source].nav["actors"]],"Memory actor")
        link(source,xy,key,STARTS[key],"Test "+NAMES[ROOMS.index(key)].title(),"test")
    link(TEMPLE,(17,13),BRIDGE,STARTS[BRIDGE],"Test Bridge","test")
    for key,(n,xy) in RETURN.items():
        require(any(p["xy"]==list(xy) and "line" in p for p in grounds[ROOMS[n]].nav["inbound"]),
                "Missing script return")
        link(key,LEAVE[key],ROOMS[n],xy,f"Back to Floor {n}","test")
    for key,r in rooms.items():
        r.exits = tuple(sorted(links[key],key=lambda row:(row[1],row[0])))
        r.terrain = grounds[key].grid.tobytes()
        blocked = {e[:2] for e in r.exits}
        require(grounds[key].check(STARTS[key]) not in blocked and
                not any(tuple(e[3:]) in blocked for rows in links.values()
                        for e in rows if e[2]==IDS[key]),"Arrival on trigger")
    return routes,choices


def build(*,compact=False,story=None):
    grounds,r,m = floors()
    scenes(grounds,r)
    rooms = {n:r[n] for n in ROOMS}
    routes,choices = bind(grounds,rooms)
    if story:
        choices = story.bind(grounds,rooms,routes,choices)
    ext = atlas.Atlas(rooms,motifs=m,choices=choices,compact=compact,story=story)
    return grounds,rooms,routes,ext
