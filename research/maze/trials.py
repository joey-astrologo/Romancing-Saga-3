"""8G2 campaign acceptance. Cold slot reads, real controller inputs, fresh media."""
from dataclasses import replace
from struct import unpack_from

from enhanced.tests import retro
from enhanced.tests.boards import save_keys
from research import require
from . import allrooms,compatibility,field,ground,route_test,starts
from .field import media,probe

TOPICS = "930a 1150a"
OFFER = TOPICS+" 1310up 1360up 1420a"
YES = OFFER+" 1600:2320:65a"
TRAVEL = "910down 1200:1238:1up 1270:1279:1right 1450a"
CHALLENGE = "920a 1060:1950:55a 1960:7470:7a"
WISH = "920a 1060:2890:60a 3000:9360:7a"
CROSSING = "910up 1280:1312:1up"
DECLINE = "920a 1060:2220:60a 2280down 2340a 2400:2620:60a"


def buttons(steps,slot=0,save=None):
    keys = media.load_keys(slot)
    for instr in steps.split():
        at = instr.rstrip('abcdefghijklmnopqrstuvwxyz')
        k = instr[len(at):]
        times = tuple(int(v) for v in at.split(':'))
        for t in (times if len(times)==1 else range(*times)):
            keys.update(dict.fromkeys(range(t,t+3),k))
    if save:
        require(slot==0,"Only write to a fresh second slot")
        keys.update({t-890+save:v for t,v in save_keys(0,1).items() if t>=890})
    return keys


def word(w,p):
    return unpack_from('<H',w,p)[0]


def state(w):
    return [*compatibility.status(w),word(w,0xd51b),w[0xf505],w[0xf507]>>4,
            word(w,0x2000),word(w,0x2014),necklaces(w),w[0xf460]]


def necklaces(w):
    return sum(w[i+1] for i in range(0xf32a,0xf36a,2) if w[i]==246)


def expect(w,n,f,x=None,y=None,*,busy=0):
    require(word(w,0xd0a7)==n and w[0xf505]==f and w[0x76]==busy and
            w[0x1300:0x1303]==bytes.fromhex("b100ff") and
            (x is None or (word(w,0xd9aa),word(w,0xd9ac))==(8*x,8*y)),
            f"Expected {n} {x} {y} progress {f} active {busy}, got {state(w)}")


def symbol(julian,room,actor):
    """Put a stationary copy of one encounter just north of the landing."""
    x,y = room.check(ground.STARTS[room.name])
    fixture = starts.Start(ground.IDS[room.name],x,y,7,actor=(1,x,y-1,actor["event"],actor["picture"]))
    src = starts.seed(julian,fixture)
    old = media.page(src,0)
    b = bytearray(media.inspect(old,0))
    b[starts.ACTORS+24+9] = 0x41
    return media.replace(src,0,media.packet(old,body=b))


