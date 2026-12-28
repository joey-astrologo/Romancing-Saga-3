"""Separate battle DMA halves and precomposed actor & place masks."""
from collections import Counter
from tools.cartridge import require
from english.catalog import Catalog
from english.art import render
from .history import OUT,read,emit,fixture
from .index import products

# Each address is the base of a reviewed source product, not a guess
# from byte regularity. A mask can begin or end halfway through a cell.
NAMES={
    0x2dc7e0,0x2f3940,0x454200,0x537200,0x537c00,0x543000,0x556300,
    0x557300,0x557f00,0x55d208,0x5d5500,0x5d6300,0x5d8280,0x5dc200,
    0x5e42e0,0x5ec300,0x674600,0x679200,0x67b300,0x67d380,0x67e820,0x67ee60,
}
ACTORS={0x2f8e00,0x2fd371,0x61a940}
STRIPS={
    0x19e700,0x2fdfc0,0x3fed00,0x3ff100,0x5da400,0x5da700,0x5da740,
    0x5e6300,0x5ead00,0x5eb100,0x5ee000,0x5ee600,0x5ee800,0x5efb20,
    0x5efc40,0x5efd80,0x606400,0x618e80,0x61db00,0x61ea00,0x62e570,0x689d00,
    0x68a000,0x6d3d40,0x6d4780,0x6d4e82,0x6d8880,0x6daa10,0x6dac00,
    0x6db400,0x6db680,0x6db910,0x6dbe10,0x6dbfd0,0x6e1b40,0x6e4300,0x6e4640,0x6e7410,
}
HALVES={"action_birch","action_linden","action_willow","reward_willow","reward_birch","juniper_columns"}


def pixels(data,h,order):
    tiles=len(data)//16
    require(tiles*16==len(data) and tiles%(h//8)==0,"Incomplete tile")
    cols=tiles//(h//8)
    grid=[]
    for y in range(h):
        row=[]
        for x in range(cols):
            t=(y//8)*cols+x if order=="row" else x*(h//8)+y//8
            p=t*16+2*(y%8)
            row.extend(".+#@"[((data[p]>>b)&1)+2*((data[p+1]>>b)&1)]for b in reversed(range(8)))
        grid.append("".join(row))
    return grid


def collect():
    raw,_,_=products()
    data=(OUT/"observed.bin").read_bytes()
    entries=[]
    for a,b,fn,k,off,p in read(OUT/"after_panels.json")["other"]:
        group=fn.split(".")[0]
        if p in NAMES or a in ACTORS:
            if a==0x5e42e0:
                a+=32
                off+=32
            kind,h,order="name-art",16,"column"
        elif a in STRIPS or group=="laurel_wide" and b-a>=288:
            kind,h,order="battle-art",16,"row"
        elif group in HALVES and b-a>=48 or a in (0x2d5d80,0x2d5de0):
            kind,h,order="battle-strip",8,"row"
        else:
            continue
        buf=raw[k][off:off+b-a]
        require(buf==data[a:b],group)
        entries.append([a,group,kind,order,pixels(buf,h,order)])
    cat=Catalog(fixture())
    counts=Counter()
    for name,addr,buf,kind,_ in render(cat,read(OUT/"collected/labels.json")["menu"]["places"],entries):
        require(data[addr:addr+len(buf)]==buf,name)
        counts[kind]+=len(buf)
    print(len(entries),counts)
    emit(OUT/"collected/art.json",entries)


if __name__=="__main__":
    collect()
