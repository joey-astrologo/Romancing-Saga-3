"""Private Point 4 playtest. Keep map actions byte-sized, page the lead-specific events."""
from struct import pack
import numpy as np

from research import require
from . import allrooms, childhood, dialogue, encounters, interlude, occlusion, revision, second, third
from .atlas import pointer
from .episode import assign, END, say, talk, wait, show
from .ground import IDS, ROOMS
from .staging import cue, DIM, EXIT, flash, LIGHT, pair, turn, walk

FOREST = allrooms.WOOD
VOICE, STATE, CLAIMS = 0xf4f5,0xf501,0xf4eb
POINT, DONE = 2,4
RETRY, PENDING = 4,8
LINES = ((24215,24217),(24239,24241),(24263,24265),(24287,24289),
         (24311,24313),(24337,24339),(24365,24367),(24399,24401),
         (24433,24435),(24457,),(24480,24482),(24506,24508))
POSITIONS = {
    **third.POSITIONS,
    **dict.fromkeys((99,100,101,102,104,105,107,250,251,255),revision.QUARTET),
    **dict.fromkeys((96,97),((6,8),(6,2),(0,4))),
    **dict.fromkeys((98,252),((4,4),(0,2),(0,8))),
    103:second.PAIR,106:second.TRIO,108:((4,7),(1,2)),253:((4,8),(0,1)),
}


class Script(third.Script):
    fourth = True

    def __init__(self):
        super().__init__()
        self.readings = {}
        self.windows = []

    def versions(self,name,fn):
        self.readings[name] = [fn(i) for i in range(8)]
        self.add(name,b"\x4e\xf0")

    def link_variants(self,lib):
        for key,variants in self.readings.items():
            body = b"\x4e\xf0"+pack("<8H",*(lib.intern(v) for v in variants))
            self.blocks[key] = lib.entries[self.labels[key]] = body


def fragments(s):
    v = s.vm
    for n,lines in enumerate(LINES,1):
        v.add(f"forest{n}",bytes((78,242,16*n))+say(*lines)+assign(16*n,VOICE,240)+END)
    # Leave space for the native FFFF and the live state at $73. The last
    # two five-cell strips share their first cells for action lookup only.
    s.aliases = {(ROOMS[18],(x,y)):(x,77) for x in (23,46) for y in range(78,82)}
    for key in ROOMS[16:20]:
        r = s.rooms[key]
        links = list(r.exits)
        for t in s.g[key].nav["triggers"]:
            if "exit" in t:
                continue
            xy = s.g[key].check(t["xy"])
            a,b = t["action"]
            require(a==12 and 54<=b<=65,"Unexpected forest fragment")
            code = bytes((13,v.ref(f"forest{b-53}")))
            if (key,xy) in s.aliases:
                require(s.actions[key,s.aliases[key,xy]]==code,"Changed strip")
                continue
            s.actions[key,xy] = code
            links.append((*xy,IDS[key],*xy))
        require(len(links)<=30,"Missing trigger terminator")
        r.exits = tuple(sorted(links,key=lambda p:(p[1],p[0])))


