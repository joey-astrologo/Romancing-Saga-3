"""Rev 1 archive only. Carried selection indices and cross-event row limits."""
from dataclasses import replace
import struct

from . import event_menu_context as menus, event_rows, sfc, windows as w
from ..cartridge import require as check

VARIABLE_ROWS={0x916:(7,),0x93B:(6,),0x93C:(6,)}
METADATA={
    0x4F6:dict(confirmed_rows=9,queue_slots=9,unused_slot=8,unused_pair="2E2E",resume="FB54DB"),
    0x684:dict(confirmed_rows=3,second_selection_indices=[0,1],early_return_index=2),
}
EVENT_IDS=frozenset((*VARIABLE_ROWS,*METADATA))
ACTIONS=(0x4F8,0x738,0x4FA,0x4FB,0x4FC,0x737,0x73B,0x4FF)


def decode(rom,number,bounds,*,extra_forms,extra_gates):
    """Use only the exact Japanese scripts and their original directory."""
    check(number in EVENT_IDS and sfc.rev1(rom),"Expected reviewed Rev 1 menu")
    bank=sfc.BANKS[number//1024]
    p=bank+2*(number%1024)
    first,last=struct.unpack_from("<HH",rom,p-2)
    a,b=bank+2048+first,bank+2048+last
    check(bounds.get(number)==(a,b),"Changed menu bounds")
    forms=dict(extra_forms=extra_forms,extra_gates=extra_gates)

    def read(start,end,**kw):
        return menus.classify_gated(w.decode(rom,start,end,**forms,**kw))

    if number in VARIABLE_ROWS:
        result=read(a,b)
        helpers=range(0x917,0x91C) if number==0x916 else (0x93D,)
        contributed={0}
        for n in helpers:
            ops=menus.decode(rom,n,bounds,**forms)
            counts=event_rows.row_counts(ops)
            contributed={x+y for x in contributed for y in counts}
        table,=[o for o in result.values() if o.code==0x2F]
        local=table.options
        check(contributed==set(range(6)) and local==(2 if number==0x916 else 1),"Changed optional rows")
        limit=VARIABLE_ROWS[number][0]
        variants=((k+local,read(table.pc,b,inherited=True,initial_rows=k+local,initial_confirmed=0x27))
                  for k in contributed)
        tail=event_rows._same_layout(variants,limit)
        result[table.pc]=replace(table,options=limit)
        check({pc:o for pc,o in result.items() if pc>=table.pc}==tail,"Changed optional table roles")
    else:
        # The original 2F has one final 2E2E exit. Each earlier index
        # converges on a common path, observed independently in Mesen.
        queue=number==0x4F6
        cut=0x3B54C8 if queue else 0x3BD1F9
        result=read(a,cut)
        table,=[o for o in result.values() if o.code==0x2F]
        slots=[result[pc] for pc in table.successors()]
        expected=[0x37]*7+[0x4E,0x2E2E] if queue else [0x4E,0x4E,0x2E2E]
        check([op.code for op in slots]==expected,"Changed initial selection paths")
        check(all(op.successors()==(slots[-1].end,) for op in slots if op.code==0x4E),
              "Selection no longer skips final return")
        if queue:
            # C0:2EA3 advances by all nine pairs even though the last
            # position is never queued. Preserve the unused word exactly.
            check(rom[cut]==0x30 and struct.unpack_from(">9H",rom,cut+1)==(*ACTIONS,0x2E2E),
                  "Changed action queue")
            packet=w.Op(cut,0x30,(*ACTIONS,0x2E2E),table.options)
            result[cut]=packet
            check(packet.end==0x3B54DB,"Changed queue resume address")
            result.update(read(packet.end,b))
        else:
            # D3C1 stays at three, but only indices zero and one reach
            # this second 2F. Its options count denotes usable entries.
            result.update(read(cut,b,inherited=True,initial_rows=2,initial_confirmed=0x27))
            check(result[cut].code==0x2F and result[cut+1].code==w.DEST and
                  result[cut+1].args==(0x73C,) and result[cut+3].code==0x36 and
                  result[cut+3].args==(0xAD,0),"Changed carried selection")
    check(b"".join(op.encode()for op in result.values())==rom[a:b],"Changed event tail bytes")
    return result
