"""Import paired DMA jobs and rederive their lookup tables."""
from struct import iter_unpack
from tools.cartridge import require
from english import commands
from english.bold import Font
from .history import OUT,read,emit


def collect():
    data=(OUT/"observed.bin").read_bytes()
    folder=OUT/"collected"
    tables={}
    for p,n in commands.ROWS.items():
        origin=p+(p!=0x689a20)
        tables[p]=[[src,actor,(org-1028)//512,w,amt+1,art,size,wait]
                   for src,actor,org,w,amt,dest,art,size,wait in iter_unpack("<9H",data[origin:origin+18*n])]
    early=[[row,w,amt+1,art,wait] if first else None for first,w,org,row,amt,dest,art,wait
           in iter_unpack("<8H",data[0x6a97c0:0x6a9890])]
    source=dict(early=early,tables=tables)
    prior=commands.old_skills(Font(read(folder/"bold.json")),read(folder/"labels.json")["menu"],
                              read(folder/"techniques.json"))
    for group in (commands.render(source),prior):
        for name,p,buf in group:
            diff=[i for i,(a,b)in enumerate(zip(buf,data[p:p+len(buf)]))if a!=b]
            require(not diff,f"{name}: {diff[:8]}")
    emit(folder/"commands.json",source)


if __name__=="__main__":
    collect()
