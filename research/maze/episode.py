"""Opt-in campaign link. Compile against the complete 27-map candidate."""
from pathlib import Path
from struct import pack, unpack_from
import re

from english.assembler import assemble
from english.presentation import tiles
from english.menus import cells
from research import require
from tools import field_maps
from . import allrooms,dialogue,encounters
from .atlas import pointer
from .ground import HUB,IDS

PLACE = 94
FLAGS = 0xf505
FRAG = 0xf507
REVEAL,SPHINX,INTRO,SEEN,VICTORY,RELAY = 1,2,4,8,16,32
END = b"\x2e"


def compile_core(**values):
    code,_,symbols = assemble(Path(__file__).with_suffix('.asm'),
                            [s for k,v in values.items() for s in ('-D',f'{k}={v}')])
    return code,{n:int(p,16) for p,n in re.findall(r'^00:([0-9A-Fa-f]+) (\w+)',symbols,re.M)}


def verify_flags(stock,second=False,third=False,fourth=False,summit=False,aftermath=False):
    _,records,missing = field_maps.scan(stock)
    idx = []
    for addr,r in records.items():
        if r['sections']&64:
            p = 0x380000+addr+r['sites'][0x3e85]
            i = p+3
            for _ in range(stock[p]):
                special = stock[i]&12==8
                idx.append(stock[i+2-int(special)])
                i += 5+special
            require(i==0x380000+addr+r['sites'][0x3ef9],"Chest stream alignment")
    if aftermath:
        require(not set(idx)&{132,133,134},"Mayor chest conflict")
    if summit:
        require(not set(idx)&{76,77},"Summit chest conflict")
    if fourth:
        require(not set(idx)&{10,11,92,93,94,95,185,186},"Fourth relay chest conflict")
    if third:
        require(not set(idx)&(set(range(153,160))|{205,206}),"Third relay chest conflict")
    if second:
        require(not set(idx)&(set(range(187,192))|set(range(229,232))),"Second relay chest conflict")
    require(len(set(idx))==len(idx)==211 and not set(idx)&(set(range(216,224))|set(range(236,240))),
            "Reserved episode bits used by treasure")


def assign(bits,address=FLAGS,clear=0):
    return pack('<BBHBB',0x4e,0xf8,address,255^clear,bits)


def say(*lines,lead=0):
    return dialogue.speech(" ".join(dialogue.variant(i,lead) for i in lines),lines)


def wait(n):
    return bytes((43,n))


def talk(actor,*lines,lead=0):
    return bytes((75,actor))+say(*lines,lead=lead)


def show(slot,visible):
    return assign(int(visible),0xd99a+64*slot,255)


def face(slot,direction):
    return assign(direction,0xd9a9+64*slot,255)


class Script:
    def __init__(self):
        self.labels = {"topics":0,"end":1}
        self.blocks = {"end":END}

    def ref(self,name):
        return self.labels.setdefault(name,len(self.labels))

    def jump(self,name):
        return bytes((0x4e,self.ref(name)))

    def test(self,mask,name,expect=None,address=FLAGS):
        return pack('<BBHBBB',0x4e,0xf7,address,mask,mask if expect is None else expect,self.ref(name))

    def add(self,key,code):
        require(key not in self.blocks and code,"Duplicate or empty block")
        self.ref(key)
        self.blocks[key] = code

    def menu(self,*rows,opening=b"\x28"):
        data = bytearray(opening+b'\x25')
        tail = bytearray()
        for i,(text,action) in enumerate(rows):
            if i:
                data.append(0x24)
            data.append(0x26)
            data.extend(dialogue.line(text))
            tail.extend(self.jump(action) if isinstance(action,str) else action.to_bytes(2,'big'))
        data.extend(b'\x27\x2a\x2f')
        return bytes(data+tail)

    def anna(self):
        rows = [("About yourself.",0x989),("The Abyss Gates.",0x98a),("Powerful spells.",0x99d),
                ("Fusion spells.",0x98c),("The Aurora.",0x986),("The dream serum.","offer"),("Leave.","end")]
        self.add("topics",self.menu(*rows,opening=b'\x2a\x3c\x03\x01\x27'))
        self.add("offer",say(19454)+self.menu(("Yes","legend"),("No","end")))
        self.add("legend",say(19471,19480)+assign(REVEAL)+END)

    def versions(self,name,fn):
        index = {}
        rows = bytearray([0x4e,0xf9])
        for i in range(8):
            body = fn(i)
            if body not in index:
                key = name+"_"+str(i)
                self.add(key,body)
                index[body] = key
            rows.append(self.ref(index[body]))
        self.add(name,bytes(rows))

    def write(self,cart):
        require(len(self.labels)<=240 and self.labels.keys()==self.blocks.keys(),
                "Missing or excess scripts "+str(self.labels.keys()-self.blocks.keys()))
        unique = {}
        rows = bytearray()
        self.addresses = {}
        for key in self.labels:
            data = self.blocks[key]
            if data not in unique:
                unique[data] = cart.put(data,"dialogue")
            p = unique[data]
            self.addresses[key] = p
            rows.extend(pointer(p)+pack('<H', (p&65535)+len(data))+bytes(3))
        return dict(Directory=cart.put(rows,"event index"),ScriptCount=len(self.labels))


