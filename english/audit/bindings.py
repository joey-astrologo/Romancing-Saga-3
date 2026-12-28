"""Decode final-status substitutions and historical name cursors."""
from struct import unpack_from
from english.bindings import SCHEMAS,READERS,render
from english.catalog import Catalog
from .history import OUT,fixture,read,emit,require


def collect():
    cat=Catalog(fixture())
    data=(OUT/"observed.bin").read_bytes()
    readers=[]
    for pos,(kind,count) in READERS.items():
        fields=SCHEMAS[kind].split()
        rows=[]
        for j in range(count):
            row={}
            for i,field in enumerate(fields):
                v=unpack_from("<H",data,pos+2*(j*len(fields)+i))[0]
                if field=="chars" and v:
                    v-=0xd56d
                elif field=="adjust" and v>=32768:
                    v-=65536
                elif field=="glyph":
                    v=cat.font.alphabet[v]
                row[field]=v
            rows.append(row)
        readers.append([pos,rows])
    names=[]
    for i in range(42):
        p=0x490008+unpack_from("<H",data,0x49d700+i*2)[0]
        names.append("".join(cat.font.alphabet[c]for c in data[p:data.index(255,p)]))
    planes=[]
    for p,q,*_ in read(OUT/"after_render.json")["other"]:
        for a,b,base in ((0x5d1100,0x5d1280,0x539c00),(0x5d6200,0x5d6258,0x538400),
                         (0x5d6287,0x5d62c2,0x538838),(0x67a600,0x67ab60,0x53b900)):
            if a<=p<q<=b:
                marks=[base+8*(i-a)+j for i in range(p,q)for j in range(8)if data[i]&(1<<j)]
                require(all(80<=data[k]<96 for k in marks),"Stale plane outside text")
                planes.append([p,base+8*(p-a),q-p,marks])
    source=dict(names=names,markers=planes,readers=readers,short=[i for i in range(256)if data[0x456680+i]==8])
    for name,p,buf in render(cat,source,read(OUT/"collected/labels.json")["help"]):
        diff=[i for i,(a,b)in enumerate(zip(buf,data[p:p+len(buf)]))if a!=b]
        require(not diff,f"{name} {diff[:15]}")
    emit(OUT/"collected/bindings.json",source)


if __name__=="__main__":
    collect()
