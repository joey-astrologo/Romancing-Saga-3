from struct import unpack_from
from english.panels import figures,titles
from english.names import CODES
from english.bold import Font
from .lettering import decoder
from .history import OUT,read,emit,fixture,require


def collect():
    data=(OUT/"observed.bin").read_bytes()
    p=0x3d7750
    rows=[]
    while data[p]!=255:
        x,y,n=data[p:p+3]
        rows.append([x,y,unpack_from(f"<{n}H",data,p+3)])
        p+=3+n*2
    font=Font(read(OUT/"collected/bold.json"))
    pubs=[]
    for i in range(42):
        addr,_,n,_=unpack_from("<4H",data,0x691208+16*i)
        pubs.append([0x690000+addr,n])
    codes={v:k for k,v in {**CODES,",":108,"?":109,".":110}.items()}
    def text(p,n):
        return "".join(codes[b]for b in data[p:p+n]if b)
    prompt=text(0x6cb620,10)+"{name}"+text(0x6cb640,28)
    suffixes=[text(0x6cbc00+16*i,16)[::-1]for i in range(14)]
    streak=[]
    for i in range(107):
        p=0x600000+unpack_from("<H",data,0x60a900+i*2)[0]
        streak.append("".join(font.alphabet[k]for k in data[p:data.index(255,p)]))
    decode=decoder(font)
    commander=[]
    for offset in (*range(0,320,10),*range(320,390,10),400,408,416,424,440):
        a,b,n,_=unpack_from("<4H",data,0x708400+offset)
        if a:
            p=0x700000+a
            row=decode(data[p:p+2*(n+1)])
            require(row and row[0]=="action","Commander label")
            commander.append([offset,p,row[-1]])
    source=dict(rows=rows,pub=pubs,companies=suffixes,prompt=prompt,commander=commander,streak=streak)
    for group in (figures(fixture(),rows),titles(font,fixture(),source)):
        for name,p,buf in group:
            diff=[i for i,(a,b)in enumerate(zip(buf,data[p:p+len(buf)]))if a!=b]
            require(not diff,f"{name} {len(buf)} differences {len(diff)} {diff[:3]}")
    emit(OUT/"collected/panels.json",source)


if __name__=="__main__":
    collect()
