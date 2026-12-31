"""Point 2. Temporary cast on native maps, no changes to their normal records."""
from struct import pack
from tools import field_maps
from research import require
from .episode import END, assign, say, show, talk, wait
from .staging import cue, flash, group, turn, walk

OWNERS = ("outward","harbor","recount","village","returning")
RECORD = 0xf4fd   # unassigned treasure indices 153..159
SEEN, CLEARED, POINT3 = 32,64,128
STATUS = 0xf503   # indices 205..207
RETRY, PENDING = 32,64


def jump(id,x,y):
    return pack("<BHBB",1,id,x,y)


def records(cart,v):
    idx,records,_ = field_maps.scan(cart.stock)
    out = {}
    for key,n,cast,links in (
        ("Void",594,((8,16,12,1),),jump(534,37,38)+jump(41,44,41)+jump(907,11,87)),
        ("Port",534,((8,34,37,2),(64,37,37,2),(56,37,39,0)),jump(594,16,22)),
        ("Town",41,((8,52,40,1),(195,50,40,1),(205,38,40,1)),jump(594,16,22))):
        p = idx[n]
        r = records[p]
        require(p in (47773,19721,8296),"Interlude field changed")
        a = r['sites'][0x3ddc]
        b = r['sites'][0x3e85]
        pos = 0x380000+p
        record = bytearray(cart.stock[pos:pos+r['continuation']])
        actors = b''.join(bytes((30,x,y,64|d,pic,0,0,0,2)) for pic,x,y,d in cast)
        record[r['sites'][0x3d3c]+7] |= 128
        record[a:b] = actors+b'\xff'
        require(len(field_maps.Reader(record).record()['actors'])==len(cast),"Temporary cast")
        addr = cart.put(record+links+b'\0',key+" interlude")
        out[key+"Start"] = addr&65535
        out[key+"End"] = (addr&65535)+len(record)+len(links)
        out[key+"Bank"] = addr>>16
    for k in OWNERS:
        out[k+'Code'] = 0xd00+v.ref(k)
    return out


def member(v,target):
    return bytes((78,243,v.ref(target)))


def script(v):
    v.blocks['cleared'] = assign(128)+bytes.fromhex("4efdb0f4f050")+bytes([v.ref("closed")])+say(19927)+v.menu(
        ("Keep going","outward"),("Return to entrance","lobby"))
    v.blocks['resume2'] = v.test(SEEN,"direct11",address=RECORD)+b"\x10\x04"
    v.add("direct11",b"\x10\x05"+END)
    v.add("outward",v.test(SEEN,"direct11",address=RECORD)+b"\x4b\xff\x10\x04"+
          member(v,"inside")+talk(0,24532)+cue(169)+flash(2,True)+talk(0,24539)+talk(1,24551)+v.jump("question"))
    v.add("inside",talk(0,24613)+cue(169)+flash(2,True)+talk(1,24620)+talk(0,24626)+talk(1,24632)+v.jump("question"))
    v.versions("question",lambda i:talk(0,24565,lead=i)+v.jump("harbor"))
    away = walk(2,(0,28),(3,52),(0,21))+show(2,False)
    v.add("harbor",b"\x4b\xff\x10\x00"+wait(15)+talk(2,24709)+talk(3,24720)+turn(2,1)+talk(2,24734)+
          away+walk(3,(0,37))+turn(3,2)+turn(1,3)+talk(3,24747)+walk(3,(0,28),(3,52),(0,21))+
          show(3,False)+v.jump("recount"))
    v.add("recount",b"\x4b\xff\x10\x00"+talk(255,24771)+v.jump("ship"))
    v.versions("ship",lambda i:talk(255,24779,lead=i)+v.jump("village"))
    v.add("village",b"\x4b\xff\x10\x01"+wait(15)+cue(84)+show(2,True)+turn(2,3)+talk(2,24856)+
          turn(2,0)+cue(84)+show(2,False)+walk(1,(2,40))+turn(1,1)+wait(60)+cue(84)+show(3,True)+
          turn(3,3)+talk(3,24883)+turn(3,0)+cue(84)+show(3,False)+walk(1,(2,38))+turn(1,0)+
          wait(5)+show(1,False)+v.jump("returning"))
    v.add("returning",b"\x4b\xff\x10\x00"+talk(255,24919)+v.jump("plague"))
    v.versions("plague",lambda i:talk(255,24927,lead=i)+group(3,True)+v.jump("sarah" if i==2 else "sacrifice"))
    v.add("sacrifice",talk(1,25001)+wait(30)+member(v,"promise")+cue(169)+flash(2)+v.jump("promise"))
    v.add("sarah",talk(1,25217)+cue(169)+flash(2)+talk(0,25231)+b"\x4b\xff\x10\x02"+talk(0,25252)+v.jump("landed"))
    v.versions("promise",lambda i:END if i==2 else talk(0,25023,lead=i)+b"\x4b\xff\x10\x02"+
               talk(0,25125,lead=i)+v.jump("landed"))
    v.add("landed",assign(SEEN,RECORD)+END)
