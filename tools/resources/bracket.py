"""Editable tournament views over the original assembly tables."""
from functools import partial

from ..cartridge import require
from ..tables import tournament_pairs
from .archive import Unit


def draws(data,positions):
    order = data["positions"]
    require(sorted(order)==positions,"Changed team pool")
    return bytes(order)


def matches(data):
    return dict(rounds=[[dict(left=a,right=b) for a,b in stage] for stage in tournament_pairs(data)])


def assemble(fields):
    result = bytearray()
    for i,stage in enumerate(fields["rounds"]):
        result.append(240+i)
        result.extend(b"\xff".join(bytes(match[side]) for match in stage for side in ("left","right")))
    result.append(244)
    require(matches(result)==fields,"Invalid pair structure")
    return bytes(result)


def views(image):
    for start,n,name,reader in ((0x5C256,8,"Open","PlaceOpenTeams"),(0x5C25E,4,"Seed","PlaceSeededTeams")):
        order = list(image[start:start+n])
        yield Unit("Tournament"+name+"Slots",0,start,start+n,dict(positions=order),
                   partial(draws,positions=sorted(order)),(reader,),"5K")
    yield Unit("TournamentPairs",0,0x5C51B,0x5C55E,matches(image[0x5C51B:0x5C55E]),
               assemble,("ReadTournamentPair",),"5K")


def treasury(scripts):
    """Resolve the 4L court fixtures against symbolic VM operands, including the repeated price."""
    levy = scripts["Event_914"]["script"]
    proposal = scripts["Event_95B"]["script"]
    rates = [r["value"] for r in levy if r.get("op")=="EventStoreByte" and r["scratch"]==16]
    def reserve(nodes):
        rows = []
        for i,r in enumerate(nodes):
            if r.get("op") in ("CheckReserveFunds","DebitReserveFunds"):
                prev = nodes[i-1]
                if prev.get("op")=="FillEventScratch" and prev["scratch"]==1 and len(prev["values"])==4:
                    rows.append(dict(at=r["at"],operation=r["op"],source=prev["at"],
                                     amount=int.from_bytes(bytes(prev["values"]),"little")))
        return rows
    prices = reserve(proposal)
    require(len(prices)==2 and prices[0]["amount"]==prices[1]["amount"] and
            [p["operation"] for p in prices]==["CheckReserveFunds","DebitReserveFunds"],"Proposal and debit disagree")
    require(len(rates)==3 and all(0<r<=51 for r in rates),"Invalid levy")
    return dict(rates=rates,proposal=prices,
                reserves={k:rows for k,s in scripts.items() if (rows:=reserve(s["script"]))})
