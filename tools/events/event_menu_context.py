"""Caller-derived menus for the Japanese Rev 1 archive only."""
from dataclasses import replace
import struct

from . import sfc, windows as w
from ..cartridge import require as check

# Event -> (caller, offset of 25 in caller, already drawn rows, fixed 2F width).
# 4C4 is entered via a call immediately following 25 in both 4C2 and 684.
BRANCHES={
    0x4C5:(0x4C4,None,0,2),0x4C6:(0x4C4,None,0,2),
    0x5A8:(0x5A7,0x5D,0,2),0x5A9:(0x5A7,0x5D,0,2),
    0x5F8:(0x5F5,0x24,1,3),0x5FA:(0x5F6,0x27,1,3),
    0x67C:(0x67E,4,1,2),0x728:(0x725,0x1C,1,2),0x763:(0x762,4,1,2),
    0x939:(0x937,0x29,0,3),0x93A:(0x937,0x29,0,3),
    0xA05:(0xA04,0x25,1,2),0xA0C:(0xA08,0x15,1,2),
}
BATTLE=(0xAB1,0xAB4,0xAB9,0xABC,0xABE,0xAC1,0xAC3,0xAC5,0xAC8)
SHOP=(*range(0x863,0x86C),0x86D,*range(0x873,0x87B))
CALLERS={**{n:(0x916,) for n in range(0x917,0x91C)},0x93D:(0x93B,0x93C),
         0x947:(0x944,),0x949:(0x945,),0x94B:(0x946,),0xA76:(0xA75,),0xA8E:(0xA8D,)}
EVENT_IDS=frozenset((*BRANCHES,*SHOP,*BATTLE,*CALLERS,0x85D,0x882))
# Already decodable as bytes, but the counts in their local 2F metadata
# exclude rows contributed by other events. They are not safe control flow.
CONTEXT_DEPENDENT=frozenset((0x916,0x93B,0x93C))
HELD={0x684:"A second 2F has no verified row context",
      **{n:"Conditional local rows and a second menu opened in 94F" for n in (0x944,0x945,0x946)},
      **{n:"Row total depends on the preceding loop" for n in (0xA77,0xA8F)},
      0xB2D:"B2E may return after different numbers of rows"}


def _incoming(ops,pc):
    return [o for o in ops.values() if pc in o.successors()]


def classify_gated(ops):
    """Return an archive copy with gate-only second slots recorded as transfers.

    Inspect all incoming edges before making any replacements. If a pair
    can also be reached by fallthrough or a skip it keeps the CALL form.
    """
    result=ops.copy()
    alternate,other=set(),set()
    for op in ops.values():
        if op.code in w.GATES or op.extra_gate:
            other.add(op.end)
            alternate.add(op.end+2)
        else:
            other.update(op.successors())
    for pc in alternate-other:
        if pc in ops and ops[pc].code==w.CALL:
            result[pc]=replace(ops[pc],code=w.DEST)
    return result


def _table(ops,width):
    choices=[op for op in ops.values() if op.code==0x2F]
    check(len(choices)==1 and choices[0].options==width,"Unexpected inherited menu width")
    table=choices[0]
    check(all(x in ops for x in table.successors()),"Missing table entry")
    return table


def _rows(ops,count,*,local_opener):
    rows=list(ops.values())
    check([op.code for op in rows if op.code in (0x25,0x26,0x27,0x2F,0x30,0x31)]
          ==([0x25] if local_opener else [])+[0x26]*count+[0x27]
          and [op.code for op in rows[-3:]]==[0x27,0x2A,0x2A],"Changed menu return")


def _branch(ops,opener,target,carry):
    """Follow the menu from its opener through both sides of every gate."""
    first=min(ops) if opener is None else min(ops)+opener
    check(first in ops and (opener is None or ops[first].code==0x25),"Missing menu opener")
    reached={first:{0}}
    entries={pc for pc,o in ops.items() if o.code==w.DEST and o.args==(target,)}
    check(len(entries)=={0x728:3,0xA05:2}.get(target,1),"Missing inherited choice transfer")
    witnesses=set()
    for pc,op in ops.items():
        if pc>max(entries):
            break
        for rows in reached.get(pc,()):
            if op.code in (0x27,0x31,0x2F,0x30):
                continue
            if op.code==w.DEST:
                if op.args==(target,):
                    check(rows==carry,"Inconsistent incoming rows")
                    witnesses.add(pc)
                continue
            if op.code==w.CALL:
                check(op.args==(0xB4D,),"Unverified helper between opener and branch")
            if op.code==0x25:
                check(pc==first,"Second menu opener")
            for successor in op.successors():
                reached.setdefault(successor,set()).add(rows+(op.code==0x26))
    check(witnesses==entries,"Unproven inherited choice transfer")


