"""Private integration link. Preserve the 8H3a–c comparison image."""
from . import summit


class Script(summit.Script):
    integration = True


class Chapter(summit.Chapter):
    script = Script


# IDs here are native character IDs, independent of the New Game menu order.
LEADS = ("Julian","Ellen","Sarah","Thomas","Khalid","Mikhail","Monika","Katarina")
KEYS = tuple("yama-"+name.lower() if i else "yama" for i,name in enumerate(LEADS))
PORTRAITS = (1,4,5,3,6,2,0,108)


def scenarios(result,vm):
    from dataclasses import replace
    for i,key in enumerate(KEYS):
        if key not in result:
            result[key] = replace(result["yama"],captain=i,name=vm.names[i])
    # Start on Anna's west side. The east side is a dead end while the
    # isolated actor stands still. The house exit is to the southwest.
    result["lance"] = replace(result["anna"],x=39,sword_arts=True,gate=5,journey=True)


def position(b,start,actors):
    """Prepare disposable media only. Validate the portraits against new games."""
    from research import require
    if start.journey:
        b[actors+4] = 3
        b[0x231:0x233] = bytes((0xdd,0xdd))
    if start.captain<0:
        return
    lead = start.captain
    require(lead in range(1,8) and start.number==917,"Invalid finale captain")
    roster = list(b[2:248:41])
    visiting = lead not in roster
    p = 2+41*(5 if visiting else roster.index(lead))
    b[2:43],b[p:p+41] = b[p:p+41],b[2:43]
    if visiting:
        # Mikhail and Katarina are normally on the opening bench.
        # Borrow Monika's boosted test build, retire their reserve record.
        bench, = (j for j in range(0x2e3,0x6d3,48) if b[j]==lead)
        b[bench] = 255
        b[2:4] = bytes((lead,PORTRAITS[lead]))
    b[actors+19] = b[3]
    for i in range(8):
        flag = 12 if i==lead else 10 if i in b[2:248:41] else 0
        addr = 0x205+i//2
        shift = 0 if i%2 else 4
        b[addr] = (b[addr]&~(15<<shift))|(flag<<shift)