def regions(cart):
    stock = cart.stock
    points = bytearray(54)
    starts = {}
    for i in range(27):
        old, = unpack_from('<H',stock,0x390040+2*i)
        if old not in starts:
            starts[old] = len(points)
            p = 0x390000+old
            e = p+1
            while stock[e]!=255:
                e += 12
            points.extend(stock[p:e])
            if i==6:
                require(e==0x3994be,"Wrong Pidona region")
                marker = len(points)
                # Use existing unlocked world page bit, English label 90,
                # and 0E transfer. Preserve every old request ordinal.
                points.extend(bytes([3,90,14,0,0x44,0x80,0x68,0x28,0,0,16,16]))
            points.append(255)
        points[2*i:2*i+2] = pack('<H',starts[old])
    loc = cart.put(points,"region points")
    count = 0
    for pos in range(0x338a9,0x339d1):
        old = stock[pos:pos+4]
        if old[0]==0xbf and old[2:]==b'\x00\xf9' and pos!=0x338bc:
            off = 0 if pos==0x338a9 else old[1]
            require(off<=11,"Region field")
            cart.hook(pos,old,b'\xbf'+pointer(loc+off),"region lookup")
            count += 1
    require(count==16,f"Unexpected region reader count {count}")
    for i in range(90):
        off,n = unpack_from("<HB",stock,0x790400+4*i)
        require(off+64*n<=0x8000 or off>=0x8400,"Map label alias")
    caption = tiles(dialogue.font(),"Phantom Maze")
    landing = cart.put(bytes((1,128,3,32,60)),"arrival")
    return dict(Regions=loc,NewPoint=marker,LabelTiles=len(caption)//64,
                LabelData=cart.put(caption,"region name"),LandingLo=landing&65535,LandingBank=landing>>16)


