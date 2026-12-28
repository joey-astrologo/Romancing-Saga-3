"""Recompile event 401 punctuation in a disposable image and observe its pixels."""
from struct import pack_into
import sys

from tools.cartridge import require, sha
from .build import OUT, encoded, shared
from .catalog import Catalog
from .layout import HEADERS, physical, validate
from .pilot import record


def edit(cart,stock,catalog):
    original=catalog.entry("401")
    source=next(r[-1] for r in original["body"] if r[0]==27)
    require(source.endswith("?"),"Changed question")
    check=dict(event="401",offset=27,before=source,after=source[:-1]+"!",
               reason="Disposable layout and installation test",evidence="Original 401 and 7E probe")
    rebuilt=[]
    for changes in ([],[check],[]):
        records,_=catalog.compile(changes,["401"])
        pc,data,marks=records["401"]
        pos=physical(pc)
        if not changes:
            require(cart[pos:pos+len(data)]==data,"Incorrect pilot installation")
        image=bytearray(cart)
        image[pos:pos+len(data)]=data
        total=sum(image)&65535
        for p in HEADERS:
            pack_into("<HH",image,p+44,total^65535,total)
        validate(image,stock)
        rebuilt.append(bytes(image))
    require(cart==rebuilt[0]==rebuilt[2]!=rebuilt[1],"Reversal failed")
    diffs=[i for i in range(pos,pos+len(data)) if cart[i]!=rebuilt[1][i]]
    require(diffs and all(cart[i]==catalog.font.code["?"] and rebuilt[1][i]==catalog.font.code["!"]
                          for i in diffs),"Unexpected edit")
    return rebuilt[1],diffs


def proof(label):
    stock=shared()
    folder=OUT/label
    original=(folder/"rs3.sfc").read_bytes()
    altered,offsets=edit(original,stock,Catalog(stock))
    before,images=record(original,label,"wait")
    after,edits=record(altered,label+"-edit","wait")
    for rows in (before,after):
        require([r[2] for r in rows if r[1]=="event"][-3:]==[0x400,0x401,0x40d],"Room route")
    require(before[-1][2:]==after[-1][2:] and [r[2:] for r in before if r[1]=="fetch"]==
            [r[2:] for r in after if r[1]=="fetch"],"Changed control flow")
    a,b=images["prompt"],edits["prompt"]
    different=[i//3 for i in range(0,len(a),3) if a[i:i+3]!=b[i:i+3]]
    require(different,"No visible change")
    bounds=[fn(v) for v in ([p%256 for p in different],[p//256 for p in different]) for fn in (min,max)]
    print(offsets,bounds,len(different))
    require(112<=bounds[0]<=bounds[1]<=144 and 80<=bounds[2]<=bounds[3]<=100,"Unexpected pixel extent")
    (folder/"edit.json").write_bytes(encoded(dict(before=sha(original),altered=sha(altered),
          offsets=offsets,bounds=bounds,pixels=len(different),prompt=[sha(a),sha(b)])))


if __name__=="__main__":
    proof(sys.argv[1])
