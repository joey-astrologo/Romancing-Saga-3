"""Recover editable menu rows and three-plane feedback graphics."""
from struct import unpack_from
from english.controls import MAPS,UPLOADS,POPUPS,render
from english.names import CODES
from english.bold import Font
from .history import OUT,read,emit,fixture,require


def collect():
    data=(OUT/"observed.bin").read_bytes()
    folder=OUT/"collected"
    alphabet={v:k for k,v in CODES.items()}
    names=["".join(alphabet[c] for c in data[p:p+8]).rstrip()for p in range(0x529a0,0x529e0,8)]
    maps={}
    for start,count in MAPS.items():
        p=start
        rows=[]
        for i in range(count):
            if data[p]==255:
                p+=1
            x,y,n=data[p:p+3]
            rows.append([x,y,unpack_from(f"<{n}H",data,p+3)])
            p+=3+2*n
        require(data[p]==255,f"Menu terminator {start:x} {p:x}")
        maps[str(start)]=rows
    packets={}
    for start,count in UPLOADS.items():
        p=start
        rows=[]
        for _ in range(count):
            dest,n=unpack_from("<HB",data,p)
            rows.append([dest,[v-0x2000 for v in unpack_from(f"<{n*2}H",data,p+3)[::2]]])
            p+=3+4*n
        packets[str(start)]=rows
    sprites={}
    for start,(size,count) in POPUPS.items():
        p=start
        rows=[]
        for _ in range(count):
            tile=bytearray()
            while len(tile)<24:
                if data[p]:
                    tile.append(data[p])
                    p+=1
                else:
                    tile+=bytes(data[p+1])
                    p+=2
            rows.append(["".join(str(sum(((tile[y+plane*8]>>x)&1)<<plane for plane in range(3)))
                                 for x in reversed(range(8)))for y in range(8)])
        require(p==start+size,"Popup boundary")
        sprites[str(start)]=rows
    source=dict(names=names,maps=maps,packets=packets,sprites=sprites,inventory="Inventory")
    for name,p,buf in render(fixture(),Font(read(folder/"bold.json")),source,read(folder/"labels.json")):
        require(data[p:p+len(buf)]==buf,f"Mismatch {name} {len(buf)} {buf[:10].hex()} {data[p:p+10].hex()}")
    emit(folder/"controls.json",source)


if __name__=="__main__":
    collect()