class Trial:
    def __init__(self,ext,julian,vm):
        self.ext,self.julian,self.vm = ext,julian,vm
        self.starts = starts.cases(vm)
        self.runs = {}
        self.saves = {}

    def play(self,key,start,steps,times,*,slot=0,save=None):
        if isinstance(start,str):
            start = self.starts[start]
        seed = start if isinstance(start,bytes) else starts.seed(self.julian,start)
        keys = buttons(steps,slot,save)
        result = retro.play(max(times),keys,times,seed=seed,raw=self.ext.raw)
        out = result['save']
        if save:
            page = media.only(seed,out,1)
            media.inspect(page,1)
            require(media.select(out)[1]==page,"Uncommitted slot")
            self.saves[key] = out
        else:
            require(seed==out,"Unexpected SRAM write "+key)
        ram = result['ram']
        self.runs[key] = dict(rom=result['rom'],core=result['binary'],tape=result['request'],
                    seed=probe.sha(seed),result=probe.sha(out),
                    states={t:state(w) for t,w in ram.items()})
        return ram

    def block(self,w,key):
        require(word(w,0xd51b)==0xd00+self.vm.labels[key],f"Expected {key}, got {state(w)}")

    def anna(self):
        # Even after the dream, the earlier three-topic conversation stays
        # in force until the original Anna event permits the full list.
        src = starts.seed(self.julian,self.starts['anna'])
        page = media.page(src,0)
        b = bytearray(media.inspect(page,0))
        b[0x24b] &= ~64
        before = media.replace(src,0,media.packet(page,0,body=b))
        w = self.play("anna-restricted",before,TOPICS,[1340])[1340]
        require(word(w,0xd51b)==0x984 and w[0xd3c1]==3 and not w[0xf505],"Early Anna override")
        for i in (12,13,14,15):
            r = self.play(f"muse-{i}",replace(self.starts["anna"],muse=i),TOPICS,[1340])
            w = r[1340]
            expect(w,144,0,busy=1)
            require(word(w,0xd51b)==(0x985 if i==12 else 0xd00),"Muse boundary")
        w = self.play("anna-no","anna",OFFER+" 1600a 1680down 1760a",[1890])[1890]
        expect(w,144,0)
        self.block(w,"end")
        w = self.play("original-topic","anna",TOPICS+" 1380a",[1470])[1470]
        require(word(w,0xd51b)==0x989 and w[0xf505]==0,"Original topics")
        r = self.play("discovery","anna",YES,[1450,2010,2360,3100],save=2380)
        self.block(r[1450],"offer")
        self.block(r[2010],"legend")
        require(not r[2010][0xf505],"Premature discovery")
        expect(r[2360],144,1)
        self.reload("discovery",144,1,(43,23))
        again = replace(self.starts['anna'],flags=63,voices=12)
        w = self.play("anna-repeat",again,YES,[2360])[2360]
        expect(w,144,63)
        require(w[0xf507]>>4==12,"Repeat discovery lost progress")

    def reload(self,key,n,f,xy):
        w = self.play(key+"-reload",self.saves[key],"",[900],slot=1)[900]
        expect(w,n,f,*xy)
        require(w[0x1f80]==1,"Wrong Continue slot")
        return w

    def world(self):
        if getattr(self.vm,"fixed_patrols",False):
            # Talk to the actual 01 guardian without leaving for the world map.
            direct = self.play("guardian-01","map","930:1250:1up 1310a",[900,1440])
            w = direct[900]
            expect(w,896,1,32,60)
            require(w[0xd9da] and (word(w,0xd9ea),word(w,0xd9ec))==(256,232),
                    "Missing starter guardian")
            self.block(direct[1440],"sphinx")
        for i in (0,1,3):
            r = self.play(f"world-{i}",replace(self.starts["map"],flags=i),
                          TRAVEL+" 1840:2150:1up 2200a",[1300,1760,2350])
            marker = 0x16a65+12*11
            active = r[1300][marker:marker+8]==bytes((104,40,32,32,1,90,14,0))
            require(active==bool(i),"Discovery gate")
            if i:
                expect(r[1760],896,i,32,60)
                require(r[1760][0xd9da]==(i==1),"Guardian respawn")
                if i==1:
                    self.block(r[2350],"sphinx")
            else:
                require(compatibility.status(r[1760])[0]==0xc33586,"Hidden destination")

    def sphinx(self):
        r = self.play("sphinx-no","sphinx","920a 1060:1250:55a 1380down 1440a 1600a",[1520,1900])
        self.block(r[1520],"decline")
        expect(r[1900],896,1)
        w = self.play("guarded",starts.Start(896,32,24,1),"910up",[1050])[1050]
        self.block(w,"sphinx")
        r = self.play("sphinx","sphinx",CHALLENGE+" 7500:7537:1up 7810:8150:50a",[1550,5700,7150,8180])
        self.boss(r[1550],252,7200)
        expect(r[7150],896,3,32,26)
        require(not r[7150][0xd9da] and not r[7150][0xf4a2],"Guardian or restriction still present")
        expect(r[8180],897,7,30,77)
        r = self.play("sphinx-loss","loss","920a 1060:1950:55a 1960:17800:7a",[1550,7440,8050])
        self.boss(r[1550],252,7200)
        require(word(r[7440],0xd0a7)==0 and r[8050][0xf505]==1,"Loss awarded entrance")

    @staticmethod
    def boss(w,enemy,hp):
        require(word(w,0x2000)==0x8000+enemy and word(w,0x2014)==hp and
                w[0xf4a2]&17==17,f"Boss or restriction missing {state(w)}")

    def rooms(self,g,r):
        w = self.play("first","floor1","910up 1250:1800:60a",[1150,1530])
        self.block(w[1150],"arrival_0")
        expect(w[1530],897,7,30,77)
        if getattr(self.vm,"fixed_patrols",False):
            # The landing is now safe. Step onto a route, defeat its first
            # occupant and check the surviving symbols after returning.
            w = self.play("contact","encounter",CROSSING+" 2120:4750:7a",[1200,2850,4800])
            expect(w[1200],897,7,30,77)
            battle = w[2850]
            expect(w[4800],897,7,30,72)
            require(sum(bool(x) for x in w[4800][0xd9da:0xdb1b:64])==5,"Symbol removal")
        else:
            w = self.play("contact","encounter","910up 2140:8450:7a",[1340,4860,7900])
            expect(w[1340],897,7,30,77)
            battle = w[4860]
            expect(w[7900],897,7)
        require(tuple(word(battle,0x2000+128*i)&511 for i in range(4))==
                tuple(self.ext.encounters[145]['ids']),"Floor one group")
        seen = set()
        for i,name in enumerate(allrooms.ROOMS[1:6],1):
            for x,y,dest,tx,ty in r[name].exits:
                if dest not in range(896,902) or dest==896+i:
                    continue
                d = 1 if dest>896+i else -1
                step = "up" if d==1 else "down"
                w = self.play(f"door-{i}-{step}",starts.Start(896+i,x,y+d,7),
                              "910"+step,[1340])[1340]
                expect(w,dest,7,tx,ty)
            for trigger in g[name].nav["triggers"]:
                if 'exit' in trigger or i==5:
                    continue
                code = trigger['action'][1]
                j = 1 if code==12 else code-17
                if j in seen:
                    continue
                seen.add(j)
                pos,step = route_test.approach(g[name],r[name],trigger["xy"])
                source = starts.Start(896+i,*g[name].check(pos),7,j-1)
                w = self.play(f"fragment-{j}",source,"910"+step+" 1060:1750:60a",[1770])[1770]
                require(w[0xf507]>>4==j and not w[0x76],f"Fragment {j} {state(w)}")
                if j in (1,12):
                    w = self.play(f"repeat-{j}",replace(source,voices=j),"910"+step,[1190])[1190]
                    require(w[0xf507]>>4==j and not w[0x76],"Repeated fragment")
        require(seen==set(range(1,13)),"Fragment coverage")

    def memory(self):
        r = self.play("decline","khalid-member",DECLINE+" 2720a 2850a",[2500,2680,2750,3180])
        self.block(r[2500],"refuse")
        expect(r[2680],901,15,41,51)
        self.block(r[2750],"member2")
        self.block(r[3180],"scene")
        retry = self.play("retry","nymph-retry","920a 1060:3100:60a",[960,1600,3150])
        self.block(retry[960],"member2")
        self.block(retry[1600],"scene")
        self.boss(retry[3150],91,4500)
        r = self.play("nymph-loss",replace(self.starts["khalid-member"],strong=False),
                      WISH,[2900,6180,6900])
        self.boss(r[2900],91,4500)
        require(word(r[6180],0xd0a7)==0 and r[6900][0xf505]==7,"Loss granted memory")
        for role,branch,end in (("lead","lead",11800),("away","away_0",9500)):
            r = self.play(role,"khalid-"+role,WISH+f" 9360:{end}:7a",[970,1510,2900,end])
            self.block(r[970],branch)
            self.block(r[1510],"scene")
            self.boss(r[2900],91,4500)
            roster = [r[2900][i] for i in range(0x2280,0x2500,128)]
            require(set(roster)=={0,1,2,3,4 if role=="lead" else 6} and
                    all(word(r[2900],i+20)==930 for i in range(0x2280,0x2500,128)),
                    f"Invalid battle positions {roster}")
            expect(r[end],901,31,41,51)
            require(necklaces(r[end])==1 and not r[end][0xf4a2],"Missing party prize or stale restriction")
        for key,flags,bag,store in (("khalid-member",31,1,0),("full-bag",31,0,1),
                                    ("full-storage",79,0,9)):
            r = self.play(key,key,WISH,[970,1510,2900,9230,9370,10200],save=9410)
            self.block(r[970],"member")
            self.block(r[1510],"scene")
            self.boss(r[2900],91,4500)
            self.block(r[9230],"oath2")
            for w in (r[9370],self.reload(key,901,flags,(41,51))):
                expect(w,901,flags,41,51)
                require((necklaces(w),w[0xf460],w[0xdc5a],w[0xf507]>>4)==
                        (bag,store,int(flags==79),12),f"Prize {key} {state(w)}")
        w = self.play("repeat-prize",self.saves["khalid-member"],"915down 983a",[1050],slot=1)[1050]
        require(w[0xf505]==31 and necklaces(w)==1 and not w[0x76],"Duplicate prize")
        # Free one bag row in a copy of the actual committed full/full save.
        old = media.page(self.saves["full-storage"],1)
        body = bytearray(media.inspect(old,1))
        body[0x15f:0x161] = b"\xff\0"
        free = media.replace(self.saves["full-storage"],1,media.packet(old,1,body=body))
        w = self.play("collect",free,"910down 960a 1140a 1260a",[1350],slot=1)[1350]
        require(w[0xf505]==31 and necklaces(w)==1 and w[0xf460]==9,"Unclaimed necklace lost")

    def relay(self):
        w = self.play("blocked",starts.Start(901,41,17,7),"910up 1050:1560:60a",[980,1650])
        self.block(w[980],"silent_0")
        expect(w[1650],901,7)
        second = getattr(self.vm,"second",False)
        back = "910up 1120a 1240down 1340a" if second else "910up 1120:1390:60a"
        stay = self.play("stay","relay","910up 1120a 1240down 1340down 1430a" if second else
                         "910up 1120a 1240down 1340a",[1580])[1580]
        expect(stay,901,63,41,16)
        arrival,commit,end = (1550,1620,2390) if second else (1400,1460,2210)
        w = self.play("return","relay",back,[arrival,end],save=commit)
        expect(w[arrival],896,63,32,26)
        self.reload("return",896,63,(32,26))
        w = self.play("resume",self.saves["return"],"910:936:1up 1140:1430:60a",[1570],slot=1)
        if second:
            expect(w[1570],902,63,13,77)
            require(w[1570][0xf501]&8,"Missing second arrival")
        else:
            expect(w[1570],901,63,41,17)
            require(not w[1570][0xdc5a],"Memory resurrected")
        w = self.play("begin-again","resume","910up 1100a 1260down 1360a",[1560])[1560]
        expect(w,897,63,30,77)
        w = self.play("cancel-resume","resume","910up 1100a 1300b",[1620])[1620]
        expect(w,896,63)

    def groups(self,g):
        seen = set()
        for i,name in enumerate(allrooms.ROOMS[1:6],1):
            for a in g[name].nav["actors"]:
                code = a["event"]
                if code in seen or code<6400:
                    continue
                seen.add(code)
                data = symbol(self.julian,g[name],a)
                w = self.play("symbol-"+str(code),data,"910up",[1200])[1200]
                ids = self.ext.encounters[code-6400]['ids']
                require(w[0x1306]==code-6400 and
                        [word(w,0x2000+128*j) for j in range(len(ids))]==[0x8000+n for n in ids],
                        f"Group {code} {state(w)}")
        require(seen==set(range(6545,6563)),"Missing encounter")

    def plus(self):
        src = self.saves["return"]
        # Slot 1 is the fresh relay fixture, slot 2 the committed hub save.
        # Load slot 2 on the other core before restarting from slot 1 in
        # a separate copy, where slot 2 will be free for the child.
        rows,after = probe.run("episode-saved-hub",960,media.load_keys(1),seed=src,
            raw=self.ext.raw,refresh=field.COLD,frames=[900],observe="""
            if n==900 then record("hub",w(0xd0a7),b(0xf505),b(0xf507),b(0xf32a),b(0x1f80)) end""")
        require(after==src and rows==[["hub","900","380","3F","C0","F6","1"]],"Mesen exchange")
        original = media.page(src,1)
        packed = media.inspect(original,1)
        donor = media.replace(self.julian,0,media.packet(original,body=packed))
        require(media.select(donor)[0]==media.page(donor,0),"NG+ source")
        t,keys = media.route(0,0,1)
        _,fresh = probe.run("episode-plus",t+600,keys,seed=donor,raw=self.ext.raw,refresh=field.COLD)
        body = media.inspect(media.only(donor,fresh,1),1,0,True)
        require(body[261:264]==bytes([80,80,2]) and body[-768:-766]==bytes([12,58]) and
                not body[starts.PROGRESS] and body[starts.VOICES]>>4==0,"NG+ progression leaked")
        w = self.play("plus-reload",fresh,"",[900],slot=1)[900]
        expect(w,592,0,12,58)
        require(necklaces(w)+w[0xf460]==1,"NG+ lost or multiplied reward")
        compatibility.continue_on(self.ext.stock,fresh,1,592,(12,58))
        return dict(plus=probe.sha(fresh),exchange=probe.sha(after),bag=necklaces(w),stored=w[0xf460])

    def mesen(self,label,start,steps,frames,expected):
        src = starts.seed(self.julian,self.starts[start])
        rows,save = probe.run("episode-"+label,max(frames)+10,buttons(steps),seed=src,
            frames=frames,raw=self.ext.raw,refresh=field.COLD,observe="""
            if n%10==0 and n>=850 then
                local necklaces=0
                for i=0xf32a,0xf368,2 do
                    if b(i)==0xf6 then necklaces=necklaces+b(i+1) end
                end
                record("trace",w(0xd0a7),b(0xf505),b(0x76),w(0xd51b),w(0x2000),w(0x2014),
                     b(0xd99a),b(0xdb5a),w(0xd9ea),w(0xdaaa),necklaces)
            end""")
        states = {int(t):[int(x,16) for x in vals] for tag,t,*vals in rows if tag=="trace"}
        require(save==src,"Mesen wrote to disposable slot on "+label)
        for t,check in expected.items():
            require(states[t][:len(check)]==check,f"Mesen {label} {t} {states[t]}")
        if label=="nymph":
            awards = [t for t,v in states.items() if v[:3]==[901,31,0] and v[-1]==1]
            require(awards,"Missing necklace after victory and field return")
            expected[awards[0]] = [901,31,0]
            # Keep only the post-battle scenes in the gallery, even if
            # the next roaming symbol has already initiated combat.
            frames = [n for n in frames if n<8000 or
                      (0xd00<=states[n][3]<0xe00 and states[n][3]!=0xd00+self.vm.labels["protect"]
                       and n<=awards[0]+20)]
        if label=="memory":
            require(all(states[t][6:8]==[0,0] for t in range(1250,2190,10)) and
                    states[1290][8]<states[1580][8]==128 and states[1290][9]>states[1580][9]==192,
                    "Courtyard actor timing")
        return dict(frames=frames,samples={t:states[t] for t in expected})

    def review(self):
        images = {}
        tests = [
          ("anna","anna",YES,[1400,1560,1920,2240,2410],{2010:[144,0,1],2410:[144,1,0]}),
          ("map","map",TRAVEL+" 1840:2050:1up",[1440,1790,2280],{2280:[896,1,0]}),
          ("refusal","sphinx","920a 1060:1250:55a 1380down 1440a 1600a",
           [900,1420,1550,1850],{1850:[896,1,0]}),
          ("sphinx","sphinx",CHALLENGE,[1420,2000,2860,5700,6400],
           {1640:[896,1,1,0xd00+self.vm.labels['accept'],0x80fc,7200],6400:[896,3,0]}),
          ("contact","encounter","910up",[1250,1720,2660],{1250:[897,7,0]}),
          ("memory","khalid-member",DECLINE,[900,980,1240,1360,1550,1830,2320,2460,2790],
           {1510:[918,7,1],2790:[901,15,0]}),
          ("nymph","khalid-member",WISH+" 9360:11700:7a",
           [2400,2990,3550,6200,*range(8870,10180,40),11700],
           {2820:[918,7,1,0xd00+self.vm.labels['protect'],0x805b,4500]}),
          ("relay","relay","910up 1120:1390:60a",[1070,1190,1490],{1490:[896,63,0]}),
          ("resume","resume","910up 1110:1430:60a",[1080,1160,1580],{1580:[901,63,0]})]
        if getattr(self.vm,"fixed_patrols",False):
            # Mesen can still be finishing the guardian event at 6400.
            # Demand an idle, victorious field after the full challenge tape.
            for label,_,_,frames,expected in tests:
                if label=="sphinx":
                    frames.append(7450)
                    expected[7450] = expected.pop(6400)
            tests = [row if row[0]!="contact" else
                     ("contact","encounter",CROSSING,[1250,1720,3200],{1250:[897,7,0]})
                     for row in tests]
        if getattr(self.vm,"second",False):
            tests = [row for row in tests if row[0] not in ("relay","resume")]
            tests.extend([("relay","relay","910up 1120:1390:60a",[1070,1190,1490],{1490:[902,63,0]}),
                          ("resume","resume","910up 1110:1430:60a",[1080,1160,1580],{1580:[902,63,0]})])
        route_test.batch([(row[0],self.mesen,row) for row in tests],images)
        return images

    def run(self,g,r):
        checks = {}
        jobs = [("memory",self.memory,()),("rooms",self.rooms,(g,r)),("groups",self.groups,(g,)),
                ("sphinx",self.sphinx,()),("world",self.world,()),("anna",self.anna,()),("relay",self.relay,())]
        route_test.batch(jobs,checks)
        exchange = self.plus()
        return dict(trials=self.runs,exchange=exchange,images=self.review())