def woodland(s):
    v = s.vm
    key = ROOMS[20]
    marker = 3328+v.ref("woods")
    s.actor(key,(58,41),8,marker)
    require(len(s.actors[key])==99,"Woodland marker slot")
    s.actors[key].extend(bytes((30,1,1,64,8))+pack("<H",marker)+bytes((0,2)))
    for xy,label in (((58,41),"woods"),((58,8),"fourthSeal")):
        s.actions[key,s.g[key].check(xy)] = bytes((13,v.ref(label)))
    s.actions[FOREST,s.g[FOREST].check(allrooms.LEAVE[FOREST])] = bytes((13,1))
    childhood.cast(s,FOREST,((42,44),(42,56),(42,58),(28,20),(28,34)))
    member = interlude.member
    v.add("woods",v.test(DONE,"end",address=STATE)+v.test(PENDING,"shard",address=CLAIMS)+
          v.test(RETRY,"woodsAgain",address=CLAIMS)+member(v,"woodsHere")+v.jump("woodsAway"))
    v.add("woodsAgain",member(v,"woodsHere2")+v.jump("woodsAway2"))
    step = bytes((78,244,5))+walk(12,(3,64),(1,50))+turn(12,0)
    v.add("woodsHere",step+talk(12,22606,22609)+v.jump("meadow"))
    v.add("woodsHere2",step+talk(12,22730)+v.jump("meadow"))
    v.versions("woodsAway",lambda i:talk(0,22624,lead=i)+v.jump("meadow"))
    v.versions("woodsAway2",lambda i:talk(0,22742,lead=i)+v.jump("meadow"))
    v.add("meadow",b"\x4b\xff\x10\x01"+v.jump("flight"))
    # Keep the parents and the child within a single SFC camera. The offscreen
    # start of the Boy's 3d8 track is shortened to the visible lower edge.
    v.add("flight",pair(2,3,(192,0,0),(16,2,0),(48,2,2),(1,7,6))+wait(8)+
          talk(2,22775,22780)+talk(3,22785)+pair(2,3,(32,0,0),(1,5,5))+
          talk(2,22796)+talk(3,22811)+talk(2,22816)+wait(31)+turn(2,2)+talk(2,22824)+
          pair(2,3,(48,1,1),(1,6,6))+DIM+wait(30)+talk(255,22838)+LIGHT+
          show(4,True)+walk(4,(1,34))+turn(4,3)+wait(16)+DIM+talk(255,22854)+
          cue(169)+flash(2,True)+LIGHT+talk(1,22868,22870)+v.jump("choice20"))
    v.add("choice20",v.menu(("I can't turn a blind eye!","help"),("There's no point.","decline20")))
    v.add("decline20",talk(1,22895)+assign(RETRY,CLAIMS)+EXIT+END)
    v.add("help",talk(1,22921,22928)+walk(1,(0,38),(2,32),(0,34))+turn(1,2)+
          talk(1,22941)+wait(30)+talk(2,22946)+wait(15)+talk(1,22950)+talk(2,22958)+
          turn(2,1)+turn(3,1)+DIM+wait(30)+talk(255,22970)+cue(169)+flash(16)+wait(5)+
          flash(32,True)+talk(255,22984)+LIGHT+cue(71)+s.boss(180,"safe"))
    v.add("safe",show(5,False)+turn(2,3)+turn(3,3)+turn(1,2)+talk(2,23009)+
          walk(3,(1,36),(2,34))+talk(3,23017)+talk(1,23025)+turn(2,1)+turn(3,0)+
          talk(2,23031)+turn(2,3)+talk(2,23037)+talk(1,23042,23045)+talk(2,23053)+
          talk(1,23059)+talk(2,23068)+talk(1,23082)+talk(2,23091,23095,23101)+
          talk(3,23107)+wait(30)+turn(2,3)+turn(3,3)+talk(1,23115)+talk(3,23125)+
          wait(16)+talk(3,23133)+turn(3,1)+talk(3,23140)+turn(3,3)+talk(3,23147,23149)+
          pair(2,3,(16,1,1),(16,2,0),(30,2,2))+turn(1,3)+EXIT+v.jump("return20"))
    v.add("return20",assign(PENDING,CLAIMS)+member(v,"parents")+v.jump("shard"))
    v.add("parents",step+wait(16)+talk(12,23171)+walk(12,(2,62))+bytes((78,244,6))+v.jump("shard"))
    v.add("shard",b"\x40\x00\xf2\x42\x00"+v.jump("gotShard")+v.jump("storeShard")+v.jump("storeShard"))
    finish = assign(DONE,STATE)+assign(0,CLAIMS,PENDING)+assign(11,0xd018,255)+b"\x17\x2d"+END
    v.add("gotShard",dialogue.speech("You got a Deathshard!")+finish)
    v.add("storeShard",b"\x4e\xf1"+v.jump("holdShard")+dialogue.speech("Deathshard sent to storage.")+finish)
    v.add("holdShard",dialogue.speech("Bag and storage full. Make room and come back for the Deathshard.")+END)


