"""The last compact lookup, 6 camp extensions and displaced 84A."""
from struct import iter_unpack,unpack_from
from tools.cartridge import require
from tools.events import symbolic
from english.catalog import Catalog
from english.archives import preview
from .scripts import lift
from .history import OUT,read,emit,fixture


def collect():
    cat=Catalog(fixture())
    archive=read(OUT/"collected/archives.json")
    data=(OUT/"observed.bin").read_bytes()
    entries=[]
    for i,a,bank,end in iter_unpack("<HHBH",data[0x6dfc00:0x6dfd88]):
        if i not in (0x5f4,0x636,0x854,0x855,0x856,0x857,0x84a):
            continue
        pc=bank*65536+a
        pos=pc-(0x800000 if i==0x84a else 0xc00000)
        buf=data[pos:pos+end-a]
        marks=[p-pc for p in archive["overflow"] if pc<=p<pc+len(buf)]
        if i==0x84a:
            # Pre-Juniper text only. The FC path is range-tested, not bitmapped.
            marks=[p for p in range(len(buf)-1) if 80<=buf[p]<96 and buf[p+1]>=128]
        body,_=lift(cat.engine,i,pc,buf,marks,True,{})
        entries.append(dict(id=symbolic.symbol(i),start=pc,length=len(buf),body=body))
    resumes=[[unpack_from("<H",data,p+n*8)[0]for n in range(4)]for p in (0x2dc7e0,0x6dc7e0)]
    source=dict(extra=entries,resume=resumes)
    for label,p,buf in preview(cat,archive,source):
        require(data[p:p+len(buf)]==buf,label)
    emit(OUT/"collected/preview.json",source)


if __name__=="__main__":
    collect()
