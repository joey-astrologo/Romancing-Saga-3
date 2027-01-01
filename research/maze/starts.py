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
KNOWN_ARTS = PROGRESS+5  # F50A, one bit per art, high bit first
SWORD_ARTS = (47,50,23,27)  # Bullrush, Scattered Petals, Gale Slash, Doppelslasher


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
    family: int = 0
    identity: int = 0
    gate: int = -1
    echoes: int = 0
    vault: int = -1
    sword_arts: bool = False
    training: bool = False
    third: int = 0
    pending: int = 0
    elephant: int = -1
    expert: int = -1
    name: str = ""
    fourth: int = 0
    shard: int = -1
    revisit: bool = False
    master: int = -1
    finale: int = -1
    captain: int = -1
    journey: bool = False


def cases(vm):
    anna = (1,41,23,0x984,113)
    sphinx = (1,32,29,0xd00+vm.labels["sphinx"],89)
    ghost = (11,41,52,0xd00+vm.labels["wish"],6)
    def story(**kw):
        return Start(901,43,52,kw.pop('flags',7),12,actor=ghost,**kw)
    result = {
        "anna":Start(144,43,23,0,actor=anna),
        "map":Start(896,32,60,1,actor=sphinx if getattr(vm,"fixed_patrols",False) else ()),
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

    if getattr(vm,"second",False):
        def memory(**options):
            return Start(906,48,53,63,12,actor=(7,46,53,0xd00+vm.labels["family"],18),**options)
        result.update({
            "floor6":Start(901,41,17,63,12),
            "tatyana-away":memory(),
            "tatyana-member":memory(identity=18),
            "tatyana-alias":memory(identity=33),
            "taotie-retry":memory(family=32),
            "taotie-loss":memory(strong=False),
            "ring-storage":memory(vault=0),
            "ring-pending":memory(vault=9),
            "seal-low":Start(906,46,17,63,12,family=160,gate=4,echoes=12),
            "seal-open":Start(906,46,17,63,12,family=160,gate=5,echoes=12),
            "point2":Start(896,32,24,191,12,family=160,gate=4,echoes=12),
            "floor5-arts":story(sword_arts=True,training=not getattr(vm,"third",False)),
        })
    if getattr(vm,"third",False):
        def late(n,x,y,third=32,**kw):
            return Start(n,x,y,191,12,family=160,gate=5,echoes=12,third=third,
                         sword_arts=kw.get("strong",True),**kw)
        def child(**kw):
            return late(911,64,59,56,actor=(11,62,59,3328+vm.labels["child"],8),**kw)
        result.update({
            "boy-open":late(906,46,17,0),
            "boy-present":late(906,46,17,0,identity=9),
            "sarah":late(906,46,17,0,role="sarah"),
            "boy-space":late(906,46,17,0,role="away"),
            "floor11":late(907,11,87),
            "point2-ready":late(896,32,24),
            "boy-away":child(elephant=1),
            "boy-member":child(identity=9,elephant=2),
            "boy-retry":child(pending=32,elephant=1),
            "expert-storage":child(expert=0),
            "expert-pending":child(expert=9),
            "point3-seal":late(911,62,17,120),
            "point3":late(896,32,24,248),
            "wanderlust-loss":Start(911,64,59,191,12,actor=(11,62,59,3328+vm.labels["child"],8),
                                    family=160,gate=5,echoes=12,third=56,strong=False),
        })
    if getattr(vm,"fourth",False):
        from dataclasses import replace
        def forest(**kw):
            return late(916,64,49,248,fourth=192,actor=(11,62,49,3328+vm.labels["woods"],8),**kw)
        result.update({
            "floor16":late(912,112,30,248),
            "woods-away":forest(),
            "woods-member":forest(identity=9),
            "woods-retry":forest(revisit=True),
            "shard-storage":forest(shard=0),
            "shard-pending":forest(shard=99),
            "point4-seal":late(916,62,17,248,fourth=196),
            "point4":late(896,32,24,248,fourth=198),
            "zahhak-loss":forest(strong=False),
            "woods-sarah":forest(role="sarah"),
        })
        if getattr(vm,"summit",False):
            from .summit import DONE,PENDING
            def top(**kw):
                marker = () if kw.get("finale") else (1,32,33,3328+vm.labels["summit"],74)
                return late(917,32,35 if not marker else 34,248,fourth=198,actor=marker,**kw)
            result.update({
                "summit-seal":late(916,62,17,248,fourth=196,role="sarah"),
                "yama":top(),
                "yama-sarah":top(role="sarah"),
                "yama-loss":top(strong=False),
                "master-storage":top(master=0),
                "master-full":top(master=9),
                "summit-cleared":top(finale=DONE),
                "master-claim":top(finale=PENDING),
                "summit-early":replace(top(),family=32),
            })
        for k,row in result.items():
            lead = {"sarah":2,"lead":4}.get(row.role,0)
            if getattr(vm,"summit",False) and row.finale<0:
                row = replace(row,finale=0)
            result[k] = replace(row,name=vm.names[lead])
    if getattr(vm,"integration",False):
        from .integration import scenarios
        scenarios(result,vm)
    return result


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
        hp,level = (650,26) if start.training else (930,48)
        for i in range(6):
            p = 2+41*i
            b[p+2:p+4] = hp.to_bytes(2,'little')
            b[p+5:p+7] = bytes((180,180))
            b[p+9:p+13] = sum(level<<j for j in (0,8,14,20,26)).to_bytes(4,'little')
            b[p+33] = 0x1a
            b[p+37:p+41] = bytes((0xa6,0xae,0xf7,0xf9))
            if start.sword_arts:
                # Keep the opening arts and at least one empty slot for sparks.
                book = b[p+17:p+25]
                n = len(book.rstrip(b"\xff"))
                require(n+len(SWORD_ARTS)<8 and b[p+35]==255,"No room for sword loadout")
                b[p+17+n:p+17+n+len(SWORD_ARTS)] = bytes(SWORD_ARTS)
                b[p+35] = 17  # Dragon Scale Blade in the empty third slot
    if start.sword_arts:
        require(start.strong,"Sword start requires the review equipment")
        for art in SWORD_ARTS:
            b[KNOWN_ARTS+art//8] |= 128>>(art%8)
    p = 2+4*41
    if start.role=="sarah":
        p = 2+41*2
        b[2:43],b[p:p+41] = b[p:p+41],b[2:43]
        b[0x205] = 0xaa
        b[0x206] = 0xca
        b[ACTORS+19] = b[3]
    elif start.role=="lead":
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
    if start.identity in (9,32):
        b[2+41*5:4+41*5] = bytes((start.identity,8))
        b[0x209] = (b[0x209]&240)|10
        if start.number in (911,916) and start.actor:
            # Reserve the second Boy for the party-member staging, hidden
            # until the event. The marker itself always occupies slot 11.
            pos = ACTORS+12*24
            b[pos:pos+24] = b[pos-24:pos]
            b[pos+5:pos+7] = bytes((1,1))
    elif start.identity:
        require(start.identity in (18,*range(33,41)),"Unknown Tatyana alias")
        b[2+41*5] = start.identity
        b[0x20e] = (b[0x20e]&15)|160
    if start.gate>=0:
        b[0x233] = (b[0x233]&15)|(start.gate<<4)
    if start.echoes:
        b[PROGRESS-4] = (b[PROGRESS-4]&7)|8|(start.echoes<<4)
    if start.family:
        b[PROGRESS+1] = b[PROGRESS+1]&31|start.family
        if start.family&128:
            b[0x123:0x125] = bytes((247,1))
            b[PROGRESS-43] |= 32
    if start.vault>=0:
        b[0x123:0x161] = bytes(v for i in range(1,32) for v in (i,1))
        b[0x1e8] = b[0x1e8]&15 | start.vault<<4
    if start.third:
        b[PROGRESS-8] = (b[PROGRESS-8]&1)|start.third
        b[PROGRESS-2] = (b[PROGRESS-2]&31)|start.pending
        if start.third&64:
            b[0x125:0x127] = bytes((248,1))
    if start.elephant>=0:
        b[0x214] = (b[0x214]&15)|(start.elephant<<4)
    if start.expert>=0:
        b[0x125:0x161] = bytes(v for i in range(2,32) for v in (i,1))
        b[0x1e9] = b[0x1e9]&240 | start.expert
    if start.name:
        require(len(start.name)==16,"Invalid protagonist field")
        b[248:256] = bytes.fromhex(start.name)
    if start.revisit:
        b[PROGRESS-26] |= 4
    if start.fourth:
        b[PROGRESS-16] = (b[PROGRESS-16]&15)|(start.fourth&240)
        b[PROGRESS-4] |= start.fourth&6
        if start.fourth&4:
            b[0x127:0x129] = bytes((242,1))
    if start.shard>=0:
        b[0x127:0x161] = bytes(v for i in range(3,32) for v in (i,1))
        require(0<=start.shard<=99,"Invalid Deathshard count")
        b[0x1e6] = (b[0x1e6]&240)|(start.shard&15)
        old = bytearray(old)
        old[0xf26] = start.shard&240
    if start.finale>=0:
        from .summit import DONE, PENDING, STATE
        require(start.finale in (0,DONE,PENDING),"Invalid summit state")
        p = PROGRESS+(STATE-0xf505)
        b[p] = (b[p]&~(DONE|PENDING))|start.finale
        if start.strong:
            for row in range(6):
                i = 2+41*row
                b[i+40] = 0xf8
                if not start.journey and start.number!=917 and not start.fourth&4:
                    continue
                # Stacked defenses for rapid finale review only. Avoid
                # equipping a Master Ring before the actual award.
                b[i+37:i+41] = bytes((0x7f,0x66,0xa6,0xf8))
                b[i+9:i+13] = sum(50<<j for j in (0,8,14,20,26)).to_bytes(4,"little")
        if start.finale==DONE:
            b[0x129:0x12b] = bytes((249,1))
        if start.master>=0:
            b[0x129:0x161] = bytes(v for i in range(4,32) for v in (i,1))
            b[0x1e9] = (b[0x1e9]&15)|(start.master<<4)
    if start.captain>=0 or start.journey:
        from .integration import position
        position(b,start,ACTORS)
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
    ports = playtest.controllers() if getattr(vm,"fourth",False) else None
    for i,(key,start) in enumerate(cases(vm).items()):
        path = playtest.export(key,raw,seed(julian,start),(start.x,start.y),bundle=folder,
                               episode=start,ports=ports)
        (folder/f"{i:02}-{key}.command").symlink_to(path.relative_to(folder))
    print(f"Use Continue and slot 1. Private launchers in {folder}")
    return folder
