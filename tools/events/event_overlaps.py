"""Rev 1 archive-only records with overlapping or external destinations."""
from . import windows as w
from ..cartridge import require as check, sha

# Every alternative listed here is selected by a specific instruction. These
# offsets are NOT safe to move just because the linear records round-trip.
EVENT_IDS=frozenset((0x08C,0x414,0x51F,0xBAC))
EDGES={
    0x08C:((0x3A2C2B,0x3A2C30,"glyph"),(0x3A2C2E,0x3A2C33,"destination")),
    0x414:((0x3B0F3A,0x3B0F40,"destination"),(0x3B0F3C,0x3B0F40,"destination"),
           (0x3B0F3C,0x3B0F42,"window")),
    0x51F:((0x3B61C2,0x3B61C7,"outside"),),
    0xBAC:((0x3CDBBD,0x3CDBC2,"outside"),),
}


def decode(rom,number,bounds,*,extra_forms,extra_gates):
    a,b=bounds[number]
    def read(start,end):
        return w.decode(rom,start,end,extra_forms=extra_forms,extra_gates=extra_gates)
    def op(pc,code,*args):
        return w.Op(pc,code,args)
    if number==0x414:
        check(rom[0x3b1a:0x3b1c]==b"\x1f\x2e" and sha(rom[0x2e1f:0x2ea3])==
              "d7ed4f6215e74c62a8119f598233b79c5030bdab6581fbe628e2f3d45f9fafc2",
              "Changed grant handler")
        ops=read(a,0x3B0F32)
        for i in range(6):
            p=0x3B0F32+2*i
            ops[p]=op(p,0x42,int(i>=4))
        ops.update(read(0x3B0F3E,b))
        check(ops[0x3B0F3E].args==(0,1,60,1),"Changed embedded grant")
    else:
        check(rom[0x3afc:0x3afe]==b"\x5f\x2f" and sha(rom[0x2f5f:0x2fc1])==
              "8dca98e5b60e397db89a1ecf56447379a72a051015acb1efd18ace7d08848225",
              "Changed flag handler")
        if number==0x08C:
            ops={a:op(a,0x33,0x37,0xCC),a+3:op(a+3,0x33,0x31,0xCC),**read(a+6,b)}
        elif number==0x51F:
            ops=read(a,b-5)
            ops[b-5]=op(b-5,0x33,0xB0,0x77)
            ops[b-2]=op(b-2,w.DEST,0x520)
        elif number==0xBAC:
            ops=read(a,a+6)
            ops[a+6]=op(a+6,0x33,0xA9,1)
            ops[a+9]=op(a+9,0x75)
            ops[a+10]=op(a+10,0x2E)
            ops[b-4]=op(b-4,0x33,0xA9,0x45)
            ops[b-1]=op(b-1,0x7B)
        else:
            raise ValueError("Not an overlapping record")
    check(b"".join(i.encode() for i in ops.values())==rom[a:b],"Changed overlapping script")
    edges=[]
    for source,target,kind in EDGES[number]:
        check(target in ops[source].successors() and target not in ops,"Wrong alternative slot")
        edge=dict(source=source,target=target,kind=kind)
        if kind=="outside":
            check(target==b+(number==0xBAC) and rom[target]==(0x33 if number==0xBAC else 0x4C),
                  "Unexpected external cursor")
        elif kind=="destination":
            dest=int.from_bytes(rom[target:target+2],"big")
            check(dest==(0xED if number==0x08C else 0x301),"Wrong embedded transfer")
            edge["event"]=dest
        else:
            alternate=read(target,target+(1 if kind=="glyph" else 4))
            item,=alternate.values()
            check((item.code,item.args)==((0xcc,()) if kind=="glyph" else (0x3C,(1,0x17,0x20)))
                  and item.end in ops,"Missing rejoin")
            edge["op"]=[item.code,list(item.args)]
        edges.append(edge)
    return ops,edges


LOOPS=(0xA77,0xA8F)


def loop(rom,number,bounds,*,extra_forms,extra_gates):
    """Serialize the linear form. Do not infer how many rows the game permits."""
    from . import event_rows, event_menu_context
    check(number in LOOPS,"Unknown loop")
    a,b=bounds[number]
    def variant(n):
        ops=w.decode(rom,a,b,inherited=True,initial_rows=n,extra_forms=extra_forms,extra_gates=extra_gates)
        return event_menu_context.classify_gated(ops)
    ops=event_rows._same_layout(((n+1,variant(n)) for n in range(6)),6)
    table,=[o for o in ops.values() if o.code==0x2F]
    aligned=table.successors()
    check([ops[p].code for p in aligned]==[0x37]*5+[0x33],"Wrong first six aligned slots")
    pos=aligned[-1]+2
    check(pos not in ops and ops[aligned[-1]].args==(0xb1,0x55)
          and ops[pos+1].code==w.DEST and ops[pos+1].args==(number+1,),
          "Missing alternate seventh entry")
    # With a forced seventh row, the second operand of the 33 gate is
    # read as a glyph. Its successor is a regular call in this interpretation.
    alt=w.decode(rom,pos,pos+3)
    check([op.code for op in alt.values()]==[0x55,w.CALL] and alt[pos+1].args==(number+1,),
          "Changed overlapping loop entry")
    return ops,dict(linear_slots=6,runtime_limit=None,overlap_index=6,pc=pos,
                    alternate=[[0x55,[]],[w.CALL,[number+1]]])
