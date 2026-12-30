"""Disposable 8G2 starts only. No paths to user SRAM or emulator profiles."""
from dataclasses import dataclass
from pathlib import Path
from tempfile import mkdtemp

from research import require
from . import board,ground,playtest
from .field import media
from .episode import PLACE

PROGRESS = 0x1ed+0x9b
VOICES = PROGRESS+2
ACTORS = 2730-773


@dataclass(frozen=True)
class Start:
    number: int
    x: int
    y: int
    flags: int
    voices: int = 0
    role: str = "member"
    muse: int = 13
    full: int = -1
    strong: bool = True
    actor: tuple = ()


def cases(vm):
    anna = (1,41,23,0x984,113)
    sphinx = (1,32,29,0xd00+vm.labels["sphinx"],89)
    ghost = (11,41,52,0xd00+vm.labels["wish"],6)
    def story(**kw):
        return Start(901,43,52,kw.pop('flags',7),12,actor=ghost,**kw)
    return {
        "anna":Start(144,43,23,0,actor=anna),
        "map":Start(896,32,60,1),
        "sphinx":Start(896,34,29,1,actor=sphinx),
        "floor1":Start(896,32,24,3),
        "encounter":Start(896,32,24,7),
        "khalid-member":story(),
        "khalid-lead":story(role="lead"),
        "khalid-away":story(role="away"),
        "nymph-retry":story(flags=15),
        "full-bag":story(full=0),
        "full-storage":story(full=9),
        "relay":Start(901,41,17,31,12),
        "resume":Start(896,32,24,63,12),
        "anna-before":Start(144,43,23,0,muse=12,actor=anna),
        "loss":Start(896,34,29,1,strong=False,actor=sphinx),
    }


def seed(julian,start):
    """Edit only the generated opening. Use a fresh sealed v5 packet."""
    data = board.donor(julian,start.number,start.x,start.y)
    old = media.page(data,0)
    b = bytearray(media.inspect(old,0))
    require(list(b[2:248:41])==[0,1,2,3,4,6] and b[0x110]==6,"Unexpected opening roster")
    if start.number>=896:
        b[261] = PLACE
    elif start.number==144:
        b[261] = 14
    b[PROGRESS] = start.flags
    b[VOICES] = start.voices<<4 | b[VOICES]&15
    b[0x248] = b[0x248]&240 | start.muse
    b[0x24b] |= 64
    b[0x1f5] = 240  # neighboring travel points for the map review
    b[ACTORS+4] = 2 if start.actor and start.x>start.actor[1] else 0
    if start.actor:
        slot,x,y,event,picture = start.actor
        p = ACTORS+24*slot
        # Start facing the only actor in the isolated review. Natural
        # room entry always uses the entire descriptor instead.
        b[p:p+24] = b[ACTORS:ACTORS+24]
        b[p+1] = 2
        b[p+4:p+7] = bytes((1,x,y))
        b[p+17:p+20] = event.to_bytes(2,'big')+bytes((picture,))
    if start.strong:
        # Accelerate review without changing battle code or enemy stats.
        for i in range(6):
            p = 2+41*i
            b[p+2:p+4] = (930).to_bytes(2,'little')
            b[p+5:p+7] = bytes((180,180))
            b[p+9:p+13] = sum(48<<j for j in (0,8,14,20,26)).to_bytes(4,'little')
            b[p+33] = 0x1a
            b[p+37:p+41] = bytes((0xa6,0xae,0xf7,0xf9))
    p = 2+4*41
    if start.role=="lead":
        b[2:43],b[p:p+41] = b[p:p+41],b[2:43]
        b[0x205] = 0xaa
        b[0x207] = 0xc0
        b[ACTORS+19] = 6
    elif start.role=="away":
        b[p:p+41] = b[p+41:p+82]
        b[p+41:p+82] = bytes([255])+bytes(40)
        b[0x110] = 5
        b[0x207] = 0
        # F31A is the first of six position indices. Monica moves from
        # reserve to Khalid's position. Leave the following mode intact.
        require(b[0x11a:0x120]==bytes([1,2,3,4,0,5]),"Unexpected formation")
    else:
        require(start.role=="member","Unknown party case")
    if start.full>=0:
        b[0x121:0x161] = bytes(v for i in range(32) for v in (i,1))
        b[0x1e8] = b[0x1e8]&240 | start.full
    if start.flags&16:
        b[0x121:0x123] = bytes((246,1))
    out = media.replace(data,0,media.packet(old,body=b))
    require(media.select(out)=={0:media.page(out,0)},"Unusable start")
    return out


def bundle(raw,julian,vm):
    root = playtest.ROOT
    require(root.resolve()==Path.cwd()/root,"Unexpected session root")
    root.mkdir(parents=True,exist_ok=True)
    folder = Path(mkdtemp(prefix="episode-",dir=root)).resolve()
    with (folder/"shared.sfc").open("xb") as cart:
        cart.write(raw)
    (folder/"shared.sfc").chmod(0o400)
    for i,(key,start) in enumerate(cases(vm).items()):
        path = playtest.export(key,raw,seed(julian,start),(start.x,start.y),bundle=folder,
                               episode=start)
        (folder/f"{i:02}-{key}.command").symlink_to(path.relative_to(folder))
    print(f"Use Continue and slot 1. Private launchers in {folder}")
    return folder