class Episode:
    script = Script
    placement = None

    def options(self,cart):
        return {}

    def __init__(self,tables=None):
        self.tables = tables

    def actor(self,key,xy,picture,event,pose=64,sequence=2,state=0):
        x,y = self.g[key].check(xy)
        self.actors.setdefault(key,bytearray()).extend(
            bytes((30,x,y,pose,picture,event&255,event>>8,state,sequence)))

    def bind(self,grounds,rooms,routes,choices):
        self.vm = self.script()
        self.vm.anna()
        self.g = grounds
        self.rooms = rooms
        self.actions = {}
        self.actions[HUB,(32,61)] = b'\x16\x2a'
        self.actors = {}
        v = self.vm
        self.actor(HUB,(32,29),89,0xd00+v.ref("sphinx"))
        v.add("sphinx",v.test(SPHINX,"end")+say(19547)+v.menu(("I do!","accept"),("I don't.","decline")))
        v.add("decline",say(19580)+END)
        v.add("accept",say(19587)+self.boss(176,"guardian"))
        # Keep a private transfer descriptor for the return from Sphinx
        # and for resuming the first relay. Neither implies a new exit.
        self.actions[HUB,(32,23)] = bytes([13,v.ref("warp")])
        v.add("warp",v.test(SPHINX,"start")+v.jump("sphinx"))
        v.add("start",v.test(RELAY,"resume")+v.jump("first"))
        v.add("guardian",assign(SPHINX)+b"\x10\x02")
        v.add("first",b"\x10\x00"+v.test(INTRO,"end")+v.jump("arrival"))
        v.versions("arrival",lambda i:say(19706,lead=i)+assign(INTRO)+END)
        v.add("resume",say(19613)+v.menu(("Point 1","checkpoint"),("Start from beginning","first"),("Cancel","end")))
        v.add("checkpoint",b"\x10\x03")
        self.fragments()
        self.memory()
        for key in allrooms.ROOMS[1:6]:
            for a in self.g[key].nav['actors']:
                if a['event'] in encounters.SCRIPTS:
                    # Use each symbol's usual SFC movement family.
                    self.actor(key,a["xy"],a['picture'],a['event'],a['facing']|4,
                               86+a['picture'],64|(16 if a['speed'] else 0))
        self.actor(allrooms.ROOMS[5],(37,44),6,self.memory_code)
        require(len(self.actors[allrooms.ROOMS[5]])==99,"Memory must be slot eleven")
        return [v for v in choices if (v.room,v.cell) not in self.actions]

    def fragments(self):
        v = self.vm
        sets = [(23407,23409,23416),(23467,23469),(23489,23491),(23511,23513),
                (23533,23535),(23551,23553),(23578,23580),(23600,23602),
                (23618,23620),(23640,23642),(23662,23664),(23684,23686,23689)]
        for i,lines in enumerate(sets,1):
            key = f"voice{i}"
            v.add(key,pack("<BBHBBB",0x4e,0xfd,FRAG,240,16*i,v.ref(key+"a"))+END)
            v.add(key+"a",say(*lines)+assign(i*16,FRAG,240)+END)
        for key in allrooms.ROOMS[1:5]:
            links = list(self.rooms[key].exits)
            for t in self.g[key].nav['triggers']:
                if 'exit' in t:
                    continue
                xy = self.g[key].check(t['xy'])
                a,b = t["action"]
                require(a==12 and (b==12 or 19<=b<=29),"Unknown fragment")
                i = 1 if b==12 else b-17
                self.actions[key,xy] = bytes((13,v.ref(f'voice{i}')))
                links.append((*xy,IDS[key],*xy))
            self.rooms[key].exits = tuple(sorted(links,key=lambda t:(t[1],t[0])))

    def memory(self):
        key = allrooms.ROOMS[5]
        v = self.vm
        self.actions[key,self.g[key].check((37,44))] = bytes([13,v.ref("wish")])
        self.memory_code = 0xd00+v.ref("wish")
        self.actions[key,self.g[key].check((37,8))] = bytes([13,v.ref("gate")])
        v.add("gate",v.test(VICTORY,"relay")+v.jump("silent"))
        v.versions("silent",lambda i:say(19864,lead=i)+END)
        v.add("relay",v.test(RELAY,"return")+assign(RELAY)+say(19844)+v.jump("return"))
        v.add("return",v.menu(("Return to entrance","lobby"),("Stay here","end")))
        v.add("lobby",b"\x10\x00")
        # The revised source jumps over the obsolete "must have Khalid"
        # responses. Flag 52 is C for hero, A for active, 0..9/F absent.
        v.add("wish",v.test(VICTORY,"end")+v.test(64,"grant")+v.test(SEEN,"retry")+
              v.test(240,"lead",192,0xf484)+v.test(240,"member",160,0xf484)+v.jump("away"))
        v.add("retry",v.test(240,"lead2",192,0xf484)+v.test(240,"member2",160,0xf484)+v.jump("away2"))
        v.add("lead",talk(0,20361)+v.jump("enter"))
        v.add("lead2",talk(0,20436)+v.jump("enter"))
        v.versions("away",lambda i:talk(0,20381,lead=i)+v.jump("enter"))
        v.versions("away2",lambda i:talk(0,20449,lead=i)+v.jump("enter"))
        v.add("member",talk(255,20361)+v.jump("enter"))
        v.add("member2",talk(255,20482)+v.jump("enter"))
        v.add("enter",b"\x4b\xff\x10\x01"+v.jump("scene"))
        self.courtyard()
        v.add("grant",b'\x40\x00\xf6\x42\x00'+v.jump("item")+v.jump("store")+v.jump("store"))
        remove = assign(11,0xd018,255)+b"\x17\x2d"+END
        v.add("item",assign(VICTORY,clear=64)+talk(0,20801)+remove)
        # F6 stacks to nine in the warehouse. At capacity hold one
        # unclaimed prize, never wrap or ask for a second victory.
        v.add("store",b"\x4e\xfc"+v.jump("full")+assign(VICTORY,clear=64)+talk(0,20860)+
              dialogue.speech("Sent to storage.")+remove)
        v.add("full",dialogue.speech("Bag and storage full. Make room and come back for the necklace.")+END)
        self.actions[allrooms.COURT,allrooms.LEAVE[allrooms.COURT]] = bytes([13,v.ref("end")])

    def courtyard(self):
        v = self.vm
        # Native scene coordinates include the eight-row origin adjustment.
        # The two groups approach from just outside the camera, then take
        # the six blocking marks of 3af..3b4. Keep slot seven hidden.
        key = allrooms.COURT
        cast = self.g[key].nav["actors"]
        for i,(a,(x,y)) in enumerate(zip(cast,((16,51),(14,51),(12,51),(24,51),
                                               (24,53),(24,49),(24,51))),1):
            self.actor(key,(x,y),a['picture'],0,192 if i<4 else 128)
        opening = show(0,False)+show(7,False)+bytes((0x4e,0xfa,0))
        if not getattr(v,"smooth",False):
            for frame in range(1,49):
                opening += bytes((0x2b,1,0x4e,0xfa,frame))
        opening += wait(8)
        if getattr(v,"third",False):
            from . import staging
            staging.courtyard(self,opening)
        else:
            v.add("scene",opening+talk(1,20510)+face(1,2)+wait(6)+talk(1,20520)+talk(3,20526,20529)+
                  talk(1,20540)+talk(3,20546)+talk(1,20549)+talk(2,20558)+talk(3,20566)+
                  talk(2,20572)+wait(8)+talk(1,20589)+
                  v.menu(("I'll protect her!","protect"),("I can't do it.","refuse")))
            v.add("refuse",talk(1,20612)+talk(2,20622,20624)+talk(1,20634,20636)+
                  assign(SEEN)+show(0,True)+b"\x4b\xff\x10\x00"+END)
            fade = b""
            for on,n in ((False,5),(True,4),(False,3),(True,2),(False,5)):
                fade += b"".join(show(i,on) for i in (3,4,5,6))+show(7,not on)+wait(n)
            v.add("protect",talk(1,20656)+talk(2,20663)+talk(255,20673)+face(1,3)+
                  fade+talk(7,20690)+self.boss(177,"princess"))
            v.add("princess",show(7,False)+face(1,2)+talk(2,20713)+talk(1,20720)+
                  talk(2,20723)+talk(2,20735)+show(2,False)+wait(8)+talk(1,20753)+
                  show(0,True)+b"\x4b\xff\x10\x00"+v.jump("prize"))
        v.add("prize",assign(SEEN|64)+v.test(240,"oath",192,0xf484)+
              v.test(240,"oath2",160,0xf484)+v.jump("grant"))
        v.add("oath",talk(0,20771,20783)+v.jump("grant"))
        v.add("oath2",talk(255,20830,20840)+v.jump("grant"))

    def boss(self,number,win):
        return (assign(17,0xf4a2,255)+bytes((25,number))+
                bytes.fromhex("0b420b413372124f0b4f4f4f064f3a4f0c320d")+bytes([self.vm.ref(win)]))

    def prepare(self,cart,rooms):
        for (key,xy),action in self.actions.items():
            r = rooms[key]
            slot, = (i for i,e in enumerate(r.exits) if e[:2]==xy)
            rec = bytearray(cart.records[r.number])
            p = len(rec)-7*len(r.exits)-1+2*slot
            require(rec[p:p+2]==bytes([16,slot]) and len(action)==2,"Action index")
            rec[p:p+2] = action
            cart.records[r.number] = bytes(rec)

        here = allrooms.ROOMS[5]
        hub = cart.records[IDS[HUB]]
        lobby = bytes([1,128,3,32,26])
        saved = bytes([1,133,3,*self.g[here].check((37,9))])
        cart.records[IDS[HUB]] = hub+lobby+saved
        row = bytearray(cart.records[IDS[here]])
        require(row[-16]==255 and row[-9:-7]==bytes([150,3]),"Memory target shifted")
        row[-15:-10] = lobby
        row[-7:-5] = bytes((18,48))
        cart.records[IDS[here]] = bytes(row)
        stage = IDS[allrooms.COURT]
        cart.records[stage] = cart.records[stage][:-5]+bytes([1,133,3,*self.g[here].check((37,43))])
        for key,rows in self.actors.items():
            n = rooms[key].number
            rec = bytearray(cart.records[n])
            place = 1+3*(2+(1 if rec[0]&64 else 0))+7
            require(rec[place]==80,"Unexpected descriptor")
            rec[place] = PLACE
            pos = field_maps.Reader(rec).record()['sites'][0x3ddc]
            rec[pos-2] |= 32
            rec[pos-1] |= 129
            rec[pos:pos] = bytes([15])
            rec[pos:pos] = rows+bytes([255])
            require(len(field_maps.Reader(rec).record()['actors'])*9==len(rows),"Invalid actors")
            cart.records[n] = bytes(rec)

    def install(self,cart):
        flags = {k:getattr(self.vm,k,False) for k in ("second","third","fourth","summit")}
        verify_flags(cart.stock,aftermath=getattr(self,"aftermath",False),**flags)
        args = regions(cart)
        args.update(encounters.install(cart,self.tables,self.placement,**flags))
        args.update(self.options(cart))
        args.update(MemoryCode=self.memory_code,EnterCode=0xd00+self.vm.labels['enter'],
                    PlaceArt=cart.put(bytes(cells(dialogue.font(),"Phantom Maze",10)),"place name"))
        args.update(self.vm.write(cart))
        code,symbols = compile_core(**args)
        p = cart.put(code,"episode interpreter")
        self.symbols = {k:p+v for k,v in symbols.items()}
        return dict(WorldEntry=self.symbols["Arrival"])

    def link(self,cart):
        cart.hook(0x20727,bytes.fromhex("ad0613c220"),bytes([34])+pointer(self.symbols['Lookup'])+bytes([96]),"encounter bank")
        for p,old,key,longcall in [
            (0xc347,"22002cff","Stage",True),
            (0x529ee,"220060e2","Place",True),
            (0x4a79,"a58ed01f","Spawn",False),
            (0x21389,"a9fe85b2","GroupData",True),
            (0x2057d,"a9fe85ac","Profile",True),
            (0x1b4c,"c220a58d","Select",False),
            (0x2254,"c220e678","Dispatch",False),
            (0x3a5b10,"a57ac97e","Glyph",False),
            (0x338bc,"bf0000f9","Region",True),
            (0x33eb7,"22000679","MapCaption",True),
            (0x33ec3,"22000779","MapTile",True)]:
            cart.hook(p,bytes.fromhex(old),bytes([0x22 if longcall else 0x5c])+pointer(self.symbols[key]),key)
        cart.hook(0xb085,b'\xb3\xb1\xb3\xb1',b'\x77\x3c\x77\x3c',"story and world actions")
