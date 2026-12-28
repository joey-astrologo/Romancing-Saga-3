"""Read only the two pointer levels and native IDs from the historical compilers."""
from struct import unpack_from
from tools.cartridge import SIZE, require
from english.layout import physical
from english.names import SKILLS, END, LEGACY
from .history import OUT, emit, read
from .index import products


def collect():
    raw=products()[0]
    controls=read(OUT/"residual.json")["other"]
    old=read(OUT/"plan.json")["metadata"]["skills"]["columns"]
    bank=bytearray(SIZE)
    valid=bytearray(SIZE)
    for a,b,name,k,offset,origin in controls:
        if b<=SIZE:
            bank[a:b]=raw[k][offset:offset+b-a]
            valid[a:b]=bytes([1])*(b-a)
    def long(at):
        require(all(valid[at:at+3]),f"Missing pointer {at:06X}")
        return physical(int.from_bytes(bank[at:at+3],"little"))
    rows=[]
    for start,count in SKILLS:
        for site in range(start,start+8*count,8):
            key,width=unpack_from("<HB",bank,site)
            n,height=bank[site+6:site+8]
            if str(site+3) in old:
                offset,refs=old[str(site+3)]
                addr=0x6a3b3+offset
            else:
                addr=long(site+3)
                refs=[long(addr+i*3) for i in range(n)]
            require(len(refs)==n and n<=width*2,"Column count")
            rows.append([site,key,addr,height,refs])
    emit(OUT/"collected/techniques.json",rows)


if __name__=="__main__":
    collect()
