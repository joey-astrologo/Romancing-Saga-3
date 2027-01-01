"""Compile the supplied summit memory into private, paged SFC events."""
from collections import Counter
from contextlib import closing
from functools import lru_cache
import re
import sqlite3
from struct import pack

from research import PRIVATE, checked, require
from tools import field_maps
from . import dialogue, interlude, library
from .episode import show, talk, wait
from .staging import DIM, LIGHT, cue, turn, walk

# Native party IDs, summit actor slots and field graphics, respectively.
CAST = {"ユリアン":(0,2,1),"エレン":(1,3,4),"トーマス":(3,4,3),"ハリード":(4,5,6)}
FLAGS = {"julian":0,"ellen":1,"thomas":3,"harid":4}
LEADS = (3410,3430,3420,3440,3450,3470,3460,3480)
NAMES = ("Julian","Ellen","Sarah","Thomas")
STEPS = {"458":(3,2),"459":(2,3),"45c":(1,0),"45e":(0,1)}
RETURN = {"45a":2,"45b":3,"45d":0,"45f":1}


def speech(actor,*ids):
    text = " ".join(dialogue.catalog()[n].strip() for n in ids)
    for i,name in enumerate(NAMES):
        text = text.replace(f"[*NPCname ${i:02d}]",name)
    require("[" not in text and "]" not in text,f"Untranslated field at {ids}")
    return bytes((75,actor))+dialogue.speech(text,ids)


def records(cart):
    # A separate instance of the Sinon map, only while the memory owns the jump.
    idx,fields,_ = field_maps.scan(cart.stock)
    p = idx[41]
    r = fields[p]
    require(p==8296,"Sinon field changed")
    data = bytearray(cart.stock[0x380000+p:0x380000+p+r["continuation"]])
    data[r["sites"][0x3d3c]+7] |= 128
    actors = ((209,42,30,1),(200,46,40,2),(43,44,40,1))
    data[r["sites"][0x3ddc]:r["sites"][0x3e85]] = b"".join(
        bytes((30,x,y,64|d,pic,0,0,0,2)) for pic,x,y,d in actors)+b"\xff"
    require(len(field_maps.Reader(data).record()["actors"])==3,"Memory cast mismatch")
    data += interlude.jump(917,32,35)
    addr = cart.put(data+b"\0","summit memory")
    return dict(MemoryStart=addr&65535,MemoryEnd=(addr&65535)+len(data),MemoryBank=addr>>16)


def memory(v):
    # Shift the fixed camera to keep the children's feet and the door on screen.
    # Use field light and the three actors for the eclipse in place of the movie.
    # The reference E_221 is a separate, stopped sample. Native cue 84
    # is a door. Leave the three beats quiet and retain the original waits.
    # Keep both event length and delay budget. Even a small relocation can
    # change interrupt timing elsewhere in this tightly packed image.
    def pause(n):
        if getattr(v,"integration",False):
            return wait(1)+wait(n-1)
        return cue(84)+wait(n)
    v.add("eclipse",b"\x4b\xff\x10\x01"+wait(30)+pause(45)+
          walk(1,(1,40))+turn(1,3)+speech(2,25358)+speech(1,25364)+speech(3,25379)+
          speech(1,25383)+pause(45)+speech(2,25396)+speech(1,25401)+
          speech(2,25407)+pause(30)+DIM+wait(30)+speech(1,25424)+wait(15)+
          speech(2,25427)+wait(15)+walk(2,(1,42),(2,44))+turn(2,0)+turn(1,0)+
          cue(169)+bytes((78,244,2,2))+wait(60)+bytes((78,244,3,8))+wait(30)+
          LIGHT+wait(30)+walk(1,(0,28))+wait(60)+walk(1,(1,40))+turn(1,3)+
          speech(1,25459,25462,25465)+speech(2,25470)+v.jump("baby"))
    v.versions("baby",lambda lead:speech(3,25481,25529 if lead==0 else 25484)+
               speech(1,25491)+wait(15)+v.jump("homecoming"))
    v.add("homecoming",b"\x4b\xff\x10\x00"+wait(15)+v.jump("reactions"))
    v.add("reactions",b"\x4e\xf0")