def relays(v):
    v.blocks["reached"] = v.test(interlude.POINT3,"next16",address=interlude.RECORD)+assign(
        interlude.POINT3,interlude.RECORD)+say(20063)+v.jump("next16")
    v.add("next16",v.menu(("Keep going","onward"),("Return to entrance","lobby"),("Stay here","stay15")))
    v.add("onward",b"\x10\x04")
    v.blocks["resume3"] = b"\x10\x07"
    v.blocks["resume"] = v.test(POINT,"four",address=STATE)+v.blocks["resume"]
    v.add("four",say(19613)+v.menu(("Point 4","resume4"),("Point 3","resume3"),("Point 2","resume2"),
          ("Point 1","checkpoint"),("Start from beginning","first"),("Cancel","end"),
          opening=b"\x2a\x3c\x03\x01\x27"))
    v.add("resume4",b"\x10\x08")
    v.add("fourthSeal",v.test(DONE,"register",address=STATE)+
          v.test(RETRY,"stillWishing",address=CLAIMS)+v.jump("noWish"))
    v.versions("stillWishing",lambda i:say((22709,22695,22702,22716,22709,22681,22688,22681)[i])+END)
    v.versions("noWish",lambda i:say((22575,22551,22563,22587,22575,22527,22539,22527)[i])+END)
    v.add("register",v.test(POINT,"endTrial",address=STATE)+assign(POINT,STATE)+say(20087)+v.jump("endTrial"))
    v.add("endTrial",dialogue.speech("Point 4 reached. This trial ends here.")+
          v.menu(("Return to entrance","lobby"),("Stay on Floor 20","stay20")))
    v.add("stay20",b"\x10\x03")


class Chapter(third.Chapter):
    script = Script
    reserve = 6144
    compact_ids = (27,25,20,52,168)

    @staticmethod
    def placement(stock,n,ids):
        return revision.bounds(stock,n,ids,POSITIONS)

    @staticmethod
    def temple(g,scene):
        occlusion.fit(g,scene,{(x,y) for x in (7,8,18,19) for y in range(6,12)})

    def bind(self,grounds,rooms,routes,choices):
        log = []
        with dialogue.measured(log):
            result = super().bind(grounds,rooms,routes,choices)
        self.vm.windows = log
        # The left tower lacks a source mask. Borrow its twin's silhouette.
        for key in (allrooms.TEMPLE,allrooms.BRIDGE):
            g,scene = allrooms.stage(key)
            if key==allrooms.TEMPLE:
                mask = scene.reference[1]
                mask[48:96,56:72] = mask[48:96,144:160]
                self.temple(g,scene)
            else:
                # Walk out from beneath the cross span on the path to the rescue.
                scene.reference[1][344:408,232:280] = True
                occlusion.fit(g,scene)
            target = rooms[key]
            width = (scene.bounds[2]+1)*8
            require(np.array_equal(target.reference[0][:,:width],scene.reference[0][:,:width]),"Backdrop changed")
            target.bounds = scene.bounds
            target.layers,target.pages,target.reference,target.art = scene.layers,scene.pages,scene.reference,scene.art
        return result

    def memory(self):
        super().memory()
        for key in ROOMS[16:21]:
            for a in self.g[key].nav["actors"]:
                if a["event"] in encounters.FOURTH:
                    self.actor(key,a["xy"],a["picture"],a["event"],a["facing"]|4,
                               86+a["picture"],64|(16 if a["speed"] else 0))
        fragments(self)
        woodland(self)
        relays(self.vm)

    def options(self,cart):
        self.vm.names = [cart.stock[0x3d1480+i*8:0x3d1488+i*8].hex() for i in range(8)]
        return dict(**super().options(cart),ChapterFour=1,ForestCode=3328+self.vm.ref("woods"),
                    ShardCode=3328+self.vm.ref("storeShard"))

    def link(self,cart):
        super().link(cart)
        require(self.rooms[ROOMS[18]].layers[0].shape==(96,128),"Strip pitch")
        cart.hook(0x55e8,bytes.fromhex("b7192908"),
                  b"\x22"+pointer(self.symbols["StripFlag"]),"shared fragment terrain")
        cart.hook(0xea84,bytes.fromhex("a20000c220"),
                  b"\x22"+pointer(self.symbols["StripCell"])+b"\xea","shared fragment cell")

    def install(self,cart):
        return dict(**super().install(cart),ChapterFour=1)

    def prepare(self,cart,rooms):
        super().prepare(cart,rooms)
        jump = interlude.jump
        floor16 = jump(912,*self.g[ROOMS[16]].check((108,22)))
        cart.records[911] += floor16
        cart.records[896] += floor16+jump(916,62,21)
        rec = cart.records[916]
        require(rec[-15:-12]==jump(917,0,0)[:3] and rec[-9:-7]==pack("<H",922),"Point 4 transfers")
        cart.records[916] = rec[:-15]+jump(896,32,26)+jump(922,34,36)+rec[-5:]+jump(916,62,21)


