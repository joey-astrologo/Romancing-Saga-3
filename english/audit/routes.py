"""Recover crossing points in the selector table and stock script overrides."""
import re
from struct import unpack_from,iter_unpack
from english.routes import redirects,bindings
from english.catalog import Catalog
from .history import OUT,read,emit,fixture,require


def collect():
    stock=fixture()
    cat=Catalog(stock)
    data=(OUT/"observed.bin").read_bytes()
    folder=OUT/"collected"
    def rows(p,n,fmt):
        return list(iter_unpack(fmt,data[p:p+n]))
    def start(i):
        return cat.index[f"{i:03X}"]["start"]%65536
    gates=[[p-1,q,i,lo-start(i)]for p,q,i,lo,hi,s,t in rows(0x6b0980,84,"<5HBB")]
    voices=[[event,p-start(event)] for p,q,event in rows(0x6b0f80,54,"<3H")]
    friends=rows(0x5d81e0,54,"<3H")
    castle=[[pc,face,stock.find(actor[:4]+actor[-1:],0x3d1400)]for pc,face,actor in rows(0x5d54d2,20,"<HH6s")]
    cursors={name:unpack_from(f"<{count}H",data,p)for name,p,count in (
        ("Pidona",0x5d1d30,6),("Workshop",0x6b05c0,12),("Sinon",0x5d3180,4),("Sisters",0x5d7b10,2),
        ("Kitchen",0x5dcc00,4),("Travel",0x679180,4),("Julian",0x6a2700,3),("SistersTravel",0x6a36c0,2),
        ("Audience",0x6aaa30,2),("Khalid",0x674500,2))}
    suffix=[]
    for a,b,n in ((0x4284f7,0x428511,3),(0x42861f,0x42863b,0)):
        parts=[[t[0]-80,cat.font.read(t[1:])]for t in re.findall(rb"[P-_][\x80-\xff]+",data[a+n:b])]
        suffix.append([a,bool(n),parts])
    source=dict(gates=gates,voices=voices,friends=friends,cursors=cursors,castle=castle,continuations=suffix)
    for group in (redirects(cat,read(folder/"preview.json"),source),bindings(stock,cat,source)):
        for name,p,buf in group:
            require(data[p:p+len(buf)]==buf,f"{name} {p:x} {len(buf)}")
    emit(folder/"routes.json",source)


if __name__=="__main__":
    collect()
