"""Identify the original module reserves and recoverable half-glyphs."""
from english.detail import render,padding
from english.bold import Font
from .history import OUT,read,emit,fixture,require


def collect():
    data=(OUT/"observed.bin").read_bytes()
    folder=OUT/"collected"
    source=dict(money=["aurums,","aurum,"],move="Squall",
                tails=[[0x2f8da0,160,"Thomas?"],[0x2f8dc0,160,"Thomas."],[0x2f8de0,160,"Podorui"],
                       [0x534a80,192,"I'm Khalid."],[0x556880,192,"Sir Khalid,"],
                       [0x6a8740,256,"I'll go to Pidona"],[0x6aaf40,256,"to follow, Ellen."]])
    source["align"]=[[a,b-a,f] for a,b,f,*_ in read(OUT/"after_controls.json")["other"]
                     if b-a>=3 and not any(data[a:b])]
    source["align"]+=[[0x69a169,151,"strategy leader"],[0x69a235,203,"strategy leader"],
                      [0x5b50dc,36,"Squall"],[0x55a33f,28,"camp spaces"],[0x59e503,61,"Brook"],
                      [0x3d7657,25,"Juniper"],[0x6a0fc9,7,"Maple"]]
    rows=render(fixture(),Font(read(folder/"bold.json")),read(OUT/"plan.json")["metadata"]["skills"]["text"],
                read(folder/"controls.json")["names"],source)
    for name,p,buf,*_ in [*rows,*padding(source)]:
        require(data[p:p+len(buf)]==buf,f"{name} at {p:06x}")
    emit(folder/"detail.json",source)


if __name__=="__main__":
    collect()