def decode(rom,number,bounds,*,extra_forms,extra_gates):
    """Return ordinary Op objects only after verifying this event's witnesses."""
    check(number in EVENT_IDS,"Unreviewed event menu")
    check(sfc.rev1(rom),"Expected Japanese Rev 1")

    def span(n):
        bank=sfc.BANKS[n//1024]
        p=bank+2*(n%1024)
        left=struct.unpack_from("<H",rom,p-2)[0] if n%1024 else 0
        right=struct.unpack_from("<H",rom,p)[0]
        check(bounds.get(n)==(bank+2048+left,bank+2048+right),"Changed menu pointer bounds")
        return bounds[n]

    def read(n,*,length=None,**context):
        a,b=span(n)
        if length is not None:
            check(0<length<=b-a,"Menu witness outside event")
            b=a+length
        return classify_gated(w.decode(rom,a,b,extra_forms=extra_forms,extra_gates=extra_gates,**context))

    def returned_shop():
        ops=read(0x882,returns_menu=True)
        _rows(ops,2,local_opener=True)
        # The funds check chooses a skip to 25, or a transfer to 884.
        a,_=span(0x882)
        check(ops[a+32].code==0x3D and ops[a+32].args==(0xEF00,)
              and ops[a+52].code==0x4C and ops[a+53].successors()==(a+57,)
              and ops[a+55].code==w.DEST and ops[a+55].args==(0x884,)
              and ops[a+57].code==0x25,"Changed shop return paths")
        return ops

    if number==0x882:
        return returned_shop()
    if number in SHOP:
        returned_shop()
        ops=read(number,inherited=True,shared_rows={0x882:2})
        table=_table(ops,2)
        sources=_incoming(ops,table.pc)
        check(len(sources)==1 and sources[0].code==w.CALL and sources[0].args==(0x882,),
              "Missing shop menu call")
        return ops
    if number in BATTLE or number==0x85D:
        _rows(read(0x95F,inherited=True,returns_menu=True),4,local_opener=False)
        parent=read(0xAAC,shared_rows={0x95F:4})
        _table(parent,4)
        a,_=span(0xAAC)
        transfers=[o.pc for o in parent.values() if o.code==w.DEST and o.args==(number,)]
        check(parent[a+12].code==0x25 and parent[a+65].code==w.CALL and len(transfers)==1
              and parent[a+65].args==(0x95F,) and (transfers[0]>a+65)==(number==0x85D),
              "Changed battle transfer")
        if number==0x85D:
            ops=read(number,inherited=True,initial_rows=4,initial_confirmed=0x27)
        else:
            _branch(parent,12,number,0)
            ops=read(number,inherited=True,shared_rows={0x95F:4})
            first=ops[min(ops)]
            check(first.code==w.CALL and first.args==(0x95F,),"Missing battle menu return")
        _table(ops,4)
        return ops
    if number in BRANCHES:
        parent,opener,carry,width=BRANCHES[number]
        if parent==0x4C4:
            for n in (0x4C2,0x684):
                initial=read(n,length=38)
                a,_=span(n)
                check(initial[a+9].code==0x25 and initial[a+10].code==w.CALL
                      and initial[a+10].args==(parent,),"Missing 4C4 opener")
        if parent==0xA04:
            check(all(o.code in (0x40,0x41,0x4F3B,0x4F22,0x4F28,0x4F2C)
                      for o in read(0xB4D).values()),"Changed B4D helper")
        _branch(read(parent),opener,number,carry)
        ops=read(number,inherited=True,initial_rows=carry)
        _table(ops,width)
        return ops

    # These routines can contribute a variable number of rows. They contain
    # no 2F. Do not use the number of 26 bytes to infer a caller's table.
    for n in CALLERS[number]:
        a,b=span(n)
        if n in (0xA75,0xA8D):
            head=read(n,length=b-a-4)
            check(list(head.values())[-1].code==0x3C and
                  rom[b-4:b]==b"\x25\x32"+number.to_bytes(2,"big"),"Changed row-loop opener")
        elif n in (0x944,0x945,0x946):
            # Decode through the two calls only. All possible first-choice
            # entries land on known op boundaries in this prefix.
            end=139 if n==0x946 else 137
            calls=list(read(n,length=end).values())[-2:]
            check([(o.code,o.args)for o in calls]==[(w.CALL,(0x94F,)),(w.CALL,(number,))],
                  "Missing conditional rows")
            x,y=span(0x94F)
            check(list(read(0x94F,length=y-x-1).values())[-1].code==0x24 and rom[y-1]==0x25,
                  "Missing shared opener")
        else:
            parent=read(n)
            opener=a+(14 if n==0x916 else 4)
            check(parent[opener].code==0x25,"Missing conditional opener")
            calls=range(0x917,0x91C) if n==0x916 else (0x93D,)
            for i,target in enumerate(calls):
                op=parent[opener+1+2*i]
                check(op.code==w.CALL and op.args==(target,),"Missing row helper")
    ops=read(number,inherited=True,returns_rows=True)
    check(not any(o.code in (0x25,0x27,0x2F,0x30,0x31) for o in ops.values()),"Unexpected table in helper")
    return ops
