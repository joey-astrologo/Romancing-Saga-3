"""Japanese archive only. Prove row ranges where an event supplies part of a menu."""
from dataclasses import replace
import struct

from . import event_menu_context as context, sfc, windows as w
from ..cartridge import require as check

# A 2F selects the start of an instruction. For these five records, the
# instruction stream is identical for every supported row count. Its
# options field stores the upper bound, never a claim about live choices.
VARIABLE_ROWS={0x565:(6,),0xB2D:(6,),0x944:(4,4),0x945:(4,4),0x946:(4,4)}
LOOPS={0xA75:0xA76,0xA8D:0xA8E}
CONDITIONAL={0x944:0x947,0x945:0x949,0x946:0x94B}
MEMBERS={0xB2E:5,0xB2F:6}
EVENT_IDS=frozenset((0x94F,*LOOPS,*MEMBERS,*VARIABLE_ROWS))


def row_counts(ops):
    """Enumerate both gate outcomes until confirmation, early return or end.

    The input starts at the opener, or at a helper's first instruction
    with zero contributed rows. Calls and external exits are out of scope.
    """
    incoming={min(ops):{0}}
    counts=set()
    for pc,op in ops.items():
        values=incoming.pop(pc,set())
        if not values:
            continue
        if op.code in (0x2E,0x2E2E,0x27,0x31):
            counts.update(values)
            continue
        check(op.code not in (w.CALL,w.DEST,0x2F,0x30,0x32,0x42,0x43) and not op.grant_jumps,
              "Unexpected transfer while counting menu rows")
        if op.code==0x25:
            check(pc==min(ops),"Nested row opener")
        if op.code==0x26:
            values={v+1 for v in values}
        for target in op.successors():
            check(target>pc,"Unsupported cycle in menu rows")
            incoming.setdefault(target,set()).update(values)
    counts.update(incoming.pop(ops[max(ops)].end,set()))
    check(not incoming and counts,"Split or missing row path")
    return counts


def _same_layout(versions,limit):
    """Require identical physical instructions, arguments and call/destination tags."""
    result=None
    widths=set()
    for count,ops in versions:
        widths.add(count)
        tables=[op for op in ops.values() if op.code==0x2F]
        check(len(tables)==1 and tables[0].options==count and 0<count<=limit,"Unexpected menu width")
        table=tables[0]
        check(all(pc in ops for pc in table.successors()),"Unmapped variable menu entry")
        candidate=ops.copy()
        candidate[table.pc]=replace(table,options=limit)
        if result is None:
            result=candidate
        check(candidate==result,"Row count changes instruction boundaries or roles")
    check(result is not None and limit in widths,"Unproven row limit")
    return result


def decode(rom,number,bounds,*,extra_forms,extra_gates):
    """Return reviewed archive instructions without changing gameplay decoding."""
    check(number in EVENT_IDS and sfc.rev1(rom),"Expected a reviewed Japanese Rev 1 menu")
    formats=dict(extra_forms=extra_forms,extra_gates=extra_gates)

    def span(n):
        bank=sfc.BANKS[n//1024]
        pos=bank+2*(n%1024)
        first,last=struct.unpack_from("<HH",rom,pos-2)
        check(bounds.get(n)==(bank+2048+first,bank+2048+last),"Changed row-event pointer bounds")
        return bounds[n]

    def read(a,b,**options):
        return context.classify_gated(w.decode(rom,a,b,**formats,**options))

    def helper(n):
        return context.decode(rom,n,bounds,**formats)

    def opener(n):
        # 94F returns immediately after 25. A75/A8D jump after opening.
        a,b=span(n)
        pos=b-(1 if n==0x94F else 4)
        ops=read(a,pos)
        check(rom[pos]==0x25 and ops[max(ops)].end==pos,"Missing final opener")
        ops[pos]=w.Op(pos,0x25)
        if n==0x94F:
            check(ops[pos-1].code==0x24 and ops[pos-5].code==0x3C,"Changed 94F opener")
        else:
            dest=LOOPS[n]
            jump=read(pos+1,b)
            check(ops[pos-4].args==(5,1,0x25) and len(jump)==1
                  and jump[pos+1].code==0x32 and jump[pos+1].args==(dest,),"Changed loop opener")
            ops.update(jump)
            loop=helper(dest)
            check(loop[max(loop)].code==w.DEST and loop[max(loop)].args==(dest,),"Changed row loop")
        return ops

    def members(n):
        a,b=span(n)
        ops=read(a,b,returns_rows=True)
        check(ops[a+7].code==0x25,"Missing member opener")
        counts=row_counts({pc:op for pc,op in ops.items() if pc>=a+7})
        check(counts==set(range(1,MEMBERS[n]+1)),"Changed member returns")
        return ops,counts

    def selector():
        a,b=span(0x566)
        ops=read(a,b)
        check(ops[a].code==0x33 and ops[a].args==(0xB1,0) and
              [(op.code,op.args) for op in list(ops.values())[1:]]==
              [(w.DEST,(0xB2F,)),(w.DEST,(0xB2E,))],"Changed member selector")
        return members(0xB2F)[1] | members(0xB2E)[1]

    a,b=span(number)
    if number==0x94F:
        for n in CONDITIONAL.values():
            helper(n)  # verifies the 94F call immediately before this helper
        result=opener(number)
    elif number in LOOPS:
        result=opener(number)
    elif number in MEMBERS:
        selector()
        result=members(number)[0]
    else:
        limits=VARIABLE_ROWS[number]
        if number in CONDITIONAL:
            n=CONDITIONAL[number]
            cut=a+(139 if number==0x946 else 137)
            prefix=read(a,cut)
            check([(op.code,op.args) for op in list(prefix.values())[-2:]]==
                  [(w.CALL,(0x94F,)),(w.CALL,(n,))],"Changed second menu calls")
            # Every branch through the first opener registers 1–4 rows.
            rows=row_counts({pc:op for pc,op in prefix.items() if pc>=a+0x3D})
            check(prefix[a+0x3D].code==0x25 and rows=={1,2,3,4},"Changed first menu paths")
            table,=[op for op in prefix.values() if op.code==0x2F]
            original={pc:op for pc,op in prefix.items() if pc>=table.pc}
            variants=((k,read(table.pc,cut,inherited=True,initial_rows=k,initial_confirmed=0x27)) for k in rows)
            check(_same_layout(variants,limits[0])==original,"Changed first menu layout")
            opener(0x94F)
            incoming=row_counts(helper(n))
            check(incoming=={0,1,2,3},"Changed optional rows")
            appended=1
        else:
            cut=a+(27 if number==0x565 else 2)
            prefix=read(a,cut)
            dest=0x566 if number==0x565 else 0xB2E
            check(prefix[cut-2].code==w.CALL and prefix[cut-2].args==(dest,),"Changed member menu call")
            if number==0x565:
                # The 25 here is the last argument of 3C. The callee opens.
                check(prefix[a+21].code==0x3C and prefix[a+21].args==(0,2,0x25),"Changed member window")
                incoming=selector()
                appended=0
            else:
                incoming=members(dest)[1]
                appended=1
        variants=((k+appended,read(cut,b,inherited=True,initial_rows=k)) for k in incoming)
        result={**prefix,**_same_layout(variants,limits[-1])}
        check(tuple(op.options for op in result.values() if op.code==0x2F)==limits,"Wrong row limits")
    check(b"".join(op.encode() for op in result.values())==rom[a:b],"Changed Japanese menu bytes")
    return result
