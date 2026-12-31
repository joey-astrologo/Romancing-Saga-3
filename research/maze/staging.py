"""Actor marks and frame cues for the private memories. Coordinates are field cells."""
from struct import pack
from .episode import END, SEEN, assign, face, show, talk, wait
from .second import FAMILY, REFUSED


def turn(slot,d):
    return face(slot,d)+assign(128,0xd9a7+64*slot)


def walk(slot,*legs):
    return b"".join(pack("<BBHBH",0x4e,0xfe,slot*64,d,t*8) for d,t in legs)


def group(mask,visible):
    return bytes((78,244,visible,mask))


def flash(mask,appear=False):
    # move_data430 / 431, stay values in 30 Hz action ticks.
    out = bytearray()
    for i,n in enumerate((10,10,5,5,1,1,1,1,0)):
        out.extend(group(mask,appear^(i&1)))
        if n>1:
            out.extend(wait(n-1))
    return bytes(out)


def pair(a,b,*steps):
    # 0..3 walk, 4..7 stand facing the corresponding direction, 8 hide.
    return b"".join(bytes((78,244,4,t,a,d,b,e)) for t,d,e in steps)


def cue(n):
    return bytes((30,n))


DIM, LIGHT = bytes((78,244,2,8)),bytes((78,244,3,15))
EXIT = b"\x4b\xff\x10\x00"


def courtyard(story,opening):
    v = story.vm
    v.add("scene",opening+talk(1,20510)+turn(1,2)+wait(15)+talk(1,20520)+talk(3,20526)+
          wait(8)+talk(3,20529)+wait(16)+talk(1,20540)+talk(3,20546)+talk(1,20549)+wait(30)+
          talk(2,20558)+talk(3,20566)+talk(2,20572)+DIM+wait(14)+wait(30)+talk(1,20589)+
          v.menu(("I'll protect her!","protect"),("I can't do it.","refuse")))
    v.add("refuse",LIGHT+talk(1,20612)+wait(31)+talk(2,20622)+wait(16)+talk(2,20624)+
          cue(169)+flash(4)+talk(1,20634)+wait(16)+talk(1,20636)+assign(SEEN)+show(0,True)+EXIT+END)
    v.add("protect",LIGHT+talk(1,20656)+wait(15)+talk(2,20663)+wait(15)+DIM+talk(255,20673)+
          turn(1,3)+cue(169)+flash(120)+flash(128,True)+talk(7,20690)+LIGHT+story.boss(177,"princess"))
    v.add("princess",show(7,False)+wait(16)+turn(1,2)+talk(2,20713)+talk(1,20720)+
          talk(2,20723)+wait(15)+talk(2,20735)+wait(15)+cue(169)+flash(4)+talk(1,20753)+
          show(0,True)+EXIT+v.jump("prize"))


def dinner(story):
    v = story.vm
    # Bella moves for 16 ticks before Boris joins. Both begin at (21,12).
    enter = pair(2,3,(16,3,8),(8,3,3),(16,1,3),(16,1,1),(16,2,1),(16,2,2),(1,7,6))
    depart = pair(2,3,(16,3,3),(16,3,0),(16,0,0),(16,0,2),(16,2,2),(16,2,8),(1,8,8))
    if getattr(v,"fourth",False):
        # Rest Bella just clear of the chair back. Restore her exact mark for departure.
        enter += assign(125,0xda2c,255)
        depart = assign(128,0xda2c,255)+depart
    v.add("dinner",walk(1,(3,24))+turn(1,1)+talk(1,21240)+walk(1,(1,24),(2,20))+
          turn(1,0)+talk(1,21249)+wait(8)+talk(1,21254,21273)+turn(1,2)+wait(10)+
          turn(1,3)+wait(10)+turn(1,0)+talk(1,21285)+cue(90)+wait(15)+cue(90)+wait(8)+
          talk(1,21292)+show(1,False)+enter+v.jump("siblings"))
    v.add("siblings",talk(3,21304)+talk(2,21308)+wait(15)+talk(3,21313)+talk(2,21322)+
          talk(3,21329)+talk(2,21336)+talk(3,21348)+talk(2,21355)+wait(15)+talk(3,21367)+
          wait(8)+talk(2,21376)+talk(3,21382)+talk(2,21389)+walk(3,(1,19))+wait(30)+
          cue(8)+wait(30)+walk(3,(0,16))+turn(3,2)+talk(2,21402)+DIM+wait(15)+
          talk(255,21414)+v.menu(("Talk.","confront"),("Run away.","run")))
    v.add("run",LIGHT+wait(15)+talk(255,21441)+assign(REFUSED,FAMILY)+EXIT+END)
    v.add("confront",LIGHT+show(1,True)+talk(1,21467)+talk(2,21474)+turn(2,1)+turn(3,1)+
          walk(1,(3,24),(0,20))+turn(2,3)+turn(3,3)+talk(2,21485)+turn(2,1)+talk(1,21498)+
          wait(8)+talk(4,21504)+wait(30)+turn(2,3)+show(4,True)+walk(4,(3,24),(1,16))+
          turn(4,2)+talk(2,21512)+turn(2,1)+talk(2,21524)+turn(1,0)+talk(1,21530)+
          wait(16)+DIM+talk(255,21540)+cue(169)+flash(28)+wait(5)+flash(32,True)+
          talk(5,21555)+LIGHT+story.boss(178,"truth"))
    v.add("truth",show(5,False)+group(28,True)+wait(16)+talk(1,21580)+wait(16)+
          talk(1,21587)+wait(31)+talk(4,21592)+wait(30)+turn(4,2)+talk(4,21597)+
          turn(2,3)+talk(2,21605)+wait(8)+talk(2,21607)+talk(3,21614)+talk(2,21623)+
          wait(16)+talk(1,21631)+wait(4)+talk(2,21639)+talk(1,21645)+talk(2,21652)+
          wait(16)+wait(31)+talk(4,21659)+depart+turn(4,1)+talk(4,21676)+EXIT+v.jump("home"))


def trio(a,b,c,*steps):
    return b"".join(bytes((78,244,7,t,a,d,b,e,c,f)) for t,d,e,f in steps)
