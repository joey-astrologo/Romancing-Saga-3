"""Third set of fragments, the two scripted stages, and the Point 3 stop."""
from struct import pack
from research import require
from . import allrooms,dialogue
from .episode import END, assign, face, say, show, talk, wait
from .ground import IDS,ROOMS,point
from .interlude import CLEARED, PENDING, POINT3, RECORD, RETRY, STATUS, member
from .staging import DIM, EXIT, LIGHT, cue, flash, group, pair, turn, walk

TEMPLE, BRIDGE = allrooms.TEMPLE,allrooms.BRIDGE
DREAMS = ((23951,23953),(23973,23975),(23997,),(24018,24020),(24040,24042),
          (24062,24064),(24084,24086),(24106,24108),(24128,24130),(24150,24152),(24172,24174),(24196,))
OLD_STAIRS = ((2,27),(1,10),(2,26),(1,13),(2,19),(1,20),(2,16))


def temple_descent():
    # Event 22139, move_data3c8. The Temple adds four columns to source X.
    # Face the chase after the flash. This beat keeps the original cue time
    # now that the two axes advance together for three cells.
    approach = face(1,2)+wait(21)+walk(1,(2,27),(1,10),(2,26))
    # PairActor updates both tracks before yielding. Use the same actor
    # twice for nanameMove downLeft, leaving him facing left each tick.
    stairs = pair(1,1,(3*8,1,2))
    return approach+stairs+walk(1,(2,19),(1,20),(2,16))


def fragments(s):
    v = s.vm
    for n,lines in enumerate(DREAMS,1):
        v.add(f"dream{n}",bytes((78,242,2*n))+say(*lines)+assign(2*n,RECORD,30)+END)
    for key in ROOMS[11:15]:
        r = s.rooms[key]
        links = list(r.exits)
        for t in s.g[key].nav["triggers"]:
            if "exit" in t:
                continue
            xy = s.g[key].check(t["xy"])
            a,b = t["action"]
            require(a==12 and 42<=b<=53,"Unexpected dream")
            s.actions[key,xy] = bytes((13,v.ref(f"dream{b-41}")))
            links.append((*xy,IDS[key],*xy))
        r.exits = tuple(sorted(links,key=lambda p:(p[1],p[0])))


def cast(s,key,places):
    # Some scripted marks lie outside the player's collision component.
    for a,(x,y) in zip(s.g[key].nav["actors"],places):
        x,y = point(key,(x,y))
        s.actors.setdefault(key,bytearray()).extend((30,x,y,a["facing"]|64,a["picture"],0,0,0,2))