class Staged(Chapter):
    """First 8H2e cartridge, retained for the two bell comparisons."""
    temple_stairs = walk(1,(2,28),(1,17),(2,19),(1,20),(2,16))

    @staticmethod
    def temple_tiles():
        # The actor paths extend past the walkable component used by fit().
        # Include each rim's outer columns, the finial and the stone plinth.
        bells = ((8,6),(19,6),(30,5),(8,18),(19,18))
        towers = {(x,y) for cx,top in bells for x in range(cx-2,cx+2)
                  for y in range(top,top+6)}
        # Two more finials intersect the stair descent and the child's run.
        return towers | {(x,y) for x in (28,29) for y in range(15,18)} | {(11,21),(11,22)}

    @classmethod
    def temple(cls,g,scene):
        from tools.field_maps import bounds
        # The fixed Temple shot spans [44,300). Reclaim the last four
        # offstage columns only in this cartridge's copy. Even at the far
        # camera clamp, keep a full tile beyond the right side of the view.
        require(scene.bounds==(0,0,51,34) and len(scene.layers)==1,"Temple geometry changed")
        scene.bounds = (0,0,47,34)
        edge = scene.bounds[2]+1
        require(bounds(scene.bounds)[3]+128+8<=edge*8 and not (g.grid[:,edge-3:]<30).any(),
                "Temple crop reaches playable ground")
        base, = scene.layers
        base[:,edge:] = base[-1,0]
        mask = scene.reference[1]
        mask[:,edge*8:] = False
        priority = cls.temple_tiles()
        occlusion.fit(g,scene,priority)
        require(not scene.art["mismatch"],"Temple foreground near walkable ground")
        diff = mask!=scene.reference[1]
        for x,y in priority:
            require(not diff[y*8:y*8+8,x*8:x*8+8].any(),f"Temple silhouette changed at {x},{y}")

    def options(self,cart):
        return dict(**super().options(cart),SceneDepth=1)


class Bells(Staged):
    def bind(self,grounds,rooms,routes,choices):
        result = super().bind(grounds,rooms,routes,choices)
        # The reduced backdrop lost both lower finials to grass, but their
        # silhouettes survived. Reuse the upper left bell's two transparent
        # BG1 tiles (including palette and flip bits). Leave BG2 alone.
        room = rooms[allrooms.TEMPLE]
        front = room.layers[0]
        for x in (7,18):
            front[18,x:x+2] = front[6,7:9]
        before,mask = room.reference
        image,high = occlusion.display(room)
        changed = np.any(image!=before,axis=2)
        require(np.array_equal(high,mask) and changed.sum()==36 and
                changed[146:152,62:66].sum()==changed[146:152,150:154].sum()==18,
                "Unexpected Temple finial coverage")
        room.reference = image,high
        return result


class Polished(Bells):
    temple_stairs = childhood.temple_descent()
