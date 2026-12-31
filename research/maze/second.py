"""Second relay, private only. Independent of the first chapter comparison image."""
from struct import pack
from research import require
from tools import field_maps
from . import allrooms, dialogue, encounters, ground, library, revision
from .atlas import pointer
from .episode import END, assign, face, say, show, talk, wait
from .ground import ROOMS, IDS

DOORS = (1,2,3,4,6,7,8,9)
POINT2 = 128
FAMILY = 0xf506
REFUSED, CLAIM, DONE = 32,64,128
VOICE = 0xf501
DINING = allrooms.DINING
PAIR = ((2,7),(2,1))
TRIO = ((4,5),(0,2),(0,8))
POSITIONS = {
    **revision.ORIGINS,
    **dict.fromkeys([163,164,168,172,184,185,186],revision.QUARTET),
    165: ((6,7),(6,2),(0,2),(0,8)),
    166: TRIO, 167: PAIR, 169: TRIO, 170: PAIR, 171: PAIR,
    173: ((5,7),(5,1),(0,1),(0,6)),174: TRIO,
    175: ((2,9),(2,1),(2,5)),183: TRIO,187: TRIO,
}


class Script(library.Paged):
    fixed_patrols = smooth = second = True


class Chapter(revision.Chapter):
    script = Script

    @staticmethod
    def placement(stock,n,ids):
        return revision.bounds(stock,n,ids,POSITIONS)

    def bind(self,grounds,rooms,routes,choices):
        choices = super().bind(grounds,rooms,routes,choices)
        blanks = set()
        for floor in DOORS+((11,12,13,14) if getattr(self.vm,"third",False) else ())+((16,17,18,19) if getattr(self.vm,"fourth",False) else ()):
            key = ROOMS[floor]
            g,r = grounds[key],rooms[key]
            xy, = (e['source_cells'][0] for e in g.nav['exits'] if e['mode']==0)
            x,y = g.check(xy)
            r.layers[0][y-4:y+1,x-1:x+2] &= 0xdfff
            r.reference[1][8*(y-4):8*(y+1),8*(x-1):8*(x+2)] = False
            blanks.add(int(r.layers[0][0,0]))
        self.blank, = blanks
        return choices

    def options(self,cart):
        return dict(**super().options(cart),ChapterTwo=1,DoorVoid=self.blank,
                    FamilyCode=0xd00+self.vm.labels['family'],MealCode=0xd00+self.vm.labels['meal'])

    def install(self,cart):
        return dict(**super().install(cart),ChapterTwo=1)

    def link(self,cart):
        super().link(cart)
        require(cart.stock[0x3f191a]==0x60,"Native RTS moved")
        cart.hook(0x3f1a8c,bytes.fromhex("48add9d2"),b"\x5c"+pointer(self.symbols["Door"]),"open door")

    def prepare(self,cart,rooms):
        super().prepare(cart,rooms)
        for floor in DOORS+((11,12,13,14) if getattr(self.vm,"third",False) else ())+((16,17,18,19) if getattr(self.vm,"fourth",False) else ()):
            n = IDS[ROOMS[floor]]
            rec = bytearray(cart.records[n])
            sites = field_maps.Reader(rec).record()['sites']
            rec[sites[0x3d3c]+6] |= 8
            pos = sites[0x447e]
            rec[pos:pos] = bytes((0xde,0x53,0x53))
            field_maps.Reader(rec).record()
            cart.records[n] = bytes(rec)

        # Explicit transfer ordinals. The last playable seal can only return
        # to the entrance. There is no forward descriptor to Floor 11.
        def landing(i,xy):
            key = ROOMS[i]
            return pack("<BHBB",1,IDS[key],*self.g[key].check(xy))
        onward = landing(6,(9,69))
        cart.records[896] = cart.records[896][:-5]+onward+landing(10,(44,13))
        cart.records[901] += onward
        last = cart.records[906]
        require(last[-15:-12]==bytes((1,139,3)) and last[-9:-7]==bytes((151,3)),
                "Second relay descriptor order")
        cart.records[906] = last[:-15]+landing(0,(32,26))+landing(23,(17,19))+last[-5:]+landing(10,(44,13))

    def memory(self):
        super().memory()
        self.echoes()
        v = self.vm
        for key in ROOMS[6:11]:
            for a in self.g[key].nav["actors"]:
                if a["event"] in encounters.SECOND:
                    self.actor(key,a["xy"],a["picture"],a["event"],a["facing"]|4,
                               86+a["picture"],64|(16 if a["speed"] else 0))
        self.actor(ROOMS[10],(44,45),18,0xd00+v.ref("family"))
        require(len(self.actors[ROOMS[10]])==7*9,"Family slot")
        for xy,key in (((44,45),"family"),((44,8),"seal")):
            self.actions[ROOMS[10],self.g[ROOMS[10]].check(xy)] = bytes((13,v.ref(key)))
        self.actions[DINING,allrooms.LEAVE[DINING]] = bytes((13,v.ref("end")))
        self.relays()
        self.family()

    def echoes(self):
        v = self.vm
        lines = ((23704,23706),(23725,23727),(23746,23748),(23767,23769),
                 (23788,),(23808,),(23828,23830),(23849,23851),(23870,23872),
                 (23891,23893),(23912,23914),(23933,23935))
        for i,ids in enumerate(lines,1):
            label = f"echo{i}"
            v.add(label,pack("<BBHBBB",0x4e,0xfd,VOICE,240,16*i,v.ref(label+"a"))+END)
            v.add(label+"a",say(*ids)+assign(16*i,VOICE,240)+END)
        for key in ROOMS[6:10]:
            r = self.rooms[key]
            links = list(r.exits)
            for t in self.g[key].nav["triggers"]:
                if "exit" in t:
                    continue
                xy = self.g[key].check(t["xy"])
                a,b = t["action"]
                require(a==12 and 30<=b<=41,"Unexpected memory trigger")
                self.actions[key,xy] = bytes((13,v.ref(f"echo{b-29}")))
                links.append((*xy,IDS[key],*xy))
            r.exits = tuple(sorted(links,key=lambda t:(t[1],t[0])))

    def relays(self):
        v = self.vm
        v.blocks["return"] = v.menu(("Keep going","checkpoint"),("Return to entrance","lobby"),
                                    ("Stay here","end"))
        v.blocks["checkpoint"] += v.test(8,"end",address=VOICE)+assign(8,VOICE)+END
        v.blocks["resume"] = v.test(POINT2,"both")+v.blocks["resume"]
        v.add("both",say(19613)+v.menu(("Point 2","resume2"),("Point 1","checkpoint"),
                                      ("Start from beginning","first"),("Cancel","end")))
        v.add("resume2",b"\x10\x04")
        v.add("seal",v.test(DONE,"cleared",address=FAMILY)+v.jump("silent"))
        v.add("cleared",assign(POINT2)+pack("<BBHBBB",0x4e,0xfd,0xf4b0,240,80,v.ref("closed"))+
              say(19927)+dialogue.speech("Point 2 reached. This trial ends here.")+v.jump("back"))
        v.versions("closed",lambda i:say(19966,19968,lead=i)+v.jump("back"))
        v.add("back",v.menu(("Return to entrance","lobby"),("Stay on Floor 10","stepback")))
        v.add("stepback",b"\x10\x03")

    def family(self):
        v = self.vm
        def member(key):
            return bytes((0x4e,0xf5,v.ref(key)))
        v.add("family",v.test(DONE,"end",address=FAMILY)+v.test(CLAIM,"ring",address=FAMILY)+
              v.test(REFUSED,"again",address=FAMILY)+member("present")+v.jump("absent"))
        v.add("again",member("present2")+v.jump("absent2"))
        v.add("present",talk(255,21063,21071)+v.jump("meal"))
        v.add("present2",talk(255,21193)+v.jump("meal"))
        v.versions("absent",lambda i:talk(0,21083,lead=i)+v.jump("meal"))
        v.versions("absent2",lambda i:talk(0,21205,lead=i)+v.jump("meal"))
        v.add("meal",b"\x4b\xff\x10\x01"+v.jump("dinner"))
        self.dinner()
        v.add("home",assign(REFUSED|CLAIM,FAMILY)+member("regret")+v.jump("ring"))
        v.add("regret",talk(255,21711,21720,21723)+v.jump("ring"))
        v.add("ring",b"\x40\x00\xf7\x42\x00"+v.jump("bag")+v.jump("vault")+v.jump("vault"))
        remove = assign(7,0xd018,255)+b"\x17\x2d"+END
        grant = assign(DONE,FAMILY,CLAIM)
        v.add("bag",grant+dialogue.speech("You got the Mage Ring!")+remove)
        v.add("vault",b"\x4e\xf6"+v.jump("later")+grant+
              dialogue.speech("Mage Ring sent to storage.")+remove)
        v.add("later",dialogue.speech("Bag and storage full. Make room and come back for the Mage Ring.")+END)

    def dinner(self):
        v = self.vm
        for a in self.g[DINING].nav["actors"]:
            self.actor(DINING,a["xy"],a["picture"],0,192)
        if getattr(v,"third",False):
            from . import staging
            return staging.dinner(self)
        def walk(slot,*legs):
            return b"".join(pack("<BBHBH",0x4e,0xfe,slot*64,d,t*8) for d,t in legs)
        def speak(*lines):
            return b"".join(talk(slot,*ids) for slot,*ids in lines)
        leave = b"\x4b\xff\x10\x00"
        v.add("dinner",walk(1,(3,24))+face(1,1)+talk(1,21240)+walk(1,(1,24),(2,20))+
              face(1,0)+talk(1,21249)+talk(1,21254,21273)+talk(1,21285,21292)+show(1,False)+
              show(2,True)+walk(2,(3,24),(1,16),(2,20))+face(2,3)+show(3,True)+
              walk(3,(3,24),(1,16),(2,22))+v.jump("siblings"))
        v.add("siblings",speak((3,21304),(2,21308),(3,21313),(2,21322),(3,21329),(2,21336),
              (3,21348),(2,21355),(3,21367),(2,21376),(3,21382),(2,21389))+
              walk(3,(1,19))+wait(8)+walk(3,(0,16))+face(3,2)+talk(2,21402)+
              talk(255,21414)+v.menu(("Talk.","confront"),("Run away.","run")))
        v.add("run",talk(255,21441)+assign(REFUSED,FAMILY)+leave+END)
        v.add("confront",show(1,True)+talk(1,21467)+talk(2,21474)+face(2,1)+face(3,1)+
              walk(1,(3,24),(0,20))+talk(2,21485)+talk(1,21498)+show(4,True)+
              talk(4,21504)+walk(4,(3,24),(1,16))+face(4,2)+face(2,3)+talk(2,21512,21524)+
              talk(1,21530)+talk(255,21540)+show(2,False)+show(3,False)+show(4,False)+
              wait(6)+show(5,True)+talk(5,21555)+self.boss(178,"truth"))
        restore = b"".join(show(i,True)+assign(128,0xd9a7+64*i) for i in (2,3,4))
        v.add("truth",show(5,False)+restore+
              speak((1,21580),(1,21587),(4,21592,21597),(2,21605,21607),(3,21614),(2,21623),
                    (1,21631),(2,21639),(1,21645),(2,21652),(4,21659))+
              walk(3,(3,24),(0,12),(2,20))+show(3,False)+walk(2,(3,24),(0,12),(2,20))+show(2,False)+
              face(4,1)+talk(4,21676)+leave+v.jump("home"))
