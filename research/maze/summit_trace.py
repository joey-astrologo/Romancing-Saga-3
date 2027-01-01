"""Compare the event table and every reachable dialogue path in the linked finale."""
from contextlib import closing
import sqlite3
from research import checked, PRIVATE, require
from . import dialogue, eclipse, trials

ANCHORS = {19664:"<djump04>",19832:"mapJump d40in22,32,60,fade",
           20086:"setFlag $<fdfloor>$08",20100:"<djump04>",20101:"<go_entrance>",
           23262:"mapJump d40in1,32,26,1,fade",23353:"setBit $<fbtlst1>$81",
           23354:"eventBattle 182",23361:"<addsarah>",23376:"set2Byte $00#f901",
           23377:"getItem $00",23379:"sendWareHouse",23392:"setFlag $<fdtop>$0F",
           25336:"mapJump e08out2,48,32",25503:"mapJump d40in22,32,35"}
FLAGS = ("julian","ellen","sarah","thomas","harid","mikael","monika","kathy")


def windows(vm,lead,party):
    """Resolve the compiled 4E controls independently of the event compiler."""
    data = vm.blocks["reactions"]
    speaker = None
    for _ in range(512):
        if data==bytes((78,vm.labels["master"])):
            return
        if data.startswith(b"\x4e\xf0"):
            require(len(data)==18,"Invalid protagonist selector")
            data = vm.library.entries[trials.word(data,2+lead*2)]
        elif data.startswith(b"\x4e\xfb"):
            require(len(data)==4,"Incorrect tail length")
            data = vm.library.entries[trials.word(data,2)]
        elif data.startswith(b"\x4e\xff"):
            data = vm.library.entries[trials.word(data,3)] if data[2] in party else data[5:]
        elif data.startswith(b"\x4e\xf8"):
            data = data[6:]
        elif data.startswith(b"\x4e\xfe"):
            data = data[7:]
        elif data.startswith(b"\x2b"):
            data = data[2:]
        elif data.startswith(b"\x4b"):
            speaker = data[1]
            data = data[2:]
        else:
            require(data.startswith((b"\x28",b"\x4d\x28",b"\x4f\x1a\x28")),"Unexpected window")
            stop = data.index(b"\x2c\x2a")+2
            if data[0]!=40:
                require(data[stop:stop+2]==b"\x4f\x1d","Missing window reset")
                stop += 2
            yield bytes((75,speaker))+data[:stop]
            data = data[stop:]
    raise ValueError("Reaction did not reach the reward")


def audit(vm):
    path = checked(PRIVATE/"reference/work/rs3.sqlite")
    with closing(sqlite3.connect(path.resolve().as_uri()+"?mode=ro&immutable=1",uri=True)) as db:
        rows = list(db.execute("SELECT line,label,command FROM events WHERE line BETWEEN 19664 AND 27362 ORDER BY line"))
    cmd = {n:(s or "").split(";")[0].strip() for n,_,s in rows}
    require(all(cmd[n]==s for n,s in ANCHORS.items()),"Reference route changed")
    labels = {}
    for n,label,_ in rows:
        if n>=25534:
            labels.setdefault(label,n)
    branches = {cmd[n]:cmd[n+1][5:] for n in range(25509,25525,2)}
    paths,used = {},set()
    # Walk source flags, speaker changes and jumps directly by line number.
    # A captain is never also a companion.
    with dialogue.measured([]):
        for lead,flag in enumerate(FLAGS):
            cases = []
            for mask in range(16):
                party = {i for bit,i in enumerate((0,1,3,4)) if mask>>bit&1}
                if lead in party:
                    continue
                flags = {"checkFlag $<f"+FLAGS[i]+">$AA" for i in party}
                n = labels[branches["checkFlag $<f"+flag+">$CC"]]
                expected = []
                speaker = 0
                for _ in range(2000):
                    s = cmd[n]
                    if n in dialogue.catalog():
                        expected.append(eclipse.speech(speaker,n))
                        used.add(n)
                    if s.startswith("speak "):
                        actor = s.split(",")[0][6:]
                        speaker = 0 if actor=="npc 0" else eclipse.CAST[actor][1]
                    if s.startswith("checkFlag") and s not in flags:
                        n += 2
                    elif s=="goto __3500":
                        break
                    elif s.startswith("goto "):
                        n = labels[s[5:]]
                    else:
                        n += 1
                else:
                    raise ValueError("Source path did not terminate")
                require(expected and list(windows(vm,lead,party))==expected,
                        f"Wrong reaction for {lead} / {party}")
                cases.append((mask,len(expected)))
            paths[flag] = cases
    require(used=={n for n in dialogue.catalog() if 25534<=n<=27362},"Inaccessible text")
    return dict(anchors=list(ANCHORS),paths=paths,lines=len(used),variants=sum(map(len,paths.values())))
