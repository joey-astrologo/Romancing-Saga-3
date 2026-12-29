"""Read-only release controls for local review. No project patch or linker code."""
from hashlib import sha256
from io import BytesIO
import json
from struct import unpack_from
from zlib import crc32

from tools.cartridge import fixture, require
from enhanced import ENGLISH, OUT, PATCH, ROM, ROOT

ENGLISH_PATCH = "9eb993a0b05657542f63ba8c9149475e27297ed189e680fbb0118d3c3516dab3"


def digest(data):
    return sha256(data).hexdigest()


def decode(source,bps):
    """Independent BPS parser. Work backwards through each variable-length integer."""
    stream = BytesIO(bps[:-12])

    def read(n):
        data = stream.read(n)
        require(len(data)==n,"Unexpected end of patch")
        return data

    def number():
        low = []
        for _ in range(5):
            n = read(1)[0]
            if n>=128:
                n -= 128
                for digit in reversed(low):
                    n = (n+1)*128+digit
                return n
            low.append(n)
        raise ValueError("Oversized patch integer")

    require(read(4)==b"BPS1" and number()==len(source) and number()==8388608,"Wrong source or target")
    read(number())
    out = bytearray()
    offset = [0,0]
    while stream.tell()<len(bps)-12:
        n,action = divmod(number(),4)
        n += 1
        require(len(out)+n<=8388608,"Overlong action")
        if action==0:
            require(len(out)+n<=len(source),"Source read")
            out.extend(source[len(out):len(out)+n])
        elif action==1:
            out.extend(read(n))
        else:
            distance,negative = divmod(number(),2)
            start = offset[action-2]+(-distance if negative else distance)
            offset[action-2] = start+n
            if action==2:
                require(0<=start<=len(source)-n,"Source copy")
                out.extend(source[start:start+n])
            else:
                require(0<=start<len(out),"Target copy")
                for j in range(start,start+n):
                    out.append(out[j])
    checks = crc32(source),crc32(out),crc32(bps[:-4])
    require(len(out)==8388608 and checks==unpack_from("<III",bps,len(bps)-12),"BPS checksums")
    return out


def name(rom,item):
    # Resolve actual English item IDs and glyph pointers, regardless of
    # renumbering caused by sorting the four new strings into the atlas.
    index = rom[0x5fb00+item]
    require(index,"Missing item label")
    p = 0x2ee000+32*(index-1)
    positions = [0x40000+2*v for v in unpack_from("<16H",rom,p)]
    require(all(not x%16 and (0x4cf60<=x<0x50000 or 0x5fc00<=x<0x5ff70)
                for x in positions),"Glyph outside atlas")
    return b"".join(rom[x:x+16] for x in positions)


def audit(control,cart):
    meta = json.loads((OUT/"manifest.json").read_text())
    require(meta["disabled"]==meta["control"]==digest(control) and meta["sha256"]==digest(cart),
            "Manifest fingerprint")
    deltas = {r["start"]:r for r in meta["changes"]}
    require(len(deltas)==len(meta["changes"]),"Repeated site")
    cursor = edits = 0
    pages = {0x44:0,0x4d:0}
    for a,b,key,kind,_,expected in meta["ledger"]:
        require(a==cursor<b and (b-1)>>16==a>>16 and digest(cart[a:b])==expected,"Bad owner")
        cursor = b
        if a in deltas:
            r = deltas.pop(a)
            require((b,key,digest(control[a:b]))==(r["end"],r["name"],r["before"]),
                    "Wrong control section")
            edits += sum(x!=y for x,y in zip(control[a:b],cart[a:b]))
            if kind=="enhanced":
                pages[a>>16] += b-a
        else:
            require(cart[a:b]==control[a:b],"Unclaimed edit")
    require(cursor==len(cart) and not deltas and pages=={0x44:meta["item_bytes"],0x4d:meta["used"]},
            "Ledger coverage")
    require(cart[0x441000:0x441480]==control[0x3e0180:0x3e0600],"Changed original armor")
    require([i for i in range(255) if name(control,i)!=name(cart,i)]==list(range(246,250)),
            "Unexpected item label changes")
    require(len({name(cart,i) for i in range(246,250)})==4,"Name collision")
    total = sum(cart)&65535
    for h in (0xffdc,0x40ffdc):
        require(unpack_from("<HH",cart,h)==(65535-total,total),"Checksum pair")
    print("PASS",len(meta["ledger"]),"owners,",edits,"changed bytes, 128 original armor rows, 255 labels")


def main():
    clean = fixture()
    require(clean==(ROOT/"build/rs3.sfc").read_bytes(),"Japanese rebuild mismatch")
    directory = ROOT/"build/english/english"
    control = (directory/"rs3.sfc").read_bytes()
    english_patch = (directory/"rs3-en.bps").read_bytes()
    require(digest(control)==ENGLISH and digest(english_patch)==ENGLISH_PATCH,"English baseline changed")
    enhanced = (OUT/ROM).read_bytes()
    for patch,target in ((english_patch,control),((OUT/PATCH).read_bytes(),enhanced)):
        require(decode(clean,patch)==target,"Independent application differs")
        print("PASS",len(patch),"byte patch",digest(patch),"to",digest(target))
    audit(control,enhanced)


if __name__=="__main__":
    main()