def script(s):
    fragments(s)
    v = s.vm
    key = ROOMS[15]
    s.actor(key,(58,51),8,3328+v.ref("child"))
    require(len(s.actors[key])==99,"Boy memory slot")
    # Keep the companion allocated off stage. Inactive controller slots
    # have no graphics pointer after Continue. Both share the defeat flag.
    s.actors[key].extend(bytes((30,1,1,64,8))+pack("<H",3328+v.ref("child"))+bytes((0,2)))
    for xy,label in (((58,51),"child"),((58,8),"thirdSeal")):
        s.actions[key,s.g[key].check(xy)] = bytes((13,v.ref(label)))
    for k,xy in ((TEMPLE,(18,12)),(TEMPLE,(17,13)),(BRIDGE,(33,59))):
        s.actions[k,s.g[k].check(xy)] = bytes((13,1))
    cast(s,TEMPLE,((31,9),(6,22),(9,20),(3,2)))
    cast(s,BRIDGE,((32,47),(32,71),(32,63),(32,70)))
    v.add("child",v.test(CLEARED,"end",address=RECORD)+v.test(PENDING,"expert",address=STATUS)+
          v.test(RETRY,"childAgain",address=STATUS)+member(v,"childHere")+v.jump("childAway"))
    v.add("childAgain",member(v,"childHere2")+v.jump("childAway2"))
    step_out = bytes((78,244,5))+walk(12,(3,64),(1,60))+turn(12,0)
    v.add("childHere",step_out+talk(12,21936)+wait(16)+talk(12,21943)+v.jump("temple"))
    v.add("childHere2",step_out+talk(12,22068)+v.jump("temple"))
    v.versions("childAway",lambda i:talk(0,21956,lead=i)+v.jump("temple"))
    v.versions("childAway2",lambda i:talk(0,22080,lead=i)+v.jump("temple"))
    v.add("temple",b"\x4b\xff\x10\x01"+v.jump("chase"))
    # Visible coordinates include the four-cell temple margin. Stage the
    # kidnapping in two parallel tracks. Parent comes out through the door.
    v.add("chase",walk(2,(3,16),(2,10))+cue(84)+walk(3,(0,19))+show(3,False)+
          walk(2,(3,16),(2,10),(3,16),(2,7),(0,18))+show(4,True)+walk(4,(1,17))+
          pair(2,4,(48,2,2),(1,8,8))+cue(84)+show(3,True)+walk(3,(1,20))+
          talk(3,22125)+wait(16)+talk(3,22131)+walk(3,(2,1))+show(3,False)+
          cue(169)+flash(2,True)+getattr(s,"temple_stairs",walk(1,*OLD_STAIRS))+
          v.test(240,"ruins",0,0xf491)+v.test(240,"ruins",16,0xf491)+talk(1,22206)+v.jump("follow"))
    v.add("ruins",talk(1,22145,22147)+v.jump("follow"))
    v.add("follow",v.menu(("Follow them.","bridge"),("Wait here.","waitHere")))
    v.add("waitHere",talk(1,22173)+assign(RETRY,STATUS)+EXIT+END)
    v.add("bridge",talk(1,22196)+walk(1,(2,1))+b"\x4b\xff\x10\x01"+v.jump("rescue"))
    crossing = pair(4,2,(88,0,0),(1,8,6))+cue(139)+pair(1,2,(16,1,2),(64,1,6))
    if getattr(v,"fourth",False):
        from .staging import trio
        crossing = trio(4,2,1,(80,0,0,1),(8,0,0,5),(1,8,6,5))+cue(139)+pair(1,2,(16,5,2),(1,5,6))
    v.add("rescue",crossing+
          v.test(240,"asleep",0,0xf491)+v.test(240,"asleep",16,0xf491)+talk(1,22436)+v.jump("threat"))
    v.add("asleep",talk(1,22234)+v.jump("threat"))
    v.add("threat",wait(16)+DIM+talk(255,22251)+cue(169)+flash(16,True)+talk(4,22258)+
          cue(71)+LIGHT+s.boss(179,"saved"))
    v.add("saved",show(4,False)+show(3,True)+walk(3,(0,60))+talk(3,22282)+
          turn(3,2)+wait(10)+turn(3,3)+wait(10)+turn(3,0)+talk(3,22287,22297)+
          talk(1,22308)+talk(3,22312)+talk(1,22316)+talk(3,22324)+talk(1,22338)+talk(3,22347)+
          turn(3,1)+wait(8)+turn(3,0)+talk(3,22361)+walk(2,(3,32))+pair(2,3,(24,1,1),(1,8,8))+
          EXIT+v.jump("return15"))
    v.add("return15",assign(PENDING,STATUS)+member(v,"reflection")+v.jump("expert"))
    v.add("reflection",step_out+wait(16)+v.test(240,"unwoken",0,0xf491)+v.test(240,"unwoken",16,0xf491)+
          talk(12,22393)+v.jump("rejoin"))
    v.add("unwoken",talk(12,22450)+v.jump("rejoin"))
    v.add("rejoin",walk(12,(2,62))+bytes((78,244,6))+v.jump("expert"))
    v.add("expert",b"\x40\x00\xf8\x42\x00"+v.jump("obtained")+v.jump("deposit")+v.jump("deposit"))
    remove = assign(11,0xd018,255)+b"\x17\x2d"+END
    grant = assign(CLEARED,RECORD)+assign(0,STATUS,PENDING)
    v.add("obtained",grant+dialogue.speech("You got the Expert Ring!")+remove)
    v.add("deposit",b"\x4e\xf1"+v.jump("pending")+grant+dialogue.speech("Expert Ring sent to storage.")+remove)
    v.add("pending",dialogue.speech("Bag and storage full. Make room and come back for the Expert Ring.")+END)
    v.add("thirdSeal",v.test(CLEARED,"reached",address=RECORD)+v.jump("silent"))
    v.add("reached",assign(POINT3,RECORD)+dialogue.speech("Point 3 reached. This trial ends here.")+
          v.menu(("Return to entrance","lobby"),("Stay on Floor 15","stay15")))
    v.add("stay15",b"\x10\x03")
    v.blocks["resume"] = v.test(POINT3,"three",address=RECORD)+v.blocks["resume"]
    v.add("three",say(19613)+v.menu(("Point 3","resume3"),("Point 2","resume2"),("Point 1","checkpoint"),
                                   ("Start from beginning","first"),("Cancel","end"),
                                   opening=b"\x2a\x3c\x03\x01\x27"))
    v.add("resume3",b"\x10\x06")