def compile_reactions(v,lib):
    """Keep branch points even when a condition splits a speaker's window."""
    path = checked(PRIVATE/"reference/work/rs3.sqlite")
    with closing(sqlite3.connect(path.resolve().as_uri()+"?mode=ro&immutable=1",uri=True)) as db:
        rows = list(db.execute("SELECT line,label,command FROM events WHERE line BETWEEN 25534 AND 27362 ORDER BY line"))
    labels = {}
    commands = {}
    for n,label,cmd in rows:
        labels.setdefault(label,n)
        commands[n] = (cmd or "").split(";")[0].strip()
    emitted = set()
    branches = {}
    # A number of leads hear the same speeches from different actors.
    # Share the window body and select its continuation by lead using
    # the existing 4E F0 instruction. No return stack or saved state.
    bodies = Counter(speech(0,n)[2:] for n in dialogue.catalog() if 25534<=n<=27362)
    shared = {}
    @lru_cache(None)
    def compile_from(label,speaker,lead):
        start = n = labels[label]
        units = []
        while n in commands:
            cmd = commands[n]
            if n in dialogue.catalog():
                units.append(speech(speaker,n))
                emitted.add(n)
            if cmd.startswith("checkFlag"):
                flag = re.fullmatch(r"checkFlag \$<f(\w+)>\$AA",cmd)
                target = commands[n+1].split()
                require(flag and target[0]=="goto","Unexpected companion condition")
                dest = compile_from(target[1],speaker,lead)
                units.append(pack("<BBBH",78,255,FLAGS[flag[1]],dest))
                n += 1
            elif cmd.startswith("goto "):
                target = cmd.split()[1]
                units.append(v.jump("master") if target=="__3500" else library.tail(compile_from(target,speaker,lead)))
                break
            elif cmd.startswith("speak "):
                who = cmd[6:].split(",")[0]
                speaker = 0 if who=="npc 0" else CAST[who][1]
            elif cmd.startswith("action "):
                who,step = cmd[7:].split(",move_data")
                slot = CAST[who][1]
                if step in STEPS:
                    way,d = STEPS[step]
                    units.append(show(slot,True)+walk(slot,(way,(35 if way<2 else 32)+(-2 if way in (0,2) else 2)))+turn(slot,d))
                else:
                    way = RETURN[step]
                    units.append(walk(slot,(way,35 if way<2 else 32))+show(slot,False))
            elif cmd.startswith("wait ") and not cmd.startswith("wait end"):
                units.append(wait(int(cmd.split()[1])))
            else:
                require(not cmd or cmd.startswith(("winSize","put ","wait end","clearWin","closeWin")),
                        f"Unrecognized conclusion at {n}")
            n += 1
        require(n in commands and commands[n].startswith("goto "),"Missing reward continuation")
        # Fit each allocation to a short bank fragment, sharing whole speech units.
        body = units[-1]
        for unit in reversed(units[:-1]):
            window = unit[2:]
            if unit[0]==75 and len(window)>60 and bodies[window]>1:
                if window not in shared:
                    shared[window] = (len(lib.entries),{})
                    lib.entries.append(None)
                slot,targets = shared[window]
                if lead not in targets:
                    targets[lead] = lib.intern(body)
                    body = unit[:2]+library.tail(slot)
                    continue
            if len(unit)+len(body)>640:
                body = library.tail(lib.intern(body))
            body = unit+body
        index = lib.intern(body)
        branches[start] = index
        return index

    entries = [compile_from(f"__{key}",0,i) for i,key in enumerate(LEADS)]
    for window,(slot,targets) in shared.items():
        lib.entries[slot] = window+b"\x4e\xf0"+pack("<8H",*(targets.get(i,1) for i in range(8)))
    require(emitted=={n for n in dialogue.catalog() if 25534<=n<=27362},"Missing protagonist lines")
    v.conclusions = branches
    lib.entries[v.labels["reactions"]] = v.blocks["reactions"] = b"\x4e\xf0"+pack("<8H",*entries)
