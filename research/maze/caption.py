"""One isolated display correction. The original and paged paths never import it."""
from pathlib import Path

from english.assembler import assemble
from english.combat import action
from research import require
from . import dialogue,episode,field,starts,trials
from .atlas import pointer
from .field import probe


def banner(text):
    cells,(top,bottom) = action(dialogue.font(),text)
    require(cells==5 and len(top)==len(bottom)==160,"Battle window width changed")
    return top+bottom


class Caption(episode.Episode):
    def __init__(self,tables,title):
        super().__init__(tables)
        self.title = title

    def link(self,cart):
        super().link(cart)
        p = cart.put(banner(self.title),"sphinx banner")
        code,_,_ = assemble(Path(__file__).with_suffix(".asm"),
                            ["-D",f"Art={p&65535}","-D",f"ArtBank={p>>16}"])
        self.draw = cart.put(code,"sphinx draw")
        cart.hook(0x2cc78,bytes.fromhex("22806260"),bytes([34])+pointer(self.draw),"sphinx call")


def observe(ext,vm,seed,title,tag):
    # Read the actual two strips after the draw. A frame sample alone can
    # miss the first attack because the initial battle clock varies.
    body = """
hook(0xc2cc7c,function()
    local d=emu.getState()["cpu.d"]
    if w(d+0xaa)==0x36e8 and b(d+0xac)==0xfd then
        record("title",hex(0x8440,160)..hex(0x8640,160))
    else
        record("other",w(d+0xaa))
    end
end)
"""
    source = starts.seed(seed,starts.cases(vm)["sphinx"])
    frames = list(range(2060,2461,20))
    rows,after = probe.run("caption-"+tag,7450,trials.buttons(trials.CHALLENGE),body=body,
        frames=frames,seed=source,raw=ext.raw,refresh=field.COLD,
        finish='record("end",w(0xd0a7),b(0xf505),b(0x76))')
    shown = [int(t) for kind,t,pixels in rows[:-1] if kind=="title" and bytes.fromhex(pixels)==banner(title)]
    require(shown and len(shown)==sum(row[0]=="title" for row in rows) and
            any(row[0]=="other" for row in rows) and source==after and
            rows[-1][2:]==["380","3","0"],"Incorrect guardian banner or victory")
    return dict(title=title,frames=shown,samples=frames,rom=probe.sha(ext.raw))


def contexts(ext,story):
    """Exercise the same action outside the room, group and actor filters."""
    from enhanced.tests.accessories import SETUP,assign,readers
    out = []
    for room,group,enemy,match in [(896,176,252,True),(592,176,252,False),
                                   (896,177,252,False),(896,176,91,False)]:
        code = (SETUP+assign(0x9aa,[232,54,253])+assign(0x94b,[10])+assign(0x97e,[5,1,5])+
                assign(0xd0a7,room.to_bytes(2,"little"))+assign(0x1306,[group])+
                assign(0x2000,[enemy,128])+f"""ldx.w #$36e8
ldy.w #16
lda.b #$fd
jsl.l ${story.draw:06x}
sta.w $3020
stx.w $3021
sty.w $3023""")
        w = readers(bytes(131072),0xc2,code,origin=0x3000,raw_base=ext.raw)
        require(w[0x3020:0x3025]==bytes.fromhex("fde8361000"),"Battle draw clobbered registers")
        actual = w[0x8440:0x84e0]+w[0x8640:0x86e0]
        require(actual==banner(story.title if match else "Corpse Moss"),"Action name leaked")
        out.append([room,group,enemy,match])
    return out
