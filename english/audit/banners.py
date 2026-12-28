"""Turn the previous army builders' write products into cells and cursor tables."""
from struct import iter_unpack
from tools.cartridge import require
from english import banners as bn
from .history import OUT,read,emit
from .army import grid
from .plan import gaps


def extract():
    out=OUT/"collected"
    transfers=read(out/"army.json")
    data=(OUT/"observed.bin").read_bytes()
    regions=read(OUT/"after_parts.json")["other"]
    mask=bytearray(b"\1"*len(data))
    sizes={}
    for p,q,fn,*_ in regions:
        mask[p:q]=bytes(q-p)
        sizes[p]=q-p
    sheets=[]
    for p,n in sizes.items():
        if n==256 and (p>>16==0x54 or 0x680000<=p<0x686b00):
            sheets.append([p,grid(data[p:p+n],True)])
    for base,count in bn.ATLAS.items():
        for p in range(base,base+256*count,256):
            sheets.append([p,grid(data[p:p+256],True)])
    tables=[]
    for p in (*bn.CALLS,*bn.REPORTS,*bn.CELLS,*bn.ACTORS,*bn.PARENTS):
        n=512 if p in bn.PARENTS or p==0x69a700 else sizes[p]
        rows=[]
        for idx,(v,) in enumerate(iter_unpack("<H",data[p:p+n])):
            if not v:
                continue
            if p==0x69a700 and v in (1,65535):
                target="native" if v==1 else "suffix"
            else:
                offset=(0x560000-0x8200 if p in bn.CALLS else 0x580000 if p in bn.REPORTS or p==0x582d29
                        else p&0xff0000 if p in bn.CELLS else 0x540000 if p in bn.ACTORS else
                        0x6b0000 if p==0x580907 else 0)
                target=v+offset+bn.BIAS.get(p,0)
            rows.append([idx,target])
        tables.append([p,n//2,rows])
    flags=[]
    for p,default in [(0x56736e,254),(0x582b1c,0),(0x695000,0)]:
        flags.append([p,default,[[i,v] for i,v in enumerate(data[p:p+257]) if v!=default]])
    source=dict(tables=tables,sheets=sheets,flags=flags,ranges={})
    total=0
    for p,name,buf in bn.tables(source,transfers):
        require(data[p:p+len(buf)]==buf,name)
        regions=gaps(mask,p,p+len(buf))
        source["ranges"][str(p)]=[[a-p,b-p]for a,b in regions]
        total+=sum(b-a for a,b in regions)
    print(len(sheets),"army pages",len(tables),"tables",total,"bytes")
    emit(out/"banners.json",source)


if __name__=="__main__":
    extract()
